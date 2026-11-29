class_name SniperArt
extends RefCounted
## The sniper rifle (L-308) as the reference pictures show it: a bolt-action rifle of the AWM's kind with a three-port
## muzzle brake and its lock nut, the barrel floating in the olive chassis stock's channel, the round action with its port
## (the bolt's spiral flutes seen through it), the bolt handle and its ball, the rail, two rings and a long scope (its
## objective bell, the turrets for elevation, windage and focus, the power ring with its throw lever, the eyepiece), the
## thumbhole stock (its fore-end with the long groove and the pocket, the screws, the bipod stud, the trigger guard moulded
## in, the band, the thumbhole, the black cheek piece, the length-of-pull spacer, the rubber butt pad and the foot under
## it), the box magazine. Its parts go on as the customisation's (the muzzle parts its own, the grips and the laser
## M4Art's on a short rail under the fore-end). After each shot the bolt works, as the first picture shows it
## (GunModels.bolt): your hand on its ball, the handle up, the bolt back with the empty case thrown out of the port,
## forward and down, your hand back on the grip.
## Measured from the side view (2752 x 1536: the muzzle's tip at x 104, the butt at x 2652, the bore at y 647), at the
## length the game's sniper rifle has always had (the muzzle at -0.70 m, the butt at +0.42 m). The two pictures disagree
## on which side the bolt is: the side picture's (yours, the left) is kept, so you see it work.
## Drawn in M4Art's make: its shader and materials (the customisation's paint on the action and, darker, on the stock).

const S := 1.12 / 2548.0
const BORE := 0.006
## the side view's pixels as the gun's own metres: x along the gun (z, + back toward you), y up
static func zp(px: float) -> float: return (px - 104.0) * S - 0.7
static func yp(py: float) -> float: return (647.0 - py) * S + BORE

const RECV_R := 35.0 * S                        # the action's round
const BOLT_R := 24.0 * S                        # the bolt's
const RAIL_TOP := (647.0 - 597.0) * S + BORE    # the rail's teeth
const SCOPE_Y := (647.0 - 537.0) * S + BORE     # the scope's axis, its tube's round, the rings'
const SCOPE_R := 29.0 * S
const RING_R := 34.0 * S
const RING_Z := [(1598.5 - 104.0) * S - 0.7, (1801.0 - 104.0) * S - 0.7]
const STOCK_W := 0.021                          # the stock's half width (the top picture's)
const FORE_Y := (647.0 - 751.0) * S + BORE      # the fore-end's underside
const UNDER_Z := -0.196                         # the grips and the laser: on a short rail just behind the bipod stud...
const UNDER_TEETH := FORE_Y - 0.0013 - 0.0058   # ...its teeth
const MZ_Z := (281.0 - 104.0) * S - 0.7 + 0.001 # the muzzle parts' back, over the barrel's end (the brake and its nut off)
const KNOB := Vector3(-0.0368, (647.0 - 722.0) * S + BORE, (1897.0 - 104.0) * S - 0.7)   # the bolt's ball (closed)
const PORT := Vector3(-0.011, BORE + 0.006, (1690.0 - 104.0) * S - 0.7)   # where the empty case comes out
const BOLT_BACK := 0.085                        # how far the bolt comes back, and how far its handle lifts
const BOLT_LIFT := 1.3
const EJECT_T := 0.30                           # the case thrown out as the bolt nears the back (seconds after the shot)
const C_OLIVE := Color("545c46"); const C_OLIVE2 := Color("373c2f"); const C_LIP := Color("6a7352"); const C_SCOPE := Color("2b2d30"); const C_BRASS := Color("b8803e")
const C_BOLT := Color("6b6e73")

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
## a pin's or a screw's head on a side face (sx), r round, standing h out
static func pin(k: ArtKit, sx: float, x: float, py: float, px: float, r: float, h := 0.0008, n := 14) -> void:
	k.at(Vector3(sx * x, yp(py), zp(px)), Vector3(0, 0, -PI / 2.0 * sx)); k.cyl(r, r * 0.92, h, n); k.pop()
## a stock screw (as the picture's): its counterbore, the round head in it, the socket
static func screw(k: ArtKit, sx: float, x: float, py: float, px: float) -> void:
	k.paint(C_OLIVE2, 0.0, 0.7, M4Art.POLY, 2); pin(k, sx, x - 0.0002, py, px, 0.0056, 0.0005, 18)
	k.paint(M4Art.C_STEEL, 0.45, 0.4, M4Art.STEEL); pin(k, sx, x, py, px, 0.0042, 0.0009, 16)
	k.paint(M4Art.C_DARK, 0.2, 0.8, M4Art.PLAIN); pin(k, sx, x + 0.0008, py, px, 0.0016, 0.0003, 6)

## each piece of the body: [name, role, maker]. role: "" always shown; "muzzle" the brake, off when a muzzle part takes its
## place; "bolt" the bolt and its handle (they turn and slide when it works); "slide" its sleeve (it slides, not turning)
static func pieces() -> Array:
	return [["brake", "muzzle", _brake], ["barrel", "", _barrel], ["action", "", _action], ["bolt", "bolt", _bolt], ["sleeve", "slide", _sleeve],
		["rail", "", _rail], ["rings", "", _rings], ["scope", "", _scope], ["stock", "", _stock], ["cheek", "", _cheek], ["pad", "", _pad],
		["mag", "", _mag], ["trigger", "", _trigger]]

