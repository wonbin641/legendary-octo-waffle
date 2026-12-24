extends SceneTree
## 드론의 메시(build.py의 s4.bin, s9.bin)를 Godot의 메시 파일로 옮깁니다:
## godot --headless --path godot -s ../tools/saetbyol/pack.gd -- <s4.bin 또는 s9.bin> ...   (res://art/saetbyol/s4.res, s4_shade.res, s9.res, s9_shade.res, s9_round.res, s9_round_shade.res)
const ONE := Mesh.ARRAY_CUSTOM_R_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT

func _init() -> void:
	for path in OS.get_cmdline_user_args():
		var f := FileAccess.open(path, FileAccess.READ); var k := path.get_file().get_basename()
		assert(f.get_buffer(4).get_string_from_ascii() == "SAET")
		var info: Dictionary = JSON.parse_string(f.get_buffer(f.get_32()).get_string_from_utf8())
		var m := body(f)
		# (the rig's own tables go with the mesh: SaetbyolArt reads them, and the test holds its poses against ref)
		m.set_meta("names", PackedStringArray(info.names)); m.set_meta("mats", PackedStringArray(info.mats)); m.set_meta("box", AABB(vec(info.box[0]), vec(info.box[1]) - vec(info.box[0])))
		m.set_meta("limber", Vector3(info.limber, info.bend[0], info.bend[1])); m.set_meta("chart", Vector2(info.chart[0], info.chart[1]))
		var ax := PackedFloat32Array(); for q: Array in info.axes: ax.append_array(PackedFloat32Array(q))
		m.set_meta("axes", ax); var legs := {}
		for n: String in info.legs:
			var v: Variant = info.legs[n]; legs[n] = v if not v is Array else (vec(v) if (v as Array).size() == 3 else (Vector4(v[0], v[1], v[2], v[3]) if (v as Array).size() == 4 else PackedFloat32Array(v)))
		m.set_meta("legs", legs)
		var mk := PackedFloat32Array(); for q: Array in info.marks: mk.append_array(PackedFloat32Array(q))   # (eleven to a marking: from a place in metres to the picture, how big it is (m), its cell in the picture: middle and size)
		m.set_meta("marks", mk); var refs := []; for q: Dictionary in info.ref: refs.push_back({"at": q.at, "rows": PackedFloat32Array(q.rows)})
		m.set_meta("ref", refs); save(m, k); save(shade(f), k + "_shade")
		if int(info.parts) > 0: save(body(f), k + "_round"); save(shade(f), k + "_round_shade")
	quit()

func body(f: FileAccess) -> ArrayMesh:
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
	print("points ", n, " triangles ", said, " box ", m.get_aabb()); return m

func shade(f: FileAccess) -> ArrayMesh:
	var n := f.get_32(); var ni := f.get_32(); var a := []; a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = f.get_buffer(n * 12).to_vector3_array(); a[Mesh.ARRAY_CUSTOM0] = f.get_buffer(n * 4).to_float32_array(); a[Mesh.ARRAY_INDEX] = f.get_buffer(ni * 4).to_int32_array()
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, ONE); print("points ", n, " triangles ", ni / 3); return m

func vec(q: Array) -> Vector3: return Vector3(q[0], q[1], q[2])
func save(m: ArrayMesh, k: String) -> void:
	var p := "res://art/saetbyol/%s.res" % k; print(p, " ", error_string(ResourceSaver.save(m, p, ResourceSaver.FLAG_COMPRESS)), " ", FileAccess.get_file_as_bytes(p).size() / 1000, " kB")
