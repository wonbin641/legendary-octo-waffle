extends Node3D
## The final chapter's Vulcan (VulcanArt) stood in daylight to be looked at: pictures of it from any side, posed as asked, or
## a run of frames of it moving. Not a test (run.tscn -- --only=vulcan has those): a tool, like room_light_bake. A real window:
## xvfb-run -a -s "-screen 0 1600x1000x24" godot --rendering-driver vulkan --resolution 1600x1000 --path godot res://tests/vulcan_show.tscn -- --out=<dir> --cams=p1,left
## (--rendering-driver opengl3 for the web's renderer). --pose=turn:30,elev:45,lid0:100,door:-110,front:90,lift:0.3,spin:10
## --cam=x,y,z,x,y,z,mm (an eye, what it looks at, the lens on 36 mm) --film=<frames> --from=<n> --step=<n> (the moving parts, one
## after another) --stage=7 (in a stage of the game's, in its own light) --sun=x,y,z --time (how long a frame takes, with it and without)
## --holes (all black but magenta where the inside of something shows: a gap; Forward+ only) --lod=<px> (how far the lighter meshes may stray on the screen: 1 is the engine's own; more shows them close to)

const CAMS := {
	"p1": [2.7, 3.0, 3.0, 0.25, 0.62, 0.05, 40], "left": [5.6, 1.5, 0.6, 0.1, 0.60, 0.5, 40], "right": [-5.6, 1.5, 0.6, -0.1, 0.60, 0.5, 40], "front": [0.7, 1.55, 6.0, 0.0, 0.62, 0.0, 42],
	"rear": [0.3, 1.55, -5.0, 0.0, 0.62, 0.0, 40], "rearleft": [3.6, 1.9, -3.4, 0.1, 0.62, -0.1, 38], "rearright": [-3.4, 1.8, -3.6, -0.1, 0.62, -0.1, 38], "top": [0.02, 6.6, 0.6, 0.0, 0.3, 0.6, 38],
	"nose": [1.3, 1.3, 4.1, 0.05, 0.25, 2.5, 40], "wheel": [2.9, 0.9, 0.9, 0.9, 0.32, 0.1, 42], "legs": [2.6, 1.3, -2.2, 1.0, 0.25, -0.75, 38], "back": [0.35, 0.75, -2.1, 0.0, 0.32, -0.5, 34],
	"ammo": [2.0, 1.5, -1.2, 0.55, 1.0, -0.4, 38], "ammof": [1.5, 1.55, 1.5, 0.45, 1.05, 0.0, 36], "pit": [0.25, 2.2, -1.45, 0.0, 0.85, 0.0, 36], "gunf": [0.9, 1.45, 2.6, 0.0, 1.05, 0.7, 38],
	"gunr": [-1.6, 1.5, 1.5, -0.1, 1.05, 0.5, 38], "sight": [0.45, 1.75, -1.0, 0.0, 1.42, 0.0, 44], "sightf": [0.75, 1.75, 1.1, 0.0, 1.35, 0.1, 42], "radar": [-1.9, 1.5, -1.0, -0.5, 1.25, 0.05, 40],
	"radarf": [-1.6, 1.6, 1.6, -0.5, 1.25, 0.15, 40], "elec": [-1.7, 1.45, -1.7, -0.45, 0.95, -0.5, 40], "crew": [1.15, 1.72, -1.75, 0.15, 1.02, 0.6, 24], "seat": [0.0, 1.52, -0.62, 0.0, 1.30, 1.2, 22]}
