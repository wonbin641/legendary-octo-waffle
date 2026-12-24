class_name Rampart
extends RefCounted
## Stage 2-1, the wall (1.102.0, the owner's: "스테이지 2-1 만들어. 저런 5M정도의 방벽에 좀비들이 몰려오고 점점 위로
## 쌓아올라가는데 주인공은 벽 반대편에 있고 막아야하는 입장임", with a video of such a wall): cast concrete panels 5 m high,
## steel posts and braces on the side the dead come from, razor wire along the top. You are behind it, on a firing step 4.5 m
## up, with a yard at your back; before you, north, the open field they come across. By day, under cloud, as in the video.
## The world: x along the wall, its outer face at z = 0, the field where z is below 0, the yard above. What the two hundred
## do out there is the Horde's (horde.gd).
## Stage 2-N, the endless waves ((다음 버전), the owner's: "2-N좀비 무한웨이브 만들어. 2-1의 맵을 기반으로 영내에 기관총
## 진지같은 것도 만들어서 엎드려서 쏠수있게해. 고정형 기관총 포대같은거 여러개 설치해놔"), is held at the same wall (more): with
## three gates through it (gates.gd), gaps in its wire for the guns on the step, the two hung nests open in front, and what
## lay about the yard moved out of the way of the guns behind it (gunposts.gd).

const HALF := 118.0
const TOP := 5.0                    # the wall's top
const THICK := 0.36
const AIR := 60.0                   # ...and how high nobody gets over it
const DECK := 4.5                   # the firing step's boards: the wall stands half a metre over them, the wire on it
const DECK_Z := 4.0                 # ...its inner edge
const END := 37.0                   # ...and how far it goes each way
const YARD_X := 40.0; const YARD_Z := 28.0
const NESTS := [-18.0, 18.0]        # the two firing nests: boxes hung out over the wall, to shoot along its foot from
const NEST_W := 1.7; const NEST_Z := -2.2
const NEST_RIM := 0.62              # their steel rim over the boards
const ZONES := [-27.0, -9.0, 9.0, 27.0]   # the four places where they heap up, two on either side of each nest
const PANEL := 2.5
const BRACES := [-35.0, -20.0, -15.0, 0.0, 15.0, 20.0, 35.0]
const STAIRS := [[-17.0, 1.0], [17.0, -1.0]]   # the two stairs up from the yard: where each starts, the way it climbs (15 steps of 0.4 m, then a landing 2 m long)
const STEP_W := 0.4; const STEP_H := 0.3
# 2-N's own
const DOORS := [-38.5, 0.0, 38.5]   # the three gates' middles: one under the step, one past each end of it
const DOOR_W := 1.5; const DOOR_H := 3.1   # ...half as wide, and as high
const GAPS := [-33.75, 1.25, 33.75]        # the lengths without wire, a gun behind each

var world: World; var G: Node3D
var player: Player = null; var game = null; var enemies: Enemies = null; var fx: Fx = null
var horde: Horde = null
var kits := {}; var roofs: Array = []   # (2-N: the hung nests' roofs, west and east: {box, mi, cut})
var R := RandomNumberGenerator.new()
var rocks: Array = []               # what stands out in the field: [x, z, radius], for the horde to run round
var deck_crates: Array = []
var ground_mat: ShaderMaterial
var wire_mi: MultiMeshInstance3D; var wire_xf: Array = []; var wire_k := PackedFloat32Array()   # the razor wire, a length to each panel, and how far down each is trodden (0..1)
var _wire_new := false
var deck_rects: Array = []          # (the map's: what is up on the wall)
var more := false                   # 2-N's
var posts: GunPosts = null; var gates: Gates = null
var lit: Array = []                 # ...and its lamps, where they are and which way they shine

static func on_deck(p: Vector3) -> bool: return p.y > 3.5 and p.z < DECK_Z + 0.4

func kit(n: String) -> ArtKit:
	if not kits.has(n): kits[n] = ArtKit.new()
	return kits[n]

## a box drawn and in the way
func solid(k: ArtKit, x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, kind := "concrete") -> Phys.Box:
	k.slab(x0, y0, z0, x1, y1, z1, y0 > 0.05); return Phys.add_collider(x0, y0, z0, x1, y1, z1, kind)
## in nobody's way but a body's: a shot goes through it (a rail, the wire, and the air over the wall: nobody jumps out; up to
## AIR there is nothing to be seen of it, so 3인칭's camera is not stopped by it either)
func bars(x0: float, y0: float, z0: float, x1: float, y1: float, z1: float) -> Phys.Box:
	var b := Phys.add_collider(x0, y0, z0, x1, y1, z1, "metal"); b.grate = true; b.step = true; b.air = y1 >= AIR; return b

func build(w: World, group: Node3D, S: Dictionary) -> void:
	world = w; G = group; R.seed = int(S.seed); more = bool(S.get("endless", false))
	Phys.set_world_size(HALF); Phys.set_nav(84, 1.0)
	var gm := PlaneMesh.new(); gm.size = Vector2(560, 560); gm.subdivide_width = 7; gm.subdivide_depth = 7
	var ground := MeshInstance3D.new(); ground.mesh = gm; ground_mat = RampartArt.ground(); ground.material_override = ground_mat; ground.name = "Earth"; G.add_child(ground)
	_wall(); _wire(); _deck(); _nests(); _stairs(); _bounds(); _yard(); _field(); _far(); _grass()
	if more: posts = GunPosts.new(); posts.build(self); gates = Gates.new(); gates.build(self); _lamps()
	for n: String in kits:
		if (kits[n] as ArtKit).is_empty(): continue
		var roof := n.begins_with("roof"); var mi: MeshInstance3D = (kits[n] as ArtKit).node(RampartArt.cut_mat() if roof else RampartArt.mat(), G, "Rampart_" + n)
		if roof: roofs[0 if n == "roofw" else 1].mi = mi
		if n != "far": MoonShadow.caster(mi)
	kits.clear()
	_crates()
	Phys.index_colliders(); Phys.nav_mask = walkable; Phys.build_nav()
	w.start = {"x": 0.0, "z": 1.9, "yaw": 0.0, "y": DECK}; w.spawns.clear()

## (3인칭, each frame) the camera behind you at the gun in a hung nest is above its roof as you shoot down: that roof is left out of
## the picture (not its shadow) and is not in the camera's way as long as you are there. which: 0 the west one, 1 the east, -1 neither
func see_in(dt: float, which: int) -> void:
	for i in roofs.size():
		var r: Dictionary = roofs[i]; var to := 1.0 if i == which else 0.0
		if r.cut == to or r.mi == null: continue
		r.cut = move_toward(float(r.cut), to, dt / 0.25); var b: Phys.Box = r.box; b.grate = r.cut > 0.0; b.air = b.grate
		var mi: MeshInstance3D = r.mi; mi.set_layer_mask_value(1, r.cut < 1.0); (mi.material_override as ShaderMaterial).set_shader_parameter("cut", r.cut)

## where those who have got over may walk, for the way they find to you (one height to each square metre): the firing step but
## its inner edge (only the landings of the stairs lead off it), the nests, the stairs, the yard
func walkable(x: float, z: float) -> bool:
	for c: Dictionary in deck_crates:
		if not c.dead and absf(x - c.x) < 1.0 and absf(z - c.z) < 1.0: return false
	if z < 0.0:
		for n: float in NESTS:
			if absf(x - n) < NEST_W and z > NEST_Z: return true
		return false
	if absf(x) > END and absf(x) < YARD_X: return z < YARD_Z   # (the yard's corners past the step's ends, 2-N's corner gates in them; clear of its end over them)
	if absf(x) > END - 1.0 and z < DECK_Z: return false
	if posts != null and posts.in_way(x, z): return false   # (2-N: round the guns' posts)
	if z < 3.0: return absf(x) < END
	var st := stair_at(x, z)
	if z < DECK_Z: return st == 2
	if z < 7.0 and st == 0 and absf(x) < 17.0 and absf(x) > 8.0: return false   # (under a stair, and past its landing's end: a rail there, and the yard far below it)
	if st > 0: return z < 6.0
	return absf(x) < YARD_X and z < YARD_Z

## a place inside the wall as that grid is to be asked about it, yours (the way to you starts there) and theirs ((다음 버전)): along
## the step's inner edge and at its ends its cells are shut and the yard's, 4.5 m down, lie right beside them, so whoever was down
## there came to stand under you; from the step itself instead
static func flow_at(p: Vector3) -> Vector2:
	if p.y > 3.5 and p.z < DECK_Z + 0.6 and absf(p.x) < END + 0.6 and stair_at(p.x, maxf(p.z, 3.1)) == 0: return Vector2(clampf(p.x, -END + 1.1, END - 1.1), minf(p.z, 2.9))
	return Vector2(p.x, p.z)

## whether one of them at a may leave that way and go straight for you at b: from your own height only, and not through the rail
## along the step (but where a stair's landing comes in)
static func straight(a: Vector3, b: Vector3) -> bool:
	if absf(a.y - b.y) >= 0.3: return false
	if a.y < 3.5 or (a.z < DECK_Z) == (b.z < DECK_Z): return true
	var x := lerpf(a.x, b.x, (DECK_Z - a.z) / (b.z - a.z)); return stair_at(x - 0.4, 5.0) == 2 and stair_at(x + 0.4, 5.0) == 2

## which part of a stair a place is over (its landing's square goes on over the step's edge): 0 none, 1 its steps, 2 its landing
static func stair_at(x: float, z: float) -> int:
	if z < 3.0 or z > 7.0: return 0
	for s: Array in STAIRS:
		var t := (x - float(s[0])) * float(s[1])
		if t >= 0.0 and t <= 6.0 and z >= DECK_Z: return 1
		if t > 6.0 and t <= 8.0: return 2
	return 0

