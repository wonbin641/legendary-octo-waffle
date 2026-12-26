class_name Palace
extends RefCounted
## Stage 8-1, the 주석궁 ((다음 버전), the owner's: "가로 세로 높이 700M 인 주석궁 맵을 만들고 … 김정은이 죽으면 북한이 패배하는것이고 모든
## 국토가 점령됨. 그리고 주석궁은 화려하고 김일성,김정은 동상도 있어야해"): 700 m by 700 m of ground, and 700 m from it to the tip of the star.
## South to north: the gate, the square with the two bronze statues, the stair and the portico, the grand hall, the grand stair,
## the throne hall; west the banquet hall, east the war room; behind the throne the golden lift, 548 m up the tower to the
## deck under the star. He sits on his throne; at half his health he takes the lift, and it ends up there.
## The world: x east, z south, the start at the south gate looking north. Floors: the square 0, the halls 6, the throne's 12, the deck 560.

const HALF := 350.0; const TALL := 700.0
const F1 := 6.0; const F2 := 12.0; const F3 := 560.0           # the halls' floor, the throne hall's, the deck's
const BX := 130.0; const BN := -260.0; const BS := 60.0        # the great block: its sides, its back, its front
const TERRACE := 84.0                                          # the portico's edge; the stair goes down from there
const STEPS := 20; const STEP_H := 0.3; const STEP_D := 1.05
const SQUARE := Vector2(0, 165); const STATUES := {"il": Vector2(-36, 130), "un": Vector2(36, 130)}
const PED := 8.0; const STATUE_K := 12.9                       # their pedestals' height; how much bigger than life
const LIFT := Vector2(0, -177); const LIFT_R := 2.9            # the lift, its half width
const RIDE := 12.0                                             # ...and how long it is about it (s)
const DECK := 23.0                                             # the deck: so far each way from the lift
const THRONE := Vector3(0, 13.5, -143.0)
const FLEE := 0.5                                              # what is left of his health as he takes the lift

var world: World; var G: Node3D; var R := RandomNumberGenerator.new()
var player: Player = null; var game = null; var enemies: Enemies = null; var fx: Fx = null
var boss: Enemies.Foe = null
var phase := "throne"            # throne (he is in his hall), deck (he has gone up), over
var kits := {}
var car: Node3D; var car_y := F2; var ride := 0.0; var ride_from := 0.0; var on_car := false; var _left := true; var _told := 0.0; var _up_t := 0.0
var star: MeshInstance3D; var flags: Array = []; var over_t := 0.0; var fountain: Array = []; var t := 0.0

func kit(n: String) -> ArtKit:
	if not kits.has(n): kits[n] = ArtKit.new()
	return kits[n]
## a box drawn, and in the way; one you may walk on (stands: neither it nor what is on it stops the way they find to you)
func solid(k: ArtKit, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, stands := false, kind := "concrete") -> Phys.Box:
	k.slab(x0, y0, z0, x1, y1, z1, y0 > 0.05); return block(x0, y0, z0, x1, y1, z1, stands, kind)
func block(x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, stands := false, kind := "concrete") -> Phys.Box:
	var b := Phys.add_collider(x0, y0, z0, x1, y1, z1, kind); b.step = stands; return b

## a wall along x (or z), t thick from `at` on, between a0 and a1, up to y1, its doors [middle, width, top]: what is in the
## way reaches down to the ground (the ways they find look only at what stands there), what is drawn starts at y0
func wall(k: ArtKit, along_x: bool, at: float, thick: float, a0: float, a1: float, y0: float, y1: float, doors := [], hit := true) -> void:
	var cut := doors.duplicate(); cut.sort_custom(func(p, q) -> bool: return p[0] < q[0]); var a := a0; var put := func(u0: float, v0: float, u1: float, v1: float) -> void:
		if u1 - u0 < 0.01: return
		if along_x: k.slab(u0, v0, at, u1, v1, at + thick, v0 > y0)
		else: k.slab(at, v0, u0, at + thick, v1, u1, v0 > y0)
		if hit:
			var low := 0.0 if v0 <= y0 else v0
			if along_x: block(u0, low, at, u1, v1, at + thick)
			else: block(at, low, u0, at + thick, v1, u1)
	for d: Array in cut: put.call(a, y0, d[0] - d[1] * 0.5, y1); put.call(d[0] - d[1] * 0.5, d[2], d[0] + d[1] * 0.5, y1); a = d[0] + d[1] * 0.5
	put.call(a, y0, a1, y1)
## a door's gilded frame on both faces of its wall
func frame(k: ArtKit, along_x: bool, at: float, thick: float, y0: float, d: Array) -> void:
	k.paint(PalaceArt.GOLD, 0.92, 0.28, ArtKit.WORN)
	for s: float in [-1.0, 1.0]:
		var o := at - 0.12 if s < 0.0 else at + thick + 0.12
		k.at(Vector3(d[0], 0, o) if along_x else Vector3(o, 0, d[0]), Vector3(0, 0.0 if along_x else PI * 0.5, 0)); var w: float = d[1] * 0.5; var h: float = d[2]
		for q: float in [-1.0, 1.0]: k.rbox(Vector3(0.7, h - y0, 0.34), Vector3(q * (w + 0.35), (h + y0) * 0.5, 0), 0.08)
		k.rbox(Vector3(w * 2.0 + 2.2, 0.8, 0.44), Vector3(0, h + 0.4, 0), 0.1); k.at(Vector3(0, h + 1.5, 0)); k.extrude(PalaceArt.star(0.85), 0.3, 0.08, 1); k.pop(); k.pop()
## a stair up north (toward -z) from z on, its foot at y; the steps' tops run on to `to`
func stair(k: ArtKit, x0: float, x1: float, z: float, y: float, to: float, carpet := 0.0) -> void:
	for i in STEPS:
		var a := z - i * STEP_D; k.paint(PalaceArt.MARBLE, 0.0, 0.22, ArtKit.MARBLE); k.slab(x0, y - 0.4, a - STEP_D, x1, y + (i + 1) * STEP_H, a); block(x0, 0.0, minf(to, a - STEP_D), x1, y + (i + 1) * STEP_H, a, true)
		if carpet > 0.0:
			k.paint(PalaceArt.RED, 0.0, 0.92, PalaceArt.CARPET); k.slab(-carpet, y + i * STEP_H, a - STEP_D, carpet, y + (i + 1) * STEP_H + 0.025, a + 0.02)
			k.paint(PalaceArt.GOLD, 0.95, 0.25); k.slab(-carpet - 0.1, y + (i + 1) * STEP_H + 0.02, a - 0.1, carpet + 0.1, y + (i + 1) * STEP_H + 0.06, a - 0.05)
func runner(k: ArtKit, x0: float, z0: float, x1: float, z1: float, y: float) -> void:
	k.paint(PalaceArt.GOLD, 0.8, 0.4); k.slab(x0, y, z0, x1, y + 0.02, z1); k.paint(PalaceArt.RED, 0.0, 0.92, PalaceArt.CARPET); var g := 0.35; k.slab(x0 + g, y, z0 + (g if x1 - x0 > z1 - z0 else 0.0), x1 - g, y + 0.03, z1 - (g if x1 - x0 > z1 - z0 else 0.0))

func build(w: World, group: Node3D, S: Dictionary) -> void:
	world = w; G = group; R.seed = int(S.seed)
	Phys.set_world_size(HALF); Phys.set_nav(350, 2.0)
	_square(); _statues(); _front(); _halls(); _wings(); _throne(); _tower(); _deck(); _city()
	var out := PalaceArt.mat(false); var into := PalaceArt.mat(true)
	for n: String in kits:
		var k: ArtKit = kits[n]
		if k.is_empty(): continue
		var mi := k.node(into if n.begins_with("in_") else out, G, "Palace_" + n)
		if n in ["in_west", "in_east"]: _wings_in.push_back(mi)
		if n.begins_with("yard"): MoonShadow.caster(mi)
	kits.clear(); _car()
	Phys.index_colliders(); Phys.nav_mask = walkable; Phys.build_nav()
	w.start = {"x": 0.0, "z": 306.0, "yaw": 0.0}; w.spawns.clear()

## where the way to you may go: not off the terrace's and the stairs' sides, nor in under the great block's solid parts
func walkable(x: float, z: float) -> bool:
	if absf(x) > HALF - 5.0 or absf(z) > HALF - 5.0: return false
	if z > BS + 1.0: return z > TERRACE + STEPS * STEP_D + 1.0 or absf(x) < 39.0 or (z < TERRACE - 1.5 and absf(x) < BX - 2.0) or (absf(x) > BX + 2.0) or (z > TERRACE + 1.5 and absf(x) > 42.0)
	if absf(x) >= BX: return absf(x) > BX + 2.0
	return z > BN - 1.0 and indoors(x, z) or z < BN - 2.0
## the great block's rooms, doors and stairs, from above
static func indoors(x: float, z: float) -> bool:
	var a := absf(x)
	if z > 48.0: return a < 6.0 or absf(a - 26.0) < 3.0
	if z > -42.0 and a < 42.0: return true
	if a > 48.0 and a < 125.0 and z > -60.0: return true
	if a <= 48.0 and a >= 42.0 and absf(z - 5.0) < 4.0: return true
	if z <= -40.0 and z > -76.0 and a < 20.0: return true
	if a > 70.0 and a < 100.0 and z <= -60.0 and z > -92.0: return true
	if a > 54.0 and a < 125.0 and z <= -90.0 and z > -130.0: return true
	if a <= 54.0 and a >= 50.0 and absf(z + 110.0) < 4.0: return true
	if a < 50.0 and z <= -74.0 and z > -150.0: return true
	if absf(a - 20.0) < 3.0 and z <= -148.0 and z > -156.0: return true
	return a < 26.0 and z <= -154.0 and z > -200.0

