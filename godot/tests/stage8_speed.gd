extends Node
## 스테이지 8과 8-1이 얼마나 빨리 그려지는지 재는 장면(시험이 아님, 1.117.0). 진짜 창에서 게임을 켜고, 자리마다 몇 초씩 게임이 스스로 도는 프레임을 하나하나 잰다.
## 기준은 CLAUDE.md의 "그래픽의 목표와 화질 기준": 1920 × 1080 창, 144Hz(한 프레임 6.9 ms), 붐벼도 120 아래로 내려가지 않는 것.
##   godot --rendering-driver vulkan --resolution 1920x1080 --path godot res://tests/stage8_speed.tscn -- what=palace levels=good,high secs=4
##   낮음은 게임이 가벼운 렌더러로 그리므로: godot --rendering-driver opengl3 ... levels=low
## what  palace(8-1: 시작, 광장, 대전, 옥좌의 방, 전망대) korea(8: 서울, 바다, 독도, 전도, 결말의 행진)   spots=이름,이름 그 자리만   pic=파일 앞이름 자리마다 그림도
## 말하는 것: 초당 프레임(평균), 느린 1%의 초당 프레임, 가장 긴 프레임, 카드와 프로세서가 그리는 데 든 시간, 그리기 호출과 면의 수
var A := {"what": "palace", "levels": "low,good,high", "secs": "4", "spots": "", "pic": ""}
var main; var place := {}
func _ready() -> void:
	Store.ephemeral = true; Cloud.mute()
	for q in OS.get_cmdline_user_args(): if q.contains("="): A[q.get_slice("=", 0)] = q.substr(q.find("=") + 1)
	main = load("res://main.tscn").instantiate(); add_child(main); await get_tree().process_frame
	Store.settings.dev = true; Store.settings.god = true; Store.settings.vsync = "off"; Store.settings.fpsCap = "0"; Store.settings.full = false; main._apply_pace(); DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED); DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, true); DisplayServer.window_set_size(Vector2i(1920, 1080)); DisplayServer.window_set_position(DisplayServer.screen_get_position() + Vector2i(40, 40)); await _frames(5); DisplayServer.window_move_to_foreground()
	print("window %s, %s, %s" % [DisplayServer.window_get_size(), RenderingServer.get_video_adapter_name(), "Forward+" if Gfx.fplus else "Compatibility"])
	for l: String in str(A.levels).split(","):
		main.command("gfx " + l); main.command("start %d" % (Store.ST_PALACE if A.what == "palace" else Store.ST_KOREA)); await _frames(20)
		if A.what == "palace": await _palace(l)
		else: await _korea(l)
	get_tree().quit()
func _frames(n: int) -> void: for i in n: await get_tree().process_frame
func _want(n: String) -> bool: return A.spots == "" or str(A.spots).split(",").has(n)
func _palace(l: String) -> void:
	var P: Palace = main.world.palace
	for q: Array in [["시작", 0.0, 0.0, 306.0], ["광장", 0.0, 0.0, 236.0], ["대전", 0.0, Palace.F1, 30.0], ["옥좌의 방", 0.0, Palace.F2, -82.0], ["전망대", Palace.LIFT.x, Palace.F3, Palace.LIFT.y + 14.0]]:
		if q[0] == "전망대" and P.phase == "throne": P._flee()
		if not _want(q[0]): continue
		main.player.reset(q[1], q[3], 0.0); main.player.pos.y = q[2]; await _measure(l, q[0])
func _korea(l: String) -> void:
	var D: WarUi = main.war_ui; var W: War = D.war; main.hold = true
	for i in 90 * 30: W.step(1.0 / 30.0)   # (a minute and a half in: the armies are met, the towns burn)
	main.command("gfx " + l)   # (the long wait is no reason to draw it smaller)
	main.hold = false
	var C := D.wc; var look := func(at: Vector3, from: Vector3) -> void:
		D.film("free"); C.p = from; var d := at - from; C.yaw = atan2(-d.x, -d.z); C.pitch = atan2(d.y, Vector2(d.x, d.z).length())
	var c := func(n: String) -> Vector3: var q := Korea.city(n); var p := Korea.at(q[1], q[2]); return Vector3(p.x, maxf(0.1, Korea.top(p.x, p.y)), p.y)
	var s: Vector3 = c.call("서울"); var d: Vector3 = c.call("독도")
	if _want("서울"): look.call(s, s + Vector3(8, 13, 24)); await _measure(l, "서울")
	if _want("바다"): D.film("sea"); await _measure(l, "바다")
	if _want("독도"): look.call(d, d + Vector3(8, 5, 14)); await _measure(l, "독도")
	if _want("전도"): D.film("map" if WarCam.MODES.has("map") else "free"); if WarCam.MODES.has("map"): await _measure(l, "전도")
	if _want("행진"):
		main.hold = true; W.conquer(); for i in 25 * 30: W.step(1.0 / 30.0)
		main.hold = false; D.film("win"); await _measure(l, "행진")
func _measure(level: String, n: String) -> void:
	var v: RID = main.picture.scene_vp.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(v, true); await get_tree().create_timer(1.2).timeout
	var out := ""
	for go in 3:
		if main.state == "paused": main.resume_game(); await _frames(10)
		var ms := []; var g := []; var c := []; var end := Time.get_ticks_usec() + int(float(A.secs) * 1e6); var was := Time.get_ticks_usec(); var calls := 0; var tris := 0
		while Time.get_ticks_usec() < end:
			await get_tree().process_frame; var t := Time.get_ticks_usec(); ms.push_back((t - was) / 1000.0); was = t; g.push_back(RenderingServer.viewport_get_measured_render_time_gpu(v)); c.push_back(RenderingServer.viewport_get_measured_render_time_cpu(v))
			calls = maxi(calls, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))); tris = maxi(tris, int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)))
		var mean := 0.0; for x: float in ms: mean += x / ms.size()
		for x: Array in [ms, g, c]: x.sort()
		var q := func(x: Array, f: float) -> float: return x[mini(x.size() - 1, int(x.size() * f))]
		out = "%-5s %s: %4.0f fps, 1%% low %4.0f, worst %.1f ms | card %.2f, handing over %.2f | %d calls, %d faces | %s" % [level, n, 1000.0 / mean, 1000.0 / float(q.call(ms, 0.99)), ms[-1], q.call(g, 0.5), q.call(c, 0.5), calls, tris, main.picture.render_size()]
		if main.state != "paused": break
		out += "  (paused meanwhile: no good)"
	print(out)
	if A.pic != "": await RenderingServer.frame_post_draw; var im := get_viewport().get_texture().get_image(); im.resize(960, 540, Image.INTERPOLATE_LANCZOS); im.convert(Image.FORMAT_RGB8); im.save_jpg("%s_%s_%s.jpg" % [A.pic, level, n], 0.88)
