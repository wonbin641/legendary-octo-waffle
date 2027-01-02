class_name MarchView
extends Node3D
## A stretch of the march (MarchLand) as it is seen: rings of ground round the one who looks, each coarser than the one inside it; the trees,
## bushes and rocks near by in full, further off plainer, then as pictures, and last whole stands of wood in one picture; the river; the
## sky. Nothing of it is made while driving: lists of places are put together anew every few metres (look), a few thousandths of a second.
const RINGS := 9
## how far each thing is drawn in full, plainer and as a picture, by the ladder's step (Gfx.step: 0 낮음, 1 보통, 2 높음, ... 7 최고)
const TREE0 := [18.0, 26.0, 34.0, 44.0, 52.0, 60.0, 64.0, 70.0]; const TREE1 := [62.0, 84.0, 104.0, 124.0, 140.0, 156.0, 164.0, 180.0]; const PICS := 380.0
const LOW0 := [14.0, 18.0, 24.0, 30.0, 34.0, 38.0, 40.0, 44.0]; const LOW1 := [46.0, 60.0, 76.0, 90.0, 100.0, 110.0, 116.0, 124.0]
const ROCK0 := [12.0, 18.0, 24.0, 30.0, 34.0, 38.0, 42.0, 46.0]; const ROCK1 := [40.0, 54.0, 70.0, 84.0, 96.0, 106.0, 112.0, 120.0]; const ROCK2 := [120.0, 150.0, 190.0, 220.0, 240.0, 250.0, 260.0, 280.0]
## the grass: layers of tufts round the one who looks [metres, tufts, blades, parts of a blade], and how many ferns, cones and stones, by the ladder's step
const GRASS := [[[12.0, 3600, 9, 2], [30.0, 5200, 6, 1]], [[13.0, 6500, 11, 2], [34.0, 8500, 7, 2]], [[13.0, 9500, 13, 3], [30.0, 11500, 9, 2], [64.0, 12000, 6, 1]], [[13.0, 12500, 14, 3], [32.0, 14500, 10, 2], [72.0, 16000, 7, 1]], [[14.0, 15500, 14, 3], [34.0, 17500, 10, 2], [78.0, 19000, 7, 1]], [[14.0, 17500, 14, 3], [34.0, 20000, 10, 2], [80.0, 21000, 7, 1]], [[14.0, 19000, 15, 3], [36.0, 22500, 11, 2], [86.0, 24000, 8, 1]], [[15.0, 26000, 16, 4], [40.0, 31000, 12, 2], [96.0, 33000, 8, 2]]]
const BITS := [0.35, 0.6, 1.0, 1.2, 1.4, 1.5, 1.6, 2.0]
const SIDES := 6                      # the plainer trees and the pictures are kept by sixths of the circle, so that what is behind one is not drawn
const STEP0 := 5.0; const STEP1 := 12.0; const STEP2 := 30.0      # so many metres driven, and the near list, the plainer, the pictures are put together anew
var land: MarchLand; var key := ""; var cells := 128; var q := 3
var ring: Array[MeshInstance3D] = []; var mats: Array[ShaderMaterial] = []      # (every one that wants to know where the eye is)
var near := {}; var mid := {}; var out := {}; var low := {}; var shade := {}; var cards: Array[MultiMeshInstance3D] = []; var wood: MultiMeshInstance3D; var river: MeshInstance3D
var _n0 := Vector2(1e9, 0); var _n1 := Vector2(1e9, 0); var _n2 := Vector2(1e9, 0); var _tex := {}; var _world: World

func setup(l: MarchLand, world: World) -> void:
	land = l; key = l.key; _world = world; q = clampi(Gfx.step, 0, 7); cells = [64, 96, 128, 128, 128, 128, 128, 160][q]; name = "March%d" % l.n
	for k: String in ["near", "far", "mask", "wide", "way"]: _tex[k] = ImageTexture.create_from_image(l.pics[k])
	_rings(); _plants(); _woods(); _lows()
	if l.level > -1e8:
		var pm := PlaneMesh.new(); pm.size = Vector2(2560, 1400); river = MeshInstance3D.new(); river.mesh = pm; river.material_override = _tell(MarchArt.water(key)); river.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; river.position = Vector3(0, l.level, 340.0); river.extra_cull_margin = 50.0
		(river.material_override as ShaderMaterial).set_shader_parameter("level", l.level); add_child(river)
