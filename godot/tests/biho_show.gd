extends "res://tests/vulcan_show.gd"
## The final chapter's 비호 복합 (BihoArt) to be looked at, in the Vulcan's yard. Not a test (run.tscn -- --only=biho has those). A real
## window, as vulcan_show:
## xvfb-run -a -s "-screen 0 1600x1000x24" godot --rendering-driver vulkan --resolution 1600x1000 --path godot res://tests/biho_show.tscn -- --out=<dir> --cams=q1,left
## (--rendering-driver opengl3 for the web's renderer). --pose=turn:40,up:30,pod:20,radar:60,look:-20,rollL:1.2,rollR:1.2,kick:0.05/0,sag0:0.04 (sag0 .. sag11), sway:6/2
## --cam=x,y,z,x,y,z,mm (its own frame: +z the way it drives, +x its left, y up) --number=0..3 --film=<pictures> --from --to --step (its film, below)
## --show=normal|shade|wear|dirt|paint|random (that alone) --sun=x,y,z --time --holes --lod=<px>, --dust --worn --wet --lamps --eased as the shader names them
## --studio: not in the yard but before a plain light wall, lit from high up at the side one sees, as in the owner's pictures (--cams=s1..s7 stand where those were taken from);
## --soft=<n>: each picture n times with the lamp a little elsewhere (<name>_00.png ..), to be laid over one another: the soft shadow of a large lamp, without the grain the engine's own has

const VIEWS := {
	"left": [60.0, 1.95, 0.0, 0.0, 1.95, 0.0, 280], "right": [-60.0, 1.95, 0.0, 0.0, 1.95, 0.0, 280], "top": [0.0, 60.0, 0.0, 0.0, 0.0, 0.0, 270], "front": [0.0, 1.7, 26.0, 0.0, 2.0, 0.0, 175], "rear": [0.0, 2.2, -26.0, 0.0, 2.0, 0.0, 175],
	"q1": [6.4, 2.6, 8.6, 0.0, 1.75, 0.0, 40], "q2": [-6.4, 2.4, 8.6, 0.0, 1.75, 0.0, 40], "q3": [6.4, 2.8, -8.6, 0.0, 1.75, 0.0, 40], "q4": [-6.4, 2.8, -8.6, 0.0, 1.75, 0.0, 40], "high": [6.8, 6.6, 7.4, 0.0, 1.5, 0.0, 42],
	"nose": [3.6, 2.4, 7.0, 0.2, 1.3, 2.0, 44], "noseR": [-3.6, 2.2, 7.0, -0.2, 1.3, 2.0, 44], "deck": [2.8, 4.6, 4.6, 0.0, 1.9, 1.0, 42], "deckr": [2.6, 4.8, -5.6, 0.0, 1.9, -2.2, 42], "tail": [-1.8, 2.0, -7.4, 0.0, 1.3, -3.2, 42], "tailL": [2.8, 2.2, -7.0, 0.2, 1.3, -3.2, 42],
	"run": [5.2, 1.0, 3.6, 1.4, 0.7, 1.2, 42], "runr": [5.2, 1.0, -3.8, 1.4, 0.7, -1.4, 42], "tower": [4.6, 4.2, 4.4, 0.0, 2.6, -0.6, 46], "towerr": [-4.4, 4.0, -5.2, 0.0, 2.7, -1.0, 46], "mast": [3.4, 4.0, 1.6, 0.0, 3.5, -2.2, 60], "man": [3.6, 1.7, 5.2, 0.0, 1.6, 0.6, 26], "far": [22.0, 9.0, 34.0, 0.0, 1.8, 0.0, 60],
	"s1": [14.6, 3.5, 17.6, 0.0, 2.2, 0.0, 86], "s2": [-14.6, 3.5, 17.6, 0.0, 2.2, 0.0, 86], "s3": [11.4, 5.4, -16.4, 0.0, 2.15, 0.0, 78], "s4": [60.0, 2.2, 0.0, 0.0, 2.2, 0.0, 250], "s5": [-60.0, 2.2, 0.0, 0.0, 2.2, 0.0, 250], "s6": [-11.4, 5.4, -16.4, 0.0, 2.15, 0.0, 78], "s7": [9.4, 9.6, 14.2, 0.0, 1.7, 0.0, 80]}
