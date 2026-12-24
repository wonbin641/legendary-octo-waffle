extends SceneTree
## turns tools/queen's meshes (pack.py's queen.bin) into Godot's own mesh resources:
## godot --headless --path godot -s ../tools/queen/pack.gd -- <queen.bin> (writes res://art/queen/skin_0.res ..., fur_0.res ..., wing_0.res ...)
## A point's colour: its material's number (ten times it), the shade where it stands, two more by the part; its bones and their
## shares in two custom numbers of four floats (the web's renderer reads only the first of four bytes: tools/rhino/pack.gd); the
## fur's third: which way it lies and how long it is. skin_0 keeps the bones' places, parents and names, and the eyes' axes.
var f: FileAccess
func _init() -> void:
	f = FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.READ)
	assert(f.get_buffer(4).get_string_from_ascii() == "QUN1")
	DirAccess.make_dir_recursive_absolute("res://art/queen")
	var levels := f.get_32(); var wings := f.get_32(); var nb := f.get_32(); var rest := f.get_buffer(nb * 12).to_vector3_array(); var parent := f.get_buffer(nb * 4).to_int32_array(); var eyes := f.get_buffer(72).to_vector3_array(); var names := f.get_buffer(f.get_32()).get_string_from_utf8().split("\n")
	for lv in levels:
		for kind: String in ["skin", "fur"]:
			var m := _mesh(kind == "fur")
			if kind == "skin" and lv == 0: m.set_meta("rest", rest); m.set_meta("parent", parent); m.set_meta("names", names); m.set_meta("eyes", eyes)
			_save(m, "%s_%d" % [kind, lv])
	for lv in wings:
		for part: String in ["ul", "ur", "ll", "lr"]: var L := f.get_float(); var m := _mesh(false, true); m.set_meta("long", L); _save(m, "wing_%s_%d" % [part, lv])
	quit()

func _mesh(fur: bool, plain := false) -> ArrayMesh:
	var n := f.get_32(); var ni := f.get_32(); var a := []; a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = f.get_buffer(n * 12).to_vector3_array(); a[Mesh.ARRAY_NORMAL] = f.get_buffer(n * 12).to_vector3_array(); a[Mesh.ARRAY_TEX_UV] = f.get_buffer(n * 8).to_vector2_array()
	var cb := f.get_buffer(n * 4); var cs := PackedColorArray(); cs.resize(n)
	for i in n: cs[i] = Color8(cb[i * 4], cb[i * 4 + 1], cb[i * 4 + 2], cb[i * 4 + 3])
	a[Mesh.ARRAY_COLOR] = cs; var c0 := f.get_buffer(n * 16).to_float32_array(); var c1 := f.get_buffer(n * 16).to_float32_array(); var how := 0
	if not plain: a[Mesh.ARRAY_CUSTOM0] = c0; a[Mesh.ARRAY_CUSTOM1] = c1; how = (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)
	if fur: a[Mesh.ARRAY_CUSTOM2] = f.get_buffer(n * 16).to_float32_array(); how |= Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM2_SHIFT
	a[Mesh.ARRAY_INDEX] = f.get_buffer(ni * 4).to_int32_array(); var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, how); return m

func _save(m: ArrayMesh, name: String) -> void:
	var p := "res://art/queen/%s.res" % name; var e := ResourceSaver.save(m, p, ResourceSaver.FLAG_COMPRESS)
	print(p, " ", error_string(e), " points ", m.surface_get_array_len(0), " triangles ", m.surface_get_array_index_len(0) / 3, " KB ", FileAccess.get_file_as_bytes(p).size() / 1024)
