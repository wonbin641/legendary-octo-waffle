class_name TorchArt
extends RefCounted
## Stage 5's toy flamethrower (장난감 화염방사기) as the photographs show it (1.47.0): a gas can (red and blue, SUNA on
## it, a badge with a crown) laid in a cradle on top of an iron rail, held by two iron straps (each hinged on the right and
## latched on the left, a screw in an ear on its top), its back in a round cup on an iron block with a coil spring in it and
## a knurled brass knob on top, its valve forward into a steel connector; ahead of it a brass fitting, a brass bracket down
## to the copper pipe under it (a big slotted screw), a collar and a nut, and the burner: a brass tube blued and purpled by
## the heat toward its mouth, three rings of holes round it, the copper pipe coming out of its underside and back under
## everything to the rail; on top of the valve train a brushed chrome lighter (its lid hinged at the front and open over
## the burner, its chimney with its holes, its wheel, its wick) on a brass saddle; under the rail a dark olive polymer grip
## with stippled panels, its guard and its trigger; out of the block's back two copper tubes for a stock, on brass fittings.
## Black-gloved hands: your right round the grip, its first finger on the trigger; your left out of sight till you reload.
## As the moving pictures show it: the lighter's lid flicked open, the wheel struck (a shower of sparks), its little flame
## burning on the wick (the pilot: lit while the can has gas); the trigger lets the gas out of the burner in a roar of
## flame (a blue root, an orange tongue, the mouth glowing, the fire rolling out into the room: Fx.torch_flame), the
## burner's mouth going red with the heat, heat and smoke off it after. A reload changes the can where it lies: your left
## hand shuts the lid (the pilot goes out), flips each strap's latch and the straps swing open, takes the can, pushes it
## back against the spring off the valve, lifts its front out of the cradle and takes it away; brings the next one, sets its
## back in the cup, its front down, lets the spring push it home onto the valve; presses each strap shut, flicks the lid
## open and strikes the wheel: the pilot lights again.
## Measured from the photograph's side view (2000 x 1342, from the left: the burner's mouth at x 347, your hand's hold at
## x 1295, y 800), 0.45 mm a pixel. ArtKit's shapes in a shader of its own (aged iron, copper and brass, the polymer and its
## stippling, the glove, the can's printed label, brushed chrome and tinplate, the burner's heat colours and holes, knurling,
## the wick, the chimney's holes). The toy's own frame, as every toy's: x to the right, y up, the muzzle toward -z, your
## hand's hold at 0.

const S := 0.00045
static func zp(px: float) -> float: return (px - 1295.0) * S
static func yp(py: float) -> float: return (800.0 - py) * S
## the side view's pixels [x, y] as the toy's own [z, y]
static func _px(pts: Array) -> Array:
	var out: Array = []
	for q: Array in pts: out.push_back([zp(float(q[0])), yp(float(q[1]))])
	return out

const BURN_Y := 0.0563                  # the burner's axis over your hand's hold, its radius, its mouth
const BURN_R := 0.0293
const MOUTH_Z := -0.4264
const EXIT := Vector3(0.0, BURN_Y, -0.43)   # just out of the burner's mouth: the fire's root
const SHOT_OUT := 0.7
## where the fire starts in the room: as far out from your eye as any shot's (Guns.muzzle), on the line from your eye to
## the burner's mouth, so the fire is seen to come out of it
static func shot_from(eye: Vector3, xf: Transform3D) -> Vector3: var at := xf * EXIT; return eye + (at - eye).normalized() * SHOT_OUT
const LIGHT_COL := Color(1.0, 0.6, 0.28)
const CAN_Y := 0.0615                   # the can's axis; its radius; its back end (its frame's origin, the can along -z from it)
const CAN_R := 0.0369
const CAN_Z := 0.0022
const CAN_L := 0.1845                   # its label's length (from its back end to its front seam)
const CAN_AT := Vector3(0.0, CAN_Y, CAN_Z)
const STRAP_Z := [-0.1440, -0.0270]     # the straps' middles, how wide, the radius they go round at
const STRAP_W := 0.0225
const BAND_R := 0.0382
const HINGE := Vector2(0.0225, 0.020)   # each strap's hinge on the rail's right [x, y]; swung open this far about it
const STRAP_OPEN := -1.9
const TRIGGER_AT := Vector3(0.0, 0.0036, -0.0527)
const LID_AT := Vector3(0.0, 0.0905, -0.288); const LID_OPEN := -2.68   # the lighter's lid: its hinge at the case's front top; open
const LID_H := 0.0305; const CASE_L := 0.0697; const CASE_T := 0.020    # (its height, the case's length and thickness)
const WHEEL_AT := Vector3(0.0, 0.1050, -0.2390); const WHEEL_R := 0.0068
const FLINT := Vector3(0.0, 0.0985, -0.2405)   # where the flint meets the wheel: the sparks' start
const WICK_AT := Vector3(0.0, 0.115, -0.2566)  # the wick's top
const PILOT_AT := Vector3(0.0, 0.1158, -0.2566)   # the pilot flame's foot; how big it is (wide, tall)
const PILOT_SIZE := Vector2(0.017, 0.044)
const KNOB_AT := Vector3(0.0, 0.0923, 0.0473); const KNOB_TILT := 0.15   # the knob on the top fitting at the block's back, leaning back
const SPRING_Z := Vector2(0.0162, 0.0035)      # the spring in the cup: from the back disc forward to
const RAKE := 0.39                             # the grip's rake back from upright
const GRIP_O := Vector3(0.0, 0.0036, 0.0); const GD := Vector3(0.0, -0.9249, 0.3802); const GF := Vector3(0.0, -0.3802, -0.9249)   # the grip's frame: down it, to its front
const RELOAD := 2.4                     # a reload's seconds (Weapons.EXTRA.flame.reload: the strike's sparks are timed by it)
const FIRE_T := 0.075                   # after a shot the fire is out of the burner this long (the next comes at 0.05 s)
## a reload (how far along, 0..1): the lid pushed shut (the pilot out as it shuts); each strap's latch flipped (and the
## strap swinging open after it); your hand round the can; the can pushed back against its spring, its front lifted, taken
## away; the next brought, its back set in the cup and its front down, let go home; each strap pressed shut; the lid
## flicked open; the wheel struck (the pilot lit at its end)
const R_LID := Vector2(0.05, 0.10)
const R_LATCH := [0.14, 0.19]
const R_SWING := 0.08
const R_GRAB := 0.26
const R_BACK := Vector2(0.28, 0.32)
const R_LIFT := Vector2(0.32, 0.38)
const R_AWAY := Vector2(0.38, 0.50)
const R_BRING := Vector2(0.50, 0.60)
const R_SEAT := Vector2(0.60, 0.65)
const R_HOME := Vector2(0.65, 0.69)
const R_SHUT := [0.75, 0.80]
const R_FLICK := Vector2(0.84, 0.87)
const R_STRIKE := Vector2(0.89, 0.92)
const SLIDE := 0.010                    # how far the can is pushed back off the valve; how far its front is lifted (radians)
const LIFT := 0.42
const CAN_AWAY := Vector3(-0.21, -0.19, 0.07)   # where the can goes to (and the next comes from), out of sight below on the left

# what each surface is (UV2.x in the mesh): the shader's patterns (IRON and PLAIN as BottleArt's: its screws are drawn here too)
const PLAIN := 0; const IRON := 1; const COPPER := 2; const BRASS := 3; const POLY := 4; const STIPPLE := 5; const GLOVE := 6; const LABEL := 7
const CHROME := 8; const BURNER := 9; const KNURL := 10; const WICK := 11; const CHIMNEY := 12
const C_IRON := Color("4a4236"); const C_STEEL := Color("4c4f53"); const C_COPPER := Color("c27f60"); const C_BRASS := Color("bf9c68")
const C_POLY := Color("35382f"); const C_GLOVE := Color("18191b"); const C_SLEEVE := Color("222a37"); const C_CHROME := Color("c5c8cb")
const C_TIN := Color("b7babd"); const C_DARK := Color("0c0c0d"); const C_WICK := Color("e2dac8"); const C_BURNER := Color("b39a7c")

# ---------------- the shapes ----------------
## a round-headed screw on a face whose way out is d, its slot across (in its own metal)
static func _screw(k: ArtKit, p: Vector3, d: Vector3, r: float, col := C_STEEL, pat := IRON) -> void:
	k.paint(col, 0.85, 0.36, pat); k.dome(p, d, r, r * 0.5, 14)
	k.paint(C_DARK, 0.2, 0.7, PLAIN); k.toward(p + d * (r * 0.38), d); k.rbox(Vector3(r * 1.7, r * 0.3, r * 0.3), Vector3.ZERO, 0.0001, 1); k.pop()
static func _v3(zy: Array, x := 0.0) -> Array:
	var out: Array = []
	for q: Array in zy: out.push_back(Vector3(x, float(q[1]), float(q[0])))
	return out
## a point in the grip's frame: across it, down it, toward its front
static func _g(gx: float, gd: float, gf: float) -> Vector3: return GRIP_O + Vector3(gx, 0.0, 0.0) + GD * gd + GF * gf

## the burner's outline: [radius, metres forward of its back]: its back drawn in to the nut, its body, the lip of its mouth,
## back in along its inside to its floor
const BURN_PROF := [[0.0122, 0.0], [0.0122, 0.009], [0.016, 0.0105], [0.024, 0.0135], [0.028, 0.0165], [0.0293, 0.020], [0.0293, 0.1105], [0.0291, 0.1125],
	[0.0283, 0.1134], [0.0268, 0.1134], [0.0262, 0.112], [0.0262, 0.030], [0.010, 0.027], [0.0, 0.026]]
