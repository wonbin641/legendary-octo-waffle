class_name BottleArt
extends RefCounted
## Stage 5's bottle-rocket launcher (병로켓 발사기) as the moving picture shows it (1.45.0): a clear plastic bottle laid
## along the top of a dark iron receiver, its neck forward into a galvanised pipe (the muzzle) through a copper coupling,
## its cut-off base open at the back where a paper bottle rocket is pushed in (red paper with yellow flames licking back
## from its red nose, a twisted white fuse out of its tail); two iron straps round the bottle (the front one bolted over
## its top), a pressure gauge on a brass stem on top of it, copper pipes along its sides that bend down under it at the
## front and run back along its foot to the receiver, a wooden foregrip under its front with a checkered panel; on the
## receiver a brass flint wheel, a toothed brass ring round the rocket's tail, the striker with its flint, a lever and a
## rod with a spring down its side, the hammer at its back; a trigger guard round a brass trigger, a wooden grip with
## checkered panels, and out of its back a stock bent of copper pipe with a black rod under it. Black-gloved hands: your
## right round the grip, its first finger on the trigger; your left round the foregrip (as you reload it lets go, brings
## the next rocket and pushes it in nose first, and goes back to the foregrip as the hammer is cocked).
## As the picture fires it: the trigger lets the hammer fall, the flint wheel spins against the flint and throws a shower
## of sparks onto the fuse; the fuse burns down with a sparkle and a thread of smoke, the needle creeping up; the motor
## catches in the bottle, which lights up orange and fills with smoke, and the rocket slides out of the muzzle in a burst
## of flame and sparks (the bottle's mouth spitting fire and smoke back), the needle jumping and falling back; smoke curls
## from the muzzle and the mouth after it (the rocket's own trail and its burst, a peony of coloured stars: Proj and Fx).
## Measured from the picture's side view (1479 x 615: the muzzle's tip at x 60, your hand's hold at x 900, y 300), half a
## millimetre a pixel. ArtKit's shapes in a shader of its own (blued iron with rust in its pits and bright worn edges,
## copper with verdigris, brass, wood and its checkering, the glove, the rocket's paper, the gauge's face, the fuse that
## burns, galvanised steel), the bottle in a clear one that the fire and the smoke inside it light and cloud.
## The toy's own frame, as every toy's: x to the right, y up, the muzzle toward -z, your hand's hold at 0.

const S := 0.0005
static func zp(px: float) -> float: return (px - 900.0) * S
static func yp(py: float) -> float: return (300.0 - py) * S
## the side view's pixels [x, y] as the toy's own [z, y]
static func _px(pts: Array) -> Array:
	var out: Array = []
	for q: Array in pts: out.push_back([zp(float(q[0])), yp(float(q[1]))])
	return out

const BORE_Y := 0.042                   # the bottle's (and the muzzle's) axis over your hand's hold
const FUSE := 0.21                      # after the trigger the fuse burns this long, then the motor catches...
const SLIDE := 0.035                    # ...and the rocket is out of the bottle this long after that
const LAUNCH := FUSE + SLIDE            # (the shot goes off from the muzzle then: Guns)
const ROCKET_AT := Vector3(0.0, BORE_Y, -0.150)   # the loaded rocket's tail (its nose 0.155 ahead, at the bottle's neck)
const ROCKET_LEN := 0.155
const MOUTH := Vector3(0.0, BORE_Y, -0.1425)      # the bottle's open back
const EXIT := Vector3(0.0, BORE_Y, -0.43)         # just out of the muzzle
const SHOT_OUT := 0.7
## where the shot starts: as far out from your eye as any shot's (Guns.muzzle), on the line from your eye to the muzzle,
## so the rocket (Proj) is seen to go off out of it
static func shot_from(eye: Vector3, xf: Transform3D) -> Vector3: var at := xf * EXIT; return eye + (at - eye).normalized() * SHOT_OUT
const FLY_Z := 0.0775                   # the flying rocket's mesh is centred: its tail this far back
const FLY_SCALE := 2.2                  # ...and drawn bigger in flight, to be seen against the room
const LIGHT_COL := Color(1.0, 0.62, 0.3)
const GAUGE_AT := Vector3(0.0, 0.1145, -0.1875); const GAUGE_YAW := -0.87   # the gauge's middle; its face turned to your side
const HAMMER_AT := Vector3(0.0, 0.029, -0.008); const HAMMER_DOWN := -0.62  # the hammer's pivot; fallen (cocked: 0)
const TRIGGER_AT := Vector3(0.0, -0.011, -0.040)
const GEAR_AT := Vector3(-0.017, 0.031, -0.124)    # the flint wheel, on the receiver's left (its axle across)
const RING_AT := Vector3(0.0, BORE_Y, -0.153)      # the toothed ring round the rocket's tail
const LEVER_AT := Vector3(-0.0150, 0.0035, -0.136)
const ROD_A := Vector3(-0.0155, 0.0185, -0.104); const ROD_B := Vector3(-0.0155, 0.011, -0.0225)   # the rod down the left side
const SPRING_Z := Vector2(-0.0875, -0.05)          # its spring, from to
const FLINT := Vector3(-0.0150, 0.0440, -0.1195)   # where the flint meets the wheel: the sparks' start
const FUSE_PTS := [Vector3(0, 0, 0), Vector3(0, 0.002, 0.012), Vector3(0, 0.010, 0.028), Vector3(0, 0.022, 0.045), Vector3(0, 0.035, 0.058)]   # out of the tail, back and up
const RAKE := 0.367                                # the grip's rake back from upright
const GRIP_O := Vector3(0.0, -0.002, 0.0095); const GD := Vector3(0.0, -0.933, 0.359); const GF := Vector3(0.0, -0.359, -0.933)   # the grip's frame: down it, to its front
## a reload (how far along, 0..1): your left hand off the foregrip (0.10); the next rocket brought up to the bottle's
## mouth (0.30) and pushed in, nose first, straightening as it goes (0.55); held (0.62); your hand away (0.70) and back on the
## foregrip (0.80); the hammer cocked meanwhile (COCK)
const RL := [0.10, 0.30, 0.55, 0.62, 0.70, 0.80]
const COCK := Vector2(0.72, 0.82)
const FG := Vector3(-0.015, -0.05, -0.285)         # your left hand's hold on the foregrip (it turns about there as it lets go)
const AWAY := Vector3(-0.09, -0.25, 0.10); const AWAY_ROT := Vector3(0.6, 0.5, 0.6)   # ...where it goes, and how it turns
const PICK := Vector3(-0.08, -0.26, 0.06)          # where the next rocket comes up from (below), from where it goes in
const TILT := Vector3(-0.42, -0.2, 0.0)            # the rocket as it goes in: its tail up and out to the left
const NOSE_IN := Vector2(-0.140, -0.305)           # its nose: at the mouth, and home in the neck

# what each surface is (UV2.x in the mesh): the shader's patterns
const PLAIN := 0; const IRON := 1; const COPPER := 2; const BRASS := 3; const WOOD := 4; const CHECKER := 5; const GLOVE := 6; const PAPER := 7
const DIAL := 8; const CORD := 9; const GALV := 10
const C_IRON := Color("313330"); const C_STEEL := Color("44474b"); const C_GALV := Color("8a8d90"); const C_COPPER := Color("b8653c"); const C_BRASS := Color("c9a046")
const C_WOOD := Color("5a301d"); const C_GLOVE := Color("18191b"); const C_SLEEVE := Color("222a37"); const C_RED := Color("c4161c"); const C_NOSE := Color("b01218")
const C_FUSE := Color("d9cfb8"); const C_CLAY := Color("6e5a48"); const C_DIAL := Color("e8e4d8"); const C_BEZEL := Color("1e1f21"); const C_DARK := Color("0c0c0d")
const C_ROD := Color("16171a"); const C_SPRING := Color("b9bec4")

# ---------------- the shapes ----------------
## an outline side-on, its points [z, y], made a slab t thick across the toy at x
static func _side(k: ArtKit, pts: Array, t: float, bevel := 0.002, x := 0.0) -> void:
	var zy: Array = []
	for q: Array in pts: zy.push_back(Vector2(float(q[0]), float(q[1])))
	RaceArt.side(k, zy, t, bevel, 2, x)
## a frame at p whose up is d (for lathe, which turns about its up)
static func _along(k: ArtKit, p: Vector3, d: Vector3) -> void:
	k.toward(p, d.normalized()); k.push(Transform3D(Basis(Vector3.RIGHT, -PI / 2.0), Vector3.ZERO))
static func _done(k: ArtKit) -> void: k.pop(); k.pop()
## a round-ended limb (a finger, a wrist) through these points, its radius from r0 to r1
static func _limb(k: ArtKit, pts: Array, r0: float, r1: float, n := 10) -> void:
	var path := ArtKit.spline(pts, 4); var rr: Array = []
	for i in path.size(): rr.push_back(lerpf(r0, r1, float(i) / maxf(1.0, path.size() - 1.0)))
	k.tube(path, rr, n, true)
	k.ball(path[path.size() - 1], Vector3.ONE * r1, n, 6); k.ball(path[0], Vector3.ONE * r0, n, 6)
## a hex head (a nut, a bolt's head) standing on p, facing d
static func _hex(k: ArtKit, p: Vector3, d: Vector3, r: float, h: float) -> void:
	_along(k, p, d); k.cyl(r, r, h, 6, true, false); _done(k)
## a round-headed screw on a face whose way out is d, its slot across
static func _screw(k: ArtKit, p: Vector3, d: Vector3, r := 0.0025) -> void:
	k.paint(C_STEEL, 0.85, 0.38, IRON); k.dome(p, d, r, r * 0.55, 12)
	k.paint(C_DARK, 0.2, 0.7, PLAIN); k.toward(p + d * (r * 0.42), d); k.rbox(Vector3(r * 1.6, r * 0.32, r * 0.3), Vector3.ZERO, 0.0001, 1); k.pop()
