class_name Field
extends Airbase
## The base of 최종장1 to be walked through (1.110.0, made for the 최종장2 of then, the owner's: "그래 최종장2 그렇게 만들고"), after the raid, walked
## through. The gunner comes down from the ridge; what stands within reach is built anew, to be looked at from an arm's length
## (tools/field: shapes, photographed surfaces, baked light, all of it in res://art/field), and past the fence, the runway and
## the sea it is 최종장1's own. The base is laid straight along the world's axes here (AirbaseArt.TURN 0), since what stops you
## is made of boxes that are; u is x and v is z.

const HALF := 175.0                                 # you can go so far from the middle
const START := Vector2(-7.0, 9.4)                   # you are down from the gun already, at the head of the path to the road; before you, past the road, the headquarters
const START_YAW := PI - 0.47
const SPAN := [2.0, 2.6, 2.4, 3.0, 2.6, 1.6, 1.9, 1.9, 2.2, 1.8, 2.4, 2.2, 2.6, 1.6, 1.6, 0.8]        # how many metres one picture of each surface covers on the ground (set by eye; on the walls: tools/field/surfaces.py)
## how far off each of a thing's layers of detail is still drawn (0: as far as it can be seen); on 낮음 nearer. What is round and small
## and many (sandbags, wheels) is there twice, fine as far as FINE (tools/field's grade 3) and plain from there on (grade 4)
const REACH := [0.0, 150.0, 55.0]
const FINE := 30.0
const HEART := 600.0      # (cubic metres: from here on a solid house gets a block in it that throws its shadow)
## how far off a tree is still a tree, with its branches and leaves; further it is a picture of itself. And the grass on the ground
const TREE_NEAR := 62.0
const GRASS_NEAR := 40.0
## a small thing is drawn as far as this many of its own size
const SEEN := 85.0
var plan := {}
var land: FieldLand = null
var stone: ShaderMaterial; var stone_in: ShaderMaterial
var lamps: Array = []

func build(w: World, group: Node3D, S: Dictionary) -> void:
	world = w; G = group; R.seed = int(S.seed); AirbaseArt.TURN = 0.0
	plan = (load(FieldArt.DIR + "plan.res") as Resource).get_meta("info")
	Phys.set_world_size(HALF); Phys.set_nav(352, 1.0); land = FieldLand.new(plan.craters); Phys.land = land
	boom = AirBoom.new(); G.add_child(boom); boom.setup(S, FieldArt.low())
	FieldArt.sheets(FieldArt.low()); FieldArt.tell("shade_far", float(S.shadowFar) if Gfx.fplus else 40.0); FieldArt.tell("exposure", Gfx.exposure(float(S.exposure)))
	_ground(); _sea(); _meshes(); _things(); _woods(); _grass(); _flags(); _jets(); _beyond(); _hilltop(); _solid(); _alight()
	Phys.index_colliders(); Phys.nav_mask = _nav; Phys.build_nav(); _rooms()
	w.start = {"x": START.x, "z": START.y, "yaw": START_YAW, "y": land.y(START.x, START.y)}; w.spawns.clear()
## where one can get to at all: within the fence, this side of the runway
func _nav(x: float, z: float) -> bool: return absf(x) < HALF - 3.0 and z < 168.0 and z > -138.0
## indoors the doors are narrow, and a metre's grid with a wide berth round every wall would shut them: there the way keeps
## only a shoulder's width off, and what lies under it (the floor, a step) does not count
const SHOULDER := 0.42
func _rooms() -> void:
	var n := Phys.nav_n; var cs := Phys.nav_cs; var o := Phys.nav_off
	for r: Array in plan.rooms:
		var x0 := float(r[0]) - 1.6; var z0 := float(r[2]) - 1.6; var x1 := float(r[3]) + 1.6; var z1 := float(r[5]) + 1.6; var near := Phys.query_near(x0 - 1.0, z0 - 1.0, x1 + 1.0, z1 + 1.0).duplicate()
		for j in range(Phys.nav_i(z0), Phys.nav_i(z1) + 1):
			for i in range(Phys.nav_i(x0), Phys.nav_i(x1) + 1):
				var x := (i + 0.5) * cs - o; var z := (j + 0.5) * cs - o; var shut := false
				for b: Phys.Box in near:
					if b.step or b.door or b.miny >= 1.7 or b.maxy <= 0.46: continue
					var ex := maxf(0.0, maxf(b.minx - x, x - b.maxx)); var ez := maxf(0.0, maxf(b.minz - z, z - b.maxz))
					if ex * ex + ez * ez < SHOULDER * SHOULDER: shut = true; break
				Phys.nav_blocked[j * n + i] = 1 if shut else 0
	Phys._nav_apply_mask(0, 0, n - 1, n - 1); Phys._pad_nav()
