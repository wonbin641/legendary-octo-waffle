extends "res://tests/vulcan_show.gd"
## The final chapter's Singung and the two airmen who work it (SingungArt, SoldierArt) to be looked at, in the Vulcan's yard. Not a test
## (run.tscn -- --only=singung has those). A real window, as vulcan_show:
## xvfb-run -a -s "-screen 0 1600x1000x24" godot --rendering-driver vulkan --resolution 1600x1000 --path godot res://tests/singung_show.tscn -- --out=<dir> --cams=q1,face1
## (--rendering-driver opengl3 for the web's renderer) --cam=x,y,z,x,y,z,mm (an eye, what it looks at, the lens on 36 mm; several with ; between them) --states=… (below)
## --time (how long a frame takes, with it all and without) --film=<pictures> --from=<n> --step=<n> (the crew at work, 24 pictures a second, 552 of them)

const VIEWS := {
	"q1": [2.6, 1.75, 2.9, 0.12, 0.92, -0.15, 42], "q2": [-2.9, 1.6, 2.4, 0.10, 0.92, -0.15, 42], "q3": [2.7, 1.9, -2.9, 0.12, 0.95, -0.15, 42], "q4": [-2.4, 1.8, -3.0, 0.15, 0.95, -0.15, 42], "side": [4.6, 1.2, 0.0, 0.0, 0.95, 0.0, 50], "sideR": [-4.6, 1.2, 0.0, 0.0, 0.95, 0.0, 50],
	"front": [0.3, 1.35, 4.4, 0.2, 0.95, 0.0, 50], "rear": [0.2, 1.7, -4.4, 0.2, 0.95, 0.0, 50],
	"face1": [0.62, 1.36, 0.42, 0.10, 1.22, -0.20, 50], "face1b": [0.95, 1.30, -0.02, 0.10, 1.22, -0.24, 60], "face2": [0.95, 1.70, 0.16, 0.56, 1.60, -0.68, 60], "face2b": [0.0, 1.72, 0.1, 0.52, 1.60, -0.70, 60],
	"gunner": [1.5, 1.3, 1.1, 0.12, 0.95, -0.2, 50], "gunnerL": [1.9, 1.1, -0.5, 0.14, 0.85, -0.2, 50], "gunnerB": [-0.6, 1.5, -2.0, 0.12, 1.0, -0.2, 50], "mate": [1.7, 1.6, 0.9, 0.5, 1.15, -0.72, 50], "mateB": [1.3, 1.7, -2.4, 0.5, 1.15, -0.72, 50],
	"vest2": [1.0, 1.45, 0.25, 0.52, 1.22, -0.70, 60], "boots": [1.3, 0.6, 0.9, 0.35, 0.15, 0.0, 50], "hands": [0.75, 1.35, 0.75, 0.10, 1.05, 0.25, 60], "helmet": [0.75, 1.75, -0.75, 0.12, 1.32, -0.25, 60]}
var gun: SingungArt.Rig; var crew: Array[SoldierArt.Rig] = []

func _ready() -> void:
	for a: String in OS.get_cmdline_user_args():
		var k := a.trim_prefix("--").split("=", true, 1); args[k[0]] = k[1] if k.size() > 1 else "1"
	Gfx.fplus = RenderingServer.get_current_rendering_method() != "gl_compatibility"
	get_viewport().msaa_3d = Viewport.MSAA_4X; RenderingServer.directional_shadow_atlas_set_size(4096, true); if Gfx.fplus: RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_HIGH)   # (as the game's best)
	cam = Camera3D.new(); cam.keep_aspect = Camera3D.KEEP_WIDTH; cam.near = 0.05; cam.far = 1200.0; cam.set_cull_mask_value(Gfx.STAND_IN, false); cam.set_cull_mask_value(MoonShadow.ENCODE, false); cam.set_cull_mask_value(AoView.LAYER, false); add_child(cam)
	_yard(); var timed := args.has("time"); var held: Array = await _held() if timed else []; var t0 := Time.get_ticks_usec()
	seed(10)   # (the crew's glances and blinks by lot: the same ones every time)
	gun = SingungArt.make(self, Vector3.ZERO, deg_to_rad(float(args.get("yaw", "0")))); gun.around(Color(0.60, 0.68, 0.74), Color(0.13, 0.28, 0.56), Color(0.26, 0.26, 0.25)); crew = [gun.gunner, gun.helper]
	if timed: var ms := (Time.get_ticks_usec() - t0) / 1000.0; var now: Array = await _held(); print("made in %.0f ms; its pictures hold %.0f MB, its meshes %.0f MB" % [ms, (now[0] - held[0]) / 1048576.0, (now[1] - held[1]) / 1048576.0])
	_go.call_deferred(Vector3.ZERO)