# ---------------- outside ----------------
func _square() -> void:
	var k := kit("yard0"); k.paint(Color("9d938a"), 0.0, 0.42, PalaceArt.PAVE); k.quad(Vector3(-HALF, 0, HALF), Vector3(HALF, 0, HALF), Vector3(HALF, 0, -HALF), Vector3(-HALF, 0, -HALF), Vector3.UP)
	k = kit("far0"); k.paint(Color("6f7466"), 0.0, 0.95); k.quad(Vector3(-1500, -0.6, 1500), Vector3(1500, -0.6, 1500), Vector3(1500, -0.6, -1500), Vector3(-1500, -0.6, -1500), Vector3.UP)
	# the wall round it all: granite, gilded along its top, a tower at each corner and on each side; the south gate, shut behind you
	k = kit("yardwall"); var E := HALF - 4.0
	for q: Array in [[-HALF, -HALF, HALF, -E], [-HALF, E, HALF, HALF], [-HALF, -HALF, -E, HALF], [E, -HALF, HALF, HALF]]:
		k.paint(PalaceArt.GRANITE, 0.0, 0.6, PalaceArt.BLOCKS); k.slab(q[0], 0, q[1], q[2], 13.0, q[3]); block(q[0], 0, q[1], q[2], 90.0, q[3])
		k.paint(PalaceArt.GOLD, 0.9, 0.3); k.slab(q[0] - 0.4, 13.0, q[1] - 0.4, q[2] + 0.4, 14.0, q[3] + 0.4, true)
	for x: float in [-E, 0.0, E]:
		for z: float in [-E, 0.0, E]:
			if x == 0.0 and z == 0.0: continue
			if x == 0.0 and z > 0.0: continue
			k.paint(PalaceArt.GRANITE, 0.0, 0.6, PalaceArt.BLOCKS); k.slab(x - 8, 0, z - 8, x + 8, 24, z + 8); block(x - 8, 0, z - 8, x + 8, 24, z + 8); k.paint(PalaceArt.GOLD, 0.9, 0.3); k.slab(x - 9, 24, z - 9, x + 9, 25.4, z + 9, true); k.at(Vector3(x, 25.4, z)); k.cyl(8, 0.2, 9, 4, false, false); k.pop()
	k = kit("yardgate")
	for s: float in [-1.0, 1.0]:
		var x := s * 17.0; k.paint(PalaceArt.GRANITE, 0.0, 0.5, PalaceArt.BLOCKS); k.slab(x - 7, 0, E - 7, x + 7, 34, HALF); block(x - 7, 0, E - 7, x + 7, 34, HALF); k.paint(PalaceArt.GOLD, 0.92, 0.28); k.slab(x - 8, 34, E - 8, x + 8, 36, HALF + 1, true); k.at(Vector3(x, 36, E - 1)); k.cyl(7, 0.3, 11, 4, false, false); k.pop()
	k.paint(PalaceArt.MARBLE, 0.0, 0.3, ArtKit.MARBLE); k.slab(-10, 22, E - 4, 10, 32, HALF, true); k.paint(PalaceArt.GOLD, 0.92, 0.28); k.at(Vector3(0, 27, E - 4.3)); k.extrude(PalaceArt.star(4.2), 0.8, 0.15, 1); k.pop()
	for i in 15: k.paint(Color("2c2622"), 0.7, 0.4); k.slab(-9.6 + i * 1.33, 0, E - 1.2, -9.35 + i * 1.33, 21, E - 0.9); k.paint(PalaceArt.GOLD, 0.92, 0.28); k.at(Vector3(-9.47 + i * 1.33, 21, E - 1.05)); k.gem(0.22, 0.8, 0.1, 4); k.pop()
	# the avenue: planters with clipped hedges to fight from, lamps, flags; two fountains; pines in rows on either side
	k = kit("yard1")
	for i in 7:
		var z := 290.0 - i * 19.0
		if absf(z - SQUARE.y) < 12.0: continue
		for s: float in [-1.0, 1.0]:
			_planter(k, s * 15.0, z, 6.4, 1.8)
			if i % 2 == 0: _planter(k, s * 34.0, z - 8.0, 1.8, 6.4)
			_planter(k, s * 58.0, z, 6.4, 1.8)
	# ...and about the statues to the foot of the stair, ninety metres that had nothing to get behind
	for s: float in [-1.0, 1.0]:
		for q: Array in [[11.0, 172.0], [48.0, 166.0], [10.0, 149.0], [14.0, 127.0], [50.0, 146.0], [27.0, 112.0]]: _planter(k, s * q[0], q[1], 6.4, 1.8)
		_planter(k, s * 25.0, 159.0, 1.8, 6.4)
	for s: float in [-1.0, 1.0]:
		for i in 6: var p := Vector2(s * 22.0, 300.0 - i * 38.0); k.at(Vector3(p.x, 0, p.y)); PalaceArt.lamp(k); k.pop(); block(p.x - 0.35, 0, p.y - 0.35, p.x + 0.35, 7.4, p.y + 0.35, false, "metal"); world.lamps.push_back({"x": p.x, "y": 6.4, "z": p.y})
		_fountain(Vector2(s * 88.0, 165.0))
		for i in 9:
			var p := Vector3(s * 122.0, 0, 296.0 - i * 24.0); k.paint(PalaceArt.GOLD, 0.92, 0.28); k.at(p); k.cyl(0.9, 0.7, 0.8, 12); k.paint(Color("dfe3e6"), 0.6, 0.3); k.cyl(0.2, 0.12, 30.0, 8); k.paint(PalaceArt.GOLD, 0.92, 0.28); k.ball(Vector3(0, 30.2, 0), Vector3.ONE * 0.45, 10, 8); k.pop()
			block(p.x - 0.7, 0, p.z - 0.7, p.x + 0.7, 30, p.z + 0.7, false, "metal"); flags.push_back(PalaceArt.flag(G, p + Vector3(4.7, 27.0, 0), 9.0))
	var pk := ArtKit.new(); PalaceArt.pine(pk, 1.0); var xf := []; var pines := pk.mesh()
	for s: float in [-1.0, 1.0]:
		for i in 9:
			for j in 22:
				var x := s * (150.0 + i * 21.0); var z := 325.0 - j * 30.0
				if absf(x) < BX + 14.0 or (absf(z) < 14.0 and absf(x) > 330.0): continue
				var h := R.randf_range(8.5, 12.5); xf.push_back(Transform3D(Basis(Vector3.UP, R.randf() * TAU).scaled(Vector3(h * 0.9, h, h * 0.9)), Vector3(x, 0, z))); block(x - 0.35, 0, z - 0.35, x + 0.35, h * 0.8, z + 0.35, false, "wood")
	var mm := Gfx.multimesh(pines, xf); mm.material_override = PalaceArt.mat(false); mm.name = "Pines"; G.add_child(mm); MoonShadow.caster(mm)

func _planter(k: ArtKit, x: float, z: float, w: float, d: float) -> void:
	k.paint(PalaceArt.GRANITE, 0.0, 0.3, ArtKit.MARBLE); k.slab(x - w * 0.5, 0, z - d * 0.5, x + w * 0.5, 0.75, z + d * 0.5); k.paint(PalaceArt.GOLD, 0.9, 0.3); k.slab(x - w * 0.5 - 0.06, 0.62, z - d * 0.5 - 0.06, x + w * 0.5 + 0.06, 0.7, z + d * 0.5 + 0.06, true)
	k.paint(Color("2d4f2c"), 0.0, 0.95, ArtKit.CLOTH); k.rbox(Vector3(w - 0.3, 0.75, d - 0.3), Vector3(x, 1.05, z), 0.16, 2); block(x - w * 0.5, 0, z - d * 0.5, x + w * 0.5, 1.4, z + d * 0.5)
	var n := int(maxf(w, d) / 0.8)
	for i in n: var u := (i + 0.5) / n - 0.5; k.paint(Color("d2263a") if i % 2 else Color("f0c23c"), 0.0, 0.7); k.ball(Vector3(x + (u * (w - 0.7) if w > d else 0.0), 1.45, z + (u * (d - 0.7) if d > w else 0.0)), Vector3(0.17, 0.12, 0.17), 7, 5)

func _fountain(p: Vector2) -> void:
	var k := kit("yard2"); k.at(Vector3(p.x, 0, p.y)); k.paint(PalaceArt.MARBLE, 0.0, 0.2, ArtKit.MARBLE)
	k.lathe(PackedVector2Array([Vector2(16, 0), Vector2(16, 1.0), Vector2(15.2, 1.15), Vector2(15.0, 0.9), Vector2(15.0, 0.3)]), 48); k.lathe(PackedVector2Array([Vector2(2.4, 0), Vector2(1.6, 1.4), Vector2(1.2, 3.6), Vector2(6.0, 4.6), Vector2(6.2, 5.0), Vector2(5.6, 4.9), Vector2(1.0, 4.3), Vector2(0.8, 7.0), Vector2(2.8, 7.8), Vector2(2.9, 8.1), Vector2(0.4, 7.8)]), 32)
	k.paint(PalaceArt.GOLD, 0.92, 0.27); k.at(Vector3(0, 8.0, 0)); k.lathe(PackedVector2Array([Vector2(0.6, 0), Vector2(0.9, 0.7), Vector2(0.3, 1.5), Vector2(0.5, 2.2), Vector2(0.0, 3.4)]), 16); k.pop()
	k.paint(Color("2b6f8f"), 0.1, 0.06); k.at(Vector3(0, 0.82, 0)); k.cyl(15.0, 15.0, 0.02, 48); k.pop(); k.at(Vector3(0, 4.85, 0)); k.cyl(5.7, 5.7, 0.02, 32); k.pop()
	k.paint(Color("e4f3fb"), 0.0, 0.25, ArtKit.PLAIN, 0, 0.12)
	for i in 28:   # the jets
		var a := TAU * i / 28.0; var d := Vector3(cos(a), 0, sin(a)); var path := PackedVector3Array(); var r := PackedFloat32Array(); var big := i % 2 == 0
		for j in 9: var u := j / 8.0; path.push_back(d * lerpf(13.2 if big else 5.4, 5.6 if big else 9.5, u) + Vector3(0, (0.8 + 8.5 * 4.0 * u * (1.0 - u) * 0.62 + 4.0 * u) if big else (4.8 + 1.2 * u - 5.2 * u * u), 0)); r.push_back(0.07 + 0.09 * u)
		k.tube(path, r, 5)
	k.pop()
	for i in 12: var a := TAU * (i + 0.5) / 12.0; block(p.x + cos(a) * 13.4 - 3.0, 0, p.y + sin(a) * 13.4 - 3.0, p.x + cos(a) * 13.4 + 3.0, 1.1, p.y + sin(a) * 13.4 + 3.0)
	block(p.x - 11, 0, p.y - 11, p.x + 11, 0.82, p.y + 11); block(p.x - 1.4, 0, p.y - 1.4, p.x + 1.4, 11, p.y + 1.4)

