class_name ToyBot
extends RefCounted
## Stage 5's wind-up robot (1.44.0), drawn after the owner's film: a copper dome of a head with a dark visor, two round
## eyes of glowing dots in it and a smile on the silver plate under it, ear discs and an antenna; a chest of clear plastic
## with gears over a glowing circuit board, a wind-up key in its back, missile pods behind its shoulders and an exhaust;
## big copper shoulders, dark ribbed arms, copper forearms, three-fingered claws (the blaster in its left, its right for a
## salute and a throw); a short copper pelvis on two dark legs that go into copper boots inside two tank treads. Each shape
## is ArtKit's, made once and kept (RaceArt.built) at three levels of detail. It wears RaceArt's art material (in a team
## match its copper is its side's colour) and its chest RaceArt's glass. What it does is ToyFoes's; what a hit and its fall
## do to it, ToyBreak's.

# ---------------- its measures (metres; on the floor at 0, it faces +z, its left hand at +x) ----------------
const TREAD_X := 0.4         # each tread unit's middle (x: either side)
const TREAD_W := 0.22        # a belt's width
const WHEEL_Z := 0.38        # the unit's two big wheels, before and behind its middle
const WHEEL_R := 0.2         # ...their radius (the belt runs round them)
const BELT_T := 0.045        # the belt's thickness...
const LUG_H := 0.028         # ...and how far its lugs stand out
const WHEEL_Y := WHEEL_R + BELT_T + LUG_H   # the wheels' axles: its lugs on the floor
const LUG := 0.075           # about this far from one lug to the next
const PHASES := 6            # the belt drawn at this many steps through that (it runs round)
const ROAD_Z := [-0.19, 0.0, 0.19]         # the small road wheels on the bottom run...
const ROAD_Y := 0.135                      # ...their axles
const HIP := Vector3(0.2, 0.56, 0.0)       # a hip joint (x: either side)
const KNEE := Vector3(0.222, 0.44, 0.07)   # where the leg goes into its copper boot
const BOOT_C := Vector3(0.2225, 0.29, 0.1) # the boot (inside its tread, in front)...
const BOOT_S := Vector3(0.105, 0.32, 0.3)  # ...and its size
const TURRET_Y := 0.7        # its upper body's pivot (the waist): the upper body turns there on its own
# the upper body, in its own frame (its pivot at 0)
const SHO := Vector3(0.445, 0.52, 0.0)     # a shoulder joint (x: either side)...
const SHO_R := 0.11                        # ...its big copper ball
const UARM := 0.3            # shoulder to elbow
const FARM := 0.28           # elbow to wrist
const HAND_S := 1.25         # its claws, this much bigger than a man's hand
const GRIP_D := 0.09 * HAND_S   # the wrist to the middle of what a closed claw holds (along its x)
const NECK := Vector3(0.0, 0.7, 0.0)       # the head's pivot
const KEY_AT := Vector3(0.0, 0.48, -0.23)  # where the key's shaft goes into its back (it turns about z)
const HINGE := Vector3(0.0, 0.034, 0.232)  # the clear cover's hinge, along its foot in front (it falls open forward)
const BOARD_Z := 0.1         # the circuit board's face inside the cover
const EXHAUST := Vector3(-0.24, 0.22, -0.3)                 # the exhaust pipe's mouth (steam; fire at full speed)
const PODS := [Vector3(0.2, 0.69, -0.19), Vector3(-0.2, 0.69, -0.19)]   # the missile pods' mouths (up out of its back)
const GEARS := [[Vector3(-0.1155, 0.43, 0.128), 0.125, 20], [Vector3(0.1155, 0.43, 0.128), 0.125, 20], [Vector3(0.0, 0.3, 0.148), 0.07, 11]]
const BL_MUZZLE := Vector3(0.0, 0.07, 0.395)   # the blaster's muzzle in its own frame (its grip at 0, its barrel along +z)
const HOLSTER := Transform3D(Basis(Vector3(0, 0, 1), Vector3(0, 1, 0), Vector3(-1, 0, 0)), Vector3(0.1, 0.08, -0.27))   # (across its back)
const HEIGHT := 2.04         # to the top of its head, standing

# the head, over its pivot: rows [y, half width, front, back] of its rounded-square rings (ToyArt.loft)
const HEAD := [[-0.03, 0.15, 0.15, 0.15], [0.0, 0.23, 0.23, 0.22], [0.05, 0.275, 0.27, 0.26], [0.13, 0.297, 0.29, 0.28], [0.24, 0.305, 0.298, 0.288],
	[0.36, 0.304, 0.297, 0.287], [0.45, 0.29, 0.283, 0.275], [0.52, 0.26, 0.255, 0.25], [0.57, 0.215, 0.21, 0.205], [0.605, 0.15, 0.148, 0.145],
	[0.625, 0.07, 0.07, 0.07], [0.632, 0.012, 0.012, 0.012]]
const SQ_HEAD := 2.3
const VISOR := [0.25, 0.49, 0.245, 0.08]      # its dark visor on the face: [foot, top, half width, corners' radius]
const PLATE := [0.072, 0.236, 0.185, 0.07]    # the silver plate under it
const EYE_C := Vector2(0.122, 0.37)           # an eye's middle (x: either side)
const EYE_R := 0.082
const EAR_R := 0.105
const EXPRESSIONS := ["happy", "aim", "wow", "hurt", "dead"]

# its colours (the film's)
const COPPER := "c8742f"
const NAVY := "22355a"
const DARK := "3a3f48"
const SILVER := "c9ced6"
const RUBBER := "18181a"
const BOARD := "13252a"
const TRACE := "48e8ff"
const EYE := "5ef2ff"
const GLASSY := "0a0d12"
const WIRE := "c0282a"
const TIP := "ff8a20"

static var _mat: ShaderMaterial = null
static var _gmat: ShaderMaterial = null
static var _skins := {}
static var _far := {}

## its art material (one for all: its colours are its meshes')
static func mat() -> ShaderMaterial:
	if _mat == null: _mat = RaceArt.mat(false)
	return _mat
## its chest's clear plastic
static func glass_mat() -> ShaderMaterial:
	if _gmat == null: _gmat = RaceArt.glass(Color(0.84, 0.92, 1.0, 0.05), 1)
	return _gmat

## its paint for what is on it now (ToyBreak's skins, keyed as there): wet darker and glossy, sticky with syrup (goo: its
## colour), scorched black in steps (ch 0..3)
static func skin_mat(key: String, wet_on: bool, goo_on: bool, goo: Color, ch: int) -> ShaderMaterial:
	if key == "s00": return mat()
	if not _skins.has(key):
		var m: ShaderMaterial = mat().duplicate()
		m.set_shader_parameter("skin_mul", Vector3(0.61, 0.68, 0.79) if wet_on else Vector3.ONE)   # (ToyBreak.skin_col's 0.8, 0.84, 0.9, made linear)
		if goo_on: var g := goo.srgb_to_linear(); m.set_shader_parameter("skin_goo", Vector4(g.r, g.g, g.b, 0.6))
		m.set_shader_parameter("skin_char", [0.0, 0.4, 0.66, 0.85][clampi(ch, 0, 3)])
		m.set_shader_parameter("skin_rough", 0.97 if ch >= 2 else (0.16 if goo_on else (0.07 if wet_on else -1.0)))
		_skins[key] = m
	return _skins[key]

static func _mesh(key: String, make: Callable, detail := 1.0) -> ArrayMesh: return RaceArt.built("bot_" + key, make, detail)

# ---------------- little shapes ----------------
## copper (or, in a team match, its side's colour as a painted metal)
static func _cu(k: ArtKit, tint: String, rough := 0.4) -> void:
	if tint == COPPER: k.paint(COPPER, 1.0, rough, ArtKit.WORN)
	else: k.paint(tint, 0.55, rough, ArtKit.PLAIN)

## a box about c: its edges rounded near, plain far off
static func _box(k: ArtKit, size: Vector3, c: Vector3, bevel := 0.01, steps := 1) -> void:
	if k.detail > 0.6: k.rbox(size, c, bevel, steps)
	elif k.detail > 0.45 and size.length() > 0.25: k.rbox(size, c, bevel, 1)
	else: _bit(k, size, c)
## a small plain box about c
static func _bit(k: ArtKit, size: Vector3, c: Vector3) -> void:
	var h := size * 0.5; k.slab(c.x - h.x, c.y - h.y, c.z - h.z, c.x + h.x, c.y + h.y, c.z + h.z, true)

## a polygon with its corners rounded (r about how round; n pieces to each corner)
static func _rpoly(pts: Array, r: float, n := 3) -> PackedVector2Array:
	var out := PackedVector2Array(); var M := pts.size()
	for i in M:
		var p: Vector2 = pts[i]; var a: Vector2 = pts[(i - 1 + M) % M]; var b: Vector2 = pts[(i + 1) % M]
		var d1 := (a - p).normalized(); var d2 := (b - p).normalized(); var half := acos(clampf(d1.dot(d2), -1.0, 1.0)) * 0.5
		var t := minf(r / tan(half), minf((a - p).length(), (b - p).length()) * 0.45)
		var p1 := p + d1 * t; var p2 := p + d2 * t
		for j in n + 1:
			var f := float(j) / maxi(1, n); out.push_back(p1.lerp(p, f).lerp(p.lerp(p2, f), f))   # (a curve through the corner)
	return out

## a round slab t thick about c, its faces across ax (radius r; r2 its front's, if given)
static func _disc(k: ArtKit, c: Vector3, ax: Vector3, r: float, t: float, n := 16, r2 := -1.0) -> void:
	var d := ax.normalized(); k.toward(c - d * t * 0.5, d); k.at(Vector3.ZERO, Vector3(-PI / 2.0, 0.0, 0.0))
	k.cyl(r, r if r2 < 0.0 else r2, t, n); k.pop(); k.pop()

## a ring (a hoop) round the axis ax through c
static func _hoop(k: ArtKit, c: Vector3, ax: Vector3, R: float, r: float, n := 16, m := 6) -> void:
	k.toward(c, ax.normalized()); k.at(Vector3.ZERO, Vector3(PI / 2.0, 0.0, 0.0)); k.torus(R, r, n, m); k.pop(); k.pop()