const GROUND := """
shader_type spatial;
render_mode diffuse_burley;
uniform sampler2D noise_tex : filter_linear_mipmap_anisotropic, repeat_enable;
varying vec3 wp;
%s
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {   // an old concrete apron, stained and joined, dry grass round it
	vec4 a = texture(noise_tex, wp.xz * 0.11); vec4 b = texture(noise_tex, wp.zx * 0.71 + 0.3); vec4 c = texture(noise_tex, wp.xz * 3.7); float far = length(wp.xz);
	vec2 j = 2.5 - abs(fract(wp.xz / 5.0 + 0.35) - 0.5) * 5.0; vec2 fw = max(fwidth(wp.xz), vec2(0.004)); vec2 hw = max(vec2(0.014), fw * 0.7); vec2 ln = smoothstep(hw + fw * 0.7, hw - fw * 0.7, j) * 0.014 / hw; float seam = max(ln.x, ln.y);   // (thin with the distance, not broken)
	vec2 sl = floor(wp.xz / 5.0 + 0.85); float slab = fract(sin(dot(sl, vec2(12.99, 78.23))) * 437.6);
	vec3 con = vec3(0.265, 0.258, 0.238) * (0.80 + 0.20 * a.b + 0.14 * b.b + 0.12 * c.b) * (0.93 + 0.12 * slab); con *= 1.0 - 0.22 * smoothstep(0.55, 0.85, a.b * 0.5 + b.b * 0.5); con = mix(con, vec3(0.045, 0.044, 0.036), seam * 0.85);
	float grass = smoothstep(15.5, 16.5, far + (b.b - 0.5) * 1.6); float away = length(wp - CAMERA_POSITION_WORLD); float near = smoothstep(90.0, 15.0, away); vec2 q = mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8)) * wp.xz;
	vec3 gr = mix(vec3(0.076, 0.069, 0.036), vec3(0.050, 0.053, 0.026), smoothstep(0.30, 0.72, texture(noise_tex, wp.xz * 0.0041).b * 0.55 + texture(noise_tex, q * 0.0127).b * 0.45)) * (0.72 + 0.36 * c.b * near + (0.20 * b.b + 0.14 * a.b) * mix(0.5, 1.0, near) + 0.08 * (1.0 - near));
	gr = mix(gr, vec3(0.080, 0.094, 0.078), 0.75 * smoothstep(60.0, 1100.0, away));   // (the haze over far grass; two sizes of patches at a slant, or the picture's repeat is seen from the air)
	ALBEDO = albedo_of(mix(con, gr, grass)); ROUGHNESS = 0.95; SPECULAR = 0.2;
}
"""
const SKY := """
shader_type spatial;
render_mode unshaded, cull_front, depth_draw_never, shadows_disabled;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
varying vec3 way;
%s
void vertex() { way = VERTEX; }
void fragment() {   // a hazy day: thin cloud, hills behind hills
	vec3 v = normalize(way); vec3 c = mix(vec3(0.60, 0.68, 0.74), vec3(0.13, 0.28, 0.56), pow(clamp(v.y, 0.0, 1.0), 0.6)); vec2 q = v.xz / (max(v.y, 0.0) + 0.16);
	float n = textureLod(noise_tex, q * 0.045, 1.0).b * 0.6 + textureLod(noise_tex, q * 0.16 + 0.4, 1.0).b * 0.4; c = mix(c, vec3(0.80, 0.83, 0.86), smoothstep(0.42, 0.78, n) * 0.65 * smoothstep(0.03, 0.25, v.y));
	float az = atan(v.x, v.z) / 6.2831853; vec3 hill = vec3(0.36, 0.44, 0.50);
	for (int i = 0; i < 3; i++) {
		float f = float(i); float h = (0.085 - 0.026 * f) * (0.35 + textureLod(noise_tex, vec2(az * (2.0 + 2.0 * f), 0.17 + 0.31 * f), 2.0).b) + textureLod(noise_tex, vec2(az * (17.0 + 24.0 * f), 0.61), 0.0).b * 0.0022 * (1.0 + f);
		c = mix(c, hill, smoothstep(h + 0.0015, h - 0.0015, v.y)); hill *= vec3(0.55, 0.56, 0.48);
	}
	ALBEDO = albedo_of(c);
}
"""
const HOLES := """
shader_type spatial;
render_mode cull_disabled, unshaded;
uniform vec4 bones[144];
varying flat int mat;
void vertex() { int c = int(CUSTOM0.x + 0.5); int b = (c & 63) * 3; mat = (c >> 6) & 63; vec4 v = vec4(VERTEX, 1.0); VERTEX = vec3(dot(bones[b], v), dot(bones[b + 1], v), dot(bones[b + 2], v)); }
// an inside is drawn 12 mm further off than it is, so a face right behind it (the lining of a thin sheet) covers it: that is no gap. The lettering is left out
void fragment() {
	if (mat >= %d) discard;
	vec4 c = PROJECTION_MATRIX * vec4(VERTEX + (FRONT_FACING ? vec3(0.0) : normalize(VERTEX) * 0.012), 1.0);
	DEPTH = c.z / c.w; ALBEDO = FRONT_FACING ? vec3(0.02) : vec3(1.0, 0.0, 1.0);
}
"""
var args := {}
var rig: VulcanArt.Rig; var cam: Camera3D; var world: World = null

