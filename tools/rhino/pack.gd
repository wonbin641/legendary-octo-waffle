extends SceneTree
## turns tools/rhino's meshes (final.py's rhino.bin) into Godot's own mesh resources:
## godot --headless --path godot -s ../tools/rhino/pack.gd -- <rhino.bin> (writes res://art/rhino/rhino_0.res, _1, _2)
## (tools/zebra's too, 1.99.0: -- <zebra.bin> res://art/zebra/zebra)
func _init() -> void:
	var args := OS.get_cmdline_user_args(); var pre: String = args[1] if args.size() > 1 else "res://art/rhino/rhino"
	var f := FileAccess.open(args[0], FileAccess.READ)
	assert(f.get_buffer(4).get_string_from_ascii() == "RHN1")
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
		var p := pre + "_%d.res" % lv
		print(p, " ", error_string(ResourceSaver.save(m, p, ResourceSaver.FLAG_COMPRESS)), " points ", n, " triangles ", ni / 3, " box ", m.get_aabb())
	quit()

## four small numbers a point, as floats: the web's renderer reads only the first of four bytes, and the first three of four
## half floats (measured, 1.98.0)
func floats(b: PackedByteArray, by: float) -> PackedFloat32Array:
	var o := PackedFloat32Array(); o.resize(b.size())
	for i in b.size(): o[i] = b[i] / by
	return o
