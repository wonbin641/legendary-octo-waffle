class_name GatlingArt
extends RefCounted
## Stage 5's toy machine gun, the rubber-band gatling (고무줄 개틀링건), as the owner's photograph shows it (1.55.0): a
## laser-cut plywood kit with brass gears. Eight beech dowels for barrels in a ring, held by three plywood rings (their cut
## edges burnt dark by the laser) and let into a turned flange at their backs; each dowel's tip has a groove burnt round
## it, where a band is looped. Behind them the body: an eight-sided drum between two round end discs, a dark rail along
## each corner and maple cover panels screwed on between them, each side open for a stretch near its front where the
## brass gears inside show (a big gear on the shaft, a small one on each side turning against it); a thin brass wheel
## pokes out of its lower left. The carry handle arches over the body; under it the stand (each end disc goes on down as
## a leg onto a foot plate, a rail down each side through the legs). Behind the body the shaft carries a wheel of round
## holes and the big wooden gear with the lobed plate on its face (two red bands through its holes); then the round back
## plate (five windows cut in it: the works are seen turning from where you hold it), the brass gears of the crank behind
## it, and the crank: a two-ply arm, a domed bolt at its hub, a turned beech knob.
## What the photograph cannot be (it is a drawn picture: its bands run from the barrels' tips back over the body to the big
## gear, where they would be cut by the handle and the stand as the barrels turned; its top bracket's tail lies where the
## crank's knob and your hand go round) is made to work: each band runs from its barrel's groove up over the front ring's
## edge and aslant over the other two to a brass peg on the flange a place round (LAY_A), so the barrels and their bands
## turn clear in front of the body, and a finger on the front disc lifts a band's back end off its peg as its barrel comes
## to the top; the top plate's tongue runs back over the big gear to a cheek astride the back plate (two brass rods from
## the body to the plate under it), and a hook under it is hung with spare bands.
## The works: the crank's gear (30 teeth) turns a pinion (10) on a shaft under it, whose other gear (16) turns the drive
## gear (24) on the main shaft: the barrels go round twice for each turn of the crank, one barrel (an eighth of a turn) a
## shot. The drive gear takes the barrels round through a ratchet (the lobed plate's pawl), so they can be turned on by
## hand and the crank wound back.
## Each shot the barrel at the top lets its band go: it snaps forward off the dowel's tip (Bands: it flies, strikes and
## drops) while the barrels go on round to bring up the next. Each barrel carries a share of the bands (LOOPS loops shown
## on a full one, fewer as it empties: loops_for). A reload (hold, pose): the gatling is brought up before you, its muzzle
## up; your right hand leaves the crank, the barrels run on to the first, and for each of the eight the hand hooks a band
## on the peg, draws it forward along the dowel and lets it snap into the groove, the barrels knocked on a place as the
## hand comes back; then the gatling goes down again, the hand takes the knob and winds the crank back to its start.
## Black fingerless gloves: your left hand under the stand, round its left rail, your right on the crank's knob.
## Measured from the owner's photograph (2528 x 1696, the gatling's left side: the barrels' tips at x 192, the crank's arm
## at x 2226, the barrels' axis at y 859), 0.34 mm a pixel. ArtKit's shapes in a shader of its own (plywood: pale birch
## faces, burnt edges with the plies' lines; beech; brass; zinc screws; tan and red rubber; the glove's leather, skin).
## The toy's own frame, as every toy's: x to the right, y up, the muzzle toward -z; the crank's hub at 0.

const S := 0.00034
static func zp(px: float) -> float: return (px - 2226.0) * S
static func yp(py: float) -> float: return (859.0 - py) * S
## the photograph's pixels [x, y] as the toy's own [z, y]
static func _px(pts: Array) -> Array:
	var out: Array = []
	for q: Array in pts: out.push_back([zp(float(q[0])), yp(float(q[1]))])
	return out

const LENGTH := 0.745                   # from the barrels' tips to the knob's end
const N := 8                            # the barrels
const STEP := TAU / 8.0                 # ...the turn between one and the next
const PITCH := 0.0398                   # the circle they stand on (y 742: 117 px off the axis)
const DOWEL_R := 0.0075                 # a dowel (15 mm)
const TIP_Z := -0.6916                  # their tips (x 192)
const NOTCH_Z := -0.6880                # the groove burnt round each tip, where a band is looped
const NOTCH_R := 0.0062
const BACK_Z := -0.3300                 # their backs, in the flange
const RING_Z := [-0.6688, -0.6273, -0.5307]   # the three rings (x 259, 381, 665)
const RING_R := 0.0517                  # ...their edge (152 px)
const PLY := 0.0065                     # the plywood
const FLANGE_Z := Vector2(-0.3380, -0.3262)   # the flange at the barrels' backs (x 1232..1268)
const FLANGE_R := 0.0555
const PEG_Z := -0.3321                  # the brass peg behind each barrel, out of the flange's edge: a band's back end is hooked on it
const PEG_R := 0.0615                   # ...its head
const LAY_A := -TAU / 8.0               # a band lies aslant: its back end on the peg a place round from its barrel (to your right)
const BODY_Z := Vector2(-0.3172, -0.1557)     # the body between its end discs' inner faces (x 1293..1768)
const BODY_R := 0.069                   # the end discs (203 px)
const FLAT_Y := 0.066                   # ...cut flat on top, where the top plate lies
const OCT_A := 0.0608                   # the eight-sided drum: out to its panels' faces, to its corners
const OCT_C := 0.0658
const PANEL_W := 0.040                  # a cover panel (117 px), how thick
const PANEL_T := 0.003
const BULK_Z := -0.2985                 # the disc inside the body behind the short front panels (x 1348): the small gears' pins stand in it
const GAP_Z := Vector2(-0.2952, -0.2679)      # each side open from it to here (x 1438): the gears inside show
const HANDLE_T := 0.009                 # the carry handle's plywood
const AXLE_R := 0.0068                  # the main shaft (40 px)
const WHEEL_Z := -0.1203                # the wheel of holes on it (x 1852..1892)
const BIG_Z := -0.0830                  # the big wooden gear (x 1982): its middle, its teeth, its edge
const BIG_N := 32
const BIG_R := 0.0625
const CAM_Z := -0.0895                  # the lobed plate on its front face
const LOBE := 0.0335                    # ...its two holes, this far off the shaft (y 764, 961)
const BACK_PLATE := -0.0445             # the round back plate (x 2095), its two plies, its edge (185 px)
const BACK_T := 0.011
const BACK_R := 0.063
const ROD_R := 0.0665                   # the brass rods from the body to the back plate, where round the axis
const ROD_A := [3.6651914, 5.7595865]   # (210 and 330 degrees: lower left and lower right)
const MOD := 0.0015                     # the brass gears' module (a tooth's pitch 4.7 mm)
const T_CRANK := 30                     # the crank's gear, the pinion under it, the gear on the pinion's shaft, the drive gear on the main shaft
const T_PIN := 10
const T_LAY := 16
const T_DRIVE := 24
const GEAR := 2.0                       # the barrels' turns for one of the crank (30 / 10 * 16 / 24)
const LAY := Vector3(0.0, -0.030, 0.0)  # the pinion's shaft: under the main shaft by the two pairs' pitch radii
const CRANK_GEAR_Z := -0.0342           # the crank's gear and the pinion (behind the back plate)
const DRIVE_Z := -0.0772                # the drive gear and the shaft's other gear (behind the big gear)
const T_SUN := 48                       # the gears in the body: the big one on the shaft at the open stretch, the small one in each side
const T_PLANET := 12
const PLANET_R := 0.045                 # ...where each small one turns (the two pitch radii)
const SUN_Z := -0.2834
const T_SUN2 := 40                      # the shaft's second gear and the thin wheel it turns (x 1670)
const T_WHEEL := 36
const WHEEL2_Z := -0.1890
const WHEEL2_A := 4.3196899             # the thin wheel: toward the body's lower left corner (247.5 degrees), this far off the shaft
const WHEEL2_R := 0.057
const CRANK_R := 0.0524                 # the crank: its knob this far off the shaft (154 px)
const ARM_T := 0.013                    # ...its arm (two plies)
const KNOB_L := 0.0462                  # the knob (x 2244..2379)
const KNOB := Vector3(0.0, -CRANK_R, 0.030)   # ...its middle with the arm hanging down, where your right hand holds it
const TOP := Vector3(0.0, PITCH, TIP_Z) # the top barrel's tip: a band leaves from here
const SHOT_OUT := 0.9
## where a band is seen to set off from, the toy at xf in the world and the eye at eye: along the line from the eye to the
## top barrel's tip, SHOT_OUT from the eye (the toy in your hands is drawn in a lens of its own: there it is at the tip)
static func shot_from(eye: Vector3, xf: Transform3D) -> Vector3: var at := xf * TOP; return eye + (at - eye).normalized() * SHOT_OUT
const MAG := 120                        # the bands it holds (Weapons lmg), a shot's seconds, a reload's
const RATE := 1.0 / 15.0               # (1.77.0: the machine gun's 15 a second; 0.05 until then)
const RELOAD := 5.2
const LOOPS := 2                        # the loops drawn on a full barrel

# what each surface is (UV2.x in the mesh): the shader's patterns (the glove and skin as CapArt's, whose fingers they are).
# Plywood says which way its faces look (UV2.y): along x, y, z, either slant between x and y, or cut all round (a rail)
const PLAIN := 0; const WOOD := 1; const BEECH := 2; const BRASS := 3; const STEEL := 4; const RUBBER := 5; const GLOVE := 7; const SKIN := 8; const DARK := 9
const FX := 0; const FY := 1; const FZ := 2; const FD1 := 3; const FD2 := 4; const FCUT := 5
const C_PLY := Color("dbb48a"); const C_PANEL := Color("e3c197"); const C_BEECH := Color("d9aa82"); const C_BURN := Color("5a3520")
const C_BRASS := Color("c9a14d"); const C_STEEL := Color("b4b7bb"); const C_TAN := Color("c08a4c"); const C_RED := Color("cf3d36"); const C_DARK := Color("0f0c0a")