func gone() -> void:
	for q: Array in sitters: q[0].gone()
	sitters.clear(); _tufts.clear(); _reach.clear(); Phys.land = null; super.gone()
## The fight that was here, 1.110.0 to 1.119.0, the owner had taken out (다음 버전, "최종장2의 맵만남기고 스테이즈는삭제하라고해"), and the place
## kept for later ("맵은 최종장2에 쓸것이 아니야. 나중에 쓸거니까"): no stage opens it (Store.ST_FIELD), and res://art/field goes into no
## build (export_presets.cfg) till one does. It is seen with tests/final_show.tscn -- --stage=26, and its tests go on running.
## a run begun (Game.populate): the ridge manned once
func populate() -> void:
	if gun == null: man()

# ---------------- the ground ----------------
## within the fence as it was built, and round it out to the mountains' feet in rings
func _ground() -> void:
	ground_mat = FieldArt.ground(SPAN); var g := MeshInstance3D.new(); g.mesh = load(FieldArt.DIR + "ground.res"); g.material_override = ground_mat; g.name = "Ground"; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; G.add_child(g)
	var n := 160; var vs := PackedVector3Array(); var idx := PackedInt32Array(); var g0 := 1.0; var rows := 0
	while 254.6 * g0 < 3200.0:
		var k := smoothstep(1.0, 2.2, g0)
		for j in n:
			var s := 4.0 * j / n; var f := fposmod(s, 1.0) * 2.0 - 1.0; var p: Vector2 = [Vector2(f, -1.0), Vector2(1.0, f), Vector2(-f, 1.0), Vector2(-1.0, -f)][int(s)] * FieldArt.HALF
			vs.push_back(_land_at((p * g0).lerp(p.normalized() * 254.6 * g0, k)))
		rows += 1; g0 *= 1.12 if g0 < 2.0 else 1.19
	for i in rows - 1:
		for j in n: var a := i * n + j; var b := i * n + (j + 1) % n; idx.append_array([a, a + n, b + n, a, b + n, b])
	_field(vs, idx, "Field", false); _shore()
func _land_at(p: Vector2) -> Vector3: return Vector3(p.x, -9.0 if p.y - AirbaseArt.shore(p.x) < 64.0 else 0.0, p.y)

# ---------------- what stands on it ----------------
func _near() -> float: return 0.6 if FieldArt.low() else 1.0
## what is drawn only so far, or only from so far on: `far` metres and `more` besides, the first of them less at 낮음 (regrade)
var _reach: Array = []
func _upto(mi: GeometryInstance3D, far: float, more: float, from := false) -> void:
	_reach.push_back([mi, far, more, from]); var d := far * _near() + more
	if from: mi.visibility_range_begin = d
	else: mi.visibility_range_end = d
## the ladder's step changed while the place stands (World.gfx_apply): the grass that belongs to it, and how far its things are drawn
var _grade := -1
func regrade() -> void:
	if _grade < 0 or FieldArt.grade() == _grade: super.regrade(); return
	_grade = FieldArt.grade(); var old := _reach; _reach = []
	for q: Array in old: _upto(q[0], q[1], q[2], q[3])
	_grass(); super.regrade()