## a flat ring in the plane's (x, y), t thick along z: its outline (round, or a gear's teeth) and its hole, as many points each
static func _washer(k: ArtKit, out: PackedVector2Array, inn: PackedVector2Array, t: float) -> void:
	var of := PackedVector3Array(); var ob := PackedVector3Array(); var nf := PackedVector3Array(); var nb := PackedVector3Array(); var h := t * 0.5
	for q in out: of.push_back(Vector3(q.x, q.y, h)); ob.push_back(Vector3(q.x, q.y, -h))
	for q in inn: nf.push_back(Vector3(q.x, q.y, h)); nb.push_back(Vector3(q.x, q.y, -h))
	k.grid([of, nf], true, false, [], PackedFloat32Array(), false, Vector3(0, 0, 1))
	k.grid([ob, nb], true, false, [], PackedFloat32Array(), false, Vector3(0, 0, -1))
	k.grid([of, ob], true, false)
	var N0 := PackedVector3Array()
	for q in inn: N0.push_back(Vector3(-q.x, -q.y, 0.0).normalized())
	k.grid([nf, nb], true, true, [N0, N0])

## a gear in the plane's (x, y), facing +z: teeth round a rim, five spokes, a hub and its pin (far off: a plain disc)
static func _gear(k: ArtKit, r: float, teeth: int, t: float) -> void:
	k.paint(SILVER, 1.0, 0.26)
	if k.detail <= 0.45:
		_disc(k, Vector3.ZERO, Vector3(0, 0, 1), r * 0.94, t, 20)
		return
	var fine := k.detail > 0.6; var dt := r * 0.15; var ri := r * 0.68; var out := PackedVector2Array(); var inn := PackedVector2Array()
	var fs: Array = [0.0, 0.2, 0.48, 0.68] if fine else [0.1, 0.55]   # (near: each tooth's flanks; a little way off: square teeth)
	for i in teeth:
		for f: float in fs:
			var a := TAU * (float(i) + f) / teeth; var rr := r if (f > 0.1 and f < 0.6) or (not fine and f > 0.5) else r - dt
			out.push_back(Vector2(cos(a), sin(a)) * rr); inn.push_back(Vector2(cos(a), sin(a)) * ri)
	_washer(k, out, inn, t)
	for i in 5:
		k.at(Vector3.ZERO, Vector3(0.0, 0.0, TAU * i / 5.0 + 0.3))
		if fine: k.rbox(Vector3(ri * 1.02, r * 0.17, t * 0.8), Vector3(ri * 0.5, 0.0, 0.0), 0.004, 1)
		else: _bit(k, Vector3(ri * 1.02, r * 0.17, t * 0.8), Vector3(ri * 0.5, 0.0, 0.0))
		k.pop()
	_disc(k, Vector3.ZERO, Vector3(0, 0, 1), r * 0.24, t * 1.3, 14)
	if fine: k.paint("2a2e35", 0.6, 0.4); _disc(k, Vector3(0, 0, t * 0.68), Vector3(0, 0, 1), r * 0.09, 0.006, 10)

# ---------------- its treads ----------------
static func belt_len() -> float: return TAU * (WHEEL_R + BELT_T * 0.5) + 4.0 * WHEEL_Z
static func lug_sp() -> float: return belt_len() / roundf(belt_len() / LUG)
## a point on the belt's middle line s along it (from under the front wheel up round it, back along the top, down round the
## back wheel and forward underneath): [(z, y), its outward way]
static func belt_at(s: float) -> Array:
	var rb := WHEEL_R + BELT_T * 0.5; var arc := PI * rb; var run := 2.0 * WHEEL_Z; s = fposmod(s, belt_len())
	if s < arc:
		var f := -PI / 2.0 + s / rb; return [Vector2(WHEEL_Z + rb * cos(f), WHEEL_Y + rb * sin(f)), Vector2(cos(f), sin(f))]
	s -= arc
	if s < run: return [Vector2(WHEEL_Z - s, WHEEL_Y + rb), Vector2(0, 1)]
	s -= run
	if s < arc:
		var f := PI / 2.0 + s / rb; return [Vector2(-WHEEL_Z + rb * cos(f), WHEEL_Y + rb * sin(f)), Vector2(cos(f), sin(f))]
	s -= arc
	return [Vector2(-WHEEL_Z + s, WHEEL_Y - rb), Vector2(0, -1)]

## a lug on the belt: a ridge across it (x), its foot on y 0, sloping to a narrower top (its ends only near)
static func _lug(k: ArtKit, w: float, h: float, l: float) -> void:
	var a := l * 0.5; var b := l * 0.28; var x0 := -w * 0.5; var x1 := w * 0.5
	k.quad(Vector3(x0, h, -b), Vector3(x1, h, -b), Vector3(x1, h, b), Vector3(x0, h, b), Vector3.UP)
	k.quad(Vector3(x0, 0, a), Vector3(x1, 0, a), Vector3(x1, h, b), Vector3(x0, h, b), Vector3(0, a - b, h).normalized())
	k.quad(Vector3(x0, 0, -a), Vector3(x1, 0, -a), Vector3(x1, h, -b), Vector3(x0, h, -b), Vector3(0, a - b, -h).normalized())
	if k.detail > 0.6:
		for x: float in [x0, x1]: k.quad(Vector3(x, 0, -a), Vector3(x, 0, a), Vector3(x, h, b), Vector3(x, h, -b), Vector3(signf(x), 0, 0))

## a tread's rubber belt round its two big wheels (in its unit's frame: x across it), its lugs ph steps of PHASES on
static func _belt(k: ArtKit, ph: int) -> void:
	var rb := WHEEL_R + BELT_T * 0.5; var arc := PI * rb; var run := 2.0 * WHEEL_Z; var h := BELT_T * 0.5; var w := TREAD_W * 0.5
	var ho := h + (0.0 if k.detail > 0.45 else LUG_H * 0.6)   # (far off, no lugs: the band a little thicker)
	var ss: Array[float] = []; var an := k.sides(14)
	for i in an + 1: ss.push_back(arc * i / an)
	for i in an + 1: ss.push_back(arc + run + arc * i / an)
	var outer: Array = []; var inner: Array = []; var e1: Array = []; var e2: Array = []; var No: Array = []; var Ni: Array = []; var Nx: Array = []; var Nmx: Array = []
	for s: float in ss:
		var a: Array = belt_at(minf(s, belt_len() - 1e-5)); var p: Vector2 = a[0]; var n: Vector2 = a[1]
		var n3 := Vector3(0, n.y, n.x); var c := Vector3(0, p.y, p.x); var co := c + n3 * ho; var ci := c - n3 * h
		outer.push_back(PackedVector3Array([co + Vector3(-w, 0, 0), co + Vector3(w, 0, 0)])); No.push_back(PackedVector3Array([n3, n3]))
		inner.push_back(PackedVector3Array([ci + Vector3(-w, 0, 0), ci + Vector3(w, 0, 0)])); Ni.push_back(PackedVector3Array([-n3, -n3]))
		e1.push_back(PackedVector3Array([co + Vector3(w, 0, 0), ci + Vector3(w, 0, 0)])); Nx.push_back(PackedVector3Array([Vector3.RIGHT, Vector3.RIGHT]))
		e2.push_back(PackedVector3Array([co + Vector3(-w, 0, 0), ci + Vector3(-w, 0, 0)])); Nmx.push_back(PackedVector3Array([Vector3.LEFT, Vector3.LEFT]))
	k.paint(RUBBER, 0.0, 0.82, ArtKit.LEATHER)
	k.grid(outer, false, true, No, PackedFloat32Array(), true); k.grid(inner, false, true, Ni, PackedFloat32Array(), true)
	k.grid(e1, false, true, Nx, PackedFloat32Array(), true); k.grid(e2, false, true, Nmx, PackedFloat32Array(), true)
	if k.detail <= 0.45: return
	var sp := lug_sp(); var nl := int(roundf(belt_len() / sp))
	for i in nl:
		var a: Array = belt_at((float(i) + float(ph) / PHASES) * sp); var p: Vector2 = a[0]; var n: Vector2 = a[1]
		var n3 := Vector3(0, n.y, n.x); var c := Vector3(0, p.y, p.x) + n3 * (h - 0.002)
		k.push(Transform3D(Basis(Vector3.RIGHT, n3, Vector3.RIGHT.cross(n3)), c)); _lug(k, TREAD_W * 0.94, LUG_H + 0.002, sp * 0.62); k.pop()

## a big wheel (built for the left unit: its outer face toward +x): dark inside the belt, a silver rim, a copper hub with five
## holes, a silver cap and its nut
static func _wheel(k: ArtKit, tint: String) -> void:
	var r := WHEEL_R - 0.006; var fine := k.detail > 0.6
	k.paint("2b2f36", 0.4, 0.55); _disc(k, Vector3.ZERO, Vector3(1, 0, 0), r, 0.19, 22)
	_cu(k, tint); _disc(k, Vector3(0.099, 0, 0), Vector3(1, 0, 0), r - 0.036, 0.02, 22)
	if k.detail <= 0.45: return
	k.paint(SILVER, 1.0, 0.3); _hoop(k, Vector3(0.098, 0, 0), Vector3(1, 0, 0), r - 0.022, 0.018, 22, 6 if fine else 4)
	if fine:
		k.paint("121417", 0.2, 0.75)
		for i in 5: var a := TAU * i / 5.0; _disc(k, Vector3(0.109, sin(a) * 0.09, cos(a) * 0.09), Vector3(1, 0, 0), 0.028, 0.003, 10)
	k.paint(SILVER, 1.0, 0.22); k.dome(Vector3(0.108, 0, 0), Vector3(1, 0, 0), 0.052, 0.022, 14)
	if fine: k.paint("2a2e35", 0.6, 0.4); _disc(k, Vector3(0.132, 0, 0), Vector3(1, 0, 0), 0.017, 0.012, 6)

