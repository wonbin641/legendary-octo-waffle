class_name Airbase
extends RefCounted
## Stage 최종장1's place ((다음 버전), the owner's: "강릉 공군 기지에서 적 항공기들이 관찰되고 대규모 폭격 후 드론공습이
## 시작되는것이 한 30초간나오고 각종드론을막는스테이지이다"): an air base by the East Sea early in the morning, seen from the
## earth hill the Vulcan stands on, which the player never leaves. Runway, taxiway and apron lie before it, the sea behind
## them, the mountains at its back. Six of the buildings are what the raid is after, each with its health; the big hangars,
## the jets on the apron and the runway are what the first bombing takes (BOMBS: where and when; the film plays it, and a
## skipped film sets it done). A made-up base: its lie, its size and its buildings are nobody's.
##
## (u, v) is the base's own reckoning: AirbaseArt.A.

## what the raid is after: where it stands (u, v), which way it faces, how much it can take, how far round it a hit counts
const ASSETS := [
	{"k": "tower", "n": "관제탑", "u": -112.0, "v": -44.0, "yaw": 0.0, "hp": 100.0, "r": 12.0, "h": 28.0, "mid": 17.0},
	{"k": "shelter", "n": "엄체호", "u": 104.0, "v": -46.0, "yaw": 0.0, "hp": 100.0, "r": 15.0, "h": 9.0, "mid": 5.0},
	{"k": "radar", "n": "레이더", "u": 146.0, "v": 26.0, "yaw": 0.4, "hp": 100.0, "r": 11.0, "h": 21.0, "mid": 12.0},
	{"k": "fuel", "n": "유류고", "u": -150.0, "v": 34.0, "yaw": 0.1, "hp": 100.0, "r": 19.0, "h": 10.0, "mid": 5.0},
	{"k": "office", "n": "작전본부", "u": -66.0, "v": 122.0, "yaw": PI, "hp": 100.0, "r": 20.0, "h": 12.0, "mid": 6.0},
	{"k": "store", "n": "탄약고", "u": 78.0, "v": 132.0, "yaw": PI, "hp": 100.0, "r": 20.0, "h": 7.0, "mid": 4.0}]
const HANGARS := [[-186.0, -36.0, "8fa1aa"], [-262.0, -36.0, "a4a796"], [206.0, -36.0, "8fa1aa"], [282.0, -36.0, "a4a796"]]
## the first bombing: [when (0..1 of it), u, v, how big]. Sticks of bombs from the left to the right along the runway and
## taxiway, then the hangars and the apron, the last one by the gun's hill
const BOMBS := [
	[0.02, -430.0, -214.0, 1.0], [0.05, -385.0, -206.0, 1.0], [0.08, -338.0, -212.0, 1.1], [0.11, -292.0, -203.0, 1.0], [0.14, -246.0, -211.0, 1.0], [0.17, -200.0, -207.0, 1.1], [0.20, -154.0, -214.0, 1.0], [0.23, -108.0, -205.0, 1.0],
	[0.26, -262.0, -40.0, 1.5], [0.29, -60.0, -211.0, 1.1], [0.31, -186.0, -34.0, 1.5], [0.33, -12.0, -206.0, 1.0], [0.36, 36.0, -213.0, 1.1], [0.39, 84.0, -207.0, 1.0], [0.42, 132.0, -212.0, 1.0], [0.45, -152.0, -112.0, 0.9],
	[0.47, 180.0, -204.0, 1.1], [0.50, -100.0, -118.0, 0.9], [0.52, 228.0, -211.0, 1.0], [0.55, 206.0, -38.0, 1.5], [0.57, 60.0, -148.0, 0.9], [0.60, 98.0, -116.0, 0.9], [0.63, 282.0, -32.0, 1.5], [0.66, 152.0, -112.0, 0.9],
	[0.70, -20.0, -140.0, 1.0], [0.74, 24.0, -108.0, 1.0], [0.79, -34.0, -92.0, 1.0], [0.84, 330.0, 40.0, 1.0], [0.88, -300.0, 70.0, 1.0], [0.93, 14.0, -66.0, 1.2]]
const JET_V := -108.0
const JETS := [[-127.0, 0.35], [-101.0, 0.0], [-75.0, 0.0], [75.0, 0.0], [101.0, 0.55], [127.0, 0.0], [153.0, 0.62], [-153.0, 0.44]]      # the parked ones, along the apron: where, and when in the bombing each is hit (0: it stays whole)
const RING := 4.5; const BAG_ROWS := 4; const GAP := -2.375          # the sandbags round the gun: how far, how many high; the way out of them, toward the Singung's ledge (an angle)