const GRIP := [[1210, 788], [1222, 828], [1232, 848], [1246, 868], [1254, 886], [1256, 900], [1260, 915], [1268, 935], [1278, 955], [1288, 975], [1298, 988], [1318, 994],
	[1350, 994], [1385, 989], [1410, 980], [1426, 965], [1435, 945], [1436, 925], [1430, 900], [1418, 872], [1404, 845], [1390, 815], [1378, 788]]
const GRIP_PANEL := [[1262, 870], [1270, 900], [1280, 930], [1292, 955], [1305, 972], [1330, 978], [1372, 975], [1400, 965], [1414, 945], [1414, 915], [1405, 885],
	[1392, 858], [1378, 835], [1300, 840]]
const GUARD := [[1058, 790], [1058, 822], [1064, 834], [1078, 838], [1190, 838], [1208, 834], [1222, 826]]
const STOCK_HI := [Vector3(-0.003, 0.0702, 0.079), Vector3(-0.003, 0.0702, 0.0827), Vector3(-0.003, 0.0711, 0.105), Vector3(-0.003, 0.0730, 0.140), Vector3(-0.003, 0.0748, 0.180),
	Vector3(-0.003, 0.0758, 0.215), Vector3(-0.003, 0.0762, 0.2405)]
const STOCK_LO := [Vector3(0.003, 0.0376, 0.079), Vector3(0.003, 0.0376, 0.0827), Vector3(0.003, 0.0370, 0.101), Vector3(0.003, 0.0333, 0.137), Vector3(0.003, 0.0283, 0.173),
	Vector3(0.003, 0.0254, 0.209), Vector3(0.003, 0.0238, 0.235), Vector3(0.003, 0.0232, 0.2585)]

## the burner (its own material: the heat and the fire in it are its own)
static func burner(k: ArtKit) -> void:
	k.paint(C_BURNER, 0.85, 0.3, BURNER); M4Art.bore(k, -0.3128, BURN_PROF, 48, BURN_Y, 0.0, 0.0, TAU, false)

## the fixed parts ahead of the can: the burner's nut and collar, the bracket, the fitting, the steel connector the can's
## valve goes into, the copper pipe under them with its nuts; the lighter's case, saddle, chimney, wick and the ears its
## wheel turns in
static func front(k: ArtKit) -> void:
	k.paint(C_BRASS, 0.9, 0.3, BRASS)
	BottleArt._hex(k, Vector3(0, BURN_Y, -0.3015), Vector3.FORWARD, 0.0135, 0.0113)
	M4Art.bore(k, -0.2858, [[0.0118, 0.0], [0.0124, 0.0008], [0.0124, 0.0149], [0.0118, 0.0157]], 28, BURN_Y)
	k.rbox(Vector3(0.016, 0.0608, 0.0225), Vector3(0, 0.0394, -0.27455), 0.0016, 2)   # the bracket, its big screw through the pipe each side
	for sx: float in [-1.0, 1.0]: _screw(k, Vector3(sx * 0.008, 0.0248, -0.2768), Vector3(sx, 0, 0), 0.0068, C_BRASS, BRASS)
	k.paint(C_BRASS, 0.9, 0.3, BRASS)
	BottleArt._hex(k, Vector3(0, BURN_Y, -0.2493), Vector3.FORWARD, 0.0127, 0.014)
	M4Art.bore(k, -0.2273, [[0.0086, 0.0], [0.0086, 0.0222]], 24, BURN_Y)
	k.paint(C_STEEL.lightened(0.25), 0.9, 0.3, IRON)   # the connector, its two grip rings
	M4Art.bore(k, -0.2140, [[0.0080, 0.0], [0.0088, 0.001], [0.0088, 0.004], [0.0082, 0.005], [0.0082, 0.008], [0.0088, 0.009], [0.0088, 0.0123], [0.0080, 0.0133]], 24, 0.0590)
	k.paint(C_COPPER, 0.9, 0.3, COPPER)   # the pipe: down out of the burner's underside, back under it all to the rail
	k.tube(ArtKit.spline([Vector3(0, 0.0345, -0.3672), Vector3(0, 0.0290, -0.3668), Vector3(0, 0.0246, -0.3610), Vector3(0, 0.0230, -0.3500), Vector3(0, 0.0230, -0.1755)], 4), 0.0068, 16)
	k.paint(C_BRASS, 0.9, 0.3, BRASS)
	BottleArt._hex(k, Vector3(0, 0.023, -0.2903), Vector3.FORWARD, 0.0090, 0.0135)
	BottleArt._hex(k, Vector3(0, 0.023, -0.1835), Vector3.FORWARD, 0.0086, 0.0120)
	M4Art.bore(k, -0.3650, [[0.0074, 0.0], [0.0080, 0.0012], [0.0080, 0.0075], [0.0074, 0.0087]], 16, 0.0275)   # (a sleeve where it leaves the burner)
	k.paint(C_BRASS.darkened(0.1), 0.9, 0.34, BRASS)   # the lighter's saddle on the valve train, screwed down
	k.rbox(Vector3(0.024, 0.0045, 0.056), Vector3(0, 0.0662, -0.254), 0.0012, 1)
	for z: float in [-0.276, -0.232]: _screw(k, Vector3(0, 0.0685, z), Vector3.UP, 0.0024, C_BRASS, BRASS)
	k.paint(C_CHROME, 1.0, 0.3, CHROME, 0, 1.0)   # the case, brushed
	k.rbox(Vector3(CASE_T, 0.0235, CASE_L), Vector3(0, 0.07875, LID_AT.z + CASE_L * 0.5), 0.0028, 3)
	k.paint(C_CHROME.darkened(0.1), 1.0, 0.36, CHIMNEY)   # the chimney (open at its top), its back low under the wheel
	for sx: float in [-1.0, 1.0]: k.rbox(Vector3(0.0008, 0.0285, 0.0315), Vector3(sx * 0.0076, 0.10475, -0.25655), 0.0003, 1)
	k.rbox(Vector3(0.0160, 0.0285, 0.0008), Vector3(0, 0.10475, -0.2719), 0.0003, 1)
	k.rbox(Vector3(0.0160, 0.0075, 0.0008), Vector3(0, 0.09425, -0.2412), 0.0003, 1)
	k.paint(C_CHROME.darkened(0.55), 0.6, 0.6, PLAIN); k.rbox(Vector3(0.0144, 0.001, 0.0299), Vector3(0, 0.0912, -0.25655), 0.0002, 1)   # (its floor, dark)
	k.paint(C_CHROME.darkened(0.15), 1.0, 0.34, CHROME, 0, 0.4)   # the ears the wheel turns in, the rivet through them
	for sx: float in [-1.0, 1.0]: k.rbox(Vector3(0.0010, 0.0150, 0.0112), Vector3(sx * 0.0045, 0.1035, -0.2392), 0.0003, 1)
	k.at(WHEEL_AT + Vector3(0.0056, 0, 0), Vector3(0, 0, PI / 2.0)); k.cyl(0.0014, 0.0014, 0.0112, 10); k.pop()   # (a cylinder turned so: from x down by its length)
	for x0: float in [-0.005, 0.0056]: k.at(Vector3(x0, WHEEL_AT.y, WHEEL_AT.z), Vector3(0, 0, PI / 2.0)); k.cyl(0.0019, 0.0019, 0.0006, 10); k.pop()
	k.paint(C_DARK, 0.3, 0.6, PLAIN); k.rbox(Vector3(0.0034, 0.008, 0.0034), Vector3(0, 0.0945, -0.2405), 0.0008, 1)   # the flint's tube under the wheel
	k.paint(C_WICK, 0.0, 0.9, WICK)   # the wick, burnt at its top
	k.at(Vector3(WICK_AT.x, 0.0915, WICK_AT.z)); k.cyl(0.0023, 0.0021, WICK_AT.y - 0.0915, 10); k.pop()
	k.ball(Vector3(WICK_AT.x, WICK_AT.y, WICK_AT.z), Vector3(0.0021, 0.0016, 0.0021), 10, 5)