## what does not move of its lower body: the copper pelvis and its navy belt, the waist; the hips and the dark legs down into
## the copper boots inside the treads; each tread unit's frame (plates inside and out) and its small road wheels
static func _lower(k: ArtKit, tint: String) -> void:
	var fine := k.detail > 0.6; var mid := k.detail > 0.45; var rn := 3 if fine else 1
	# the pelvis: a rounded trapezoid (wide at its top, narrow between its legs), a navy belt round its top
	_cu(k, tint)
	k.extrude(_rpoly([Vector2(0.27, 0.672), Vector2(-0.27, 0.672), Vector2(-0.125, 0.528), Vector2(0.125, 0.528)], 0.045, rn), 0.3, 0.045 if mid else 0.0, 3 if fine else 1)
	k.paint(NAVY, 0.3, 0.42)
	k.extrude(_rpoly([Vector2(0.288, 0.69), Vector2(-0.288, 0.69), Vector2(-0.25, 0.648), Vector2(0.25, 0.648)], 0.02, rn), 0.32, 0.014 if mid else 0.0, 2 if fine else 1)
	if mid: _cu(k, tint, 0.25); _box(k, Vector3(0.09, 0.034, 0.02), Vector3(0, 0.669, 0.164), 0.008, 2)   # (a buckle)
	k.paint(DARK, 0.5, 0.42); k.at(Vector3(0, 0.685, 0)); k.cyl(0.13, 0.13, 0.03, 22, false); k.pop()
	if fine: k.at(Vector3(0, 0.698, 0)); k.torus(0.134, 0.008, 22, 4); k.pop()
	for s: float in [1.0, -1.0]:
		var hp := Vector3(s * HIP.x, HIP.y, HIP.z); var kn := Vector3(s * KNEE.x, KNEE.y, KNEE.z); var tx := s * TREAD_X
		k.paint(NAVY, 0.3, 0.42); k.ball(hp, Vector3(0.078, 0.078, 0.078), 14, 8)
		k.tube(PackedVector3Array([hp, kn]), 0.06, 14)
		if fine:
			k.paint(DARK, 0.5, 0.42)
			for t: float in [0.35, 0.7]: _hoop(k, hp.lerp(kn, t), kn - hp, 0.062, 0.01, 14, 4)
		# the boot (copper) inside the tread, in front
		_cu(k, tint); _box(k, BOOT_S, Vector3(s * BOOT_C.x, BOOT_C.y, BOOT_C.z), 0.04, 3)
		if fine:
			k.paint(SILVER, 1.0, 0.3)
			for z: float in [0.0, 0.18]: k.dome(Vector3(s * (BOOT_C.x - BOOT_S.x * 0.5), 0.36, z), Vector3(-s, 0, 0), 0.013, 0.007, 8)
		# the unit's frame: a plate along its inner side, a plate outside between the big wheels (two copper bolts)
		k.paint(DARK, 0.45, 0.5); _box(k, Vector3(0.016, 0.36, 0.84), Vector3(tx - s * (TREAD_W * 0.5 + 0.009), WHEEL_Y, 0.0), 0.006, 1)
		_box(k, Vector3(0.016, 0.13, 0.34), Vector3(tx + s * 0.095, WHEEL_Y + 0.06, 0.0), 0.006, 1)
		if mid:
			_cu(k, tint, 0.3)
			for z: float in [-0.12, 0.12]: k.dome(Vector3(tx + s * 0.103, WHEEL_Y + 0.06, z), Vector3(s, 0, 0), 0.016, 0.009, 8)
		for z: float in (ROAD_Z if mid else [0.0]):
			k.paint("202226", 0.2, 0.75); _disc(k, Vector3(tx + s * 0.05, ROAD_Y, z), Vector3(1, 0, 0), 0.062, 0.08, 14)
			if mid: k.paint(SILVER, 1.0, 0.3); _disc(k, Vector3(tx + s * 0.092, ROAD_Y, z), Vector3(s, 0, 0), 0.036, 0.008, 12)

# ---------------- its upper body ----------------
## what does not move of its upper body: the navy tub of its back, the circuit board inside the clear cover (its glowing
## traces, its chips, red wires, the gears' pins, a silver vent), the collar and the ribbed neck, the shoulders and their
## mounts, the antenna on its left shoulder, the missile pods, the exhaust, the socket of its key, the clip on its back
static func _chest(k: ArtKit, tint: String) -> void:
	var fine := k.detail > 0.6; var mid := k.detail > 0.45; var bz := BOARD_Z
	k.paint(NAVY, 0.3, 0.42); _box(k, Vector3(0.68, 0.6, 0.2), Vector3(0, 0.32, -0.13), 0.07, 3)
	k.paint("1a2226", 0.3, 0.66); _box(k, Vector3(0.69, 0.05, 0.31), Vector3(0, 0.025, 0.09), 0.012, 2)   # (the dark floor under the cover, over its foot)
	k.paint(BOARD, 0.1, 0.5); _box(k, Vector3(0.6, 0.53, bz + 0.04), Vector3(0, 0.33, (bz - 0.04) * 0.5), 0.008, 1)
	_traces(k, fine)
	if mid:
		# chips: dark, two silver, one gold
		var chips := [[-0.2, 0.2, 0.09, 0.07, "1c1f24"], [0.14, 0.17, 0.08, 0.06, "1c1f24"], [-0.06, 0.13, 0.06, 0.045, "a9afb7"], [0.22, 0.29, 0.06, 0.08, "1c1f24"],
			[-0.24, 0.32, 0.05, 0.05, "a9afb7"], [0.07, 0.21, 0.05, 0.04, "c9a227"], [-0.2, 0.575, 0.08, 0.04, "1c1f24"], [0.2, 0.575, 0.06, 0.035, "1c1f24"]]
		for c: Array in chips:
			var dark := str(c[4]) == "1c1f24"; k.paint(str(c[4]), 0.2 if dark else 0.9, 0.45 if dark else 0.3)
			_bit(k, Vector3(float(c[2]), float(c[3]), 0.014), Vector3(float(c[0]), float(c[1]), bz + 0.007))
			if fine and dark:
				k.paint(SILVER, 1.0, 0.3)
				var npin := int(float(c[2]) / 0.016)
				for j in npin:
					var x := float(c[0]) - float(c[2]) * 0.5 + (j + 0.5) * float(c[2]) / npin
					for sy: float in [-1.0, 1.0]: _bit(k, Vector3(0.006, 0.012, 0.004), Vector3(x, float(c[1]) + sy * (float(c[3]) * 0.5 + 0.005), bz + 0.002))
		# red wires down its left side (and one dark down its right)
		for wd: Array in [[Vector3(0.14, 0.2, bz), Vector3(0.25, 0.24, bz + 0.03), Vector3(0.28, 0.38, bz + 0.04), Vector3(0.25, 0.52, bz)],
				[Vector3(0.22, 0.25, bz), Vector3(0.29, 0.3, bz + 0.05), Vector3(0.3, 0.46, bz + 0.05), Vector3(0.28, 0.56, bz)],
				[Vector3(-0.2, 0.24, bz), Vector3(-0.28, 0.27, bz + 0.035), Vector3(-0.29, 0.42, bz + 0.04), Vector3(-0.26, 0.53, bz)]]:
			if (wd[0] as Vector3).x < 0.0: k.paint("2a2e35", 0.3, 0.5)
			else: k.paint(WIRE, 0.0, 0.4)
			k.tube(ArtKit.bezier(wd[0], wd[1], wd[2], wd[3], 10 if fine else 5), 0.0075, 6, true)
		# the gears' pins
		k.paint(SILVER, 1.0, 0.3)
		for g: Array in GEARS:
			var gp: Vector3 = g[0]; _disc(k, Vector3(gp.x, gp.y, (bz + gp.z) * 0.5), Vector3(0, 0, 1), 0.011, gp.z - bz + 0.01, 8)
		# the vent: a silver block, its slots dark
		k.paint(SILVER, 1.0, 0.3); _box(k, Vector3(0.2, 0.075, 0.034), Vector3(0, 0.1, bz + 0.017), 0.006, 2)
		k.paint("15171a", 0.2, 0.7)
		for i in 8: _bit(k, Vector3(0.011, 0.05, 0.004), Vector3(-0.077 + i * 0.022, 0.1, bz + 0.035))
	else:
		k.paint(SILVER, 1.0, 0.3); _bit(k, Vector3(0.2, 0.075, 0.03), Vector3(0, 0.1, bz + 0.015))
	# the collar and the neck: navy, dark and ribbed
	k.paint(NAVY, 0.3, 0.42); k.at(Vector3(0, 0.6, 0)); k.cyl(0.17, 0.15, 0.04, 22); k.pop()
	if mid: k.at(Vector3(0, 0.64, 0)); k.torus(0.125, 0.026, 22, 6 if fine else 4); k.pop()
	k.paint(DARK, 0.5, 0.42); k.at(Vector3(0, 0.62, 0)); k.cyl(0.08, 0.08, 0.1, 16, false); k.pop()
	for i in (3 if fine else 0): k.at(Vector3(0, 0.655 + i * 0.022, 0)); k.torus(0.084, 0.01, 16, 4); k.pop()
	# the shoulders: a dark mount, a big copper ball, a navy cap with a slot
	for s: float in [1.0, -1.0]:
		var sh := Vector3(s * SHO.x, SHO.y, SHO.z)
		k.paint(DARK, 0.5, 0.42); _disc(k, Vector3(s * 0.36, SHO.y, 0.0), Vector3(1, 0, 0), 0.075, 0.06, 16)
		_cu(k, tint); k.ball(sh, Vector3(SHO_R, SHO_R, SHO_R), 18, 10)
		k.paint(NAVY, 0.3, 0.42); _disc(k, sh + Vector3(s * (SHO_R - 0.012), 0, 0), Vector3(s, 0, 0), 0.06, 0.03, 16)
		if fine: k.paint("15171a", 0.2, 0.6); k.strip_line(sh + Vector3(s * (SHO_R + 0.0035), 0, -0.042), sh + Vector3(s * (SHO_R + 0.0035), 0, 0.042), 0.013, Vector3(s, 0, 0))
	# the antenna on its left shoulder
	var ab := Vector3(SHO.x - 0.01, SHO.y + SHO_R - 0.02, -0.04)
	k.paint("2a2e35", 0.4, 0.5); k.at(ab); k.cyl(0.024, 0.02, 0.04, 10); k.pop()
	k.paint(SILVER, 1.0, 0.25); k.tube(PackedVector3Array([ab + Vector3(0, 0.03, 0), ab + Vector3(0.0, 0.38, -0.015)]), 0.0065, 6)
	if mid:
		k.ball(ab + Vector3(0.0, 0.39, -0.015), Vector3(0.016, 0.016, 0.016), 10, 6)
		_hoop(k, ab + Vector3(0, 0.19, -0.008), Vector3.UP, 0.012, 0.004, 10, 4)
	# the missile pods behind its shoulders: navy boxes, two dark mouths each with a red nose in it
	for p: Vector3 in PODS:
		k.paint(NAVY, 0.3, 0.42); _box(k, Vector3(0.14, 0.15, 0.13), p + Vector3(0, -0.075, 0.0), 0.03, 2)
		for dx: float in [-0.033, 0.033]:
			k.paint("101215", 0.2, 0.7); _disc(k, p + Vector3(dx, 0.001, 0.0), Vector3.UP, 0.026, 0.006, 12)
			if mid: k.paint("d3332e", 0.2, 0.4); k.dome(p + Vector3(dx, -0.012, 0.0), Vector3.UP, 0.018, 0.02, 8)
	# the exhaust: a silver pipe out of its back, dark inside
	k.paint(SILVER, 1.0, 0.28); _disc(k, EXHAUST + Vector3(0, 0, 0.05), Vector3(0, 0, 1), 0.034, 0.1, 14)
	if mid: _hoop(k, EXHAUST + Vector3(0, 0, 0.005), Vector3(0, 0, 1), 0.034, 0.008, 14, 4)
	k.paint("101215", 0.2, 0.8); _disc(k, EXHAUST, Vector3(0, 0, 1), 0.024, 0.006, 12)
	# the key's socket, and the blaster's clip on its back
	k.paint(SILVER, 1.0, 0.3)
	if mid: _hoop(k, KEY_AT + Vector3(0, 0, -0.004), Vector3(0, 0, 1), 0.036, 0.011, 16, 5)
	k.paint("2a2e35", 0.4, 0.5); _box(k, Vector3(0.06, 0.05, 0.03), Vector3(0.0, 0.16, -0.24), 0.008, 1)
	if fine:   # a yellow sticker on its side, rivets
		k.paint("f2c230", 0.0, 0.5); _bit(k, Vector3(0.004, 0.06, 0.08), Vector3(0.341, 0.25, -0.12))
		k.paint(SILVER, 1.0, 0.3)
		for s: float in [1.0, -1.0]:
			for y: float in [0.1, 0.55]: k.dome(Vector3(s * 0.34, y, -0.2), Vector3(s, 0, 0), 0.012, 0.006, 8)