var world: World; var G: Node3D
var player: Player = null; var game = null; var enemies: Enemies = null; var fx: Fx = null
var R := RandomNumberGenerator.new()
var ground_mat: ShaderMaterial; var sea_mat: ShaderMaterial; var sky_mat: ShaderMaterial
var assets: Array = []             # [{k, n, at, hp, max, r, h, mid, whole, ruin, down, hurt_t}]
var hangars: Array = []            # [{at, whole, ruin, down, t}]
var jets: Array = []               # [{at, whole, ruin, down, t}]
var struck := 0.0                  # how far the first bombing has got (0..1; 1: done)
var kits := {}
var gun: VulcanArt.Rig = null; var crew: SingungArt.Rig = null; var raid: AirRaid = null
var boom: AirBoom = null
var t := 0.0

func kit(n: String) -> ArtKit:
	if not kits.has(n): kits[n] = ArtKit.new()
	return kits[n]
## what follows goes at (u, v) of the base, turned by a
func put(k: ArtKit, u: float, v: float, a := 0.0, y := 0.0) -> void: k.push(Transform3D(Basis(Vector3.UP, a - AirbaseArt.TURN), AirbaseArt.A(u, v, y)))
static func top() -> float: return AirbaseArt.HILL + AirbaseArt.PAD

func build(w: World, group: Node3D, S: Dictionary) -> void:
	world = w; G = group; R.seed = int(S.seed)
	Phys.set_world_size(60.0); Phys.set_nav(24, 1.0)
	boom = AirBoom.new(); G.add_child(boom); boom.setup(S, World.shadow_map_size < 2048)
	_ground(); _sea(); _buildings(); _far_side(); _trees(); _hilltop(); _pictures()
	Phys.index_colliders(); Phys.nav_mask = func(_x: float, _z: float) -> bool: return true; Phys.build_nav()
	w.start = {"x": 0.0, "z": 0.0, "yaw": 0.0, "y": top()}; w.spawns.clear()

static func _show(mi, on: bool) -> void: if mi != null: mi.visible = on

# ---------------- the ground, the sea ----------------
func _ground() -> void:
	ground_mat = AirbaseArt.ground()
	var rr := PackedFloat32Array([0.0, 1.5, 3.0, 3.3, 3.55, 3.8, 4.5, 6.0, 7.5, 8.5]); var r := 9.25
	while r < 20.0: rr.push_back(r); r += 0.9
	while r < 44.0: rr.push_back(r); r += 2.2
	while r < 2650.0: rr.push_back(r); r *= 1.19
	rr.push_back(2650.0)
	var n := 160; var vs := PackedVector3Array(); var idx := PackedInt32Array()
	for i in rr.size():
		for j in n: vs.push_back(_land(cos(TAU * j / n) * rr[i], sin(TAU * j / n) * rr[i]))
	for i in rr.size() - 1:
		for j in n:
			var a := i * n + j; var b := i * n + (j + 1) % n; idx.append_array([a, a + n, b + n, a, b + n, b])
	_field(vs, idx, "Field")
	# the shore, cut finer: from the water in over the dune
	vs = PackedVector3Array(); idx = PackedInt32Array(); var ds := [-70.0, -30.0, -12.0, -4.0, 0.0, 4.0, 9.0, 15.0, 21.0, 26.0, 30.0, 34.0, 38.0, 42.0, 46.0, 51.0, 57.0, 63.0, 90.0, 170.0]; var m := 300
	for i in m + 1:
		var u := -1700.0 + 3500.0 * i / m
		for d: float in ds: var p := AirbaseArt.A(u, AirbaseArt.shore(u) + d); p.y = AirbaseArt.lay(p.x, p.z); vs.push_back(p)
	var c := ds.size()
	for i in m:
		for j in c - 1: var a := i * c + j; idx.append_array([a, a + c + 1, a + c, a, a + 1, a + c + 1])
	_field(vs, idx, "Shore")
func _land(x: float, z: float) -> Vector3:
	var q := AirbaseArt.uv(Vector3(x, 0, z)); var d := q.y - AirbaseArt.shore(q.x)
	return Vector3(x, -9.0 if d < 64.0 and x * x + z * z > 2500.0 else AirbaseArt.lay(x, z), z)
func _field(vs: PackedVector3Array, idx: PackedInt32Array, name: String) -> void:
	var ns := PackedVector3Array()
	for p in vs:
		var e := 0.4 if Vector2(p.x, p.z).length() < 60.0 else 2.0
		ns.push_back(Vector3(AirbaseArt.lay(p.x - e, p.z) - AirbaseArt.lay(p.x + e, p.z), 2.0 * e, AirbaseArt.lay(p.x, p.z - e) - AirbaseArt.lay(p.x, p.z + e)).normalized())
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = vs; arr[Mesh.ARRAY_NORMAL] = ns; arr[Mesh.ARRAY_INDEX] = _up(vs, idx)
	var am := ArrayMesh.new(); am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); var mi := MeshInstance3D.new(); mi.mesh = am; mi.material_override = ground_mat; mi.name = name; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; G.add_child(mi)