func _mesh(mesh: Mesh, m: Material, name: String) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); mi.mesh = mesh; mi.material_override = m; mi.name = name; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; G.add_child(mi); return mi
## a stand-in that is never seen itself and casts the shadow of what is drawn, or not drawn, in its place
func _shade_of(mesh: Mesh, m: Material, name: String) -> MeshInstance3D:
	var mi := _mesh(mesh, m, name + "_shade"); mi.layers = Gfx.stand_layers(true)      # (the light renderer's shadow picture is an ordinary camera's: it draws nothing that only throws shadows)
	if Gfx.fplus: mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	return mi
func _meshes() -> void:
	stone = FieldArt.stone(); stone_in = FieldArt.stone(true); var pairs := {}
	for e: Dictionary in plan.meshes:
		var nm: String = e.name; var lod := int(e.lod)
		if nm == "ground" or nm.begins_with("prop_") or nm.begins_with("plant_"): continue
		var mesh: Mesh = load(FieldArt.DIR + (e.file as String).to_lower() + ".res"); var r := mesh.get_aabb().size.length() * 0.5
		if nm == "wire": _mesh(mesh, FieldArt.wire(), nm); continue
		if nm == "signs" or nm == "marks": _mesh(mesh, FieldArt.sign(nm == "marks"), nm); continue
		if lod >= 3:
			var z := nm.replace("_3", "").replace("_4", "")
			if not pairs.has(z): pairs[z] = {}
			pairs[z][lod] = [mesh, stone_in if int(e.inside) == 1 else stone, nm]; continue
		var mi := _mesh(mesh, stone_in if int(e.inside) == 1 else stone, nm)
		if lod == 0: mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON; MoonShadow.caster(mi)
		if int(e.inside) == 1: _upto(mi, 90.0, r)
		elif lod > 0: _upto(mi, REACH[lod], r)
	for z: String in pairs:       # (one box for the two of a pair, so that one goes where the other comes)
		var box := AABB(); var on := false
		for l: int in pairs[z]: var b: AABB = pairs[z][l][0].get_aabb(); box = box.merge(b) if on else b; on = true
		var more := box.size.length() * 0.5
		for l: int in pairs[z]:
			var q: Array = pairs[z][l]; var mi := _mesh(q[0], q[1], q[2]); mi.custom_aabb = box
			_upto(mi, FINE, more, l != 3)
			if l != 3: _shade_of(q[0], q[1], q[2])
	_hearts()
## the big houses' insides are not built: with nothing in there the sun came in by the cracks round the windows at the back and lay in
## stripes on the shaded ground before the door. A block in each, a little smaller than the house, that only throws a shadow
func _hearts() -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for b: Array in plan.boxes:
		var a := Vector3(b[0], b[1], b[2]); var s := Vector3(b[3], b[4], b[5]) - a
		if str(b[6]) != "concrete" or s.x * s.y * s.z < HEART: continue
		var m := BoxMesh.new(); m.size = s - Vector3(0.8, 0.4, 0.8); st.append_from(m, 0, Transform3D(Basis.IDENTITY, a + s * 0.5 - Vector3(0, 0.2, 0)))
	_shade_of(st.commit(), StandardMaterial3D.new(), "Hearts")
