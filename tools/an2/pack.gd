extends SceneTree
## AN-2의 메시(build.py의 an2.bin)를 Godot의 메시 파일로 옮깁니다:
## godot --headless --path godot -s ../tools/an2/pack.gd -- <an2.bin>   (res://art/an2/an2.res, an2_shade.res, an2_pane.res)
const ONE := Mesh.ARRAY_CUSTOM_R_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT

func _init() -> void:
	var f := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.READ)
	assert(f.get_buffer(4).get_string_from_ascii() == "ANT2")
	var info: Dictionary = JSON.parse_string(f.get_buffer(f.get_32()).get_string_from_utf8())
	var n := f.get_32(); var ni := f.get_32(); var nl := f.get_32(); var a := []; a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = f.get_buffer(n * 12).to_vector3_array(); a[Mesh.ARRAY_NORMAL] = f.get_buffer(n * 12).to_vector3_array()
	a[Mesh.ARRAY_TANGENT] = f.get_buffer(n * 16).to_float32_array(); a[Mesh.ARRAY_TEX_UV] = f.get_buffer(n * 8).to_vector2_array(); a[Mesh.ARRAY_TEX_UV2] = f.get_buffer(n * 8).to_vector2_array()
	var cb := f.get_buffer(n * 4); var cs := PackedColorArray(); cs.resize(n)
	for i in n: cs[i] = Color8(cb[i * 4], cb[i * 4 + 1], cb[i * 4 + 2], cb[i * 4 + 3])
	a[Mesh.ARRAY_COLOR] = cs; a[Mesh.ARRAY_CUSTOM0] = f.get_buffer(n * 4).to_float32_array(); a[Mesh.ARRAY_INDEX] = f.get_buffer(ni * 4).to_int32_array()
	var lods := {}; var said := [ni / 3]
	for i in nl:
		var e := f.get_float(); var k := f.get_32(); lods[e] = f.get_buffer(k * 4).to_int32_array(); said.push_back(k / 3)
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], lods, ONE | Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
	# (the rig's own tables go with the mesh: An2Art reads them, and the test holds its poses against ref)
	m.set_meta("names", PackedStringArray(info.names)); m.set_meta("mats", PackedStringArray(info.mats)); m.set_meta("box", AABB(vec(info.box[0]), vec(info.box[1]) - vec(info.box[0])))
	var ax := PackedFloat32Array(); for q: Array in info.axes: ax.append_array(PackedFloat32Array(q))
	m.set_meta("axes", ax); var gear := {}; for k: String in info.gear: gear[k] = vec(info.gear[k]) if info.gear[k] is Array else float(info.gear[k])
	m.set_meta("gear", gear); m.set_meta("door", PackedFloat32Array(info.door))
	var mk := PackedFloat32Array(); for q: Array in info.marks: mk.append_array(PackedFloat32Array(q))   # (seven to a marking: from a place in metres to the picture, and whose place: 0 the chart's, 1 and -1 the left and right flank's, seen from the side)
	m.set_meta("marks", mk); var refs := []; for q: Dictionary in info.ref: refs.push_back({"at": q.at, "rows": PackedFloat32Array(q.rows)})
	m.set_meta("ref", refs); save(m, "an2"); print("points ", n, " triangles ", said, " box ", m.get_aabb())
	n = f.get_32(); ni = f.get_32(); a = []; a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = f.get_buffer(n * 12).to_vector3_array(); a[Mesh.ARRAY_CUSTOM0] = f.get_buffer(n * 4).to_float32_array(); a[Mesh.ARRAY_INDEX] = f.get_buffer(ni * 4).to_int32_array()
	m = ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, ONE); save(m, "an2_shade"); print("points ", n, " triangles ", ni / 3)
	n = f.get_32(); ni = f.get_32(); a = []; a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = f.get_buffer(n * 12).to_vector3_array(); a[Mesh.ARRAY_NORMAL] = f.get_buffer(n * 12).to_vector3_array(); a[Mesh.ARRAY_CUSTOM0] = f.get_buffer(n * 4).to_float32_array(); a[Mesh.ARRAY_INDEX] = f.get_buffer(ni * 4).to_int32_array()
	m = ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, ONE); save(m, "an2_pane"); print("points ", n, " triangles ", ni / 3)
	quit()

func vec(q: Array) -> Vector3: return Vector3(q[0], q[1], q[2])
func save(m: ArrayMesh, k: String) -> void:
	var p := "res://art/an2/%s.res" % k; print(p, " ", error_string(ResourceSaver.save(m, p, ResourceSaver.FLAG_COMPRESS)), " ", FileAccess.get_file_as_bytes(p).size() / 1000, " kB")