# ---------------- the wall ----------------
## a run of cast panels along x (turn: along z), their outer face at z: each a little out of line, its top chipped
func panels(name: String, x0: float, x1: float, z: float, top: float, thick: float, outer := true, along_z := false) -> void:
	var n := int(roundf((x1 - x0) / PANEL)); var w := (x1 - x0) / n
	for i in n:
		var k := kit(name + str(int(floorf((x0 + (i + 0.5) * w + 200.0) / 20.0)))); var c := x0 + (i + 0.5) * w
		var hw := w * 0.5 - 0.012; var t := top + R.randf_range(-0.014, 0.014); var poly := PackedVector2Array([Vector2(-hw, -0.05), Vector2(hw, -0.05)])
		var bite := R.randf_range(0.02, 0.1) if R.randf() < 0.5 else 0.0; poly.push_back(Vector2(hw, t - bite))
		var x := hw - maxf(0.03, bite * 1.2)
		while x > -hw + 0.12:
			var d := R.randf_range(0.0, 0.008)
			if R.randf() < 0.2: d = R.randf_range(0.03, 0.09)
			poly.push_back(Vector2(x, t - d)); x -= R.randf_range(0.07, 0.24)
		bite = R.randf_range(0.02, 0.1) if R.randf() < 0.5 else 0.0
		poly.push_back(Vector2(-hw + maxf(0.02, bite), t)); poly.push_back(Vector2(-hw, t - bite))
		k.paint(Color("8c8e88").lerp(Color("7c807c"), R.randf()).lightened(R.randf_range(-0.02, 0.05)), 0.0, 0.9, RampartArt.CONC)
		var off := R.randf_range(-0.012, 0.012); var tilt := R.randf_range(-0.0015, 0.0015)
		if along_z: k.at(Vector3(z + thick * 0.5 + off, 0, c), Vector3(0, PI / 2.0, tilt))
		else: k.at(Vector3(c, 0, z + thick * 0.5 + off), Vector3(0, 0, tilt))
		k.extrude(poly, thick, 0.014, 1)
		if outer:   # the lifting loops cast into it
			k.paint(Color("5a4032"), 0.3, 0.8, RampartArt.STEEL)
			for q: Vector2 in [Vector2(-0.62, 1.5), Vector2(0.62, 1.5), Vector2(-0.62, 4.1), Vector2(0.62, 4.1)]:
				k.at(Vector3(q.x, q.y, -thick * 0.5), Vector3(0, PI / 2.0, PI / 2.0)); k.torus(0.055, 0.008, 8, 4, -0.2, PI + 0.2); k.pop()
		k.pop()

func _wall() -> void:
	# the panels: whole ones along the field, but for the two nests, where the wall stops at the step's height
	var x := -YARD_X
	if more:
		for q: Array in [[-END, NESTS[0] - NEST_W], [NESTS[0] + NEST_W, -DOOR_W], [DOOR_W, NESTS[1] - NEST_W], [NESTS[1] + NEST_W, END]]: panels("wall", q[0], q[1], 0.0, TOP, THICK)
	else:
		for n: float in NESTS: panels("wall", x, n - NEST_W, 0.0, TOP, THICK); x = n + NEST_W
		panels("wall", x, YARD_X, 0.0, TOP, THICK)
	for n: float in NESTS: panels("wall", n - NEST_W, n + NEST_W, 0.0, DECK - 0.02, THICK, false)
	# and on past the yard, east and west, as far as you can see
	panels("far", YARD_X, 115.0, 0.0, TOP, THICK, false); panels("far", -115.0, -YARD_X, 0.0, TOP, THICK, false)
	# the blocks along its foot, sloping out as a road barrier's do
	var prof := PackedVector2Array([Vector2(0.02, 0.0), Vector2(0.02, 0.92), Vector2(-0.36, 0.92), Vector2(-0.44, 0.6), Vector2(-0.72, 0.24), Vector2(-0.72, 0.0)])
	for i in 64:
		var c := -80.0 + (i + 0.5) * 2.5; var k := kit(("wall" if absf(c) < YARD_X else "far") + str(int(floorf((c + 200.0) / 20.0))))
		if by_door(c, 1.2): continue
		k.paint(Color("8f918b").darkened(R.randf_range(0.0, 0.12)), 0.0, 0.92, RampartArt.CONC)
		k.at(Vector3(c + R.randf_range(-0.02, 0.02), 0, R.randf_range(-0.02, 0.01)), Vector3(0, -PI / 2.0 + R.randf_range(-0.006, 0.006), 0))   # (its outline: out from the wall, up)
		var out := PackedVector2Array()
		for q in prof: out.push_back(Vector2(-q.x, q.y) * Vector2(-1, 1))
		k.extrude(out, 2.42, 0.02, 1); k.pop()
	# the steel: posts at every other joint, the rail along them, the braces down to the ground and across between the posts
	var P := RampartArt.STEEL; var blue := Color("4c6272"); var rusty := Color("6a4a38")
	for i in 23:
		var px := -55.0 + i * 5.0; var k := kit(("wall" if absf(px) < YARD_X else "far") + str(int(floorf((px + 200.0) / 20.0))))
		if NESTS.any(func(n: float) -> bool: return absf(px - n) < NEST_W + 0.2) or by_door(px, -0.1): continue
		k.paint(rusty if i % 3 == 0 else blue.darkened(R.randf() * 0.2), 0.55, 0.6, P)
		RampartArt.ibeam(k, Vector3(px, 0, -0.17), Vector3(px, 5.3, -0.17), 0.3, 0.3, Vector3.BACK)
	for i in 11:
		var a := -55.0 + i * 10.0; var k := kit(("wall" if absf(a + 5.0) < YARD_X else "far") + str(int(floorf((a + 5.0 + 200.0) / 20.0))))
		k.paint(blue.lerp(rusty, R.randf() * 0.5), 0.55, 0.6, P); RampartArt.ibeam(k, Vector3(a + 0.02, 3.36, -0.46), Vector3(a + 9.98, 3.36, -0.46), 0.3, 0.22)
		k.slab(a - 0.16, 3.24, -0.6, a + 0.16, 3.48, -0.57, true)   # (the plate that joins two lengths)
		for j in 2:
			var b := a + j * 5.0
			if NESTS.any(func(n: float) -> bool: return b < n + NEST_W + 0.2 and b + 5.0 > n - NEST_W - 0.2) or by_door(b + 2.5, 2.4): continue
			k.paint(blue.darkened(R.randf() * 0.25), 0.55, 0.62, P)
			var up := (i + j) % 2 == 0
			RampartArt.ibeam(k, Vector3(b + 0.2, 3.2 if up else 0.95, -0.44), Vector3(b + 4.8, 0.95 if up else 3.2, -0.44), 0.16, 0.12)
	var braces: Array = BRACES.filter(func(b: float) -> bool: return not by_door(b, 0.4))
	for b: float in braces:
		var k := kit("wall" + str(int(floorf((b + 200.0) / 20.0))))
		k.paint(blue.lerp(rusty, R.randf() * 0.6), 0.55, 0.62, P)
		RampartArt.ibeam(k, Vector3(b, 3.28, -0.6), Vector3(b, 0.2, -2.7), 0.24, 0.2); RampartArt.ibeam(k, Vector3(b, 0.13, -0.7), Vector3(b, 0.13, -3.05), 0.22, 0.24)
		k.slab(b - 0.3, 0.0, -3.1, b + 0.3, 0.04, -2.5)
		rocks.push_back([b, -1.9, 0.55])
	# in the way: the wall, its foot, the air over it
	var segs := [[-HALF, -NESTS[1] - NEST_W, TOP], [-NESTS[1] - NEST_W, -NESTS[1] + NEST_W, DECK], [-NESTS[1] + NEST_W, NESTS[1] - NEST_W, TOP], [NESTS[1] - NEST_W, NESTS[1] + NEST_W, DECK], [NESTS[1] + NEST_W, HALF, TOP]]
	var foot := [[-HALF, HALF]]
	if more:
		segs = [[-HALF, -YARD_X, TOP], [-END, -NESTS[1] - NEST_W, TOP], segs[1], [-NESTS[1] + NEST_W, -DOOR_W, TOP], [DOOR_W, NESTS[1] - NEST_W, TOP], segs[3], [NESTS[1] + NEST_W, END, TOP], [YARD_X, HALF, TOP]]
		foot = [[-HALF, DOORS[0] - DOOR_W], [DOORS[0] + DOOR_W, DOORS[1] - DOOR_W], [DOORS[1] + DOOR_W, DOORS[2] - DOOR_W], [DOORS[2] + DOOR_W, HALF]]
		for d: float in DOORS: Phys.add_collider(d - DOOR_W, DOOR_H, 0, d + DOOR_W, TOP, THICK, "concrete"); bars(d - DOOR_W, TOP, 0.0, d + DOOR_W, AIR, THICK)
	for q: Array in segs:
		var c := Phys.add_collider(q[0], 0, 0, q[1], q[2], THICK, "concrete")
		if q[2] < TOP: c.step = true
		else: bars(q[0], TOP, 0.0, q[1], AIR, THICK)
	for q: Array in foot:   # (step: off the walking grid. It is far under the step up there, where its cells cut the nests off: whoever had got in and was after you in one stood in the yard below for good, (다음 버전))
		Phys.add_collider(q[0], 0, -0.72, q[1], 0.24, 0, "concrete").step = true; Phys.add_collider(q[0], 0.24, -0.44, q[1], 0.92, 0, "concrete").step = true
	for b: float in braces:   # (a brace: for shots, in four pieces down its slope)
		for j in 4: Phys.add_collider(b - 0.1, 0.2 + j * 0.77, -2.75 + j * 0.525, b + 0.1, 0.97 + j * 0.77, -2.15 + j * 0.525, "metal")
	Phys.add_collider(-YARD_X, 3.21, -0.57, YARD_X, 3.51, -0.35, "metal")

