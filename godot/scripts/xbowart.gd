class_name XbowArt
extends RefCounted
## Stage 5's toy sniper rifle, the thumbtack crossbow (압정 쇠뇌), as the owner's photograph and film show it (1.54.0): a
## pistol crossbow of oiled oak with a bow of blackened spring steel. The stock (its flat top with a fine groove down it, the
## grip curving down behind with a hump over the web of your hand), the steel bracket round its nose (the top strap flush
## with the wood and its two domed screws, a side plate on each side with a big cross-head screw), the bow through the
## stock under it (a flat steel strip swept back on each side to a rolled eyelet), the twisted dark string from each
## eyelet back to the latch, a steel fin standing on the top that holds it, and the hooked trigger under the stock. The
## owner's sight is the front plate: in the film the tack struck it and bounced back, so (as the owner asks) it is a big
## steel ring on a stem, its hole wide enough for the tack's disc to fly through it, the tack's line through its middle.
## The tack: a big red push pin (its back knob, its body, the disc behind the needle, the steel needle) lying on the top
## with its needle forward and its knob against the string. The spare tacks stuck in a cork strip on a steel rail low on
## the stock's left (as many as are left to load). Black fingerless gloves: your right hand round the grip, its first
## finger on the trigger; your left comes up to work the bow.
## Each shot: the trigger back, the latch drops, the string snaps forward and the tack flies out through the ring
## (Tacks: it flies, sticks needle first in what it strikes); the bow and string shiver. Your left hand comes up, draws the
## string back till the latch catches it, plucks the next tack out of the cork, lays it in front of the string and goes
## down again (Toys.SHOT_SND: the draw, the latch, the pluck, the tack laid). A reload: the empty strip pulled off and
## dropped, the next one brought up and pressed on, the string drawn and a tack laid if it needs it.
## Measured from the owner's photograph (2000 x 1342, the crossbow's left side: its nose at x 604, your hand's hold at
## x 1462, y 800), 0.40 mm a pixel; the bow laid flat as the film shows it (the photograph is side-on: its bow seen edge
## on as an arc up and down), its sweep and span from the photograph's arc. ArtKit's shapes in a shader of its own (oak,
## blackened steel, the red plastic, the needle, the string, cork, the glove's leather, skin). The toy's own frame, as
## every toy's: x to the right, y up, the nose toward -z, your hand's hold at 0.

const S := 0.0004
static func zp(px: float) -> float: return (px - 1462.0) * S
static func yp(py: float) -> float: return (800.0 - py) * S
## the photograph's pixels [x, y] as the toy's own [z, y]
static func _px(pts: Array) -> Array:
	var out: Array = []
	for q: Array in pts: out.push_back([zp(float(q[0])), yp(float(q[1]))])
	return out
## ...a point of it (at x)
static func p3(px: float, py: float, x := 0.0) -> Vector3: return Vector3(x, yp(py), zp(px))

const LENGTH := 0.39                    # from the ring's front to the grip's back
const HW := 0.0135                      # the stock's half width (the film: about as wide as two fingers)
const TOP_Y := 0.0796                   # its flat top (y 601)
const NOSE_Z := -0.3432                 # its nose (x 604)
const TACK_Y := 0.0954                  # a tack's axis lying on the top (its disc's edge on the wood)
const TACK_L := 0.0856                  # a tack: from its knob's back to its needle's point
const TACK_R := 0.0155                  # ...its disc's radius (the widest of it)
const SC := Vector3(0.0, 0.0881, -0.0866)   # the string's middle caught in the latch's notch (behind the knob's round back)
const TACK_BACK := -0.0879              # a laid tack's back (its knob against the string)
const REST_M := Vector3(0.0, 0.0806, -0.2505)   # the string's middle let go: on the top, the bow straightened
const RING_Z := -0.3464                 # the ring sight: its plate's middle (just in front of the bracket), its hole and its edge
const RING_IN := 0.0225
const RING_OUT := 0.0310
const RING_T := 0.0032
const RING_C := Vector3(0.0, TACK_Y, RING_Z)   # ...its middle: on the tack's line
const EXIT := Vector3(0.0, TACK_Y, -0.362)     # where a tack is out of the ring
const SHOT_OUT := 0.7
## where a tack is seen to set off from, the toy at xf in the world and the eye at eye: along the line from the eye to the
## ring, SHOT_OUT from the eye (the toy in your hands is drawn in a lens of its own: there it is at the ring)
static func shot_from(eye: Vector3, xf: Transform3D) -> Vector3: var at := xf * EXIT; return eye + (at - eye).normalized() * SHOT_OUT
const BOW_Y := 0.050                    # the bow: its strip's middle height, through the stock here (x 625)
const BOW_Z := -0.3348
const BOW_H := 0.0100                   # ...the strip: how tall, how thick
const BOW_T := 0.0026
const ROOT_X := 0.0168                  # each arm bends about here (where it leaves the side plate)
const BEND := 0.10                      # ...forward this far (radians) as the string is let go
## each arm's line out from the stock: [across, back of BOW_Z] (the photograph's arc, laid flat)
const ARM := [[0.000, 0.0000], [0.0100, 0.0000], [0.0168, 0.0012], [0.0250, 0.0040], [0.0330, 0.0080], [0.0410, 0.0140], [0.0490, 0.0222], [0.0570, 0.0320],
	[0.0650, 0.0430], [0.0730, 0.0545], [0.0810, 0.0655], [0.0880, 0.0748], [0.0950, 0.0818], [0.1020, 0.0858], [0.1080, 0.0872]]
const EYE := Vector2(0.1110, 0.0880)    # the eyelet at its end, where the string is looped on: [across, back]
const LATCH_PIN := Vector3(0.0, 0.0730, -0.0780)   # the latch fin's pin (in the stock under it); tipped forward this far as it lets go (down into its slot, all of it under the tack's way)
const LATCH_DROP := -1.3
const TRIGGER_AT := Vector3(0.0, 0.0345, -0.0760); const TRIGGER_PULL := -0.28   # the trigger's pin (in the stock over its slot, x 1272); pulled back this far
const INDEX_AT := Vector3(0.0262, 0.0130, -0.0300)   # your right first finger's knuckle (it follows the trigger)
const STRIP_N := 5                      # the spare tacks' cork strip: how many it holds, where each sits along it
const STRIP_Z := [-0.268, -0.235, -0.202, -0.169, -0.136]
const STRIP_X := -0.0267                # ...its outer face, its middle's height, its middle along the stock
const STRIP_Y := 0.0380
const STRIP_C := -0.2020
const RELOAD := 2.6                     # a reload's seconds (Weapons sniper: the empty strip's fall is timed by it)