## every face turned to be seen from above
static func _up(vs: PackedVector3Array, idx: PackedInt32Array) -> PackedInt32Array:
	for i in range(0, idx.size(), 3):
		if (vs[idx[i + 2]] - vs[idx[i]]).cross(vs[idx[i + 1]] - vs[idx[i]]).y < 0.0: var q := idx[i + 1]; idx[i + 1] = idx[i + 2]; idx[i + 2] = q
	return idx
func _sea() -> void:
	sea_mat = AirbaseArt.sea(world.style); var vs := PackedVector3Array(); var ns := PackedVector3Array(); var idx := PackedInt32Array(); var ds := [14.0, 0.0, -60.0, -200.0, -520.0, -1200.0, -2300.0]; var m := 90; var c := ds.size()
	for i in m + 1:
		var u := -2700.0 + 5400.0 * i / m
		for d: float in ds: var p := AirbaseArt.A(u, AirbaseArt.shore(u) + d if d > -900.0 else -398.0 + d); p.y = -1.2; vs.push_back(p); ns.push_back(Vector3.UP)
	for i in m:
		for j in c - 1: var a := i * c + j; idx.append_array([a, a + 1, a + c + 1, a, a + c + 1, a + c])
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = vs; arr[Mesh.ARRAY_NORMAL] = ns; arr[Mesh.ARRAY_INDEX] = _up(vs, idx)
	var am := ArrayMesh.new(); am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); var mi := MeshInstance3D.new(); mi.mesh = am; mi.material_override = sea_mat; mi.name = "Sea"; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; G.add_child(mi)

# ---------------- what stands on it ----------------
func _node(k: ArtKit, name: String, two := false) -> MeshInstance3D:
	var mi := k.node(AirbaseArt.solid(false, two), G, name); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; return mi
func _buildings() -> void:
	for a: Dictionary in ASSETS:
		var k := ArtKit.new(); put(k, a.u, a.v, a.yaw); var q := ArtKit.new(); put(q, a.u, a.v, a.yaw)
		match a.k:
			"tower": BaseKit.tower(k); BaseKit.tower_ruin(q, R)
			"shelter": BaseKit.shelter(k); BaseKit.shelter_ruin(q, R)
			"radar": BaseKit.radar(k); BaseKit.radar_ruin(q, R)
			"fuel": BaseKit.fuel(k); BaseKit.fuel_ruin(q, R)
			"office": BaseKit.office(k); BaseKit.office_ruin(q, R)
			"store": BaseKit.store(k); BaseKit.store_ruin(q, R)
		var e := {"k": a.k, "n": a.n, "at": AirbaseArt.A(a.u, a.v), "hp": a.hp, "max": a.hp, "r": a.r, "h": a.h, "mid": a.mid, "whole": _node(k, "Whole_" + a.k), "ruin": _node(q, "Ruin_" + a.k, true), "down": false, "hurt": 0.0}
		_show(e.ruin, false); assets.push_back(e)
	for h: Array in HANGARS:
		var k := ArtKit.new(); put(k, h[0], h[1]); BaseKit.hangar(k, Color(h[2]), 0.45); var q := ArtKit.new(); put(q, h[0], h[1]); BaseKit.hangar_ruin(q, R)
		var e := {"at": AirbaseArt.A(h[0], h[1]), "whole": _node(k, "Hangar"), "ruin": _node(q, "HangarBurnt", true), "down": false, "t": _when(h[0], h[1], 40.0)}; _show(e.ruin, false); hangars.push_back(e)
	# the two other shelters, and what nobody bombs
	var o := kit("rest")
	for u: float in [66.0, 142.0]: put(o, u, -46.0); BaseKit.shelter(o); o.pop()
	put(o, 30.0, 150.0); BaseKit.water(o); o.pop()
	for b: Array in [[-210.0, 96.0, 0.0, "3c6188"], [-210.0, 122.0, 0.0, "3c6188"], [-150.0, 178.0, 0.0, "4f6b52"], [160.0, 96.0, 0.0, "3c6188"], [206.0, 150.0, PI / 2, "4f6b52"], [-20.0, 196.0, 0.0, "3c6188"], [92.0, 196.0, 0.0, "7a4636"]]: put(o, b[0], b[1], b[2]); BaseKit.barrack(o, Color(b[3])); o.pop()
	var ms := kit("masts")
	for u: float in [-300.0, -224.0, -148.0, -66.0, 66.0, 168.0, 244.0, 320.0]: put(ms, u, -66.0); BaseKit.mast(ms); ms.pop()
	for n: String in kits: _node(kits[n], "Base_" + n)
	kits.clear()
	# the jets on the apron
	var jw := JetNear.plain(); var jr := JetArt.wreck(); var glass := JetNear.glass(); var lie := PackedVector2Array()      # (where each stands and how it is turned, for the ground's shader)
	for j: Array in JETS:
		var at := AirbaseArt.A(j[0], JET_V); var turn := R.randf_range(-0.05, 0.05); var tf := Transform3D(Basis(Vector3.UP, PI - AirbaseArt.TURN + turn), at); lie.push_back(Vector2(j[0], turn)); var e := {"at": at, "t": j[1], "down": false}
		for q: Array in [["whole", jw], ["ruin", jr]]:
			var mi := MeshInstance3D.new(); mi.mesh = q[1]; mi.material_override = AirbaseArt.solid(true); mi.transform = tf; mi.name = "Jet_" + q[0]; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.visible = q[0] == "whole"; G.add_child(mi); e[q[0]] = mi
		# from near by (the film; never from the gunner's seat) the one with everything on it
		var near := MeshInstance3D.new(); near.mesh = JetNear.mesh(); near.material_override = AirbaseArt.solid(true); near.transform = tf; near.name = "Jet_near"; near.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; G.add_child(near); e.near = near; e.whole.visibility_range_begin = JetNear.FAR; e.whole.custom_aabb = JetNear.BOX; near.visibility_range_end = JetNear.FAR; near.custom_aabb = JetNear.BOX
		for q: Array in [[JetNear.number(jets.size()), near.material_override, "Number"], [JetNear.dome(), glass, "Dome"]]:
			var mi := MeshInstance3D.new(); mi.mesh = q[0]; mi.material_override = q[1]; mi.name = q[2]; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.visibility_range_end = JetNear.FAR; mi.custom_aabb = JetNear.BOX; near.add_child(mi)
		jets.push_back(e)
	ground_mat.set_shader_parameter("jet_tex", JetNear.shade()); ground_mat.set_shader_parameter("jet_box", Vector4(JetNear.SHADE[0], JetNear.SHADE[1], JetNear.SHADE[2], JetNear.SHADE[3])); ground_mat.set_shader_parameter("jets", lie); ground_mat.set_shader_parameter("jet_v", JET_V)
