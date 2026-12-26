extends SceneTree
## the first-person arms (game.py's .bin files) as Godot's own mesh resources, a corner: place, normal, tangent, place in the
## pictures, and how open it lies (COLOR.r); the attributes packed small (16-bit places in the mesh's box)
## godot --headless --path godot -s ../tools/arms/pack.gd -- <folder of the .bin files> res://art/arms
func _init() -> void:
	var args := OS.get_cmdline_user_args(); var from: String = args[0]; var to: String = args[1]; var all := 0
	var rest: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(from.path_join("rest.json")))   # where each gun's two sleeves lie, in the gun's own space
	for name in DirAccess.get_files_at(from):
		if not name.ends_with(".bin"): continue
		var f := FileAccess.open(from.path_join(name), FileAccess.READ); assert(f.get_buffer(4).get_string_from_ascii() == "ARM1")
		var n := f.get_32(); var ni := f.get_32(); var a := []; a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = f.get_buffer(n * 12).to_vector3_array(); a[Mesh.ARRAY_NORMAL] = f.get_buffer(n * 12).to_vector3_array(); a[Mesh.ARRAY_TANGENT] = f.get_buffer(n * 16).to_float32_array()
		a[Mesh.ARRAY_TEX_UV] = f.get_buffer(n * 8).to_vector2_array(); var cb := f.get_buffer(n * 4); var cs := PackedColorArray(); cs.resize(n)
		for i in n: cs[i] = Color8(cb[i * 4], cb[i * 4 + 1], cb[i * 4 + 2], cb[i * 4 + 3])
		a[Mesh.ARRAY_COLOR] = cs; a[Mesh.ARRAY_INDEX] = f.get_buffer(ni * 4).to_int32_array()
		var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
		var part := name.get_basename().split("_")
		if rest.has(part[0]): m.set_meta("sleeve", place(rest[part[0]][part[1].to_upper()]))
		var p := to.path_join(name.get_basename() + ".res"); var e := ResourceSaver.save(m, p, ResourceSaver.FLAG_COMPRESS); var w := FileAccess.get_file_as_bytes(p).size(); all += w
		print(p, " ", error_string(e), " points ", n, " triangles ", ni / 3, " ", w / 1024, " KB box ", m.get_aabb())
	print("all ", all / 1024, " KB"); quit()

func place(q: Array) -> Transform3D:
	var a: Array = q[0]; var c := func(i: int) -> Vector3: return Vector3(a[0][i], a[1][i], a[2][i])
	return Transform3D(Basis(c.call(0), c.call(1), c.call(2)), Vector3(q[1][0], q[1][1], q[1][2]))