## the three-port brake (as the picture's): its body, the ports cut through its sides and its top, the groove behind them,
## its mouth; the lock nut's six flats behind it
static func _brake(k: ArtKit) -> void:
	k.paint(M4Art.C_STEEL, 0.48, 0.38, M4Art.STEEL)
	var zn := zp(281.0)
	bore(k, zn, [[0.0112, 0.0], [0.0137, 0.0012], [0.0137, zn - zp(252.0)], [0.0122, zn - zp(250.0)]], 6, BORE, 0.0, PI / 6.0, PI / 6.0 + TAU, false, false)   # the lock nut
	var R := 0.0125; var ri := 0.0098
	var ring := func(z_back: float, z_front: float) -> void:   # a solid stretch between the ports, its faces into them
		bore(k, z_back, [[ri, 0.0], [R, 0.0], [R, z_back - z_front], [ri, z_back - z_front]], 28, BORE, 0.0, 0.0, TAU, false)
	bore(k, zp(250.0), [[0.0118, 0.0], [0.0118, zp(250.0) - zp(240.0)], [R, zp(250.0) - zp(238.0)], [R, zp(250.0) - zp(232.0)], [0.0119, zp(250.0) - zp(230.0)],
		[0.0119, zp(250.0) - zp(226.0)], [R, zp(250.0) - zp(224.0)], [R, zp(250.0) - zp(207.0)], [ri, zp(250.0) - zp(207.0)]], 28, BORE, 0.0, 0.0, TAU, false)   # its back, the groove
	ring.call(zp(172.0), zp(162.0)); ring.call(zp(140.0), zp(132.0))
	for pz: Array in [[207.0, 172.0], [162.0, 140.0], [132.0, 110.0]]:   # the bars between the ports (right, top, left) and the solid bottom; a rim round each port
		var zb := zp(float(pz[0])); var zf := zp(float(pz[1])); var L := zb - zf
		for ab: Array in [[48.0, 65.0], [115.0, 132.0], [228.0, 312.0]]: bore(k, zb, [[R, 0.0], [R, L]], 6, BORE, 0.0, deg_to_rad(float(ab[0])), deg_to_rad(float(ab[1])), false)
		for gp: Array in [[-48.0, 48.0], [65.0, 115.0], [132.0, 228.0]]: _port_rim(k, R + 0.0003, deg_to_rad(float(gp[0])), deg_to_rad(float(gp[1])), zf, zb)
	var zm := zp(110.0)   # the mouth: its ring, the edge rounded
	bore(k, zm, [[ri, 0.0], [R, 0.0], [R, zm - zp(107.0)], [0.012, zm - zp(105.0)], [0.0105, zm - zp(104.2)], [0.0058, zm - zp(104.0)]], 28, BORE, 0.0, 0.0, TAU, false)
	k.paint(M4Art.C_DARK, 0.2, 0.9, M4Art.PLAIN)
	bore(k, zp(240.0), [[ri - 0.0003, 0.0], [ri - 0.0003, zp(240.0) - zp(106.0)]], 20, BORE, 0.0, 0.0, TAU, false)   # its inside, seen through the ports
	bore(k, zp(104.0) + 0.003, [[0.0058, 0.0], [0.0, 0.0]], 16, BORE, 0.0, 0.0, TAU, false)   # the bore, a little way in

## a port's rim on the brake's round (radius r): a rounded window between angles a0..a1 and z0..z1, a bead standing off it
static func _port_rim(k: ArtKit, r: float, a0: float, a1: float, z0: float, z1: float) -> void:
	var u0 := a0 * r; var u1 := a1 * r; var c := minf(0.0026, minf(u1 - u0, z1 - z0) * 0.45)
	var path := PackedVector3Array()
	for corner: Array in [[u1 - c, z1 - c, 0.0], [u0 + c, z1 - c, 0.5], [u0 + c, z0 + c, 1.0], [u1 - c, z0 + c, 1.5]]:   # (round its four corners, in the round's own length and the gun's)
		for j in 5:
			var t := PI * (float(corner[2]) + 0.5 * j / 4.0)
			var u: float = float(corner[0]) + cos(t) * c; var z: float = float(corner[1]) + sin(t) * c
			path.push_back(Vector3(cos(u / r) * r, BORE + sin(u / r) * r, z))
	k.sweep(path, ArtKit.circle(6, 0.0006), Vector2.ONE, Vector3.UP, true, false, true, 0.0, PackedFloat32Array(), true)

static func _barrel(k: ArtKit) -> void:   # the barrel, tapering from the action to the brake, its thread under the brake
	k.paint(M4Art.C_STEEL, 0.52, 0.32, M4Art.STEEL)
	var zb := zp(1460.0)
	bore(k, zb, [[0.0114, 0.0], [0.0112, zb - zp(1300.0)], [0.0105, zb - zp(800.0)], [0.0099, zb - zp(320.0)], [0.0099, zb - zp(281.0)]], 30, BORE, 0.0, 0.0, TAU, false)
	bore(k, zp(281.0), [[0.0099, 0.0], [0.0086, 0.0], [0.0086, zp(281.0) - zp(200.0)], [0.0, zp(281.0) - zp(200.0)]], 16, BORE)   # (the thread)