# what each surface is (UV2.x in the mesh): the shader's patterns (the glove and skin as CapArt's, whose fingers they are)
const PLAIN := 0; const OAK := 1; const STEEL := 2; const RED := 3; const NEEDLE := 4; const CORD := 5; const CORK := 6; const GLOVE := 7
const SKIN := 8; const DARK := 9
const C_OAK := Color("94633f"); const C_STEEL := Color("3d3a39"); const C_RED := Color("e0262a"); const C_NEEDLE := Color("c9c6c2")
const C_CORD := Color("1d1b1a"); const C_CORK := Color("b0855a"); const C_DARK := Color("0d0c0b"); const C_RAIL := Color("2f2d2c")

# ---------------- the outlines (the photograph's pixels) ----------------
## the stock side-on: its nose, the flat top, the hump and the hollow behind the grip, the grip, its foot, the underside's
## belly and its front
const STOCK_PX := [[604, 612], [607, 603.5], [614, 601], [1383, 601], [1441, 603], [1494, 615], [1512, 625], [1515, 633], [1513, 641], [1490, 665], [1478, 683],
	[1475, 697], [1477, 712], [1484, 724], [1503, 745], [1526, 779], [1538, 807], [1543, 835], [1541, 852], [1534, 865], [1517, 881], [1490, 895], [1462, 898],
	[1439, 896], [1415, 888], [1405, 870], [1398, 840], [1390, 806], [1376, 776], [1351, 751], [1321, 737], [1300, 732], [1262, 729], [1235, 730], [1200, 738],
	[1145, 759], [1107, 761], [1048, 751], [1000, 739], [951, 727], [886, 718], [840, 715], [777, 715], [738, 722], [712, 729], [690, 732], [612, 733], [606, 730],
	[604, 724]]
## the trigger's hook: down from its pivot, curving forward at its foot (its middle line)
const TRIGGER_PX := [[1276, 735], [1281, 746], [1283, 760], [1282, 776], [1278, 790], [1271, 803], [1262, 813]]
## the latch fin side-on [z, y] (its foot down in its slot; the notch the string sits in on its front)
const FIN := [[-0.0950, 0.0770], [-0.0950, 0.0796], [-0.0904, 0.0808], [-0.0886, 0.0822], [-0.0878, 0.0850], [-0.0876, 0.0868],
	[-0.0872, 0.0874], [-0.0866, 0.0872], [-0.0860, 0.0874], [-0.0856, 0.0890], [-0.0850, 0.0912], [-0.0838, 0.0928], [-0.0822, 0.0932],
	[-0.0806, 0.0922], [-0.0790, 0.0890], [-0.0772, 0.0840], [-0.0760, 0.0796], [-0.0760, 0.0770]]
## a tack's red plastic turned round its axis: [radius, back of its knob's back... forward] (its knob, its body, the disc)
const TACK_PROF := [[0.0, 0.0], [0.0062, 0.0002], [0.0105, 0.0010], [0.0126, 0.0024], [0.0130, 0.0040], [0.0128, 0.0058], [0.0118, 0.0070], [0.0090, 0.0078],
	[0.0072, 0.0084], [0.0068, 0.0096], [0.0070, 0.0200], [0.0080, 0.0370], [0.0090, 0.0390], [0.0118, 0.0402], [0.0145, 0.0410], [0.0155, 0.0424], [0.0155, 0.0472],
	[0.0148, 0.0488], [0.0128, 0.0496], [0.0, 0.0498]]
## ...its needle
const NEEDLE_PROF := [[0.00072, 0.0490], [0.00072, 0.0790], [0.00040, 0.0835], [0.0, 0.0856]]

# ---------------- the shapes ----------------
## a screw's round head on a face whose way out is d: its dome, the cross in it (cross) or not
static func _screw(k: ArtKit, p: Vector3, d: Vector3, r: float, h: float, cross := true) -> void:
	k.paint(C_STEEL, 0.75, 0.42, STEEL); k.dome(p, d, r, h, 16)
	if not cross: return
	k.paint(C_DARK, 0.0, 0.85, DARK)
	var u := Vector3(0.0, 1.0, 0.0) if absf(d.y) < 0.7 else Vector3(0.0, 0.0, 1.0)
	for a: float in [PI * 0.25, -PI * 0.25]:
		k.toward(p + d * (h * 0.62), d, u.rotated(d, a)); k.rbox(Vector3(r * 1.25, r * 0.22, h * 0.5), Vector3.ZERO, 0.00008, 1); k.pop()
## a hex nut (a washer under it, the bolt's end out of it) on a face whose way out is d
static func _nut(k: ArtKit, p: Vector3, d: Vector3) -> void:
	k.paint(C_STEEL, 0.75, 0.4, STEEL)
	BottleArt._along(k, p, d); k.cyl(0.0056, 0.0056, 0.0008, 18); BottleArt._done(k)
	BottleArt._along(k, p + d * 0.0008, d); k.cyl(0.0044, 0.0044, 0.0030, 6, true, false); BottleArt._done(k)
	BottleArt._along(k, p + d * 0.0038, d); k.cyl(0.0021, 0.0019, 0.0022, 12); BottleArt._done(k)

## the stock: the oak (its edges rounded as a carver leaves them)
static func stock(k: ArtKit) -> void:
	k.paint(C_OAK, 0.0, 0.42, OAK); BottleArt._side(k, _px(STOCK_PX), HW * 2.0, 0.0056, 0.0)

