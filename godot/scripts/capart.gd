class_name CapArt
extends RefCounted
## Stage 5's toy SMG, the cap gun (연발 딱총), as the owner's film shows it (1.48.0): a revolver-shaped repeater. Ahead, a
## smoked see-through shroud (its top strip with two windows, the front sight's orange insert on it) round a bright steel
## barrel, a ported muzzle device on its end, a lug and a short rail under it with a ribbed foregrip; a dark gunmetal shank
## into the frame; the frame of smoked plastic (the works seen through its sides: springs, levers, pins), the top strap and
## its toothed rail, the rear sight; the cylinder (fluted, its eight chambers, the stops over them, worn bright at its
## edges) on a crane that swings it out to the left, the ejector rod under the barrel; behind it the hammer with its
## serrated spur, the thumb latch with its checkered pad, the trigger in its guard, the black rubber grip with checkered
## panels. On the cylinder's back, in a round recess, the ring of caps: red plastic notched round its edge, eight dark caps
## on it, keyed onto the star in the middle. Black fingerless leather gloves: your right hand round the grip, its first
## finger on the trigger; your left round the foregrip.
## As the film shows it: each shot the hammer falls on the cap at the top (a sharp crack), a star of fire out of the muzzle,
## sparks out of the gap between the cylinder and the barrel (bits of red with them), a thin white smoke after, the air
## over the barrel shimmering with the heat; the cylinder turns on to the next cap (five turns of the ring for its 40
## shots: each cap struck five times, sooted more each time). A reload: your thumb pushes the latch, the gun turns on your
## wrist and the cylinder swings out; your left hand lets go of the foregrip, comes up and flicks the burnt ring off the
## cylinder (it flies off, smoking); the cylinder is turned back to its first chamber; the next ring comes up in your
## fingers, is turned to fit the star and pressed home; your hand goes back to the foregrip and a snap of your wrist shuts
## the cylinder.
## Measured from the film's first picture (1280 x 720, the gun side-on: its muzzle at x 250, your hand's hold at x 985,
## y 455), 0.46 mm a pixel. ArtKit's shapes in a shader of its own (gunmetal, the smoked frame and its works, the cylinder
## and its holes, the red ring and its caps, rubber, leather, skin, the sight's insert, the muzzle's ports, checkering,
## steel, knurling); the shroud in a see-through one; the shimmer in two that move what is behind it. The toy's own frame,
## as every toy's: x to the right, y up, the muzzle toward -z, your hand's hold at 0.

const S := 0.00046
static func zp(px: float) -> float: return (px - 985.0) * S
static func yp(py: float) -> float: return (455.0 - py) * S
## the side view's pixels [x, y] as the toy's own [z, y]
static func _px(pts: Array) -> Array:
	var out: Array = []
	for q: Array in pts: out.push_back([zp(float(q[0])), yp(float(q[1]))])
	return out
## ...from a pivot's pixel (a part that turns about it)
static func _rel(pts: Array, o: Vector2) -> Array:
	var out: Array = []
	for q: Array in pts: out.push_back([(float(q[0]) - o.x) * S, (o.y - float(q[1])) * S])
	return out

const BORE_Y := 0.064                   # the barrel's axis over your hand's hold
const EXIT := Vector3(0.0, BORE_Y, -0.345)   # just out of the muzzle device
const SHOT_OUT := 0.7
## where a shot starts in the room: as far out from your eye as any shot's (Guns.muzzle), on the line from your eye to the
## muzzle, so the streak is seen to come out of it
static func shot_from(eye: Vector3, xf: Transform3D) -> Vector3: var at := xf * EXIT; return eye + (at - eye).normalized() * SHOT_OUT
const LIGHT_COL := Color(1.0, 0.72, 0.42)
const CYL_Y := 0.045                    # the cylinder's axis; its radius, its front and back faces
const CYL_R := 0.0322
const CYL_F := -0.1481
const CYL_B := -0.0815
const CH_R := 0.019                     # the chambers round it (the top one on the barrel's axis), their holes in front
const CH_H := 0.0062
const FLUTE_W := 0.006; const FLUTE_D := 0.0028   # the flutes between the chambers: half as wide, as deep, from, to
const FLUTE_Z := Vector2(CYL_F + 0.0041, CYL_F + 0.0446)
const PIVOT := Vector3(-0.012, 0.008, 0.0)   # the crane's hinge (along the barrel, low on the frame's left)
const CYL_AT := Vector3(0.012, 0.037, 0.0)   # the cylinder's axis from it
const CRANE_OPEN := 1.75                     # swung out (to the left and down) this far
const RING_Z := CYL_B - 0.0022          # the ring of caps: its front face on the recess's floor, its thickness, its hole, its edge
const RING_T := 0.0024
const RING_IN := 0.0085
const RING_OUT := 0.0290
const NOTCH_R := 0.0028                 # the notches round its edge (between the caps), the caps on its back
const CAP_R := 0.0040
const CAP_H := 0.0025
const HAMMER_AT := Vector3(0.0, 0.0575, -0.0161); const HAMMER_COCK := 0.55   # the hammer's pivot; cocked back this far
const TRIGGER_AT := Vector3(0.0, -0.0055, -0.0851); const TRIGGER_PULL := -0.35
const INDEX_AT := Vector3(0.026, -0.027, -0.036)   # your right first finger's knuckle (it follows the trigger)
const THUMB_AT := Vector3(-0.021, -0.040, 0.022); const THUMB_UP := 0.62; const THUMB_LIFT := 0.014   # your right thumb's root; turned up this far onto the latch, lifted
const LATCH_PUSH := 0.004               # the latch pushed forward this far
const GAP := Vector3(-0.016, BORE_Y, -0.1488)   # the gap between the cylinder and the barrel, on the left (the right's mirrored)
const RELOAD := 1.0                     # a reload's seconds (Weapons.EXTRA... smg's reload: the ring's flight is timed by it)
## a reload (how far along, 0..1): your thumb up to the latch and pushing it; the gun turned on your wrist and the cylinder
## swinging out; your left hand off the foregrip, up to the ring and flicking it off (it flies); the cylinder turned back to
## its first chamber while your hand fetches the next ring; brought up, turned to fit the star, pressed on; your hand down
## and back onto the foregrip; the snap that shuts the cylinder
const R_LATCH := Vector2(0.03, 0.05)
const R_OPEN := 0.04                    # (the sounds: the cylinder out, the ring off, the ring on, the cylinder shut)
const R_SWING := Vector2(0.04, 0.16)
const R_LET := Vector2(0.12, 0.20)
const R_UP := Vector2(0.20, 0.26)
const R_FLICK := Vector2(0.26, 0.32)
const R_OFF := 0.28
const R_TURN := Vector2(0.40, 0.50)
const R_BRING := Vector2(0.40, 0.58)
const R_ALIGN := Vector2(0.58, 0.62)
const R_PRESS := Vector2(0.62, 0.66)
const R_ON := 0.66
const R_DOWN := Vector2(0.66, 0.72)
const R_BACK := Vector2(0.72, 0.80)
const R_SNAP := Vector2(0.80, 0.86)
const R_SHUT := 0.86
const FLY := Vector3(-0.7, 0.35, 0.25)  # the burnt ring off (metres a second), how it falls, how long it is seen
const FLY_G := 4.0
const FLY_T := 0.55

# what each surface is (UV2.x in the mesh): the shader's patterns
const PLAIN := 0; const GUNMETAL := 1; const FRAME := 2; const CYL := 3; const RING := 4; const CAP := 5; const RUBBER := 6; const GLOVE := 7
const SKIN := 8; const SIGHT := 9; const MUZZLE := 10; const CHECKER := 11; const STEEL := 12; const ROD := 13
const C_GUN := Color("4b4e52"); const C_STEEL := Color("8c9096"); const C_FRAME := Color("2e2823"); const C_RUBBER := Color("232324")
const C_RED := Color("c0141c"); const C_CAP := Color("2e2f31"); const C_GLOVE := Color("1e1c1a"); const C_SLEEVE := Color("222a37")
const C_SKIN := Color("b98063"); const C_NAIL := Color("d6a998"); const C_SIGHT := Color("ff7518"); const C_DARK := Color("0c0c0d")
const C_CYL := Color("65686c")

# ---------------- the shapes ----------------
## a round-headed screw on a face whose way out is d, its slot across
static func _screw(k: ArtKit, p: Vector3, d: Vector3, r: float, col := C_GUN) -> void:
	k.paint(col, 0.85, 0.34, GUNMETAL); k.dome(p, d, r, r * 0.45, 14)
	k.paint(C_DARK, 0.2, 0.7, PLAIN); k.toward(p + d * (r * 0.36), d); k.rbox(Vector3(r * 1.7, r * 0.3, r * 0.3), Vector3.ZERO, 0.0001, 1); k.pop()
## ...one on each side of a part t thick at x
static func _screws(k: ArtKit, px: Array, t: float, r: float, x := 0.0) -> void:
	for q: Array in px:
		for sx: float in [-1.0, 1.0]: _screw(k, Vector3(x + sx * t * 0.5, yp(float(q[1])), zp(float(q[0]))), Vector3(sx, 0, 0), r)
## points side-on [z, y] as the toy's own (at x)
static func _v3(zy: Array, x := 0.0) -> Array:
	var out: Array = []
	for q: Array in zy: out.push_back(Vector3(x, float(q[1]), float(q[0])))
	return out

## the muzzle device's outline: [radius, metres forward of its back]: its rings, its body (the ports are the shader's), its
## mouth and the bore back into it
const MUZ_PROF := [[0.0108, 0.0], [0.0118, 0.0010], [0.0118, 0.0040], [0.0110, 0.0046], [0.0110, 0.0062], [0.0120, 0.0068], [0.0120, 0.0098], [0.0112, 0.0104],
	[0.0112, 0.0118], [0.0128, 0.0124], [0.0130, 0.0130], [0.0130, 0.0390], [0.0125, 0.0405], [0.0110, 0.0409], [0.0060, 0.0409], [0.0060, 0.0300], [0.0, 0.0300]]
const FRAME_PX := [[600, 352], [660, 352], [660, 427], [817, 427], [817, 262], [905, 262], [915, 266], [921, 282], [927, 300], [938, 308], [950, 315], [962, 324],
	[974, 333], [986, 341], [999, 347], [1012, 352], [1023, 357], [1031, 364], [1035, 373], [1037, 386], [1036, 398], [1031, 407], [1020, 413], [990, 425], [930, 448],
	[872, 468], [860, 477], [860, 467], [690, 467], [600, 467]]
const GRIP_PX := [[872, 468], [867, 500], [868, 540], [872, 580], [878, 620], [884, 660], [889, 700], [893, 722], [903, 736], [925, 743], [1000, 744], [1044, 739],
	[1062, 724], [1068, 700], [1065, 650], [1060, 600], [1054, 550], [1049, 500], [1045, 450], [1041, 405], [1032, 396], [1015, 389], [1000, 387], [985, 388], [970, 392],
	[955, 400], [940, 410], [925, 422], [905, 438], [885, 455]]
const PANEL_PX := [[905, 480], [1020, 425], [1036, 450], [1042, 520], [1048, 600], [1052, 680], [1040, 720], [930, 725], [905, 700], [898, 640], [892, 580], [890, 520]]
const GUARD_PX := [[691, 467], [691, 480], [694, 500], [701, 523], [716, 544], [739, 558], [770, 564], [805, 563], [830, 556], [845, 542], [851, 523], [853, 500], [855, 477]]
const LUG_PX := [[347, 403], [410, 403], [410, 432], [398, 436], [392, 446], [392, 467], [357, 467], [349, 457], [347, 440]]
const LATCH_PX := [[860, 368], [864, 356], [875, 350], [890, 350], [905, 347], [925, 345], [933, 350], [934, 385], [926, 390], [900, 390], [885, 385], [870, 384], [862, 378]]
const PAD_PX := [[892, 352], [928, 349], [931, 354], [931, 383], [925, 386], [895, 386], [890, 380]]
const HAMMER_PX := [[930, 318], [924, 300], [921, 285], [926, 275], [936, 270], [950, 268], [962, 272], [972, 270], [985, 267], [1000, 265], [1006, 268], [1004, 275],
	[992, 281], [978, 288], [968, 296], [962, 310], [958, 325], [950, 338], [938, 334]]
