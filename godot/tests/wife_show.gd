extends Node3D
## The giant's wife looked at by herself ((다음 버전); no test): in a plain studio from any side, a take before its film's own lens, or her poses told in
## numbers for the tools (tools/wife/posed.py). A real window for pictures (xvfb-run, --rendering-driver vulkan), --headless for the numbers:
##   res://tests/wife_show.tscn -- --out=/tmp/w --shots=0,90/5,180/2/33/3   (degrees round / degrees up / the height looked at / how much closer; or, with --poses=FILE, the
##       lens and the pose of one of the pictures: --shots=g,a) [--box=x0,y0,x1,y1 of a picture 1500 x 2000] [--look=smile:.6,blink:1] [--lod=0] [--soft=0.6] [--light: her light form] [--bg=0.70,0.69,0.685: what is behind her]
##   res://tests/wife_show.tscn -- --out=/tmp/t --take=v3 --cams=FILE [--from=0] [--to=239] [--step=1] [--still=36,55] [--box=x0,y0,x1,y1 of the film, 720 x 1280; or --box=face: her head, wherever it is] [--quick: no shadows, not smoothed: for the tools] [--back=FILE: the film's own bare studio behind her] [--amb=0.45 --key=1.05 --lamp=0.28,0.50,0.82: the light all round, the lamp and where it stands] [--soft=2: how soft its shadows are on her (degrees), --floor=5: and on the floor, --fall=0.6,0.7,0.3: where the lamp stands for that one, --wide=5: the lamp as three that stand so many degrees off the middle, a broad cloth with light behind it: a hand before her leaves hardly a shadow on her, as in the films]
##   res://tests/wife_show.tscn -- --out=FILE --at=v1:0,clip:bars:5.2[,st:g]
##   res://tests/wife_show.tscn -- --out=FILE --held=sip:1.2,locked:3.6   (shots of GiantSecret and the second in them: her arms, her hands and the things they hold, in her own space: tools/wife/grips.py)
## The two files are made by tools/wife (posejson.py: w/poses.json; takes.py cams: w/cams.json)
var opt := {}; var rig: WifeArt.Rig; var moves: WifeMoves; var cam: Camera3D; var P := {}
func _ready() -> void:
	for a in OS.get_cmdline_user_args(): var kv := a.trim_prefix("--").split("=", true, 1); opt[kv[0]] = kv[1] if kv.size() > 1 else "1"
	Gfx.fplus = RenderingServer.get_current_rendering_method() != "gl_compatibility"; Gfx.light_pics = opt.has("light"); if opt.has("poses"): P = JSON.parse_string(FileAccess.get_file_as_string(opt.poses))
	rig = WifeArt.make(self, WifeArt.TALL_M * WifeArt.K); rig.root.transform = Transform3D(); moves = WifeMoves.new(rig)
	if opt.has("at"): say()
	elif opt.has("held"): await held()
	elif opt.has("take"): await film()
	else: await studio()
	print("DONE"); get_tree().quit()

func room(back: Color, amb: float, lamps: Array, lamp_at: Vector3) -> void:
	var we := WorldEnvironment.new(); var env := Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = back; env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color(1.0, 0.995, 0.975); env.ambient_light_energy = amb; env.tonemap_mode = Environment.TONE_MAPPER_LINEAR; we.environment = env; add_child(we)
	if opt.has("take"): env.fog_enabled = true; env.fog_mode = Environment.FOG_MODE_DEPTH; env.fog_light_color = back; env.fog_depth_begin = 95.0; env.fog_depth_end = 190.0; env.fog_density = 1.0   # (the floor goes over into the wall)
	get_viewport().msaa_3d = Viewport.MSAA_DISABLED if opt.has("quick") else Viewport.MSAA_4X; cam = Camera3D.new(); cam.near = 1.0; cam.far = 500.0; add_child(cam); cam.current = true; cam.keep_aspect = Camera3D.KEEP_HEIGHT
	for d: Array in lamps:
		var l := DirectionalLight3D.new(); add_child(l); l.look_at_from_position(Vector3.ZERO, d[0], Vector3.UP); l.light_energy = d[1]; l.light_color = d[2]; l.shadow_enabled = d[3] and not opt.has("quick"); l.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; l.directional_shadow_max_distance = 140.0; l.shadow_bias = 0.03; l.shadow_normal_bias = 0.8; l.light_angular_distance = float(d[5]) if d.size() > 5 else float(opt.get("soft", "0.6")); if d.size() > 4: l.light_cull_mask = d[4]
	RenderingServer.directional_shadow_atlas_set_size(8192, true); RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_ULTRA)   # (as at 최고: finest.gd)
	rig.room(Vector3(0.80, 0.80, 0.80), Vector3(0.55, 0.55, 0.56), Vector3(0.30, 0.29, 0.28), lamp_at, Vector3(1.6, 1.55, 1.5))