## when in the first bombing the bomb that falls nearest (u, v) does
func _when(u: float, v: float, within: float) -> float:
	var best := within; var w := 1.0
	for b: Array in BOMBS: var d := Vector2(b[1] - u, b[2] - v).length(); if d < best: best = d; w = b[0]
	return w
## villages past the fence
func _far_side() -> void:
	var k := kit("far")
	for c: Array in [[-520.0, 330.0, 16], [260.0, 380.0, 18], [-1320.0, 40.0, 12], [1180.0, 220.0, 14], [-180.0, 620.0, 16], [700.0, 560.0, 14]]:
		for i in int(c[2]): put(k, c[0] + R.randf_range(-90, 90), c[1] + R.randf_range(-46, 46), R.randf_range(-0.4, 0.4) + (PI / 2 if R.randf() < 0.3 else 0.0)); BaseKit.house(k, R); k.pop()
	for n: String in kits: _node(kits[n], "Far_" + n)
	kits.clear()
func _trees() -> void:
	var list: Array = []       # [at, height, kind, tint, flip]
	var add := func(u: float, v: float, h: float, kind: int) -> void:
		var p := AirbaseArt.A(u, v); p.y = AirbaseArt.lay(p.x, p.z) - 0.1; list.push_back([p, h, kind, R.randf(), R.randf() < 0.5])
	for i in 1700:     # the pines behind the beach, thick, in groves
		var u := R.randf_range(-1500.0, 1650.0); var g := sin(u / 67.0) + 0.6 * sin(u / 23.0 + 1.0)
		if g < -0.55 and R.randf() < 0.86: continue
		add.call(u, AirbaseArt.shore(u) + 46.0 + 52.0 * pow(R.randf(), 1.2) * clampf(0.75 + g * 0.35, 0.35, 1.2), R.randf_range(8.0, 15.5) * clampf(0.9 + g * 0.12, 0.75, 1.1), R.randi() % 4)
	for i in 330:      # the woods past the fence, behind and at both sides
		var u := R.randf_range(-1500.0, 1500.0); var v := R.randf_range(250.0, 300.0) + 26.0 * sin(u / 90.0); add.call(u, v, R.randf_range(7.0, 13.0), R.randi() % 6)
	for i in 150: var s := -1.0 if i % 2 == 0 else 1.0; add.call((-1210.0 if s < 0 else 1030.0) + R.randf_range(-24, 24) * s, R.randf_range(-300.0, 260.0), R.randf_range(7.0, 13.0), R.randi() % 6)
	for i in 260: add.call(R.randf_range(-1500, 1500), R.randf_range(330.0, 1150.0), R.randf_range(7.0, 14.0), R.randi() % 6)
	for i in 46: var a := R.randf_range(0.12, PI - 0.12); var d := R.randf_range(56.0, 96.0); add.call(cos(a) * d * 1.7 - 20.0, 26.0 + sin(a) * d * 0.8, R.randf_range(6.0, 10.0), R.randi() % 6)      # those among the offices behind the hill
	list = list.filter(func(q: Array) -> bool: return _free(AirbaseArt.uv(q[0])))
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = AirbaseArt.card(); mm.instance_count = list.size()
	for i in list.size():
		var q: Array = list[i]; mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * float(q[1])), q[0])); mm.set_instance_custom_data(i, Color(q[2], q[3], 1.0 if q[4] else 0.0, 0))
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = AirbaseArt.trees(); mi.name = "Trees"; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.custom_aabb = AABB(Vector3(-1900, -5, -1300), Vector3(3800, 40, 2800)); G.add_child(mi)
	_tree_at = list