func _statues() -> void:
	for who: String in STATUES:
		var p: Vector2 = STATUES[who]; var k := kit("yard3")
		k.paint(PalaceArt.GRANITE, 0.0, 0.25, ArtKit.MARBLE); solid(k, p.x - 10, 0, p.y - 10, p.x + 10, 0.9, p.y + 10); k.slab(p.x - 7.4, 0.9, p.y - 7.4, p.x + 7.4, PED - 0.8, p.y + 7.4); k.slab(p.x - 6.6, PED - 0.8, p.y - 6.6, p.x + 6.6, PED, p.y + 6.6); block(p.x - 7.4, 0, p.y - 7.4, p.x + 7.4, PED, p.y + 7.4)
		k.paint(PalaceArt.GOLD, 0.92, 0.27, ArtKit.WORN)
		for q: Array in [[7.9, 0.9, 1.5], [7.8, PED - 1.2, PED - 0.75]]: k.slab(p.x - q[0], q[1], p.y - q[0], p.x + q[0], q[2], p.y + q[0], true)
		k.at(Vector3(p.x, 4.2, p.y + 7.5)); k.extrude(PalaceArt.star(1.9), 0.4, 0.1, 1); k.pop()
		for s: float in [-1.0, 1.0]:   # a branch of gilded leaves on either side of the star
			for i in 9: var a := 0.2 + i * 0.27; var c := Vector3(p.x + s * sin(a) * 3.3, 4.2 - cos(a) * 2.6, p.y + 7.55); k.at(c, Vector3(0, 0, s * (a + 0.5))); k.ball(Vector3.ZERO, Vector3(0.2, 0.55, 0.1), 7, 5); k.pop()
		for i in 12: var u := (i + 0.5) / 12.0 - 0.5; k.paint([Color("d2263a"), Color("f0c23c"), Color("f2f0ea")][i % 3], 0.0, 0.7); k.ball(Vector3(p.x + u * 13.0, 1.15, p.y + 8.9), Vector3(0.5, 0.32, 0.5), 8, 6)
		var s := MeshInstance3D.new(); s.mesh = LeaderArt.statue(who); s.material_override = LeaderArt.bronze(); s.transform = Transform3D(Basis(Vector3.UP, PI).scaled(Vector3.ONE * STATUE_K), Vector3(p.x, PED, p.y)); s.name = "Statue_" + who; G.add_child(s); MoonShadow.caster(s)
		block(p.x - 3.6, PED, p.y - 2.6, p.x + 3.6, PED + 22.0, p.y + 2.6, false, "metal")

# ---------------- the great block ----------------
const FRONT_DOORS := [[0.0, 12.0, 18.0], [-26.0, 6.0, 14.0], [26.0, 6.0, 14.0]]
func _front() -> void:
	var k := kit("block"); var A := PalaceArt
	# what it stands on, the stair up from the square
	block(-BX, 0, BN, BX, F1, TERRACE, true); k.paint(A.GRANITE, 0.0, 0.5, A.BLOCKS); k.slab(-BX - 1.0, 0, BN - 1.0, BX + 1.0, F1 - 0.5, BS); k.slab(-BX, 0, BS, BX, F1 - 0.4, TERRACE)
	k.paint(A.MARBLE, 0.0, 0.2, A.TILES); k.slab(-BX, F1 - 0.4, BS, BX, F1, TERRACE)
	stair(k, -40, 40, TERRACE + STEPS * STEP_D, 0.0, TERRACE - 0.5, 5.0)
	for s: float in [-1.0, 1.0]:
		k.paint(A.GRANITE, 0.0, 0.3, ArtKit.MARBLE); solid(k, s * 42.0 - 2.0, 0, TERRACE, s * 42.0 + 2.0, F1 + 1.0, TERRACE + STEPS * STEP_D + 1.0)
		k.paint(A.GOLD, 0.92, 0.27, ArtKit.WORN); k.at(Vector3(s * 42.0, F1 + 1.0, TERRACE + STEPS * STEP_D - 2.0)); k.lathe(PackedVector2Array([Vector2(1.5, 0), Vector2(1.2, 0.5), Vector2(0.5, 1.0), Vector2(0.6, 1.6), Vector2(1.7, 2.6), Vector2(1.9, 3.0), Vector2(1.5, 2.9)]), 20); k.paint(Color("ffb347"), 0.0, 0.5, ArtKit.PLAIN, 1, 0.9); k.ball(Vector3(0, 3.4, 0), Vector3(0.9, 1.4, 0.9), 10, 8); k.pop()
		_rail(k, s * 44.0, s * BX, TERRACE - 0.6)
	# the portico: columns 44 m high, what they carry, the star over the middle door
	var ck := ArtKit.new(); A.column(ck, 44.0, 2.0); var cm := ck.mesh(); var xf := []
	for i in 20:
		var x := -123.5 + i * 13.0
		xf.push_back(Transform3D(Basis.IDENTITY, Vector3(x, F1, 75.0))); block(x - 2.6, 0, 72.4, x + 2.6, 50, 77.6)
	var mm := Gfx.multimesh(cm, xf); mm.material_override = A.mat(false); mm.name = "Portico"; G.add_child(mm)
	k.paint(A.MARBLE, 0.0, 0.3, ArtKit.MARBLE); k.slab(-BX, 50, BS - 2, BX, 55, 79, true); block(-BX, 50, BS - 2, BX, 56, 79); k.paint(A.GOLD, 0.92, 0.27); k.slab(-BX - 0.8, 55, BS - 2, BX + 0.8, 56.2, 80, true); k.slab(-BX - 0.3, 51.6, BS, BX + 0.3, 52.2, 79.3, true)
	for i in 41: k.at(Vector3(-124.0 + i * 6.2, 53.4, 79.1)); k.gem(0.8, 0.8, 0.8, 4); k.pop()
	k.at(Vector3(0, 56.2, 77.5)); k.paint(A.MARBLE, 0.0, 0.3, ArtKit.MARBLE); k.extrude(PackedVector2Array([Vector2(-46, 0), Vector2(46, 0), Vector2(0, 19)]), 3.0, 0.2, 1); k.paint(A.GOLD, 0.92, 0.27)
	for s: float in [-1.0, 1.0]: k.at(Vector3(s * 23.0, 9.7, 0.6), Vector3(0, 0, -s * atan2(19.0, 46.0))); k.rbox(Vector3(51.0, 1.2, 3.6), Vector3.ZERO, 0.2); k.pop()
	k.at(Vector3(0, 7.2, 1.7)); k.extrude(A.star(5.2), 1.0, 0.2, 2); k.paint(A.RED, 0.2, 0.2, ArtKit.PLAIN, 2, 0.55); k.at(Vector3(0, 0, 0.5)); k.extrude(A.star(3.6), 0.6, 0.15, 1); k.pop(); k.pop(); k.pop()
	# its walls, storeys of tall windows between gilded ribs; the cornice
	k.paint(Color("c4b8a2"), 0.0, 0.5, A.WINDOWS); wall(k, true, BS - 5.0, 5.0, -BX, BX, F1, 80.0, FRONT_DOORS)
	for d: Array in FRONT_DOORS: frame(k, true, BS - 5.0, 5.0, F1, d)
	k.paint(Color("c4b8a2"), 0.0, 0.5, A.WINDOWS); wall(k, true, BN, 4.0, -BX, BX, F1, 80.0); wall(k, false, -BX, 4.0, BN, BS, F1, 80.0); wall(k, false, BX - 4.0, 4.0, BN, BS, F1, 80.0)
	k.paint(Color("b9b0a2"), 0.0, 0.8, A.BLOCKS); k.slab(-BX, 80, BN, BX, 81, BS)
	k.paint(A.GOLD, 0.92, 0.27); k.slab(-BX - 1.5, 80, BS - 0.5, BX + 1.5, 82.4, BS + 1.5, true); k.slab(-BX - 1.5, 80, BN - 1.5, BX + 1.5, 82.4, BN + 0.5, true)
	for s: float in [-1.0, 1.0]: k.slab(s * BX - 1.5, 80, BN, s * BX + 1.5, 82.4, BS, true)
	for i in 14:
		var x := -BX + 1.0 + i * (BX * 2.0 - 2.0) / 13.0
		if absf(x) > 12.0: k.slab(x - 0.9, F1, BS - 0.2, x + 0.9, 80, BS + 0.9)
	for i in 8: var x := -112.0 + i * 32.0; k.at(Vector3(x, 82.4, BS)); k.lathe(PackedVector2Array([Vector2(1.4, 0), Vector2(0.7, 1.6), Vector2(1.9, 4.0), Vector2(1.2, 6.4), Vector2(0.1, 9.0)]), 14); k.pop()
	for i in 4:   # red banners down the front
		var x: float = [-91.0, -52.0, 52.0, 91.0][i]; k.paint(A.RED, 0.0, 0.8, A.VELVET); k.slab(x - 4.5, 16, BS + 1.0, x + 4.5, 46, BS + 1.3, true); k.paint(A.GOLD, 0.9, 0.3); k.slab(x - 4.8, 15.4, BS + 0.9, x + 4.8, 16.1, BS + 1.4, true); k.at(Vector3(x, 34, BS + 1.4)); k.extrude(A.star(2.6), 0.2, 0.05, 1); k.pop()

