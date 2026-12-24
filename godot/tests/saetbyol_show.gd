extends "res://tests/vulcan_show.gd"
## The final chapter's two drones (SaetbyolArt) to be looked at, in the Vulcan's yard: on the ground, or in the air (--air). Not a test
## (run.tscn -- --only=saetbyol has those). A real window, as vulcan_show:
## xvfb-run -a -s "-screen 0 1600x1000x24" godot --rendering-driver vulkan --resolution 1600x1000 --path godot res://tests/saetbyol_show.tscn -- --kind=4 --out=<dir> --cams=q1,side
## --kind=4 or 9 (--rendering-driver opengl3 for the web's renderer). --pose=flap:20,gear:0.5,ail:12,pan:40,tilt:30,spin:30,blur:1,power:1,flex:0.4,gone:3 (three missiles away)
## --cam=x,y,z,x,y,z,mm (its own frame: +z its nose, +x its left, y up; several with ; between them) --air (level, 60 m up, its wheels folded away) --film=<pictures> --from --to --step (its film, below)
## --hear (with --film and Godot's own --write-movie <dir>/x.png --fixed-fps 60, in as small a window as you like): the film's sound, out of the game's mixer (x.wav)
## --sun=x,y,z --time --holes --lod=<px>, --dust --worn --wet --lamps --eased as the shader names them

const VIEWS4 := {
	"side": [80.0, 0.7, -0.4, 0.0, 0.7, -0.4, 185], "sideR": [-80.0, 0.7, -0.4, 0.0, 0.7, -0.4, 185], "top": [0.0, 80.0, -0.6, 0.0, 0.0, -0.5, 79], "bottom": [0.0, -80.0, -0.4, 0.0, 0.0, -0.5, 79], "front": [0.0, 0.8, 80.0, 0.0, 0.7, 0.0, 79], "rear": [0.0, 1.8, -80.0, 0.0, 0.8, 0.0, 79],
	"q1": [15.0, 3.4, 18.5, 0.6, 0.3, 0.2, 33], "q2": [-15.0, 1.2, 17.0, -0.6, 0.4, 0.2, 33], "q3": [15.0, 6.5, -19.0, 0.4, 0.4, -0.8, 34], "q4": [-13.0, 4.0, -18.0, -0.5, 0.5, -0.8, 34], "low": [10.0, -9.5, 13.0, 0.4, 0.0, -0.2, 32], "lowR": [-9.0, -8.0, -15.0, 0.0, 0.2, -0.8, 34],
	"nose": [5.6, 1.6, 10.2, 0.2, 0.2, 3.6, 40], "noseR": [-5.2, 0.6, 10.0, 0.0, 0.1, 3.8, 40], "intake": [2.6, 2.9, 3.0, 0.0, 1.5, -0.6, 44], "duct": [0.35, 1.85, 2.2, 0.0, 1.55, -0.6, 62], "nozzle": [2.4, 2.0, -9.6, 0.0, 1.25, -5.8, 48], "pipe": [0.5, 1.6, -7.6, 0.0, 1.3, -5.4, 58],
	"gear": [5.4, -0.9, 3.0, 1.7, -0.9, -0.9, 42], "pod": [3.6, -1.6, 1.6, 1.9, -0.6, -0.9, 50], "ngear": [2.5, -1.3, 6.6, 0.0, -0.8, 3.9, 46], "belly": [2.4, -3.4, -5.2, 0.0, -0.5, -2.8, 40], "tail": [6.6, 3.0, -10.6, 0.2, 1.4, -5.6, 42], "back": [2.6, 4.6, -6.0, 0.0, 1.6, -2.4, 42],
	"wing": [6.4, 4.6, -5.4, 5.4, 0.2, -1.2, 40], "tip": [16.3, 2.6, 4.4, 14.9, 0.4, -0.6, 44], "mark": [6.0, 0.7, 1.6, 0.6, 0.35, 1.1, 40], "skin": [2.6, 0.9, -3.4, 0.7, 0.75, -2.9, 48], "body": [7.6, 1.0, 0.2, 0.6, 0.5, -0.4, 36]}