# ---------------- the studio ----------------
func studio() -> void:
	var bg := Array(str(opt.get("bg", "0.70,0.69,0.685")).split(",")).map(func(t: String) -> float: return float(t))
	room(Color(bg[0], bg[1], bg[2]), 0.50, [[Vector3(-0.28, -0.50, -0.82), 1.15, Color(1.0, 1.0, 0.985), true], [Vector3(-0.74, -0.30, 0.75), 0.42, Color.WHITE, true], [Vector3(0.74, -0.30, 0.75), 0.30, Color.WHITE, true]], Vector3(0.28, 0.50, 0.82))
	var i := 0
	for s: String in str(opt.get("shots", "0")).split(","):
		stand(s); await get_tree().process_frame; await get_tree().process_frame; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s_%02d.png" % [opt.out, i]); print("shot ", s); i += 1
## the pose and the lens of one of the pictures, or her at rest from so many degrees round
func stand(s: String) -> void:
	var p := rig.pose; var box: Array = Array(str(opt.get("box", "0,0,1500,2000")).split(",")).map(func(t: String) -> float: return float(t)); var f := 3400.0
	for b in GiantPose.N: p.L[b] = Quaternion.IDENTITY
	if P.has(s):
		var q: Dictionary = P[s]; f = q.f; p.root = v3(q.root) + (v3(q.head) if opt.has("head") else Vector3.ZERO)   # (--head: moved so that her head lies on the picture's, which do not all agree with one body)
		for b in (q.L as Array).size(): p.L[b] = turn(q.L[b])
		for h in 2: p.grip(h, 0.24, -0.12); p.L[GiantBones.B_EYEL + h] = Quaternion(p.who.gaze[h], Vector3.BACK) * p.L[GiantBones.B_EYEL + h]   # (her hands hang at ease; she looks at the lens as she looks at anything)
		cam.transform = Transform3D(); p.solve(false); var up := (p.G[GiantBones.B_FTL].y + p.G[GiantBones.B_FTR].y).normalized()
		if up.angle_to(Vector3.UP) > 0.05: var r := Quaternion(up, Vector3.UP); p.root = r * p.root; p.L[0] = r * p.L[0]; cam.transform = Transform3D(Basis(r)); p.solve(false)   # (the pictures from above and from below: the lens is tilted, by what her feet stand flat on, and not she and the studio with her: her hair hangs and the lamps stand as they do)
		if q.has("tail"):   # (her tail of hair hangs in every picture elsewhere: pushed there by so much of its weight, to her left and forward; the rest of her hair as it was made)
			rig.flung = Vector2(q.tail[0], q.tail[1]); rig.hang(); rig.sway(0.0)
			for j in range(rig.chains[1], rig.nodes.size()): rig.turns[j] = Vector4(0, 0, 0, 1); rig.moves[j] = Vector4.ZERO
	else:
		p.root = p.who.rest[0]; p.solve(false); var e := s.split("/"); var a := deg_to_rad(float(e[0])); var b := deg_to_rad(float(e[1]) if e.size() > 1 else 2.3); var o := Vector3(0, float(e[2]) if e.size() > 2 else 20.0, 0); f *= float(e[3]) if e.size() > 3 else 1.0
		cam.look_at_from_position(o + Vector3(sin(a) * cos(b), sin(b), cos(a) * cos(b)) * 77.0, o)
	for k in rig.looks.size(): rig.looks[k] = 0.0
	if P.has(s): for k: String in (P[s] as Dictionary).get("look", {}): rig.looks[WifeBones.FACE.find(k)] = float(P[s].look[k])   # (her eyes are cast down in the two from above)
	if opt.has("look"): for t: String in str(opt.look).split(","): var kv := t.split(":"); rig.looks[WifeBones.FACE.find(kv[0])] = float(kv[1])
	rig.show_lod(int(opt.get("lod", "0"))); rig.clock = 1.0; rig.upload(); var mid := Vector2(box[0] + box[2], box[1] + box[3]) * 0.5 - Vector2(750, 1000); cam.set_frustum((box[3] - box[1]) / f * cam.near, Vector2(mid.x, -mid.y) / f * cam.near, cam.near, cam.far)   # (the part of the picture asked for: a lens off its middle)