## the things that stand and lie about: of each kind a crowd in every quarter of the base
func _things() -> void:
	var m := FieldArt.prop(); var dim := not Gfx.fplus; var m_in := FieldArt.prop(true) if dim else m
	for k: String in plan.props:
		var mesh: Mesh = load(FieldArt.DIR + "prop_" + k.to_lower() + ".res"); var by := {}
		for q: Dictionary in plan.props[k]:
			var z := "%s_%d" % [q.zone, int(q.lod)]
			if in_room(q.m[9], q.m[10], q.m[11]):
				q = _homely(q); if dim and q.sun < 0.5: z += "_in"
			if not by.has(z): by[z] = []
			by[z].push_back(q)
		for z: String in by:
			var list: Array = by[z]; var inside := z.ends_with("_in"); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = mesh; mm.instance_count = list.size(); var mid := Vector3.ZERO
			for q: Dictionary in list: mid += Vector3(q.m[9], q.m[10], q.m[11]) / list.size()
			var r := 0.0
			for i in list.size():
				var q: Dictionary = list[i]; var a: Array = q.m; var t := Transform3D(Vector3(a[0], a[1], a[2]), Vector3(a[3], a[4], a[5]), Vector3(a[6], a[7], a[8]), Vector3(a[9], a[10], a[11]) - mid); r = maxf(r, t.origin.length())
				mm.set_instance_transform(i, t); mm.set_instance_color(i, Color8(int(q.side[0]), int(q.side[1]), int(q.side[2]))); mm.set_instance_custom_data(i, Color(q.up[0] / 255.0, q.up[1] / 255.0, q.up[2] / 255.0, q.sun))
			var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = m_in if inside else m; mi.name = "Prop_%s_%s" % [k, z]; mi.position = mid; G.add_child(mi)
			if not inside: MoonShadow.caster(mi)
			_upto(mi, clampf(mesh.get_aabb().size.length() * SEEN, 22.0, 220.0), r)

func in_room(x: float, y: float, z: float) -> bool: return plan.rooms.any(func(r: Array) -> bool: return x > r[0] and x < r[3] and z > r[2] and z < r[5] and y < r[4])
## the light of a thing in a room: its sides get twice as much, as from walls close by, and its top is not left black where
## something stands on it (the bake asks at one spot only, and that spot was covered)
func _homely(q: Dictionary) -> Dictionary:
	var e := q.duplicate(); e.side = q.side.map(func(v: float) -> float: return minf(v * 1.4, 255.0))
	if q.up[0] + q.up[1] + q.up[2] < 30.0: e.up = e.side.map(func(v: float) -> float: return minf(v * 1.1, 255.0))
	return e

# ---------------- what grows ----------------
## the trees within the fence, each a shape as far as TREE_NEAR and a picture of itself beyond; the hedges
func _woods() -> void:
	var near := TREE_NEAR * (0.5 if FieldArt.low() else 1.0); var m := FieldArt.leaf(); var low := FieldArt.low(); var shapes: Array = []; var list: Array = []
	for i in 6: shapes.push_back(load(FieldArt.DIR + "plant_tree%d.res" % i))
	for q: Array in plan.trees:
		var at := Vector3(q[0], land.y(q[0], q[1]), q[1]); var h := float(q[2]); var k := int(q[3]); var t := Transform3D(Basis(Vector3.UP, q[0] * 1.7 + q[1]).scaled(Vector3.ONE * h), at)
		var mi := _mesh(shapes[k], m, "Tree"); mi.transform = t; mi.visibility_range_end = near
		var sh := _shade_of(_crossed(k) if low else shapes[k], FieldArt.trees_shade() if low else m, "Tree"); sh.transform = t
		list.push_back([at, h, k, 0.5, false, true])
	for q: Array in _far_trees(): list.push_back(q)
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = AirbaseArt.card(); mm.instance_count = list.size()
	for i in list.size(): var q: Array = list[i]; mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * float(q[1])), q[0])); mm.set_instance_custom_data(i, Color(q[2], q[3], 1.0 if q[4] else 0.0, 1.0 if q[5] else 0.0))
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = FieldArt.trees(near - 0.4); mi.name = "Trees"; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.custom_aabb = AABB(Vector3(-1900, -5, -1300), Vector3(3800, 40, 2800)); G.add_child(mi)
	# the hedges: each row's pieces with those near them
	var by := {}
	for q: Array in plan.hedges:
		var z := "%d_%d_%d" % [int(q[3]), int(floorf(q[0] / 44.0)), int(floorf(q[1] / 44.0))]
		if not by.has(z): by[z] = []
		by[z].push_back(q)
	for z: String in by:
		var row: Array = by[z]; var hm := MultiMesh.new(); hm.transform_format = MultiMesh.TRANSFORM_3D; hm.mesh = load(FieldArt.DIR + "plant_hedge%d.res" % int(row[0][3])); hm.instance_count = row.size(); var mid := Vector3.ZERO
		for q: Array in row: mid += Vector3(q[0], 0, q[1]) / row.size()
		for i in row.size(): var q: Array = row[i]; hm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, q[2]).scaled(Vector3.ONE * float(q[4])), Vector3(q[0], land.y(q[0], q[1]), q[1]) - mid))
		var hi := MultiMeshInstance3D.new(); hi.multimesh = hm; hi.material_override = m; hi.name = "Hedge_" + z; hi.position = mid; G.add_child(hi); MoonShadow.caster(hi)
