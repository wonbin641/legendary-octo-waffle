class_name SlingArt
extends RefCounted
## Stage 5's bouncy-ball slingshot (탱탱볼 새총) as the reference picture shows it (1.42.0): a pistol-grip slingshot. Its
## frame of dark gunmetal: the fork's two arms rising from its front, each cut through above and below a cross bar, a flat
## square cap on top of each; the yellow rubber tubes wrapped round the arms' heads and running back to a black leather
## pouch with a swirled bouncy ball in it (pink, purple, teal and blue); an orange knob up front and an orange lever on the
## side, round screws, a slot along the top with the hole a ball pops up through; a trigger guard round a round black
## trigger; a raked grip with checkered rubber panels and, out of its foot, a clear tube of more swirled balls. Black-gloved
## hands: your right round the grip, a finger on the trigger, the thumb along the frame; your left pinching the pouch.
## After each shot the pouch snaps forward past the arms, your left hand goes forward for it, a ball pops up into it out of
## the frame and you draw it back; as you reload the empty tube is pulled out of the grip and a full one pushed in.
## Drawn in M4Art's make (its shader: worn gunmetal, steel, polymer, rubber); the balls have a shader of their own, the
## tube is clear. The toy's own frame, as every toy's: x to the right, y up, the fork toward -z, your hand's hold at 0.

const FRAME_X := 0.0145                 # the frame's half width (wide enough for a ball to come up through it)
const GRIP_X := 0.0155                  # the grip's (a tube of balls goes up into its foot)
const SPLAY := 0.36                     # how far each arm of the fork leans out from upright (radians)
const ARM_ROOT := Vector3(0.0065, 0.022, 0.0)   # where the right arm's plane rises from the frame (the left's: x mirrored)
const BALL_R := 0.0125                  # a bouncy ball's radius (2.5 cm across)
const BAND_R := 0.0032                  # the rubber tube's
const BAND_SLACK := 0.16                # the length a band would be unstretched (it thins a little as it is drawn out past it)
const RAKE := 0.14                      # the grip's rake back from upright (its tube runs down it)
const TUBE_TOP := Vector3(0.0, -0.094, 0.019)   # the tube's top, in the grip's foot
const TUBE_LEN := 0.168
const TUBE_N := 6                       # it holds a magazine's worth
const PITCH := 0.0254                   # the balls' spacing in it
const POUCH_DRAWN := Vector3(0.0, 0.052, 0.085)   # the pouch drawn back by your left hand: just behind the frame's end, at its top
const POUCH_REST := Vector3(0.0, 0.095, -0.128)   # ...let go: hanging between the arms' heads
const POUCH_FLY := Vector3(0.0, 0.104, -0.205)    # ...as far as it flies on past them as the ball leaves it
const PORT := Vector3(0.0, 0.026, -0.118)         # the hole in the top a ball pops up out of, into the pouch
const TIE := Vector3(0.0236, 0.0, -0.0018)        # where a band is tied through the pouch's end (x mirrored), in its frame
const CYCLE := [0.06, 0.30, 0.36, 0.70]           # after a shot (seconds): the pouch snaps forward; your hand has it; a ball has popped into it; it is drawn
## a reload (how far along, 0..1): the pouch let down (0.08); your hand down at the tube's cap (0.16); the tube out (0.26)
## and away (0.36); a full one back (0.48) and in (0.58); your hand up at the pouch (0.64); a ball into it (0.70); drawn (0.94)
const RL := [0.08, 0.16, 0.26, 0.36, 0.48, 0.58, 0.64, 0.70, 0.94]
const TUBE_OUT := 0.036                           # how far the tube slides down out of the grip's collar before it comes away
const AWAY := Vector3(-0.07, -0.16, 0.05)         # where the old tube is taken to, out of sight below (and the new one brought from)
const ARC := Vector3(-0.075, 0.0, 0.035)          # your left hand going down to the tube and back up: round the left of the grip
## as you reload you turn your wrist to lay the slingshot over on its side, its fork up and over to the right and its grip's
## foot out to the left where your left hand works and you see it, and lift it a little, held while the tube is changed
## (tip()): the turn (about your right wrist: WRIST; x muzzle up, y muzzle in, z rolled over) and the move (main's view)
const TIP_ROT := Vector3(0.3, 0.2, -1.1); const TIP_POS := Vector3(-0.10, 0.16, -0.05)
const WRIST := Vector3(0.016, -0.074, 0.048)      # your right wrist, where the hand turns on the forearm
const GRAB := Vector3(0.2, -0.6, 0.9)             # your left hand turned to take the tube's cap (from below it, your forearm toward you)
const C_FRAME := Color("3b3e43"); const C_CAP := Color("7a7e84"); const C_ORANGE := Color("e8641c"); const C_BAND := Color("f3c21f")
const C_GLOVE := Color("18191b"); const C_LEATHER := Color("1d1b1a"); const C_SLEEVE := Color("222a37"); const C_BLACK := Color("121315"); const C_SLOT := Color("0e0f11")

