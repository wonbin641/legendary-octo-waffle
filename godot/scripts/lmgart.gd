class_name LmgArt
extends RefCounted
## The machine gun (M-200) as the reference pictures show it: a light machine gun of the AK's make (the RPK-16's kind): the
## long barrel with its slotted flash hider and ribbed collar; the gas block with the front sight's ears and post, its sling
## loop and catch; the gas tube into the handguard: its narrow front with ovals through its sides, its upper part with the
## rail along its top and three rows of windows down each side, its lower part round under with three grooves and a sling
## ring, the rail under it and the bipod folded forward on it (its two legs, their springs and rubber feet); the receiver's
## side plates with their rivets, the front trunnion, the dust cover with its rail and the flip-up rear sight on it, the
## charging handle and the safety lever on its right, the magazine catch's paddle, the trigger guard and the trigger, the
## pistol grip with its finger rests, the folding stock's hinge, the buffer tube and the skeleton stock with its lever and
## ribbed butt pad; and the drum magazine under it, its band ribbed across, its back face toward you.
## After each shot the bolt carrier (and the charging handle with it) comes back and home, the empty case flies out to the
## right, the folded bipod's legs shake on their pivot; as you reload the drum is rocked out and dropped, the next one hooked
## in and rocked home, and the charging handle pulled (GunModels.lmg).
## Measured from the side view (2000 x 1116: the flash hider's face at x 46, the butt pad's back at x 1954, the bore at y 434),
## the muzzle where the game's has always been (-0.62 m) and the butt where the old one's was (+0.46 m); widths from the top
## view. Drawn in M4Art's make: its shader and materials (the customisation's paint on the receiver, the dust cover and the
## handguard and, darker, on the grip, the stock and the drum; the metal goes red as it heats).

const S := 1.08 / 1908.0
const BORE := 0.01
const BY := 434.0                              # the bore's row in the side view
## the side view's pixels as the gun's own metres: x along it (z, + back toward you), y up
static func zp(px: float) -> float: return (px - 46.0) * S - 0.62
static func yp(py: float) -> float: return (BY - py) * S + BORE

const BARREL_R := 17.0 * S                     # the barrel (y 417..451 in the picture)
const HIDER_R := 0.0130                        # the flash hider (y 411..457)
## half widths (the top view's): the receiver's side plates, the dust cover, the handguard and its narrow front, the stock
## and its butt pad, the grip
const RCV_X := 0.0162; const COVER_X := 0.0168; const HG_X := 0.0255; const HGF_X := 0.0205; const STOCK_X := 0.021; const BUTT_X := 0.0235; const GRIP_X := 0.0145
const RAIL_FACE := (BY - 348.5) * S + BORE     # the top rail's face (along the handguard and the dust cover)...
const RAIL_TOP := RAIL_FACE + 0.0058           # ...and its teeth's top (y 338)
const RAIL_PITCH := 20.0 * S                   # (its teeth 20 px apart, as the picture's)
const SIGHT_Z := (1160.0 - 46.0) * S - 0.62    # an optic's middle on the dust cover's rail
const UNDER_FACE := (BY - 480.0) * S + BORE    # the handguard's bottom, its rail's face...
const UNDER_TEETH := UNDER_FACE - 0.0058       # ...and that rail's teeth (y 490)
const UNDER_Z := (870.0 - 46.0) * S - 0.62     # where the grips and the laser clamp on it, behind the bipod (your left hand's place)
const GRIP := Vector3(0, (BY - 598.0) * S + BORE, (1416.0 - 46.0) * S - 0.62)   # your right hand's place, on the grip...
const SUPPORT := Vector3(0, UNDER_TEETH - 0.021, UNDER_Z)                        # ...and your left hand's, under the handguard
## the drum: its middle, radius and thickness (along its own axis, front to back), and how it is turned: its foot forward
## (as the side view: 15 degrees) and its back face a little toward your side (as the first picture, where you see it)
const DRUM_C := Vector3(0, (BY - 664.0) * S + BORE, (1080.0 - 46.0) * S - 0.62)
const DRUM_R := 0.098; const DRUM_T := 0.098
const DRUM_TURN := Vector3(0.20, -0.10, 0.0)
const DRUM_SIDES := 16                         # (its band in flat panels, a rib along each edge between them)
const LUG := Vector3(0, (BY - 492.0) * S + BORE, (1064.0 - 46.0) * S - 0.62)    # where its front lug hooks into the well (it is rocked in and out about this)
const CATCH := Vector3(-0.007, (BY - 548.0) * S + BORE, (1222.0 - 46.0) * S - 0.62)   # the magazine catch's paddle, your thumb's place to press it
const HANDLE := Vector3(RCV_X + 0.030, (BY - 390.0) * S + BORE, (1016.0 - 46.0) * S - 0.62)   # the charging handle's knob (on the right)
const CARRIER_BACK := 0.075                    # how far the bolt carrier (and the handle) comes back
const PORT := Vector3(RCV_X + 0.002, (BY - 420.0) * S + BORE, (1170.0 - 46.0) * S - 0.62)   # the empty case's place in the port (right)
const PIVOT := Vector3(0, (BY - 515.0) * S + BORE, (778.0 - 46.0) * S - 0.62)    # the bipod's legs turn about this
const LEG_X := 0.042                           # ...each this far out to the side
const C_RCV := Color("3b3c3f"); const C_COVER := Color("48494d"); const C_HG := Color("2e2f32"); const C_HG2 := Color("26272a"); const C_STEEL := Color("2d2e31")
const C_HIDER := Color("2a2b2e"); const C_BIPOD := Color("27282b"); const C_POLY := Color("242528"); const C_POLY2 := Color("1d1e20"); const C_DRUM := Color("1f2023")
const C_DRUM2 := Color("292a2d"); const C_RUBBER := Color("1a1b1d"); const C_PIN := Color("46474b"); const C_BRASS := Color("b89346")

## an outline side-on, as the side view's pixels [x, y], made a slab t thick across the gun at x
static func side_px(k: ArtKit, pts: Array, t: float, bevel := 0.0012, steps := 2, x := 0.0) -> void:
	var zy: Array = []
	for q: Array in pts: zy.push_back(Vector2(zp(float(q[0])), yp(float(q[1]))))
	RaceArt.side(k, zy, t, bevel, steps, x)
## a round thing along the gun, its outline [radius in metres, distance forward] from z_back, round the bore unless said
static func bore(k: ArtKit, z_back: float, prof: Array, n := 24, y := BORE, x := 0.0, a0 := 0.0, a1 := TAU, caps := true) -> void:
	M4Art.bore(k, z_back, prof, n, y, x, a0, a1, caps)
## a pin's or a screw's head on a side face (sx: -1 the left, yours; 1 the right), r round
static func head(k: ArtKit, sx: float, x: float, py: float, px: float, r: float, h := 0.0008) -> void:
	k.at(Vector3(sx * x, yp(py), zp(px)), Vector3(0, 0, -PI / 2.0 * sx)); k.cyl(r, r * 0.86, h, 14); k.pop()
## a rivet's domed head on a side face
static func rivet(k: ArtKit, sx: float, x: float, py: float, px: float, r: float) -> void:
	k.ball(Vector3(sx * x, yp(py), zp(px)), Vector3(r * 0.55, r, r), 12, 6)
