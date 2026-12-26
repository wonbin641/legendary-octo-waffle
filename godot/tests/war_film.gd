extends Node
## 스테이지 8의 전쟁을 영상 파일로 찍는 장면(시험이 아님, (다음 버전)). 고도의 영상 저장(--write-movie)으로 켜면 컴퓨터가 느려도 한 장도 빠지지 않는다(1920 × 1080: project.godot의 .movie 설정).
##   godot --path godot --write-movie C:/film.avi --fixed-fps 60 res://tests/war_film.tscn -- track
##   godot ... res://tests/war_film.tscn -- plan=doom seed=3 from=20 secs=30 light=dusk nuke=서울,100,0,8
## track   게임의 경로 쪽에서 찍은 점들을 따라간다(user://war_track.json: 그때의 전쟁·난수·시작 시각·내린 명령까지). 다른 파일은 track=경로
## plan, seed, from(이 시각까지 빨리 돌리고 시작), secs(길이), light(noon·dusk·night), weather(clear·rain·snow), subs=0(자막 없이), slow(전쟁의 빠르기 0.1~4), film(WarCam의 모드),
## nuke=도시,kt,공중(0·1),초 · land=도시,편(0 국군·1 북한군),초(상륙작전; 배가 앞바다까지 오는 데 30초쯤) · wide=1(2.39:1) · hud=1(이름과 점령 색) · end=1(결말부터: 점령 장면만 찍기, film=win과 함께) · music=auto·open·turn·win·off
var A := {"plan": "all", "seed": "1", "from": "15", "secs": "30", "light": "noon", "slow": "1", "film": "auto", "nuke": "", "track": "", "wide": "0", "hud": "0", "end": "0", "music": "auto", "weather": "clear", "subs": "1", "land": ""}
var main; var ui: WarUi; var left := 0.0; var t0 := 0; var orders: Array = []; var ready_ := false
func _ready() -> void:
	for q in OS.get_cmdline_user_args(): A[q.get_slice("=", 0)] = q.substr(q.find("=") + 1) if q.contains("=") else "user://war_track.json"
	main = load("res://main.tscn").instantiate(); add_child(main); main.hold = true; await get_tree().process_frame
	main.command("start 27"); ui = main.war_ui; main.world.gfx_apply(World.TOP); left = float(A.secs); var from := float(A.from); var plan: String = A.plan; var s := int(A.seed)
	if A.track != "":
		var j = JSON.parse_string(FileAccess.get_file_as_string(A.track)) if FileAccess.file_exists(A.track) else null
		if not (j is Dictionary) or not ui.wc.read(A.track) or ui.wc.keys.size() < 2: push_error("no way to follow in " + A.track); get_tree().quit(1); return
		plan = j.plan; s = int(j.seed); from = ui.wc.at; left = ui.wc.length(); orders = j.get("orders", [])
	if A.nuke != "": var n: PackedStringArray = A.nuke.split(","); var c := Korea.city(n[0]); var p := Korea.at(c[1], c[2]); orders.push_back({"t": from + float(n[3]), "what": "nuke", "side": 1, "x": p.x, "z": p.y, "kt": float(n[1]), "air": n[2] == "1", "once": true})
	if A.land != "": var n: PackedStringArray = A.land.split(","); var c := Korea.city(n[0]); var p := Korea.at(c[1], c[2]); orders.push_back({"t": from + float(n[2]), "what": "land", "side": int(n[1]), "x": p.x, "z": p.y, "kt": 0.0, "air": false, "once": false})
	orders.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a.t) < float(b.t)); ui.restart(plan, s); ui.light(A.light); ui.blow(A.weather, true); while ui.war.time < from: _order(); ui.war.step(1.0 / 30.0)
	if A.end == "1": ui.war.conquer()
	ui.tune = A.music
	ui.marks = A.hud == "1"; ui.framed(); if A.wide == "1": ui.framed()
	ui.war.hold_shown(ui.marks); ui.says.clear(); ui.subs.on = A.subs == "1"; ui.subs.reset(ui.war, from < 2.0 or A.end == "1"); ui.film("track" if A.track != "" else A.film); ui.speed = 3; ready_ = true
	for p in Snd._players: p.stop()   # (the sirens and the shots of the time run through before it: not in the film)
func _order() -> void:
	while not orders.is_empty() and float(orders[0].t) <= ui.war.time: ui.war.order(orders.pop_front())
func _process(dt: float) -> void:
	if not ready_: return
	if main.state != "war": main.resume_game()   # (another window came in front of it)
	if t0 < 12: t0 += 1; Snd.hush("ui_")   # (the menus it came through)
	_order(); ui.slow = float(A.slow); main._war_step(dt); left -= dt
	if left <= 0.0: get_tree().quit()
