class_name Coast
extends Airbase
## Stage 최종장2's place ((다음 버전), the owner's: "발칸 야간사격", "발칸과 발칸은 종심으로부터 서로12m 떨어지게 4대를 배치하고,
## 발칸 20m 정도 뒤쪽에 신궁1대를 배치해 … 발칸포대 언덕의 높이는 해수면으로부터 15m정도이고 모래주머니는1m정도 높이로 발칸 주위에
## 쌓아"): a bluff over the East Sea on the war's first night. Four Vulcans in a row on it, twelve metres from middle to middle, each in
## a ring of sandbags open at the back; twenty metres behind them the Singung's post, a block 5 by 5 and 6 m high with the stair
## outside round its walls, its two men on the roof within a rail of silver pipe. Below the bluff the beach and the rocks, on the
## left the bay as far as the headland, on the right the breakwater, the dark lighthouse and the harbour, behind it all the road,
## the pines and far off the lamps on the runway that is being mended. A made-up coast: no place in the world.
##
## −z is out to sea, north-east; tools/coast builds it (plan.res says what is where) and bakes the light that does not change; the
## light of the night is NightSky's. It is an Airbase to all who ask one: the seat, the men, the raid, the screen.

const TOP := 15.0
const FINE := 50.0                           # so far the sandbags are bags (plainer ones the further off, as the mesh has them), further off a wall of boxes
const BAGS := [0.12, 1.0]; const ROCKS := [0.05, 1.0]; const ALL := [0.001, 99.0]      # how soon the plainer come (lod_bias), at 낮음 and above it: of the bags round a gun; of the rocks, which nobody gets to; of the bags that lie all over the hill, one mesh, near and far
const REACH := [0.0, 150.0, 55.0]            # how far the middling and the finest parts of what is built are drawn
const SEEN := 85.0                           # a thing is drawn as far as so many times its size
const TREE_NEAR := 60.0; const CELL := 16.0  # so far a pine is a shape, further off a picture; how wide a patch of grass is
const ORDER := [1, 0, 2, 3]                  # posts[0] is "your gun" everywhere: here the second from the left
const EDGE := [-26.7, -6.1, 30.7, 26.7]      # inside the fence and the wire before the bluff: x, z of either corner
const ROOF := 21.0
const RUNWAY := Vector2(0.0, 1750.0)         # (x, z) the middle of the airfield's lamps behind the pines

var plan := {}; var sown: Resource = null; var land: CoastLand = null; var night: NightSky = null; var stone: ShaderMaterial = null
var _grade := -1; var _blades: Array[Node] = []; var _open: Image = null; var vans: Array[BihoArt.Rig] = []

func build(w: World, group: Node3D, S: Dictionary) -> void:
	world = w; G = group; R.seed = int(S.seed); AirbaseArt.TURN = 0.0; sown = load(CoastArt.DIR + "plan.res"); plan = sown.get_meta("info"); var lo := CoastArt.low()
	Phys.set_world_size(60.0); Phys.set_nav(120, 1.0); land = CoastLand.new(plan); Phys.land = land
	boom = AirBoom.new(); G.add_child(boom); boom.setup(S, lo); boom.by_night(Vector2(1.4, 7.0))
	CoastArt.sheets(lo); CoastArt.tell("shade_far", float(S.shadowFar) if Gfx.fplus else 40.0); CoastArt.tell("exposure", Gfx.exposure(float(S.exposure))); CoastArt.tell("fine", 0.0 if lo else 1.0)
	_grade = FieldArt.grade(); _ground(); _sea(); _meshes(); _things(); _plainer(); _woods(); _grass(); _snow()
	for i in ORDER.size(): var q: Array = plan.guns[ORDER[i]]; var m := Mount.new(i, Vector3(q[0], TOP + float(plan.pad), q[1]), q[2], ORDER[i] + 1); m.bright = 2.6; posts.push_back(m)
	_solid(); Phys.index_colliders(); Phys.nav_mask = _nav
	Phys.build_nav(); night = NightSky.new(self)
	var g := posts[0]; w.start = {"x": g.at.x, "z": g.at.z, "yaw": g.rest, "y": g.at.y}; w.spawns.clear()
