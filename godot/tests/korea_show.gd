extends Node
## 스테이지 8의 전쟁을 눈으로 보고 재는 장면(시험이 아님, (다음 버전)). 게임을 통째로 켜서 전쟁을 시작하고, 시키는 대로 하면서 그림을 한 장에 모은다.
##   godot --rendering-driver vulkan --resolution 960x540 --path godot res://tests/korea_show.tscn -- out=/tmp/war plan=all seed=1 "do=t:20;auto;pic|cam:서울,20,12,0.6;nuke:서울,100,0;t:3;pic"
## do: |나 ;로 나눈 차례. t:초(전쟁을 그만큼 돌림) end(끝날 때까지 돌림) auto, film:이름(WarCam의 모드) cam:도시 또는 x/z,떨어진 거리,높이,방향,화각
##   nuke:도시,kt,공중(0/1) raze:도시 raid:도시,편 shell:도시,편 missile:도시,편 bomb:도시,kt,편(날아오는 핵) light:noon/dusk/night weather:clear/rain/snow land:도시,편 until:wait/run/back ship:ddg frame:0~2 page:strike/cam/scene tool:이름
##   pause map roster brief menu key:키 이름 say(지금 어떤지 찍음) pic(그림)
## 창 없이(--headless) 켜면 pic은 건너뛴다. sim=초: 20초마다 어떤지 찍으며 끝까지.
var asked := false; var main; var pics: Array[Image] = []; var A := {"out": "user://war", "plan": "all", "seed": "1", "do": "", "sim": "0", "w": "960"}
func _ready() -> void:
	for q in OS.get_cmdline_user_args(): if q.contains("="): A[q.get_slice("=", 0)] = q.substr(q.find("=") + 1)
	main = load("res://main.tscn").instantiate(); add_child(main); main.hold = true; await get_tree().process_frame
	var t0 := Time.get_ticks_msec(); main.command("start 25"); var ui: WarUi = main.war_ui; ui.restart(A.plan, int(A.seed)); print("begin %d ms, state %s, units %d, houses %d" % [Time.get_ticks_msec() - t0, main.state, ui.war.units.size(), ui.war.town.houses.size()])
	if float(A.sim) > 0.0:
		var worst := 0.0; var sum := 0.0; var n := 0
		while ui.war.time < float(A.sim) and ui.war.over < 0:
			for i in 600: var a := Time.get_ticks_usec(); ui.war.step(1.0 / 30.0); var d := (Time.get_ticks_usec() - a) / 1000.0; worst = maxf(worst, d); sum += d; n += 1
			_say(); print("   sea %s sunk %s landings %s, a step %.2f ms, the worst %.2f" % [ui.war.sea.ships.size(), ui.war.sea.sunk, ui.war.sea.landings.map(func(l: WarSea.Landing) -> Array: return [l.name, l.st, l.lost, l.ships.map(func(s: WarSea.Hull) -> int: return int(s.p.distance_to(s.stand)))]), sum / n, worst]); worst = 0.0; sum = 0.0; n = 0
	for s: String in str(A.do).replace("|", ";").split(";", false): await _do(s.strip_edges())
	if not pics.is_empty(): _sheet()
	get_tree().quit()
func _place(s: String) -> Vector3:
	if s.contains("/"): var x := s.split_floats("/"); return Vector3(x[0], maxf(0.1, Korea.top(x[0], x[1])), x[1])
	var c := Korea.city(s); var p := Korea.at(c[1], c[2]); return Vector3(p.x, maxf(0.1, Korea.top(p.x, p.y)), p.y)
func _say() -> void:
	var w: War = main.war_ui.war; var k := {}
	for u in w.units: if u.alive: k[u.kind + str(u.side)] = k.get(u.kind + str(u.side), 0) + 1
	print("%5.0f s  units %d:%d  towns %d:%d  razed %d  downed %s  planes %d  shots %d  bits %d  fires %d  bombs %d  over %d  %s" % [w.time, w.standing(0), w.standing(1), w.held(0), w.held(1), w.razed, w.air.downed, w.air.planes.size(), w.shots.size(), w.town.bits.size(), w.fires.size(), w.bombs, w.over, k])
