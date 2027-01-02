extends Node
## 최종장1 (1.110.0) to be looked at, in the game itself (its picture, haze and shade). Not a test. A real window:
## xvfb-run -a -s "-screen 0 1600x900x24" godot --rendering-driver vulkan --resolution 1600x900 --path godot res://tests/final_show.tscn -- --out=<dir> --cams=seat,left
## --film=<s,s,…>: the opening film (FinalFilm) as it is on the screen at those seconds (--touch: a phone's), with what it costs a frame
## --cam=x,y,z,x,y,z,fov  --strike=0..1 (how far the bombing has got) --down=tower,fuel (what is destroyed) --nogun (no gun drawn, nor the men at them) --time
## --stage=30: 최종장2's coast at night (Coast, (다음 버전)), with --flares=x,y,z,power,age;… hung over it and --tide=<s> (its clock), --day=0..1, --lit=x,y,z,power;… (what else burns), --raider=x,y,z,yaw,bank,power;… (the enemy's jet, RaiderArt)
## --relief=<s>: ...and the four 비호 on their way or there, at so many seconds from the fifth minute (--turn= --up= --at=x,z;…)
## --stage=26: the base to be walked instead, which no stage has now (Field, Store.ST_FIELD).  --spots=name:x,y,z,x,y,z,fov;… (as many cameras as you like in one run)  --gfx=high (the 그래픽 setting: Store.CHOICES)
## --tarps (the guns not bought yet under their tarpaulins, also with --nogun)  --pulled=0..1 (how far these have been pulled off)
const VIEWS := {
	"seat": [0.0, 17.6, 1.2, 0.0, 17.6, -100.0, 70], "left": [0.0, 17.6, 1.2, -100.0, 18.0, -30.0, 70], "right": [0.0, 17.6, 1.2, 100.0, 18.0, -10.0, 70], "back": [0.0, 17.6, 1.2, 0.0, 17.0, 100.0, 70], "up": [0.0, 17.6, 1.2, 40.0, 60.0, -80.0, 70],
	"p1": [-0.3, 41.0, -11.0, -0.3, 40.0, -20.0, 50], "p2": [-0.2, 61.4, -11.5, -0.2, 60.9, -20.0, 50], "p3": [-4.0, 61.0, -4.0, -4.0, 63.5, -20.0, 40],
	"over": [-60.0, 95.0, 150.0, 30.0, 0.0, -120.0, 60], "run": [-420.0, 24.0, -330.0, 100.0, 4.0, -150.0, 50], "hill": [30.0, 24.0, 34.0, -4.0, 14.0, -8.0, 55], "coast": [260.0, 60.0, -470.0, -60.0, 0.0, -120.0, 55]}
var args := {}; var main

func _ready() -> void:
	for a: String in OS.get_cmdline_user_args():
		var k := a.trim_prefix("--").split("=", true, 1); args[k[0]] = k[1] if k.size() > 1 else "1"
	Store.ephemeral = true; Cloud.mute()   # (nothing kept on this machine, and drawn the way it was asked to be: Renderer.here)
	main = load("res://main.tscn").instantiate(); add_child(main); _go.call_deferred()