# ---------------- a take before its film's lens ----------------
func film() -> void:
	var q: Dictionary = (JSON.parse_string(FileAccess.get_file_as_string(opt.cams)) as Dictionary)[opt.take]; var wall := Color(0.824, 0.826, 0.820); var at := Array(str(opt.get("lamp", "0.28,0.50,0.82")).split(",")).map(func(t: String) -> float: return float(t)); var lamp := Vector3(at[0], at[1], at[2]); var fa := Array(str(opt.get("fall", opt.get("lamp", "0.28,0.50,0.82"))).split(",")).map(func(t: String) -> float: return float(t)); var fall := Vector3(fa[0], fa[1], fa[2])
	var wide := tan(deg_to_rad(float(opt.get("wide", "0")))); var many := 3 if wide > 0.0 else 1; var ax := lamp.cross(Vector3.UP).normalized(); var ay := ax.cross(lamp).normalized(); var keys := []
	for k in many: var t := TAU * (k + 0.25) / many; keys.push_back([-(lamp.normalized() + (ax * cos(t) + ay * sin(t)) * wide), float(opt.get("key", "1.05")) / many, Color(1.0, 1.0, 0.985), true, 1])
	room(wall, float(opt.get("amb", "0.45")), keys + [[-fall, float(opt.get("key", "1.05")), Color(1.0, 1.0, 0.985), true, 2, opt.get("floor", opt.get("soft", "0.6"))], [Vector3(0.75, -0.35, -0.55), 0.18, Color(0.98, 0.99, 1.0), false], [Vector3(-0.80, -0.32, 0.50), 0.42, Color.WHITE, true, 1], [Vector3(0.80, -0.32, 0.50), 0.30, Color.WHITE, true, 1]], lamp); cam.fov = rad_to_deg(2.0 * atan(640.0 / float(q.f)))
	var g := MeshInstance3D.new(); var pl := PlaneMesh.new(); pl.size = Vector2(600, 600); g.mesh = pl; var gm := StandardMaterial3D.new(); gm.albedo_color = Color(0.885, 0.888, 0.875); gm.roughness = 0.9; gm.metallic_specular = 0.2; g.material_override = gm; g.layers = 2; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(g)   # (the studio the pictures were made in; the lamps behind her leave the floor alone)
	if opt.has("back"): bare(g, fall)
	var from := int(opt.get("from", "0")); var to := int(opt.get("to", "239")); var step := int(opt.get("step", "1")); var still := Array(str(opt.still).split(",")).map(func(t: String) -> int: return int(t)) if opt.has("still") else []; var look := []; var i := maxi(from - 12, 0); var n := 0
	for k in (q.at as Array).size(): look.push_back([k / 24.0, v3(q.at[k]), 0])
	moves.play({"take": {"of": opt.take, "whole": true, "eyes": 0.8}, "look": look}, i / 24.0); rig.frame(0.0)
	while i <= to:
		if i > maxi(from - 12, 0): moves.step(1.0 / 24.0); rig.frame(1.0 / 24.0)   # (half a second before the first picture: her hair is on its way)
		if i >= from and ((still.is_empty() and (i - from) % step == 0) or i in still):
			cam.transform = Transform3D(Basis(Vector3.RIGHT, float(q.pitch)), v3(q.at[i]))
			if opt.has("box"): var b: Array = q.face[i] if str(opt.box) == "face" else Array(str(opt.box).split(",")).map(func(t: String) -> float: return float(t)); cam.set_frustum((b[3] - b[1]) / float(q.f) * cam.near, Vector2((b[0] + b[2]) * 0.5 - 360.0, 640.0 - (b[1] + b[3]) * 0.5) / float(q.f) * cam.near, cam.near, cam.far)
			if opt.has("back"): (g.material_override as ShaderMaterial).set_shader_parameter("foot", soles())
			rig.show_lod(int(opt.get("lod", "0"))); await get_tree().process_frame; await RenderingServer.frame_post_draw; var im := get_viewport().get_texture().get_image(); n += 1
			if im.get_width() > 1000: im.shrink_x2()   # (drawn twice as fine, as the game's top level is)
			im.save_jpg("%s_%04d.jpg" % [opt.out, i], 0.95)
		i += 1
	print("frames ", n)