## a groove cut in a side face (sx), from a to b in the picture's pixels, w wide
static func groove(k: ArtKit, sx: float, x: float, a: Vector2, b: Vector2, w: float) -> void:
	var pa := Vector3(sx * x, yp(a.y), zp(a.x)); var pb := Vector3(sx * x, yp(b.y), zp(b.x))
	k.at((pa + pb) * 0.5, Vector3(atan2(-(pb.y - pa.y), pb.z - pa.z), 0, 0)); k.rbox(Vector3(0.0006, w, pa.distance_to(pb)), Vector3.ZERO, 0.0002, 1); k.pop()
## a box from the picture's pixels: x0..x1 along, y0..y1 up, w across, its middle at x
static func box_px(k: ArtKit, x0: float, y0: float, x1: float, y1: float, w: float, bevel := 0.0006, x := 0.0) -> void:
	k.rbox(Vector3(w, absf(yp(y0) - yp(y1)), absf(zp(x1) - zp(x0))), Vector3(x, (yp(y0) + yp(y1)) * 0.5, (zp(x0) + zp(x1)) * 0.5), bevel, 1)

## each piece of the body: [name, role, maker]. "muzzle": its own hider (hidden under a muzzle part); "iron" and "optic":
## the sights up, or folded when an optic is on; "legs": the bipod's legs (they shake as it fires); "slide": what comes back
## with the bolt carrier after a shot (and as you pull the handle); "mag": the drum (out and in as you reload)
static func pieces() -> Array:
	return [["hider", "muzzle", _hider], ["barrel", "", _barrel], ["gas", "", _gas], ["fsight", "iron", _fsight], ["fsight_fold", "optic", _fsight_fold],
		["handguard", "", _handguard], ["bipod", "", _bipod], ["legs", "legs", _legs], ["receiver", "", _receiver], ["cover", "", _cover], ["carrier", "slide", _carrier],
		["rsight", "iron", _rsight_up], ["rsight_fold", "optic", _rsight_down], ["guard", "", _guard], ["trigger", "", _trigger], ["grip", "", _grip],
		["hinge", "", _hinge], ["tube", "", _tube], ["stock", "", _stock], ["drum", "mag", drum]]

## the flash hider (as the picture's): its solid root, five slots round it open at its front (the prongs between them, each
## rounded at its tip), its inside dark through them
static func _hider(k: ArtKit) -> void:
	k.paint(C_HIDER, 0.45, 0.42, M4Art.STEEL)
	var zb := zp(150.0); var L := zb - zp(46.0)
	bore(k, zb, [[0.0124, 0.0], [HIDER_R, 0.0012], [HIDER_R, 0.0064]], 32, BORE, 0.0, 0.0, TAU, false)
	var s0 := 0.0062; var mid := zb - (s0 + L) * 0.5
	for i in 5:   # (the slots at 18, 90, 162, 234 and 306 degrees: from your side one a little over the middle, one along the top)
		var a0 := deg_to_rad(18.0 + 72.0 * i + 11.0); var a1 := deg_to_rad(18.0 + 72.0 * (i + 1) - 11.0)
		var poly := PackedVector2Array()
		for j in 9: var a := lerpf(a0, a1, j / 8.0); poly.push_back(Vector2(cos(a), sin(a)) * HIDER_R)
		for j in 9: var a := lerpf(a1, a0, j / 8.0); poly.push_back(Vector2(cos(a), sin(a)) * 0.0080)
		k.at(Vector3(0, BORE, mid)); k.extrude(poly, L - s0, 0.0007, 1); k.pop()
	k.paint(M4Art.C_DARK, 0.2, 0.9, M4Art.PLAIN)
	bore(k, zb - s0 + 0.0005, [[0.0076, 0.0], [0.0076, L - s0 - 0.0008]], 20, BORE, 0.0, 0.0, TAU, false)
	bore(k, zb - L + 0.0012, [[0.0076, 0.0], [0.0, 0.0]], 16, BORE, 0.0, 0.0, TAU, false)

## the barrel (as the picture's): the ribbed collar the hider screws on to, its lock ring and detent; the long barrel back
## through the gas block and the handguard into the receiver
static func _barrel(k: ArtKit) -> void:
	k.paint(C_STEEL, 0.45, 0.4, M4Art.STEEL)
	var d := func(px: float) -> float: return (212.0 - px) * S
	bore(k, zp(212.0), [[BARREL_R, 0.0], [0.0108, 0.0], [0.0142, d.call(210.0)], [0.0142, d.call(198.0)], [0.0130, d.call(196.5)], [0.0130, d.call(184.0)], [0.0137, d.call(182.5)],
		[0.0137, d.call(172.0)], [0.0129, d.call(170.5)], [0.0129, d.call(166.0)], [0.0137, d.call(164.5)], [0.0137, d.call(156.0)], [0.0126, d.call(154.5)], [0.0126, d.call(150.0)]], 32, BORE, 0.0, 0.0, TAU, false)
	bore(k, zp(1000.0), [[BARREL_R, 0.0], [BARREL_R, zp(1000.0) - zp(211.0)]], 28, BORE, 0.0, 0.0, TAU, false)
	k.paint(C_PIN, 0.55, 0.4, M4Art.STEEL); k.rbox(Vector3(0.0024, 0.0016, 0.0026), Vector3(-0.0131, BORE - 0.0012, zp(190.0)), 0.0004, 1)   # (the collar's detent)

## the gas block (as the picture's): its body round the barrel, the front sight's base over it round the gas tube's plug, the
## gas tube back into the handguard (its ring and the marks on its side), the catch's bent rod on its left with its round end,
## the sling loop on its left
static func _gas(k: ArtKit) -> void:
	k.paint(C_STEEL, 0.45, 0.42, M4Art.STEEL)
	box_px(k, 465.0, 396.0, 530.0, 462.0, 0.025, 0.0045)
	bore(k, zp(522.0), [[0.0068, 0.0], [0.0068, zp(522.0) - zp(463.0)], [0.006, zp(522.0) - zp(461.0)]], 22, yp(387.0))
	box_px(k, 470.0, 391.0, 525.0, 400.0, 0.012, 0.0012)
	bore(k, zp(975.0), [[0.0084, 0.0], [0.0084, zp(975.0) - zp(528.0)], [0.0091, zp(975.0) - zp(527.0)], [0.0091, zp(975.0) - zp(519.0)], [0.0084, zp(975.0) - zp(518.0)]], 24, yp(387.0), 0.0, 0.0, TAU, false)
	k.paint(Color("55575b"), 0.5, 0.45, M4Art.STEEL)
	for i in 5: k.rbox(Vector3(0.0004, 0.0013 + (i % 2) * 0.0008, 0.0011), Vector3(-0.0085, yp(386.0) + (i % 3 - 1) * 0.0018, zp(535.0 + i * 3.5)), 0.0001, 1)
	k.paint(C_STEEL, 0.45, 0.42, M4Art.STEEL)
	k.tube(ArtKit.spline([Vector3(-0.0138, yp(430.0), zp(474.0)), Vector3(-0.0138, yp(406.0), zp(478.0)), Vector3(-0.0134, yp(399.0), zp(490.0)),
		Vector3(-0.0134, yp(400.0), zp(512.0)), Vector3(-0.0136, yp(409.0), zp(519.0))], 5), 0.0015, 8)
	k.ball(Vector3(-0.0140, yp(432.0), zp(474.0)), Vector3(0.0026, 0.0026, 0.0026), 10, 6)
	k.at(Vector3(-0.0092, yp(386.0), zp(464.0)), Vector3(0, 0, PI / 2.0)); k.torus(0.0072, 0.0013, 16, 6); k.pop()