var _tree_at: Array = []
## no tree in a building, on a road or in the gun's way
func _free(q: Vector2) -> bool:
	for a: Dictionary in ASSETS: if Vector2(a.u, a.v).distance_to(q) < float(a.r) + 9.0: return false
	if absf(q.y - 66.0) < 7.0 and absf(q.x) < 425.0 or absf(absf(q.x) - 205.0) < 7.0 and q.y < 236.0 and q.y > -70.0 or absf(q.y - 232.0) < 7.0 and absf(q.x) < 425.0: return false
	for b: Array in [[-210.0, 109.0, 30.0], [-150.0, 178.0, 22.0], [160.0, 96.0, 22.0], [206.0, 150.0, 22.0], [-20.0, 196.0, 22.0], [92.0, 196.0, 22.0], [30.0, 150.0, 9.0], [0.0, 0.0, 46.0]]: if Vector2(b[0], b[1]).distance_to(q) < b[2]: return false
	return true

# ---------------- the gun's place ----------------
func _hilltop() -> void:
	var bags: Array = []; var y0 := AirbaseArt.HILL
	for row in BAG_ROWS:
		var n := 46 - row; var rad := RING - 0.03 * row
		for i in n:
			var a := TAU * (i + 0.5 * (row % 2)) / n; if absf(angle_difference(a, GAP)) < 0.26 + 0.05 * row: continue
			bags.push_back(Transform3D(Basis(Vector3.UP, -a - PI / 2.0 + R.randf_range(-0.06, 0.06)) * Basis(Vector3.RIGHT, R.randf_range(-0.05, 0.05)), Vector3(cos(a) * (rad + R.randf_range(-0.03, 0.03)), y0 + row * 0.158 - 0.012, sin(a) * (rad + R.randf_range(-0.03, 0.03)))))
	# a low arc of them before the Singung
	var nk: Array = AirbaseArt.NOOK
	for row in 3:
		for i in 13 - row:
			var a := lerpf(PI * 0.86, PI * 1.98, (i + 0.5 * (row % 2) + 0.2) / 13.0); bags.push_back(Transform3D(Basis(Vector3.UP, -a - PI / 2.0 + R.randf_range(-0.07, 0.07)), Vector3(nk[0] + cos(a) * 2.75, nk[3] + row * 0.158 - 0.012, nk[1] + sin(a) * 2.75)))
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.mesh = AirbaseArt.bag(); mm.instance_count = bags.size()
	for i in bags.size(): mm.set_instance_transform(i, bags[i]); var g := R.randf_range(0.80, 1.08); mm.set_instance_color(i, Color(g, g * R.randf_range(0.96, 1.02), g * R.randf_range(0.90, 1.0)))
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = AirbaseArt.solid(); mi.name = "Sandbags"; G.add_child(mi); MoonShadow.caster(mi)
	# the pad's boards, and what lies about inside the ring: boxes of ammunition, a spade, a jerrycan, cases shot off
	var k := kit("top"); var yy := y0
	for i in 9:
		var x := -2.0 + i * 0.5; var half := sqrt(maxf(0.2, 2.9 * 2.9 - x * x)) * 0.9; k.paint(Color("8a7150").darkened(R.randf_range(0.0, 0.25)), 0.0, 0.9, AirbaseArt.PLANK); k.at(Vector3(x, top() + 0.012, 0), Vector3(0, R.randf_range(-0.02, 0.02), 0)); k.slab(-0.21, -0.05, -half, 0.21, 0.02, half); k.pop()
	for b: Array in [[3.3, -1.6, 0.4, 0], [3.35, -1.55, 0.35, 1], [3.7, -0.7, 0.1, 0], [3.2, 2.0, -0.5, 0], [3.15, 2.05, -0.62, 1], [-3.4, 1.6, 0.9, 0], [2.4, 3.1, 0.3, 0]]:
		k.at(Vector3(b[0], yy + 0.27 * b[3], b[1]), Vector3(0, b[2], 0)); k.paint("4d5237", 0.2, 0.6, AirbaseArt.STEEL); k.rbox(Vector3(0.62, 0.26, 0.30), Vector3(0, 0.13, 0), 0.014, 2); k.paint("3f442d", 0.2, 0.6, AirbaseArt.STEEL)
		for s: float in [-1.0, 1.0]: k.rbox(Vector3(0.03, 0.10, 0.12), Vector3(s * 0.32, 0.17, 0), 0.006, 1)
		k.paint("c9b257", 0.0, 0.7, AirbaseArt.PLAIN); k.slab(-0.20, 0.10, 0.1505, 0.12, 0.135, 0.1515); k.slab(-0.20, 0.16, 0.1505, 0.02, 0.18, 0.1515); k.pop()
	k.at(Vector3(-3.3, yy, -1.2), Vector3(0, 0.5, 0)); k.paint("4d5237", 0.3, 0.55, AirbaseArt.STEEL); k.rbox(Vector3(0.34, 0.44, 0.16), Vector3(0, 0.22, 0), 0.03, 2); k.torus(0.05, 0.012, 10, 5); k.pop()
	for i in 70:      # cases, brass, about where the gun throws them
		var a := R.randf_range(0.2, 1.5); var d := R.randf_range(3.35, 4.1) if i < 50 else R.randf_range(3.4, 4.2); k.paint(Color("b08a45").darkened(R.randf_range(0.0, 0.3)), 0.9, 0.35, AirbaseArt.PLAIN); k.at(Vector3(cos(a) * d, yy + 0.02 + R.randf_range(0.0, 0.05), sin(a) * d), Vector3(PI / 2 + R.randf_range(-0.2, 0.2), R.randf() * TAU, 0)); k.cyl(0.015, 0.014, 0.10, 7, true); k.pop()
	var tn := _node(kits["top"], "Hilltop"); MoonShadow.caster(tn); kits.clear()
	# grass on its slopes
	var gm := MultiMesh.new(); gm.transform_format = MultiMesh.TRANSFORM_3D; gm.use_colors = true; gm.mesh = RampartArt.tuft(9, 5); var gx: Array = []
	for i in 1500:
		var a := R.randf() * TAU; var d := lerpf(6.4, 30.0, pow(R.randf(), 1.4)); var x := cos(a) * d; var z := sin(a) * d
		if d < 9.0 and R.randf() < 0.55 or Vector2(x - nk[0], z - nk[1]).length() < 3.6: continue
		gx.push_back(Transform3D(Basis(Vector3.UP, R.randf() * TAU) * Basis.from_scale(Vector3.ONE * R.randf_range(0.7, 1.6)), Vector3(x, AirbaseArt.lay(x, z) - 0.02, z)))
	gm.instance_count = gx.size()
	for i in gx.size(): gm.set_instance_transform(i, gx[i]); gm.set_instance_color(i, Color(R.randf_range(0.75, 1.15), R.randf_range(0.85, 1.1), R.randf_range(0.6, 0.9)))
	var gi := MultiMeshInstance3D.new(); gi.multimesh = gm; gi.material_override = RampartArt.mat(); gi.name = "Grass"; gi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; G.add_child(gi)