## the slot's tube runs down the grip, raked back
static func axis() -> Vector3: return Vector3(0.0, -cos(RAKE), sin(RAKE))
## an arm's plane (sx: -1 the left arm, 1 the right): leaning out from the frame
static func arm_xf(sx: float) -> Transform3D:
	return Transform3D(Basis(Vector3.BACK, -sx * SPLAY), Vector3(sx * ARM_ROOT.x, ARM_ROOT.y, ARM_ROOT.z))
## where a band leaves the head of an arm
static func anchor(sx: float) -> Vector3: return arm_xf(sx) * Vector3(0.0, 0.090, -0.1508)
## a ball's place in the tube (0: the top one), in the tube's frame (its top at 0, down its length along -y)
static func tube_slot(i: int) -> Vector3: return Vector3(0.0, -(0.0135 + i * PITCH), 0.0)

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
## a screw's head on a side (sx), its hex socket
static func _screw(k: ArtKit, p: Vector3, sx: float, r := 0.0027) -> void:
	k.paint(C_CAP, 0.85, 0.35, M4Art.STEEL); k.at(p, Vector3(0, 0, -PI / 2.0 * sx)); k.cyl(r, r * 0.82, 0.0010, 14); k.pop()
	k.paint(C_BLACK, 0.3, 0.6, M4Art.PLAIN); k.at(p + Vector3(sx * 0.0010, 0, 0), Vector3(0, 0, -PI / 2.0 * sx)); k.cyl(r * 0.42, r * 0.42, 0.0003, 6); k.pop()
## a closed curve through these (z, up) points, smoothly (Catmull-Rom), in the plane x = 0
static func _loop(pts: Array, n := 4) -> PackedVector3Array:
	var out := PackedVector3Array(); var m := pts.size()
	for i in m:
		var p0: Vector2 = pts[(i - 1 + m) % m]; var p1: Vector2 = pts[i]; var p2: Vector2 = pts[(i + 1) % m]; var p3: Vector2 = pts[(i + 2) % m]
		for j in n:
			var t := float(j) / n; var t2 := t * t; var t3 := t2 * t
			var q: Vector2 = 0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3)
			out.push_back(Vector3(0.0, q.y, q.x))
	return out

const FRAME_SIDE := [[-0.150, 0.004], [-0.149, 0.022], [-0.142, 0.030], [0.018, 0.030], [0.032, 0.028], [0.045, 0.022], [0.052, 0.015], [0.047, 0.010],
	[0.032, 0.008], [0.022, -0.001], [-0.074, -0.001], [-0.080, -0.009], [-0.142, -0.009], [-0.150, -0.004]]
const GRIP_SIDE := [[-0.017, 0.000], [-0.020, -0.014], [-0.015, -0.028], [-0.019, -0.041], [-0.012, -0.054], [-0.015, -0.067], [-0.008, -0.080], [-0.006, -0.093],
	[-0.001, -0.100], [0.038, -0.100], [0.044, -0.090], [0.046, -0.068], [0.042, -0.042], [0.035, -0.018], [0.029, -0.003], [0.020, 0.002]]
