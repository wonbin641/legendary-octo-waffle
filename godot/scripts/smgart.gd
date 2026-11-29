class_name SmgArt
extends RefCounted
## The submachine gun (V-9) as the reference pictures show it: a roller-locked gun of the MP5's kind with a slotted flash
## hider and its collar on the barrel's end, the hooded front sight on its block, the cocking tube over the barrel with
## its knurled handle, a four-rail handguard (its vents, screws and numbered rails), the tan laser box on the tube, the
## pressed receiver with its long side channels, the claw rail over it, the rotary diopter rear sight, the trigger
## housing with its selector and guard, a pistol grip, the curved magazine and the fixed skeleton stock with its knurled
## release. Its parts go on as the pictures show them too: the micro red dot on its mount (the rest of the customisation's
## parts are M4Art's, set where this gun carries them).
## Measured from the side view (2752 x 1536: the muzzle's tip at x 524, the butt at x 2630, the bore at y 759), at the
## length the game's submachine gun has always had (the muzzle at -0.26 m, the butt at +0.316 m).
## Drawn in M4Art's make: its shader and materials (the customisation's paint on the receiver, the tube, the handguard,
## the housing, the magazine and the stock and, darker, on the grip), its shapes.

const S := 0.576 / 2106.0
const BORE := 0.006
## the side view's pixels as the gun's own metres: x along the gun (z, + back toward you), y up
static func zp(px: float) -> float: return (px - 524.0) * S - 0.26
static func yp(py: float) -> float: return (759.0 - py) * S + BORE

const PITCH := 29.5 * S                       # the rails' teeth (finer than the rifle's)
const TUBE_Y := (759.0 - 669.0) * S + BORE    # the cocking tube over the barrel: its middle (y 669) and its round
const TUBE_R := 0.0075
const HG_Y := (759.0 - 761.0) * S + BORE      # the handguard (y 700..822): its middle, its half height and half width
const HG_H := 61.0 * S
const HG_X := 0.0172
const RECV_TOP := (759.0 - 631.0) * S + BORE  # the receiver's top (y 631) and its half width
const RECV_W := 0.0125
const RAIL_TOP := RECV_TOP + 0.0012 + 0.0042  # the claw rail's teeth
const SIGHT_Z := (1490.0 - 524.0) * S - 0.26  # an optic's middle along the rail (the picture's red dot)
const UNDER_Z := -0.135                       # the grips and the laser: under the handguard's middle...
const UNDER_TEETH := HG_Y - HG_H - 0.0002 - 0.0058   # ...on its bottom rail's teeth
const PEQ_K := 0.85                           # the laser box: M4Art's, a little smaller (x 915..1202, its middle)
const PEQ_Z := (1058.5 - 524.0) * S - 0.26 - 0.004 * PEQ_K

## an outline side-on, as the side view's pixels [x, y], made a slab t thick across the gun at x
static func side_px(k: ArtKit, pts: Array, t: float, bevel := 0.002, steps := 2, x := 0.0) -> void:
	var zy: Array = []
	for q: Array in pts: zy.push_back(Vector2(zp(float(q[0])), yp(float(q[1]))))
	RaceArt.side(k, zy, t, bevel, steps, x)
## a round thing along the bore (or along y), its outline [radius, metres forward of z_back] from back to front; angles
## from the right side round over the top. smooth false: flat between its corners (a nut's flats)
static func bore(k: ArtKit, z_back: float, prof: Array, n := 24, y := BORE, x := 0.0, a0 := 0.0, a1 := TAU, caps := true, smooth := true) -> void:
	var p := PackedVector2Array()
	for q: Array in prof: p.push_back(Vector2(float(q[0]), float(q[1])))
	k.at(Vector3(x, y, z_back), Vector3(-PI / 2.0, 0, 0)); k.lathe(p, n, a0, a1, smooth, caps); k.pop()
## a flat panel on a side face (sx: -1 the left, yours; 1 the right), w along the gun and h up, rounded by r, standing d proud
static func panel(k: ArtKit, sx: float, x: float, y: float, z: float, w: float, h: float, r: float, d := 0.0006) -> void:
	k.toward(Vector3(sx * x, y, z), Vector3(-sx, 0, 0), Vector3.UP); k.extrude(ArtKit.rrect(w, h, minf(r, minf(w, h) * 0.49), 3), d, 0.0, 0); k.pop()
## a ridge pressed up along a side face: through these pixels, at x
static func ridge(k: ArtKit, pts: Array, x: float, w := 0.0017, h := 0.001) -> void:
	var path := PackedVector3Array()
	for q: Array in pts: path.push_back(Vector3(x, yp(float(q[1])), zp(float(q[0]))))
	k.sweep(path if path.size() < 3 else ArtKit.spline(Array(path), 3), ArtKit.rrect(w, h, minf(w, h) * 0.45, 1), Vector2.ONE, Vector3.RIGHT)
## a bead round an opening on a side face: through these pixels (round once), at x
static func rim(k: ArtKit, pts: Array, x: float, w := 0.0024, h := 0.0012) -> void:
	var path := PackedVector3Array()
	for q: Array in pts: path.push_back(Vector3(x, yp(float(q[1])), zp(float(q[0]))))
	k.sweep(path, ArtKit.rrect(w, h, minf(w, h) * 0.45, 1), Vector2.ONE, Vector3.RIGHT, true, false, true, 0.0, PackedFloat32Array(), true)
## a pin's or a screw's head on a side face (sx), r round, standing h out
static func pin(k: ArtKit, sx: float, x: float, py: float, px: float, r: float, h := 0.0008, n := 14) -> void:
	k.at(Vector3(sx * x, yp(py), zp(px)), Vector3(0, 0, -PI / 2.0 * sx)); k.cyl(r, r * 0.92, h, n); k.pop()

## each piece of the body: [name, role, maker]. role: "" always shown; "iron" only with the iron sights (the front sight's
## hood and post standing, the laser box on the tube); "optic" only with an optic on (the hood folded flat, the laser box
## on the left rail, out of the sight's way); "muzzle" the flash hider, off when a muzzle part takes its place
static func pieces() -> Array:
	return [["hider", "muzzle", _hider], ["barrel", "", _barrel], ["fsb", "", _fsb], ["fsight", "iron", _fsight], ["fsight_fold", "optic", _fsight_fold],
		["ctube", "", _ctube], ["handguard", "", _handguard], ["peq_top", "iron", _peq_top], ["peq_left", "optic", _peq_left], ["receiver", "", _receiver],
		["rail", "", _rail], ["rsight", "", _rsight], ["lower", "", _lower], ["grip", "", _grip], ["mag", "", _mag], ["stock", "", _stock]]