## a marble rail along x with its balusters
func _rail(k: ArtKit, x0: float, x1: float, z: float) -> void:
	var a := minf(x0, x1); var b := maxf(x0, x1); k.paint(PalaceArt.MARBLE, 0.0, 0.25, ArtKit.MARBLE); k.slab(a, F1, z - 0.35, b, F1 + 0.18, z + 0.35); k.slab(a, F1 + 0.95, z - 0.4, b, F1 + 1.2, z + 0.4, true); block(a, 0, z - 0.4, b, F1 + 1.2, z + 0.4)
	var n := int((b - a) / 0.9)
	for i in n: k.at(Vector3(a + (i + 0.5) * (b - a) / n, F1 + 0.18, z)); k.lathe(PackedVector2Array([Vector2(0.12, 0), Vector2(0.2, 0.25), Vector2(0.08, 0.5), Vector2(0.14, 0.77)]), 6); k.pop()

## a room's floor and ceiling (its beams gilded, coffers between), in the halls' light
func _room(k: ArtKit, x0: float, z0: float, x1: float, z1: float, y: float, top: float, floor_c := PalaceArt.MARBLE) -> void:
	k.paint(floor_c, 0.0, 0.12, PalaceArt.TILES); k.quad(Vector3(x0, y + 0.01, z1), Vector3(x1, y + 0.01, z1), Vector3(x1, y + 0.01, z0), Vector3(x0, y + 0.01, z0), Vector3.UP)
	k.paint(Color("7a1a22"), 0.0, 0.7); k.quad(Vector3(x0, top, z0), Vector3(x1, top, z0), Vector3(x1, top, z1), Vector3(x0, top, z1), Vector3.DOWN); block(x0, top, z0, x1, top + 1.0, z1, true)
	k.paint(PalaceArt.GOLD, 0.85, 0.33, ArtKit.WORN); var nx := maxi(2, roundi((x1 - x0) / 9.0)); var nz := maxi(2, roundi((z1 - z0) / 9.0)); var h := (top - y) * 0.022
	for i in nx + 1: var x := lerpf(x0, x1, float(i) / nx); k.slab(x - 0.35, top - h, z0, x + 0.35, top, z1, true)
	for i in nz + 1: var z := lerpf(z0, z1, float(i) / nz); k.slab(x0, top - h, z - 0.35, x1, top, z + 0.35, true)
	for i in nx: for j in nz: k.at(Vector3(lerpf(x0, x1, (i + 0.5) / nx), top - 0.12, lerpf(z0, z1, (j + 0.5) / nz)), Vector3(PI * 0.5, 0, 0)); k.extrude(PalaceArt.star(1.5), 0.2, 0.0, 1); k.pop()
	k.paint(PalaceArt.GOLD, 0.92, 0.28)   # (the skirting and the cornice are the walls' own: _trim)
func _trim(k: ArtKit, x0: float, z0: float, x1: float, z1: float, top: float) -> void:
	k.paint(PalaceArt.GOLD, 0.92, 0.28)
	for q: Array in [[top - 3.2, 0.5, 0.7], [top - 2.0, 0.9, 2.0]]:
		var a: float = q[1]; k.slab(x0, q[0], z0, x1, q[0] + q[2], z0 + a, true); k.slab(x0, q[0], z1 - a, x1, q[0] + q[2], z1, true); k.slab(x0, q[0], z0, x0 + a, q[0] + q[2], z1, true); k.slab(x1 - a, q[0], z0, x1, q[0] + q[2], z1, true)
## gilded panels along a wall that faces dir along x (s: which way it faces) from z0 to z1
func _panels(k: ArtKit, x: float, s: float, z0: float, z1: float, y0: float, y1: float, w: float, skip := []) -> void:
	var n := maxi(1, roundi((z1 - z0) / w)); k.paint(PalaceArt.GOLD, 0.92, 0.28, ArtKit.WORN)
	for i in n + 1:
		var z := lerpf(z0, z1, float(i) / n)
		if skip.any(func(q: Array) -> bool: return absf(z - float(q[0])) < float(q[1])): continue
		k.slab(minf(x, x + s * 0.5), y0, z - 0.55, maxf(x, x + s * 0.5), y1, z + 0.55, true); k.slab(minf(x, x + s * 0.8), y0, z - 0.8, maxf(x, x + s * 0.8), y0 + 1.6, z + 0.8, true); k.slab(minf(x, x + s * 0.8), y1 - 2.2, z - 0.8, maxf(x, x + s * 0.8), y1, z + 0.8, true)
	k.paint(PalaceArt.GRANITE, 0.0, 0.2, ArtKit.MARBLE)
	for i in n:
		var a := lerpf(z0, z1, float(i) / n) + 0.6; var b := lerpf(z0, z1, float(i + 1) / n) - 0.6
		if skip.any(func(q: Array) -> bool: return a < float(q[0]) + float(q[1]) and b > float(q[0]) - float(q[1])): continue
		k.slab(minf(x, x + s * 0.18), y0, a, maxf(x, x + s * 0.18), y0 + 2.4, b, true)
func _light(p: Vector3, size: float, top: float) -> void:
	var k := kit("in_lamps"); k.at(p); PalaceArt.chandelier(k, size, top - p.y); k.pop(); world.lamps.push_back({"x": p.x, "y": p.y - 3.0, "z": p.z})
## a hanging of red velvet with a gilded star, on a wall's face or between columns; yaw 0: facing +z
func _hanging(k: ArtKit, p: Vector3, w: float, h: float, yaw: float) -> void:
	k.at(p, Vector3(0, yaw, 0)); k.paint(PalaceArt.RED, 0.0, 0.85, PalaceArt.VELVET if absf(sin(yaw)) < 0.5 else PalaceArt.VELVET); k.slab(-w * 0.5, 0, 0, w * 0.5, h, 0.2, true); k.paint(PalaceArt.GOLD, 0.92, 0.28); k.slab(-w * 0.5 - 0.2, h, -0.1, w * 0.5 + 0.2, h + 0.4, 0.4, true); k.slab(-w * 0.5, -0.4, 0, w * 0.5, 0.1, 0.25, true); k.at(Vector3(0, h * 0.62, 0.25)); k.extrude(PalaceArt.star(w * 0.32), 0.16, 0.04, 1); k.pop(); k.pop()

func _halls() -> void:
	var A := PalaceArt; var k := kit("in_hall")
	_room(k, -42, -40, 42, 50, F1, 46.0); _trim(k, -42, -40, 42, 50, 46.0)
	k.paint(Color("d9cdb6"), 0.0, 0.35, ArtKit.MARBLE); wall(k, true, 50.0, 5.0, -48, 48, F1, 46.0, FRONT_DOORS)
	for s: float in [-1.0, 1.0]: wall(k, false, 42.0 if s > 0.0 else -48.0, 6.0, -40, 50, F1, 46.0, [[5.0, 8.0, 15.0]])
	wall(k, true, -46.0, 6.0, -48, 48, F1, 46.0, [[0.0, 40.0, 40.0]])
	for d: Array in FRONT_DOORS: frame(k, true, 50.0, 0.0, F1, d)
	for s: float in [-1.0, 1.0]: frame(k, false, 42.0 if s > 0.0 else -48.0, 6.0, F1, [5.0, 8.0, 15.0])
	frame(k, true, -46.0, 6.0, F1, [0.0, 40.0, 40.0])
	runner(k, -6, -47, 6, 60, F1 + 0.01); runner(k, 7, 2, 41, 8, F1 + 0.01); runner(k, -41, 2, -7, 8, F1 + 0.01)
	var ck := ArtKit.new(); A.column(ck, 40.0, 1.6, Color("7d1f28")); var xf := []
	for s: float in [-1.0, 1.0]:
		for i in 6: var z := 42.0 - i * 15.0; xf.push_back(Transform3D(Basis.IDENTITY, Vector3(s * 26.0, F1, z))); block(s * 26.0 - 2.2, 0, z - 2.2, s * 26.0 + 2.2, 46, z + 2.2)
		for i in 4: _hanging(k, Vector3(s * 41.8, F1 + 8, [35.0, 20.0, -12.0, -28.0][i]), 7.0, 24.0, -s * PI * 0.5)
		_panels(k, s * 42.0, -s, -40, 50, F1, 42.6, 7.5, [[5.0, 5.2]])
		for i in 2: _bust(k, Vector3(s * 34.0, F1, [28.0, -20.0][i]))
	var mm := Gfx.multimesh(ck.mesh(), xf); mm.material_override = A.mat(true); mm.name = "HallColumns"; G.add_child(mm)
	for z: float in [30.0, 5.0, -20.0]: _light(Vector3(0, F1 + 20.0, z), 6.0, 46.0)
	# the grand stair up to the throne hall
	stair(k, -20, 20, -47.0, F1, -72.0, 6.0); k.paint(Color("d9cdb6"), 0.0, 0.35, ArtKit.MARBLE)
	for s: float in [-1.0, 1.0]: wall(k, false, 20.0 if s > 0.0 else -26.0, 6.0, -74, -46, F1, 46.0)
	k.paint(Color("7a1a22"), 0.0, 0.7); k.slab(-20, 46, -74, 20, 47, -40, true); block(-20, 46, -74, 20, 47, -40, true); k.paint(A.MARBLE, 0.0, 0.12, A.TILES); k.slab(-20, F1 - 0.2, -47, 20, F1 + 0.01, -40); k.slab(-20, F2 - 0.2, -74, 20, F2 + 0.01, -68)

