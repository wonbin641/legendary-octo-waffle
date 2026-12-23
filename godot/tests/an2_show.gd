extends "res://tests/vulcan_show.gd"
## The final chapter's AN-2 (An2Art) to be looked at, in the Vulcan's yard: on the ground, or in the air (--air). Not a test
## (run.tscn -- --only=an2 has those). A real window, as vulcan_show:
## xvfb-run -a -s "-screen 0 1600x1000x24" godot --rendering-driver vulkan --resolution 1600x1000 --path godot res://tests/an2_show.tscn -- --out=<dir> --cams=q1,side
## (--rendering-driver opengl3 for the web's renderer). --pose=flap:40,slat:1,door:1,rud:20,elev:-15,ail:12,spin:30,blur:1,gun0:40/20/0,head:20/-10
## --cam=x,y,z,x,y,z,mm (its own frame: +z its nose, +x its left, y up) --air (level, 60 m up, its legs hanging) --film=<pictures> --from --to --step (its film, below)
## --sun=x,y,z --time --holes --lod=<px>, --dust --worn --wet --lamps --eased as the shader names them

const VIEWS := {
	"side": [60.0, 0.6, -2.2, 0.0, 0.6, -2.2, 150], "sideR": [-60.0, 0.6, -2.2, 0.0, 0.6, -2.2, 150], "top": [0.0, 60.0, -2.3, 0.0, 0.0, -2.2, 105], "bottom": [0.0, -60.0, -2.1, 0.0, 0.0, -2.2, 105],
	"front": [0.0, 0.4, 45.0, 0.0, 0.6, 0.0, 76], "rear": [0.0, 1.6, -45.0, 0.0, 0.8, 0.0, 76], "q1": [11.5, 2.4, 13.5, 0.3, 0.2, 0.0, 34], "q2": [-12.0, 1.6, 13.0, 0.0, 0.2, 0.0, 34], "q3": [13.0, 5.0, -15.0, 0.0, 0.4, -1.5, 40], "q4": [-11.0, 3.0, -14.5, 0.0, 0.4, -1.8, 38],
	"low": [8.0, -9.0, 10.0, 0.0, 0.0, -1.0, 36], "nose": [3.4, 1.1, 6.8, 0.0, 0.0, 2.9, 42], "noseR": [-3.4, 0.9, 6.6, 0.0, 0.0, 2.8, 42], "can": [3.4, 1.7, 3.6, 0.2, 0.85, 1.4, 46], "canf": [0.6, 1.8, 5.4, 0.0, 0.9, 1.6, 50], "door": [5.2, 0.9, -2.6, 0.6, 0.1, -2.5, 48],
	"gear": [4.4, -0.4, 4.6, 0.6, -1.0, 1.0, 42], "tail": [6.5, 1.8, -10.5, 0.0, 1.3, -6.9, 40], "tailw": [2.2, -0.1, -7.8, 0.0, -0.4, -6.6, 42], "root": [4.0, 2.6, 2.0, 0.8, 1.2, -0.4, 42], "wing": [4.6, 3.4, -4.2, 4.6, 1.3, 0.0, 42], "mark": [3.4, 1.0, -5.4, 0.4, 0.35, -5.0, 46], "skin": [2.3, 0.75, -4.1, 0.6, 0.55, -4.1, 50], "body": [6.2, 0.8, -1.2, 0.6, 0.3, -1.5, 36], "bodyR": [-6.2, 0.8, -1.2, -0.6, 0.3, -1.5, 36], "engine": [0.7, 0.35, 5.6, 0.0, 0.0, 3.4, 46]}
var plane: An2Art.Rig; var sun: DirectionalLight3D