## the front sight (as the picture's): its block on the base, its two ears and the post between them, the drum on its left
static func _fsight(k: ArtKit) -> void:
	k.paint(C_STEEL, 0.42, 0.44, M4Art.STEEL)
	box_px(k, 470.0, 354.0, 513.0, 379.0, 0.0165, 0.0018)
	var ear := [[470.0, 356.0], [470.0, 318.0], [474.0, 311.0], [482.0, 307.0], [500.0, 306.0], [507.0, 308.0], [511.0, 314.0], [512.0, 356.0]]
	for sx: float in [-1.0, 1.0]: side_px(k, ear, 0.0028, 0.0009, 1, sx * 0.0061)
	box_px(k, 488.0, 312.0, 494.0, 356.0, 0.0022, 0.0005)
	k.at(Vector3(-0.0075, yp(347.0), zp(488.0)), Vector3(0, 0, PI / 2.0)); k.cyl(0.0060, 0.0057, 0.0013, 20); k.pop()
	k.paint(Color("1a1b1d"), 0.3, 0.6, M4Art.PLAIN); k.rbox(Vector3(0.0003, 0.0068, 0.0009), Vector3(-0.0089, yp(347.0), zp(488.0)), 0.0001, 1)
## with an optic on, the front sight lies folded: its ears and post a flat leaf back over the gas tube, on a pin
static func _fsight_fold(k: ArtKit) -> void:
	var y := yp(356.0)
	k.paint(C_STEEL, 0.42, 0.44, M4Art.STEEL)
	box_px(k, 470.0, 354.0, 513.0, 379.0, 0.0165, 0.0018)
	k.rbox(Vector3(0.0130, 0.0032, zp(560.0) - zp(511.0)), Vector3(0, y + 0.0016, (zp(511.0) + zp(560.0)) * 0.5), 0.0010, 1)
	for sx: float in [-1.0, 1.0]: k.rbox(Vector3(0.0028, 0.0048, 0.019), Vector3(sx * 0.0061, y + 0.0024, zp(560.0) - 0.0095), 0.0008, 1)
	k.at(Vector3(-0.0074, y + 0.0018, zp(512.0)), Vector3(0, 0, PI / 2.0)); k.cyl(0.0024, 0.0024, 0.0016, 10); k.pop()

## the handguard (as the picture's): its narrow front with three rows of two ovals through its sides and a screw at each end;
## its upper part behind with the rail along its top and down each side three rows of windows (three, three and seven,
## each cut in two by a bar), its inside dark through them; its lower part round under, three grooves along each side running
## to a point, the sling ring on your side; the rail under it
static func _handguard(k: ArtKit) -> void:
	k.paint(C_HG, 0.25, 0.5, M4Art.ALU, 1)
	side_px(k, [[555.0, 367.0], [559.0, 362.0], [662.0, 362.0], [662.0, 413.0], [557.0, 413.0], [555.0, 409.0]], HGF_X * 2.0, 0.0018, 2)
	k.paint(Color("161719"), 0.2, 0.8, M4Art.PLAIN)
	for sx: float in [-1.0, 1.0]:
		for r in 3:
			for c in 2:
				var oc := Vector2(597.0 + c * 22.0, 369.0 + r * 16.0); var ov := PackedVector2Array()
				for j in 16: var a := TAU * j / 16.0; ov.push_back(Vector2(-cos(a) * 6.5 * S, sin(a) * 4.2 * S))
				k.at(Vector3(sx * (HGF_X - 0.0002), yp(oc.y), zp(oc.x)), Vector3(0, PI / 2.0, 0)); k.extrude(ov, 0.0008, 0.0002, 1); k.pop()
	for sx: float in [-1.0, 1.0]:
		for px: float in [570.0, 640.0]:
			k.paint(C_PIN, 0.5, 0.42, M4Art.STEEL); head(k, sx, HGF_X, 387.0, px, 6.0 * S, 0.0008)
			k.paint(Color("141517"), 0.2, 0.8, M4Art.PLAIN); head(k, sx, HGF_X + 0.0006, 387.0, px, 2.4 * S, 0.0004)
	# the upper part: its core, and the plates of its sides round the windows
	k.paint(Color("0e0f11"), 0.1, 0.9, M4Art.PLAIN)
	side_px(k, [[627.0, 351.0], [630.0, 348.5], [975.0, 348.5], [975.0, 413.0], [662.0, 413.0], [662.0, 362.0], [627.0, 362.0]], (HG_X - 0.0048) * 2.0, 0.0012, 1)
	k.paint(C_HG, 0.25, 0.5, M4Art.ALU, 1)
	var wt := 0.0050
	for sx: float in [-1.0, 1.0]:
		var x := sx * (HG_X - wt * 0.5)
		side_px(k, [[627.0, 351.0], [630.0, 348.5], [975.0, 348.5], [975.0, 360.0], [662.0, 360.0], [662.0, 362.0], [627.0, 362.0]], wt, 0.0007, 1, x)   # (its top band)
		side_px(k, [[662.0, 407.0], [975.0, 407.0], [975.0, 413.0], [662.0, 413.0]], wt, 0.0006, 1, x)
		for seg: Array in [[662.0, 677.0], [720.0, 740.0], [782.0, 803.0], [905.0, 975.0]]: side_px(k, [[seg[0], 359.0], [seg[1], 359.0], [seg[1], 408.0], [seg[0], 408.0]], wt, 0.0006, 1, x)
		for grp: Array in [[677.0, 720.0, 3], [740.0, 782.0, 3], [803.0, 905.0, 7]]:
			var g0: float = grp[0]; var g1: float = grp[1]; var n: int = grp[2]; var pitch := (g1 - g0) / n
			side_px(k, [[g0, 383.5], [g1, 383.5], [g1, 389.5], [g0, 389.5]], wt, 0.0005, 1, x)   # (the bar across its windows)
			for j in n - 1:
				var b := g0 + pitch * (j + 1)
				side_px(k, [[b - 2.6, 359.0], [b + 2.6, 359.0], [b + 2.6, 408.0], [b - 2.6, 408.0]], wt, 0.0007, 1, x)
	# the lower part
	side_px(k, [[555.0, 420.0], [560.0, 413.0], [985.0, 413.0], [985.0, 490.0], [975.0, 492.0], [906.0, 490.0], [896.0, 481.0], [570.0, 481.0], [558.0, 474.0], [555.0, 466.0]], HG_X * 2.0, 0.0034, 3)
	k.paint(Color("17181b"), 0.1, 0.85, M4Art.PLAIN)
	for sx: float in [-1.0, 1.0]:
		for g: Array in [[608.0, 426.0, 852.0, 431.5], [603.0, 433.0, 856.0, 433.5], [599.0, 440.0, 852.0, 435.5]]:   # (three grooves, meeting in a point)
			groove(k, sx, HG_X + 0.00005, Vector2(g[0], g[1]), Vector2(g[2], g[3]), 3.2 * S)
	k.paint(C_PIN, 0.55, 0.4, M4Art.STEEL)   # the sling ring on your side, hanging from its stud
	k.ball(Vector3(-(HG_X + 0.0010), yp(448.0), zp(908.0)), Vector3(0.0018, 0.0024, 0.0024), 10, 6)
	k.at(Vector3(-(HG_X + 0.0016), yp(461.0), zp(908.0)), Vector3(0, 0, PI / 2.0)); k.torus(0.0074, 0.0012, 18, 6); k.pop()
	# the rails: along its top, under it
	k.paint(C_HG2, 0.25, 0.5, M4Art.ALU, 1)
	k.at(Vector3(0, RAIL_FACE, 0)); M4Art.rail(k, zp(627.0), zp(957.0), 0.0016, M4Art.RAIL_W, RAIL_PITCH); k.pop()
	k.at(Vector3(0, UNDER_FACE, 0), Vector3(0, 0, PI)); M4Art.rail(k, zp(565.0), zp(892.0), 0.0016, M4Art.RAIL_W, RAIL_PITCH); k.pop()