const SPUR_PX := [[965, 271.5], [971, 270.2], [977, 268.6], [983, 267.5], [989, 266.6], [995, 265.6], [1001, 265.3]]
const SIGHT_PX := [[350, 247], [351, 233], [355, 227], [364, 225], [380, 226], [398, 231], [413, 239], [422, 247]]
const INSERT_PX := [[378, 228], [384, 226], [398, 230], [400, 234], [386, 232]]
## the foregrip's outline side-on, [z, y] (its ribs down its front are rows of their own)
const FOREGRIP := [[-0.2645, 0.0101], [-0.2369, 0.0101], [-0.2375, -0.0700], [-0.2345, -0.0790], [-0.2365, -0.0850], [-0.2665, -0.0850], [-0.2690, -0.0790], [-0.2660, -0.0700]]

## the barrel and what is round it, ahead of the frame (opaque): the muzzle device, the bright barrel (seen through the
## shroud) with its collar, the shank into the frame; the front sight and its base, the top strap with its rail and screws,
## the rear sight; under the barrel the lug, the short rail, the ribbed foregrip; the shroud's screws
static func front(k: ArtKit) -> void:
	k.paint(C_GUN, 0.88, 0.32, MUZZLE); M4Art.bore(k, zp(337), MUZ_PROF, 48, BORE_Y)
	k.paint(C_STEEL, 0.95, 0.22, STEEL)
	M4Art.bore(k, zp(613), [[0.0106, 0.0], [0.0106, 0.0750], [0.0080, 0.0756], [0.0080, 0.1272]], 32, BORE_Y)
	M4Art.bore(k, -0.2567, [[0.0118, 0.0], [0.0125, 0.0007], [0.0125, 0.0163], [0.0118, 0.0170]], 32, BORE_Y)
	k.paint(C_GUN, 0.88, 0.34, GUNMETAL)   # the shank: out of the frame to the shroud
	M4Art.bore(k, -0.1495, [[0.0175, 0.0], [0.0180, 0.0006], [0.0180, 0.0190], [0.0165, 0.0225], [0.0150, 0.0245]], 40, BORE_Y)
	# the front sight on its base, its orange insert
	k.rbox(Vector3(0.012, 0.0078, 0.0552), Vector3(0, 0.0927, -0.2645), 0.0015, 2)
	BottleArt._side(k, _px(SIGHT_PX), 0.004, 0.0008)
	k.paint(C_SIGHT, 0.0, 0.3, SIGHT, 0, 0.0); BottleArt._side(k, _px(INSERT_PX), 0.0044, 0.0005)
	# the top strap over the cylinder, its rail, its screws; the rear sight (a notch in its blade) and its screw
	k.paint(C_GUN, 0.88, 0.34, GUNMETAL)
	k.rbox(Vector3(0.024, 0.0074, 0.1348), Vector3(0, 0.0851, -0.1042), 0.0016, 2)
	k.at(Vector3(0, 0.0888, 0)); M4Art.rail(k, -0.1665, -0.0377, 0.0078, 0.020, 0.0124); k.pop()
	_screws(k, [[635, 277], [758, 268]], 0.024, 0.0026)
	k.paint(C_GUN, 0.88, 0.34, GUNMETAL)
	k.rbox(Vector3(0.018, 0.0180, 0.017), Vector3(0, 0.0978, -0.0440), 0.0018, 2)
	for sx: float in [-1.0, 1.0]: k.rbox(Vector3(0.0062, 0.0092, 0.0037), Vector3(sx * 0.0049, 0.1067, -0.0363), 0.0006, 1)
	_screw(k, Vector3(-0.009, yp(238), zp(888)), Vector3.LEFT, 0.0024)
	# under the barrel: the lug, the short rail and the foregrip (ribbed down its front)
	k.paint(C_GUN, 0.88, 0.34, GUNMETAL); BottleArt._side(k, _px(LUG_PX), 0.020, 0.0018)
	_screws(k, [[378, 415]], 0.020, 0.0026)
	k.paint(C_GUN, 0.88, 0.34, GUNMETAL); k.rbox(Vector3(0.016, 0.0152, 0.0566), Vector3(0, 0.0177, -0.2362), 0.0014, 2)
	for i in 4: k.rbox(Vector3(0.0170, 0.0030, 0.0040), Vector3(0, 0.0140 - 0.0030 * float(i % 2), -0.2590 + 0.0140 * i), 0.0004, 1)
	k.paint(C_RUBBER, 0.0, 0.72, RUBBER); BottleArt._side(k, FOREGRIP, 0.024, 0.006)
	for i in 10: k.rbox(Vector3(0.020, 0.0030, 0.0034), Vector3(0, 0.0010 - 0.0072 * i, -0.2652), 0.0012, 2)
	# the shroud's screws (into the barrel's lug, through its side)
	_screw(k, Vector3(-0.0138, 0.0589, -0.2843), Vector3.LEFT, 0.0028); _screw(k, Vector3(0.0138, 0.0589, -0.2843), Vector3.RIGHT, 0.0028)
	_screw(k, Vector3(-0.0130, 0.0368, -0.2820), Vector3.LEFT, 0.0026); _screw(k, Vector3(0.0130, 0.0368, -0.2820), Vector3.RIGHT, 0.0026)

## the frame (smoked plastic, its works seen through it; swelling round the cylinder's back, so the ring and its caps are
## out of sight behind it) and what is fixed on it: the recoil shield's screws, the boss with
## its hex socket, the crane's hinge pin; the trigger guard; the grip and its checkered panels, its screw
static func frame(k: ArtKit) -> void:
	k.paint(C_FRAME, 0.0, 0.2, FRAME); BottleArt._side(k, _px(FRAME_PX), 0.031, 0.003)
	M4Art.bore(k, -0.0700, [[0.0160, 0.0], [0.0240, 0.0045], [0.0290, 0.0068], [0.0302, 0.0078], [0.0300, 0.0085]], 48, CYL_Y)   # the recoil shield (round the ring's back)
	_screws(k, [[860, 288], [905, 337], [1005, 372], [797, 447], [703, 475]], 0.031, 0.0027)
	for sx: float in [-1.0, 1.0]:   # the boss low behind the cylinder, a hex socket in it
		k.paint(C_GUN, 0.88, 0.32, GUNMETAL); k.dome(Vector3(sx * 0.0155, yp(373), zp(950)), Vector3(sx, 0, 0), 0.0050, 0.0016, 20)
		k.paint(C_DARK, 0.2, 0.8, PLAIN); BottleArt._hex(k, Vector3(sx * 0.0169, yp(373), zp(950)), Vector3(sx, 0, 0), 0.0021, 0.0004)
	k.paint(C_GUN, 0.88, 0.32, GUNMETAL); k.dome(Vector3(-0.0155, PIVOT.y, -0.1530), Vector3.LEFT, 0.0024, 0.0012, 12)   # (the crane's hinge pin)
	k.sweep(ArtKit.spline(_v3(_px(GUARD_PX)), 4), ArtKit.rrect(0.0050, 0.0085, 0.0020, 2), Vector2.ONE, Vector3.RIGHT)
	k.paint(C_RUBBER, 0.0, 0.7, RUBBER); BottleArt._side(k, _px(GRIP_PX), 0.034, 0.010)
	k.paint(C_RUBBER.lightened(0.04), 0.0, 0.78, CHECKER)
	for sx: float in [-1.0, 1.0]: BottleArt._side(k, _px(PANEL_PX), 0.0016, 0.0006, sx * 0.0172)
	_screws(k, [[972, 590]], 0.0378, 0.0030)

## the shroud (its own see-through material): the tube round the barrel, the slab under it (the ejector rod's slot left
## open on the left, between them, back from the rod's end), the strip along its top (its windows are the shader's)
static func shroud(k: ArtKit) -> void:
	k.paint(Color.WHITE, 0.0, 0.2, PLAIN)
	M4Art.bore(k, -0.1711, [[0.0147, 0.0], [0.0147, 0.1205], [0.0141, 0.1240], [0.0128, 0.1262], [0.0116, 0.1270]], 48, BORE_Y, 0.0, 0.0, TAU, false)
	BottleArt._side(k, [[-0.2981, 0.0253], [-0.1711, 0.0253], [-0.1711, 0.0380], [-0.2231, 0.0380], [-0.2251, 0.0420], [-0.2251, 0.0560], [-0.2981, 0.0560]], 0.026, 0.0015)
	BottleArt._side(k, [[-0.2981, 0.0780], [-0.1716, 0.0780], [-0.1716, 0.0897], [-0.2981, 0.0897]], 0.020, 0.0015)

## the cylinder in its own frame (its axis at x = y = 0, along z as the toy's): its fluted side, its chamfered edges, its
## front face (the chambers' holes are the shader's) round the hole the yoke goes into; its back face round the recess the
## ring sits in, the recess's floor, the star in its middle that keys the ring, the pin
static func cylinder(k: ArtKit) -> void:
	var n := 128; var ch := 0.0012; var R := CYL_R
	k.paint(C_CYL, 0.9, 0.3, CYL)
	var zs: Array[float] = [CYL_F + ch]
	var hw := FLUTE_W; var z0 := FLUTE_Z.x; var z1 := FLUTE_Z.y
	for i in 7: zs.push_back(z0 + hw * (1.0 - cos(float(i) / 6.0 * PI * 0.5)))
	for i in range(1, 8): zs.push_back(lerpf(z0 + hw, z1 - hw, float(i) / 8.0))
	for i in 7: zs.push_back(z1 - hw * (1.0 - cos(float(6 - i) / 6.0 * PI * 0.5)))
	zs.push_back(z1 + 0.0025); zs.push_back(CYL_B - ch)
	var rings: Array = []
	for z in zs:
		var rw := PackedVector3Array()
		for j in n: var a := TAU * j / n; var r := R - _flute(a, z); rw.push_back(Vector3(cos(a) * r, sin(a) * r, z))
		rings.push_back(rw)
	k.grid(rings, true, true)
	# the chamfers at its ends, its faces
	var c := func(r: float, z: float) -> PackedVector3Array:
		var rw := PackedVector3Array()
		for j in n: var a := TAU * j / n; rw.push_back(Vector3(cos(a) * r, sin(a) * r, z))
		return rw
	var nr := func(sz: float, rad: float) -> PackedVector3Array:
		var row := PackedVector3Array()
		for j in n: var a := TAU * j / n; row.push_back(Vector3(cos(a) * rad, sin(a) * rad, sz).normalized())
		return row
	k.grid([c.call(R - ch, CYL_F), c.call(R, CYL_F + ch)], true, true, [nr.call(-1.0, 1.0), nr.call(-1.0, 1.0)])
	k.grid([c.call(R, CYL_B - ch), c.call(R - ch, CYL_B)], true, true, [nr.call(1.0, 1.0), nr.call(1.0, 1.0)])
	k.grid([c.call(R - ch, CYL_F), c.call(0.0045, CYL_F)], true, true, [nr.call(-1.0, 0.0), nr.call(-1.0, 0.0)])
	k.grid([c.call(R - ch, CYL_B), c.call(0.0296, CYL_B)], true, true, [nr.call(1.0, 0.0), nr.call(1.0, 0.0)])
	k.grid([c.call(0.0296, CYL_B), c.call(0.0296, RING_Z)], true, true, [nr.call(0.0, -1.0), nr.call(0.0, -1.0)])   # (the recess's wall, facing in)
	k.grid([c.call(0.0296, RING_Z), c.call(0.0020, RING_Z)], true, true, [nr.call(1.0, 0.0), nr.call(1.0, 0.0)])
	k.paint(C_DARK, 0.3, 0.8, PLAIN); k.grid([c.call(0.0045, CYL_F), c.call(0.0045, CYL_F + 0.006)], true, true, [nr.call(0.0, -1.0), nr.call(0.0, -1.0)])
	k.paint(C_GUN.lightened(0.12), 0.9, 0.28, GUNMETAL)   # the star (eight points) and the pin
	var star := PackedVector2Array()
	for i in 16: var a := PI * 0.5 + PI * i / 8.0; star.push_back(Vector2(cos(a), sin(a)) * (0.0075 if i % 2 == 0 else 0.0047))
	k.at(Vector3(0, 0, RING_Z + 0.0013)); k.extrude(star, 0.0026, 0.0003, 1); k.pop()
	BottleArt._along(k, Vector3(0, 0, RING_Z + 0.0026), Vector3.BACK); k.cyl(0.0022, 0.0018, 0.0012, 14); BottleArt._done(k)