const WALL := 0.86      # how light the plain wall is
const FLOOR := "shader_type spatial; render_mode ambient_light_disabled, specular_disabled, fog_disabled;
uniform float wall; void fragment() { ALBEDO = vec3(wall * 0.52); EMISSION = vec3(wall * 0.48); }
void light() { if (SPECULAR_AMOUNT > 0.0) DIFFUSE_LIGHT += vec3(ATTENUATION); }"      # (only the shadow of the one lamp is to be seen on it: elsewhere it is the wall)
var gun: BihoArt.Rig; var sun: DirectionalLight3D

func _ready() -> void:
	for a: String in OS.get_cmdline_user_args():
		var k := a.trim_prefix("--").split("=", true, 1); args[k[0]] = k[1] if k.size() > 1 else "1"
	Gfx.fplus = RenderingServer.get_current_rendering_method() != "gl_compatibility"
	get_viewport().msaa_3d = Viewport.MSAA_4X; RenderingServer.directional_shadow_atlas_set_size(4096, true); if Gfx.fplus: RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_HIGH)   # (as the game's best)
	cam = Camera3D.new(); cam.keep_aspect = Camera3D.KEEP_WIDTH; cam.near = 0.05; cam.far = 1200.0; cam.set_cull_mask_value(Gfx.STAND_IN, false); cam.set_cull_mask_value(MoonShadow.ENCODE, false); cam.set_cull_mask_value(AoView.LAYER, false); add_child(cam)
	_yard(); sun = get_children().filter(func(n: Node) -> bool: return n is DirectionalLight3D and (n as DirectionalLight3D).light_specular > 0.0)[0]
	var held := [RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_BUFFER_MEM_USED)]; var t0 := Time.get_ticks_usec()
	gun = BihoArt.make(self, Transform3D.IDENTITY, int(args.get("number", "0")))
	if Gfx.fplus: gun.near(BihoArt.NEAR[2])      # (as at 최고)
	if args.has("time"): print("made in %.0f ms; its pictures hold %.0f MB, its meshes %.0f MB" % [(Time.get_ticks_usec() - t0) / 1000.0, (RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) - held[0]) / 1048576.0, (RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_BUFFER_MEM_USED) - held[1]) / 1048576.0])
	if args.has("studio"): gun.around(Color(0.70, 0.70, 0.69), Color(1.25, 1.25, 1.24), Color(0.42, 0.42, 0.41))
	else: gun.around(Color(0.60, 0.68, 0.74), Color(0.13, 0.28, 0.56), Color(0.24, 0.23, 0.20))
	gun.pose(); _go.call_deferred(Vector3.ZERO)

func _yard() -> void:
	super._yard(); if not args.has("studio"): return
	var by := get_children(); var env: Environment = (by.filter(func(n: Node) -> bool: return n is WorldEnvironment)[0] as WorldEnvironment).environment; env.background_color = Color(WALL, WALL, WALL).linear_to_srgb(); env.ambient_light_color = Color(0.72, 0.72, 0.71)
	for l: DirectionalLight3D in by.filter(func(n: Node) -> bool: return n is DirectionalLight3D): l.light_color = Color(0.22, 0.22, 0.215) if l.light_specular <= 0.0 else Color(1.0, 0.985, 0.96); if l.light_specular > 0.0: l.light_angular_distance = 0.0 if args.has("soft") else 2.0; l.light_energy = 2.0; l.shadow_normal_bias = 1.6; RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_ULTRA)
	var seen := by.filter(func(n: Node) -> bool: return n is MeshInstance3D); seen[0].hide(); var m := ShaderMaterial.new(); m.shader = Shader.new(); m.shader.code = FLOOR; m.set_shader_parameter("wall", WALL); seen[1].material_override = m

func _pose(s: String) -> void:
	for kv: String in s.split(",", false):
		var q := kv.split(":"); var v := q[1].split_floats("/")
		if q[0].begins_with("sag"): gun.sag[int(q[0].substr(3))] = v[0]
		elif q[0] == "rollL": gun.roll.x = v[0]
		elif q[0] == "rollR": gun.roll.y = v[0]
		elif q[0] in ["kick", "sway"]: gun.set(q[0], Vector2(v[0], v[1] if v.size() > 1 else v[0]))
		else: gun.set(q[0], v[0])
	gun.pose()

