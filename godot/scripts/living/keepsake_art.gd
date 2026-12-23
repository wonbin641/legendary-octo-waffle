class_name KeepsakeArt
extends RefCounted
## The living room's toys' paint and how they are put together (1.90.0, the owner's guide §6): every kind's meshes are made
## with ArtKit (scripts/artkit.gd) in the art's material (RaceArt.mat: its colours, metal, roughness and patterns are its
## meshes'), once for all the toys of a kind, at three fineness levels (near, a little coarser, far); one two-sided material
## for paper and film; their skins (a hit's flash, wet, sticky with soda, scorched), each made once and shared; and each
## kind's far mesh, its parts merged as they stand at rest. Faces are painted as shapes (eyes, cheeks, mouths, brows): no
## picture to load, sharp at any distance

const DETAIL := [1.0, 0.55, 0.35]   # how finely round things are cut: near, out to FAR, far
const FAR_TRIS := 1200              # a toy's far mesh at most this many triangles (the guide's 5.2: one mesh, one material)
const MID_TRIS := 4000              # ...and its parts together a little coarser (lod 1, out to FAR) at most this many (the guide's
                                    # 5.2; the matryoshka BIG times it, as the guide gives her near 20,000 against the others' 9,000)
const BIG := 2.2
const PAINTED := 6                  # a part with more colours than this in its vertices is painted (thinned at most once)
# the palette (the guide's)
const LACQUER := "f07a1e"      # the tumbler's glossy orange
const CREAM := "f4e3c8"        # faces, porcelain
const BLUSH := "e25b5b"        # cheeks
const INK := "1e1b1a"          # painted eyes and lines
const NAVY := "1f3f8f"         # the jack-in-the-box's tin
const MUSTARD := "f2c230"      # its diamonds
const BRASS := "c9a44c"        # brass fittings
const STEEL := "b8c2cc"        # the battle top's disc
const TEAL := "26c6c0"         # its ring
const RED := "c8323a"          # soldiers' coats, the jester's diamonds
const WHITE := "f4f1e8"        # paper, trousers, the jester's other diamonds
const BLACK := "1d1d22"        # boots, shakos
const GOLD := "e0b44c"         # braid, buttons, the matryoshka's leaf
const FELT := "3a5a40"         # the felt under things
const FROG := "6fbf4a"         # the bubble frog's green
const PINK := "f2a6b8"         # the ballerina's tutu
const WOOD := "b98a57"         # the marionette's limbs
const MAT_RED := "b3262e"      # the matryoshka's red
const FLOWER := "f0c419"

static var _mat: ShaderMaterial = null
static var _two: ShaderMaterial = null
static var _skins := {}
static var _far := {}
static var _chains := {}  # a part's mesh at lod 1 thinned: key -> [its arrays (made afresh), its chain of index arrays, each about half the one before]
static var _lvl := {}     # "key#k" -> the part at lod 1 thinned k times (an ArrayMesh)
static var _plan := {}    # a toy's parts (its kind and their keys) -> {key: k}: how often each is thinned at lod 1
static var _steps := {}   # key -> its part's triangles at lod 1 as built and at each step it may be thinned to (steps)

## the art's material, one for all the room's toys (their colours are their meshes')
static func mat() -> ShaderMaterial:
	if _mat == null: _mat = RaceArt.mat(false)
	return _mat
## ...and the same seen from both sides (paper, a tutu's net, a crane's wings)
static func two() -> ShaderMaterial:
	if _two == null: _two = RaceArt.mat(false, {}, true)
	return _two