## the steel on it that does not move: the bracket round the nose (its front, its top strap and side plates, their
## screws), the ring sight on its stem and the nuts on its front, the bow's strip through the stock, the latch's plate and
## pin, the trigger's plate and pin, the rail the cork strip is clipped on
static func metal(k: ArtKit) -> void:
	k.paint(C_STEEL, 0.7, 0.45, STEEL)
	var zc := (NOSE_Z - 0.0016 + zp(700)) * 0.5; var zl := zp(700) - (NOSE_Z - 0.0016)
	k.rbox(Vector3(HW * 2.0 + 0.0034, 0.0500, 0.0016), Vector3(0.0, 0.0546, NOSE_Z - 0.0008), 0.0006, 2)   # the bracket's front
	k.rbox(Vector3(0.0160, 0.0016, zl), Vector3(0.0, TOP_Y - 0.0006, zc), 0.0006, 2)   # its top strap (let into the wood's flat)
	for sx: float in [-1.0, 1.0]:
		k.rbox(Vector3(0.0017, yp(625) - yp(720), zl), Vector3(sx * (HW + 0.0008), (yp(625) + yp(720)) * 0.5, zc), 0.0007, 2)   # a side plate
		_screw(k, Vector3(sx * (HW + 0.0016), yp(665), zp(675)), Vector3(sx, 0.0, 0.0), 0.0044, 0.0019)
		_screw(k, Vector3(sx * 0.0045, TOP_Y + 0.0002, zp(665)), Vector3.UP, 0.0024, 0.0004, false)   # (flush: a tack's disc flies over them)
		k.paint(C_STEEL, 0.75, 0.4, STEEL); k.dome(Vector3(sx * (HW + 0.0001), LATCH_PIN.y, LATCH_PIN.z), Vector3(sx, 0.0, 0.0), 0.0016, 0.0005, 10)   # the latch's pin's ends
		k.dome(Vector3(sx * (HW + 0.0001), TRIGGER_AT.y, TRIGGER_AT.z), Vector3(sx, 0.0, 0.0), 0.0016, 0.0005, 10)   # ...and the trigger's
	# the ring sight: the ring (round edged), its stem down over the bracket's front, two nuts on it
	k.paint(C_STEEL, 0.7, 0.4, STEEL)
	var ring := PackedVector3Array(); var n := k.sides(48); var rm := (RING_IN + RING_OUT) * 0.5
	for i in n: var a := TAU * float(i) / n; ring.push_back(RING_C + Vector3(cos(a), sin(a), 0.0) * rm)
	k.sweep(ring, ArtKit.rrect(RING_OUT - RING_IN, RING_T, 0.0012, 2), Vector2.ONE, Vector3(0.0, 0.0, 1.0), true, false, true, 0.0, PackedFloat32Array(), true)
	k.at(Vector3(0.0, (0.0280 + 0.0690) * 0.5, RING_Z)); k.extrude(ArtKit.rrect(0.024, 0.0690 - 0.0280, 0.004, 3), RING_T, 0.0008, 2); k.pop()
	for y: float in [0.0505, 0.0365]: _nut(k, Vector3(0.0, y, RING_Z - RING_T * 0.5), Vector3(0.0, 0.0, -1.0))
	# the bow's strip through the stock (seen only at the side plates)
	k.paint(C_STEEL, 0.7, 0.45, STEEL); k.rbox(Vector3(ROOT_X * 2.0, BOW_H, BOW_T), Vector3(0.0, BOW_Y, BOW_Z), 0.0008, 1)
	# the latch's plate on the top round the fin's slot (let in flush with the wood), the slot's dark (a hair over the
	# plate, no more: the tack's knob goes over it)
	k.rbox(Vector3(0.0090, 0.0010, 0.0260), Vector3(0.0, TOP_Y - 0.0004, -0.0855), 0.0003, 1)
	k.paint(C_DARK, 0.0, 0.9, DARK); k.rbox(Vector3(0.0034, 0.0008, 0.0212), Vector3(0.0, TOP_Y - 0.0002, -0.0855), 0.0002, 1)
	# the trigger's plate under the stock, its slot
	k.paint(C_STEEL, 0.7, 0.45, STEEL); k.rbox(Vector3(0.0080, 0.0010, 0.0300), Vector3(0.0, yp(730) - 0.0004, -0.0720), 0.0003, 1)
	k.paint(C_DARK, 0.0, 0.9, DARK); k.rbox(Vector3(0.0036, 0.0008, 0.0140), Vector3(0.0, yp(730) - 0.0010, -0.0740), 0.0002, 1)
	# the rail the cork strip clips onto, low on the left, and its screws
	k.paint(C_RAIL, 0.7, 0.45, STEEL); k.rbox(Vector3(0.0013, 0.0230, 0.1760), Vector3(-HW - 0.0004, STRIP_Y, STRIP_C), 0.0004, 1)
	for z: float in [-0.284, -0.120]: _screw(k, Vector3(-HW - 0.0011, STRIP_Y, z), Vector3(-1.0, 0.0, 0.0), 0.0022, 0.0008)

## one arm of the bow (sx: which side), in the toy's frame as the string is drawn: the flat strip swept back, a little
## narrower to its end, rolled into an eyelet there, the string's loop round it
static func arm(k: ArtKit, sx: float) -> void:
	var path := PackedVector3Array(); var sc: Array = []
	for i in ARM.size():
		var q: Array = ARM[i]; path.push_back(Vector3(sx * float(q[0]), BOW_Y, BOW_Z + float(q[1])))
		sc.push_back(Vector2(1.0, lerpf(1.0, 0.78, smoothstep(0.4, 1.0, float(i) / (ARM.size() - 1.0)))))
	var smooth := ArtKit.spline(Array(path), 3); var ss: Array = []
	for i in smooth.size(): ss.push_back(sc[mini(int(float(i) / 3.0), sc.size() - 1)])
	k.paint(C_STEEL, 0.7, 0.42, STEEL); k.sweep(smooth, ArtKit.rrect(BOW_T, BOW_H, 0.0009, 2), ss, Vector3.UP, true, true)
	var e := Vector3(sx * EYE.x, BOW_Y, BOW_Z + EYE.y)
	BottleArt._along(k, e - Vector3(0.0, BOW_H * 0.40, 0.0), Vector3.UP); k.cyl(0.0032, 0.0032, BOW_H * 0.80, 16); BottleArt._done(k)   # (the eye the strip's end is rolled into)
	k.paint(C_CORD, 0.0, 0.8, CORD); k.at(e); k.torus(0.0041, 0.0010, 14, 5); k.pop()   # (the string's loop round it)
## where an arm's eyelet is (sx: which side), the arm bent forward by b (radians: BEND as the string is let go)
static func eye_at(sx: float, b: float) -> Vector3:
	return arm_xf(sx, b) * Vector3(sx * EYE.x, BOW_Y, BOW_Z + EYE.y)
## ...the arm's own turn about its root for that bend
static func arm_xf(sx: float, b: float) -> Transform3D:
	var root := Vector3(sx * ROOT_X, BOW_Y, BOW_Z + 0.0012); var bs := Basis(Vector3.UP, sx * b)
	return Transform3D(bs, root - bs * root)