## two pictures of a tree across one another: its shadow, where that must cost little
func _crossed(k: int) -> ArrayMesh:
	var vs := PackedVector3Array(); var uv := PackedVector2Array(); var ns := PackedVector3Array(); var ix := PackedInt32Array()
	for i in 2:
		var s := Vector3(0.25, 0, 0) if i == 0 else Vector3(0, 0, 0.25)
		for q: Array in [[-1.0, 0.0], [1.0, 0.0], [1.0, 1.0], [-1.0, 1.0]]: vs.push_back(s * q[0] + Vector3(0, q[1] - 0.012, 0)); uv.push_back(Vector2((k + q[0] * 0.49 + 0.5) / 6.0, (1.0 - q[1]) * 0.5)); ns.push_back(Vector3.UP)
		ix.append_array([i * 4, i * 4 + 1, i * 4 + 2, i * 4, i * 4 + 2, i * 4 + 3])
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = vs; a[Mesh.ARRAY_NORMAL] = ns; a[Mesh.ARRAY_TEX_UV] = uv; a[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return m
## those outside the fence: [at, height, kind, tint, flip, whether it has a near one]
func _far_trees() -> Array:
	return _tree_list().filter(func(q: Array) -> bool: var p: Vector3 = q[0]; return absf(p.x) > 181.0 or p.z > 176.0 or p.z < -200.0).map(func(q: Array) -> Array: return q + [false])
## the grass: one square with tufts strewn over it, laid all over the base, turned this way and that; the shader takes away those
## where nothing grows (FieldArt.GRASS). Squares with none at all are not made. Thick at your feet, thinner further off
var _tufts: Array[Node] = []
func _grass() -> void:
	for n in _tufts: n.queue_free()
	_tufts.clear(); _grade = FieldArt.grade()
	match _grade:
		0: _strew(16.0, 280, 18.0)
		1: _strew(16.0, 700, 30.0); _strew(8.0, 420, 11.0)
		2: _strew(16.0, 1100, GRASS_NEAR); _strew(8.0, 1000, 17.0)
## the squares of one size where anything grows, and how low and high the ground is there: [the middle, lowest, highest]
var _plots := {}
func _squares(patch: float) -> Array:
	if not _plots.has(patch):
		var im: Image = load(FieldArt.DIR + "grow.webp"); var px := im.get_width() / (2.0 * FieldArt.HALF); var half := ceili(FieldArt.HALF / patch); var w := int(patch); var list: Array = []; _plots[patch] = list
		for j in range(-half, half):
			for i in range(-half, half):
				var mid := Vector3((i + 0.5) * patch, 0, (j + 0.5) * patch); var any := false; var hi := -9.0; var lo := 9.0
				for q in w * w:
					var x := mid.x + (q % w + 0.5 - patch * 0.5); var z := mid.z + (q / w + 0.5 - patch * 0.5); var u := int((x + FieldArt.HALF) * px); var v := int((z + FieldArt.HALF) * px)
					if u < 0 or v < 0 or u >= im.get_width() or v >= im.get_height() or im.get_pixel(u, v).r < 0.06: continue
					var y := land.y(x, z); hi = maxf(hi, y); lo = minf(lo, y); any = true
				if any: list.push_back([mid, lo, hi, i, j])
	return _plots[patch]
func _strew(patch: float, n: int, reach: float) -> void:
	var r := RandomNumberGenerator.new(); r.seed = 77 + n; var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = FieldArt.tuft(); mm.instance_count = n; var side := ceili(sqrt(float(n))); var cell := patch / side
	for i in n: mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, r.randf() * TAU), Vector3((i % side + r.randf()) * cell - patch * 0.5, 0, (i / side + r.randf()) * patch / ceili(float(n) / side) - patch * 0.5))); mm.set_instance_custom_data(i, Color(r.randf(), r.randf(), r.randf(), r.randf()))
	var m := FieldArt.grass(reach)
	for q: Array in _squares(patch):
		var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = m; mi.name = "Grass_%d_%d" % [q[3], q[4]]; mi.transform = Transform3D(Basis(Vector3.UP, PI * 0.5 * r.randi_range(0, 3)), q[0]); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.custom_aabb = AABB(Vector3(-patch * 0.53, q[1] - 0.3, -patch * 0.53), Vector3(patch * 1.06, q[2] - q[1] + 1.3, patch * 1.06)); mi.visibility_range_end = reach + patch * 0.75; G.add_child(mi); _tufts.push_back(mi)

