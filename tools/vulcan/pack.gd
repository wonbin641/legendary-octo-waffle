extends SceneTree
## 모형 발칸의 메시(build.py의 vulcan.bin)를 Godot의 메시 파일로 옮깁니다:
## godot --headless --path godot -s ../tools/vulcan/pack.gd -- <vulcan.bin>   (res://art/vulcan/vulcan.res, vulcan_shade.res, vulcan_shade_low.res)
func _init() -> void:
	var f := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.READ)
	assert(f.get_buffer(4).get_string_from_ascii() == "VLC1")
	var info: Dictionary = JSON.parse_string(f.get_buffer(f.get_32()).get_string_from_utf8())
	var n := f.get_32(); var ni := f.get_32(); var nl := f.get_32(); var a := []; a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = f.get_buffer(n * 12).to_vector3_array(); a[Mesh.ARRAY_NORMAL] = f.get_buffer(n * 12).to_vector3_array()
	a[Mesh.ARRAY_TANGENT] = f.get_buffer(n * 16).to_float32_array(); a[Mesh.ARRAY_TEX_UV] = f.get_buffer(n * 8).to_vector2_array()
	var cb := f.get_buffer(n * 4); var cs := PackedColorArray(); cs.resize(n)
	for i in n: cs[i] = Color8(cb[i * 4], cb[i * 4 + 1], cb[i * 4 + 2], cb[i * 4 + 3])
	a[Mesh.ARRAY_COLOR] = cs; a[Mesh.ARRAY_CUSTOM0] = f.get_buffer(n * 4).to_float32_array(); a[Mesh.ARRAY_INDEX] = f.get_buffer(ni * 4).to_int32_array()
	var lods := {}; var said := [ni / 3]
	for i in nl:
		var e := f.get_float(); var k := f.get_32(); lods[e] = f.get_buffer(k * 4).to_int32_array(); said.push_back(k / 3)
	var one := Mesh.ARRAY_CUSTOM_R_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], lods, one | Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
	# (the rig's own tables go with the mesh: VulcanArt reads them, and the test holds its poses against ref)
	m.set_meta("names", PackedStringArray(info.names)); m.set_meta("mats", PackedStringArray(info.mats))
	var pv := PackedVector3Array(); for q: Array in info.pivots: pv.push_back(Vector3(q[0], q[1], q[2]))
	m.set_meta("pivots", pv); m.set_meta("limits", PackedFloat32Array(info.limits)); m.set_meta("elev", PackedFloat32Array(info.elev))
	var bl := PackedFloat32Array(); for q: Array in info.belt: bl.append_array(PackedFloat32Array(q))
	m.set_meta("belt", bl); m.set_meta("box", AABB(vec(info.box[0]), vec(info.box[1]) - vec(info.box[0])))
	var refs := []; for q: Dictionary in info.ref: refs.push_back({"at": q.at, "rows": PackedFloat32Array(q.rows)})
	m.set_meta("ref", refs)
	save(m, "res://art/vulcan/vulcan.res"); print("points ", n, " triangles ", said, " box ", m.get_aabb())
	for to: String in ["vulcan_shade", "vulcan_shade_low"]:
		n = f.get_32(); ni = f.get_32(); a = []; a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = f.get_buffer(n * 12).to_vector3_array(); a[Mesh.ARRAY_CUSTOM0] = f.get_buffer(n * 4).to_float32_array(); a[Mesh.ARRAY_INDEX] = f.get_buffer(ni * 4).to_int32_array()
		m = ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, one)
		save(m, "res://art/vulcan/%s.res" % to); print("points ", n, " triangles ", ni / 3)
	quit()

func vec(q: Array) -> Vector3: return Vector3(q[0], q[1], q[2])
func save(m: ArrayMesh, p: String) -> void:
	print(p, " ", error_string(ResourceSaver.save(m, p, ResourceSaver.FLAG_COMPRESS)), " ", FileAccess.get_file_as_bytes(p).size() / 1000, " kB")
