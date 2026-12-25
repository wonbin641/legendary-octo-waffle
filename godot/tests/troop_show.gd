extends "res://tests/vulcan_show.gd"
## The final chapter's soldiers (TrooperArt) to be looked at, in the Vulcan's yard. Not a test. A real window, as vulcan_show:
## xvfb-run -a -s "-screen 0 1600x1000x24" godot --rendering-driver vulkan --resolution 1600x1000 --path godot res://tests/troop_show.tscn -- --out=<dir> --row=rifle:ready,rifle:aim,…
## --row: who (TrooperArt.WEAR) and what he does, one beside the other: ready aim up down run walk kneel cover mag carry work lay hang sit rest climb0.5 back0.4 front2 (falling, so many s into it)
## --nogun: nothing in their hands is drawn  --gap=<m> between them  --yaw=<degrees they face>  --cam=x,y,z,x,y,z,mm  --name=<picture>  --fit: how far each hand is from what it holds, the eye from the sights
var men: Array = []

func _ready() -> void:
	for a: String in OS.get_cmdline_user_args():
		var k := a.trim_prefix("--").split("=", true, 1); args[k[0]] = k[1] if k.size() > 1 else "1"
	Gfx.fplus = RenderingServer.get_current_rendering_method() != "gl_compatibility"
	get_viewport().msaa_3d = Viewport.MSAA_4X; RenderingServer.directional_shadow_atlas_set_size(4096, true); if Gfx.fplus: RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_HIGH)
	cam = Camera3D.new(); cam.keep_aspect = Camera3D.KEEP_WIDTH; cam.near = 0.05; cam.far = 1200.0; cam.set_cull_mask_value(Gfx.STAND_IN, false); cam.set_cull_mask_value(MoonShadow.ENCODE, false); cam.set_cull_mask_value(AoView.LAYER, false); add_child(cam)
	_yard(); var row := (args.get("row", "airman:ready,airman:aim,airman:run") as String).split(","); var gap := float(args.get("gap", "1.4"))
	for i in row.size():
		var q := row[i].split(":"); var n := Node3D.new(); add_child(n); var r := TrooperArt.make(n, q[0]); r.rng.seed = 77 + i; r.pos = Vector3(((row.size() - 1) * 0.5 - i) * gap, 0, 0); r.yaw = deg_to_rad(float(args.get("yaw", "0"))); r.around(Color(0.60, 0.68, 0.74), Color(0.13, 0.28, 0.56), Color(0.26, 0.26, 0.25)); men.push_back([r, n, q[1] if q.size() > 1 else "ready"])
	for m: Array in men: _do(m[0], m[1], m[2])
	if args.has("nogun"):
		for m: Array in men: (m[0] as TrooperArt.Rig).wear((m[0] as TrooperArt.Rig).has.filter(func(x: String) -> bool: return not x in TrooperArt.GUNS))
	_shoot.call_deferred()

func _do(r: TrooperArt.Rig, n: Node3D, what: String) -> void:
	var end := r.pos; var dt := 1.0 / 60.0; var f := Basis(Vector3.UP, r.yaw).z; var v := 0.0; var T := 2.0; var die := ""
	match what:
		"aim": r.aims = true
		"up": r.aims = true; r.mark = end + f * 20.0 + Vector3(0, 12, 0)
		"down": r.aims = true; r.mark = end + f * 8.0 + Vector3(0, -2.5, 0)
		"run": v = 4.6
		"walk": v = 1.6
		"kneel": r.knee = true
		"cover": r.knee = true; r.aims = true
		"mag": T = 2.9
		"carry": r.act = "carry"; v = 1.8
		"work", "lay", "hang": r.act = what
		"sit": r.seat = 1.0
		"rest": r.seat = 1.0; r.seat_rest = true
	if what in ["aim", "cover"]: r.mark = end + f * 20.0 + Vector3(0, 1.5, 0)
	if what.begins_with("climb"): r.seat = float(what.trim_prefix("climb")); r.spot = Vector3(0, 0, -2.2)
	if what.begins_with("back") or what.begins_with("front"): die = what
	r.pos = end - f * v * T; r.last = r.pos; r._afresh()
	for i in int(T * 60.0):
		r.pos += f * v * dt; n.transform = Transform3D(Basis(Vector3.UP, r.yaw), r.pos)
		if what == "mag" and i == 100: r.reload()
		r.go(dt, Transform3D(Basis.IDENTITY, r.pos + Vector3(0, 1, 5)), 5.0)
	if die != "":
		r.way = -1.0 if die.begins_with("back") else 1.0; r.hit(r.pos + Vector3(0.05, 1.3, 0), f * r.way, false, 40.0, null)
		for i in int(float(die.trim_prefix("back").trim_prefix("front")) * 60.0): r.fall(dt)
	n.transform = Transform3D(Basis(Vector3.UP, r.yaw), r.pos)
	if args.has("fit"): _fit(r, what)

## the fists' bars from where they ought to be, his right eye from the line of the sights
func _fit(r: TrooperArt.Rig, what: String) -> void:
	var M := r.man; var A := r.G[TrooperArt.GUN] * M.R0; var g := r.P[TrooperArt.GUN]; var s := "%-10s" % what
	for i in 2:
		var h := TrooperArt.HANDL if i == 0 else TrooperArt.HANDR; var bar: Vector3 = r.P[h] + r.G[h] * (M.bar[i] - M.J[h]); s += " hand%s %4.1f cm" % ["LR"[i], bar.distance_to(g + A * (M.hold if i == 0 else Vector3.ZERO)) * 100.0]
		var el := TrooperArt.FAL if i == 0 else TrooperArt.FAR; s += " wrist bent %3.0f" % rad_to_deg((r.G[el].transposed() * r.G[h]).get_rotation_quaternion().get_angle())
	var eye := r.P[TrooperArt.HEAD] + r.G[TrooperArt.HEAD] * (M.eye + Vector3(-0.032, 0, 0) - M.J[TrooperArt.HEAD]); var q := A.transposed() * (eye - g)
	s += "  eye in the rifle's frame (left, up, ahead) %5.1f %5.1f %5.1f cm  hips %.2f  head top %.2f  lowest knee %.2f" % [q.x * 100, q.y * 100, q.z * 100, r.P[TrooperArt.HIPS].y, eye.y + 0.12, minf(r.P[TrooperArt.SHL].y, r.P[TrooperArt.SHR].y)]
	print(s)

func _shoot() -> void:
	var out: String = args.get("out", "."); DirAccess.make_dir_recursive_absolute(out); if args.has("lod"): get_viewport().mesh_lod_threshold = float(args.lod)
	var w := men.size() * float(args.get("gap", "1.4")); var q := Array((args.cam as String).split_floats(",")) if args.has("cam") else [0.0, 1.35, w * 1.25 + 1.2, 0.0, 0.92, 0.0, 34.0]
	_look(q, Vector3.ZERO)
	for j in 4: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	if not args.has("fitonly"): var f := "%s/%s.png" % [out, args.get("name", "row")]; get_viewport().get_texture().get_image().save_png(f); print("saved ", f)
	get_tree().quit()