## what every one of them knows of this land
func _tell(m: ShaderMaterial) -> ShaderMaterial:
	if mats.has(m): return m
	for k: Array in [["near_h", "near"], ["far_h", "far"], ["mask_tex", "mask"], ["wide_tex", "wide"], ["way_tex", "way"]]: m.set_shader_parameter(k[0], _tex[k[1]])
	m.set_shader_parameter("lift", Vector4(land._lo, land._st, land._flo, land._fst)); m.set_shader_parameter("form", Vector4(land.shape[0], land.shape[1], land.shape[2], land.shape[3])); m.set_shader_parameter("wide", land.wide); mats.push_back(m); return m

# ---------------- the ground ----------------
func _rings() -> void:
	var m := _tell(MarchArt.ground(key)); m.set_shader_parameter("cells", float(cells)); m.set_shader_parameter("canopy", Vector2(PICS - 10.0, PICS + 180.0)); var c := 0.25 if cells >= 128 else 0.3125
	var tops := AABB(Vector3(0, land._flo - 40.0, 0), Vector3(0, 1700.0, 0))
	for k in RINGS:
		for side in (1 if k == 0 else 4):
			var mi := MeshInstance3D.new(); mi.mesh = _piece(c, k, side); mi.material_override = m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var b := mi.mesh.get_aabb(); mi.custom_aabb = AABB(Vector3(b.position.x - c * 2, tops.position.y, b.position.z - c * 2), Vector3(b.size.x + c * 4, tops.size.y, b.size.z + c * 4))
			mi.set_meta("c", c); ring.push_back(mi); add_child(mi)
		c *= 2.0
## one ring's piece: the whole square (k 0), or a side of the frame round the ring inside it. That one may stand one of this ring's cells to
## either side (its own steps are half as wide), so the corners on the inner edge are told to follow it (UV2), and a row of cells folds away
func _piece(c: float, k: int, side: int) -> ArrayMesh:
	var h := cells / 2; var e := cells / 4; var x0 := -h; var x1 := h; var z0 := -h; var z1 := h
	if k > 0:
		match side:
			0: z1 = -e + 1
			1: z0 = e
			2: z0 = -e + 1; z1 = e; x1 = -e + 1
			3: z0 = -e + 1; z1 = e; x0 = e
	var v := PackedVector3Array(); var uv := PackedVector2Array(); var uv2 := PackedVector2Array(); var ix := PackedInt32Array(); var w := x1 - x0 + 1
	for z in range(z0, z1 + 1):
		for x in range(x0, x1 + 1):
			v.push_back(Vector3(x * c, 0, z * c)); uv.push_back(Vector2(c, 0)); var f := Vector2.ZERO
			if k > 0 and x >= -e + 1 and x <= e and z >= -e + 1 and z <= e:
				if x == -e + 1: f.x = -1.0
				elif x == e: f.x = 1.0
				if z == -e + 1: f.y = -1.0
				elif z == e: f.y = 1.0
			uv2.push_back(f)
	for z in z1 - z0:
		for x in x1 - x0:
			var i := z * w + x; var even := ((x + x0) + (z + z0)) % 2 == 0      # (the diagonals in a herringbone, so that a ridge does not look sawn)
			ix.append_array(PackedInt32Array([i, i + 1, i + w + 1, i, i + w + 1, i + w]) if even else PackedInt32Array([i, i + 1, i + w, i + 1, i + w + 1, i + w]))
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_TEX_UV] = uv; a[Mesh.ARRAY_TEX_UV2] = uv2; a[Mesh.ARRAY_INDEX] = ix; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return m