## the fixed parts from the can back: the rail (its screws, the straps' hinges and latches), the frame under it, the trigger
## guard, the grip and its panels, the block at the back (its cup round the can's back, the disc behind), the stock's tubes
static func rear(k: ArtKit) -> void:
	k.paint(C_IRON, 0.7, 0.5, IRON); k.rbox(Vector3(0.040, 0.0203, 0.2228), Vector3(0, 0.01465, -0.0641), 0.0016, 2)
	for z: float in [-0.1508, -0.0833, -0.0203, 0.0248]:
		for sx: float in [-1.0, 1.0]: _screw(k, Vector3(sx * 0.020, 0.0146, z), Vector3(sx, 0, 0), 0.0028)
	for z: float in [-0.165, -0.135, 0.040]: _screw(k, Vector3(0, 0.0045, z), Vector3.DOWN, 0.0026)
	for z: float in STRAP_Z:   # the hinge's knuckles on the right, the latch's catch on the left
		k.paint(C_IRON, 0.7, 0.5, IRON)
		for dz: float in [-0.0045, 0.0095]: BottleArt._along(k, Vector3(HINGE.x, HINGE.y, z + dz), Vector3.FORWARD); k.cyl(0.0034, 0.0034, 0.005, 12); BottleArt._done(k)
		k.rbox(Vector3(0.0035, 0.007, 0.024), Vector3(0.0205, HINGE.y - 0.002, z), 0.0008, 1)
		k.rbox(Vector3(0.0032, 0.0085, 0.010), Vector3(-0.0212, 0.0185, z), 0.0008, 1)
		k.at(Vector3(-0.0236, 0.0205, z), Vector3(0, 0, 0.0)); k.rbox(Vector3(0.0022, 0.0036, 0.007), Vector3.ZERO, 0.0006, 1); k.pop()
	k.paint(C_POLY, 0.0, 0.7, POLY)   # the frame under the rail, the guard, the grip, its stippled panels
	k.rbox(Vector3(0.030, 0.008, 0.153), Vector3(0, 0.002, -0.0383), 0.002, 2)
	k.sweep(ArtKit.spline(_v3(_px(GUARD)), 4), ArtKit.rrect(0.0085, 0.016, 0.0028, 2), Vector2.ONE, Vector3.RIGHT)
	BottleArt._side(k, _px(GRIP), 0.032, 0.008)
	k.paint(C_POLY.darkened(0.12), 0.0, 0.85, STIPPLE)
	for sx: float in [-1.0, 1.0]: BottleArt._side(k, _px(GRIP_PANEL), 0.0015, 0.0005, sx * 0.0162)
	k.paint(C_IRON, 0.7, 0.5, IRON)   # the block: the cup round the can's back, the disc behind it, the body, the spring's seat
	M4Art.bore(k, 0.0162, [[0.0392, 0.0], [0.0392, 0.0136], [0.0386, 0.0140], [0.0379, 0.0140], [0.0372, 0.0134], [0.0372, 0.0]], 56, CAN_Y)
	M4Art.bore(k, 0.0185, [[0.0, 0.0], [0.0384, 0.0], [0.0392, 0.0008], [0.0392, 0.0023], [0.0, 0.0023]], 56, CAN_Y)
	k.rbox(Vector3(0.068, 0.0854, 0.0345), Vector3(0, 0.0527, 0.02325), 0.0055, 3)
	for sx: float in [-1.0, 1.0]:
		for y: float in [0.019, 0.084]: _screw(k, Vector3(sx * 0.034, y, 0.0285), Vector3(sx, 0, 0), 0.0030)
	k.paint(C_BRASS, 0.9, 0.3, BRASS)   # the stock's fittings out of the block's back: a sleeve with a collar, a hex nut
	for q: Array in [[-0.003, 0.0702], [0.003, 0.0376]]:
		M4Art.bore(k, 0.063, [[0.0090, 0.0], [0.0100, 0.0012], [0.0100, 0.0080], [0.0108, 0.0088], [0.0108, 0.0118], [0.0100, 0.0126], [0.0100, 0.0225]], 24, float(q[1]), float(q[0]))
		BottleArt._hex(k, Vector3(float(q[0]), float(q[1]), 0.063), Vector3.BACK, 0.0118, 0.0175)
		M4Art.bore(k, 0.0835, [[0.0068, 0.0], [0.0080, 0.0006], [0.0080, 0.0025]], 18, float(q[1]), float(q[0]))   # (the nut's collar round the tube)
	k.paint(C_COPPER, 0.92, 0.28, COPPER)   # the stock's copper tubes, the bands near their ends, dark inside their ends
	for path: Array in [STOCK_HI, STOCK_LO]:
		var p := ArtKit.spline(path, 6); k.tube(p, 0.0064, 16)
		var n := p.size(); var tip: Vector3 = p[n - 1]; var d: Vector3 = (p[n - 1] - p[n - 4]).normalized()
		k.paint(C_TIN.darkened(0.1), 0.95, 0.34, CHROME, 0, 0.3); BottleArt._along(k, tip - d * 0.026, d); k.cyl(0.0068, 0.0068, 0.0075, 16); BottleArt._done(k)
		k.paint(C_DARK, 0.2, 0.8, PLAIN); BottleArt._along(k, tip, d); k.cyl(0.0050, 0.0050, 0.0003, 14); BottleArt._done(k)
		k.paint(C_COPPER, 0.92, 0.28, COPPER)

## the can in its own frame: its back end at 0, its front toward -z. Its label (the shader's picture), the seam at its
## front, its tinplate shoulder, the neck and the collar, the valve's stem; the rolled rim of its back and its domed foot
static func can(k: ArtKit) -> void:
	k.paint(Color.WHITE, 0.2, 0.35, LABEL); M4Art.bore(k, 0.0, [[0.0362, 0.0], [0.0369, 0.0012], [0.0369, CAN_L]], 72, 0.0, 0.0, 0.0, TAU, false)
	k.paint(C_TIN, 1.0, 0.3, CHROME, 0, 0.35)
	M4Art.bore(k, -CAN_L, [[0.0369, 0.0], [0.0374, 0.0008], [0.0374, 0.0060], [0.0369, 0.0067]], 72, 0.0, 0.0, 0.0, TAU, false)
	M4Art.bore(k, -CAN_L - 0.0067, [[0.0369, 0.0], [0.0362, 0.004], [0.0335, 0.009], [0.0290, 0.0125], [0.0240, 0.0148], [0.0207, 0.0157], [0.0200, 0.0162], [0.0200, 0.0180]], 64, 0.0, 0.0, 0.0, TAU, false)
	M4Art.bore(k, -0.2092, [[0.0200, 0.0], [0.0244, 0.0004], [0.0248, 0.0012], [0.0248, 0.0066], [0.0242, 0.0077], [0.0210, 0.0081], [0.0060, 0.0081]], 56, 0.0)
	k.paint(C_STEEL.lightened(0.3), 0.9, 0.3, IRON); M4Art.bore(k, -0.2173, [[0.0040, 0.0], [0.0040, 0.0069], [0.0028, 0.0072], [0.0, 0.0072]], 14, 0.0)
	k.paint(C_TIN, 1.0, 0.34, CHROME, 0, 0.35)
	k.at(Vector3(0, 0, -0.0012), Vector3(PI / 2.0, 0, 0)); k.torus(0.0356, 0.0014, 72, 6); k.pop()
	M4Art.bore(k, 0.0, [[0.0350, 0.0], [0.0300, 0.0016], [0.0200, 0.0030], [0.0, 0.0036]], 56, 0.0)

## a strap round the can (in its hinge's frame: the hinge on the rail's right, at the strap's middle): its band over the
## can from the hinge round to the latch on the left, the knuckle at its hinge, the ear on its top with its screw, a screw
## low on its left
static func strap(k: ArtKit) -> void:
	var c := Vector2(-HINGE.x, CAN_Y - HINGE.y); var path := PackedVector3Array()
	path.push_back(Vector3(0.0, 0.0, 0.0)); path.push_back(Vector3(-0.0006, 0.006, 0.0))
	for i in 25:
		var a := deg_to_rad(lerpf(-55.0, 235.0, i / 24.0)); path.push_back(Vector3(c.x + cos(a) * BAND_R, c.y + sin(a) * BAND_R, 0.0))
	path.push_back(Vector3(-2.0 * HINGE.x + 0.0006, 0.0080, 0.0)); path.push_back(Vector3(-2.0 * HINGE.x, 0.0035, 0.0))
	k.paint(C_IRON, 0.72, 0.48, IRON)
	k.sweep(path, ArtKit.rrect(0.0024, STRAP_W, 0.0007, 1), Vector2.ONE, Vector3.BACK, true, true)
	BottleArt._along(k, Vector3(0, 0, 0.004), Vector3.FORWARD); k.cyl(0.0034, 0.0034, 0.008, 12); BottleArt._done(k)   # (between the rail's two)
	var top := Vector3(c.x, c.y + BAND_R + 0.0052, 0.0)
	k.rbox(Vector3(0.014, 0.0085, 0.016), top, 0.0016, 2)
	_screw(k, top + Vector3(0, 0.00425, 0), Vector3.UP, 0.0034)
	_screw(k, Vector3(-2.0 * HINGE.x - 0.0013, 0.0100, 0.0), Vector3.LEFT, 0.0026)

## the lighter's lid (in its hinge's frame: shut, it runs back along +z over the chimney): a shell open underneath, the
## hinge's knuckle at its front
static func lid(k: ArtKit) -> void:
	var w := CASE_T; var t := 0.0008
	k.paint(C_CHROME, 1.0, 0.28, CHROME, 0, 1.0)
	k.rbox(Vector3(w, t * 1.5, CASE_L), Vector3(0, LID_H - t * 0.75, CASE_L * 0.5), 0.0006, 1)
	for sx: float in [-1.0, 1.0]: k.rbox(Vector3(t, LID_H, CASE_L), Vector3(sx * (w * 0.5 - t * 0.5), LID_H * 0.5, CASE_L * 0.5), 0.0004, 1)
	for z: float in [t * 0.5, CASE_L - t * 0.5]: k.rbox(Vector3(w, LID_H, t), Vector3(0, LID_H * 0.5, z), 0.0004, 1)
	k.paint(C_CHROME.darkened(0.5), 1.0, 0.45, CHROME, 0, 0.2)   # (inside it, darker)
	k.rbox(Vector3(w - t * 2.2, 0.0004, CASE_L - t * 2.2), Vector3(0, LID_H - t * 1.6, CASE_L * 0.5), 0.0001, 1)
	k.paint(C_CHROME.darkened(0.15), 1.0, 0.32, CHROME, 0, 0.4)
	k.at(Vector3(0.004, 0.0005, 0.0005), Vector3(0, 0, PI / 2.0)); k.cyl(0.0018, 0.0018, 0.008, 10); k.pop()