## how deep a flute cuts the cylinder at (round it, along it): rounded across and at its ends
static func _flute(a: float, z: float) -> float:
	var u := (a - deg_to_rad(67.5)) / (TAU / 8.0); var s := (u - roundf(u)) * (TAU / 8.0) * CYL_R
	var zc := clampf(z, FLUTE_Z.x + FLUTE_W, FLUTE_Z.y - FLUTE_W); var e := Vector2(s, z - zc).length() / FLUTE_W
	return FLUTE_D * sqrt(maxf(0.0, 1.0 - e * e))

## the ring of caps in its own frame (its axis along z, its front face at 0, its back at RING_T): red plastic, notched round
## its edge between the caps; the eight caps (dark domes) on its back, each its own group (the shader's: which cap)
static func ring(k: ArtKit) -> void:
	var sectors := _ring_sectors(); var wall := PackedVector2Array(); var wn := PackedVector2Array()
	for s: Array in sectors:
		var pts: PackedVector2Array = s[0]; var ns: PackedVector2Array = s[1]
		for i in pts.size() - 1: wall.push_back(pts[i]); wn.push_back(ns[i])
	k.paint(C_RED, 0.0, 0.3, RING)
	var r0 := PackedVector3Array(); var r1 := PackedVector3Array(); var n0 := PackedVector3Array()
	for i in wall.size(): r0.push_back(Vector3(wall[i].x, wall[i].y, 0.0)); r1.push_back(Vector3(wall[i].x, wall[i].y, RING_T)); n0.push_back(Vector3(wn[i].x, wn[i].y, 0.0))
	k.grid([r0, r1], true, true, [n0, n0])
	var m := 64; var i0 := PackedVector3Array(); var i1 := PackedVector3Array(); var inn := PackedVector3Array()
	for j in m: var a := TAU * j / m; i0.push_back(Vector3(cos(a), sin(a), 0.0) * RING_IN); i1.push_back(Vector3(cos(a) * RING_IN, sin(a) * RING_IN, RING_T)); inn.push_back(Vector3(-cos(a), -sin(a), 0.0))
	k.grid([i0, i1], true, true, [inn, inn])
	for s: Array in sectors:   # its faces, a piece between each notch's deepest point and the next
		var pts: PackedVector2Array = s[0]; var a0: float = s[2]; var a1: float = s[3]
		var flat := PackedVector2Array(pts)
		for j in 9: var a := lerpf(a1, a0, float(j) / 8.0); flat.push_back(Vector2(cos(a), sin(a)) * RING_IN)
		for z: float in [0.0, RING_T]:
			var ring3 := PackedVector3Array()
			for q in flat: ring3.push_back(Vector3(q.x, q.y, z))
			k.cap(ring3, Vector3(0, 0, 1.0 if z == 0.0 else -1.0), flat)
	for i in 8:
		var a := PI * 0.5 + TAU * i / 8.0
		k.paint(C_CAP, 0.1, 0.32, CAP, i); k.dome(Vector3(cos(a) * CH_R, sin(a) * CH_R, RING_T), Vector3.BACK, CAP_R, CAP_H, 16)
## the ring's edge in eight pieces, each from one notch's deepest point round to the next's: [points, their outward ways,
## the angle it starts at, the angle it ends at]
static var _sectors: Array = []
static func _ring_sectors() -> Array:
	if not _sectors.is_empty(): return _sectors
	for j in 8:
		var p0 := deg_to_rad(67.5) + TAU * j / 8.0; var p1 := p0 + TAU / 8.0; var d := _notch_d()
		var pts := PackedVector2Array(); var ns := PackedVector2Array()
		var h0 := _notch(p0, true); pts.append_array(h0[0]); ns.append_array(h0[1])
		for i in range(1, 12): var a := lerpf(p0 + d, p1 - d, float(i) / 12.0); pts.push_back(Vector2(cos(a), sin(a)) * RING_OUT); ns.push_back(Vector2(cos(a), sin(a)))
		var h1 := _notch(p1, false); pts.append_array(h1[0]); ns.append_array(h1[1])
		_sectors.push_back([pts, ns, p0, p1])
	return _sectors
## half the angle a notch takes out of the ring's edge
static func _notch_d() -> float: return 2.0 * asin(NOTCH_R / (2.0 * RING_OUT))
## a notch's half (the notch at phi round the ring): from its deepest point out to the edge (first), or in from the edge
## to its deepest point: [points, their outward ways (into the notch)]
static func _notch(phi: float, first: bool) -> Array:
	var d := _notch_d(); var C := Vector2(cos(phi), sin(phi)) * RING_OUT
	var t1 := (Vector2(cos(phi - d), sin(phi - d)) * RING_OUT - C).angle(); var t2 := (Vector2(cos(phi + d), sin(phi + d)) * RING_OUT - C).angle(); var deep := phi + PI
	t1 = wrapf(t1, deep, deep + TAU); t2 = wrapf(t2, deep - TAU, deep)
	var pts := PackedVector2Array(); var ns := PackedVector2Array()
	for i in 6:
		var t := lerpf(deep, t2, float(i) / 5.0) if first else lerpf(t1, deep, float(i) / 5.0)
		var q := C + Vector2(cos(t), sin(t)) * NOTCH_R; pts.push_back(q); ns.push_back((C - q).normalized())
	return [pts, ns]

## the crane in its own frame (its hinge at 0): the arm from the hinge up to the yoke, the yoke into the cylinder's middle
## and the hub in front of it, the ejector rod forward under the barrel with its knurled head
static func crane(k: ArtKit) -> void:
	var c := Vector2(CYL_AT.x, CYL_AT.y); var dd := c.normalized(); var pp := Vector2(-dd.y, dd.x)
	var arm := PackedVector2Array()
	for i in 9: var a := -PI * 0.5 + PI * i / 8.0; arm.push_back(c + (dd * cos(a) + pp * sin(a)) * 0.0062)
	for i in 9: var a := PI * 0.5 + PI * i / 8.0; arm.push_back((dd * cos(a) + pp * sin(a)) * 0.0045)
	k.paint(C_GUN, 0.88, 0.32, GUNMETAL)
	k.at(Vector3(0, 0, -0.1630)); k.extrude(arm, 0.0250, 0.0008, 1); k.pop()
	M4Art.bore(k, CYL_F + 0.006, [[0.0040, 0.0], [0.0040, 0.0334]], 18, c.y, c.x)
	M4Art.bore(k, CYL_F - 0.0004, [[0.0058, 0.0], [0.0062, 0.0006], [0.0062, 0.0030], [0.0056, 0.0036]], 24, c.y, c.x)
	k.paint(C_STEEL.darkened(0.25), 0.92, 0.26, STEEL); M4Art.bore(k, -0.1521, [[0.0034, 0.0], [0.0034, 0.0620]], 16, c.y, c.x)
	k.paint(C_GUN.lightened(0.1), 0.9, 0.3, ROD)
	M4Art.bore(k, -0.2141, [[0.0040, 0.0], [0.0042, 0.0006], [0.0042, 0.0084], [0.0036, 0.0090], [0.0, 0.0092]], 20, c.y, c.x)

## the hammer (about its pivot): its body, the spur back over your hand with its serrations, the pin through it
static func hammer(k: ArtKit) -> void:
	k.paint(C_GUN.lightened(0.05), 0.9, 0.3, GUNMETAL); BottleArt._side(k, _rel(HAMMER_PX, Vector2(950, 330)), 0.010, 0.0012)
	for q: Array in SPUR_PX: k.rbox(Vector3(0.0104, 0.0012, 0.0011), Vector3(0, (330.0 - float(q[1])) * S + 0.0003, (float(q[0]) - 950.0) * S), 0.0003, 1)
	BottleArt._along(k, Vector3(-0.0065, 0, 0), Vector3.RIGHT); k.cyl(0.0025, 0.0025, 0.013, 12); BottleArt._done(k)
## the trigger (about its pivot): a curved blade, grooved down its face
static func trigger(k: ArtKit) -> void:
	k.paint(C_GUN.lightened(0.05), 0.9, 0.32, GUNMETAL)
	k.sweep(ArtKit.spline(_v3([[0.0, 0.0], [-0.004, -0.010], [-0.007, -0.020], [-0.008, -0.028], [-0.006, -0.035], [-0.002, -0.038]]), 4), ArtKit.rrect(0.0040, 0.0050, 0.0014, 1), Vector2.ONE, Vector3.RIGHT)
## the thumb latch (in the toy's frame: its node slides it forward): its plate, its screw, its checkered pad
static func latch(k: ArtKit) -> void:
	k.paint(C_GUN, 0.88, 0.32, GUNMETAL); BottleArt._side(k, _px(LATCH_PX), 0.0030, 0.0008, -0.0167)
	_screw(k, Vector3(-0.0182, yp(368), zp(873)), Vector3.LEFT, 0.0024)
	k.paint(C_GUN.lightened(0.08), 0.88, 0.36, CHECKER); BottleArt._side(k, _px(PAD_PX), 0.0012, 0.0004, -0.0188)

# ---------------- the hands ----------------
## a cross-section's ring round c: a and b its half-ways across (a squared-off oval: p 2 round, more squarer), scaled by s,
## moved by off
static func _oval(c: Vector3, a: Vector3, b: Vector3, p: float, n: int, s := 1.0, off := Vector3.ZERO) -> PackedVector3Array:
	var out := PackedVector3Array(); var e := 2.0 / p
	for j in n:
		var t := TAU * j / n; var ct := cos(t); var st := sin(t)
		out.push_back(c + off + a * (s * signf(ct) * pow(absf(ct), e)) + b * (s * signf(st) * pow(absf(st), e)))
	return out
## a soft body through cross-sections, each [middle, half-way across, half-way up, squareness]: its ends domed (as deep as
## `ends` of the end section's smaller half; 0 leaves that end open)
static func _loft(k: ArtKit, secs: Array, n := 24, ends := Vector2(0.8, 0.8)) -> void:
	var rings: Array = []; var q := 4; var m := secs.size()
	var tips: Array = []
	for side in 2:
		var e := ends.x if side == 0 else ends.y
		if e <= 0.0: continue
		var s: Array = secs[0 if side == 0 else m - 1]; var nb: Array = secs[1 if side == 0 else m - 2]
		var d := ((s[0] as Vector3) - (nb[0] as Vector3)).normalized() * e * minf((s[1] as Vector3).length(), (s[2] as Vector3).length())
		var dome: Array = []
		for j in range(q, 0, -1):
			var t := PI * 0.5 * float(j) / q
			dome.push_back(_oval(s[0], s[1], s[2], float(s[3]), n, maxf(cos(t), 0.05), d * sin(t)))
		if side == 1: dome.reverse()
		tips.push_back([side, dome, s[0]])
	for tp: Array in tips:
		if int(tp[0]) == 0: rings.append_array(tp[1])
	for s: Array in secs: rings.push_back(_oval(s[0], s[1], s[2], float(s[3]), n))
	for tp: Array in tips:
		if int(tp[0]) == 1: rings.append_array(tp[1])
	k.grid(rings, true, true)
	for tp: Array in tips:   # (the dome's last little ring shut)
		var dm: Array = tp[1]; k.cap(dm[0] if int(tp[0]) == 0 else dm[dm.size() - 1], tp[2])
