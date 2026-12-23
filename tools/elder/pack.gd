extends SceneTree
## turns tools/elder's meshes (lods.py's elder.bin) into Godot's own mesh resources:
## godot --headless --path godot -s ../tools/elder/pack.gd -- <elder.bin> (writes res://art/elder/elder_0.res, _1, _2 and elder_lens.res)
func _init() -> void:
	var f := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.READ)
	assert(f.get_buffer(4).get_string_from_ascii() == "ELD1")
	var count := f.get_32()
	for lv in count:
		var n := f.get_32(); var ni := f.get_32(); var a := []; a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = f.get_buffer(n * 12).to_vector3_array(); a[Mesh.ARRAY_NORMAL] = f.get_buffer(n * 12).to_vector3_array()
		a[Mesh.ARRAY_TANGENT] = f.get_buffer(n * 16).to_float32_array(); a[Mesh.ARRAY_TEX_UV] = f.get_buffer(n * 8).to_vector2_array()
		var cb := f.get_buffer(n * 4); var cs := PackedColorArray(); cs.resize(n)
		for i in n: cs[i] = Color8(cb[i * 4], cb[i * 4 + 1], cb[i * 4 + 2], cb[i * 4 + 3])
		a[Mesh.ARRAY_COLOR] = cs; a[Mesh.ARRAY_CUSTOM0] = floats(f.get_buffer(n * 4), 1.0); a[Mesh.ARRAY_CUSTOM1] = floats(f.get_buffer(n * 4), 255.0); a[Mesh.ARRAY_INDEX] = f.get_buffer(ni * 4).to_int32_array()
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT))
		save(m, "elder_%d" % lv, n, ni)
	var ln := f.get_32(); var li := f.get_32(); var l := []; l.resize(Mesh.ARRAY_MAX)
	l[Mesh.ARRAY_VERTEX] = f.get_buffer(ln * 12).to_vector3_array(); l[Mesh.ARRAY_NORMAL] = f.get_buffer(ln * 12).to_vector3_array(); l[Mesh.ARRAY_INDEX] = f.get_buffer(li * 4).to_int32_array()
	var lm := ArrayMesh.new(); lm.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, l); save(lm, "elder_lens", ln, li)
	quit()

func save(m: ArrayMesh, name_: String, n: int, ni: int) -> void:
	var p := "res://art/elder/%s.res" % name_
	print(p, " ", error_string(ResourceSaver.save(m, p, ResourceSaver.FLAG_COMPRESS)), " points ", n, " triangles ", ni / 3, " box ", m.get_aabb())

## four small numbers a point, as floats: the web's renderer reads only the first of four bytes (measured for the rhino, 1.98.0)
func floats(b: PackedByteArray, by: float) -> PackedFloat32Array:
	var o := PackedFloat32Array(); o.resize(b.size())
	for i in b.size(): o[i] = b[i] / by
	return o
