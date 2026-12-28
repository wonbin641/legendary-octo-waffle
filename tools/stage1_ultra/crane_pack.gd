extends SceneTree
## Makes Godot's meshes of the yard's broken cranes ((다음 버전), C-ㅁ-15): godot --headless --path godot -s ../tools/stage1_ultra/crane_pack.gd -- <folder> [abcd]
## reads crane_wreck.py's wreck_<k>.bin and .json, writes res://art/stage1/crane_<k>.res: one surface with its plainer levels in it (the engine
## takes one by how big it is on the screen), and what CraneWreck asks of it as its metadata: "legs" (six numbers a box: the room each leg
## takes up over its foot), "beacon", "hook" (left, middle, right), "solid" (how many of its first triangles are the legs)
func _init() -> void:
	var A := OS.get_cmdline_user_args(); var bad := false
	for k: String in (A[1] if A.size() > 1 else "abcd"):
		var f := FileAccess.open("%s/wreck_%s.bin" % [A[0], k], FileAccess.READ); var n := f.get_32(); var lv := f.get_32(); var legs := f.get_32(); var a := []; a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = f.get_buffer(n * 12).to_vector3_array(); a[Mesh.ARRAY_NORMAL] = f.get_buffer(n * 12).to_vector3_array(); a[Mesh.ARRAY_TANGENT] = along(f.get_buffer(n * 12).to_float32_array())
		a[Mesh.ARRAY_TEX_UV] = f.get_buffer(n * 8).to_vector2_array(); a[Mesh.ARRAY_TEX_UV2] = f.get_buffer(n * 8).to_vector2_array(); a[Mesh.ARRAY_COLOR] = colours(f.get_buffer(n * 4))
		var plain := {}; var said := []
		for i in lv:
			var e := f.get_float(); var t := f.get_buffer(f.get_32() * 12).to_int32_array(); said.push_back("%d at %.3f" % [t.size() / 3, e])
			if i == 0: a[Mesh.ARRAY_INDEX] = t
			else: plain[e] = t
		var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], plain); var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("%s/wreck_%s.json" % [A[0], k]))
		var b := PackedFloat32Array()
		for c: String in ["BL", "FL", "BR", "FR"]:
			for q: Array in d.legs[c]: b.append_array(PackedFloat32Array(q))
		var h := PackedVector3Array()
		for q: Array in d.hook: h.push_back(Vector3(q[0], q[1], q[2]))
		m.set_meta("legs", b); m.set_meta("beacon", Vector3(d.beacon[0], d.beacon[1], d.beacon[2])); m.set_meta("hook", h); m.set_meta("solid", legs)
		var p := "res://art/stage1/crane_%s.res" % k; var e := ResourceSaver.save(m, p, ResourceSaver.FLAG_COMPRESS); bad = bad or e != OK
		print("%s %s: %d points, triangles %s, %d of them the legs, %d boxes, box %s, %d KB" % [p, error_string(e), n, " / ".join(said), legs, b.size() / 6, m.get_aabb(), FileAccess.get_file_as_bytes(p).size() / 1000])
	quit(1 if bad else 0)

## (its fourth number: which way the third direction goes; crane_wreck.py lays every sheet out the same way about)
static func along(t: PackedFloat32Array) -> PackedFloat32Array:
	var o := PackedFloat32Array(); o.resize(t.size() / 3 * 4)
	for i in t.size() / 3: o[i * 4] = t[i * 3]; o[i * 4 + 1] = t[i * 3 + 1]; o[i * 4 + 2] = t[i * 3 + 2]; o[i * 4 + 3] = 1.0
	return o
static func colours(b: PackedByteArray) -> PackedColorArray:
	var o := PackedColorArray(); o.resize(b.size() / 4)
	for i in o.size(): o[i] = Color8(b[i * 4], b[i * 4 + 1], b[i * 4 + 2], b[i * 4 + 3])
	return o