## the slotted flash hider (as the picture's): its locking collar (twelve flats), the neck with its groove, six long slots
## round it, its mouth rounded at the edge
static func _hider(k: ArtKit) -> void:
	k.paint(M4Art.C_STEEL, 0.42, 0.42, M4Art.STEEL)
	var zc := zp(645.0)
	bore(k, zc, [[0.0071, 0.0], [0.0089, 0.0008], [0.0089, zc - zp(633.0)], [0.0084, zc - zp(631.0)], [0.0084, zc - zp(628.0)], [0.0089, zc - zp(626.0)],
		[0.0089, zc - zp(619.0)], [0.0079, zc - zp(618.0)]], 12, BORE, 0.0, 0.0, TAU, false, false)
	var zh := zp(618.0)
	bore(k, zh, [[0.0078, 0.0], [0.0078, zh - zp(611.0)], [0.0073, zh - zp(609.5)], [0.0073, zh - zp(606.5)], [0.0078, zh - zp(605.0)], [0.0078, zh - zp(596.0)]],
		26, BORE, 0.0, 0.0, TAU, false)
	var s0 := zp(596.0); var sl := zp(596.0) - zp(537.0)
	var slots := [10.0, 70.0, 130.0, 190.0, 250.0, 310.0]; var half := 10.0   # (130 and 190 the two seen from the left, as in the picture)
	for i in 6:   # the bars between the slots
		var a := float(slots[i]) + half; var b := float(slots[(i + 1) % 6]) - half + (360.0 if i == 5 else 0.0)
		bore(k, s0, [[0.0078, 0.0], [0.0078, sl]], 5, BORE, 0.0, deg_to_rad(a), deg_to_rad(b), false)
	k.paint(M4Art.C_DARK, 0.2, 0.9, M4Art.PLAIN); bore(k, s0, [[0.0061, 0.0], [0.0061, sl]], 18, BORE, 0.0, 0.0, TAU, false)   # its inside, seen through the slots
	k.paint(M4Art.C_STEEL, 0.42, 0.42, M4Art.STEEL)
	var zm := zp(537.0)
	bore(k, zm, [[0.0078, 0.0], [0.0078, zm - zp(530.0)], [0.0074, zm - zp(526.0)], [0.0066, zm - zp(524.4)], [0.0056, zm - zp(524.0)]], 26, BORE, 0.0, 0.0, TAU, false)
	k.paint(M4Art.C_DARK, 0.1, 0.9, M4Art.PLAIN); bore(k, zp(524.0) + 0.003, [[0.0056, 0.0], [0.0, 0.0]], 16, BORE, 0.0, 0.0, TAU, false)   # the bore, a little way in

static func _barrel(k: ArtKit) -> void:   # the barrel, out of the front sight's block to the collar
	k.paint(M4Art.C_STEEL, 0.43, 0.4, M4Art.STEEL)
	bore(k, zp(735.0), [[0.0071, 0.0], [0.0071, zp(735.0) - zp(643.0)]], 24, BORE, 0.0, 0.0, TAU, false)

## the front sight's block (as the picture's): round the cocking tube's front and the barrel under it, the little key on
## its left
static func _fsb(k: ArtKit) -> void:
	k.paint(M4Art.C_ALU, 0.19, 0.5, M4Art.ALU, 1)
	side_px(k, [[667.0, 641.0], [718.0, 641.0], [722.0, 648.0], [722.0, 790.0], [714.0, 798.0], [675.0, 798.0], [667.0, 790.0]], 0.0172, 0.0028, 2)
	k.paint(M4Art.C_STEEL, 0.4, 0.45, M4Art.STEEL)
	side_px(k, [[672.0, 716.0], [706.0, 716.0], [710.0, 720.5], [706.0, 725.0], [672.0, 725.0]], 0.0036, 0.0009, 1, -0.0098)

## the hooded front sight (as the picture's): its neck up off the block, the ring round the post (its front raked back
## toward its top), the post's bright tip on the sight line (the rear sight's peep at the same height, y 590)
static func _fsight(k: ArtKit) -> void:
	k.paint(M4Art.C_ALU, 0.19, 0.5, M4Art.ALU, 1)
	side_px(k, [[670.0, 642.0], [718.0, 642.0], [718.0, 622.0], [700.0, 618.0], [678.0, 621.0]], 0.0172, 0.0022, 2)   # the neck
	k.paint(M4Art.C_STEEL, 0.4, 0.45, M4Art.STEEL)
	pin(k, -1.0, 0.0086, 630.0, 690.0, 0.0013, 0.0007, 8)   # its screw
	var cy := yp(597.0); var zb := zp(718.0); var hw := 0.0088; var hh := 0.0146; var wall := 0.0018
	var L0 := zb - zp(668.0); var L1 := zb - zp(690.0)
	var path := PackedVector3Array(); var sc: Array = []
	for i in 32:
		var t := TAU * i / 32.0; var L := lerpf(L0, L1, (sin(t) + 1.0) * 0.5)
		path.push_back(Vector3(cos(t) * (hw - wall * 0.5), cy + sin(t) * (hh - wall * 0.5), zb - L * 0.5)); sc.push_back(Vector2(1.0, L / L0))
	k.sweep(path, ArtKit.rrect(wall, L0, 0.0006, 1), sc, Vector3.BACK, true, false, true, 0.0, PackedFloat32Array(), true)   # the hood
	var tip := yp(590.0); var pz := zp(700.0)
	k.rbox(Vector3(0.0022, tip - yp(622.0), 0.0024), Vector3(0, (tip + yp(622.0)) * 0.5, pz), 0.0005, 1)   # the post
	k.paint(Color("ff5a3a"), 0.0, 0.3, M4Art.PLAIN); k.ball(Vector3(0, tip, pz), Vector3(0.0015, 0.0015, 0.0015), 8, 5)
## with an optic on, the hood lies folded flat back on the block (out of the sight's way), the post's dot at its end
static func _fsight_fold(k: ArtKit) -> void:
	k.paint(M4Art.C_STEEL, 0.4, 0.45, M4Art.STEEL)
	k.rbox(Vector3(0.0164, 0.0011, zp(716.0) - zp(670.0)), Vector3(0, yp(641.0) + 0.0001, (zp(670.0) + zp(716.0)) * 0.5), 0.0005, 1)
	k.paint(Color("ff5a3a"), 0.0, 0.3, M4Art.PLAIN); k.ball(Vector3(0, yp(641.0) + 0.0004, zp(711.0)), Vector3(0.0011, 0.0004, 0.0011), 8, 4)