## the strap round the bottle at z: a flat iron band w wide
static func _strap(k: ArtKit, z: float, w: float) -> void:
	var path := PackedVector3Array()
	for i in 28: var a := TAU * i / 28.0; path.push_back(Vector3(cos(a) * 0.0343, BORE_Y + sin(a) * 0.0343, z))
	k.sweep(path, ArtKit.rrect(0.0022, w, 0.0007, 1), Vector2.ONE, Vector3.BACK, true, false, true, 0.0, PackedFloat32Array(), true)
static func _v3(zy: Array) -> Array:
	var out: Array = []
	for q: Array in zy: out.push_back(Vector3(0.0, float(q[1]), float(q[0])))
	return out
## a point in the grip's frame: across it, down it, toward its front
static func _g(gx: float, gd: float, gf: float) -> Vector3: return GRIP_O + Vector3(gx, 0.0, 0.0) + GD * gd + GF * gf

## the bottle's outline: [radius, metres forward of its open back]: the screw thread's rings at its back, its body, its
## shoulder and neck (into the coupling)
const BOTTLE := [[0.0291, 0.0], [0.0301, 0.0007], [0.0303, 0.0016], [0.0303, 0.0025], [0.0313, 0.004], [0.0303, 0.0055], [0.0303, 0.007], [0.0313, 0.0085],
	[0.0303, 0.010], [0.0303, 0.0113], [0.0313, 0.0128], [0.0303, 0.0143], [0.0303, 0.016], [0.0318, 0.0175], [0.0328, 0.019], [0.033, 0.021], [0.033, 0.165],
	[0.0322, 0.175], [0.030, 0.183], [0.0262, 0.191], [0.0218, 0.197], [0.0185, 0.2015], [0.0168, 0.2055], [0.0165, 0.2075], [0.0165, 0.2195]]
const FOREGRIP := [[281, 308], [376, 308], [377, 318], [371, 330], [368, 345], [370, 362], [367, 380], [370, 400], [376, 425], [382, 450], [387, 472], [387, 490],
	[380, 500], [360, 504], [330, 505], [312, 503], [305, 496], [304, 480], [305, 460], [303, 440], [301, 420], [299, 400], [299, 380], [297, 360], [295, 345], [290, 330], [284, 318]]
const FOREGRIP_PANEL := [[309, 350], [360, 350], [362, 382], [368, 425], [374, 462], [370, 482], [318, 484], [313, 450], [309, 400]]
const RECEIVER := [[-0.150, 0.025], [-0.020, 0.027], [-0.015, 0.034], [0.0175, 0.036], [0.029, 0.0295], [0.038, 0.020], [0.038, 0.004], [0.0325, -0.0025],
	[-0.019, -0.011], [-0.150, -0.011]]
const GUARD := [[712, 322], [716, 345], [730, 370], [755, 388], [790, 395], [830, 392], [852, 375], [862, 352], [862, 330], [862, 322]]
const GRIP := [[-0.019, -0.0015], [-0.019, -0.010], [-0.010, -0.030], [0.0, -0.0425], [0.0085, -0.055], [0.0175, -0.070], [0.0235, -0.085], [0.0275, -0.100],
	[0.029, -0.106], [0.0325, -0.109], [0.050, -0.1085], [0.065, -0.107], [0.072, -0.103], [0.074, -0.095], [0.070, -0.080], [0.0635, -0.0675], [0.056, -0.055],
	[0.050, -0.0425], [0.045, -0.030], [0.041, -0.0175], [0.038, -0.0025]]
const GRIP_PANEL := [[875, 330], [905, 385], [935, 440], [950, 480], [960, 500], [1030, 500], [1035, 485], [1015, 445], [995, 400], [985, 360], [978, 325], [950, 318]]
const STOCK := [[0.038, 0.0225], [0.050, 0.023], [0.070, 0.0235], [0.080, 0.022], [0.095, 0.016], [0.110, 0.0115], [0.125, 0.011], [0.175, 0.012], [0.220, 0.0135], [0.2475, 0.0125]]
const STOCK_ROD := [[0.2375, -0.0935], [0.200, -0.0875], [0.150, -0.075], [0.130, -0.066], [0.110, -0.0675], [0.090, -0.076], [0.075, -0.081]]
const HAMMER := [[-0.006, -0.004], [-0.007, 0.004], [-0.006, 0.012], [-0.004, 0.020], [-0.001, 0.026], [0.003, 0.030], [0.008, 0.0315], [0.010, 0.029], [0.006, 0.026],
	[0.004, 0.022], [0.003, 0.014], [0.005, 0.006], [0.006, -0.002], [0.002, -0.006]]
const LEVER := [[-0.004, -0.003], [0.004, -0.004], [0.033, 0.0115], [0.035, 0.017], [0.030, 0.0195], [0.022, 0.0145], [0.016, 0.016], [0.0155, 0.0265], [0.0115, 0.030],
	[0.0075, 0.027], [0.008, 0.012], [-0.004, 0.004]]
const FIN := [[0.006, 0.0128], [0.010, 0.030], [0.004, 0.031], [-0.030, 0.0128]]

## the part forward of the receiver: the muzzle and its coupling, the straps, the copper pipes, the foregrip, the rack
## under the rocket in the bottle, the gauge's stem
static func front(k: ArtKit) -> void:
	k.paint(C_GALV.darkened(0.3), 0.55, 0.62, GALV)   # the muzzle: a dull galvanised pipe, dark inside
	M4Art.bore(k, -0.380, [[0.0175, 0.0], [0.0175, 0.036], [0.0168, 0.0392], [0.0158, 0.040]], 28, BORE_Y, 0.0, 0.0, TAU, false)
	k.paint(C_DARK, 0.3, 0.75, PLAIN); M4Art.bore(k, -0.380, [[0.0158, 0.040], [0.0145, 0.0398], [0.0145, 0.0]], 28, BORE_Y, 0.0, 0.0, TAU, false)
	k.paint(C_COPPER.darkened(0.32), 0.8, 0.48, COPPER)   # the coupling on the bottle's neck, dark and weathered
	M4Art.bore(k, -0.3615, [[0.0172, 0.0], [0.0188, 0.0012], [0.019, 0.0025], [0.019, 0.0165], [0.0188, 0.0178], [0.0175, 0.019]], 28, BORE_Y, 0.0, 0.0, TAU, false)
	k.paint(C_IRON, 0.7, 0.5, IRON)   # the straps: the front one bolted shut over the bottle's top, a foot down to the pipe under it
	_strap(k, -0.302, 0.016); _strap(k, -0.2025, 0.015)
	for sx: float in [-1.0, 1.0]: k.rbox(Vector3(0.0036, 0.013, 0.016), Vector3(sx * 0.0036, 0.0815, -0.302), 0.0008, 1)
	k.rbox(Vector3(0.012, 0.012, 0.016), Vector3(0, 0.0045, -0.302), 0.0015, 1); k.rbox(Vector3(0.012, 0.010, 0.015), Vector3(0, 0.0055, -0.2025), 0.0015, 1)
	for sx: float in [-1.0, 1.0]:   # the back one clamps the copper pipes at its sides
		k.paint(C_IRON, 0.7, 0.5, IRON); k.rbox(Vector3(0.011, 0.016, 0.026), Vector3(sx * 0.0405, BORE_Y, -0.2025), 0.0015, 1)
		k.paint(C_STEEL, 0.85, 0.38, IRON); _hex(k, Vector3(sx * 0.046, BORE_Y, -0.2025), Vector3(sx, 0, 0), 0.0036, 0.0025)
		_hex(k, Vector3(sx * 0.0072, 0.0835, -0.302), Vector3(sx, 0, 0), 0.0034, 0.0025)
	k.at(Vector3(0.011, 0.0835, -0.302), Vector3(0, 0, PI / 2.0)); k.cyl(0.0017, 0.0017, 0.022, 10); k.pop()
	k.paint(C_COPPER, 0.9, 0.3, COPPER)   # the copper pipes: along the bottle's sides, down round its front, back along its foot
	for sx: float in [-1.0, 1.0]:
		k.tube(ArtKit.spline([Vector3(sx * 0.0405, BORE_Y, -0.214), Vector3(sx * 0.0405, BORE_Y, -0.330), Vector3(sx * 0.039, 0.034, -0.347),
			Vector3(sx * 0.030, 0.016, -0.353), Vector3(sx * 0.016, 0.006, -0.349), Vector3(sx * 0.004, 0.004, -0.341)], 5), 0.0045, 12)
	k.tube(PackedVector3Array([Vector3(0, 0.004, -0.348), Vector3(0, 0.004, -0.164)]), 0.005, 14)
	M4Art.bore(k, -0.338, [[0.0062, 0.0], [0.0072, 0.0012], [0.0072, 0.0118], [0.0062, 0.013]], 16, 0.004)   # the tee they meet in
	for z: float in [-0.333, -0.24, -0.175]: M4Art.bore(k, z + 0.004, [[0.0058, 0.0], [0.0066, 0.001], [0.0066, 0.007], [0.0058, 0.008]], 14, 0.004)
	k.paint(C_WOOD, 0.0, 0.55, WOOD); _side(k, _px(FOREGRIP), 0.026, 0.006)   # the foregrip, its sunk panel each side and its iron saddle
	k.paint(C_WOOD.darkened(0.22), 0.0, 0.65, WOOD)
	for sx: float in [-1.0, 1.0]: _side(k, _px(FOREGRIP_PANEL), 0.002, 0.0006, sx * 0.0128)
	k.paint(C_IRON, 0.7, 0.5, IRON); k.rbox(Vector3(0.030, 0.006, 0.048), Vector3(0, -0.0025, -0.2858), 0.0015, 1)
	k.paint(C_BRASS, 0.9, 0.3, BRASS)   # the rack along the bottle's floor under the rocket
	k.rbox(Vector3(0.008, 0.012, 0.150), Vector3(0, 0.0175, -0.225), 0.001, 1)
	for i in 30: k.rbox(Vector3(0.008, 0.0035, 0.0025), Vector3(0, 0.025, -0.2975 + i * 0.005), 0.0004, 1)
	k.at(Vector3(0, 0.0735, GAUGE_AT.z)); k.cyl(0.0072, 0.0068, 0.003, 18); k.pop()   # the gauge's stem: its flange on the bottle, its nut
	k.at(Vector3(0, 0.0765, GAUGE_AT.z)); k.cyl(0.004, 0.004, 0.017, 14); k.pop()
	k.at(Vector3(0, 0.080, GAUGE_AT.z)); k.cyl(0.0068, 0.0068, 0.0075, 6, true, false); k.pop()