func _see(c: Array) -> void:   # (an eye and what it looks at, given in its own frame)
	var d := Vector3(c[0], c[1], c[2]).distance_to(Vector3(c[3], c[4], c[5])); sun.directional_shadow_max_distance = maxf(24.0, d * 1.4)
	var t := gun.root.transform; cam.fov = rad_to_deg(2.0 * atan(18.0 / float(c[6]))); var e := t * Vector3(c[0], c[1], c[2]); var o := t * Vector3(c[3], c[4], c[5])
	cam.look_at_from_position(e, o, Vector3.UP if absf((o - e).normalized().y) < 0.99 else t.basis.x)
	if args.has("studio") and not args.has("sun"): _lamp(e - o, Vector2.ZERO)
## the studio's lamp: high at the side of it one sees (off: so far from there, a part of its height)
func _lamp(to: Vector3, off: Vector2) -> void:
	var h := (to * Vector3(1, 0, 1)).normalized(); h = Vector3(signf(to.x), 0, 0) if absf(h.x) > 0.3 else (Vector3.BACK if h.length() < 0.1 else h); sun.look_at_from_position(h + Vector3(0, 1.7, 0) + h.cross(Vector3.UP) * (off.x * 2.0 + 0.10) + (Vector3.UP - h * 1.7).normalized() * off.y * 2.0, Vector3.ZERO, Vector3.UP)

func _go(_at: Vector3) -> void:
	var out: String = args.get("out", "."); DirAccess.make_dir_recursive_absolute(out)
	if args.has("lod"): get_viewport().mesh_lod_threshold = float(args.lod)
	if args.has("pose"): _pose(args.pose)
	if args.has("holes"): var hm := ShaderMaterial.new(); hm.shader = Shader.new(); hm.shader.code = (HOLES % 64).replace("bones[144]", "bones[132]"); gun.mi.material_override = hm; gun.smat = hm; gun.pose(); gun.under.visible = false; get_viewport().msaa_3d = Viewport.MSAA_DISABLED
	for k: String in ["dust", "worn", "wet", "lamps", "eased"]:
		if args.has(k): gun.dress(k, float(args[k]))
	if args.has("show"):      # (one of the things its picture is made of, alone: --show=normal, shade, wear, dirt, paint, random)
		var what: String = {"normal": "normalize(way) * 0.5 + 0.5", "shade": "vec3(shade)", "wear": "vec3(wear)", "dirt": "vec3(dirt)", "paint": "base", "random": "vec3(COLOR.a)"}[args.show]
		for m: ShaderMaterial in [gun.mat, gun.bmat]: var sh := Shader.new(); sh.code = m.shader.code.replace("EMISSION = albedo_of(emis); HAZE", "ALBEDO = vec3(0.0); METALLIC = 0.0; SPECULAR = 0.0; occ = 0.0; EMISSION = albedo_of(%s);" % what); m.shader = sh
	if args.has("film"): await _film(out, Vector3.ZERO); get_tree().quit(); return
	var list: Array = []
	if args.has("cam"): list.push_back(["cam", Array((args.cam as String).split_floats(","))])
	for n: String in (args.get("cams", "" if args.has("cam") else "q1") as String).split(",", false): list.push_back([n, VIEWS[n]])
	for c: Array in list:
		_see(c[1])
		for i in 3: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		if args.has("time"): _time(c[0])
		if args.has("soft"):      # (places spread evenly over the lamp's disc)
			var n := int(args.soft); var p: Array = c[1]
			for i in n: _lamp(Vector3(p[0] - p[3], 0, p[2] - p[5]), Vector2.from_angle(i * 2.39996) * sqrt((i + 0.5) / n) * 0.09); await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/%s_%02d.png" % [out, c[0], i])
			print("saved ", c[0], " ", n, " times"); continue
		var f := "%s/%s.png" % [out, c[0]]; get_viewport().get_texture().get_image().save_png(f); print("saved ", f)
	get_tree().quit()

# ---------------- its film: sixteen seconds of it, in so many pictures ----------------
## stood on the apron while its radar goes round and its turret and guns look about, seen from all round; then (from further back) it drives past you
func _film(out: String, _at: Vector3) -> void:
	var n := int(args.film); var i := int(args.get("from", "0")); var st := int(args.get("step", "1")); var end := int(args.get("to", str(n)))
	while i < mini(n, end):
		var t := 16.0 * float(i) / n; act(gun, t); var e: Vector3; var o: Vector3; var mm := 34.0
		if t < 9.0: var a := deg_to_rad(38.0 + 236.0 * smoothstep(-1.5, 10.0, t)); var r := 12.6 - 2.0 * smoothstep(2.0, 6.0, t); e = Vector3(sin(a) * r, 2.0 + 1.9 * smoothstep(2.0, 6.5, t), cos(a) * r); o = Vector3(0, 1.75, -0.2)
		else: var z := gun.root.position.z; e = Vector3(7.2, 1.45 + 0.35 * smoothstep(9.0, 16.0, t), 1.6); o = Vector3(0, 1.7, z + 0.3); mm = lerpf(40.0, 27.0, smoothstep(10.0, 13.2, t)) + 9.0 * smoothstep(14.2, 16.0, t)
		cam.fov = rad_to_deg(2.0 * atan(18.0 / mm)); cam.look_at_from_position(e, o, Vector3.UP); sun.directional_shadow_max_distance = 48.0
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/f%04d.png" % [out, i]); i += st
	print("filmed")