## the cocking tube over the barrel (as the picture's): its round cap out ahead of the block, the ring behind it, the flat
## along its left side with the handle's slot, the knurled handle (forward, the gun ready), the step where it goes into
## the receiver
static func _ctube(k: ArtKit) -> void:
	k.paint(M4Art.C_ALU, 0.19, 0.5, M4Art.ALU, 1)
	var R := TUBE_R; var y := TUBE_Y; var zb := zp(1262.0); var zs := zp(1170.0); var ze := zp(870.0)
	bore(k, zb, [[R, 0.0], [R, zb - zp(1192.0)], [R + 0.0005, zb - zp(1190.0)], [R + 0.0005, zb - zp(1180.0)], [R, zb - zp(1178.0)], [R, zb - zs]], 26, y, 0.0, 0.0, TAU, false)
	bore(k, zs, [[R, 0.0], [R, zs - ze]], 22, y, 0.0, deg_to_rad(204.0), deg_to_rad(156.0) + TAU, false)   # (open along its left: the flat)
	bore(k, ze, [[R, 0.0], [R, ze - zp(782.0)], [R + 0.0006, ze - zp(780.0)], [R + 0.0006, ze - zp(727.0)], [R, ze - zp(725.0)], [R, ze - zp(667.0)],
		[R + 0.0005, ze - zp(666.0)], [R + 0.0005, ze - zp(662.0)], [R - 0.0004, ze - zp(658.5)], [0.0045, ze - zp(657.2)], [0.0, ze - zp(657.0)]], 26, y)
	var cs := cos(deg_to_rad(24.0)); var sn := sin(deg_to_rad(24.0))
	k.paint(M4Art.C_ALU2, 0.19, 0.52, M4Art.ALU, 1)   # the flat, a little in, its ends closed
	k.rbox(Vector3(0.0008, 2.0 * R * sn + 0.0004, zs - ze), Vector3(-R * cs + 0.0003, y, (zs + ze) * 0.5), 0.0002, 1)
	for z: float in [zs, ze]: k.rbox(Vector3(R * (1.0 - cs) + 0.0004, 2.0 * R * sn, 0.0006), Vector3(-R * (1.0 + cs) * 0.5, y, z), 0.0001, 1)
	k.paint(M4Art.C_DARK, 0.2, 0.85, M4Art.PLAIN)   # the handle's slot in it
	k.rbox(Vector3(0.0006, 0.0013, zp(1125.0) - zp(875.0)), Vector3(-R * cs - 0.00005, yp(660.0), (zp(875.0) + zp(1125.0)) * 0.5), 0.0002, 1)
	k.paint(M4Art.C_STEEL, 0.38, 0.45, M4Art.STEEL)   # the handle: its stem out of the slot, the paddle, knurled on its face
	k.at(Vector3(-R * cs + 0.001, yp(660.0), zp(962.0)), Vector3(0, 0, PI / 2.0)); k.cyl(0.0024, 0.0024, 0.0082, 10); k.pop()
	var ph := yp(640.0) - yp(683.0); var pl := zp(992.0) - zp(932.0)
	k.at(Vector3(-R * cs - 0.0088, yp(661.5), zp(962.0)), Vector3(deg_to_rad(10.0), 0, 0))
	k.rbox(Vector3(0.0046, ph, pl), Vector3.ZERO, 0.0021, 2)
	k.paint(M4Art.C_STEEL, 0.3, 0.62, M4Art.STIPPLE); k.rbox(Vector3(0.0006, ph * 0.76, pl * 0.82), Vector3(-0.0024, 0, 0), 0.0013, 1)
	k.pop()

## the four-rail handguard (as the picture's): an eight-sided body, a rail down each side and along its bottom (their
## numbers on the sides), the vents along its upper and lower corners (screws in the round ones), the big slotted screws
## at its front
static func _handguard(k: ArtKit) -> void:
	var z0 := zp(723.0); var z1 := zp(1252.0); var yc := HG_Y; var hx := HG_X; var hy := HG_H; var c := 0.0062
	k.paint(M4Art.C_ALU, 0.19, 0.5, M4Art.ALU, 1)
	var oct := PackedVector2Array([Vector2(hx - c, hy), Vector2(-(hx - c), hy), Vector2(-hx, hy - c), Vector2(-hx, -(hy - c)), Vector2(-(hx - c), -hy), Vector2(hx - c, -hy),
		Vector2(hx, -(hy - c)), Vector2(hx, hy - c)])
	k.at(Vector3(0, yc, (z0 + z1) * 0.5)); k.extrude(oct, z1 - z0, 0.0014, 2); k.pop()
	k.paint(M4Art.C_ALU2, 0.19, 0.5, M4Art.ALU, 1)
	var zs := zp(777.0); var ze := zp(1250.0); var w := 0.0178
	for sx: float in [-1.0, 1.0]:
		k.at(Vector3(sx * (hx + 0.0002), yc, 0), Vector3(0, 0, -PI / 2.0 * sx)); M4Art.rail(k, zs, ze, 0.0016, w, PITCH); k.pop()
	k.at(Vector3(0, yc - hy - 0.0002, 0), Vector3(0, 0, PI)); M4Art.rail(k, zp(768.0), zp(1243.0), 0.0016, w, PITCH); k.pop()
	k.paint(M4Art.C_DARK, 0.1, 0.9, M4Art.PLAIN)
	var vents := [[775.0, 810.0], [845.0, 965.0], [990.0, 1105.0], [1140.0, 1172.0]]
	for cs: Array in [[1.0, 1.0], [-1.0, 1.0], [1.0, -1.0], [-1.0, -1.0]]:
		var sx: float = cs[0]; var sy: float = cs[1]
		var nrm := Vector3(sx, sy, 0).normalized(); var at := Vector3(sx * (hx - c * 0.5), yc + sy * (hy - c * 0.5), 0) + nrm * 0.0004
		for v: Array in vents:
			var wv := 0.0044; var lv := (float(v[1]) - float(v[0])) * S
			k.toward(at + Vector3(0, 0, zp((float(v[0]) + float(v[1])) * 0.5)), -nrm, Vector3(0, 0, -1)); k.extrude(ArtKit.rrect(wv, lv, wv * 0.49, 4), 0.001, 0.0, 0); k.pop()
	k.paint(M4Art.C_STEEL, 0.35, 0.45, M4Art.STEEL)
	for sx: float in [-1.0, 1.0]:
		for v: Array in [vents[0], vents[3]]:   # the screws down in the round vents
			var a := Vector3(sx * (hx - c * 0.5), yc + (hy - c * 0.5), zp((float(v[0]) + float(v[1])) * 0.5))
			k.toward(a, -Vector3(sx, 1.0, 0).normalized(), Vector3(0, 0, -1)); k.push(Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3.ZERO)); k.cyl(0.0016, 0.0016, 0.0004, 10); k.pop(); k.pop()
		var a2 := Vector3(sx * (hx - c * 0.5), yc + (hy - c * 0.5), zp(750.0))   # a small screw on the corner at its front...
		k.toward(a2, -Vector3(sx, 1.0, 0).normalized(), Vector3(0, 0, -1)); k.push(Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3.ZERO)); k.cyl(0.0019, 0.0017, 0.0007, 12); k.pop(); k.pop()
		pin(k, sx, hx + 0.0001, 758.0, 752.0, 0.0038, 0.0012, 18)   # ...the big slotted one under it
		k.paint(M4Art.C_DARK, 0.2, 0.7, M4Art.PLAIN); k.rbox(Vector3(0.0008, 0.0011, 0.0064), Vector3(sx * (hx + 0.0013), yp(758.0), zp(752.0)), 0.0003, 1)
		k.paint(M4Art.C_STEEL, 0.35, 0.45, M4Art.STEEL)
	var tx := hx + 0.006   # (the side rails' teeth tops)
	M4Art.rail_marks(k, zs, ze, Vector3(-tx, yc, 0), Vector3(-1, 0, 0), Vector3.UP, Vector3(0, 0, -1), PITCH)
	M4Art.rail_marks(k, zs, ze, Vector3(tx, yc, 0), Vector3(1, 0, 0), Vector3.UP, Vector3(0, 0, 1), PITCH)

static func _peq_top(k: ArtKit) -> void:   # the tan laser box (M4Art's, a little smaller) on the tube's top, as in the picture
	k.at(Vector3(0, TUBE_Y + TUBE_R - 0.0009, PEQ_Z), Vector3.ZERO, Vector3.ONE * PEQ_K); M4Art._peq(k); k.pop()
static func _peq_left(k: ArtKit) -> void:   # with an optic on, on the left rail: its top to the left
	k.at(Vector3(-(HG_X + 0.006), HG_Y, PEQ_Z), Vector3(0, 0, PI / 2.0), Vector3.ONE * PEQ_K); M4Art._peq(k); k.pop()