func _go() -> void:
	var out: String = args.get("out", "."); DirAccess.make_dir_recursive_absolute(out); await get_tree().process_frame
	if args.has("gfx"): Store.settings.gfx = str(args.gfx); main.apply_settings()
	if args.has("film"): await _film(out); return
	var no := int(args.get("stage", "25")); var t0 := Time.get_ticks_msec(); main.world.build_stage(no); var t1 := Time.get_ticks_msec(); var ab: Airbase = main.world.field if no == 26 else main.world.airbase
	if no == 26: pass
	elif not args.has("nogun"): ab.man()
	elif args.has("tarps"): for m in ab.posts: if m.i > 0: m.cover = Tarp.new(); m.cover.make(ab.G, m.at)
	if args.has("pulled"): for m in ab.posts: if m.cover != null: m.cover.mat.set_shader_parameter("k", float(args.pulled))
	print("built in %d ms, manned in %d" % [t1 - t0, Time.get_ticks_msec() - t1])
	main.set_process(false); main.set_physics_process(false); (main.hud as CanvasItem).visible = false
	if args.has("map"): await _map(ab); return
	if main.ui is CanvasItem: main.ui.visible = false
	for c: Node in main.get_children(): if c is CanvasLayer and c != main.picture: c.visible = c.get("scene_vp") != null
	if args.has("noao"): main.world.set_ao(false)
	if args.has("strike"): ab.strike(float(args.strike))
	for k: String in (args.get("down", "") as String).split(",", false):
		for a: Dictionary in ab.assets: if a.k == k: ab.harm(a.at, 1000.0)
	if args.has("since"): for i in int(float(args.since) / 0.05): ab.boom.step(0.05)
	for q: String in (args.get("bomb", "") as String).split(";", false): var v := q.split_floats(","); ab.boom.bomb(Vector3(v[0], v[1], v[2]), v[3] if v.size() > 3 else 1.0)
	for q: String in (args.get("burst", "") as String).split(";", false): var v := q.split_floats(","); ab.boom.burst(Vector3(v[0], v[1], v[2]), Vector3(-20, 0, 0), v[3] if v.size() > 3 else 1.0)
	if args.has("after"): for i in int(float(args.after) / 0.02): ab.boom.step(0.02)
	if args.has("parade"): _parade(ab, main.world.style)
	if ab is Coast:
		ab.night.tide = float(args.get("tide", "40")); ab.night.day = float(args.get("day", "0"))
		for q: String in (args.get("flares", "") as String).split(";", false): var v := q.split_floats(","); ab.night.pop(Vector3(v[0], v[1], v[2]), v[3] if v.size() > 3 else 1.0, v[4] if v.size() > 4 else 8.0)
		for q: String in (args.get("raider", "") as String).split(";", false): var v := q.split_floats(","); var r := RaiderArt.make(ab.G, Transform3D(Basis(Vector3.UP, deg_to_rad(v[3])) * Basis(Vector3.BACK, deg_to_rad(v[4] if v.size() > 4 else 0.0)), Vector3(v[0], v[1], v[2]))); r.power = v[5] if v.size() > 5 else 0.8; r.pose(); NightRaid._aloft(r.root)
	if args.has("relief") and ab is Coast: _relief(ab as Coast)
	var cam: Camera3D = main.cam; cam.far = 3000.0; var list: Array = []
	if args.has("cam"): list.push_back(["cam", Array((args.cam as String).split_floats(","))])
	for q: String in (args.get("spots", "") as String).split(";", false): var w := q.split(":"); list.push_back([w[0], Array(w[1].split_floats(","))])
	for n: String in (args.get("cams", "" if args.has("cam") or args.has("spots") else "seat") as String).split(",", false): list.push_back([n, VIEWS[n]])
	for c: Array in list:
		var v: Array = c[1]; cam.fov = v[6]; cam.look_at_from_position(Vector3(v[0], v[1], v[2]), Vector3(v[3], v[4], v[5])); main.player.pos = cam.position
		for i in 3:
			if ab is Coast:
				for q: String in (args.get("lit", "") as String).split(";", false): var u := q.split_floats(","); ab.night.burn("lit" + q, Vector3(u[0], u[1], u[2]), u[3] * NightSky.FLARE)
				ab.night.step(0.05 if i == 0 else 0.0); ab.night._shade = 1.0
			main.world.update_world(0.016, 1.0 + i * 0.016, cam.position.x, cam.position.z)
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var f := "%s/%s.png" % [out, c[0]]; get_viewport().get_texture().get_image().save_png(f); print("saved ", f, " draws ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " tris ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
		if args.has("count"): _count(cam)
	get_tree().quit()

## 최종장2's map (FieldMap): the whole base straight from above, 352 m across, as big as the window (--map=<file>; the window square). Every
## thing in its finest grade, no trees that are pictures, no smoke, no haze; tools/field/map.py makes the game's file of it
func _map(ab: Airbase) -> void:
	if main.ui is CanvasItem: main.ui.visible = false
	for c: Node in main.get_children(): if c is CanvasLayer and c != main.picture: c.visible = c.get("scene_vp") != null
	main.world.set_ao(false); ab.boom.visible = false; var stack: Array = [main.world.group]
	while not stack.is_empty():
		var n: Node = stack.pop_back(); stack.append_array(n.get_children())
		if n is DirectionalLight3D: n.shadow_normal_bias = 9.0; n.shadow_bias = 0.6; n.shadow_blur = 0.6      # (one shadow map over the whole base: a wide one, that must not fall on what throws it)
		if n is GeometryInstance3D:
			if n.visibility_range_begin > 0.0: n.visible = false
			n.visibility_range_end = 0.0; n.visibility_range_end_margin = 0.0
	var cam: Camera3D = main.cam; cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = 352.0; main.picture.scene_cam.size = 352.0; cam.near = 1.0; cam.far = 400.0; cam.transform = Transform3D(Basis(Vector3.RIGHT, Vector3.FORWARD, Vector3.UP), Vector3(0, 90, 0)); main.player.pos = Vector3(0, 0, 0)
	for i in 4: main.world.update_world(0.016, 1.0 + i * 0.016, 0.0, 0.0); await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(str(args.map)); print("saved ", args.map); get_tree().quit()

## what the picture is made of: how many triangles the camera sees and how many the shade, and which things have the most (--count)
func _count(cam: Camera3D) -> void:
	var v: Viewport = cam.get_viewport(); var li: Array = []; var pl := cam.get_frustum(); var stack: Array = [main.world.group]
	print("   seen %d in %d, shade %d in %d" % [v.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME), v.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME), v.get_render_info(Viewport.RENDER_INFO_TYPE_SHADOW, Viewport.RENDER_INFO_PRIMITIVES_IN_FRAME), v.get_render_info(Viewport.RENDER_INFO_TYPE_SHADOW, Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME)])
	while not stack.is_empty():
		var n: Node = stack.pop_back(); stack.append_array(n.get_children())
		if not (n is MeshInstance3D or n is MultiMeshInstance3D) or not (n as Node3D).is_visible_in_tree(): continue
		var g := n as GeometryInstance3D; var mesh: Mesh = n.mesh if n is MeshInstance3D else (n.multimesh.mesh if n.multimesh != null else null); if mesh == null: continue
		var box: AABB = g.global_transform * (g.custom_aabb if g.custom_aabb.size != Vector3.ZERO else g.get_aabb()); var d := cam.global_position.distance_to(box.get_center()); var only := g.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		if g.visibility_range_end > 0.0 and d > g.visibility_range_end or d < g.visibility_range_begin: continue
		if not only and pl.any(func(q: Plane) -> bool: return q.distance_to(box.get_support(-q.normal)) > 0.0): continue
		if only and d > 90.0: continue
		var k := 0
		for s in mesh.get_surface_count(): k += (mesh.surface_get_array_index_len(s) if mesh is ArrayMesh and mesh.surface_get_array_index_len(s) > 0 else (mesh.surface_get_array_len(s) if mesh is ArrayMesh else mesh.get_faces().size())) / 3
		if n is MultiMeshInstance3D: k *= n.multimesh.visible_instance_count if n.multimesh.visible_instance_count >= 0 else n.multimesh.instance_count
		li.push_back([str(n.name).rstrip("0123456789") + (" (shade)" if only else ""), k])
	var by := {}
	for q: Array in li: var e: Array = by.get(q[0], [0, 0]); by[q[0]] = [e[0] + q[1], e[1] + 1]
	var ks: Array = by.keys(); ks.sort_custom(func(a: String, b: String) -> bool: return by[a][0] > by[b][0])
	for i in mini(26, ks.size()): print("   %8d in %3d  %s" % [by[ks[i]][0], by[ks[i]][1], ks[i]])