func _nav(x: float, z: float) -> bool: return x > EDGE[0] and x < EDGE[2] and z > EDGE[1] and z < EDGE[3]

# ---------------- what the guns, the men and the raid ask of it ----------------
func lay(x: float, z: float) -> float: return land.y(x, z)
func wet(p: Vector3, more := 0.0) -> bool: return land.away(p.x, p.z) < more
func off(deg: float) -> Vector3: return Vector3(0, 0, -1).rotated(Vector3.UP, -deg_to_rad(deg))
func gate(m: Mount, _dir: float) -> float: return m.rest
func most() -> int: return 3
## what is round them, for what shines on them (`day`: how light it has got, the 비호 in the last of it)
func dress(r, ground := Color(0.022, 0.020, 0.016), day := 0.0) -> void: r.around(_col("horizon").lerp(Color(0.44, 0.36, 0.34), day), _col("zenith").lerp(Color(0.16, 0.19, 0.245), day), ground)
func standing() -> float: return 1.0
func strike(_k: float, _since := 0.0) -> void: pass
## out of one ring by its back, along behind them, and in by the back of the other
func way(a: Vector3, b: Vector3) -> Array:
	var on: Mount = null; var to: Mount = null
	for m in posts:
		if Vector2(a.x - m.at.x, a.z - m.at.z).length() < 4.4: on = m
		if Vector2(b.x - m.at.x, b.z - m.at.z).length() < 4.4: to = m
	if on != null and on == to: return [b]
	var out: Array = []
	if on != null: out.append_array([behind(on, 2.9), behind(on, 6.4)])
	if to != null: out.append_array([behind(to, 6.4), behind(to, 2.9)])
	out.push_back(b); return out

# ---------------- the land and the water ----------------
func _ground() -> void:
	var m := CoastArt.land(plan)
	for e: Dictionary in plan.meshes: if str(e.zone) == "land": _mesh(load(CoastArt.DIR + str(e.file) + ".res"), m, e.name)
## a net round the place the guns are at, close-meshed near it and wide far out: its corners rise and fall with the swell in the shader
func _sea() -> void:
	var lo := CoastArt.low(); var rr := PackedFloat32Array(); var r := 34.0; var cols := 160 if lo else 330
	while r < 120.0: rr.push_back(r); r += 2.6 if lo else 1.4
	while r < 6200.0: rr.push_back(r); r *= 1.10 if lo else 1.05
	var vs := PackedVector3Array(); var ns := PackedVector3Array(); var idx := PackedInt32Array(); var n := cols + 1
	for q in rr: for i in n: var a := deg_to_rad(lerpf(-110.0, 110.0, float(i) / cols)); vs.push_back(Vector3(sin(a) * q, 0.0, -cos(a) * q)); ns.push_back(Vector3.UP)
	for j in rr.size() - 1:
		for i in cols: var o := j * n + i; idx.append_array([o, o + 1, o + n + 1, o, o + n + 1, o + n])
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = vs; arr[Mesh.ARRAY_NORMAL] = ns; arr[Mesh.ARRAY_INDEX] = _up(vs, idx)
	var am := ArrayMesh.new(); am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); sea_mat = CoastArt.sea(plan); var mi := _mesh(am, sea_mat, "Sea"); mi.custom_aabb = AABB(Vector3(-6300, -4, -6300), Vector3(12600, 8, 9000))