## the glowing lines of its circuit board (the same every time)
static func _traces(k: ArtKit, fine: bool) -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 4407
	var z := BOARD_Z + 0.0005; var n := Vector3(0, 0, 1)
	k.paint(TRACE, 0.0, 0.5, ArtKit.PLAIN, 0, 0.85)
	var dirs := [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1), Vector2(0.7071, 0.7071), Vector2(-0.7071, 0.7071), Vector2(0.7071, -0.7071)]
	var count := 40 if fine else (18 if k.detail > 0.45 else 8)
	for i in count:
		var p := Vector2(rng.randf_range(-0.27, 0.27), rng.randf_range(0.08, 0.57))
		var last := Vector2.ZERO
		for j in rng.randi_range(2, 4):
			var d: Vector2 = dirs[rng.randi() % dirs.size()]
			if d == -last: d = Vector2(0, 1)
			var q := p + d * rng.randf_range(0.025, 0.08); q.x = clampf(q.x, -0.285, 0.285); q.y = clampf(q.y, 0.075, 0.585)
			k.strip_line(Vector3(p.x, p.y, z), Vector3(q.x, q.y, z), 0.0055 if fine else 0.008, n); p = q; last = d
		if fine:   # (a pad at its end)
			var e := 0.007
			k.quad(Vector3(p.x - e, p.y - e, z + 0.0005), Vector3(p.x + e, p.y - e, z + 0.0005), Vector3(p.x + e, p.y + e, z + 0.0005), Vector3(p.x - e, p.y + e, z + 0.0005), n)

## the clear cover over its chest (in its hinge's frame: the hinge along its foot in front)
static func _cover(k: ArtKit) -> void:
	k.paint(Color.WHITE, 0.0, 0.1)
	k.rbox(Vector3(0.672, 0.584, 0.292), Vector3(0, 0.292, -0.146), 0.066, 3 if k.detail > 0.6 else 1)
## ...and the four silver screws at its corners (they go with it)
static func _trim(k: ArtKit) -> void:
	for x: float in [-0.29, 0.29]:
		for y: float in [0.04, 0.53]:
			k.paint(SILVER, 1.0, 0.28); k.dome(Vector3(x, y, 0.0005), Vector3(0, 0, 1), 0.017, 0.008, 10)
			if k.detail > 0.6: k.paint("2a2e35", 0.3, 0.5); k.strip_line(Vector3(x - 0.012, y - 0.004, 0.0088), Vector3(x + 0.012, y + 0.004, 0.0088), 0.004, Vector3(0, 0, 1))

## the wind-up key (its shaft along -z from where it goes into its back): two big round lobes with holes, joined, in the
## plane of the shaft (y, z)
const KEY_LOBE := [0.12, 0.045, 0.135]   # a lobe's radius, its hole's, how far its middle is from the shaft (up and down)
const KEY_Z := -0.29                     # the lobes' middle along the shaft
static func _key(k: ArtKit) -> void:
	var lr: float = KEY_LOBE[0]; var hr: float = KEY_LOBE[1]; var ly: float = KEY_LOBE[2]; var t := 0.03
	k.paint(SILVER, 1.0, 0.24, ArtKit.WORN)
	_disc(k, Vector3(0, 0, -0.08), Vector3(0, 0, 1), 0.02, 0.16, 12)
	if k.detail > 0.45: _hoop(k, Vector3(0, 0, -0.03), Vector3(0, 0, 1), 0.024, 0.008, 12, 4)
	# (the lobes in the plane x = 0: built in (x, y) and turned so their x goes along -z)
	k.at(Vector3(0, 0, KEY_Z), Vector3(0, PI / 2.0, 0))
	var m := k.sides(30)
	for sy: float in [1.0, -1.0]:
		k.at(Vector3(0, sy * ly, 0)); _washer(k, ArtKit.circle(m, lr), ArtKit.circle(m, hr), t); k.pop()
	_box(k, Vector3(0.11, 0.1, t), Vector3(-0.005, 0, 0), 0.01, 2)    # (the web between them, round the shaft's end)
	_box(k, Vector3(0.07, 0.08, t + 0.012), Vector3(-0.09, 0, 0), 0.012, 2)   # (the boss on the shaft)
	k.pop()

## the head (over its pivot): the copper dome; a navy stripe over its top from its brow to its back; a copper rim round the
## visor; navy ear discs with copper rims and dark slotted middles; an antenna; its foot onto the neck
static func _helmet(k: ArtKit, tint: String) -> void:
	var fine := k.detail > 0.6; var mid := k.detail > 0.45
	_cu(k, tint, 0.3); ToyArt.loft(k, HEAD, 32, SQ_HEAD, 2)
	k.paint("15181c", 0.3, 0.6); k.at(Vector3(0, -0.06, 0)); k.cyl(0.1, 0.13, 0.04, 16); k.pop()
	# the stripe (its cross-section: across the head's top, and a little out from it)
	k.paint(NAVY, 0.3, 0.38)
	var pts: Array = []
	for y: float in [float(VISOR[1]) + 0.004, 0.52, 0.56, 0.59, 0.612]: pts.push_back(ToyArt.on_skin(HEAD, SQ_HEAD, 0.0, y, 1.0, 0.002)[0])
	pts.push_back(Vector3(0, 0.634, 0.0))
	for y: float in [0.612, 0.59, 0.56, 0.52, 0.46, 0.38, 0.3, 0.22]: pts.push_back(ToyArt.on_skin(HEAD, SQ_HEAD, 0.0, y, -1.0, 0.002)[0])
	var shape := PackedVector2Array([Vector2(-0.07, -0.006), Vector2(-0.072, 0.003), Vector2(-0.064, 0.009), Vector2(0.064, 0.009), Vector2(0.072, 0.003), Vector2(0.07, -0.006)])
	k.sweep(ArtKit.spline(pts, 3 if fine else 1), shape, Vector2.ONE, Vector3(0, 0, 1), true, true)
	# the rim round the visor
	_cu(k, tint, 0.28)
	k.sweep(_outline(VISOR, 0.006, maxi(2, int(round(6 * k.detail)))), ArtKit.circle(k.sides(6), 0.013), Vector2.ONE, Vector3(0, 0, 1), true, false, true, 0.0, PackedFloat32Array(), true)
	# the ears
	var hw: float = ToyArt._row_at(HEAD, 0.3)[0]
	for s: float in [1.0, -1.0]:
		var c := Vector3(s * (hw + 0.008), 0.3, -0.01)
		k.paint(NAVY, 0.3, 0.42); _disc(k, c, Vector3(s, 0, 0), EAR_R, 0.036, 22)
		if mid: _cu(k, tint, 0.28); _hoop(k, c + Vector3(s * 0.013, 0, 0), Vector3(1, 0, 0), EAR_R - 0.004, 0.011, 22, 5 if fine else 3)
		k.paint("1b1e24", 0.4, 0.5); _disc(k, c + Vector3(s * 0.022, 0, 0), Vector3(s, 0, 0), EAR_R * 0.48, 0.016, 14)
		if fine: k.paint(SILVER, 1.0, 0.3); k.strip_line(c + Vector3(s * 0.0305, 0, -0.034), c + Vector3(s * 0.0305, 0, 0.034), 0.01, Vector3(s, 0, 0))
	# the antenna
	var ab := Vector3(0.13, 0.595, -0.06)
	k.paint("1b1e24", 0.4, 0.5); k.at(ab); k.cyl(0.025, 0.021, 0.045, 10); k.pop()
	k.paint(SILVER, 1.0, 0.25); k.tube(PackedVector3Array([ab + Vector3(0, 0.03, 0), ab + Vector3(0.006, 0.3, -0.012)]), 0.006, 6)
	if mid: k.ball(ab + Vector3(0.006, 0.31, -0.012), Vector3(0.015, 0.015, 0.015), 10, 6)