# ---------------- what is 최종장1's own ----------------
## past the fence: the hangars further along, burnt, the barracks and the villages, the masts of the apron's lights
func _beyond() -> void:
	for h: Array in HANGARS:
		if absf(h[0]) > 230.0: var q := ArtKit.new(); put(q, h[0], h[1]); BaseKit.hangar_ruin(q, R); _node(q, "HangarBurnt", true)
	var o := kit("rest")
	for b: Array in [[-210.0, 96.0, 0.0, "3c6188"], [-210.0, 122.0, 0.0, "3c6188"], [-150.0, 186.0, 0.0, "4f6b52"], [206.0, 150.0, PI / 2, "4f6b52"], [-20.0, 196.0, 0.0, "3c6188"], [92.0, 196.0, 0.0, "7a4636"]]: put(o, b[0], b[1], b[2]); BaseKit.barrack(o, Color(b[3])); o.pop()
	var ms := kit("masts")
	for u: float in [-300.0, -224.0, 244.0, 320.0]: put(ms, u, -66.0); BaseKit.mast(ms); ms.pop()
	for n: String in kits: _node(kits[n], "Base_" + n)
	kits.clear(); _far_side()
## the grass on the ridge is the whole base's (_grass)
func _slopes() -> void: pass
func _flags() -> void:
	for f: Array in plan.flags: raise(Vector3(f[0], f[1], f[2]), float(f[3]))
## a flag hung with its upper corner at p, blowing off toward the sea's right
func raise(p: Vector3, size: float) -> MeshInstance3D:
	var mi := _mesh(FieldArt.flag_net(), FieldArt.flag(plan.get("flag", [0.48828, 0.33691, 0.26367, 0.17578])), "Flag"); mi.transform = Transform3D(Basis(Vector3.UP, 0.42).scaled(Vector3.ONE * size), p); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON; MoonShadow.caster(mi); return mi
## what is still burning, a while after the raid (AirBoom.burn: a fire and its column of smoke); the jets that were hit are down
const FIRES := [[-39.0, 1.0, 118.0, 1.0], [-150.0, 1.0, 34.0, 2.2], [-186.0, 1.0, -36.0, 2.2], [206.0, 1.0, -36.0, 2.2], [282.0, 1.0, -36.0, 2.3], [-262.0, 1.0, -36.0, 2.3]]
func _alight() -> void:
	struck = 1.0; ground_mat.set_shader_parameter("now", 0.0)
	for i in FIRES.size(): var f: Array = FIRES[i]; boom.burn("fire%d" % i, Vector3(f[0], f[1], f[2]), f[3], 40.0)
	for i in jets.size(): _fell(jets[i], jets[i].t > 0.0, "jet%d" % i, 0.7, 40.0)