func _ready() -> void:
	for a: String in OS.get_cmdline_user_args():
		var k := a.trim_prefix("--").split("=", true, 1); args[k[0]] = k[1] if k.size() > 1 else "1"
	Gfx.fplus = RenderingServer.get_current_rendering_method() != "gl_compatibility"
	get_viewport().msaa_3d = Viewport.MSAA_4X; RenderingServer.directional_shadow_atlas_set_size(4096, true); if Gfx.fplus: RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_HIGH)   # (as the game's best)
	cam = Camera3D.new(); cam.keep_aspect = Camera3D.KEEP_WIDTH; cam.near = 0.05; cam.far = 1200.0; cam.set_cull_mask_value(Gfx.STAND_IN, false); cam.set_cull_mask_value(MoonShadow.ENCODE, false); cam.set_cull_mask_value(AoView.LAYER, false); add_child(cam)
	_yard(); sun = get_children().filter(func(n: Node) -> bool: return n is DirectionalLight3D and (n as DirectionalLight3D).light_specular > 0.0)[0]
	var held := [RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_BUFFER_MEM_USED)]; var t0 := Time.get_ticks_usec()
	plane = An2Art.make(self, Transform3D(Basis.IDENTITY, Vector3(0, 60, 0)) if args.has("air") else An2Art.stand())
	if args.has("time"): print("made in %.0f ms; its pictures hold %.0f MB, its meshes %.0f MB" % [(Time.get_ticks_usec() - t0) / 1000.0, (RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) - held[0]) / 1048576.0, (RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_BUFFER_MEM_USED) - held[1]) / 1048576.0])
	plane.around(Color(0.60, 0.68, 0.74), Color(0.13, 0.28, 0.56), Color(0.12, 0.115, 0.075) if args.has("air") else Color(0.24, 0.23, 0.20))
	if args.has("air"): plane.squat = Vector2(-0.10, -0.10)
	plane.pose(); _go.call_deferred(Vector3.ZERO)

func _pose(s: String) -> void:
	for kv: String in s.split(",", false):
		var q := kv.split(":"); var v := q[1].split_floats("/")
		if q[0].begins_with("gun"): plane.gun[int(q[0].right(1))] = Vector3(v[0], v[1] if v.size() > 1 else 0.0, v[2] if v.size() > 2 else 0.0)
		elif q[0] in ["squat", "head"]: plane.set(q[0], Vector2(v[0], v[1] if v.size() > 1 else v[0]))
		else: plane.set(q[0], v[0])
	plane.pose()

func _see(c: Array) -> void:   # (an eye and what it looks at, given in the plane's own frame)
	var d := Vector3(c[0], c[1], c[2]).distance_to(Vector3(c[3], c[4], c[5])); sun.directional_shadow_max_distance = maxf(60.0, d * 1.5)
	var t := plane.root.transform; cam.fov = rad_to_deg(2.0 * atan(18.0 / float(c[6]))); var e := t * Vector3(c[0], c[1], c[2]); var o := t * Vector3(c[3], c[4], c[5])
	cam.look_at_from_position(e, o, Vector3.UP if absf((o - e).normalized().y) < 0.99 else t.basis.z)

func _go(_at: Vector3) -> void:
	var out: String = args.get("out", "."); DirAccess.make_dir_recursive_absolute(out)
	if args.has("lod"): get_viewport().mesh_lod_threshold = float(args.lod)
	if args.has("pose"): _pose(args.pose)
	if args.has("holes"): var hm := ShaderMaterial.new(); hm.shader = Shader.new(); hm.shader.code = (HOLES % 64).replace("bones[144]", "bones[90]"); plane.mi.material_override = hm; plane.smat = hm; plane.pose(); plane.panes.visible = false; get_viewport().msaa_3d = Viewport.MSAA_DISABLED
	for k: String in ["dust", "worn", "wet", "lamps", "eased"]:
		if args.has(k): plane.mat.set_shader_parameter(k, float(args[k]))
	if args.has("film"): await _film(out, Vector3.ZERO); get_tree().quit(); return
	var list: Array = []
	if args.has("cam"): list.push_back(["cam", Array((args.cam as String).split_floats(","))])
	for n: String in (args.get("cams", "" if args.has("cam") else "q1") as String).split(",", false): list.push_back([n, VIEWS[n]])
	for c: Array in list:
		_see(c[1])
		for i in 3: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		if args.has("time"): _time(c[0])
		var f := "%s/%s.png" % [out, c[0]]; get_viewport().get_texture().get_image().save_png(f); print("saved ", f)
	get_tree().quit()