## the frame: its body, the slot along its top and the hole at its front, a recess down each side, the orange knob and
## lever, its screws, the trigger guard and the round trigger, the grip with its rubber panels and the collar at its foot
static func frame(k: ArtKit) -> void:
	k.paint(C_FRAME, 0.75, 0.42, M4Art.ALU); _side(k, FRAME_SIDE, FRAME_X * 2.0, 0.0026)
	k.paint(C_SLOT, 0.3, 0.7, M4Art.PLAIN); k.rbox(Vector3(0.0050, 0.0014, 0.104), Vector3(0, 0.0298, -0.044), 0.0004, 1)   # the slot
	k.at(Vector3(0, 0.0296, -0.118)); k.cyl(0.0132, 0.0132, 0.0008, 24); k.pop()   # the hole a ball comes up through
	k.paint(C_FRAME.lightened(0.1), 0.8, 0.36, M4Art.ALU)
	for sx: float in [-1.0, 1.0]: k.rbox(Vector3(0.0030, 0.0018, 0.104), Vector3(sx * 0.0046, 0.0306, -0.044), 0.0006, 1)   # its lips
	for sx: float in [-1.0, 1.0]:
		k.paint(Color("15161a"), 0.4, 0.6, M4Art.PLAIN); k.rbox(Vector3(0.0010, 0.0082, 0.096), Vector3(sx * (FRAME_X - 0.0002), 0.0192, -0.052), 0.0003, 1)   # the recess down its side
		k.paint(C_FRAME, 0.8, 0.4, M4Art.ALU); k.rbox(Vector3(0.0016, 0.0020, 0.100), Vector3(sx * (FRAME_X + 0.0002), 0.0138, -0.052), 0.0006, 1)   # ...its lower lip
		k.paint(C_ORANGE, 0.0, 0.42, M4Art.POLY); k.at(Vector3(sx * FRAME_X, 0.0190, -0.131), Vector3(0, 0, -PI / 2.0 * sx)); k.cyl(0.0064, 0.0058, 0.0050, 18); k.pop()   # the orange knob
		k.paint(C_BLACK, 0.3, 0.6, M4Art.PLAIN); k.at(Vector3(sx * (FRAME_X + 0.0050), 0.0190, -0.131), Vector3(0, 0, -PI / 2.0 * sx)); k.cyl(0.0024, 0.0024, 0.0006, 6); k.pop()
		for q: Vector2 in [Vector2(-0.141, 0.011), Vector2(0.030, 0.017), Vector2(-0.090, 0.005), Vector2(0.008, 0.004)]: _screw(k, Vector3(sx * FRAME_X, q.y, q.x), sx)
	k.paint(C_ORANGE, 0.0, 0.4, M4Art.POLY)   # the orange lever, on the side you see (its pivot screw)
	_side(k, [[-0.076, 0.0095], [-0.052, 0.0105], [-0.045, 0.007], [-0.046, 0.002], [-0.052, 0.0005], [-0.076, 0.002], [-0.079, 0.0058]], 0.0036, 0.0012, -(FRAME_X + 0.0016))
	_screw(k, Vector3(-(FRAME_X + 0.0034), 0.0058, -0.0725), -1.0, 0.0022)
	k.paint(C_FRAME, 0.75, 0.42, M4Art.ALU)   # the trigger guard
	k.sweep(ArtKit.spline([Vector3(0, -0.006, -0.079), Vector3(0, -0.026, -0.082), Vector3(0, -0.039, -0.071), Vector3(0, -0.042, -0.046), Vector3(0, -0.036, -0.024), Vector3(0, -0.026, -0.016)], 4),
		ArtKit.rrect(0.0046, 0.0080, 0.0016, 2), Vector2.ONE, Vector3.RIGHT)
	k.paint(C_BLACK, 0.1, 0.45, M4Art.POLY)   # the round black trigger
	_side(k, [[-0.050, -0.006], [-0.045, -0.009], [-0.044, -0.017], [-0.047, -0.026], [-0.053, -0.030], [-0.058, -0.025], [-0.057, -0.013], [-0.054, -0.007]], 0.0068, 0.0024)
	k.paint(C_FRAME, 0.75, 0.42, M4Art.ALU); _side(k, GRIP_SIDE, GRIP_X * 2.0, 0.0034)   # the grip
	k.paint(Color("1b1c1e"), 0.0, 0.7, M4Art.STIPPLE)   # its panels, checkered rubber
	for sx: float in [-1.0, 1.0]: _side(k, [[-0.010, -0.012], [-0.012, -0.040], [-0.006, -0.088], [0.034, -0.088], [0.039, -0.064], [0.035, -0.036], [0.027, -0.014]], 0.0024, 0.0008, sx * GRIP_X)
	k.paint(C_FRAME, 0.8, 0.4, M4Art.STEEL)   # the collar at its foot the tube goes up into
	_along(k, TUBE_TOP + axis() * 0.010, -axis()); k.lathe(PackedVector2Array([Vector2(0.0170, 0.0), Vector2(0.0178, 0.003), Vector2(0.0178, 0.008), Vector2(0.0165, 0.010)]), 24, 0.0, TAU, true, true); _done(k)

## the fork's two arms (a frame round two openings, a bar across between them, a solid head and foot), the flat caps on
## them, and the rubber tube's turn round each head
const ARM_LOOP := [Vector2(-0.150, 0.004), Vector2(-0.156, 0.022), Vector2(-0.166, 0.048), Vector2(-0.175, 0.072), Vector2(-0.180, 0.088),
	Vector2(-0.175, 0.097), Vector2(-0.160, 0.097), Vector2(-0.155, 0.087), Vector2(-0.146, 0.066), Vector2(-0.130, 0.045), Vector2(-0.111, 0.025),
	Vector2(-0.092, 0.010), Vector2(-0.097, 0.003), Vector2(-0.124, 0.003)]