func _do(s: String) -> void:
	var c := s.get_slice(":", 0); var a := s.substr(c.length() + 1).split(","); var ui: WarUi = main.war_ui; var w: War = ui.war; var wc := ui.wc
	match c:
		"t": for i in roundi(float(a[0]) * 30.0): main._war_step(1.0 / 30.0)
		"end": while w.over < 0 and w.time < 1500.0: main._war_step(1.0 / 30.0)   # (to the war's end)
		"win": w.conquer()   # (the war's end at once)
		"auto": ui.film("auto")
		"film": ui.film(a[0])
		"cam":
			ui.film("free"); var p := _place(a[0]); var r := float(a[1]); var yaw := float(a[3]) if a.size() > 3 else 0.0; wc.p = p + Vector3(sin(yaw) * r, float(a[2]), cos(yaw) * r); var d := p + Vector3(0, 1, 0) - wc.p; wc.yaw = atan2(-d.x, -d.z); wc.pitch = atan2(d.y, Vector2(d.x, d.z).length())
			if a.size() > 4: wc.LENS.size(); wc.lens = int(a[4]); wc.fov = WarCam.LENS[wc.lens][0]
		"nuke": var p := _place(a[0]); w.order_nuke_now(Vector2(p.x, p.z), float(a[1]), a[2] == "1")
		"bomb": var p := _place(a[0]); w.order_nuke(int(a[2]), Vector2(p.x, p.z), float(a[1]), false)
		"raze": var p := _place(a[0]); print("razed ", w.order_raze(Vector2(p.x, p.z)))
		"raid": var p := _place(a[0]); w.order_raid(int(a[1]), Vector2(p.x, p.z))
		"shell": var p := _place(a[0]); w.order_barrage(int(a[1]), Vector2(p.x, p.z))
		"missile": var p := _place(a[0]); w.order_missile(int(a[1]), Vector2(p.x, p.z))
		"light": ui.light(a[0])
		"weather": ui.blow(a[0], a.size() < 2)
		"land": var p := _place(a[0]); print("land ", w.order({"t": w.time, "what": "land", "side": int(a[1]), "x": p.x, "z": p.z, "kt": 0.0, "air": false, "once": false}))
		"until":   # (a landing come so far: wait, run, back)
			for i in 9000:
				if not w.sea.landings.is_empty() and w.sea.landings[0].st == a[0]: break
				main._war_step(1.0 / 30.0)
			print("until ", a[0], " at ", w.time, " ", w.sea.landings.map(func(l: WarSea.Landing) -> Array: return [l.name, l.st, l.shore, l.dir]))
		"ship":
			ui.film("sea"); var l := w.sea.ships.filter(func(s: WarSea.Hull) -> bool: return s.alive and s.kind == a[0]); var sh := wc._shot("ship", l[0], Vector3.ZERO, 99.0); if a.size() > 1: sh.side = float(a[1])
			wc._cut(sh)
		"cost":   # (what a moment of each part takes, over ten seconds of the war)
			var sum := {"sea": 0, "all": 0}; for i in 300:
				var q := Time.get_ticks_usec(); w.sea.step(0.0); sum.sea += Time.get_ticks_usec() - q; q = Time.get_ticks_usec(); w.step(1.0 / 30.0); sum.all += Time.get_ticks_usec() - q
			print("   cost ms: the sea %.3f of %.3f" % [sum.sea / 300e3, sum.all / 300e3])
		"ashore": for u in w.units: if u.has_meta("sea"): print("   ashore ", u.kind, u.side, " ", u.left, " at ", u.p.round(), " from its goal ", roundi(u.p.distance_to(u.to)) if u.to.is_finite() else -1, " path ", u.path.size(), " foe ", u.foe != null)
		"frame": while ui.frame != int(a[0]): ui.framed()
		"page": ui.turn_to(a[0])
		"tool": ui.pick(a[0])
		"pause": asked = true; main.pause_game()
		"map": main.open_map("play")
		"roster": main.open_roster()
		"resume": main.resume_game()
		"brief": main.command("brief 25")
		"menu": main.to_menu(); main.command("select 25")
		"thin": main.world._set_fog(Vector3(main.world.style.fog[0], main.world.style.fog[1], main.world.style.fog[2]), float(a[0]))
		"at": ui.film("free"); wc.p = Vector3(float(a[0]), float(a[1]), float(a[2])); wc.yaw = float(a[3]); wc.pitch = float(a[4])
		"wait": for i in int(a[0]): await get_tree().process_frame
		"tris":
			for q in main.world.group.find_children("*", "GeometryInstance3D", true, false):
				var me: Mesh = q.multimesh.mesh if q is MultiMeshInstance3D else (q.mesh if q is MeshInstance3D else null)
				if me == null: continue
				var c0 := 0; var k: int = q.multimesh.instance_count if q is MultiMeshInstance3D else 1
				for i in me.get_surface_count(): var ar := me.surface_get_arrays(i); c0 += (ar[Mesh.ARRAY_INDEX].size() if ar[Mesh.ARRAY_INDEX] != null else ar[Mesh.ARRAY_VERTEX].size()) / 3
				if c0 * k > 15000: print("   tris %d x %d = %d %s" % [c0, k, c0 * k, q.get_path()])
		"fps":
			main.hold = false; var t0 := Time.get_ticks_usec(); for i in 120: await get_tree().process_frame
			print("   fps %.0f, level %s, war step %.2f ms" % [120e6 / (Time.get_ticks_usec() - t0), main.world.gfx_level, w.step_ms]); main.hold = true
		"size": get_window().size = Vector2i(int(a[0]), int(a[1])); await get_tree().process_frame; await get_tree().process_frame
		"say": _say(); print("   cam ", wc.p.round(), " ", wc.mode, " ", wc.S.get("kind", ""), " ", wc.caption())
		"pic":
			if DisplayServer.get_name() == "headless": return
			if main.state == "paused" and main.ui.cur == "pause" and not asked: main.resume_game()   # (another window in front)
			if main.state == "war": main._war_step(0.0001)
			for i in 4: await RenderingServer.frame_post_draw
			var im := get_viewport().get_texture().get_image(); var W := int(A.w); im.resize(W, W * im.get_height() / im.get_width(), Image.INTERPOLATE_LANCZOS); im.convert(Image.FORMAT_RGB8); pics.push_back(im)
			print("   pic %d: calls %d, triangles %d, step %.2f ms" % [pics.size(), Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME), w.step_ms if w != null else 0.0])
func _sheet() -> void:
	var pw := pics[0].get_width(); var ph := pics[0].get_height(); var cols := 1 if pics.size() == 1 else 2; var sheet := Image.create(pw * cols, ph * ceili(pics.size() / float(cols)), false, Image.FORMAT_RGB8)
	for i in pics.size(): sheet.blit_rect(pics[i], Rect2i(0, 0, pw, ph), Vector2i((i % cols) * pw, (i / cols) * ph))
	sheet.save_jpg(str(A.out) + ".jpg", 0.88)