# ---------------- what is built ----------------
func _meshes() -> void:
	stone = CoastArt.stone(); var pairs := {}; var rings := {}
	for e: Dictionary in plan.meshes:
		var nm: String = e.name; var lod := int(e.lod); var zone: String = e.zone
		if zone in ["land", "tetra", "plant", "prop"]: continue
		var mesh: Mesh = load(CoastArt.DIR + str(e.file) + ".res")
		if zone == "ring": rings[lod] = mesh; continue
		if nm.begins_with("wire"): _mesh(mesh, CoastArt.wire(), nm); continue
		if nm == "signs" or nm == "marks": _mesh(mesh, CoastArt.sign(nm == "marks"), nm); continue
		if lod >= 3:
			var z := nm.replace("_3", "").replace("_4", "")
			if not pairs.has(z): pairs[z] = {}
			pairs[z][lod] = mesh; continue
		_part(mesh, nm, lod, zone in ["top", "block"], Transform3D.IDENTITY)
	for z: String in pairs: _pair(pairs[z][3], pairs[z][4], z, Transform3D.IDENTITY)
	for i in plan.guns.size():      # (one ring, made for a gun that looks straight out: at each, turned as it is)
		var q: Array = plan.guns[i]; var t := Transform3D(Basis(Vector3.UP, q[2]), Vector3(q[0], TOP, q[1]))
		for l: int in rings: if l < 3: _part(rings[l], "ring%d_%d" % [i, l], l, true, t)
		_pair(rings[3], rings[4], "ring%d" % i, t)
	var pm := MultiMesh.new(); pm.transform_format = MultiMesh.TRANSFORM_3D; pm.mesh = load(CoastArt.DIR + "tetra_0.res"); var pods: Array = plan.pods; pm.instance_count = pods.size()
	for i in pods.size(): var p: Array = pods[i]; pm.set_instance_transform(i, Transform3D(Basis(Quaternion(p[3], p[4], p[5], p[6]).normalized()).scaled(Vector3.ONE * float(p[7])), Vector3(p[0], p[1], p[2])))
	var mi := MultiMeshInstance3D.new(); mi.multimesh = pm; mi.material_override = CoastArt.pod(); mi.name = "Pods"; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; G.add_child(mi)
## one part of what is built: the big of it always there and casting its shade (near the guns), the finer only so far
func _part(mesh: Mesh, nm: String, lod: int, near: bool, t: Transform3D) -> void:
	var mi := _mesh(mesh, stone, nm); mi.transform = t
	if lod == 0:
		if near: mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON; MoonShadow.caster(mi)
	else: _upto(mi, REACH[lod], mesh.get_aabb().size.length() * 0.5)
## the bags, fine near by, plain from there on; the plain ones throw the shade (one box for the two, so that one goes where the other comes)
func _pair(fine: Mesh, plain: Mesh, nm: String, t: Transform3D) -> void:
	var box := fine.get_aabb().merge(plain.get_aabb()); var more := box.size.length() * 0.5; var a := _mesh(fine, stone, nm + "_3"); var b := _mesh(plain, stone, nm + "_4")
	for mi: MeshInstance3D in [a, b]: mi.transform = t; mi.custom_aabb = box
	_upto(a, FINE, more); _upto(b, FINE, more, true); _shade_of(plain, stone, nm).transform = t; _soon.push_back([a, ALL if more > 20.0 else BAGS])
## which of a mesh's plainer shapes comes how soon: [what, [at 낮음, above it]]
var _soon: Array = []
func _plainer() -> void:
	for q: Array in _soon: (q[0] as GeometryInstance3D).lod_bias = q[1][0 if CoastArt.low() else 1]
	for r in vans: r.near(BihoArt.NEAR[FieldArt.grade()])
## the things that stand and lie about (Field's way): of each kind a crowd in every quarter
func _things() -> void:
	var m := CoastArt.prop()
	for k: String in plan.props:
		var mesh: Mesh = load(CoastArt.DIR + "prop_" + k.to_lower() + ".res"); var by := {}
		for q: Dictionary in plan.props[k]:
			if not by.has(q.zone): by[q.zone] = []
			by[q.zone].push_back(q)
		for z: String in by:
			var list: Array = by[z]; var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = mesh; mm.instance_count = list.size(); var mid := Vector3.ZERO; var r := 0.0
			for q: Dictionary in list: mid += Vector3(q.m[9], q.m[10], q.m[11]) / list.size()
			for i in list.size():
				var q: Dictionary = list[i]; var a: Array = q.m; var t := Transform3D(Vector3(a[0], a[1], a[2]), Vector3(a[3], a[4], a[5]), Vector3(a[6], a[7], a[8]), Vector3(a[9], a[10], a[11]) - mid); r = maxf(r, t.origin.length())
				mm.set_instance_transform(i, t); mm.set_instance_color(i, Color(q.side[0], q.side[1], q.side[2])); mm.set_instance_custom_data(i, Color(q.up[0], q.up[1], q.up[2], q.sea))
			var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = m; mi.name = "Prop_%s_%s" % [k, z]; mi.position = mid; G.add_child(mi)
			if z in ["top", "block"]: MoonShadow.caster(mi)
			else: mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			if z.begins_with("rock"): _soon.push_back([mi, ROCKS])
			else: _upto(mi, clampf(mesh.get_aabb().size.length() * SEEN, 22.0, 220.0), r)

