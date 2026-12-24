extends "res://tests/vulcan_show.gd"
## The final chapter's Singung and the two airmen who work it (SingungArt, SoldierArt) to be looked at, in the Vulcan's yard. Not a test
## (run.tscn -- --only=singung has those). A real window, as vulcan_show:
## xvfb-run -a -s "-screen 0 1600x1000x24" godot --rendering-driver vulkan --resolution 1600x1000 --path godot res://tests/singung_show.tscn -- --out=<dir> --cams=q1,face1
## (--rendering-driver opengl3 for the web's renderer)

const VIEWS := {
	"q1": [2.6, 1.75, 2.9, 0.12, 0.92, -0.15, 42], "q2": [-2.9, 1.6, 2.4, 0.10, 0.92, -0.15, 42], "q3": [2.7, 1.9, -2.9, 0.12, 0.95, -0.15, 42], "q4": [-2.4, 1.8, -3.0, 0.15, 0.95, -0.15, 42], "side": [4.6, 1.2, 0.0, 0.0, 0.95, 0.0, 50], "sideR": [-4.6, 1.2, 0.0, 0.0, 0.95, 0.0, 50],
	"front": [0.3, 1.35, 4.4, 0.2, 0.95, 0.0, 50], "rear": [0.2, 1.7, -4.4, 0.2, 0.95, 0.0, 50],
	"face1": [0.62, 1.36, 0.42, 0.10, 1.22, -0.20, 50], "face1b": [0.95, 1.30, -0.02, 0.10, 1.22, -0.24, 60], "face2": [0.95, 1.70, 0.16, 0.56, 1.60, -0.68, 60], "face2b": [0.0, 1.72, 0.1, 0.52, 1.60, -0.70, 60],
	"gunner": [1.5, 1.3, 1.1, 0.12, 0.95, -0.2, 50], "gunnerL": [1.9, 1.1, -0.5, 0.14, 0.85, -0.2, 50], "gunnerB": [-0.6, 1.5, -2.0, 0.12, 1.0, -0.2, 50], "mate": [1.7, 1.6, 0.9, 0.5, 1.15, -0.72, 50], "mateB": [1.3, 1.7, -2.4, 0.5, 1.15, -0.72, 50],
	"vest2": [1.0, 1.45, 0.25, 0.52, 1.22, -0.70, 60], "boots": [1.3, 0.6, 0.9, 0.35, 0.15, 0.0, 50], "hands": [0.75, 1.35, 0.75, 0.10, 1.05, 0.25, 60], "helmet": [0.75, 1.75, -0.75, 0.12, 1.32, -0.25, 60]}
var crew: Array[SoldierArt.Rig] = []; var box: Node3D

func _ready() -> void:
	for a: String in OS.get_cmdline_user_args():
		var k := a.trim_prefix("--").split("=", true, 1); args[k[0]] = k[1] if k.size() > 1 else "1"
	Gfx.fplus = RenderingServer.get_current_rendering_method() != "gl_compatibility"
	get_viewport().msaa_3d = Viewport.MSAA_4X; RenderingServer.directional_shadow_atlas_set_size(4096, true); if Gfx.fplus: RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_HIGH)   # (as the game's best)
	cam = Camera3D.new(); cam.keep_aspect = Camera3D.KEEP_WIDTH; cam.near = 0.05; cam.far = 1200.0; cam.set_cull_mask_value(Gfx.STAND_IN, false); cam.set_cull_mask_value(MoonShadow.ENCODE, false); cam.set_cull_mask_value(AoView.LAYER, false); add_child(cam)
	_yard(); box = Node3D.new(); add_child(box)
	for w: String in ["gunner", "helper"]: var r := SoldierArt.make(box, w); r.around(Color(0.60, 0.68, 0.74), Color(0.13, 0.28, 0.56), Color(0.26, 0.26, 0.25)); crew.push_back(r)
	_go.call_deferred(Vector3.ZERO)

func _go(at: Vector3) -> void:
	var out: String = args.get("out", "."); DirAccess.make_dir_recursive_absolute(out)
	if args.has("lod"): get_viewport().mesh_lod_threshold = float(args.lod)
	for r in crew:
		for k: String in ["dust", "wet", "lamps", "eased", "two"]:
			if args.has(k): r.mat.set_shader_parameter(k, float(args[k]))
	var list: Array = []
	if args.has("cam"): var qs := (args.cam as String).split(";", false); for i in qs.size(): list.push_back(["cam" + (str(i) if qs.size() > 1 else ""), Array(qs[i].split_floats(","))])
	for n: String in (args.get("cams", "" if args.has("cam") else "q1") as String).split(",", false): list.push_back([n, VIEWS[n]])
	for c: Array in list:
		_look(c[1], at)
		for i in 3: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var f := "%s/%s.png" % [out, c[0]]; get_viewport().get_texture().get_image().save_png(f); print("saved ", f)
	get_tree().quit()