## the round action (as the picture's): the ring the barrel screws into, its body with the port on your side (the bolt seen
## through it, dark round it), the maker's words on its front
static func _action(k: ArtKit) -> void:
	k.paint(M4Art.C_STEEL, 0.5, 0.36, M4Art.STEEL, 1)
	var R := RECV_R; var zf := zp(1485.0); var zr := zp(1910.0); var p0 := zp(1607.0); var p1 := zp(1765.0)
	var a0 := deg_to_rad(121.0); var a1 := deg_to_rad(197.0)
	var zg := zp(1488.0)
	bore(k, zg, [[0.0114, 0.0], [0.0142, 0.0008], [0.0142, zg - zp(1472.0)], [0.0135, zg - zp(1470.0)], [0.0135, zg - zp(1466.0)], [0.0142, zg - zp(1464.0)],
		[0.0142, zg - zp(1457.0)], [0.0115, zg - zp(1455.0)]], 30, BORE, 0.0, 0.0, TAU, false)   # the ring, its groove
	bore(k, zr, [[R - 0.0012, 0.0], [R, 0.0012], [R, zr - p1]], 34, BORE, 0.0, 0.0, TAU, false)
	bore(k, p1, [[R, 0.0], [R, p1 - p0]], 26, BORE, 0.0, a1, a0 + TAU, false)   # (the port, open on your side)
	bore(k, p0, [[R, 0.0], [R, p0 - zf - 0.0012], [R - 0.0012, p0 - zf]], 34, BORE, 0.0, 0.0, TAU, false)
	for e: Array in [[p1, false], [p0 + 0.0004, true]]:   # the port's two ends
		k.at(Vector3(0, BORE, float(e[0])), Vector3(-PI / 2.0, 0, 0)); k.ring_sector(0.0, 0.0, BOLT_R + 0.0003, R, a0, a1, 0.0, 0.0004, 10, false, true); k.pop()
	k.paint(M4Art.C_DARK, 0.2, 0.85, M4Art.PLAIN)
	bore(k, p1, [[R - 0.0007, p1 - p0], [R - 0.0007, 0.0]], 22, BORE, 0.0, a0 - 0.2, a1 + 0.2, false)   # its inside, seen round the bolt
	k.paint(M4Art.C_ENGR, 0.0, 0.7, M4Art.MARK)   # the maker's words on its front, your side
	for row: Array in [[1506.0, 647.0, 8], [1508.0, 655.0, 7]]:
		for i in int(row[2]): k.rbox(Vector3(0.0004, 0.0014, 0.0012), Vector3(-(R - 0.0007), yp(float(row[1])), zp(float(row[0])) + i * 0.0018), 0.0001, 1)

## the bolt (as the picture's): its body with four spiral flutes (seen through the port), the handle out of its back on your
## side, curving down to its ball
static func _bolt(k: ArtKit) -> void:
	k.paint(C_BOLT, 0.72, 0.22, M4Art.STEEL)
	var r := BOLT_R; var zb := zp(1912.0); var zf := zp(1600.0)
	bore(k, zb, [[r, 0.0], [r, zb - zf - 0.0012], [r - 0.0012, zb - zf]], 28, BORE, 0.0, 0.0, TAU, false)
	k.paint(Color("202124"), 0.4, 0.5, M4Art.STEEL)
	for f in 4:   # the flutes: short dark cuts along a spiral, each set into the round
		var n := 30
		for i in n:
			var t0 := float(i) / n; var t1 := float(i + 1) / n
			var q0 := _flute(f, t0, r); var q1 := _flute(f, t1, r); var mid := (q0 + q1) * 0.5; var nrm := Vector3(mid.x, mid.y - BORE, 0).normalized()
			k.toward(mid, (q1 - q0).normalized(), nrm); k.rbox(Vector3(0.0034, 0.0012, (q1 - q0).length() + 0.0004), Vector3.ZERO, 0.0004, 1); k.pop()
	k.paint(C_BOLT, 0.72, 0.24, M4Art.STEEL)   # the handle's root on the bolt, its stem down to the ball
	var root := Vector3(-0.0075, BORE + 0.0068, zp(1872.0))
	k.toward(root, Vector3(0, 0, -1), Vector3(-0.6, 0.8, 0)); k.rbox(Vector3(0.0105, 0.0066, (1890.0 - 1855.0) * S), Vector3.ZERO, 0.0024, 2); k.pop()
	var stem := ArtKit.spline([root, Vector3(-0.0172, yp(652.0), zp(1874.0)), Vector3(-0.0262, yp(684.0), zp(1881.0)), Vector3(-0.0330, yp(707.0), zp(1890.0)), KNOB], 5)
	var rs: Array = []
	for i in stem.size(): rs.push_back(lerpf(0.0052, 0.0034, float(i) / (stem.size() - 1)))
	k.tube(stem, rs, 14, true, Vector3.BACK)
	k.ball(KNOB, Vector3.ONE * (23.0 * S), 18, 12)