# ---------------- what stands on it ----------------
func _many(mesh: Mesh, mat: Material, far: float, side := -1) -> MultiMeshInstance3D:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = mesh; var i := MultiMeshInstance3D.new(); i.multimesh = mm; i.material_override = mat; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; i.visible = false; i.set_meta("far", far)
	if side >= 0: i.set_meta("side", side)
	add_child(i); return i
func _plants() -> void:
	var t0: float = TREE0[q]; var t1: float = TREE1[q]; var l0: float = LOW0[q]; var l1: float = LOW1[q]; var there := {}
	for b: Variant in land.bins:
		if b != null: for k: int in b.k: there[k] = true
	for k: int in there:
		var nm: String = MarchLand.KINDS[k]
		if k < MarchLand.LOW:
			var tall := k < MarchLand.TREES; var a := t0 if tall else l0; var b := t1 if tall else l1; var f := 2.5
			var m0 := _tell(MarchArt.tree("a" if tall else "c", key, true)); m0.set_shader_parameter("band", Vector4(-2, -1, a - f, a)); near[k] = []
			for s in (3 if tall else 1): near[k].push_back(_many(MarchArt.plant(nm, 0), m0, a, s if tall else -1))
			var m1 := _tell(MarchArt.tree("b" if tall else "d", key, true)); m1.set_shader_parameter("band", Vector4(a - f, a, b - 6.0, b)); mid[k] = []
			for s in (SIDES if tall else 1): mid[k].push_back(_many(MarchArt.plant(nm, 1), m1, b, s if tall else -1))
			if tall and Gfx.fplus:
				var sh := _many(MarchArt.plant(nm, 1), MarchArt.shade(), b); sh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY; sh.layers = Gfx.stand_layers(true); shade[k] = sh
		else:
			var r: Array = [ROCK0[q], ROCK1[q], ROCK2[q]]; var ms: Array = []
			for i in 3:
				var m := _tell(MarchArt.rocks("abc"[i], key)); m.set_shader_parameter("band", Vector4(-2.0 if i == 0 else float(r[i - 1]) - 5.0, -1.0 if i == 0 else float(r[i - 1]), float(r[i]) - (5.0 if i < 2 else 40.0), r[i])); m.set_shader_parameter("level", land.level)
				ms.push_back(_many(MarchArt.plant(nm, i), m, r[i]))
			low[k] = ms
			if Gfx.fplus: var sh := _many(MarchArt.plant(nm, 1), null, r[0]); sh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY; sh.layers = Gfx.stand_layers(true); shade[k] = sh
	var fm := _tell(MarchArt.far_trees(key)); fm.set_shader_parameter("band", Vector4(t1 - 6.0, t1, PICS - 50.0, PICS))
	for s in SIDES: cards.push_back(_many(MarchArt.card(), fm, PICS, s))
	# (rocks throw their shadows with no picture of their own)
## whole stands, where single trees are no longer told: on the land near by every 30 m, on the far one every 62 m
func _woods() -> void:
	var m := _tell(MarchArt.woods(key)); m.set_shader_parameter("band", Vector4(PICS - 50.0, PICS, 3600.0, 4200.0)); var c0 := 0.25 if cells >= 128 else 0.3125; m.set_shader_parameter("stand", c0 * cells * 0.5); m.set_shader_parameter("grid", c0); var w: Image = land.pics.wide; var rows := PackedFloat32Array(); var mix_: Array = MarchLand.GROWS[key].mix
	for far in 2:
		var d := 62.0 if far else 30.0; var box := 3300.0 if far else MarchLand.BOX; var n := int(box / d)
		for j in range(-n, n):
			for i in range(-n, n):
				var c := MarchLand.chance(j, i, 900 + far); var x := (i + ((c & 255) / 255.0)) * d; var z := (j + ((c >> 8 & 255) / 255.0)) * d
				if far and maxf(absf(x), absf(z)) < MarchLand.BOX: continue
				var px := w.get_pixel(clampi(int((x + MarchLand.FAR) / MarchLand.WIDE), 0, 511), clampi(int((z + MarchLand.FAR) / MarchLand.WIDE), 0, 511)); var p := px.g
				if p * 1.5 < (c >> 16 & 255) / 255.0 + 0.10: continue
				if absf(land.road_at(x, z).x) < 24.0: continue
				var want := px.a; var k := 0 if want < float(mix_[0]) - 0.12 else (2 if want < float(mix_[0]) + 0.12 else (1 if want < float(mix_[1]) else 3)); var s := (0.72 + 0.35 * ((c >> 24 & 255) / 255.0)) * (1.25 if far else 1.0)
				if key == "snow": k = 1
				rows.append_array(PackedFloat32Array([s, k, 0, x, 0, s, 0, land.land(x, z) - 2.2 * s, 0, 0, s, z]))
	wood = _many(MarchArt.card(), m, 4200.0); wood.custom_aabb = AABB(Vector3(-4200, -200, -4200), Vector3(8400, 1900, 8400)); _fill(wood, rows)