## the width of a rounded square at y (its corners' radius rc)
static func _rr_w(y: float, y0: float, y1: float, W: float, rc: float) -> float:
	var d := minf(y - y0, y1 - y)
	if d >= rc: return W
	return W - rc + sqrt(maxf(0.0, rc * rc - (rc - d) * (rc - d)))
## the edge of a rounded square on its face [foot, top, half width, radius], out from its skin: once round
static func _outline(P: Array, out: float, m := 6) -> PackedVector3Array:
	var y0: float = P[0]; var y1: float = P[1]; var W: float = P[2]; var rc: float = P[3]; var pts := PackedVector3Array()
	for c: Array in [[W - rc, y1 - rc, 0.0], [-(W - rc), y1 - rc, PI / 2.0], [-(W - rc), y0 + rc, PI], [W - rc, y0 + rc, PI * 1.5]]:
		for i in m + 1:
			var a: float = float(c[2]) + PI / 2.0 * float(i) / m
			pts.push_back(ToyArt.on_skin(HEAD, SQ_HEAD, float(c[0]) + cos(a) * rc, float(c[1]) + sin(a) * rc, 1.0, out)[0])
	return pts
## a raised rounded square on its face (the visor, the plate), out from its skin, its edge down to it
static func _plate(k: ArtKit, P: Array, out: float, rows := 10, cols := 16) -> void:
	var y0: float = P[0]; var y1: float = P[1]; var W: float = P[2]; var rc: float = P[3]
	var R := maxi(3, int(round(rows * k.detail))); var C := maxi(4, int(round(cols * k.detail))); var pts: Array = []; var N: Array = []
	for i in R + 1:
		var y := lerpf(y0, y1, float(i) / R); var w := _rr_w(y, y0, y1, W, rc); var row := PackedVector3Array(); var nr := PackedVector3Array()
		for j in C + 1:
			var a: Array = ToyArt.on_skin(HEAD, SQ_HEAD, lerpf(-w, w, float(j) / C), y, 1.0, out); row.push_back(a[0]); nr.push_back(a[1])
		pts.push_back(row); N.push_back(nr)
	k.grid(pts, false, true, N)
	var m := maxi(2, int(round(5 * k.detail)))
	k.grid([_outline(P, out, m), _outline(P, -0.004, m)], true, false)

## the face: the dark visor with its two eyes of glowing dots, the silver plate under it with the mouth; as it looks
## (EXPRESSIONS: happy, aim with its eyes narrowed, wow, hurt, dead with its eyes out)
static func _face(k: ArtKit, ex: String) -> void:
	k.paint(GLASSY, 0.35, 0.06); _plate(k, VISOR, 0.012)
	_eyes(k, ex, 0.012)
	k.paint("c3c8ce", 0.85, 0.3); _plate(k, PLATE, 0.01, 6, 14)
	_mouth(k, ex, 0.0115)

## is (u, v) (from an eye's middle; s its side, 1 its left) in that eye as it looks?
static func _eye_in(ex: String, u: float, v: float, s: float) -> bool:
	var r := EYE_R; var d2 := u * u + v * v
	match ex:
		"wow": return d2 <= r * r * 1.21
		"aim": return d2 <= r * r and v <= r * 0.32 + 0.32 * u * s and v >= -r * 0.3
		"hurt":
			var ax := -s * 0.5 * r   # (a chevron's point toward its nose: > <)
			var segs := [[Vector2(-ax, 0.62 * r), Vector2(ax, 0.0)], [Vector2(ax, 0.0), Vector2(-ax, -0.62 * r)]]
			for sg: Array in segs:
				var a: Vector2 = sg[0]; var b: Vector2 = sg[1]; var t := clampf((Vector2(u, v) - a).dot(b - a) / (b - a).length_squared(), 0.0, 1.0)
				if Vector2(u, v).distance_to(a + (b - a) * t) <= r * 0.17: return true
			return false
	return d2 <= r * r
## the eyes: near, a dot for each lit cell on a dimly glowing round screen (when the eye is round); a little way off the same
## coarser; far off, the screen alone, brighter
static func _eyes(k: ArtKit, ex: String, out: float) -> void:
	var lit := 0.0 if ex == "dead" else 1.0; var round_eye := ex == "happy" or ex == "wow"
	var sp := 0.0128 if k.detail > 0.6 else 0.022
	for s: float in [1.0, -1.0]:
		var c := Vector2(s * EYE_C.x, EYE_C.y)
		if round_eye or k.detail <= 0.45:   # the screen
			if k.detail <= 0.45: k.paint(EYE if lit > 0.0 else "1f3338", 0.0, 0.3, ArtKit.PLAIN, 0, 0.75 * lit)
			else: k.paint("0f5f6c" if lit > 0.0 else "0b1418", 0.0, 0.3, ArtKit.PLAIN, 0, 0.32 * lit)
			_screen(k, c, EYE_R * (1.1 if ex == "wow" else 1.0) + sp * 0.3, out + 0.002)
			if k.detail <= 0.45: continue
		k.paint(EYE if lit > 0.0 else "1f3338", 0.0, 0.3, ArtKit.PLAIN, 0, 0.8 * lit)
		var n := int(ceil(EYE_R * 1.15 / sp)); var size := sp * 0.76
		for i in range(-n, n + 1):
			for j in range(-n, n + 1):
				var u := i * sp; var v := j * sp
				if not _eye_in(ex, u, v, s): continue
				var a: Array = ToyArt.on_skin(HEAD, SQ_HEAD, c.x + u, c.y + v, 1.0, out + 0.0045)
				var p: Vector3 = a[0]; var nn: Vector3 = a[1]; var tx := Vector3.UP.cross(nn).normalized() * size * 0.5; var ty := nn.cross(tx).normalized() * size * 0.5
				k.quad(p - tx - ty, p + tx - ty, p + tx + ty, p - tx + ty, nn)
## a round screen on its face about c (rr its radius), out from its skin: rings out from its middle, so that it follows the
## head's curve (one flat fan would sink under the visor)
static func _screen(k: ArtKit, c: Vector2, rr: float, out: float) -> void:
	var m := k.sides(24); var nr := maxi(1, int(round(4 * k.detail))); var rings: Array = []; var N: Array = []
	for i in range(1, nr + 1):
		var r := rr * float(i) / nr; var row := PackedVector3Array(); var nn := PackedVector3Array()
		for j in m:
			var a := TAU * j / m; var sk: Array = ToyArt.on_skin(HEAD, SQ_HEAD, c.x + cos(a) * r, c.y + sin(a) * r, 1.0, out)
			row.push_back(sk[0]); nn.push_back(sk[1])
		rings.push_back(row); N.push_back(nn)
	var mid: Array = ToyArt.on_skin(HEAD, SQ_HEAD, c.x, c.y, 1.0, out)
	var i0 := k._v(mid[0], mid[1]); var o := k.corners(); var r0: PackedVector3Array = rings[0]; var n0: PackedVector3Array = N[0]
	for j in m: k._v(r0[j], n0[j])
	for j in m: k._tri(i0, o + j, o + (j + 1) % m)
	if nr > 1: k.grid(rings, true, true, N)
static func _mouth(k: ArtKit, ex: String, out: float) -> void:
	k.paint("1a1d22", 0.2, 0.5)
	var pts: Array = []
	match ex:
		"happy":
			for i in 13: var x := -0.085 + 0.17 * i / 12.0; pts.push_back(Vector2(x, 0.128 + 0.034 * pow(x / 0.085, 2.0)))
		"wow":
			for i in 17: var a := TAU * i / 16.0; pts.push_back(Vector2(cos(a) * 0.026, 0.146 + sin(a) * 0.022))
		"hurt":
			for i in 7: pts.push_back(Vector2(-0.072 + 0.024 * i, 0.146 + (0.011 if i % 2 == 1 else -0.011)))
		"aim":
			pts = [Vector2(-0.06, 0.15), Vector2(0.0, 0.146), Vector2(0.06, 0.15)]
		_:
			pts = [Vector2(-0.07, 0.146), Vector2(0.07, 0.146)]
	if k.detail <= 0.45 and pts.size() > 5:   # (far off: fewer pieces)
		var few: Array = []
		for i in range(0, pts.size(), 3): few.push_back(pts[i])
		if few[few.size() - 1] != pts[pts.size() - 1]: few.push_back(pts[pts.size() - 1])
		pts = few
	for i in pts.size() - 1:
		var a: Array = ToyArt.on_skin(HEAD, SQ_HEAD, (pts[i] as Vector2).x, (pts[i] as Vector2).y, 1.0, out + 0.003)
		var b: Array = ToyArt.on_skin(HEAD, SQ_HEAD, (pts[i + 1] as Vector2).x, (pts[i + 1] as Vector2).y, 1.0, out + 0.003)
		k.strip_line(a[0], b[0], 0.013, ((a[1] as Vector3) + (b[1] as Vector3)).normalized())

# ---------------- its arms ----------------
## the upper arm, down from the shoulder (y 0) to the elbow (-UARM): dark and ribbed, a navy band at the elbow
static func _uarm(k: ArtKit) -> void:
	k.paint(DARK, 0.5, 0.42); k.at(Vector3(0, -UARM + 0.01, 0)); k.cyl(0.042, 0.045, UARM - 0.04, 14); k.pop()
	if k.detail > 0.45:
		var nr := 5 if k.detail > 0.6 else 3
		for i in nr: k.at(Vector3(0, -0.075 - i * 0.17 / float(nr - 1), 0)); k.torus(0.048, 0.011, 14, 4); k.pop()
	k.paint(NAVY, 0.3, 0.42); k.at(Vector3(0, -UARM + 0.005, 0)); k.cyl(0.054, 0.054, 0.04, 14); k.pop()