## the receiver (as the picture's): pressed from sheet, round over its top, flat down its sides with the long channel along
## each and the dimple of a pin; the end cap at its back (stepped at its front, its top corner cut), the magazine well
## under its front (its back raked) with the takedown pin's housing ahead of it and the catch on its left
static func _receiver(k: ArtKit) -> void:
	k.paint(M4Art.C_ALU, 0.19, 0.48, M4Art.ALU, 1)
	var w := RECV_W; var yb := yp(806.0)
	var sec := func(ww: float, top: float) -> PackedVector2Array:   # its section: the round top, the sides, the bottom's corners rounded
		var s := PackedVector2Array(); var c := top - ww; var r := 0.0016
		for i in 13: var a := PI * i / 12.0; s.push_back(Vector2(cos(a) * ww, c + sin(a) * ww))
		s.push_back(Vector2(-ww, yb + r)); s.push_back(Vector2(-ww + r * 0.3, yb + r * 0.3)); s.push_back(Vector2(-ww + r, yb))
		s.push_back(Vector2(ww - r, yb)); s.push_back(Vector2(ww - r * 0.3, yb + r * 0.3)); s.push_back(Vector2(ww, yb + r))
		return s
	k.sweep(PackedVector3Array([Vector3(0, 0, zp(1866.0)), Vector3(0, 0, zp(1250.0))]), sec.call(w, RECV_TOP), Vector2.ONE, Vector3.UP)
	# the end cap: a little wider, its top corner cut at the back (its section lower there), the step at its front
	k.sweep(PackedVector3Array([Vector3(0, 0, zp(1958.0)), Vector3(0, 0, zp(1942.0)), Vector3(0, 0, zp(1865.0))]), sec.call(w + 0.001, RECV_TOP + 0.0002),
		[Vector2(0.985, 0.905), Vector2.ONE, Vector2.ONE], Vector3.UP)
	side_px(k, [[1825.0, 806.0], [1825.0, 724.0], [1866.0, 690.0], [1870.0, 806.0]], 2.0 * w + 0.002, 0.0016, 1)
	for sx: float in [-1.0, 1.0]:   # the long channel pressed in along each side (dark in its depth, its lips catching the light), the seam under the round top, the pin's dimple
		k.paint(Color("1b1d20"), 0.3, 0.62, M4Art.ALU, 1)
		panel(k, sx, w + 0.0001, yp(754.0), (zp(1378.0) + zp(1825.0)) * 0.5, zp(1825.0) - zp(1378.0), (775.0 - 733.0) * S, 0.0057, 0.0008)
		k.paint(M4Art.C_ALU, 0.19, 0.38, M4Art.ALU, 1)
		for ly: float in [734.0, 774.0]: ridge(k, [[1386.0, ly], [1820.0, ly]], sx * (w + 0.0004), 0.0012, 0.0009)
		ridge(k, [[1378.0, 742.0], [1378.0, 766.0]], sx * (w + 0.0004), 0.0012, 0.0009)
		ridge(k, [[1252.0, 690.0], [1863.0, 690.0]], sx * (w + 0.0001), 0.001, 0.0006)
		k.at(Vector3(sx * (w + 0.0002), yp(755.0), zp(1320.0)), Vector3(0, 0, -PI / 2.0 * sx)); k.torus(0.0029, 0.0005, 14, 4); k.pop()
	k.paint(M4Art.C_ALU, 0.19, 0.5, M4Art.ALU, 1)   # the magazine well, the takedown pin's housing ahead of it
	side_px(k, [[1300.0, 800.0], [1447.0, 800.0], [1447.0, 808.0], [1428.0, 935.0], [1420.0, 946.0], [1306.0, 946.0], [1300.0, 938.0]], 2.0 * w - 0.001, 0.0024, 2)
	side_px(k, [[1293.0, 846.0], [1336.0, 846.0], [1360.0, 866.0], [1360.0, 904.0], [1348.0, 913.0], [1300.0, 913.0], [1293.0, 905.0]], 2.0 * w + 0.0026, 0.0022, 2)
	k.paint(M4Art.C_DARK, 0.2, 0.8, M4Art.PLAIN)
	for sx: float in [-1.0, 1.0]: pin(k, sx, w + 0.0013, 877.0, 1342.0, 0.0027, 0.0004, 14)   # (the pin's hole)
	k.paint(M4Art.C_STEEL, 0.38, 0.45, M4Art.STEEL)
	for q: Array in [[1372.0, 862.0], [1370.0, 913.0]]: pin(k, -1.0, w - 0.0005, float(q[1]), float(q[0]), 0.0016, 0.0008, 10)
	k.paint(M4Art.C_ALU2, 0.19, 0.5, M4Art.ALU, 1)   # the catch on its left: a square button in its frame
	side_px(k, [[1394.0, 860.0], [1432.0, 860.0], [1430.0, 898.0], [1396.0, 898.0]], 0.0016, 0.0005, 1, -(w - 0.0003))
	k.paint(M4Art.C_DARK, 0.2, 0.75, M4Art.PLAIN); panel(k, -1.0, w + 0.0005, yp(879.0), zp(1413.0), zp(1425.0) - zp(1401.0), (893.0 - 866.0) * S, 0.0008, 0.0005)
	k.paint(M4Art.C_ENGR, 0.0, 0.7, M4Art.MARK)   # the maker's stamping over the well
	for i in 16:
		if i != 11: k.rbox(Vector3(0.0004, 0.0016, 0.0013), Vector3(-(w + 0.0001), yp(828.0), zp(1338.0) + i * 0.0021), 0.0001, 1)

## the claw rail over the receiver (as the picture's): its rail, and the two clawed feet that hug the receiver's round top,
## a latch's window in each
static func _rail(k: ArtKit) -> void:
	k.paint(M4Art.C_ALU2, 0.19, 0.5, M4Art.ALU, 1)
	k.at(Vector3(0, RECV_TOP - 0.0002, 0)); M4Art.rail(k, zp(1282.0), zp(1702.0), 0.0014, 0.0178, PITCH); k.pop()
	var yc := RECV_TOP - RECV_W; var r0 := RECV_W; var r1 := RECV_W + 0.0016; var a0 := deg_to_rad(-25.0); var a1 := deg_to_rad(205.0)
	for f: Array in [[1280.0, 1340.0], [1495.0, 1555.0]]:
		var zb := zp(float(f[1])); var L := zb - zp(float(f[0]))
		bore(k, zb, [[r1 - 0.0004, 0.0], [r1, 0.0008], [r1, L - 0.0008], [r1 - 0.0004, L]], 24, yc, 0.0, a0, a1, false)
		for e: float in [0.0, L - 0.0004]: k.at(Vector3(0, yc, zb - e), Vector3(-PI / 2.0, 0, 0)); k.ring_sector(0.0, 0.0, r0, r1 - 0.0004, a0, a1, 0.0, 0.0004, 16, true, true); k.pop()
		k.paint(M4Art.C_DARK, 0.2, 0.8, M4Art.PLAIN)
		for sx: float in [-1.0, 1.0]: panel(k, sx, r1 - 0.0011, yp(661.0), zb - L * 0.5, L * 0.5, (670.0 - 652.0) * S, 0.0008, 0.0012)
		k.paint(M4Art.C_ALU2, 0.19, 0.5, M4Art.ALU, 1)