static func fork(k: ArtKit) -> void:
	for sx: float in [-1.0, 1.0]:
		k.push(arm_xf(sx))
		k.paint(C_FRAME, 0.75, 0.42, M4Art.ALU)
		k.sweep(_loop(ARM_LOOP), ArtKit.rrect(0.0082, 0.0074, 0.0024, 2), Vector2.ONE, Vector3.RIGHT, true, false, true, 0.0, PackedFloat32Array(), true)
		k.sweep(ArtKit.spline([Vector3(0, 0.052, -0.168), Vector3(0, 0.047, -0.150), Vector3(0, 0.043, -0.133)], 3), ArtKit.rrect(0.0072, 0.0070, 0.0022, 2), Vector2.ONE, Vector3.RIGHT)   # the bar across
		k.rbox(Vector3(0.0098, 0.017, 0.031), Vector3(0, 0.091, -0.168), 0.0032)   # the head
		k.rbox(Vector3(0.0080, 0.010, 0.064), Vector3(0, 0.006, -0.121), 0.0025)   # the foot, along the frame
		_screw(k, Vector3(sx * 0.0040, 0.008, -0.136), sx, 0.0024)
		k.paint(C_CAP, 0.85, 0.32, M4Art.STEEL); k.rbox(Vector3(0.019, 0.0045, 0.034), Vector3(0, 0.1015, -0.168), 0.0014)   # the flat square cap on top
		k.paint(C_BAND, 0.0, 0.32, M4Art.PLAIN)   # the rubber tube's turn round the head
		var w := PackedVector3Array()
		for i in 16: var a := TAU * i / 16.0; w.push_back(Vector3(cos(a) * 0.0074, 0.090, -0.168 + sin(a) * 0.0180))
		k.sweep(w, ArtKit.circle(8, 0.0031), Vector2.ONE, Vector3.UP, true, false, true, 0.0, PackedFloat32Array(), true)
		k.pop()

## the pouch: black leather cupped round the ball's back, the tubes knotted through its ends (its frame: the ball's middle)
static func pouch(k: ArtKit) -> void:
	var path := PackedVector3Array(); var sc: Array = []
	path.push_back(Vector3(-0.0228, 0, -0.0015)); sc.push_back(Vector2(1.0, 0.62))
	for i in 13:
		var a := lerpf(-1.42, 1.42, i / 12.0); path.push_back(Vector3(sin(a) * 0.0152, 0, cos(a) * 0.0136)); sc.push_back(Vector2(1.0, lerpf(0.78, 1.0, cos(a))))
	path.push_back(Vector3(0.0228, 0, -0.0015)); sc.push_back(Vector2(1.0, 0.62))
	k.paint(C_LEATHER, 0.0, 0.66, M4Art.RUBBER); k.sweep(path, ArtKit.rrect(0.0024, 0.022, 0.001, 1), sc, Vector3.UP)
	k.paint(C_BAND, 0.0, 0.32, M4Art.PLAIN)
	for sx: float in [-1.0, 1.0]: k.ball(Vector3(sx * TIE.x, TIE.y, TIE.z), Vector3(0.0044, 0.0050, 0.0044), 10, 6)
## a band: a unit length of the yellow tube along -z (stretched where it is used)
static func band(k: ArtKit) -> void:
	k.paint(C_BAND, 0.0, 0.3, M4Art.PLAIN); k.tube(PackedVector3Array([Vector3.ZERO, Vector3(0, 0, -1.0)]), BAND_R, 10, false)
## a bouncy ball (its swirls are its material's: ball_mat)
static func ball(k: ArtKit) -> void:
	k.paint(Color.WHITE, 0.0, 0.2, M4Art.PLAIN); k.ball(Vector3.ZERO, Vector3.ONE * BALL_R, 18, 12)
## the clear tube (its own clear material), in its frame: its top at 0, down along -y
static func tube_glass(k: ArtKit) -> void:
	k.paint(Color.WHITE, 0.0, 0.1, M4Art.PLAIN); k.at(Vector3(0, -TUBE_LEN, 0)); k.lathe(PackedVector2Array([Vector2(0.0148, 0.0), Vector2(0.0148, TUBE_LEN)]), 28, 0.0, TAU, true, false); k.pop()
## its black rubber cap (ribbed, an orange pull tab) and the dark collar at its top
static func tube_ends(k: ArtKit) -> void:
	k.paint(C_BLACK, 0.0, 0.62, M4Art.RUBBER)
	k.at(Vector3(0, -TUBE_LEN - 0.010, 0)); k.lathe(PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.0120, 0.0004), Vector2(0.0160, 0.003), Vector2(0.0163, 0.012), Vector2(0.0150, 0.0135)]), 24, 0.0, TAU, true, true); k.pop()
	for i in 3: k.at(Vector3(0, -TUBE_LEN - 0.0085 + i * 0.0030, 0)); k.torus(0.0163, 0.0008, 24, 4); k.pop()
	k.paint(C_ORANGE, 0.0, 0.45, M4Art.POLY); k.rbox(Vector3(0.010, 0.006, 0.004), Vector3(0, -TUBE_LEN - 0.0125, 0), 0.0012)
	k.paint(Color("2a2c30"), 0.6, 0.45, M4Art.STEEL); k.at(Vector3(0, -0.006, 0)); k.lathe(PackedVector2Array([Vector2(0.0160, 0.0), Vector2(0.0162, 0.006), Vector2(0.0150, 0.007)]), 24, 0.0, TAU, true, true); k.pop()