## a skin: flashed by a hit (1.25 times as bright), wet (darker, glossy), sticky (the soda's colour), scorched (0..3)
static func skin(two_sided: bool, fl: bool, wet: bool, goo: String, ch: int) -> ShaderMaterial:
	if not fl and not wet and goo == "" and ch == 0: return two() if two_sided else mat()
	var key := "%d%d%d%s%d" % [1 if two_sided else 0, 1 if fl else 0, 1 if wet else 0, goo, ch]
	if not _skins.has(key):
		var m: ShaderMaterial = (two() if two_sided else mat()).duplicate()
		var mul := Vector3.ONE * (1.25 if fl else 1.0)
		if wet: mul *= Vector3(0.61, 0.68, 0.79)   # (ToyBot.skin_mat's: ToyBreak.skin_col's wet, made linear)
		m.set_shader_parameter("skin_mul", mul)
		if goo != "": var g: Color = (ToyBreak.GOO_COL[goo] as Color).srgb_to_linear(); m.set_shader_parameter("skin_goo", Vector4(g.r, g.g, g.b, 0.6))
		m.set_shader_parameter("skin_char", [0.0, 0.4, 0.66, 0.85][clampi(ch, 0, 3)])
		m.set_shader_parameter("skin_rough", 0.97 if ch >= 2 else (0.16 if goo != "" else (0.07 if wet else -1.0)))
		_skins[key] = m
	return _skins[key]

## a toy's meshes in their skin for what is on it now (LivingFoes._skin); parts in a material of their own keep it
static func dress(e: Enemies.Foe, fl: bool, wet: bool, goo: String, ch: int) -> void:
	for it: Array in e.k.lparts:
		var mi: MeshInstance3D = it[0]
		if not is_instance_valid(mi) or mi.has_meta("own"): continue
		mi.material_override = skin(mi.has_meta("two"), fl, wet, goo, ch)
	if e.far != null and is_instance_valid(e.far): e.far.material_override = skin(false, fl, wet, goo, ch)

## a mesh of a kind's, made once at each fineness (lod 0, 1, 2) and kept (make(k: ArtKit) draws it)
static func mesh(key: String, make: Callable, lod: int) -> ArrayMesh:
	return RaceArt.built("ks_%s@%d" % [key, lod], make, DETAIL[clampi(lod, 0, 2)])

## a part at lod 1 thinned k times (each about half: the chain fewer() picks from), made once and kept; 0: as built
static func thinned(key: String, make: Callable, k: int) -> ArrayMesh:
	if k <= 0: return mesh(key, make, 1)
	var c := _chain(key, make); var ch: Array = c[1]
	if ch.is_empty(): return mesh(key, make, 1)
	k = mini(k, ch.size()); var id := "%s#%d" % [key, k]
	if not _lvl.has(id):
		var out := _kept(c[0], ch[k - 1]); var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, out)
		m.set_meta("built", true); m.set_meta("arrays", out)   # (RaceArt.arrays reads these, not the card)
		_lvl[id] = m
	return _lvl[id]

static func _chain(key: String, make: Callable) -> Array:
	if not _chains.has(key):
		var a := ArtKit.new(); a.detail = DETAIL[1]; make.call(a)   # (its arrays made afresh: reading the card's back stalls it)
		var arr := []; arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = a.vs; arr[Mesh.ARRAY_NORMAL] = a.ns; arr[Mesh.ARRAY_COLOR] = a.cs; arr[Mesh.ARRAY_TEX_UV] = a.u1; arr[Mesh.ARRAY_TEX_UV2] = a.u2; arr[Mesh.ARRAY_INDEX] = a.idx
		var ch: Array = []
		if a.idx.size() > 48 * 3:
			var im := ImporterMesh.new(); im.add_surface(Mesh.PRIMITIVE_TRIANGLES, arr); im.generate_lods(60.0, 60.0, [])
			for l in im.get_surface_lod_count(0): ch.push_back(im.get_surface_lod_indices(0, l))
		_chains[key] = [arr, ch]
	return _chains[key]