## a golden urn of flowers on a plinth: something to stand behind
func _bust(k: ArtKit, p: Vector3) -> void:
	k.at(p); k.paint(PalaceArt.GRANITE, 0.0, 0.2, ArtKit.MARBLE); k.slab(-1.3, 0, -1.3, 1.3, 1.3, 1.3); k.paint(PalaceArt.GOLD, 0.92, 0.26, ArtKit.WORN); k.slab(-1.4, 1.1, -1.4, 1.4, 1.35, 1.4, true); k.at(Vector3(0, 1.35, 0)); k.lathe(PackedVector2Array([Vector2(0.7, 0), Vector2(0.35, 0.3), Vector2(0.9, 0.9), Vector2(1.05, 1.5), Vector2(0.7, 1.9), Vector2(0.95, 2.2), Vector2(0.8, 2.15)]), 24)
	for i in 26: var a := i * 2.4; var r := 0.16 * sqrt(float(i)); k.paint([Color("c81e3a"), Color("f4ede0"), Color("e06a8a")][i % 3], 0.0, 0.7); k.ball(Vector3(cos(a) * r, 2.5 + 0.5 * (1.0 - r), sin(a) * r), Vector3.ONE * 0.2, 7, 5)
	k.pop(); k.pop(); block(p.x - 1.3, 0, p.z - 1.3, p.x + 1.3, p.y + 3.4, p.z + 1.3)

# ---------------- west: the banquet hall. east: the war room. north of each a gallery round to the throne hall ----------------
func _wings() -> void:
	var A := PalaceArt
	for s: float in [-1.0, 1.0]:
		var k := kit("in_west" if s < 0.0 else "in_east"); var X := func(a: float, b: float) -> Vector2: return Vector2(minf(s * a, s * b), maxf(s * a, s * b))
		var r: Vector2 = X.call(48.0, 125.0); var wallc := Color("2e4a3c") if s < 0.0 else Color("39404a")
		_room(k, r.x, -60, r.y, 50, F1, 26.0, A.MARBLE if s < 0.0 else Color("8d8f93")); _trim(k, r.x, -60, r.y, 50, 26.0); k.paint(wallc, 0.0, 0.4, ArtKit.MARBLE)
		wall(k, true, 50.0, 5.0, r.x, r.y, F1, 26.0); wall(k, false, 125.0 if s > 0.0 else -126.0, 1.0, -130, 55, F1, 40.0)
		wall(k, true, -64.0, 4.0, r.x - (6.0 if s > 0.0 else 0.0), r.y + (6.0 if s < 0.0 else 0.0), F1, 26.0, [[s * 85.0, 30.0, 22.0]]); frame(k, true, -64.0, 4.0, F1, [s * 85.0, 30.0, 22.0])
		var c: Vector2 = X.call(70.0, 100.0); stair(k, c.x, c.y, -64.0, F1, -90.0); k.paint(wallc, 0.0, 0.4, ArtKit.MARBLE)
		for q: Array in [[66.0, 70.0], [100.0, 104.0]]: var v: Vector2 = X.call(q[0], q[1]); wall(k, false, v.x, 4.0, -90, -64, F1, 34.0)
		k.paint(Color("7a1a22"), 0.0, 0.7); k.slab(c.x, 32, -90, c.y, 33, -64, true); block(c.x, 32, -90, c.y, 33, -64, true); k.paint(A.MARBLE, 0.0, 0.12, A.TILES); k.slab(c.x, F2 - 0.2, -90, c.y, F2 + 0.01, -85)
		var g: Vector2 = X.call(54.0, 125.0); block(g.x, 0, -130, g.y, F2, -90, true); _room(k, g.x, -130, g.y, -90, F2, 34.0); _trim(k, g.x, -130, g.y, -90, 34.0); k.paint(wallc, 0.0, 0.4, ArtKit.MARBLE)
		wall(k, true, -90.0, 4.0, g.x, g.y, F2, 34.0, [[s * 85.0, 30.0, 28.0]]); wall(k, true, -134.0, 4.0, g.x, g.y, F2, 34.0); frame(k, true, -90.0, 4.0, F2, [s * 85.0, 30.0, 28.0])
		for i in 5: var x := s * (62.0 + i * 13.0); _hanging(k, Vector3(x, F2 + 4, -129.8), 5.0, 14.0, 0.0)
		for i in 4: _bust(k, Vector3(s * (66.0 + i * 13.0), F2, -122.0))
		for i in 2: _light(Vector3(s * (72.0 + i * 32.0), F2 + 13.0, -110), 3.2, 34.0)
		for i in 3: _light(Vector3(s * 86.0, F1 + 12.0, 32.0 - i * 34.0), 3.8, 26.0)
		_panels(k, s * 125.0, -s, -60, 50, F1, 22.8, 10.0); _panels(k, s * 48.0, s, -60, 50, F1, 22.8, 10.0, [[5.0, 5.2]])
		for i in 5: _hanging(k, Vector3(s * 124.8, F1 + 3, 38.0 - i * 20.0), 6.0, 13.0, -s * PI * 0.5)
		if s < 0.0: _banquet(k)
		else: _war_room(k)

func _banquet(k: ArtKit) -> void:
	var A := PalaceArt
	for i in 3:
		var x := -68.0 - i * 18.0; k.paint(Color("f3efe6"), 0.0, 0.7, ArtKit.CLOTH); k.slab(x - 1.6, F1 + 0.1, -46, x + 1.6, F1 + 1.0, -8); k.slab(x - 1.6, F1 + 0.1, 16, x + 1.6, F1 + 1.0, 42); k.paint(A.RED, 0.0, 0.8, A.CARPET); k.slab(x - 0.5, F1 + 1.0, -46.1, x + 0.5, F1 + 1.02, -7.9, true); k.slab(x - 0.5, F1 + 1.0, 15.9, x + 0.5, F1 + 1.02, 42.1, true)
		block(x - 1.6, 0, -46, x + 1.6, F1 + 1.0, -8, false, "wood"); block(x - 1.6, 0, 16, x + 1.6, F1 + 1.0, 42, false, "wood")
		for j in 24:
			var z := -44.5 + j * 2.4 if j < 15 else 17.5 + (j - 15) * 2.7
			for s: float in [-1.0, 1.0]:
				k.at(Vector3(x + s * 1.15, F1 + 1.02, z)); k.paint(Color("f7f7f4"), 0.0, 0.1); k.cyl(0.17, 0.24, 0.03, 14); k.paint(Color(["c9502c", "8a4a22", "3f7a34"][(i + j) % 3]), 0.0, 0.5); k.ball(Vector3(0, 0.05, 0), Vector3(0.13, 0.06, 0.13), 8, 5); k.pop()
				k.at(Vector3(x + s * 2.35, F1, z), Vector3(0, s * PI * 0.5, 0)); k.paint(A.GOLD, 0.85, 0.3); for a: float in [-0.24, 0.24]: for b: float in [-0.22, 0.22]: k.slab(a - 0.03, 0, b - 0.03, a + 0.03, 0.46, b + 0.03)
				k.paint(A.RED, 0.0, 0.8, ArtKit.CLOTH); k.rbox(Vector3(0.58, 0.12, 0.54), Vector3(0, 0.5, 0), 0.04); k.rbox(Vector3(0.56, 0.75, 0.1), Vector3(0, 0.95, 0.26), 0.04); k.pop()
			if j % 3 == 1: k.at(Vector3(x, F1 + 1.02, z)); k.paint(A.GOLD, 0.92, 0.26); k.cyl(0.14, 0.04, 0.1, 10); k.cyl(0.03, 0.03, 0.55, 6); k.paint(Color("fff0cf"), 0.0, 0.5, ArtKit.PLAIN, 1, 1.0); k.ball(Vector3(0, 0.62, 0), Vector3(0.05, 0.09, 0.05), 6, 5); k.pop()

func _war_room(k: ArtKit) -> void:
	var A := PalaceArt
	# the great table, all of Korea on it in relief (Korea's own ground), red arrows and pins over it; desks and screens along the east wall
	k.paint(Color("2a2119"), 0.0, 0.35, ArtKit.WOOD); k.slab(78, F1, -18, 96, F1 + 1.0, 10); block(78, 0, -18, 96, F1 + 1.05, 10, false, "wood"); k.paint(A.GOLD, 0.9, 0.3); k.slab(77.8, F1 + 0.9, -18.2, 96.2, F1 + 0.98, 10.2, true)
	k.paint(Color("1f5f86"), 0.1, 0.2, ArtKit.PLAIN, 0, 0.05); k.slab(78.3, F1 + 1.0, -17.7, 95.7, F1 + 1.05, 9.7)
	Korea.survey()
	const M := 0.054; const N := 4   # (the table's metres to one of the map's, and how many of its cells to a block)
	for j in range(0, Korea.NZ, N):
		var from := -1; var was := 0
		for i in range(0, Korea.NX + N, N):
			var l := 0 if i >= Korea.NX else mini(3, ceili(Korea.level(Korea.X0 + i + 1.5, Korea.Z0 + j + 1.5) / 3.0))
			if l == was: continue
			if was > 0: k.paint([Color("7f9a4c"), Color("94894a"), Color("8a6238")][was - 1], 0.0, 0.85); k.slab(87.0 + (from - Korea.NX * 0.5) * M, F1 + 1.0, -4.0 + (j - Korea.NZ * 0.5) * M, 87.0 + (i - Korea.NX * 0.5) * M, F1 + 1.05 + was * 0.09, -4.0 + (j + N - Korea.NZ * 0.5) * M)
			from = i; was = l
	for i in 9:
		var p := Vector2(87.0 + R.randf_range(-3.5, 3.5), -4.0 + R.randf_range(-7.0, 8.0)); var red := p.y < -3.0; k.paint(Color("ff3a2a") if red else Color("3a7bff"), 0.0, 0.4, ArtKit.PLAIN, 0, 0.25); k.at(Vector3(p.x, F1 + 1.3, p.y)); k.cyl(0.02, 0.02, 0.7, 5); k.at(Vector3(0.2, 0.6, 0)); k.rbox(Vector3(0.4, 0.24, 0.03)); k.pop(); k.pop()
	for i in 8:
		var z := -48.0 + i * 12.0; k.paint(Color("23272c"), 0.5, 0.4); k.slab(119.5, F1, z - 4, 122.5, F1 + 0.95, z + 4); block(119.5, 0, z - 4, 122.5, F1 + 1.9, z + 4, false, "metal")
		for j in 3: var c := z - 2.6 + j * 2.6; k.paint(Color("14171b"), 0.4, 0.35); k.slab(121.2, F1 + 1.0, c - 1.1, 121.5, F1 + 2.3, c + 1.1, true); k.paint([Color("35c878"), Color("4aa0ff"), Color("ff5a3a")][(i + j) % 3], 0.0, 0.3, ArtKit.PLAIN, 0, 0.22); k.slab(121.12, F1 + 1.1, c - 1.0, 121.2, F1 + 2.2, c + 1.0, true)
	for i in 6: var p := Vector2(60.0 + (i % 2) * 46.0, -40.0 + (i / 2) * 36.0); k.paint(Color("4a5238"), 0.2, 0.7); k.slab(p.x - 1.4, F1, p.y - 1.0, p.x + 1.4, F1 + 1.3, p.y + 1.0); k.paint(Color("2f3524"), 0.3, 0.7); k.slab(p.x - 1.45, F1 + 0.6, p.y - 1.05, p.x + 1.45, F1 + 0.7, p.y + 1.05, true); block(p.x - 1.4, 0, p.y - 1.0, p.x + 1.4, F1 + 1.3, p.y + 1.0, false, "metal")