## the bipod's clamp on the rail under the handguard (as the picture's), its knob on your side; the yoke behind it, the pivot
## pin across it
static func _bipod(k: ArtKit) -> void:
	k.paint(C_BIPOD, 0.45, 0.45, M4Art.STEEL)
	side_px(k, [[645.0, 489.0], [745.0, 489.0], [745.0, 500.0], [740.0, 503.0], [650.0, 503.0], [645.0, 500.0]], 0.030, 0.0015, 2)
	k.at(Vector3(-0.0150, yp(497.0), zp(692.0)), Vector3(0, 0, PI / 2.0)); k.cyl(0.0044, 0.0040, 0.0032, 18); k.pop()
	k.paint(Color("3c3d41"), 0.5, 0.45, M4Art.STEEL); k.at(Vector3(-0.0182, yp(497.0), zp(692.0)), Vector3(0, 0, PI / 2.0)); k.cyl(0.0018, 0.0016, 0.0008, 10); k.pop()
	k.paint(C_BIPOD, 0.45, 0.45, M4Art.STEEL)
	side_px(k, [[712.0, 499.0], [790.0, 499.0], [800.0, 514.0], [796.0, 548.0], [776.0, 574.0], [750.0, 577.0], [737.0, 562.0], [712.0, 546.0]], LEG_X * 2.0 - 0.016, 0.0024, 2)
	k.paint(C_PIN, 0.5, 0.42, M4Art.STEEL); k.at(Vector3(LEG_X + 0.007, PIVOT.y, PIVOT.z), Vector3(0, 0, PI / 2.0)); k.cyl(0.0046, 0.0046, LEG_X * 2.0 + 0.014, 16); k.pop()
	for sx: float in [-1.0, 1.0]:
		k.paint(Color("3c3d41"), 0.5, 0.42, M4Art.STEEL); head(k, sx, LEG_X + 0.007, 515.0, 778.0, 9.0 * S, 0.0016)   # (the pivot bolt's heads)
		k.paint(Color("141517"), 0.2, 0.8, M4Art.PLAIN); head(k, sx, LEG_X + 0.0086, 515.0, 778.0, 3.5 * S, 0.0004)
		k.paint(C_PIN, 0.5, 0.42, M4Art.STEEL); head(k, sx, LEG_X - 0.008, 532.0, 730.0, 6.0 * S, 0.0010)

## the bipod's legs, folded forward under the handguard (as the pictures'): each its knuckle on the pivot, its upper tube, the
## clamp ring, the foot's thinner tube out of it with a ring, the rubber foot; the spring along its top to the yoke, the
## leg's button under it
static func _legs(k: ArtKit) -> void:
	var y := yp(531.0)
	for sx: float in [-1.0, 1.0]:
		var x := sx * LEG_X
		k.paint(C_BIPOD, 0.45, 0.45, M4Art.STEEL)
		k.at(Vector3(x, PIVOT.y, PIVOT.z), Vector3(0, 0, PI / 2.0)); k.cyl(0.0085, 0.0085, 0.010, 18); k.pop()   # its knuckle on the pivot...
		side_px(k, [[738.0, 516.0], [778.0, 503.0], [788.0, 515.0], [772.0, 532.0], [740.0, 546.0]], 0.0110, 0.0018, 1, x)   # ...down to its sleeve
		bore(k, zp(744.0), [[0.0076, 0.0], [0.0076, zp(744.0) - zp(652.0)], [0.0064, zp(744.0) - zp(648.0)]], 18, y, x)   # the sleeve, the leg out of it
		bore(k, zp(650.0), [[0.0057, 0.0], [0.0057, zp(650.0) - zp(455.0)]], 16, y, x)
		bore(k, zp(458.0), [[0.0074, 0.0], [0.0076, 0.002], [0.0076, zp(458.0) - zp(442.0) - 0.002], [0.0072, zp(458.0) - zp(442.0)]], 16, y, x)   # the clamp ring
		k.paint(Color("3a3b3f"), 0.55, 0.38, M4Art.STEEL)
		bore(k, zp(443.0), [[0.0041, 0.0], [0.0041, zp(443.0) - zp(398.0)]], 14, y, x)   # the foot's tube out of it, its clip
		k.at(Vector3(x, y, zp(416.0)), Vector3(PI / 2.0, 0, 0)); k.torus(0.0058, 0.0008, 14, 5); k.pop()
		k.paint(C_RUBBER, 0.0, 0.78, M4Art.RUBBER)   # the foot: knurled round its middle, its face rounded
		bore(k, zp(402.0), [[0.0062, 0.0], [0.0105, 0.0012], [0.0148, 0.004], [0.0150, 0.006], [0.0150, 0.0225], [0.0143, 0.0262], [0.0118, 0.0283], [0.0060, 0.0292], [0.0, 0.0294]], 24, y, x)
		k.paint(Color("232426"), 0.0, 0.85, M4Art.RUBBER)
		for j in 20:
			var a := TAU * j / 20.0; var u := Vector3(0, cos(a), sin(a))
			k.toward(Vector3(x, y, zp(402.0) - 0.014) + Vector3(sx * 0.0, 0, 0) + Vector3(sin(a) * 0.0151, cos(a) * 0.0151, 0), Vector3(0, 0, -1), Vector3(sin(a), cos(a), 0))
			k.rbox(Vector3(0.0012, 0.0010, 0.014), Vector3.ZERO, 0.0003, 1); k.pop()
		k.paint(C_PIN, 0.55, 0.4, M4Art.STEEL)   # the spring along its top, its hook down to the leg
		var coil := PackedVector3Array()
		for j in 401: var t := j / 400.0; var a := t * TAU * 30.0; coil.push_back(Vector3(x + cos(a) * 0.0038, yp(508.0) + sin(a) * 0.0038, lerpf(zp(565.0), zp(744.0), t)))
		k.tube(coil, 0.00085, 5, false, Vector3.RIGHT, true)
		k.tube(ArtKit.spline([Vector3(x, yp(508.0), zp(565.0)), Vector3(x, yp(506.0), zp(551.0)), Vector3(x, yp(516.0), zp(541.0)), Vector3(x, y + 0.005, zp(545.0))], 4), 0.0008, 5, false)
		k.paint(C_BIPOD, 0.45, 0.45, M4Art.STEEL); k.rbox(Vector3(0.0050, 0.0055, 0.0092), Vector3(x, y - 0.0078, zp(700.0)), 0.0009, 1)   # the leg's button under it

## the receiver (as the picture's): its side plates, the magazine well's opening under it; the front trunnion's block over
## the handguard's back with its sloped plate and round pin; the ridge along the top of its sides; the rivets and pins, the
## oval of the magazine's guide; on your side the small lever in its slot; on the right the port (the bolt carrier seen in
## it) and the safety's long lever with its tab
const RIVETS := [[1020.0, 427.0, 6.0], [995.0, 459.0, 6.0], [1078.0, 463.0, 6.0], [1092.0, 465.0, 6.0], [1233.0, 468.0, 7.0], [1327.0, 483.0, 7.0], [1377.0, 441.0, 6.0],
	[1407.0, 456.0, 6.0], [1460.0, 423.0, 6.0], [1453.0, 485.0, 6.0], [1208.0, 425.0, 5.0], [1270.0, 435.0, 3.5], [1295.0, 435.0, 3.5]]
