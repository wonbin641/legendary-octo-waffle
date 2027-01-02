extends SceneTree
## 차의 메시(build.py의 car.bin)를 Godot의 메시 파일로 옮깁니다:
## godot --headless --path godot -s ../tools/car/pack.gd -- <car.bin> <이름>   (res://art/<이름>/<이름>.res, <이름>_shade.res, <이름>_shade_low.res)
## 한 폴더에 여러 대를 두는 적의 차는 <폴더>/<이름>으로(res://art/<폴더>/<이름>.res)
const ONE := Mesh.ARRAY_CUSTOM_R_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
var f: FileAccess; var dir := ""; var who := ""

func _init() -> void:
	var a := OS.get_cmdline_user_args(); f = FileAccess.open(a[0], FileAccess.READ); var w := a[1].split("/"); dir = w[0]; who = w[w.size() - 1]
	assert(f.get_buffer(4).get_string_from_ascii() == "CAR1")
	var info: Dictionary = JSON.parse_string(f.get_buffer(f.get_32()).get_string_from_utf8()); var m := surface()
	# (the rig's own tables go with the mesh: CarArt reads them, and the test holds its poses against ref)
	m.set_meta("names", PackedStringArray(info.names)); m.set_meta("mats", PackedStringArray(info.mats)); m.set_meta("box", AABB(vec(info.box[0]), vec(info.box[1]) - vec(info.box[0])))
	var ax := PackedFloat32Array(); for q: Array in info.axes: ax.append_array(PackedFloat32Array(q))
	var mid := PackedVector3Array(); for q: Array in info.middle: mid.push_back(vec(q))
	var lamp := {}; for k: String in info.lamp: lamp[k] = vec(info.lamp[k])
	m.set_meta("axes", ax); m.set_meta("middle", mid); m.set_meta("lamp", lamp); m.set_meta("ground", Vector2(info.ground[0], info.ground[1])); m.set_meta("more", info.more)
	var refs := []; for r: Dictionary in info.ref: refs.push_back({"at": r.at, "rows": PackedFloat32Array(r.rows)})
	m.set_meta("ref", refs); save(m, who)
	for to: String in ["_shade", "_shade_low"]:
		var n := f.get_32(); var ni := f.get_32(); var q := []; q.resize(Mesh.ARRAY_MAX)
		q[Mesh.ARRAY_VERTEX] = f.get_buffer(n * 12).to_vector3_array(); q[Mesh.ARRAY_CUSTOM0] = f.get_buffer(n * 4).to_float32_array(); q[Mesh.ARRAY_INDEX] = f.get_buffer(ni * 4).to_int32_array()
		m = ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, q, [], {}, ONE); print("points ", n, " triangles ", ni / 3); save(m, who + to)
	quit()

## one mesh with its lighter ones
func surface() -> ArrayMesh:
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

func vec(q: Array) -> Vector3: return Vector3(q[0], q[1], q[2])
func save(m: ArrayMesh, k: String) -> void:
	var p := "res://art/%s/%s.res" % [dir, k]; print(p, " ", error_string(ResourceSaver.save(m, p, ResourceSaver.FLAG_COMPRESS)), " ", FileAccess.get_file_as_bytes(p).size() / 1000, " kB")