# ---------------- the throne hall, the lift behind it ----------------
func _throne() -> void:
	var A := PalaceArt; var k := kit("in_throne"); var wallc := Color("e2d7c0")
	block(-54, 0, -204, 54, F2, -70, true); _room(k, -50, -150, 50, -74, F2, 72.0, Color("f2ece0")); _trim(k, -50, -150, 50, -74, 72.0); k.paint(wallc, 0.0, 0.3, ArtKit.MARBLE)
	wall(k, true, -74.0, 4.0, -54, 54, F2, 72.0, [[0.0, 40.0, 40.0]]); frame(k, true, -74.0, 4.0, F2, [0.0, 40.0, 40.0]); k.paint(wallc, 0.0, 0.3, ArtKit.MARBLE)
	for s: float in [-1.0, 1.0]: wall(k, false, 50.0 if s > 0.0 else -54.0, 4.0, -154, -74, F2, 72.0, [[-110.0, 8.0, 21.0]])
	wall(k, true, -154.0, 4.0, -54, 54, F2, 72.0, [[-20.0, 6.0, 19.0], [20.0, 6.0, 19.0]])
	for s: float in [-1.0, 1.0]: frame(k, false, 50.0 if s > 0.0 else -54.0, 4.0, F2, [-110.0, 8.0, 21.0]); frame(k, true, -154.0, 4.0, F2, [s * 20.0, 6.0, 19.0])
	runner(k, -6, -131, 6, -68, F2 + 0.01); runner(k, 7, -113, 53, -107, F2 + 0.01); runner(k, -53, -113, -7, -107, F2 + 0.01)
	var ck := ArtKit.new(); A.column(ck, 60.0, 2.1, Color("efe6d6")); var xf := []
	for s: float in [-1.0, 1.0]:
		for i in 5: var z := -84.0 - i * 13.5; xf.push_back(Transform3D(Basis.IDENTITY, Vector3(s * 32.0, F2, z))); block(s * 32.0 - 2.8, 0, z - 2.8, s * 32.0 + 2.8, 72, z + 2.8)
		for i in 4: _hanging(k, Vector3(s * 49.8, F2 + 14, [-84.0, -97.0, -124.0, -138.0][i]), 7.5, 38.0, -s * PI * 0.5)
		_panels(k, s * 50.0, -s, -150, -74, F2, 68.6, 7.6, [[-110.0, 5.2]])
		for i in 2: _bust(k, Vector3(s * [17.0, 44.0][i], F2, [-124.0, -92.0][i]))
		for i in 3: _brazier(k, Vector3(s * 10.5, F2, -84.0 - i * 13.5))
	var mm := Gfx.multimesh(ck.mesh(), xf); mm.material_override = A.mat(true); mm.name = "ThroneColumns"; G.add_child(mm)
	for z: float in [-88.0, -112.0, -136.0]: _light(Vector3(0, F2 + 32.0, z), 7.5, 72.0)
	world.lamps.push_back({"x": 0.0, "y": F2 + 8.0, "z": -132.0})
	# the dais, five steps; the throne; the mural over it
	for i in 5:
		var m := 15.0 - i * 0.9; k.paint(A.MARBLE if i % 2 == 0 else A.GRANITE, 0.0, 0.15, ArtKit.MARBLE); k.slab(-m, F2, -150, m, F2 + (i + 1) * 0.3, -131.0 - i * 0.9); block(-m, 0, -150, m, F2 + (i + 1) * 0.3, -131.0 - i * 0.9, true); k.paint(A.GOLD, 0.92, 0.26); k.slab(-m, F2 + (i + 1) * 0.3 - 0.07, -131.05 - i * 0.9, m, F2 + (i + 1) * 0.3 + 0.01, -130.97 - i * 0.9, true)
	k.paint(A.RED, 0.0, 0.92, A.CARPET); k.slab(-6, F2 + 1.5, -149, 6, F2 + 1.53, -134.8); k.at(THRONE + Vector3(0, 0.02, -2.0)); A.throne(k); k.pop(); block(-1.3, 0, THRONE.z - 3.1, 1.3, F2 + 5.6, THRONE.z - 1.2)
	k.at(Vector3(0, F2 + 8.0, -149.6)); A.mural(k, 44.0, 38.0); k.pop()
	for s: float in [-1.0, 1.0]: PalaceArt.flag(G, Vector3(s * 9.0, F2 + 6.2, -146.0), 4.4); k.paint(A.GOLD, 0.92, 0.26); k.at(Vector3(s * 9.0 - 2.3, F2 + 1.5, -146.0)); k.cyl(0.4, 0.3, 0.3, 12); k.cyl(0.06, 0.05, 6.2, 8); k.gem(0.2, 0.5, 0.1, 4); k.pop()
	# the room of the lift: dark marble, four gilded pillars round the shaft
	k = kit("in_lift"); _room(k, -26, -200, 26, -154, F2, 40.0, Color("d8cdb8")); k.paint(Color("402026"), 0.0, 0.2, ArtKit.MARBLE); wall(k, true, -204.0, 4.0, -30, 30, F2, 40.0)
	for s: float in [-1.0, 1.0]: k.paint(Color("402026"), 0.0, 0.2, ArtKit.MARBLE); wall(k, false, 26.0 if s > 0.0 else -30.0, 4.0, -204, -154, F2, 40.0); _hanging(k, Vector3(s * 25.8, F2 + 5, -178), 9.0, 18.0, -s * PI * 0.5); _hanging(k, Vector3(s * 14.0, F2 + 5, -199.8), 8.0, 18.0, 0.0)
	world.lamps.push_back({"x": 0.0, "y": F2 + 9.0, "z": -168.0}); world.lamps.push_back({"x": 0.0, "y": F2 + 9.0, "z": -188.0})
	k.paint(A.GOLD, 0.92, 0.24)
	for x: float in [-1.0, 1.0]: for z: float in [-1.0, 1.0]: k.at(Vector3(LIFT.x + x * 3.4, F2, LIFT.y + z * 3.4)); k.cyl(0.3, 0.3, 28.0, 12); k.pop(); block(LIFT.x + x * 3.4 - 0.3, 0, LIFT.y + z * 3.4 - 0.3, LIFT.x + x * 3.4 + 0.3, 40, LIFT.y + z * 3.4 + 0.3, false, "metal")
	k.at(Vector3(LIFT.x, F2 + 0.02, LIFT.y)); k.torus(3.6, 0.1, 40, 6); k.pop()

func _brazier(k: ArtKit, p: Vector3) -> void:
	k.at(p); k.paint(PalaceArt.GOLD, 0.92, 0.26, ArtKit.WORN); k.lathe(PackedVector2Array([Vector2(0.6, 0), Vector2(0.5, 0.15), Vector2(0.12, 0.4), Vector2(0.1, 1.5), Vector2(0.55, 1.9), Vector2(0.65, 2.1), Vector2(0.5, 2.05)]), 16); k.paint(Color("ffb347"), 0.0, 0.5, ArtKit.PLAIN, 1, 0.9); k.ball(Vector3(0, 2.3, 0), Vector3(0.32, 0.55, 0.32), 8, 7); k.pop(); block(p.x - 0.4, 0, p.z - 0.4, p.x + 0.4, p.y + 2.2, p.z + 0.4, false, "metal")