## grass, ferns, cones, stones: laid out once, a square of each, and never touched again (MarchArt.SPRIG puts them where they belong)
func _lows() -> void:
	var W: Dictionary = MarchArt.LOWS[key]; var R := RandomNumberGenerator.new(); R.seed = 31; var g: Array = W.grass; var gt := ImageTexture.create_from_image(land.pics.grow); var was := 0.0; var n := 0
	for L: Array in GRASS[q]:
		var m := _tell(MarchArt.sprig("grass%d" % n, key, 0, {"reach": L[0], "from": was, "tall": g[0], "foot": _v3(g[1]), "tip": _v3(g[2]), "straw": _v3(g[3]), "dry": g[4], "where": Vector4(g[5][0], g[5][1], 0, 0), "thick": [1.0, 1.9, 3.2][n] * (1.5 if q == 0 else 1.0), "grow_tex": gt, "level": land.level}))
		_strew(MarchArt.tuft(L[2], L[3]), m, L[0], L[1], R); was = float(L[0]) * 0.80; n += 1
	var k: float = BITS[q]
	if W.has("fern"): var f: Array = W.fern; _strew(MarchArt.frond("fern", Rect2(3584, 1024, 512, 512), 6, 0.95, 0.42), _tell(MarchArt.sprig("fern", key, 1, {"reach": 42.0, "tall": f[0], "tip": _v3(f[1]), "straw": _v3(f[2]), "dry": f[3], "where": Vector4(f[4][0], f[4][1], 0, 0), "grow_tex": gt, "level": land.level})), 42.0, int(2600 * k), R)
	if W.has("cone"): var c: Array = W.cone; _strew(MarchArt.lump("cone", 1.45, 6), _tell(MarchArt.sprig("cone", key, 2, {"reach": 16.0, "tall": c[0], "foot": _v3(c[1]), "tip": _v3(c[2]), "where": Vector4(c[3][0], c[3][1], c[3][2], c[3][3]), "grow_tex": gt, "level": land.level})), 16.0, int(5200 * k), R)
	var s: Array = W.stone; _strew(MarchArt.lump("stone", 0.62, 7), _tell(MarchArt.sprig("stone", key, 2, {"reach": 26.0, "tall": s[0], "foot": _v3(s[1]), "tip": _v3(s[2]), "where": Vector4(s[3][0], s[3][1], s[3][2], s[3][3]), "grow_tex": gt, "level": land.level})), 26.0, int(7000 * k), R)
static func _v3(a: Array) -> Vector3: return Vector3(a[0], a[1], a[2])
func _strew(mesh: Mesh, mat: Material, reach: float, n: int, R: RandomNumberGenerator) -> void:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = mesh; mm.instance_count = n; var a := PackedFloat32Array(); a.resize(n * 12); var side := int(ceil(sqrt(n)))
	for i in n:      # (a grid, each shaken out of its place: no bare spots and no clumps but where the land wants them)
		var x := ((i % side + R.randf()) / side * 2.0 - 1.0) * reach; var z := ((i / side + R.randf()) / side * 2.0 - 1.0) * reach; var t := R.randf() * TAU; var o := i * 12; var c := cos(t); var s := sin(t)
		a[o] = c; a[o + 2] = s; a[o + 3] = x; a[o + 5] = 1.0; a[o + 8] = -s; a[o + 10] = c; a[o + 11] = z
	mm.buffer = a; var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = mat; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.custom_aabb = AABB(Vector3(-1e4, -1e4, -1e4), Vector3(2e4, 2e4, 2e4)); add_child(mi)