## the rotary diopter rear sight (as the picture's): its base on the receiver behind the rail with the windage slot, the
## shoulder behind the drum with its window, the knurled drum on its post (its apertures round it, one on the sight line)
static func _rsight(k: ArtKit) -> void:
	k.paint(M4Art.C_ALU2, 0.19, 0.5, M4Art.ALU, 1)
	side_px(k, [[1722.0, 640.0], [1727.0, 626.0], [1842.0, 626.0], [1848.0, 634.0], [1848.0, 650.0], [1722.0, 650.0]], 0.019, 0.0018, 2)   # the base
	side_px(k, [[1780.0, 628.0], [1780.0, 600.0], [1790.0, 588.0], [1826.0, 582.0], [1838.0, 588.0], [1843.0, 600.0], [1843.0, 628.0]], 0.0145, 0.0022, 2)   # the shoulder
	k.paint(M4Art.C_DARK, 0.2, 0.8, M4Art.PLAIN)
	for sx: float in [-1.0, 1.0]: panel(k, sx, 0.0073, yp(619.0), zp(1819.0), (1830.0 - 1808.0) * S, (628.0 - 610.0) * S, 0.0008)
	panel(k, -1.0, 0.0095, yp(644.0), zp(1773.5), (1815.0 - 1732.0) * S, (651.0 - 637.0) * S, 0.0019)   # the windage slot
	k.paint(M4Art.C_STEEL, 0.38, 0.45, M4Art.STEEL)
	var dz := zp(1751.0); var y0 := yp(607.0); var y1 := yp(572.0); var r := 0.0079
	k.at(Vector3(0, yp(627.0), dz)); k.cyl(0.0042, 0.0042, y0 - yp(627.0) + 0.0005, 14); k.pop()   # the post
	k.at(Vector3(0, y0, dz)); k.lathe(PackedVector2Array([Vector2(r - 0.0007, 0.0), Vector2(r, 0.0007), Vector2(r, y1 - y0 - 0.0008), Vector2(r - 0.0011, y1 - y0), Vector2(0.0, y1 - y0)]), 28, 0.0, TAU, true, true); k.pop()
	k.paint(M4Art.C_DARK, 0.2, 0.7, M4Art.PLAIN)
	for i in 30:   # the knurling round the drum (left where its apertures are)
		var a := TAU * (i + 0.5) / 30.0
		if absf(sin(a)) > 0.985 or absf(cos(a)) > 0.985: continue
		k.rbox(Vector3(0.0007, (y1 - y0) * 0.6, 0.0007), Vector3(cos(a) * r, (y0 + y1) * 0.5, dz + sin(a) * r), 0.0002, 1)
	var py := yp(590.0)
	for ap: Array in [[Vector3(0, py, dz + r - 0.0004), Vector3(PI / 2.0, 0, 0), 0.0017], [Vector3(0, py, dz - r + 0.0004), Vector3(-PI / 2.0, 0, 0), 0.0017],
			[Vector3(-r + 0.0004, py, dz), Vector3(0, 0, PI / 2.0), 0.0012], [Vector3(r - 0.0004, py, dz), Vector3(0, 0, -PI / 2.0), 0.0022]]:
		k.at(ap[0], ap[1]); k.cyl(float(ap[2]), float(ap[2]), 0.0006, 12); k.pop()

## the trigger housing (as the picture's): its body under the receiver, the raised rear block, the panel and the ridge
## sweeping down its side, the selector's hub and curved lever with its marks, the pins; the trigger guard and the
## trigger, the magazine's paddle release behind the well
static func _lower(k: ArtKit) -> void:
	k.paint(M4Art.C_ALU, 0.19, 0.5, M4Art.ALU, 1)
	var t := 0.0244; var fx := t * 0.5
	side_px(k, [[1442.0, 804.0], [1938.0, 804.0], [1942.0, 810.0], [1942.0, 862.0], [1934.0, 868.0], [1862.0, 877.0], [1840.0, 881.0], [1832.0, 900.0], [1690.0, 958.0],
		[1688.0, 950.0], [1462.0, 950.0], [1447.0, 942.0], [1440.0, 926.0], [1440.0, 818.0]], t, 0.0024, 2)
	for sx: float in [-1.0, 1.0]:
		side_px(k, [[1762.0, 808.0], [1868.0, 808.0], [1868.0, 864.0], [1858.0, 872.0], [1778.0, 872.0], [1762.0, 858.0]], 0.0012, 0.0004, 1, sx * (fx + 0.0002))   # the rear block
		ridge(k, [[1478.0, 936.0], [1564.0, 882.0], [1650.0, 830.0], [1702.0, 823.0]], sx * (fx + 0.0002))   # the ridges pressed into its side
		ridge(k, [[1478.0, 936.0], [1600.0, 936.0], [1662.0, 934.0], [1690.0, 906.0], [1701.0, 870.0]], sx * (fx + 0.0002))
		k.paint(M4Art.C_ALU2, 0.19, 0.56, M4Art.ALU, 1)
		side_px(k, [[1505.0, 828.0], [1594.0, 828.0], [1520.0, 881.0], [1505.0, 881.0]], 0.0008, 0.0003, 1, sx * (fx + 0.0001))   # the panel, darker
		k.paint(M4Art.C_STEEL, 0.38, 0.45, M4Art.STEEL)
		pin(k, sx, fx, 877.0, 1447.0, 0.0034, 0.0009, 16); pin(k, sx, fx, 930.0, 1450.0, 0.0036, 0.0009, 16)   # its pins
		pin(k, sx, fx, 834.0, 1905.0, 0.0041, 0.0009, 16)   # the one at its back, under the end cap: a ring
		k.paint(M4Art.C_DARK, 0.2, 0.8, M4Art.PLAIN); pin(k, sx, fx + 0.0009, 834.0, 1905.0, 0.0018, 0.0003, 10)
		k.paint(M4Art.C_ALU, 0.19, 0.5, M4Art.ALU, 1)
	k.paint(M4Art.C_STEEL, 0.36, 0.42, M4Art.STEEL)   # the selector on the left: its hub, the lever curving up and back to its thumb pad
	pin(k, -1.0, fx, 877.0, 1662.0, 0.0056, 0.0022, 20)
	var lv := PackedVector3Array()
	for q: Array in [[1662.0, 877.0], [1680.0, 857.0], [1705.0, 840.0], [1736.0, 832.0]]: lv.push_back(Vector3(-(fx + 0.0021), yp(float(q[1])), zp(float(q[0]))))
	k.sweep(ArtKit.spline(Array(lv), 4), ArtKit.rrect(0.0058, 0.002, 0.0009, 2), Vector2.ONE, Vector3.RIGHT)
	k.ball(Vector3(-(fx + 0.0024), yp(831.0), zp(1736.0)), Vector3(0.0021, 0.0042, 0.0046), 10, 6)
	pin(k, -1.0, fx, 872.0, 1712.0, 0.0013, 0.0005, 8)
	k.paint(M4Art.C_MARK, 0.0, 0.6, M4Art.MARK)   # its marks (E, white, above; F, red, below) and the maker's under them
	for q: Array in [[1748.0, 826.0], [1717.0, 935.0]]: k.rbox(Vector3(0.0004, 0.0026, 0.0018), Vector3(-(fx + 0.0001), yp(float(q[1])), zp(float(q[0]))), 0.0001, 1)
	k.paint(M4Art.C_RED, 0.0, 0.5, M4Art.MARK); k.rbox(Vector3(0.0004, 0.0026, 0.0018), Vector3(-(fx + 0.0001), yp(897.0), zp(1762.0)), 0.0001, 1)
	k.paint(M4Art.C_STEEL, 0.4, 0.42, M4Art.STEEL)   # the trigger guard, a bar bent round under the trigger; the trigger
	var g := PackedVector3Array()
	for q: Array in [[1500.0, 946.0], [1501.0, 985.0], [1508.0, 1022.0], [1524.0, 1047.0], [1552.0, 1056.0], [1640.0, 1056.0], [1663.0, 1043.0], [1680.0, 1021.0], [1692.0, 998.0]]:
		g.push_back(Vector3(0, yp(float(q[1])), zp(float(q[0]))))
	k.sweep(ArtKit.spline(Array(g), 4), ArtKit.rrect(0.0034, 0.0086, 0.0013, 2), Vector2.ONE, Vector3.RIGHT)
	var tr := PackedVector3Array()
	for q: Array in [[1612.0, 946.0], [1616.0, 975.0], [1611.0, 1005.0], [1599.0, 1038.0]]: tr.push_back(Vector3(0, yp(float(q[1])), zp(float(q[0]))))
	var tsc: Array = []
	var tpath := ArtKit.spline(Array(tr), 4)
	for i in tpath.size(): var f := float(i) / (tpath.size() - 1); tsc.push_back(Vector2(lerpf(1.0, 0.45, f * f), lerpf(1.0, 0.85, f)))
	k.sweep(tpath, ArtKit.rrect(0.0048, 0.005, 0.0016, 2), tsc, Vector3.RIGHT)
	var mr := PackedVector3Array()   # the magazine's paddle release, hanging behind the well
	for q: Array in [[1437.0, 944.0], [1440.0, 968.0], [1446.0, 990.0], [1452.0, 1002.0]]: mr.push_back(Vector3(0, yp(float(q[1])), zp(float(q[0]))))
	k.sweep(ArtKit.spline(Array(mr), 3), ArtKit.rrect(0.0026, 0.0075, 0.0009, 1), Vector2.ONE, Vector3.RIGHT)