## the small drones and the men, one of each side by side in the air before the hill (cams: p1 the drones, p2 the men)
func _parade(ab: Airbase, S: Dictionary) -> void:
	var G: Node3D = main.world.group; var one := func(mesh: Mesh, men: bool, two: bool, t: Transform3D, c: Color) -> void:
		var w := RaidArt.Crowd.new(G, mesh, RaidArt.skin(men, two), 1); w.begin(); w.put(t, c); w.end()
	var d := RaidArt.Crowd.new(G, _quad(), RaidArt.disc_mat(S), 40, false); d.begin(); var x := -4.0; var yaw := Basis(Vector3.UP, 0.6) * Basis(Vector3.RIGHT, -0.25)
	for q: Array in [["dart", RaidArt.dart()], ["cross", RaidArt.cross()], ["hexa", RaidArt.hexa()]]:
		var t := Transform3D(yaw, Vector3(x, 40, -20)); one.call(q[1], false, false, t, Color(0, 0, 0, 1)); x += 3.6
		for h: Array in (RaidArt.hubs() if q[0] == "hexa" else RaidArt.HUB[q[0]]): d.put(t * Transform3D((Basis(Vector3.RIGHT, PI / 2) if int(h[2]) == 1 else Basis.IDENTITY).scaled(Vector3.ONE * float(h[1])), h[0]))
	d.end(); x = -4.0
	for c: Color in [Color(0, 0.6, 0, 1), Color(0, 0.8, 1, 1), Color(0, 2.4, 1, 1), Color(0, 0, 2, 1), Color(0, 0, 3, 0.5)]: one.call(RaidArt.man(), true, false, Transform3D(Basis(Vector3.UP, 0.5), Vector3(x, 60, -20)), c); x += 1.9
	one.call(RaidArt.canopy(), false, true, Transform3D(Basis.IDENTITY, Vector3(-4, 60, -20)), Color(0, 0, 0, 1))