const VIEWS9 := {
	"side": [60.0, 0.3, -0.1, 0.0, 0.3, -0.1, 178], "sideR": [-60.0, 0.3, -0.1, 0.0, 0.3, -0.1, 178], "top": [0.0, 60.0, -0.2, 0.0, 0.0, -0.1, 97], "bottom": [0.0, -60.0, 0.0, 0.0, 0.0, -0.1, 97], "front": [0.0, 0.5, 60.0, 0.0, 0.3, 0.0, 97], "rear": [0.0, 1.4, -60.0, 0.0, 0.4, 0.0, 97],
	"q1": [11.0, 2.4, 13.6, 0.4, 0.0, 0.2, 34], "q2": [-11.0, 0.8, 12.6, -0.4, 0.0, 0.2, 34], "q3": [11.0, 4.6, -14.0, 0.3, 0.1, -0.4, 34], "q4": [-9.6, 3.0, -13.4, -0.4, 0.2, -0.4, 34], "low": [7.4, -7.0, 9.6, 0.3, -0.1, 0.0, 32], "lowR": [-6.6, -5.6, -11.0, 0.0, 0.0, -0.4, 34],
	"nose": [4.2, 0.9, 8.4, 0.1, -0.1, 3.0, 42], "noseR": [-3.8, 0.1, 8.2, 0.0, -0.2, 3.2, 42], "cam": [1.3, -0.9, 5.4, 0.0, -0.45, 3.9, 50], "intake": [1.9, 2.0, -0.4, 0.0, 0.65, -2.7, 46], "nacelle": [2.8, 1.8, -4.4, 0.0, 0.5, -3.6, 46], "prop": [3.0, 1.2, -8.0, 0.0, 0.25, -4.9, 46],
	"gear": [4.4, -0.9, 2.2, 1.2, -0.9, -1.2, 42], "bay": [1.4, -2.0, -0.2, 0.3, -0.3, -1.6, 50], "ngear": [2.2, -1.2, 4.8, 0.0, -0.8, 2.5, 48], "arms": [5.6, -1.4, 3.8, 2.1, -0.5, -0.1, 44], "belly": [2.0, -3.0, -3.4, 0.0, -0.2, -1.6, 40], "tail": [5.4, 2.2, -9.4, 0.3, 0.5, -4.4, 42],
	"back": [2.2, 3.4, 4.4, 0.0, 0.5, 0.6, 42], "wing": [5.0, 3.4, -3.8, 4.4, 0.2, -0.6, 42], "tip": [9.6, 2.0, 3.0, 8.6, 0.3, -0.2, 44], "mark": [4.6, 0.6, 2.4, 0.4, 0.1, 2.2, 40], "skin": [1.9, 0.6, -0.6, 0.5, 0.2, -1.4, 48], "body": [6.0, 0.9, 0.4, 0.4, 0.1, 0.0, 36]}
var kind := SaetbyolArt.S4; var plane: SaetbyolArt.Rig; var sun: DirectionalLight3D