func _fill(i: MultiMeshInstance3D, rows: PackedFloat32Array) -> void:
	var n := rows.size() / 12; var mm := i.multimesh
	if mm.instance_count < n or mm.instance_count > n * 3 + 600: mm.instance_count = n + n / 4
	mm.visible_instance_count = n; i.visible = n > 0
	if n == 0: return
	var k := mm.instance_count * 12
	if rows.size() < k: rows.resize(k)
	mm.buffer = rows
## the box one of the lists is looked for in by the camera: a sector of the circle round the eye, or the whole of it
func _box(i: MultiMeshInstance3D, e: Vector3) -> void:
	var far := float(i.get_meta("far")) + 24.0; var lo := Vector2(e.x - far, e.z - far); var hi := Vector2(e.x + far, e.z + far)
	if i.has_meta("side"):
		var n := 3 if near.values().any(func(a: Array) -> bool: return a.has(i)) else SIDES; var s := int(i.get_meta("side")); lo = Vector2(e.x, e.z); hi = lo
		for k in 5:
			var a := (s + k / 4.0) * TAU / n; var p := Vector2(e.x + cos(a) * far * 1.12, e.z + sin(a) * far * 1.12); lo = lo.min(p); hi = hi.max(p)
		lo -= Vector2(30, 30); hi += Vector2(30, 30)
	i.custom_aabb = AABB(Vector3(lo.x, e.y - 320.0, lo.y), Vector3(hi.x - lo.x, 700.0, hi.y - lo.y))

## once a frame: where one looks from (the camera's place), and how much closer a scope brings things
func look(e: Vector3) -> void:
	for m in mats: m.set_shader_parameter("eye", e)
	for r in ring: var c: float = r.get_meta("c") * 2.0; r.position = Vector3(floor(e.x / c) * c, 0.0, floor(e.z / c) * c)
	var at := Vector2(e.x, e.z)
	if at.distance_squared_to(_n2) > STEP2 * STEP2: _n2 = at; _far_list(e); return      # (one of the three in a frame is enough)
	if at.distance_squared_to(_n1) > STEP1 * STEP1: _n1 = at; _mid_list(e); return
	if at.distance_squared_to(_n0) > STEP0 * STEP0: _n0 = at; _near_list(e)
## all three at once (a stretch just begun, a cut)
func settle(e: Vector3) -> void:
	var at := Vector2(e.x, e.z); _n0 = at; _n1 = at; _n2 = at; look(e); _far_list(e); _mid_list(e); _near_list(e)
func _around(e: Vector3, far: float) -> PackedInt32Array:
	var B := MarchLand.BIN; var o := PackedInt32Array(); var c0 := maxi(0, int((e.x - far + MarchLand.BOX) / B)); var c1 := mini(MarchLand.BINS - 1, int((e.x + far + MarchLand.BOX) / B)); var r0 := maxi(0, int((e.z - far + MarchLand.BOX) / B)); var r1 := mini(MarchLand.BINS - 1, int((e.z + far + MarchLand.BOX) / B))
	for r in range(r0, r1 + 1):
		for c in range(c0, c1 + 1):
			if land.bins[r * MarchLand.BINS + c] == null: continue
			var dx := (c + 0.5) * B - MarchLand.BOX - e.x; var dz := (r + 0.5) * B - MarchLand.BOX - e.z
			if dx * dx + dz * dz < (far + B * 0.71) * (far + B * 0.71): o.push_back(r * MarchLand.BINS + c)
	return o
