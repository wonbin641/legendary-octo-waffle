extends SceneTree
## turns tools/giant's meshes and his looks (game.py's giant.bin) into Godot's own resources:
## godot --headless --path godot -s ../tools/giant/pack.gd -- <giant.bin> (writes res://art/giant/giant_0.res, _1, _2 and giant_looks.res)
const LOOKS_W := 1024   # (the table of looks: so many points in a row; eight looks of two texels under one another, the shift with how much more open the point is, and the lean)
func _init() -> void:
	var f := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.READ)
	assert(f.get_buffer(4).get_string_from_ascii() == "GNT1")
	for lv in f.get_32():
		var m := ArrayMesh.new(); var pts := 0; var tris := 0
		for s in f.get_32():
			var n := f.get_32(); var ni := f.get_32(); var a := []; a.resize(Mesh.ARRAY_MAX); pts += n; tris += ni / 3
			a[Mesh.ARRAY_VERTEX] = f.get_buffer(n * 12).to_vector3_array(); a[Mesh.ARRAY_NORMAL] = f.get_buffer(n * 12).to_vector3_array()
			a[Mesh.ARRAY_TANGENT] = f.get_buffer(n * 16).to_float32_array(); a[Mesh.ARRAY_TEX_UV] = f.get_buffer(n * 8).to_vector2_array()
			var cb := f.get_buffer(n * 4); var cs := PackedColorArray(); cs.resize(n)
			for i in n: cs[i] = Color8(cb[i * 4], cb[i * 4 + 1], cb[i * 4 + 2], cb[i * 4 + 3])
			var uv2 := f.get_buffer(n * 8).to_vector2_array()   # (its row in the table of shifts, and whose: the face's looks, a shoulder's, a hip's, both hips')
			a[Mesh.ARRAY_COLOR] = cs; a[Mesh.ARRAY_TEX_UV2] = uv2; a[Mesh.ARRAY_CUSTOM0] = floats(f.get_buffer(n * 4), 1.0); a[Mesh.ARRAY_CUSTOM1] = floats(f.get_buffer(n * 4), 255.0); a[Mesh.ARRAY_INDEX] = f.get_buffer(ni * 4).to_int32_array()
			m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT))
		save(m, "giant_%d" % lv); print("  points ", pts, " triangles ", tris, " box ", m.get_aabb())
	var np := f.get_32(); var nl := f.get_32(); var d := f.get_buffer(np * nl * 28).to_float32_array(); var h := ceili(float(np) / LOOKS_W) * nl * 2; var o := PackedFloat32Array(); o.resize(LOOKS_W * h * 4)
	for k in nl:
		for i in np:
			var s := (k * np + i) * 7; var x := i % LOOKS_W; var y := (i / LOOKS_W) * nl * 2 + k * 2
			for j in 3: o[(y * LOOKS_W + x) * 4 + j] = d[s + j]; o[((y + 1) * LOOKS_W + x) * 4 + j] = d[s + 3 + j]
			o[(y * LOOKS_W + x) * 4 + 3] = d[s + 6]
	var im := Image.create_from_data(LOOKS_W, h, false, Image.FORMAT_RGBAF, o.to_byte_array()); im.convert(Image.FORMAT_RGBAH); save(ImageTexture.create_from_image(im), "giant_looks"); print("  looks ", nl, " of ", np, " points, ", im.get_size()); quit()

func save(m: Resource, name_: String) -> void: var p := "res://art/giant/%s.res" % name_; print(p, " ", error_string(ResourceSaver.save(m, p, ResourceSaver.FLAG_COMPRESS)))

## four small numbers a point, as floats: the web's renderer reads only the first of four bytes (measured for the rhino, 1.98.0)
func floats(b: PackedByteArray, by: float) -> PackedFloat32Array:
	var o := PackedFloat32Array(); o.resize(b.size())
	for i in b.size(): o[i] = b[i] / by
	return o