## (2-N) whether a thing at x, so far to either side, would stand in a gate
func by_door(x: float, m: float) -> bool: return more and DOORS.any(func(d: float) -> bool: return absf(x - d) < DOOR_W + m)

## the razor wire along the top on its forked brackets: a length to each panel, so that where they go over it is trodden down
func _wire() -> void:
	var k := kit("wire"); k.paint(Color("4e5458"), 0.6, 0.6, RampartArt.STEEL)
	var n := int(YARD_X * 2.0 / PANEL)
	for i in n + 1:
		var x := -YARD_X + i * PANEL
		if _nest_gap(x, 0.1) or gun_gap(x, -0.1): continue
		RampartArt.bar(k, Vector3(x, 4.8, THICK * 0.5), Vector3(x, 5.12, THICK * 0.5), 0.05)
		for s: float in [-1.0, 1.0]: RampartArt.bar(k, Vector3(x, 5.1, THICK * 0.5), Vector3(x, 5.6, THICK * 0.5 + s * 0.34), 0.036)
	for y: float in [5.22, 5.56]:   # the straining wires
		for q: Array in ([[-YARD_X, GAPS[0] - PANEL * 0.5], [GAPS[0] + PANEL * 0.5, NESTS[0] - NEST_W], [NESTS[0] + NEST_W, GAPS[1] - PANEL * 0.5], [GAPS[1] + PANEL * 0.5, NESTS[1] - NEST_W], [NESTS[1] + NEST_W, GAPS[2] - PANEL * 0.5], [GAPS[2] + PANEL * 0.5, YARD_X]] if more
				else [[-YARD_X, NESTS[0] - NEST_W], [NESTS[0] + NEST_W, NESTS[1] - NEST_W], [NESTS[1] + NEST_W, YARD_X]]):
			for s: float in ([-1.0, 1.0] if y > 5.4 else [0.0]): RampartArt.bar(k, Vector3(q[0], y, THICK * 0.5 + s * 0.3), Vector3(q[1], y, THICK * 0.5 + s * 0.3), 0.007)
	wire_xf.clear(); wire_k = PackedFloat32Array(); wire_k.resize(n)
	for i in n:
		if gun_gap(-YARD_X + (i + 0.5) * PANEL, -0.1): wire_k[i] = 1.0   # (none there: nothing to tread down)
		wire_xf.push_back(_wire_at(i, 0.0))
	wire_mi = Gfx.multimesh(RampartArt.wire(), wire_xf); var m := Gfx.std(World.lin("a3a9ab"), 0.42, 0.75); m.cull_mode = BaseMaterial3D.CULL_DISABLED; wire_mi.material_override = m; wire_mi.name = "RazorWire"; G.add_child(wire_mi)
	wire_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _nest_gap(x: float, m := 0.0) -> bool: return NESTS.any(func(n: float) -> bool: return absf(x - n) < NEST_W + m)
func gun_gap(x: float, m := 0.0) -> bool: return more and GAPS.any(func(g: float) -> bool: return absf(x - g) < PANEL * 0.5 + m)

func _wire_at(i: int, down: float) -> Transform3D:
	var x := -YARD_X + (i + 0.5) * PANEL; var h := RampartArt.COIL_R
	if _nest_gap(x, PANEL * 0.4) or gun_gap(x, -0.1): return Transform3D(Basis.from_scale(Vector3.ZERO), Vector3(x, 0, 0))
	var tw := float(i * 7 % 5) * 0.3
	return Transform3D(Basis(Vector3.RIGHT, tw * (1.0 - down)).scaled(Vector3(1.0, 1.0 - 0.86 * down, 1.0 + 0.5 * down)), Vector3(x, TOP + 0.02 + h * (1.0 - 0.84 * down), THICK * 0.5 - 0.05 * down))

## how whole the wire is where they go over (1: as it was put up); and trodden down by one going over it
func wire_left(x: float) -> float: return 1.0 - wire_k[clampi(int((x + YARD_X) / PANEL), 0, wire_k.size() - 1)]
func tread(x: float, by: float) -> void:
	var i := clampi(int((x + YARD_X) / PANEL), 0, wire_k.size() - 1)
	if wire_k[i] >= 1.0: return
	wire_k[i] = minf(1.0, wire_k[i] + by); wire_xf[i] = _wire_at(i, wire_k[i])
	if not _wire_new: _wire_new = true; _wire_draw.call_deferred()
## (2-N, between two waves) put up again
func mend() -> void:
	for i in wire_k.size():
		if not gun_gap(-YARD_X + (i + 0.5) * PANEL, -0.1): wire_k[i] = 0.0; wire_xf[i] = _wire_at(i, 0.0)
	_wire_draw()
func _wire_draw() -> void:   # (a new MultiMesh each time: one changed in place does not always reach the screen on the web, World._redraw_crates)
	_wire_new = false
	if not is_instance_valid(wire_mi): return
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = RampartArt.wire(); mm.instance_count = wire_xf.size()
	for i in wire_xf.size(): mm.set_instance_transform(i, wire_xf[i])
	wire_mi.multimesh = mm

# ---------------- the firing step ----------------
func _deck() -> void:
	# baskets of earth, three high, stand against the wall; boards lie on them
	var rows := 3; var cols := 50; var cw := END * 2.0 / cols; var ch := DECK / rows
	for i in cols:
		var x0 := -END + i * cw; var k := kit("deck" + str(int(floorf((x0 + 200.0) / 20.0))))
		if by_door(x0 + cw * 0.5, -0.1) and absf(x0) < END - cw: continue   # (2-N: the way in under it)
		for j in rows:
			k.paint(Color("a3906a").lerp(Color("8f8262"), R.randf()), 0.0, 0.95, RampartArt.HESCO)
			var b := R.randf_range(0.05, 0.12); var ring: Array = []
			for v in 5:
				var row := PackedVector3Array()
				for u in 5:
					var a := u / 4.0; var c := v / 4.0; var bulge := b * (1.0 - pow(absf(a * 2.0 - 1.0), 2.4)) * (1.0 - pow(absf(c * 2.0 - 1.0), 2.4))
					row.push_back(Vector3(x0 + 0.015 + a * (cw - 0.03), j * ch + 0.01 + c * (ch - 0.03), DECK_Z - 0.1 + bulge))
				ring.push_back(row)
			k.grid(ring, false, true, [], PackedFloat32Array(), false, Vector3.BACK)
		k.paint(Color("3c352a"), 0.0, 0.95); k.quad(Vector3(x0, 0, DECK_Z - 0.13), Vector3(x0 + cw, 0, DECK_Z - 0.13), Vector3(x0 + cw, DECK, DECK_Z - 0.13), Vector3(x0, DECK, DECK_Z - 0.13), Vector3.BACK)
	for s: float in [-1.0, 1.0]:   # its two ends
		var k := kit("deck" + str(int(floorf((s * (END - 1.0) + 200.0) / 20.0)))); k.paint(Color("9a8a66"), 0.0, 0.95, RampartArt.HESCO)
		k.slab(minf(s * END, s * (END - 0.1)), 0, THICK, maxf(s * END, s * (END - 0.1)), DECK - 0.08, DECK_Z - 0.12)
	# the boards, along it, laid a little unevenly
	var bw := 0.302; var nb := 12
	for j in nb:
		var z0 := THICK + 0.01 + j * bw; var x := -END - R.randf() * 1.5
		while x < END:
			var l := R.randf_range(2.6, 3.9); var xa := maxf(x, -END); var xb := minf(x + l - 0.012, END); x += l
			if xb - xa < 0.05: continue
			var k := kit("deck" + str(int(floorf((xa + 200.0) / 20.0)))); var c := Color("83705a").lerp(Color("6e6252"), R.randf()).darkened(R.randf() * 0.18)
			k.paint(c, 0.0, 0.88, RampartArt.DECK); var y := DECK + R.randf_range(-0.009, 0.0)
			k.slab(xa, DECK - 0.06, z0, xb, y, z0 + bw - 0.012)
	for i in 4:   # and the beam along their edge
		var xa := -END + i * END * 0.5; var k := kit("deck" + str(int(floorf((xa + 201.0) / 20.0)))); k.paint(Color("5f5342"), 0.0, 0.9, RampartArt.DECK)
		k.slab(xa, DECK - 0.22, DECK_Z - 0.06, xa + END * 0.5 - 0.02, DECK + 0.02, DECK_Z + 0.05)
	for q: Array in ([[-END, 0.0, -DOOR_W], [-DOOR_W, DOOR_H, DOOR_W], [DOOR_W, 0.0, END]] if more else [[-END, 0.0, END]]):
		var top := Phys.add_collider(q[0], q[1], THICK, q[2], DECK, DECK_Z, "wood"); top.step = true
	for s: float in [-1.0, 1.0]:   # shut at both ends by a stack of sandbags
		var k := kit("deck" + str(int(floorf((s * (END - 1.0) + 200.0) / 20.0))))
		bags(k, Vector3(s * (END - 0.35), DECK, 0.7), Vector3(s * (END - 0.35), DECK, DECK_Z - 0.35), 8)
		Phys.add_collider(minf(s * END, s * (END - 0.6)), DECK, THICK, maxf(s * END, s * (END - 0.6)), DECK + 1.3, DECK_Z, "dirt"); bars(minf(s * END, s * (END - 0.6)), DECK + 1.3, THICK, maxf(s * END, s * (END - 0.6)), AIR, DECK_Z)
	# the rail along its inner edge: open at the landings, low enough to vault
	var runs := [[-END + 0.6, STAIRS[0][0] + 6.0], [STAIRS[0][0] + 8.0, STAIRS[1][0] - 8.0], [STAIRS[1][0] - 6.0, END - 0.6]]
	for q: Array in runs: rail(q[0], q[1], DECK_Z - 0.04, DECK)
	deck_rects.push_back([-END, THICK, END, DECK_Z])