## a band of leather along a path, each point [middle, its thickness (flat across the path), its height (up)]: the palm of a
## glove round a grip, the back of a hand
static func _band(k: ArtKit, pts: Array, up := Vector3.UP, p := 2.6, ends := Vector2(0.9, 0.9), n := 28) -> void:
	var cs: Array = []
	for q: Array in pts: cs.push_back(q[0])
	var path := ArtKit.spline(cs, 4); var secs: Array = []; var u0 := up.normalized()
	for i in path.size():
		var u := float(i) / 4.0; var i0 := mini(int(u), pts.size() - 2); var f := u - float(i0)
		var w := lerpf(float(pts[i0][1]), float(pts[i0 + 1][1]), f); var h := lerpf(float(pts[i0][2]), float(pts[i0 + 1][2]), f)
		var t := (path[mini(i + 1, path.size() - 1)] - path[maxi(i - 1, 0)]).normalized()
		var b := (u0 - t * u0.dot(t)).normalized(); var a := t.cross(b).normalized()
		secs.push_back([path[i], a * (w * 0.5), b * (h * 0.5), p])
	_loft(k, secs, n, ends)
## a finger of the fingerless glove through its joints (from its knuckle to its tip, rs their radii): a little wider than
## deep, its tip rounded; gloved to `edge` of its length (the glove's rolled edge round it
## there), bare skin on to the tip, its nail on its back: the side away from c (the middle it curls round)
static func _finger(k: ArtKit, pts: Array, rs: Array, edge: float, c: Vector3, n := 16) -> void:
	var path := ArtKit.spline(pts, 5); var m := path.size(); var L := 0.0; var acc: Array[float] = [0.0]
	for i in range(1, m): L += path[i].distance_to(path[i - 1]); acc.push_back(L)
	var secs: Array = []
	for i in m:
		var u := float(i) / 5.0; var j0 := mini(int(u), pts.size() - 2); var f := u - float(j0)
		var r := lerpf(float(rs[j0]), float(rs[j0 + 1]), f)
		var t := (path[mini(i + 1, m - 1)] - path[maxi(i - 1, 0)]).normalized()
		var o := path[i] - c; o = (o - t * o.dot(t)).normalized(); var sd := t.cross(o).normalized()
		secs.push_back([path[i], sd * (r * 1.05), o * (r * 0.95), 2.2])
	var cut := 1
	while cut < m - 3 and acc[cut] < edge * L: cut += 1
	var glove: Array = []; var bare: Array = []
	for i in m:
		var s: Array = secs[i]
		if i <= cut: glove.push_back([s[0], (s[1] as Vector3) * 1.0 + (s[1] as Vector3).normalized() * 0.0008, (s[2] as Vector3) + (s[2] as Vector3).normalized() * 0.0008, s[3]])
		if i >= cut - 1: bare.push_back(s)
	k.paint(C_GLOVE, 0.0, 0.55, GLOVE); _loft(k, glove, n, Vector2(0.7, 0.0))
	var sc: Array = secs[cut]; var d := (path[cut] - path[cut - 1]).normalized()
	BottleArt._along(k, path[cut], d); k.torus(((sc[1] as Vector3).length() + (sc[2] as Vector3).length()) * 0.5 + 0.0006, 0.0013, n + 2, 5); BottleArt._done(k)
	k.paint(C_SKIN, 0.0, 0.5, SKIN); _loft(k, bare, n, Vector2(0.0, 0.85))
	var tip: Array = secs[m - 1]; var td := (path[m - 1] - path[m - 2]).normalized(); var o2: Vector3 = (tip[2] as Vector3).normalized(); var r1 := float(rs[rs.size() - 1])
	k.paint(C_NAIL, 0.0, 0.3, SKIN, 0, 1.0)
	k.toward(path[m - 1] - td * (r1 * 0.55) + o2 * (r1 * 0.80), td, o2); k.ball(Vector3.ZERO, Vector3(r1 * 0.70, r1 * 0.22, r1 * 0.92), 12, 5); k.pop()
## a forearm: the wrist (gloved, r its radius), the glove's cuff with its strap, your sleeve
static func _arm(k: ArtKit, wrist: Array, cuff: Array, sleeve: Array, strap: Vector3, r := 0.028) -> void:
	k.paint(C_GLOVE, 0.0, 0.55, GLOVE)
	BottleArt._limb(k, wrist, r * 0.94, r, 18); BottleArt._limb(k, cuff, r * 1.12, r * 1.13, 18)
	var a: Vector3 = cuff[0]; var b: Vector3 = cuff[cuff.size() - 1]; var mid := (a + b) * 0.5; var ax := (b - a).normalized()
	k.paint(C_GLOVE.lightened(0.06), 0.0, 0.7, GLOVE); BottleArt._along(k, mid, ax); k.cyl(r * 1.16, r * 1.16, 0.011, 20); BottleArt._done(k)
	k.toward(mid + strap * (r * 1.14), strap, ax); k.rbox(Vector3(0.022, 0.013, 0.0032), Vector3.ZERO, 0.0012, 2); k.pop()   # (its velcro tab)
	k.paint(C_SLEEVE, 0.0, 0.95, PLAIN); BottleArt._limb(k, sleeve, r * 1.3, r * 1.45, 18)

const RH_UP := Vector3(0.0, 0.996, -0.09)   # the grip's lean (your right hand's palm leans with it)
## your right hand round the grip (gloved, the fingers bare from their middles): its palm round the grip's right side, its
## back and the left behind (the heel of your hand, the web of your thumb up under the frame, the ball of your thumb), three
## fingers round its front, their tips back along its left side (the first finger and the thumb are their own)
static func right_hand(k: ArtKit) -> void:
	k.paint(C_GLOVE, 0.0, 0.55, GLOVE)
	_band(k, [[Vector3(0.0285, -0.064, -0.032), 0.022, 0.086], [Vector3(0.0300, -0.066, -0.008), 0.026, 0.094], [Vector3(0.0305, -0.066, 0.016), 0.028, 0.100],
		[Vector3(0.0245, -0.060, 0.039), 0.030, 0.110], [Vector3(0.0040, -0.052, 0.0505), 0.032, 0.118], [Vector3(-0.0160, -0.046, 0.042), 0.030, 0.094],
		[Vector3(-0.0270, -0.042, 0.024), 0.028, 0.068], [Vector3(-0.0285, -0.036, 0.008), 0.024, 0.046]], RH_UP)
	var c := Vector3(0.0, 0.0, -0.010)
	_finger(k, [Vector3(0.027, -0.050, -0.034), Vector3(0.022, -0.050, -0.056), Vector3(-0.004, -0.050, -0.066), Vector3(-0.020, -0.050, -0.060), Vector3(-0.028, -0.050, -0.045),
		Vector3(-0.029, -0.050, -0.019)], [0.0110, 0.0107, 0.0103, 0.0100, 0.0097, 0.0090], 0.44, c + Vector3(0, -0.050, 0))
	_finger(k, [Vector3(0.027, -0.0715, -0.031), Vector3(0.022, -0.0715, -0.052), Vector3(-0.004, -0.0715, -0.0625), Vector3(-0.019, -0.0715, -0.0565), Vector3(-0.0275, -0.0715, -0.042),
		Vector3(-0.0285, -0.0715, -0.019)], [0.0105, 0.0102, 0.0098, 0.0095, 0.0092, 0.0086], 0.44, c + Vector3(0, -0.0715, 0))
	_finger(k, [Vector3(0.026, -0.0915, -0.029), Vector3(0.021, -0.0915, -0.047), Vector3(-0.002, -0.0915, -0.057), Vector3(-0.015, -0.0915, -0.052), Vector3(-0.0245, -0.0915, -0.040),
		Vector3(-0.026, -0.0915, -0.022)], [0.0092, 0.0090, 0.0087, 0.0084, 0.0081, 0.0076], 0.44, c + Vector3(0, -0.0915, 0))
## ...its first finger (from its knuckle: its node turns it as the trigger comes back) forward along the frame's right and
## round the trigger's face
static func right_index(k: ArtKit) -> void:
	var pts: Array = []
	for p: Vector3 in [Vector3(0.026, -0.027, -0.036), Vector3(0.021, -0.028, -0.062), Vector3(0.012, -0.029, -0.084), Vector3(0.002, -0.030, -0.100), Vector3(-0.008, -0.031, -0.105),
		Vector3(-0.021, -0.031, -0.095)]: pts.push_back(p - INDEX_AT)
	_finger(k, pts, [0.0103, 0.0100, 0.0096, 0.0093, 0.0090, 0.0084], 0.45, Vector3(-0.005, -0.030, -0.080) - INDEX_AT)
## ...its thumb (from its root in the ball of your thumb: its node turns it up onto the latch) forward along the frame's left
static func right_thumb(k: ArtKit) -> void:
	_finger(k, [Vector3.ZERO, Vector3(-0.007, 0.012, -0.018), Vector3(-0.009, 0.019, -0.046), Vector3(-0.008, 0.019, -0.070)], [0.0135, 0.0125, 0.0117, 0.0105], 0.30,
		Vector3(0.060, 0.010, -0.030))
## ...and its forearm
static func right_arm(k: ArtKit) -> void:
	_arm(k, [Vector3(0.018, -0.070, 0.046), Vector3(0.026, -0.098, 0.090), Vector3(0.032, -0.118, 0.122)], [Vector3(0.032, -0.117, 0.121), Vector3(0.039, -0.131, 0.145)],
		[Vector3(0.039, -0.133, 0.149), Vector3(0.050, -0.195, 0.250), Vector3(0.060, -0.258, 0.344)], Vector3(1.0, 0.2, 0.0).normalized())

## your left hand round the foregrip (in the toy's frame): the back of your hand on its left, the knuckles at its front, the
## four fingers round its front and back along its right, the thumb up its left (bare from its middle); the wrist, cuff and
## sleeve down to the left
static func left_grip(k: ArtKit) -> void:
	k.paint(C_GLOVE, 0.0, 0.55, GLOVE)
	_band(k, [[Vector3(-0.0290, -0.044, -0.2625), 0.023, 0.090], [Vector3(-0.0310, -0.045, -0.2460), 0.027, 0.088], [Vector3(-0.0320, -0.049, -0.2280), 0.032, 0.080],
		[Vector3(-0.0310, -0.061, -0.2070), 0.034, 0.060]], Vector3.UP, 2.6, Vector2(0.8, 0.0))
	var fs := [[-0.012, -0.258, [0.0104, 0.0101, 0.0099, 0.0096, 0.0093, 0.0087]], [-0.034, -0.261, [0.0108, 0.0105, 0.0103, 0.0100, 0.0097, 0.0090]],
		[-0.056, -0.263, [0.0103, 0.0100, 0.0098, 0.0095, 0.0092, 0.0086]], [-0.074, -0.264, [0.0090, 0.0088, 0.0086, 0.0084, 0.0081, 0.0076]]]
	for q: Array in fs:
		var y: float = q[0]; var z: float = q[1]
		_finger(k, [Vector3(-0.027, y, z), Vector3(-0.017, y, -0.2760), Vector3(0.000, y, -0.2785), Vector3(0.0155, y, -0.2725), Vector3(0.0235, y, -0.2585), Vector3(0.0230, y, -0.2410)],
			q[2], 0.42, Vector3(0.0, y, -0.2507))
	_finger(k, [Vector3(-0.0250, -0.032, -0.2260), Vector3(-0.0245, -0.013, -0.2350), Vector3(-0.0240, 0.002, -0.2430), Vector3(-0.0225, 0.0140, -0.2490)], [0.0135, 0.0125, 0.0118, 0.0105],
		0.36, Vector3(0.050, -0.010, -0.2400))
	_arm(k, [Vector3(-0.031, -0.064, -0.205), Vector3(-0.048, -0.090, -0.188), Vector3(-0.062, -0.112, -0.174)], [Vector3(-0.062, -0.112, -0.174), Vector3(-0.074, -0.128, -0.162)],
		[Vector3(-0.074, -0.130, -0.162), Vector3(-0.120, -0.200, -0.116), Vector3(-0.172, -0.270, -0.066)], Vector3(-1.0, 0.1, 0.2).normalized())