## behind her and under her feet the film's own bare studio, how bright its wall and its floor are from place to place (--back=FILE, a small smooth picture of 720 by 1280 that is kept with the films); her shadow falls on it as before
func bare(floor_: MeshInstance3D, lamp: Vector3) -> void:
	var t := ImageTexture.create_from_image(Image.load_from_file(str(opt.back))); var b := Vector4(0, 0, 720, 1280)
	if opt.has("box") and str(opt.box) != "face": var a := Array(str(opt.box).split(",")).map(func(x: String) -> float: return float(x)); b = Vector4(a[0], a[1], a[2] - a[0], a[3] - a[1])
	for k in 2:
		var s := Shader.new(); var m := ShaderMaterial.new(); s.code = BARE % ["unshaded, depth_draw_never, cull_disabled" if k == 0 else "ambient_light_disabled", "POSITION = vec4(VERTEX.xy, 0.000001, 1.0);" if k == 0 else ""]; m.shader = s; m.set_shader_parameter("back", t); m.set_shader_parameter("lamp", lamp); m.set_shader_parameter("part", Vector4(b.x / 720.0, b.y / 1280.0, b.z / 720.0, b.w / 1280.0))
		if k == 1: floor_.material_override = m
		else: var w := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(2, 2); w.mesh = q; m.render_priority = -100; w.material_override = m; w.custom_aabb = AABB(Vector3.ONE * -900.0, Vector3.ONE * 1800.0); w.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; w.layers = 2; add_child(w)
## where the soles of her shoes are: heel, ball and tip of each, and half how broad it is there
func soles() -> Array:
	var o := []; var p := rig.pose
	for h in 2:
		for q: Array in [[0.1710, 0.0087, 0.0346, 0], [0.1572, 0.1527, 0.0456, 0], [0.1490, 0.1710, 0.0375, 1]]:
			var b := (GiantBones.B_FTL if q[3] == 0 else GiantBones.B_TOEL) + h * 24; var v := Vector3(q[0] * (1.0 if h == 0 else -1.0), 0.0, q[1]) * WifeBones.K; var rest: Vector3 = p.who.rest[b]; var at: Vector3 = p.P[b] + p.G[b] * (v - rest); o.push_back(Vector4(at.x, at.y, at.z, float(q[2]) * WifeBones.K))
	return o
const BARE := """shader_type spatial; render_mode fog_disabled, specular_disabled, %s;
uniform sampler2D back : source_color, filter_linear, repeat_disable; uniform vec4 part; uniform vec3 lamp; uniform vec4 foot[6];
void vertex() { %s }
float under(vec3 w) {   // (hardly any light gets between a sole and the floor: a dark line close round each shoe, gone when it is lifted)
	float o = 1.0;
	for (int f = 0; f < 6; f += 3) {
		float q = 0.0;
		for (int s = f; s < f + 2; s++) { vec4 a = foot[s]; vec4 e = foot[s + 1] - a; float t = clamp(dot(w.xz - a.xz, e.xz) / max(dot(e.xz, e.xz), 0.0001), 0.0, 1.0); vec4 c = a + e * t; float d = max(length(w.xz - c.xz) - c.w, 0.0); float h = max(c.y, 0.0); float r = d / (0.13 + h * 0.6); q = max(q, 0.66 * exp(-r * r - h * 3.2) + 0.24 * exp(-d / (0.42 + h) - h * 1.2)); }
		o *= 1.0 - q;
	}
	return o;
}
void fragment() { ALBEDO = texture(back, part.xy + SCREEN_UV * part.zw).rgb; vec3 w = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz; if (foot[0].w > 0.0 && w.y < 1.0) ALBEDO *= under(w); }
void light() { if (dot(normalize((INV_VIEW_MATRIX * vec4(LIGHT, 0.0)).xyz), normalize(lamp)) > 0.999) DIFFUSE_LIGHT += vec3(mix(0.72, 1.0, ATTENUATION)); }
"""