## the wheel (its axle along its own y: its node turns it across the toy): steel, knurled round its rim
static func wheel(k: ArtKit) -> void:
	k.paint(C_STEEL.lightened(0.35), 1.0, 0.3, KNURL)
	k.at(Vector3(0, -0.00275, 0)); k.lathe(PackedVector2Array([Vector2(0.0, 0.0), Vector2(WHEEL_R - 0.0006, 0.0), Vector2(WHEEL_R, 0.0006), Vector2(WHEEL_R, 0.0049),
		Vector2(WHEEL_R - 0.0006, 0.0055), Vector2(0.0, 0.0055)]), 32); k.pop()
## the knob on the block (its axis along its own y): knurled brass on a stem
static func knob(k: ArtKit) -> void:
	k.paint(C_BRASS, 0.9, 0.3, BRASS); k.at(Vector3(0, -0.0135, 0)); k.cyl(0.0036, 0.0036, 0.0135, 14); k.pop()   # (its stem down into the top fitting)
	k.paint(C_BRASS, 0.92, 0.28, KNURL)
	k.at(Vector3(0, -0.004, 0)); k.lathe(PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.0108, 0.0), Vector2(0.0116, 0.0009), Vector2(0.0116, 0.0093), Vector2(0.0108, 0.0102),
		Vector2(0.0, 0.0102)]), 40); k.pop()
	k.paint(C_BRASS.darkened(0.1), 0.9, 0.3, BRASS); k.at(Vector3(0, 0.0062, 0)); k.cyl(0.0062, 0.0048, 0.0014, 18); k.pop()
static func knob_basis() -> Basis: return Basis(Vector3.RIGHT, KNOB_TILT)
## the spring in the cup: a coil from its back (0) forward (-z) (pressed, its node is scaled along z)
static func spring(k: ArtKit) -> void:
	k.paint(C_STEEL.lightened(0.4), 0.85, 0.3, IRON)
	var path := PackedVector3Array(); var turns := 5; var m := turns * 12; var L := SPRING_Z.x - SPRING_Z.y
	for i in m + 1: var a := TAU * turns * float(i) / m; path.push_back(Vector3(cos(a) * 0.006, sin(a) * 0.006, -L * float(i) / m))
	k.tube(path, 0.0007, 6, false)
## the trigger (about its pivot): a curved blade, its safety in its face
static func trigger(k: ArtKit) -> void:
	k.paint(C_POLY.darkened(0.25), 0.1, 0.5, POLY)
	k.sweep(ArtKit.spline([Vector3(0, -0.001, 0.0005), Vector3(0, -0.008, -0.0005), Vector3(0, -0.014, -0.003), Vector3(0, -0.019, -0.0065)], 4), ArtKit.rrect(0.0045, 0.006, 0.0015, 1), Vector2.ONE, Vector3.RIGHT)
	k.paint(C_DARK, 0.1, 0.5, PLAIN); k.sweep(ArtKit.spline([Vector3(0, -0.006, -0.0022), Vector3(0, -0.012, -0.0040), Vector3(0, -0.016, -0.0066)], 3), ArtKit.rrect(0.0012, 0.0016, 0.0004, 1), Vector2.ONE, Vector3.RIGHT)

## your right hand round the grip: the palm on its right and round its back, three fingers round its front, the first on
## the trigger, the thumb along the rail's left
static func right_hand(k: ArtKit) -> void:
	k.paint(C_GLOVE, 0.0, 0.55, GLOVE)
	k.at(_g(0.025, 0.048, -0.002), Vector3(-RAKE, 0, 0)); k.rbox(Vector3(0.016, 0.086, 0.062), Vector3.ZERO, 0.0075, 3); k.pop()
	k.at(_g(0.006, 0.050, -0.042), Vector3(-RAKE, 0, 0)); k.rbox(Vector3(0.042, 0.080, 0.016), Vector3.ZERO, 0.0075, 3); k.pop()
	for q: Array in [[0.040, 0.0088, 0.0079], [0.062, 0.0086, 0.0077], [0.083, 0.0080, 0.0070]]:
		var pts: Array = []
		for w: Vector2 in [Vector2(0.027, 0.012), Vector2(0.026, 0.030), Vector2(0.015, 0.041), Vector2(0.0, 0.044), Vector2(-0.015, 0.041), Vector2(-0.0245, 0.031), Vector2(-0.0255, 0.019)]:
			pts.push_back(_g(w.x, float(q[0]), w.y))
		BottleArt._limb(k, pts, float(q[1]), float(q[2]))
	BottleArt._limb(k, [Vector3(0.020, -0.012, -0.030), Vector3(0.012, -0.012, -0.048), Vector3(0.004, -0.0105, -0.060), Vector3(0.0, -0.009, -0.0635)], 0.0086, 0.0075)
	BottleArt._limb(k, [Vector3(0.012, 0.004, 0.040), Vector3(-0.006, 0.012, 0.030), Vector3(-0.020, 0.016, 0.012), Vector3(-0.027, 0.016, -0.008), Vector3(-0.027, 0.0155, -0.028)], 0.0105, 0.0088)
## ...and its forearm: the wrist, the glove's cuff and your sleeve
static func right_arm(k: ArtKit) -> void:
	k.paint(C_GLOVE, 0.0, 0.55, GLOVE)
	BottleArt._limb(k, [Vector3(0.024, -0.058, 0.064), Vector3(0.032, -0.094, 0.104), Vector3(0.040, -0.124, 0.144)], 0.0240, 0.0262, 16)
	BottleArt._limb(k, [Vector3(0.041, -0.126, 0.148), Vector3(0.045, -0.138, 0.166)], 0.0285, 0.0285, 16)
	k.paint(C_SLEEVE, 0.0, 0.95, PLAIN); BottleArt._limb(k, [Vector3(0.044, -0.134, 0.160), Vector3(0.052, -0.194, 0.254), Vector3(0.060, -0.254, 0.344)], 0.0330, 0.0370, 16)
## your left hand pointing (in its own frame: the first finger's tip at 0, pointing along -z, the palm down, the arm back
## along +z): the first finger out, the others curled under, the thumb along them; the wrist, cuff and sleeve
static func left_point(k: ArtKit) -> void:
	k.paint(C_GLOVE, 0.0, 0.55, GLOVE)
	k.at(Vector3(0, 0.004, 0.066)); k.rbox(Vector3(0.050, 0.019, 0.060), Vector3.ZERO, 0.008, 3); k.pop()
	BottleArt._limb(k, [Vector3(0.012, 0.002, 0.038), Vector3(0.008, 0.0, 0.018), Vector3(0.004, -0.001, 0.0)], 0.0088, 0.0076)
	for x: float in [0.0, -0.012, -0.022]:
		BottleArt._limb(k, [Vector3(x, 0.004, 0.040), Vector3(x, -0.003, 0.027), Vector3(x, -0.014, 0.030), Vector3(x, -0.016, 0.043)], 0.0084, 0.0074)
	BottleArt._limb(k, [Vector3(0.024, -0.004, 0.075), Vector3(0.028, -0.010, 0.048), Vector3(0.022, -0.012, 0.031)], 0.0098, 0.0084)
	BottleArt._limb(k, [Vector3(0.0, 0.004, 0.094), Vector3(-0.010, -0.020, 0.150), Vector3(-0.020, -0.050, 0.200)], 0.0235, 0.0260, 16)
	BottleArt._limb(k, [Vector3(-0.021, -0.053, 0.205), Vector3(-0.026, -0.066, 0.222)], 0.0282, 0.0282, 16)
	k.paint(C_SLEEVE, 0.0, 0.95, PLAIN); BottleArt._limb(k, [Vector3(-0.024, -0.060, 0.215), Vector3(-0.040, -0.110, 0.300), Vector3(-0.056, -0.160, 0.385)], 0.0330, 0.0370, 16)
## ...and round the can (in the can's frame): the palm on its left, the four fingers over its top, the thumb under it; the
## wrist, cuff and sleeve down to the left
static func left_hold(k: ArtKit) -> void:
	k.paint(C_GLOVE, 0.0, 0.55, GLOVE)
	k.at(Vector3(-0.047, 0.004, -0.090), Vector3(0, 0, -0.15)); k.rbox(Vector3(0.016, 0.075, 0.070), Vector3.ZERO, 0.0075, 3); k.pop()
	for q: Array in [[-0.116, 0.0084, 0.0074], [-0.099, 0.0088, 0.0078], [-0.082, 0.0088, 0.0078], [-0.065, 0.0084, 0.0074]]:
		var pts: Array = []
		for a: float in [168.0, 140.0, 115.0, 90.0, 66.0, 44.0]: pts.push_back(Vector3(cos(deg_to_rad(a)) * 0.0455, sin(deg_to_rad(a)) * 0.0455, float(q[0])))
		BottleArt._limb(k, pts, float(q[1]), float(q[2]))
	BottleArt._limb(k, [Vector3(-0.046, -0.022, -0.072), Vector3(-0.038, -0.036, -0.088), Vector3(-0.024, -0.044, -0.102), Vector3(-0.010, -0.046, -0.112)], 0.0100, 0.0086)
	BottleArt._limb(k, [Vector3(-0.054, -0.012, -0.066), Vector3(-0.076, -0.060, -0.018), Vector3(-0.096, -0.100, 0.030)], 0.0235, 0.0260, 16)
	BottleArt._limb(k, [Vector3(-0.097, -0.103, 0.034), Vector3(-0.104, -0.115, 0.052)], 0.0282, 0.0282, 16)
	k.paint(C_SLEEVE, 0.0, 0.95, PLAIN); BottleArt._limb(k, [Vector3(-0.101, -0.110, 0.045), Vector3(-0.128, -0.160, 0.130), Vector3(-0.155, -0.210, 0.215)], 0.0330, 0.0370, 16)

