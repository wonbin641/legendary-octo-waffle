extends "res://tests/vulcan_show.gd"
## The cars of the final chapter's last stage (CarArt: the 두돈반, the other side's) to be looked at, in the Vulcan's yard. Not a test
## (run.tscn -- --only=k511 has those). A real window, as vulcan_show:
## xvfb-run -a -s "-screen 0 1600x1000x24" godot --rendering-driver vulkan --resolution 1600x1000 --path godot res://tests/car_show.tscn -- --who=k511 --out=<dir> --cams=q1,left
## --who=k511|<one of ArmorArt's> --load=cargo|gun|bare --number=0..31 --pose=steer:20,door:60/0,hood:40,roll0:1.2,lift0:0.05 --cam=x,y,z,x,y,z,mm (its own frame)
## --show=normal|shade|wear|dirt|paint|random, --studio, --time, --holes, --lod=<px>, and --dust --mud --snow --wet --worn --lamps --burn --glow --eased as the shader names them; --many=<n>: that many behind one another

const VIEWS := {
	"left": [60.0, 1.35, 0.0, 0.0, 1.35, 0.0, 270], "right": [-60.0, 1.35, 0.0, 0.0, 1.35, 0.0, 270], "top": [0.0, 60.0, 0.0, 0.0, 0.0, 0.0, 260], "front": [0.0, 1.5, 24.0, 0.0, 1.35, 0.0, 200], "rear": [0.0, 1.9, -24.0, 0.0, 1.35, 0.0, 200],
	"q1": [6.0, 2.3, 8.2, 0.0, 1.25, 0.0, 40], "q2": [-6.0, 2.3, 8.2, 0.0, 1.25, 0.0, 40], "q3": [6.0, 2.6, -8.2, 0.0, 1.25, 0.0, 40], "q4": [-6.0, 2.6, -8.2, 0.0, 1.25, 0.0, 40], "high": [6.0, 6.2, 7.2, 0.0, 1.1, 0.0, 42],
	"nose": [2.6, 1.9, 6.4, 0.1, 1.25, 2.6, 44], "noseR": [-2.6, 1.9, 6.4, -0.1, 1.25, 2.6, 44], "cab": [3.2, 2.5, 3.4, 0.2, 1.7, 1.4, 42], "tail": [-1.8, 1.9, -7.0, 0.0, 1.2, -3.0, 42], "tailL": [2.4, 1.8, -7.0, 0.2, 1.2, -3.0, 42],
	"run": [4.2, 0.9, 2.2, 0.9, 0.8, 0.6, 42], "runr": [4.2, 0.9, -3.6, 0.9, 0.7, -1.5, 42], "bedin": [0.2, 2.5, -5.0, 0.0, 1.5, -1.0, 30], "deck": [2.4, 4.0, -4.6, 0.0, 1.7, -1.4, 38], "seat": [0.0, 3.55, -2.3, 0.0, 2.5, 6.0, 24], "under": [2.8, 0.35, 0.6, 0.0, 0.75, 0.0, 30],
	"s1": [12.0, 2.8, 15.0, 0.0, 1.45, 0.0, 80], "s2": [-12.0, 2.8, 15.0, 0.0, 1.45, 0.0, 80]}
const WALL := 0.86
var car: CarArt.Rig; var sun: DirectionalLight3D; var others: Array = []