## the follower the tube's spring pushes up under the balls: an orange disc
static func follower(k: ArtKit) -> void:
	k.paint(C_ORANGE, 0.0, 0.45, M4Art.POLY); k.at(Vector3(0, -0.0025, 0)); k.cyl(0.0138, 0.0138, 0.0050, 20); k.pop()

## your right hand round the grip: the palm on its right and round its back, three fingers round its front in its grooves,
## the first on the trigger, the thumb along the frame's left
static func right_hand(k: ArtKit) -> void:
	k.paint(C_GLOVE, 0.0, 0.55, M4Art.RUBBER)
	k.at(Vector3(0.0235, -0.044, 0.016), Vector3(-RAKE, 0, 0)); k.rbox(Vector3(0.016, 0.084, 0.062), Vector3.ZERO, 0.0075, 3); k.pop()
	k.at(Vector3(0.0095, -0.046, 0.054), Vector3(-RAKE, 0, 0)); k.rbox(Vector3(0.043, 0.078, 0.016), Vector3.ZERO, 0.0075, 3); k.pop()
	for q: Array in [[-0.028, -0.0150, 0.0088, 0.0079], [-0.054, -0.0120, 0.0086, 0.0076], [-0.080, -0.0080, 0.0078, 0.0068]]:
		var y: float = q[0]; var zf: float = q[1]
		_limb(k, [Vector3(0.025, y, zf + 0.018), Vector3(0.024, y, zf + 0.002), Vector3(0.015, y, zf - 0.0080), Vector3(0.0, y, zf - 0.0100),
			Vector3(-0.015, y, zf - 0.0080), Vector3(-0.0245, y, zf + 0.003), Vector3(-0.0255, y, zf + 0.014)], float(q[2]), float(q[3]))
	_limb(k, [Vector3(0.025, -0.014, -0.004), Vector3(0.022, -0.016, -0.030), Vector3(0.012, -0.019, -0.048), Vector3(0.003, -0.021, -0.059), Vector3(-0.003, -0.022, -0.061)], 0.0084, 0.0074)
	_limb(k, [Vector3(0.016, -0.004, 0.046), Vector3(0.0, 0.0, 0.041), Vector3(-0.018, 0.006, 0.024), Vector3(-0.0235, 0.012, 0.0), Vector3(-0.0235, 0.015, -0.022)], 0.0100, 0.0084)
## ...and its forearm: the wrist, the glove's cuff and your sleeve (the hand turns on it as you reload: WRIST)
static func right_arm(k: ArtKit) -> void:
	k.paint(C_GLOVE, 0.0, 0.55, M4Art.RUBBER)
	_limb(k, [WRIST, Vector3(0.024, -0.104, 0.084), Vector3(0.032, -0.132, 0.124)], 0.0240, 0.0262, 16)   # the wrist
	_limb(k, [Vector3(0.033, -0.134, 0.128), Vector3(0.036, -0.146, 0.146)], 0.0285, 0.0285, 16)   # the cuff
	k.paint(C_SLEEVE, 0.0, 0.95, M4Art.PLAIN); _limb(k, [Vector3(0.035, -0.142, 0.140), Vector3(0.044, -0.200, 0.232), Vector3(0.054, -0.262, 0.330)], 0.0330, 0.0370, 16)
## your left hand pinching the pouch from behind (its frame: the ball's middle), as the picture's: the thumb on the leather
## at its back, the first finger under it, the rest curled, so the ball shows in front of them; open: the thumb and finger
## apart, just let go
static func left_hand(k: ArtKit, open: bool) -> void:
	k.paint(C_GLOVE, 0.0, 0.55, M4Art.RUBBER)
	k.at(Vector3(-0.020, -0.027, 0.062), Vector3(-0.25, 0.25, 0.0)); k.rbox(Vector3(0.026, 0.058, 0.050), Vector3.ZERO, 0.010, 3); k.pop()   # the back of the hand
	var thumb := [Vector3(-0.022, 0.002, 0.066), Vector3(-0.014, 0.008, 0.044), Vector3(-0.006, 0.0085, 0.029), Vector3(0.0, 0.0065, 0.0205)]
	var index := [Vector3(-0.023, -0.014, 0.068), Vector3(-0.012, -0.016, 0.044), Vector3(-0.004, -0.0125, 0.029), Vector3(0.0, -0.0075, 0.0205)]
	if open:
		thumb = [Vector3(-0.022, 0.002, 0.066), Vector3(-0.012, 0.016, 0.050), Vector3(-0.002, 0.027, 0.040), Vector3(0.005, 0.032, 0.034)]
		index = [Vector3(-0.023, -0.014, 0.068), Vector3(-0.010, -0.026, 0.050), Vector3(0.0, -0.035, 0.038), Vector3(0.006, -0.040, 0.031)]
	_limb(k, thumb, 0.0098, 0.0084); _limb(k, index, 0.0090, 0.0077)
	for y: float in [-0.030, -0.045, -0.058]:   # the other three, curled into the palm
		_limb(k, [Vector3(-0.026, y, 0.070), Vector3(-0.012, y + 0.001, 0.056), Vector3(-0.004, y - 0.003, 0.043), Vector3(-0.009, y - 0.008, 0.033), Vector3(-0.018, y - 0.009, 0.032)], 0.0086, 0.0072)
	_limb(k, [Vector3(-0.022, -0.050, 0.088), Vector3(-0.034, -0.074, 0.130), Vector3(-0.048, -0.098, 0.174)], 0.0235, 0.0260, 16)   # the wrist
	_limb(k, [Vector3(-0.049, -0.100, 0.177), Vector3(-0.055, -0.111, 0.196)], 0.0282, 0.0282, 16)   # the cuff
	k.paint(C_SLEEVE, 0.0, 0.95, M4Art.PLAIN); _limb(k, [Vector3(-0.052, -0.106, 0.188), Vector3(-0.076, -0.150, 0.264), Vector3(-0.104, -0.198, 0.352)], 0.0330, 0.0370, 16)