# ---------------- the materials ----------------
## the toy's make: aged iron (a little rust in its pits, bright where its edges are worn), copper (verdigris in its hollows)
## and brass, the polymer (its grain, its panels' stippling), the glove's leather, the can's label (SUNA round it, the badge
## with its crown, the red ahead and the blue behind, the stars, the small print), brushed chrome and tinplate (extra: how
## brushed), the burner (its heat's colours toward its mouth, sooted inside, its three rings of holes and the fire in them
## while it burns (fire), its mouth red with the heat (heat)), knurling, the wick (burnt at its top, an ember on it while the
## pilot burns (lit)), the chimney's holes (the pilot's light in them); lit by the place's own light with a soft studio in
## its reflections. In your hands: it marks its pixels as the rest of the gun's (MoonShadow.HAND)
const SHADER := """
shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx, shadows_disabled;
%s
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform float env_k = 0.9;
uniform float heat = 0.0;
uniform float fire = 0.0;
uniform float lit = 0.0;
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
float hash(vec2 c) { return fract(sin(dot(c, vec2(12.9898, 78.233))) * 43758.5453); }
float seg(vec2 p, vec2 a, vec2 b) { vec2 pa = p - a; vec2 ba = b - a; return length(pa - ba * clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0)); }
float sbox(vec2 p, vec2 lo, vec2 hi) { vec2 d = max(lo - p, p - hi); return max(d.x, d.y); }
// SUNA's letters: the middles of their strokes, each letter's points in its box (0..1 across, 0..1 up; a point below 0
// lifts the pen); a letter LT_X across and LT_Y high, its strokes LT_W either side of their middles
const float LT_X = 0.0115; const float LT_Y = 0.0144; const float LT_W = 0.0015;
const vec2 GLYPH[28] = vec2[28](vec2(1.0, 0.84), vec2(0.78, 1.0), vec2(0.22, 1.0), vec2(0.0, 0.8), vec2(0.0, 0.64), vec2(0.2, 0.5), vec2(0.8, 0.5), vec2(1.0, 0.36),
	vec2(1.0, 0.2), vec2(0.78, 0.0), vec2(0.22, 0.0), vec2(0.0, 0.16),
	vec2(0.0, 1.0), vec2(0.0, 0.28), vec2(0.28, 0.0), vec2(0.72, 0.0), vec2(1.0, 0.28), vec2(1.0, 1.0),
	vec2(0.0, 0.0), vec2(0.0, 1.0), vec2(1.0, 0.0), vec2(1.0, 1.0),
	vec2(0.0, 0.0), vec2(0.5, 1.0), vec2(1.0, 0.0), vec2(-1.0, -1.0), vec2(0.24, 0.36), vec2(0.76, 0.36));
const int G_FROM[5] = int[5](0, 12, 18, 22, 28);
float glyph(int i, vec2 p) {
	vec2 o = vec2(LT_W); vec2 k = vec2(LT_X, LT_Y) - 2.0 * LT_W; float d = 1.0;
	for (int j = G_FROM[i]; j < G_FROM[i + 1] - 1; j++) {
		vec2 a = GLYPH[j]; vec2 b = GLYPH[j + 1];
		if (a.x < 0.0 || b.x < 0.0) continue;
		d = min(d, seg(p, o + a * k, o + b * k));
	}
	return d;
}
void vertex() { opos = VERTEX; onrm = NORMAL; }
void fragment() {
	vec3 base = lin(COLOR.rgb); float metal = UV.x; float rough = UV.y; float extra = COLOR.a;
	int pat = int(UV2.x + 0.5);
	float near_k = 1.0 - smoothstep(1.6, 3.2, length(VERTEX));   // the fine detail only close up
	vec4 nz = tri(opos * 16.0, onrm); vec4 fz = tri(opos * vec3(70.0, 70.0, 22.0), onrm);
	float edge = clamp(length(fwidth(NORMAL)) * 2.6 - 0.22, 0.0, 1.0) * near_k;
	vec3 glow = vec3(0.0);
	if (pat == 1) {   // aged iron: blotched, rust in its pits, worn bright at its edges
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
	} else if (pat == 4 || pat == 5) {   // the polymer: a fine grain; its panels stippled
		base *= 0.9 + 0.2 * fz.b * near_k;
		if (pat == 5) {
			float st = tri(opos * 240.0, onrm).r;
			base *= 1.0 + (st - 0.5) * 0.8 * near_k; rough = clamp(rough + (st - 0.5) * 0.3, 0.3, 1.0);
		}
		base = mix(base, base * 1.6, edge * 0.5);
	} else if (pat == 6) {   // the glove's leather
		base *= 0.85 + 0.3 * fz.b * near_k; rough = clamp(rough + (fz.b - 0.5) * 0.3, 0.05, 1.0);
		base = mix(base, base * 2.2, edge * 0.6);
	} else if (pat == 7) {   // the can's label (in the can's frame: its front seam 0.1845 ahead of its back end), on lacquered tin
		float af = 0.1845 + opos.z;                                   // back from the front seam
		float th = atan(opos.y, -opos.x);                             // round it: 0 on its left, up over its top
		float s = (mod(th + 1.5708, 3.14159) - 1.5708) * 0.0369;      // ...as metres from the middle of a side (the print on both)
		float aa = max(fwidth(af) + fwidth(s), 0.00015);
		float bnd = 0.0846 + 0.010 * sin(th);                         // red ahead, blue behind, the line between them a little slanted, soft
		vec3 c = mix(vec3(0.80, 0.07, 0.10), vec3(0.10, 0.22, 0.58), smoothstep(bnd - 0.004 - aa, bnd + 0.004 + aa, af));
		vec2 g = vec2(af, s) / 0.0042; vec2 cell = floor(g); vec2 cf = fract(g) - 0.5; float h = hash(cell);   // stars on the blue, thickest along the line
		float dens = af > bnd ? mix(0.1, 0.6, exp(-(af - bnd) * 70.0)) : 0.0;
		float bd = length(vec2(af - 0.0890, s + 0.0029)) - 0.0420;       // ...and in a halo of specks round the badge, on the red too
		if (bd > 0.0) dens = max(dens, 0.65 * exp(-bd * 140.0));
		if (h < dens) c = mix(c, vec3(0.95), (1.0 - smoothstep(0.08, 0.16, length(cf - (vec2(hash(cell + 3.1), hash(cell + 7.7)) - 0.5) * 0.6))) * 0.9);
		float lx = s + 0.0228; int li = int(floor(lx / 0.0129));      // SUNA, white, read round it, the letters' tops toward the front
		if (li >= 0 && li < 4) c = mix(c, vec3(0.96, 0.95, 0.93), 1.0 - smoothstep(LT_W - aa, LT_W + aa, glyph(li, vec2(lx - float(li) * 0.0129, 0.02615 - af))));
		vec2 bq = vec2(af - 0.0890, s + 0.0029); float br = length(bq); // the badge
		if (br < 0.0420) {
			vec3 bc = vec3(0.95, 0.94, 0.92);
			if (br > 0.0298 && br < 0.0400) {   // its ring: navy, red toward the back, lettered round
				bc = mix(vec3(0.09, 0.15, 0.40), vec3(0.78, 0.10, 0.13), smoothstep(0.022 - aa, 0.024 + aa, bq.x));
				float ph = atan(bq.y, bq.x) * 0.0332 / 0.0023; float pc = floor(ph);
				float ink = step(0.2, fract(ph)) * step(fract(ph), 0.8) * step(0.15, hash(vec2(pc, 1.0))) * step(0.07, abs(fract(pc / 11.0) - 0.5));
				ink *= smoothstep(0.0322, 0.0327, br) * (1.0 - smoothstep(0.0368, 0.0373, br));
				bc = mix(bc, vec3(0.93), ink * 0.9);
			} else if (br <= 0.0298) {   // its white disc: the red crown (a block, its front corners cut, two notches into its back edge, a bracket behind it), two lines of print
				float d1 = sbox(bq, vec2(-0.0213, -0.0178), vec2(-0.0008, 0.0178));
				d1 = max(d1, -((bq.x + 0.0213) / 0.0140 + (0.0178 - abs(bq.y)) / 0.0040 - 1.0) * 0.00381);
				d1 = max(d1, (bq.x + 0.0008 + 0.0063 * (1.0 - abs(bq.y - 0.0078) / 0.0027)) * 0.394);
				d1 = max(d1, (bq.x + 0.0008 + 0.0063 * (1.0 - abs(bq.y + 0.0078) / 0.0027)) * 0.394);
				float d2 = min(sbox(bq, vec2(0.0086, -0.0176), vec2(0.0162, 0.0176)), max(sbox(bq, vec2(0.0032, -0.0176), vec2(0.0162, 0.0176)), 0.0096 - abs(bq.y)));
				bc = mix(bc, vec3(0.80, 0.10, 0.13), 1.0 - smoothstep(-aa, aa, min(d1, d2)));
				float pl = step(abs(bq.y), 0.012) * step(0.3, fract(bq.y / 0.0019)) * step(hash(vec2(floor(bq.y / 0.0019), 5.0)), 0.8);
				bc = mix(bc, vec3(0.75, 0.12, 0.14), pl * step(0.0196, bq.x) * step(bq.x, 0.0222));
				bc = mix(bc, vec3(0.20, 0.20, 0.24), pl * step(0.0236, bq.x) * step(bq.x, 0.0258) * step(abs(bq.y), 0.009));
			}
			c = mix(c, bc, 1.0 - smoothstep(0.0420 - aa, 0.0420 + aa, br));
		}
		float fp = step(0.3, fract(s / 0.0017)) * step(hash(vec2(floor(s / 0.0017), 9.0)), 0.75);   // the small print near its back
		c = mix(c, vec3(0.92), fp * step(abs(s), 0.022) * step(0.1595, af) * step(af, 0.1622));
		c = mix(c, vec3(0.85, 0.15, 0.18), fp * step(abs(s), 0.016) * step(0.1745, af) * step(af, 0.1765));
		base = lin(c) * (0.94 + 0.12 * nz.b); metal = 0.2; rough = 0.3 + 0.12 * fz.b;
		base = mix(base, base * 1.3, edge * 0.4);
	} else if (pat == 8 || pat == 12) {   // brushed chrome (tinplate less: extra), fine lines along it; the chimney's eight holes a side
		float brs = texture(noise_tex, vec2((opos.x + opos.y) * 900.0, opos.z * 6.0)).r;
		float k = pat == 12 ? 1.0 : extra;
		base *= 1.0 + (brs - 0.5) * 0.35 * k * near_k; rough = clamp(rough + (brs - 0.5) * 0.18 * k, 0.05, 1.0);
		if (pat == 12 && abs(onrm.x) > 0.5) {
			vec2 hq = vec2(opos.z + 0.2660, opos.y - 0.1000);
			vec2 hc = vec2(clamp(round(hq.x / 0.0063), 0.0, 3.0) * 0.0063, clamp(round(hq.y / 0.0085), 0.0, 1.0) * 0.0085);
			float hd = length(hq - hc); float ha = max(fwidth(hd), 0.0001);
			float hole = 1.0 - smoothstep(0.0016 - ha, 0.0016 + ha, hd);
			base = mix(base, vec3(0.01), hole); metal = mix(metal, 0.0, hole); rough = mix(rough, 1.0, hole);
			glow += hole * lit * vec3(1.0, 0.5, 0.15) * (0.25 + 0.35 * smoothstep(0.0, 0.0085, hq.y));
		}
		base = mix(base, base * 1.25, edge * 0.5);
		extra = 0.0;
	} else if (pat == 9) {   // the burner (in the toy's frame): brass, gold, then purple and blue with the heat toward its mouth, sooted inside
		vec2 q = opos.xy - vec2(0.0, 0.0563); float rr = length(q); float ang = atan(q.x, q.y);
		float tz = clamp((-0.388 - opos.z) / 0.038 + 0.08 * sin(ang * 3.0 + opos.z * 60.0), 0.0, 1.0);
		vec3 hc = mix(vec3(0.80, 0.62, 0.30), vec3(0.50, 0.28, 0.44), smoothstep(0.2, 0.5, tz));
		hc = mix(hc, vec3(0.24, 0.34, 0.64), smoothstep(0.45, 0.75, tz)); hc = mix(hc, vec3(0.48, 0.50, 0.54), smoothstep(0.78, 1.0, tz));
		base = mix(base * (0.85 + 0.25 * nz.b), lin(hc) * (0.85 + 0.25 * nz.g), smoothstep(0.0, 0.25, tz));
		rough = clamp(rough + 0.12 * tz + (nz.b - 0.5) * 0.1, 0.1, 1.0);
		if (rr < 0.0279) { base = lin(vec3(0.07, 0.06, 0.05)) * (0.7 + 0.6 * nz.b); metal = 0.3; rough = 0.85; }
		else {   // its holes: three rings round it, ten a ring, each ring turned half a hole from the last; the fire in them
			float hole = 0.0;
			for (int j = 0; j < 3; j++) {
				float a = ang / 6.28318 * 10.0 + 0.5 * float(j); float da = (fract(a) - 0.5) * 0.6283 * 0.0293;
				float hd = length(vec2(da, opos.z + 0.3578 + 0.0146 * float(j))); float ha = max(fwidth(hd), 0.0001);
				hole = max(hole, 1.0 - smoothstep(0.0034 - ha, 0.0034 + ha, hd));
			}
			base = mix(base, vec3(0.01), hole); metal = mix(metal, 0.0, hole); rough = mix(rough, 1.0, hole);
			glow += hole * fire * mix(vec3(1.0, 0.55, 0.2), vec3(0.5, 0.65, 1.0), 0.3 + 0.3 * sin(TIME * 47.0 + ang * 5.0)) * 2.4;
		}
		float hm = smoothstep(-0.396, -0.4262, opos.z) * heat;   // its mouth red with the heat
		glow += vec3(1.0, 0.22, 0.04) * hm * 1.8; base *= 1.0 - hm * 0.4;
		base = mix(base, base * 1.35, edge * 0.5 * (1.0 - tz));
	} else if (pat == 10) {   // knurling: little diamonds round the rim (the wheel's and the knob's axes along their own y)
		float r = max(length(opos.xz), 0.001); float n = r < 0.009 ? 48.0 : 72.0;
		float a = atan(opos.x, opos.z) / 6.28318 * n; float ky = opos.y * n / (6.28318 * r);
		float rim = 1.0 - smoothstep(0.4, 0.7, abs(onrm.y));
		float ridge = smoothstep(0.08, 0.3, min(abs(fract(a + ky) - 0.5), abs(fract(a - ky) - 0.5)));
		base *= mix(1.0, 0.5 + 0.75 * ridge, rim * near_k); rough = clamp(rough + (0.5 - ridge) * 0.25 * rim, 0.05, 1.0);
		base = mix(base, base * 1.4, edge * 0.5);
	} else if (pat == 11) {   // the wick: woven cotton, burnt black at its top, an ember on it while the pilot burns
		base *= 0.8 + 0.35 * fz.b;
		float bt = smoothstep(0.1108, 0.1130, opos.y);
		base = mix(base, lin(vec3(0.05, 0.045, 0.04)), bt); rough = mix(rough, 0.95, bt);
		glow += vec3(1.0, 0.32, 0.06) * lit * smoothstep(0.1136, 0.1160, opos.y) * (1.6 + 0.4 * sin(TIME * 23.0));
	}
	ALBEDO = albedo_of(base); METALLIC = metal; ROUGHNESS = rough;
	vec3 n = NORMAL; vec3 v = VIEW; float nv = clamp(dot(n, v), 0.0, 1.0);
	vec3 f0 = max(mix(vec3(0.04), base, metal), vec3(0.06));
	vec3 F = f0 + (max(vec3(1.0 - rough), f0) - f0) * pow(1.0 - nv, 5.0);
	EMISSION = albedo_of(studio(reflect(-v, n), rough) * F * env_k * (1.0 - rough * 0.55) + glow);
}
"""
static var _sh: Shader = null
## the toy's material (each its own: its burner's heat and fire, its pilot's light)
static func mat() -> ShaderMaterial:
	if _sh == null: _sh = Shader.new(); _sh.code = SHADER % ["stencil_mode write, compare_always, %d;" % MoonShadow.HAND, Gfx.ALBEDO_GLSL]
	var m := ShaderMaterial.new(); m.shader = _sh; m.set_shader_parameter("noise_tex", RaceArt.noise_tex()); m.set_shader_parameter("env_k", 0.9)
	return m
