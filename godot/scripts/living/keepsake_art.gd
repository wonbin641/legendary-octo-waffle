class_name KeepsakeArt
extends RefCounted
## The living room's toys' paint and how they are put together (1.90.0, the owner's guide §6): every kind's meshes are made
## with ArtKit (scripts/artkit.gd) in the art's material (RaceArt.mat: its colours, metal, roughness and patterns are its
## meshes'), once for all the toys of a kind, at three fineness levels (near, a little coarser, far); one two-sided material
## for paper and film; their skins (a hit's flash, wet, sticky with soda, scorched), each made once and shared; and each
## kind's far mesh, its parts merged as they stand at rest. Faces are painted as shapes (eyes, cheeks, mouths, brows): no
## picture to load, sharp at any distance

const DETAIL := [1.0, 0.55, 0.35]   # how finely round things are cut: near, out to FAR, far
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

## its fineness: 0 near (a computer), 1 a little coarser (out to FAR, and a phone throughout)
static func set_lod(e: Enemies.Foe, lod: int) -> void:
	if int(e.k.lod) == lod: return
	e.k.lod = lod
	for it: Array in e.k.lparts:
		if is_instance_valid(it[0]): (it[0] as MeshInstance3D).mesh = mesh(str(it[1]), it[2], lod)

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
	if not vs.is_empty(): am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, out)
	return am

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