## the receiver and what is fixed to it: its screws, the trigger guard, the striker and its flint, the rod down the side, the
## grip with its panels, the stock
static func rear(k: ArtKit) -> void:
	k.paint(C_IRON, 0.7, 0.5, IRON); _side(k, RECEIVER, 0.026, 0.0022)
	k.rbox(Vector3(0.030, 0.0325, 0.0175), Vector3(0, 0.005, -0.15775), 0.002, 1)   # the cradle under the bottle's mouth
	k.paint(C_IRON, 0.55, 0.55, IRON); k.sweep(ArtKit.spline(_v3(_px(GUARD)), 4), ArtKit.rrect(0.006, 0.008, 0.002, 2), Vector2.ONE, Vector3.RIGHT)   # the trigger guard
	k.paint(C_IRON, 0.7, 0.5, IRON)
	for q: Vector2 in [Vector2(-0.1175, -0.001), Vector2(-0.081, 0.0015), Vector2(-0.144, 0.016), Vector2(0.030, 0.016)]:
		for sx: float in [-1.0, 1.0]: _screw(k, Vector3(sx * 0.013, q.y, q.x), Vector3(sx, 0, 0), 0.0024)
	k.paint(C_BRASS.darkened(0.15), 0.9, 0.35, BRASS)   # the striker: its brass foot, its hooked steel top, its flint against the wheel
	k.rbox(Vector3(0.010, 0.014, 0.019), Vector3(-0.011, 0.033, -0.0965), 0.0015, 1)
	k.paint(C_STEEL, 0.85, 0.4, IRON)   # (its arm up out of the foot and over forward, its jaw over the wheel)
	k.sweep(ArtKit.spline([Vector3(-0.012, 0.038, -0.094), Vector3(-0.012, 0.048, -0.0955), Vector3(-0.012, 0.0545, -0.1005), Vector3(-0.012, 0.0555, -0.1065)], 4),
		ArtKit.rrect(0.004, 0.006, 0.0012, 1), Vector2.ONE, Vector3.RIGHT)
	k.rbox(Vector3(0.0065, 0.009, 0.0065), Vector3(-0.012, 0.0535, -0.1095), 0.0012, 1)
	k.at(Vector3(-0.012, 0.058, -0.1095)); k.cyl(0.0018, 0.0018, 0.004, 10); k.pop(); k.at(Vector3(-0.012, 0.062, -0.1095)); k.cyl(0.003, 0.003, 0.0015, 6); k.pop()
	k.paint(C_DARK, 0.2, 0.7, PLAIN); k.tube(PackedVector3Array([Vector3(-0.012, 0.050, -0.110), Vector3(-0.0145, 0.0455, -0.1185)]), 0.0016, 8)
	k.paint(C_STEEL, 0.85, 0.35, IRON); k.tube(PackedVector3Array([ROD_A, ROD_B]), 0.0011, 8)   # the rod, its eye pinned to the receiver
	k.at(ROD_B + Vector3(0, 0, 0.0028), Vector3(0, 0, PI / 2.0)); k.torus(0.0028, 0.0009, 12, 6); k.pop()
	_screw(k, Vector3(-0.013, ROD_B.y, ROD_B.z + 0.0028), Vector3.LEFT, 0.0016)
	k.paint(C_WOOD, 0.0, 0.5, WOOD); _side(k, GRIP, 0.030, 0.006)   # the grip, its checkered panels, a screw through them
	k.paint(C_WOOD.darkened(0.12), 0.0, 0.58, CHECKER)
	for sx: float in [-1.0, 1.0]: _side(k, _px(GRIP_PANEL), 0.002, 0.0006, sx * 0.0148)
	for sx: float in [-1.0, 1.0]: _screw(k, Vector3(sx * 0.0159, -0.086, 0.055), Vector3(sx, 0, 0), 0.0024)
	k.paint(C_COPPER, 0.9, 0.3, COPPER)   # the stock: copper pipe out of the receiver's back, down at its end, a black rod back to the grip
	_along(k, Vector3(0, 0.0225, 0.033), Vector3.BACK); k.cyl(0.0055, 0.0055, 0.010, 12); _done(k)
	k.tube(ArtKit.spline(_v3(STOCK), 4), 0.004, 12)
	k.tube(PackedVector3Array([Vector3(0, 0.006, 0.2475), Vector3(0, -0.086, 0.2475)]), 0.0055, 14)
	k.paint(C_COPPER.darkened(0.2), 0.85, 0.42, COPPER)
	for q: Array in [[Vector3(0, 0.0125, 0.227), Vector3.BACK, 0.0062, 0.012], [Vector3(0, 0.004, 0.2475), Vector3.DOWN, 0.0068, 0.012], [Vector3(0, -0.072, 0.2475), Vector3.DOWN, 0.0068, 0.012],
		[Vector3(0, -0.0925, 0.239), Vector3.FORWARD, 0.0062, 0.012]]:   # the sleeves either side of each elbow
		_along(k, q[0], q[1]); k.cyl(float(q[2]), float(q[2]), float(q[3]), 14); _done(k)
	for q: Array in [[Vector3(0, 0.0125, 0.2475), Vector3.BACK, Vector3.DOWN], [Vector3(0, -0.0925, 0.2475), Vector3.DOWN, Vector3.FORWARD]]:   # the elbows
		var c: Vector3 = q[0]; var a: Vector3 = q[1]; var b: Vector3 = q[2]; var path := PackedVector3Array()
		for i in 7: var t := PI / 2.0 * i / 6.0; path.push_back(c - a * 0.0085 + b * 0.0085 + (a * sin(t) - b * cos(t)) * 0.0085)
		k.tube(path, 0.0072, 14)
	k.paint(C_ROD, 0.6, 0.45, IRON); k.tube(ArtKit.spline(_v3(STOCK_ROD + [[0.062, -0.084]]), 4), 0.0036, 10)

## the clear bottle (its own clear material) and the lip round its open back
static func bottle(k: ArtKit) -> void:
	k.paint(Color.WHITE, 0.0, 0.1, PLAIN)
	M4Art.bore(k, MOUTH.z, BOTTLE, 40, BORE_Y, 0.0, 0.0, TAU, false)
	k.at(MOUTH, Vector3(PI / 2.0, 0, 0)); k.torus(0.0296, 0.0012, 40, 6); k.pop()

## the gauge, facing +z in its own frame (its middle at 0): the brass case, the dark bezel, the face
static func gauge(k: ArtKit) -> void:
	k.paint(C_BRASS, 0.9, 0.28, BRASS)
	k.at(Vector3(0, 0, -0.007), Vector3(PI / 2.0, 0, 0)); k.lathe(PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.0185, 0.0), Vector2(0.0212, 0.0012), Vector2(0.0222, 0.003), Vector2(0.0222, 0.0095)]), 36); k.pop()
	k.paint(C_BEZEL, 0.6, 0.35, IRON)
	k.at(Vector3(0, 0, -0.007), Vector3(PI / 2.0, 0, 0))
	k.lathe(PackedVector2Array([Vector2(0.0222, 0.0095), Vector2(0.0226, 0.0105), Vector2(0.0222, 0.012), Vector2(0.0205, 0.0125), Vector2(0.0192, 0.0118), Vector2(0.0192, 0.0082)]), 36); k.pop()
	k.paint(C_DIAL, 0.0, 0.35, DIAL); k.at(Vector3(0, 0, 0.0012), Vector3(PI / 2.0, 0, 0)); k.lathe(PackedVector2Array([Vector2(0.0192, 0.0), Vector2(0.0, 0.0)]), 36); k.pop()
## its needle (pointing up at 0) and the hub it turns on
static func needle(k: ArtKit) -> void:
	k.paint(C_DARK, 0.3, 0.5, PLAIN); k.extrude(PackedVector2Array([Vector2(-0.0008, -0.004), Vector2(0.0008, -0.004), Vector2(0.0004, 0.0155), Vector2(0.0, 0.0165), Vector2(-0.0004, 0.0155)]), 0.0005, 0.0, 1)
	k.paint(C_BRASS, 0.9, 0.3, BRASS); k.at(Vector3.ZERO, Vector3(PI / 2.0, 0, 0)); k.cyl(0.0018, 0.0016, 0.0012, 12); k.pop()
static func gauge_glass(k: ArtKit) -> void:
	k.paint(Color.WHITE, 0.0, 0.1, PLAIN); k.at(Vector3(0, 0, 0.0046), Vector3(PI / 2.0, 0, 0)); k.lathe(PackedVector2Array([Vector2(0.0195, 0.0), Vector2(0.0, 0.0006)]), 36); k.pop()

## the moving parts, each about its own pivot
static func hammer(k: ArtKit) -> void:
	k.paint(C_IRON, 0.75, 0.45, IRON); _side(k, HAMMER, 0.006, 0.0012)
	k.paint(C_STEEL, 0.85, 0.35, IRON); k.at(Vector3(0.0045, 0, 0), Vector3(0, 0, PI / 2.0)); k.cyl(0.0022, 0.0022, 0.009, 12); k.pop()
static func trigger(k: ArtKit) -> void:
	k.paint(C_BRASS, 0.9, 0.3, BRASS)
	k.sweep(ArtKit.spline([Vector3(0, -0.0015, 0.0), Vector3(0, -0.014, 0.001), Vector3(0, -0.024, -0.0025), Vector3(0, -0.029, -0.009)], 4), ArtKit.rrect(0.0035, 0.004, 0.0012, 1), Vector2.ONE, Vector3.RIGHT)
	k.paint(C_STEEL, 0.85, 0.35, IRON); k.at(Vector3(0.003, 0, 0), Vector3(0, 0, PI / 2.0)); k.cyl(0.0015, 0.0015, 0.006, 10); k.pop()