## the guns as you left them: yours, those you bought with the men you hired in them, the rest covered; the Singung's two at their post
var sitters: Array = []
func man() -> void:
	for m in posts: m.make(G); m.rig.around(_col("horizon"), _col("zenith"), Color(0.30, 0.26, 0.19)); m.own(m.i == 0 or Battery.guns().has(m.i)); m.show(0.0, false)
	gun = posts[0].rig; var nk: Array = AirbaseArt.NOOK; crew = SingungArt.make(G, Vector3(nk[0], nk[3], nk[1]), PI + 0.15); crew.around(_col("horizon"), _col("zenith"), Color(0.30, 0.26, 0.19))
	for i in mini(Battery.men(), Battery.guns().size()):
		var n := Node3D.new(); n.name = "Gunner%d" % (i + 1); G.add_child(n); var r := TrooperArt.make(n, "crew"); r.around(_col("horizon"), _col("zenith"), Color(0.30, 0.26, 0.19)); r.ground = AirbaseArt.lay; sitters.push_back([r, n, posts[int(Battery.guns()[i])]])
func hush() -> void: pass
## what is heard of you as you go down and get up (Main.duck)
static func ducked() -> void: Snd.play("f1_sit", 0.35, null, true)
func update(dt: float) -> void:
	t += dt; boom.step(dt)
	if crew != null: crew.tick(dt)
	if sitters.is_empty(): return
	var cam := G.get_viewport().get_camera_3d(); if cam == null: return
	for i in sitters.size():      # (they look about the sky, each for himself)
		var q: Array = sitters[i]; var m: Mount = q[2]; m.yaw = 0.7 * sin(t * 0.11 + i * 2.1); m.pitch = 0.35 + 0.18 * sin(t * 0.17 + i); m.show(dt, false)
		var r: TrooperArt.Rig = q[0]; var O := m.at + Vector3(0, 0.03, 0); r.seat = 1.0; r.seat_pitch = m.pitch; r.pos = O; r.yaw = m.yaw + PI; (q[1] as Node3D).transform = Transform3D(Basis(Vector3.UP, m.yaw + PI), O); r.go(dt, cam.global_transform, cam.global_position.distance_to(O))

# ---------------- what stops you ----------------
func _solid() -> void:
	for b: Array in plan.boxes:
		var k := str(b[6]); var c := Phys.add_collider(b[0], b[1], b[2], b[3], b[4], b[5], "concrete" if k == "floor" else k)
		c.grate = k in ["grate", "bush"]; c.step = k == "floor"      # (chain link, a hedge: they stop you, not a shot; a floor: the way goes over it)
	_ridge_solid()
	for j: Dictionary in jets:       # (the parked jets: the body, the wings, the tail; you go under a wing with your head down, a shot goes under the belly)
		var p: Vector3 = j.at; if absf(p.x) > HALF: continue
		if j.t > 0.0: Phys.add_collider(p.x - 1.6, 0.0, p.z - 5.0, p.x + 1.6, 1.1, p.z + 5.5, "metal"); continue
		for b: Array in [[-0.75, 0.95, -7.2, 0.75, 2.3, 7.4], [-4.0, 1.42, -1.5, 4.0, 1.68, 2.4], [-2.2, 1.45, 4.4, 2.2, 1.65, 6.6], [-0.35, 0.0, -4.4, 0.35, 0.95, -3.9], [-1.6, 0.0, 0.7, -1.2, 1.4, 1.2], [1.2, 0.0, 0.7, 1.6, 1.4, 1.2]]: Phys.add_collider(p.x + b[0], b[1], p.z + b[2], p.x + b[3], b[4], p.z + b[5], "metal")
	for e: Array in [[-HALF - 2.0, -HALF - 2.0, -HALF, HALF + 2.0], [HALF, -HALF - 2.0, HALF + 2.0, HALF + 2.0], [-HALF, HALF, HALF, HALF + 2.0], [-HALF, -141.0, HALF, -139.0]]:
		var c := Phys.add_collider(e[0], -5.0, e[1], e[2], 60.0, e[3]); c.grate = true; c.air = true
