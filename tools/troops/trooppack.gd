extends SceneTree
## 두 병사의 메시(troop.py의 airman.bin, para.bin)를 Godot의 메시 파일로 옮깁니다:
## godot --headless --path godot -s ../tools/troops/trooppack.gd -- <airman.bin> <para.bin>   (res://art/troops/<이름>.res, <이름>_shade.res)
func _init() -> void:
	for p: String in OS.get_cmdline_user_args(): one(p)
	quit()

func one(p: String) -> void:
	var who := p.get_file().get_basename(); var f := FileAccess.open(p, FileAccess.READ)
	assert(f.get_buffer(4).get_string_from_ascii() == "TRP1")
	var info: Dictionary = JSON.parse_string(f.get_buffer(f.get_32()).get_string_from_utf8())
	var n := f.get_32(); var ni := f.get_32(); var nl := f.get_32(); var a := []; a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = f.get_buffer(n * 12).to_vector3_array(); a[Mesh.ARRAY_NORMAL] = f.get_buffer(n * 12).to_vector3_array(); a[Mesh.ARRAY_TEX_UV] = f.get_buffer(n * 8).to_vector2_array()
	var cb := f.get_buffer(n * 4); var cs := PackedColorArray(); cs.resize(n)
	for i in n: cs[i] = Color8(cb[i * 4], cb[i * 4 + 1], cb[i * 4 + 2], cb[i * 4 + 3])
	a[Mesh.ARRAY_COLOR] = cs; a[Mesh.ARRAY_CUSTOM0] = f.get_buffer(n * 16).to_float32_array(); a[Mesh.ARRAY_CUSTOM1] = packed(f.get_buffer(n * 4))
	var fmt := Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT | Mesh.ARRAY_CUSTOM_R_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT
	a[Mesh.ARRAY_INDEX] = f.get_buffer(ni * 4).to_int32_array(); var lods := {}; var said := [ni / 3]
	for i in nl: var e := f.get_float(); var k := f.get_32(); lods[e] = f.get_buffer(k * 4).to_int32_array(); said.push_back(k / 3)
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], lods, fmt | Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
	print(who, ": points ", n, " triangles ", said)
	n = f.get_32(); ni = f.get_32(); var s := []; s.resize(Mesh.ARRAY_MAX); s[Mesh.ARRAY_VERTEX] = f.get_buffer(n * 12).to_vector3_array()
	s[Mesh.ARRAY_CUSTOM0] = f.get_buffer(n * 16).to_float32_array(); s[Mesh.ARRAY_CUSTOM1] = packed(f.get_buffer(n * 4)); s[Mesh.ARRAY_INDEX] = f.get_buffer(ni * 4).to_int32_array()
	var sm := ArrayMesh.new(); sm.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, s, [], {}, fmt); print("  its shadow: points ", n, " triangles ", ni / 3)
	m.set_meta("bones", PackedStringArray(info.bones)); m.set_meta("up", PackedInt32Array(info.up)); m.set_meta("mats", PackedStringArray(info.mats)); m.set_meta("part", PackedStringArray(info.part)); m.set_meta("tile", PackedFloat32Array(info.tile))
	var jt := PackedVector3Array(); for q: Array in info.joint: jt.push_back(Vector3(q[0], q[1], q[2]))
	m.set_meta("joint", jt); var man := {}
	for k: String in ["handL", "handR", "gun", "haft", "hold", "kneecapL", "kneecapR", "eye"]:   # (three numbers a vector)
		var d: Array = info[k]; var v := PackedVector3Array(); for i in d.size() / 3: v.push_back(Vector3(d[i * 3], d[i * 3 + 1], d[i * 3 + 2]))
		man[k] = v
	for k: String in ["toeL", "toeR", "height", "sole", "can"]: man[k] = float(info[k])
	for k: String in info.points: var v := PackedVector3Array(); for q: Array in info.points[k]: v.push_back(Vector3(q[0], q[1], q[2])); man[k] = v
	m.set_meta("man", man)
	save(m, "res://art/troops/%s.res" % who); save(sm, "res://art/troops/%s_shade.res" % who)

## 뼈 넷의 무게(바이트 넷)를 24비트 수 하나로: 가벼운 렌더러(웹판과 PC의 낮음)는 바이트 넷짜리 CUSTOM에서 첫 칸만 건네준다. 첫 뼈의 무게는
## 나머지에서 나온다(넷의 합은 255). 게임에서는 TrooperArt.WEIGHTS_GLSL이 다시 푼다
func packed(b: PackedByteArray) -> PackedFloat32Array:
	var out := PackedFloat32Array(); out.resize(b.size() / 4)
	for i in out.size():
		var k := i * 4; assert(b[k] + b[k + 1] + b[k + 2] + b[k + 3] == 255); out[i] = float(b[k + 1] | b[k + 2] << 8 | b[k + 3] << 16)
	return out

func save(m: ArrayMesh, p: String) -> void:
	print("  ", p, " ", error_string(ResourceSaver.save(m, p, ResourceSaver.FLAG_COMPRESS)), " ", FileAccess.get_file_as_bytes(p).size() / 1000, " kB")