## the flint wheel: a brass gear of 20 teeth on a steel hub, its axle across the toy
static func gear(k: ArtKit) -> void:
	k.paint(C_BRASS, 0.9, 0.28, BRASS)
	var poly := PackedVector2Array()
	for i in 20:
		for q: Vector2 in [Vector2(0.22, 0.0118), Vector2(0.36, 0.0138), Vector2(0.64, 0.0138), Vector2(0.78, 0.0118)]:
			var a := (i + q.x) * TAU / 20.0; poly.push_back(Vector2(cos(a), sin(a)) * q.y)
	k.at(Vector3.ZERO, Vector3(0, PI / 2.0, 0)); k.extrude(poly, 0.004, 0.0004, 1); k.pop()
	k.paint(C_STEEL, 0.85, 0.35, IRON); k.at(Vector3(0.0035, 0, 0), Vector3(0, 0, PI / 2.0)); k.cyl(0.0032, 0.0032, 0.007, 14); k.pop()
## the toothed ring round the rocket's tail
static func ring(k: ArtKit) -> void:
	k.paint(C_BRASS, 0.9, 0.3, BRASS); k.at(Vector3.ZERO, Vector3(PI / 2.0, 0, 0)); k.torus(0.0172, 0.0022, 28, 6); k.pop()
	for i in 16:
		var a := TAU * i / 16.0
		k.at(Vector3(cos(a), sin(a), 0.0) * 0.0198, Vector3(0, 0, a)); k.rbox(Vector3(0.0032, 0.0028, 0.0035), Vector3.ZERO, 0.0004, 1); k.pop()
static func lever(k: ArtKit) -> void:
	k.paint(Color("5a5d60"), 0.85, 0.4, IRON); _side(k, LEVER, 0.0025, 0.0008)
	_screw(k, Vector3(-0.00125, 0, 0), Vector3.LEFT, 0.0026)
## the spring on the rod: a coil from its back end (0) forward (-z) (pressed, its node is scaled along z)
static func spring(k: ArtKit) -> void:
	k.paint(C_SPRING, 0.85, 0.3, IRON)
	var path := PackedVector3Array(); var turns := 9; var m := turns * 10; var L := SPRING_Z.y - SPRING_Z.x
	for i in m + 1: var a := TAU * turns * float(i) / m; path.push_back(Vector3(cos(a) * 0.003, sin(a) * 0.003, -L * float(i) / m))
	k.tube(path, 0.0006, 6, false)
static func spring_at() -> Vector3: return ROD_A.lerp(ROD_B, (SPRING_Z.y - ROD_A.z) / (ROD_B.z - ROD_A.z))
static func spring_basis() -> Basis: return Basis.looking_at(ROD_A - spring_at(), Vector3.UP)

## the rocket in its own frame: its tail at 0, its nose toward -z. Its paper (red, the flames its shader's), the red nose,
## the clay plug in its tail
static func rocket(k: ArtKit) -> void:
	k.at(Vector3.ZERO, Vector3(-PI / 2.0, 0, 0))
	k.paint(C_RED, 0.0, 0.45, PAPER); k.lathe(PackedVector2Array([Vector2(0.0118, 0.0), Vector2(0.0135, 0.0015), Vector2(0.0135, 0.115)]), 28)
	k.paint(C_NOSE, 0.0, 0.4, PLAIN)
	k.lathe(PackedVector2Array([Vector2(0.0135, 0.115), Vector2(0.0128, 0.125), Vector2(0.0105, 0.135), Vector2(0.0068, 0.145), Vector2(0.0025, 0.153), Vector2(0.0, ROCKET_LEN)]), 28)
	k.paint(C_NOSE.darkened(0.35), 0.0, 0.5, PLAIN); k.at(Vector3(0, 0.115, 0)); k.torus(0.0136, 0.0007, 28, 4); k.pop()
	k.paint(C_CLAY, 0.0, 0.9, PLAIN); k.lathe(PackedVector2Array([Vector2(0.0, 0.0008), Vector2(0.0118, 0.0)]), 28)
	k.pop()
## the fuse out of its tail: a twisted cord (each ring's place along it in COLOR.a, the shader burns it down from its tip)
static var _fpath := PackedVector3Array()
static func fuse_path() -> PackedVector3Array:
	if _fpath.is_empty(): _fpath = ArtKit.spline(FUSE_PTS, 8)
	return _fpath
## a point along the fuse (0: where it leaves the tail, 1: its tip), in the rocket's frame
static func fuse_point(along: float) -> Vector3:
	var p := fuse_path(); var x := clampf(along, 0.0, 1.0) * (p.size() - 1); var i := mini(int(x), p.size() - 2)
	return p[i].lerp(p[i + 1], x - i)
static func fuse(k: ArtKit) -> void:
	var p := fuse_path(); var shape := PackedVector2Array(); var av := PackedFloat32Array()
	for j in 18: var a := TAU * j / 18.0; shape.push_back(Vector2(cos(a), sin(a)) * 0.0016 * (1.0 + 0.28 * cos(3.0 * a)))
	for i in p.size(): av.push_back(float(i) / (p.size() - 1))
	k.paint(C_FUSE, 0.0, 0.8, CORD, 0, 1.0)
	k.sweep(p, shape, Vector2.ONE, Vector3.RIGHT, true, true, true, TAU * 4.5, av)
	k.ball(p[p.size() - 1], Vector3.ONE * 0.0017, 8, 5)
## the rocket in flight (Proj): centred, its fuse burnt, three red fins at its tail
static func flying(k: ArtKit) -> void:
	k.at(Vector3(0, 0, FLY_Z)); rocket(k); k.pop()
	k.paint(C_RED, 0.0, 0.45, PLAIN)
	for i in 3: k.at(Vector3(0, 0, FLY_Z), Vector3(0, 0, TAU * i / 3.0)); _side(k, FIN, 0.0015, 0.0004); k.pop()
static func flying_mesh() -> ArrayMesh: return M4Art.built("bt_fly", flying)

## your right hand round the grip: the palm on its right and round its back, three fingers round its front, the first on
## the trigger, the thumb along the receiver's left
static func right_hand(k: ArtKit) -> void:
	k.paint(C_GLOVE, 0.0, 0.55, GLOVE)
	k.at(_g(0.023, 0.047, -0.003), Vector3(-RAKE, 0, 0)); k.rbox(Vector3(0.016, 0.084, 0.050), Vector3.ZERO, 0.0075, 3); k.pop()
	k.at(_g(0.006, 0.050, -0.033), Vector3(-RAKE, 0, 0)); k.rbox(Vector3(0.040, 0.078, 0.016), Vector3.ZERO, 0.0075, 3); k.pop()
	for q: Array in [[0.035, 0.0088, 0.0079], [0.058, 0.0086, 0.0077], [0.080, 0.0080, 0.0070]]:
		var pts: Array = []
		for w: Vector2 in [Vector2(0.025, 0.010), Vector2(0.024, 0.024), Vector2(0.013, 0.033), Vector2(0.0, 0.035), Vector2(-0.013, 0.033), Vector2(-0.0225, 0.025), Vector2(-0.0235, 0.014)]:
			pts.push_back(_g(w.x, float(q[0]), w.y))
		_limb(k, pts, float(q[1]), float(q[2]))
	_limb(k, [Vector3(0.020, -0.013, -0.017), Vector3(0.010, -0.020, -0.042), Vector3(0.003, -0.026, -0.049), Vector3(0.0, -0.032, -0.046)], 0.0084, 0.0074)
	_limb(k, [Vector3(0.010, 0.004, 0.036), Vector3(-0.006, 0.010, 0.028), Vector3(-0.018, 0.015, 0.010), Vector3(-0.0215, 0.016, -0.010), Vector3(-0.021, 0.016, -0.028)], 0.0100, 0.0084)
## ...and its forearm: the wrist, the glove's cuff and your sleeve
static func right_arm(k: ArtKit) -> void:
	k.paint(C_GLOVE, 0.0, 0.55, GLOVE)
	_limb(k, [Vector3(0.024, -0.050, 0.060), Vector3(0.032, -0.090, 0.100), Vector3(0.040, -0.120, 0.140)], 0.0240, 0.0262, 16)
	_limb(k, [Vector3(0.041, -0.122, 0.144), Vector3(0.045, -0.134, 0.162)], 0.0285, 0.0285, 16)
	k.paint(C_SLEEVE, 0.0, 0.95, PLAIN); _limb(k, [Vector3(0.044, -0.130, 0.156), Vector3(0.052, -0.190, 0.250), Vector3(0.060, -0.250, 0.340)], 0.0330, 0.0370, 16)
## your left hand round the foregrip (in the toy's frame): the palm on its left, the fingers round its front, the thumb
## round its back; the wrist, cuff and sleeve down to the left
static func left_grip(k: ArtKit) -> void:
	k.paint(C_GLOVE, 0.0, 0.55, GLOVE)
	k.at(Vector3(-0.021, -0.050, -0.283)); k.rbox(Vector3(0.016, 0.080, 0.050), Vector3.ZERO, 0.0075, 3); k.pop()
	k.at(Vector3(-0.006, -0.050, -0.251)); k.rbox(Vector3(0.036, 0.075, 0.014), Vector3.ZERO, 0.0065, 3); k.pop()
	for q: Array in [[-0.024, -0.302], [-0.044, -0.3005], [-0.064, -0.299], [-0.082, -0.2975]]:
		var y: float = q[0]; var zf: float = float(q[1]) - 0.0085
		_limb(k, [Vector3(-0.0215, y, zf + 0.018), Vector3(-0.015, y, zf + 0.004), Vector3(-0.006, y, zf), Vector3(0.006, y, zf), Vector3(0.015, y, zf + 0.004),
			Vector3(0.0215, y, zf + 0.014)], 0.0086, 0.0075)
	_limb(k, [Vector3(-0.018, -0.012, -0.262), Vector3(-0.008, -0.010, -0.252), Vector3(0.006, -0.012, -0.250), Vector3(0.015, -0.016, -0.256)], 0.0098, 0.0086)
	_limb(k, [Vector3(-0.030, -0.090, -0.255), Vector3(-0.050, -0.125, -0.212), Vector3(-0.070, -0.160, -0.170)], 0.0235, 0.0260, 16)
	_limb(k, [Vector3(-0.071, -0.162, -0.166), Vector3(-0.080, -0.176, -0.148)], 0.0282, 0.0282, 16)
	k.paint(C_SLEEVE, 0.0, 0.95, PLAIN); _limb(k, [Vector3(-0.076, -0.170, -0.156), Vector3(-0.105, -0.215, -0.095), Vector3(-0.140, -0.260, -0.030)], 0.0330, 0.0370, 16)
