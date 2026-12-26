extends SceneTree
## turns tools/wife's meshes and shifts (game.py's wife.bin) into Godot's own resources:
## godot --headless --path godot -s ../tools/wife/pack.gd -- <wife.bin> (writes res://art/wife/wife_0.res, _1, _2, wife_hair_0.res, _1, _2, wife_shifts.res, wife_shifts_s.res)
const W := 1024   # (the table of shifts goes on in rows of so many)
const HAS := [6, 5, 3]   # (how many shifts a point of each group has: game.py's GROUPS)
func _init() -> void:
	var f := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.READ); DirAccess.make_dir_recursive_absolute("res://art/wife")
	assert(f.get_buffer(4).get_string_from_ascii() == "WIF1"); var all: Array = []
	for lv in f.get_32():
		var ss: Array = []
		for s in f.get_32():
			var n := f.get_32(); var ni := f.get_32(); var a := []; a.resize(Mesh.ARRAY_MAX); ss.push_back(a)
			a[Mesh.ARRAY_VERTEX] = f.get_buffer(n * 12).to_vector3_array(); a[Mesh.ARRAY_NORMAL] = f.get_buffer(n * 12).to_vector3_array()
			a[Mesh.ARRAY_TANGENT] = f.get_buffer(n * 16).to_float32_array(); a[Mesh.ARRAY_TEX_UV] = f.get_buffer(n * 8).to_vector2_array(); a[Mesh.ARRAY_COLOR] = colours(f.get_buffer(n * 4))
			a[Mesh.ARRAY_TEX_UV2] = f.get_buffer(n * 8).to_vector2_array(); a[Mesh.ARRAY_CUSTOM0] = floats(f.get_buffer(n * 4), 1.0); a[Mesh.ARRAY_CUSTOM1] = floats(f.get_buffer(n * 4), 255.0); a[Mesh.ARRAY_INDEX] = f.get_buffer(ni * 4).to_int32_array()
		all.push_back(ss)
	# each point's place in the table (what no mesh has left of a piece goes): those the middle and the far mesh have come first in each group, so that who has no finest
	# mesh (the web version, the app) needs only the first part of each: wife_shifts_s.res
	var to: Array[Dictionary] = [{}, {}, {}]; var few: Array = []
	for lv: int in [1, 2, 0]:
		if lv == 0: few = to.map(func(q: Dictionary) -> int: return q.size())
		for a: Array in all[lv]:
			var u: PackedVector2Array = a[Mesh.ARRAY_TEX_UV2]
			for i in u.size():
				var g := int(u[i].y + 0.5); if g == 0 or u[i].x < -0.5: continue
				var r := int(u[i].x + 0.5); if not to[g - 1].has(r): to[g - 1][r] = to[g - 1].size()
				u[i].x = to[g - 1][r]
			a[Mesh.ARRAY_TEX_UV2] = u
	for lv in all.size():
		var m := ArrayMesh.new(); var pts := 0; var tris := 0
		for a: Array in all[lv]:
			pts += a[Mesh.ARRAY_VERTEX].size(); tris += a[Mesh.ARRAY_INDEX].size() / 3
			m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT))
		save(m, "wife_%d" % lv); print("  points ", pts, " triangles ", tris, " box ", m.get_aabb())
	var was: Array[int] = [0]; for g in 3: was.push_back(was[g] + f.get_32())
	var d := f.get_buffer(was[3] * 12).to_float32_array()
	for some: bool in [false, true]:
		var of := PackedInt32Array(); var at := 0; var n: Array = few if some else to.map(func(q: Dictionary) -> int: return q.size())
		for g in 3: of.append_array([at, HAS[g], [0, 6, 11][g]]); at += n[g] * HAS[g] * 2
		var h := ceili(float(at) / W); var o := PackedFloat32Array(); o.resize(W * h * 3)
		for g in 3:
			var e: int = HAS[g] * 6
			for r: int in to[g]:
				var k: int = to[g][r]; if k >= n[g]: continue
				for j in e: o[of[g * 3] * 3 + k * e + j] = d[was[g] * 3 + r * e + j]
		var im := Image.create_from_data(W, h, false, Image.FORMAT_RGBF, o.to_byte_array()); im.convert(Image.FORMAT_RGBH); var t := ImageTexture.create_from_image(im); t.set_meta("of", of)   # (where each group's begin, how many a point has, which is the first of `looks`: WifeArt)
		save(t, "wife_shifts_s" if some else "wife_shifts"); print("  shifts ", at, " ", im.get_size(), " ", of, " points ", n)
	for lv in f.get_32():
		var n := f.get_32(); var ni := f.get_32(); var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = f.get_buffer(n * 12).to_vector3_array(); a[Mesh.ARRAY_NORMAL] = f.get_buffer(n * 12).to_vector3_array(); a[Mesh.ARRAY_TANGENT] = f.get_buffer(n * 16).to_float32_array(); a[Mesh.ARRAY_TEX_UV] = f.get_buffer(n * 8).to_vector2_array(); a[Mesh.ARRAY_COLOR] = colours(f.get_buffer(n * 4)); a[Mesh.ARRAY_INDEX] = f.get_buffer(ni * 4).to_int32_array()
		var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES); save(m, "wife_hair_%d" % lv); print("  hair ", n, " ", ni / 3, " box ", m.get_aabb())
	quit()
func save(m: Resource, name_: String) -> void: var p := "res://art/wife/%s.res" % name_; print(p, " ", error_string(ResourceSaver.save(m, p, ResourceSaver.FLAG_COMPRESS)))
func colours(b: PackedByteArray) -> PackedColorArray:
	var o := PackedColorArray(); o.resize(b.size() / 4)
	for i in o.size(): o[i] = Color8(b[i * 4], b[i * 4 + 1], b[i * 4 + 2], b[i * 4 + 3])
	return o
## four small numbers a point, as floats: the web's renderer reads only the first of four bytes (measured for the rhino, 1.98.0)
func floats(b: PackedByteArray, by: float) -> PackedFloat32Array:
	var o := PackedFloat32Array(); o.resize(b.size())
	for i in b.size(): o[i] = b[i] / by
	return o