static func _receiver(k: ArtKit) -> void:
	k.paint(C_RCV, 0.5, 0.45, M4Art.STEEL, 1)
	side_px(k, [[975.0, 410.0], [1476.0, 410.0], [1476.0, 492.0], [1196.0, 492.0], [1188.0, 489.0], [1060.0, 489.0], [1052.0, 492.0], [985.0, 492.0], [975.0, 486.0]], RCV_X * 2.0, 0.0014, 2)
	side_px(k, [[975.0, 354.0], [1013.0, 354.0], [1013.0, 412.0], [975.0, 412.0]], (RCV_X + 0.0012) * 2.0, 0.0016, 2)
	k.rbox(Vector3((RCV_X + 0.0009) * 2.0, 0.0022, zp(1474.0) - zp(978.0)), Vector3(0, yp(415.0), (zp(978.0) + zp(1474.0)) * 0.5), 0.0007, 1)
	for sx: float in [-1.0, 1.0]:
		side_px(k, [[977.0, 398.0], [1004.0, 384.0], [1009.0, 386.0], [1009.0, 407.0], [977.0, 407.0]], 0.0016, 0.0005, 1, sx * (RCV_X + 0.0019))
		k.paint(Color("2f3033"), 0.45, 0.5, M4Art.STEEL, 1); head(k, sx, RCV_X + 0.0026, 400.0, 996.0, 9.0 * S, 0.0004)
		k.paint(C_PIN, 0.5, 0.42, M4Art.STEEL); head(k, sx, RCV_X + 0.0028, 400.0, 996.0, 6.5 * S, 0.0007)
		for q: Array in RIVETS: rivet(k, sx, RCV_X, float(q[1]), float(q[0]), float(q[2]) * S)
		k.paint(Color("2c2d30"), 0.45, 0.5, M4Art.STEEL, 1)   # the magazine guide's oval, pressed in
		var ov := PackedVector2Array()
		for j in 18: var a := TAU * j / 18.0; ov.push_back(Vector2(-cos(a) * 23.0 * S, sin(a) * 7.0 * S))
		k.at(Vector3(sx * (RCV_X + 0.0001), yp(462.0), zp(1138.0)), Vector3(0, PI / 2.0, 0)); k.extrude(ov, 0.0006, 0.0003, 1); k.pop()
		k.paint(C_RCV, 0.5, 0.45, M4Art.STEEL, 1)
	k.paint(Color("121315"), 0.2, 0.8, M4Art.PLAIN); box_px(k, 1022.0, 461.0, 1044.0, 471.0, 0.0008, 0.0002, -(RCV_X + 0.0001))   # (the slot on your side)
	k.paint(C_PIN, 0.5, 0.42, M4Art.STEEL); box_px(k, 1016.0, 459.0, 1026.0, 473.0, 0.0022, 0.0005, -(RCV_X + 0.0008))         # (its lever)
	k.paint(Color("2c2d30"), 0.45, 0.5, M4Art.STEEL, 1)   # the stamped marks: the arrows by the pins
	for m: Array in [[1203.0, 470.0], [1233.0, 480.0], [1327.0, 494.0]]:
		var tri := PackedVector2Array([Vector2(-5.0 * S, 4.0 * S), Vector2(5.0 * S, 4.0 * S), Vector2(0.0, -5.0 * S)])
		k.at(Vector3(-(RCV_X + 0.0001), yp(float(m[1])), zp(float(m[0]))), Vector3(0, PI / 2.0, 0)); k.extrude(tri, 0.0005, 0.0001, 1); k.pop()
	k.paint(Color("101113"), 0.2, 0.85, M4Art.PLAIN); box_px(k, 1100.0, 411.0, 1245.0, 431.0, 0.0008, 0.0003, RCV_X + 0.0001)   # the port (right)
	k.paint(C_RCV, 0.5, 0.42, M4Art.STEEL, 1)   # the safety's lever (right), its tab out at its front
	side_px(k, [[1228.0, 418.0], [1440.0, 425.0], [1452.0, 432.0], [1447.0, 445.0], [1432.0, 448.0], [1242.0, 434.0], [1228.0, 430.0]], 0.0016, 0.0005, 1, RCV_X + 0.0010)
	box_px(k, 1226.0, 417.0, 1238.0, 431.0, 0.0072, 0.0008, RCV_X + 0.0036)
	rivet(k, 1.0, RCV_X + 0.0018, 437.0, 1441.0, 7.0 * S)

## the dust cover (as the picture's): its rounded top, its back sloping down to the guide's button, a rib along each side;
## the rail along its top, the joint plate between it and the handguard's rail
static func _cover(k: ArtKit) -> void:
	k.paint(C_COVER, 0.55, 0.38, M4Art.STEEL, 1)
	side_px(k, [[1013.0, 356.0], [1016.0, 350.0], [1430.0, 350.0], [1479.0, 392.0], [1483.0, 400.0], [1483.0, 411.0], [1013.0, 411.0]], COVER_X * 2.0, 0.0058, 3)
	for sx: float in [-1.0, 1.0]: k.rbox(Vector3(0.0012, 0.0024, zp(1440.0) - zp(1030.0)), Vector3(sx * (COVER_X - 0.0003), yp(391.0), (zp(1030.0) + zp(1440.0)) * 0.5), 0.0005, 1)
	k.paint(C_PIN, 0.5, 0.42, M4Art.STEEL)
	k.at(Vector3(0, yp(384.0), zp(1477.0)), Vector3(-0.7, 0, 0)); k.cyl(0.0042, 0.0040, 0.0045, 16); k.pop()
	k.paint(C_HG2, 0.25, 0.5, M4Art.ALU, 1)
	k.rbox(Vector3(M4Art.RAIL_W * 0.74, 0.0014, zp(1432.0) - zp(1012.0)), Vector3(0, RAIL_FACE - 0.0006, (zp(1012.0) + zp(1432.0)) * 0.5), 0.0004, 1)
	k.at(Vector3(0, RAIL_FACE, 0)); M4Art.rail(k, zp(1012.0), zp(1432.0), 0.0016, M4Art.RAIL_W, RAIL_PITCH); k.pop()
	k.rbox(Vector3(M4Art.RAIL_W * 0.96, 0.0058, zp(1012.0) - zp(957.0)), Vector3(0, RAIL_FACE + 0.0029, (zp(957.0) + zp(1012.0)) * 0.5), 0.0008, 1)
	k.paint(Color("8f9095"), 0.0, 0.6, M4Art.MARK)   # (its marks on the plate)
	for i in 3: k.rbox(Vector3(0.0016, 0.0002, 0.0011), Vector3(-0.002 + i * 0.002, RAIL_FACE + 0.0059, zp(984.0)), 0.00005, 1)

## the bolt carrier (what comes back after a shot): its side seen in the port on the right, the charging handle out of it,
## bent up, its round knob
static func _carrier(k: ArtKit) -> void:
	k.paint(Color("4a4c50"), 0.6, 0.35, M4Art.STEEL)
	box_px(k, 1104.0, 413.0, 1241.0, 429.0, 0.0024, 0.0005, RCV_X - 0.0010)
	k.paint(C_STEEL, 0.5, 0.42, M4Art.STEEL)
	var st := PackedVector3Array([Vector3(RCV_X - 0.002, yp(404.0), zp(1018.0)), Vector3(RCV_X + 0.012, yp(403.0), zp(1018.0)), Vector3(RCV_X + 0.022, yp(398.0), zp(1017.0)), Vector3(HANDLE.x - 0.002, HANDLE.y + 0.0012, HANDLE.z)])
	k.sweep(ArtKit.spline(Array(st), 4), ArtKit.rrect(0.0056, 0.0044, 0.0013, 2), Vector2.ONE, Vector3.UP)
	k.ball(HANDLE, Vector3(0.0044, 0.0047, 0.0052), 14, 8)