## a pipe rail along x at z, its foot at y; a body cannot pass it, a shot can
func rail(x0: float, x1: float, z: float, y: float) -> void:
	var n := maxi(1, int(roundf((x1 - x0) / 2.4))); var P := RampartArt.STEEL
	for i in n + 1:
		var x := lerpf(x0, x1, float(i) / n); var k := kit("deck" + str(int(floorf((x + 200.0) / 20.0)))); k.paint(Color("6b6f5a"), 0.4, 0.62, P)
		k.at(Vector3(x, y - 0.12, z)); k.cyl(0.024, 0.024, 1.14, 7); k.pop()
		if i == n: break
		var x2 := lerpf(x0, x1, float(i + 1) / n)
		for h: float in [0.52, 1.0]: k.tube(PackedVector3Array([Vector3(x, y + h, z), Vector3(x2, y + h, z)]), 0.022, 6, false)
	bars(x0, y, z - 0.03, x1, y + 1.02, z + 0.03)

## sandbags laid from a to b, so many courses high (each 0.16 m)
func bags(k: ArtKit, a: Vector3, b: Vector3, courses: int, w := 0.3) -> void:
	var d := b - a; var l := d.length(); var f := d / maxf(l, 0.001); var n := maxi(1, int(roundf(l / 0.52))); var yaw := atan2(-f.z, f.x)
	for j in courses:
		var m := n if j % 2 == 0 else maxi(1, n - 1)
		for i in m:
			var t := (i + 0.5) / m if m > 0 else 0.5; var p := a + d * t + Vector3(R.randf_range(-0.02, 0.02), 0.085 + j * 0.158, R.randf_range(-0.02, 0.02))
			k.paint(Color("a8946c").lerp(Color("8b7e5e"), R.randf()).darkened(R.randf() * 0.12), 0.0, 0.95, RampartArt.SACK)
			k.at(p, Vector3(R.randf_range(-0.06, 0.06), yaw + R.randf_range(-0.09, 0.09), R.randf_range(-0.05, 0.05))); k.rbox(Vector3(l / m * 1.04, 0.18, w), Vector3.ZERO, 0.075, 2); k.pop()

# ---------------- the two firing nests ----------------
func _nests() -> void:
	for n: float in NESTS:
		var k := kit("nest" + ("w" if n < 0.0 else "e")); var x0 := n - NEST_W; var x1 := n + NEST_W; var P := RampartArt.STEEL; var green := Color("5b6350")
		k.paint(Color("6a6f6a"), 0.6, 0.6, P); k.slab(x0, DECK - 0.05, NEST_Z, x1, DECK, THICK, true)   # its floor, on two beams out through the wall and their struts
		for s: float in [-1.0, 1.0]:
			k.paint(Color("4c6272"), 0.55, 0.62, P); var bx := n + s * (NEST_W - 0.25)
			RampartArt.ibeam(k, Vector3(bx, DECK - 0.17, 0.0), Vector3(bx, DECK - 0.17, NEST_Z), 0.22, 0.16); RampartArt.ibeam(k, Vector3(bx, 2.5, -0.05), Vector3(bx, DECK - 0.3, NEST_Z + 0.25), 0.16, 0.14)
			k.slab(bx - 0.16, 2.2, -0.05, bx + 0.16, 2.8, 0.0)
		k.paint(green, 0.35, 0.65, P)
		var ry := DECK + NEST_RIM
		if more: _open_nest(k, n)
		for q: Array in ([[x0, -0.85, x0 + 0.05, 0.02], [x1 - 0.05, -0.85, x1, 0.02]] if more else [[x0, NEST_Z, x1, NEST_Z + 0.05], [x0, NEST_Z, x0 + 0.05, 0.02], [x1 - 0.05, NEST_Z, x1, 0.02]]):   # its rim, of steel plate, with bags on it
			solid(k, q[0], DECK, q[1], q[2], ry, q[3], "metal"); bars(q[0], ry, q[1], q[2], AIR, q[3])
		if not more:
			for i in 5: k.slab(lerpf(x0, x1, i / 4.0) - 0.03, DECK - 0.3, NEST_Z - 0.05, lerpf(x0, x1, i / 4.0) + 0.03, ry + 0.02, NEST_Z)
			k.at(Vector3(0, ry - DECK - 0.02, 0)); bags(k, Vector3(x0 + 0.1, DECK, NEST_Z + 0.03), Vector3(x1 - 0.1, DECK, NEST_Z + 0.03), 1, 0.2); k.pop()
		var fl := Phys.add_collider(x0, DECK - 0.28, NEST_Z, x1, DECK, 0.0, "metal"); fl.step = true
		# a tin roof on two posts at the wall, leaning out over it (2-N: a mesh of its own, see_in)
		var kr := kit("roofw" if n < 0.0 else "roofe") if more else k
		for s: float in [-1.0, 1.0]:
			var px := n + s * (NEST_W + 0.1); k.paint(green.darkened(0.15), 0.4, 0.6, P); k.slab(px - 0.05, DECK, 0.05, px + 0.05, 7.3, 0.15); Phys.add_collider(px - 0.05, DECK, 0.05, px + 0.05, 7.3, 0.15, "metal").step = true
			kr.paint(green.darkened(0.15), 0.4, 0.6, P); RampartArt.bar(kr, Vector3(px, 6.3, 0.1), Vector3(px, 7.0, -1.2), 0.05); RampartArt.bar(kr, Vector3(px, 7.28, 0.9), Vector3(px, 6.86, -2.5), 0.07)
		kr.paint(Color("6d7467"), 0.5, 0.6, P); var rows: Array = []
		for j in 2:
			var row := PackedVector3Array(); var z := lerpf(1.0, -2.6, float(j))
			for i in 49: var u := i / 48.0; row.push_back(Vector3(lerpf(x0 - 0.35, x1 + 0.35, u), lerpf(7.36, 6.92, float(j)) + 0.022 * sin(u * TAU * 12.0), z))
			rows.push_back(row)
		kr.sheet(rows, Vector3.UP); var rb := Phys.add_collider(x0 - 0.35, 6.95, -2.6, x1 + 0.35, 7.35, 1.0, "metal"); rb.step = true
		if more: roofs.push_back({"box": rb, "mi": null, "cut": 0.0})
		deck_rects.push_back([x0, NEST_Z, x1, THICK])

## (2-N) a nest's front as a low kerb and a pipe rail to its sides: the gun there shoots over them, straight down and along the wall
func _open_nest(k: ArtKit, n: float) -> void:
	var x0 := n - NEST_W; var x1 := n + NEST_W; k.slab(x0, DECK - 0.12, NEST_Z - 0.03, x1, DECK + 0.07, NEST_Z + 0.02, true)
	for q: Array in [[x0, NEST_Z, x1, NEST_Z + 0.05], [x0, NEST_Z, x0 + 0.05, -0.85], [x1 - 0.05, NEST_Z, x1, -0.85]]: bars(q[0], DECK, q[1], q[2], AIR, q[3])
	for s: float in [-1.0, 1.0]:
		var x := n + s * (NEST_W - 0.025)
		k.slab(x - 0.025, DECK - 0.12, NEST_Z, x + 0.025, DECK + 0.07, -0.85, true); k.tube(PackedVector3Array([Vector3(x, DECK + 0.02, NEST_Z + 0.03), Vector3(x, DECK + 0.32, NEST_Z + 0.03), Vector3(x, DECK + 0.34, NEST_Z + 0.06), Vector3(x, DECK + 0.60, -0.87)]), 0.02, 6)