static var _pilot_tex: ImageTexture = null
## the pilot flame's picture: a teardrop from its root (the top row) to its tip, blue at its root, white-yellow in its middle
## going orange at its edge, fading at its tip (laid over what is behind it: a small flame seen by day)
static func pilot_texture() -> ImageTexture:
	if _pilot_tex == null:
		var W := 32; var H := 64; var img := Image.create(W, H, false, Image.FORMAT_RGBA8)
		for y in H:
			var t := (y + 0.5) / H
			var w := (0.55 * sqrt(t / 0.24) if t < 0.24 else 0.55 + 0.37 * sin(PI * minf(1.0, (t - 0.24) / 0.3) * 0.5) * (1.0 - (t - 0.24) / 0.76)) * (1.0 - pow(t, 6.0))
			w = maxf(w, 0.02) if t < 0.97 else 0.0
			for x in W:
				var u := absf((x + 0.5) / W * 2.0 - 1.0); var k := u / maxf(w, 0.001)
				var i := clampf(1.0 - smoothstep(0.7, 1.0, k), 0.0, 1.0) if w > 0.0 else 0.0
				var core := 1.0 - smoothstep(0.25, 0.65, k)
				var c := Color(1.0, 0.52, 0.12).lerp(Color(1.0, 0.95, 0.72), core * (1.0 - smoothstep(0.55, 0.9, t)))
				var blue := 1.0 - smoothstep(0.06, 0.26, t)
				c = c.lerp(Color(0.3, 0.5, 1.0), blue)
				img.set_pixel(x, y, Color(c.r, c.g, c.b, i * (1.0 - 0.45 * blue) * (1.0 - smoothstep(0.7, 0.98, t) * 0.8)))
		img.generate_mipmaps(); _pilot_tex = ImageTexture.create_from_image(img)
	return _pilot_tex
static var _pilot_m: Material = null
static var _pilot_q: ArrayMesh = null
## the pilot flame: its picture on a card standing on the wick (its root at 0, facing +z: turned to you as it burns)
static func _pilot(parent: Node3D) -> MeshInstance3D:
	if _pilot_m == null:
		var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_texture = pilot_texture()
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.disable_fog = true; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		_pilot_m = Gfx.see_through(m)
		var w := PILOT_SIZE.x * 0.5; var h := PILOT_SIZE.y
		_pilot_q = MuzzleFlash._cards([[Vector3(-w, 0, 0), Vector3(w, 0, 0), Vector3(w, h, 0), Vector3(-w, h, 0)]])
	var mi := MeshInstance3D.new(); mi.name = "pilot"; mi.mesh = _pilot_q; mi.material_override = _pilot_m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.set_meta("no_clear", true); mi.visible = false; parent.add_child(mi)
	return mi