static func act(p: BihoArt.Rig, t: float) -> void:
	var to := func(a: float, b: float, u: float, v: float) -> float: return lerpf(u, v, smoothstep(a, b, t))
	# the radar gets up its speed; the turret looks to its left and up, to its right, and ahead again; and once under way after something that flies past
	var w := maxf(0.0, t - 0.8); p.radar = fposmod(84.0 * minf(w, 2.0) * minf(w, 2.0) * 0.5 + 168.0 * maxf(0.0, w - 2.0), 360.0)
	p.turn = to.call(1.6, 3.4, 0.0, 58.0) + to.call(4.6, 7.0, 0.0, -96.0) + to.call(7.6, 9.2, 0.0, 38.0) + to.call(10.4, 14.5, 0.0, 74.0)
	p.up = to.call(2.4, 4.2, 0.0, 41.0) + to.call(4.8, 6.4, 0.0, -30.0) + to.call(7.4, 9.0, 0.0, -6.0) + to.call(10.4, 13.0, 0.0, 19.0); p.pod = to.call(2.6, 4.5, 0.0, 33.0) + to.call(5.0, 6.7, 0.0, -23.0) + to.call(7.6, 9.3, 0.0, -5.0) + to.call(10.6, 13.3, 0.0, 18.0)
	p.look = 34.0 * sin(t * 0.9) * (1.0 - smoothstep(9.0, 10.0, t))
	# it gets under way at 9.6 s: leans back as it does, its aerials after it
	var g := maxf(0.0, t - 9.6); var v := minf(6.4, 1.7 * g); var z := (-13.5 if t >= 9.0 else 0.0) + 0.85 * minf(g, 3.76) * minf(g, 3.76) + 6.4 * maxf(0.0, g - 3.76); var back: float = to.call(9.6, 10.2, 0.0, 1.0) * (1.0 - smoothstep(13.0, 13.8, t))
	p.root.transform = Transform3D(Basis(Vector3.RIGHT, -0.018 * back + 0.0016 * sin(t * 9.0) * v / 6.4), Vector3(0, 0, z)); p.roll = Vector2.ONE * z; p.sway = Vector2.ONE * (BihoArt.LEAN + 6.0 * back) + Vector2(sin(t * 7.1), sin(t * 6.3 + 2.0)) * (0.25 + 0.2 * v)
	for i in 12: p.sag[i] = 0.007 * sin(z * 2.3 + i * 1.9) * v / 6.4 - 0.018 * back * p._p[BihoArt.WHEEL + i].z * -1.0
	p.pose()

func _time(n: String) -> void:
	var ms := {true: [], false: []}; var tris := {}; var calls := {}
	for turn in 3:
		for on: bool in [true, false]:
			gun.root.visible = on; RenderingServer.force_draw()
			for i in 3: var t0 := Time.get_ticks_usec(); RenderingServer.force_draw(); ms[on].push_back((Time.get_ticks_usec() - t0) / 1000.0)
			tris[on] = RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME); calls[on] = RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	gun.root.visible = true; for on: bool in [true, false]: ms[on].sort()
	var t0 := Time.get_ticks_usec(); for i in 200: gun.turn += 0.1; gun.pose()
	var t1 := Time.get_ticks_usec(); for i in 200: gun.roll += Vector2.ONE * 0.05; gun.pose()
	print("%s: with it %.0f ms a frame, %d triangles, %d calls; without it %.0f ms, %d, %d; posing it %.3f ms standing, %.3f ms driving" % [n, ms[true][4], tris[true], calls[true], ms[false][4], tris[false], calls[false], (t1 - t0) / 200000.0, (Time.get_ticks_usec() - t1) / 200000.0])
