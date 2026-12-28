extends Node3D
## 주석궁과 내무반, 거기 사람들을 눈으로 보는 장면(시험이 아님, (다음 버전)).
##   godot --rendering-driver vulkan --resolution 960x640 --path godot res://tests/palace_show.tscn -- out=/tmp/x.png what=leader "do=0,1.2,-3.4,0;..."
## what=body kind=leader|guard|rok1.. pose=stand|aim|walk|fall|bare  look="yaw,높이,거리,보는 높이,화각;..."   what=statue who=il|un   what=map stage=28 cams="x,y,z,yaw,pitch,fov;..."(+t:초)
## what=map의 cams에는 이것도: p:x,y,z,yaw 나를 세움, t:초 싸움을 돌림, s:초 지금 하는 것(컷씬, 결과 뒤)을 돌림, shot 내 눈으로 찍음, m:이름 그리는 시간을 잼, k:식 식을 셈("main", 예: main.world.palace._flee(); self.inv(main)이면 무엇이 무거운지), c:명령 Main.command
var A := {"what": "body", "kind": "leader", "pose": "stand", "out": "user://palace.png", "look": "180,1.3,3.6,0.95,30;90,1.3,3.6,0.95,30;0,1.3,3.6,0.95,30;180,1.6,0.9,1.58,28;130,1.6,0.9,1.58,28;90,1.6,0.9,1.58,28", "cols": "3", "stage": "28", "cams": "", "who": "il", "t": "0.4", "w": "640"}
var pics: Array[Image] = []
func _ready() -> void:
	for q in OS.get_cmdline_user_args(): if q.contains("="): A[q.get_slice("=", 0)] = q.substr(q.find("=") + 1)
	if A.what == "map": await _map(); _sheet(); get_tree().quit(); return
	get_viewport().msaa_3d = Viewport.MSAA_4X
	var env := WorldEnvironment.new(); var E := Environment.new(); E.background_mode = Environment.BG_COLOR; E.background_color = Color(0.36, 0.37, 0.38); E.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; E.ambient_light_color = Color(0.85, 0.88, 0.95); E.ambient_light_energy = 0.55; E.tonemap_mode = Environment.TONE_MAPPER_ACES; env.environment = E; add_child(env)
	var sun := DirectionalLight3D.new(); sun.rotation = Vector3(-0.75, 2.6, 0); sun.light_energy = 1.5; add_child(sun)
	var fl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(80, 80); fl.mesh = pm; fl.material_override = Gfx.std(Color(0.2, 0.2, 0.21), 0.9); add_child(fl)
	var cam := Camera3D.new(); add_child(cam); cam.current = true; Phys.set_world_size(20.0); Phys.index_colliders()
	if A.what == "statue": var s := MeshInstance3D.new(); s.mesh = LeaderArt.statue(A.who); s.material_override = LeaderArt.bronze(); add_child(s)
	else:
		var e := Enemies.Foe.new(); e.g = Node3D.new(); add_child(e.g); e.alive = true; e.dist = 4.0; e.lens = 1.0; e.scale = 1.0; e.yaw = PI; e.alert = A.pose == "aim"; e.state = "engage" if A.pose == "aim" else "wander"; e.casts = 1
		var r := Trooper.make(e, e.g, null, A.kind); e.el = r
		if A.pose == "bare": r.gun.visible = false
		var ct := Transform3D(Basis.IDENTITY, Vector3(0, 1.5, 4)); var n := int(float(A.t) * 60.0) + 60
		for i in n:
			if A.pose == "walk": e.pos.z -= 1.5 / 60.0
			if A.pose == "fall" and i > 60: e.alive = false; e.dead_t += 1.0 / 60.0; r.fall(1.0 / 60.0)
			else: r.sync(1.0 / 60.0, Transform3D(Basis.IDENTITY, e.pos + Vector3(0, 1.5, 4)))
			if A.pose == "bare" : r.h.grips = [null, null]
		position = Vector3(0, 0, 0); cam.set_meta("o", e.pos)
	for s: String in str(A.look).split(";", false):
		var q := s.split_floats(","); var y := deg_to_rad(q[0]); var o: Vector3 = cam.get_meta("o", Vector3.ZERO); var t := o + Vector3(0, q[3], 0); cam.fov = q[4]; cam.position = o + Vector3(-sin(y) * q[2], q[1], cos(y) * q[2]) * Vector3(-1, 1, 1); cam.look_at(t); await _snap()
	_sheet(); get_tree().quit()
func _snap() -> void:
	for i in 3: await RenderingServer.frame_post_draw
	var im := get_viewport().get_texture().get_image(); im.convert(Image.FORMAT_RGB8); im.resize(int(A.w), int(A.w) * im.get_height() / im.get_width(), Image.INTERPOLATE_LANCZOS); pics.push_back(im)