# ---------------- the tower ----------------
const TIERS := [[48.0, 81.0, 200.0], [40.0, 200.0, 330.0], [33.0, 330.0, 450.0], [27.0, 450.0, 553.0]]
func _tower() -> void:
	var A := PalaceArt; var k := kit("tower"); var c := LIFT
	for i in TIERS.size():
		var q: Array = TIERS[i]; var h: float = q[0]; k.paint(Color("c9bda8"), 0.0, 0.5, A.WINDOWS)
		for s: float in [-1.0, 1.0]:   # (hollow: the lift's shaft goes up through it)
			k.quad(Vector3(c.x - h, q[1], c.y + s * h), Vector3(c.x + h, q[1], c.y + s * h), Vector3(c.x + h, q[2], c.y + s * h), Vector3(c.x - h, q[2], c.y + s * h), Vector3(0, 0, s)); k.quad(Vector3(c.x + s * h, q[1], c.y - h), Vector3(c.x + s * h, q[1], c.y + h), Vector3(c.x + s * h, q[2], c.y + h), Vector3(c.x + s * h, q[2], c.y - h), Vector3(s, 0, 0))
		k.paint(Color("b9b0a2"), 0.0, 0.8, A.BLOCKS)
		for s: float in [-1.0, 1.0]: k.slab(minf(c.x + s * 4.0, c.x + s * h), q[2] - 1.0, c.y - h, maxf(c.x + s * 4.0, c.x + s * h), q[2], c.y + h, true); k.slab(c.x - 4, q[2] - 1.0, minf(c.y + s * 4.0, c.y + s * h), c.x + 4, q[2], maxf(c.y + s * 4.0, c.y + s * h), true)
		k.paint(A.GOLD, 0.92, 0.27)
		for s: float in [-1.0, 1.0]:
			k.slab(c.x - h - 1.4, q[2] - 2.5, c.y + s * h - 1.4, c.x + h + 1.4, q[2] + 1.5, c.y + s * h + 1.4, true); k.slab(c.x + s * h - 1.4, q[2] - 2.5, c.y - h, c.x + s * h + 1.4, q[2] + 1.5, c.y + h, true)
			for z: float in [-1.0, 1.0]: k.slab(c.x + s * h - 1.6, q[1], c.y + z * h - 1.6, c.x + s * h + 1.6, q[2], c.y + z * h + 1.6); k.at(Vector3(c.x + s * h, q[2] + 1.5, c.y + z * h)); k.cyl(2.2, 0.1, 13.0, 4, false, false); k.pop()
			for j in 3:
				var o := (j - 1) * h * 0.5; k.slab(c.x + o - 0.7, q[1], c.y + s * h - 0.8, c.x + o + 0.7, q[2], c.y + s * h + 0.8); k.slab(c.x + s * h - 0.8, q[1], c.y + o - 0.7, c.x + s * h + 0.8, q[2], c.y + o + 0.7)
		k.at(Vector3(c.x, q[2] - 22.0, c.y + h + 1.0)); k.extrude(A.star(h * 0.26), 1.6, 0.3, 1); k.paint(A.RED, 0.2, 0.25, ArtKit.PLAIN, 2, 0.4); k.at(Vector3(0, 0, 0.8)); k.extrude(A.star(h * 0.18), 0.8, 0.2, 1); k.pop(); k.pop()
	# over the deck: its roof, the spire, the red star whose tip is 700 m up
	k.paint(A.GOLD, 0.92, 0.27); k.at(Vector3(c.x, 576, c.y)); k.lathe(PackedVector2Array([Vector2(30, 0), Vector2(30, 2.5), Vector2(24, 4), Vector2(15, 9), Vector2(9, 20), Vector2(6, 40), Vector2(5.4, 42), Vector2(4.4, 44), Vector2(2.6, 70), Vector2(3.4, 72), Vector2(1.8, 75), Vector2(1.2, 86)]), 32); k.pop()
	k.paint(Color("7a1a22"), 0.0, 0.6); k.at(Vector3(c.x, 576, c.y)); k.slab(-28, -0.6, -28, 28, 0, 28, true); k.pop(); block(c.x - 28, 575.4, c.y - 28, c.x + 28, 578, c.y + 28, true)
	var sk := ArtKit.new(); sk.paint(Color("ff3024"), 0.1, 0.15, ArtKit.PLAIN, 2, 0.5); sk.extrude(A.star(20.0), 4.0, 1.2, 2); sk.paint(A.GOLD, 0.95, 0.22); sk.at(Vector3(0, 0, 0)); sk.extrude(A.star(21.0), 2.0, 0.2, 1); sk.pop()
	star = sk.node(A.mat(false), G, "RedStar"); star.position = Vector3(c.x, TALL - 21.0, c.y)
	# the shaft, and the rings of light that go by
	k = kit("in_shaft"); var w := 3.8
	k.paint(Color("2a1a1c"), 0.0, 0.35, A.BLOCKS)
	for s: float in [-1.0, 1.0]: k.quad(Vector3(c.x - w, 40, c.y + s * w), Vector3(c.x + w, 40, c.y + s * w), Vector3(c.x + w, F3, c.y + s * w), Vector3(c.x - w, F3, c.y + s * w), Vector3(0, 0, -s)); k.quad(Vector3(c.x + s * w, 40, c.y - w), Vector3(c.x + s * w, 40, c.y + w), Vector3(c.x + s * w, F3, c.y + w), Vector3(c.x + s * w, F3, c.y - w), Vector3(-s, 0, 0))
	for i in 34:
		var y := 48.0 + i * 15.0; var on := i % 4 == 0; k.paint(Color("ff3024") if on else Color("ffd9a0"), 0.0, 0.4, ArtKit.PLAIN, 2 if on else 1, 0.9)
		for s: float in [-1.0, 1.0]: k.slab(c.x - w, y, c.y + s * (w - 0.06) - 0.05, c.x + w, y + 0.5, c.y + s * (w - 0.06) + 0.05, true); k.slab(c.x + s * (w - 0.06) - 0.05, y, c.y - w, c.x + s * (w - 0.06) + 0.05, y + 0.5, c.y + w, true)

func _deck() -> void:
	var A := PalaceArt; var k := kit("in_deck"); var c := LIFT; var D := DECK + 1.0
	block(c.x - 30, F3 - 4, c.y - 30, c.x + 30, F3, c.y + 30, true)
	k.paint(A.MARBLE, 0.0, 0.12, A.TILES)
	for s: float in [-1.0, 1.0]: k.slab(minf(c.x + s * LIFT_R, c.x + s * 30.0), F3 - 4, c.y - 30, maxf(c.x + s * LIFT_R, c.x + s * 30.0), F3, c.y + 30, true); k.slab(c.x - LIFT_R, F3 - 4, minf(c.y + s * LIFT_R, c.y + s * 30.0), c.x + LIFT_R, F3, maxf(c.y + s * LIFT_R, c.y + s * 30.0), true)
	k.paint(A.GOLD, 0.92, 0.26)
	for s: float in [-1.0, 1.0]: k.slab(c.x - 30.5, F3 - 4.5, c.y + s * 30 - 0.6, c.x + 30.5, F3 - 0.4, c.y + s * 30 + 0.6, true); k.slab(c.x + s * 30 - 0.6, F3 - 4.5, c.y - 30.5, c.x + s * 30 + 0.6, F3 - 0.4, c.y + 30.5, true)
	k.at(Vector3(c.x, F3 + 0.02, c.y)); k.torus(4.4, 0.08, 40, 5); k.torus(12.0, 0.06, 64, 5); k.pop()
	for s: float in [-1.0, 1.0]:   # the parapet: marble, with a gilded rail; nobody goes over it
		k.paint(A.MARBLE, 0.0, 0.2, ArtKit.MARBLE); k.slab(c.x - D - 0.5, F3, c.y + s * D - 0.25, c.x + D + 0.5, F3 + 0.95, c.y + s * D + 0.25); k.slab(c.x + s * D - 0.25, F3, c.y - D, c.x + s * D + 0.25, F3 + 0.95, c.y + D); k.paint(A.GOLD, 0.92, 0.26); k.slab(c.x - D - 0.6, F3 + 0.95, c.y + s * D - 0.35, c.x + D + 0.6, F3 + 1.08, c.y + s * D + 0.35, true); k.slab(c.x + s * D - 0.35, F3 + 0.95, c.y - D, c.x + s * D + 0.35, F3 + 1.08, c.y + D, true)
		for q: Array in [[c.x - D - 1, c.y + s * D - 0.3, c.x + D + 1, c.y + s * D + 0.3], [c.x + s * D - 0.3, c.y - D - 1, c.x + s * D + 0.3, c.y + D + 1]]:
			block(q[0], F3, q[1], q[2], F3 + 1.08, q[3], true); var b := block(q[0], F3 + 1.08, q[1], q[2], F3 + 60.0, q[3], true, "metal"); b.grate = true; b.air = true
	var ck := ArtKit.new(); A.column(ck, 16.0, 0.9); var xf := []
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]:
			for q: Vector2 in [Vector2(20, 20), Vector2(20, 7.5), Vector2(7.5, 20)]:
				var p := Vector2(c.x + x * q.x, c.y + z * q.y); xf.push_back(Transform3D(Basis.IDENTITY, Vector3(p.x, F3, p.y))); block(p.x - 1.3, F3, p.y - 1.3, p.x + 1.3, 576, p.y + 1.3)
			var u := Vector2(c.x + x * 13.0, c.y + z * 13.0); k.paint(A.GRANITE, 0.0, 0.25, ArtKit.MARBLE); k.slab(u.x - 1.6, F3, u.y - 0.8, u.x + 1.6, F3 + 1.25, u.y + 0.8); k.paint(A.GOLD, 0.92, 0.26); k.slab(u.x - 1.7, F3 + 1.15, u.y - 0.9, u.x + 1.7, F3 + 1.3, u.y + 0.9, true); block(u.x - 1.6, F3, u.y - 0.8, u.x + 1.6, F3 + 1.3, u.y + 0.8)
	var mm := Gfx.multimesh(ck.mesh(), xf); mm.material_override = A.mat(true); mm.name = "DeckColumns"; G.add_child(mm)
	for p: Vector2 in [Vector2(0, 12), Vector2(0, -12)]: k.at(Vector3(c.x + p.x, F3 + 11.0, c.y + p.y)); A.chandelier(k, 2.4, 4.4); k.pop()