# ---------------- her pose in numbers ----------------
func say() -> void:
	var o := {}
	for at in str(opt.at).split(","):
		var k := at.split(":")
		if k[0] == "st": var q: Dictionary = P[k[1]]; rig.pose.root = v3(q.root); for b in (q.L as Array).size(): rig.pose.L[b] = turn(q.L[b])
		elif k[0] == "clip": moves.play(GiantTale.hers(k[1]), float(k[2]))
		else: moves.play({"take": {"of": k[0], "whole": true}}, float(k[1]) / 24.0)
		if k[0] == "st": rig.pose.solve(false)
		var d := {"P": [], "G": [], "f": Array(rig.pose.flex()), "looks": Array(rig.looks)}
		for b in GiantBones.NB: var g := rig.pose.G[b]; var p := rig.pose.P[b]; d.P.push_back([p.x, p.y, p.z]); d.G.push_back([[g.x.x, g.y.x, g.z.x], [g.x.y, g.y.y, g.z.y], [g.x.z, g.y.z, g.z.z]])
		o[at] = d
	var f := FileAccess.open(opt.out, FileAccess.WRITE); f.store_string(JSON.stringify(o)); f.close()
static func v3(a: Array) -> Vector3: return Vector3(a[0], a[1], a[2])
static func turn(a: Array) -> Quaternion: return Quaternion(a[0], a[1], a[2], a[3]).normalized()

# ---------------- what she holds, in the film itself ----------------
func held() -> void:
	rig.root.queue_free(); var e := Environment.new(); var we := WorldEnvironment.new(); we.environment = e; add_child(we); var l := DirectionalLight3D.new(); add_child(l); var k := DirectionalLight3D.new(); add_child(k); cam = Camera3D.new(); add_child(cam); cam.current = true
	var F := GiantSecret.new(); add_child(F); F.begin({"cam": cam, "env": e, "sun": l, "fill": k, "kind": "man"}); var last := ""; var o := {}
	while F.ready_ < GiantSecret.MADE: F.step(0.0); await get_tree().process_frame
	for w: String in str(opt.held).split(","):
		var q := w.split(":"); var till := float(q[1]); var n := 0
		for i in GiantSecret.SHOTS.size() + GiantSecret.ASKED.size(): if GiantSecret.shot_of(i).name == q[0]: n = i
		if last != q[0] or F.ct > till: F.shot = n - 1; F._cut_to(n, 0.0); F._events(GiantSecret.shot_of(n), F.ct - 0.001, F.ct); F._frame(0.0001)
		last = q[0]
		while F.ct < till - 0.001 and F.shot == n: F.step(minf(1.0 / 30.0, till - F.ct))
		var p := F.wife.pose; var inv := F.wife.root.global_transform.affine_inverse(); var d := {"P": Array(p.P).map(xyz), "G": p.G.map(rows), "bars": range(-6, 7).map(func(i: int) -> Array: return xyz(inv * (F.vault.root.global_position + GiantCage.AT + GiantCage.on(i))))}
		for t: String in ["ruby", "flask"]: var N: Node3D = F.get(t); var X := inv * N.global_transform; d[t] = {"on": N.is_visible_in_tree(), "o": xyz(X.origin), "b": rows(X.basis)}
		o[w] = d
	var f := FileAccess.open(str(opt.out), FileAccess.WRITE); f.store_string(JSON.stringify(o)); f.close()
static func xyz(x: Vector3) -> Array: return [x.x, x.y, x.z]
static func rows(x: Basis) -> Array: return [xyz(x.x), xyz(x.y), xyz(x.z)]