func _sheet() -> void:
	if pics.is_empty(): return
	var cols := mini(int(A.cols), pics.size()); var w := pics[0].get_width(); var h := pics[0].get_height(); var o := Image.create(w * cols, h * ceili(float(pics.size()) / cols), false, Image.FORMAT_RGB8)
	for i in pics.size(): o.blit_rect(pics[i], Rect2i(0, 0, w, h), Vector2i((i % cols) * w, (i / cols) * h))
	o.save_jpg(A.out, 0.9); print("saved ", A.out)
func _map() -> void:
	var main = load("res://main.tscn").instantiate(); add_child(main); main.hold = true; await get_tree().process_frame; var t0 := Time.get_ticks_msec(); main.command("start " + A.stage); print("begin %d ms, state %s, foes %d" % [Time.get_ticks_msec() - t0, main.state, main.enemies.list.size()])
	for s: String in str(A.cams).split(";", false):
		if s.begins_with("t:"): for i in int(float(s.substr(2)) * 60.0): main.tick(1.0 / 60.0)
		elif s.begins_with("s:"): for i in int(float(s.substr(2)) * 30.0): _any(main, 1.0 / 30.0)   # (the cutscene, the fight, or what goes on behind the sheet, whichever is on)
		elif s.begins_with("p:"): var v := s.substr(2).split_floats(","); main.player.reset(v[0], v[2], v[3]); main.player.pos.y = v[1]; main.player.invuln = 1e9
		elif s.begins_with("c:"): main.command(s.substr(2)); await get_tree().process_frame
		elif s.begins_with("k:"): var c := s.substr(2); var x := Expression.new(); x.parse(c, ["main"]); print(c, " = ", x.execute([main], self))
		elif s == "shot": await _snap()
		elif s.begins_with("m:"): await _measure(main, s.substr(2))   # (how long the picture takes from here)
		else:
			var q := s.split_floats(","); main.cam.transform = Transform3D(Basis.from_euler(Vector3(q[4], q[3], 0)), Vector3(q[0], q[1], q[2])); main.cam.fov = q[5] if q.size() > 5 else 74.0; main.world.update_world(0.016, main.time, q[0], q[2]); main.world.update_world(0.016, main.time, q[0], q[2]); await _snap()

func _any(main, dt: float) -> void:
	if main.state == "cutscene": main._cut_step(dt); main.cut.tick_fade(dt)
	elif main.state == "gameover" and main.world.korea != null: main._after_war(dt)
	else: main.tick(dt)

func _measure(main, name_: String) -> void:
	var v := get_viewport().get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(v, true); DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); var g := []; var c := []; var k := []
	for i in 70:
		var t := Time.get_ticks_usec(); main.tick(1.0 / 60.0); t = Time.get_ticks_usec() - t; await RenderingServer.frame_post_draw
		if i >= 10: g.push_back(RenderingServer.viewport_get_measured_render_time_gpu(v)); c.push_back(RenderingServer.viewport_get_measured_render_time_cpu(v)); k.push_back(t / 1000.0)
	for l: Array in [g, c, k]: l.sort()
	print("time %s: picture %.1f ms on the card, %.1f to hand it over, the game's step %.1f (worst %.1f); %d calls, %d faces = done" % [name_, g[30], c[30], k[30], k[59], RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])

## what the faces are made of, the most first (inv())
func inv(main) -> String:
	var by := {}
	for n: Node in main.world.find_children("*", "GeometryInstance3D", true, false) + main.enemies.find_children("*", "GeometryInstance3D", true, false):
		if not (n as Node3D).is_visible_in_tree(): continue
		var m: Mesh = (n as MeshInstance3D).mesh if n is MeshInstance3D else ((n as MultiMeshInstance3D).multimesh.mesh if n is MultiMeshInstance3D and (n as MultiMeshInstance3D).multimesh != null else null)
		if m == null: continue
		var f := 0; for i in m.get_surface_count(): f += (m.surface_get_array_index_len(i) if m.surface_get_array_index_len(i) > 0 else m.surface_get_array_len(i)) / 3 if m is ArrayMesh else m.get_faces().size() / 3
		if n is MultiMeshInstance3D: f *= maxi(0, (n as MultiMeshInstance3D).multimesh.instance_count)
		var k := str(n.name).rstrip("0123456789@") + " " + str(f); by[k] = by.get(k, 0) + f
	var ks := by.keys(); ks.sort_custom(func(a, b): return by[a] > by[b]); return "\n   " + "\n   ".join(ks.slice(0, 14).map(func(k): return "%s: %d" % [k, by[k]]))
