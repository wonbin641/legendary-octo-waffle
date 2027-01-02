extends Node
## The march north (최종장3, (다음 버전)) to be looked at, in the game itself. Not a test (run.tscn -- --only=march has those). A real window:
## xvfb-run -a -s "-screen 0 1600x900x24" godot --rendering-driver vulkan --resolution 1600x900 --path godot res://tests/march_show.tscn -- --sect=1 --out=<dir> --spots=a:900,0,3.6,0,0,70
## --spots=name:s,u,h,yaw,pitch,fov;…  : s metres along the road, u to the right of its middle, h over the ground; yaw to the right of the road's way (degrees)
## --gfx=low|…|high  --noao  --time (what it costs)  --move=<metres> (driven so far before the picture, as in play)
var args := {}; var main

func _ready() -> void:
	for a: String in OS.get_cmdline_user_args():
		var k := a.trim_prefix("--").split("=", true, 1); args[k[0]] = k[1] if k.size() > 1 else "1"
	Store.ephemeral = true; Cloud.mute(); main = load("res://main.tscn").instantiate(); add_child(main); _go.call_deferred()
func _go() -> void:
	var out: String = args.get("out", "."); DirAccess.make_dir_recursive_absolute(out); await get_tree().process_frame
	if args.has("gfx"): Store.settings.gfx = str(args.gfx); main.apply_settings()
	main.world.set_meta("march_at", int(args.get("sect", "1"))); var t0 := Time.get_ticks_msec(); main.world.build_stage(31); print("built in %d ms, step %d" % [Time.get_ticks_msec() - t0, Gfx.step]); var ab: March = main.world.airbase
	main.set_process(false); main.set_physics_process(false); (main.hud as CanvasItem).visible = false
	if main.ui is CanvasItem: main.ui.visible = false
	for c: Node in main.get_children(): if c is CanvasLayer and c != main.picture: c.visible = c.get("scene_vp") != null
	if args.has("noao"): main.world.set_ao(false)
	var cam: Camera3D = main.cam; cam.far = main.world.far_now
	for q: String in (args.get("spots", "a:900,0,3.6,0,0,70") as String).split(";", false):
		var w := q.split(":"); var v := w[1].split_floats(","); var s := v[0]; var p := ab.land.beside(s, v[1]); p.y = ab.land.ground(p.x, p.z) + v[2]; var d := ab.land.way(s).rotated(Vector3.UP, -deg_to_rad(v[3])); d.y = 0.0; d = (d.normalized() + Vector3.UP * tan(deg_to_rad(v[4]))).normalized()
		cam.fov = v[5]; cam.look_at_from_position(p, p + d * 10.0); main.player.pos = p; var t1 := Time.get_ticks_usec(); ab.look(p, true); var t2 := Time.get_ticks_usec()
		for i in 3: main.world.update_world(0.016, 1.0 + i * 0.016, p.x, p.z); ab.look(p); await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var f := "%s/%s.png" % [out, w[0]]; get_viewport().get_texture().get_image().save_png(f); print("saved ", f, " lists %.1f ms" % ((t2 - t1) / 1000.0), " draws ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " tris ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), " vmem %.0f MB" % (RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576.0))
	get_tree().quit()