## what the pictures and the meshes hold of the graphics memory, some frames on (bytes)
func _held() -> Array:
	for i in 3: await get_tree().process_frame
	return [RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_BUFFER_MEM_USED)]

func _go(at: Vector3) -> void:
	var out: String = args.get("out", "."); DirAccess.make_dir_recursive_absolute(out)
	if args.has("lod"): get_viewport().mesh_lod_threshold = float(args.lod)
	for m: ShaderMaterial in [gun.mat, gun.gunner.mat, gun.helper.mat]:
		for k: String in ["dust", "wet", "lamps", "eased", "two"]:
			if args.has(k): m.set_shader_parameter(k, float(args[k]))
	if args.has("film"): await _film(out, at); get_tree().quit(); return
	var list: Array = []
	if args.has("cam"): var qs := (args.cam as String).split(";", false); for i in qs.size(): list.push_back(["cam" + (str(i) if qs.size() > 1 else ""), Array(qs[i].split_floats(","))])
	for n: String in (args.get("cams", "" if args.has("cam") else "q1") as String).split(",", false): list.push_back([n, VIEWS[n]])
	# --states=<turn>,<elev>,<binoculars 0/1>,<over the sight 0/1>,<seconds they have gone on so>,<where the mate looks: round, up>;… : the pictures of each, one after the other
	var states := (args.get("states", "%s,%s,0,0,0.1" % [args.get("turn", "0"), args.get("elev", "22")]) as String).split(";", false); var many := states.size() > 1
	for i in states.size():
		var q := states[i].split_floats(","); gun.elev = q[1]; gun.glasses = q[2] > 0.5; gun.aiming = q[3] < 0.5; gun.spot = Vector3.INF; var from := gun.turn; var n := maxi(int(q[4] * 60.0), 1)
		if q.size() > 6: gun.spot = Vector3(0.56, 1.66, -0.68) + Basis(Vector3.UP, deg_to_rad(q[0] + q[5] + SoldierArt.Rig.FACE)) * Vector3(0, sin(deg_to_rad(q[6])), cos(deg_to_rad(q[6]))) * 80.0
		for f in n: gun.turn = move_toward(gun.turn, q[0], maxf(45.0 / 60.0, absf(q[0] - from) / 120.0)); gun.tick(1.0 / 60.0)
		for c: Array in list:
			_look(c[1], at)
			for j in 3: await get_tree().process_frame
			await RenderingServer.frame_post_draw
			var f := "%s/%s%s.png" % [out, "s%d_" % i if many else "", c[0]]; get_viewport().get_texture().get_image().save_png(f); print("saved ", f)
			if args.has("time"): _time(c[0])
	get_tree().quit()

# its film: from when to when, the eye from here to there, what it looks at, the lens
const SHOTS := [[0.0, 4.6, [3.1, 1.6, 2.9], [2.3, 1.45, 2.3], [0.24, 0.98, -0.20], [0.30, 1.12, -0.30], 40, 41], [4.6, 9.2, [-2.6, 1.75, 2.7], [-3.0, 1.70, 1.5], [0.1, 1.0, -0.1], [0.1, 1.05, -0.1], 36, 36],
	[9.2, 13.2, [0.70, 1.52, 1.95], [0.35, 1.45, 1.90], [0.80, 1.40, -0.05], [0.82, 1.52, -0.05], 40, 40], [13.2, 17.4, [1.6, 0.75, 3.6], [3.0, 0.95, 2.3], [0.05, 0.95, 0.0], [0.05, 0.98, 0.0], 32, 34],
	[17.4, 20.5, [-3.2, 1.75, -0.9], [-2.9, 1.85, -1.2], [0.35, 1.20, 0.05], [0.45, 1.45, 0.10], 36, 36], [20.5, 23.0, [2.9, 1.45, -1.5], [2.7, 1.40, -0.9], [0.0, 1.08, 0.05], [0.0, 1.12, 0.05], 38, 40]]