## the gun, and the Singung with its two on their ledge (made while the stage loads: a second each the first time)
func man() -> void:
	gun = VulcanArt.make(G, Vector3(0, top() + 0.03, 0), PI); gun.around(_col("horizon"), _col("zenith"), Color(0.30, 0.26, 0.19))
	var nk: Array = AirbaseArt.NOOK; crew = SingungArt.make(G, Vector3(nk[0], nk[3], nk[1]), PI + 0.15); crew.around(_col("horizon"), _col("zenith"), Color(0.30, 0.26, 0.19))
## a run begun: the gun manned (once), the raid at its start, and you in the seat (Game.populate)
func populate() -> void:
	if gun == null: man()
	if raid == null: raid = AirRaid.new(); raid.setup(self, world.style); raid.hang_up("an2", 3); raid.hang_up("s9", 2); raid.hang_up("s4", 1)
	strike(1.0, 16.0); raid.begin(game); player.seat = raid.seat; player.seat.hold(player, 0.0, null, 0.0)   # (the first bombing done: the film, when it is played, winds it back)
## the stage left: what holds one another let go of (World.dispose)
func gone() -> void:
	if raid != null: raid.gone(); raid = null
	if player != null: player.seat = null
	player = null; game = null; enemies = null; fx = null
func _col(k: String) -> Color: var c: Array = world.style.get(k, world.style.fog); return Color(c[0], c[1], c[2])