## how often each of a toy's parts is thinned at lod 1 so that those showing as it stands are together under MID_TRIS (the
## matryoshka BIG times it): one step at a time, the step that saves the most first (so the big round parts give way and
## the small ones, a face's eyes and buttons, stay as they are), each at most three times (an eighth; never under 64
## triangles), a part painted in its vertices' colours (more than PAINTED of them: the music box's scrolls and medallion) at
## most once, as its paint goes with its corners; worked out once for a kind's set of parts (LivingFoes.warm, at rest). A
## part hidden then (inside a box, inside a doll) stays as built
static func plan(e: Enemies.Foe) -> Dictionary:
	var sig := e.type
	for it: Array in e.k.lparts: sig += "|" + str(it[1])
	if _plan.has(sig): return _plan[sig]
	var counts := {}; var uses := {}; var ks := {}; var tot := 0
	for it: Array in e.k.lparts:
		if not _shows(e, it[0]): continue
		var key := str(it[1]); uses[key] = int(uses.get(key, 0)) + 1
		if not counts.has(key): counts[key] = steps(key, it[2]); ks[key] = 0
		tot += int(counts[key][0])
	var cap := float(MID_TRIS) * (BIG if e.type in ["matryoshka", "cooker"] else 1.0)
	while tot > cap:
		var best := ""; var most := 0
		for key: String in ks:
			var k: int = ks[key]; var cs: Array = counts[key]
			if k + 1 >= cs.size(): continue
			var w := (int(cs[k]) - int(cs[k + 1])) * int(uses[key])
			if w > most: most = w; best = key
		if best == "": break
		tot -= most; ks[best] = int(ks[best]) + 1
	_plan[sig] = ks
	return ks

