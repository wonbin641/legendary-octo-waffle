extends SceneTree
## tools/giraffe's body (final.py's giraffe.bin) as Godot's own mesh resources: like tools/rhino/pack.gd's, but the near one has a second
## place in a picture too (UV2, in metres: across its short hair and along the way it lies; giraffeart.gd looks each hair's root up with it)
## godot --headless --path godot -s ../tools/giraffe/pack.gd -- <giraffe.bin> res://art/giraffe/giraffe
func _init() -> void:
	var args := OS.get_cmdline_user_args(); var f := FileAccess.open(args[0], FileAccess.READ)
	assert(f.get_buffer(4).get_string_from_ascii() == "RHN2")
	for lv in f.get_32():
		var n := f.get_32(); var ni := f.get_32(); var two := f.get_32() == 1; var a := []; a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = f.get_buffer(n * 12).to_vector3_array(); a[Mesh.ARRAY_NORMAL] = f.get_buffer(n * 12).to_vector3_array()
		a[Mesh.ARRAY_TANGENT] = f.get_buffer(n * 16).to_float32_array(); a[Mesh.ARRAY_TEX_UV] = f.get_buffer(n * 8).to_vector2_array()
		if two: a[Mesh.ARRAY_TEX_UV2] = f.get_buffer(n * 8).to_vector2_array()
		var cb := f.get_buffer(n * 4); var cs := PackedColorArray(); cs.resize(n)
		for i in n: cs[i] = Color8(cb[i * 4], cb[i * 4 + 1], cb[i * 4 + 2], cb[i * 4 + 3])
		a[Mesh.ARRAY_COLOR] = cs; a[Mesh.ARRAY_CUSTOM0] = floats(f.get_buffer(n * 4), 1.0); a[Mesh.ARRAY_CUSTOM1] = floats(f.get_buffer(n * 4), 255.0); a[Mesh.ARRAY_INDEX] = f.get_buffer(ni * 4).to_int32_array()
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT))
		var p := args[1] + "_%d.res" % lv
		print(p, " ", error_string(ResourceSaver.save(m, p, ResourceSaver.FLAG_COMPRESS)), " points ", n, " triangles ", ni / 3, " box ", m.get_aabb())
	quit()

## four small numbers a point, as floats (tools/rhino/pack.gd's floats)
func floats(b: PackedByteArray, by: float) -> PackedFloat32Array:
	var o := PackedFloat32Array(); o.resize(b.size())
	for i in b.size(): o[i] = b[i] / by
	return o