## the city beyond the wall, its towers low against his; hills behind
func _city() -> void:
	var k := kit("far1"); var tones := [Color("c9c2b4"), Color("a9b4b8"), Color("c7a796"), Color("b8b79f"), Color("9ba6b4")]
	for i in 520:
		var a := R.randf() * TAU; var r := lerpf(400.0, 1150.0, sqrt(R.randf())); var x := cos(a) * r; var z := sin(a) * r; x *= 1.15
		if absf(x) < HALF + 25.0 and absf(z) < HALF + 25.0: continue
		var w := R.randf_range(9, 22); var d := R.randf_range(9, 22); var h := R.randf_range(18, 62) * (1.5 if R.randf() < 0.14 else 1.0); k.paint(tones[R.randi() % 5], 0.0, 0.7, PalaceArt.WINDOWS); k.slab(x - w, -0.6, z - d, x + w, h, z + d); k.paint(tones[R.randi() % 5].darkened(0.3), 0.0, 0.8); k.slab(x - w * 0.4, h, z - d * 0.4, x + w * 0.4, h + 4.0, z + d * 0.4)
	k.paint(Color("8fa9b8"), 0.2, 0.3, PalaceArt.WINDOWS); k.at(Vector3(-620, 0, -420)); k.cyl(95, 3, 330, 3, false, false); k.pop()   # (the hotel like a pyramid)
	for i in 26: var a := TAU * i / 26.0; k.paint(Color("5f7466").lerp(Color("7c8a90"), R.randf()), 0.0, 1.0); k.at(Vector3(cos(a) * 1330, -20, sin(a) * 1330)); k.ball(Vector3.ZERO, Vector3(R.randf_range(170, 260), R.randf_range(80, 190), R.randf_range(170, 240)), 14, 8); k.pop()

func _car() -> void:
	car = Node3D.new(); car.name = "Lift"; car.position = Vector3(LIFT.x, F2, LIFT.y); G.add_child(car); var k := ArtKit.new(); var A := PalaceArt; var r := LIFT_R - 0.05
	k.paint(A.RED, 0.0, 0.9, ArtKit.CLOTH); k.slab(-r + 0.3, -0.1, -r + 0.3, r - 0.3, 0.035, r - 0.3); k.paint(A.GOLD, 0.92, 0.24); k.slab(-r, -0.35, -r, r, 0.025, r, true); k.slab(-r, 3.4, -r, r, 3.6, r, true)
	for x: float in [-1.0, 1.0]:
		for z: float in [-1.0, 1.0]: k.at(Vector3(x * (r - 0.12), 0, z * (r - 0.12))); k.cyl(0.1, 0.1, 3.4, 8); k.pop()
		for i in 9: k.slab(x * (r - 0.12) - 0.02, 0, -r + 0.6 + i * 0.57, x * (r - 0.12) + 0.02, 3.4, -r + 0.64 + i * 0.57)
		k.slab(x * (r - 0.12) - 0.05, 1.0, -r + 0.2, x * (r - 0.12) + 0.05, 1.1, r - 0.2, true)
	k.at(Vector3(0, 3.6, 0)); k.lathe(PackedVector2Array([Vector2(r, 0), Vector2(r * 0.6, 0.5), Vector2(0.3, 0.8), Vector2(0.1, 1.6)]), 16); k.pop(); k.paint(Color("fff0cf"), 0.0, 0.5, ArtKit.PLAIN, 1, 1.0); k.ball(Vector3(0, 3.25, 0), Vector3(0.35, 0.14, 0.35), 12, 6); k.node(A.mat(true), car, "Car")

# ---------------- who is there ----------------
func populate(put: Callable, B: Dictionary) -> void:
	var o := {"yaw": 0.0, "troop": "leader", "y": THRONE.y}; o.merge(B); o.boss = true; o.troop = "leader"; boss = put.call("thug", {"x": THRONE.x, "z": THRONE.z + 1.4, "y": THRONE.y}, o)
	var post := func(x: float, y: float, z: float, yaw := 0.0, kit_ := "rifle") -> void: put.call("thug", {"x": x, "z": z, "y": y}, {"yaw": yaw, "kit": kit_, "troop": "guard2" if (int(absf(x)) + int(absf(z))) % 3 == 0 else "guard", "hp": 100})
	for s: float in [-1.0, 1.0]:
		for q: Array in [[8, 232], [27, 224], [44, 208], [46, 184], [20, 188], [30, 152], [12, 142], [46, 142], [40, 118]]: post.call(s * q[0], 0.0, float(q[1]), 0.0, "smg" if int(q[1]) % 4 == 0 else "rifle")   # the square (none far out to the sides, where one had to go looking for the last of them)
		for q: Array in [[10, 68], [32, 66], [58, 66]]: post.call(s * q[0], F1, float(q[1]))                              # the portico
		for q: Array in [[14, 24], [33, 12], [16, -12], [32, -28], [10, -34]]: post.call(s * q[0], F1, float(q[1]), 0.0, "smg" if q[0] == 16 else "rifle")   # the grand hall
		for q: Array in [[62, 28], [104, 8], [74, -40], [110, -44]]: post.call(s * q[0], F1, float(q[1]), -s * PI * 0.5)         # the wings
		for q: Array in [[78, -104], [100, -116]]: post.call(s * q[0], F2, float(q[1]), -s * PI * 0.5)                          # the galleries
		for q: Array in [[14, -92], [40, -104], [16, -114], [38, -130], [9, -128]]: post.call(s * q[0], F2, float(q[1]), 0.0, "smg" if q[0] == 40 else "rifle")   # his own guard

var _wings_in: Array = []      # (what the two wings hold: not drawn from the square nor from the deck, where no door of theirs shows)
func update(dt: float) -> void:
	if player != null: for m: MeshInstance3D in _wings_in: m.visible = player.pos.z < BS + 6.0 and player.pos.y < 200.0
	t += dt; _told = maxf(0.0, _told - dt)
	if star != null: star.rotation.y += dt * 0.35
	if boss == null or player == null: return
	if phase == "throne" and boss.alive and boss.alert and _up_t == 0.0: _up_t = 0.001; game.say_banner("김정은", "“감히 여기가 어디라고!”", 3.0)
	if phase == "throne" and boss.alive: boss.pos.x = clampf(boss.pos.x, -48.0, 48.0); boss.pos.z = minf(boss.pos.z, -78.0)   # (he does not leave his hall)
	if phase == "throne" and boss.alive and boss.hp <= boss.max_hp * FLEE: _flee()
	if phase != "over": _lift(dt)
	else: over_t += dt

## he is gone from the hall in a cloud of smoke, and waits for you on the deck with the last of his guard
func _flee() -> void:
	phase = "deck"; var p := boss.pos
	if fx != null: for i in 26: fx.glow(p + Vector3(randf_range(-0.8, 0.8), randf_range(0.1, 2.0), randf_range(-0.8, 0.8)), Vector3(randf_range(-1, 1), randf_range(0.2, 1.4), randf_range(-1, 1)), 1.4, 0.9, 2.4, Color(0.62, 0.6, 0.58, 0.55))
	boss.pos = Vector3(LIFT.x, F3, LIFT.y - 17.0); boss.vel = Vector3.ZERO; boss.yaw = 0.0; boss.alert = false; boss.awake = false; boss.los = false; boss.state = "move"; boss.g.position = boss.pos; boss.hp = boss.max_hp * FLEE
	if boss.el != null: boss.el.last = boss.pos
	for q: Array in [[-15.0, -10.0], [15.0, -10.0], [-10.0, 15.0], [10.0, 15.0], [-17.0, 2.0], [17.0, 2.0]]:
		var e := enemies.spawn("thug", LIFT.x + q[0], LIFT.y + q[1], {"y": F3, "yaw": 0.0, "kit": "smg" if q[1] > 0.0 else "rifle", "troop": "guard2", "hp": 130}); e.extra = true
	Snd.play("door", 1.0, null); game.say_banner("김정은이 달아났습니다", "옥좌 뒤의 황금 승강기를 타고 560 m 전망대로 올라가세요", 5.0)

## the lift: stand on it once he has gone up, and it takes you; stand on it again and it takes you down
func _lift(dt: float) -> void:
	var d := maxf(absf(player.pos.x - LIFT.x), absf(player.pos.z - LIFT.y)); var here := d < LIFT_R - 0.45 and (player.pos.y < F2 + 1.0 and player.pos.y > F2 - 0.5 or player.pos.y > F3 - 0.5 and player.pos.y < F3 + 1.0)
	if not on_car:
		if not here: _left = true; var home := F3 if player.pos.y > 300.0 else F2; car_y = home; car.position.y = car_y; return
		if not _left: return
		if phase == "throne":
			if _told <= 0.0: _told = 4.0; game.say_hint("승강기가 잠겨 있습니다 · 김정은이 열쇠를 가지고 있습니다", 3.0)
			return
		on_car = true; _left = false; ride = 0.0; ride_from = car_y; Snd.play("door", 1.0, null)
	ride = minf(1.0, ride + dt / RIDE); var u := ride; var e := u * u * u * (u * (u * 6.0 - 15.0) + 10.0); car_y = lerpf(ride_from, F2 if ride_from > 300.0 else F3, e); car.position.y = car_y
	var m := LIFT_R - 0.75; player.pos = Vector3(clampf(player.pos.x, LIFT.x - m, LIFT.x + m), car_y + 0.03, clampf(player.pos.z, LIFT.y - m, LIFT.y + m)); player.vel.y = 0.0; player.grounded = true
	if game.enemies.pal != null and ride > 0.5 and absf(game.enemies.pal.global_position.y - car_y) > 30.0: game.enemies.pal.position = player.pos
	if ride >= 1.0:
		on_car = false; Snd.play("door", 1.0, null)
		if car_y > 300.0 and boss.alive: game.say_banner("전망대 · 560 m", "“이 공화국은 내 것이다!”", 3.0)

## he has fallen: those left throw down their guns and put their hands up; the North's flags come down
func fallen() -> void:
	phase = "over"; over_t = 0.0
	for e: Enemies.Foe in enemies.list: if e.alive and not e.boss: e.k.yield = true; e.alert = false; e.state = "move"
	var white := KoreaArt.south_flag()
	for f: MeshInstance3D in flags: f.material_override = white

## let go of what holds this in turn (World.dispose)
func close() -> void: boss = null; _wings_in.clear(); game = null; enemies = null; player = null; fx = null; world = null; Phys.nav_mask = Callable()