static func _flute(f: int, t: float, r: float) -> Vector3:   # (a flute's spiral: 1.1 turns from x 1885 to 1615)
	var a := TAU * f / 4.0 + t * TAU * 1.1 + 0.6
	return Vector3(cos(a) * (r - 0.0002), BORE + sin(a) * (r - 0.0002), lerpf(zp(1885.0), zp(1615.0), t))

static func _sleeve(k: ArtKit) -> void:   # the bolt's sleeve behind the action (it goes back with the bolt, not turning), the cocking piece's tail
	k.paint(M4Art.C_STEEL, 0.5, 0.36, M4Art.STEEL, 1)
	var zb := zp(1952.0)
	bore(k, zb, [[0.0, 0.0], [0.0062, 0.0], [0.0068, 0.0008], [0.0068, zb - zp(1945.0)], [0.0098, zb - zp(1943.0)], [0.0101, zb - zp(1931.0)], [0.0112, zb - zp(1929.0)],
		[0.0112, zb - zp(1909.0)]], 26, BORE)
	k.paint(Color("8c2a1c"), 0.0, 0.5, M4Art.PLAIN); k.rbox(Vector3(0.002, 0.0016, 0.0014), Vector3(-0.0059, BORE + 0.002, zb - 0.0008), 0.0003, 1)   # its red cocked mark

static func _rail(k: ArtKit) -> void:   # the rail along the action's top, its foot shaped to the round
	k.paint(M4Art.C_ALU2, 0.24, 0.45, M4Art.ALU, 1)
	var top := BORE + RECV_R; var z0 := zp(1485.0); var z1 := zp(1885.0)
	k.rbox(Vector3(0.0172, 0.0042, z1 - z0), Vector3(0, top - 0.0014, (z0 + z1) * 0.5), 0.0012, 1)
	k.at(Vector3(0, top - 0.0004, 0)); M4Art.rail(k, z0, z1, RAIL_TOP - 0.0042 - top + 0.0004, 0.0212); k.pop()

## the two rings: each its base clamped on the rail (the cross bolt through it, its nut on your side), the ring round the
## tube with the cap's four screws
static func _rings(k: ArtKit) -> void:
	var w := 43.0 * S; var yb := SCOPE_Y - SCOPE_R
	for zc: float in RING_Z:
		k.paint(M4Art.C_ALU2, 0.22, 0.46, M4Art.ALU)
		bore(k, zc + w * 0.5, [[SCOPE_R, 0.0], [RING_R, 0.0007], [RING_R, w - 0.0007], [SCOPE_R, w]], 30, SCOPE_Y, 0.0, 0.0, TAU, false)   # the ring
		k.rbox(Vector3(0.0176, yb - RAIL_TOP + 0.006, w * 0.92), Vector3(0, (yb + RAIL_TOP) * 0.5 + 0.0012, zc), 0.0016, 2)   # its base, up to under the tube
		for sx: float in [-1.0, 1.0]:
			k.rbox(Vector3(0.0036, 0.0094, w * 0.92), Vector3(sx * 0.0112, RAIL_TOP - 0.0026, zc), 0.0009, 1)   # its jaws round the rail
			k.rbox(Vector3(0.0046, 0.0062, w * 0.86), Vector3(sx * (RING_R - 0.0011), SCOPE_Y + 0.0074, zc), 0.0012, 1)   # the cap's ears...
			k.paint(M4Art.C_STEEL, 0.4, 0.4, M4Art.STEEL)
			for dz: float in [-0.0044, 0.0044]:   # ...their screws
				k.at(Vector3(sx * (RING_R + 0.0011), SCOPE_Y + 0.0074, zc + dz), Vector3(0, 0, -PI / 2.0 * sx)); k.cyl(0.0017, 0.0016, 0.0007, 10); k.pop()
			k.paint(M4Art.C_ALU2, 0.22, 0.46, M4Art.ALU)
		k.paint(M4Art.C_STEEL, 0.4, 0.42, M4Art.STEEL)   # the cross bolt's nut (six flats) on your side, its end on the other
		k.at(Vector3(-0.0088, yp(590.0), zc), Vector3(0, 0, PI / 2.0)); k.cyl(0.0034, 0.0034, 0.0026, 6, true, false); k.pop()
		k.at(Vector3(0.0088, yp(590.0), zc), Vector3(0, 0, -PI / 2.0)); k.cyl(0.0026, 0.0026, 0.0014, 12); k.pop()

