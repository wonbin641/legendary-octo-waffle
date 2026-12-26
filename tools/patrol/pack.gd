extends SceneTree
## turns tools/patrol's meshes (pack.py's patrol.bin) into Godot's own mesh resources:
## godot --headless --path godot -s ../tools/patrol/pack.gd -- <patrol.bin> (writes res://art/patrol/patrol_0.res ... _4)
## A point's four custom numbers: its bone, the other bone it is shared with, how much of it is the other's, and what else is done
## with it (0 nothing; 1 on: the end of a piston, aimed at its other end; 32 on: a finger's bone, curled; under 0: the same on the
## right). The joints, the pistons' ends and the fingers' joints go along with patrol_3.res, as its meta "rig"
func _init() -> void:
	var f := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.READ)
	assert(f.get_buffer(4).get_string_from_ascii() == "PTL1")
	DirAccess.make_dir_recursive_absolute("res://art/patrol")
	var out: Array[ArrayMesh] = []
	for lv in f.get_32():
		var n := f.get_32(); var ni := f.get_32(); var a := []; a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = f.get_buffer(n * 12).to_vector3_array(); a[Mesh.ARRAY_NORMAL] = f.get_buffer(n * 12).to_vector3_array()
		a[Mesh.ARRAY_TANGENT] = f.get_buffer(n * 16).to_float32_array(); a[Mesh.ARRAY_TEX_UV] = f.get_buffer(n * 8).to_vector2_array()
		a[Mesh.ARRAY_CUSTOM0] = f.get_buffer(n * 16).to_float32_array(); a[Mesh.ARRAY_INDEX] = f.get_buffer(ni * 4).to_int32_array()
		var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT); out.push_back(m)
	var rig: Dictionary = JSON.parse_string(f.get_buffer(f.get_32()).get_string_from_ascii()); out[3].set_meta("rig", _vecs(rig))
	for lv in out.size():
		var p := "res://art/patrol/patrol_%d.res" % lv; var m := out[lv]
		print(p, " ", error_string(ResourceSaver.save(m, p, ResourceSaver.FLAG_COMPRESS)), " ", FileAccess.get_file_as_bytes(p).size(), " bytes, points ", m.surface_get_array_len(0), " triangles ", m.surface_get_array_index_len(0) / 3.0, " box ", m.get_aabb())
	quit()
func _vecs(v: Variant) -> Variant:   # (three numbers in a row are a place)
	if v is Dictionary:
		var o := {}
		for k: String in v: o[k] = _vecs(v[k])
		return o
	if v is Array: return Vector3(v[0], v[1], v[2]) if v.size() == 3 and v[0] is float else v.map(_vecs)
	return v
