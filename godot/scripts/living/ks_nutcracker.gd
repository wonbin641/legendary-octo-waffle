class_name KsNutcracker
extends KsBase
## 호두까기 인형 (1.90.0, the owner's guide §6.7). A wooden soldier 3.4 m tall, painted over its grain: a royal-blue coat with
## two rows of gold buttons, gold hussar braid and fringed epaulettes, a white belt, a red standing collar; red trousers with a
## gold stripe; glossy black boots; a tall black shako with a gold sunburst, a red stone, gold cords and a red plume; big
## staring eyes under fierce black brows, a big nose, rosy cheeks, white wool hair, a white handlebar moustache, and a square
## jaw with a white wool beard, worked by a lever on its back.
## Its rule: six march as one, in step with the waltz. A squad is a drummer, two guards with sabres and three muskets whose
## corks fly on strings. They march along the room's floor ways (ToyMatch.LIVING_EDGES) in a column, one step a beat, the
## step on the downbeat a stamp, and when they see you near they halt in a line: the drum rolls a whole bar and the three
## muskets fire together on the next downbeat (a gold glint at each muzzle the while), a volley every two bars. The guards'
## sabres are up on beats one and two: a shot to their front clangs off; on beat three, or from behind (the lever, a weak
## spot), it goes in. A guard lunges within 5 m (a fan, 0.75 bar); any of them bites within 2 m (its jaw gapes 0.75 bar).
## Break the drummer first: the squad loses the beat, marches out of step and its muskets fire each on its own, wider. The
## third squad stands in a line on the mantel over the whole room: woken, it steps up to the shelf's edge to fire down (back
## into its line as the airship comes by, and a salute as it passes). Broken, one
## splits down its grain into two halves (raw wood inside), its jaw drops off, its shako rolls away, its drum rolls off on
## its rim, its cork dangles on its string

const ROLES := {"drum": {"hp": 150.0}, "guard": {"hp": 220.0}, "musket": {"hp": 130.0}}
const SQUAD := ["drum", "guard", "guard", "musket", "musket", "musket"]
const MARCH := 2.4                    # m/s: one step a beat (0.8 m), in step
const VOLLEY_EVERY := 2               # bars: the drum rolls one, the muskets fire on the downbeat after it
const CORK := {"speed": 28.0, "range": 18.0, "dmg": 18.0}
const CORK_HIGH := 34.0               # the mantel's line: its corks reach the floor 19 m below, as far out as it sees (LivingShots: opts range)
const PARRY_BEATS := [0, 1]
const PARRY_HALF := 1.0472            # +-60 deg
const LUNGE := {"reach": 3.0, "dmg": 35.0}
const LUNGE_R := 5.0                  # it lunges at you this near...
const LUNGE_SLIDE := 1.2              # ...sliding this far as it thrusts...
const LUNGE_HALF := 0.8               # ...and hits you within its fan (the warning's own: LivingFx's half_ang)
const LUNGE_KB := 5.0
const CHOMP := {"reach": 2.0, "dmg": 50.0}
const CHOMP_KB := 3.0
const PARTS := [
	{"id": "shako", "o": Vector3(0, 3.15, 0), "r": 0.45, "mult": 0.3, "weak": false},
	{"id": "head", "o": Vector3(0, 2.55, 0.05), "r": 0.42, "mult": 1.5, "weak": true},
	{"id": "lever", "o": Vector3(0, 2.4, -0.42), "r": 0.28, "mult": 2.5, "weak": true},
	{"id": "body", "o": Vector3(0, 1.55, 0), "r": 0.6, "mult": 1.0, "weak": false},
	{"id": "legs", "o": Vector3(0, 0.6, 0), "r": 0.5, "mult": 0.8, "weak": false},
]
const SPREAD := 0.045                 # a cork's scatter (radians, one sigma)...
const RAGGED := 1.6                   # ...this much wider once the drum is gone
const HOLD_R := 14.0                  # the squad halts in its line this near you, seeing you...
const LOSE_R := 18.0                  # ...and marches on past the cork's reach...
const LOSE_T := 3.0                   # ...or not seeing you this long
const GAP := 2.0                      # between two in the column
const COLUMN := [1, 0, 3, 4, 5, 2]    # the column by squad slot: a guard first, the drum, the muskets, the other guard
## the line by squad slot (across, toward you): the drum behind the middle, the guards out on the flanks, a step ahead
const LINE := [Vector2(0.0, -2.4), Vector2(-4.8, 1.0), Vector2(4.8, 1.0), Vector2(-2.4, 0.0), Vector2(0.0, 0.0), Vector2(2.4, 0.0)]
const ROW := 4.4
const MANTEL_X := 61.4
## the mantel's line by squad slot, along it (clear of its three photo frames, x 60.8..62.2 at z -4, 5 and 11, and of its
## candlesticks at z -17.5 and 17.5): the drum in the middle, the guards at its ends, the muskets between
const MANTEL_Z := [0.5, -14.0, 14.7, -7.0, 8.0, -10.5]
const MANTEL_SC := 0.85
const SALUTE_R := 9.0                 # the airship this near one of the mantel's line: its salute
const LIP_X := 58.7                   # woken, the mantel's line at the shelf's edge (its front at x 58): it sees down into the room
const SHIP_CLEAR := 13.0              # ...and back in its line (x 61.4, clear of the gondola) while the airship is this near it
const LOOK_Y := 2.3                   # asleep, it looks out over the shelf's edge from this high above it
# its paint
const COAT := "2446a8"; const GOLD := "d9b24c"; const TROUSERS := "b3262e"; const SKIN := "f1cfae"; const WOOL := "f7f3ea"
const RAW := "dcbb8c"; const BOOT := "17171c"; const PLUME := "d42a2a"; const STEEL := "d5dbe1"; const STOCK := "7a4a24"
const SHELL := "f2ede2"; const BRAID := "e2bd55"
# its body (at scale 1: 3.4 m to the top of its shako)
const HIP_Y := 1.15; const HIP_X := 0.18
const NECK := 1.05                    # its head's joint over its hips (2.2 m)
const SHOULDER := Vector3(0.47, 0.87, 0.0)
const UPPER := 0.44; const FORE := 0.44
const JAW_AT := Vector3(0.0, 0.22, -0.18)   # its jaw's hinge in its head (2.42 m, inside, behind)
const JAW_OPEN := 0.55
const SHAKO_Y := 0.70
const MUZZLE := Vector3(0.0, 0.025, 1.53)   # (its gun's)
const DRUM_AT := Vector3(0.24, 0.02, 0.36); const DRUM_UP := Vector3(-0.28, 0.93, 0.24)
## outlines (radius, height): its coat from the hem (over its hips), its head from its neck, its shako from its rim
const COAT_PROF := [Vector2(0.47, -0.17), Vector2(0.468, -0.12), Vector2(0.445, 0.0), Vector2(0.405, 0.12), Vector2(0.38, 0.21), Vector2(0.395, 0.32),
	Vector2(0.425, 0.48), Vector2(0.44, 0.62), Vector2(0.43, 0.75), Vector2(0.4, 0.84), Vector2(0.33, 0.92), Vector2(0.26, 0.97), Vector2(0.235, 1.0)]
const HEAD_PROF := [Vector2(0.255, 0.0), Vector2(0.3, 0.05), Vector2(0.325, 0.14), Vector2(0.335, 0.3), Vector2(0.335, 0.5), Vector2(0.33, 0.66), Vector2(0.32, 0.72), Vector2(0.0, 0.725)]
const SHAKO_PROF := [Vector2(0.0, -0.01), Vector2(0.335, -0.01), Vector2(0.338, 0.03), Vector2(0.345, 0.22), Vector2(0.365, 0.48), Vector2(0.372, 0.535), Vector2(0.366, 0.548), Vector2(0.0, 0.552)]

static var _floor := {}               # the floor's ways (its own copy of ToyMatch's, no climbs, no flights)

# ---------------- its shape ----------------
static func _prof(a: Array, dy := 0.0) -> PackedVector2Array:
	var out := PackedVector2Array()
	for v: Vector2 in a: out.push_back(Vector2(v.x, v.y + dy))
	return out
## an outline's radius at y
static func _r_at(a: Array, y: float) -> float:
	for i in a.size() - 1:
		var p: Vector2 = a[i]; var q: Vector2 = a[i + 1]
		if absf(q.y - p.y) > 1e-5 and y >= minf(p.y, q.y) and y <= maxf(p.y, q.y): return lerpf(p.x, q.x, (y - p.y) / (q.y - p.y))
	return (a[0] as Vector2).x if y < (a[0] as Vector2).y else (a[a.size() - 2] as Vector2).x
## a frame on a round body (its outline `prof`) at angle a round it (0 its front, + to its left) and height y, +z out
static func _on(k: ArtKit, prof: Array, a: float, y: float, lift := 0.0) -> void:
	var r := _r_at(prof, y) + lift; var d := Vector3(sin(a), 0.0, cos(a))
	k.toward(Vector3(d.x * r, y, d.z * r), -d, Vector3.UP)
## a point on a round body
static func _pt(prof: Array, a: float, y: float, lift := 0.0) -> Vector3:
	var r := _r_at(prof, y) + lift; return Vector3(sin(a) * r, y, cos(a) * r)