static func _grip(k: ArtKit) -> void:   # the pistol grip (as the picture's): raked back, its front swelling over your fingers, stippled down its sides
	k.paint(M4Art.C_POLY, 0.0, 0.72, M4Art.POLY, 2)
	side_px(k, [[1686.0, 948.0], [1838.0, 888.0], [1862.0, 990.0], [1900.0, 1080.0], [1934.0, 1146.0], [1931.0, 1164.0], [1852.0, 1230.0], [1793.0, 1236.0],
		[1781.0, 1216.0], [1773.0, 1180.0], [1751.0, 1116.0], [1726.0, 1066.0], [1702.0, 1012.0], [1690.0, 990.0]], 0.0272, 0.0065, 3)
	k.paint(M4Art.C_POLY2, 0.0, 0.82, M4Art.STIPPLE, 2)
	for sx: float in [-1.0, 1.0]:
		side_px(k, [[1734.0, 1004.0], [1836.0, 958.0], [1876.0, 1066.0], [1902.0, 1136.0], [1848.0, 1192.0], [1802.0, 1196.0], [1784.0, 1130.0]], 0.0014, 0.0005, 1, sx * 0.0129)

## the curved magazine (as the picture's): bending forward as it goes down, a rib down each side near its front, its floor
## plate square to it (raked, as in the picture)
static func _mag(k: ArtKit) -> void:
	k.paint(M4Art.C_ALU2, 0.17, 0.55, M4Art.ALU, 1, 0.04)
	var path := ArtKit.spline([Vector3(0, yp(905.0), zp(1356.0)), Vector3(0, yp(960.0), zp(1350.0)), Vector3(0, yp(1050.0), zp(1331.0)), Vector3(0, yp(1150.0), zp(1296.0)),
		Vector3(0, yp(1250.0), zp(1258.0)), Vector3(0, yp(1362.0), zp(1218.0))], 4)
	var depth := 0.0276; var w := 0.0228
	var sc: Array = []
	for i in path.size(): sc.push_back(Vector2(lerpf(1.0, 0.955, float(i) / (path.size() - 1)), 1.0))
	k.sweep(path, ArtKit.rrect(depth, w, 0.0036, 3), sc, Vector3.RIGHT)
	k.paint(M4Art.C_ALU, 0.17, 0.5, M4Art.ALU, 1, 0.04)
	for sx: float in [-1.0, 1.0]:   # the rib down each side, near its front
		var rp := PackedVector3Array()
		for i in range(2, path.size() - 2): rp.push_back(path[i] + Vector3(sx * (w * 0.5 + 0.0002), 0, -0.0068))
		k.sweep(rp, ArtKit.rrect(0.0036, 0.0014, 0.0006, 2), Vector2.ONE, Vector3.RIGHT)
	k.paint(M4Art.C_ALU2, 0.17, 0.55, M4Art.ALU, 1, 0.04)
	var end := path[path.size() - 1]; var d := (path[path.size() - 1] - path[path.size() - 2]).normalized()
	k.toward(end + d * 0.0022, d, Vector3.RIGHT); k.extrude(ArtKit.rrect(depth * 0.955 + 0.0036, w + 0.0026, 0.003, 3), 0.0048, 0.0012, 2); k.pop()   # the floor plate

