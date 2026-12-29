extends Node3D
## 거인의 부인의 작은 얼굴 여덟 장을 게임의 모델로 찍는 장면(시험이 아님; (다음 버전)): 귓속의 안내판에 보이는 얼굴. tools/wife/guideface.py가 한 장으로 붙인다.
##   VK_ICD_FILENAMES=<있으면> xvfb-run -a -s "-screen 0 640x640x24" godot --rendering-driver vulkan --resolution 640x640 --path godot res://tests/wife_face.tscn -- out=/tmp/face   ->  /tmp/face_00.png ~ _07.png
## 위 줄은 보통 때, 아래 줄은 급할 때; 왼쪽부터 다문 입, 조금 벌린 입, 벌린 입, 감은 눈. 뒤는 비친다
const EYE := Vector3(-0.40, 1.515, 1.90)
const TO := Vector3(0.0, 1.452, 0.03)
const FOV := 10.6
const SIZE := 1024
const MOODS := [{"smile": [[0, 0.62]], "eyes": [[0, 0.10]], "wide": [[0, 0.10]]}, {"smile": [[0, 0.0]], "eyes": [[0, 0.0]], "wide": [[0, 0.80]], "rage": [[0, 0.75]]}]
const LOOKS := [[0.0, 0.0], [0.24, 0.0], [0.62, 0.0], [0.0, 1.0]]   # (how far her lips are open, her eyes shut)
func _ready() -> void:
	var out := "/tmp/face"
	for s in OS.get_cmdline_user_args(): if s.begins_with("out="): out = s.trim_prefix("out=")
	Gfx.fplus = RenderingServer.get_current_rendering_method() != "gl_compatibility"
	var vp := SubViewport.new(); vp.size = Vector2i(SIZE, SIZE); vp.transparent_bg = true; vp.msaa_3d = Viewport.MSAA_4X; vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; vp.own_world_3d = true; add_child(vp); var root := Node3D.new(); vp.add_child(root)
	var env := Environment.new(); env.background_mode = Environment.BG_CLEAR_COLOR; env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color(1.0, 0.985, 0.955); env.ambient_light_energy = 0.42; env.tonemap_mode = Environment.TONE_MAPPER_LINEAR; var we := WorldEnvironment.new(); we.environment = env; root.add_child(we)
	RenderingServer.directional_shadow_atlas_set_size(4096, true); RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_ULTRA)
	for l: Array in [["fff3e0", 1.15, Vector3(-0.42, -0.50, -0.80), true], ["dfe8ff", 0.20, Vector3(0.80, -0.30, -0.55), false], ["ffdca8", 0.62, Vector3(-0.75, -0.45, 0.62), true], ["bcd0ff", 0.42, Vector3(0.80, -0.32, 0.50), true]]:   # (the lamp, the room's cool side, a rim from behind on either side)
		var d := DirectionalLight3D.new(); d.light_color = Color(String(l[0])); d.light_energy = float(l[1]); d.light_angular_distance = 2.0; root.add_child(d); d.look_at_from_position(Vector3.ZERO, l[2])
		if l[3]: d.shadow_enabled = true; d.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; d.directional_shadow_max_distance = 6.0; d.shadow_bias = 0.004; d.shadow_normal_bias = 0.8
	var cam := Camera3D.new(); cam.near = 0.05; cam.far = 20.0; cam.fov = FOV; root.add_child(cam); cam.current = true; cam.look_at_from_position(EYE, TO); var r := WifeArt.make(root); var m := WifeMoves.new(r); var n := 0
	r.room(Vector3(0.80, 0.79, 0.77), Vector3(0.52, 0.52, 0.54), Vector3(0.30, 0.285, 0.27), Vector3(-0.42, 0.50, 0.80), Vector3(1.6, 1.5, 1.35))
	for mood: Dictionary in MOODS:
		for q: Array in LOOKS:
			var c := {"stand": [[Vector3.ZERO, 0.0], [Vector3.ZERO, 0.0]], "turn": [[0, -0.05]], "head": [[0, Vector3(0.02, 0, 0.05)]], "open": [[0, q[0]]], "blink": [[0, q[1]]], "life": [[0, 0.0]]}; c.merge(mood)
			m.watch = r.root.global_transform.affine_inverse() * EYE; m.play(c, 0.0); r.frame(0.0, EYE, FOV)
			for j in 3 if n == 0 else 1: vp.render_target_update_mode = SubViewport.UPDATE_ONCE; await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw
			vp.get_texture().get_image().save_png("%s_%02d.png" % [out, n]); n += 1
	print("DONE pictures ", n); get_tree().quit()