# ---------------- what grows ----------------
func _woods() -> void:
	var lo := CoastArt.low(); var near := TREE_NEAR * (0.5 if lo else 1.0); var m := CoastArt.leaf(); var shapes: Array = []; var a: PackedFloat32Array = sown.get_meta("trees"); var f: PackedFloat32Array = sown.get_meta("far")
	for i in 3: shapes.push_back(load(CoastArt.DIR + "plant_tree%d.res" % i))
	var n := a.size() / 5; var fn := f.size() / 5; var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = AirbaseArt.card(); mm.instance_count = n + fn
	for i in n + fn:
		var q := a if i < n else f; var o := (i if i < n else i - n) * 5; var at := Vector3(q[o], q[o + 1], q[o + 2]); var h := q[o + 3]; var k := int(q[o + 4])
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * h), at)); mm.set_instance_color(i, Color.WHITE); mm.set_instance_custom_data(i, Color(k, fposmod(at.x * 0.37 + at.z * 0.61, 1.0), float(int(absf(at.x) * 3.0) % 2), 1.0 if i < n else 0.0))
		if i >= n: continue
		var t := Transform3D(Basis(Vector3.UP, at.x * 1.7 + at.z).scaled(Vector3.ONE * h), at); var mi := _mesh(shapes[k], m, "Tree"); mi.transform = t; mi.visibility_range_end = near
		if Vector2(at.x, at.z).length() < 70.0: _shade_of(_crossed(k) if lo else shapes[k], CoastArt.trees_shade() if lo else m, "Tree").transform = t
	var c := MultiMeshInstance3D.new(); c.multimesh = mm; c.material_override = CoastArt.trees(near - 0.4); c.name = "Trees"; c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; c.custom_aabb = AABB(Vector3(-2400, -5, -1300), Vector3(4800, 160, 4200)); G.add_child(c)
## the dry grass on the bluff, each tuft where tools/coast put it, in patches of CELL metres
func _grass() -> void:
	for b in _blades: b.queue_free()
	_blades.clear(); _grade = FieldArt.grade(); var a: PackedFloat32Array = sown.get_meta("grass"); var by := {}; var every := 3 if _grade == 0 else 1; var m := CoastArt.grass([22.0, 46.0, 70.0][_grade])
	if _open == null: _open = (load(CoastArt.DIR + "near.webp") as Image).duplicate(); if _open.is_compressed(): _open.decompress()
	for i in range(0, a.size() / 6, every):
		var k := Vector2i(floori(a[i * 6] / CELL), floori(a[i * 6 + 2] / CELL))
		if not by.has(k): by[k] = PackedInt32Array()
		(by[k] as PackedInt32Array).push_back(i)      # (a copy comes out of the dictionary: put back below)
	for k: Vector2i in by.keys(): by[k] = PackedInt32Array()
	for i in range(0, a.size() / 6, every): var k := Vector2i(floori(a[i * 6] / CELL), floori(a[i * 6 + 2] / CELL)); var l: PackedInt32Array = by[k]; l.push_back(i); by[k] = l
	var near: Array = plan.near; var w := _open.get_width() / (float(near[2]) - float(near[0])); var mesh := FieldArt.tuft()
	for k: Vector2i in by:
		var l: PackedInt32Array = by[k]; var mid := Vector3((k.x + 0.5) * CELL, 0, (k.y + 0.5) * CELL); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = mesh; mm.instance_count = l.size(); var lo := 1e9; var hi := -1e9
		for j in l.size():
			var o := l[j] * 6; var p := Vector3(a[o], a[o + 1], a[o + 2]); lo = minf(lo, p.y); hi = maxf(hi, p.y); var rnd := fposmod(sin(p.x * 12.9898 + p.z * 78.233) * 43758.5453, 1.0); var u := int((p.x - float(near[0])) * w); var v := int((p.z - float(near[1])) * w)
			var sea := _open.get_pixel(u, v).g if u >= 0 and v >= 0 and u < _open.get_width() and v < _open.get_height() else 1.0
			mm.set_instance_transform(j, Transform3D(Basis(Vector3.UP, a[o + 3]).scaled(Vector3.ONE * a[o + 4]), p - mid)); mm.set_instance_color(j, Color.WHITE); mm.set_instance_custom_data(j, Color(int(rnd * 7.0) if rnd < 0.999 else 6, fposmod(rnd * 91.7, 1.0), a[o + 5], sea))
		var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = m; mi.name = "Grass_%d_%d" % [k.x, k.y]; mi.position = mid; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.custom_aabb = AABB(Vector3(-CELL * 0.55, lo - 0.3, -CELL * 0.55), Vector3(CELL * 1.1, hi - lo + 1.6, CELL * 1.1)); mi.visibility_range_end = [22.0, 46.0, 70.0][_grade] + CELL * 0.75; G.add_child(mi); _blades.push_back(mi)