## the flip-up rear sight on the dust cover's rail (as the picture's): its clamp over the teeth, the ramp at its front with
## the hole through it, the deck behind; the elevation knob on your side; the leaf up (its aperture's ring on the sight line,
## the windage knob at its foot) or folded forward
static func _rsight(k: ArtKit, up: bool) -> void:
	k.paint(C_STEEL, 0.4, 0.45, M4Art.STEEL)
	side_px(k, [[1268.0, 344.0], [1270.0, 337.0], [1412.0, 337.0], [1412.0, 344.0]], 0.0232, 0.0008, 1)
	side_px(k, [[1270.0, 337.0], [1272.0, 324.0], [1279.0, 318.0], [1300.0, 317.0], [1306.0, 330.0], [1405.0, 331.0], [1405.0, 337.0]], 0.0150, 0.0010, 1)
	k.paint(Color("111214"), 0.2, 0.85, M4Art.PLAIN)
	for sx: float in [-1.0, 1.0]: head(k, sx, 0.0075, 327.0, 1288.0, 4.5 * S, 0.0003)
	k.paint(C_STEEL, 0.4, 0.45, M4Art.STEEL)
	k.at(Vector3(-0.0076, yp(322.0), zp(1363.0)), Vector3(0, 0, PI / 2.0)); k.cyl(0.0070, 0.0068, 0.0040, 22); k.pop()
	k.paint(C_PIN, 0.45, 0.42, M4Art.STEEL); k.at(Vector3(-0.0117, yp(322.0), zp(1363.0)), Vector3(0, 0, PI / 2.0)); k.cyl(0.0020, 0.0018, 0.0006, 10); k.pop()
	k.paint(C_STEEL, 0.4, 0.45, M4Art.STEEL)
	k.at(Vector3(0.0076, yp(321.0), zp(1392.0)), Vector3(0, 0, -PI / 2.0)); k.cyl(0.0062, 0.0060, 0.0034, 20); k.pop()
	var hinge := Vector3(0, yp(331.0), zp(1392.0))
	k.push(Transform3D(Basis.IDENTITY if up else Basis(Vector3.RIGHT, -PI / 2.0 + 0.06), hinge))
	var top := yp(303.0) - hinge.y
	k.rbox(Vector3(0.0042, top - 0.0048, 0.0030), Vector3(0, (top - 0.0048) * 0.5, 0), 0.0008, 1)
	k.at(Vector3(0, top, 0), Vector3(PI / 2.0, 0, 0)); k.torus(0.0036, 0.0013, 16, 6); k.pop()
	k.pop()
static func _rsight_up(k: ArtKit) -> void: _rsight(k, true)
static func _rsight_down(k: ArtKit) -> void: _rsight(k, false)

## the magazine catch's paddle in front of the guard (as the picture's), its screw and its lever's tip curving down; the
## guard, a strip from the paddle's foot under the trigger and up to the grip
static func _guard(k: ArtKit) -> void:
	k.paint(C_RCV, 0.5, 0.45, M4Art.STEEL, 1)
	side_px(k, [[1208.0, 490.0], [1242.0, 490.0], [1242.0, 545.0], [1236.0, 551.0], [1214.0, 551.0], [1208.0, 545.0]], 0.0120, 0.0012, 2)
	k.paint(C_PIN, 0.5, 0.42, M4Art.STEEL); head(k, -1.0, 0.0060, 531.0, 1221.0, 5.0 * S, 0.0007)
	k.paint(Color("121315"), 0.2, 0.8, M4Art.PLAIN); head(k, -1.0, 0.0066, 531.0, 1221.0, 1.8 * S, 0.0003)
	k.paint(C_RCV, 0.5, 0.45, M4Art.STEEL, 1)
	var tip := PackedVector3Array([Vector3(0, yp(547.0), zp(1214.0)), Vector3(0, yp(562.0), zp(1213.0)), Vector3(0, yp(575.0), zp(1218.0)), Vector3(0, yp(582.0), zp(1225.0))])
	k.sweep(ArtKit.spline(Array(tip), 4), ArtKit.rrect(6.0 * S, 0.0080, 0.0012, 2), Vector2.ONE, Vector3.RIGHT)
	var g := PackedVector3Array()
	for q: Array in [[1240.0, 549.0], [1246.0, 562.0], [1262.0, 567.0], [1300.0, 568.0], [1330.0, 565.0], [1344.0, 556.0], [1352.0, 542.0]]: g.push_back(Vector3(0, yp(float(q[1])), zp(float(q[0]))))
	k.sweep(ArtKit.spline(Array(g), 4), ArtKit.rrect(4.6 * S, 0.0068, 0.0008, 2), Vector2.ONE, Vector3.RIGHT)

## the trigger (as the picture's): a blade curving forward and down to its tip
static func _trigger(k: ArtKit) -> void:
	k.paint(C_STEEL, 0.5, 0.42, M4Art.STEEL)
	var tr := PackedVector3Array()
	for q: Array in [[1324.0, 493.0], [1324.0, 512.0], [1319.0, 529.0], [1308.0, 541.0], [1298.0, 546.0]]: tr.push_back(Vector3(0, yp(float(q[1])), zp(float(q[0]))))
	var tp := ArtKit.spline(Array(tr), 4); var ts: Array = []
	for i in tp.size(): var f := float(i) / (tp.size() - 1); ts.push_back(Vector2(lerpf(1.0, 0.5, f * f), lerpf(1.0, 0.85, f)))
	k.sweep(tp, ArtKit.rrect(7.0 * S, 0.0056, 0.0012, 2), ts, Vector3.RIGHT)

## the pistol grip (as the picture's): its rounded body, raked a little, the three stippled finger rests down each side, the
## round screw through it, its base plate
static func _grip(k: ArtKit) -> void:
	k.paint(C_POLY, 0.0, 0.58, M4Art.POLY, 2)
	side_px(k, [[1350.0, 492.0], [1484.0, 492.0], [1482.0, 506.0], [1475.0, 524.0], [1471.0, 546.0], [1473.0, 568.0], [1481.0, 598.0], [1490.0, 632.0], [1495.0, 668.0], [1494.0, 700.0], [1488.0, 714.0],
		[1388.0, 718.0], [1385.0, 692.0], [1386.0, 664.0], [1380.0, 648.0], [1381.0, 622.0], [1376.0, 606.0], [1377.0, 578.0], [1370.0, 560.0], [1358.0, 537.0], [1352.0, 515.0]], GRIP_X * 2.0, 0.0068, 3)
	k.paint(C_POLY2, 0.0, 0.62, M4Art.POLY, 2)
	side_px(k, [[1384.0, 711.0], [1495.0, 705.0], [1497.0, 716.0], [1494.0, 722.0], [1388.0, 727.0], [1384.0, 720.0]], GRIP_X * 2.0 + 0.001, 0.0018, 2)
	for sx: float in [-1.0, 1.0]:
		k.paint(Color("1c1d1f"), 0.0, 0.85, M4Art.STIPPLE, 2)
		for lobe: Array in [[[1391.0, 566.0], [1414.0, 561.0], [1428.0, 572.0], [1424.0, 587.0], [1393.0, 595.0]], [[1395.0, 615.0], [1424.0, 610.0], [1440.0, 623.0], [1436.0, 639.0], [1397.0, 645.0]],
			[[1400.0, 661.0], [1432.0, 656.0], [1450.0, 669.0], [1446.0, 686.0], [1402.0, 691.0]]]:
			side_px(k, lobe, 0.0010, 0.0003, 1, sx * (GRIP_X - 0.0002))
		k.paint(C_POLY2, 0.0, 0.5, M4Art.POLY, 2); head(k, sx, GRIP_X - 0.0004, 595.0, 1427.0, 11.0 * S, 0.0012)
		k.paint(Color("121315"), 0.2, 0.8, M4Art.PLAIN); head(k, sx, GRIP_X + 0.0006, 595.0, 1427.0, 4.0 * S, 0.0004)