static func left_pinch(k: ArtKit) -> void: left_hand(k, false)
static func left_open(k: ArtKit) -> void: left_hand(k, true)

# ---------------- the materials ----------------
## the swirled rubber of a bouncy ball: pink, purple, teal and blue turning round it, fine pale lines between them, glossy.
## hand: in your hands (it marks its pixels as the rest of the toy's shader does: MoonShadow.HAND), else out in the room
const BALL_SHADER := """
shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx;
%s
varying vec3 opos;
%s
vec3 lin(vec3 s) { return mix(s / 12.92, pow((s + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), s)); }
void vertex() { opos = VERTEX; }
void fragment() {
	vec3 d = normalize(opos);
	float w = atan(d.z, d.x) + d.y * 4.2 + sin(d.y * 6.0 + d.x * 3.0) * 0.9;
	float s1 = sin(w * 2.0 + sin(d.z * 5.0 - d.y * 3.0) * 1.3);
	float s2 = sin(w * 3.0 - d.y * 5.0 + 1.7);
	vec3 c = mix(vec3(0.98, 0.22, 0.68), vec3(0.50, 0.20, 0.88), smoothstep(-0.25, 0.25, s1));
	c = mix(c, mix(vec3(0.08, 0.78, 0.72), vec3(0.16, 0.36, 0.95), smoothstep(-0.3, 0.3, s2)), smoothstep(0.35, 0.75, sin(w + 0.6)));
	c = mix(c, vec3(0.96, 0.93, 1.0), (1.0 - smoothstep(0.0, 0.10, abs(s1))) * 0.45);
	vec3 a = albedo_of(lin(c));
	ALBEDO = a; ROUGHNESS = 0.2; METALLIC = 0.0; SPECULAR = 0.65;
	float nv = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	EMISSION = a * 0.12 + albedo_of(vec3(0.07)) * pow(1.0 - nv, 4.0);
}
"""
static var _ball_mats := {}
static func ball_mat(hand := true) -> ShaderMaterial:
	if not _ball_mats.has(hand):
		var sh := Shader.new(); sh.code = BALL_SHADER % ["stencil_mode write, compare_always, %d;" % MoonShadow.HAND if hand else "", Gfx.ALBEDO_GLSL]
		var m := ShaderMaterial.new(); m.shader = sh; _ball_mats[hand] = m
	return _ball_mats[hand]
static var _glass: StandardMaterial3D = null
## the clear tube's plastic
static func glass_mat() -> StandardMaterial3D:
	if _glass == null:
		_glass = StandardMaterial3D.new(); _glass.albedo_color = Color(0.86, 0.94, 1.0, 0.2); _glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_glass.roughness = 0.08; _glass.metallic_specular = 0.9; _glass.rim_enabled = true; _glass.rim = 0.6; _glass.rim_tint = 0.2
	return _glass

# ---------------- the slingshot ----------------
static func _mi(parent: Node3D, key: String, make: Callable, mat: Material, name: String) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); mi.mesh = M4Art.built(key, make); mi.material_override = mat; mi.name = name
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; parent.add_child(mi); return mi