# ---------------- the pictures the ground reads: the bombs' marks, the buildings' shade ----------------
const PIX := Vector2i(1024, 512)
var _shade: Image
func _px(u: float, v: float) -> Vector2: return Vector2((u - AirbaseArt.SCAR[0]) / AirbaseArt.SCAR[2] * PIX.x, (v - AirbaseArt.SCAR[1]) / AirbaseArt.SCAR[3] * PIX.y)
func _pictures() -> void:
	var n := PIX.x * PIX.y; var rch := PackedFloat32Array(); rch.resize(n); var ech := PackedFloat32Array(); ech.resize(n); var tch := PackedFloat32Array(); tch.resize(n); tch.fill(2.0)
	var spots: Array = BOMBS.duplicate()
	for b: Array in spots:
		var c := _px(b[1], b[2]); var big: float = b[3]; var ru := 15.0 * big; var x0 := maxi(0, int(c.x - ru * 1.05)); var x1 := mini(PIX.x - 1, int(c.x + ru * 1.05)); var ry := ru * float(PIX.y) / PIX.x * AirbaseArt.SCAR[2] / AirbaseArt.SCAR[3]; var y0 := maxi(0, int(c.y - ry * 1.05)); var y1 := mini(PIX.y - 1, int(c.y + ry * 1.05)); var ph := R.randf() * 9.0
		for y in range(y0, y1 + 1):
			for x in range(x0, x1 + 1):
				var dx := (x + 0.5 - c.x) / ru; var dy := (y + 0.5 - c.y) / ry; var d := sqrt(dx * dx + dy * dy); if d >= 1.0: continue
				var a := atan2(dy, dx); var ray := 0.55 + 0.30 * sin(a * 7.0 + ph) + 0.22 * sin(a * 17.0 + ph * 2.3); var i := y * PIX.x + x
				var e := clampf((1.0 - d) * (0.8 + ray), 0.0, 1.0); var r := clampf(1.15 - d * (2.1 - 0.7 * ray), 0.0, 1.0)
				ech[i] = maxf(ech[i], e); rch[i] = maxf(rch[i], r); tch[i] = minf(tch[i], float(b[0]))
	# (a mark's time spreads a little past its edge, so that no edge is drawn where two times are mixed)
	var out := PackedByteArray(); out.resize(n * 3)
	for i in n: out[i * 3] = int(rch[i] * 255.0); out[i * 3 + 1] = 0 if tch[i] > 1.5 else clampi(int(tch[i] * 250.0) + 2, 1, 255); out[i * 3 + 2] = int(ech[i] * 255.0)
	ground_mat.set_shader_parameter("scar_tex", ImageTexture.create_from_image(Image.create_from_data(PIX.x, PIX.y, false, Image.FORMAT_RGB8, out)))
	_shade = Image.create(PIX.x, PIX.y, false, Image.FORMAT_L8)
	# each building's box, its shade thrown away from the sun; soft at the edge by being drawn three times
	var boxes: Array = []
	for a: Dictionary in ASSETS:
		match a.k:
			"tower": boxes.append_array([[a.u, a.v, 20.0, 11.0, 8.0], [a.u, a.v, 7.0, 7.0, 22.0], [a.u, a.v, 12.0, 12.0, 28.5, 22.0]])
			"shelter": boxes.push_back([a.u, a.v, 21.0, 32.0, 9.0])
			"radar": boxes.append_array([[a.u, a.v, 14.0, 14.0, 10.0], [a.u, a.v, 11.0, 11.0, 21.0, 10.0]])
			"fuel": for q: Vector3 in BaseKit.TANKS: boxes.push_back([a.u + q.x, a.v + q.z, 13.0, 13.0, 10.0])
			"office": boxes.push_back([a.u, a.v, 44.0, 13.0, 12.0])
			"store": boxes.append_array([[a.u - 13, a.v, 18.0, 18.0, 6.0], [a.u + 13, a.v, 18.0, 18.0, 6.0]])
	for h: Array in HANGARS: boxes.push_back([h[0], h[1], 52.0, 44.0, 12.5])
	for u: float in [66.0, 142.0]: boxes.push_back([u, -46.0, 21.0, 32.0, 9.0])
	for b: Array in [[-210.0, 96.0, 34, 10], [-210.0, 122.0, 34, 10], [-150.0, 178.0, 34, 10], [160.0, 96.0, 34, 10], [206.0, 150.0, 10, 34], [-20.0, 196.0, 34, 10], [92.0, 196.0, 34, 10]]: boxes.push_back([b[0], b[1], b[2], b[3], 8.4])
	var s := AirbaseArt.uv(AirbaseArt.SUN) * -1.0 / AirbaseArt.SUN.y      # how far the shade goes for each metre up
	for b: Array in boxes: _throw(b, s)
	for q: Array in _tree_at:
		var c := AirbaseArt.uv(q[0]); if c.x > 520.0 or c.x < -520.0 or c.y > 230.0: continue
		var h: float = q[1]; _blot(c + s * h * 0.72, Vector2(h * 0.24, h * 0.24), s * h * 0.26, 0.6); _line(c, c + s * h * 0.6, 0.35)
	_shade.generate_mipmaps(); ground_mat.set_shader_parameter("shade_tex", ImageTexture.create_from_image(_shade))