## ...pinching the next rocket's tail as you load it (in the rocket's frame): the thumb over it, the first finger under,
## the rest curled; the wrist back and down to the left
static func left_pinch(k: ArtKit) -> void:
	k.paint(C_GLOVE, 0.0, 0.55, GLOVE)
	k.at(Vector3(-0.028, -0.010, 0.030), Vector3(-0.2, 0.3, 0.0)); k.rbox(Vector3(0.024, 0.055, 0.050), Vector3.ZERO, 0.010, 3); k.pop()
	_limb(k, [Vector3(-0.024, 0.010, 0.040), Vector3(-0.014, 0.020, 0.020), Vector3(-0.005, 0.0215, 0.002), Vector3(0.0, 0.0205, -0.004)], 0.0098, 0.0084)
	_limb(k, [Vector3(-0.026, -0.016, 0.044), Vector3(-0.014, -0.024, 0.022), Vector3(-0.005, -0.0215, 0.003), Vector3(0.0, -0.0205, -0.004)], 0.0090, 0.0077)
	for y: float in [-0.030, -0.042, -0.053]:
		_limb(k, [Vector3(-0.032, y, 0.048), Vector3(-0.020, y - 0.004, 0.034), Vector3(-0.012, y - 0.006, 0.024), Vector3(-0.016, y - 0.010, 0.016), Vector3(-0.024, y - 0.010, 0.018)], 0.0086, 0.0072)
	_limb(k, [Vector3(-0.034, -0.030, 0.062), Vector3(-0.055, -0.065, 0.110), Vector3(-0.075, -0.100, 0.160)], 0.0235, 0.0260, 16)
	_limb(k, [Vector3(-0.076, -0.102, 0.163), Vector3(-0.083, -0.114, 0.182)], 0.0282, 0.0282, 16)
	k.paint(C_SLEEVE, 0.0, 0.95, PLAIN); _limb(k, [Vector3(-0.080, -0.108, 0.175), Vector3(-0.110, -0.160, 0.260), Vector3(-0.140, -0.210, 0.350)], 0.0330, 0.0370, 16)

# ---------------- the materials ----------------
## the launcher's make: blued iron (a little rust in its pits, bright where its edges are worn), copper (verdigris in its
## hollows) and brass, wood (its grain and its checkering), the glove's leather, the rocket's paper (red, its yellow flames
## licking back from its nose: paper_z its tail's place in the mesh), the gauge's face drawn on, the fuse (burnt down from
## its tip as burn goes 0 to 1, its burning end glowing), galvanised steel's spangle; lit by the place's own light with a
## soft studio in its reflections. hand: in your hands (it marks its pixels as the rest of the gun's: MoonShadow.HAND)
const SHADER := """
shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx, shadows_disabled;
%s
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform float env_k = 0.9;
uniform float burn = 0.0;
uniform float paper_z = 0.0;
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
void vertex() { opos = VERTEX; onrm = NORMAL; }
void fragment() {
	vec3 base = lin(COLOR.rgb); float metal = UV.x; float rough = UV.y; float extra = COLOR.a;
	int pat = int(UV2.x + 0.5);
	float near_k = 1.0 - smoothstep(1.6, 3.2, length(VERTEX));   // the fine detail only close up
	vec4 nz = tri(opos * 16.0, onrm); vec4 fz = tri(opos * vec3(70.0, 70.0, 22.0), onrm);
	float edge = clamp(length(fwidth(NORMAL)) * 2.6 - 0.22, 0.0, 1.0) * near_k;
	vec3 glow = vec3(0.0);
	if (pat == 1) {   // blued iron: blotched, rust in its pits, worn bright at its edges
		float bl = nz.b - 0.5; float pit = tri(opos * 46.0, onrm).r;
		float rust = smoothstep(0.74, 0.95, nz.g * 0.55 + pit * 0.6) * near_k * (1.0 - edge);
		base *= 1.0 + bl * 0.3 * near_k;
		base = mix(base, lin(vec3(0.36, 0.20, 0.11)), rust * 0.35);
		float wear = clamp(edge * (0.45 + nz.g * 0.9) + extra + smoothstep(0.85, 0.97, fz.r) * 0.35 * near_k, 0.0, 1.0);
		base = mix(base, vec3(0.34, 0.34, 0.35), wear * 0.6);
		metal = mix(metal, 0.92, wear * 0.75) * (1.0 - rust * 0.7);
		rough = clamp(mix(rough + bl * 0.16, 0.28, wear * 0.7) + rust * 0.35, 0.06, 1.0);
	} else if (pat == 2 || pat == 3) {   // copper (verdigris in its hollows), brass: tarnished unevenly, bright at the edges
		float t = nz.b;
		base *= mix(0.6, 1.15, t) * (0.92 + 0.16 * fz.g * near_k);
		if (pat == 2) {
			float vg = smoothstep(0.68, 0.9, tri(opos * 28.0, onrm).a) * near_k * (1.0 - edge);
			base = mix(base, lin(vec3(0.28, 0.45, 0.36)) * 0.55, vg);
			metal = mix(metal, 0.1, vg); rough += 0.4 * vg;
		}
		base = mix(base, base * 1.45, edge * 0.7);
		rough = clamp(rough + (0.5 - t) * 0.18, 0.12, 1.0);
	} else if (pat == 4 || pat == 5) {   // wood: its grain and rings; the checkering's little pyramids
		float w = opos.z * 110.0 + opos.x * 40.0 + opos.y * 26.0 + nz.b * 6.0;
		float ring = 0.5 + 0.5 * sin(w * 4.0 + sin(opos.y * 70.0 + opos.z * 30.0) * 1.5);
		base *= (0.72 + 0.42 * ring) * (0.9 + 0.2 * fz.b * near_k);
		base = mix(base, base * 0.55, smoothstep(0.92, 1.0, ring) * 0.6);
		if (pat == 5) {
			vec2 q = vec2(opos.z + opos.y, opos.z - opos.y) * 340.0; vec2 f = fract(q) - 0.5;
			float lit = abs(f.x) > abs(f.y) ? sign(f.x) : -sign(f.y);
			float groove = smoothstep(0.38, 0.48, max(abs(f.x), abs(f.y)));
			base *= 1.0 + (lit * 0.3 - groove * 0.5) * near_k;
		}
		base = mix(base, base * 1.35, edge * 0.6);
	} else if (pat == 6) {   // the glove's leather
		base *= 0.85 + 0.3 * fz.b * near_k; rough = clamp(rough + (fz.b - 0.5) * 0.3, 0.05, 1.0);
		base = mix(base, base * 2.2, edge * 0.6);
	} else if (pat == 7) {   // the rocket's paper: red, five yellow flames licking back toward its tail from a band behind its nose
		float u = clamp((paper_z - opos.z) / 0.115, 0.0, 1.0);
		float a = atan(-opos.x, opos.y) / 6.28318 + 0.5;
		float l = a * 5.0; float li = floor(l); float lf = fract(l) - 0.5;
		float h = fract(sin(li * 12.9898 + 4.1) * 43758.5453);
		lf += 0.14 * sin(u * 17.0 + li * 2.3);
		float tip = 0.18 + 0.30 * h;
		float k = clamp((u - tip) / (0.80 - tip), 0.0, 1.0);
		float yel = step(abs(lf) * 2.0, pow(k, 0.55)) * step(u, 0.86 + 0.02 * sin(a * 37.0));
		if (h > 0.3) yel = max(yel, 1.0 - step(0.035, length(vec2(lf * 0.148, u - tip + 0.07))));
		base = mix(lin(vec3(0.80, 0.07, 0.09)), lin(vec3(0.99, 0.80, 0.12)), yel) * (0.92 + 0.16 * nz.b);
		rough = 0.38 + 0.12 * fz.b; metal = 0.0;
	} else if (pat == 8) {   // the gauge's face: its scale and coloured band, figures, the maker's line, two screws
		vec2 q = opos.xy / 0.0192; float r = length(q);
		float v = mod(3.92699 - atan(q.y, q.x), 6.28319) / 4.71239;   // round the scale: 0 at its low left, 1 at its low right
		float aa = max(fwidth(r), 0.004);
		vec3 c = vec3(0.93, 0.92, 0.88) * (1.0 - 0.18 * smoothstep(0.75, 1.0, r));
		if (v <= 1.0 && r > 0.64 && r < 0.80) c = v < 0.40 ? vec3(0.20, 0.62, 0.25) : (v < 0.55 ? vec3(0.95, 0.80, 0.15) : (v < 0.72 ? vec3(0.95, 0.50, 0.12) : vec3(0.85, 0.12, 0.10)));
		float ink = 0.0;
		if (v <= 1.0) {
			float dm = abs(fract(v * 50.0 + 0.5) - 0.5) * 0.0942 * r;
			ink = max(ink, (1.0 - smoothstep(0.010 - aa, 0.010 + aa, dm)) * smoothstep(0.83 - aa, 0.83 + aa, r) * (1.0 - smoothstep(0.91 - aa, 0.91 + aa, r)));
			float dM = abs(fract(v * 10.0 + 0.5) - 0.5) * 0.4712 * r;
			ink = max(ink, (1.0 - smoothstep(0.019 - aa, 0.019 + aa, dM)) * smoothstep(0.81 - aa, 0.81 + aa, r) * (1.0 - smoothstep(0.96 - aa, 0.96 + aa, r)));
		}
		for (int i = 0; i < 6; i++) {
			float ai = 3.92699 - 0.94248 * float(i);
			vec2 d = q - vec2(cos(ai), sin(ai)) * 0.52;
			float g = i == 0 ? abs(length(d * vec2(1.25, 1.0)) - 0.05) : min(max(abs(d.x + 0.05), abs(d.y) - 0.055), abs(length((d - vec2(0.045, 0.0)) * vec2(1.25, 1.0)) - 0.05));
			ink = max(ink, 1.0 - smoothstep(0.012 - aa, 0.012 + aa, g));
		}
		ink = max(ink, (1.0 - smoothstep(0.012, 0.02, abs(q.y + 0.42))) * step(abs(q.x), 0.16) * step(0.3, fract(q.x * 14.0)));
		ink = max(ink, 1.0 - smoothstep(0.035, 0.045, min(length(q - vec2(0.14, -0.22)), length(q + vec2(0.14, 0.22)))));
		base = lin(mix(c, vec3(0.06), ink)); rough = 0.35; metal = 0.0;
	} else if (pat == 9) {   // the fuse: burnt away from its tip, blackened behind its burning end, which glows
		float along = COLOR.a; float front = 1.0 - burn;
		if (burn > 0.0 && along > front + 0.004) discard;
		base *= 0.85 + 0.25 * fz.b;
		if (burn > 0.0) {
			float d = front - along;
			base = mix(lin(vec3(0.03, 0.025, 0.02)), base, smoothstep(0.0, 0.12, d));
			glow += vec3(1.0, 0.38, 0.06) * (1.0 - smoothstep(0.0, 0.035, d)) * (2.5 + 1.5 * sin(TIME * 60.0 + along * 40.0));
		}
		extra = 0.0;
	} else if (pat == 10) {   // galvanised steel's spangle
		float sp = tri(opos * 9.0, onrm).a;
		base *= 0.85 + 0.3 * sp; rough = clamp(rough + (sp - 0.5) * 0.25, 0.05, 1.0);
		base = mix(base, base * 1.3, edge * 0.5);
	}
	ALBEDO = albedo_of(base); METALLIC = metal; ROUGHNESS = rough;
	vec3 n = NORMAL; vec3 v = VIEW; float nv = clamp(dot(n, v), 0.0, 1.0);
	vec3 f0 = max(mix(vec3(0.04), base, metal), vec3(0.06));
	vec3 F = f0 + (max(vec3(1.0 - rough), f0) - f0) * pow(1.0 - nv, 5.0);
	EMISSION = albedo_of(studio(reflect(-v, n), rough) * F * env_k * (1.0 - rough * 0.55) + glow);
}
"""
## the bottle's clear plastic: its edges and the light's streaks shine, its middle hardly there; the motor's fire lights it
## from inside (fire, at fire_z along it) and its smoke clouds it (smoke)
const GLASS := """
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, unshaded, fog_disabled;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform float fire = 0.0;
uniform float fire_z = -0.15;
uniform float smoke = 0.0;
varying vec3 opos;
%s
const vec3 S_TOP = vec3(0.70, 0.76, 0.86); const vec3 S_MID = vec3(0.26, 0.27, 0.31); const vec3 S_BOT = vec3(0.05, 0.05, 0.06);
vec3 sky(vec3 d) { return d.y >= 0.0 ? mix(S_MID, S_TOP, pow(d.y, 0.7)) : mix(S_MID, S_BOT, pow(-d.y, 0.5)); }
void vertex() { opos = VERTEX; }
void fragment() {
	vec3 n = FRONT_FACING ? NORMAL : -NORMAL;
	float fr = 0.05 + 0.95 * pow(1.0 - abs(dot(n, VIEW)), 4.0);
	vec3 r = reflect(-VIEW, n);
	vec3 s = sky(r) + vec3(1.6) * smoothstep(0.88, 0.97, dot(r, normalize(vec3(0.45, 0.75, 0.3)))) + vec3(0.9) * smoothstep(0.93, 0.99, dot(r, normalize(vec3(-0.5, 0.6, -0.4))));
	vec3 c = mix(vec3(0.85, 0.93, 0.95) * 0.25, s, fr); float a = 0.06 + fr * 0.8;
	if (smoke > 0.0) {
		float sn = texture(noise_tex, vec2(opos.z * 6.0 + TIME * 0.15, atan(opos.y - 0.042, opos.x) * 0.3 + TIME * 0.05)).b;
		float sm = smoke * smoothstep(0.3, 0.75, sn);
		c = mix(c, vec3(0.62), sm); a = max(a, sm * 0.85);
	}
	if (fire > 0.0) {
		float g = exp(-pow((opos.z - fire_z) / 0.06, 2.0)) * fire;
		vec3 fc = mix(vec3(1.0, 0.45, 0.1), vec3(1.0, 0.95, 0.8), clamp(g - 0.4, 0.0, 1.0));
		c += fc * g * 1.6; a = max(a, g * 0.75);
	}
	ALBEDO = albedo_of(c); ALPHA = clamp(a, 0.0, 1.0);
}
"""
static var _mats := {}
static func mat(hand := true) -> ShaderMaterial:
	if not _mats.has(hand):
		var sh := Shader.new(); sh.code = SHADER % ["stencil_mode write, compare_always, %d;" % MoonShadow.HAND if hand else "", Gfx.ALBEDO_GLSL]
		var m := ShaderMaterial.new(); m.shader = sh; m.set_shader_parameter("noise_tex", RaceArt.noise_tex())
		m.set_shader_parameter("env_k", 0.9 if hand else 0.6); m.set_shader_parameter("paper_z", 0.0 if hand else FLY_Z); _mats[hand] = m
	return _mats[hand]