func _ready() -> void:
	for a: String in OS.get_cmdline_user_args():
		var k := a.trim_prefix("--").split("=", true, 1); args[k[0]] = k[1] if k.size() > 1 else "1"
	Gfx.fplus = RenderingServer.get_current_rendering_method() != "gl_compatibility"
	get_viewport().msaa_3d = Viewport.MSAA_4X; RenderingServer.directional_shadow_atlas_set_size(4096, true); if Gfx.fplus: RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_HIGH)   # (as the game's best)
	cam = Camera3D.new(); cam.keep_aspect = Camera3D.KEEP_WIDTH; cam.near = 0.05; cam.far = 1000.0; cam.set_cull_mask_value(Gfx.STAND_IN, false); cam.set_cull_mask_value(MoonShadow.ENCODE, false); cam.set_cull_mask_value(AoView.LAYER, false); add_child(cam)
	var at := Vector3.ZERO
	if args.has("stage"):
		world = World.new(); add_child(world); world.build_stage(int(args.stage)); at = Vector3(world.start.x, 0.0, world.start.z)
		if args.has("at"): var xz := (args.at as String).split_floats(","); at = Vector3(xz[0], 0.0, xz[1])
	else: _yard()
	var held := [RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_BUFFER_MEM_USED)]; var t0 := Time.get_ticks_usec()
	rig = VulcanArt.make(self, at)
	if args.has("time"): print("made in %.0f ms; its pictures hold %.0f MB, its meshes %.0f MB" % [(Time.get_ticks_usec() - t0) / 1000.0, (RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED) - held[0]) / 1048576.0, (RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_BUFFER_MEM_USED) - held[1]) / 1048576.0])
	if world == null: rig.around(Color(0.60, 0.68, 0.74), Color(0.13, 0.28, 0.56), Color(0.24, 0.23, 0.20))
	if world != null: rig.around(Color(world.style.fog[0], world.style.fog[1], world.style.fog[2]), Color(world.style.zenith[0], world.style.zenith[1], world.style.zenith[2]), Color(0.16, 0.13, 0.09))
	_go.call_deferred(at)

func _yard() -> void:   # the light as World gives a stage by day
	var env := Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color(0.5, 0.6, 0.7); env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_mode = Environment.TONE_MAPPER_ACES; env.tonemap_white = Gfx.TONE_WHITE; env.tonemap_exposure = Gfx.exposure(float(args.get("exposure", "1.0")))
	var hs := Color("cfe0f4"); var hg := Color("8a7a5c"); var hi := 0.86
	env.ambient_light_color = World.lin(Color((hs.r + hg.r) / 2, (hs.g + hg.g) / 2, (hs.b + hg.b) / 2)); env.ambient_light_energy = hi
	var we := WorldEnvironment.new(); we.environment = env; add_child(we)
	var half := World.lin(Color((hs.r - hg.r) / 2, (hs.g - hg.g) / 2, (hs.b - hg.b) / 2))
	for d: float in [-1.0, 1.0]:
		var l := DirectionalLight3D.new(); l.rotation = Vector3(d * PI / 2, 0, 0); l.light_specular = 0.0; l.light_color = half; l.light_energy = hi; l.light_negative = d > 0.0; add_child(l)
	var q := (args.get("sun", "0.62,0.80,0.52") as String).split_floats(","); var sun := DirectionalLight3D.new(); sun.light_color = World.lin(Color("fff1dc")); sun.light_energy = 1.45; add_child(sun); sun.look_at_from_position(Vector3(q[0], q[1], q[2]), Vector3.ZERO, Vector3.UP)
	sun.shadow_enabled = Gfx.fplus;   # (the web's renderer adds a lamp with a shadow in the screen's own numbers, too bright: the game has its own picture for that, --stage)
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; sun.directional_shadow_max_distance = 16.0; sun.shadow_bias = 0.03; sun.shadow_normal_bias = 1.0; sun.shadow_blur = 0.8
	var sky := MeshInstance3D.new(); var sm := SphereMesh.new(); sm.radius = 480.0; sm.height = 960.0; sky.mesh = sm; var m := ShaderMaterial.new(); m.shader = Shader.new(); m.shader.code = SKY % Gfx.ALBEDO_GLSL; m.set_shader_parameter("noise_tex", RaceArt.noise_tex()); sky.material_override = m; sky.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(sky)
	var g := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(900, 900); g.mesh = pm; var gm := ShaderMaterial.new(); gm.shader = Shader.new(); gm.shader.code = GROUND % Gfx.ALBEDO_GLSL; gm.set_shader_parameter("noise_tex", RaceArt.noise_tex()); g.material_override = gm; add_child(g)

func _pose(s: String) -> void:
	for kv: String in s.split(",", false):
		var q := kv.split(":"); var v := float(q[1])
		if q[0].begins_with("lid"): rig.lids[int(q[0].right(1))] = v
		else: rig.set(q[0], v)
	rig.pose()

