extends SceneTree
## 걸어 다니는 강릉 공군 기지(보관한 맵; build.py의 field.bin)를 Godot의 파일로 옮깁니다:
## godot --headless --path godot -s ../tools/field/pack.gd -- <field.bin> [나올 곳]     (res://art/field/*.res)
var out := "res://art/field/"
func _init() -> void:
	var args := OS.get_cmdline_user_args(); if args.size() > 1: out = args[1]
	var f := FileAccess.open(args[0], FileAccess.READ); assert(f.get_buffer(4).get_string_from_ascii() == "FLD1")
	var info: Dictionary = JSON.parse_string(f.get_buffer(f.get_32()).get_string_from_utf8()); var names := {}; var sum := 0
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	for e: Dictionary in info.meshes:
		var n := int(e.n); var a := []; a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = f.get_buffer(n * 12).to_vector3_array(); a[Mesh.ARRAY_NORMAL] = f.get_buffer(n * 12).to_vector3_array(); a[Mesh.ARRAY_TEX_UV] = f.get_buffer(n * 8).to_vector2_array()
		var cb := f.get_buffer(n * 4); var cs := PackedColorArray(); cs.resize(n)
		for i in n: cs[i] = Color8(cb[i * 4], cb[i * 4 + 1], cb[i * 4 + 2], cb[i * 4 + 3])
		a[Mesh.ARRAY_COLOR] = cs; a[Mesh.ARRAY_CUSTOM0] = f.get_buffer(n * 4).to_float32_array(); a[Mesh.ARRAY_CUSTOM1] = f.get_buffer(n * 4).to_float32_array(); a[Mesh.ARRAY_INDEX] = f.get_buffer(int(e.ni) * 4).to_int32_array()
		var fl := Mesh.ARRAY_CUSTOM_R_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT | Mesh.ARRAY_CUSTOM_R_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT      # (numbers of 24 bits, taken apart in the shader: of four bytes the Compatibility renderer hands it the first alone)
		if e.name == "ground" or (e.name as String).begins_with("prop_"): a[Mesh.ARRAY_CUSTOM0] = null; a[Mesh.ARRAY_CUSTOM1] = null; fl = 0
		if e.name == "ground": a[Mesh.ARRAY_COLOR] = null; a[Mesh.ARRAY_TEX_UV] = null
		var im := ImporterMesh.new(); var m := ArrayMesh.new()
		if (e.name as String).begins_with("prop_"):      # (its simpler shapes for further off: Godot's own, as its importer makes them)
			im.add_surface(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, null, "", 0); im.generate_lods(60.0, 25.0, []); var ld := {}
			for i in im.get_surface_lod_count(0): ld[im.get_surface_lod_size(0, i)] = im.get_surface_lod_indices(0, i)
			m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, im.get_surface_arrays(0), [], ld, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
		else: m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, fl | (0 if e.name == "ground" else Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES))
		if (e.name as String).begins_with("plant_"): m = _bare(a)
		var p := out + (e.name as String).to_lower() + ".res"; ResourceSaver.save(m, p, ResourceSaver.FLAG_COMPRESS); names[p.get_file()] = 1
		sum += FileAccess.get_file_as_bytes(p).size(); e.file = (e.name as String).to_lower(); e.erase("n"); e.erase("ni")
	# the land's height, 512 x 512 (plants.py's grow), for what the shaders set on it
	var lf := FileAccess.get_file_as_bytes(args[0].get_base_dir() + "/land.f16")
	if lf.size() == 512 * 512 * 2: ResourceSaver.save(Image.create_from_data(512, 512, false, Image.FORMAT_RH, lf), out + "land.res", ResourceSaver.FLAG_COMPRESS)
	names["land.res"] = 1
	# where a man can hide (cover.py): places, and for sixteen ways how he does
	var cf := FileAccess.open(args[0].get_base_dir() + "/covers.bin", FileAccess.READ); var cn := cf.get_32(); var cr := Resource.new()
	cr.set_meta("at", cf.get_buffer(cn * 8).to_vector2_array()); var how := PackedInt32Array(); how.resize(cn * 3)
	for i in cn * 3: how[i] = cf.get_16()
	cr.set_meta("how", how); ResourceSaver.save(cr, out + "covers.res", ResourceSaver.FLAG_COMPRESS); names["covers.res"] = 1
	var r := Resource.new(); r.set_meta("info", info); ResourceSaver.save(r, out + "plan.res", ResourceSaver.FLAG_COMPRESS); names["plan.res"] = 1
	for q in DirAccess.get_files_at(out):
		if q.ends_with(".res") and not names.has(q): DirAccess.remove_absolute(ProjectSettings.globalize_path(out + q)); print("지움 ", q)
	print("파일 ", names.size(), "개, ", (sum + FileAccess.get_file_as_bytes(out + "plan.res").size()) / 1000, " kB"); quit()
## a plant: no numbers of its own beside place, way up, picture and colour
func _bare(a: Array) -> ArrayMesh:
	a[Mesh.ARRAY_CUSTOM0] = null; a[Mesh.ARRAY_CUSTOM1] = null
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES); return m