func _ready() -> void:
	for a: String in OS.get_cmdline_user_args():
		var k := a.trim_prefix("--").split("=", true, 1); args[k[0]] = k[1] if k.size() > 1 else "1"
	kind = SaetbyolArt.S9 if args.get("kind", "4") == "9" else SaetbyolArt.S4; Gfx.fplus = RenderingServer.get_current_rendering_method() != "gl_compatibility"
	get_viewport().msaa_3d = Viewport.MSAA_4X; RenderingServer.directional_shadow_atlas_set_size(4096, true); if Gfx.fplus: RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_HIGH)   # (as the game's best)
	cam = Camera3D.new(); cam.keep_aspect = Camera3D.KEEP_WIDTH; cam.near = 0.05; cam.far = 1200.0; cam.set_cull_mask_value(Gfx.STAND_IN, false); cam.set_cull_mask_value(MoonShadow.ENCODE, false); cam.set_cull_mask_value(AoView.LAYER, false); add_child(cam)
	_yard(); sun = get_children().filter(func(n: Node) -> bool: return n is DirectionalLight3D and (n as DirectionalLight3D).light_specular > 0.0)[0]
	var held := [RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_BUFFER_MEM_USED)]; var t0 := Time.get_ticks_usec(); var air := args.has("air")
	plane = SaetbyolArt.make(self, kind, Transform3D(Basis.IDENTITY, Vector3(0, 60, 0)) if air else SaetbyolArt.stand(kind))
	if args.has("time"): print("made in %.0f ms; its pictures hold %.0f MB, its meshes %.0f MB" % [(Time.get_ticks_usec() - t0) / 1000.0, (RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) - held[0]) / 1048576.0, (RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_BUFFER_MEM_USED) - held[1]) / 1048576.0])
	plane.around(Color(0.60, 0.68, 0.74), Color(0.13, 0.28, 0.56), Color(0.20, 0.215, 0.22) if air else Color(0.26, 0.26, 0.25))   # (up there the haze below it is as much of what it sees as the ground)
	if air: plane.gear = 0.0; plane.flex = SaetbyolArt.Rig.REST[kind]; plane.blur = 1.0; plane.power = 0.8
	plane.pose(); _go.call_deferred(Vector3.ZERO)

func _pose(s: String) -> void:
	for kv: String in s.split(",", false):
		var q := kv.split(":")
		if q[0] == "gone": for i in int(q[1]): plane.gone[i] = true
		else: plane.set(q[0], float(q[1]))
	plane.pose()

func _see(c: Array) -> void:   # (an eye and what it looks at, given in the plane's own frame)
	var d := Vector3(c[0], c[1], c[2]).distance_to(Vector3(c[3], c[4], c[5])); sun.directional_shadow_max_distance = maxf(60.0, d * 1.5)
	var t := plane.root.transform; cam.fov = rad_to_deg(2.0 * atan(18.0 / float(c[6]))); var e := t * Vector3(c[0], c[1], c[2]); var o := t * Vector3(c[3], c[4], c[5])
	cam.look_at_from_position(e, o, Vector3.UP if absf((o - e).normalized().y) < 0.99 else t.basis.z)

func _go(_at: Vector3) -> void:
	var out: String = args.get("out", "."); DirAccess.make_dir_recursive_absolute(out); var views: Dictionary = VIEWS9 if kind == SaetbyolArt.S9 else VIEWS4
	if args.has("lod"): get_viewport().mesh_lod_threshold = float(args.lod)
	if args.has("pose"): _pose(args.pose)
	if args.has("holes"): var hm := ShaderMaterial.new(); hm.shader = Shader.new(); hm.shader.code = (HOLES % 64).replace("uniform vec4 bones[144];", SaetbyolArt.BONES_GLSL); plane.mi.material_override = hm; plane.smat = hm; plane.whirl.queue_free(); plane.pose(); get_viewport().msaa_3d = Viewport.MSAA_DISABLED
	for k: String in ["dust", "worn", "wet", "lamps", "eased"]:
		if args.has(k): plane.mat.set_shader_parameter(k, float(args[k]))
	if args.has("film"): await _film(out, Vector3.ZERO); get_tree().quit(); return
	var list: Array = []
	if args.has("cam"): var qs := (args.cam as String).split(";", false); for i in qs.size(): list.push_back(["cam" + (str(i) if qs.size() > 1 else ""), Array(qs[i].split_floats(","))])
	for n: String in (args.get("cams", "" if args.has("cam") else "q1") as String).split(",", false): list.push_back([n, views[n]])
	for c: Array in list:
		_see(c[1])
		for i in 3: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		if args.has("time"): _time(c[0])
		var f := "%s/%s.png" % [out, c[0]]; get_viewport().get_texture().get_image().save_png(f); print("saved ", f)
	get_tree().quit()

## how long a frame takes with it and without it, turn about (the middle of nine frames each)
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

