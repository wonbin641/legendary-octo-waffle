extends SceneTree
## 최종장1에서 아직 안 산 발칸을 덮는 방수포 ((다음 버전)). 두 번 돌립니다(cover.sh):
## godot --headless --path godot -s ../tools/airbase/cover.gd -- dump <gun.bin>    서 있는 발칸의 겉에서 점을 고르게 뽑아 냄
## godot --headless --path godot -s ../tools/airbase/cover.gd -- pack <cover.bin>  cover.py가 늘어뜨린 천을 res://art/airbase/cover.res로
func _init() -> void:
	var a := OS.get_cmdline_user_args()
	if a[0] == "dump": dump(a[1])
	else: pack(a[1])
	quit()

func dump(p: String) -> void:
	var top := Node3D.new(); root.add_child(top); var g: VulcanArt.Rig = VulcanArt.make(top, Vector3.ZERO, 0.0); g.pose(); var m: Mesh = g.mi.mesh; var out := PackedVector3Array(); var R := RandomNumberGenerator.new(); R.seed = 9
	for s in m.get_surface_count():
		var q := m.surface_get_arrays(s); var v: PackedVector3Array = q[Mesh.ARRAY_VERTEX]; var ix: PackedInt32Array = q[Mesh.ARRAY_INDEX]; var c = q[Mesh.ARRAY_CUSTOM0]; var step: int = c.size() / v.size(); var at := PackedVector3Array(); at.resize(v.size())
		for i in v.size(): at[i] = g.at(int((c[i * step] if c is PackedFloat32Array else c.decode_half(i * step)) + 0.5) & 63, v[i])
		for t in range(0, ix.size(), 3):
			var e1 := at[ix[t + 1]] - at[ix[t]]; var e2 := at[ix[t + 2]] - at[ix[t]]; var n := 1 + int(e1.cross(e2).length() * 0.5 / 0.0002)      # (one for each 2 cm² and at least one)
			for k in mini(n, 400):
				var u := R.randf(); var w := R.randf(); if u + w > 1.0: u = 1.0 - u; w = 1.0 - w
				out.push_back(at[ix[t]] + e1 * u + e2 * w)
	var f := FileAccess.open(p, FileAccess.WRITE); f.store_buffer(out.to_byte_array()); print("points ", out.size())

func pack(p: String) -> void:
	var f := FileAccess.open(p, FileAccess.READ); assert(f.get_buffer(4).get_string_from_ascii() == "TRP1")
	var n := f.get_32(); var ni := f.get_32(); var nl := f.get_32(); var a := []; a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = f.get_buffer(n * 12).to_vector3_array(); a[Mesh.ARRAY_NORMAL] = f.get_buffer(n * 12).to_vector3_array(); var cb := f.get_buffer(n * 4); var cs := PackedColorArray(); cs.resize(n)
	for i in n: cs[i] = Color8(cb[i * 4], cb[i * 4 + 1], cb[i * 4 + 2], cb[i * 4 + 3])
	a[Mesh.ARRAY_COLOR] = cs; a[Mesh.ARRAY_INDEX] = f.get_buffer(ni * 4).to_int32_array(); var lods := {}; var said := [ni / 3]
	for i in nl:
		var e := f.get_float(); var k := f.get_32(); lods[e] = f.get_buffer(k * 4).to_int32_array(); said.push_back(k / 3)
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], lods); var to := "res://art/airbase/cover.res"
	print(to, " ", error_string(ResourceSaver.save(m, to, ResourceSaver.FLAG_COMPRESS)), " ", FileAccess.get_file_as_bytes(to).size() / 1000, " kB, points ", n, ", triangles ", said, ", box ", m.get_aabb())