# ---------------- the toy ----------------
## the toy in your hands: its parts as nodes the motion moves (pose), loaded, its lid open and its pilot burning
static func build() -> Node3D:
	var g := Node3D.new(); var art := mat(); g.set_meta("mat", art)
	BottleArt._mi(g, "tc_front", func(k: ArtKit) -> void: front(k); burner(k), art, "front")
	BottleArt._mi(g, "tc_rear", func(k: ArtKit) -> void: rear(k); k.push(Transform3D(knob_basis(), KNOB_AT)); knob(k); k.pop(), art, "rear")
	var C := Node3D.new(); C.name = "can"; C.position = CAN_AT; g.add_child(C); BottleArt._mi(C, "tc_can", can, art, "body")
	for i in 2:
		var st := Node3D.new(); st.name = "strap%d" % i; st.position = Vector3(HINGE.x, HINGE.y, float(STRAP_Z[i])); g.add_child(st)
		BottleArt._mi(st, "tc_strap", strap, art, "band")
	BottleArt._mi(g, "tc_lid", lid, art, "lid").position = LID_AT
	BottleArt._mi(g, "tc_wheel", wheel, art, "wheel").position = WHEEL_AT
	BottleArt._mi(g, "tc_spring", spring, art, "spring").position = Vector3(0.0, CAN_Y, SPRING_Z.x)
	BottleArt._mi(g, "tc_trigger", trigger, art, "trigger").position = TRIGGER_AT
	BottleArt._mi(g, "tc_rhand", right_hand, art, "rhand"); BottleArt._mi(g, "tc_rarm", right_arm, art, "rarm")
	var H := Node3D.new(); H.name = "lhand"; g.add_child(H)
	BottleArt._mi(H, "tc_lpoint", left_point, art, "point").set_meta("no_clear", true)
	BottleArt._mi(H, "tc_lhold", left_hold, art, "hold").set_meta("no_clear", true)   # (in the can's frame)
	var sp := MeshInstance3D.new(); sp.name = "sparks"; sp.mesh = ArrayMesh.new(); sp.material_override = BottleArt._spark_mat(); sp.visible = false; sp.set_meta("no_clear", true)
	sp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; sp.custom_aabb = AABB(Vector3(-4, -4, -6), Vector3(8, 8, 8)); g.add_child(sp)
	_pilot(g)
	BottleArt._flash(g, "pilot_glow", MuzzleFlash._core_tex()); BottleArt._flash(g, "strike", MuzzleFlash._core_tex())
	BottleArt._flash(g, "core", MuzzleFlash._tongue_tex(2), false, MuzzleFlash._cone_mesh())
	BottleArt._flash(g, "tongue", MuzzleFlash._tongue_tex(0), false, MuzzleFlash._cone_mesh())
	BottleArt._flash(g, "tongue2", MuzzleFlash._tongue_tex(1), false, MuzzleFlash._cone_mesh())
	BottleArt._flash(g, "mouth", MuzzleFlash._fire_tex(2))
	pose(g, -1.0, 1.0, 1.0, 9.0)
	return g

## 0 before a, 1 after b, eased between
static func _k(f: float, a: float, b: float) -> float: return BottleArt._ease((f - a) / (b - a))
## your left hand pointing (its first finger's tip at at, pointing along dir: its arm back from it)
static func _pt(at: Vector3, dir: Vector3) -> Transform3D: return Transform3D(Basis.looking_at(dir.normalized(), Vector3.UP), at)
## ...its first finger's tip at at, reaching there from your elbow (ELBOW: low on the left, a little behind the grip), so
## that its forearm always comes up into sight from the bottom of it (the end of its sleeve, ARM_END, toward the elbow)
const ELBOW := Vector3(-0.34, -0.50, 0.08)
const ARM_END := Vector3(-0.056, -0.16, 0.385)
static func _reach(at: Vector3) -> Transform3D:
	return Transform3D(Basis.looking_at((at - ELBOW).normalized(), Vector3.UP) * Basis(Quaternion(ARM_END.normalized(), Vector3.BACK)), at)

## the can's place (its back end) and turn as a reload goes (f: -1 not reloading): pushed back off the valve, its front
## lifted, taken away (and the next brought back from there), its back set in the cup and its front down, let go home
static func can_xf(f: float) -> Transform3D:
	if f < 0.0: return Transform3D(Basis.IDENTITY, CAN_AT)
	var back := SLIDE * _k(f, R_BACK.x, R_BACK.y) * (1.0 - _k(f, R_HOME.x, R_HOME.y))
	var up := _k(f, R_LIFT.x, R_LIFT.y) * (1.0 - _k(f, R_SEAT.x, R_SEAT.y))
	var away := _k(f, R_AWAY.x, R_AWAY.y) * (1.0 - _k(f, R_BRING.x, R_BRING.y))
	return Transform3D(Basis.from_euler(Vector3(LIFT * up + 0.5 * away, 0.6 * away, -0.4 * away)), CAN_AT + Vector3(0.0, 0.010 * up, back) + CAN_AWAY * away)
## the lid's turn about its hinge (0 shut): pushed shut, flicked open again
static func lid_angle(f: float) -> float:
	if f < 0.0: return LID_OPEN
	return LID_OPEN * (1.0 - _k(f, R_LID.x, R_LID.y) + _k(f, R_FLICK.x, R_FLICK.y))
## strap i's turn about its hinge (0 shut): swung open after its latch is flipped, pressed shut
static func strap_angle(f: float, i: int) -> float:
	if f < 0.0: return 0.0
	var a: float = R_LATCH[i]; var b: float = R_SHUT[i]
	return STRAP_OPEN * _k(f, a, a + R_SWING) * (1.0 - _k(f, b - 0.04, b))
## the pilot burning: while the can has gas, put out as the lid shuts over it, lit again by the strike
static func pilot_lit(f: float, mag: float) -> bool:
	if f < 0.0: return mag > 0.0
	return (f < R_LID.x + 0.035 and mag > 0.0) or f >= R_STRIKE.y

const REST := Vector3(-0.20, -0.22, 0.10)          # your left hand out of sight below on the left
const L_LATCH := Vector3(-0.034, -0.0255, 0.027)    # beside a latch [x], pressing it [x], at [y]
const L_STRAP := Vector3(-0.006, 0.122, 0.112)      # over a strap's top [x, y], pressing it [y]
const L_FLICK := [Vector3(-0.004, 0.094, -0.212), Vector3(-0.004, 0.128, -0.226)]   # the flick: from, to (and its way)
const L_WHEEL := [Vector3(0.0, 0.1185, -0.2315), Vector3(0.0, 0.1170, -0.2470)]     # the strike: rolled over the wheel's top
## your first finger on the lid as it is pushed shut (a its turn): on its top near its end, pressing it
static func _on_lid(a: float) -> Transform3D:
	return _reach(LID_AT + Basis(Vector3.RIGHT, a) * Vector3(0.0, LID_H + 0.008, CASE_L - 0.010) + Vector3(-0.004, 0.0, 0.0))
## your left hand as a reload goes (f): [round the can (else pointing), its place]: the lid pushed shut, each latch flipped,
## round the can from the grab till it is home, each strap pressed shut, the lid flicked open, the wheel struck, away
static func left_hand(f: float) -> Array:
	var rest := _pt(REST, Vector3(0.5, 0.3, -1.0))
	if f < 0.0: return [false, rest]
	if f >= R_GRAB and f < R_HOME.y: return [true, can_xf(f)]
	var keys := [[0.0, rest], [R_LID.x - 0.01, _on_lid(LID_OPEN)], [R_LID.x, _on_lid(LID_OPEN)], [R_LID.y, _on_lid(0.0)]]
	for i in 2:
		var z: float = STRAP_Z[i]; var t: float = R_LATCH[i]
		keys.push_back([t - 0.02, _reach(Vector3(L_LATCH.x, L_LATCH.z, z))]); keys.push_back([t, _reach(Vector3(L_LATCH.y, L_LATCH.z, z))])
	keys.push_back([R_GRAB - 0.025, _reach(Vector3(-0.052, 0.072, -0.10))]); keys.push_back([R_GRAB, _reach(Vector3(-0.052, 0.072, -0.10))])
	keys.push_back([R_HOME.y, _reach(Vector3(-0.052, 0.072, -0.10))])
	for i in 2:
		var z: float = STRAP_Z[i]; var t: float = R_SHUT[i]
		keys.push_back([t - 0.035, _reach(Vector3(L_STRAP.x, L_STRAP.y, z))]); keys.push_back([t, _reach(Vector3(L_STRAP.x, L_STRAP.z, z))])
	keys.push_back([R_FLICK.x - 0.01, _reach(L_FLICK[0])]); keys.push_back([R_FLICK.x, _reach(L_FLICK[0])]); keys.push_back([R_FLICK.y, _reach(L_FLICK[1])])
	keys.push_back([R_STRIKE.x - 0.008, _reach(L_WHEEL[0])]); keys.push_back([R_STRIKE.x, _reach(L_WHEEL[0])]); keys.push_back([R_STRIKE.y, _reach(L_WHEEL[1])])
	keys.push_back([1.0, rest])
	if f >= R_LID.x and f < R_LID.y: return [false, _on_lid(lid_angle(f))]   # (riding the lid as it shuts)
	for j in keys.size() - 1:
		var a: Array = keys[j]; var b: Array = keys[j + 1]
		if f >= float(a[0]) and f < float(b[0]): return [false, (a[1] as Transform3D).interpolate_with(b[1], BottleArt._ease((f - float(a[0])) / (float(b[0]) - float(a[0]))))]
	return [false, rest]

