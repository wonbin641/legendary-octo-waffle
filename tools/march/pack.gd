extends SceneTree
## 최종장3의 땅과 나무와 바위를 Godot의 파일로 옮깁니다:
## godot --headless --path godot -s ../tools/march/pack.gd -- <march.bin 또는 -> <land가 있는 곳 또는 ->   (res://art/march/trees.res, rocks.res, land<n>.res)
const OUT := "res://art/march/"
func _init() -> void:
	var a := OS.get_cmdline_user_args(); DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	if a[0] != "-": _shapes(a[0])
	if a.size() > 1 and a[1] != "-":
		for n in range(1, 8): _land(a[1], n)
	quit()

func _shapes(path: String) -> void:
	var f := FileAccess.open(path, FileAccess.READ); assert(f.get_buffer(4).get_string_from_ascii() == "MRC1")
	var head: Array = JSON.parse_string(f.get_buffer(f.get_32()).get_string_from_utf8()); var sets := {"trees": Resource.new(), "rocks": Resource.new()}
	for e: Dictionary in head:
		var n := int(e.n); var q := []; q.resize(Mesh.ARRAY_MAX)
		q[Mesh.ARRAY_VERTEX] = f.get_buffer(n * 12).to_vector3_array(); q[Mesh.ARRAY_NORMAL] = f.get_buffer(n * 12).to_vector3_array(); q[Mesh.ARRAY_TEX_UV] = f.get_buffer(n * 8).to_vector2_array()
		if e.set == "trees":
			var cb := f.get_buffer(n * 4); var cs := PackedColorArray(); cs.resize(n)
			for i in n: cs[i] = Color8(cb[i * 4], cb[i * 4 + 1], cb[i * 4 + 2], cb[i * 4 + 3])
			q[Mesh.ARRAY_COLOR] = cs
		q[Mesh.ARRAY_INDEX] = f.get_buffer(int(e.ni) * 4).to_int32_array()
		if e.set == "rocks":      # (its bump needs to know which way the picture runs)
			var st := SurfaceTool.new(); st.create_from_arrays(q); st.generate_tangents(); q = st.commit_to_arrays()
		var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, q, [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES); (sets[e.set] as Resource).set_meta(e.name, m)
	for k: String in sets: ResourceSaver.save(sets[k], OUT + k + ".res", ResourceSaver.FLAG_COMPRESS); print(k, ".res ", FileAccess.get_file_as_bytes(OUT + k + ".res").size() / 1000, " kB")

## one stretch: its pictures as they were written (webp keeps them smaller than anything else would), and its numbers
func _land(dir: String, n: int) -> void:
	var p := "%s/land%d" % [dir, n]
	if not FileAccess.file_exists(p + ".json"): print("없음 ", p); return
	var r := Resource.new(); var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(p + ".json"))
	var rd := PackedVector3Array(); var fl := PackedFloat32Array(); fl.append_array(j.road); for i in range(0, fl.size(), 3): rd.push_back(Vector3(fl[i], fl[i + 1], fl[i + 2]))
	j.road = rd
	if j.has("stream"):
		var w := PackedFloat32Array(); w.append_array(j.stream); var st := PackedVector2Array()
		for i in range(0, w.size(), 2): st.push_back(Vector2(w[i], w[i + 1]))
		j.stream = st
	r.set_meta("info", j)
	for k: String in ["h", "far", "mask", "wide", "grow"]: r.set_meta(k, FileAccess.get_file_as_bytes("%s.%s.webp" % [p, k]))
	ResourceSaver.save(r, "%sland%d.res" % [OUT, n]); print("land", n, ".res ", FileAccess.get_file_as_bytes("%sland%d.res" % [OUT, n]).size() / 1000, " kB ", j.keys())