func _ready() -> void:
	for a: String in OS.get_cmdline_user_args():
		var k := a.trim_prefix("--").split("=", true, 1); args[k[0]] = k[1] if k.size() > 1 else "1"
	Gfx.fplus = RenderingServer.get_current_rendering_method() != "gl_compatibility"
	get_viewport().msaa_3d = Viewport.MSAA_4X; RenderingServer.directional_shadow_atlas_set_size(4096, true); if Gfx.fplus: RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_HIGH)
	cam = Camera3D.new(); cam.keep_aspect = Camera3D.KEEP_WIDTH; cam.near = 0.05; cam.far = 1200.0; cam.set_cull_mask_value(Gfx.STAND_IN, false); cam.set_cull_mask_value(MoonShadow.ENCODE, false); cam.set_cull_mask_value(AoView.LAYER, false); add_child(cam)
	_yard(); sun = get_children().filter(func(n: Node) -> bool: return n is DirectionalLight3D and (n as DirectionalLight3D).light_specular > 0.0)[0]
	var held := [RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_BUFFER_MEM_USED)]; var t0 := Time.get_ticks_usec()
	car = _one(Transform3D.IDENTITY, int(args.get("number", "0")))
	if args.has("time"): print("made in %.0f ms; its pictures hold %.0f MB, its meshes %.0f MB" % [(Time.get_ticks_usec() - t0) / 1000.0, (RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) - held[0]) / 1048576.0, (RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_BUFFER_MEM_USED) - held[1]) / 1048576.0])
	for i in range(1, int(args.get("many", "1"))): others.push_back(_one(Transform3D(Basis.IDENTITY, Vector3(0, 0, -11.0 * i)), i))
	if Gfx.fplus: car.near(CarArt.NEAR[2])
	_go.call_deferred(Vector3.ZERO)

func _one(t: Transform3D, n: int) -> CarArt.Rig:
	var who: String = args.get("who", "k511"); var r: CarArt.Rig
	if who == "k511": r = K511Art.make(self, t, {"cargo": K511Art.CARGO, "gun": K511Art.GUN, "bare": K511Art.BARE}[args.get("load", "cargo")], n)
	else: r = load("res://scripts/final/armorart.gd").make(self, who, t, n)
	if args.has("studio"): r.around(Color(0.70, 0.70, 0.69), Color(1.25, 1.25, 1.24), Color(0.42, 0.42, 0.41))
	else: r.around(Color(0.60, 0.68, 0.74), Color(0.13, 0.28, 0.56), Color(0.24, 0.23, 0.20))
	for k: String in ["dust", "mud", "snow", "worn", "wet", "lamps", "burn", "glow", "eased"]: if args.has(k): r.dress(k, float(args[k]))
	return r

func _yard() -> void:
	super._yard(); if not args.has("studio"): return
	var by := get_children(); var env: Environment = (by.filter(func(n: Node) -> bool: return n is WorldEnvironment)[0] as WorldEnvironment).environment; env.background_color = Color(WALL, WALL, WALL).linear_to_srgb(); env.ambient_light_color = Color(0.72, 0.72, 0.71)
	for l: DirectionalLight3D in by.filter(func(n: Node) -> bool: return n is DirectionalLight3D): l.light_color = Color(0.22, 0.22, 0.215) if l.light_specular <= 0.0 else Color(1.0, 0.985, 0.96); if l.light_specular > 0.0: l.light_angular_distance = 2.0; l.light_energy = 2.0; l.shadow_normal_bias = 1.6
	var seen := by.filter(func(n: Node) -> bool: return n is MeshInstance3D); seen[0].hide(); var m := ShaderMaterial.new(); m.shader = Shader.new(); m.shader.code = load("res://tests/biho_show.gd").FLOOR; m.set_shader_parameter("wall", WALL); seen[1].material_override = m

func _pose(s: String) -> void:
	for kv: String in s.split(",", false):
		var q := kv.split(":"); var v := q[1].split_floats("/"); var n := q[0].right(1)
		if n.is_valid_int() and q[0].trim_suffix(n) in ["roll", "lift"]: (car.get(q[0].trim_suffix(n)) as PackedFloat32Array)[int(n)] = v[0]; var a: PackedFloat32Array = car.get(q[0].trim_suffix(n)); a[int(n)] = v[0]; car.set(q[0].trim_suffix(n), a)
		elif v.size() > 1: car.set(q[0], Vector2(v[0], v[1]))
		else: car.set(q[0], v[0])
	car.pose()