## the slingshot in your hands: its parts as nodes the motion moves (pose), drawn and loaded
static func build() -> Node3D:
	var g := Node3D.new(); var art := M4Art.parts_mat(); var bm := ball_mat(true)
	_mi(g, "sl_frame", frame, art, "frame"); _mi(g, "sl_fork", fork, art, "fork"); _mi(g, "sl_rhand", right_hand, art, "rhand"); _mi(g, "sl_rarm", right_arm, art, "rarm")
	var P := Node3D.new(); P.name = "pouch"; g.add_child(P)
	_mi(P, "sl_pouch", pouch, art, "leather"); var held := _mi(P, "sl_ball", ball, bm, "ball"); held.rotation = Vector3(0.4, 1.1, 0.2)
	for nm: String in ["band_l", "band_r"]: _mi(g, "sl_band", band, art, nm)
	var H := Node3D.new(); H.name = "lhand"; g.add_child(H)
	_mi(H, "sl_lpinch", left_pinch, art, "pinch"); _mi(H, "sl_lopen", left_open, art, "open")
	var T := Node3D.new(); T.name = "tube"; g.add_child(T); T.position = TUBE_TOP; T.rotation.x = -RAKE
	_mi(T, "sl_tube_ends", tube_ends, art, "ends"); _mi(T, "sl_follower", follower, art, "follower")
	for i in TUBE_N:
		var b := _mi(T, "sl_ball", ball, bm, "ball%d" % i); b.position = tube_slot(i); b.rotation = Vector3(1.3 * i, 0.7 + 2.1 * i, 0.5 * i)
	_mi(T, "sl_tube_glass", tube_glass, glass_mat(), "glass")
	var feed := _mi(g, "sl_ball", ball, bm, "feed"); feed.visible = false; feed.set_meta("spin", Vector3(2.0, 0.3, 1.0))
	pose(g, -1.0, float(TUBE_N), float(TUBE_N), 9.0)
	return g

## how far it is lifted and turned for the reload (0..1) at f along it: up as your hand goes down to the tube, held while
## the tube is changed, down again as your hand comes back up to the pouch
static func tip(f: float) -> float:
	if f < 0.0: return 0.0
	return _ease(f / RL[1]) * (1.0 - _ease((f - RL[5]) / (RL[6] + 0.04 - RL[5])))
static func _ease(u: float) -> float:
	var t := clampf(u, 0.0, 1.0); return t * t * (3.0 - 2.0 * t)
## a rubber band from a to b: the unit band stretched along, thinner as it is drawn out
static func _stretch(n: Node3D, a: Vector3, b: Vector3) -> void:
	var d := b - a; var L := d.length()
	if L < 0.0005: n.visible = false; return
	n.visible = true; var z := -d / L; var x := Vector3.UP.cross(z)
	if x.length() < 0.001: x = Vector3.RIGHT
	x = x.normalized(); var y := z.cross(x); var thin := clampf(sqrt(BAND_SLACK / L), 0.8, 1.0)
	n.transform = Transform3D(Basis(x * thin, y * thin, z * L), a)

