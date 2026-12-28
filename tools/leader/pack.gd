extends SceneTree
## the sculpture's files (sculpt.py) made into Godot's meshes and pictures (1.117.0):  godot --headless --path godot -s ../tools/leader/pack.gd -- <in> <out>
func _init() -> void:
	var A := OS.get_cmdline_user_args(); var from: String = A[0]; var to: String = A[1]
	for n: String in ["leader_0", "leader_1", "leader_2", "statue_il", "statue_un"]:
		var b := FileAccess.get_file_as_bytes(from + "/" + n + ".bin"); var nv := b.decode_u32(0); var nf := b.decode_u32(4); var at := 8; var statue := n.begins_with("statue")
		var V := _floats(b, at, nv * 3); at += nv * 12; var N := _floats(b, at, nv * 3); at += nv * 12; var T := _floats(b, at, nv * 3); at += nv * 12; var U := _floats(b, at, nv * 2); at += nv * 8
		var K := _floats(b, at, nv); at += nv * 4; var B := _floats(b, at, nv * 4); at += nv * 16; var W := _floats(b, at, nv * 4); at += nv * 16; var I := b.slice(at, at + nf * 12).to_int32_array()
		var vs := PackedVector3Array(); var ns := PackedVector3Array(); var ts := PackedFloat32Array(); var uv := PackedVector2Array(); var cs := PackedColorArray(); var cb := PackedByteArray(); var cw := PackedByteArray()
		for i in nv:
			vs.push_back(Vector3(V[i * 3], V[i * 3 + 1], V[i * 3 + 2])); ns.push_back(Vector3(N[i * 3], N[i * 3 + 1], N[i * 3 + 2])); ts.append_array([T[i * 3], T[i * 3 + 1], T[i * 3 + 2], 1.0]); uv.push_back(Vector2(U[i * 2], U[i * 2 + 1])); cs.push_back(Color(1, K[i], 0))
		cb.resize(nv * 8); cw.resize(nv * 8)
		for i in nv * 4: cb.encode_half(i * 2, B[i]); cw.encode_half(i * 2, W[i])
		var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = vs; a[Mesh.ARRAY_NORMAL] = ns; a[Mesh.ARRAY_TANGENT] = ts; a[Mesh.ARRAY_TEX_UV] = uv; a[Mesh.ARRAY_COLOR] = cs; a[Mesh.ARRAY_INDEX] = I; var fl := 0
		if not statue: a[Mesh.ARRAY_CUSTOM0] = cb; a[Mesh.ARRAY_CUSTOM1] = cw; fl = (Mesh.ARRAY_CUSTOM_RGBA_HALF << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_HALF << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)
		var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, fl); print(n, " ", nv, " corners ", nf, " faces ", m.get_aabb(), " ", ResourceSaver.save(m, to + "/" + n + ".res", ResourceSaver.FLAG_COMPRESS))
	for n: String in ["leader_skin", "leader_bump"]: var im := Image.load_from_file(from + "/" + n + ".png"); print(n, " ", im.save_webp(to + "/" + n + ".webp", true, 0.9))
	quit()
static func _floats(b: PackedByteArray, at: int, n: int) -> PackedFloat32Array: return b.slice(at, at + n * 4).to_float32_array()