## its film, 24 pictures a second. The first (--film=588, 24.5 s): walked round on the ground, its engine turning; its wheels folding away in the air, seen
## from below; then it goes over whoever stands on the ground, at 160 m/s and 130 m up (and is heard: --hear). The second (--film=504, 21 s): walked round while
## its propeller starts; its wheels folding away; its eight missiles let go one after another. With --film=768 (32 s, (다음 버전)) it goes over too, at 78 m/s and 70 m up
const UP := [8.0, 7.5]; const OVER := [13.5, 21.0]; const PASS := [[6.5, 160.0, 130.0, 52.0], [6.0, 78.0, 70.0, 46.0]]; const GO := 11.0; const GAP := 0.8   # (PASS: when it is overhead, how fast, how high, the lens)
var rounds: Array[SaetbyolArt.Round] = []; var voice: JetVoice; var part := -1
func _film(out: String, _at: Vector3) -> void:
	var n := int(args.film); var i := int(args.get("from", "0")); var st := int(args.get("step", "1")); var end := int(args.get("to", str(n)))
	var sky := get_children().filter(func(q: Node) -> bool: return q is MeshInstance3D and (q as MeshInstance3D).mesh is SphereMesh)[0] as Node3D; sky.scale = Vector3.ONE * 4.0; cam.far = 2200.0
	for q in get_children(): if q is MeshInstance3D and (q as MeshInstance3D).mesh is PlaneMesh: ((q as MeshInstance3D).mesh as PlaneMesh).size = Vector2.ONE * 3700.0   # (the ground out to the hills)
	if kind == SaetbyolArt.S9: for q in SaetbyolArt.ROUNDS: var r := SaetbyolArt.missile(self); SaetbyolArt.surround(r.mat, Color(0.60, 0.68, 0.74), Color(0.13, 0.28, 0.56), Color(0.20, 0.215, 0.22)); r.root.visible = false; rounds.push_back(r)
	if args.has("hear"):
		plane.root.visible = false
		for f in roundi(n * 2.5): shoot(f / 60.0); listen(f / 60.0, 1.0 / 60.0); await get_tree().process_frame
		print("heard"); return
	while i < mini(n, end):
		shoot(i / 24.0); await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/f%04d.png" % [out, i]); i += st
	print("filmed")