## the fixed skeleton stock (as the picture's): its hinge block on the end cap with the latch's window and the knurled
## release on it, a pressed frame round two openings (the bar rising over the block and back to the butt, the web sunk
## ahead of the front opening, the strut between them, the lower bar raked down to the butt, the back upright; a bead
## round each opening, its corners filled), the butt plate, the sling holes in the back opening's corners
static func _stock(k: ArtKit) -> void:
	k.paint(M4Art.C_ALU, 0.19, 0.5, M4Art.ALU, 1)
	var t := 0.0202
	side_px(k, [[1940.0, 724.0], [2010.0, 724.0], [2015.0, 730.0], [2015.0, 846.0], [2009.0, 852.0], [1946.0, 852.0], [1940.0, 846.0]], 0.0236, 0.003, 2)   # the hinge block
	side_px(k, [[1956.0, 726.0], [1958.0, 668.0], [1966.0, 659.0], [2010.0, 661.0], [2060.0, 686.0], [2112.0, 716.0], [2194.0, 723.0], [2194.0, 762.0], [2112.0, 758.0],
		[2060.0, 754.0], [2030.0, 752.0], [2012.0, 752.0]], t, 0.005, 3)   # the bar up over it
	for pc: Array in [[[2010.0, 726.0], [2046.0, 726.0], [2046.0, 857.0], [2010.0, 857.0]], [[2168.0, 723.0], [2194.0, 723.0], [2194.0, 852.0], [2168.0, 852.0]],
			[[2010.0, 838.0], [2194.0, 838.0], [2194.0, 857.0], [2010.0, 857.0]]]:   # the frame round the web: behind it, ahead of it, under it
		side_px(k, pc, t, 0.0035, 2)
	side_px(k, [[2040.0, 750.0], [2196.0, 750.0], [2196.0, 852.0], [2040.0, 852.0]], 0.0128, 0.003, 2)   # the web, sunk between them
	side_px(k, [[2180.0, 723.0], [2590.0, 725.0], [2597.0, 732.0], [2597.0, 784.0], [2180.0, 784.0]], t, 0.005, 3)   # the top bar
	side_px(k, [[2150.0, 840.0], [2190.0, 842.0], [2560.0, 1013.0], [2597.0, 1028.0], [2597.0, 1078.0], [2588.0, 1078.0], [2110.0, 857.0]], t, 0.005, 3)   # the lower bar
	side_px(k, [[2306.0, 776.0], [2364.0, 776.0], [2364.0, 938.0], [2306.0, 910.0]], t, 0.004, 2)   # the strut
	side_px(k, [[2544.0, 776.0], [2597.0, 776.0], [2597.0, 1040.0], [2544.0, 1016.0]], t, 0.005, 3)   # the back upright
	for f: Array in [[[2192.0, 782.0], [2212.0, 782.0], [2192.0, 802.0]], [[2288.0, 782.0], [2308.0, 782.0], [2308.0, 802.0]], [[2308.0, 878.0], [2308.0, 900.0], [2286.0, 890.0]],
			[[2192.0, 826.0], [2192.0, 846.0], [2210.0, 852.0]], [[2362.0, 782.0], [2388.0, 782.0], [2362.0, 808.0]], [[2506.0, 782.0], [2546.0, 782.0], [2546.0, 822.0]],
			[[2546.0, 980.0], [2546.0, 1018.0], [2510.0, 1002.0]], [[2362.0, 912.0], [2362.0, 940.0], [2388.0, 948.0]]]:   # the openings' corners filled
		side_px(k, f, t, 0.0012, 1)
	k.paint(M4Art.C_ALU, 0.19, 0.42, M4Art.ALU, 1)
	for sx: float in [-1.0, 1.0]:   # the bead round each opening
		rim(k, [[2212.0, 777.0], [2288.0, 777.0], [2313.0, 801.0], [2313.0, 882.0], [2289.0, 895.0], [2206.0, 857.0], [2187.0, 829.0], [2187.0, 801.0]], sx * (t * 0.5 + 0.0002))
		rim(k, [[2388.0, 777.0], [2506.0, 777.0], [2551.0, 821.0], [2551.0, 982.0], [2511.0, 1007.0], [2387.0, 953.0], [2357.0, 913.0], [2357.0, 807.0]], sx * (t * 0.5 + 0.0002))
	k.paint(M4Art.C_ALU, 0.19, 0.5, M4Art.ALU, 1)
	side_px(k, [[2589.0, 723.0], [2614.0, 722.0], [2625.0, 729.0], [2629.0, 745.0], [2627.0, 1040.0], [2630.0, 1064.0], [2625.0, 1076.0], [2589.0, 1078.0]], 0.026, 0.005, 3)   # the butt plate
	for q: Array in [[2530.0, 792.0], [2531.0, 1004.0]]:   # the sling holes in the back opening's corners: their bosses
		k.at(Vector3(t * 0.5 + 0.0008, yp(float(q[1])), zp(float(q[0]))), Vector3(0, 0, PI / 2.0)); k.cyl(0.0047, 0.0047, t + 0.0016, 18); k.pop()
	k.paint(M4Art.C_DARK, 0.2, 0.8, M4Art.PLAIN)
	for q: Array in [[2530.0, 792.0], [2531.0, 1004.0]]: k.at(Vector3(t * 0.5 + 0.0011, yp(float(q[1])), zp(float(q[0]))), Vector3(0, 0, PI / 2.0)); k.cyl(0.0024, 0.0024, t + 0.0022, 12); k.pop()
	for sx: float in [-1.0, 1.0]: panel(k, sx, 0.0118, yp(786.0), zp(1974.0), (1984.0 - 1964.0) * S, (812.0 - 760.0) * S, 0.0022, 0.0008)   # the latch's window
	k.paint(M4Art.C_STEEL, 0.36, 0.5, M4Art.STEEL)   # the release on the frame behind the block, knurled
	side_px(k, [[1998.0, 748.0], [2012.0, 745.0], [2030.0, 760.0], [2041.0, 785.0], [2039.0, 810.0], [2027.0, 827.0], [2012.0, 826.0], [2020.0, 808.0], [2022.0, 785.0], [2014.0, 764.0]], 0.0238, 0.0018, 2)
	k.paint(M4Art.C_DARK, 0.2, 0.75, M4Art.PLAIN)
	for sx: float in [-1.0, 1.0]:
		for i in 9:
			var a := lerpf(-0.95, 0.95, i / 8.0); var cy := yp(786.0) - sin(a) * 0.0102; var cz := zp(2010.0) + cos(a) * 0.0068
			k.rbox(Vector3(0.0006, 0.0011, 0.0036), Vector3(sx * 0.0120, cy, cz), 0.0002, 1)
	k.paint(M4Art.C_ENGR, 0.0, 0.7, M4Art.MARK)   # the maker's mark on the web
	for e: Array in [[2148.0, 798.0, 2164.0, 798.0], [2148.0, 810.0, 2164.0, 810.0], [2148.0, 798.0, 2164.0, 810.0]]:
		for sx: float in [-1.0, 1.0]: k.strip_line(Vector3(sx * 0.0066, yp(float(e[1])), zp(float(e[0]))), Vector3(sx * 0.0066, yp(float(e[3])), zp(float(e[2]))), 0.0006, Vector3(sx, 0, 0))

