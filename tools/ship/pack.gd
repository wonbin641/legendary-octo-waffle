extends SceneTree
## turns tools/ship's meshes (build.py's .mesh files) into Godot's own mesh resources:
## godot --headless --path godot -s ../tools/ship/pack.gd -- <folder> (writes res://art/ship/<name>.res for each)
## One surface a mesh: its three finenesses in one list of points, the lighter two as Godot's own levels of detail (how far off
## each is good enough: its error in metres). A point's colour: its material's number, how light, how worn, which light it is.
## A big piece comes in cells (<name>@<cell>.mesh): its .res holds the first of them, the others in its "cut". The main hall's
## plan (hall.plan) goes into hall_plan.res: {piece: [[where it stands, how far its patch of the light map is from the first one's,
## whether it stays there (0: the game puts it there itself, and moves it)]]}.
func _init() -> void:
	var dir: String = OS.get_cmdline_user_args()[0]; DirAccess.make_dir_recursive_absolute("res://art/ship"); var all := 0; var of := {}
	for nm in DirAccess.get_files_at(dir):
		if nm.ends_with(".mesh"): (of.get_or_add(nm.get_basename().get_slice("@", 0), []) as Array).push_back(dir.path_join(nm))
	for nm: String in of:
		var ms: Array = (of[nm] as Array).map(_one); var m: ArrayMesh = ms.pop_front()
		if not ms.is_empty(): m.set_meta("cut", ms)
		var p := "res://art/ship/%s.res" % nm; var err := ResourceSaver.save(m, p, ResourceSaver.FLAG_COMPRESS); var kb := FileAccess.get_file_as_bytes(p).size(); all += kb; print(p, " ", error_string(err), " cells ", ms.size() + 1, " KB ", kb / 1024)
	var plan := {}
	if FileAccess.file_exists(dir.path_join("hall.plan")):
		for line in FileAccess.get_file_as_string(dir.path_join("hall.plan")).split("\n", false):
			var q := line.split(" "); var v := q.slice(1); var at := Transform3D(Basis(Vector3.UP, deg_to_rad(float(v[3]))).scaled_local(Vector3(float(v[4]), float(v[5]), 1.0)), Vector3(float(v[0]), float(v[1]), float(v[2])))
			(plan.get_or_add(q[0], []) as Array).push_back([at, Vector2(float(v[6]), float(v[7])), v[8] == "1"])
		var r := Resource.new(); r.set_meta("plan", plan); print("plan ", plan.size(), " pieces ", error_string(ResourceSaver.save(r, "res://art/ship/hall_plan.res", ResourceSaver.FLAG_COMPRESS)))
	print("all: %d KB" % (all / 1024)); quit()
func _one(path: String) -> ArrayMesh:
	var f := FileAccess.open(path, FileAccess.READ); assert(f.get_buffer(4).get_string_from_ascii() == "SHP1"); var n := f.get_32(); var levels := f.get_32(); var a := []; a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = f.get_buffer(n * 12).to_vector3_array(); a[Mesh.ARRAY_NORMAL] = f.get_buffer(n * 12).to_vector3_array(); a[Mesh.ARRAY_TANGENT] = f.get_buffer(n * 16).to_float32_array()
	a[Mesh.ARRAY_TEX_UV] = f.get_buffer(n * 8).to_vector2_array(); a[Mesh.ARRAY_TEX_UV2] = f.get_buffer(n * 8).to_vector2_array()
	var cb := f.get_buffer(n * 4); var cs := PackedColorArray(); cs.resize(n)
	for i in n: cs[i] = Color8(cb[i * 4], cb[i * 4 + 1], cb[i * 4 + 2], cb[i * 4 + 3])
	a[Mesh.ARRAY_COLOR] = cs; var lods := {}; var tris := []
	for lv in levels:
		var e := f.get_float(); var ni := f.get_32(); var idx := f.get_buffer(ni * 4).to_int32_array(); tris.push_back(ni / 3)
		if lv == 0: a[Mesh.ARRAY_INDEX] = idx
		elif ni > 0 and ni / 3 < tris[0] and ni / 3 < tris[-2]: lods[e] = idx   # (a cell of nothing but bolts has none, a plain one no lighter)
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], lods, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES); return m