## everything as it is at t (each picture is worked out from t alone, so a film can be made in pieces at the same time)
func shoot(t: float) -> void:
	var p := plane; var there := func(a: float, b: float, c: float, d: float) -> float: return smoothstep(a, b, t) * (1.0 - smoothstep(c, d, t))
	var up: float = UP[kind]; var e: Vector3; var o: Vector3; var mm := 32.0; var f := SaetbyolArt.stand(kind); var wave := func(a: float, b: float) -> float: return sin(TAU * (t - a) / 1.7) * there.call(a, a + 0.2, b - 0.3, b)
	p.ail = 16.0 * wave.call(1.0, 3.6); p.pitch = 15.0 * wave.call(2.2, 4.8); p.yaw = 12.0 * wave.call(3.4, 6.0); p.flap = 24.0 * there.call(3.2, 4.6, 5.8, 7.0); p.steer = 25.0 * wave.call(4.0, 6.6)
	p.gear = 1.0; p.flex = 0.0; p.roll = 0.0; sun.directional_shadow_max_distance = 80.0
	if kind == SaetbyolArt.S4:
		p.spoil = 40.0 * there.call(4.6, 5.4, 6.2, 7.0); p.spin = t * 2300.0; p.blur = 1.0; p.power = 0.22 + 0.68 * smoothstep(5.6, 7.8, t)
	else:
		var run := clampf(t - 0.5, 0.0, 2.8); p.spin = 40.0 + 300.0 * run * run * 0.5 * (1.0 + run) + maxf(0.0, t - 3.3) * 2700.0; p.blur = smoothstep(2.2, 3.5, t); p.pan = 70.0 * sin(t * 0.8); p.tilt = 22.0 + 18.0 * sin(t * 1.1)
	if t < up:   # on the ground, walked round
		var big := kind == SaetbyolArt.S4; var a := deg_to_rad(28.0 + 195.0 * smoothstep(-1.2, up + 1.2, t)); var r := (24.0 if big else 17.5) - 2.0 * sin(t * PI / up)
		e = Vector3(sin(a) * r, 2.6 + 3.2 * smoothstep(2.5, up, t), -0.4 + cos(a) * r); o = Vector3(0.0, 1.6 if big else 1.5, -0.4); mm = 33.0
	else:        # in the air: it is held where it is, and the eye goes round it
		var k := (t - up) / (float(OVER[kind]) - up); p.flex = SaetbyolArt.Rig.REST[kind]; p.gear = 1.0 - smoothstep(up + 0.6, up + 3.2, t); p.power = 0.85
		f = Transform3D(Basis(Vector3.FORWARD, 0.09 * sin((t - up) * 0.8)) * Basis(Vector3.RIGHT, -0.03), Vector3(0, 60, 0)); p.ail = 5.0 * cos((t - up) * 0.8); p.roll = (t - up) * 400.0
		if kind == SaetbyolArt.S4: e = f * Vector3(lerpf(12.0, 17.0, k), lerpf(-9.0, -3.5, k), lerpf(20.0, -15.0, k)); o = f * Vector3(0.0, 0.3, lerpf(0.8, -1.4, k)); mm = 31.0
		else: var h := smoothstep(0.0, 1.0, k); e = f * Vector3(lerpf(9.0, 15.0, sin(k * PI) * 0.7 + 0.3 * k), lerpf(-6.5, 2.6, h), lerpf(15.0, -9.0, h)); o = f * Vector3(0.0, -0.1, lerpf(0.6, 0.9, k)); mm = 31.0
	if t >= float(OVER[kind]):   # it goes over
		var g: Array = PASS[kind]; var z: float = g[1] * (t - float(OVER[kind]) - g[0]); var near := Vector2(46.0, g[2]).length(); f = Transform3D(Basis(Vector3.FORWARD, 0.10 * smoothstep(-300.0, 500.0, z)) * Basis(Vector3.RIGHT, -0.02), Vector3(-46.0, g[2], z)); e = Vector3(0.0, 1.7, 0.0); o = f * Vector3(0.0, 0.2, 0.0)
		mm = g[3] * pow(maxf(e.distance_to(o), near) / near, 0.66); p.gear = 0.0; p.ail = 0.0; p.power = 0.9; sun.directional_shadow_max_distance = 200.0
	for i in rounds.size():
		var s := t - GO - GAP * i; p.gone[i] = s >= 0.0 and t < float(OVER[kind]); rounds[i].root.visible = s >= 0.0 and s < 3.0
		if s >= 0.0: var q := maxf(s - 0.28, 0.0); rounds[i].root.transform = f * p.hung(i) * Transform3D(Basis(Vector3.RIGHT, 0.02 * smoothstep(0.0, 1.0, s)), Vector3(0.0, -4.9 * minf(s, 0.28) * minf(s, 0.28) - 1.6 * q, 48.0 * q * q)); rounds[i].burn(smoothstep(0.22, 0.36, s))
	p.root.transform = f; p.pose(); cam.fov = rad_to_deg(2.0 * atan(18.0 / mm)); cam.look_at_from_position(e, o, Vector3.UP)

func listen(t: float, dt: float) -> void:   # (a voice of its own to each of the three: it does not fly from one to the next)
	var k := 0 if t < UP[kind] else (1 if t < float(OVER[kind]) else 2); var end := float(args.film) / 24.0; var on := plane.power if kind == SaetbyolArt.S4 or k > 0 else 0.8 * smoothstep(0.5, 3.4, t)   # (the second's propeller is heard to start)
	if k != part: part = k; voice = JetVoice.new(0, ["s4", "s9"][kind])
	Snd.listener = cam.global_position; Snd.listener_yaw = cam.rotation.y; voice.fly(dt, plane.root.global_transform, on, smoothstep(0.0, 0.8, t) * (1.0 - smoothstep(end - 0.5, end, t)))
