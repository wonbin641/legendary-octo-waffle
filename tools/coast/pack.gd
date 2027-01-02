extends SceneTree
## 해안 진지(build.py의 coast.bin)를 Godot의 파일로 옮깁니다:
## godot --headless --path godot -s ../tools/coast/pack.gd -- <coast.bin이 있는 폴더> [나올 곳/]     (res://art/coast/*.res)
const FAR := 0.16      # so much a rock's plainer shape is taken to be off (m): it comes where that is less than a pixel
var out := "res://art/coast/"
func _init() -> void:
	var args := OS.get_cmdline_user_args(); if args.size() > 1: out = args[1]
	var f := FileAccess.open(args[0] + "/coast.bin", FileAccess.READ); assert(f.get_buffer(4).get_string_from_ascii() == "CST1")
	var info: Dictionary = JSON.parse_string(f.get_buffer(f.get_32()).get_string_from_utf8()); var names := {}; var sum := 0; var rock := []; var said: Array = info.meshes.map(func(e: Dictionary) -> String: return e.name); var kept := []
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	for e: Dictionary in info.meshes:
		var n := int(e.n); var a := []; a.resize(Mesh.ARRAY_MAX); var nm: String = e.name
		a[Mesh.ARRAY_VERTEX] = f.get_buffer(n * 12).to_vector3_array(); a[Mesh.ARRAY_NORMAL] = f.get_buffer(n * 12).to_vector3_array(); a[Mesh.ARRAY_TEX_UV] = f.get_buffer(n * 8).to_vector2_array()
		var cb := f.get_buffer(n * 4); var cs := PackedColorArray(); cs.resize(n)
		for i in n: cs[i] = Color8(cb[i * 4], cb[i * 4 + 1], cb[i * 4 + 2], cb[i * 4 + 3])
		a[Mesh.ARRAY_COLOR] = cs; a[Mesh.ARRAY_CUSTOM0] = f.get_buffer(n * 4).to_float32_array(); a[Mesh.ARRAY_CUSTOM1] = f.get_buffer(n * 4).to_float32_array(); a[Mesh.ARRAY_INDEX] = f.get_buffer(int(e.ni) * 4).to_int32_array()
		var fl := Mesh.ARRAY_CUSTOM_R_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT | Mesh.ARRAY_CUSTOM_R_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT      # (numbers of 24 bits, taken apart in the shader: of four bytes the Compatibility renderer hands it the first alone)
		if nm.begins_with("land_") or nm.begins_with("prop_") or nm.begins_with("plant_"): a[Mesh.ARRAY_CUSTOM0] = null; a[Mesh.ARRAY_CUSTOM1] = null; fl = 0
		var im := ImporterMesh.new(); var m := ArrayMesh.new()
		if nm.begins_with("prop_") and said.has(nm + "_far"): rock = a; e.erase("n"); e.erase("ni"); kept.push_back(e); e.file = nm.to_lower(); continue
		if nm.begins_with("prop_") and nm.ends_with("_far"):      # (a rock's plainer shape for further off, made of the same source: the two in one mesh, the game shows the one that will do)
			var n0 := (rock[Mesh.ARRAY_VERTEX] as PackedVector3Array).size(); var ix := PackedInt32Array(); nm = nm.trim_suffix("_far")
			for i in (a[Mesh.ARRAY_INDEX] as PackedInt32Array): ix.push_back(i + n0)
			for k in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_TEX_UV, Mesh.ARRAY_COLOR]: var q = rock[k]; q.append_array(a[k]); rock[k] = q
			m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, rock, [], {FAR: ix}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
		elif nm.begins_with("prop_") or nm in ["ring_3", "top_3"]:      # (its simpler shapes for further off: Godot's own, as its importer makes them; of the sandbags no more than still are bags)
			im.add_surface(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, null, "", fl); im.generate_lods(60.0, 25.0, []); var ld := {}
			for i in im.get_surface_lod_count(0): if fl == 0 or im.get_surface_lod_size(0, i) < 0.25: ld[im.get_surface_lod_size(0, i)] = im.get_surface_lod_indices(0, i)
			m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, im.get_surface_arrays(0), [], ld, fl | Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
		else: m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, fl | (0 if nm.begins_with("land_") else Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES))
		var p := out + nm.to_lower() + ".res"; ResourceSaver.save(m, p, ResourceSaver.FLAG_COMPRESS); names[p.get_file()] = 1
		sum += FileAccess.get_file_as_bytes(p).size()
		if e.name == nm: e.file = nm.to_lower(); e.erase("n"); e.erase("ni"); kept.push_back(e)
	info.meshes = kept
	var r := Resource.new()
	r.set_meta("grass", f.get_buffer(int(info.grass) * 24).to_float32_array())      # (x, y, z, turned, how big, how open to the sky)
	r.set_meta("far", f.get_buffer(int(info.far) * 20).to_float32_array())          # (x, y, z, how tall, which)
	r.set_meta("trees", f.get_buffer(int(info.trees) * 20).to_float32_array())
	r.set_meta("info", info); ResourceSaver.save(r, out + "plan.res", ResourceSaver.FLAG_COMPRESS); names["plan.res"] = 1
	# how far the water's edge is (minus: water) and how high the land, each 4 m; how high the hill, each 25 cm
	var px: Array = info.shore_px; var lf := FileAccess.get_file_as_bytes(args[0] + "/shore.f16"); assert(lf.size() == int(px[0]) * int(px[1]) * 4); var k := int(info.hill_px)
	ResourceSaver.save(Image.create_from_data(int(px[0]), int(px[1]), false, Image.FORMAT_RGH, lf), out + "shore.res", ResourceSaver.FLAG_COMPRESS); names["shore.res"] = 1
	ResourceSaver.save(Image.create_from_data(k, k, false, Image.FORMAT_RH, FileAccess.get_file_as_bytes(args[0] + "/hill.f16")), out + "hill.res", ResourceSaver.FLAG_COMPRESS); names["hill.res"] = 1
	for q in DirAccess.get_files_at(out):
		if q.ends_with(".res") and not names.has(q): DirAccess.remove_absolute(ProjectSettings.globalize_path(out + q)); print("지움 ", q)
	print("파일 ", names.size(), "개, ", (sum + FileAccess.get_file_as_bytes(out + "plan.res").size() + FileAccess.get_file_as_bytes(out + "shore.res").size() + FileAccess.get_file_as_bytes(out + "hill.res").size()) / 1000, " kB"); quit()