## the folding stock's hinge (as the picture's): the rear trunnion's plate, the hinge's three knuckles on your side, the
## adapter the tube screws into
static func _hinge(k: ArtKit) -> void:
	k.paint(C_RCV, 0.5, 0.45, M4Art.STEEL, 1)
	side_px(k, [[1474.0, 412.0], [1494.0, 412.0], [1494.0, 500.0], [1474.0, 500.0]], (RCV_X + 0.0008) * 2.0, 0.0015, 2)
	for q: Array in [[414.0, 441.0], [444.0, 470.0], [473.0, 499.0]]:
		k.at(Vector3(-RCV_X - 0.0030, yp(float(q[1])), zp(1486.0))); k.cyl(0.0052, 0.0052, (float(q[1]) - float(q[0])) * S - 0.0008, 18); k.pop()
	k.paint(C_PIN, 0.5, 0.42, M4Art.STEEL)
	k.at(Vector3(-RCV_X - 0.0030, yp(500.0), zp(1486.0))); k.cyl(0.0026, 0.0026, (500.0 - 412.0) * S, 10); k.pop()
	k.paint(C_RCV, 0.5, 0.45, M4Art.STEEL, 1)
	side_px(k, [[1494.0, 418.0], [1513.0, 418.0], [1513.0, 476.0], [1494.0, 476.0]], 0.028, 0.002, 2)

## the buffer tube out of the hinge's adapter (as the picture's), its castle nut, eight-sided and notched
static func _tube(k: ArtKit) -> void:
	var y := yp(455.5)
	k.paint(C_STEEL, 0.45, 0.42, M4Art.STEEL)
	bore(k, zp(1600.0), [[0.0175, 0.0], [0.0175, zp(1600.0) - zp(1527.0)]], 30, y, 0.0, 0.0, TAU, false)
	k.paint(C_RCV, 0.5, 0.45, M4Art.STEEL, 1)
	k.at(Vector3(0, y, zp(1527.0)), Vector3(-PI / 2.0, 0, 0)); k.lathe(PackedVector2Array([Vector2(0.0192, 0.0), Vector2(0.0192, zp(1527.0) - zp(1512.0))]), 8, PI / 8.0, PI / 8.0 + TAU, false, true); k.pop()
	k.paint(Color("1d1e20"), 0.3, 0.7, M4Art.PLAIN)
	for i in 4:
		var a := TAU * i / 4.0 + PI / 4.0
		k.rbox(Vector3(0.004, 0.004, 0.004), Vector3(cos(a) * 0.0186, y + sin(a) * 0.0186, zp(1524.0)), 0.0006, 1)

## the skeleton stock (as the picture's): its upper body round the tube (the pointed recess in its sides), the brace down to
## its toe, the post behind the window between them; the lever across the window on your side (its pivot, its ribbed end),
## the sling hole, the lock button; the rubber butt pad, the slots down its sides
static func _stock(k: ArtKit) -> void:
	k.paint(C_POLY, 0.0, 0.62, M4Art.POLY, 2)
	side_px(k, [[1592.0, 428.0], [1600.0, 418.0], [1700.0, 414.0], [1898.0, 408.0], [1898.0, 513.0], [1682.0, 513.0], [1650.0, 498.0], [1600.0, 498.0], [1592.0, 490.0]], STOCK_X * 2.0, 0.0075, 3)
	side_px(k, [[1598.0, 492.0], [1650.0, 497.0], [1684.0, 528.0], [1790.0, 606.0], [1898.0, 606.0], [1898.0, 669.0], [1842.0, 666.0], [1812.0, 645.0], [1600.0, 506.0]], (STOCK_X - 0.005) * 2.0, 0.0050, 3)
	side_px(k, [[1860.0, 508.0], [1898.0, 508.0], [1898.0, 610.0], [1860.0, 610.0]], (STOCK_X - 0.005) * 2.0, 0.004, 2)
	k.paint(Color("1b1c1e"), 0.0, 0.7, M4Art.POLY, 2)
	for sx: float in [-1.0, 1.0]:
		side_px(k, [[1606.0, 449.0], [1650.0, 440.0], [1694.0, 452.0], [1650.0, 462.0], [1606.0, 457.0]], 0.0008, 0.0003, 1, sx * (STOCK_X - 0.0002))
		side_px(k, [[1842.0, 636.0], [1878.0, 636.0], [1878.0, 648.0], [1846.0, 648.0]], 0.0008, 0.0003, 1, sx * (STOCK_X - 0.0052))   # (the sling slot)
		k.paint(Color("111214"), 0.2, 0.85, M4Art.PLAIN); head(k, sx, STOCK_X - 0.0048, 524.0, 1631.0, 6.0 * S, 0.0004)
		k.paint(Color("1b1c1e"), 0.0, 0.7, M4Art.POLY, 2)
	k.paint(C_POLY2, 0.0, 0.55, M4Art.POLY, 2); head(k, -1.0, STOCK_X - 0.0050, 571.0, 1656.0, 8.0 * S, 0.0042)
	k.paint(Color("2a2b2e"), 0.0, 0.55, M4Art.POLY, 2)
	var lx := STOCK_X - 0.0048
	side_px(k, [[1650.0, 506.0], [1668.0, 503.0], [1815.0, 524.0], [1824.0, 534.0], [1820.0, 548.0], [1792.0, 548.0], [1700.0, 532.0], [1655.0, 522.0]], 0.0036, 0.0008, 1, -lx)
	k.paint(Color("1e1f21"), 0.0, 0.6, M4Art.POLY, 2)
	for i in 6: k.rbox(Vector3(0.0010, 0.0062, 0.0011), Vector3(-(lx + 0.0020), yp(539.0), zp(1786.0 + i * 5.0)), 0.0002, 1)
	k.paint(C_PIN, 0.45, 0.45, M4Art.STEEL); head(k, -1.0, lx + 0.0018, 512.0, 1662.0, 7.0 * S, 0.0010)
	k.paint(C_RUBBER, 0.0, 0.85, M4Art.RUBBER, 2)
	side_px(k, [[1896.0, 408.0], [1938.0, 404.0], [1951.0, 409.0], [1955.0, 425.0], [1955.0, 652.0], [1950.0, 667.0], [1936.0, 673.0], [1896.0, 673.0]], BUTT_X * 2.0, 0.005, 3)
	k.paint(Color("0f1012"), 0.0, 0.9, M4Art.PLAIN)
	for sx: float in [-1.0, 1.0]:
		for i in 8: box_px(k, 1934.0, 432.0 + i * 27.0, 1944.0, 452.0 + i * 27.0, 0.0008, 0.0002, sx * (BUTT_X + 0.0001))

