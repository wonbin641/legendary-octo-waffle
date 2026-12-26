extends Node3D
## 거인의 부인의 작은 얼굴 여덟 장을 게임의 모델로 찍는 장면(시험이 아님; (다음 버전)): 귓속의 안내판에 보이는 얼굴. tools/wife/face.py가 한 장으로 붙인다.
##   VK_ICD_FILENAMES=<있으면> xvfb-run -a -s "-screen 0 640x640x24" godot --rendering-driver vulkan --resolution 640x640 --path godot res://tests/wife_face.tscn -- out=/tmp/face   ->  /tmp/face_00.png ~ _07.png
## 위 줄은 보통 때, 아래 줄은 급할 때; 왼쪽부터 다문 입, 조금 벌린 입, 벌린 입, 감은 눈. 뒤는 비친다
const EYE := Vector3(-0.55, 1.60, 1.70)
const TO := Vector3(0.0, 1.532, 0.02)
const FOV := 12.6
const MOODS := [{"smile": [[0, 0.42]], "wide": [[0, 0.12]]}, {"smile": [[0, 0.0]], "wide": [[0, 0.75]], "rage": [[0, 0.30]]}]
const LOOKS := [[0.0, 0.0], [0.24, 0.0], [0.62, 0.0], [0.0, 1.0]]   # (how far her lips are open, her eyes shut)
func _ready() -> void:
	var out := "/tmp/face"
	for s in OS.get_cmdline_user_args(): if s.begins_with("out="): out = s.trim_prefix("out=")
	Gfx.fplus = RenderingServer.get_current_rendering_method() != "gl_compatibility"
	var vp := SubViewport.new(); vp.size = Vector2i(640, 640); vp.transparent_bg = true; vp.msaa_3d = Viewport.MSAA_4X; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; vp.own_world_3d = true; add_child(vp); var root := Node3D.new(); vp.add_child(root)
	var env := Environment.new(); env.background_mode = Environment.BG_CLEAR_COLOR; env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color("d9cbb8"); env.ambient_light_energy = 0.34; env.tonemap_mode = Environment.TONE_MAPPER_ACES; env.tonemap_white = Gfx.TONE_WHITE; env.tonemap_exposure = Gfx.exposure(1.0)
	Gfx.set_view_globals(Gfx.exposure(1.0), Gfx.TONE_WHITE, 0.0, Vector3.ZERO, Vector3.ZERO, 0.0); var we := WorldEnvironment.new(); we.environment = env; root.add_child(we); var K := 3.0 if Gfx.fplus else 1.0
	for l: Array in [["ffe6c4", 0.40, 0.5, Vector3(-1.3, 2.0, 2.0), Vector3(0, 1.3, 0)], ["a9c0ee", 0.15, 0.0, Vector3(1.6, 0.6, 0.8), Vector3.ZERO], ["ffd59a", 0.28, 0.4, Vector3(1.2, 1.4, -1.8), Vector3(0, 0.6, 0)]]:   # (the lamp, the room's cool side, a rim from behind)
		var d := DirectionalLight3D.new(); d.light_color = Color(String(l[0])); d.light_energy = float(l[1]) * K; d.light_specular = float(l[2]); root.add_child(d); d.look_at_from_position(l[3], l[4])
		if l[0] == "ffe6c4": d.shadow_enabled = true; d.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; d.directional_shadow_max_distance = 6.0
	var cam := Camera3D.new(); cam.near = 0.05; cam.far = 20.0; cam.fov = FOV; root.add_child(cam); cam.current = true; cam.look_at_from_position(EYE, TO); var r := WifeArt.make(root); var m := GiantMoves.new(r); var n := 0
	r.room(Vector3(0.46, 0.41, 0.35), Vector3(0.18, 0.16, 0.14), Vector3(0.07, 0.055, 0.045), Vector3(-0.45, 0.75, 0.62), Vector3(1.4, 1.15, 0.8))
	for mood: Dictionary in MOODS:
		for q: Array in LOOKS:
			var c := {"stand": [[Vector3.ZERO, 0.0], [Vector3.ZERO, 0.0]], "eyes": [[0, 0.15]], "head": [[0, Vector3(0, 0, 0.05)]], "open": [[0, q[0]]], "blink": [[0, q[1]]]}; c.merge(mood)
			m.watch = r.root.global_transform.affine_inverse() * EYE; m.play(c, 0.0); r.frame(0.0, EYE, FOV)
			for j in 5: await RenderingServer.frame_post_draw
			vp.get_texture().get_image().save_png("%s_%02d.png" % [out, n]); n += 1
	print("DONE pictures ", n); get_tree().quit()
