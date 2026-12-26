extends SceneTree
## turns what tools/wife/near.py wrote (near.bin) into Godot's own resources:
## godot --headless --path godot -s ../tools/wife/pack_near.gd -- <near.bin> (writes res://art/wife/near_hand.res, near_ear.res, and near_hand_low.res, near_ear_low.res)
func _init() -> void:
	var f := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.READ); assert(f.get_buffer(4).get_string_from_ascii() == "NEAR"); var M: Array[ArrayMesh] = []; for i in 4: M.push_back(ArrayMesh.new())
	for m: ArrayMesh in [M[0], M[0], M[1], M[1], M[2], M[2], M[3], M[3]]:   # (the glove, its threads; the ear, where its hairs grow)
		var n := f.get_32(); var ni := f.get_32(); var a := []; a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = f.get_buffer(n * 12).to_vector3_array(); a[Mesh.ARRAY_NORMAL] = f.get_buffer(n * 12).to_vector3_array(); a[Mesh.ARRAY_TEX_UV] = f.get_buffer(n * 8).to_vector2_array(); var b := f.get_buffer(n * 4); var c := PackedColorArray(); c.resize(n)
		for i in n: c[i] = Color8(b[i * 4], b[i * 4 + 1], b[i * 4 + 2], b[i * 4 + 3])
		if ni == 0: m.add_surface_from_arrays(Mesh.PRIMITIVE_POINTS, a, [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES); continue
		a[Mesh.ARRAY_COLOR] = c; a[Mesh.ARRAY_INDEX] = f.get_buffer(ni * 4).to_int32_array(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
	for q: Array in [[M[0], "hand"], [M[1], "ear"], [M[2], "hand_low"], [M[3], "ear_low"]]: var p := "res://art/wife/near_%s.res" % q[1]; print(p, " ", error_string(ResourceSaver.save(q[0], p, ResourceSaver.FLAG_COMPRESS)), " ", (q[0] as ArrayMesh).get_aabb())
	quit()