func _side(b: int, e: Vector3, n: int) -> int:
	var a := atan2((b / MarchLand.BINS + 0.5) * MarchLand.BIN - MarchLand.BOX - e.z, (b % MarchLand.BINS + 0.5) * MarchLand.BIN - MarchLand.BOX - e.x); return int(fposmod(a, TAU) / TAU * n) % n
func _far_list(e: Vector3) -> void:
	var r: Array = []; for s in SIDES: r.push_back(PackedFloat32Array())
	for b in _around(e, PICS + STEP2): r[_side(b, e, SIDES)].append_array(land.bins[b].far)
	for s in SIDES: _fill(cards[s], r[s]); _box(cards[s], e)
func _mid_list(e: Vector3) -> void:
	var t: float = TREE1[q] + STEP1; var l: float = LOW1[q] + STEP1; var rk: float = ROCK2[q] + STEP1; var rows := {}; var all := {}
	for k: int in mid: rows[k] = []; for s in (mid[k] as Array).size(): rows[k].push_back(PackedFloat32Array())
	for k: int in low: all[k] = PackedFloat32Array()
	for k: int in shade: if k < MarchLand.LOW: all[k] = PackedFloat32Array()
	for b in _around(e, maxf(maxf(t, rk), l)):
		var d: Dictionary = land.bins[b].k; var dx := (b % MarchLand.BINS + 0.5) * MarchLand.BIN - MarchLand.BOX - e.x; var dz := (b / MarchLand.BINS + 0.5) * MarchLand.BIN - MarchLand.BOX - e.z; var far := sqrt(dx * dx + dz * dz) - MarchLand.BIN * 0.71; var s := _side(b, e, SIDES)
		for k: int in d:
			if k < MarchLand.TREES:
				if far < t: rows[k][s].append_array(d[k])
				if far < t and all.has(k): all[k].append_array(d[k])
			elif k < MarchLand.LOW:
				if far < l: rows[k][0].append_array(d[k])
			elif far < rk: all[k].append_array(d[k])
	for k: int in mid: for s in (mid[k] as Array).size(): _fill(mid[k][s], rows[k][s]); _box(mid[k][s], e)
	for k: int in shade: if k < MarchLand.LOW: _fill(shade[k], all[k]); _box(shade[k], e)
	for k: int in low: _fill(low[k][2], all[k]); _box(low[k][2], e)
## the ones in full, one by one: only those that are near enough
func _near_list(e: Vector3) -> void:
	var t: float = TREE0[q] + STEP0; var l: float = LOW0[q] + STEP0; var r0: float = ROCK0[q] + STEP0; var r1: float = ROCK1[q] + STEP0; var rows := {}
	for k: int in near: rows[k] = []; for s in (near[k] as Array).size(): rows[k].push_back(PackedFloat32Array())
	for k: int in low: rows[k] = [PackedFloat32Array(), PackedFloat32Array()]
	for b in _around(e, maxf(t, r1)):
		var d: Dictionary = land.bins[b].k
		for k: int in d:
			var a: PackedFloat32Array = d[k]; var reach := t if k < MarchLand.TREES else (l if k < MarchLand.LOW else r1); reach *= reach
			for i in range(0, a.size(), 12):
				var dx := a[i + 3] - e.x; var dz := a[i + 11] - e.z; var w := dx * dx + dz * dz
				if w > reach: continue
				if k >= MarchLand.LOW: rows[k][1].append_array(a.slice(i, i + 12)); if w < r0 * r0: rows[k][0].append_array(a.slice(i, i + 12))
				elif k >= MarchLand.TREES: rows[k][0].append_array(a.slice(i, i + 12))
				else: rows[k][int(fposmod(atan2(dz, dx), TAU) / TAU * 3.0) % 3].append_array(a.slice(i, i + 12))
	for k: int in near: for s in (near[k] as Array).size(): _fill(near[k][s], rows[k][s]); _box(near[k][s], e)
	for k: int in low:
		for i in 2: _fill(low[k][i], rows[k][i]); _box(low[k][i], e)
		if shade.has(k): _fill(shade[k], rows[k][1]); _box(shade[k], e)
func gone() -> void: mats.clear(); _tex.clear(); queue_free()
