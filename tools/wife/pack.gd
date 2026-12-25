extends SceneTree
## turns tools/wife's meshes and shifts (game.py's wife.bin) into Godot's own resources:
## godot --headless --path godot -s ../tools/wife/pack.gd -- <wife.bin> (writes res://art/wife/wife_0.res, _1, _2, wife_hair_0.res, _1, _2, wife_shifts.res)
const W := 1024   # (the table of shifts goes on in rows of so many)
func _init() -> void:
	var f := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.READ); DirAccess.make_dir_recursive_absolute("res://art/wife")
	assert(f.get_buffer(4).get_string_from_ascii() == "WIF1")
	for lv in f.get_32():
		var m := ArrayMesh.new(); var pts := 0; var tris := 0
		for s in f.get_32():
			var n := f.get_32(); var ni := f.get_32(); var a := []; a.resize(Mesh.ARRAY_MAX); pts += n; tris += ni / 3
			a[Mesh.ARRAY_VERTEX] = f.get_buffer(n * 12).to_vector3_array(); a[Mesh.ARRAY_NORMAL] = f.get_buffer(n * 12).to_vector3_array()
			a[Mesh.ARRAY_TANGENT] = f.get_buffer(n * 16).to_float32_array(); a[Mesh.ARRAY_TEX_UV] = f.get_buffer(n * 8).to_vector2_array(); a[Mesh.ARRAY_COLOR] = colours(f.get_buffer(n * 4))
			a[Mesh.ARRAY_TEX_UV2] = f.get_buffer(n * 8).to_vector2_array(); a[Mesh.ARRAY_CUSTOM0] = floats(f.get_buffer(n * 4), 1.0); a[Mesh.ARRAY_CUSTOM1] = floats(f.get_buffer(n * 4), 255.0); a[Mesh.ARRAY_INDEX] = f.get_buffer(ni * 4).to_int32_array()
			m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT))
		save(m, "wife_%d" % lv); print("  points ", pts, " triangles ", tris, " box ", m.get_aabb())
	var nt := f.get_32(); var d := f.get_buffer(nt * 12).to_float32_array(); var h := ceili(float(nt) / W); var o := PackedFloat32Array(); o.resize(W * h * 3)
	for i in nt * 3: o[i] = d[i]
	var im := Image.create_from_data(W, h, false, Image.FORMAT_RGBF, o.to_byte_array()); im.convert(Image.FORMAT_RGBH); save(ImageTexture.create_from_image(im), "wife_shifts"); print("  shifts ", nt, " ", im.get_size())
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