# ---------------- the outlines ----------------
static func _v2(pts: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for q: Array in pts: out.push_back(Vector2(float(q[0]), float(q[1])))
	return out
## points [z, y] as a side plate's own outline (LaserArt._plate's frame turned to face along x: -z across, y up)
static func _zy(pts: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for q: Array in pts: out.push_back(Vector2(-float(q[0]), float(q[1])))
	return out
## a round hole's outline at c
static func _hole(c: Vector2, r: float, n := 16) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in n: var a := TAU * float(i) / n; out.push_back(c + Vector2(cos(a), sin(a)) * r)
	return out
## a spur gear's outline: n teeth on a pitch circle rp, each `add` above it and `ded` below, a tooth's middle at a0;
## soft: rounded teeth (the wooden gear's), else flat-topped with slanted flanks (brass)
static func gear(n: int, rp: float, add: float, ded: float, a0 := 0.0, soft := false) -> PackedVector2Array:
	var out := PackedVector2Array(); var st := TAU / n; var rr := rp - ded; var h := add + ded
	var prof: Array = [[-0.5, 0.0], [-0.31, 0.0], [-0.17, 1.0], [0.17, 1.0], [0.31, 0.0]]
	if soft: prof = [[-0.5, 0.0], [-0.38, 0.0], [-0.31, 0.16], [-0.25, 0.48], [-0.19, 0.80], [-0.11, 0.96], [0.0, 1.0], [0.11, 0.96], [0.19, 0.80], [0.25, 0.48], [0.31, 0.16], [0.38, 0.0]]
	for i in n:
		for q: Array in prof:
			var a := a0 + st * (float(i) + float(q[0])); out.push_back(Vector2(cos(a), sin(a)) * (rr + h * float(q[1])))
	return out
## a brass gear across the axis at z (its middle), t thick: its teeth, holes through it (each [radius off its middle, the
## hole's radius, how many]) and its shaft's hole
static func _brass_gear(k: ArtKit, n: int, z: float, t: float, a0 := 0.0, bore := 0.0, holes: Array = []) -> void:
	var hl: Array = []
	if bore > 0.0: hl.push_back(_hole(Vector2.ZERO, bore, 14))
	for h: Array in holes:
		for i in int(h[2]): var a := TAU * (float(i) + 0.5) / float(h[2]); hl.push_back(_hole(Vector2(cos(a), sin(a)) * float(h[0]), float(h[1]), 12))
	k.paint(C_BRASS, 0.92, 0.34, BRASS); k.at(Vector3(0.0, 0.0, z)); LaserArt._plate(k, gear(n, MOD * n * 0.5, MOD, MOD * 1.2, a0), hl, t, 0.0003, 0.0003, 1); k.pop()
## a round thing along the axis: its outline as [radius, z] from back to front (lathe), about the point (x, y)
static func _turned(k: ArtKit, prof: Array, n := 20, x := 0.0, y := 0.0) -> void:
	var p := PackedVector2Array(); var z0 := float(prof[0][1])
	for q: Array in prof: p.push_back(Vector2(float(q[0]), z0 - float(q[1])))
	BottleArt._along(k, Vector3(x, y, z0), Vector3(0.0, 0.0, -1.0)); k.lathe(p, n, 0.0, TAU, true, false); BottleArt._done(k)
## a pan-head screw (zinc, its cross) on a face whose way out is d
static func _screw(k: ArtKit, p: Vector3, d: Vector3, r := 0.0037, h := 0.0016) -> void:
	k.paint(C_STEEL, 0.85, 0.34, STEEL); k.dome(p, d, r, h, 12)
	k.paint(C_DARK, 0.0, 0.85, DARK)
	var u := Vector3(0.0, 0.0, 1.0) if absf(d.z) < 0.7 else Vector3(0.0, 1.0, 0.0)
	for a: float in [0.0, PI * 0.5]:
		k.toward(p + d * (h * 0.66), d, u.rotated(d, a + 0.4)); k.rbox(Vector3(r * 1.15, r * 0.2, h * 0.5), Vector3.ZERO, 0.00006, 1); k.pop()
## a point round the axis: r off it at angle a (0: to the right, a quarter turn: up), at z
static func _rz(r: float, a: float, z: float) -> Vector3: return Vector3(cos(a) * r, sin(a) * r, z)
## where barrel i stands before any shot (0 at the top, the next to its left as you hold it: the barrels come up from the left)
static func barrel_a(i: int) -> float: return PI * 0.5 + STEP * i

# ---------------- what turns with the barrels ----------------
## a dowel along the axis' way from its back to its tip, about (x, y): beech, the groove burnt round its tip, its end rounded
static func _dowel(k: ArtKit, x: float, y: float) -> void:
	var R := DOWEL_R
	k.paint(C_BEECH, 0.0, 0.5, BEECH); _turned(k, [[R, BACK_Z], [R, NOTCH_Z + 0.0019]], 18, x, y)
	k.paint(C_BURN.lightened(0.10), 0.0, 0.75, BEECH, 0, 1.0)
	_turned(k, [[R, NOTCH_Z + 0.0019], [R * 0.93, NOTCH_Z + 0.0014], [NOTCH_R, NOTCH_Z + 0.0008], [NOTCH_R, NOTCH_Z - 0.0008], [R * 0.93, NOTCH_Z - 0.0014], [R * 0.97, NOTCH_Z - 0.0019]], 18, x, y)
	k.paint(C_BEECH, 0.0, 0.5, BEECH)
	_turned(k, [[R * 0.97, NOTCH_Z - 0.0019], [R * 0.97, TIP_Z + 0.0011], [R * 0.88, TIP_Z + 0.0003], [R * 0.66, TIP_Z], [0.0, TIP_Z]], 18, x, y)
## the barrels, the rings round them and the thin axle down their middle, the flange and its pegs
static func barrels(k: ArtKit) -> void:
	for i in N: var p := _rz(PITCH, barrel_a(i), 0.0); _dowel(k, p.x, p.y)
	k.paint(C_BEECH, 0.0, 0.55, BEECH); _turned(k, [[0.0055, FLANGE_Z.x], [0.0055, float(RING_Z[0]) - 0.0070], [0.0040, float(RING_Z[0]) - 0.0082], [0.0, float(RING_Z[0]) - 0.0084]], 14)
	var holes: Array = [_hole(Vector2.ZERO, 0.0057, 14)]
	for i in N: var p := _rz(PITCH, barrel_a(i), 0.0); holes.push_back(_hole(Vector2(p.x, p.y), DOWEL_R + 0.0002, 16))
	k.paint(C_PLY, 0.0, 0.62, WOOD, FZ)
	for z: float in RING_Z: k.at(Vector3(0.0, 0.0, z)); LaserArt._plate(k, ArtKit.circle(k.sides(64), RING_R), holes, PLY, 0.0005, 0.0003); k.pop()
	# the flange: turned, its rim rounded; a brass peg out of its edge behind each barrel
	var f0 := FLANGE_Z.y; var f1 := FLANGE_Z.x
	k.paint(C_BEECH.lightened(0.04), 0.0, 0.5, BEECH, FZ)
	_turned(k, [[AXLE_R, f0], [FLANGE_R - 0.0012, f0], [FLANGE_R, f0 - 0.0012], [FLANGE_R, f1 + 0.0012], [FLANGE_R - 0.0012, f1], [0.0052, f1]], 56)
	k.paint(C_BRASS, 0.92, 0.3, BRASS)
	for i in N:
		var a := barrel_a(i); var d := Vector3(cos(a), sin(a), 0.0)
		BottleArt._along(k, d * (FLANGE_R - 0.004) + Vector3(0.0, 0.0, PEG_Z), d); k.cyl(0.0015, 0.0013, PEG_R - FLANGE_R + 0.004, 8, false); BottleArt._done(k)
		k.ball(d * PEG_R + Vector3(0.0, 0.0, PEG_Z), Vector3.ONE * 0.0021, 8, 5)
## the main shaft through the body and what is on it there: the two brass gears
static func shaft(k: ArtKit) -> void:
	k.paint(C_BEECH, 0.0, 0.5, BEECH); _turned(k, [[AXLE_R, BACK_PLATE - BACK_T * 0.5], [AXLE_R, FLANGE_Z.y]], 16)
	_brass_gear(k, T_SUN, SUN_Z, 0.005, 0.0, 0.0, [[0.022, 0.0062, 6]])
	_brass_gear(k, T_SUN2, WHEEL2_Z, 0.004, 0.0, 0.0, [[0.018, 0.0052, 5]])
	k.paint(C_BRASS, 0.92, 0.3, BRASS)
	_turned(k, [[AXLE_R, SUN_Z + 0.0080], [0.0105, SUN_Z + 0.0080], [0.0105, SUN_Z - 0.0080], [AXLE_R, SUN_Z - 0.0080]], 18)
	_turned(k, [[AXLE_R, WHEEL2_Z + 0.0065], [0.0100, WHEEL2_Z + 0.0065], [0.0100, WHEEL2_Z - 0.0065], [AXLE_R, WHEEL2_Z - 0.0065]], 18)
## the lobed plate's outline: an oval lying across the shaft, a round lobe above and below it, their meetings smooth
static func cam_outline() -> PackedVector2Array:
	var out := PackedVector2Array(); var n := 96; var rl := 0.0158; var ea := 0.0285; var eb := 0.0175
	for i in n:
		var a := TAU * float(i) / n; var c := cos(a); var sn := sin(a)
		var acc := pow(ea * eb / sqrt(eb * eb * c * c + ea * ea * sn * sn), 8.0)
		for sy: float in [1.0, -1.0]:
			var along := LOBE * sn * sy; var disc := rl * rl - LOBE * LOBE * c * c
			if disc > 0.0 and along > 0.0: acc += pow(along + sqrt(disc), 8.0)
		out.push_back(Vector2(c, sn) * pow(acc, 0.125))
	return out
## behind the body: the wheel of holes, the big wooden gear and the lobed plate on its front (its pawl through its slot,
## its pin), the two red bands from the plate's holes to the wheel's
static func rear_wheels(k: ArtKit) -> void:
	k.paint(C_PLY, 0.0, 0.62, WOOD, FZ)
	var wh: Array = [_hole(Vector2.ZERO, AXLE_R, 14)]
	for i in 8: var a := TAU * float(i) / 8.0 + PI * 0.5; wh.push_back(_hole(Vector2(cos(a), sin(a)) * 0.0240, 0.0055, 14))
	k.at(Vector3(0.0, 0.0, WHEEL_Z)); LaserArt._plate(k, ArtKit.circle(k.sides(48), 0.036), wh, PLY, 0.0005, 0.0003); k.pop()
	k.at(Vector3(0.0, 0.0, BIG_Z)); LaserArt._plate(k, gear(BIG_N, BIG_R - 0.0040, 0.0040, 0.0036, PI * 0.5, true), [_hole(Vector2.ZERO, AXLE_R, 14)], PLY, 0.0005, 0.0003); k.pop()
	var ch: Array = [_hole(Vector2.ZERO, AXLE_R, 14), _hole(Vector2(0.0, LOBE), 0.0055, 14), _hole(Vector2(0.0, -LOBE), 0.0055, 14)]
	var slot := PackedVector2Array(); var slot2 := PackedVector2Array()
	for q in LaserArt._stadium(0.0105, 0.0245, 0.0, 0.0022, 6): slot.push_back(Vector2(q.y, q.x))   # (upright, over the shaft)
	for q in LaserArt._stadium(-0.0062, 0.0062, -0.0165, 0.0017, 6): slot2.push_back(q)
	ch.push_back(slot); ch.push_back(slot2)
	k.paint(C_PANEL, 0.0, 0.62, WOOD, FZ); k.at(Vector3(0.0, 0.0, CAM_Z)); LaserArt._plate(k, cam_outline(), ch, PLY, 0.0005, 0.0003); k.pop()
	k.paint(C_PLY, 0.0, 0.62, WOOD, FX); k.rbox(Vector3(0.0032, 0.0118, 0.0150), Vector3(0.0, 0.0175, CAM_Z - 0.0030), 0.0006, 1)   # the pawl
	k.paint(C_BRASS, 0.92, 0.3, BRASS); _turned(k, [[0.0013, CAM_Z + 0.004], [0.0013, CAM_Z - 0.0062], [0.0, CAM_Z - 0.0066]], 8, 0.0, -0.0165)
	# the two red bands: each from inside a hole of the plate forward through a hole of the wheel, round a brass toggle on its front
	for sy: float in [1.0, -1.0]:
		var a := Vector3(0.0, LOBE * sy, CAM_Z - 0.0008); var b := Vector3(0.0, 0.0240 * sy, WHEEL_Z - PLY * 0.5 - 0.0014); var d := (b - a).normalized()
		var out := Vector3(0.0, sy, 0.0); out = (out - d * out.dot(d)).normalized()
		var path := PackedVector3Array(); var w := 0.0017
		for i in 7: var t := PI * float(i) / 6.0; path.push_back(a - d * (sin(t) * w) + out * (cos(t) * w))
		for i in 7: var t := PI * float(i) / 6.0; path.push_back(b + d * (sin(t) * w) - out * (cos(t) * w))
		k.paint(C_RED, 0.0, 0.5, RUBBER); k.sweep(path, ArtKit.rrect(0.0026, 0.0013, 0.0006, 1), Vector2.ONE, Vector3.RIGHT, true, false, true, 0.0, PackedFloat32Array(), true)
		k.paint(C_BRASS, 0.92, 0.3, BRASS); BottleArt._along(k, b + Vector3(-0.0075, 0.0, 0.0), Vector3.RIGHT); k.cyl(0.0012, 0.0012, 0.0150, 8); BottleArt._done(k)
## all that turns with the barrels
static func rotor(k: ArtKit) -> void: barrels(k); shaft(k); rear_wheels(k)

## a flat band round a closed path, its flat turned toward each point's way out (w wide, t thick)
static func _ribbon(k: ArtKit, P: PackedVector3Array, O: PackedVector3Array, w: float, t: float) -> void:
	var m := P.size(); var rings: Array = []; var shape := ArtKit.rrect(w, t, t * 0.42, 1)
	for i in m:
		var d := (P[(i + 1) % m] - P[(i - 1 + m) % m]).normalized(); var o := (O[i] - d * O[i].dot(d)).normalized(); var sd := d.cross(o)
		var ring := PackedVector3Array()
		for q in shape: ring.push_back(P[i] + sd * q.x + o * q.y)
		rings.push_back(ring)
	k.grid(rings, true, true, [], PackedFloat32Array(), true)
## a band on the top barrel (lv: which of its loops, 0 the inner): looped under the dowel in its tip's groove, its two
## strands up over the front ring's edge, aslant over the other two rings (twisting flat on each) and round the peg a place
## on. Returns [the points round it, each point's way out of the band's flat]
static func band_path(lv: int) -> Array:
	var a0 := PI * 0.5; var ap := a0 + LAY_A; var z0 := float(RING_Z[0]); var zs := PEG_Z - z0; var h := PLY * 0.5
	var rg := NOTCH_R + 0.0007 + 0.0013 * lv; var pr := FLANGE_R + 0.0022 + 0.0016 * lv
	var d0 := 0.105 + 0.075 * lv; var dp := 0.0021 / pr; var tanp := Vector3(-sin(ap), cos(ap), 0.0)
	var two: Array = []   # (each strand from the front ring back to the peg: [point, way out])
	for sg: float in [1.0, -1.0]:
		var A0 := a0 - sg * d0; var A1 := ap - sg * dp; var st: Array = []
		for j in 3:
			var rr := RING_R + 0.0007 + 0.00065 * lv * j
			for e: float in [-1.0, 1.0]:
				var z := float(RING_Z[j]) + e * (h + 0.0004); var a := A0 + (A1 - A0) * clampf((z - z0) / zs, 0.0, 1.0); var rad := Vector3(cos(a), sin(a), 0.0)
				var lip := j == 0 and e < 0.0   # (the front ring's front edge: the band turns down over it to the dowel)
				st.push_back([rad * (rr - (0.0005 if lip else 0.0)) + Vector3(0.0, 0.0, z), (rad + Vector3(0.0, 0.0, -0.55 if lip else 0.0)).normalized()])
		var zm := lerpf(float(RING_Z[2]), PEG_Z, 0.7); var am := A0 + (A1 - A0) * (zm - z0) / zs; var radm := Vector3(cos(am), sin(am), 0.0)
		st.push_back([radm * lerpf(RING_R + 0.0007 + 0.0013 * lv, pr, 0.7) + Vector3(0.0, 0.0, zm), (radm - tanp * sg * 0.8).normalized()])
		st.push_back([Vector3(cos(A1), sin(A1), 0.0) * pr + Vector3(0.0, 0.0, PEG_Z - 0.0003), -tanp * sg])
		var A2 := ap - sg * dp * 0.72
		st.push_back([Vector3(cos(A2), sin(A2), 0.0) * pr + Vector3(0.0, 0.0, PEG_Z + 0.0015), (-tanp * sg * 0.72 + Vector3(0.0, 0.0, 0.72)).normalized()])
		two.push_back(st)
	var all: Array = []
	all.append_array(two[0]); all.push_back([Vector3(cos(ap), sin(ap), 0.0) * pr + Vector3(0.0, 0.0, PEG_Z + 0.0021), Vector3(0.0, 0.0, 1.0)])
	var back: Array = two[1].duplicate(); back.reverse(); all.append_array(back)
	var t0 := 0.6
	for i in 11:   # (down the dowel's left side, under it in the groove, up its right)
		var t := lerpf(PI + t0, -t0, float(i) / 10.0); var o := Vector3(cos(t), -sin(t), 0.0)
		all.push_back([Vector3(0.0, PITCH, NOTCH_Z) + o * rg, o])
	var P := PackedVector3Array(); var O := PackedVector3Array()
	for q: Array in all: P.push_back(q[0]); O.push_back(q[1])
	return [P, O]
## a loop's colour (kind: the barrel's, even or odd): the inner tan, the outer red on every other barrel
static func band_col(lv: int, kind: int) -> Color:
	return C_TAN if lv == 0 else (C_RED if kind == 0 else C_TAN.lightened(0.12))
## the bands on a barrel standing at the top: n loops
static func bands(k: ArtKit, n: int, kind: int) -> void:
	for lv in n:
		var c := band_col(lv, kind); var q := band_path(lv)
		k.paint(c, 0.0, 0.46, RUBBER, 0, 0.0 if c == C_RED else 1.0); _ribbon(k, q[0], q[1], 0.0034, 0.0013)
## a band let go, in its own frame: gone slack as it leaves the tip, a loop along z about 0 (len long, wide across)
static func loose(k: ArtKit, col: Color, len := 0.085, wide := 0.016) -> void:
	var path := PackedVector3Array(); var m := 22
	for i in m: var a := TAU * float(i) / m; path.push_back(Vector3(sin(a) * wide * 0.5 * (1.0 + 0.25 * sin(a * 3.0)), 0.004 * sin(a * 2.0 + 0.6), cos(a) * len * 0.5))
	k.paint(col, 0.0, 0.46, RUBBER, 0, 0.0 if col == C_RED else 1.0)
	k.sweep(path, ArtKit.rrect(0.0028, 0.0012, 0.0005, 1), Vector2.ONE, Vector3.UP, true, false, true, 0.0, PackedFloat32Array(), true)
## a pair of strands from 0 to -z one long (stretched between two points: RaceArt.stretch), a band being drawn out
static func strands(k: ArtKit) -> void:
	k.paint(C_TAN, 0.0, 0.46, RUBBER, 0, 1.0)
	for sx: float in [-1.0, 1.0]:
		k.sweep(PackedVector3Array([Vector3(sx * 0.0012, 0.0, 0.0), Vector3(sx * 0.0030, 0.0, -0.5), Vector3(sx * 0.0012, 0.0, -1.0)]), ArtKit.rrect(0.0026, 0.0011, 0.0004, 1), Vector2.ONE, Vector3.UP, true, true)
	k.paint(C_RED, 0.0, 0.46, RUBBER)
	k.sweep(PackedVector3Array([Vector3(0.0, 0.0016, 0.0), Vector3(0.0, 0.0030, -0.5), Vector3(0.0, 0.0016, -1.0)]), ArtKit.rrect(0.0026, 0.0011, 0.0004, 1), Vector2.ONE, Vector3.UP, true, true)
## the bunch of bands in your fingers (about the pinch at 0: they hang from it)
static func bunch(k: ArtKit) -> void:
	for i in 5:
		var path := PackedVector3Array(); var m := 18; var sw := 0.5 * (i - 2.0); var len := 0.052 + 0.006 * (i % 3); var wide := 0.020 + 0.003 * (i % 2)
		for j in m:
			var a := TAU * float(j) / m; var down := (1.0 - cos(a)) * 0.5 * len
			path.push_back(Vector3(sin(a) * wide * 0.5 * cos(sw) + down * 0.10 * sw, -down, sin(a) * wide * 0.5 * sin(sw) + 0.004 * sw))
		var c := C_RED if i % 3 == 1 else (C_TAN if i % 2 == 0 else C_TAN.lightened(0.10))
		k.paint(c, 0.0, 0.46, RUBBER, 0, 0.0 if c == C_RED else 1.0)
		k.sweep(path, ArtKit.rrect(0.0026, 0.0011, 0.0004, 1), Vector2.ONE, Vector3(0.0, 0.0, 1.0), true, false, true, 0.0, PackedFloat32Array(), true)

# ---------------- what stands still ----------------
## face i of the eight-sided body: its way out (i 0: to the right, 2: up, 4: to the left)
static func face_n(i: int) -> Vector3: return Vector3(cos(STEP * i), sin(STEP * i), 0.0)
static func _face_kind(i: int) -> int: return [FX, FD1, FY, FD2][i % 4]
## the stand's legs: each end disc goes on down as two posts with an arch between them (LEG_X: where the posts leave the
## disc's round, LEG_B: their feet's outer corners; the arch's half width, its middle); STAND_Y the foot plates' tops
const STAND_Y := -0.1157
const FOOT_T := 0.0135
const LEG_X := 0.046
const LEG_B := 0.050
const ARCH := 0.024
const ARCH_Y := -0.098
static func _arch(out: PackedVector2Array) -> void:
	out.push_back(Vector2(-LEG_B, STAND_Y)); out.push_back(Vector2(-ARCH, STAND_Y))
	for i in 13: var a := PI - PI * float(i) / 12.0; out.push_back(Vector2(cos(a) * ARCH, ARCH_Y + sin(a) * ARCH))
	out.push_back(Vector2(ARCH, STAND_Y)); out.push_back(Vector2(LEG_B, STAND_Y))
## an end disc's outline: round, cut flat on top; leg: its leg down from it
static func disc_outline(n := 72, leg := false) -> PackedVector2Array:
	var out := PackedVector2Array(); var fx := sqrt(BODY_R * BODY_R - FLAT_Y * FLAT_Y)
	var a0 := -acos(LEG_X / BODY_R) if leg else 0.0; var a1 := PI - a0 if leg else TAU; var m := n if not leg else int(n * (a1 - a0) / TAU)
	for i in (m + 1 if leg else m):
		var a := lerpf(a0, a1, float(i) / m); var p := Vector2(cos(a), sin(a)) * BODY_R
		if p.y > FLAT_Y: p = Vector2(clampf(p.x, -fx, fx), FLAT_Y)
		if out.is_empty() or out[out.size() - 1].distance_to(p) > 1e-5: out.push_back(p)
	if leg: _arch(out)
	return out
## ...the second ply on a leg below the body
static func leg_outline() -> PackedVector2Array:
	var out := PackedVector2Array([Vector2(0.0472, -0.0715), Vector2(-0.0472, -0.0715)]); _arch(out)
	return out
## a cover panel on face i from z0 to z1 (z0 the nearer the muzzle), holes through it [z, along the face, radius], a notch
## cut into it from one edge (notch: [z0, z1, from, to] along the face)
static func _panel(k: ArtKit, i: int, z0: float, z1: float, holes: Array = [], notch: Array = []) -> void:
	var hw := PANEL_W * 0.5; var o: Array = [[-z0, -hw], [-z1, -hw], [-z1, hw], [-z0, hw]]   # (the plate's own: -z across, along the face up)
	if not notch.is_empty():
		var a := -float(notch[0]); var b := -float(notch[1]); var t0 := float(notch[2]); var t1 := float(notch[3])
		if t1 >= hw: o = [[-z0, -hw], [-z1, -hw], [-z1, hw], [b, hw], [b, t0], [a, t0], [a, hw], [-z0, hw]]
		else: o = [[-z0, -hw], [a, -hw], [a, t1], [b, t1], [b, -hw], [-z1, -hw], [-z1, hw], [-z0, hw]]
	var hl: Array = []
	for h: Array in holes: hl.push_back(_hole(Vector2(-float(h[0]), float(h[1])), float(h[2]), 14))
	k.paint(C_PANEL, 0.0, 0.6, WOOD, _face_kind(i))
	k.at(Vector3.ZERO, Vector3(0.0, 0.0, STEP * i)); k.at(Vector3(OCT_A - PANEL_T * 0.5, 0.0, 0.0), Vector3(0.0, PI / 2.0, 0.0))
	LaserArt._plate(k, _v2(o), hl, PANEL_T, 0.0004, 0.0003, 1); k.pop(); k.pop()
## the thin wheel's cut through the two panels it passes: [face, from, to along the face]
const NOTCH := [[5, -0.0080, 0.0200], [6, -0.0200, 0.0080]]
const NOTCH_Z2 := Vector2(-0.1918, -0.1862)
## the body: its end discs (and their legs), the disc inside it, the rails along its corners, the cover panels and their
## screws, the top plate (its tongue back to the back plate), the finger that lets a band go
const PLANK_T := 0.005
static func body(k: ArtKit) -> void:
	var zf := BODY_Z.x - PLY * 0.5; var zb := BODY_Z.y + PLY * 0.5
	k.paint(C_PLY, 0.0, 0.62, WOOD, FZ)
	for z: float in [zf, zb]:
		var hl: Array = [_hole(Vector2.ZERO, AXLE_R + 0.0006, 16)]
		if z == zb:
			for a: float in ROD_A: hl.push_back(_hole(Vector2(cos(a), sin(a)) * ROD_R, 0.0021, 8))
		k.at(Vector3(0.0, 0.0, z)); LaserArt._plate(k, disc_outline(k.sides(72), true), hl, PLY, 0.0007, 0.0003); k.pop()
		k.at(Vector3(0.0, 0.0, z - PLY)); k.extrude(leg_outline(), PLY, 0.0007, 1); k.pop()
	# the disc inside: eight-sided, its edge even with the panels' faces
	var oct := PackedVector2Array()
	for i in N: var a := STEP * (i + 0.5); oct.push_back(Vector2(cos(a), sin(a)) * (OCT_A / cos(STEP * 0.5)))
	var bh: Array = [_hole(Vector2.ZERO, AXLE_R + 0.0006, 16)]
	for i in N: var n8 := face_n(i); bh.push_back(_hole(Vector2(n8.x, n8.y) * 0.025, 0.0062, 12))
	k.at(Vector3(0.0, 0.0, BULK_Z)); LaserArt._plate(k, oct, bh, PLY, 0.0006, 0.0003); k.pop()
	var L := BODY_Z.y - BODY_Z.x; var zc := (BODY_Z.x + BODY_Z.y) * 0.5
	k.paint(C_PLY, 0.0, 0.7, WOOD, FCUT)
	for j in N:
		var a := STEP * (j + 0.5)
		k.at(Vector3.ZERO, Vector3(0.0, 0.0, a))
		if j == 5:   # (the corner the thin wheel comes out of: the rail in two)
			var la := NOTCH_Z2.x - BODY_Z.x; var lb := BODY_Z.y - NOTCH_Z2.y
			k.rbox(Vector3(0.0130, PLY, la), Vector3(OCT_C - 0.0065, 0.0, BODY_Z.x + la * 0.5), 0.0005, 1); k.rbox(Vector3(0.0130, PLY, lb), Vector3(OCT_C - 0.0065, 0.0, BODY_Z.y - lb * 0.5), 0.0005, 1)
		else: k.rbox(Vector3(0.0130, PLY, L), Vector3(OCT_C - 0.0065, 0.0, zc), 0.0005, 1)
		k.pop()
	for i in N:
		var holes: Array = [[zp(1680.0), 0.0061, 0.0058]] if i == 4 else []   # (the round hole in the left side's panel)
		var notch: Array = []
		for q: Array in NOTCH:
			if int(q[0]) == i: notch = [NOTCH_Z2.x, NOTCH_Z2.y, q[1], q[2]]
		_panel(k, i, BODY_Z.x + 0.0002, BULK_Z - PLY * 0.5 - 0.0002); _panel(k, i, GAP_Z.y, BODY_Z.y - 0.0002, holes, notch)
		if i == 2: continue   # (the top's screws are under the top plate)
		var n := face_n(i)
		for z: float in [zp(1316.0), zp(1463.0), zp(1744.0)]: _screw(k, n * OCT_A + Vector3(0.0, 0.0, z), n)
	# the top plate across the two discs' flats, its tongue back over the big gear to the back plate; its screws
	var zF0 := zf - PLY * 0.5; var zB0 := zb + PLY * 0.5; var top := FLAT_Y + PLANK_T
	k.paint(C_PLY, 0.0, 0.62, WOOD, FY); k.at(Vector3(0.0, FLAT_Y + PLANK_T * 0.5, 0.0), Vector3(PI / 2.0, 0.0, 0.0))
	k.extrude(_v2([[-0.022, zF0], [0.022, zF0], [0.022, zB0], [0.0185, zB0 + 0.0060], [0.0130, zB0 + 0.0120], [0.0130, -0.0190], [0.0100, -0.0160], [-0.0100, -0.0160], [-0.0130, -0.0190],
		[-0.0130, zB0 + 0.0120], [-0.0185, zB0 + 0.0060], [-0.022, zB0]]), PLANK_T, 0.0006, 1); k.pop()
	for q: Array in [[0.015, zf], [-0.015, zf], [0.015, zb], [-0.015, zb], [0.0085, BACK_PLATE], [-0.0085, BACK_PLATE]]: _screw(k, Vector3(float(q[0]), top, float(q[1])), Vector3.UP, 0.0030, 0.0013)
	# the finger on the front disc beside the flange, a place round from the top: it lifts a band's back end off its peg
	# as its barrel comes to the top
	k.paint(C_PLY, 0.0, 0.62, WOOD, FD2); k.at(Vector3.ZERO, Vector3(0.0, 0.0, LAY_A))
	BottleArt._side(k, [[zF0 + 0.0020, 0.0575], [zF0 - 0.0050, 0.0590], [zF0 - 0.0050, 0.0655], [zF0 + 0.0020, 0.0685]], 0.0040, 0.0004, 0.0); k.pop()

## the carry handle side-on (the photograph's pixels): a round lug at each foot, the arch, the bar
const HANDLE_PX := [[1286, 659], [1286, 637], [1288.4, 624.8], [1295.4, 614.4], [1304, 608], [1312, 604], [1315, 592], [1320, 577], [1333, 554], [1356, 535], [1389, 520], [1450, 509],
	[1517, 505], [1583, 507], [1639, 515], [1672, 529], [1697, 554], [1712, 579], [1717, 592], [1721, 604.5], [1731, 606.6], [1743.6, 614.4], [1750.6, 624.8], [1753, 637], [1753, 659],
	[1689, 659], [1689, 645], [1684, 632], [1678, 618], [1675, 599], [1664, 577], [1639, 557], [1594, 549], [1517, 547], [1444, 550], [1400, 560], [1375, 579], [1362, 600], [1359, 618],
	[1354, 632], [1350, 645], [1350, 659]]
const FOOT_PX := [[1318, 637], [1721, 637]]   # ...the screw through each lug
static func handle(k: ArtKit) -> void:
	k.paint(C_PLY, 0.0, 0.6, WOOD, FX); BottleArt._side(k, _px(HANDLE_PX), HANDLE_T, 0.0008, 0.0)
	for q: Array in FOOT_PX:
		var z := zp(float(q[0])); var y := yp(float(q[1]))
		k.paint(C_PLY, 0.0, 0.62, WOOD, FX); k.rbox(Vector3(PLY, 0.0160, 0.0150), Vector3(HANDLE_T * 0.5 + PLY * 0.5, FLAT_Y + PLANK_T + 0.0080, z), 0.0006, 1)   # the upright it is screwed to
		_screw(k, Vector3(-HANDLE_T * 0.5, y, z), Vector3(-1.0, 0.0, 0.0))
		k.paint(C_STEEL, 0.85, 0.36, STEEL); BottleArt._hex(k, Vector3(HANDLE_T * 0.5 + PLY, y, z), Vector3(1.0, 0.0, 0.0), 0.0036, 0.0026)
## the stand under the legs: a foot plate (two plies) under each, a rail down each side through the posts, its ends
## turned up and standing out past them
const RAIL_X := 0.036
static func stand(k: ArtKit) -> void:
	var zF := BODY_Z.x - PLY; var zR := BODY_Z.y   # (the middle of each leg's two plies)
	k.paint(C_PLY, 0.0, 0.62, WOOD, FY)
	for z: float in [zF, zR]:
		for e: float in [0.25, 0.75]:
			k.at(Vector3(0.0, STAND_Y - FOOT_T * e, z), Vector3(PI / 2.0, 0.0, 0.0)); k.extrude(ArtKit.rrect(0.118, 0.042, 0.006, 3), FOOT_T * 0.5, 0.0006, 1); k.pop()
	k.paint(C_PLY, 0.0, 0.62, WOOD, FX)
	for sx: float in [-1.0, 1.0]: BottleArt._side(k, rail_zy(), PLY, 0.0007, sx * RAIL_X)
## a rail of the stand side-on [z, y]: along the foot plates' tops, turned up at each end past the legs, lower between them
static func rail_zy() -> Array:
	var zF := BODY_Z.x - PLY; var zR := BODY_Z.y
	return [[zF - 0.0220, STAND_Y], [zF - 0.0220, -0.0895], [zF - 0.0190, -0.0862], [zF - 0.0140, -0.0850], [zF + 0.0160, -0.0850], [zF + 0.0220, -0.0862], [zF + 0.0280, -0.0900],
		[zF + 0.0360, -0.0932], [zF + 0.0460, -0.0942], [zR - 0.0460, -0.0942], [zR - 0.0360, -0.0932], [zR - 0.0280, -0.0900], [zR - 0.0220, -0.0862], [zR - 0.0160, -0.0850], [zR + 0.0140, -0.0850],
		[zR + 0.0190, -0.0862], [zR + 0.0220, -0.0895], [zR + 0.0220, STAND_Y]]
## a curved slot's outline round the axis: its middle line r off it from angle a0 to a1, hw its half width, its ends round
static func _kidney(r: float, a0: float, a1: float, hw: float, n := 8) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in n + 1: var a := lerpf(a0, a1, float(i) / n); out.push_back(Vector2(cos(a), sin(a)) * (r + hw))
	var c1 := Vector2(cos(a1), sin(a1)) * r
	for i in range(1, 6): var b := a1 + PI * float(i) / 6.0; out.push_back(c1 + Vector2(cos(b), sin(b)) * hw)
	for i in n + 1: var a := lerpf(a1, a0, float(i) / n); out.push_back(Vector2(cos(a), sin(a)) * (r - hw))
	var c0 := Vector2(cos(a0), sin(a0)) * r
	for i in range(1, 6): var b := a0 + PI + PI * float(i) / 6.0; out.push_back(c0 + Vector2(cos(b), sin(b)) * hw)
	return out
## the back plate's outline: round, an ear at each brass rod
static func back_outline(n := 96) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in n:
		var a := TAU * float(i) / n; var r := BACK_R
		for ra: float in ROD_A: var u := absf(angle_difference(a, ra)) / 0.21; r += 0.0085 * (0.5 + 0.5 * cos(PI * minf(u, 1.0)))
		out.push_back(Vector2(cos(a), sin(a)) * r)
	return out
## the bracket astride the back plate's top, side-on [z, y]: its rounded top over the top plate's tongue, its leg down
## behind the plate; the hook hung under the top plate behind the body (the spare bands hang in its slot)
const CHEEK_ZY := [[-0.0545, 0.0560], [-0.0545, 0.0730], [-0.0520, 0.0778], [-0.0470, 0.0796], [-0.0190, 0.0796], [-0.0140, 0.0778], [-0.0122, 0.0730], [-0.0122, 0.0350], [-0.0150, 0.0310],
	[-0.0200, 0.0300], [-0.0330, 0.0300], [-0.0360, 0.0330], [-0.0360, 0.0560]]
const HOOK_ZY := [[-0.1440, 0.0662], [-0.1440, 0.0480], [-0.1420, 0.0440], [-0.1380, 0.0420], [-0.1320, 0.0420], [-0.1285, 0.0440], [-0.1270, 0.0475], [-0.1270, 0.0545], [-0.1300, 0.0545],
	[-0.1300, 0.0490], [-0.1318, 0.0462], [-0.1375, 0.0462], [-0.1395, 0.0490], [-0.1395, 0.0662]]
const HOOK := Vector3(0.0, 0.0466, -0.1347)   # the bottom of the hook's slot
## behind the body: the back plate and the brass bushes in it, the bracket and the hook, the two brass rods and their nuts
static func back_frame(k: ArtKit) -> void:
	var hb := BACK_T * 0.5
	k.paint(C_PLY, 0.0, 0.62, WOOD, FZ)
	var hl: Array = [_hole(Vector2.ZERO, 0.0080, 16), _hole(Vector2(LAY.x, LAY.y), 0.0034, 10)]
	for a: float in ROD_A: hl.push_back(_hole(Vector2(cos(a), sin(a)) * ROD_R, 0.0021, 8))
	for i in 5: var wa := PI * 0.5 + TAU * float(i) / 5.0; hl.push_back(_kidney(0.0400, wa - 0.21, wa + 0.21, 0.0105))   # (five windows: the works seen turning from behind; a spoke down the middle of the bottom for the pinion's shaft)
	k.at(Vector3(0.0, 0.0, BACK_PLATE)); LaserArt._plate(k, back_outline(k.sides(96)), hl, BACK_T, 0.0007, 0.0003); k.pop()
	k.paint(C_BRASS, 0.92, 0.3, BRASS)
	_turned(k, [[0.0041, BACK_PLATE + hb + 0.0016], [0.0105, BACK_PLATE + hb + 0.0016], [0.0105, BACK_PLATE + hb], [0.0080, BACK_PLATE + hb], [0.0080, BACK_PLATE - hb], [0.0105, BACK_PLATE - hb],
		[0.0105, BACK_PLATE - hb - 0.0016], [AXLE_R, BACK_PLATE - hb - 0.0016]], 20)
	_turned(k, [[0.0024, BACK_PLATE + hb + 0.0012], [0.0052, BACK_PLATE + hb + 0.0012], [0.0052, BACK_PLATE - hb - 0.0012], [0.0024, BACK_PLATE - hb - 0.0012]], 12, LAY.x, LAY.y)
	k.paint(C_PLY, 0.0, 0.62, WOOD, FX)
	k.at(Vector3.ZERO, Vector3(0.0, PI / 2.0, 0.0)); LaserArt._plate(k, _zy(CHEEK_ZY), [_hole(Vector2(0.0240, 0.0500), 0.0022, 10)], PLY, 0.0007, 0.0003); k.pop()
	BottleArt._side(k, HOOK_ZY, PLY, 0.0006, 0.0)
	_screw(k, Vector3(-PLY * 0.5, 0.0392, -0.0240), Vector3(-1.0, 0.0, 0.0), 0.0034, 0.0015)
	var z0 := BODY_Z.y + PLY; var z1 := BACK_PLATE + hb
	for a: float in ROD_A:
		var p := _rz(ROD_R, a, 0.0)
		k.paint(C_BRASS, 0.92, 0.3, BRASS); _turned(k, [[0.0, z1 + 0.0053], [0.0019, z1 + 0.0050], [0.0019, z0 - PLY - 0.0050]], 8, p.x, p.y)
		for q: Array in [[z0, 1.0], [z1 - BACK_T, -1.0], [z1, 1.0]]: BottleArt._hex(k, Vector3(p.x, p.y, float(q[0])), Vector3(0.0, 0.0, float(q[1])), 0.0040, 0.0030)
static func frame(k: ArtKit) -> void: body(k); handle(k); stand(k); back_frame(k)
## the spare bands hung on the hook (about the hook's slot: they swing from it)
static func spare(k: ArtKit) -> void:
	for i in 5:
		var path := PackedVector3Array(); var m := 18; var len := 0.028 + 0.003 * (i % 3); var wide := 0.0120 + 0.0016 * (i % 2); var z := 0.0012 * (i - 2.0)
		for j in m:
			var a := TAU * float(j) / m; var down := (1.0 - cos(a)) * 0.5 * len; var sn := sin(a)
			path.push_back(Vector3(signf(sn) * sqrt(absf(sn)) * wide * 0.5, 0.0012 - down, z + 0.0010 * sin(a * 2.0 + i)))
		var c := C_RED if i % 2 == 1 else (C_TAN if i == 0 else C_TAN.lightened(0.10))
		k.paint(c, 0.0, 0.46, RUBBER, 0, 0.0 if c == C_RED else 1.0)
		k.sweep(path, ArtKit.rrect(0.0026, 0.0013, 0.0006, 1), Vector2.ONE, Vector3(0.0, 0.0, 1.0), true, false, true, 0.0, PackedFloat32Array(), true)

# ---------------- the crank and its gears ----------------
## the crank's arm from the back: round its hub, narrower round the knob's pin
static func arm_outline() -> PackedVector2Array:
	var out := PackedVector2Array(); var r0 := 0.0120; var r1 := 0.0100; var a := asin((r0 - r1) / CRANK_R)
	for i in 13: var t := -a + (PI + 2.0 * a) * float(i) / 12.0; out.push_back(Vector2(cos(t), sin(t)) * r0)
	for i in 13: var t := PI + a + (PI - 2.0 * a) * float(i) / 12.0; out.push_back(Vector2(0.0, -CRANK_R) + Vector2(cos(t), sin(t)) * r1)
	return out
## the crank about the axis, its arm hanging down: its shaft and gear, the brass sleeve, the arm (two plies), the bolt's
## dome, the knob on its pin
static func crank(k: ArtKit) -> void:
	k.paint(C_STEEL, 0.85, 0.34, STEEL); _turned(k, [[0.0040, ARM_T * 0.5 + 0.0006], [0.0040, BACK_PLATE - BACK_T * 0.5 - 0.004]], 10)
	_brass_gear(k, T_CRANK, CRANK_GEAR_Z, 0.005, -PI * 0.5, 0.0, [[0.0135, 0.0048, 5]])
	k.paint(C_BRASS, 0.92, 0.28, BRASS)
	_turned(k, [[0.0060, -ARM_T * 0.5], [0.0085, -ARM_T * 0.5], [0.0085, -0.0092], [0.0074, -0.0100], [0.0074, -0.0150], [0.0085, -0.0158], [0.0085, -0.0250], [0.0105, -0.0258],
		[0.0105, CRANK_GEAR_Z + 0.0025], [0.0060, CRANK_GEAR_Z + 0.0025]], 22)
	k.paint(C_PLY, 0.0, 0.6, WOOD, FZ)
	for z: float in [-ARM_T * 0.25, ARM_T * 0.25]: k.at(Vector3(0.0, 0.0, z)); k.extrude(arm_outline(), ARM_T * 0.5, 0.0006, 1); k.pop()
	k.paint(C_STEEL, 0.85, 0.3, STEEL); _turned(k, [[0.0050, ARM_T * 0.5 + 0.0008], [0.0078, ARM_T * 0.5 + 0.0008], [0.0078, ARM_T * 0.5]], 16); k.dome(Vector3(0.0, 0.0, ARM_T * 0.5 + 0.0008), Vector3(0.0, 0.0, 1.0), 0.0056, 0.0034, 14)
	var kz := ARM_T * 0.5
	k.paint(C_STEEL, 0.85, 0.34, STEEL); _turned(k, [[0.0052, kz + 0.0012], [0.0052, kz]], 12, 0.0, -CRANK_R)
	k.paint(C_BEECH.darkened(0.06), 0.0, 0.36, BEECH)
	var prof: Array = []
	for q: Array in [[0.0, KNOB_L], [0.0056, KNOB_L - 0.0006], [0.0086, KNOB_L - 0.0030], [0.0099, KNOB_L - 0.0070], [0.0100, KNOB_L - 0.0105], [0.0094, KNOB_L - 0.0150], [0.0080, KNOB_L - 0.0205],
			[0.0069, KNOB_L - 0.0265], [0.0064, KNOB_L - 0.0330], [0.0066, KNOB_L - 0.0385], [0.0072, KNOB_L - 0.0425], [0.0072, 0.0012]]: prof.push_back([q[0], kz + float(q[1])])
	_turned(k, prof, 22, 0.0, -CRANK_R)
## the shaft under the main one (about its own axis): the pinion the crank's gear turns, the gear that turns the drive gear
static func lay(k: ArtKit) -> void:
	k.paint(C_BRASS, 0.92, 0.3, BRASS); _turned(k, [[0.0024, CRANK_GEAR_Z + 0.006], [0.0024, DRIVE_Z - 0.005]], 10)
	_brass_gear(k, T_PIN, CRANK_GEAR_Z, 0.005, PI * 0.5 + PI / T_PIN); _brass_gear(k, T_LAY, DRIVE_Z, 0.005, PI * 0.5)
	k.paint(C_BRASS, 0.92, 0.3, BRASS); _turned(k, [[0.0024, DRIVE_Z + 0.0055], [0.0046, DRIVE_Z + 0.0055], [0.0046, DRIVE_Z + 0.0025]], 12)
## the drive gear on the main shaft, behind the big gear: it takes the barrels round through the ratchet in its boss
static func drive(k: ArtKit) -> void:
	_brass_gear(k, T_DRIVE, DRIVE_Z, 0.005, -PI * 0.5 + PI / T_DRIVE, AXLE_R)
	k.paint(C_BRASS, 0.92, 0.3, BRASS); _turned(k, [[AXLE_R + 0.0002, DRIVE_Z + 0.0105], [0.0105, DRIVE_Z + 0.0105], [0.0105, DRIVE_Z + 0.0025]], 18)
## one of the small gears in the body's sides (about its own pin): the gear the big one turns, a little pinion beside it
static func planet(k: ArtKit) -> void:
	_brass_gear(k, T_PLANET, 0.0, 0.005, 0.0); _brass_gear(k, 8, 0.0062, 0.004, 0.2)
	k.paint(C_STEEL, 0.85, 0.34, STEEL); _turned(k, [[0.0, 0.0122], [0.0016, 0.0120], [0.0016, -0.0125], [0.0, -0.0127]], 8)
## the thin wheel poking out of the body's lower left (about its own pin): its teeth, its holes, the bolt's round heads at
## its hub. Nine holes: it turns 40 degrees more than a whole turn for each turn of the barrels (40 teeth on 36), so it
## looks the same whenever the barrels are back where they were (a reload leaves them a whole number of turns on)
const WHEEL_HOLES := 9
static func wheel(k: ArtKit) -> void:
	_brass_gear(k, T_WHEEL, 0.0, 0.003, 0.0, 0.0, [[0.0165, 0.0037, WHEEL_HOLES]])
	k.paint(C_BRASS, 0.92, 0.3, BRASS); _turned(k, [[0.0030, 0.0030], [0.0062, 0.0030], [0.0062, -0.0030], [0.0030, -0.0030]], 14)
	k.paint(C_STEEL, 0.85, 0.3, STEEL)
	for sz: float in [-1.0, 1.0]: k.dome(Vector3(0.0, 0.0, sz * 0.0030), Vector3(0.0, 0.0, sz), 0.0034, 0.0020, 12)

# ---------------- your hands ----------------
## your left hand under the stand, round its left rail between the legs (gloved, the fingers bare from their middles): its
## palm against the rail's outside, the four fingers under the rail and up its inside (the first finger foremost), the
## thumb over its top; its forearm back and out to your left
const GRIP := Vector3(-RAIL_X, -0.1050, -0.2400)   # the rail's middle where it is held
static func left_hand(k: ArtKit) -> void:
	var c := GRIP; var up := Vector3(0.0, 0.0, 1.0)
	k.paint(CapArt.C_GLOVE, 0.0, 0.55, GLOVE)
	CapArt._band(k, [[c + Vector3(-0.0200, -0.0170, 0.0000), 0.024, 0.086], [c + Vector3(-0.0390, -0.0240, 0.0060), 0.029, 0.090], [c + Vector3(-0.0580, -0.0300, 0.0160), 0.031, 0.080],
		[c + Vector3(-0.0740, -0.0350, 0.0270), 0.030, 0.048]], up, 2.6, Vector2(0.8, 0.0))   # (its wrist end inside the wrist)
	var fz := [-0.0320, -0.0110, 0.0100, 0.0290]; var fr := [0.0104, 0.0108, 0.0103, 0.0090]
	for i in 4:
		var s: float = float(fr[i]) / 0.0104; var pts: Array = []; var rs: Array = []
		for p: Vector2 in [Vector2(-0.0250, -0.0120), Vector2(-0.0150, -0.0200), Vector2(-0.0010, -0.0215), Vector2(0.0115, -0.0165), Vector2(0.0138, -0.0040), Vector2(0.0120, 0.0080)]:
			pts.push_back(c + Vector3(p.x, p.y, float(fz[i]) - 0.35 * (p.x + 0.0250)))
		for r: float in [0.0104, 0.0101, 0.0098, 0.0095, 0.0091, 0.0085]: rs.push_back(r * s)
		if i == 3: pts.pop_back(); rs.pop_back()   # (the little finger shorter)
		CapArt._finger(k, pts, rs, 0.42, c + Vector3(0.0, 0.0, float(fz[i])))
	CapArt._finger(k, [c + Vector3(-0.0330, 0.0020, -0.0500), c + Vector3(-0.0200, 0.0150, -0.0460), c + Vector3(-0.0050, 0.0215, -0.0400), c + Vector3(0.0100, 0.0200, -0.0340)],
		[0.0132, 0.0124, 0.0116, 0.0104], 0.34, c + Vector3(0.0, 0.0, -0.040))
	var w0 := c + Vector3(-0.0740, -0.0350, 0.0280); var d := Vector3(-0.62, -0.30, 0.72).normalized()
	CapArt._arm(k, [w0 - d * 0.014, w0 + d * 0.036, w0 + d * 0.070], [w0 + d * 0.069, w0 + d * 0.094], [w0 + d * 0.097, w0 + d * 0.21, w0 + d * 0.33], Vector3(0.3, 0.9, 0.2).normalized())
## your right hand on the crank's knob (about the knob's middle, the arm hanging down): from behind it, the thumb on its
## left, the first two fingers over its top and right, the others curled under; its forearm back to your right
const R_ARM := Vector3(0.20, -0.30, 0.93)   # ...the forearm's way from the wrist
static func right_hand(k: ArtKit) -> void:
	var o := Vector3(0.0, 0.0, -0.030 + ARM_T * 0.5)   # (the knob's root, from its middle)
	var P := func(x: float, y: float, z: float) -> Vector3: return o + Vector3(x, y, z)
	k.paint(CapArt.C_GLOVE, 0.0, 0.55, GLOVE)
	CapArt._band(k, [[P.call(0.0100, 0.0050, 0.0800), 0.024, 0.074], [P.call(0.0125, 0.0010, 0.0990), 0.031, 0.084], [P.call(0.0160, -0.0050, 0.1210), 0.032, 0.078], [P.call(0.0195, -0.0110, 0.1440), 0.030, 0.048]],
		Vector3(0.74, -0.67, 0.0), 2.6, Vector2(0.8, 0.0))
	CapArt._finger(k, [P.call(-0.0100, 0.0270, 0.0830), P.call(-0.0060, 0.0285, 0.0590), P.call(-0.0010, 0.0215, 0.0370), P.call(0.0015, 0.0128, 0.0230)], [0.0103, 0.0099, 0.0094, 0.0087], 0.45, P.call(0.0, -0.010, 0.060))
	CapArt._finger(k, [P.call(0.0130, 0.0235, 0.0850), P.call(0.0200, 0.0210, 0.0610), P.call(0.0195, 0.0120, 0.0400), P.call(0.0128, 0.0035, 0.0262)], [0.0107, 0.0103, 0.0098, 0.0090], 0.45, P.call(-0.010, -0.010, 0.060))
	CapArt._finger(k, [P.call(0.0300, 0.0085, 0.0880), P.call(0.0335, -0.0020, 0.0660), P.call(0.0270, -0.0118, 0.0470), P.call(0.0118, -0.0120, 0.0350)], [0.0102, 0.0098, 0.0094, 0.0087], 0.46, P.call(0.004, 0.004, 0.066))
	CapArt._finger(k, [P.call(0.0365, -0.0110, 0.0910), P.call(0.0375, -0.0235, 0.0730), P.call(0.0300, -0.0295, 0.0570), P.call(0.0175, -0.0240, 0.0480)], [0.0090, 0.0087, 0.0084, 0.0078], 0.48, P.call(0.012, -0.006, 0.078))
	CapArt._finger(k, [P.call(-0.0200, -0.0060, 0.0980), P.call(-0.0255, 0.0000, 0.0740), P.call(-0.0205, 0.0020, 0.0510), P.call(-0.0122, 0.0008, 0.0330)], [0.0132, 0.0124, 0.0116, 0.0104], 0.34, P.call(0.012, 0.0, 0.066))
	var w0: Vector3 = P.call(0.0200, -0.0120, 0.1470); var d := R_ARM.normalized()
	CapArt._arm(k, [w0 - d * 0.014, w0 + d * 0.034, w0 + d * 0.068], [w0 + d * 0.067, w0 + d * 0.092], [w0 + d * 0.095, w0 + d * 0.21, w0 + d * 0.33], Vector3(0.6, 0.8, 0.0).normalized())
## ...as it loads the bands: pinching (CapArt.left_pinch's shape as it stands: fingers along -z, the thumb on +y, the palm
## toward -x is a right hand), its sleeve longer (your arm reaches out to the barrels' tips: its end is never in sight)
const PINCH_ARM := Vector3(-0.035, 0.263, 0.964)   # the way its forearm lies in its own frame
static func right_pinch(k: ArtKit) -> void:
	CapArt.left_pinch(k)
	var p0 := Vector3(-0.0206, 0.0550, 0.400)
	k.paint(CapArt.C_SLEEVE, 0.0, 0.95, PLAIN); BottleArt._limb(k, [p0, p0 + PINCH_ARM * 0.27], 0.0403, 0.0430, 18)

# ---------------- the materials ----------------
## the toy's make: plywood (birch: pale faces with a fine long grain; where the laser cut it, burnt brown with the plies'
## lines across the edge), beech (turned dowels: fine flecks along the grain; extra: the groove burnt round a tip), brass
## (turned: fine rings round its axis, worn bright at its edges), zinc screws, rubber (extra: the tan bands, a little light
## through them), the glove's leather, skin (a nail: extra), the dark of a screw's cross; lit by the place's own light
## with a soft studio in its reflections. In your hands: it marks its pixels as the rest of the gun's (MoonShadow.HAND)
const SHADER := """
shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx, shadows_disabled;
%s
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform float env_k = 0.9;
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
void vertex() {
	opos = VERTEX; onrm = NORMAL;
}
void fragment() {
	vec3 base = lin(COLOR.rgb); float metal = UV.x; float rough = UV.y; float extra = COLOR.a;
	int pat = int(UV2.x + 0.5); int grp = int(UV2.y + 0.5);
	float near_k = 1.0 - smoothstep(1.6, 3.2, length(VERTEX));   // the fine detail only close up
	vec3 on = normalize(onrm);
	vec4 nz = tri(opos * 16.0, on); vec4 fz = tri(opos * vec3(70.0, 70.0, 22.0), on);
	float edge = clamp(length(fwidth(NORMAL)) * 2.6 - 0.22, 0.0, 1.0) * near_k;
	vec3 glow = vec3(0.0);
	if (pat == 1) {   // plywood: a face, or an edge the laser cut
		vec3 ax = grp == 0 ? vec3(1.0, 0.0, 0.0) : grp == 1 ? vec3(0.0, 1.0, 0.0) : grp == 2 ? vec3(0.0, 0.0, 1.0) : grp == 3 ? vec3(0.7071, 0.7071, 0.0) : vec3(0.7071, -0.7071, 0.0);
		float cut = grp == 5 ? 1.0 : smoothstep(0.03, 0.5, 1.0 - abs(dot(on, ax)));
		vec3 gd = grp == 2 ? vec3(1.0, 0.0, 0.0) : vec3(0.0, 0.0, 1.0);   // the face's grain: along the gun, across a disc
		vec3 ac = normalize(cross(ax, gd));
		float u = dot(opos, gd); float v = dot(opos, ac);
		float streak = texture(noise_tex, vec2(u * 4.0 + 0.11, v * 55.0)).r; float fig = texture(noise_tex, vec2(u * 1.6 + 0.3, v * 7.0)).b;
		float pore = texture(noise_tex, vec2(u * 22.0, v * 420.0)).g;
		float ray = texture(noise_tex, vec2(u * 2.3 + 0.61, v * 150.0)).g;
		vec3 face = base * (0.88 + 0.18 * fig) * (1.0 - smoothstep(0.45, 0.9, streak) * 0.16);
		face = mix(face, face * vec3(0.72, 0.6, 0.5), smoothstep(0.80, 0.92, ray) * 0.5);   // (a dark streak here and there along the grain)
		face *= 1.0 - (1.0 - smoothstep(0.06, 0.2, pore)) * 0.10 * near_k;
		float d = grp == 5 ? atan(opos.y, opos.x) * 0.0593 : dot(opos, ax);
		float ply = fract(d / 0.0013 + 0.25);
		float line = smoothstep(0.0, 0.22, ply) * (1.0 - smoothstep(0.72, 1.0, ply));
		vec3 burnt = vec3(0.102, 0.036, 0.014) * (0.62 + 0.75 * line * mix(1.0, 0.6, 1.0 - near_k)) * (0.8 + 0.4 * nz.b);
		base = mix(face, burnt, cut);
		base = mix(base, base * 0.82, (1.0 - cut) * edge * 0.5);   // (scorched a little where a face meets its cut)
		rough = mix(rough, 0.84, cut);
	} else if (pat == 2) {   // beech: turned, fine flecks along its grain (extra: the groove burnt round a dowel's tip)
		vec3 gd = grp == 2 ? vec3(1.0, 0.0, 0.0) : vec3(0.0, 0.0, 1.0);
		float u = dot(opos, gd); vec3 q = opos - gd * u; float v = q.x * 1.3 + q.y + q.z * 0.7;
		float fl = texture(noise_tex, vec2(u * 34.0, v * 640.0)).g; float st = texture(noise_tex, vec2(u * 3.0 + 0.2, v * 80.0)).r;
		base *= 0.93 + 0.12 * nz.b;
		base *= 1.0 - smoothstep(0.5, 0.88, st) * 0.10;
		base = mix(base, base * 0.74, (1.0 - smoothstep(0.05, 0.17, fl)) * 0.4 * near_k * (1.0 - extra));
		if (extra > 0.5) { base *= 0.8 + 0.3 * fz.b; rough = 0.8; }
		else rough = clamp(rough + (st - 0.5) * 0.12, 0.2, 0.8);
	} else if (pat == 3) {   // brass: turned, worn bright at its edges
		float rr = length(opos.xy);
		float ring = texture(noise_tex, vec2(rr * 260.0, opos.z * 30.0 + 0.2)).r;
		base *= 0.86 + 0.2 * nz.b + 0.08 * ring;
		base = mix(base, vec3(0.92, 0.74, 0.36), edge * 0.5);
		rough = clamp(rough + (ring - 0.5) * 0.22 + (nz.r - 0.5) * 0.12, 0.16, 0.7);
	} else if (pat == 4) {   // zinc: bright, a little grey bloom
		base *= 0.9 + 0.14 * nz.b;
		rough = clamp(rough + (fz.g - 0.5) * 0.2, 0.15, 0.7);
	} else if (pat == 5) {   // rubber (extra: tan, a little light through it)
		base *= 0.9 + 0.14 * nz.b;
		glow += base * (0.03 + 0.10 * extra);
		rough = clamp(rough + (fz.b - 0.5) * 0.1, 0.25, 0.7);
	} else if (pat == 7) {   // the glove's leather
		base *= 0.85 + 0.3 * fz.b * near_k; rough = clamp(rough + (fz.b - 0.5) * 0.3, 0.05, 1.0);
		base = mix(base, base * 2.2, edge * 0.6);
	} else if (pat == 8) {   // skin (a nail: extra)
		base *= 0.92 + 0.14 * nz.b + 0.06 * fz.g * near_k;
		base = mix(base, base * vec3(1.08, 0.9, 0.88), smoothstep(0.55, 0.8, nz.r) * 0.45);
		if (extra > 0.5) { rough = 0.26; base *= 1.04; }
	} else if (pat == 9) {   // the dark of a screw's cross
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

# ---------------- the gatling in your hands ----------------
static func _band_mesh(n: int, kind: int) -> ArrayMesh:
	return M4Art.built("gt_bands%d_%d" % [n, kind], func(k: ArtKit) -> void: bands(k, n, kind)) if n > 0 else null
static func build() -> Node3D:
	var g := Node3D.new(); var art := mat(); g.set_meta("mat", art)
	BottleArt._mi(g, "gt_frame", frame, art, "frame")
	var R := Node3D.new(); R.name = "rotor"; g.add_child(R)
	BottleArt._mi(R, "gt_rotor", rotor, art, "barrels")
	for i in N:
		var b := MeshInstance3D.new(); b.name = "bands%d" % i; b.mesh = _band_mesh(LOOPS, i % 2); b.material_override = art; b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		b.rotation.z = STEP * i; b.set_meta("n", LOOPS); R.add_child(b)
	for i in N:
		var p := BottleArt._mi(g, "gt_planet", planet, art, "planet%d" % i); p.position = face_n(i) * PLANET_R + Vector3(0.0, 0.0, SUN_Z)
	BottleArt._mi(g, "gt_wheel", wheel, art, "wheel").position = _rz(WHEEL2_R, WHEEL2_A, WHEEL2_Z)
	BottleArt._mi(g, "gt_crank", crank, art, "crank"); BottleArt._mi(g, "gt_lay", lay, art, "lay").position = LAY; BottleArt._mi(g, "gt_drive", drive, art, "drive")
	BottleArt._mi(g, "gt_spare", spare, art, "spare").position = HOOK
	var fl := BottleArt._mi(g, "gt_fly0", func(k: ArtKit) -> void: loose(k, C_TAN), art, "fly"); fl.visible = false; fl.set_meta("no_clear", true)
	BottleArt._mi(g, "gt_lhand", left_hand, art, "lhand")
	BottleArt._mi(g, "gt_rhand", right_hand, art, "rhand").position = KNOB
	var H := Node3D.new(); H.name = "pinch"; g.add_child(H); H.visible = false
	BottleArt._mi(H, "gt_rpinch", right_pinch, art, "hand").set_meta("no_clear", true)
	BottleArt._mi(H, "gt_bunch", bunch, art, "bunch").set_meta("no_clear", true)
	var pl := BottleArt._mi(g, "gt_strands", strands, art, "pull"); pl.visible = false; pl.set_meta("no_clear", true)
	pose(g, -1.0, float(MAG), float(MAG), 9.0)
	return g

## 0 before a, 1 after b, eased between
static func _k(f: float, a: float, b: float) -> float: return BottleArt._ease((f - a) / (b - a))
## the bands barrel i has let go once n shots are fired from a full gatling (they go in turn, barrel 0 first)
static func fired(i: int, n: int) -> int: return maxi(0, (n - i + N - 1) / N)
## ...the bands still on it (per: what a full barrel carries), and the loops drawn for them (none without a band)
static func left_on(i: int, n: int, per: float) -> float: return maxf(0.0, per - fired(i, n))
static func loops_for(left: float, per: float) -> int: return clampi(ceili(left * LOOPS / maxf(per, 1.0) - 1e-4), 0, LOOPS)
## how far round the barrels are, in barrels (STEP each), s seconds after shot n: on to the next barrel by the next shot's
## time, then a shiver as they stop at it
const SETTLE := 0.32
static func turned(n: int, s: float) -> float:
	if n <= 0: return 0.0
	if s < RATE: return n - 1.0 + s / RATE
	var q := s - RATE
	return float(n) + (0.10 * exp(-q * 16.0) * sin(q * 46.0) if q < SETTLE else 0.0)
# a reload (of RELOAD): the gatling is brought up before you, its muzzle up (hold: over HOLD_IN, down again over HOLD_OUT);
# your right hand lets the knob go and drops out of sight (R_OFF) while the barrels run on round to the first (R_SPIN: as
# many places as it takes); it comes up with a bunch of bands (R_FETCH); then for each barrel (R_EACH of the reload, from
# R_LOAD): a band's end hooked on the peg (C_HOOK), the band drawn forward along the dowel (C_PULL), let snap into the
# groove at its tip (C_SNAP), the hand back as the barrels are knocked on a place (C_TURN); then the hand away (R_BACK),
# on the knob again (R_KNOB) and the crank wound back to its start (R_WIND), its ratchet clicking
const HOLD_IN := Vector2(0.0, 0.10)
const HOLD_OUT := Vector2(0.88, 0.99)
const HOLD_POS := Vector3(-0.086, -0.157, 0.18)    # held up to be loaded: where from its place at your hip, and how turned
const HOLD_ROT := Vector3(0.721, -0.38, 0.463)     # (its muzzle up before you, its top and right side toward you)
const R_OFF := Vector2(0.02, 0.06)
const R_SPIN := Vector2(0.04, 0.12)
const R_FETCH := Vector2(0.10, 0.165)
const R_LOAD := 0.17
const R_EACH := 0.09
const C_HOOK := 0.24
const C_PULL := Vector2(0.24, 0.66)
const C_SNAP := 0.66
const C_TURN := Vector2(0.70, 0.98)
const R_BACK := Vector2(0.89, 0.92)
const R_KNOB := Vector2(0.925, 0.945)
const R_WIND := Vector2(0.945, 0.99)
const PEG_AT := Vector3(0.7071068 * (FLANGE_R + 0.0035), 0.7071068 * (FLANGE_R + 0.0035), PEG_Z)    # the top barrel's peg (a place on from the top): a band's back end goes on it
const HOOK_AT := Vector3(0.7071068 * (FLANGE_R + 0.0190), 0.7071068 * (FLANGE_R + 0.0190), PEG_Z - 0.004)   # ...your fingers as they hook it on, a little out from the peg
const PULL_TO := Vector3(0.0, PITCH + 0.026, NOTCH_Z - 0.008)   # ...and where they let the band's other end go: just past the top barrel's tip
const ARM_LOAD := Vector3(0.47, -0.03, 0.88)       # your right forearm's way from your fingertips as it loads (held up: toward the lower right of what you see)
const THUMB := Vector3(-0.93, -0.25, 0.10)         # ...its thumb: to the left, the back of your hand toward you
const OFF := Vector3(0.226, -0.253, 0.073)         # where your right hand is out of sight while the gatling is held up (it comes up from here)
const KNOB_OFF := Vector3(0.09, -0.23, 0.14)       # ...and where it drops to from the knob, the gatling at your hip
## its reload's sounds as it goes (Toys.RELOAD_SND: [how far through, the sound, a step's tag]): swung up; the barrels running
## on to the first ("spin": only if they were not there); for each barrel the band's end hooked on, the band drawn out, let
## snap into the groove, the barrels knocked on a place; your hand on the knob again, the crank wound back
const RELOAD_SND := [[0.005, "toy_gswing"], [R_SPIN.x, "toy_gspin", "spin"],
	[R_LOAD + R_EACH * 0.0 + R_EACH * 0.10, "toy_ghook"], [R_LOAD + R_EACH * 0.0 + R_EACH * C_PULL.x, "toy_gdraw"], [R_LOAD + R_EACH * 0.0 + R_EACH * C_SNAP, "toy_gsnap"], [R_LOAD + R_EACH * 0.0 + R_EACH * 0.84, "toy_gknock"],
	[R_LOAD + R_EACH * 1.0 + R_EACH * 0.10, "toy_ghook"], [R_LOAD + R_EACH * 1.0 + R_EACH * C_PULL.x, "toy_gdraw"], [R_LOAD + R_EACH * 1.0 + R_EACH * C_SNAP, "toy_gsnap"], [R_LOAD + R_EACH * 1.0 + R_EACH * 0.84, "toy_gknock"],
	[R_LOAD + R_EACH * 2.0 + R_EACH * 0.10, "toy_ghook"], [R_LOAD + R_EACH * 2.0 + R_EACH * C_PULL.x, "toy_gdraw"], [R_LOAD + R_EACH * 2.0 + R_EACH * C_SNAP, "toy_gsnap"], [R_LOAD + R_EACH * 2.0 + R_EACH * 0.84, "toy_gknock"],
	[R_LOAD + R_EACH * 3.0 + R_EACH * 0.10, "toy_ghook"], [R_LOAD + R_EACH * 3.0 + R_EACH * C_PULL.x, "toy_gdraw"], [R_LOAD + R_EACH * 3.0 + R_EACH * C_SNAP, "toy_gsnap"], [R_LOAD + R_EACH * 3.0 + R_EACH * 0.84, "toy_gknock"],
	[R_LOAD + R_EACH * 4.0 + R_EACH * 0.10, "toy_ghook"], [R_LOAD + R_EACH * 4.0 + R_EACH * C_PULL.x, "toy_gdraw"], [R_LOAD + R_EACH * 4.0 + R_EACH * C_SNAP, "toy_gsnap"], [R_LOAD + R_EACH * 4.0 + R_EACH * 0.84, "toy_gknock"],
	[R_LOAD + R_EACH * 5.0 + R_EACH * 0.10, "toy_ghook"], [R_LOAD + R_EACH * 5.0 + R_EACH * C_PULL.x, "toy_gdraw"], [R_LOAD + R_EACH * 5.0 + R_EACH * C_SNAP, "toy_gsnap"], [R_LOAD + R_EACH * 5.0 + R_EACH * 0.84, "toy_gknock"],
	[R_LOAD + R_EACH * 6.0 + R_EACH * 0.10, "toy_ghook"], [R_LOAD + R_EACH * 6.0 + R_EACH * C_PULL.x, "toy_gdraw"], [R_LOAD + R_EACH * 6.0 + R_EACH * C_SNAP, "toy_gsnap"], [R_LOAD + R_EACH * 6.0 + R_EACH * 0.84, "toy_gknock"],
	[R_LOAD + R_EACH * 7.0 + R_EACH * 0.10, "toy_ghook"], [R_LOAD + R_EACH * 7.0 + R_EACH * C_PULL.x, "toy_gdraw"], [R_LOAD + R_EACH * 7.0 + R_EACH * C_SNAP, "toy_gsnap"], [R_LOAD + R_EACH * 7.0 + R_EACH * 0.84, "toy_gknock"],
	[(R_KNOB.x + R_KNOB.y) * 0.5, "toy_gtake"], [R_WIND.x, "toy_gwind"]]
## the places the barrels must be flicked on as a reload begins, n shots fired: on to the first barrel
static func spin_for(n: int) -> int: return (N - n % N) % N
## whether a reload's step (Toys.RELOAD_SND's third field) is done: "spin" only if the barrels are not at the first
static func reload_step(tag: String, mag: float) -> bool:
	if tag == "spin": return spin_for(MAG - int(mag)) > 0
	return true
## which barrel is being loaded f of the way through a reload (-1: none yet, N: all done), and how far through its turn
static func cycle_at(f: float) -> Vector2:
	if f < R_LOAD: return Vector2(-1.0, 0.0)
	var c := (f - R_LOAD) / R_EACH
	return Vector2(float(N), 0.0) if c >= float(N) else Vector2(floorf(c), c - floorf(c))
## your right hand pinching (the pinch at its fingertips, its forearm along arm, its thumb toward th)
static func _pinch(at: Vector3, arm: Vector3, th: Vector3) -> Transform3D:
	var a := arm.normalized(); var t := (th - a * th.dot(a)).normalized(); var rise := atan2(PINCH_ARM.y, PINCH_ARM.z)   # (its forearm rises toward its thumb's side in its own frame)
	var z := a * cos(rise) - t * sin(rise); var y := t * cos(rise) + a * sin(rise)
	return Transform3D(Basis(y.cross(z), y, z), at)
static func _load(at: Vector3) -> Transform3D: return _pinch(at, ARM_LOAD, THUMB)
## ...on its way up from out of sight to at (u 0: out of sight, 1: there)
static func _from_off(at: Transform3D, u: float) -> Transform3D:
	var off := Transform3D(Basis.from_euler(Vector3(0.35, 0.0, 0.5)) * at.basis, OFF)
	return off.interpolate_with(at, u)
## the knob's middle, the crank turned c (radians: forward is clockwise from behind)
static func knob_at(c: float) -> Vector3: return Vector3(-sin(c) * CRANK_R, -cos(c) * CRANK_R, KNOB.z)

## how it looks now: f how far a reload has got (-1: not reloading), mag the bands left of max_mag, s the seconds since the
## last shot (it goes on counting through a reload). Returns what it shows, for the checks: {turned (the barrels: how many
## places round, STEP each), crank (its turn, radians, forward), loops (the loops drawn on each barrel), top (the barrel at
## the top), fly (the band just let go, seen leaving the tip), hand (your right: "crank", "load" or "none"), pull (a bunch
## being drawn along the top barrel: how far, 0..1; -1 none), loading (the barrel being loaded; -1 none)}
static func pose(g: Node3D, f: float, mag: float, max_mag: float, s: float) -> Dictionary:
	var rl := f >= 0.0; var n := maxi(0, int(round(max_mag - mag))); var per := max_mag / N
	var tn := turned(n, s); var ck := tn * STEP / GEAR; var loops: Array = []; var pull := -1.0; var loading := -1
	for i in N: loops.push_back(loops_for(left_on(i, n, per), per))
	var hand := "crank"; var HX := Transform3D.IDENTITY; var drive_a := ck * GEAR; var away := 0.0   # (away: how far your right hand has dropped from the knob)
	if rl:
		var sp := spin_for(n); var cy := cycle_at(f); var done := int(cy.x) if cy.x >= 0.0 else 0; var u := cy.y
		tn += sp * _k(f, R_SPIN.x, R_SPIN.y) + float(mini(done, N)) + (_k(u, C_TURN.x, C_TURN.y) if cy.x >= 0.0 and cy.x < N else 0.0)
		for i in N:
			if i < done or (i == done and cy.x >= 0.0 and u >= C_SNAP): loops[i] = LOOPS
		var wind := 1.0 - _k(f, R_WIND.x, R_WIND.y); var c0 := fposmod(ck, TAU); ck = c0 * wind; drive_a = ck * GEAR   # (wound back the way it came: the ratchet lets the drive gear go back alone)
		var hook := _load(HOOK_AT); var far := _load(PULL_TO)
		if f < R_OFF.y: away = _k(f, R_OFF.x, R_OFF.y)
		elif f < R_FETCH.x: hand = "none"
		elif f < R_LOAD: hand = "load"; HX = _from_off(hook, _k(f, R_FETCH.x, R_FETCH.y))   # (up with the bunch)
		elif cy.x < N:
			hand = "load"; loading = done
			if u < C_HOOK: HX = hook; HX.origin += (PEG_AT - HOOK_AT) * (0.45 * sin(u / C_HOOK * PI))   # (a dip in to the peg as the band's end goes on it)
			elif u < C_SNAP: pull = _k(u, C_PULL.x, C_PULL.y); HX = hook.interpolate_with(far, pull)
			else: var v := _k(u, C_SNAP + 0.03, 1.0); HX = far.interpolate_with(hook, v); HX.origin += Vector3(0.010, 0.014, 0.0) * sin(v * PI)   # (back over the bands just laid)
		elif f < R_BACK.y: hand = "load"; HX = _from_off(hook, 1.0 - _k(f, R_BACK.x, R_BACK.y))
		elif f < R_KNOB.x: hand = "none"
		else: away = 1.0 - _k(f, R_KNOB.x, R_KNOB.y)
	var rot := -tn * STEP   # (clockwise from behind)
	var R: Node3D = g.get_node("rotor"); R.rotation.z = rot
	for i in N:
		var b: MeshInstance3D = R.get_node("bands%d" % i)
		if int(b.get_meta("n", -1)) != int(loops[i]): b.mesh = _band_mesh(int(loops[i]), i % 2); b.set_meta("n", int(loops[i]))
		b.visible = int(loops[i]) > 0
	for i in N: (g.get_node("planet%d" % i) as Node3D).rotation.z = STEP * i + PI + PI / T_PLANET - rot * T_SUN / T_PLANET
	(g.get_node("wheel") as Node3D).rotation.z = WHEEL2_A + PI - rot * T_SUN2 / T_WHEEL
	(g.get_node("crank") as Node3D).rotation.z = -ck; (g.get_node("lay") as Node3D).rotation.z = ck * T_CRANK / T_PIN; (g.get_node("drive") as Node3D).rotation.z = -drive_a
	# the band just let go, seen leaving the top barrel's tip; the spare bands on the hook swing a little as it fires
	var fly := not rl and n > 0 and s < FLY_T; var F: Node3D = g.get_node("fly"); F.visible = fly
	if fly: F.position = TOP + Vector3(0.0, 0.004, -0.05 - s * FLY_V); F.rotation = Vector3(0.0, 0.0, s * 40.0)
	var sw := 0.10 * exp(-s * 5.0) * sin(s * 31.0) if s < 1.2 else 0.0
	(g.get_node("spare") as Node3D).rotation.x = sw
	# your right hand: on the knob, going round with it (its forearm toward your elbow); or loading
	var RH: Node3D = g.get_node("rhand"); var PH: Node3D = g.get_node("pinch"); var PL: Node3D = g.get_node("pull")
	RH.visible = hand == "crank"; PH.visible = hand == "load"; PL.visible = pull >= 0.0
	if hand == "crank":
		var kp := knob_at(ck); var d0 := R_ARM.normalized(); var el := KNOB + d0 * 0.42; var d1 := (el - kp).normalized()
		RH.transform = Transform3D(Basis.from_euler(Vector3(0.35, 0.0, -0.3) * away) * Basis(Quaternion(d0, d1)), kp + KNOB_OFF * away)
	elif hand == "load": PH.transform = HX
	if pull >= 0.0: RaceArt.stretch(PL, PEG_AT, HX.origin)
	(PH.get_node("bunch") as Node3D).visible = hand == "load" and f < R_BACK.x and not (loading == N - 1 and cycle_at(f).y >= C_HOOK)   # (the last band drawn: none left in your fingers)
	return {"turned": tn, "crank": ck, "loops": loops, "top": posmod(n, N), "fly": fly, "hand": hand, "pull": pull, "loading": loading}
const FLY_T := 0.03                      # the band let go is seen at the tip this long, going this fast
const FLY_V := 14.0

## how the gatling is held as it reloads, from its place at your hip (main adds them: [where, how turned]): brought up
## before you, its muzzle up and its top toward you, while the bands go on; a nod as each snaps home
static func hold(f: float) -> Array:
	if f < 0.0: return [Vector3.ZERO, Vector3.ZERO]
	var m := _k(f, HOLD_IN.x, HOLD_IN.y) * (1.0 - _k(f, HOLD_OUT.x, HOLD_OUT.y)); var cy := cycle_at(f)
	var nod := sin(clampf((cy.y - C_SNAP) / 0.16, 0.0, 1.0) * PI) if cy.x >= 0.0 and cy.x < N else 0.0
	return [HOLD_POS * m + Vector3(0.0, -0.004 * nod, 0.0), HOLD_ROT * m + Vector3(-0.014 * nod, 0.0, 0.0)]