## the latch fin (about its pin): a steel plate, the string's notch in its front
static func latch(k: ArtKit) -> void:
	k.paint(C_STEEL, 0.75, 0.4, STEEL); k.push(Transform3D(Basis.IDENTITY, -LATCH_PIN))
	var zy: Array = []
	for q: Array in FIN: zy.push_back(Vector2(float(q[0]), float(q[1])))
	RaceArt.side(k, zy, 0.0024, 0.0004, 2, 0.0); k.pop()
## the trigger (about its pivot): the hooked steel blade, the block it turns in
static func trigger(k: ArtKit) -> void:
	k.paint(C_STEEL, 0.7, 0.42, STEEL); k.push(Transform3D(Basis.IDENTITY, -TRIGGER_AT))
	var path := PackedVector3Array([TRIGGER_AT + Vector3(0.0, 0.002, -0.0004)])
	for q: Array in TRIGGER_PX: path.push_back(p3(float(q[0]), float(q[1])))
	k.sweep(ArtKit.spline(Array(path), 3), ArtKit.rrect(0.0068, 0.0030, 0.0011, 2), Vector2.ONE, Vector3.RIGHT, true, true)
	k.pop()

## a tack in its own frame: its knob's back at 0, its needle's point toward -z (the red plastic turned round, the steel needle)
static func tack(k: ArtKit, n := 24) -> void:
	k.at(Vector3.ZERO, Vector3(-PI / 2.0, 0.0, 0.0))
	var p := PackedVector2Array()
	for q: Array in TACK_PROF: p.push_back(Vector2(float(q[0]), float(q[1])))
	k.paint(C_RED, 0.0, 0.22, RED); k.lathe(p, n, 0.0, TAU, true, false)
	var q2 := PackedVector2Array()
	for q: Array in NEEDLE_PROF: q2.push_back(Vector2(float(q[0]), float(q[1])))
	k.paint(C_NEEDLE, 1.0, 0.16, NEEDLE); k.lathe(q2, maxi(6, n / 3), 0.0, TAU, true, false)
	k.pop()
## ...one laid on the top in front of the string, ready
static func laid(k: ArtKit) -> void:
	k.at(Vector3(0.0, TACK_Y, TACK_BACK)); tack(k); k.pop()
## where a spare tack in the cork strip is (i: which, from the front): stuck in sideways, its needle into the cork
static func slot_xf(i: int) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, -PI / 2.0), Vector3(STRIP_X - 0.0496, STRIP_Y, float(STRIP_Z[clampi(i, 0, STRIP_N - 1)])))
## the cork strip (its steel clips round its ends) and n spare tacks in it (from the front)
static func strip(k: ArtKit) -> void:
	k.paint(C_CORK, 0.0, 0.9, CORK); k.rbox(Vector3(0.0120, 0.0240, 0.1700), Vector3(STRIP_X + 0.0060, STRIP_Y, STRIP_C), 0.0016, 2)
	k.paint(C_STEEL, 0.7, 0.4, STEEL)
	for z: float in [STRIP_C - 0.0815, STRIP_C + 0.0815]:
		k.rbox(Vector3(0.0128, 0.0010, 0.0050), Vector3(STRIP_X + 0.0060, STRIP_Y + 0.0124, z), 0.0003, 1)
		k.rbox(Vector3(0.0128, 0.0010, 0.0050), Vector3(STRIP_X + 0.0060, STRIP_Y - 0.0124, z), 0.0003, 1)
		k.rbox(Vector3(0.0010, 0.0258, 0.0050), Vector3(STRIP_X - 0.0004, STRIP_Y, z), 0.0003, 1)
static func strip_tacks(k: ArtKit, n: int) -> void:
	for i in n: k.push(slot_xf(i)); tack(k, 18); k.pop()

# ---------------- your hands ----------------
const G_O := Vector3(0.0, -0.004, 0.0)   # the grip's middle where your hand holds it, its lean back: your right hand is shaped in its own
const G_LEAN := 0.30                     # frame (the grip upright, its front toward -z), leant with it and a little deeper (G_Z) than
const G_Z := 1.12                        # the blaster's grip (NerfArt's hand)
static func _g(v: Vector3) -> Vector3:
	return G_O + Vector3(v.x, 0.0, 0.0) + Vector3(0.0, cos(G_LEAN), -sin(G_LEAN)) * v.y + Vector3(0.0, sin(G_LEAN), cos(G_LEAN)) * (v.z * G_Z)
## your right hand round the grip (gloved, the fingers bare from their middles): its palm round the grip's right side and its
## back, three fingers round its front and back along its left; its thumb along the stock's left, its forearm (the first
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
	CapArt._finger(k, [Vector3(-0.0205, 0.030, 0.012), Vector3(-0.0245, 0.040, -0.006), Vector3(-0.0250, 0.0465, -0.030), Vector3(-0.0240, 0.0495, -0.052)],
		[0.0125, 0.0115, 0.0108, 0.0098], 0.30, Vector3(0.050, 0.036, -0.030))
	CapArt._arm(k, [Vector3(0.010, -0.032, 0.044), Vector3(0.019, -0.060, 0.082), Vector3(0.026, -0.080, 0.113)], [Vector3(0.026, -0.079, 0.112), Vector3(0.032, -0.093, 0.135)],
		[Vector3(0.032, -0.095, 0.138), Vector3(0.044, -0.154, 0.240), Vector3(0.055, -0.212, 0.332)], Vector3(1.0, 0.2, 0.0).normalized())
## ...its first finger (from its knuckle: its node turns it as the trigger comes back), forward under the stock's right and
## round the trigger's face
static func right_index(k: ArtKit) -> void:
	var pts: Array = []
	for p: Vector3 in [Vector3(0.0262, 0.0130, -0.0300), Vector3(0.0240, 0.0110, -0.0490), Vector3(0.0150, 0.0085, -0.0700), Vector3(0.0030, 0.0075, -0.0845),
			Vector3(-0.0080, 0.0075, -0.0835), Vector3(-0.0145, 0.0085, -0.0770)]: pts.push_back(p - INDEX_AT)
	CapArt._finger(k, pts, [0.0098, 0.0095, 0.0091, 0.0088, 0.0085, 0.0080], 0.45, Vector3(0.0, 0.010, -0.072) - INDEX_AT)