func _stairs() -> void:
	for s: Array in STAIRS:
		var x: float = s[0]; var dir: float = s[1]; var k := kit("stairs" + ("w" if x < 0.0 else "e"))
		for i in 15:   # a crib of timber: each step a box down to the ground
			var a := x + dir * i * STEP_W; var b := a + dir * STEP_W; var h := (i + 1) * STEP_H
			k.paint(Color("7a6a53").darkened(R.randf() * 0.2), 0.0, 0.9, RampartArt.DECK, 2); k.slab(minf(a, b), h - 0.06, DECK_Z, maxf(a, b), h, 7.0)
			k.paint(Color("675b48").darkened(R.randf() * 0.2), 0.0, 0.92, RampartArt.DECK, 1); k.slab(minf(a, b) + 0.004, 0.0, DECK_Z + 0.03, maxf(a, b) - 0.004, h - 0.06, 6.97)
			var c := Phys.add_collider(minf(a, b), 0, DECK_Z, maxf(a, b), h, 7.0, "wood"); c.step = true
			bars(minf(a, b), h, 6.94, maxf(a, b), h + 1.0, 7.0)
		var l0 := x + dir * 6.0; var l1 := x + dir * 8.0; var c2 := Phys.add_collider(minf(l0, l1), 0, DECK_Z, maxf(l0, l1), DECK, 7.0, "wood"); c2.step = true
		k.paint(Color("675b48"), 0.0, 0.92, RampartArt.DECK, 1); k.slab(minf(l0, l1), 0, DECK_Z, maxf(l0, l1), DECK - 0.07, 6.98)
		for j in 10: k.paint(Color("83705a").darkened(R.randf() * 0.2), 0.0, 0.88, RampartArt.DECK); k.slab(minf(l0, l1), DECK - 0.07, DECK_Z + j * 0.3, maxf(l0, l1), DECK - R.randf() * 0.006, DECK_Z + j * 0.3 + 0.288)
		bars(minf(l0, l1), DECK, 6.94, maxf(l0, l1), DECK + 1.02, 7.0); bars(minf(l1, l1 - dir * 0.06), DECK, DECK_Z, maxf(l1, l1 - dir * 0.06), DECK + 1.02, 7.0)
		k.paint(Color("6b6f5a"), 0.4, 0.62, RampartArt.STEEL)   # its rails
		var foot := Vector3(x + dir * 0.2, STEP_H, 6.97); var head := Vector3(l0, DECK, 6.97); var far := Vector3(l1 - dir * 0.03, DECK, 6.97); var back := Vector3(l1 - dir * 0.03, DECK, DECK_Z + 0.05)
		for h: float in [0.52, 1.0]: k.tube(PackedVector3Array([foot + Vector3(0, h, 0), head + Vector3(0, h, 0), far + Vector3(0, h, 0), back + Vector3(0, h, 0)]), 0.022, 6, false)
		for q: Vector3 in [foot, foot.lerp(head, 0.34), foot.lerp(head, 0.67), head, far, far.lerp(back, 0.5), back]: k.at(q); k.cyl(0.024, 0.024, 1.02, 7); k.pop()
		deck_rects.push_back([minf(l0, l1), DECK_Z, maxf(l0, l1), 7.0])

# ---------------- the yard behind it ----------------
## its other three walls, the gate in the back one
func _bounds() -> void:
	panels("back", -YARD_X, -3.5, YARD_Z, 3.7, 0.3, false); panels("back", 3.5, YARD_X, YARD_Z, 3.7, 0.3, false)
	panels("sidew", THICK, YARD_Z, -YARD_X - 0.3, 3.7, 0.3, false, true); panels("sidee", THICK, YARD_Z, YARD_X, 3.7, 0.3, false, true)
	Phys.add_collider(-YARD_X - 0.3, 0, YARD_Z, YARD_X + 0.3, 40, YARD_Z + 0.5, "concrete")
	for s: float in [-1.0, 1.0]: Phys.add_collider(minf(s * YARD_X, s * (YARD_X + 0.4)), 0, THICK, maxf(s * YARD_X, s * (YARD_X + 0.4)), 40, YARD_Z, "concrete")
	var k := kit("gate"); var P := RampartArt.STEEL
	for s: float in [-1.0, 1.0]:
		k.paint(Color("565c4c"), 0.45, 0.62, P); k.slab(minf(0.03 * s, 3.45 * s), 0.12, YARD_Z + 0.06, maxf(0.03 * s, 3.45 * s), 3.6, YARD_Z + 0.12, true)
		k.paint(Color("484d40"), 0.45, 0.62, P)
		for i in 6: var x := s * (0.1 + i * 0.66); k.slab(minf(x, x + s * 0.07), 0.1, YARD_Z - 0.02, maxf(x, x + s * 0.07), 3.62, YARD_Z + 0.06, true)
		for y: float in [0.14, 1.8, 3.5]: k.slab(minf(0.04 * s, 3.45 * s), y, YARD_Z - 0.03, maxf(0.04 * s, 3.45 * s), y + 0.1, YARD_Z + 0.06, true)
		k.paint(Color("8c8e88"), 0.0, 0.9, RampartArt.CONC); k.slab(minf(3.5 * s, 4.1 * s), 0, YARD_Z - 0.15, maxf(3.5 * s, 4.1 * s), 4.2, YARD_Z + 0.45)

func _yard() -> void:
	var k := kit("yard")
	tent(k, -28.0, 20.5, 0.0, Color("6f7355")); tent(k, -18.5, 20.5, 0.0, Color("777a5c"))
	office(k, 25.0, 23.6, Color("8a9094"), 0); office(k, 33.6, 23.6, Color("566a5a"), 1)
	truck(k, 6.5, 22.5, PI * 0.5 + 0.05)
	for q: Array in [[-36.0, 9.0, 1.0], [36.0, 9.0, -1.0], [0.0, 25.4, 0.0]]: light_mast(k, q[0], q[1], q[2])
	drums(k, [[-9.0, 24.5], [-8.3, 24.9], [-8.6, 24.0], [-7.7, 24.3], [14.5, 25.6], [15.2, 25.2], [38.0, 14.5], [38.2, 15.3]])
	# the radio mast, the water tank on its frame, pallets of ammunition, a ring of bags round an empty mortar pit
	k.paint(Color("8a3a2c"), 0.4, 0.65, RampartArt.STEEL)
	for s: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(0, 1.1)]: k.tube(PackedVector3Array([Vector3(37.0 + s.x * 0.28, 0, 25.6 + s.y * 0.28), Vector3(37.0 + s.x * 0.09, 15.0, 25.6 + s.y * 0.09)]), 0.03, 5, false)
	for i in 24: var y := 0.4 + i * 0.6; var q := lerpf(0.26, 0.09, y / 15.0); RampartArt.bar(k, Vector3(37.0 - q, y, 25.6 - q), Vector3(37.0 + q, y + 0.5, 25.6 - q), 0.02); RampartArt.bar(k, Vector3(37.0 + q, y, 25.6 - q), Vector3(37.0, y + 0.5, 25.6 + q), 0.02)
	Phys.add_collider(36.7, 0, 25.3, 37.3, 15, 25.9, "metal")
	k.paint(Color("555b5e"), 0.5, 0.6, RampartArt.STEEL)
	for q: Vector2 in [Vector2(-1.1, -1.1), Vector2(1.1, -1.1), Vector2(1.1, 1.1), Vector2(-1.1, 1.1)]: RampartArt.bar(k, Vector3(-36.5 + q.x, 0, 24.5 + q.y), Vector3(-36.5 + q.x * 0.9, 2.6, 24.5 + q.y * 0.9), 0.1)
	k.slab(-37.7, 2.55, 23.3, -35.3, 2.65, 25.7, true); k.paint(Color("6d7a80"), 0.3, 0.55, RampartArt.STEEL); k.at(Vector3(-36.5, 2.65, 24.5)); k.cyl(1.1, 1.1, 1.7, 20); k.pop()
	Phys.add_collider(-37.7, 0, 23.3, -35.3, 4.35, 25.7, "metal")
	for q: Array in ([[-7.6, 7.2, 0.1], [7.4, 8.0, -0.2], [13.4, 19.6, 0.3]] if more else [[-2.8, 12.4, 0.12], [-1.2, 12.2, -0.06], [20.0, 12.0, 0.4]]): pallet(k, q[0], q[1], q[2])
	for i in 12:
		var a := i / 12.0 * TAU
		if absf(wrapf(a - PI * 0.5, -PI, PI)) < (0.8 if more else 0.45): continue   # (2-N's is wider: the way in behind the gun there)
		var c := Vector3(10.0 + cos(a) * 2.2, 0, 13.6 + sin(a) * 2.2); var t := Vector3(-sin(a), 0, cos(a)) * 0.6; bags(k, c - t, c + t, 4, 0.34); Phys.add_collider(c.x - 0.45, 0, c.z - 0.45, c.x + 0.45, 0.64, c.z + 0.45, "dirt")
	for q: Array in ([[-12.4, 9.4, -9.0, 9.4], [27.6, 18.6, 31.0, 18.6], [-33.0, 18.0, -33.0, 20.6]] if more else [[-24.0, 8.4, -20.6, 8.4], [21.0, 8.4, 24.4, 8.4], [-33.0, 14.0, -33.0, 16.6]]):
		bags(k, Vector3(q[0], 0, q[1]), Vector3(q[2], 0, q[3]), 6, 0.34); Phys.add_collider(minf(q[0], q[2]) - 0.17, 0, minf(q[1], q[3]) - 0.17, maxf(q[0], q[2]) + 0.17, 0.98, maxf(q[1], q[3]) + 0.17, "dirt")
	# what the watch left on the step: ammunition boxes, a folding chair
	for q: Array in [[-31.0, 3.45, 0.1], [-13.2, 3.5, -0.2], [3.4 if more else 2.4, 3.4, 0.15], [13.0, 3.5, 0.3], [30.2, 3.45, -0.1]]:
		var kd := kit("deck" + str(int(floorf((float(q[0]) + 200.0) / 20.0)))); ammo(kd, Vector3(q[0], DECK, q[1]), q[2]); ammo(kd, Vector3(q[0] + 0.05, DECK + 0.2, q[1] - 0.02), q[2] + 0.25)
		Phys.add_collider(q[0] - 0.26, DECK, q[1] - 0.16, q[0] + 0.26, DECK + 0.4, q[1] + 0.16, "metal")

func ammo(k: ArtKit, p: Vector3, yaw: float) -> void:
	k.paint(Color("4f5a3c"), 0.35, 0.62, RampartArt.STEEL); k.at(p, Vector3(0, yaw, 0)); k.slab(-0.23, 0, -0.1, 0.23, 0.16, 0.1); k.slab(-0.24, 0.15, -0.11, 0.24, 0.19, 0.11, true); k.slab(-0.07, 0.19, -0.012, 0.07, 0.215, 0.012, true); k.pop()