## the snow on the wind: one crowd of flakes in a box that goes with your eye
func _snow() -> void:
	var n := 160 if CoastArt.low() else 420; var r := RandomNumberGenerator.new(); r.seed = 5; var q := QuadMesh.new(); q.size = Vector2(2, 2); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = q; mm.instance_count = n
	for i in n: mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(r.randf() * 34.0, r.randf() * 18.0, r.randf() * 34.0))); mm.set_instance_color(i, Color.WHITE); mm.set_instance_custom_data(i, Color(r.randf(), 0, 0, 0))
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = CoastArt.flakes(); mi.name = "Snow"; mi.layers = 1 << (Gfx.MAIN_ONLY - 1); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.custom_aabb = AABB(Vector3(-900, -100, -900), Vector3(1800, 400, 1800)); G.add_child(mi)

# ---------------- what stops you ----------------
const HARD := {"sandbag": "dirt", "steel": "metal", "grate": "metal", "step": "concrete"}
func _solid() -> void:
	for b: Array in plan.boxes: var k := str(b[6]); var c := Phys.add_collider(b[0], b[1], b[2], b[3], b[4], b[5], HARD.get(k, k)); c.grate = k == "grate"; c.step = k == "step"      # (pipes and wire stop you, not a shot; the way goes up over a step)
	var B: Array = plan.block      # (the rail on the roof is 1.1 m: what holds you there is higher, so that a jump does not take you over it. The owner's: "떨어지지않도록 은색 쇠파이프로 울타리")
	for q: Array in [[-B[2], -B[3], B[2], -B[3] + 0.14], [-B[2], B[3] - 0.14, B[2], B[3]], [-B[2], -B[3], -B[2] + 0.14, B[3]], [B[2] - 0.14, -B[3], B[2], B[3] - 1.02]]: var c := Phys.add_collider(B[0] + q[0], ROOF + 1.0, B[1] + q[1], B[0] + q[2], ROOF + 3.4, B[1] + q[3]); c.grate = true; c.air = true
	for m in posts: m.solid()
	for e: Array in [[EDGE[0] - 2.0, EDGE[1] - 2.0, EDGE[0], EDGE[3] + 2.0], [EDGE[2], EDGE[1] - 2.0, EDGE[2] + 2.0, EDGE[3] + 2.0], [EDGE[0], EDGE[1] - 2.0, EDGE[2], EDGE[1]], [EDGE[0], EDGE[3], EDGE[2], EDGE[3] + 2.0]]:      # (where the fence and the wire stand: nobody climbs over them)
		var c := Phys.add_collider(e[0], 8.0, e[1], e[2], 60.0, e[3]); c.grate = true; c.air = true

# ---------------- the guns and the men ----------------
func man() -> void:
	for m in posts: m.make(G); dress(m.rig); m.light.omni_range = 34.0
	gun = posts[0].rig; crew = SingungArt.make(G, Vector3(plan.block[0], ROOF, plan.block[1]), PI); dress(crew); men = RidgeCrew.new(self); relief()