func _look(c: Array, at: Vector3) -> void:
	cam.fov = rad_to_deg(2.0 * atan(18.0 / float(c[6]))); cam.look_at_from_position(at + Vector3(c[0], c[1], c[2]), at + Vector3(c[3], c[4], c[5]), Vector3.UP)

func _go(at: Vector3) -> void:
	var out: String = args.get("out", "."); DirAccess.make_dir_recursive_absolute(out)
	if args.has("lod"): get_viewport().mesh_lod_threshold = float(args.lod)
	if args.has("pose"): _pose(args.pose)
	if args.has("holes"): var hm := ShaderMaterial.new(); hm.shader = Shader.new(); hm.shader.code = HOLES % VulcanArt.MATS.keys().find("label"); rig.mi.material_override = hm; rig.smat = hm; rig.pose(); get_viewport().msaa_3d = Viewport.MSAA_DISABLED; rig.under.visible = false
	for k: String in ["dust", "worn", "wet", "heat", "lamps", "eased"]:
		if args.has(k): rig.mat.set_shader_parameter(k, float(args[k]))
	if world != null: world.update_world(0.016, 0.0, at.x, at.z)
	if args.has("film"): await _film(out, at); get_tree().quit(); return
	var list: Array = []
	if args.has("cam"): list.push_back(["cam", Array((args.cam as String).split_floats(","))])
	for n: String in (args.get("cams", "" if args.has("cam") else "p1") as String).split(",", false): list.push_back([n, CAMS[n]])
	for c: Array in list:
		_look(c[1], at)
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
			rig.root.visible = on; RenderingServer.force_draw()
			for i in 3: var t0 := Time.get_ticks_usec(); RenderingServer.force_draw(); ms[on].push_back((Time.get_ticks_usec() - t0) / 1000.0)
			tris[on] = RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME); calls[on] = RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
	rig.root.visible = true; for on: bool in [true, false]: ms[on].sort()
	var t0 := Time.get_ticks_usec(); for i in 200: rig.pose()
	print("%s: with it %.0f ms a frame, %d triangles, %d calls; without it %.0f ms, %d, %d; posing it %.3f ms" % [n, ms[true][4], tris[true], calls[true], ms[false][4], tris[false], calls[false], (Time.get_ticks_usec() - t0) / 200000.0])

## its moving parts, one after another, the eye going round it: frame i of n (each worked out from i alone, so a film can be
## made in pieces at the same time)
func _film(out: String, at: Vector3) -> void:
	var n := int(args.film); var i := int(args.get("from", "0")); var st := int(args.get("step", "1")); var end := int(args.get("to", str(n)))
	while i < mini(n, end):
		var t := float(i) / 24.0; film_pose(rig, t); var a := deg_to_rad(38.0 + 360.0 * float(i) / n); var r := 6.3
		var c := [sin(a) * r, 1.9 + 0.5 * sin(a * 0.5), 0.35 + cos(a) * r, 0.0, 0.98, 0.35, 33.0]; _look(c, at)
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/f%04d.png" % [out, i]); i += st
	print("filmed")

static func ramp(t: float, a: float, b: float) -> float: return smoothstep(a, b, t)
static func film_pose(r: VulcanArt.Rig, t: float) -> void:
	var there := func(a: float, b: float, c: float, d: float) -> float: return ramp(t, a, b) * (1.0 - ramp(t, c, d))
	r.elev = 52.0 * there.call(0.6, 2.2, 4.6, 5.8) - 4.0 * there.call(5.9, 6.4, 6.6, 7.1); r.turn = 70.0 * there.call(1.6, 3.2, 3.6, 5.2) - 55.0 * there.call(5.4, 6.8, 7.4, 8.6)
	var run := clampf(t - 3.0, 0.0, 1.6); r.spin = 900.0 * (run * run / 3.2 if run < 1.6 else 0.8 + (1.0 - exp(-(t - 4.6) * 1.5)) * 0.66); r.feed = fposmod(maxf(0.0, minf(t, 4.8) - 3.3) * 9.0, 1.0)
	for i in 3: r.lids[i] = 105.0 * there.call(7.6 + 0.25 * i, 8.4 + 0.25 * i, 9.6 + 0.2 * i, 10.4 + 0.2 * i)
	r.door = -115.0 * there.call(8.2, 9.0, 9.8, 10.6); r.front = 92.0 * there.call(8.4, 9.2, 9.8, 10.6)
	r.lift = 0.30 * there.call(10.8, 11.8, 13.2, 14.2); r.wheel = 0.0; r.pose()