const TURNS := [[0.0, -18.0], [4.6, 12.0], [5.6, 12.0], [9.0, -48.0], [13.4, -48.0], [17.2, 62.0], [19.2, 70.0]]
const ELEVS := [[0.0, 14.0], [4.6, 22.0], [5.6, 22.0], [9.0, 44.0], [13.4, 44.0], [17.2, 24.0], [19.2, 31.0]]
const GONE := 19.3

static func _key(k: Array, t: float) -> float:
	if t <= k[0][0]: return k[0][1]
	for i in range(1, k.size()):
		if t < k[i][0]: return lerpf(k[i - 1][1], k[i][1], smoothstep(k[i - 1][0], k[i][0], t))
	return k[-1][1]

## the launcher goes round and up, its crew with it; the mate puts his radio away and takes his binoculars; the round goes. The crew goes on from one picture to the
## next, so each piece of a film goes through all of it and takes only its own pictures
func _film(out: String, _at: Vector3) -> void:
	var n := int(args.film); var from := int(args.get("from", "0")); var st := int(args.get("step", "1")); var ball: SingungArt.Round = null; var fly := Transform3D.IDENTITY
	for i in n:
		seed(11 + i)   # (their glances and blinks by lot, the same in every piece whatever else drew one meanwhile)
		var t := i / 24.0; gun.turn = _key(TURNS, t); gun.elev = _key(ELEVS, t); gun.aiming = t < 5.0 or t > 8.7; gun.glasses = t > 9.7
		if i == 14: gun.say(2.6)
		if i == 160: gun.say(1.5)
		if ball == null and t >= GONE: ball = gun.launch(); fly = ball.root.global_transform
		if ball != null: var u := t - GONE; var w := maxf(u - 0.22, 0.0); ball.root.global_transform = fly.translated(fly.basis.z * (26.0 * u + 260.0 * w * w)); ball.burn(clampf(1.0 - (u - 2.0) * 2.0, 0.0, 1.0))
		gun.spot = Vector3.INF if t < 10.0 else ball.root.global_position if ball != null else gun.muzzle() * Vector3(0, 0, 300.0)
		for j in 3: gun.tick(1.0 / 72.0)
		if i % st != from: continue
		for c: Array in SHOTS:
			if t >= c[0] and t < c[1] or c == SHOTS[-1] and t >= c[1]:
				var k := smoothstep(0.0, 1.0, (t - c[0]) / (c[1] - c[0])); var e := Vector3(c[2][0], c[2][1], c[2][2]).lerp(Vector3(c[3][0], c[3][1], c[3][2]), k); var o := Vector3(c[4][0], c[4][1], c[4][2]).lerp(Vector3(c[5][0], c[5][1], c[5][2]), k); _look([e.x, e.y, e.z, o.x, o.y, o.z, lerpf(c[6], c[7], k)], Vector3.ZERO); break
		for j in 2: await get_tree().process_frame
		await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/f%04d.png" % [out, i])
	print("filmed")

## how long a frame takes with the launcher and its crew, with the launcher alone, and without them, turn about (the middle of nine frames each); and how long the crew takes to go on by a frame
func _time(n: String) -> void:
	var ms := [[], [], []]; var tris := [0, 0, 0]; var calls := [0, 0, 0]
	for turn in 3:
		for k in 3:
			gun.root.visible = k < 2; for m in crew: m.mi.visible = k == 0; m.stand.visible = k == 0
			RenderingServer.force_draw()
			for i in 3: var t0 := Time.get_ticks_usec(); RenderingServer.force_draw(); ms[k].push_back((Time.get_ticks_usec() - t0) / 1000.0)
			tris[k] = RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME); calls[k] = RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	gun.root.visible = true; for m in crew: m.mi.visible = true; m.stand.visible = true
	for k in 3: ms[k].sort()
	var cost := []
	for g: bool in [false, true]:
		gun.glasses = g; for i in 200: gun.tick(1.0 / 60.0)
		var t0 := Time.get_ticks_usec()
		for i in 400: gun.turn += 0.4; gun.tick(1.0 / 60.0)
		cost.push_back((Time.get_ticks_usec() - t0) / 400000.0)
	print("%s: with it all %.0f ms a frame, %d triangles, %d calls; the launcher alone %.0f ms, %d, %d; without %.0f ms, %d, %d; the crew's going on %s ms" % [n, ms[0][4], tris[0], calls[0], ms[1][4], tris[1], calls[1], ms[2][4], tris[2], calls[2], cost.map(func(v: float) -> float: return snappedf(v, 0.001))])