## ...pinching a ring by its edge (in its own frame: the pinch at 0, the fingers pointing along -z into the ring, the thumb
## on +y (the ring's back), the first finger on -y, the rest curled; the wrist, cuff and sleeve back along +z)
static func left_pinch(k: ArtKit) -> void:
	k.paint(C_GLOVE, 0.0, 0.55, GLOVE)
	_band(k, [[Vector3(-0.003, -0.045, 0.058), 0.024, 0.084], [Vector3(-0.004, -0.040, 0.080), 0.028, 0.090], [Vector3(-0.006, -0.036, 0.100), 0.032, 0.070],
		[Vector3(-0.008, -0.031, 0.116), 0.034, 0.054]], Vector3.UP, 2.6, Vector2(0.8, 0.0))
	_finger(k, [Vector3(0.003, -0.020, 0.052), Vector3(0.003, -0.019, 0.026), Vector3(0.001, -0.014, 0.008), Vector3(0.0, -0.0100, -0.004)], [0.0102, 0.0097, 0.0092, 0.0086], 0.45,
		Vector3(0.0, 0.030, 0.020))
	_finger(k, [Vector3(0.008, 0.000, 0.074), Vector3(0.011, 0.016, 0.046), Vector3(0.006, 0.0175, 0.020), Vector3(0.0, 0.0125, 0.001)], [0.0135, 0.0125, 0.0115, 0.0102], 0.36,
		Vector3(0.0, -0.030, 0.030))
	for q: Array in [[-0.036, 0.0106], [-0.056, 0.0100], [-0.074, 0.0090]]:
		var y: float = q[0]; var r: float = q[1]
		_finger(k, [Vector3(-0.002, y, 0.058), Vector3(-0.004, y, 0.030), Vector3(-0.022, y - 0.002, 0.024), Vector3(-0.026, y - 0.003, 0.044)], [r, r * 0.95, r * 0.9, r * 0.84], 0.5,
			Vector3(-0.012, y, 0.042))
	_arm(k, [Vector3(-0.008, -0.032, 0.110), Vector3(-0.010, -0.020, 0.150), Vector3(-0.011, -0.006, 0.182)], [Vector3(-0.011, -0.006, 0.182), Vector3(-0.012, 0.000, 0.202)],
		[Vector3(-0.012, -0.002, 0.200), Vector3(-0.017, 0.028, 0.300), Vector3(-0.021, 0.058, 0.410)], Vector3(-1.0, 0.0, 0.0))

# ---------------- the materials ----------------
## the toy's make: gunmetal (speckled, worn bright at its edges), the smoked frame (glossy, the works seen inside it: the
## mainspring, the hammer's strut, the trigger's lever, the hand, the pins), the cylinder (brushed round, worn at its edges,
## sooted toward its front, its chambers' holes deep in its faces, the stops over them), the red ring (sooted round each
## cap as it is struck: used, the shots fired on it), the caps (glossy dark, burst and grey with ash once struck), rubber
## (stippled), the glove's leather, skin (a nail: extra), the sight's orange insert (lit), the muzzle's ports (the flash
## in them: fire), checkering, bright steel brushed along, the rod's knurling; lit by the place's own light with a soft
## studio in its reflections. In your hands: it marks its pixels as the rest of the gun's (MoonShadow.HAND)
const SHADER := """
shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx, shadows_disabled;
%s
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform float env_k = 0.9;
uniform float used = 0.0;
uniform float fire = 0.0;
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
float seg(vec2 p, vec2 a, vec2 b) { vec2 pa = p - a; vec2 ba = b - a; return length(pa - ba * clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0)); }
float sbox(vec2 p, vec2 lo, vec2 hi) { vec2 d = max(lo - p, p - hi); return max(d.x, d.y); }
// a round hole in a flat face: p across the face from its middle, vp how far the eye's ray goes across for each metre it goes
// in, rh its radius: how deep the ray is when it meets the hole's wall
float hole_depth(vec2 p, vec2 vp, float rh) {
	float a = max(dot(vp, vp), 1e-6); float b = dot(p, vp); float c = dot(p, p) - rh * rh;
	return (-b + sqrt(max(b * b - a * c, 0.0))) / a;
}
// the works inside the frame, side-on (the toy's z, y): how far from the nearest part (its shade in sh: 0 a pin, 1 a spring's coil)
float works(vec2 p, out float sh) {
	float d = seg(p, vec2(0.004, -0.030), vec2(-0.006, 0.030)) - 0.0030; sh = 0.6;
	float c = seg(p, vec2(-0.0161, 0.0575), vec2(-0.004, 0.026)) - 0.0017; if (c < d) { d = c; sh = 0.45; }
	c = seg(p, vec2(-0.0851, -0.0055), vec2(-0.042, 0.012)) - 0.0024; if (c < d) { d = c; sh = 0.5; }
	c = seg(p, vec2(-0.074, 0.030), vec2(-0.058, 0.012)) - 0.0018; if (c < d) { d = c; sh = 0.4; }
	c = sbox(p, vec2(-0.052, 0.018), vec2(-0.030, 0.030)); if (c < d) { d = c; sh = 0.35; }
	c = seg(p, vec2(-0.034, 0.004), vec2(-0.022, -0.004)) - 0.0028; if (c < d) { d = c; sh = 1.0; }
	for (int i = 0; i < 5; i++) {
		vec2 pin = i == 0 ? vec2(-0.0161, 0.0575) : i == 1 ? vec2(-0.0851, -0.0055) : i == 2 ? vec2(-0.058, 0.012) : i == 3 ? vec2(-0.042, 0.012) : vec2(-0.004, 0.026);
		c = length(p - pin) - 0.0023; if (c < d) { d = c; sh = 0.0; }
	}
	return d;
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
	if (pat == 1 || pat == 10 || pat == 13) {   // gunmetal: speckled, blotched, worn bright at its edges (the muzzle's ports, the rod's knurling in it)
		float bl = nz.b - 0.5; float sp = tri(opos * 160.0, onrm).r;
		base *= (1.0 + bl * 0.25 * near_k) * (0.9 + 0.2 * sp * near_k);
		float wear = clamp(edge * (0.5 + nz.g * 0.8) + extra, 0.0, 1.0);
		base = mix(base, vec3(0.40, 0.41, 0.43), wear * 0.55);
		metal = mix(metal, 0.95, wear * 0.6);
		rough = clamp(rough + bl * 0.12 - wear * 0.1 + (sp - 0.5) * 0.08, 0.08, 1.0);
		if (pat == 10) {   // the muzzle device: six ports round it (the flash in them as it fires), sooted at its mouth
			vec2 q = opos.xy - vec2(0.0, 0.064); float rr = length(q); float ang = atan(q.y, q.x);
			float u = ang / 1.0472 - 0.5; float du = (u - round(u)) * 1.0472 * rr;
			float sd = max(abs(du) - 0.0026, abs(opos.z + 0.32292) - 0.0065); float sa = max(fwidth(sd), 0.00006);
			float slot = (1.0 - smoothstep(-sa, sa, sd)) * step(0.0114, rr);
			base = mix(base, vec3(0.012), slot); metal = mix(metal, 0.0, slot); rough = mix(rough, 1.0, slot);
			glow += slot * fire * vec3(1.0, 0.62, 0.28) * 3.0;
			float mouth = smoothstep(-0.3355, -0.3390, opos.z) * (1.0 - step(0.0125, rr) * 0.5);
			base *= 1.0 - 0.55 * mouth; rough = mix(rough, 0.8, mouth * 0.6);
		} else if (pat == 13) {   // the rod's head: knurled in rings
			float kn = abs(fract(opos.z / 0.0009) - 0.5);
			float side = 1.0 - smoothstep(0.4, 0.7, abs(onrm.z));
			base *= mix(1.0, 0.45 + 0.9 * smoothstep(0.08, 0.3, kn), side * near_k);
		}
	} else if (pat == 2) {   // the smoked frame: glossy, dark, its works seen in it on its sides
		vec3 vd = normalize(ovd);
		float side = smoothstep(0.6, 0.9, abs(onrm.x));
		float cv = max(-dot(vd, onrm), 0.25);
		vec3 pin = opos + vd * (0.0045 / cv);
		float sh; float wd = works(pin.zy, sh); float wa = max(fwidth(wd), 0.0001);
		float wm = (1.0 - smoothstep(-wa, wa, wd)) * side;
		float coil = sh > 0.9 ? 0.55 + 0.45 * step(0.5, fract((pin.z - pin.y) / 0.0018)) : 1.0;
		vec3 wc = lin(vec3(0.30, 0.30, 0.31)) * (0.55 + 0.6 * sh) * coil * (0.8 + 0.4 * tri(pin * 90.0, onrm).r);
		float depth = 1.0 - smoothstep(0.0, 0.0035, -wd) * 0.3;
		base *= 0.9 + 0.2 * nz.b;
		base = mix(base, wc, wm * 0.8 * depth);
		base = mix(base, base * 1.4, edge * 0.4);
		metal = mix(metal, 0.4, wm * 0.5); rough = clamp(rough + (fz.b - 0.5) * 0.06, 0.08, 1.0);
	} else if (pat == 3) {   // the cylinder (in its own frame): brushed round, the stops, the chambers' holes, soot toward its front
		float ang = atan(opos.y, opos.x); float rr = length(opos.xy);
		float brs = texture(noise_tex, vec2(opos.z * 300.0, ang * 0.5)).r;
		base *= 1.0 + (brs - 0.5) * 0.3 * near_k; rough = clamp(rough + (brs - 0.5) * 0.12, 0.08, 1.0);
		float u = (ang - 1.5708) / 0.785398; float k8 = round(u); float ca = 1.5708 + k8 * 0.785398;
		if (abs(onrm.z) < 0.5) {
			float da = (u - k8) * 0.785398 * 0.0322;
			float sd = max(abs(da) - 0.0019, abs(opos.z + 0.0904) - 0.0053); float sa = max(fwidth(sd), 0.00006);
			float st = 1.0 - smoothstep(-sa, sa, sd);
			base = mix(base, vec3(0.012), st * 0.92); rough = mix(rough, 0.8, st); metal = mix(metal, 0.3, st);
			float so = smoothstep(-0.136, -0.1481, opos.z);
			base *= 1.0 - so * 0.45 * (0.6 + 0.4 * nz.g);
		} else {
			vec3 vd = normalize(ovd); float cv = max(abs(dot(vd, onrm)), 0.12);
			vec2 q = opos.xy - vec2(cos(ca), sin(ca)) * 0.019;
			float rh = onrm.z < 0.0 ? 0.0062 : 0.0052;
			float hd = length(q); float ha = max(fwidth(hd), 0.00006);
			float inside = 1.0 - smoothstep(rh - ha, rh + ha, hd);
			float t = hole_depth(q, vd.xy / cv, rh);
			vec3 wall = base * 0.5 * exp(-t / 0.005) * (onrm.z < 0.0 ? 0.6 : 1.0);
			base = mix(base, wall, inside); metal = mix(metal, 0.4, inside); rough = mix(rough, 0.75, inside);
			float rim = (1.0 - smoothstep(rh + 0.0002, rh + 0.0009, hd)) * (1.0 - inside);
			base = mix(base, base * 1.7 + vec3(0.04), rim * 0.55);
			if (onrm.z < 0.0) base *= 1.0 - 0.35 * smoothstep(0.012, 0.0, hd - rh) * (1.0 - inside);   // (soot round each mouth)
		}
		base = mix(base, vec3(0.45, 0.46, 0.48), edge * 0.5);
	} else if (pat == 4) {   // the red ring: glossy plastic, sooted round each cap as it is struck (more each time round)
		base *= 0.92 + 0.16 * fz.b * near_k;
		float ang = atan(opos.y, opos.x); float u = (ang - 1.5708) / 0.785398; float kr = round(u); float k8 = mod(kr, 8.0);
		float fc = used > k8 ? floor((used - 1.0 - k8) / 8.0) + 1.0 : 0.0;
		float dc = length(opos.xy - vec2(cos(1.5708 + kr * 0.785398), sin(1.5708 + kr * 0.785398)) * 0.019);
		float sooty = min(fc, 5.0) / 5.0 * (1.0 - smoothstep(0.0042, 0.0085, dc + (nz.r - 0.5) * 0.003)) * step(0.5, onrm.z);
		base = mix(base, lin(vec3(0.09, 0.06, 0.05)), sooty * 0.75); rough = mix(rough, 0.85, sooty);
		base = mix(base, base * 1.5, edge * 0.5);
	} else if (pat == 5) {   // a cap (which: UV2.y): glossy dark; once struck burst at its top, grey ash round a black crater
		float kc = floor(UV2.y + 0.5); float fc = used > kc ? floor((used - 1.0 - kc) / 8.0) + 1.0 : 0.0;
		float cr = length(opos.xy - vec2(cos(1.5708 + kc * 0.785398), sin(1.5708 + kc * 0.785398)) * 0.019) / 0.004;
		if (fc > 0.0) {
			float crater = 1.0 - smoothstep(0.3, 0.55 + 0.05 * fc, cr + (nz.g - 0.5) * 0.2);
			vec3 ash = lin(vec3(0.44, 0.42, 0.40)) * (0.65 + 0.5 * tri(opos * 400.0, onrm).r);
			base = mix(ash, vec3(0.008), crater); rough = 0.85; metal = 0.0;
		} else base *= 0.9 + 0.2 * fz.b;
	} else if (pat == 6 || pat == 11) {   // rubber, stippled; checkering (little diamonds, side-on)
		if (pat == 6) {
			float st = tri(opos * 260.0, onrm).r;
			base *= (0.85 + 0.3 * fz.b * near_k) * (1.0 + (st - 0.5) * 0.7 * near_k); rough = clamp(rough + (st - 0.5) * 0.25, 0.3, 1.0);
		} else {
			vec2 q = opos.zy / 0.0015;
			float g1 = abs(fract((q.x + q.y) * 0.5) - 0.5); float g2 = abs(fract((q.x - q.y) * 0.5) - 0.5);
			float groove = 1.0 - smoothstep(0.06, 0.14, min(g1, g2));
			float face = step(g1, g2);
			base *= mix(mix(0.85, 1.25, face), 0.35, groove * near_k); rough = clamp(rough + groove * 0.15, 0.2, 1.0);
		}
		base = mix(base, base * 1.8, edge * 0.5);
	} else if (pat == 7) {   // the glove's leather
		base *= 0.85 + 0.3 * fz.b * near_k; rough = clamp(rough + (fz.b - 0.5) * 0.3, 0.05, 1.0);
		base = mix(base, base * 2.2, edge * 0.6);
	} else if (pat == 8) {   // skin (a nail: extra)
		base *= 0.92 + 0.14 * nz.b + 0.06 * fz.g * near_k;
		base = mix(base, base * vec3(1.08, 0.9, 0.88), smoothstep(0.55, 0.8, nz.r) * 0.45);
		if (extra > 0.5) { rough = 0.26; base *= 1.04; }
		extra = 0.0;
	} else if (pat == 9) {   // the sight's orange insert: lit from within
		glow += base * 0.55;
	} else if (pat == 12) {   // bright steel brushed along it
		float ang = atan(opos.y - 0.064, opos.x);
		float brs = texture(noise_tex, vec2(ang * 40.0, opos.z * 6.0)).r;
		base *= 1.0 + (brs - 0.5) * 0.35 * near_k; rough = clamp(rough + (brs - 0.5) * 0.14, 0.05, 1.0);
		base = mix(base, base * 1.25, edge * 0.5);
	}
	ALBEDO = albedo_of(base); METALLIC = metal; ROUGHNESS = rough;
	vec3 n = NORMAL; vec3 v = VIEW; float nv = clamp(dot(n, v), 0.0, 1.0);
	vec3 f0 = max(mix(vec3(0.04), base, metal), vec3(0.06));
	vec3 F = f0 + (max(vec3(1.0 - rough), f0) - f0) * pow(1.0 - nv, 5.0);
	EMISSION = albedo_of(studio(reflect(-v, n), rough) * F * env_k * (1.0 - rough * 0.55) + glow);
}
"""
static var _sh: Shader = null
## the toy's material (each its own: the ring's caps struck, the flash in the ports)
static func mat() -> ShaderMaterial:
	if _sh == null: _sh = Shader.new(); _sh.code = SHADER % ["stencil_mode write, compare_always, %d;" % MoonShadow.HAND, Gfx.ALBEDO_GLSL]
	var m := ShaderMaterial.new(); m.shader = _sh; m.set_shader_parameter("noise_tex", RaceArt.noise_tex()); m.set_shader_parameter("env_k", 0.9)
	return m