## the forearm, from the elbow (y 0, its copper ball) down to the wrist (-FARM): copper, two navy bands, a dark wrist
static func _farm(k: ArtKit, tint: String) -> void:
	_cu(k, tint); k.ball(Vector3.ZERO, Vector3(0.064, 0.064, 0.064), 14, 8)
	k.at(Vector3(0, -FARM + 0.03, 0))
	k.lathe(PackedVector2Array([Vector2(0.047, 0.0), Vector2(0.057, 0.05), Vector2(0.062, 0.13), Vector2(0.058, 0.19), Vector2(0.05, FARM - 0.06)]), 16, 0.0, TAU, true, true)
	k.pop()
	if k.detail > 0.45:
		k.paint(NAVY, 0.3, 0.42)
		for y: float in [-0.09, -0.21]: k.at(Vector3(0, y, 0)); k.torus(0.061, 0.012, 16, 4); k.pop()
	k.paint(DARK, 0.5, 0.42); k.at(Vector3(0, -FARM, 0)); k.cyl(0.032, 0.035, 0.035, 12); k.pop()
## a three-fingered claw from the wrist (y 0) down: how "claw" (a little open), "grip" (closed round a grip along x, GRIP_D
## below the wrist) or "flat" (straight, for a salute); its two fingers in front (+z), its thumb behind
static func _hand(k: ArtKit, how: String) -> void:
	var fine := k.detail > 0.6
	k.push(Transform3D(Basis.from_scale(Vector3.ONE * HAND_S), Vector3.ZERO))
	k.paint("4a4f58", 0.6, 0.36)
	k.ball(Vector3(0, -0.012, 0), Vector3(0.03, 0.022, 0.03), 12, 6)
	_box(k, Vector3(0.062, 0.055, 0.046), Vector3(0, -0.042, 0.0), 0.012, 2)
	for f: Array in [[Vector3(0.018, -0.064, 0.012), 1.0], [Vector3(-0.018, -0.064, 0.012), 1.0], [Vector3(0.0, -0.055, -0.02), -1.0]]:
		var b: Vector3 = f[0]; var sd: float = f[1]; var pts: Array
		match how:
			"grip":
				pts = [b, Vector3(b.x, -0.078, sd * 0.042), Vector3(b.x, -0.105, sd * 0.042), Vector3(b.x, -0.12, sd * 0.012)]
			"flat":
				pts = [b, b + Vector3(0, -0.045, sd * 0.003), b + Vector3(0, -0.085, sd * 0.004)]
			_:
				pts = [b, b + Vector3(0, -0.035, sd * 0.024), b + Vector3(0, -0.07, sd * 0.014), b + Vector3(0, -0.088, -sd * 0.008)]
		k.tube(ArtKit.spline(pts, 3 if fine else 1) if k.detail > 0.45 else PackedVector3Array(pts), 0.011, 8, true)
		if fine: k.ball(pts[1], Vector3(0.0135, 0.0135, 0.0135), 8, 5)   # (a knuckle)
	k.pop()

# ---------------- what it holds and throws and sends up ----------------
## its blaster (its grip at 0, the barrel along +z): a silver-blue body, cyan light strips, a ringed barrel, an orange tip
static func _blaster(k: ArtKit) -> void:
	var fine := k.detail > 0.6; var mid := k.detail > 0.45
	k.paint("2a2f38", 0.5, 0.45); k.at(Vector3(0, -0.005, -0.02), Vector3(-0.28, 0, 0)); _box(k, Vector3(0.03, 0.12, 0.048), Vector3.ZERO, 0.01, 2); k.pop()
	if mid: k.tube(PackedVector3Array([Vector3(0, 0.035, 0.02), Vector3(0, -0.02, 0.05), Vector3(0, -0.035, 0.03)]), 0.0055, 6, true)   # (the guard)
	k.paint("8f9bb0", 0.85, 0.28); _box(k, Vector3(0.056, 0.074, 0.3), Vector3(0, 0.085, 0.07), 0.016, 2)
	if mid:
		_box(k, Vector3(0.05, 0.03, 0.12), Vector3(0, 0.047, 0.16), 0.01, 1)
		k.paint("2a2f38", 0.5, 0.45); _bit(k, Vector3(0.026, 0.02, 0.2), Vector3(0, 0.131, 0.07))
		_disc(k, Vector3(0, 0.153, 0.04), Vector3(0, 0, 1), 0.016, 0.09, 10)
		k.paint(TRACE, 0.0, 0.4, ArtKit.PLAIN, 0, 0.9)
		for s: float in [1.0, -1.0]: _bit(k, Vector3(0.004, 0.012, 0.2), Vector3(s * 0.029, 0.09, 0.08))
	k.paint(SILVER, 1.0, 0.25); _disc(k, Vector3(0, 0.07, 0.29), Vector3(0, 0, 1), 0.022, 0.14, 12)
	if mid:
		k.paint(TRACE, 0.0, 0.4, ArtKit.PLAIN, 0, 0.9)
		for z: float in [0.255, 0.31]: _hoop(k, Vector3(0, 0.07, z), Vector3(0, 0, 1), 0.024, 0.005, 12, 4)
	k.paint(TIP, 0.3, 0.4, ArtKit.PLAIN, 0, 0.35); _disc(k, Vector3(0, 0.07, 0.374), Vector3(0, 0, 1), 0.027, 0.04, 12)
	if fine:
		k.paint("101215", 0.2, 0.8); _disc(k, Vector3(0, 0.07, 0.395), Vector3(0, 0, 1), 0.012, 0.004, 8)
		k.paint("2a2f38", 0.5, 0.45); k.dome(Vector3(0, 0.085, -0.08), Vector3(0, 0, -1), 0.03, 0.02, 10)
## the silver bomb: a ball with a dark band, a cap, a green light
static func _bomb(k: ArtKit) -> void:
	k.paint(SILVER, 1.0, 0.22); k.ball(Vector3.ZERO, Vector3(0.075, 0.075, 0.075), 16, 10)
	k.paint("2a2e35", 0.4, 0.5); k.torus(0.075, 0.007, 16, 4); k.at(Vector3(0, 0.068, 0)); k.cyl(0.025, 0.022, 0.024, 10); k.pop()
	k.paint("6dff8a", 0.0, 0.3, ArtKit.PLAIN, 0, 0.9); k.dome(Vector3(0, 0.091, 0), Vector3.UP, 0.012, 0.012, 8)
## one of its missiles (along +z): a white body, a red nose, four fins, a dark nozzle
static func _missile(k: ArtKit) -> void:
	k.paint("e9ecef", 0.3, 0.35); _disc(k, Vector3(0, 0, -0.015), Vector3(0, 0, 1), 0.028, 0.19, 10)
	k.paint("d3332e", 0.2, 0.4); k.at(Vector3(0, 0, 0.08), Vector3(PI / 2.0, 0, 0)); k.lathe(PackedVector2Array([Vector2(0.028, 0.0), Vector2(0.022, 0.035), Vector2(0.0, 0.07)]), 10); k.pop()
	for i in 4: k.at(Vector3.ZERO, Vector3(0, 0, PI / 4.0 + i * PI / 2.0)); _bit(k, Vector3(0.004, 0.05, 0.05), Vector3(0, 0.04, -0.085)); k.pop()
	k.paint("2a2e35", 0.4, 0.5); _disc(k, Vector3(0, 0, -0.115), Vector3(0, 0, 1), 0.02, 0.012, 8)

# ---------------- its meshes ----------------
const DETAIL := [1.0, 0.55, 0.3]
const TINTED := ["lower", "chest", "wheel", "helmet", "farm"]
## a piece of it at a level of detail (0 near, 1 a little way off, 2 far: what its far meshes are made of), its copper tint
static func part(name: String, lod := 0, tint := COPPER) -> ArrayMesh:
	var right := name.ends_with("_r"); var base := name.trim_suffix("_r").trim_suffix("_l")
	var key := "%s%s_%d" % [name, ("_" + tint) if base in TINTED else "", lod]
	var make: Callable
	if base.begins_with("belt"):
		var ph := int(base.substr(4)); make = func(k: ArtKit) -> void: _belt(k, ph)
	elif base.begins_with("face_"):
		var ex := base.substr(5); make = func(k: ArtKit) -> void: _face(k, ex)
	elif base.begins_with("hand_"):
		var how := base.substr(5); make = func(k: ArtKit) -> void: _hand(k, how)
	else:
		match base:
			"lower": make = func(k: ArtKit) -> void: _lower(k, tint)
			"wheel": make = func(k: ArtKit) -> void: _wheel(k, tint)
			"chest": make = func(k: ArtKit) -> void: _chest(k, tint)
			"cover": make = func(k: ArtKit) -> void: _cover(k)
			"trim": make = func(k: ArtKit) -> void: _trim(k)
			"gear_big": make = func(k: ArtKit) -> void: _gear(k, float(GEARS[0][1]), int(GEARS[0][2]), 0.018)
			"gear_small": make = func(k: ArtKit) -> void: _gear(k, float(GEARS[2][1]), int(GEARS[2][2]), 0.016)
			"key": make = func(k: ArtKit) -> void: _key(k)
			"helmet": make = func(k: ArtKit) -> void: _helmet(k, tint)
			"uarm": make = func(k: ArtKit) -> void: _uarm(k)
			"farm": make = func(k: ArtKit) -> void: _farm(k, tint)
			"blaster": make = func(k: ArtKit) -> void: _blaster(k)
			"bomb": make = func(k: ArtKit) -> void: _bomb(k)
			"missile": make = func(k: ArtKit) -> void: _missile(k)
	var paint := func(k: ArtKit) -> void:
		if right: k.push(Transform3D(Basis.from_scale(Vector3(-1, 1, 1)), Vector3.ZERO))
		make.call(k)
		if right: k.pop()
	return _mesh(key, paint, DETAIL[lod])