func _look(c: Array, at: Vector3) -> void:
	var e := Vector3(c[0], c[1], c[2]) + at; var o := Vector3(c[3], c[4], c[5]) + at; sun.directional_shadow_max_distance = maxf(24.0, e.distance_to(o) * 1.4); cam.fov = rad_to_deg(2.0 * atan(18.0 / float(c[6])))
	cam.look_at_from_position(e, o, Vector3.UP if absf((o - e).normalized().y) < 0.99 else Vector3.LEFT)
	if args.has("studio") and not args.has("sun"): var h := ((e - o) * Vector3(1, 0, 1)).normalized(); h = Vector3(signf(e.x - o.x), 0, 0) if absf(h.x) > 0.3 else (Vector3.BACK if h.length() < 0.1 else h); sun.look_at_from_position(h + Vector3(0, 1.7, 0) + h.cross(Vector3.UP) * 0.10, Vector3.ZERO, Vector3.UP)

func _go(at: Vector3) -> void:
	var out: String = args.get("out", "."); DirAccess.make_dir_recursive_absolute(out)
	if args.has("lod"): get_viewport().mesh_lod_threshold = float(args.lod)
	if args.has("pose"): _pose(args.pose)
	if args.has("holes"): var hm := ShaderMaterial.new(); hm.shader = Shader.new(); hm.shader.code = (HOLES % 64).replace("bones[144]", "bones[%d]" % (car.nb * 3)); car.mi.material_override = hm; car.smat = hm; car._was.clear(); car.pose(); car.under.visible = false; get_viewport().msaa_3d = Viewport.MSAA_DISABLED
	if args.has("show"):
		var what: String = {"normal": "normalize(way) * 0.5 + 0.5", "shade": "vec3(shade)", "wear": "vec3(wear)", "dirt": "vec3(dirt)", "paint": "base", "random": "vec3(COLOR.a)"}[args.show]
		var sh := Shader.new(); sh.code = car.mat.shader.code.replace("EMISSION = albedo_of(emis); HAZE", "ALBEDO = vec3(0.0); METALLIC = 0.0; SPECULAR = 0.0; occ = 0.0; EMISSION = albedo_of(%s);" % what); car.mat.shader = sh
	var list: Array = []
	if args.has("cam"): list.push_back(["cam", Array((args.cam as String).split_floats(","))])
	for n: String in (args.get("cams", "" if args.has("cam") else "q1") as String).split(",", false): list.push_back([n, VIEWS[n]])
	for c: Array in list:
		_look(c[1], at)
		for i in 3: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		if args.has("time"): _took(c[0])
		var f := "%s/%s.png" % [out, c[0]]; get_viewport().get_texture().get_image().save_png(f); print("saved ", f)
	get_tree().quit()

func _took(n: String) -> void:
	var ms := {true: [], false: []}; var tris := {}; var calls := {}
	for turn in 2:
		for on: bool in [true, false]:
			car.root.visible = on; for o: CarArt.Rig in others: o.root.visible = on
			RenderingServer.force_draw()
			for i in 2: var t0 := Time.get_ticks_usec(); RenderingServer.force_draw(); ms[on].push_back((Time.get_ticks_usec() - t0) / 1000.0)
			tris[on] = RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME); calls[on] = RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	car.root.visible = true; for o: CarArt.Rig in others: o.root.visible = true
	var t0 := Time.get_ticks_usec(); for i in 100: car.fly[0] = Transform3D(Basis.IDENTITY, Vector3(0, i * 1e-4, 0)); car.pose()
	car.fly.clear(); car.pose(); RenderingServer.force_draw(); print("%s: with it %.0f ms a frame, %d triangles, %d calls; without it %.0f ms, %d, %d; posing it %.3f ms" % [n, ms[true].min(), tris[true], calls[true], ms[false].min(), tris[false], calls[false], (Time.get_ticks_usec() - t0) / 100000.0])
