extends SceneTree
## turns what tools/wife/man.py wrote of the giant as a man (man.bin) into Godot's own resources:
## godot --headless --path godot -s ../tools/wife/pack_man.gd -- <man.bin> (writes res://art/giant/man_0.res, man_1.res, man_hair.res;
## the hair is so small a file that squeezing it whole gains nothing: it is written as it is)
func _init() -> void:
	var f := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.READ); assert(f.get_buffer(4).get_string_from_ascii() == "MAN1"); var lods := f.get_32()
	for lv in lods + 1:
		var n := f.get_32(); var ni := f.get_32(); var a := []; a.resize(Mesh.ARRAY_MAX); var flags := Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES
		a[Mesh.ARRAY_VERTEX] = f.get_buffer(n * 12).to_vector3_array(); a[Mesh.ARRAY_NORMAL] = f.get_buffer(n * 12).to_vector3_array(); a[Mesh.ARRAY_TANGENT] = f.get_buffer(n * 16).to_float32_array(); a[Mesh.ARRAY_TEX_UV] = f.get_buffer(n * 8).to_vector2_array(); a[Mesh.ARRAY_COLOR] = colours(f.get_buffer(n * 4))
		if lv < lods: a[Mesh.ARRAY_CUSTOM0] = floats(f.get_buffer(n * 4), 1.0); a[Mesh.ARRAY_CUSTOM1] = floats(f.get_buffer(n * 4), 255.0); flags |= (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)
		a[Mesh.ARRAY_INDEX] = f.get_buffer(ni * 4).to_int32_array(); var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, flags); var p := "res://art/giant/man_%s.res" % (str(lv) if lv < lods else "hair"); print(p, " ", error_string(ResourceSaver.save(m, p, ResourceSaver.FLAG_COMPRESS if lv < lods else ResourceSaver.FLAG_NONE)), " points ", n, " triangles ", ni / 3, " ", m.get_aabb())
	quit()
func colours(b: PackedByteArray) -> PackedColorArray:
	var o := PackedColorArray(); o.resize(b.size() / 4)
	for i in o.size(): o[i] = Color8(b[i * 4], b[i * 4 + 1], b[i * 4 + 2], b[i * 4 + 3])
	return o
func floats(b: PackedByteArray, by: float) -> PackedFloat32Array:   # (as pack.gd: the web's renderer reads only the first of four bytes)
	var o := PackedFloat32Array(); o.resize(b.size())
	for i in b.size(): o[i] = b[i] / by
	return o