func _throw(b: Array, s: Vector2) -> void:
	var lo: float = b[5] if b.size() > 5 else 0.0; var hx: float = b[2] / 2.0; var hy: float = b[3] / 2.0; var pts := PackedVector2Array()
	for h: float in [lo, b[4]]:
		for c: Vector2 in [Vector2(-hx, -hy), Vector2(hx, -hy), Vector2(hx, hy), Vector2(-hx, hy)]: pts.push_back(_px(b[0] + c.x + s.x * h, b[1] + c.y + s.y * h))
	_fill(Geometry2D.convex_hull(pts), 0.92)
func _blot(c: Vector2, r: Vector2, along: Vector2, k: float) -> void:
	var pts := PackedVector2Array()
	for i in 10: var a := TAU * i / 10.0; pts.push_back(_px(c.x + cos(a) * r.x + along.x * cos(a - along.angle()), c.y + sin(a) * r.y + along.y * cos(a - along.angle())))
	_fill(Geometry2D.convex_hull(pts), k)
func _line(a: Vector2, b: Vector2, k: float) -> void: var n := (b - a).orthogonal().normalized() * 0.45; _fill(PackedVector2Array([_px(a.x + n.x, a.y + n.y), _px(b.x + n.x, b.y + n.y), _px(b.x - n.x, b.y - n.y), _px(a.x - n.x, a.y - n.y)]), k)
## a polygon (convex) filled in the shade's picture, each pixel by how much of it is covered across
func _fill(p: PackedVector2Array, k: float) -> void:
	var y0 := 1e9; var y1 := -1e9
	for q in p: y0 = minf(y0, q.y); y1 = maxf(y1, q.y)
	for y in range(maxi(0, int(y0)), mini(PIX.y - 1, int(y1)) + 1):
		var x0 := 1e9; var x1 := -1e9; var yy := clampf(y + 0.5, y0 + 0.01, y1 - 0.01)
		for i in p.size():
			var a := p[i]; var b := p[(i + 1) % p.size()]
			if (a.y <= yy) != (b.y <= yy): var x := a.x + (b.x - a.x) * (yy - a.y) / (b.y - a.y); x0 = minf(x0, x); x1 = maxf(x1, x)
		if x1 <= x0: continue
		for x in range(maxi(0, int(x0)), mini(PIX.x - 1, int(x1)) + 1):
			var c := clampf(minf(x + 1.0, x1) - maxf(float(x), x0), 0.0, 1.0) * k; if _shade.get_pixel(x, y).r < c: _shade.set_pixel(x, y, Color(c, c, c))

# ---------------- what befalls it ----------------
## how far the first bombing has got: whatever has been hit by then burnt (for so long already), the marks on the ground there
func strike(k: float, since := 0.0) -> void:
	struck = clampf(k, 0.0, 1.0); ground_mat.set_shader_parameter("now", struck)
	for i in hangars.size(): _fell(hangars[i], struck >= hangars[i].t, "hangar%d" % i, 2.3, since)
	for i in jets.size(): _fell(jets[i], jets[i].t > 0.0 and struck >= jets[i].t, "jet%d" % i, 0.7, since)
## something falls to its ruin and burns from then on (or stands again, for a film played from its beginning)
func _fell(e: Dictionary, on: bool, key: String, big: float, since := 0.0) -> void:
	if e.down == on: return
	e.down = on; _show(e.whole, not on); _show(e.get("near"), not on); _show(e.ruin, on)
	if on: boom.burn(key, e.at + Vector3(0, 1.0, 0), big, since)
	else: boom.quench(key)
## harm done near a place: what stands there loses it (returns the asset it fell on, or null)
func harm(p: Vector3, dmg: float, reach := 0.0) -> Variant:
	var hit = null
	for a: Dictionary in assets:
		if a.down or Vector2(p.x - a.at.x, p.z - a.at.z).length() > float(a.r) + reach: continue
		a.hp = maxf(0.0, a.hp - dmg); a.hurt = 1.0; hit = a
		if a.hp <= 0.0: _fell(a, true, a.k, 1.15); boom.bomb(a.at + Vector3(0, 2, 0), 1.7)
		break
	return hit
## how much of the base still stands (0..1)
func standing() -> float:
	var h := 0.0; var m := 0.0
	for a: Dictionary in assets: h += a.hp; m += a.max
	return h / maxf(1.0, m)
func update(dt: float) -> void:
	t += dt; boom.step(dt)
	for a: Dictionary in assets: a.hurt = maxf(0.0, a.hurt - dt * 1.4)
	if raid != null: raid.update(dt)
	if crew != null: crew.tick(dt)
## the fight held still (you have fallen; the continue screen): what burns goes on burning
func idle(dt: float) -> void:
	t += dt; boom.step(dt); if raid != null: raid.voice.come(dt)
## out of the fight: its loops quiet (Main._set_state)
func hush() -> void: if raid != null: raid.voice.hush()