## the drum (as the pictures'): the feed tower up into the well (its front lug hooks in the well's front, the catch holds its
## back); the drum itself turned as they show it, its foot forward and its back face a little toward your side: the back face
## with its rim and its low hub, the band round it stepped down at its front, ribbed across, the folding wire key on its front.
## (The next one, in your left hand as you reload, is the same)
static func drum(k: ArtKit) -> void:
	k.paint(C_DRUM2, 0.0, 0.5, M4Art.POLY, 2)
	box_px(k, 1064.0, 486.0, 1186.0, 512.0, 0.0225, 0.0025)
	k.at(DRUM_C, DRUM_TURN)
	var R := DRUM_R; var T := DRUM_T; var n := DRUM_SIDES; var a0 := PI / n
	var drum_lathe := func(prof: Array) -> void:   # (round its own axis, flat-panelled, from its back face forward)
		var pp := PackedVector2Array()
		for q: Array in prof: pp.push_back(Vector2(float(q[0]), float(q[1])))
		k.at(Vector3(0, 0, T * 0.5), Vector3(-PI / 2.0, 0, 0)); k.lathe(pp, n, a0, a0 + TAU, false, false); k.pop()
	k.paint(C_DRUM, 0.0, 0.36, M4Art.POLY, 2)
	drum_lathe.call([[0.0, -0.0024], [0.029, -0.0024], [0.031, 0.0], [R - 0.013, 0.0], [R - 0.0105, -0.0012], [R - 0.0075, -0.0012], [R - 0.0055, 0.0], [R - 0.003, 0.0012],
		[R - 0.0008, 0.0042], [R, 0.008], [R, 0.056], [R - 0.0032, 0.0582], [R - 0.0032, T - 0.024], [R - 0.0062, T - 0.0128], [R - 0.0128, T - 0.0052], [R - 0.0215, T - 0.0008], [R - 0.028, T], [0.0, T]])
	k.paint(C_DRUM2, 0.0, 0.32, M4Art.POLY, 2)   # the ribs along the panels' edges, stepped down with the band
	for i in n:
		var a := a0 + TAU * i / n; var u := Vector3(cos(a), sin(a), 0)
		k.toward(u * (R + 0.0002) + Vector3(0, 0, T * 0.5 - 0.032), Vector3(0, 0, -1), u); k.rbox(Vector3(0.0032, 0.0022, 0.047), Vector3.ZERO, 0.0007, 1); k.pop()
		k.toward(u * (R - 0.003) + Vector3(0, 0, T * 0.5 - 0.0582 - (T - 0.0822) * 0.5), Vector3(0, 0, -1), u); k.rbox(Vector3(0.0032, 0.0022, T - 0.0842), Vector3.ZERO, 0.0007, 1); k.pop()
	k.paint(C_PIN, 0.5, 0.42, M4Art.STEEL)   # the key on its front: its hinge and its folded wire
	var ka := deg_to_rad(150.0); var kp := Vector3(cos(ka) * (R - 0.024), sin(ka) * (R - 0.024), -T * 0.5 - 0.0012)
	k.ball(kp, Vector3(0.0036, 0.0036, 0.0024), 10, 6)
	k.tube(ArtKit.spline([kp, kp + Vector3(0.004, 0.012, -0.002), kp + Vector3(0.002, 0.020, -0.004), kp + Vector3(-0.004, 0.022, -0.004)], 4), 0.0012, 6)
	k.pop()

## the empty case thrown out of the port after each shot, in its own frame: its base at the origin, its mouth toward -z
static func casing(k: ArtKit) -> void:
	k.paint(C_BRASS, 0.85, 0.3, M4Art.PLAIN)
	M4Art.bore(k, 0.0, [[0.0, 0.0], [0.0048, 0.0], [0.0048, 0.0008], [0.0042, 0.0012], [0.0046, 0.0022], [0.0046, 0.031], [0.0034, 0.0355], [0.0032, 0.0365], [0.0032, 0.042]], 14, 0.0)
	k.paint(Color("8a6a2e"), 0.8, 0.4, M4Art.PLAIN); M4Art.bore(k, 0.0004, [[0.0, 0.0], [0.0016, 0.0]], 10, 0.0, 0.0, 0.0, TAU, false)

# the muzzle parts, in the hider's place (on the collar's front): each ends where the game puts its flash
static func sup(k: ArtKit) -> void:   # the suppressor: a long can, ending at -0.72
	var zb := zp(150.0) + 0.006; var L := zb - (-0.72)
	bore(k, zb, [[0.0130, 0.0], [0.0186, 0.007], [0.0192, 0.014], [0.0192, L - 0.010], [0.0186, L - 0.004], [0.0130, L], [0.0062, L]], 34)
static func sup_rings(k: ArtKit) -> void:   # its knurled bands
	var zb := zp(150.0) + 0.006
	for d: float in [0.018, 0.024, 0.13, 0.136]: bore(k, zb - d, [[0.0196, 0.0], [0.0196, 0.003]], 34, BORE, 0.0, 0.0, TAU, false)
static func comp(k: ArtKit) -> void:   # the brake: a fat round body, ending at -0.66
	var zb := zp(150.0) + 0.004; var L := zb - (-0.66)
	bore(k, zb, [[0.0128, 0.0], [0.0142, 0.004], [0.0142, L - 0.004], [0.0128, L], [0.0050, L]], 30)
static func comp_ports(k: ArtKit) -> void:   # its ports: four down each side, three on its top
	var zb := zp(150.0) + 0.004
	for i in 4:
		for sx: float in [-1.0, 1.0]: k.rbox(Vector3(0.0030, 0.0118, 0.0088), Vector3(sx * 0.0136, BORE, zb - 0.022 - i * 0.0185), 0.0010, 1)
	for i in 3: k.rbox(Vector3(0.0060, 0.0024, 0.0060), Vector3(0, BORE + 0.0138, zb - 0.030 - i * 0.020), 0.0006, 1)
static func hider3(k: ArtKit) -> void:   # the three-prong flash hider, ending at -0.67
	var zb := zp(150.0) + 0.004; var L := zb - (-0.67)
	bore(k, zb, [[0.0126, 0.0], [0.0132, 0.003], [0.0132, 0.030]], 26)
	for i in 3:
		var a := TAU * i / 3.0 + PI * 0.5
		var pz0 := zb - 0.029; var pz1 := zb - L
		k.toward(Vector3(cos(a) * 0.0098, BORE + sin(a) * 0.0098, (pz0 + pz1) * 0.5), Vector3(0, 0, -1), Vector3(cos(a), sin(a), 0))
		k.extrude(PackedVector2Array([Vector2(-0.0042, -0.0020), Vector2(0.0042, -0.0020), Vector2(0.0028, 0.0030), Vector2(-0.0028, 0.0030)]), pz0 - pz1, 0.0007, 1)
		k.pop()

## the bolt carrier's travel s seconds after a shot (0 home, 1 all the way back): back in 0.018 s, home again by 0.046 s
## (a shot every 0.05 s)
static func cycle(s: float) -> float: return smoothstep(0.0, 0.018, s) * (1.0 - smoothstep(0.024, 0.046, s))
## how the drum sits, rocked forward about its front lug by a (radians) and moved by off: as a transform of the drum piece
static func drum_xf(a: float, off := Vector3.ZERO) -> Transform3D:
	var b := Basis(Vector3.RIGHT, a)   # (its foot forward, its back down out of the catch)
	return Transform3D(b, LUG - b * LUG + off)