## the scope (as the picture's): the eyepiece with its rings, the power ring knurled with its throw lever, the tube, the
## turret's saddle with the elevation turret on top (its marks), windage to the right and the focus knob on your side,
## the long taper to the objective's bell; its lenses at both ends
static func _scope(k: ArtKit) -> void:
	k.paint(C_SCOPE, 0.25, 0.42, M4Art.ALU)
	var y := SCOPE_Y; var zb := zp(2040.0)
	var prof := [[38.0, 2040.0], [44.0, 2039.0], [45.0, 2034.0], [43.0, 2032.0], [43.0, 2024.0], [45.0, 2022.0], [45.0, 2002.0], [44.5, 1960.0], [41.5, 1922.0], [40.0, 1916.0],
		[46.0, 1914.0], [47.0, 1910.0], [47.0, 1855.0], [44.0, 1852.0], [31.0, 1848.0], [29.0, 1844.0], [29.0, 1744.0], [33.0, 1742.0], [37.0, 1738.0], [37.0, 1652.0],
		[33.0, 1648.0], [29.0, 1646.0], [29.0, 1552.0], [31.0, 1530.0], [36.0, 1500.0], [45.0, 1450.0], [53.0, 1410.0], [58.0, 1385.0], [59.0, 1378.0], [59.0, 1296.0],
		[60.0, 1293.0], [60.0, 1288.0], [58.5, 1285.0], [53.0, 1285.0]]
	var pts: Array = []
	for q: Array in prof: pts.push_back([float(q[0]) * S, zb - zp(float(q[1]))])
	bore(k, zb, pts, 36, y, 0.0, 0.0, TAU, false)
	k.paint(M4Art.C_DARK, 0.2, 0.7, M4Art.PLAIN)   # the knurling round the power ring
	for i in 40:
		var a := TAU * i / 40.0
		k.rbox(Vector3(0.0009, 0.0009, zp(1905.0) - zp(1862.0)), Vector3(cos(a) * (47.0 * S), y + sin(a) * (47.0 * S), (zp(1862.0) + zp(1905.0)) * 0.5), 0.0002, 1)
	k.paint(C_SCOPE, 0.25, 0.42, M4Art.ALU)
	k.rbox(Vector3(0.0058, 0.0066, zp(1902.0) - zp(1874.0)), Vector3(-((47.0 * S) + 0.0022), y + 0.0024, (zp(1874.0) + zp(1902.0)) * 0.5), 0.0016, 2)   # its throw lever
	# the turrets: elevation on top (its base, the knurled cap, the top), windage to the right, the focus knob on your side
	var tz := zp(1693.5); var st := y + (37.0 * S) - 0.0012; var tr := (36.5 * S)
	k.at(Vector3(0, st, tz)); k.lathe(PackedVector2Array([Vector2((34.0 * S), 0.0), Vector2((34.0 * S), 0.0048), Vector2(tr, 0.0052), Vector2(tr, 0.0172), Vector2(tr - 0.0014, 0.0186),
		Vector2(tr - 0.003, 0.0192), Vector2(0.0, 0.0194)]), 34, 0.0, TAU, true, false); k.pop()
	var sx_k := [[1.0, (29.5 * S), 0.0325 - (37.0 * S), 26], [-1.0, (33.0 * S), 0.0426 - (37.0 * S), 30]]
	for kn: Array in sx_k:
		var sx: float = kn[0]; var kr: float = kn[1]; var kl: float = kn[2]
		k.at(Vector3(sx * ((37.0 * S) - 0.002), y, tz + (0.0 if sx > 0.0 else 0.0045)), Vector3(0, 0, -PI / 2.0 * sx))
		k.lathe(PackedVector2Array([Vector2(kr * 0.82, 0.0), Vector2(kr * 0.82, 0.004), Vector2(kr, 0.0046), Vector2(kr, kl - 0.0016), Vector2(kr - 0.0016, kl), Vector2(0.0, kl)]), 30, 0.0, TAU, true, false); k.pop()
	k.paint(M4Art.C_DARK, 0.2, 0.7, M4Art.PLAIN)
	for i in 36:   # their knurling
		var a := TAU * i / 36.0
		k.rbox(Vector3(0.0008, 0.0094, 0.0008), Vector3(cos(a) * tr, st + 0.0112, tz + sin(a) * tr), 0.0002, 1)
	for kn: Array in sx_k:
		var sx: float = kn[0]; var kr: float = kn[1]; var kl: float = kn[2]; var cz := tz + (0.0 if sx > 0.0 else 0.0045)
		for i in 30:
			var a := TAU * i / 30.0
			k.rbox(Vector3((kl - 0.007), 0.0008, 0.0008), Vector3(sx * ((37.0 * S) - 0.002 + 0.0046 + (kl - 0.0062) * 0.5), y + cos(a) * kr, cz + sin(a) * kr), 0.0002, 1)
	k.paint(M4Art.C_MARK, 0.0, 0.6, M4Art.MARK)   # the turret's marks round its base, the focus knob's ring
	for i in 18:
		var a := TAU * i / 18.0
		k.rbox(Vector3(0.0006, 0.0018 if i % 3 == 0 else 0.0011, 0.0006), Vector3(cos(a) * ((34.0 * S) + 0.0002), st + 0.0026, tz + sin(a) * ((34.0 * S) + 0.0002)), 0.0001, 1)
	k.at(Vector3(-((37.0 * S) - 0.002 + float(sx_k[1][2]) + 0.0002), y, tz + 0.0045), Vector3(0, 0, PI / 2.0)); k.torus((33.0 * S) * 0.62, 0.0004, 30, 3); k.pop()
	k.paint(M4Art.C_LENS, 0.6, 0.08, M4Art.PLAIN)   # the lenses: the eyepiece's, the objective's (a little in)
	bore(k, zb - 0.0014, [[0.0, 0.0], [(37.0 * S), 0.0]], 30, y, 0.0, 0.0, TAU, false)
	bore(k, zp(1287.0), [[(53.0 * S), 0.0], [0.0, 0.0]], 34, y, 0.0, 0.0, TAU, false)