## the shroud: smoked see-through plastic (what is behind it seen darker), the room's light in it at its edges, scuffed; its
## top strip's windows open; the flash seen in it as it fires
const SHROUD := """
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, unshaded, fog_disabled, shadows_disabled;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform float fire = 0.0;
varying vec3 opos; varying vec3 onrm;
%s
const vec3 S_TOP = vec3(0.74, 0.71, 0.66); const vec3 S_MID = vec3(0.27, 0.25, 0.23); const vec3 S_BOT = vec3(0.05, 0.045, 0.04);
vec3 sky(vec3 d) { return d.y >= 0.0 ? mix(S_MID, S_TOP, pow(d.y, 0.7)) : mix(S_MID, S_BOT, pow(-d.y, 0.5)); }
void vertex() { opos = VERTEX; onrm = NORMAL; }
void fragment() {
	if (abs(onrm.x) > 0.5 && opos.y > 0.0800 && opos.y < 0.0868 && ((opos.z > -0.2751 && opos.z < -0.2401) || (opos.z > -0.2231 && opos.z < -0.1849))) discard;
	vec3 n = FRONT_FACING ? NORMAL : -NORMAL;
	float fr = 0.04 + 0.96 * pow(1.0 - abs(dot(n, VIEW)), 4.0);
	vec3 r = reflect(-VIEW, n);
	vec3 s = sky(r) + vec3(1.5) * smoothstep(0.86, 0.97, dot(r, normalize(vec3(0.45, 0.75, 0.3)))) + vec3(0.8) * smoothstep(0.92, 0.99, dot(r, normalize(vec3(-0.5, 0.6, -0.4))));
	float sc = texture(noise_tex, vec2(opos.z * 40.0, (opos.x + opos.y) * 3.0)).r;
	vec3 c = mix(vec3(0.085, 0.072, 0.062), s, fr); float a = 0.40 + fr * 0.5 + smoothstep(0.78, 0.95, sc) * 0.12;
	float fl = fire * exp(-pow((opos.z + 0.30) / 0.05, 2.0));
	c += vec3(1.0, 0.62, 0.28) * fl * 1.2; a = max(a, fl * 0.5);
	ALBEDO = albedo_of(c); ALPHA = clamp(a, 0.0, 1.0);
}
"""
static var _shroud_sh: Shader = null
static func shroud_mat() -> ShaderMaterial:
	if _shroud_sh == null: _shroud_sh = Shader.new(); _shroud_sh.code = SHROUD % Gfx.ALBEDO_GLSL
	var m := ShaderMaterial.new(); m.shader = _shroud_sh; m.set_shader_parameter("noise_tex", RaceArt.noise_tex())
	return m

## the shimmer over the hot barrel: what is behind a soft oval moved a little by a slow rising ripple. What the screen
## showed there is read; what it shows moved is laid over it as the difference, added where it is brighter (blend_add) and
## taken away where it is darker (the second, blend_sub), so whatever else is laid there after (the smoke) stays. On the
## compatibility renderer the screen and the blending are in shown colours (taken back through the tone mapping, as the
## stage's own: Gfx.set_view_globals); on Forward+ in the scene's own
const HAZE := """
shader_type spatial;
render_mode %s, depth_draw_never, cull_disabled, unshaded, fog_disabled, shadows_disabled;
uniform sampler2D scr : hint_screen_texture, filter_linear_mipmap;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform float amt = 0.0;
uniform float sgn = 1.0;
global uniform float yard_exposure;
global uniform float yard_tone_k;
%s
const mat3 HZ_RRT_INV = mat3(vec3(0.980411651, -0.375432043, -0.0494240521), vec3(-0.08168214, 0.644584173, -0.0073464776), vec3(-0.0201871278, -0.090242465, 0.665985148));
const mat3 HZ_ODT_INV = mat3(vec3(0.643038249, 0.311186752, 0.0457754574), vec3(0.0592686904, 0.931436487, 0.00929491568), vec3(0.00596190125, 0.0639290157, 0.930118384));
vec3 unshow_k(vec3 s) {
	s = clamp(s, 0.0, 1.0);
	vec3 t = clamp(mix(s / 12.92, pow((s + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), s)) / yard_tone_k * HZ_ODT_INV, 0.0, 1.0);
	vec3 a = 0.983729 * t - 1.0, b = 0.432951 * t - 0.0245786, c = 0.238081 * t + 0.000090537;
	return max(((-b - sqrt(max(b * b - 4.0 * a * c, vec3(0.0)))) / (2.0 * a)) * HZ_RRT_INV, vec3(0.0)) / yard_exposure;
}
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	MODELVIEW_NORMAL_MATRIX = mat3(MODELVIEW_MATRIX);
}
void fragment() {
	vec2 e = UV * 2.0 - 1.0;
	float m = (1.0 - smoothstep(0.35, 1.0, length(e * vec2(1.0, 1.15)))) * smoothstep(1.0, 0.55, e.y);
	vec2 w = vec2(texture(noise_tex, UV * vec2(1.6, 1.0) + vec2(0.0, TIME * 0.55)).r, texture(noise_tex, UV * vec2(1.3, 0.9) + vec2(0.37, TIME * 0.42)).g) - 0.5;
	vec2 off = w * amt * m * 0.010;
	vec3 a = texture(scr, SCREEN_UV).rgb; vec3 b = texture(scr, SCREEN_UV + off).rgb;
	vec3 d = max((b - a) * sgn, vec3(0.0));
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	ALBEDO = albedo_of(unshow_k(d));
#else
	ALBEDO = d;
#endif
	ALPHA = 1.0;
}
"""
static var _haze_sh := {}
static func haze_mat(sub: bool) -> ShaderMaterial:
	if not _haze_sh.has(sub): var sh := Shader.new(); sh.code = HAZE % ["blend_sub" if sub else "blend_add", Gfx.ALBEDO_GLSL]; _haze_sh[sub] = sh
	var m := ShaderMaterial.new(); m.shader = _haze_sh[sub]; m.set_shader_parameter("noise_tex", RaceArt.noise_tex()); m.set_shader_parameter("sgn", -1.0 if sub else 1.0)
	return m
static var _haze_q: ArrayMesh = null
static func _haze_quad() -> ArrayMesh:
	if _haze_q == null: _haze_q = MuzzleFlash._cards([[Vector3(-0.10, -0.07, 0), Vector3(0.10, -0.07, 0), Vector3(0.10, 0.07, 0), Vector3(-0.10, 0.07, 0)]])
	return _haze_q