## the fuse's own (it burns in each launcher on its own)
static func fuse_mat() -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = mat(true).shader; m.set_shader_parameter("noise_tex", RaceArt.noise_tex()); m.set_shader_parameter("env_k", 0.9)
	return m
static var _glass_sh: Shader = null
## the bottle's (each launcher's own: its fire and smoke are its own)
static func glass_mat() -> ShaderMaterial:
	if _glass_sh == null: _glass_sh = Shader.new(); _glass_sh.code = GLASS % Gfx.ALBEDO_GLSL
	var m := ShaderMaterial.new(); m.shader = _glass_sh; m.set_shader_parameter("noise_tex", RaceArt.noise_tex())
	return m
static var _spark_m: Material = null
## the sparks' streaks: a soft line brightest at its head, in each spark's colour laid over what is behind it (added, they
## would only whiten in the room's daylight)
static func _spark_mat() -> Material:
	if _spark_m == null:
		var W := 16; var Hh := 64; var img := Image.create(W, Hh, false, Image.FORMAT_RGBA8)
		for y in Hh:
			var v := (y + 0.5) / Hh
			for x in W: var u := (x + 0.5) / W; img.set_pixel(x, y, Color(1, 1, 1, pow(1.0 - absf(2.0 * u - 1.0), 1.5) * (0.25 + 0.75 * pow(v, 1.5))))
		img.generate_mipmaps()
		var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_texture = ImageTexture.create_from_image(img)
		m.vertex_color_use_as_albedo = true; m.vertex_color_is_srgb = true; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.disable_fog = true; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		_spark_m = Gfx.see_through(m)
	return _spark_m
## a flash of light (the flint's, the fuse's ember, the motor's, the muzzle's...): a picture added onto what is behind it,
## turned to face you (or not: the muzzle's tongue of flame along it)
static func _flash(parent: Node3D, name: String, tex: Texture2D, facing := true, mesh: Mesh = null) -> MeshInstance3D:
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_texture = tex
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; m.disable_fog = true; m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	if facing: m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; m.billboard_keep_scale = true
	var mi := MeshInstance3D.new(); mi.name = name; mi.mesh = mesh if mesh != null else MuzzleFlash._quad(0.5); mi.material_override = Gfx.see_through(m)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.set_meta("no_clear", true); mi.visible = false; parent.add_child(mi)
	return mi

# ---------------- the launcher ----------------
static func _mi(parent: Node3D, key: String, make: Callable, m: Material, name: String) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); mi.mesh = M4Art.built(key, make); mi.material_override = m; mi.name = name
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; parent.add_child(mi); return mi

## the launcher in your hands: its parts as nodes the motion moves (pose), loaded
static func build() -> Node3D:
	var g := Node3D.new(); var art := mat(true)
	_mi(g, "bt_front", front, art, "front"); _mi(g, "bt_rear", rear, art, "rear")
	var gm := glass_mat(); g.set_meta("glass_mat", gm); _mi(g, "bt_bottle", bottle, gm, "glass")
	var G := Node3D.new(); G.name = "gauge"; G.position = GAUGE_AT; G.rotation.y = GAUGE_YAW; g.add_child(G)
	_mi(G, "bt_gauge", gauge, art, "case"); var nd := _mi(G, "bt_needle", needle, art, "needle"); nd.position.z = 0.0025
	_mi(G, "bt_gauge_glass", gauge_glass, RaceArt.glass(Color(0.85, 0.9, 1.0, 0.04)), "gauge_glass")
	_mi(g, "bt_rhand", right_hand, art, "rhand"); _mi(g, "bt_rarm", right_arm, art, "rarm")
	_mi(g, "bt_hammer", hammer, art, "hammer").position = HAMMER_AT; _mi(g, "bt_trigger", trigger, art, "trigger").position = TRIGGER_AT
	_mi(g, "bt_gear", gear, art, "gear").position = GEAR_AT; _mi(g, "bt_ring", ring, art, "ring").position = RING_AT
	_mi(g, "bt_lever", lever, art, "lever").position = LEVER_AT; _mi(g, "bt_spring", spring, art, "spring")
	var R := Node3D.new(); R.name = "rocket"; g.add_child(R)
	_mi(R, "bt_rocket", rocket, art, "body"); var fm := fuse_mat(); g.set_meta("fuse_mat", fm); _mi(R, "bt_fuse", fuse, fm, "fuse")
	var H := Node3D.new(); H.name = "lhand"; g.add_child(H)
	_mi(H, "bt_lgrip", left_grip, art, "grip"); _mi(H, "bt_lpinch", left_pinch, art, "pinch").set_meta("no_clear", true)   # (in the rocket's frame: aimed, it is not there)
	var sp := MeshInstance3D.new(); sp.name = "sparks"; sp.mesh = ArrayMesh.new(); sp.material_override = _spark_mat(); sp.visible = false; sp.set_meta("no_clear", true)
	sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; sp.custom_aabb = AABB(Vector3(-4, -4, -6), Vector3(8, 8, 8)); g.add_child(sp)
	_flash(g, "flint_core", MuzzleFlash._core_tex())
	for i in 3: _flash(g, "flint_s%d" % i, MuzzleFlash._star_tex(4 + i))
	_flash(g, "ember", MuzzleFlash._core_tex()); _flash(g, "motor", MuzzleFlash._fire_tex(0)); _flash(g, "muzzle", MuzzleFlash._fire_tex(1)); _flash(g, "mouth", MuzzleFlash._fire_tex(2))
	_flash(g, "cone", MuzzleFlash._tongue_tex(0), false, MuzzleFlash._cone_mesh())
	pose(g, -1.0, 1.0, 1.0, 9.0)
	return g