## the stock (as the picture's), olive: its body under the barrel and the action (the fore-end, the bedding, the magazine
## well, over the trigger guard), its walls either side of the barrel (the fore-end a channel the barrel floats in), the
## thumbhole butt (in two halves round the thumbhole), the guard's loop, the band across it, the fore-end's pocket and long
## groove, the screws, the bipod stud, the pocket at the back with its button
static func _stock(k: ArtKit) -> void:
	k.paint(C_OLIVE, 0.0, 0.66, M4Art.POLY, 2)
	var t := STOCK_W * 2.0; var tb := 0.0398
	side_px(k, [[1003.0, 744.0], [1003.0, 681.0], [1011.0, 672.0], [1800.0, 672.0], [1812.0, 679.0], [1850.0, 679.0], [1858.0, 675.0], [1975.0, 675.0], [1975.0, 768.0],
		[1827.0, 768.0], [1820.0, 775.0], [1817.0, 812.0], [1800.0, 816.0], [1782.0, 806.0], [1782.0, 800.0], [1732.0, 794.0], [1718.0, 787.0], [1694.0, 787.0], [1680.0, 794.0],
		[1592.0, 797.0], [1560.0, 790.0], [1500.0, 769.0], [1450.0, 751.0], [1012.0, 751.0]], t, 0.005, 3)
	for sx: float in [-1.0, 1.0]:
		side_px(k, [[1004.0, 676.0], [1006.0, 664.0], [1014.0, 655.0], [1795.0, 655.0], [1804.0, 664.0], [1806.0, 676.0]], 0.0068, 0.0022, 2, sx * (STOCK_W - 0.0034))
	var front := [[2126.0, 675.0], [1960.0, 675.0], [1960.0, 830.0], [1972.0, 838.0], [1990.0, 870.0], [2000.0, 920.0], [2002.0, 955.0], [2010.0, 965.0], [2080.0, 965.0], [2126.0, 948.0]]
	for i in 15: var a := deg_to_rad(lerpf(72.0, 288.0, i / 14.0)); front.push_back([2106.0 + 64.0 * cos(a), 806.0 + 54.0 * sin(a)])
	side_px(k, front, tb, 0.0085, 3)
	var rear := [[2086.0, 675.0], [2530.0, 675.0], [2530.0, 920.0], [2525.0, 930.0], [2490.0, 932.0], [2452.0, 927.0], [2420.0, 932.0], [2403.0, 925.0], [2400.0, 870.0],
		[2300.0, 868.0], [2255.0, 898.0], [2205.0, 920.0], [2130.0, 945.0], [2086.0, 962.0]]
	for i in 15: var a := deg_to_rad(lerpf(108.0, -108.0, i / 14.0)); rear.push_back([2106.0 + 64.0 * cos(a), 806.0 + 54.0 * sin(a)])
	side_px(k, rear, tb, 0.0085, 3)
	var g := PackedVector3Array()   # the guard's loop under the trigger
	for q: Array in [[1822.0, 772.0], [1819.0, 800.0], [1823.0, 828.0], [1836.0, 842.0], [1880.0, 846.0], [1938.0, 845.0], [1953.0, 836.0], [1961.0, 818.0]]: g.push_back(Vector3(0, yp(float(q[1])), zp(float(q[0]))))
	k.sweep(ArtKit.spline(Array(g), 4), ArtKit.rrect(0.0052, 0.0178, 0.0022, 2), Vector2.ONE, Vector3.RIGHT)
	k.rbox(Vector3(0.016, yp(751.0) - yp(777.0) + 0.003, zp(1131.0) - zp(1097.0)), Vector3(0, (yp(777.0) + yp(751.0)) * 0.5 + 0.0015, (zp(1097.0) + zp(1131.0)) * 0.5), 0.003, 2)   # the bipod stud's foot
	k.paint(C_OLIVE2, 0.0, 0.72, M4Art.POLY, 2)
	for sx: float in [-1.0, 1.0]:
		var fx := STOCK_W + 0.0001
		panel(k, sx, fx, yp(698.5), zp(1036.0), (1062.0 - 1011.0) * S, (725.0 - 672.0) * S, 0.0044, 0.0008)   # the pocket at the fore-end's front
		panel(k, sx, fx, yp(686.0), (zp(1066.0) + zp(1450.0)) * 0.5, zp(1450.0) - zp(1066.0), (700.0 - 672.0) * S, 0.0058, 0.0008)   # the long groove
		panel(k, sx, tb * 0.5 + 0.0001, yp(716.0), zp(2498.0), (2530.0 - 2467.0) * S, (750.0 - 682.0) * S, 0.0055, 0.0008)   # the pocket at the back...
		k.paint(C_OLIVE, 0.0, 0.62, M4Art.POLY, 2)
		panel(k, sx, tb * 0.5 + 0.0008, yp(712.5), zp(2512.0), (2525.0 - 2500.0) * S, (725.0 - 700.0) * S, 0.004, 0.0012)   # ...its button
		k.paint(C_LIP, 0.0, 0.5, M4Art.POLY, 2)
		k.at(Vector3(sx * (fx + 0.0006), yp(701.0), 0)); k.sweep(PackedVector3Array([Vector3(0, 0, zp(1070.0)), Vector3(0, 0, zp(1446.0))]), ArtKit.rrect(0.0011, 0.0009, 0.0004, 1), Vector2.ONE, Vector3.UP); k.pop()   # the groove's lip
		k.paint(M4Art.C_DARK, 0.2, 0.8, M4Art.PLAIN); panel(k, sx, fx + 0.0005, yp(692.0), zp(1031.0), (1046.0 - 1016.0) * S, 0.0016, 0.0007, 0.0006)   # the sling slot's bar
		for q: Array in [[1095.0, 717.0], [1306.0, 719.0], [1552.0, 732.0], [1808.0, 732.0]]: screw(k, sx, fx, float(q[1]), float(q[0]))
		for q: Array in [[2067.0, 710.0], [2271.0, 710.0], [2387.0, 711.0], [2420.0, 712.0], [2480.0, 832.0], [2045.0, 905.0]]: screw(k, sx, tb * 0.5 + 0.0001, float(q[1]), float(q[0]))
		k.paint(C_OLIVE2, 0.0, 0.72, M4Art.POLY, 2)
	k.paint(M4Art.C_STEEL, 0.4, 0.42, M4Art.STEEL)   # the bipod stud
	k.at(Vector3(0.0062, yp(770.0), zp(1114.0)), Vector3(0, 0, PI / 2.0)); k.cyl(0.0034, 0.0034, 0.0124, 14); k.pop()
	k.paint(Color("2a2b2e"), 0.3, 0.5, M4Art.STEEL)   # the band across the butt, its screw
	side_px(k, [[2085.0, 673.0], [2125.0, 673.0], [2125.0, 736.0], [2085.0, 736.0]], tb + 0.0032, 0.0018, 2)
	for sx: float in [-1.0, 1.0]: screw(k, sx, tb * 0.5 + 0.0017, 711.0, 2106.0)