func _time(n: String) -> void:
	var ms := {true: [], false: []}; var tris := {}; var calls := {}
	for turn in 3:
		for on: bool in [true, false]:
			plane.root.visible = on; RenderingServer.force_draw()
			for i in 3: var t0 := Time.get_ticks_usec(); RenderingServer.force_draw(); ms[on].push_back((Time.get_ticks_usec() - t0) / 1000.0)
			tris[on] = RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME); calls[on] = RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	plane.root.visible = true; for on: bool in [true, false]: ms[on].sort()
	var t0 := Time.get_ticks_usec(); for i in 200: plane.pose()
	print("%s: with it %.0f ms a frame, %d triangles, %d calls; without it %.0f ms, %d, %d; posing it %.3f ms" % [n, ms[true][4], tris[true], calls[true], ms[false][4], tris[false], calls[false], (Time.get_ticks_usec() - t0) / 200000.0])

## its film, 24 pictures a second for 16 seconds (--film=384): nine on the ground, walked round while the engine starts and everything that moves is tried; the rest in the air, seen from below as it goes over
func _film(out: String, _at: Vector3) -> void:
	var n := int(args.film); var i := int(args.get("from", "0")); var st := int(args.get("step", "1")); var end := int(args.get("to", str(n)))
	while i < mini(n, end):
		var t := 16.0 * float(i) / n; act(plane, t); var e: Vector3; var o: Vector3; var mm := 30.0
		if t < 9.0:
			var a := deg_to_rad(28.0 + 200.0 * smoothstep(-1.0, 10.0, t)); var r := 15.5 - 2.5 * smoothstep(5.0, 8.0, t); e = Vector3(sin(a) * r, 2.3 + 1.6 * smoothstep(3.0, 7.0, t), -0.8 + cos(a) * r); o = Vector3(0, 1.9, -0.8)
		else:
			var k := (t - 9.0) / 7.0; var f := plane.root.transform; e = f * Vector3(lerpf(9.0, 12.0, k), lerpf(-7.5, -3.0, k), lerpf(17.0, -12.5, k)); o = f * Vector3(0.0, 0.2, lerpf(0.6, -1.6, k)); mm = 32.0
		cam.fov = rad_to_deg(2.0 * atan(18.0 / mm)); cam.look_at_from_position(e, o, Vector3.UP); sun.directional_shadow_max_distance = 60.0
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/f%04d.png" % [out, i]); i += st
	print("filmed")

static func act(p: An2Art.Rig, t: float) -> void:
	var there := func(a: float, b: float, c: float, d: float) -> float: return smoothstep(a, b, t) * (1.0 - smoothstep(c, d, t))
	var up := t >= 9.0; p.root.transform = Transform3D(Basis(Vector3.FORWARD, 0.10 * sin((t - 9.0) * 0.9)) * Basis(Vector3.RIGHT, -0.03), Vector3(0, 60, 0)) if up else An2Art.stand()
	# the propeller: turned over slowly, caught, then too fast to be seen
	var run := clampf(t - 0.6, 0.0, 2.6); p.spin = 45.0 + 330.0 * run * run * 0.5 * (1.0 + run) + maxf(0.0, t - 3.2) * 2900.0; p.blur = smoothstep(2.2, 3.4, t)
	p.rud = 22.0 * sin(TAU * (t - 3.0) / 1.6) * there.call(3.0, 3.2, 4.4, 4.7); p.elev = 20.0 * sin(TAU * (t - 3.8) / 1.6) * there.call(3.8, 4.0, 5.2, 5.5); p.ail = 18.0 * sin(TAU * (t - 4.4) / 1.6) * there.call(4.4, 4.6, 6.0, 6.3) + (7.0 * cos((t - 9.0) * 0.9) if up else 0.0)
	p.flap = 38.0 * there.call(5.6, 7.0, 8.0, 8.9); p.slat = there.call(5.6, 6.4, 8.2, 8.8); p.door = there.call(3.2, 4.2, 14.8, 15.8)
	p.head = Vector2(26.0 * sin(t * 1.1), -22.0 * sin(t * 0.9 + 0.6)); for i in 2: p.gun[i] = Vector3(32.0 * sin(t * 0.8 + i * 1.7), 12.0 * sin(t * 1.1 + i), 0.0)
	p.squat = Vector2(-0.10, -0.10) if up else Vector2.ONE * 0.012 * sin(t * 26.0) * p.blur * 0.3; p.roll = t * 30.0 if up else 0.0; p.pose()