# ---------------- the toy ----------------
## the toy in your hands: its parts as nodes the motion moves (pose), loaded, aimed
static func build() -> Node3D:
	var g := Node3D.new(); var art := mat(); g.set_meta("mat", art)
	BottleArt._mi(g, "cg_front", front, art, "front"); BottleArt._mi(g, "cg_frame", frame, art, "frame")
	var sh := shroud_mat(); g.set_meta("shroud_mat", sh); BottleArt._mi(g, "cg_shroud", shroud, sh, "shroud")
	var C := Node3D.new(); C.name = "crane"; C.position = PIVOT; g.add_child(C); BottleArt._mi(C, "cg_crane", crane, art, "arm")
	var Y := Node3D.new(); Y.name = "cyl"; Y.position = CYL_AT; C.add_child(Y)
	BottleArt._mi(Y, "cg_cyl", cylinder, art, "body"); BottleArt._mi(Y, "cg_ring", ring, art, "ring").position = Vector3(0, 0, RING_Z)
	BottleArt._mi(g, "cg_hammer", hammer, art, "hammer").position = HAMMER_AT; BottleArt._mi(g, "cg_trigger", trigger, art, "trigger").position = TRIGGER_AT
	BottleArt._mi(g, "cg_latch", latch, art, "latch")
	BottleArt._mi(g, "cg_rhand", right_hand, art, "rhand"); BottleArt._mi(g, "cg_rarm", right_arm, art, "rarm")
	BottleArt._mi(g, "cg_rindex", right_index, art, "rindex").position = INDEX_AT; BottleArt._mi(g, "cg_rthumb", right_thumb, art, "rthumb").position = THUMB_AT
	var H := Node3D.new(); H.name = "lhand"; g.add_child(H)
	BottleArt._mi(H, "cg_lgrip", left_grip, art, "grip"); BottleArt._mi(H, "cg_lpinch", left_pinch, art, "pinch").set_meta("no_clear", true)
	for nm: String in ["spent", "fresh"]:   # the burnt ring flicked off, the next one brought (each its own material: its caps)
		var m := mat(); g.set_meta(nm + "_mat", m); var mi := BottleArt._mi(g, "cg_ring", ring, m, nm); mi.visible = false; mi.set_meta("no_clear", true)
	var sp := MeshInstance3D.new(); sp.name = "sparks"; sp.mesh = ArrayMesh.new(); sp.material_override = BottleArt._spark_mat(); sp.visible = false; sp.set_meta("no_clear", true)
	sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; sp.custom_aabb = AABB(Vector3(-4, -4, -6), Vector3(8, 8, 8)); g.add_child(sp)
	BottleArt._flash(g, "star0", MuzzleFlash._star_tex(6)); BottleArt._flash(g, "star1", MuzzleFlash._star_tex(8)); BottleArt._flash(g, "core", MuzzleFlash._core_tex())
	BottleArt._flash(g, "tongue", MuzzleFlash._tongue_tex(1), false, MuzzleFlash._cone_mesh())
	BottleArt._flash(g, "gap", MuzzleFlash._core_tex()); BottleArt._flash(g, "gap2", MuzzleFlash._core_tex())
	var hz := Node3D.new(); hz.name = "haze"; hz.visible = false; hz.set_meta("no_clear", true); g.add_child(hz)
	for sub: bool in [false, true]:
		var mi := MeshInstance3D.new(); mi.name = "haze_sub" if sub else "haze_add"; mi.mesh = _haze_quad(); mi.material_override = haze_mat(sub)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.set_meta("no_clear", true); mi.extra_cull_margin = 0.3; hz.add_child(mi)
	pose(g, -1.0, 40.0, 40.0, 9.0)
	return g

## 0 before a, 1 after b, eased between
static func _k(f: float, a: float, b: float) -> float: return BottleArt._ease((f - a) / (b - a))
const ELBOW := Vector3(-0.34, -0.50, 0.08)          # your left elbow: low on the left, a little behind the grip
const FG := Vector3(-0.022, -0.030, -0.250)         # your left hand's hold on the foregrip (it turns about there as it lets go)
const AWAY := Vector3(-0.08, -0.24, 0.12); const AWAY_ROT := Vector3(0.6, 0.5, 0.6)   # ...where it goes, and how it turns
const LOW := Vector3(-0.15, -0.25, 0.05)            # your pinching hand low on the left, out of sight (where the next ring comes from)
## your left hand letting go of the foregrip (u 0: on it, 1: gone down out of the way), turning about its hold
static func _let_go(u: float) -> Transform3D:
	var b := Basis.from_euler(AWAY_ROT * u); return Transform3D(b, FG - b * FG + AWAY * u)
## the ring's place on the cylinder (the crane swung out a_c, the cylinder turned a_y)
static func _seat(a_c: float, a_y: float) -> Transform3D:
	return Transform3D(Basis(Vector3.BACK, a_c), PIVOT) * Transform3D(Basis(Vector3.BACK, a_y), CYL_AT) * Transform3D(Basis.IDENTITY, Vector3(0, 0, RING_Z))
## your left hand pinching a ring (at ring_xf) by its edge nearest your elbow: the thumb on its back, the first finger on
## its front, the arm off toward the elbow
static func _hold(ring_xf: Transform3D) -> Transform3D:
	var y := ring_xf.basis.z.normalized(); var c := ring_xf.origin + y * (RING_T * 0.5)
	var e := ELBOW - c; var u := (e - y * e.dot(y)).normalized(); var x := y.cross(u)
	return Transform3D(Basis(x, y, u), c + u * (RING_OUT - 0.005))
## the crane's turn as a reload goes (0 shut): swung out as the gun turns, shut by the snap
static func crane_angle(f: float) -> float:
	if f < 0.0: return 0.0
	return CRANE_OPEN * _k(f, R_SWING.x, R_SWING.y) * (1.0 - _k(f, R_SNAP.x, R_SNAP.y))
## the cylinder's turn: a step on as each cap is struck (used: struck so far on this ring; s since the last), turned back to
## its first chamber during a reload
static func cyl_angle(f: float, used: float, s: float) -> float:
	var step := TAU / 8.0
	if used <= 0.0: return 0.0
	if f < 0.0: return -step * (used - 1.0 + (BottleArt._ease((s - 0.008) / 0.024) if s < 0.2 else 1.0))
	return wrapf(-step * used, -PI, PI) * (1.0 - _k(f, R_TURN.x, R_TURN.y))
## the next ring as it is brought (f): up from below in your fingers, turned to fit the star, pressed on
static func fresh_xf(f: float) -> Transform3D:
	var seat := _seat(CRANE_OPEN, 0.0)
	var near := seat * Transform3D(Basis(Vector3.BACK, 0.35), Vector3(0, 0, 0.02))
	if f < R_ALIGN.x:
		var low := Transform3D(Basis.IDENTITY, LOW - _hold(seat).origin) * seat
		return low.interpolate_with(near, _k(f, R_BRING.x, R_BRING.y))
	return seat * Transform3D(Basis(Vector3.BACK, 0.35 * (1.0 - _k(f, R_ALIGN.x, R_ALIGN.y))), Vector3(0, 0, 0.02 * (1.0 - _k(f, R_PRESS.x, R_PRESS.y))))
## the burnt ring as it flies off (t seconds after the flick, from its seat)
static func spent_xf(seat: Transform3D, t: float) -> Transform3D:
	return Transform3D(seat.basis * Basis(Vector3(0.6, 0.3, 0.75).normalized(), t * 25.0), seat.origin + FLY * t + Vector3(0, -0.5 * FLY_G * t * t, 0))
## your left hand as a reload goes (f): ["grip" or "pinch", its place]: on the foregrip, letting go; up to the ring, the
## flick; down for the next and up with it, turning it and pressing it on; down, and back onto the foregrip
static func left_hand(f: float, spent_seat: Transform3D) -> Array:
	if f < R_LET.x or f >= R_BACK.y: return ["grip", Transform3D.IDENTITY]
	if f < R_LET.y: return ["grip", _let_go(_k(f, R_LET.x, R_LET.y))]
	if f >= R_BACK.x: return ["grip", _let_go(1.0 - _k(f, R_BACK.x, R_BACK.y))]
	var at := _hold(spent_seat); var low := Transform3D(at.basis, LOW)
	var flick := Transform3D(at.basis * Basis(Vector3.RIGHT, -0.5), at.origin + Vector3(-0.03, 0.012, 0.02))
	if f < R_UP.y: return ["pinch", low.interpolate_with(at, _k(f, R_UP.x, R_UP.y))]
	if f < R_FLICK.y: return ["pinch", at.interpolate_with(flick, _k(f, R_FLICK.x, R_FLICK.x + 0.03))]
	if f < R_BRING.x: return ["pinch", flick.interpolate_with(low, _k(f, R_FLICK.y, R_BRING.x))]
	var seat := _seat(CRANE_OPEN, 0.0); var hl := seat.affine_inverse() * _hold(seat)
	if f < R_ON: return ["pinch", fresh_xf(f) * hl]
	var done := seat * hl
	return ["pinch", done.interpolate_with(Transform3D(done.basis, LOW), _k(f, R_DOWN.x, R_DOWN.y))]

## the sparks as a cap goes off: [birth, life, start, velocity, gravity, drag, width, hot colour, cool colour] (three sets,
## a shot each in turn): a spray out of the gap on each side of the barrel's end (bits of the red ring with them), a few
## out of the muzzle
static var _shot_sparks: Array = []
static func shot_sparks(v: int) -> Array:
	if _shot_sparks.is_empty():
		for vv in 3:
			var r := RandomNumberGenerator.new(); r.seed = 1480 + vv; var list: Array = []
			var hot := Color(1.0, 0.92, 0.6); var cool := Color(1.0, 0.45, 0.1)
			for i in 16:
				var sx := -1.0 if i < 10 else 1.0
				var d := Vector3(sx, r.randf_range(-0.6, 0.9), r.randf_range(-0.5, 0.35)).normalized()
				list.push_back([r.randf_range(0.0, 0.006), r.randf_range(0.03, 0.16), Vector3(GAP.x if sx < 0.0 else -GAP.x, GAP.y + r.randf_range(-0.004, 0.004), GAP.z),
					d * r.randf_range(0.7, 2.2), 3.0, 4.0, 0.0016, hot, cool])
			for i in 4:
				var d := Vector3(-1.0, r.randf_range(-0.2, 0.8), r.randf_range(-0.3, 0.3)).normalized()
				list.push_back([r.randf_range(0.0, 0.01), r.randf_range(0.08, 0.2), GAP, d * r.randf_range(0.4, 1.0), 5.0, 2.0, 0.0024, Color(1.0, 0.35, 0.25), Color(0.6, 0.04, 0.04)])
			for i in 8:
				var d := (Vector3.FORWARD + Vector3(r.randf_range(-1, 1), r.randf_range(-1, 1), 0.0) * 0.35).normalized()
				list.push_back([r.randf_range(0.0, 0.008), r.randf_range(0.04, 0.2), EXIT, d * r.randf_range(2.0, 5.0), 2.0, 4.0, 0.0022, hot, cool])
			_shot_sparks.push_back(list)
	return _shot_sparks[v % 3]