# ---------------- its rig ----------------
## its body as nodes under root: the lower body (what does not move of it, the two belts, the four big wheels); the upper body
## on its waist (the chest; the clear cover and its screws on their hinge; the three gears; the key; the head with its helmet
## and face; both arms; the blaster; the bomb in its right claw, hidden till it throws). Returned by name, with the list of
## its pieces. m: its art material (gm: the cover's glass); null for a rig that is only measured (far meshes)
static func bot_rig(root: Node3D, m: Material, gm: Material, tint := COPPER) -> Dictionary:
	var R := {"root": root, "tint": tint, "parts": [], "lod": 0, "face": "happy", "hands": {"l": "claw", "r": "claw"}, "phase": [0, 0], "belt_s": [0.0, 0.0], "held": "", "face_hold": 0.0}
	var add := func(parent: Node3D, mesh_name: String, nm: String, mm: Material) -> MeshInstance3D:
		var mi := MeshInstance3D.new(); mi.mesh = part(mesh_name, 0, tint); mi.material_override = mm; mi.name = nm; parent.add_child(mi)
		(R.parts as Array).push_back([mi, mesh_name]); return mi
	var low := Node3D.new(); low.name = "Lower"; root.add_child(low); R.lower = low
	R.lower_mi = add.call(low, "lower", "LowerBody", m)
	for sd: String in ["l", "r"]:
		var s := 1.0 if sd == "l" else -1.0
		var b: MeshInstance3D = add.call(low, "belt0", "Belt_" + sd, m); b.position = Vector3(s * TREAD_X, 0, 0); R["belt_" + sd] = b
		for fb: String in ["f", "b"]:
			var w: MeshInstance3D = add.call(low, "wheel_" + sd, "Wheel_" + sd + fb, m); w.position = Vector3(s * TREAD_X, WHEEL_Y, WHEEL_Z if fb == "f" else -WHEEL_Z)
			R["wheel_" + sd + fb] = w
	var up := Node3D.new(); up.name = "Upper"; up.rotation_order = EULER_ORDER_YXZ; root.add_child(up); up.position = Vector3(0, TURRET_Y, 0); R.upper = up
	R.chest = add.call(up, "chest", "Chest", m)
	var hinge := Node3D.new(); hinge.name = "Hinge"; up.add_child(hinge); hinge.position = HINGE; R.hinge = hinge
	var cov: MeshInstance3D = add.call(hinge, "cover", "Cover", gm); cov.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; cov.set_meta("no_cast", true); R.glass = cov
	R.trim = add.call(hinge, "trim", "Trim", m)
	var gl: Array = []
	for i in 3:
		var g: MeshInstance3D = add.call(up, "gear_big" if i < 2 else "gear_small", "Gear%d" % i, m); g.position = GEARS[i][0]; gl.push_back(g)
	(gl[1] as Node3D).rotation.z = PI / float(GEARS[1][2])   # (its teeth between the other's)
	R.gears = gl
	R.key = add.call(up, "key", "Key", m); (R.key as Node3D).position = KEY_AT
	var hd := Node3D.new(); hd.name = "Head"; up.add_child(hd); hd.position = NECK; R.head = hd
	R.helmet = add.call(hd, "helmet", "Helmet", m); R.face_mi = add.call(hd, "face_happy", "Face", m)
	for sd: String in ["l", "r"]:
		R["uarm_" + sd] = add.call(up, "uarm", "UArm_" + sd, m); R["farm_" + sd] = add.call(up, "farm", "FArm_" + sd, m)
		R["hand_" + sd] = add.call(up, "hand_claw_" + sd, "Hand_" + sd, m)
	R.blaster = add.call(up, "blaster", "Blaster", m)
	var bomb: MeshInstance3D = add.call(R.hand_r, "bomb", "Bomb", m); bomb.position = Vector3(0, -GRIP_D, 0.0); bomb.visible = false; R.bomb = bomb
	pose(R, drive(0.0, 0.0))
	return R

static func _rename(R: Dictionary, mi: MeshInstance3D, nm: String) -> void:
	for it: Array in R.parts:
		if it[0] == mi: it[1] = nm

## its face as it looks now (EXPRESSIONS)
static func set_face(R: Dictionary, ex: String) -> void:
	if ex == str(R.face): return
	R.face = ex; var mi: MeshInstance3D = R.face_mi; mi.mesh = part("face_" + ex, int(R.lod), str(R.tint)); _rename(R, mi, "face_" + ex)

## its pieces as fine as lod says (0 near, 1 a little way off; 2 is what the far meshes are made of)
static func set_lod(R: Dictionary, lod: int) -> void:
	if int(R.lod) == lod: return
	R.lod = lod
	for it: Array in R.parts: (it[0] as MeshInstance3D).mesh = part(str(it[1]), lod, str(R.tint))
	(R.trim as Node3D).visible = lod == 0   # (its screws only near)

## where a claw goes to hold the blaster bf by its grip: the claw round it, its wrist toward `wrist`
static func hold(bf: Transform3D, wrist: Vector3) -> Transform3D:
	var x := bf.basis.y.normalized(); var y := (wrist - x * wrist.dot(x)).normalized(); var z := x.cross(y)
	return Transform3D(Basis(x, y, z), bf.origin + y * GRIP_D)

# ---------------- its poses (in its upper body's frame) ----------------
## rolling along: its arms down at its sides, swinging a little as it goes (ph; amp: how much), its head nodding; armed: the
## blaster ready in its left claw, down by its side
static func drive(ph: float, amp: float, armed := false) -> Dictionary:
	var sw := sin(ph) * 0.06 * amp
	var P := {"hrot": Vector3(0.035 * sin(ph * 2.0) * amp, 0.0, 0.0), "lean": 0.0, "face": "happy", "held": "", "blaster": HOLSTER}
	for sd: String in ["l", "r"]:
		var s := 1.0 if sd == "l" else -1.0
		P["hand_" + sd] = Transform3D(Basis.from_euler(Vector3(-0.12, 0.0, s * 0.1)), Vector3(s * 0.5, -0.06, 0.07 + sw * s))
		P["pole_" + sd] = Vector3(s * 0.35, 0.0, -1.0); P["grip_" + sd] = "claw"
	if armed:
		var bf := ToyArt.rifle_xf(Vector3(0.5, -0.07, 0.17), Vector3(0.0, -0.4, 1.0), Vector3(0, 1, 0))
		P.blaster = bf; P.hand_l = hold(bf, Vector3(-0.1, 0.9, -0.3)); P.grip_l = "grip"; P.pole_l = Vector3(0.4, 0.0, -1.0); P.held = "l"
	return P

## aiming its blaster at something pitch up (radians) straight ahead: its left arm out, the blaster at its shoulder's height;
## its right claw up by its chest; its eyes narrowed
static func aim(pitch: float) -> Dictionary:
	var P := drive(0.0, 0.0); var dir := Vector3(0.0, sin(pitch), cos(pitch))
	var bf := ToyArt.rifle_xf(Vector3(0.24, 0.38, 0.36) + dir * 0.05, dir, Vector3(0, 1, 0))
	P.blaster = bf; P.hand_l = hold(bf, Vector3(0.15, 0.45, -0.9)); P.grip_l = "grip"; P.pole_l = Vector3(1.0, -0.7, -0.3); P.held = "l"
	P.hand_r = Transform3D(Basis.from_euler(Vector3(-0.9, 0.0, -0.3)), Vector3(-0.42, 0.14, 0.24)); P.pole_r = Vector3(-0.6, -0.3, -1.0)
	P.face = "aim"; P.hrot = Vector3(-pitch * 0.5, 0.0, 0.0); P.lean = 0.03
	return P

## saluting (the film's): its right claw flat at its brow, the left arm down
static func salute() -> Dictionary:
	var P := drive(0.0, 0.0)
	var w := Vector3(-0.36, 1.0, 0.16)   # (the wrist, by the right side of its head)
	var fing := (Vector3(-0.25, 1.1, 0.29) - w).normalized(); var y := -fing; var z := Vector3(0.35, -0.2, 0.9); z = (z - y * z.dot(y)).normalized(); var x := y.cross(z)
	P.hand_r = Transform3D(Basis(x, y, z), w); P.pole_r = Vector3(-1.0, 0.15, -0.25); P.grip_r = "flat"; P.hrot = Vector3(-0.05, 0.0, 0.06)
	return P

## throwing the silver bomb (t 0..1) with its right claw: back and up behind its shoulder, over, and through; it goes at
## RELEASE
const RELEASE := 0.6
static func throw(t: float) -> Dictionary:
	var P := drive(0.0, 0.0)
	var keys := [[0.0, Vector3(-0.5, -0.06, 0.07)], [0.45, Vector3(-0.48, 0.82, -0.3)], [RELEASE, Vector3(-0.34, 0.98, 0.22)], [0.8, Vector3(-0.22, 0.5, 0.5)], [1.0, Vector3(-0.48, 0.05, 0.2)]]
	var a: Array = keys[0]; var b: Array = keys[keys.size() - 1]
	for i in keys.size() - 1:
		if t >= float(keys[i][0]) and t <= float(keys[i + 1][0]): a = keys[i]; b = keys[i + 1]; break
	var f := smoothstep(0.0, 1.0, (t - float(a[0])) / maxf(float(b[0]) - float(a[0]), 0.001)); var w: Vector3 = (a[1] as Vector3).lerp(b[1], f)
	var y := (w - Vector3(-SHO.x, SHO.y, 0.0)).normalized() * -1.0; var z := Vector3(0, 0, 1); z = (z - y * z.dot(y)).normalized()
	P.hand_r = Transform3D(Basis(y.cross(z), y, z), w); P.pole_r = Vector3(-1.0, -0.6, -0.5); P.grip_r = "grip"
	P.hrot = Vector3(-0.1, -0.2, 0.0); P.lean = 0.06 * sin(t * PI)
	return P

## sending its missiles up out of its back (t 0..1): it braces, leans forward a little and looks up after them
static func launch(t: float) -> Dictionary:
	var P := drive(0.0, 0.0); var f := sin(clampf(t, 0.0, 1.0) * PI)
	P.lean = 0.1 * f; P.hrot = Vector3(-0.28 * f, 0.0, 0.0); P.face = "wow"
	for sd: String in ["l", "r"]:
		var s := 1.0 if sd == "l" else -1.0
		P["hand_" + sd] = Transform3D(Basis.from_euler(Vector3(-0.3, 0.0, s * 0.5)), Vector3(s * 0.58, 0.06 + 0.05 * f, 0.1)); P["pole_" + sd] = Vector3(s, 0.2, -0.6)
	return P

