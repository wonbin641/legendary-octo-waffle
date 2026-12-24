extends SceneTree
## turns tools/saber's meshes (lods.py's saber.bin) and moves (moves.py's moves.bin) into Godot's own resources:
## godot --headless --path godot -s ../tools/saber/pack.gd -- <folder of the two> [moves] (writes res://art/saber/saber_0.res .. _3, hilt_*.res, moves.res)
func _init() -> void:
	var A := OS.get_cmdline_user_args(); moves(A[0] + "/moves.bin")
	if A.size() > 1: quit(); return
	var f := FileAccess.open(A[0] + "/saber.bin", FileAccess.READ)
	assert(f.get_buffer(4).get_string_from_ascii() == "SAB1")
	for lv in f.get_32():
		var n := f.get_32(); var ni := f.get_32(); var a := []; a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = f.get_buffer(n * 12).to_vector3_array(); a[Mesh.ARRAY_NORMAL] = f.get_buffer(n * 12).to_vector3_array()
		a[Mesh.ARRAY_TANGENT] = f.get_buffer(n * 16).to_float32_array(); a[Mesh.ARRAY_TEX_UV] = f.get_buffer(n * 8).to_vector2_array()
		a[Mesh.ARRAY_COLOR] = colours(f.get_buffer(n * 4)); a[Mesh.ARRAY_CUSTOM0] = floats(f.get_buffer(n * 4), 1.0); a[Mesh.ARRAY_CUSTOM1] = floats(f.get_buffer(n * 4), 255.0); a[Mesh.ARRAY_INDEX] = f.get_buffer(ni * 4).to_int32_array()
		save(a, "saber_%d" % lv, (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT))
	for k in f.get_32():
		var nm := f.get_buffer(8).get_string_from_ascii().strip_edges(); var n := f.get_32(); var ni := f.get_32(); var a := []; a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = f.get_buffer(n * 12).to_vector3_array(); a[Mesh.ARRAY_NORMAL] = f.get_buffer(n * 12).to_vector3_array(); a[Mesh.ARRAY_COLOR] = colours(f.get_buffer(n * 4)); a[Mesh.ARRAY_INDEX] = f.get_buffer(ni * 4).to_int32_array(); save(a, "hilt_" + nm)
	quit()

func save(a: Array, name_: String, flags := 0) -> void:
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, flags); var p := "res://art/saber/%s.res" % name_
	print(p, " ", error_string(ResourceSaver.save(m, p, ResourceSaver.FLAG_COMPRESS)), " points ", (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size(), " triangles ", (a[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3, " box ", m.get_aabb())

## how he moves: a plain resource that carries one long row of numbers ("d") and where in it each move is ("t": from which number,
## how many frames; a cut: when it begins, seconds from the blow; a run: how far one round of it goes, how much of it a foot is down); and how his coat's helper bones
## go with his arms ("h", learn.py's hang.bin: 60 rows of 32)
func moves(p: String) -> void:
	if not FileAccess.file_exists(p): print("no moves"); return
	var r := Resource.new(); r.set_meta("d", FileAccess.get_file_as_bytes(p).to_float32_array()); r.set_meta("t", JSON.parse_string(FileAccess.get_file_as_string(p.replace(".bin", ".json")))); r.set_meta("h", FileAccess.get_file_as_bytes(p.replace("moves.bin", "hang.bin")).to_float32_array())
	print("res://art/saber/moves.res ", error_string(ResourceSaver.save(r, "res://art/saber/moves.res", ResourceSaver.FLAG_COMPRESS)), " ", (r.get_meta("d") as PackedFloat32Array).size(), " numbers ", r.get_meta("t"))

func colours(b: PackedByteArray) -> PackedColorArray:
	var o := PackedColorArray(); o.resize(b.size() / 4)
	for i in o.size(): o[i] = Color8(b[i * 4], b[i * 4 + 1], b[i * 4 + 2], b[i * 4 + 3])
	return o
## four small numbers a point, as floats: the web's renderer reads only the first of four bytes (measured for the rhino, 1.98.0)
func floats(b: PackedByteArray, by: float) -> PackedFloat32Array:
	var o := PackedFloat32Array(); o.resize(b.size())
	for i in b.size(): o[i] = b[i] / by
	return o