# ---------------- its parts (the customisation's) ----------------
## the red dot (as the picture's micro sight): its body round the tube you look down, flat at its sides and foot and rising
## along its top to the turret's housing, the objective's ring in front (two grooves round it) and the eyepiece's behind,
## the knurled turret on top, the battery's cap on the right, the maker's words on its left; its mount on the rail (as
## tall as the eye line asks). ys: the eye line (the tube's middle)
const DOT_HOLE := 0.0116                      # the tube you look down
const DOT_LENS_Z := (1366.0 - 524.0) * S - 0.26   # its lens, in the objective's ring
static func dot(k: ArtKit, ys: float) -> void:
	var rel := func(py: float) -> float: return ys + (539.0 - py) * S   # (the picture's heights about its tube's middle, y 539)
	var R := 0.0142; var hole := DOT_HOLE; var zf := zp(1398.0); var zr := zp(1583.0); var L := zr - zf
	_dot_mount(k, ys - R - 0.0016)
	k.paint(M4Art.C_ALU, 0.19, 0.48, M4Art.ALU)
	bore(k, zr, [[hole, 0.0], [R - 0.0012, 0.0], [R, 0.0012], [R, L - 0.0012], [R - 0.0012, L], [hole, L]], 30, ys, 0.0, 0.0, TAU, false)   # the body's tube
	RaceArt.side(k, [Vector2(zp(1402.0), ys + 0.0123), Vector2(zp(1402.0), rel.call(490.0)), Vector2(zp(1410.0), rel.call(485.0)), Vector2(zp(1517.0), rel.call(473.0)),
		Vector2(zp(1566.0), rel.call(472.0)), Vector2(zp(1578.0), rel.call(477.0)), Vector2(zp(1580.0), rel.call(490.0)), Vector2(zp(1580.0), ys + 0.0123)], 0.026, 0.0035, 2)   # its top
	for sx: float in [-1.0, 1.0]: k.rbox(Vector3(0.003, 0.0236, L - 0.003), Vector3(sx * 0.0137, ys + 0.001, (zf + zr) * 0.5), 0.0012, 2)   # its flat sides
	k.rbox(Vector3(0.0236, 0.003, L - 0.004), Vector3(0, ys - R - 0.0004, (zf + zr) * 0.5), 0.0012, 1)   # its foot on the mount
	var Rr := 0.0132
	var lf := zf - zp(1360.0)
	bore(k, zf + 0.0006, [[Rr - 0.0005, 0.0], [Rr, 0.0006], [Rr, 0.0032], [Rr - 0.0007, 0.0036], [Rr - 0.0007, 0.0044], [Rr, 0.0048], [Rr, lf + 0.0006 - 0.0012], [Rr - 0.0008, lf + 0.0006],
		[hole, lf + 0.0006]], 30, ys, 0.0, 0.0, TAU, false)   # the objective's ring
	var lr := zp(1607.0) - zr
	bore(k, zp(1607.0), [[hole, 0.0], [Rr - 0.0008, 0.0], [Rr, 0.0012], [Rr, lr + 0.0006]], 30, ys, 0.0, 0.0, TAU, false)   # the eyepiece's
	k.paint(M4Art.C_DARK, 0.2, 0.7, M4Art.PLAIN)
	bore(k, zp(1607.0), [[hole, zp(1607.0) - zp(1360.0)], [hole, 0.0]], 30, ys, 0.0, 0.0, TAU, false)   # (inside: what you see down it, round the lens)
	k.paint(M4Art.C_ALU2, 0.19, 0.5, M4Art.ALU)   # the turret, knurled, its cap with the slot
	var tz := zp(1541.0); var ty: float = rel.call(474.0); var tt: float = rel.call(460.0)
	k.at(Vector3(0, ty - 0.0006, tz)); k.cyl(0.0057, 0.0057, tt - ty + 0.0006, 24); k.pop()
	k.at(Vector3(0, tt, tz)); k.lathe(PackedVector2Array([Vector2(0.0057, 0.0), Vector2(0.0054, 0.0011), Vector2(0.0044, 0.0016), Vector2(0.0, 0.0017)]), 24, 0.0, TAU, true, true); k.pop()
	var bz := zp(1462.0); var bx := 0.0152   # the battery's cap on the right
	k.at(Vector3(bx - 0.0004, ys, bz), Vector3(0, 0, -PI / 2.0)); k.cyl(0.0116, 0.0116, 0.0066, 30); k.pop()
	k.at(Vector3(bx + 0.0062, ys, bz), Vector3(0, 0, -PI / 2.0)); k.cyl(0.0112, 0.0098, 0.0012, 30); k.pop()
	k.paint(M4Art.C_DARK, 0.2, 0.7, M4Art.PLAIN)
	for i in 24:
		var a := TAU * i / 24.0
		k.rbox(Vector3(0.0007, (tt - ty) * 0.7, 0.0007), Vector3(cos(a) * 0.0057, (ty + tt) * 0.5, tz + sin(a) * 0.0057), 0.0002, 1)   # (round the turret: along it)
	for i in 30: var a := TAU * i / 30.0; k.rbox(Vector3(0.0046, 0.0007, 0.0007), Vector3(bx + 0.0029, ys + cos(a) * 0.0116, bz + sin(a) * 0.0116), 0.0002, 1)
	k.rbox(Vector3(0.0062, 0.0006, 0.0011), Vector3(0, tt + 0.0016, tz), 0.0002, 1)
	k.paint(M4Art.C_ENGR, 0.0, 0.7, M4Art.MARK)
	for i in 17:
		if i != 4 and i != 9: k.rbox(Vector3(0.0004, 0.0016, 0.0014), Vector3(-0.0153, rel.call(565.0), zp(1436.0) + i * 0.002), 0.0001, 1)
## its mount (as the picture's): a clamp on the rail, its foot narrowing down to the jaws, the cross bolt through it; up to
## `top`, cut through to lighten it when the eye line asks it tall
static func _dot_mount(k: ArtKit, top: float) -> void:
	var y0 := RAIL_TOP; var zc := zp(1490.0)
	k.paint(M4Art.C_ALU2, 0.19, 0.5, M4Art.ALU)
	RaceArt.side(k, [Vector2(zp(1410.0), top + 0.0008), Vector2(zp(1570.0), top + 0.0008), Vector2(zp(1553.0), y0 - 0.0004), Vector2(zp(1427.0), y0 - 0.0004)], 0.0252, 0.002, 2)
	if top - y0 > 0.014: M4Art._windows(k, y0 + 0.004, top - 0.004, zp(1438.0), zp(1542.0), 0.0127)
	for sx: float in [-1.0, 1.0]: k.rbox(Vector3(0.004, 0.0085, zp(1552.0) - zp(1428.0)), Vector3(sx * 0.0128, y0 - 0.0026, zc), 0.0008, 1)   # its jaws round the rail
	k.paint(M4Art.C_STEEL, 0.35, 0.45, M4Art.STEEL)
	k.at(Vector3(-0.0147, y0 - 0.0018, zc), Vector3(0, 0, PI / 2.0)); k.cyl(0.0036, 0.0036, 0.0024, 6, true, false); k.pop()   # the cross bolt's head (six flats)...
	k.at(Vector3(0.0147, y0 - 0.0018, zc), Vector3(0, 0, -PI / 2.0)); k.cyl(0.0031, 0.0031, 0.0022, 14); k.pop()   # ...its nut
	k.paint(M4Art.C_DARK, 0.2, 0.7, M4Art.PLAIN); k.at(Vector3(-0.0172, y0 - 0.0018, zc), Vector3(0, 0, PI / 2.0)); k.cyl(0.0015, 0.0015, 0.0004, 6); k.pop()

# the muzzle parts, in the hider's place (on the barrel's end): each ends where the game puts its flash (GunModels.MOUNT_GEO's 0.11 for the can)
static func sup(k: ArtKit) -> void:   # the suppressor: a fat can, ending at -0.37
	var zb := zp(645.0) + 0.004; var L := zb - (-0.37)
	bore(k, zb, [[0.0074, 0.0], [0.016, 0.006], [0.0168, 0.012], [0.0168, L - 0.008], [0.0162, L - 0.003], [0.0118, L], [0.005, L]], 32)
static func sup_rings(k: ArtKit) -> void:   # its knurled bands
	var zb := zp(645.0) + 0.004
	for d: float in [0.014, 0.02, 0.124, 0.13]: bore(k, zb - d, [[0.0171, 0.0], [0.0171, 0.003]], 32, BORE, 0.0, 0.0, TAU, false)
static func comp(k: ArtKit) -> void:   # the muzzle brake: ports cut in its sides, ending at -0.30
	var zb := zp(645.0) + 0.003; var L := zb - (-0.30)
	bore(k, zb, [[0.0074, 0.0], [0.0098, 0.004], [0.0098, L - 0.004], [0.0086, L], [0.004, L]], 24)
static func comp_ports(k: ArtKit) -> void:
	var zb := zp(645.0) + 0.003
	for i in 3:
		for sx: float in [-1.0, 1.0]: k.rbox(Vector3(0.0026, 0.0082, 0.0064), Vector3(sx * 0.0093, BORE, zb - 0.017 - i * 0.0118), 0.0008, 1)
static func hider3(k: ArtKit) -> void:   # the three-prong flash hider, ending at -0.31
	var zb := zp(645.0) + 0.003; var L := zb - (-0.31)
	bore(k, zb, [[0.0074, 0.0], [0.009, 0.003], [0.009, 0.02]], 24)
	for i in 3:
		var a := TAU * i / 3.0 + PI * 0.5
		var pz0 := zb - 0.019; var pz1 := zb - L
		k.toward(Vector3(cos(a) * 0.0071, BORE + sin(a) * 0.0071, (pz0 + pz1) * 0.5), Vector3(0, 0, -1), Vector3(cos(a), sin(a), 0))
		k.extrude(PackedVector2Array([Vector2(-0.0031, -0.0016), Vector2(0.0031, -0.0016), Vector2(0.0021, 0.0022), Vector2(-0.0021, 0.0022)]), pz0 - pz1, 0.0005, 1)
		k.pop()
