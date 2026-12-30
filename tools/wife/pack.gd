extends SceneTree
## turns tools/wife's meshes, shifts and locks (pack.py's wife.bin, wife_locks.bin) into Godot's own resources:
## godot --headless --path godot -s ../tools/wife/pack.gd -- <folder with the two> (writes res://art/wife/wife_0.res, _1, _2 and the light wife_s.res, wife_shifts.res, wife_locks.res and theirs, *_s.res)
func _init() -> void:
	var dir: String = OS.get_cmdline_user_args()[0]; DirAccess.make_dir_recursive_absolute("res://art/wife"); var f := FileAccess.open(dir + "/wife.bin", FileAccess.READ)
	assert(f.get_buffer(4).get_string_from_ascii() == "WIF3")
	for lv in f.get_32():
		var m := ArrayMesh.new(); var pts := 0; var tris := 0
		for s in f.get_32():
			var n := f.get_32(); var ni := f.get_32(); var a := []; a.resize(Mesh.ARRAY_MAX); pts += n; tris += ni / 3
			a[Mesh.ARRAY_VERTEX] = f.get_buffer(n * 12).to_vector3_array(); a[Mesh.ARRAY_NORMAL] = f.get_buffer(n * 12).to_vector3_array(); a[Mesh.ARRAY_TANGENT] = f.get_buffer(n * 16).to_float32_array(); a[Mesh.ARRAY_TEX_UV] = f.get_buffer(n * 8).to_vector2_array(); a[Mesh.ARRAY_COLOR] = f.get_buffer(n * 16).to_color_array()
			a[Mesh.ARRAY_TEX_UV2] = f.get_buffer(n * 8).to_vector2_array(); a[Mesh.ARRAY_CUSTOM0] = f.get_buffer(n * 16).to_float32_array(); a[Mesh.ARRAY_CUSTOM1] = f.get_buffer(n * 16).to_float32_array(); a[Mesh.ARRAY_CUSTOM2] = f.get_buffer(n * 8).to_float32_array(); a[Mesh.ARRAY_INDEX] = f.get_buffer(ni * 4).to_int32_array()   # (four numbers a point as floats: the web's renderer reads only the first of four bytes, measured for the rhino, 1.98.0)
			m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT) | (Mesh.ARRAY_CUSTOM_RG_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM2_SHIFT))
		save(m, "wife_%s" % (str(lv) if lv < 3 else "s")); print("  points ", pts, " triangles ", tris, " box ", m.get_aabb())
	for some in f.get_32():
		var h := f.get_32(); var of := PackedInt32Array(); for i in f.get_32(): of.push_back(f.get_32())
		var im := Image.create_from_data(1024, h, false, Image.FORMAT_RGBH, f.get_buffer(1024 * h * 6)); var t := ImageTexture.create_from_image(im); t.set_meta("of", of); save(t, "wife_shifts" + ("_s" if some else "")); print("  shifts ", im.get_size(), " ", of)   # (where each group's begin, how many a point has, which is the first of `looks`: WifeArt)
	f = FileAccess.open(dir + "/wife_locks.bin", FileAccess.READ); assert(f.get_buffer(4).get_string_from_ascii() == "LOCK"); var n := f.get_32(); var w := f.get_32(); var nn := f.get_32(); var nc := f.get_32()
	var q := f.get_buffer(n * w * 16).to_float32_array(); var nodes := f.get_buffer(nn * 12).to_vector3_array(); var chains := f.get_buffer(nc * 8).to_int32_array(); var b := f.get_buffer(36).to_vector3_array(); var many := Vector3i(f.get_32(), f.get_32(), f.get_32()); var lo := Vector3(f.get_float(), f.get_float(), f.get_float()); var step := f.get_float(); var off := f.get_buffer(many.x * many.y * many.z * 2)
	for light: bool in [false, true]:
		if light:   # (told as finely as half a number can: a hundredth of a millimetre by the head, and it packs a third as big)
			for i in q.size(): var c := i % (w * 4); var k: float = (32.0 if c % 4 == 3 else 128.0) if c < 64 else (256.0 if c % 4 == 3 else 64.0) if c < 128 else 32.0 if c >= 144 else 0.0; q[i] = roundf(q[i] * k) / k if k > 0.0 else q[i]
		var im := Image.create_from_data(w, n, false, Image.FORMAT_RGBAF, q.to_byte_array())
		if light: im.convert(Image.FORMAT_RGBAH)
		var lt := ImageTexture.create_from_image(im); lt.set_meta("nodes", nodes); lt.set_meta("chains", chains); lt.set_meta("band", b); lt.set_meta("skin", off); lt.set_meta("skin_n", many); lt.set_meta("skin_at", AABB(lo, Vector3(many - Vector3i.ONE) * step)); save(lt, "wife_locks" + ("_s" if light else ""))
	print("  locks ", n, " joints ", nn, " chains ", nc)
	quit()
func save(m: Resource, name_: String) -> void: var p := "res://art/wife/%s.res" % name_; print(p, " ", error_string(ResourceSaver.save(m, p, ResourceSaver.FLAG_COMPRESS)))