## a flat strap lying on a round body along pts (its way out at each point: nrm), w wide, th thick
static func _strap(k: ArtKit, pts: PackedVector3Array, nrm: PackedVector3Array, w: float, th: float) -> void:
	var rings: Array = []
	for i in pts.size():
		var t := (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized()
		var n := nrm[i]; var x := t.cross(n).normalized() * (w * 0.5); var o := n * th
		rings.push_back(PackedVector3Array([pts[i] - x, pts[i] + x, pts[i] + x + o, pts[i] - x + o]))
	k.grid(rings, true, false)
	k.cap(rings[0], pts[1]); k.cap(rings[rings.size() - 1], pts[pts.size() - 2])
## a sunburst: n long rays and n short
static func _sun(ro: float, ri: float, n: int) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in n * 2:
		var a := PI * 0.5 + PI * i / float(n); var r := ro if i % 2 == 0 else ri
		out.push_back(Vector2(cos(a), sin(a)) * r)
	return out
## a basis whose y is `up` and whose z leans to `hint`
static func _frame(up: Vector3, hint: Vector3) -> Basis:
	var y := up.normalized(); var z := hint - y * hint.dot(y)
	if z.length() < 1e-4: z = Vector3.BACK - y * y.z
	if z.length() < 1e-4: z = Vector3.RIGHT - y * y.x
	z = z.normalized(); return Basis(y.cross(z), y, z)
## a basis whose z is `fwd` and whose y leans to `up` (a gun's)
static func _gframe(fwd: Vector3, up: Vector3) -> Basis:
	var z := fwd.normalized(); var y := up - z * up.dot(z)
	if y.length() < 1e-4: y = Vector3.UP - z * z.y
	y = y.normalized(); return Basis(y.cross(z), y, z)

## a leg (from its hip down): red trousers with a gold stripe, a gold cuff, a glossy black boot with its toe out front
static func _leg(k: ArtKit) -> void:
	k.paint(TROUSERS, 0.02, 0.36).lathe(PackedVector2Array([Vector2(0.148, -0.56), Vector2(0.152, -0.4), Vector2(0.158, -0.2), Vector2(0.16, 0.0), Vector2(0.13, 0.08), Vector2(0.0, 0.09)]), 18)
	k.paint(GOLD, 0.75, 0.3)
	for s: float in [-1.0, 1.0]: k.rbox(Vector3(0.016, 0.5, 0.045), Vector3(s * 0.153, -0.3, 0.0), 0.006, 1)
	k.paint(BOOT, 0.12, 0.14).lathe(PackedVector2Array([Vector2(0.0, -1.1), Vector2(0.15, -1.1), Vector2(0.162, -1.06), Vector2(0.165, -0.85),
		Vector2(0.16, -0.68), Vector2(0.168, -0.6), Vector2(0.178, -0.55), Vector2(0.17, -0.52), Vector2(0.142, -0.515)]), 18)
	k.ball(Vector3(0.0, -1.06, 0.1), Vector3(0.145, 0.085, 0.2), 16, 8)
	k.paint("2a1d14", 0.0, 0.6).rbox(Vector3(0.31, 0.045, 0.5), Vector3(0.0, -1.128, 0.06), 0.015, 1)
	k.rbox(Vector3(0.27, 0.07, 0.13), Vector3(0.0, -1.115, -0.115), 0.015, 1)
	k.paint(GOLD, 0.8, 0.28); k.at(Vector3(0.0, -0.553, 0.0)); k.torus(0.174, 0.017, 20, 5); k.pop()

## its coat (from its hips): the skirt, the waist, the chest, braid and buttons, the belt, the collar, the epaulettes.
## half: 0 all round; 1 or -1 only that side (a split half: its left, +x, or its right)
static func _coat(k: ArtKit, half := 0.0) -> void:
	var a0 := 0.0; var a1 := TAU
	if half > 0.0: a0 = -PI * 0.5; a1 = PI * 0.5
	elif half < 0.0: a0 = PI * 0.5; a1 = PI * 1.5
	k.paint(COAT, 0.05, 0.34, ArtKit.WORN).lathe(_prof(COAT_PROF), 24, a0, a1)
	if half == 0.0:
		k.paint("132a66", 0.0, 0.7); k.at(Vector3(0.0, -0.16, 0.0)); k.cyl(0.455, 0.455, 0.012, 22); k.pop()   # (under its skirt)
	var on := func(a: float) -> bool: return half == 0.0 or (sin(a) * half >= -0.001)
	# braid: four gold cords across its chest, a knot at each end; two rows of buttons on them
	k.paint(BRAID, 0.75, 0.3)
	for y: float in [0.42, 0.52, 0.62, 0.72]:
		var hw := 0.5 - (y - 0.42) * 0.25; var pts := PackedVector3Array()
		for i in 9:
			var a := lerpf(-hw, hw, i / 8.0)
			if half != 0.0: a = lerpf(0.0, hw * signf(half), i / 8.0)
			pts.push_back(_pt(COAT_PROF, a, y, 0.012))
		k.tube(pts, 0.012, 6)
		for s: float in [-1.0, 1.0]:
			if on.call(s): k.ball(_pt(COAT_PROF, s * (hw + 0.035), y, 0.012), Vector3.ONE * 0.024, 8, 5)
	k.paint(GOLD, 0.85, 0.22)
	for y: float in [0.42, 0.52, 0.62, 0.72]:
		for s: float in [-1.0, 1.0]:
			if not on.call(s): continue
			_on(k, COAT_PROF, s * 0.2, y, 0.02); k.ball(Vector3.ZERO, Vector3(0.03, 0.03, 0.016), 10, 6); k.pop()
	# the belt and its buckle
	var belt := PackedVector2Array()
	for y: float in [0.16, 0.21, 0.27]: belt.push_back(Vector2(_r_at(COAT_PROF, y) + 0.012, y))
	k.paint(KeepsakeArt.WHITE, 0.0, 0.5, ArtKit.CLOTH).lathe(belt, 24, a0, a1)
	if half == 0.0:
		_on(k, COAT_PROF, 0.0, 0.215, 0.026)
		k.paint(GOLD, 0.85, 0.24).rbox(Vector3(0.13, 0.11, 0.03), Vector3.ZERO, 0.012, 2)
		k.paint("4a3512", 0.3, 0.5).rbox(Vector3(0.07, 0.05, 0.02), Vector3(0.0, 0.0, 0.01), 0.006, 1)
		k.pop()
		# the coat's front edge below the belt, its gold hem
		k.paint(GOLD, 0.75, 0.3)
		var edge := PackedVector3Array()
		for i in 6: var y := lerpf(0.15, -0.16, i / 5.0); edge.push_back(_pt(COAT_PROF, 0.0, y, 0.008))
		k.tube(edge, 0.013, 6)
	k.paint(GOLD, 0.75, 0.3); k.at(Vector3(0.0, -0.165, 0.0)); k.torus(0.47, 0.016, 28, 5, a0, a1); k.pop()
	# the collar: red, standing, its top edge gold
	k.paint(TROUSERS, 0.02, 0.36).lathe(PackedVector2Array([Vector2(0.24, 0.9), Vector2(0.262, 0.94), Vector2(0.258, 1.08), Vector2(0.24, 1.1), Vector2(0.2, 1.1)]), 22, a0, a1)
	k.paint(GOLD, 0.8, 0.28); k.at(Vector3(0.0, 1.085, 0.0)); k.torus(0.256, 0.011, 22, 4, a0, a1); k.pop()
	# epaulettes, fringed
	for s: float in [-1.0, 1.0]:
		if half != 0.0 and s != signf(half): continue
		k.at(Vector3(s * 0.45, 0.99, 0.0), Vector3(0.0, 0.0, -s * 0.22))
		k.paint(GOLD, 0.8, 0.3).ball(Vector3.ZERO, Vector3(0.16, 0.045, 0.15), 16, 6)
		k.paint(BRAID, 0.7, 0.35)
		for i in 9:
			var b := lerpf(-1.2, 1.2, i / 8.0); var top := Vector3(s * cos(b) * 0.15, -0.012, sin(b) * 0.14)
			k.tube(PackedVector3Array([top, top + Vector3(s * 0.025, -0.12, 0.0)]), 0.011, 5)
		k.pop()
## a strap across its coat: s 1 from its left shoulder down to its right hip (a musket's or a guard's crossbelt, a brass plate on
## it); -1 the other way (the drum's strap, down to the drum at its left hip)
static func _belt_x(k: ArtKit, s: float) -> void:
	var pts := PackedVector3Array(); var nrm := PackedVector3Array()
	for i in 13:
		var u := i / 12.0; var y := lerpf(0.9, 0.14 if s > 0.0 else 0.06, u); var a := s * lerpf(1.05, -0.95, u)
		pts.push_back(_pt(COAT_PROF, a, y, 0.004)); nrm.push_back(Vector3(sin(a), 0.0, cos(a)))
	k.paint(KeepsakeArt.WHITE, 0.0, 0.55, ArtKit.CLOTH); _strap(k, pts, nrm, 0.09, 0.014)
	var a2 := s * lerpf(1.05, -0.95, 5.0 / 12.0); var y2 := lerpf(0.9, 0.14, 5.0 / 12.0)
	_on(k, COAT_PROF, a2, y2, 0.02); k.paint(KeepsakeArt.BRASS, 0.85, 0.26).ball(Vector3.ZERO, Vector3(0.065, 0.05, 0.014), 14, 6); k.pop()

## its head (from its neck up to under its shako): a painted wooden barrel, its mouth's dark and its upper teeth, big eyes,
## fierce brows, cheeks, ears, a big nose, white wool hair round the back, a handlebar moustache, the lever's slot behind.
## half as _coat's
static func _head(k: ArtKit, half := 0.0) -> void:
	var a0 := 0.0; var a1 := TAU
	if half > 0.0: a0 = -PI * 0.5; a1 = PI * 0.5
	elif half < 0.0: a0 = PI * 0.5; a1 = PI * 1.5
	k.paint(SKIN, 0.0, 0.36).lathe(_prof(HEAD_PROF), 24, a0, a1)
	if half == 0.0:
		_on(k, HEAD_PROF, 0.0, 0.115, -0.006); k.paint("3a1212", 0.0, 0.75).rbox(Vector3(0.3, 0.17, 0.03), Vector3.ZERO, 0.01, 1); k.pop()
		k.paint(KeepsakeArt.WHITE, 0.0, 0.3)
		for i in 6: _on(k, HEAD_PROF, (-0.125 + i * 0.05) / 0.33, 0.185, 0.0); k.rbox(Vector3(0.042, 0.04, 0.03), Vector3.ZERO, 0.008, 1); k.pop()
		_on(k, HEAD_PROF, PI, 0.11, -0.004); k.paint("2a1a10", 0.0, 0.8).rbox(Vector3(0.09, 0.2, 0.03), Vector3.ZERO, 0.01, 1); k.pop()   # (the lever's slot)
	for s: float in [-1.0, 1.0]:
		if half != 0.0 and s != signf(half): continue
		# its eye: white, a blue ring, black, a glint; a black lid line over it
		_on(k, HEAD_PROF, s * 0.39, 0.47, 0.0)
		k.paint(KeepsakeArt.WHITE, 0.0, 0.25).ball(Vector3.ZERO, Vector3(0.075, 0.07, 0.03), 14, 8)
		k.paint("2f6fd0", 0.0, 0.25).ball(Vector3(0.0, -0.005, 0.022), Vector3(0.045, 0.045, 0.012), 12, 6)
		k.paint(KeepsakeArt.INK, 0.0, 0.2).ball(Vector3(0.0, -0.005, 0.03), Vector3(0.024, 0.024, 0.008), 10, 5)
		k.paint("ffffff", 0.0, 0.1).ball(Vector3(0.014, 0.012, 0.036), Vector3.ONE * 0.01, 6, 4)
		var lid := PackedVector3Array()
		for i in 7: var u := -1.0 + 2.0 * i / 6.0; lid.push_back(Vector3(u * 0.078, 0.05 + 0.025 * (1.0 - u * u), 0.02))
		k.paint(KeepsakeArt.INK, 0.0, 0.4).tube(lid, 0.009, 5)
		k.pop()
		# its brow: thick and black, its inner end low
		_on(k, HEAD_PROF, s * 0.37, 0.575, 0.004); k.at(Vector3.ZERO, Vector3(0.0, 0.0, s * 0.38))
		k.paint("141414", 0.0, 0.55, ArtKit.CLOTH).rbox(Vector3(0.17, 0.045, 0.04), Vector3.ZERO, 0.018, 2); k.pop(); k.pop()
		_on(k, HEAD_PROF, s * 0.64, 0.3, 0.0); KeepsakeArt.cheek(k, Vector3.ZERO, 0.06, "e8848a"); k.pop()
		k.paint(SKIN, 0.0, 0.45).ball(Vector3(s * 0.33, 0.42, -0.02), Vector3(0.035, 0.085, 0.06), 10, 6)
		# its half of the moustache
		var path := ArtKit.bezier(Vector3(s * 0.015, 0.29, 0.385), Vector3(s * 0.12, 0.27, 0.385), Vector3(s * 0.22, 0.24, 0.33), Vector3(s * 0.27, 0.33, 0.27), 10)
		var rr: Array = []
		for i in path.size(): rr.push_back(lerpf(0.05, 0.016, pow(float(i) / (path.size() - 1), 0.9)))
		k.paint(WOOL, 0.0, 0.92, ArtKit.CLOTH).tube(path, rr, 10)
		for j in 4:   # (its sideburn, down to its jaw)
			var a := s * (1.42 - j * 0.03); k.ball(_pt(HEAD_PROF, a, 0.56 - j * 0.09, 0.0), Vector3(0.06, 0.065, 0.06), 10, 6)
	if half == 0.0: k.paint("ecbba0", 0.0, 0.4).ball(Vector3(0.0, 0.355, 0.36), Vector3(0.075, 0.09, 0.11), 14, 9)
	k.paint(WOOL, 0.0, 0.95, ArtKit.CLOTH)
	for i in 15:   # its hair round the back, under the shako's rim
		var a := lerpf(1.45, TAU - 1.45, i / 14.0)
		if half != 0.0 and sin(a) * half < 0.0: continue
		k.ball(_pt(HEAD_PROF, a, 0.6 + 0.04 * sin(i * 2.1), -0.01), Vector3(0.075, 0.07, 0.075), 10, 6)

## its jaw (from its hinge): a square block of the face, its lower teeth, its white wool beard; and the lever out of its back
static func _jaw(k: ArtKit) -> void:
	k.paint(SKIN, 0.0, 0.36).rbox(Vector3(0.31, 0.16, 0.41), Vector3(0.0, -0.11, 0.335), 0.03, 2)
	k.paint(KeepsakeArt.WHITE, 0.0, 0.3)
	for i in 6: k.rbox(Vector3(0.042, 0.045, 0.035), Vector3(-0.125 + i * 0.05, -0.02, 0.51), 0.008, 1)
	k.paint(WOOL, 0.0, 0.95, ArtKit.CLOTH)
	var B := [[0.0, -0.2, 0.56, 0.11], [-0.11, -0.19, 0.53, 0.09], [0.11, -0.19, 0.53, 0.09], [-0.2, -0.15, 0.47, 0.075], [0.2, -0.15, 0.47, 0.075],
		[0.0, -0.33, 0.55, 0.1], [-0.09, -0.31, 0.52, 0.085], [0.09, -0.31, 0.52, 0.085], [0.0, -0.44, 0.52, 0.08], [-0.06, -0.42, 0.5, 0.065],
		[0.06, -0.42, 0.5, 0.065], [0.0, -0.52, 0.48, 0.05]]
	for b: Array in B: k.ball(Vector3(float(b[0]), float(b[1]), float(b[2])), Vector3.ONE * float(b[3]), 10, 7)
	k.paint(RAW, 0.0, 0.55, ArtKit.WOOD)
	k.toward(Vector3(0.0, -0.06, -0.05), Vector3(0.0, -0.36, -1.0), Vector3.UP); k.rbox(Vector3(0.08, 0.07, 0.5), Vector3(0.0, 0.0, -0.25), 0.02, 2); k.pop()
	k.paint(GOLD, 0.8, 0.28).ball(Vector3(0.0, -0.23, -0.53), Vector3.ONE * 0.07, 12, 8)

## its shako (from its rim): tall and black, two gold bands, a black visor, a gold sunburst with a red stone, gold cords, a red plume
static func _shako(k: ArtKit) -> void:
	k.paint("16161b", 0.1, 0.2).lathe(_prof(SHAKO_PROF), 24)
	k.paint(GOLD, 0.8, 0.28)
	k.at(Vector3(0.0, 0.03, 0.0)); k.torus(0.339, 0.016, 26, 5); k.pop()
	k.at(Vector3(0.0, 0.52, 0.0)); k.torus(0.37, 0.02, 26, 5); k.pop()
	k.paint("0d0d10", 0.1, 0.12); k.at(Vector3.ZERO, Vector3(0.28, 0.0, 0.0)); k.ring_sector(0.0, 0.0, 0.3, 0.45, 0.45, PI - 0.45, -0.012, 0.0, 14, true, true); k.pop()
	_on(k, SHAKO_PROF, 0.0, 0.27, 0.004)
	k.paint(GOLD, 0.85, 0.24).extrude(_sun(0.13, 0.075, 12), 0.016, 0.005, 1)
	k.paint("c01a24", 0.3, 0.12).ball(Vector3(0.0, 0.0, 0.014), Vector3(0.042, 0.042, 0.024), 12, 6)
	k.pop()
	k.paint(BRAID, 0.7, 0.35)
	var cord := PackedVector3Array()
	for i in 11: var u := -1.0 + 2.0 * i / 10.0; cord.push_back(_pt(SHAKO_PROF, u * 1.25, 0.12 - 0.07 * (1.0 - u * u), 0.018))
	k.tube(cord, 0.013, 6)
	k.paint(GOLD, 0.8, 0.3).ball(Vector3(0.0, 0.565, 0.21), Vector3(0.06, 0.05, 0.06), 10, 6)
	var pl := ArtKit.bezier(Vector3(0.0, 0.56, 0.21), Vector3(0.0, 0.75, 0.22), Vector3(0.0, 0.92, 0.16), Vector3(0.0, 1.05, 0.06), 10)
	var pr: Array = []
	for i in pl.size(): var u := float(i) / (pl.size() - 1); pr.push_back(0.03 + 0.085 * sin(PI * pow(u, 0.7)) * (1.0 - u * 0.3))
	k.paint(PLUME, 0.0, 0.85, ArtKit.CLOTH).tube(pl, pr, 12)

## its upper arm (from its shoulder down): a round shoulder, the blue sleeve
static func _upper(k: ArtKit) -> void:
	k.paint(COAT, 0.05, 0.34, ArtKit.WORN).ball(Vector3.ZERO, Vector3.ONE * 0.13, 14, 9)
	k.lathe(PackedVector2Array([Vector2(0.122, 0.0), Vector2(0.118, -0.15), Vector2(0.11, -0.3), Vector2(0.104, -0.44)]), 14)
## its forearm (from its elbow): the sleeve, a red cuff ringed in gold, a white mitten (its thumb to +z)
static func _fore(k: ArtKit) -> void:
	k.paint(COAT, 0.05, 0.34, ArtKit.WORN).ball(Vector3.ZERO, Vector3.ONE * 0.104, 12, 8)
	k.lathe(PackedVector2Array([Vector2(0.104, 0.0), Vector2(0.1, -0.15), Vector2(0.097, -0.28)]), 14)
	k.paint(TROUSERS, 0.02, 0.36).lathe(PackedVector2Array([Vector2(0.11, -0.28), Vector2(0.114, -0.36), Vector2(0.09, -0.37)]), 14)
	k.paint(GOLD, 0.8, 0.28)
	for y: float in [-0.282, -0.358]: k.at(Vector3(0.0, y, 0.0)); k.torus(0.113, 0.009, 14, 4); k.pop()
	k.paint(KeepsakeArt.WHITE, 0.0, 0.55, ArtKit.CLOTH).ball(Vector3(0.0, -0.44, 0.0), Vector3(0.08, 0.1, 0.07), 12, 8)
	k.ball(Vector3(0.0, -0.41, 0.06), Vector3(0.032, 0.048, 0.032), 8, 5)

## a cork gun (from its butt, along +z): a walnut stock, a blued barrel bound in brass, the lock, the trigger, a spool of white
## string on its side running up the barrel to the cork in its muzzle
static func _musket(k: ArtKit) -> void:
	k.paint(STOCK, 0.0, 0.42, ArtKit.WOOD)
	k.at(Vector3.ZERO, Vector3(0.0, -PI * 0.5, 0.0))
	k.extrude(PackedVector2Array([Vector2(0.0, 0.035), Vector2(0.3, 0.0), Vector2(0.42, 0.012), Vector2(1.18, 0.0), Vector2(1.18, -0.055), Vector2(0.52, -0.065),
		Vector2(0.4, -0.085), Vector2(0.27, -0.075), Vector2(0.0, -0.155)]), 0.075, 0.014, 2)
	k.pop()
	k.paint(KeepsakeArt.BRASS, 0.85, 0.3).rbox(Vector3(0.08, 0.2, 0.02), Vector3(0.0, -0.06, 0.005), 0.008, 1)
	k.paint("2b2e33", 0.85, 0.3); k.at(Vector3(0.0, 0.025, 0.3), Vector3(PI * 0.5, 0.0, 0.0)); k.cyl(0.03, 0.027, 1.22, 12); k.pop()
	k.at(Vector3(0.0, -0.032, 0.55), Vector3(PI * 0.5, 0.0, 0.0)); k.cyl(0.007, 0.007, 0.93, 6); k.pop()   # (the rod)
	k.paint(KeepsakeArt.BRASS, 0.85, 0.28); k.at(Vector3(0.0, 0.025, 1.5), Vector3(PI * 0.5, 0.0, 0.0)); k.cyl(0.036, 0.036, 0.03, 12); k.pop()
	for z: float in [0.62, 0.92, 1.15]: k.at(Vector3(0.0, 0.0, z), Vector3(PI * 0.5, 0.0, 0.0), Vector3(0.76, 1.0, 1.05)); k.torus(0.057, 0.009, 14, 4); k.pop()
	k.ball(Vector3(0.0, 0.062, 1.45), Vector3.ONE * 0.012, 6, 4)   # (the sight)
	k.rbox(Vector3(0.012, 0.045, 0.14), Vector3(-0.04, 0.0, 0.36), 0.005, 1)   # (the lock)
	k.tube(PackedVector3Array([Vector3(0.0, -0.06, 0.31), Vector3(0.0, -0.1, 0.33), Vector3(0.0, -0.1, 0.39), Vector3(0.0, -0.06, 0.41)]), 0.008, 5)
	k.rbox(Vector3(0.01, 0.035, 0.012), Vector3(0.0, -0.075, 0.355), 0.003, 1)
	k.paint("2b2e33", 0.85, 0.3).rbox(Vector3(0.015, 0.07, 0.03), Vector3(-0.045, 0.04, 0.32), 0.006, 1)   # (the hammer)
	k.paint(KeepsakeArt.BRASS, 0.85, 0.3); k.at(Vector3(0.05, 0.0, 0.48), Vector3(0.0, 0.0, PI * 0.5)); k.cyl(0.038, 0.038, 0.035, 12); k.pop()
	k.paint(LivingShots.STRING_C, 0.0, 0.9, ArtKit.CLOTH); k.at(Vector3(0.052, 0.0, 0.48), Vector3(0.0, 0.0, PI * 0.5)); k.cyl(0.031, 0.031, 0.04, 12); k.pop()
	k.tube(PackedVector3Array([Vector3(0.05, 0.03, 0.48), Vector3(0.02, 0.058, 0.62), Vector3(0.0, 0.058, 1.46), Vector3(0.0, 0.03, 1.535)]), 0.005, 4)
	k.paint("c9a26b", 0.0, 0.9, ArtKit.WORN); k.at(Vector3(0.0, 0.025, 1.52), Vector3(PI * 0.5, 0.0, 0.0)); k.cyl(0.024, 0.03, 0.05, 10); k.pop()
## its cork on its string, out of the broken gun (from the muzzle down: the string, then the cork, its nose down)
static func _dangle(k: ArtKit) -> void:
	k.paint(LivingShots.STRING_C, 0.0, 0.9, ArtKit.CLOTH); k.at(Vector3(0.0, -0.4, 0.0)); k.cyl(0.006, 0.006, 0.4, 5, false); k.pop()
	k.at(Vector3(0.0, -0.46, 0.0), Vector3(PI * 0.5, 0.0, 0.0))
	k.paint("c9a26b", 0.0, 0.92, ArtKit.WORN).lathe(PackedVector2Array([Vector2(0.0, -0.11), Vector2(0.085, -0.11), Vector2(0.1, -0.06), Vector2(0.118, 0.1), Vector2(0.11, 0.12), Vector2(0.0, 0.125)]), 12, 0.0, TAU, true, false)
	k.pop()

## a sabre (from the middle of its grip, its blade up +y, its edge to +z): a gold hilt with a knuckle bow, a curved steel blade
static func _sabre(k: ArtKit) -> void:
	k.paint("1d1410", 0.0, 0.6, ArtKit.LEATHER); k.at(Vector3(0.0, -0.075, 0.0)); k.cyl(0.024, 0.026, 0.15, 10); k.pop()
	k.paint(GOLD, 0.8, 0.28)
	for i in 5: k.at(Vector3(0.0, -0.06 + i * 0.03, 0.0)); k.torus(0.026, 0.004, 10, 3); k.pop()
	k.ball(Vector3(0.0, -0.09, 0.0), Vector3(0.034, 0.03, 0.034), 10, 6)
	k.rbox(Vector3(0.05, 0.022, 0.2), Vector3(0.0, 0.085, -0.01), 0.008, 1)
	k.tube(ArtKit.bezier(Vector3(0.0, 0.085, 0.09), Vector3(0.0, 0.07, 0.15), Vector3(0.0, -0.06, 0.12), Vector3(0.0, -0.085, 0.03), 8), 0.011, 6)
	var path := PackedVector3Array(); var sc: Array = []
	for i in 13:
		var u := i / 12.0; path.push_back(Vector3(0.0, 0.095 + u * 1.05, -0.07 * u * u))
		sc.push_back(Vector2(1.0, lerpf(1.0, 0.55, u)) if i < 12 else Vector2(0.5, 0.06))
	k.paint(STEEL, 0.92, 0.16).sweep(path, PackedVector2Array([Vector2(0.0, 0.022), Vector2(0.006, 0.008), Vector2(0.006, -0.018), Vector2(0.0, -0.022),
		Vector2(-0.006, -0.018), Vector2(-0.006, 0.008)]), sc, Vector3.BACK, false)
## a guard's scabbard at its left hip (in its coat's frame)
static func _scabbard(k: ArtKit) -> void:
	var path := ArtKit.bezier(Vector3(0.4, 0.18, 0.12), Vector3(0.44, -0.2, 0.02), Vector3(0.46, -0.5, -0.12), Vector3(0.47, -0.78, -0.3), 10)
	k.paint("15151a", 0.1, 0.3, ArtKit.LEATHER).tube(path, 0.032, 8)
	k.paint(GOLD, 0.8, 0.28)
	k.ball(path[0], Vector3.ONE * 0.04, 8, 5); k.ball(path[path.size() - 1], Vector3(0.035, 0.05, 0.035), 8, 5); k.ball(path[3], Vector3.ONE * 0.038, 8, 5)
## the drum (from its middle, its heads up and down y): an ivory shell, red hoops, red cords in a zigzag, calfskin heads, gold nails
static func _drum(k: ArtKit) -> void:
	k.paint(SHELL, 0.1, 0.3).lathe(PackedVector2Array([Vector2(0.29, -0.15), Vector2(0.295, 0.0), Vector2(0.29, 0.15)]), 24)
	k.paint("efe2c2", 0.0, 0.7)
	k.at(Vector3(0.0, 0.15, 0.0)); k.cyl(0.285, 0.285, 0.008, 24); k.pop()
	k.at(Vector3(0.0, -0.158, 0.0)); k.cyl(0.285, 0.285, 0.008, 24); k.pop()
	for y: float in [-0.165, 0.135]:
		k.paint(TROUSERS, 0.05, 0.32).lathe(PackedVector2Array([Vector2(0.298, y), Vector2(0.312, y + 0.008), Vector2(0.312, y + 0.027), Vector2(0.298, y + 0.035)]), 24)
	k.paint(TROUSERS, 0.0, 0.6, ArtKit.CLOTH)
	var zz := PackedVector3Array()
	for i in 17: var a := TAU * i / 16.0; zz.push_back(Vector3(cos(a) * 0.304, 0.125 if i % 2 == 0 else -0.125, sin(a) * 0.304))
	k.tube(zz, 0.008, 5, false, Vector3.UP, false)
	k.paint(GOLD, 0.85, 0.25)
	for i in 16: var a := TAU * (i + 0.5) / 16.0; k.ball(Vector3(cos(a) * 0.297, 0.0, sin(a) * 0.297), Vector3.ONE * 0.012, 6, 4)
	k.paint(KeepsakeArt.BRASS, 0.85, 0.3); k.at(Vector3(0.0, 0.12, -0.31), Vector3(PI * 0.5, 0.0, 0.0)); k.torus(0.03, 0.007, 8, 4); k.pop()
## a drumstick (from where its hand holds it, along +y to its tip)
static func _stick(k: ArtKit) -> void:
	k.paint("e0b07a", 0.0, 0.45, ArtKit.WOOD); k.at(Vector3(0.0, -0.08, 0.0)); k.cyl(0.016, 0.011, 0.4, 8); k.pop()
	k.ball(Vector3(0.0, 0.335, 0.0), Vector3(0.02, 0.026, 0.02), 8, 5)
	k.paint(TROUSERS, 0.0, 0.5); k.at(Vector3(0.0, -0.085, 0.0)); k.cyl(0.018, 0.018, 0.06, 8); k.pop()

## broken: one of its halves split down the grain (s 1 its left, -1 its right; in its own frame, from its feet): its leg whole,
## its half of the coat and the head, the arm on that side hanging, and the cut through it raw wood, its grain upright
static func _half(k: ArtKit, s: float) -> void:
	k.at(Vector3(s * HIP_X, HIP_Y, 0.0)); _leg(k); k.pop()
	k.at(Vector3(0.0, HIP_Y, 0.0)); _coat(k, s); k.pop()
	k.at(Vector3(0.0, HIP_Y + NECK, 0.0)); _head(k, s); k.pop()
	k.at(Vector3(s * SHOULDER.x, HIP_Y + SHOULDER.y, 0.0), Vector3(0.0, 0.0, s * 0.12)); _upper(k); k.at(Vector3(0.0, -UPPER, 0.0)); _fore(k); k.pop(); k.pop()
	_cut(k, COAT_PROF, HIP_Y, s); _cut(k, HEAD_PROF, HIP_Y + NECK, s)
	# its half of the jaw's slot and the neck between, raw
	k.paint(RAW, 0.0, 0.7, ArtKit.WOOD); k.rbox(Vector3(0.008, 0.12, 0.4), Vector3(s * 0.004, HIP_Y + 1.0, 0.0), 0.0, 0)
static func _cut(k: ArtKit, prof: Array, y0: float, s: float) -> void:
	var poly := PackedVector2Array()
	for v: Vector2 in prof:
		if v.x > 0.001: poly.push_back(Vector2(-v.x, v.y + y0))
	for i in range(prof.size() - 1, -1, -1):
		var v: Vector2 = prof[i]
		if v.x > 0.001: poly.push_back(Vector2(v.x, v.y + y0))
	k.paint(RAW, 0.0, 0.72, ArtKit.WOOD)
	k.at(Vector3(s * 0.004, 0.0, 0.0), Vector3(0.0, -PI * 0.5, 0.0)); k.extrude(poly, 0.008, 0.0, 0); k.pop()

# ---------------- made ----------------
static func variants() -> Array: return [{"role": "drum"}, {"role": "guard"}, {"role": "musket"}]
## one far mesh for each role (what it holds)
static func far_key(e: Enemies.Foe) -> String: return "nutcracker_" + str(e.k.get("role", "musket"))

static func rig(_t: ToyFoes, e: Enemies.Foe, opts: Dictionary) -> void:
	var k := e.k; var role := str(opts.get("role", "musket")); k.role = role
	k.squad = int(opts.get("sq", -1)); k.slot = int(opts.get("slot", 0))
	e.parts = PARTS.duplicate(true); e.eye_h = 2.67; e.muzzle = Vector3(0.0, 2.35, 0.45)
	var root := KeepsakeArt.joint(e.g, Vector3.ZERO); k.root = root
	var body := KeepsakeArt.joint(root, Vector3.ZERO); k.trunk = body
	var legs: Array = []
	for s: float in [-1.0, 1.0]:   # (its right first)
		var hip := KeepsakeArt.joint(body, Vector3(s * HIP_X, HIP_Y, 0.0)); legs.push_back(hip)
		KeepsakeArt.part(e, hip, "nut_leg", func(a: ArtKit) -> void: _leg(a))
	k.legs = legs
	var torso := KeepsakeArt.joint(body, Vector3(0.0, HIP_Y, 0.0)); k.torso = torso
	KeepsakeArt.part(e, torso, "nut_coat", func(a: ArtKit) -> void: _coat(a))
	var head := KeepsakeArt.joint(torso, Vector3(0.0, NECK, 0.0)); k.head = head
	KeepsakeArt.part(e, head, "nut_head", func(a: ArtKit) -> void: _head(a))
	var jaw := KeepsakeArt.joint(head, JAW_AT); k.jaw_n = jaw
	KeepsakeArt.part(e, jaw, "nut_jaw", func(a: ArtKit) -> void: _jaw(a))
	var shako := KeepsakeArt.joint(head, Vector3(0.0, SHAKO_Y, 0.0)); k.shako = shako
	KeepsakeArt.part(e, shako, "nut_shako", func(a: ArtKit) -> void: _shako(a))
	var arms: Array = []
	for s: float in [-1.0, 1.0]:
		var sh := KeepsakeArt.joint(torso, Vector3(s * SHOULDER.x, SHOULDER.y, SHOULDER.z))
		KeepsakeArt.part(e, sh, "nut_upper", func(a: ArtKit) -> void: _upper(a))
		var el := KeepsakeArt.joint(sh, Vector3(0.0, -UPPER, 0.0))
		KeepsakeArt.part(e, el, "nut_fore", func(a: ArtKit) -> void: _fore(a))
		arms.push_back([sh, el])
	k.arms = arms
	match role:
		"drum":
			KeepsakeArt.part(e, torso, "nut_strap", func(a: ArtKit) -> void: _belt_x(a, -1.0))
			var dr := KeepsakeArt.joint(torso, DRUM_AT); dr.basis = _frame(DRUM_UP, Vector3.BACK); k.drum = dr
			KeepsakeArt.part(e, dr, "nut_drum", func(a: ArtKit) -> void: _drum(a))
			var sticks: Array = []
			for i in 2:
				var st := KeepsakeArt.joint(torso, Vector3.ZERO); sticks.push_back(st)
				KeepsakeArt.part(e, st, "nut_stick", func(a: ArtKit) -> void: _stick(a))
			k.sticks = sticks
		"guard":
			KeepsakeArt.part(e, torso, "nut_belt", func(a: ArtKit) -> void: _belt_x(a, 1.0))
			KeepsakeArt.part(e, torso, "nut_scabbard", func(a: ArtKit) -> void: _scabbard(a))
			var sb := KeepsakeArt.joint(torso, Vector3.ZERO); k.sabre = sb
			KeepsakeArt.part(e, sb, "nut_sabre", func(a: ArtKit) -> void: _sabre(a))
		_:
			KeepsakeArt.part(e, torso, "nut_belt", func(a: ArtKit) -> void: _belt_x(a, 1.0))
			var gun := KeepsakeArt.joint(torso, Vector3.ZERO); k.gun = gun
			KeepsakeArt.part(e, gun, "nut_musket", func(a: ArtKit) -> void: _musket(a))
			var dg := KeepsakeArt.joint(gun, MUZZLE); k.dangle = dg; dg.visible = false
			KeepsakeArt.part(e, dg, "nut_dangle", func(a: ArtKit) -> void: _dangle(a))
	# what it leaves when it breaks (hidden till then): its two halves, each turning on its outer edge
	var wreck := KeepsakeArt.joint(root, Vector3.ZERO); k.wreck = wreck; wreck.visible = false
	var halves: Array = []
	for s: float in [-1.0, 1.0]:
		var hj := KeepsakeArt.joint(wreck, Vector3(s * 0.47, 0.0, 0.0)); halves.push_back(hj)
		KeepsakeArt.part(e, hj, "nut_half_r" if s < 0.0 else "nut_half_l", func(a: ArtKit) -> void: _half(a, s), Transform3D(Basis.IDENTITY, Vector3(-s * 0.47, 0.0, 0.0)))
	k.halves = halves
	k.spd = 0.0; k.mv = 0.0; k.ph = 0.0; k.rate = 1.0; k.pbar = -1; k.jaw = 0.0; k.jaw_v = 0.0; k.jaw_to = 0.0
	k.jolt = 0.0; k.jolt_v = 0.0; k.shw = 0.0; k.shw_v = 0.0; k.lwf = 0.0; k.lt = -1.0; k.ld = Vector2(0.0, 1.0); k.lhit = false; k.l0 = Vector3.ZERO
	k.pitch = 0.0; k.kick = 0.0; k.parry = 0.0; k.sal = 0.0; k.stuck = 0.0; k.cork_out = false
	k.gx = _carry(role)
	_pose_now(e, 0.0)   # (its rest: its far mesh is made from it)

## what a hit chips off it: its paint where it struck
static func stuff(_e: Enemies.Foe, part: Dictionary) -> Array:
	match str(part.get("id", "")):
		"shako": return ["wood", Color("16161b")]
		"head": return ["wood", Color(SKIN)]
		"lever": return ["wood", Color(RAW)]
		"legs": return ["wood", Color(TROUSERS)]
	return ["wood", Color(COAT)]

# ---------------- placed: three squads ----------------
## a squad of six at its post (LivingFoes.PLACE: the rug's middle, before the console, the mantel): in its line, facing the way
## you come; the mantel's in a firing line along it, facing the room, smaller (2.9 m)
static func squad(_t: ToyFoes, put: Callable, anchor: String) -> void:
	var high := anchor == "mantel"
	var at: Vector3 = ToyMatch.LIVING_NODES.get(anchor, Vector3.ZERO)
	var head := -PI * 0.5 if high else 0.0
	if high: at = Vector3(MANTEL_X, ToyLiving.MANTEL_Y, 0.0)
	var sq := {"men": [], "drum": null, "anchor": anchor, "st": "post", "c": at, "head": head, "path": [], "pi": 0, "goal": at, "trail": [],
		"next": 0.0, "fire_at": -1.0, "roll_at": -1.0, "rolled": false, "ragged": false, "high": high, "repath": 0.0, "lost": 0.0, "wait": 0.0,
		"ship_on": false, "ship": Vector3.ZERO, "look": false, "look_t": 0.0, "range": CORK_HIGH if high else float(CORK.range), "bar": -1}
	var si := LivingFoes.squads.size(); LivingFoes.squads.push_back(sq)
	for i in SQUAD.size():
		var role: String = SQUAD[i]
		var p := Vector3(MANTEL_X, at.y, float(MANTEL_Z[i])) if high else _line_at(sq, i)
		var e: Enemies.Foe = put.call("nutcracker", LivingFoes.spot(p, 0.55), {"yaw": head, "role": role, "hp": float(ROLES[role].hp), "sq": si, "slot": i, "scale": MANTEL_SC if high else 1.0})
		if e == null: continue
		(sq.men as Array).push_back(e); e.k.home = e.pos
		if role == "drum": sq.drum = e

static func _squad_of(e: Enemies.Foe) -> Dictionary:
	var i := int(e.k.get("squad", -1))
	return LivingFoes.squads[i] if i >= 0 and i < LivingFoes.squads.size() else {}
static func _men(sq: Dictionary) -> Array:
	var out: Array = []
	for e: Enemies.Foe in sq.men:
		if e.alive: out.push_back(e)
	return out
static func _man(sq: Dictionary, slot: int) -> Enemies.Foe:
	for e: Enemies.Foe in sq.men:
		if e.alive and int(e.k.slot) == slot: return e
	return null
## its column's first man
static func _first(sq: Dictionary) -> Enemies.Foe:
	for i: int in COLUMN:
		var e := _man(sq, i)
		if e != null: return e
	var m := _men(sq); return m[0] if not m.is_empty() else null   # (협동: of the rows behind)
## (x across, y toward the way it faces) turned to the squad's heading
static func _rot(v: Vector2, head: float) -> Vector2:
	return Vector2(cos(head), -sin(head)) * v.x + Vector2(sin(head), cos(head)) * v.y
static func _line_at(sq: Dictionary, slot: int) -> Vector3:
	var o := _rot(LINE[slot % 6] - Vector2(0.0, ROW * (slot / 6)), float(sq.head)); var c: Vector3 = sq.c   # (more than six, in 협동: a row behind)
	return Vector3(c.x + o.x, c.y, c.z + o.y)

## the mantel's line sees the room over the shelf's edge (each looks out from where it would stand there: a squad's look, a
## few times a second, squads_tick); the others as all
static func sees(_t: ToyFoes, e: Enemies.Foe, dist: float) -> bool:
	if LivingFoes.sees(e, dist): return true
	var sq := _squad_of(e)
	return not sq.is_empty() and bool(sq.high) and dist < float(e.T.sight) and bool(sq.get("look", false))

# ---------------- the squads: where they go, their drums and volleys ----------------
static func squads_tick(t: ToyFoes, dt: float) -> void:
	if LivingFoes.squads.is_empty() or t.player == null: return
	var you := t.player.pos; var now := WaltzClock.game_t
	for sq: Dictionary in LivingFoes.squads:
		var men := _men(sq)
		if men.is_empty(): continue
		if t.en.crew != null: t.en.crew.back(); t.en.crew.lead(men); you = t.player.pos   # (협동: they go for one of us together)
		var high := bool(sq.high)
		if high: _ship(t, sq); _lookout(sq, dt)
		if str(sq.st) == "post":
			var up := false
			for e: Enemies.Foe in men:
				if e.alert: up = true
			if not up: continue
			_rouse(t, sq, men)
		var c: Vector3 = sq.c; var seen := false
		for e: Enemies.Foe in men:
			if e.alert and e.los: seen = true
		var dist := Vector2(you.x - c.x, you.z - c.z).length()
		sq.lost = 0.0 if seen else float(sq.lost) + dt
		match str(sq.st):
			"march":
				_lead(sq, you, dt)
				if seen and dist < HOLD_R: _go(sq, "hold")
			"hold":
				if not high:
					sq.head = lerp_angle(float(sq.head), atan2(you.x - c.x, you.z - c.z), 1.0 - exp(-2.5 * dt))
					if dist > LOSE_R or float(sq.lost) > LOSE_T: _go(sq, "march")
				_volley(sq, men, now)
		var b := LivingFoes.bar_n()
		if b != int(sq.bar):
			sq.bar = b
			if str(sq.st) == "march" and not bool(sq.ragged): LivingFx.sfx_near("toy_nut_stamp", (sq.c as Vector3) + Vector3(0.0, 0.3, 0.0), 0.85, 0.05)
	if t.en.crew != null: t.en.crew.back()

## woken: all six (the mantel's hold its line; the others set off toward you)
static func _rouse(t: ToyFoes, sq: Dictionary, men: Array) -> void:
	sq.st = "hold" if bool(sq.high) else "march"; sq.repath = 0.0; sq.next = WaltzClock.game_t + 0.5; (sq.trail as Array).clear()
	sq.bar = LivingFoes.bar_n()   # (its first stamp on the next downbeat, not the moment it wakes)
	for e: Enemies.Foe in men: LivingFoes.wake(t, e)
static func _go(sq: Dictionary, st: String) -> void:
	sq.st = st; sq.lost = 0.0; sq.wait = 0.0
	if st == "march": sq.repath = 0.0; sq.fire_at = -1.0; (sq.trail as Array).clear()
	else: sq.next = maxf(float(sq.next), WaltzClock.game_t + 0.3)

## the column's head: along the floor's ways to you (straight at you when nothing stands between), waiting for its first man;
## behind it the trail its men follow
static func _lead(sq: Dictionary, you: Vector3, dt: float) -> void:
	sq.repath = float(sq.repath) - dt
	if float(sq.repath) <= 0.0 or (sq.goal as Vector3).distance_to(you) > 6.0: _plan(sq, you)
	var c: Vector3 = sq.c; var path: Array = sq.path; var to := you
	while int(sq.pi) < path.size():
		var q: Vector3 = path[int(sq.pi)]
		if int(sq.pi) < path.size() - 1 and Vector2(q.x - c.x, q.z - c.z).length() < 1.5: sq.pi = int(sq.pi) + 1; continue
		to = q; break
	var d := Vector2(to.x - c.x, to.z - c.z); var l := d.length()
	var first := _first(sq); var go := true
	if first != null and Vector2(first.pos.x - c.x, first.pos.z - c.z).length() > 3.0:
		sq.wait = float(sq.wait) + dt; go = float(sq.wait) > 4.0   # (a man held up: it waits for him, a while)
	else: sq.wait = 0.0
	if l > 0.3 and go:
		var sp := MARCH * (LivingFoes.quick(first) if first != null else 1.0)
		var step := d / l * minf(sp * dt, l)
		var res: Array = Phys.move_xz(c, step.x, step.y, 0.6, 3.0, 0.45)
		c = res[0]; c.y = Phys.ground_at(c.x, c.y + 0.5, c.z, 0.5)
		sq.head = lerp_angle(float(sq.head), atan2(d.x, d.y), 1.0 - exp(-4.0 * dt))
	sq.c = c
	var tr: Array = sq.trail
	if tr.is_empty() or (tr[0] as Vector3).distance_to(c) > 0.35:
		tr.push_front(c)
		if tr.size() > 48 + 6 * maxi(0, (sq.men as Array).size() - 6): tr.pop_back()
## its way to you: straight when the floor between is clear, else along the floor's ways (the shortest), then to you
static func _plan(sq: Dictionary, you: Vector3) -> void:
	sq.repath = 2.5; sq.goal = you; sq.pi = 0
	var c: Vector3 = sq.c
	if _clear(c, you): sq.path = [you]; return
	var G := _graph(); var N: Dictionary = ToyMatch.LIVING_NODES
	var a := _nearest(c, G); var b := _nearest(you, G)
	var dist := {a: 0.0}; var prev := {}; var open: Array = [a]; var done := {}
	while not open.is_empty():
		var best := 0
		for i in open.size():
			if float(dist[open[i]]) < float(dist[open[best]]): best = i
		var u: String = open[best]; open.remove_at(best)
		if done.has(u): continue
		done[u] = true
		if u == b: break
		for v: String in G[u]:
			var nd := float(dist[u]) + (N[u] as Vector3).distance_to(N[v])
			if not dist.has(v) or nd < float(dist[v]): dist[v] = nd; prev[v] = u; open.push_back(v)
	var names: Array = [b]
	while str(names[0]) != a and prev.has(names[0]): names.push_front(prev[names[0]])
	var path: Array = []
	for nm in names: path.push_back(N[nm])
	path.push_back(you)
	if path.size() >= 3 and c.distance_to(path[1]) < (path[0] as Vector3).distance_to(path[1]): path.remove_at(0)   # (never back to one behind it)
	sq.path = path
static func _graph() -> Dictionary:
	if not _floor.is_empty(): return _floor
	var N: Dictionary = ToyMatch.LIVING_NODES
	for n: String in N:
		if (N[n] as Vector3).y < 1.0: _floor[n] = []
	for ed: Array in ToyMatch.LIVING_EDGES:
		if ed.size() > 2 or not _floor.has(ed[0]) or not _floor.has(ed[1]): continue
		(_floor[ed[0]] as Array).push_back(ed[1]); (_floor[ed[1]] as Array).push_back(ed[0])
	return _floor
static func _nearest(p: Vector3, G: Dictionary) -> String:
	var best := ""; var bd := INF
	for n: String in G:
		var q: Vector3 = ToyMatch.LIVING_NODES[n]; var d := Vector2(q.x - p.x, q.z - p.z).length()
		if d < bd: bd = d; best = n
	return best
## whether the floor between a and b is clear (a ray at knee height; never up or down onto something)
static func _clear(a: Vector3, b: Vector3) -> bool:
	if absf(b.y - a.y) > 1.0: return false
	var o := a + Vector3(0.0, 0.7, 0.0); var d := b + Vector3(0.0, 0.7, 0.0) - o; var l := d.length()
	if l < 0.5: return true
	return not Phys.raycast_static(o, d / l, l)
## where a man of the squad goes now: its post, its place in the line, or its place in the column on the trail
static func _goal(e: Enemies.Foe, sq: Dictionary) -> Vector3:
	var slot := int(e.k.slot)
	if bool(sq.high):   # (at the shelf's edge once woken, but in its line while the airship goes by)
		var h: Vector3 = e.k.home
		return Vector3(LIP_X, h.y, h.z) if str(sq.st) == "hold" and _ship_d(sq, h) > SHIP_CLEAR else h
	if str(sq.st) == "post": return e.k.home
	if str(sq.st) == "hold": return _line_at(sq, slot)
	var rank := 0
	for r in slot / 6 + 1:
		for i: int in COLUMN:
			if i + r * 6 == slot: break
			if _man(sq, i + r * 6) != null: rank += 1
	return _trail_at(sq, GAP * (rank + 0.5))
static func _trail_at(sq: Dictionary, dd: float) -> Vector3:
	var prev: Vector3 = sq.c; var left := dd
	for q: Vector3 in sq.trail:
		var l := prev.distance_to(q)
		if l >= left and l > 1e-4: return prev.lerp(q, left / l)
		left -= l; prev = q
	var h := float(sq.head)
	return prev - Vector3(sin(h), 0.0, cos(h)) * left

## the volley: the drum rolls the bar before a downbeat, each musket that sees you and reaches you aims the while (a glint at
## its muzzle), and on the downbeat the three fire together; the next roll a bar after. With no drum: none (each fires alone)
static func _volley(sq: Dictionary, men: Array, now: float) -> void:
	if bool(sq.ragged): return
	if float(sq.fire_at) > 0.0:
		if not bool(sq.rolled) and now >= float(sq.roll_at):
			sq.rolled = true
			var drum: Enemies.Foe = sq.drum
			if drum != null and drum.alive: LivingFx.sfx_near("toy_nut_drum_roll", drum.pos + Vector3(0.0, 1.2 * drum.scale, 0.0), 0.9, 0.05)
		if now >= float(sq.fire_at) + 0.05: sq.fire_at = -1.0; sq.next = float(sq.roll_at) + VOLLEY_EVERY * WaltzClock.BAR - 0.05
		return
	if now < float(sq.next): return
	var crew := LivingFoes.tf.en.crew
	if crew != null and not crew.keeps(men[0]): sq.next = now + 0.5; return   # (협동: by the copy that keeps them)
	var fire_at := WaltzClock.strike_at(0, WaltzClock.BAR); var any := false
	for e: Enemies.Foe in men:
		if str(e.k.role) != "musket" or str(e.k.verb) != "" or not _can_shoot(e, sq): continue
		LivingFoes.start(e, "aim", 0, 1.0, "glint", LivingFoes.world_of(e, e.muzzle), 0.45, LivingFoes.you())
		e.k.strike = fire_at; any = true
	if any: sq.fire_at = fire_at; sq.roll_at = fire_at - WaltzClock.BAR; sq.rolled = false
	else: sq.next = now + 0.5
static func _can_shoot(e: Enemies.Foe, sq: Dictionary) -> bool:
	return e.alive and e.los and LivingFoes.world_of(e, e.muzzle).distance_to(LivingFoes.you()) <= float(sq.get("range", CORK.range)) + 0.5
## one cork, at your chest, a little off (wider out of step); not while its last is still out on its string
static func _fire(e: Enemies.Foe, sq: Dictionary, ragged: bool) -> void:
	if LivingShots.out(e, "cork") > 0: return
	var mz := LivingFoes.world_of(e, e.muzzle); var dir := LivingFoes.you() - mz
	if dir.length() < 0.1: return
	dir = dir.normalized(); var spr := SPREAD * (RAGGED if ragged else 1.0)
	var side := dir.cross(Vector3.UP); side = side.normalized() if side.length() > 0.01 else Vector3.RIGHT
	dir = dir.rotated(Vector3.UP, LivingFoes.rng.randfn(0.0, spr)).rotated(side, LivingFoes.rng.randfn(0.0, spr))
	LivingShots.fire("cork", e, mz, dir * float(CORK.speed), {"dmg": float(CORK.dmg), "range": float(sq.get("range", CORK.range))})
	LivingFx.sfx_near("toy_nut_cork_pop", mz, 0.9, 0.02, LivingFoes.fx_rng.randf_range(0.95, 1.06))
	e.k.kick = 1.0
## where the airship is (the mantel's line keeps out of its gondola's way, each back in its line as it comes near him, and
## salutes it as it passes him: down the line as it goes)
static func _ship(t: ToyFoes, sq: Dictionary) -> void:
	var tl: ToyLiving = t.world.toy if t.world != null and t.world.toy is ToyLiving else null
	sq.ship_on = tl != null and not tl.train.is_empty() and not (tl.train.cars as Array).is_empty()
	if bool(sq.ship_on): sq.ship = (tl.train.cars[0] as Dictionary).pos
static func _ship_d(sq: Dictionary, at: Vector3) -> float:
	if not bool(sq.get("ship_on", false)): return 999.0
	var s: Vector3 = sq.ship
	return Vector2(s.x - at.x, s.z - at.z).length()
## asleep on the mantel: whether it sees you from the shelf's edge, a few times a second (sees)
static func _lookout(sq: Dictionary, dt: float) -> void:
	sq.look_t = float(sq.get("look_t", 0.0)) - dt
	if float(sq.look_t) > 0.0 or str(sq.st) != "post": return
	sq.look_t = 0.25
	var c: Vector3 = sq.c; var eye := Vector3(LIP_X - 0.3, c.y + LOOK_Y, c.z); var y := LivingFoes.you()
	sq.look = Vector2(y.x - eye.x, y.z - eye.z).length() < 40.0 and Phys.line_of_sight(eye, y)

# ---------------- each man ----------------
static func act(t: ToyFoes, e: Enemies.Foe, dt: float, dist: float, to: Vector2, _face_yaw: float) -> void:
	var k := e.k
	if not e.alive: return
	var sq := _squad_of(e); var p := t.player; var verb := str(k.verb); var role := str(k.role)
	var st := str(sq.get("st", "post")); var ragged := bool(sq.get("ragged", false)); var high := bool(sq.get("high", false))
	k.ph = float(k.ph) + dt / WaltzClock.BEAT * float(k.rate) * LivingFoes.quick(e)
	k.kick = float(k.kick) * exp(-9.0 * dt); k.parry = maxf(0.0, float(k.parry) - dt * 4.0)
	k.sal = move_toward(float(k.sal), 1.0 if (high and verb == "" and _ship_d(sq, k.home) < SALUTE_R) else 0.0, dt * 3.0)
	if verb != "chomp": k.jaw_to = 0.0
	var dy := absf(p.pos.y - e.pos.y); var near := dy < 2.2 * e.scale
	if role == "musket":   # (its gun's pitch toward your chest)
		var mz := LivingFoes.world_of(e, e.muzzle); var y := LivingFoes.you()
		k.pitch = lerp_angle(float(k.pitch), clampf(atan2(y.y - mz.y, maxf(Vector2(y.x - mz.x, y.z - mz.z).length(), 0.5)), -1.2, 0.8), 1.0 - exp(-6.0 * dt))
	# a move begun
	if verb == "" and e.alert and st != "post" and not LivingFoes.resting(e):
		if near and dist < CHOMP.reach * e.scale + Player.R + 0.3:
			LivingFoes.start(e, "chomp", 0, 0.75, "ring", e.pos, CHOMP.reach * e.scale); verb = "chomp"
		elif role == "guard" and near and dist < LUNGE_R * e.scale and e.los:
			var ld := Vector2(p.pos.x - e.pos.x, p.pos.z - e.pos.z); ld = ld.normalized() if ld.length() > 0.01 else Vector2(sin(e.yaw), cos(e.yaw))
			k.ld = ld; k.lt = -1.0
			LivingFoes.start(e, "lunge", 0, 0.75, "cone", e.pos, (LUNGE.reach + LUNGE_SLIDE) * e.scale, e.pos + Vector3(ld.x, 0.0, ld.y) * 4.0); verb = "lunge"
		elif role == "musket" and ragged and st == "hold" and _can_shoot(e, sq):
			LivingFoes.start(e, "aim", LivingFoes.rng.randi() % 3, LivingFoes.rng.randf_range(0.75, 2.0), "glint", LivingFoes.world_of(e, e.muzzle), 0.45, LivingFoes.you()); verb = "aim"
	var stand := false
	match verb:
		"chomp":   # its jaw gapes the while; on the downbeat it snaps
			stand = true; k.jaw_to = 1.0
			if LivingFoes.due(e):
				k.jaw_to = 0.0; k.jaw_v = -16.0
				LivingFx.sfx_near("toy_nut_chomp", LivingFoes.world_of(e, Vector3(0.0, 2.35, 0.45)), 1.0, 0.03, LivingFoes.fx_rng.randf_range(0.95, 1.05))
				var fw := Vector3(sin(e.yaw), 0.0, cos(e.yaw)) * 0.6 * e.scale
				if LivingFoes.reaches(e.pos + fw, CHOMP.reach * e.scale, 3.4 * e.scale) and LivingFoes.strikes(e, dist, to, INF, 1.2): LivingFoes.hit_you(e, CHOMP.dmg, e.pos, CHOMP_KB)
				LivingFoes.done(e, 1.0)
		"lunge":   # drawn back the while; on the downbeat a thrust, sliding at you
			stand = true
			if LivingFoes.due(e):
				if float(k.lt) < 0.0:
					k.lt = 0.0; k.lhit = false; k.l0 = e.pos
					LivingFx.sfx_near("toy_nut_stamp", e.pos, 0.9, 0.03, 1.25)
				k.lt = float(k.lt) + dt
				var lt := float(k.lt); var ld: Vector2 = k.ld
				if lt < 0.16: LivingFoes.ground(e, ld.x * LUNGE_SLIDE / 0.16 * e.scale, ld.y * LUNGE_SLIDE / 0.16 * e.scale, dt)
				if not bool(k.lhit) and lt >= 0.1: k.lhit = true; _thrust(e)
				if lt > 0.55: LivingFoes.done(e, 1.5)
		"aim":
			if (st == "march" and not high) or (high and not e.los): LivingFoes.cancel(e)   # (the mantel's: stepped back from the edge)
			else:
				if int(k.tel) >= 0: LivingFx.tel_move(int(k.tel), LivingFoes.world_of(e, e.muzzle), LivingFoes.you())
				if LivingFoes.due(e): _fire(e, sq, ragged); LivingFoes.done(e, LivingFoes.rng.randf_range(0.6, 1.6) if ragged else 0.0)
	# where it goes: its place, room kept from its squad-mates
	var goal: Vector3 = _goal(e, sq) if not sq.is_empty() else (k.home as Vector3)
	var d := Vector2(goal.x - e.pos.x, goal.z - e.pos.z); var l := d.length(); var v := Vector2.ZERO
	if not stand and l > 0.12: v = d / l * minf(MARCH * 1.45 * LivingFoes.quick(e), l * 2.4)
	if not sq.is_empty() and not high:
		for o: Enemies.Foe in sq.men:
			if o == e or not o.alive: continue
			var q := Vector2(e.pos.x - o.pos.x, e.pos.z - o.pos.z); var ql := q.length()
			if ql < 1.3 and ql > 0.01: v += q / ql * (1.3 - ql) * 3.0
	var blocked := LivingFoes.ground(e, v.x, v.y, dt)
	k.spd = lerpf(float(k.spd), v.length() if not blocked else v.length() * 0.3, 1.0 - exp(-10.0 * dt))
	# which way it faces
	var face := e.yaw
	if verb == "lunge": face = atan2((k.ld as Vector2).x, (k.ld as Vector2).y)
	elif verb == "chomp" or verb == "aim" or (st == "hold" and l < 1.5) or (high and st != "post"): face = atan2(to.x, to.y)
	elif v.length() > 0.4: face = atan2(v.x, v.y)
	elif not sq.is_empty(): face = float(sq.head)
	LivingFoes.turn(e, face, 8.0 if verb == "lunge" else 4.0, dt)
	# out of step: each its own stamp
	if ragged and float(k.spd) > 0.8:
		var b := floori(float(k.ph) / 3.0)
		if b != int(k.pbar): k.pbar = b; LivingFx.sfx_near("toy_nut_stamp", e.pos, 0.6, 0.04, LivingFoes.fx_rng.randf_range(0.92, 1.08))

## the thrust lands: you, within its reach (from where it began) and inside its fan
static func _thrust(e: Enemies.Foe) -> void:
	var p := LivingFoes.tf.en.body(); var l0: Vector3 = e.k.l0; var ld: Vector2 = e.k.ld
	var d := Vector2(p.pos.x - l0.x, p.pos.z - l0.z); var reach := (LUNGE.reach + LUNGE_SLIDE) * e.scale
	if d.length() > reach + Player.R or absf(p.pos.y - e.pos.y) > 2.2 * e.scale: return
	if d.length() > 0.4 and ld.dot(d.normalized()) < cos(LUNGE_HALF): return
	LivingFoes.tf.en.here(); LivingFoes.hit_you(e, LUNGE.dmg, l0, LUNGE_KB)

# ---------------- its poses ----------------
static func pose(_t: ToyFoes, e: Enemies.Foe, dt: float) -> void: _pose_now(e, dt)

static func _pose_now(e: Enemies.Foe, dt: float) -> void:
	var k := e.k; var sq := _squad_of(e); var dts := minf(dt, 0.05)
	var st := str(sq.get("st", "post")); var ragged := bool(sq.get("ragged", false)); var role := str(k.role); var verb := str(k.get("verb", ""))
	# its legs: one step a beat (in step with the waltz, or its own once the drum is gone), the step onto a downbeat a stamp
	k.mv = lerpf(float(k.mv), clampf(float(k.spd) / MARCH, 0.0, 1.3), 1.0 - exp(-8.0 * dts)); var mv := float(k.mv)
	var bf := float(k.ph) if ragged else WaltzClock.beat_f()
	var n := floori(bf); var u := bf - n
	var right := posmod(n + 1, 2) == 0; var stamp := posmod(n + 1, 3) == 0
	var amp := 0.3 * mv
	var sw := lerpf(-amp, amp, smoothstep(0.0, 1.0, u)); var stn := lerpf(amp, -amp, u)
	var lift := sin(PI * u) * (0.17 if stamp else 0.07) * mv
	var lr: Node3D = k.legs[0]; var ll: Node3D = k.legs[1]
	var fr := sw if right else stn; var fl := stn if right else sw   # (each leg's swing forward)
	lr.rotation = Vector3(-fr, 0.0, 0.0); ll.rotation = Vector3(-fl, 0.0, 0.0)
	lr.position.y = HIP_Y + (lift if right else 0.0); ll.position.y = HIP_Y + (0.0 if right else lift)
	# its body: a bob, a toy's waddle from foot to foot, a breath standing, rocked back when hit, the lunge's lean
	var bob := 0.035 * sin(PI * u) * mv + 0.006 * sin(float(k.get("t", 0.0)) * 1.7 + int(k.get("id", 0)))
	var roll := 0.055 * sin(PI * u) * mv * (-1.0 if right else 1.0)
	var jv := float(k.jolt_v) - (90.0 * float(k.jolt) + 9.0 * float(k.jolt_v)) * dts; k.jolt_v = jv; k.jolt = float(k.jolt) + jv * dts
	var lw := 0.0
	if verb == "lunge": lw = -1.0 if float(k.lt) < 0.0 else (1.0 if float(k.lt) < 0.35 else maxf(0.0, 1.0 - (float(k.lt) - 0.35) / 0.2))
	k.lwf = lerpf(float(k.lwf), lw, 1.0 - exp(-(18.0 if lw > 0.5 else 7.0) * dts))
	var lean := -float(k.jolt) * 0.25 + float(k.lwf) * (0.3 if float(k.lwf) > 0.0 else 0.12)
	(k.trunk as Node3D).position = Vector3(0.0, bob, 0.0); (k.trunk as Node3D).rotation = Vector3(lean, 0.0, roll)
	# its jaw: shut; a clack on each downbeat it marches in step; agape before it bites
	if st == "march" and not ragged and mv > 0.4 and LivingFoes.new_bar(e): k.jaw_v = float(k.jaw_v) + 4.5
	var ja := float(k.jaw); var jw := float(k.jaw_v)
	jw += (-160.0 * (ja - float(k.jaw_to)) - 11.0 * jw) * dts; ja = clampf(ja + jw * dts, 0.0, 1.15)
	if ja <= 0.0 and jw < 0.0: jw = 0.0
	k.jaw = ja; k.jaw_v = jw; (k.jaw_n as Node3D).rotation = Vector3(ja * JAW_OPEN, 0.0, 0.0)
	# its shako: it wobbles when struck
	var shv := float(k.shw_v) - (120.0 * float(k.shw) + 6.0 * float(k.shw_v)) * dts; k.shw_v = shv; k.shw = float(k.shw) + shv * dts
	(k.shako as Node3D).rotation = Vector3(float(k.shw), 0.0, float(k.shw) * 0.6)
	# its arms and what they hold
	var swing := 0.55 * (fr if role != "drum" else 0.0)   # (its free left arm swings with its right leg)
	match role:
		"drum": _pose_drum(e, sq, st)
		"guard": _pose_guard(e, st, verb, dts)
		_: _pose_musket(e, st, verb, swing, dts)

## its arm's two joints so its hand comes to `to` (in its torso's frame), its elbow bent toward `pole`; side -1 its right
static func _reach(arm: Array, side: float, to: Vector3, pole: Vector3) -> void:
	var sh: Node3D = arm[0]; var el: Node3D = arm[1]
	var S := Vector3(side * SHOULDER.x, SHOULDER.y, SHOULDER.z)
	var d := to - S; var L := clampf(d.length(), 0.08, UPPER + FORE - 0.002)
	var dir := d.normalized() if d.length() > 1e-4 else Vector3.DOWN
	var a := acos(clampf((UPPER * UPPER + L * L - FORE * FORE) / (2.0 * UPPER * L), -1.0, 1.0))
	var sv := pole - dir * pole.dot(dir)
	if sv.length() < 1e-4: sv = Vector3.BACK - dir * dir.z
	sv = sv.normalized()
	var up_way := (dir * cos(a) + sv * sin(a)).normalized(); var E := S + up_way * UPPER
	var f := (S + dir * L - E).normalized()
	var x := f.cross(up_way)
	if x.length() < 1e-4: x = sv.cross(up_way)
	x = x.normalized(); var y := -up_way; var z := x.cross(y)
	sh.transform = Transform3D(Basis(x, y, z), S)
	el.rotation = Vector3(atan2(-f.dot(z), -f.dot(y)), 0.0, 0.0)
## a free arm hanging, swinging `a` radians forward
static func _hang(arm: Array, side: float, a: float) -> void:
	var S := Vector3(side * SHOULDER.x, SHOULDER.y, SHOULDER.z)
	_reach(arm, side, S + Vector3(side * 0.05, -0.84 * cos(a), 0.84 * sin(a)), Vector3(side * 0.3, 0.0, -1.0))

## its gun: shouldered (upright at its right side, the right hand on the stock), aimed (levelled at you, both hands on it, a
## kick when it fires), presented (upright before it: the salute)
static func _carry(role: String) -> Transform3D:
	match role:
		"guard": return Transform3D(_frame(Vector3(0.05, 0.93, -0.36), Vector3.BACK), Vector3(-0.4, 0.25, 0.32))
		"musket": return Transform3D(_gframe(Vector3(0.0, 0.995, -0.1), Vector3(0.0, 0.1, 1.0)), Vector3(-0.6, -0.18, 0.1))
	return Transform3D.IDENTITY
static func _pose_musket(e: Enemies.Foe, st: String, verb: String, swing: float, dts: float) -> void:
	var k := e.k; var arms: Array = k.arms
	var aim := verb == "aim" or (st == "hold" and float(k.sal) < 0.5)
	var want := _carry("musket")
	if float(k.sal) > 0.5: want = Transform3D(_gframe(Vector3.UP, Vector3.BACK), Vector3(0.0, -0.02, 0.36))
	elif aim:
		var pt := float(k.pitch) + 0.16 * float(k.kick)
		want = Transform3D(_gframe(Vector3(0.0, sin(pt), cos(pt)), Vector3.UP), Vector3(-0.17, 0.78, -0.02 - 0.09 * float(k.kick)))
	var g: Transform3D = k.gx; g = g.interpolate_with(want, 1.0 - exp(-12.0 * dts)); k.gx = g
	(k.gun as Node3D).transform = g
	var B := g.basis
	if float(k.sal) > 0.5:
		_reach(arms[0], -1.0, g.origin + B.z * 0.3 + B.x * 0.02, Vector3(-0.8, -0.3, -0.4)); _reach(arms[1], 1.0, g.origin + B.z * 0.62, Vector3(0.8, -0.3, -0.4))
	elif aim or g.origin.y > 0.4:
		_reach(arms[0], -1.0, g.origin + B.z * 0.28 - B.y * 0.06, Vector3(-0.9, -0.5, -0.2)); _reach(arms[1], 1.0, g.origin + B.z * 0.58 - B.y * 0.05, Vector3(0.6, -0.8, 0.0))
	else:
		_reach(arms[0], -1.0, g.origin + B.z * 0.22, Vector3(-0.4, 0.0, -1.0)); _hang(arms[1], 1.0, swing)
	# where its cork leaves (its gun's muzzle, in its own frame at scale 1)
	e.muzzle = ((k.trunk as Node3D).transform * (k.torso as Node3D).transform * g) * MUZZLE
## its sabre: carried at its shoulder; up across its face on beats 1 and 2 (a shot to its front clangs off), down on beat 3;
## drawn back while it winds a lunge, thrust out on the downbeat; its hilt at its chin for the salute. Its left fist on its hip
static func _pose_guard(e: Enemies.Foe, st: String, verb: String, dts: float) -> void:
	var k := e.k; var arms: Array = k.arms
	var want := _carry("guard"); var rate := 18.0
	if st != "post":
		var bf := fposmod(WaltzClock.beat_f(), 3.0)
		if bf < 2.0 or bf > 2.8: want = Transform3D(_frame(Vector3(0.62, 0.72, 0.3), Vector3(0.0, 0.3, 1.0)), Vector3(-0.2, 0.62, 0.5))
		else: want = Transform3D(_frame(Vector3(0.08, 0.45, 0.89), Vector3.DOWN), Vector3(-0.42, 0.3, 0.48))
	if verb == "lunge":
		if float(k.lt) < 0.0: want = Transform3D(_frame(Vector3(0.1, 0.15, 1.0), Vector3.DOWN), Vector3(-0.5, 0.62, -0.15)); rate = 10.0
		elif float(k.lt) < 0.4: want = Transform3D(_frame(Vector3(0.03, 0.05, 1.0), Vector3.DOWN), Vector3(-0.25, 0.68, 0.82)); rate = 40.0
	if float(k.sal) > 0.5: want = Transform3D(_frame(Vector3(0.0, 1.0, 0.08), Vector3.BACK), Vector3(-0.05, 0.62, 0.36))
	var g: Transform3D = k.gx; g = g.interpolate_with(want, 1.0 - exp(-rate * dts)); k.gx = g
	var shake := float(k.parry) * 0.12 * sin(float(k.get("t", 0.0)) * 70.0)
	(k.sabre as Node3D).transform = Transform3D(g.basis.rotated(g.basis.z.normalized(), shake), g.origin)
	_reach(arms[0], -1.0, g.origin, Vector3(-0.9, -0.4, -0.3))
	_reach(arms[1], 1.0, Vector3(0.43, 0.2, 0.12), Vector3(1.0, 0.0, -0.3))
## its sticks: one stroke a beat, the hands by turns, the downbeat's from highest; a roll the whole bar before a volley; still
## at its post
static func _pose_drum(e: Enemies.Foe, sq: Dictionary, st: String) -> void:
	var k := e.k; var arms: Array = k.arms; var now := WaltzClock.game_t
	var rolling := not sq.is_empty() and bool(sq.get("rolled", false)) and float(sq.get("fire_at", -1.0)) > 0.0 and now >= float(sq.roll_at)
	var bf := WaltzClock.beat_f(); var n := floori(bf); var u := bf - n
	var H := DRUM_AT + DRUM_UP.normalized() * 0.165
	for i in 2:   # (0 its right hand's stick, 1 its left's)
		var s := -1.0 if i == 0 else 1.0; var phi := 0.1
		if float(k.sal) > 0.5 and i == 0: phi = 1.2
		elif rolling: phi = 0.06 + 0.16 * absf(sin(now * TAU * 9.0 + i * PI * 0.5))
		elif st != "post":
			var mine := (posmod(n + 1, 2) == 0) == (i == 0); var big := 1.0 if posmod(n + 1, 3) == 0 else 0.6
			if mine: phi = (0.1 + (big - 0.1) * sin(PI * 0.5 * minf(u / 0.6, 1.0))) if u < 0.6 else big * cos(PI * 0.5 * (u - 0.6) / 0.4)
			else: phi = 0.1 * minf(u / 0.12, 1.0)
		var tip := H + Vector3(s * 0.07, 0.0, 0.0)
		var off := Vector3(-0.24, 0.22, 0.02) if i == 0 else Vector3(0.16, 0.22, 0.06)
		var d0 := (-off).normalized(); var ax := d0.cross(Vector3.UP).normalized()
		var d := d0.rotated(ax, phi * 1.15)
		var hand := tip - d0 * 0.34 + Vector3(0.0, 0.09, -0.03) * minf(phi, 1.0)
		if float(k.sal) > 0.5 and i == 0: hand = Vector3(-0.24, 1.62, 0.26); d = Vector3(0.0, 1.0, 0.2).normalized()   # (its right hand at its shako)
		(k.sticks[i] as Node3D).transform = Transform3D(_frame(d, Vector3.BACK), hand)
		_reach(arms[i], s, hand, Vector3(s * 0.8, -0.3, -0.5))

# ---------------- hit ----------------
## a guard's sabre up (beats 1 and 2, awake, not lunging): a shot at its front clangs off, sparks where it struck. The lever, a
## blast, or from behind: it goes in
static func took(_t: ToyFoes, e: Enemies.Foe, dmg: float, at: Vector3, dir: Vector3, _weak: bool, part: Dictionary, _cause: String) -> float:
	var k := e.k
	if str(k.role) == "guard" and e.alive and not part.is_empty() and str(part.get("id", "")) != "lever" and str(k.verb) != "lunge" \
			and str(_squad_of(e).get("st", "post")) != "post" and WaltzClock.beat_in_bar() in PARRY_BEATS and LivingFoes.from_front(e, dir, PARRY_HALF):
		k.parry = 1.0
		LivingFx.sfx_near("toy_nut_clang", at, 0.9, 0.03, LivingFoes.fx_rng.randf_range(0.95, 1.08))
		var b: ToyBreak = LivingFoes.tf.brk if LivingFoes.tf != null else null
		if b != null and b.on() and b._made < ToyBreak.BURST: LivingBreak.chips(b, at, -dir, "tin", Color(STEEL), false, dmg)
		return -1.0
	return dmg
## its jaw clacks when its head or its lever is struck; its shako wobbles
static func struck(_b: ToyBreak, e: Enemies.Foe, _at: Vector3, _dir: Vector3, _weak: bool, _dmg: float) -> void:
	var k := e.k; var id := str((k.get("hit", {}) as Dictionary).get("id", ""))
	if id == "head" or id == "lever": k.jaw_v = float(k.jaw_v) + 7.0
	if id == "shako": k.shw_v = float(k.shw_v) + (3.0 if LivingFoes.fx_rng.randf() < 0.5 else -3.0)
## hurt: it rocks back, and its squad is up
static func hurt(t: ToyFoes, e: Enemies.Foe) -> void:
	e.k.jolt_v = float(e.k.jolt_v) + 3.0
	var sq := _squad_of(e)
	if not sq.is_empty() and str(sq.st) == "post": _rouse(t, sq, _men(sq))
## broken: its cork let go; the drummer: the squad has lost the beat (each its own step and its own shot)
static func gone(t: ToyFoes, e: Enemies.Foe) -> void:
	e.k.cork_out = LivingShots.out(e, "cork") > 0
	LivingShots.drop(e)
	var sq := _squad_of(e)
	if sq.is_empty(): return
	if is_same(sq.drum, e):
		sq.drum = null; sq.ragged = true; sq.fire_at = -1.0
		for o: Enemies.Foe in _men(sq):
			o.k.rate = LivingFoes.rng.randf_range(0.84, 1.16); o.k.ph = LivingFoes.rng.randf_range(0.0, 3.0)
			if str(o.k.verb) == "aim": LivingFoes.cancel(o)
	if str(sq.st) == "post": _rouse(t, sq, _men(sq))

# ---------------- broken ----------------
## it splits down its grain: its two halves fall apart, each over on its round side (raw wood up); its jaw drops off, its shako
## flies and rolls away, its drum rolls off on its rim, its sabre clangs down, its gun drops with the cork dangling on its string
static func fell(b: ToyBreak, e: Enemies.Foe, _weak: bool, d: Vector3) -> void:
	var k := e.k; k.dead = "split"
	LivingFx.sfx_near("toy_nut_split", e.pos + Vector3(0.0, 1.7 * e.scale, 0.0), 1.0, 0.03, LivingFoes.fx_rng.randf_range(0.95, 1.05))
	if b._made < ToyBreak.BURST:
		for y: float in [0.5, 1.2, 1.9, 2.6]:
			LivingBreak.chips(b, LivingFoes.world_of(e, Vector3(0.0, y, 0.3)), (Vector3(0.0, 0.5, 0.0) - d * 0.5).normalized(), "wood", Color(RAW), false, 70.0)
	var ld := LivingFoes.local_of(e, e.pos + d) - LivingFoes.local_of(e, e.pos); ld.y = 0.0
	ld = ld.normalized() if ld.length() > 0.01 else Vector3(0.0, 0.0, -1.0)
	var wreck: Node3D = k.wreck; wreck.visible = true
	var pcs: Array = []
	pcs.push_back(_off(k.jaw_n, wreck, ld * 1.2 + Vector3(0.0, 1.6, 0.9), _spin(5.0), 0.12, "lie", Vector3.ZERO))
	pcs.push_back(_off(k.shako, wreck, ld * 2.2 + Vector3(0.0, 2.8, 0.0), _spin(7.0), 0.34, "roll", Vector3.ZERO))
	match str(k.role):
		"drum":
			pcs.push_back(_off(k.drum, wreck, ld * 1.8 + Vector3(0.5, 1.2, 0.4), _spin(2.0), 0.31, "rim", Vector3.ZERO))
			for st: Node3D in k.sticks: pcs.push_back(_off(st, wreck, Vector3(_fx(1.5), _fx(1.5) + 2.2, _fx(1.5)), _spin(12.0), 0.02, "lie", Vector3.UP))
		"guard": pcs.push_back(_off(k.sabre, wreck, ld * 0.6 + Vector3(-0.5, 1.4, 0.3), _spin(6.0), 0.03, "lie", Vector3.UP, "toy_nut_clang"))
		_:
			pcs.push_back(_off(k.gun, wreck, ld * 0.5 + Vector3(-0.3, 0.8, 0.4), _spin(3.0), 0.05, "lie", Vector3.BACK))
			if not bool(k.cork_out): (k.dangle as Node3D).visible = true; k.sw = 0.7; k.sw_v = 0.0
	(k.trunk as Node3D).visible = false
	k.pcs = pcs; k.fa = [0.04, 0.04]; k.fv = [0.9 + _fx(0.2), 0.9 + _fx(0.2)]; k.thud = [false, false]
static func _fx(r: float) -> float: return LivingFoes.fx_rng.randf_range(-r, r)
static func _spin(r: float) -> Vector3: return Vector3(_fx(r), _fx(r), _fx(r))
## a part of it (a joint and what is under it) off on its own in its wreck, where it is now: thrown with v, turning w; it
## lies r above the floor (how: lie flat along `long`, roll on its side, or roll on its rim and fall flat)
static func _off(n: Node3D, wreck: Node3D, v: Vector3, w: Vector3, r: float, how: String, long: Vector3, snd := "") -> Dictionary:
	n.reparent(wreck, true)
	return {"n": n, "v": v, "w": w, "r": r, "how": how, "long": long, "snd": snd, "st": "fly", "t": 0.0, "ang": 0.0, "spd": 0.0}

static func dying(b: ToyBreak, e: Enemies.Foe, dt: float) -> bool:
	var k := e.k; var t := float(k.dt); var sc := maxf(e.scale, 0.01)
	for i in 2:   # its halves: each over on its round side, a bounce, still
		var h: Node3D = k.halves[i]; var s := -1.0 if i == 0 else 1.0
		var fa: float = k.fa[i]; var fv: float = k.fv[i]; var rest := PI * 0.5 - 0.06
		if fa < rest or absf(fv) > 0.05:
			fv += 4.3 * sin(fa + 0.15) * dt; fa += fv * dt
			if fa >= rest:
				fa = rest
				if not bool(k.thud[i]):
					k.thud[i] = true; LivingFx.sfx_near("toy_lv_hit_wood", e.pos, 0.75, 0.04, 0.62); LivingFoes.thud(e.pos, 0.08, 6.0)
				fv = -fv * 0.22 if fv > 0.6 else 0.0
		k.fa[i] = fa; k.fv[i] = fv
		h.rotation = Vector3(0.0, s * 0.08 * minf(t * 2.0, 1.0), -s * fa); h.position = Vector3(s * (0.47 + 0.22 * minf(t * 1.5, 1.0)), 0.0, 0.0)
	var moving := false
	for pc: Dictionary in k.pcs:
		if str(pc.st) != "still": moving = true; _piece(e, pc, dt, sc)
	if k.has("dangle") and (k.dangle as Node3D).visible: _dangle_pose(e, dt)
	if (t > 3.2 and not moving) or t > 6.0: LivingBreak.rest(e); return true
	return false
## the floor under a point of its wreck, in its frame (the mantel's top, or the room's floor past its edge)
static func _floor_at(e: Enemies.Foe, p: Vector3, sc: float) -> float:
	var w := LivingFoes.world_of(e, p)
	return (Phys.ground_at(w.x, w.y + 0.3, w.z, 0.1) - e.pos.y) / sc
static func _piece(e: Enemies.Foe, pc: Dictionary, dt: float, sc: float) -> void:
	var n: Node3D = pc.n; var v: Vector3 = pc.v; var p := n.position; var r := float(pc.r); pc.t = float(pc.t) + dt
	var fl := _floor_at(e, p, sc)
	match str(pc.st):
		"fly":
			v.y -= 14.0 / sc * dt; p += v * dt
			var w: Vector3 = pc.w
			if w.length() > 0.01: n.rotate(w.normalized(), w.length() * dt)
			if p.y - r <= fl and v.y < 0.0:
				p.y = fl + r
				var at := LivingFoes.world_of(e, p)
				if str(pc.snd) != "": LivingFx.sfx_near(str(pc.snd), at, 0.5, 0.04, 0.85)
				else: LivingFx.sfx_near("toy_lv_hit_wood", at, clampf(0.25 + absf(v.y) * 0.05, 0.25, 0.6), 0.04, clampf(1.6 - r * 2.0, 0.8, 1.6))
				if absf(v.y) > 2.5: v.y = -v.y * 0.3; v.x *= 0.6; v.z *= 0.6; pc.w = w * 0.5
				else: _settle(pc, v)
		"lie":   # (it slides to a stop, turning flat along its length)
			v *= exp(-6.0 * dt); v.y = 0.0; p += v * dt; p.y = lerpf(p.y, fl + r, 1.0 - exp(-12.0 * dt))
			var long: Vector3 = pc.long
			if long != Vector3.ZERO:
				var B := n.basis.orthonormalized(); var ax := B * long; var flat := Vector3(ax.x, 0.0, ax.z)
				if flat.length() > 0.01 and ax.length() > 0.01:
					var q := Quaternion(ax.normalized(), flat.normalized())
					n.basis = Basis(Quaternion.IDENTITY.slerp(q, 1.0 - exp(-10.0 * dt))) * B
			if float(pc.t) > 0.9: pc.st = "still"
		"roll", "rim":   # (on its side: it rolls along, a little round, slowing; a drum then falls flat)
			var rd: Vector3 = pc.rd; var spd := float(pc.spd) * exp(-(1.1 if str(pc.st) == "roll" else 0.7) * dt); pc.spd = spd
			if str(pc.st) == "roll": rd = rd.rotated(Vector3.UP, 0.45 * dt * float(pc.turn)); pc.rd = rd
			p += rd * spd * dt; p.y = fl + r
			pc.ang = float(pc.ang) + spd / maxf(r, 0.05) * dt
			var ax := rd.cross(Vector3.UP).normalized()
			var lying := Basis(ax.cross(rd), ax, rd).orthonormalized()   # (its own up along the axle)
			var B := Basis(ax, -float(pc.ang)) * lying
			var f := clampf(float(pc.t) / 0.15, 0.0, 1.0)
			n.basis = (pc.b0 as Basis).slerp(B, f) if f < 1.0 else B
			if spd < (0.6 if str(pc.st) == "rim" else 0.12):
				if str(pc.st) == "rim": pc.st = "flat"; pc.t = 0.0; pc.b0 = n.basis
				else: pc.st = "still"
		"flat":   # (the drum: down on its head, a wobble)
			var f := clampf(float(pc.t) / 0.45, 0.0, 1.0); var e2 := 1.0 - pow(1.0 - f, 3.0)
			var flat := Basis(Vector3.UP, float(pc.ang) * 0.2)
			n.basis = (pc.b0 as Basis).slerp(flat, e2).rotated(Vector3.UP, 0.08 * sin(float(pc.t) * 25.0) * (1.0 - f))
			p.y = fl + lerpf(r, 0.165, e2)
			if f >= 1.0 and float(pc.t) > 0.7:
				pc.st = "still"; LivingFx.sfx_near("toy_lv_hit_wood", LivingFoes.world_of(e, p), 0.4, 0.04, 1.2)
	pc.v = v; n.position = p
## landed for good: what it does on the floor from here
static func _settle(pc: Dictionary, v: Vector3) -> void:
	var how := str(pc.how); pc.st = how; pc.t = 0.0; pc.b0 = (pc.n as Node3D).basis
	if how == "roll" or how == "rim":
		var h := Vector3(v.x, 0.0, v.z)
		pc.rd = h.normalized() if h.length() > 0.05 else Vector3(0.0, 0.0, 1.0)
		pc.spd = clampf(h.length() * 1.1 + 0.8, 1.0, 2.6); pc.ang = 0.0; pc.turn = 1.0 if LivingFoes.fx_rng.randf() < 0.5 else -1.0
## its cork on its string, hanging from its gun's muzzle as the gun falls (a swing), lying out on the floor once it is down
static func _dangle_pose(e: Enemies.Foe, dt: float) -> void:
	var k := e.k; var gun: Node3D = k.gun; var dg: Node3D = k.dangle
	var mz := gun.transform * MUZZLE
	var sv := float(k.sw_v) - (13.0 * sin(float(k.sw)) + 1.2 * float(k.sw_v)) * dt; k.sw_v = sv; k.sw = float(k.sw) + sv * dt
	var gx := gun.basis.x; gx.y = 0.0; gx = gx.normalized() if gx.length() > 0.01 else Vector3.RIGHT
	var down := Vector3.DOWN.rotated(gx, float(k.sw))
	var fl := _floor_at(e, mz, maxf(e.scale, 0.01)); var hgt := mz.y - fl
	var out := gun.basis.z; out.y = 0.0; out = out.normalized() if out.length() > 0.01 else Vector3.BACK
	var dd := down.lerp((out + gx * 0.3).normalized(), clampf(1.0 - (hgt - 0.08) / 0.45, 0.0, 1.0)).normalized()
	var B := _frame(-dd, Vector3.UP if absf(dd.y) < 0.9 else Vector3.BACK)
	dg.transform = gun.transform.affine_inverse() * Transform3D(B, mz)