func pallet(k: ArtKit, x: float, z: float, yaw: float) -> void:
	k.at(Vector3(x, 0, z), Vector3(0, yaw, 0)); k.paint(Color("8a7860"), 0.0, 0.9, RampartArt.DECK)
	for i in 5: k.slab(-0.6, 0.1, -0.5 + i * 0.22, 0.6, 0.13, -0.36 + i * 0.22, true)
	for i in 3: k.slab(-0.6 + i * 0.53, 0.0, -0.5, -0.46 + i * 0.53, 0.1, 0.5)
	k.paint(Color("5f6847"), 0.05, 0.85, RampartArt.DECK)
	for i in 3:
		for j in 2: k.slab(-0.56, 0.14 + i * 0.27, -0.46 + j * 0.47, 0.56, 0.39 + i * 0.27, -0.01 + j * 0.47)
	k.pop(); Phys.add_collider(x - 0.62, 0, z - 0.55, x + 0.62, 0.94, z + 0.55, "wood")

func drums(k: ArtKit, at: Array) -> void:
	for q: Array in at:
		k.paint([Color("7a3426"), Color("4a5b66"), Color("5e6545")][R.randi() % 3], 0.4, 0.6, RampartArt.STEEL); k.at(Vector3(q[0], 0, q[1]))
		k.lathe(PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.29, 0.0), Vector2(0.29, 0.28), Vector2(0.302, 0.3), Vector2(0.29, 0.32), Vector2(0.29, 0.58), Vector2(0.302, 0.6), Vector2(0.29, 0.62), Vector2(0.29, 0.88), Vector2(0.275, 0.875), Vector2(0.0, 0.87)]), 14, 0.0, TAU, false); k.pop()
		Phys.add_collider(q[0] - 0.27, 0, q[1] - 0.27, q[0] + 0.27, 0.88, q[1] + 0.27, "metal")

## a ridge tent, 5 m by 7 m, its door flap south
func tent(k: ArtKit, x: float, z: float, yaw: float, c: Color) -> void:
	k.at(Vector3(x, 0, z), Vector3(0, yaw, 0)); var hw := 2.6; var hl := 3.6; var wh := 1.5; var ph := 2.8
	k.paint(c, 0.0, 0.95, RampartArt.CANVAS)
	for s: float in [-1.0, 1.0]:
		var rows: Array = []   # the roof sags between its poles
		for j in 7:
			var v := j / 6.0; var zz := lerpf(-hl, hl, v); var sag := 0.07 * sin(v * PI * 3.0) * sin(v * PI * 3.0); var row := PackedVector3Array()
			for i in 5: var t := i / 4.0; row.push_back(Vector3(s * lerpf(0.0, hw + 0.18, t), lerpf(ph, wh - 0.06, t) - sag * sin(t * PI), zz))
			rows.push_back(row)
		k.grid(rows, false, true, [], PackedFloat32Array(), false, Vector3(s * 0.4, 1, 0)); k.grid(rows, false, true, [], PackedFloat32Array(), false, Vector3(-s * 0.4, -1, 0))
		k.quad(Vector3(s * hw, 0, -hl), Vector3(s * hw, 0, hl), Vector3(s * hw, wh, hl), Vector3(s * hw, wh, -hl), Vector3(s, 0, 0))
	for e: float in [-1.0, 1.0]:
		var zz := e * hl * 0.985
		k.quad(Vector3(-hw, 0, zz), Vector3(0, 0, zz), Vector3(0, ph - 0.05, zz), Vector3(-hw, wh, zz), Vector3(0, 0, e)); k.quad(Vector3(0, 0, zz), Vector3(hw, 0, zz), Vector3(hw, wh, zz), Vector3(0, ph - 0.05, zz), Vector3(0, 0, e))
		k.paint(c.darkened(0.55), 0.0, 0.95, RampartArt.CANVAS); k.quad(Vector3(-0.5, 0, zz + e * 0.02), Vector3(0.5, 0, zz + e * 0.02), Vector3(0.16, 2.1, zz + e * 0.02), Vector3(-0.16, 2.1, zz + e * 0.02), Vector3(0, 0, e)); k.paint(c, 0.0, 0.95, RampartArt.CANVAS)
	k.paint(Color("a9a48e"), 0.0, 0.9)
	for s: float in [-1.0, 1.0]:
		for j in 4: var zz := lerpf(-hl + 0.3, hl - 0.3, j / 3.0); k.tube(PackedVector3Array([Vector3(s * (hw + 0.16), wh - 0.06, zz), Vector3(s * (hw + 1.3), 0.02, zz)]), 0.008, 4, false)
	k.pop(); Phys.add_collider(x - hw, 0, z - hl, x + hw, 2.2, z + hl, "wood"); Phys.add_collider(x - 1.2, 2.2, z - hl, x + 1.2, 2.75, z + hl, "wood")

## a site office made of a container: ribbed sides, a door, a window
func office(k: ArtKit, x: float, z: float, c: Color, kind: int) -> void:
	var hx := 3.03; var hz := 1.22; var h := 2.6; k.at(Vector3(x, 0.12, z)); k.paint(c, 0.4, 0.6, RampartArt.STEEL)
	k.slab(-hx, 0, -hz, hx, h, hz)
	for i in 28:
		var a := -hx + 0.14 + i * 0.212
		if kind == 0 and a > -1.4 and a < 0.4 or a > 1.2 and a < 2.4: continue
		k.slab(a, 0.12, -hz - 0.035, a + 0.1, h - 0.12, -hz)
	for i in 28: var a := -hx + 0.14 + i * 0.212; k.slab(a, 0.12, hz, a + 0.1, h - 0.12, hz + 0.035)
	k.paint(c.darkened(0.25), 0.4, 0.6, RampartArt.STEEL); k.slab(1.3, 0.05, -hz - 0.05, 2.25, 2.15, -hz); k.slab(-hx - 0.03, 0, -hz - 0.05, -hx + 0.1, h + 0.02, hz + 0.05); k.slab(hx - 0.1, 0, -hz - 0.05, hx + 0.03, h + 0.02, hz + 0.05)
	if kind == 0: k.slab(-1.35, 0.95, -hz - 0.05, 0.35, 2.05, -hz); k.paint(Color("20282c"), 0.0, 0.1, RampartArt.GLASS); k.slab(-1.27, 1.02, -hz - 0.06, 0.27, 1.98, -hz - 0.04)
	k.paint(Color("7c7f7a"), 0.0, 0.9, RampartArt.CONC); k.slab(-hx + 0.2, -0.12, -hz + 0.1, -hx + 0.7, 0.0, hz - 0.1); k.slab(hx - 0.7, -0.12, -hz + 0.1, hx - 0.2, 0.0, hz - 0.1)
	k.pop(); Phys.add_collider(x - hx, 0, z - hz, x + hx, h + 0.12, z + hz, "metal")

func wheel(k: ArtKit, p: Vector3, r: float, w: float, side := 1.0) -> void:
	k.at(p, Vector3(0, 0, PI * 0.5)); k.paint(Color("201f1d"), 0.0, 0.92)
	k.lathe(PackedVector2Array([Vector2(r * 0.6, -w * 0.5), Vector2(r * 0.94, -w * 0.5), Vector2(r, -w * 0.32), Vector2(r, w * 0.32), Vector2(r * 0.94, w * 0.5), Vector2(r * 0.6, w * 0.5)]), 16, 0.0, TAU, false)
	k.paint(Color("5c5f58"), 0.5, 0.6, RampartArt.STEEL)
	for s: float in [-1.0, 1.0]: k.lathe(PackedVector2Array([Vector2(0.0, s * w * 0.28), Vector2(r * 0.3, s * w * 0.3), Vector2(r * 0.36, s * w * 0.4), Vector2(r * 0.61, s * w * 0.46)] if s > 0.0 else [Vector2(r * 0.61, s * w * 0.46), Vector2(r * 0.36, s * w * 0.4), Vector2(r * 0.3, s * w * 0.3), Vector2(0.0, s * w * 0.28)]), 12, 0.0, TAU, false)
	k.pop()