## a part's triangles at lod 1 as built, then thinned once, twice, ... as far as it may be (plan): at most three times (an
## eighth), one painted in its vertices' colours (more than PAINTED of them) at most once, never under 64 triangles. Once a key
static func steps(key: String, make: Callable) -> Array:
	if not _steps.has(key):
		var c := _chain(key, make); var cs: Array = [(c[0][Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3]
		for li: PackedInt32Array in c[1]: cs.push_back(li.size() / 3)
		var cols := {}
		for col: Color in (c[0][Mesh.ARRAY_COLOR] as PackedColorArray): cols[col] = true
		cs.resize(mini(cs.size(), 2 if cols.size() > PAINTED else 4))   # (at most once painted, else three times: an eighth)
		while cs.size() > 1 and int(cs[cs.size() - 1]) < 64: cs.resize(cs.size() - 1)   # (and never under 64 triangles)
		_steps[key] = cs
	return _steps[key]

static func _shows(e: Enemies.Foe, mi: MeshInstance3D) -> bool:
	if not is_instance_valid(mi) or mi.has_meta("far_only"): return false
	var a: Node = mi
	while a != null and a != e.g:
		if not (a as Node3D).visible: return false
		a = a.get_parent()
	return true

## a part of a toy: its mesh at its finest under `parent`, placed at `at`, listed on the toy (its fineness changes with
## distance: set_lod; its skin with what is on it: dress). two: paper or film, seen from both sides. m: a material of its own
static func part(e: Enemies.Foe, parent: Node3D, key: String, make: Callable, at := Transform3D.IDENTITY, two_sided := false, m: Material = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); mi.mesh = mesh(key, make, int(e.k.get("lod", 0))); mi.transform = at
	if m != null: mi.material_override = m; mi.set_meta("own", true)
	else: mi.material_override = two() if two_sided else mat()
	if two_sided: mi.set_meta("two", true)
	parent.add_child(mi); (e.k.lparts as Array).push_back([mi, key, make])
	return mi
## a pivot to pose (an empty node: a joint), under parent at p
static func joint(parent: Node3D, p: Vector3, r := Vector3.ZERO) -> Node3D:
	var n := Node3D.new(); n.position = p; n.rotation = r; parent.add_child(n); return n

## its fineness: 0 near (a computer), 1 a little coarser (out to FAR, and a phone throughout), 2 the coarsest (past FAR, for
## those with no far mesh)
static func set_lod(e: Enemies.Foe, lod: int) -> void:
	if int(e.k.lod) == lod: return
	e.k.lod = lod; var pl: Dictionary = plan(e) if lod == 1 else {}
	for it: Array in e.k.lparts:
		if is_instance_valid(it[0]): (it[0] as MeshInstance3D).mesh = pick(str(it[1]), it[2], lod, int(pl.get(str(it[1]), 0)))

## a part's mesh at a fineness: 0 as built, finest; 1 built a little coarser and thinned k times (its toy's plan); 2 the
## coarsest: built at DETAIL[2] or thinned as far as it may be (steps), whichever has fewer triangles (a big round part thinned
## has fewer than its coarsest build: the matryoshka's shells), so a toy never has more past FAR than out to it
static func pick(key: String, make: Callable, lod: int, k := 0) -> ArrayMesh:
	if lod <= 0: return mesh(key, make, 0)
	if lod == 1: return thinned(key, make, k)
	var a := mesh(key, make, 2); var b := thinned(key, make, steps(key, make).size() - 1)
	return a if _tris(a) <= _tris(b) else b

static func _tris(m: ArrayMesh) -> int: return m.surface_get_array_index_len(0) / 3 if m != null and m.get_surface_count() > 0 else 0

## its far mesh: its parts merged as they stand now (built with it: at rest), at the coarsest; made once a key (a kind and
## its look) and shared. key "": none (it is small or it is never far in one piece: the cranes, the marionettes)
static func far_of(e: Enemies.Foe, key: String) -> void:
	if key == "": return
	if not _far.has(key): _far[key] = merge(e)
	if e.k.get("warm", false): return
	var mi := MeshInstance3D.new(); mi.mesh = _far[key]; mi.material_override = mat(); mi.visible = false; e.g.add_child(mi); e.far = mi

## its parts (those showing) as one mesh, at the coarsest, in its own frame
static func merge(e: Enemies.Foe) -> ArrayMesh:
	var vs := PackedVector3Array(); var ns := PackedVector3Array(); var cs := PackedColorArray(); var uv := PackedVector2Array(); var uv2 := PackedVector2Array(); var idx := PackedInt32Array()
	for it: Array in e.k.lparts:
		var mi: MeshInstance3D = it[0]
		if not is_instance_valid(mi) or not e.g.is_ancestor_of(mi): continue   # (a part gone off as a piece of its own)
		if (not mi.visible and not mi.has_meta("far_only")) or mi.has_meta("own") or mi.has_meta("no_far"): continue   # (far_only: hidden near, drawn in the far mesh: a see-through part's stand-in)
		var t := Transform3D.IDENTITY; var a: Node = mi; var ok := true
		while a != e.g:
			if not (a as Node3D).visible: ok = false
			t = (a as Node3D).transform * t; a = a.get_parent()
		if not ok: continue
		var arr: Array = RaceArt.arrays(mesh(str(it[1]), it[2], 2)); var nb := t.basis.inverse().transposed(); var o := vs.size()
		for v: Vector3 in arr[Mesh.ARRAY_VERTEX]: vs.push_back(t * v)
		for n: Vector3 in arr[Mesh.ARRAY_NORMAL]: ns.push_back((nb * n).normalized())
		cs.append_array(arr[Mesh.ARRAY_COLOR]); uv.append_array(arr[Mesh.ARRAY_TEX_UV]); uv2.append_array(arr[Mesh.ARRAY_TEX_UV2])
		for i: int in arr[Mesh.ARRAY_INDEX]: idx.push_back(i + o)
	var out := []; out.resize(Mesh.ARRAY_MAX)
	out[Mesh.ARRAY_VERTEX] = vs; out[Mesh.ARRAY_NORMAL] = ns; out[Mesh.ARRAY_COLOR] = cs; out[Mesh.ARRAY_TEX_UV] = uv; out[Mesh.ARRAY_TEX_UV2] = uv2; out[Mesh.ARRAY_INDEX] = idx
	var am := ArrayMesh.new()
	if not vs.is_empty(): am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, fewer(out, FAR_TRIS) if idx.size() > FAR_TRIS * 3 else out)
	return am

## the same surface with at most n triangles, or as few as it goes (meshoptimizer through the importer's chain of LODs, each
## about half the one before, its edges collapsed where the shape and its normals change least; the colours stay the
## vertices' own): the first in the chain at or under n, its vertices only those still used. Some 10 to 40 ms a far mesh,
## once (they are made while the stage is being built)
static func fewer(arr: Array, n: int) -> Array:
	var im := ImporterMesh.new(); im.add_surface(Mesh.PRIMITIVE_TRIANGLES, arr)
	im.generate_lods(60.0, 60.0, [])
	var li: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	for l in im.get_surface_lod_count(0):
		li = im.get_surface_lod_indices(0, l)
		if li.size() <= n * 3: break
	return _kept(arr, li)

## the arrays with these triangles (li) only, and of the vertices only those they use
static func _kept(arr: Array, li: PackedInt32Array) -> Array:
	var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]; var ns: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var cs: PackedColorArray = arr[Mesh.ARRAY_COLOR]; var uv: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV]; var uv2: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV2]
	var to := PackedInt32Array(); to.resize(vs.size()); to.fill(-1)
	var v2 := PackedVector3Array(); var n2 := PackedVector3Array(); var c2 := PackedColorArray(); var u2 := PackedVector2Array(); var w2 := PackedVector2Array()
	var i2 := PackedInt32Array(); i2.resize(li.size())
	for i in li.size():
		var v := li[i]
		if to[v] < 0:
			to[v] = v2.size(); v2.push_back(vs[v]); n2.push_back(ns[v]); c2.push_back(cs[v]); u2.push_back(uv[v]); w2.push_back(uv2[v])
		i2[i] = to[v]
	var out := []; out.resize(Mesh.ARRAY_MAX)
	out[Mesh.ARRAY_VERTEX] = v2; out[Mesh.ARRAY_NORMAL] = n2; out[Mesh.ARRAY_COLOR] = c2; out[Mesh.ARRAY_TEX_UV] = u2; out[Mesh.ARRAY_TEX_UV2] = w2; out[Mesh.ARRAY_INDEX] = i2
	return out