## a pose by its name (what the far meshes are made in)
static func pose_of(nm: String) -> Dictionary:
	match nm:
		"aim": return aim(0.0)
		"salute": return salute()
		"throw": return throw(0.45)
		"launch": return launch(0.5)
		"armed": return drive(0.0, 0.0, true)
	return drive(0.0, 0.0)

## puts it in a pose (its upper body's turn on its waist is the caller's: R.upper.rotation.y)
static func pose(R: Dictionary, P: Dictionary) -> void:
	(R.head as Node3D).rotation = P.hrot; (R.upper as Node3D).rotation.x = float(P.lean)
	var held := str(P.get("held", ""))
	for sd: String in ["l", "r"]:
		var s := 1.0 if sd == "l" else -1.0; var sh := Vector3(s * SHO.x, SHO.y, SHO.z)
		var hx: Transform3D = P["hand_" + sd]; var pole: Vector3 = P["pole_" + sd]
		var ik := ToyArt._ik(sh, hx.origin, UARM, FARM, pole); var el: Vector3 = ik[0]; var wr: Vector3 = ik[1]
		ToyArt._bone(R["uarm_" + sd], sh, el, -pole); ToyArt._bone(R["farm_" + sd], el, wr, -pole)
		var hm: MeshInstance3D = R["hand_" + sd]; hm.transform = Transform3D(hx.basis, wr)
		if held == sd: (R.blaster as Node3D).transform = hm.transform * (hx.affine_inverse() * (P.blaster as Transform3D))   # (it stays in the claw)
		var how := str(P.get("grip_" + sd, "claw"))
		if how != str((R.hands as Dictionary)[sd]):
			(R.hands as Dictionary)[sd] = how; var nm := "hand_%s_%s" % [how, sd]; hm.mesh = part(nm, int(R.lod), str(R.tint)); _rename(R, hm, nm)
	if held == "": (R.blaster as Node3D).transform = P.blaster
	R.held = held
	if float(R.face_hold) <= 0.0: set_face(R, str(P.face))

## its treads run on: the left one dl and the right one dr metres (forward on): the lugs go round and the wheels turn (shown
## no faster than the eye can follow: a third of a lug, half a hole's turn, a frame)
static func roll(R: Dictionary, dl: float, dr: float) -> void:
	var bs: Array = R.belt_s; var sp := lug_sp()
	for i in 2:
		var d := dl if i == 0 else dr; var sd := "l" if i == 0 else "r"
		bs[i] = fposmod(float(bs[i]) - clampf(d, -sp * 0.3, sp * 0.3), sp)   # (going forward its top run goes forward: back along the belt's way round)
		var ph := int(floor(float(bs[i]) / sp * PHASES)) % PHASES
		if ph != int(R.phase[i]):
			R.phase[i] = ph; var mi: MeshInstance3D = R["belt_" + sd]; mi.mesh = part("belt%d" % ph, int(R.lod)); _rename(R, mi, "belt%d" % ph)
		var wa := clampf(d / WHEEL_R, -0.55, 0.55)
		for fb: String in ["f", "b"]: (R["wheel_" + sd + fb] as Node3D).rotation.x += wa
## its gears turn (rate: radians a second; the small one faster, the other way)
static func spin(R: Dictionary, dt: float, rate: float) -> void:
	var g: Array = R.gears
	(g[0] as Node3D).rotation.z += dt * rate; (g[1] as Node3D).rotation.z -= dt * rate; (g[2] as Node3D).rotation.z -= dt * rate * float(GEARS[0][2]) / float(GEARS[2][2])

## the blaster's muzzle, in its root's frame (as posed now)
static func muzzle(R: Dictionary) -> Vector3:
	return (R.upper as Node3D).transform * (R.blaster as Node3D).transform * BL_MUZZLE
## a point of its upper body (in that frame) in its root's
static func up_point(R: Dictionary, p: Vector3) -> Vector3: return (R.upper as Node3D).transform * p

## all of it made now for these tints (as a level starts, not at the first sight of a pose or a face: a far pose is a rig of
## its own, posed and merged, a few milliseconds)
const POSES := ["drive", "armed", "aim", "salute", "throw", "launch"]
static func warm(tints: Array) -> void:
	var plain := ["cover", "trim", "gear_big", "gear_small", "key", "uarm", "blaster", "bomb"]
	for i in PHASES: plain.push_back("belt%d" % i)
	for ex: String in EXPRESSIONS: plain.push_back("face_" + ex)
	for how: String in ["claw", "grip", "flat"]: plain.append_array(["hand_%s_l" % how, "hand_%s_r" % how])
	for lod in 2:
		for nm: String in plain: part(nm, lod)
		for t: String in tints:
			for nm: String in ["lower", "chest", "wheel_l", "wheel_r", "helmet", "farm"]: part(nm, lod, t)
	part("missile", 1); far_glass()
	for t: String in tints:
		far_lower(t)
		for p: String in POSES: far_upper(p, t)
	# what a fall reads of its pieces, read now: their corners at their coarsest (what it is laid down by) and, a little
	# coarser than near as it falls, what they are made of (the one mesh it is drawn as once it lies still: ToyBreak.fuse)
	RaceArt.arrays(part("missile", 1))
	for nm: String in plain: corners(nm); RaceArt.arrays(part(nm, 1))
	for t: String in tints:
		for nm: String in ["lower", "chest", "wheel_l", "wheel_r", "helmet", "farm"]: corners(nm, t); RaceArt.arrays(part(nm, 1, t))

## the corners of one of its pieces at its coarsest, each once (the mesh has each as often as faces meet there): what a robot
## that falls is laid down by (ToyBreak._bot_lie). Read out of the mesh once (warm, as a level starts), not at every fall
static var _corners := {}
static func corners(name: String, tint := COPPER) -> PackedVector3Array:
	var base := name.trim_suffix("_r").trim_suffix("_l"); var key := name + (("_" + tint) if base in TINTED else "")
	if not _corners.has(key):
		var seen := {}; var out := PackedVector3Array()
		for v: Vector3 in (RaceArt.arrays(part(name, 2, tint))[Mesh.ARRAY_VERTEX] as PackedVector3Array):
			if not seen.has(v): seen[v] = true; out.push_back(v)
		_corners[key] = out
	return _corners[key]

# ---------------- far off ----------------
## all of its lower body as one coarse mesh (its belts as they stand, its wheels): one for each colour
static func far_lower(tint := COPPER) -> ArrayMesh:
	var key := "low|" + tint
	if _far.has(key): return _far[key]
	var items := [["lower", Transform3D.IDENTITY]]
	for s: float in [1.0, -1.0]:
		var sd := "l" if s > 0.0 else "r"
		items.push_back(["belt0", Transform3D(Basis.IDENTITY, Vector3(s * TREAD_X, 0, 0))])
		for z: float in [WHEEL_Z, -WHEEL_Z]: items.push_back(["wheel_" + sd, Transform3D(Basis.IDENTITY, Vector3(s * TREAD_X, WHEEL_Y, z))])
	_far[key] = _merge(items, tint)
	return _far[key]
## its upper body as one coarse mesh in a pose (pose_of's names), in that body's own frame (it turns on the far lower body),
## all but the clear cover and the screws on it; made once on a rig of its own and kept
static func far_upper(pose_name: String, tint := COPPER) -> ArrayMesh:
	var key := "up|%s|%s" % [pose_name, tint]
	if _far.has(key): return _far[key]
	var root := Node3D.new(); var R := bot_rig(root, null, null, tint); pose(R, pose_of(pose_name))
	var items := []; var up: Node3D = R.upper
	for it: Array in R.parts:
		var mi: MeshInstance3D = it[0]
		if mi == R.glass or mi == R.trim or not up.is_ancestor_of(mi) or not mi.visible: continue
		var t := Transform3D.IDENTITY; var a: Node = mi
		while a != up: t = (a as Node3D).transform * t; a = a.get_parent()
		items.push_back([str(it[1]), t])
	_far[key] = _merge(items, tint); root.free()
	return _far[key]
## the clear cover, far off (in the upper body's frame, shut)
static func far_glass() -> ArrayMesh:
	if not _far.has("glass"): _far["glass"] = _merge([["cover", Transform3D(Basis.IDENTITY, HINGE)]], COPPER)
	return _far["glass"]
static func _merge(items: Array, tint: String) -> ArrayMesh:
	var vs := PackedVector3Array(); var ns := PackedVector3Array(); var cs := PackedColorArray(); var uv := PackedVector2Array(); var uv2 := PackedVector2Array(); var idx := PackedInt32Array()
	for it: Array in items:
		var t: Transform3D = it[1]; var arr: Array = RaceArt.arrays(part(str(it[0]), 2, tint)); var nb := t.basis.inverse().transposed(); var o := vs.size()
		for v: Vector3 in arr[Mesh.ARRAY_VERTEX]: vs.push_back(t * v)
		for n: Vector3 in arr[Mesh.ARRAY_NORMAL]: ns.push_back((nb * n).normalized())
		cs.append_array(arr[Mesh.ARRAY_COLOR]); uv.append_array(arr[Mesh.ARRAY_TEX_UV]); uv2.append_array(arr[Mesh.ARRAY_TEX_UV2])
		for i: int in arr[Mesh.ARRAY_INDEX]: idx.push_back(i + o)
	var out := []; out.resize(Mesh.ARRAY_MAX)
	out[Mesh.ARRAY_VERTEX] = vs; out[Mesh.ARRAY_NORMAL] = ns; out[Mesh.ARRAY_COLOR] = cs; out[Mesh.ARRAY_TEX_UV] = uv; out[Mesh.ARRAY_TEX_UV2] = uv2; out[Mesh.ARRAY_INDEX] = idx
	var am := ArrayMesh.new(); am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, out)
	return am