# ---------------- the materials ----------------
## the toy's make: oak (oiled: its growth rings and their dark late bands, fine streaks and the open pores along the grain,
## pale ray flecks; the grain turning down into the grip; the groove down the top; its edges worn lighter), blackened steel
## (worn bright at its edges, fine scratches), the red plastic (glossy, a little light through it at its edges), the
## needle (polished), the twisted string, cork (its grains), the glove's leather, skin (a nail: extra), the dark of a slot;
## lit by the place's own light with a soft studio in its reflections. In your hands: it marks its pixels as the rest of the
## gun's (MoonShadow.HAND)
const SHADER := """
shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx, shadows_disabled;
%s
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform float env_k = 0.9;
varying vec3 opos; varying vec3 onrm; varying float slen;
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
	opos = VERTEX; onrm = NORMAL; slen = length(MODEL_MATRIX[2].xyz);
}
void fragment() {
	vec3 base = lin(COLOR.rgb); float metal = UV.x; float rough = UV.y; float extra = COLOR.a;
	int pat = int(UV2.x + 0.5);
	float near_k = 1.0 - smoothstep(1.6, 3.2, length(VERTEX));   // the fine detail only close up
	vec4 nz = tri(opos * 16.0, onrm); vec4 fz = tri(opos * vec3(70.0, 70.0, 22.0), onrm);
	float edge = clamp(length(fwidth(NORMAL)) * 2.6 - 0.22, 0.0, 1.0) * near_k;
	vec3 glow = vec3(0.0);
	if (pat == 1) {   // oak: the grain along the stock, turning down into the grip
		float gk = (1.0 - smoothstep(0.0, 0.030, opos.y)) * smoothstep(-0.075, -0.035, opos.z);
		vec3 gd = normalize(mix(vec3(0.0, 0.0, 1.0), vec3(0.0, -0.96, 0.28), gk));
		vec3 ac = normalize(cross(vec3(1.0, 0.0, 0.0), gd));
		float u = dot(opos, gd); float v = dot(opos, ac);
		float w1 = texture(noise_tex, vec2(u * 2.2 + 0.13, v * 3.0 + opos.x * 2.0)).b;
		float vv = v + (w1 - 0.5) * 0.012 + opos.x * 0.22;   // (the rings met at a slant on the sides and the top)
		float rings = fract(vv * 95.0);
		float late = smoothstep(0.55, 0.85, rings) * (1.0 - smoothstep(0.88, 1.0, rings));
		float streak = texture(noise_tex, vec2(u * 7.0, vv * 140.0)).r;
		float pores = texture(noise_tex, vec2(u * 26.0, vv * 520.0)).g;
		float fleck = texture(noise_tex, vec2(u * 30.0 + 0.3, opos.x * 60.0 + vv * 30.0)).a;
		base *= 1.0 - late * 0.26 - smoothstep(0.55, 0.9, streak) * 0.16;
		base *= 1.0 - (1.0 - smoothstep(0.08, 0.22, pores)) * 0.28 * near_k;
		base = mix(base, base * 1.22, smoothstep(0.78, 0.95, fleck) * 0.45 * near_k);
		base *= 0.93 + 0.12 * nz.b;
		rough = clamp(rough + (streak - 0.5) * 0.1 + late * 0.08, 0.22, 0.85);
		float gr = (1.0 - smoothstep(0.0011, 0.0017, abs(opos.x))) * step(0.9, onrm.y) * step(opos.z, -0.098) * step(-0.338, opos.z);   // the groove down the top
		base = mix(base, base * 0.32, gr); rough = mix(rough, 0.85, gr);
		base = mix(base, base * 1.2, edge * 0.45);   // (its edges worn lighter in the hand)
	} else if (pat == 2) {   // blackened steel: worn bright at its edges, fine scratches
		float sc = tri(opos * vec3(900.0, 900.0, 120.0), onrm).r;
		base *= 0.86 + 0.22 * nz.b + 0.1 * fz.g;
		base = mix(base, vec3(0.40, 0.40, 0.41), edge * 0.55);
		rough = clamp(rough + (sc - 0.5) * 0.25 + (nz.r - 0.5) * 0.2, 0.18, 0.85);
		metal = mix(metal, 0.95, edge * 0.5);
	} else if (pat == 3) {   // the red plastic: glossy, light through it at its edges
		base *= 0.95 + 0.08 * nz.b;
		glow += base * (0.05 + 0.18 * edge);
		rough = clamp(rough + (fz.b - 0.5) * 0.06, 0.08, 0.6);
	} else if (pat == 4) {   // the needle: polished
		base *= 0.96 + 0.06 * fz.b;
	} else if (pat == 5) {   // the string: twisted strands
		float a = atan(opos.y, opos.x); float tw = sin(-opos.z * slen * 2600.0 + a * 3.0);
		base *= 0.75 + 0.35 * smoothstep(-0.2, 0.8, tw); rough = 0.75;
	} else if (pat == 6) {   // cork: its grains, darker specks
		float cg = tri(opos * 620.0, onrm).g; float sp = tri(opos * 1300.0 + 0.4, onrm).r;
		base *= (0.78 + 0.36 * cg) * (1.0 - smoothstep(0.72, 0.9, sp) * 0.45);
		rough = 0.92;
	} else if (pat == 7) {   // the glove's leather
		base *= 0.85 + 0.3 * fz.b * near_k; rough = clamp(rough + (fz.b - 0.5) * 0.3, 0.05, 1.0);
		base = mix(base, base * 2.2, edge * 0.6);
	} else if (pat == 8) {   // skin (a nail: extra)
		base *= 0.92 + 0.14 * nz.b + 0.06 * fz.g * near_k;
		base = mix(base, base * vec3(1.08, 0.9, 0.88), smoothstep(0.55, 0.8, nz.r) * 0.45);
		if (extra > 0.5) { rough = 0.26; base *= 1.04; }
	} else if (pat == 9) {   // the dark of a slot
		rough = 0.9;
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

# ---------------- the crossbow in your hands ----------------
## a cork strip and the tacks in it (as many as `n`: made once for each count)
static func _strip(g: Node3D, name: String, art: Material, n: int) -> Node3D:
	var M := Node3D.new(); M.name = name; g.add_child(M)
	BottleArt._mi(M, "xb_strip", strip, art, "cork"); var ld := BottleArt._mi(M, "xb_tacks%d" % n, func(k: ArtKit) -> void: strip_tacks(k, n), art, "load"); ld.set_meta("n", n)
	return M
static func _load(M: Node3D, n: int) -> void:
	var ld: MeshInstance3D = M.get_node("load")
	if int(ld.get_meta("n", -1)) != n: ld.mesh = M4Art.built("xb_tacks%d" % n, func(k: ArtKit) -> void: strip_tacks(k, n)); ld.set_meta("n", n)
static func build() -> Node3D:
	var g := Node3D.new(); var art := mat(); g.set_meta("mat", art)
	BottleArt._mi(g, "xb_stock", stock, art, "stock"); BottleArt._mi(g, "xb_metal", metal, art, "metal")
	BottleArt._mi(g, "xb_arm_l", func(k: ArtKit) -> void: arm(k, -1.0), art, "arm_l"); BottleArt._mi(g, "xb_arm_r", func(k: ArtKit) -> void: arm(k, 1.0), art, "arm_r")
	for nm: String in ["str_l", "str_r"]:
		var st := MeshInstance3D.new(); st.name = nm; st.mesh = M4Art.built("xb_cord", func(k: ArtKit) -> void:
			k.paint(C_CORD, 0.0, 0.75, CORD); k.tube(PackedVector3Array([Vector3.ZERO, Vector3(0.0, 0.0, -1.0)]), 0.0009, 8, false))
		st.material_override = art; st.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; g.add_child(st)
	BottleArt._mi(g, "xb_knot", func(k: ArtKit) -> void: k.paint(C_CORD, 0.0, 0.75, CORD); k.ball(Vector3.ZERO, Vector3(0.0013, 0.0011, 0.0013), 10, 6), art, "knot")
	BottleArt._mi(g, "xb_latch", latch, art, "latch").position = LATCH_PIN
	BottleArt._mi(g, "xb_trigger", trigger, art, "trigger").position = TRIGGER_AT
	for nm: String in ["tack", "held", "fly"]: BottleArt._mi(g, "xb_tack", func(k: ArtKit) -> void: tack(k), art, nm)
	_strip(g, "strip", art, STRIP_N - 1)
	var sp := _strip(g, "spent", art, 0); sp.visible = false
	BottleArt._mi(g, "xb_rhand", right_hand, art, "rhand"); BottleArt._mi(g, "xb_rindex", right_index, art, "rindex").position = INDEX_AT
	var H := Node3D.new(); H.name = "lhand"; g.add_child(H)
	BottleArt._mi(H, "cg_lpinch", CapArt.left_pinch, art, "pinch").set_meta("no_clear", true)
	H.visible = false; H.set_meta("no_clear", true)
	pose(g, -1.0, 5.0, 5.0, 9.0)
	return g

## 0 before a, 1 after b, eased between
static func _k(f: float, a: float, b: float) -> float: return BottleArt._ease((f - a) / (b - a))
# a shot's cycle (seconds after it): your left hand up to the string, the string drawn back (its sound) till the latch
# catches it (its click), the hand to the strip and the last tack plucked out of the cork (its squeak), carried over and laid
# in front of the string (its tap), the hand down again
const C_UP := Vector2(0.06, 0.18)
const C_DRAW := Vector2(0.18, 0.44)
const C_LATCH := 0.44
const C_GO := Vector2(0.46, 0.60)
const C_PLUCK := 0.60
const C_CARRY := Vector2(0.60, 0.86)
const C_PLACED := 0.86
const C_AWAY := Vector2(0.88, 1.08)
const C_END := 1.08
const FLY_T := 0.035                    # the tack seen going through the ring (a frame or two) as it flies
# a reload (of RELOAD): your hand to the strip's back clip, the strip pulled off (its sound) and let go, the hand down;
# the next strip brought up, pressed on (its click); then, if they need it, the string drawn and latched, a tack plucked
# and laid; the hand down
const R_UP := Vector2(0.0, 0.07)
const R_OFF := Vector2(0.07, 0.15)
const R_DROP := 0.15
const R_DOWN := Vector2(0.15, 0.24)
const R_BRING := Vector2(0.28, 0.44)
const R_ON := Vector2(0.44, 0.52)
const R_HOME := 0.52
const R_STR := Vector2(0.53, 0.60)
const R_DRAW := Vector2(0.60, 0.74)
const R_GO := Vector2(0.75, 0.80)
const R_PLUCK := 0.80
const R_CARRY := Vector2(0.80, 0.92)
const R_PLACED := 0.92
const R_AWAY := Vector2(0.93, 1.0)
const R_AWAY2 := Vector2(0.53, 0.62)    # (nothing to draw or lay: straight down after the strip is on)
const FALL_G := 5.0                     # the empty strip's fall (metres a second each second)
const OFF := Vector3(-0.15, -0.21, 0.10)   # where your left hand is out of sight (and comes up from)

## the string drawn and latched, a tack laid in front of it, s seconds after the last shot with mag tacks left
static func drawn_at(s: float, mag: float) -> bool: return mag > 0.0 and s >= C_LATCH
static func placed_at(s: float, mag: float) -> bool: return mag > 0.0 and s >= C_PLACED
## whether a reload's step (Toys.RELOAD_SND's third field) is done: "draw" if the string was not drawn as it began, "tack"
## if no tack was laid (s0: the seconds since the last shot as it began)
static func reload_step(tag: String, mag: float, s0: float) -> bool:
	if tag == "draw": return not drawn_at(s0, mag)
	if tag == "tack": return not placed_at(s0, mag)
	return mag <= 0.0

## your left hand pinching (CapArt.left_pinch: the pinch at its fingertips, its forearm along arm, its thumb toward th)
static func _pinch(at: Vector3, arm: Vector3, th: Vector3) -> Transform3D:
	var a := arm.normalized(); var t := (th - a * th.dot(a)).normalized()
	return Transform3D(Basis(t.cross(a), t, a), at)
## ...out of sight below to the left (u 0), or at `at` (u 1)
static func _from_off(at: Transform3D, u: float) -> Transform3D:
	var off := Transform3D(Basis.from_euler(Vector3(0.5, 0.0, -0.8)) * at.basis, at.origin + OFF)
	return off.interpolate_with(at, u)
## ...on the string's middle m (to draw it back)
static func _on_string(m: Vector3) -> Transform3D: return _pinch(m + Vector3(-0.0015, 0.0035, 0.0030), Vector3(-0.42, -0.62, 0.66), Vector3(0.0, 0.55, 0.84))
## ...on a tack (in its own frame): as it is in the cork strip (u 0: from below and to the left, the thumb over its body), as
## it is laid (u 1: from the left, the thumb on its top)
static func _on_tack(u: float) -> Transform3D:
	var a := _pinch(Vector3(0.0, 0.0020, -0.024), Vector3(0.52, -0.66, 0.56), Vector3(0.0, 1.0, 0.0))   # (in the tack's frame: its axis along z)
	var b := _pinch(Vector3(-0.0030, 0.0035, -0.024), Vector3(-0.50, -0.62, 0.60), Vector3(-0.75, 0.65, 0.0))
	return a.interpolate_with(b, u)
## ...on the strip's back clip (in the strip's frame)
const CLIP := Vector3(STRIP_X - 0.0010, STRIP_Y, STRIP_C + 0.0830)
static func _on_clip() -> Transform3D: return _pinch(CLIP, Vector3(-0.55, -0.60, 0.58), Vector3(0.0, 1.0, 0.0))
## the tack being carried (u 0: in its slot i of the strip; 1: laid in front of the string): pulled out to the left, lifted
## over and turned to lie along the stock, set down
static func carry_xf(i: int, u: float) -> Transform3D:
	var a := slot_xf(i); var b := a.translated(Vector3(-0.034, 0.004, 0.0))
	var c := Transform3D(Basis(Vector3.UP, -0.35), Vector3(-0.014, TACK_Y + 0.028, TACK_BACK - 0.010)); var d := Transform3D(Basis.IDENTITY, Vector3(0.0, TACK_Y, TACK_BACK))
	if u < 0.22: return a.interpolate_with(b, _k(u, 0.0, 0.22))
	if u < 0.75: return b.interpolate_with(c, _k(u, 0.22, 0.75))
	return c.interpolate_with(d, _k(u, 0.75, 1.0))
## the strip as a reload goes (about its middle, from its place on the rail): pulled off to the left and down (u 0..1 over
## R_OFF); the next one brought up from below (u 0..1 over R_BRING) to just off the rail, then pressed on
const SM := Vector3(STRIP_X + 0.0060, STRIP_Y, STRIP_C)
static func _about(b: Basis, move: Vector3) -> Transform3D: return Transform3D(b, SM + move - b * SM)
static func _strip_off(u: float) -> Transform3D:
	return _about(Basis.from_euler(Vector3(0.0, 0.10 * u, 0.22 * u)), Vector3(-0.036 * u, -0.012 * u, 0.006 * u))
const NEAR := Vector3(-0.030, -0.004, 0.0)
static func _strip_in(u: float) -> Transform3D:
	var b := Basis.from_euler(Vector3(0.6, 0.3, 0.7)).slerp(Basis.IDENTITY, u)
	return _about(b, Vector3(-0.12, -0.20, 0.06).lerp(NEAR, u))
## the empty strip let go (from where it was pulled to): it falls, tumbling, whatever the crossbow does meanwhile (tip, which
## main adds to its place, is taken back off the fall)
static func spent_xf(f: float) -> Transform3D:
	var t := maxf(0.0, (f - R_DROP) * RELOAD); var t0 := tip(R_DROP); var tn := tip(f)
	var r0 := Basis.from_euler(Vector3(t0.x, 0.0, t0.y)); var r := Basis.from_euler(Vector3(tn.x, 0.0, tn.y)); var ri := r.inverse()
	var at := _strip_off(1.0); var seen := r0 * (at * SM) + Vector3(t0.w, t0.z, 0.0)
	var b := ri * Basis(Vector3(0.3, 0.0, 1.0).normalized(), 2.0 * t * t) * r0 * at.basis
	var p := ri * (seen + Vector3(-0.25 * t, -0.5 * FALL_G * t * t, 0.04 * t) - Vector3(tn.w, tn.z, 0.0))
	return Transform3D(b, p - b * SM)

## how it looks now: f how far a reload has got (-1: not reloading), mag the tacks left of max_mag, s the seconds since the
## last shot (it goes on counting through a reload). Returns what it shows, for the checks: {trigger (its turn), latch (the
## fin's), string (0 let go, 1 drawn onto the latch), bend (the arms'), loaded (a tack laid ready), held (one in your left
## hand), fly (the one shot, going through the ring), strip (the spare tacks in it), spent (the empty strip falling), hand
## (your left: "none" or "pinch")}
static func pose(g: Node3D, f: float, mag: float, _max_mag: float, s: float) -> Dictionary:
	var rl := f >= 0.0; var s0 := s - maxf(f, 0.0) * RELOAD
	var drawn0 := drawn_at(s0, mag); var placed0 := placed_at(s0, mag)
	# the trigger, pulled as it fires and let go; your first finger with it
	var trig := TRIGGER_PULL * (1.0 - BottleArt._ease((s - 0.10) / 0.08)) if s < 0.3 else 0.0
	(g.get_node("trigger") as Node3D).rotation.x = trig
	var I: Node3D = g.get_node("rindex"); I.basis = Basis.from_euler(Vector3(0.0, 0.45 * trig / TRIGGER_PULL * 0.28, 0.0))
	# the string (drawn back by your hand, let go as it fires: it and the bow shiver), the bow's arms with it, the latch fin
	var kk := 0.0
	if not rl: kk = _k(s, C_DRAW.x, C_DRAW.y) if mag > 0.0 else 0.0
	else: kk = 1.0 if drawn0 else _k(f, R_DRAW.x, R_DRAW.y)
	var wob := exp(-s * 14.0) * sin(s * 92.0) if s < 0.3 and kk < 0.5 else 0.0
	var m := REST_M.lerp(SC, kk) + Vector3(0.0, 0.0012 * wob, -0.009 * wob); var b := BEND * (1.0 - kk) + 0.03 * wob
	for sx: float in [-1.0, 1.0]:
		(g.get_node("arm_l" if sx < 0.0 else "arm_r") as Node3D).transform = arm_xf(sx, b)
		RaceArt.stretch(g.get_node("str_l" if sx < 0.0 else "str_r"), eye_at(sx, b), m)
	(g.get_node("knot") as Node3D).position = m
	var fin := LATCH_DROP * (1.0 - smoothstep(0.9, 1.0, kk)); (g.get_node("latch") as Node3D).rotation.x = fin
	# the tacks: the one laid ready, the one in your hand, the one just shot (seen in the ring), those in the strip
	var loaded := false; var held := false; var slot := clampi(int(mag) - 1, 0, STRIP_N - 1); var cu := -1.0
	if not rl:
		loaded = placed_at(s, mag); held = mag > 0.0 and s >= C_PLUCK and s < C_PLACED
		if held: cu = clampf((s - C_CARRY.x) / (C_CARRY.y - C_CARRY.x), 0.0, 1.0)
	else:
		slot = STRIP_N - 1; loaded = placed0 or f >= R_PLACED; held = not placed0 and f >= R_PLUCK and f < R_PLACED
		if held: cu = clampf((f - R_CARRY.x) / (R_CARRY.y - R_CARRY.x), 0.0, 1.0)
	var T: Node3D = g.get_node("tack"); T.visible = loaded; T.transform = Transform3D(Basis.IDENTITY, Vector3(0.0, TACK_Y, TACK_BACK))
	var HT: Node3D = g.get_node("held"); HT.visible = held
	if held: HT.transform = carry_xf(slot, cu)
	var fly := s < FLY_T; var FT: Node3D = g.get_node("fly"); FT.visible = fly
	if fly: FT.transform = Transform3D(Basis.IDENTITY, Vector3(0.0, TACK_Y, RING_Z + TACK_L * 0.5))
	var SP: Node3D = g.get_node("strip"); var n := 0; var old_n := clampi(int(mag) - (1 if placed0 else 0), 0, STRIP_N)
	SP.visible = true; SP.transform = Transform3D.IDENTITY
	if not rl: n = clampi(int(mag) - (1 if (loaded or held) else 0), 0, STRIP_N)
	elif f < R_OFF.y: n = old_n; SP.transform = _strip_off(_k(f, R_OFF.x, R_OFF.y))
	elif f < R_BRING.x: SP.visible = false
	else:
		n = (STRIP_N if not placed0 else STRIP_N - 1) - (1 if (not placed0 and f >= R_PLUCK) else 0)
		SP.transform = _strip_in(_k(f, R_BRING.x, R_BRING.y)) if f < R_ON.x else _about(Basis.IDENTITY, NEAR * (1.0 - _k(f, R_ON.x, R_ON.y)))
	_load(SP, n)
	var SPN: Node3D = g.get_node("spent"); SPN.visible = rl and f >= R_DROP and f < R_DROP + 0.18
	if SPN.visible: SPN.transform = spent_xf(f); _load(SPN, old_n)
	# your left hand
	var hand := "none"; var HX := Transform3D.IDENTITY
	var placed_xf := Transform3D(Basis.IDENTITY, Vector3(0.0, TACK_Y, TACK_BACK)) * _on_tack(1.0); var clip_xf := _on_clip()
	if not rl:
		if mag > 0.0 and s >= C_UP.x and s < C_END:
			hand = "pinch"
			if s < C_UP.y: HX = _from_off(_on_string(REST_M), _k(s, C_UP.x, C_UP.y))
			elif s < C_DRAW.y: HX = _on_string(m)
			elif s < C_GO.x: HX = _on_string(SC)
			elif s < C_PLUCK: HX = _on_string(SC).interpolate_with(slot_xf(slot) * _on_tack(0.0), _k(s, C_GO.x, C_GO.y))
			elif s < C_PLACED: HX = carry_xf(slot, cu) * _on_tack(_k(cu, 0.2, 0.8))
			elif s < C_AWAY.x: HX = placed_xf
			else: HX = _from_off(placed_xf, 1.0 - _k(s, C_AWAY.x, C_AWAY.y))
	else:
		hand = "pinch"
		if f < R_UP.y: HX = _from_off(clip_xf, _k(f, R_UP.x, R_UP.y))
		elif f < R_DROP: HX = SP.transform * clip_xf
		elif f < R_DOWN.y: HX = _from_off(_strip_off(1.0) * clip_xf, 1.0 - _k(f, R_DOWN.x, R_DOWN.y))
		elif f < R_BRING.x: hand = "none"
		elif f < R_HOME: HX = SP.transform * clip_xf
		elif drawn0 and placed0:
			if f < R_AWAY2.y: HX = _from_off(clip_xf, 1.0 - _k(f, R_AWAY2.x, R_AWAY2.y))
			else: hand = "none"
		else:
			var from := clip_xf if drawn0 else _on_string(SC)
			if not drawn0 and f < R_STR.y: HX = clip_xf.interpolate_with(_on_string(REST_M), _k(f, R_STR.x, R_STR.y))
			elif not drawn0 and f < R_DRAW.y: HX = _on_string(m)
			elif f < R_GO.x: HX = from
			elif f < R_PLUCK: HX = from.interpolate_with(slot_xf(slot) * _on_tack(0.0), _k(f, R_GO.x, R_GO.y))
			elif f < R_PLACED: HX = carry_xf(slot, cu) * _on_tack(_k(cu, 0.2, 0.8))
			elif f < R_AWAY.y: HX = _from_off(placed_xf, 1.0 - _k(f, R_AWAY.x, R_AWAY.y))
			else: hand = "none"
	var H: Node3D = g.get_node("lhand"); H.visible = hand != "none"; H.transform = HX
	return {"trigger": trig, "latch": fin, "string": kk, "bend": b, "loaded": loaded, "held": held, "fly": fly, "strip": n, "spent": SPN.visible, "hand": hand}

## how the crossbow turns in your right hand as it reloads (main adds it to the gun's place): [its turn up, its roll, up,
## across]: rolled over to its right (its left side and the strip toward you) while the strip is changed, a little while
## the string is drawn and the tack laid; a jolt as the strip goes on and as the latch catches
static func tip(f: float) -> Vector4:
	if f < 0.0: return Vector4.ZERO
	var m := _k(f, 0.0, 0.10) * (1.0 - _k(f, 0.50, 0.62)); var d := _k(f, 0.55, 0.62) * (1.0 - _k(f, 0.90, 0.99))
	var home := sin(clampf((f - R_HOME + 0.01) / 0.05, 0.0, 1.0) * PI); var lt := sin(clampf((f - R_DRAW.y) / 0.05, 0.0, 1.0) * PI)
	return Vector4(0.10 * m + 0.05 * d + 0.02 * lt, -0.36 * m - 0.10 * d, 0.03 * m + 0.02 * d + 0.006 * home, -0.02 * m)
## ...and as your left hand works it after a shot (s seconds since): turned a little toward the hand as the string is
## drawn and the tack plucked and laid; a jolt as the latch catches
static func cock_tip(s: float) -> Vector4:
	if s >= C_END: return Vector4.ZERO
	var d := _k(s, C_UP.x, C_DRAW.x) * (1.0 - _k(s, C_AWAY.x, C_END)); var lt := sin(clampf((s - C_LATCH) / 0.05, 0.0, 1.0) * PI)
	var p := _k(s, C_GO.x, C_PLUCK) * (1.0 - _k(s, C_PLACED, C_AWAY.y))
	return Vector4(0.05 * d + 0.015 * lt, -0.10 * d - 0.10 * p, 0.012 * d, 0.0)