## an army lorry, its bed under canvas; its nose the way of -z before it is turned
func truck(k: ArtKit, x: float, z: float, yaw: float) -> void:
	k.at(Vector3(x, 0, z), Vector3(0, yaw, 0)); var c := Color("5a6147"); var P := RampartArt.STEEL
	k.paint(c.darkened(0.45), 0.4, 0.7, P); k.slab(-0.45, 0.72, -3.3, 0.45, 0.95, 3.5, true)
	k.paint(c, 0.3, 0.62, P)
	k.at(Vector3(0, 0, -2.45), Vector3(0, PI * 0.5, 0)); k.extrude(PackedVector2Array([Vector2(-0.95, 0.85), Vector2(1.15, 0.85), Vector2(1.15, 1.55), Vector2(0.45, 1.68), Vector2(0.2, 2.5), Vector2(-0.85, 2.55), Vector2(-0.95, 2.4)]), 2.1, 0.05, 2); k.pop()
	k.paint(Color("1c2326"), 0.0, 0.1, RampartArt.GLASS)
	k.at(Vector3(0, 2.07, -2.795), Vector3(-0.295, 0, 0)); k.slab(-0.9, -0.33, -0.03, 0.9, 0.33, 0.012, true); k.pop()
	for s: float in [-1.0, 1.0]: k.slab(minf(s * 1.04, s * 1.06), 1.75, -2.5, maxf(s * 1.04, s * 1.06), 2.36, -1.75, true)
	k.paint(c.darkened(0.3), 0.3, 0.65, P); k.slab(-1.1, 0.68, -3.72, 1.1, 0.9, -3.58, true)
	for s: float in [-1.0, 1.0]: k.slab(minf(s * 0.55, s * 1.12), 0.95, -3.5, maxf(s * 0.55, s * 1.12), 1.08, -2.5, true); k.at(Vector3(s * 0.78, 1.25, -3.6), Vector3(PI * 0.5, 0, 0)); k.paint(Color("d8d4c0"), 0.1, 0.2, RampartArt.GLASS); k.cyl(0.1, 0.1, 0.04, 12); k.pop(); k.paint(c.darkened(0.3), 0.3, 0.65, P)
	k.paint(c, 0.25, 0.7, P); k.slab(-1.15, 1.0, -1.35, 1.15, 1.75, 3.6, true)
	k.paint(Color("696c50"), 0.0, 0.95, RampartArt.CANVAS); var rows: Array = []
	for j in 9:
		var v := j / 8.0; var row := PackedVector3Array(); var sag := 0.05 * absf(sin(v * PI * 4.0))
		for i in 11: var a := PI * i / 10.0; row.push_back(Vector3(cos(a) * 1.18, 1.72 + (pow(sin(a), 0.6) * 1.35 - sag * sin(a)), lerpf(-1.35, 3.62, v)))
		rows.push_back(row)
	k.sheet(rows, Vector3.UP)
	for e: float in [-1.35, 3.6]: var ring := PackedVector3Array(rows[0 if e < 0.0 else 8]); k.cap(ring, Vector3(0, 1.8, 1.0))
	for q: Vector2 in [Vector2(-0.92, -2.55), Vector2(0.92, -2.55), Vector2(-0.92, 1.1), Vector2(0.92, 1.1), Vector2(-0.92, 2.3), Vector2(0.92, 2.3)]: wheel(k, Vector3(q.x, 0.52, q.y), 0.52, 0.34)
	k.pop(); Phys.add_collider(x - 3.75, 0, z - 1.25, x + 3.75, 2.9, z + 1.25, "metal")

## a lamp tower on its trailer (off: it is day), its lamps turned over the wall. In 2-N, at dusk, they are lit, and every other
## one of them is turned round to the yard ((다음 버전))
func light_mast(k: ArtKit, x: float, z: float, lean: float) -> void:
	k.at(Vector3(x, 0, z)); var P := RampartArt.STEEL
	k.paint(Color("a5862f"), 0.35, 0.6, P); k.slab(-0.55, 0.42, -0.8, 0.55, 1.25, 0.8, true); k.paint(Color("3b3e3c"), 0.4, 0.7, P); k.slab(-0.6, 0.3, -1.1, 0.6, 0.42, 1.1, true); k.slab(-0.05, 0.3, 1.1, 0.05, 0.38, 1.9, true)
	for s: float in [-1.0, 1.0]: wheel(k, Vector3(s * 0.7, 0.32, 0), 0.32, 0.18)
	k.paint(Color("8b8f8e"), 0.6, 0.5, P); k.slab(-0.06, 1.25, -0.06, 0.06, 4.6, 0.06, true); k.slab(-0.04, 4.6, -0.04, 0.04, 7.6, 0.04, true); k.slab(-0.8, 7.5, -0.05, 0.8, 7.58, 0.05, true)
	for i in 4:
		var at := Vector3(-0.66 + i * 0.44, 7.78, -0.05); var turn := Vector3(-0.35, lean * 0.3, 0) if not more or i % 2 == 0 else Vector3(-0.5, PI - lean * 0.5, 0)
		k.at(at, turn); k.paint(Color("33373a"), 0.4, 0.6, P); k.slab(-0.19, -0.16, -0.02, 0.19, 0.16, 0.1, true); k.paint(Color("dfe2dc"), 0.0, 0.15, RampartArt.GLASS); k.slab(-0.165, -0.135, -0.035, 0.165, 0.135, -0.02, true); k.pop()
		if more: lit.push_back(Transform3D(Basis.from_euler(turn), Vector3(x, 0, z) + at))
	k.pop(); Phys.add_collider(x - 0.65, 0, z - 1.1, x + 0.65, 1.3, z + 1.1, "metal"); Phys.add_collider(x - 0.07, 1.3, z - 0.07, x + 0.07, 7.6, z + 0.07, "metal")
	if more: world.lamps.push_back({"x": x - lean * 1.2, "y": 7.3, "z": z})

## 2-N's lamps, lit: their glass, and a glow over each
func _lamps() -> void:
	var face := ArtKit.new(); face.slab(-0.165, -0.135, -0.05, 0.165, 0.135, -0.036, true); var a := Gfx.multimesh(face.mesh(), lit); a.material_override = Gfx.unlit(Color(1.0, 0.86, 0.62)); a.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; a.name = "Lit"; G.add_child(a)
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_texture = Gfx.glow_tex(Color(1, 0.93, 0.78, 0.85), Color(1, 0.7, 0.36, 0.16)); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; m.disable_fog = true; m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED; var q := QuadMesh.new(); q.size = Vector2(1.7, 1.7); var out: Array = []
	for t: Transform3D in lit: out.push_back(Transform3D(Basis.IDENTITY, t * Vector3(0, 0, -0.16)))
	var g := Gfx.multimesh(q, out); g.material_override = Gfx.see_through(m); g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; g.name = "Glow"; G.add_child(g)

# ---------------- the field ----------------
func _field() -> void:
	var k := kit("field")
	car(k, -30.5, -43.0, 2.3, 0, Color("5d6a4b")); car(k, 14.5, -50.0, -0.7, 1, Color("8d8f8c")); car(k, 33.0, -60.0, 1.75, 2, Color("6e4a3c")); car(k, -12.0, -71.0, 0.5, 1, Color("4c5a66")); car(k, -52.0, -30.0, 0.9, 2, Color("7c7a70"))
	hut(k, 27.5, -74.0, 0.25); hut(k, -42.0, -80.0, -0.4)
	# steel hedgehogs, tyres, spoil and broken concrete
	for q: Array in [[-38.0, -22.0], [-33.5, -25.0], [-20.5, -27.0], [-15.5, -24.0], [-2.0, -29.0], [3.5, -26.0], [18.5, -24.5], [23.0, -28.0], [37.0, -23.5], [42.0, -27.0]]: hedgehog(k, q[0] + R.randf_range(-1, 1), q[1] + R.randf_range(-1, 1))
	for i in 9:
		var x := R.randf_range(-48, 48); var z := R.randf_range(-64, -14); k.at(Vector3(x, 0.11, z), Vector3(0, R.randf() * TAU, 0)); k.paint(Color("232220"), 0.0, 0.95); k.torus(0.3, 0.11, 14, 7); k.pop()
	for i in 46:   # rubble along the wall's foot, and here and there
		var by := i < 30; var x := R.randf_range(-39, 39) if by else R.randf_range(-55, 55); var z := -R.randf_range(0.9, 3.4) if by else -R.randf_range(6, 60); var s := R.randf_range(0.08, 0.26) * (1.0 if by else 1.5)
		k.paint(Color("8a8b84").darkened(R.randf() * 0.2), 0.0, 0.95, RampartArt.CONC); k.at(Vector3(x, s * 0.3, z), Vector3(R.randf() * 0.7, R.randf() * TAU, R.randf() * 0.7)); k.rbox(Vector3(s * 1.5, s, s * 1.2), Vector3.ZERO, s * 0.16, 1); k.pop()
	# the low wall of the old depot across the far side, with the gaps they come through
	for q: Array in [[-74, -46], [-40, -22], [-15, 6], [12, 31], [38, 74]]:
		var a: float = q[0]
		while a < float(q[1]):
			k.paint(Color("8f908a").darkened(R.randf() * 0.12), 0.0, 0.92, RampartArt.CONC); k.slab(a, 0, -96.3, minf(a + 3.0, q[1]) - 0.03, 2.1 + R.randf_range(-0.05, 0.05), -96.0); a += 3.0
		Phys.add_collider(q[0], 0, -96.3, q[1], 2.1, -96.0, "concrete")
	for i in 6:   # poles along the road, their wires down
		var x := -58.0 + i * 24.0; var z := -84.0 + 3.0 * sin(i * 2.0); k.paint(Color("5b4c3c"), 0.0, 0.95, RampartArt.DECK, 1); k.at(Vector3(x, 0, z), Vector3(R.randf_range(-0.06, 0.06), 0, R.randf_range(-0.09, 0.09))); k.cyl(0.14, 0.1, 8.2, 7); k.slab(-1.0, 7.3, -0.06, 1.0, 7.44, 0.06, true); k.pop(); rocks.push_back([x, z, 0.5])

func hedgehog(k: ArtKit, x: float, z: float) -> void:
	k.paint(Color("5b4335"), 0.5, 0.75, RampartArt.STEEL); k.at(Vector3(x, 0.55, z), Vector3(0.62, R.randf() * TAU, 0.78)); var l := 0.85
	RampartArt.ibeam(k, Vector3(-l, 0, 0), Vector3(l, 0, 0), 0.14, 0.12); RampartArt.ibeam(k, Vector3(0, -l, 0), Vector3(0, l, 0), 0.14, 0.12, Vector3.BACK); RampartArt.ibeam(k, Vector3(0, 0, -l), Vector3(0, 0, l), 0.14, 0.12); k.pop()
	rocks.push_back([x, z, 0.95]); Phys.add_collider(x - 0.35, 0, z - 0.35, x + 0.35, 1.0, z + 0.35, "metal")