## the four 비호 that come at the end (Rescue), made with the stage as the guns are and out of sight till then: in the middle of a fight it would hold the picture up
func relief() -> Array[BihoArt.Rig]:
	if vans.is_empty():
		for i in Rescue.WAYS.size(): var r := BihoArt.make(G, Transform3D.IDENTITY, i); r.root.visible = false; vans.push_back(r)
	return vans
func film() -> FinalFilm: return NightFilm.new()
func film_long() -> float: return NightFilm.length()
func film_sub() -> String: return NightFilm.WHEN
func populate() -> void:
	if gun == null: man()
	_goals(); raid = NightRaid.new(); raid.setup(self, world.style); raid.hang_up("an2", 4); raid.hang_up("s9", 2); raid.hang_up("jet", 2); raid.begin(game)
## what they come for: the runway behind the pines that is being mended (NightRaid.guard: how much of it), the guns, the Singung's post. Nothing
## of it goes to ruin: a gun that is struck is out for a while
func _goals() -> void:
	assets = [_goal("run", "활주로", Vector3(RUNWAY.x, maxf(0.0, lay(RUNWAY.x, RUNWAY.y)), RUNWAY.y), 110.0, 130.0, 0.0, 0.5)]
	for m in posts: var a := _goal("gun", "%d번 발칸" % m.n, m.at, 3.0, 5.0, 0.0, 1.0); a["i"] = m.i; assets.push_back(a)
	assets.push_back(_goal("post", "신궁 포대", Vector3(plan.block[0], TOP, plan.block[1]), 2.2, 3.4, ROOF / 0.8, ROOF - TOP + 0.6))
func _goal(k: String, n: String, p: Vector3, w: float, r: float, h: float, mid: float) -> Dictionary: return {"k": k, "n": n, "at": p, "w": w, "r": r, "h": h, "mid": mid, "hp": 100.0, "max": 100.0, "hurt": 0.0, "down": false, "whole": null, "ruin": null, "t": 0.0}
func harm(p: Vector3, _dmg: float, reach := 0.0) -> Variant:
	var hit = null; var near := 1e9
	for a: Dictionary in assets: var d := Vector2(p.x - a.at.x, p.z - a.at.z).length() - float(a.r); if d < reach and d < near: near = d; hit = a
	if hit != null: hit.hurt = 1.0
	return hit
func regrade() -> void:
	if FieldArt.grade() == _grade: return
	CoastArt.tell("fine", 0.0 if CoastArt.low() else 1.0); _again(); _plainer(); _grass()
func gone() -> void:
	if night != null: night.gone()
	night = null; vans.clear(); _reach.clear(); _soon.clear(); _blades.clear(); _open = null; Phys.land = null; land = null; super.gone()
func update(dt: float) -> void:
	t += dt; boom.step(dt); night.step(dt)
	for a: Dictionary in assets: a.hurt = maxf(0.0, a.hurt - dt * 1.4)
	if raid != null: raid.update(dt)
	if crew != null: crew.tick(dt)
func idle(dt: float) -> void:
	super.idle(dt); night.step(dt); var r := raid as NightRaid
	if r != null and r.rescue != null: r.rescue.idle(dt)
## won: the four that came, by the light of the morning, two shots of them (Main._last_look; as Cut.start_tour takes them)
const LAST := [
	{"dur": 4.4, "from0": Vector3(-36.0, 14.3, -14.0), "from1": Vector3(-34.3, 14.7, -12.4), "at0": Vector3(-33.6, 16.0, 1.0), "at1": Vector3(-33.9, 16.2, 1.0), "fov": [42.0, 40.0], "sub": "5분을 버텼고, 남은 적은 비호가 맡았습니다"},
	{"dur": 5.0, "from0": Vector3(-53.0, 17.2, 21.5), "from1": Vector3(-47.5, 18.3, 18.5), "at0": Vector3(-27.0, 15.4, -14.0), "at1": Vector3(-27.6, 15.7, -15.0), "fov": [46.0, 46.0], "sub": "날이 밝았습니다 · 곧 활주로가 열립니다"}]
func last_look() -> Array:
	var r := raid as NightRaid
	if r == null or r.rescue == null: return []
	r.rescue.later(); return LAST