static func _cheek(k: ArtKit) -> void:   # the cheek piece on the butt's top (black, as the picture's: rounded at both ends, two adjusting slots each side)
	k.paint(M4Art.C_POLY2, 0.0, 0.6, M4Art.POLY)
	side_px(k, [[2222.0, 677.0], [2222.0, 660.0], [2230.0, 646.0], [2244.0, 638.0], [2508.0, 636.0], [2522.0, 641.0], [2530.0, 655.0], [2530.0, 677.0]], 0.0326, 0.0068, 3)
	k.paint(M4Art.C_DARK, 0.2, 0.8, M4Art.PLAIN)
	for sx: float in [-1.0, 1.0]:
		for zc: float in [2260.0, 2437.0]: panel(k, sx, 0.0163, yp(666.0), zp(zc), 30.0 * S, 8.0 * S, 0.0012, 0.0008)

static func _pad(k: ArtKit) -> void:   # the length-of-pull spacer and the rubber butt pad
	k.paint(M4Art.C_POLY2, 0.0, 0.68, M4Art.POLY)
	side_px(k, [[2528.0, 656.0], [2534.0, 652.0], [2611.0, 651.0], [2611.0, 939.0], [2534.0, 937.0], [2528.0, 930.0]], 0.0412, 0.004, 2)
	k.paint(M4Art.C_RUBBER, 0.0, 0.92, M4Art.RUBBER)
	side_px(k, [[2607.0, 651.0], [2636.0, 650.0], [2647.0, 660.0], [2652.0, 700.0], [2650.0, 920.0], [2645.0, 945.0], [2607.0, 942.0]], 0.0434, 0.006, 3)

static func _mag(k: ArtKit) -> void:   # the box magazine under the well (as the picture's): its body, two pressed grooves down its side, the raked floor plate
	k.paint(Color("2e2f31"), 0.42, 0.44, M4Art.STEEL)
	side_px(k, [[1592.0, 792.0], [1781.0, 792.0], [1781.0, 878.0], [1592.0, 853.0]], 0.0192, 0.0016, 2)
	k.paint(Color("1c1d1f"), 0.3, 0.6, M4Art.STEEL)
	for sx: float in [-1.0, 1.0]:
		for xr: Array in [[1655.0, 861.0], [1738.0, 872.0]]:
			k.rbox(Vector3(0.0008, yp(800.0) - yp(float(xr[1])), 9.0 * S), Vector3(sx * 0.0097, (yp(800.0) + yp(float(xr[1]))) * 0.5, zp(float(xr[0]))), 0.0003, 1)
	k.paint(Color("3a3b3e"), 0.5, 0.38, M4Art.STEEL)
	side_px(k, [[1586.0, 851.0], [1594.0, 847.0], [1785.0, 873.0], [1785.0, 882.0], [1779.0, 886.0], [1588.0, 859.0]], 0.0212, 0.0014, 1)

static func _trigger(k: ArtKit) -> void:   # the trigger curving down in the guard, the magazine's release lever behind the well
	k.paint(M4Art.C_STEEL, 0.5, 0.34, M4Art.STEEL)
	var tr := PackedVector3Array()
	for q: Array in [[1903.0, 766.0], [1905.0, 788.0], [1899.0, 810.0], [1890.0, 826.0]]: tr.push_back(Vector3(0, yp(float(q[1])), zp(float(q[0]))))
	var tp := ArtKit.spline(Array(tr), 4); var ts: Array = []
	for i in tp.size(): var f := float(i) / (tp.size() - 1); ts.push_back(Vector2(lerpf(1.0, 0.45, f * f), lerpf(1.0, 0.85, f)))
	k.sweep(tp, ArtKit.rrect(0.0048, 0.0052, 0.0016, 2), ts, Vector3.RIGHT)
	var mr := PackedVector3Array()
	for q: Array in [[1794.0, 812.0], [1796.0, 834.0], [1801.0, 856.0]]: mr.push_back(Vector3(0, yp(float(q[1])), zp(float(q[0]))))
	k.sweep(ArtKit.spline(Array(mr), 3), ArtKit.rrect(0.0028, 0.006, 0.0009, 1), Vector2.ONE, Vector3.RIGHT)