## a car left where it stopped: 0 a jeep, 1 a pickup, 2 an estate; its nose the way of -z before it is turned
func car(k: ArtKit, x: float, z: float, yaw: float, kind: int, c: Color) -> void:
	k.at(Vector3(x, R.randf_range(-0.06, 0.0), z), Vector3(R.randf_range(-0.02, 0.02), yaw, R.randf_range(-0.03, 0.03))); var P := RampartArt.STEEL; k.paint(c, 0.35, 0.55, P)
	var W := 1.72; var prof: Array   # (its side: forward is +x here)
	match kind:
		0: prof = [Vector2(-1.75, 0.5), Vector2(1.75, 0.5), Vector2(1.75, 0.95), Vector2(0.75, 1.08), Vector2(0.4, 1.82), Vector2(-1.7, 1.86), Vector2(-1.75, 1.0)]
		1: prof = [Vector2(-2.6, 0.5), Vector2(2.4, 0.5), Vector2(2.42, 0.92), Vector2(1.15, 1.06), Vector2(0.6, 1.72), Vector2(-0.55, 1.76), Vector2(-0.75, 1.12), Vector2(-2.6, 1.1)]
		_: prof = [Vector2(-2.3, 0.45), Vector2(2.3, 0.45), Vector2(2.32, 0.88), Vector2(1.1, 1.0), Vector2(0.45, 1.6), Vector2(-1.9, 1.62), Vector2(-2.3, 1.05)]
	k.at(Vector3.ZERO, Vector3(0, PI * 0.5, 0)); k.extrude(PackedVector2Array(prof), W, 0.06, 2); k.pop()
	k.paint(Color("1a2023"), 0.0, 0.1, RampartArt.GLASS)
	var a: Vector2 = prof[3]; var b: Vector2 = prof[4]; var mid := (a + b) * 0.5; var ang := atan2(b.x - a.x, b.y - a.y)
	k.at(Vector3(0, mid.y, -mid.x), Vector3(-ang, 0, 0)); k.slab(-W * 0.43, -a.distance_to(b) * 0.4, -0.035, W * 0.43, a.distance_to(b) * 0.4, 0.0, true); k.pop()
	var rear: float = -0.5 if kind == 1 else (-1.55 if kind == 0 else -1.75)
	for s: float in [-1.0, 1.0]:
		var q0 := -b.x + 0.08; var q1 := -rear
		for j in (1 if kind == 1 else 2): var za := lerpf(q0, q1, j * 0.52); var zb := lerpf(q0, q1, 1.0 if kind == 1 else (j + 1) * 0.5 - 0.02); k.slab(minf(s * W * 0.5, s * (W * 0.5 + 0.012)), a.y + 0.04, za, maxf(s * W * 0.5, s * (W * 0.5 + 0.012)), b.y - 0.12, zb, true)
	if kind == 1: k.paint(c.darkened(0.6), 0.3, 0.8, P); k.slab(-W * 0.42, 1.09, 0.82, W * 0.42, 1.115, 2.52)
	k.paint(c.darkened(0.5), 0.4, 0.7, P); var nose: float = (prof[1] as Vector2).x; k.slab(-W * 0.5, 0.46, -nose - 0.08, W * 0.5, 0.66, -nose + 0.02, true); k.slab(-W * 0.5, 0.46, 1.72 if kind == 0 else 2.27, W * 0.5, 0.66, 1.82 if kind == 0 else (2.66 if kind == 1 else 2.37), true)
	var f := nose - 0.72; var r := 0.4 if kind == 0 else 0.35
	for s: float in [-1.0, 1.0]: wheel(k, Vector3(s * (W * 0.5 - 0.06), r - 0.03, -f), r, 0.24); wheel(k, Vector3(s * (W * 0.5 - 0.06), r - 0.03, f + (0.05 if kind == 0 else -0.1)), r, 0.24)
	k.pop(); rocks.push_back([x, z, 2.3])
	var ex := absf(cos(yaw)) * 0.9 + absf(sin(yaw)) * 2.2; var ez := absf(sin(yaw)) * 0.9 + absf(cos(yaw)) * 2.2; Phys.add_collider(x - ex * 0.85, 0, z - ez * 0.85, x + ex * 0.85, 1.5, z + ez * 0.85, "metal")

func hut(k: ArtKit, x: float, z: float, yaw: float) -> void:
	k.at(Vector3(x, 0, z), Vector3(0, yaw, 0)); k.paint(Color("7a7468"), 0.3, 0.7, RampartArt.STEEL); k.slab(-3.0, 0, -1.2, 3.0, 2.5, 1.2)
	k.paint(Color("5c5a52"), 0.3, 0.75, RampartArt.STEEL); k.slab(-3.15, 2.5, -1.35, 3.15, 2.62, 1.35, true)
	for i in 26: k.slab(-2.95 + i * 0.228, 0.05, 1.2, -2.85 + i * 0.228, 2.45, 1.23)
	k.paint(Color("262422"), 0.0, 0.9); k.slab(0.8, 0.0, 1.2, 1.7, 2.0, 1.25)
	k.pop(); rocks.push_back([x, z, 3.6]); Phys.add_collider(x - 2.8, 0, z - 1.6, x + 2.8, 2.6, z + 1.6, "metal")

## past all of it: the tree line, thick to the north, thinner behind the yard, and the depot's sheds
func _far() -> void:
	var k := kit("far")
	for i in 210:
		var x := R.randf_range(-190, 190); var z := -R.randf_range(122, 172) - absf(x) * 0.05; RampartArt.tree(k, x, z, R.randf_range(8.0, 14.0), R)
	for i in 60: var s := 1.0 if i % 2 else -1.0; RampartArt.tree(k, s * R.randf_range(88, 150), R.randf_range(-118, -8), R.randf_range(7.0, 12.5), R)
	for i in 70: RampartArt.tree(k, R.randf_range(-130, 130), R.randf_range(48, 96), R.randf_range(8.0, 13.0), R)
	for q: Array in [[-66.0, -128.0, 30.0, 7.0], [58.0, -132.0, 24.0, 8.5], [6.0, -138.0, 36.0, 6.0]]:
		k.paint(Color("858782"), 0.1, 0.85, RampartArt.CONC); k.slab(q[0] - q[2] * 0.5, 0, q[1] - 8.0, q[0] + q[2] * 0.5, q[3], q[1] + 8.0); k.paint(Color("6a665e"), 0.3, 0.8, RampartArt.STEEL); k.slab(q[0] - q[2] * 0.5 - 0.6, q[3], q[1] - 8.6, q[0] + q[2] * 0.5 + 0.6, q[3] + 0.5, q[1] + 8.6)

## dry grass: thick in the drifts by the wall's foot and out along the edges, thin where they run
func _grass() -> void:
	var meshes := [RampartArt.tuft(10, 1), RampartArt.tuft(8, 2), RampartArt.tuft(12, 3)]; var xf := [[], [], []]
	for i in 1500:
		var near := i < 420; var x := R.randf_range(-44, 44) if near else R.randf_range(-70, 70); var z := -absf(R.randfn(0.0, 1.6)) - 0.8 if near else -R.randf_range(4.0, 95.0)
		if near and ZONES.any(func(q: float) -> bool: return absf(x - q) < 3.2) and R.randf() < 0.75: continue
		var s := R.randf_range(0.7, 1.35); (xf[i % 3] as Array).push_back(Transform3D(Basis(Vector3.UP, R.randf() * TAU).scaled(Vector3(s, s * R.randf_range(0.8, 1.3), s)), Vector3(x, 0, z)))
	for i in 3:
		var mm := Gfx.multimesh(meshes[i], xf[i]); mm.material_override = RampartArt.mat(); mm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; G.add_child(mm)

## the crates: an antidote in each, four up on the step, the rest about the yard
func _crates() -> void:
	var at := [[-34.4, 3.2, DECK], [-6.6, 3.2, DECK], [6.6, 3.2, DECK], [34.4, 3.2, DECK],
		[-23.0, 11.0, 0.0], [-13.2, 12.4, 0.0], [-5.6, 17.5, 0.0], [3.0, 17.0, 0.0], [15.6, 16.0, 0.0], [24.0, 13.6, 0.0], [31.0, 17.4, 0.0], [-33.0, 11.4, 0.0], [-23.2, 24.6, 0.0], [18.8, 24.6, 0.0]]
	if more: at = [[-29.0, 3.2, DECK], [-6.6, 3.2, DECK], [6.6, 3.2, DECK], [29.0, 3.2, DECK], [-14.0, 11.0, 0.0], [-13.0, 17.6, 0.0], [-5.6, 23.6, 0.0], [14.6, 17.6, 0.0], [32.6, 13.0, 0.0], [31.0, 20.6, 0.0], [-36.6, 13.6, 0.0], [-23.2, 24.6, 0.0], [18.8, 24.6, 0.0], [6.0, 18.4, 0.0]]
	world._place_crates(G, at.size(), func() -> Array: return at.pop_front(), func(_x: float, _z: float, _y: float) -> bool: return true, true)
	for c: Dictionary in world.crates:
		if float(c.y) > 1.0: deck_crates.push_back(c)

# ---------------- the fight ----------------
func populate(put: Callable, SR: World.Rng) -> void:
	horde = Endless.new() if more else Horde.new(); horde.setup(self, enemies, player, fx, game); enemies.horde = horde; horde.populate(put, SR)

func update(dt: float) -> void:
	if horde != null: ground_mat.set_shader_parameter("soak", horde.soak())
	if gates != null: gates.update(dt)
	if posts != null: posts.idle(dt)
