extends SceneTree
## 두 군인의 메시(people.py의 gunner.bin, helper.bin)를 Godot의 메시 파일로 옮깁니다:
## godot --headless --path godot -s ../tools/singung/crewpack.gd -- <gunner.bin> <helper.bin>   (res://art/singung/<이름>.res, <이름>_shade.res)
func _init() -> void:
	for p: String in OS.get_cmdline_user_args(): one(p)
	quit()

func one(p: String) -> void:
	var who := p.get_file().get_basename(); var f := FileAccess.open(p, FileAccess.READ)
	assert(f.get_buffer(4).get_string_from_ascii() == "CRW1")
	var info: Dictionary = JSON.parse_string(f.get_buffer(f.get_32()).get_string_from_utf8())
	var n := f.get_32(); var ni := f.get_32(); var nl := f.get_32(); var two := f.get_32() == 1; var a := []; a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = f.get_buffer(n * 12).to_vector3_array(); a[Mesh.ARRAY_NORMAL] = f.get_buffer(n * 12).to_vector3_array(); a[Mesh.ARRAY_TEX_UV] = f.get_buffer(n * 8).to_vector2_array()
	var cb := f.get_buffer(n * 4); var cs := PackedColorArray(); cs.resize(n)
	for i in n: cs[i] = Color8(cb[i * 4], cb[i * 4 + 1], cb[i * 4 + 2], cb[i * 4 + 3])
	a[Mesh.ARRAY_COLOR] = cs; a[Mesh.ARRAY_CUSTOM0] = f.get_buffer(n * 16).to_float32_array(); a[Mesh.ARRAY_CUSTOM1] = f.get_buffer(n * 16).to_float32_array()
	var four := Mesh.ARRAY_CUSTOM_RGBA_FLOAT; var three := Mesh.ARRAY_CUSTOM_RGB_FLOAT
	var fmt := four << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT | four << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT
	if two:
		a[Mesh.ARRAY_CUSTOM2] = f.get_buffer(n * 12).to_float32_array(); a[Mesh.ARRAY_CUSTOM3] = f.get_buffer(n * 12).to_float32_array()
		fmt |= three << Mesh.ARRAY_FORMAT_CUSTOM2_SHIFT | three << Mesh.ARRAY_FORMAT_CUSTOM3_SHIFT
	a[Mesh.ARRAY_INDEX] = f.get_buffer(ni * 4).to_int32_array(); var lods := {}; var said := [ni / 3]
	for i in nl: var e := f.get_float(); var k := f.get_32(); lods[e] = f.get_buffer(k * 4).to_int32_array(); said.push_back(k / 3)
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], lods, fmt | Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
	print(who, ": points ", n, " triangles ", said)
	n = f.get_32(); ni = f.get_32(); var s := []; s.resize(Mesh.ARRAY_MAX); s[Mesh.ARRAY_VERTEX] = f.get_buffer(n * 12).to_vector3_array()
	s[Mesh.ARRAY_CUSTOM0] = f.get_buffer(n * 16).to_float32_array(); s[Mesh.ARRAY_CUSTOM1] = f.get_buffer(n * 16).to_float32_array(); var sf := four << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT | four << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT
	if two: s[Mesh.ARRAY_CUSTOM2] = f.get_buffer(n * 12).to_float32_array(); sf |= three << Mesh.ARRAY_FORMAT_CUSTOM2_SHIFT
	s[Mesh.ARRAY_INDEX] = f.get_buffer(ni * 4).to_int32_array()
	var sm := ArrayMesh.new(); sm.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, s, [], {}, sf); print("  its shadow: points ", n, " triangles ", ni / 3)
	n = f.get_32(); ni = f.get_32()
	if n > 0:   # (glasses: seen through, a surface of their own)
		var g := []; g.resize(Mesh.ARRAY_MAX); g[Mesh.ARRAY_VERTEX] = f.get_buffer(n * 12).to_vector3_array(); g[Mesh.ARRAY_NORMAL] = f.get_buffer(n * 12).to_vector3_array()
		g[Mesh.ARRAY_CUSTOM0] = f.get_buffer(n * 16).to_float32_array(); g[Mesh.ARRAY_CUSTOM1] = f.get_buffer(n * 16).to_float32_array(); g[Mesh.ARRAY_INDEX] = f.get_buffer(ni * 4).to_int32_array()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, g, [], {}, four << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT | four << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)
	m.set_meta("bones", PackedStringArray(info.bones)); m.set_meta("up", PackedInt32Array(info.up)); m.set_meta("mats", PackedStringArray(info.mats)); m.set_meta("tile", PackedFloat32Array(info.tile)); m.set_meta("bind", PackedFloat32Array(info.bind))
	var jt := PackedVector3Array(); for q: Array in info.joint: jt.push_back(Vector3(q[0], q[1], q[2]))
	m.set_meta("joint", jt); var mv := {}
	for k: String in info.moves:   # (moves.py: the poses, three rows of a matrix a bone; and what they go by)
		var d := PackedFloat32Array(info.moves[k].data)
		if (info.moves[k].shape as Array).size() < 4: mv[k] = d; continue
		var v := PackedVector4Array(); v.resize(d.size() / 4)
		for i in v.size(): v[i] = Vector4(d[i * 4], d[i * 4 + 1], d[i * 4 + 2], d[i * 4 + 3])
		mv[k] = v
	m.set_meta("moves", mv)
	save(m, "res://art/singung/%s.res" % who); save(sm, "res://art/singung/%s_shade.res" % who)

func save(m: ArrayMesh, p: String) -> void:
	print("  ", p, " ", error_string(ResourceSaver.save(m, p, ResourceSaver.FLAG_COMPRESS)), " ", FileAccess.get_file_as_bytes(p).size() / 1000, " kB")