## how it looks now: f how far a reload has got (-1: not reloading), mag the balls left of max, s the seconds since the
## last shot. Returns what it shows, for the checks: {pouch, hand, has (a ball in the pouch), pop (one on its way up into
## it, 0..1, else -1), shut (your left hand pinching), tube (the balls in the tube), out (how far the tube is out), away (how
## far it is taken away, 0..1), tip (how far it is turned over for the reload, 0..1)} (before the turn: in its own frame)
static func pose(g: Node3D, f: float, mag: float, max_mag: float, s: float) -> Dictionary:
	var P: Node3D = g.get_node("pouch"); var H: Node3D = g.get_node("lhand"); var T: Node3D = g.get_node("tube"); var feed: Node3D = g.get_node("feed")
	var pp := POUCH_DRAWN; var hp := POUCH_DRAWN; var hrot := Vector3.ZERO; var prot := Vector3.ZERO; var shut := true
	var has := mag > 0.0; var pop := -1.0; var n := maxf(0.0, mag - 1.0); var out := 0.0; var off := Vector3.ZERO
	var cap := func(o: float) -> Vector3: return TUBE_TOP + axis() * (o + TUBE_LEN + 0.004)
	if f < 0.0:
		if s < CYCLE[0]:   # let go: the pouch snaps forward past the arms' heads, the ball off out of it
			var u: float = s / float(CYCLE[0]); pp = POUCH_DRAWN.lerp(POUCH_FLY, u * u); prot.x = -0.6 * u
			hp = POUCH_DRAWN + Vector3(-0.006, 0.004, 0.008) * u; shut = false; has = false; n = mag
		elif s < CYCLE[1]:   # it springs back and swings about between them as your hand goes forward for it
			var u: float = (s - float(CYCLE[0])) / (float(CYCLE[1]) - float(CYCLE[0])); var sw := exp(-u * 4.0) * cos(u * 10.0)
			pp = POUCH_REST + (POUCH_FLY - POUCH_REST) * sw + Vector3(0, 0.010 * exp(-u * 3.0) * sin(u * 14.0), 0); prot.x = -0.6 * exp(-u * 3.0) * cos(u * 9.0)
			hp = (POUCH_DRAWN + Vector3(-0.006, 0.004, 0.008)).lerp(POUCH_REST, _ease(u)); shut = false; has = false; n = mag
		elif s < CYCLE[2]:   # your hand has it; a ball pops up out of the frame into it
			pp = POUCH_REST; hp = POUCH_REST; has = false
			if mag > 0.0: pop = (s - float(CYCLE[1])) / (float(CYCLE[2]) - float(CYCLE[1]))
		elif mag > 0.0:   # and draws it back (and holds it there)
			pp = POUCH_REST.lerp(POUCH_DRAWN, _ease((s - float(CYCLE[2])) / (float(CYCLE[3]) - float(CYCLE[2])))); hp = pp
		else: pp = POUCH_REST; hp = POUCH_REST; has = false; n = 0.0   # (none left: it waits for the reload, held at the heads)
	else:
		var was := POUCH_DRAWN if mag > 0.0 else POUCH_REST
		# the tube: out down the grip, taken away (and the full one brought), back up into it
		if f >= RL[1] and f < RL[4]: out = TUBE_OUT * _ease((f - RL[1]) / (RL[2] - RL[1]))
		elif f >= RL[4] and f < RL[5]: out = TUBE_OUT * (1.0 - _ease((f - RL[4]) / (RL[5] - RL[4])))
		if f >= RL[2] and f < RL[3]: off = AWAY * _ease((f - RL[2]) / (RL[3] - RL[2]))
		elif f >= RL[3] and f < RL[4]: off = AWAY * (1.0 - _ease((f - RL[3]) / (RL[4] - RL[3])))
		if f < RL[3]: n = maxf(0.0, mag - 1.0)   # (the old tube: what was left in it)
		else: n = max_mag - (1.0 if (mag > 0.0 or f >= RL[7]) else 0.0)   # (the full one: one goes up into the pouch if it had none)
		has = mag > 0.0 or f >= RL[7]
		if f < RL[0]:   # the pouch let down to the heads
			pp = was.lerp(POUCH_REST, _ease(f / RL[0])); hp = pp
		elif f < RL[1]:   # your hand down to the tube's cap
			var u := _ease((f - RL[0]) / (RL[1] - RL[0]))
			pp = POUCH_REST; hp = POUCH_REST.lerp(cap.call(0.0), u) + ARC * sin(PI * u); hrot = GRAB * u; shut = f > RL[1] - 0.02
		elif f < RL[5]:   # holding it: out, away, the full one back and in
			pp = POUCH_REST; hp = cap.call(out) + off; hrot = GRAB
		elif f < RL[6]:   # up to the pouch again
			pp = POUCH_REST; var u := _ease((f - RL[5]) / (RL[6] - RL[5])); hp = cap.call(0.0).lerp(POUCH_REST, u) + ARC * sin(PI * u); hrot = GRAB * (1.0 - u); shut = false
		elif f < RL[7]:   # it takes the pouch; a ball pops up into it if it had none
			pp = POUCH_REST; hp = POUCH_REST
			if mag <= 0.0: pop = (f - RL[6]) / (RL[7] - RL[6])
		else:   # and draws it back
			pp = POUCH_REST.lerp(POUCH_DRAWN, _ease((f - RL[7]) / (RL[8] - RL[7]))); hp = pp
	P.position = pp; P.rotation = prot; (P.get_node("ball") as Node3D).visible = has
	H.position = hp; H.rotation = hrot; (H.get_node("pinch") as Node3D).visible = shut; (H.get_node("open") as Node3D).visible = not shut
	_stretch(g.get_node("band_l"), anchor(-1.0), P.transform * Vector3(-TIE.x, TIE.y, TIE.z)); _stretch(g.get_node("band_r"), anchor(1.0), P.transform * TIE)
	T.transform = Transform3D(Basis(Vector3.RIGHT, -RAKE), TUBE_TOP + axis() * out + off)
	var nb := clampi(int(round(n)), 0, TUBE_N)
	for i in TUBE_N: (T.get_node("ball%d" % i) as Node3D).visible = i < nb
	(T.get_node("follower") as Node3D).position = tube_slot(nb) + Vector3(0, PITCH - BALL_R - 0.003, 0)   # (just under the last ball)
	feed.visible = pop >= 0.0 and pop < 1.0
	if feed.visible: var e := _ease(pop); feed.transform = Transform3D(Basis.from_euler(feed.get_meta("spin")), PORT.lerp(pp, e) + Vector3(0, 0.012 * sin(PI * e), 0))
	# as you reload, your hand and all it holds turn on your wrist (your forearm does not turn with them)
	var tk := tip(f); var q := Transform3D.IDENTITY
	if tk > 0.0: var b := Basis.from_euler(TIP_ROT * tk); q = Transform3D(b, WRIST - b * WRIST)
	for nm: String in ["frame", "fork", "rhand"]: (g.get_node(nm) as Node3D).transform = q
	if tk > 0.0:
		for nd: Node3D in [P, H, T, g.get_node("band_l"), g.get_node("band_r")]: nd.transform = q * nd.transform
		if feed.visible: feed.transform = q * feed.transform
	return {"pouch": pp, "hand": hp, "has": has, "pop": pop, "shut": shut, "tube": nb, "out": out, "away": off.length() / AWAY.length(), "tip": tk}