static func _ease(u: float) -> float:
	var t := clampf(u, 0.0, 1.0); return t * t * (3.0 - 2.0 * t)
## how far the fuse has burnt down (0..1) s seconds after the trigger
static func burnt(s: float) -> float: return clampf((s - 0.03) / (FUSE - 0.03), 0.0, 1.0)
## your left hand letting go of the foregrip (u 0: on it, 1: gone down out of the way), turning about its hold
static func _let_go(u: float) -> Transform3D:
	var b := Basis.from_euler(AWAY_ROT * u); return Transform3D(b, FG - b * FG + AWAY * u)

## the sparks: [birth, life, start, velocity, gravity, drag, width, hot colour, cool colour] (made once, the same each shot):
## a shower off the flint wheel up and back onto the fuse, the fuse's own spitting as it burns, a fan out of the muzzle with
## the rocket, a spray back out of the bottle's mouth
static var _sparks: Array = []
static func sparks() -> Array:
	if not _sparks.is_empty(): return _sparks
	var r := RandomNumberGenerator.new(); r.seed = 1450
	var hot := Color(1.0, 0.88, 0.45); var cool := Color(1.0, 0.42, 0.05)
	var rnd := func() -> Vector3:
		var v := Vector3(r.randf_range(-1, 1), r.randf_range(-1, 1), r.randf_range(-1, 1)); return v.normalized() if v.length() > 0.05 else Vector3.UP
	for i in 36:
		var d: Vector3 = (Vector3(0.25, 0.75, 0.6).normalized() + rnd.call() * 0.6).normalized()
		_sparks.push_back([r.randf_range(0.02, 0.19), r.randf_range(0.05, 0.15), FLINT, d * r.randf_range(0.6, 1.6), 3.0, 1.5, 0.0022, hot, cool])
	for i in 16:
		var b := r.randf_range(0.03, FUSE); var d: Vector3 = (Vector3(0, 0.6, 0.2) + rnd.call() * 0.8).normalized()
		_sparks.push_back([b, r.randf_range(0.06, 0.14), ROCKET_AT + fuse_point(1.0 - burnt(b)), d * r.randf_range(0.3, 0.9), 2.0, 2.0, 0.0017, hot, cool])
	for i in 48:
		var u := r.randf(); var d: Vector3 = (Vector3.FORWARD + rnd.call() * 0.45).normalized()
		_sparks.push_back([FUSE + 0.02 + 0.12 * u * u, r.randf_range(0.12, 0.3), EXIT, d * r.randf_range(4.0, 9.0), 2.0, 4.0, 0.0055, hot, cool])
	for i in 20:
		var a := r.randf() * TAU; var o := Vector3(cos(a), sin(a), 0.0) * 0.02
		_sparks.push_back([FUSE + 0.06 * r.randf(), r.randf_range(0.08, 0.2), MOUTH + o + Vector3(0, 0, 0.004), (o.normalized() * 0.6 + Vector3(0, 0.5, 1.0)).normalized() * r.randf_range(1.0, 3.0),
			2.0, 3.0, 0.0035, hot, cool])
	return _sparks
## where a spark is, a seconds after it flew (slowed by the air, falling)
static func _spark_at(q: Array, a: float) -> Vector3:
	var k: float = q[5]; var e := (1.0 - exp(-k * a)) / k
	return (q[2] as Vector3) + (q[3] as Vector3) * e - Vector3(0.0, float(q[4]) * (a - e) / k, 0.0)
## the sparks in flight s seconds after the trigger, drawn as streaks (two crossed cards each, from where it was a moment
## ago to where it is); how many. (list: another toy's sparks, as sparks() makes them: TorchArt's strike)
static func _draw_sparks(mi: MeshInstance3D, s: float, on: bool, list: Array = []) -> int:
	var m := mi.mesh as ArrayMesh; m.clear_surfaces(); mi.visible = false
	if not on: return 0
	var vs := PackedVector3Array(); var cs := PackedColorArray(); var uv := PackedVector2Array(); var idx := PackedInt32Array(); var n := 0
	for q: Array in (sparks() if list.is_empty() else list):
		var a := s - float(q[0]); var life: float = q[1]
		if a <= 0.0 or a >= life: continue
		var head := _spark_at(q, a); var tail := _spark_at(q, maxf(0.0, a - 0.018)); var d := head - tail
		if d.length() < 0.0005: d = (q[3] as Vector3).normalized() * 0.0005; tail = head - d
		var t := d.normalized(); var x := t.cross(Vector3.UP)
		if x.length() < 0.1: x = t.cross(Vector3.RIGHT)
		x = x.normalized(); var y := t.cross(x); var w: float = float(q[6]) * 0.5
		var kk := a / life; var c: Color = (q[7] as Color).lerp(q[8], kk); c.a = 1.0 - kk * kk
		for sd: Vector3 in [x, y]:
			var o := vs.size()
			vs.append_array(PackedVector3Array([tail - sd * w, tail + sd * w, head + sd * w, head - sd * w]))
			uv.append_array(PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]))
			cs.append_array(PackedColorArray([c, c, c, c])); idx.append_array(PackedInt32Array([o, o + 1, o + 2, o, o + 2, o + 3]))
		n += 1
	if n > 0:
		var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = vs; arr[Mesh.ARRAY_COLOR] = cs; arr[Mesh.ARRAY_TEX_UV] = uv; arr[Mesh.ARRAY_INDEX] = idx
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); mi.visible = true
	return n
## a flash shown (where, how big, its colour) or not
static func _show(g: Node3D, name: String, on: bool, at := Vector3.ZERO, size := 0.0, col := Color.WHITE) -> void:
	var mi: MeshInstance3D = g.get_node(name); mi.visible = on and size > 0.0 and col.a > 0.0
	if mi.visible: mi.position = at; mi.scale = Vector3.ONE * size; Gfx.tint(mi.material_override, col)