## how it looks now: f how far a reload has got (-1: not reloading), mag the shots left of max_mag on the ring in the cylinder,
## s the seconds since the last shot (it goes on counting through a reload). Returns what it shows, for the checks and for
## main (its light): {hammer, trigger (their turns), crane (its turn), cyl (the cylinder's), index (the cap under the
## hammer), used (struck on the ring in the cylinder), flash (the shot's fire), sparks (in flight), ring (the ring on the
## cylinder), spent (the burnt one flying), fresh (the next in your fingers), hand (your left: "grip" or "pinch"), haze (the
## shimmer, 0..1), latch (pushed, 0..1), light and light_at (the flash's light: how bright, where)}
static func pose(g: Node3D, f: float, mag: float, max_mag: float, s: float) -> Dictionary:
	var art: ShaderMaterial = g.get_meta("mat")
	var used := clampf(max_mag - mag, 0.0, max_mag)
	var ps: float = g.get_meta("s_prev", 9.0); var haze: float = g.get_meta("haze", 0.0)   # the shimmer builds as it fires, dies down after
	if s < ps and f < 0.0: haze = minf(1.0, haze + 0.06)
	elif s > ps: haze = maxf(0.0, haze - (s - ps) / 2.0)
	g.set_meta("s_prev", s); g.set_meta("haze", haze); g.set_meta("reload_f", f); g.set_meta("used", used)
	var firing := f < 0.0 and s < 0.03 and used > 0.0
	# the hammer: cocked back after each shot and falling as the next goes; the trigger held while it fires; your finger on it
	var ham := HAMMER_COCK * BottleArt._ease((s - 0.006) / 0.02) * (1.0 - BottleArt._ease((s - 0.040) / 0.006)) if f < 0.0 and s < 0.2 and used > 0.0 else 0.0
	(g.get_node("hammer") as Node3D).rotation.x = ham
	var trig := TRIGGER_PULL * (1.0 - BottleArt._ease((s - 0.06) / 0.05)) if f < 0.0 and used > 0.0 else 0.0
	(g.get_node("trigger") as Node3D).rotation.x = trig
	(g.get_node("rindex") as Node3D).basis = Basis(Vector3.UP, -0.14 * trig)
	# the latch and your thumb on it; the crane and the cylinder
	var th := _k(f, 0.0, R_LATCH.x) * (1.0 - _k(f, 0.08, 0.16)) if f >= 0.0 else 0.0
	var la := _k(f, R_LATCH.x, R_LATCH.y) * (1.0 - _k(f, 0.06, 0.12)) if f >= 0.0 else 0.0
	(g.get_node("latch") as Node3D).position.z = -LATCH_PUSH * la
	var T: Node3D = g.get_node("rthumb"); T.rotation.x = THUMB_UP * th; T.position = THUMB_AT + Vector3(0, THUMB_LIFT * th, -LATCH_PUSH * la)
	var ca := crane_angle(f); (g.get_node("crane") as Node3D).rotation.z = ca
	var ya := cyl_angle(f, used, s); (g.get_node("crane/cyl") as Node3D).rotation.z = ya
	var idx := posmod(roundi(-ya / (TAU / 8.0)), 8)
	# the rings: the one on the cylinder (the burnt one till it is flicked off, the next once it is on), the burnt one flying,
	# the next in your fingers
	var on_cyl := f < 0.0 or f < R_OFF or f >= R_ON
	(g.get_node("crane/cyl/ring") as Node3D).visible = on_cyl
	art.set_shader_parameter("used", 0.0 if f >= R_ON else used)
	var seat_off := _seat(CRANE_OPEN, cyl_angle(R_OFF, used, s))
	var ft := (f - R_OFF) * RELOAD
	var SP: MeshInstance3D = g.get_node("spent"); SP.visible = f >= R_OFF and ft < FLY_T
	if SP.visible: SP.transform = spent_xf(seat_off, ft); (g.get_meta("spent_mat") as ShaderMaterial).set_shader_parameter("used", used); g.set_meta("spent_at", SP.position)
	var FR: MeshInstance3D = g.get_node("fresh"); FR.visible = f >= R_BRING.x and f < R_ON
	if FR.visible: FR.transform = fresh_xf(f); (g.get_meta("fresh_mat") as ShaderMaterial).set_shader_parameter("used", 0.0)
	# your left hand
	var hd := left_hand(f, seat_off) if f >= 0.0 else ["grip", Transform3D.IDENTITY]
	var H: Node3D = g.get_node("lhand"); H.transform = hd[1]
	(H.get_node("grip") as Node3D).visible = hd[0] == "grip"; (H.get_node("pinch") as Node3D).visible = hd[0] == "pinch"
	# the shot: a star of fire out of the muzzle (one of two, a shot each), its white middle, the tongue along it, the
	# flash out of the gap each side; the sparks; the flash in the ports and seen in the shroud
	var k := 1.0 - clampf(s / 0.03, 0.0, 1.0); var v := int(used) % 2; var fl := 0.85 + 0.15 * sin(s * 300.0 + used * 2.3)
	BottleArt._show(g, "star0", firing and v == 0, EXIT + Vector3(0, 0, -0.035), 0.16 * k * fl, Color(1.0, 0.8, 0.55, 0.95))
	BottleArt._show(g, "star1", firing and v == 1, EXIT + Vector3(0, 0, -0.035), 0.15 * k * fl, Color(1.0, 0.8, 0.55, 0.95))
	BottleArt._show(g, "core", firing, EXIT + Vector3(0, 0, -0.02), 0.07 * k, Color(1.0, 0.95, 0.85, 0.9))
	var tg: MeshInstance3D = g.get_node("tongue"); tg.visible = firing
	if firing: tg.position = EXIT; tg.rotation.z = used * 1.1; tg.scale = Vector3(0.6, 0.6, 1.1 * fl) * k; Gfx.tint(tg.material_override, Color(1.0, 0.7, 0.4, 0.85))
	BottleArt._show(g, "gap", firing, GAP + Vector3(-0.006, 0, 0), 0.05 * k, Color(1.0, 0.75, 0.45, 0.8))
	BottleArt._show(g, "gap2", firing, Vector3(-GAP.x + 0.006, GAP.y, GAP.z), 0.035 * k, Color(1.0, 0.75, 0.45, 0.6))
	var nsp := BottleArt._draw_sparks(g.get_node("sparks"), s, f < 0.0 and used > 0.0 and s < 0.25, shot_sparks(int(used)))
	art.set_shader_parameter("fire", k if firing else 0.0); (g.get_meta("shroud_mat") as ShaderMaterial).set_shader_parameter("fire", k if firing else 0.0)
	# the shimmer over the barrel
	var hz: Node3D = g.get_node("haze"); hz.visible = haze > 0.02
	if hz.visible:
		hz.position = Vector3(0.0, BORE_Y + 0.05, -0.29)
		for nm: String in ["haze_add", "haze_sub"]: ((hz.get_node(nm) as MeshInstance3D).material_override as ShaderMaterial).set_shader_parameter("amt", haze)
	var light := 1.6 * k * fl if firing else 0.0
	return {"hammer": ham, "trigger": trig, "crane": ca, "cyl": ya, "index": idx, "used": used, "flash": firing, "sparks": nsp, "ring": on_cyl, "spent": SP.visible,
		"fresh": FR.visible, "hand": hd[0], "haze": haze, "latch": la, "light": light, "light_at": EXIT + Vector3(0.0, 0.01, -0.05)}

## how the gun turns in your right hand as it reloads (main adds it to the gun's place): [its turn up, its roll, up, across]:
## turned on your wrist so the cylinder swings out (and you see it), the snap that shuts it
static func tip(f: float) -> Vector4:
	if f < 0.0: return Vector4.ZERO
	var hold := _k(f, 0.02, 0.16) * (1.0 - _k(f, 0.80, 0.90)); var snap := sin(clampf((f - 0.80) / 0.10, 0.0, 1.0) * PI)
	return Vector4(0.20 * hold + 0.05 * snap, 0.30 * hold - 0.30 * snap, 0.02 * hold, -0.05 * hold)

## the times of the ticks every step seconds from a (a not one) to b that fall after prev, up to s (as BottleArt._ticks counts them)
static func _times(prev: float, s: float, a: float, b: float, step: float) -> PackedFloat32Array:
	var out := PackedFloat32Array(); var lo := maxf(prev, a); var hi := minf(s, b)
	if hi <= lo: return out
	for k in range(int(floor((lo - a) / step)) + 1, int(floor((hi - a) / step)) + 1): out.push_back(a + k * step)
	return out

## its smoke, let out into the gun's smoke (GunSmoke, in the lens's space: xf the toy's place in it) s seconds after the last
## shot, white as the moving picture's: each shot a puff blown out of the muzzle and one out of the gap (the left and the
## right by turns), every third a thread rising off the muzzle; once it stops, threads of smoke curling up off the muzzle and
## the gap for 2.5 seconds, each a run of puffs that curl the same way and sway (thicker after a long burst: as the shimmer
## had built); wisps off the burnt ring as it flies. Only in their time
static func smoke(g: Node3D, s: float, _dt: float, sm: GunSmoke, xf: Transform3D) -> void:
	var prev: float = g.get_meta("smoke_s", 9.0)
	if s < prev: prev = -0.001   # a new shot
	elif s - prev > 0.2: prev = s
	g.set_meta("smoke_s", s)
	var used: float = g.get_meta("used", 0.0); var f: float = g.get_meta("reload_f", -1.0)
	var r := RandomNumberGenerator.new(); r.seed = int(s * 1000.0) * 31 + int(used) * 7 + 3
	var top := EXIT + Vector3(0.0, 0.010, 0.006)   # (where the threads rise from: the muzzle's top)
	if prev < 0.0 and f < 0.0:   # each shot: a white puff blown out of the muzzle, one out of the gap (the left, the right by turns), a thread
		g.set_meta("smoke_k", g.get_meta("haze", 0.0)); g.set_meta("smoke_turn", r.randf() * TAU)
		sm.emit(xf * (EXIT + Vector3(r.randf_range(-0.004, 0.004), r.randf_range(0.0, 0.006), -0.012)), xf.basis * Vector3(r.randf_range(-0.08, 0.08), r.randf_range(0.10, 0.22), -r.randf_range(0.45, 0.9)),
			0.8, 0.02, 0.17, 0.55, "", 0.5)
		var side := 1.0 if int(used) % 2 == 0 else -1.0
		sm.emit(xf * Vector3(GAP.x * side, GAP.y, GAP.z), xf.basis * Vector3(-side * r.randf_range(0.18, 0.32), r.randf_range(0.08, 0.18), 0.0), 0.75, 0.012, 0.10,
			0.42 if side > 0.0 else 0.3, "", 0.6)
		if int(used) % 3 == 0: sm.emit(xf * top, xf.basis * Vector3(r.randf_range(-0.03, 0.03), r.randf_range(0.14, 0.22), -0.04), 2.0, 0.018, 0.12, 0.5, "wisp", 1.0)
	if prev < 2.6:   # once it stops: threads of smoke curling up off the muzzle and the gap, thicker after a long burst
		var hot := 0.4 + 0.6 * float(g.get_meta("smoke_k", 1.0)); var t0: float = g.get_meta("smoke_turn", 0.0)
		for ti in _times(prev, s, 0.10, 2.5, 0.04):
			var kk := sqrt(1.0 - (ti - 0.10) / 2.4) * hot
			sm.emit(xf * (top + Vector3(r.randf_range(-0.002, 0.002), 0.0, r.randf_range(-0.003, 0.003))), xf.basis * Vector3(0.0, 0.12, -0.015), 2.4, 0.018, 0.10, 0.8 * kk,
				"wisp", 0.9, fposmod(t0 + ti * 0.8, TAU))
		for ti in _times(prev, s, 0.15, 1.6, 0.12):
			var kk := sqrt(1.0 - (ti - 0.15) / 1.45) * hot
			sm.emit(xf * (GAP + Vector3(0.0, 0.012, 0.0)), xf.basis * Vector3(-0.02, 0.09, 0.0), 1.8, 0.012, 0.07, 0.5 * kk, "wisp", 0.8, fposmod(t0 + 2.0 + ti * 0.7, TAU))
	var fp: float = g.get_meta("smoke_f", -1.0); g.set_meta("smoke_f", f)
	if f >= R_OFF and fp >= 0.0 and f > fp and g.has_meta("spent_at"):   # (the burnt ring as it flies: a trail)
		var t0 := maxf((fp - R_OFF) * RELOAD, 0.0); var t1 := (f - R_OFF) * RELOAD
		for i in BottleArt._ticks(t0, t1, 0.0, FLY_T, 0.04):
			sm.emit(xf * (g.get_meta("spent_at") as Vector3), xf.basis * Vector3(r.randf_range(-0.02, 0.02), 0.08, 0.0), 1.2, 0.01, 0.05, 0.3, "wisp", 0.7)