# ---------------- its parts (the customisation's) and its working ----------------
## the muzzle parts, in the brake's place (over the barrel's end): each ends where the game puts its flash (GunModels.MOUNT_GEO's 0.15 for the can)
static func sup(k: ArtKit) -> void:   # the suppressor: a long fat can, ending at -0.85
	var zb := MZ_Z; var L := zb - (-0.85)
	bore(k, zb, [[0.0102, 0.0], [0.0176, 0.007], [0.0184, 0.013], [0.0184, L - 0.009], [0.0178, L - 0.0035], [0.013, L], [0.0055, L]], 34)
static func sup_rings(k: ArtKit) -> void:   # its knurled bands
	for d: float in [0.016, 0.023, 0.19, 0.197]: bore(k, MZ_Z - d, [[0.0187, 0.0], [0.0187, 0.0032]], 34, BORE, 0.0, 0.0, TAU, false)
static func comp(k: ArtKit) -> void:   # the big brake: ports in its sides, ending at -0.74
	var zb := MZ_Z; var L := zb - (-0.74)
	bore(k, zb, [[0.0102, 0.0], [0.0136, 0.005], [0.0136, L - 0.005], [0.0122, L], [0.0052, L]], 30)
static func comp_ports(k: ArtKit) -> void:
	for i in 5:
		for sx: float in [-1.0, 1.0]: k.rbox(Vector3(0.003, 0.0118, 0.0084), Vector3(sx * 0.0131, BORE, MZ_Z - 0.026 - i * 0.0162), 0.001, 1)
static func hider3(k: ArtKit) -> void:   # the three-prong flash hider, ending at -0.75
	var zb := MZ_Z; var L := zb - (-0.75)
	bore(k, zb, [[0.0102, 0.0], [0.0124, 0.004], [0.0124, 0.03]], 28)
	for i in 3:
		var a := TAU * i / 3.0 + PI * 0.5
		var pz0 := zb - 0.029; var pz1 := zb - L
		k.toward(Vector3(cos(a) * 0.0098, BORE + sin(a) * 0.0098, (pz0 + pz1) * 0.5), Vector3(0, 0, -1), Vector3(cos(a), sin(a), 0))
		k.extrude(PackedVector2Array([Vector2(-0.0042, -0.0021), Vector2(0.0042, -0.0021), Vector2(0.0029, 0.0031), Vector2(-0.0029, 0.0031)]), pz0 - pz1, 0.0006, 1)
		k.pop()
## the short rail the grips and the laser clamp onto, let into the fore-end's underside (it goes on with them)
static func under_rail(k: ArtKit) -> void:
	k.paint(M4Art.C_ALU2, 0.19, 0.5, M4Art.ALU)
	k.rbox(Vector3(0.026, 0.004, 0.064), Vector3(0, FORE_Y + 0.0006, UNDER_Z), 0.0012, 1)
	k.at(Vector3(0, FORE_Y - 0.0013, 0), Vector3(0, 0, PI)); M4Art.rail(k, UNDER_Z - 0.03, UNDER_Z + 0.03); k.pop()

## the empty case thrown out of the port when the bolt comes back, in its own frame: its base at the origin, its neck toward -z
static func casing(k: ArtKit) -> void:
	k.paint(C_BRASS, 0.85, 0.3, M4Art.PLAIN)
	bore(k, 0.0, [[0.0, 0.0], [0.0047, 0.0], [0.0050, 0.0006], [0.0050, 0.0014], [0.0044, 0.0018], [0.0044, 0.0026], [0.0053, 0.003], [0.0053, 0.044], [0.0034, 0.0492],
		[0.0031, 0.058], [0.0026, 0.0582]], 16, 0.0)
	k.paint(Color("d8c08a"), 0.8, 0.35, M4Art.PLAIN); bore(k, 0.0004, [[0.0018, 0.0], [0.0, 0.0]], 10, 0.0, 0.0, 0.0, TAU, false)   # (its primer, facing back)
## the bolt's cycle s seconds after a shot: (your hand on its ball, its handle up, the bolt back), each 0 to 1. The bolt's
## sound plays at 0.52 s (Guns: the scope gun's), as it goes home and the handle comes down
static func cycle(s: float) -> Vector3:
	return Vector3(_sm(0.05, 0.13, s) * (1.0 - _sm(0.53, 0.63, s)), _sm(0.13, 0.21, s) * (1.0 - _sm(0.45, 0.52, s)), _sm(0.21, 0.32, s) * (1.0 - _sm(0.35, 0.45, s)))
static func _sm(a: float, b: float, x: float) -> float:
	var t := clampf((x - a) / (b - a), 0.0, 1.0); return t * t * (3.0 - 2.0 * t)