## how it looks now: f how far a reload has got (-1: not reloading), mag the rockets in it of max (one), s the seconds since
## the trigger was pulled (it goes on counting through a reload). Returns what it shows, for the checks and for main (its
## light): {hammer, trigger (their turns), rocket (one shown), rocket_at (its tail), burn (the fuse burnt, 0..1), fire and
## smoke (in the bottle), needle (the gauge, 0..1 of its scale), spin (the flint wheel's turns done, 0..1), sparks (in
## flight), grip (your left hand on the foregrip, else pinching a rocket), in (how far the rocket is pushed in), launch (the
## flame out of the muzzle), light and light_at (the light the fire throws: how bright, where)}
static func pose(g: Node3D, f: float, mag: float, _max_mag: float, s: float) -> Dictionary:
	var after := f < 0.0 and mag <= 0.0   # (one rocket at a time: a shot leaves it empty, and the motion after it runs)
	var R: Node3D = g.get_node("rocket"); var H: Node3D = g.get_node("lhand")
	var ham := 0.0; var trig := 0.0; var pulse := 0.0; var spin := 0.0; var burn := 0.0; var fire := 0.0; var fire_z := -0.15; var smoke := 0.0
	var ndl := 0.18 if mag > 0.0 else 0.08; var rk_on := mag > 0.0; var rk := Transform3D(Basis.IDENTITY, ROCKET_AT)
	var grip := true; var hand := Transform3D.IDENTITY; var ins := 1.0 if mag > 0.0 else 0.0
	if after:
		ham = HAMMER_DOWN * _ease(s / 0.03)   # the hammer falls, the trigger is pulled and let go
		trig = -0.22 * _ease(s / 0.03) * (1.0 - _ease((s - 0.12) / 0.06))
		pulse = _ease(s / 0.03) * (1.0 - _ease((s - 0.1) / 0.15))   # the lever kicks, the spring is pressed
		if s > 0.02: spin = 1.0 - exp(-(s - 0.02) / 0.1)   # the flint wheel spun (three turns, the ring two)
		burn = burnt(s)
		if s < FUSE: rk_on = true
		elif s < LAUNCH: rk_on = true; var u := (s - FUSE) / SLIDE; rk.origin.z -= 0.20 * u * u   # the motor caught: off along the bottle
		if s > 0.03 and s < FUSE: fire = 0.18 * (0.75 + 0.25 * sin(s * 90.0))   # the fuse's glow at the bottle's mouth...
		fire = maxf(fire, 1.3 * _ease((s - (FUSE - 0.03)) / 0.04) * (1.0 - _ease((s - FUSE - 0.06) / 0.19)))   # ...the motor's fire filling it, going with the rocket
		fire_z = lerpf(-0.17, -0.40, _ease((s - FUSE) / (SLIDE + 0.02)))
		smoke = 0.9 * _ease((s - FUSE) / 0.06) * exp(-maxf(0.0, s - FUSE - 0.06) / 0.9)   # its smoke left in it, clearing
		if s < FUSE: ndl = lerpf(0.18, 0.42, _ease(s / FUSE))   # the needle creeps up, jumps as the motor catches and falls back shaking
		elif s < FUSE + 0.04: ndl = lerpf(0.42, 0.92, _ease((s - FUSE) / 0.04))
		else: var t := s - FUSE - 0.04; ndl = 0.08 + 0.84 * exp(-3.2 * t) * (0.85 + 0.15 * cos(22.0 * t))
	elif f >= 0.0:
		ham = HAMMER_DOWN * (1.0 - _ease((f - COCK.x) / (COCK.y - COCK.x)))   # cocked again as your hand goes back to the foregrip
		ndl = lerpf(0.08, 0.18, _ease((f - float(RL[2])) / 0.08))
		rk_on = f >= float(RL[0]); ins = 0.0
		var b0 := Basis.from_euler(TILT); var start := Vector3(0.0, BORE_Y, NOSE_IN.x) + b0 * Vector3(0.0, 0.0, ROCKET_LEN)
		if f < float(RL[0]): hand = _let_go(_ease(f / float(RL[0])))   # your hand off the foregrip, down out of the way
		elif f < float(RL[1]):   # the next rocket brought up to the bottle's mouth, pinched by its tail
			var u := _ease((f - float(RL[0])) / (float(RL[1]) - float(RL[0]))); grip = false
			rk = Transform3D(Basis.from_euler(TILT * (1.0 + 0.8 * (1.0 - u))), (start + PICK).lerp(start, u) + Vector3(-0.03, 0.05, 0.0) * sin(PI * u)); hand = rk
		elif f < float(RL[2]):   # pushed in, nose first, straightening as it goes
			var e := _ease((f - float(RL[1])) / (float(RL[2]) - float(RL[1]))); grip = false; ins = e
			var b := Basis.from_euler(TILT * (1.0 - e) * (1.0 - e)); rk = Transform3D(b, Vector3(0.0, BORE_Y, lerpf(NOSE_IN.x, NOSE_IN.y, e)) + b * Vector3(0.0, 0.0, ROCKET_LEN)); hand = rk
		elif f < float(RL[3]): grip = false; ins = 1.0; hand = rk   # held home a moment
		elif f < float(RL[4]):   # let go: your hand back and down from it
			var u := _ease((f - float(RL[3])) / (float(RL[4]) - float(RL[3]))); grip = false; ins = 1.0
			hand = Transform3D(Basis.from_euler(Vector3(0.4, 0.3, 0.2) * u), ROCKET_AT + Vector3(-0.05, -0.14, 0.08) * u)
		else: ins = 1.0; hand = _let_go(1.0 - _ease((f - float(RL[4])) / (float(RL[5]) - float(RL[4]))))   # and back on the foregrip
	(g.get_node("hammer") as Node3D).rotation.x = ham; (g.get_node("trigger") as Node3D).rotation.x = trig
	(g.get_node("lever") as Node3D).rotation.x = -0.3 * pulse
	(g.get_node("spring") as Node3D).transform = Transform3D(spring_basis() * Basis.from_scale(Vector3(1.0, 1.0, 1.0 - 0.3 * pulse)), spring_at())
	(g.get_node("gear") as Node3D).rotation.x = -6.0 * PI * spin; (g.get_node("ring") as Node3D).rotation.z = -4.0 * PI * spin
	(g.get_node("gauge/needle") as Node3D).rotation.z = 2.356 - 4.712 * ndl
	R.visible = rk_on; R.transform = rk
	H.transform = hand; (H.get_node("grip") as Node3D).visible = grip; (H.get_node("pinch") as Node3D).visible = not grip
	(g.get_meta("fuse_mat") as ShaderMaterial).set_shader_parameter("burn", burn if rk_on else 0.0)
	var gm: ShaderMaterial = g.get_meta("glass_mat"); gm.set_shader_parameter("fire", fire); gm.set_shader_parameter("fire_z", fire_z); gm.set_shader_parameter("smoke", smoke)
	# the flashes, the sparks and the light they throw
	var nsp := _draw_sparks(g.get_node("sparks"), s, after and s < LAUNCH + 0.4)
	var flick := 0.75 + 0.25 * sin(s * 157.0) * sin(s * 61.0); var ember := ROCKET_AT + fuse_point(1.0 - burn); var light := 0.0; var light_at := Vector3.ZERO
	_show(g, "flint_core", after and s > 0.02 and s < 0.19, FLINT, 0.03 * flick, Color(1.0, 0.9, 0.7, 0.9))
	var star := int(floor(s * 60.0)) % 3
	for i in 3: _show(g, "flint_s%d" % i, after and s > 0.02 and s < 0.17 and i == star, FLINT, 0.045 * flick, Color(1.0, 0.8, 0.5, 0.85))
	_show(g, "ember", after and s > 0.03 and s < FUSE, ember, 0.016 * flick, Color(1.0, 0.7, 0.3, 0.95))
	_show(g, "motor", after and s >= FUSE and s < LAUNCH + 0.01, rk.origin + Vector3(0.0, 0.0, 0.01), 0.07 * flick, Color(1.0, 0.75, 0.4, 0.9))
	var mz := _ease((s - FUSE - 0.02) / 0.1)
	_show(g, "muzzle", after and s >= FUSE + 0.02 and s < FUSE + 0.12, EXIT + Vector3(0.0, 0.0, -0.03), lerpf(0.09, 0.16, mz), Color(1.0, 0.8, 0.55, 1.0 - mz))
	var cone: MeshInstance3D = g.get_node("cone"); cone.visible = after and s >= FUSE + 0.02 and s < FUSE + 0.09
	if cone.visible: cone.position = EXIT; cone.scale = Vector3(1.6, 1.6, 2.5) * (0.8 + 0.4 * mz); Gfx.tint(cone.material_override, Color(1.0, 0.62, 0.3, 0.7 * (1.0 - _ease((s - FUSE - 0.02) / 0.07))))
	_show(g, "mouth", after and s >= FUSE and s < FUSE + 0.08, MOUTH + Vector3(0.0, 0.0, 0.012), 0.07 * (1.0 + (s - FUSE) * 6.0), Color(1.0, 0.7, 0.4, 0.8 * (1.0 - (s - FUSE) / 0.08)))
	if after:
		if s > 0.02 and s < 0.19: light = 0.8 * flick; light_at = FLINT
		elif s > 0.03 and s < FUSE: light = 0.35 * flick; light_at = ember
		if s >= FUSE and s < FUSE + 0.15: var t := 1.0 - (s - FUSE) / 0.15; light = 3.5 * t * t; light_at = Vector3(0.0, BORE_Y, -0.30)
	return {"hammer": ham, "trigger": trig, "rocket": rk_on, "rocket_at": rk.origin, "burn": burn, "fire": fire, "smoke": smoke, "needle": ndl, "spin": spin, "sparks": nsp,
		"grip": grip, "in": ins, "launch": after and s >= FUSE + 0.02 and s < FUSE + 0.12, "light": light, "light_at": light_at}

## how many of a period's beats fall in a window between two moments (the smoke let out on each)
static func _ticks(prev: float, s: float, a: float, b: float, step: float) -> int:
	var lo := maxf(prev, a); var hi := minf(s, b)
	if hi <= lo: return 0
	return int(floor((hi - a) / step)) - int(floor((lo - a) / step))
## its smoke, let out into the gun's smoke (GunSmoke, in the lens's space: xf the toy's place in it) s seconds after the
## trigger, dt since the last: a thread off the burning fuse, a cloud back out of the bottle's mouth as the motor catches and
## one out of the muzzle after the rocket, then wisps curling up out of both, fewer and fainter. Each only in its own time
## (coming back to the launcher long after a shot lets nothing out for the time it missed)
static func smoke(g: Node3D, s: float, _dt: float, sm: GunSmoke, xf: Transform3D) -> void:
	var prev: float = g.get_meta("smoke_s", 9.0)
	if s < prev: prev = -0.001   # a new shot
	elif s - prev > 0.2: prev = s
	g.set_meta("smoke_s", s)
	if prev >= LAUNCH + 3.0: return
	var r := RandomNumberGenerator.new(); r.seed = int(s * 1000.0) * 31 + 7
	for i in _ticks(prev, s, 0.04, FUSE, 0.025):
		sm.emit(xf * (ROCKET_AT + fuse_point(1.0 - burnt(s))), xf.basis * Vector3(r.randf_range(-0.03, 0.03), 0.12, 0.03), 0.9, 0.012, 0.05, 0.35, "fuse", 0.6)
	if prev < FUSE and s >= FUSE:
		for i in 4: sm.emit(xf * (MOUTH + Vector3(r.randf_range(-0.01, 0.01), r.randf_range(0.0, 0.015), 0.01)), xf.basis * Vector3(r.randf_range(-0.1, 0.1), 0.25, 0.35), 1.4, 0.04, 0.2, 0.5, "cloud", 0.5)
	if prev < FUSE + 0.02 and s >= FUSE + 0.02:
		for i in 7: sm.emit(xf * (EXIT + Vector3(0.0, 0.0, -0.02 * i)), xf.basis * Vector3(r.randf_range(-0.14, 0.14), r.randf_range(0.0, 0.18), -r.randf_range(0.6, 2.0)), 1.7, 0.05, 0.42, 0.55, "cloud", 0.3)
	for i in _ticks(prev, s, FUSE + 0.15, FUSE + 2.8, 0.06):
		var k := 1.0 - (s - FUSE - 0.15) / 2.65
		sm.emit(xf * (EXIT + Vector3(0.0, 0.004, 0.0)), xf.basis * Vector3(r.randf_range(-0.02, 0.02), 0.1, -0.02), 1.8, 0.015, 0.07, 0.3 * k, "wisp", 0.8)
	for i in _ticks(prev, s, FUSE + 0.2, FUSE + 2.4, 0.1):
		var k := 1.0 - (s - FUSE - 0.2) / 2.2
		sm.emit(xf * (MOUTH + Vector3(0.0, 0.02, 0.006)), xf.basis * Vector3(r.randf_range(-0.02, 0.02), 0.09, 0.01), 1.6, 0.015, 0.06, 0.25 * k, "wisp", 0.8)