## the shared skins made ahead (a hit's flash, wet; behind the loading card), so a first hit makes no shader
static func warm() -> void:
	for tw: bool in [false, true]:
		for fl: bool in [false, true]:
			for w: bool in [false, true]: skin(tw, fl, w, "", 0)

# ---------------- painted faces and small shared shapes ----------------
## a painted eye on a surface whose outward normal is +z at its centre: a dark oval with a white glint (sz its radius)
static func eye(k: ArtKit, at: Vector3, sz: float, look := Vector3.ZERO) -> void:
	k.push(Transform3D(Basis.IDENTITY, at))
	k.paint(INK, 0.0, 0.25).ball(Vector3.ZERO, Vector3(sz, sz * 1.25, sz * 0.32), 10, 6)
	k.paint("ffffff", 0.0, 0.15).ball(Vector3(sz * 0.32, sz * 0.42, sz * 0.24) + look, Vector3.ONE * sz * 0.3, 6, 4)
	k.pop()
## a round blush on a cheek (flat, its normal +z)
static func cheek(k: ArtKit, at: Vector3, r: float, col := BLUSH) -> void:
	k.paint(col, 0.0, 0.5).ball(at, Vector3(r, r * 0.8, r * 0.18), 10, 5)
## a smile: a thin tube along a curve in the face's plane (x across, y up), w its half width, d how deep it curves
static func smile(k: ArtKit, at: Vector3, w: float, d: float, th: float, col := INK) -> void:
	var pts := PackedVector3Array()
	for i in 9: var u := -1.0 + 2.0 * i / 8.0; pts.push_back(at + Vector3(u * w, -d * (1.0 - u * u), 0.0))
	k.paint(col, 0.0, 0.4).tube(pts, th, 6)
