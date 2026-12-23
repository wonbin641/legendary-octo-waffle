extends SceneTree
## turns tools/drone's meshes (pack.py's drone.bin) into Godot's own mesh resources:
## godot --headless --path godot -s ../tools/drone/pack.gd -- <drone.bin> (writes res://art/drone/drone_0.res ... _3)
## A point's four custom numbers: its bone, the shade where it stands, a number of its piece's own, whether it is a blade (as
## floats: the web's renderer reads only the first of four bytes, and the first three of four half floats; tools/rhino/pack.gd)
func _init() -> void:
	var f := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.READ)
	assert(f.get_buffer(4).get_string_from_ascii() == "DRN1")
	DirAccess.make_dir_recursive_absolute("res://art/drone")
	var hull: Array = []
	for lv in f.get_32():
		var n := f.get_32(); var ni := f.get_32(); var a := []; a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = f.get_buffer(n * 12).to_vector3_array(); a[Mesh.ARRAY_NORMAL] = f.get_buffer(n * 12).to_vector3_array()
		a[Mesh.ARRAY_TANGENT] = f.get_buffer(n * 16).to_float32_array(); a[Mesh.ARRAY_TEX_UV] = f.get_buffer(n * 8).to_vector2_array()
		a[Mesh.ARRAY_CUSTOM0] = f.get_buffer(n * 16).to_float32_array(); a[Mesh.ARRAY_INDEX] = f.get_buffer(ni * 4).to_int32_array()
		if lv == 0: hull = _hull(a[Mesh.ARRAY_VERTEX], a[Mesh.ARRAY_CUSTOM0])
		var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
		if lv == 3: m.set_meta("hull", hull)
		var p := "res://art/drone/drone_%d.res" % lv
		print(p, " ", error_string(ResourceSaver.save(m, p, ResourceSaver.FLAG_COMPRESS)), " points ", n, " triangles ", ni / 3, " box ", m.get_aabb())
	quit()

## each part's outermost points (in the drone's own axes): what strikes the floor once it is a piece on its own (DroneArt.Rig._fly).
## Enough of them that whichever way it lies none of the part reaches 4 mm further than they do (tried 400 ways). Kept with the
## lightest mesh, as its meta "hull"
const WAYS := 400
const NEAR := 0.004
func _hull(vs: PackedVector3Array, c: PackedFloat32Array) -> Array:
	var ways := PackedVector3Array()
	for k in WAYS: var y := 1.0 - 2.0 * (k + 0.5) / WAYS; var r := sqrt(1.0 - y * y); var a := k * 2.399963; ways.push_back(Vector3(cos(a) * r, y, sin(a) * r))
	var of := []; for b in 23: of.push_back({})
	for i in vs.size(): of[roundi(c[i * 4])][vs[i].snappedf(0.0015)] = vs[i]
	return of.map(func(d: Dictionary) -> PackedVector3Array:
		var all := PackedVector3Array(d.values()); var far := PackedFloat32Array(); var who := PackedVector3Array(); var got := PackedFloat32Array(); got.resize(WAYS); got.fill(-INF); var out := PackedVector3Array()
		for w in ways:
			var m := -INF; var q := Vector3.ZERO
			for p in all:
				var x := w.dot(p)
				if x > m: m = x; q = p
			far.push_back(m); who.push_back(q)
		while true:   # (the way in which those taken so far fall shortest: its furthest point too)
			var worst := NEAR; var k := -1
			for j in WAYS:
				if far[j] - got[j] > worst: worst = far[j] - got[j]; k = j
			if k < 0: break
			out.push_back(who[k])
			for j in WAYS: got[j] = maxf(got[j], ways[j].dot(who[k]))
		return out)