func _quad() -> QuadMesh: var q := QuadMesh.new(); q.size = Vector2(2, 2); return q
## the four 비호 where they are at that second (--relief=<s from the fifth minute>, + after it; --turn=, --up=: where they look, --at=x,z;x,z;…: put there instead)
func _relief(c: Coast) -> void:
	var at := (args.get("at", "") as String).split(";", false); var rigs := c.relief()
	for i in rigs.size():
		var r := rigs[i]; c.dress(r, Color(0.022, 0.020, 0.016).lerp(Color(0.075, 0.072, 0.058), c.night.day), c.night.day); r.turn = float(args.get("turn", "0")); r.up = float(args.get("up", "14")); r.pod = r.up; r.radar = 40.0 + 70.0 * i; r.root.visible = true; r.dress("lamps", 1.0 - c.night.day)
		if i < at.size(): var v := at[i].split_floats(","); r.root.transform = BihoDrive.new(r, [[v[0], v[1] + 1.0], [v[0], v[1]]], c.lay).lie(1.0)
		else: BihoDrive.new(r, Rescue.WAYS[i], c.lay).step(float(Rescue.THERE[i]) - float(args.relief), 0.0)
		r.pose()

## the film played through as the game plays it (thirty steps a second), its picture kept at the seconds asked for
func _film(out: String) -> void:
	Store.ephemeral = true; Cloud.mute(); Store.save = Store.save0(); Store.fix_save(); main.set_process(false); main.set_physics_process(false)
	if args.has("touch"): main.look_mode = "touch"; main.is_touch = true; main.ui.is_touch = true; main.guns.look_mode = "touch"; main.apply_settings(); main._zoom_touch()
	var no := int(args.get("stage", "25")); main.command("start %d intro" % no); if args.has("gfx"): Store.settings.gfx = str(args.gfx); main.apply_settings()
	var want := Array((args.film as String).split_floats(",")); var worst := 0.0; var all := 0.0; var n := 0
	while main.state == "cutscene" and not want.is_empty():
		var q := Time.get_ticks_usec(); main._cut_step(1.0 / 30.0); main.cut.tick_fade(1.0 / 30.0); var ms := (Time.get_ticks_usec() - q) / 1000.0; var f = main.cut.final_film
		if f == null: continue
		if f.shot >= 0:
			worst = maxf(worst, ms); all += ms; n += 1
			if ms > 5.0: print("  %.2f s: %.1f ms" % [f.t, ms])
		else: await get_tree().process_frame
		if f.t < float(want[0]): continue
		if args.has("nogun"): var ab: Airbase = main.world.airbase; _hide(ab.posts.map(func(m: Mount) -> Node3D: return m.rig.root)); _hide([ab.crew.mi, ab.crew.stand, ab.crew.under, ab.crew.gunner.mi, ab.crew.gunner.stand])
		for i in 3: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var at: float = want.pop_front(); get_viewport().get_texture().get_image().save_png("%s/f%05.2f.png" % [out, at]); print("film %.2f s: draws %d tris %d" % [at, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
	print("the film's own work: %.2f ms a frame, %.1f at worst, over %d" % [all / maxf(1.0, n), worst, n]); get_tree().quit()
func _hide(list: Array) -> void:
	for m: Node3D in list: m.visible = false