## the sparks off the flint as the wheel is struck: [birth, life, start, velocity, gravity, drag, width, hot colour, cool
## colour] (made once, the same each time): a shower forward and up toward the wick
static var _strike: Array = []
static func strike_sparks() -> Array:
	if not _strike.is_empty(): return _strike
	var r := RandomNumberGenerator.new(); r.seed = 1470
	var hot := Color(1.0, 0.9, 0.55); var cool := Color(1.0, 0.45, 0.08)
	for i in 60:
		var v := Vector3(r.randf_range(-1, 1), r.randf_range(-1, 1), r.randf_range(-1, 1))
		var d := (Vector3(0.0, 0.62, -0.78) + (v.normalized() if v.length() > 0.05 else Vector3.UP) * 0.6).normalized()
		_strike.push_back([r.randf_range(0.0, 0.07), r.randf_range(0.06, 0.2), FLINT, d * r.randf_range(0.5, 1.5), 3.0, 1.5, 0.0026, hot, cool])
	return _strike

## how it looks now: f how far a reload has got (-1: not reloading), mag the gas in the can of max, s the seconds since the
## last shot (it goes on counting through a reload). Returns what it shows, for the checks and for main (its light):
## {trigger (its turn), lid (its turn), pilot (burning), can_at (the can's back end), straps (their turns), spin (the wheel's
## strike done, 0..1), sparks (in flight), firing (the fire out of the burner), heat (its mouth's, 0..1), hand (your left
## hand round the can), light and light_at (the light the fire throws: how bright, where)}
static func pose(g: Node3D, f: float, mag: float, _max_mag: float, s: float) -> Dictionary:
	var art: ShaderMaterial = g.get_meta("mat")
	var firing := f < 0.0 and mag > 0.0 and s < FIRE_T
	var ps: float = g.get_meta("s_prev", 9.0); var heat: float = g.get_meta("heat", 0.0)   # the burner's mouth heats as it burns, cools after
	if s < ps and f < 0.0: heat = minf(1.0, heat + 0.06)
	elif s > ps: heat = maxf(0.0, heat - (s - ps) / 4.0)
	g.set_meta("s_prev", s); g.set_meta("heat", heat)
	var trig := 0.0 if f >= 0.0 else -0.24 * (1.0 - BottleArt._ease((s - 0.06) / 0.08))
	(g.get_node("trigger") as Node3D).rotation.x = trig
	var la := lid_angle(f); (g.get_node("lid") as Node3D).rotation.x = la
	var straps := [strap_angle(f, 0), strap_angle(f, 1)]
	for i in 2: (g.get_node("strap%d" % i) as Node3D).rotation.z = float(straps[i])
	var cx := can_xf(f); (g.get_node("can") as Node3D).transform = cx
	var L := SPRING_Z.x - SPRING_Z.y; var back := clampf(cx.origin.z - CAN_Z, 0.0, L * 0.8) if f >= R_BACK.x and f < R_HOME.y else 0.0
	(g.get_node("spring") as Node3D).scale = Vector3(1.0, 1.0, (L - back) / L)
	var spin := _k(f, R_STRIKE.x, R_STRIKE.y) if f >= 0.0 else 0.0
	(g.get_node("wheel") as Node3D).basis = Basis(Vector3.BACK, PI / 2.0) * Basis(Vector3.UP, -3.0 * spin)
	var hd := left_hand(f); var H: Node3D = g.get_node("lhand"); H.visible = f >= 0.0; H.transform = hd[1]
	(H.get_node("hold") as Node3D).visible = hd[0]; (H.get_node("point") as Node3D).visible = not hd[0]
	# the pilot: burning on the wick (turned to you, flickering), lit again with a puff as the strike ends
	var lit := pilot_lit(f, mag); var P: MeshInstance3D = g.get_node("pilot"); P.visible = lit
	var tk := Time.get_ticks_msec() * 0.001; var flick := 0.75 + 0.25 * sin(s * 157.0) * sin(s * 61.0)
	if lit:
		var yaw := 0.0
		if g.is_inside_tree() and g.get_viewport().get_camera_3d() != null:
			var e := g.global_transform.affine_inverse() * g.get_viewport().get_camera_3d().global_position - PILOT_AT; yaw = atan2(e.x, e.z)
		var grow := clampf((f - R_STRIKE.y) / 0.03, 0.0, 1.0) if f >= R_STRIKE.y else 1.0
		var hk := (0.92 + 0.08 * sin(tk * 13.0) * sin(tk * 7.3)) * (0.3 + 0.7 * grow) * (1.0 + 0.5 * (1.0 - grow))
		P.transform = Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, 0.07 * sin(tk * 5.1)) * Basis.from_scale(Vector3(0.9 + 0.1 * grow, hk, 1.0)), PILOT_AT)
	BottleArt._show(g, "pilot_glow", lit, PILOT_AT + Vector3(0.0, 0.012, 0.0), 0.034, Color(1.0, 0.6, 0.25, 0.3))
	art.set_shader_parameter("lit", 1.0 if lit else 0.0)
	# the strike: the wheel's sparks, the flint's flash
	var ss := (f - R_STRIKE.x) * RELOAD if f >= R_STRIKE.x else -1.0
	var nsp := BottleArt._draw_sparks(g.get_node("sparks"), ss, f >= R_STRIKE.x and ss < 0.3, strike_sparks())
	BottleArt._show(g, "strike", f >= R_STRIKE.x and ss < 0.08, FLINT, 0.026 * flick, Color(1.0, 0.85, 0.6, 0.9))
	# the fire out of the burner: its blue root, its tongue (a little different each shot), the mouth's flash; the burner's holes and mouth
	var v := fposmod(mag * 0.618034, 1.0); var end := 1.0 - BottleArt._ease((s - 0.05) / 0.025)
	var fl := 0.85 + 0.15 * sin(s * 211.0 + v * 9.0)
	for nm: String in ["core", "tongue", "tongue2"]: (g.get_node(nm) as MeshInstance3D).visible = false
	if firing:
		var co: MeshInstance3D = g.get_node("core"); co.visible = true; co.position = Vector3(0.0, BURN_Y, MOUTH_Z + 0.03); co.scale = Vector3(0.7, 0.7, 0.9) * end
		Gfx.tint(co.material_override, Color(0.45, 0.62, 1.0, 0.75))
		var t1: MeshInstance3D = g.get_node("tongue"); t1.visible = true; t1.position = EXIT; t1.rotation.z = v * PI
		t1.scale = Vector3(1.5 + 0.3 * v, 1.5 + 0.3 * v, (2.8 + 1.0 * v) * fl) * end; Gfx.tint(t1.material_override, Color(1.0, 0.62, 0.3, 0.85))
		var t2: MeshInstance3D = g.get_node("tongue2"); t2.visible = true; t2.position = EXIT + Vector3(0.0, 0.004, 0.0); t2.rotation.z = v * PI + 0.5
		t2.scale = Vector3(2.0, 2.0, (2.2 + 0.8 * (1.0 - v)) * fl) * end; Gfx.tint(t2.material_override, Color(1.0, 0.5, 0.18, 0.6))
	BottleArt._show(g, "mouth", firing, Vector3(0.0, BURN_Y, MOUTH_Z - 0.012), 0.075 * fl * end, Color(1.0, 0.72, 0.42, 0.8))
	art.set_shader_parameter("fire", (0.8 + 0.2 * fl) if firing else 0.0); art.set_shader_parameter("heat", heat)
	var light := 0.0; var light_at := Vector3.ZERO
	if firing: light = 2.4 * fl * end; light_at = Vector3(0.0, BURN_Y + 0.02, -0.55)
	elif f >= R_STRIKE.x and ss < 0.1: light = 0.6 * flick; light_at = FLINT
	g.set_meta("pilot", lit)
	return {"trigger": trig, "lid": la, "pilot": lit, "can_at": cx.origin, "straps": straps, "spin": spin, "sparks": nsp, "firing": firing, "heat": heat,
		"hand": hd[0], "light": light, "light_at": light_at}

## its smoke, let out into the gun's smoke (GunSmoke, in the lens's space: xf the toy's place in it) s seconds after the last
## shot: wisps curling up out of the burner's mouth as it cools, fewer and fainter (as hot as it was). Only in their time
static func smoke(g: Node3D, s: float, _dt: float, sm: GunSmoke, xf: Transform3D) -> void:
	var prev: float = g.get_meta("smoke_s", 9.0)
	if s < prev: prev = -0.001   # a new shot
	elif s - prev > 0.2: prev = s
	g.set_meta("smoke_s", s)
	if prev >= 2.6: return
	var r := RandomNumberGenerator.new(); r.seed = int(s * 1000.0) * 31 + 11; var hot: float = g.get_meta("heat", 0.0)
	for i in BottleArt._ticks(prev, s, 0.12, 2.5, 0.07):
		var k := (1.0 - (s - 0.12) / 2.38) * (0.35 + 0.65 * hot)
		sm.emit(xf * (EXIT + Vector3(r.randf_range(-0.01, 0.01), 0.012, 0.0)), xf.basis * Vector3(r.randf_range(-0.02, 0.02), 0.11, -0.03), 1.7, 0.015, 0.07, 0.3 * k, "wisp", 0.8)
