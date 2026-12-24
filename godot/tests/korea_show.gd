extends Node3D
## 스테이지 8의 땅을 눈으로 보는 장면(시험이 아님): 카메라 자리마다 하나씩, 그리고 작전 지도를 한 장에. 짓는 시간과 길 찾기·시야의 시간도 찍는다.
##   godot --rendering-driver opengl3 --resolution 1280x720 --path godot res://tests/korea_show.tscn -- out=/tmp/korea shots=high,start
## shots: high start seoul busan jeju mountain fence map (안 주면 모두), troops (병사 여섯과 훈련대장을 한 줄로). 창 없이(--headless) 켜면 그림 없이 시간만 잰다.
const VIEWS := {"troops": [Vector3(-50, 2.0, -34.6), Vector3(-50, 1.2, -40), 50.0], "high": [Vector3(20, 120, 150), Vector3(-6, 0, 6), 60.0], "start": [], "seoul": [Vector3(-66, 7, -52), Vector3(-42, 2, -76), 65.0], "busan": [Vector3(20, 8, 52), Vector3(30, 1, 28), 65.0],
	"jeju": [Vector3(-66, 7, 137), Vector3(-62, 1.5, 112), 65.0], "mountain": [Vector3(-12, 6, 34), Vector3(-20, 2.5, 14), 70.0], "fence": [Vector3(-14, 5, -92), Vector3(-24, 1, -108), 70.0]}
class Sheet extends Control:
	var tac: TacMap
	func _draw() -> void: tac.draw(self, size)
func _ready() -> void:
	var A := {"out": "user://korea", "shots": "high,start,seoul,busan,jeju,mountain,fence,map"}
	for q in OS.get_cmdline_user_args():
		var k := q.split("="); if k.size() == 2: A[k[0]] = k[1]
	var t0 := Time.get_ticks_msec(); Korea.survey(); var t1 := Time.get_ticks_msec()
	var w := World.new(); add_child(w); var cam := Camera3D.new(); cam.far = World.FAR; add_child(cam); cam.make_current()
	for l: int in [MoonShadow.ENCODE, AoView.LAYER, Gfx.STAND_IN]: cam.set_cull_mask_value(l, false)   # (as the game's camera)
	var pics: Array[Image] = []; var fxn := Fx.new(); add_child(fxn); w.fx = fxn
	var pl := Player.new(); var en := Enemies.new(); add_child(en); var pr := Proj.new(); add_child(pr); en.player = pl; en.proj = pr; en.cam = cam; en.fx = fxn; pr.player = pl; pr.world = w; pr.enemies = en; pr.fx = fxn
	var g := Guns.new(); g.player = pl; g.cam = cam; g.world = w; g.enemies = en; g.proj = pr; g.fx = fxn; var lt := Loot.new(); add_child(lt); lt.player = pl
	var gm := Game.new(); gm.world = w; gm.player = pl; gm.enemies = en; gm.guns = g; gm.proj = pr; gm.loot = lt; gm.fx = fxn
	var t2 := Time.get_ticks_msec(); gm.begin(Store.ST_KOREA); var t3 := Time.get_ticks_msec(); w.build_stage(Store.ST_KOREA); var t4 := Time.get_ticks_msec(); gm.begin(Store.ST_KOREA)
	print("survey %d ms, begin %d ms, land built again %d ms; land boxes %d, all boxes %d, levels %d, blocks %d, crates %d, soldiers %d" % [t1 - t0, t3 - t2, t4 - t3, w.korea.terrain_n, Phys.colliders.size(), Array(Korea.LEVEL).max(), w.korea.buildings.size(), w.crates.size(), en.list.size()])
	var u0 := Time.get_ticks_usec(); Phys.update_flow(pl.pos.x, pl.pos.z); var u1 := Time.get_ticks_usec(); var seen := 0; var n := 0; var u2 := Time.get_ticks_usec()
	for e in en.list:
		for f in en.list:
			if n < 1000 and e != f and e.pos.distance_to(f.pos) < 55.0: n += 1; seen += 1 if Phys.line_of_sight(e.pos + Vector3(0, 1.6, 0), f.pos + Vector3(0, 1.4, 0)) else 0
	var u3 := Time.get_ticks_usec(); var p := pl.pos
	for i in 1000: var e: Enemies.Foe = en.list[i % 100]; Phys.move_xz(e.pos, 0.05, 0.05, e.R, e.H, 0.45); Phys.ground_at(e.pos.x, e.pos.y, e.pos.z, e.R)
	var u4 := Time.get_ticks_usec(); print("flow %.1f ms; a look %.3f ms (%d of %d see each other); a step %.3f ms" % [(u1 - u0) / 1000.0, (u3 - u2) / 1000.0 / n, seen, n, (u4 - u3) / 1e6])
	if DisplayServer.get_name() == "headless": get_tree().quit(); return
	for s: String in str(A.shots).split(","):
		if s == "map":
			var ui := Sheet.new(); ui.tac = TacMap.new(); ui.tac.game = gm; ui.tac.f_mono = load("res://fonts/ibmplexmono_IBMPlexMono-SemiBold.ttf"); ui.tac.f_bold = load("res://fonts/ibmplexsanskr_IBMPlexSansKR-Bold.ttf"); ui.tac.setup(Store.ST_KOREA); ui.size = get_viewport().get_visible_rect().size; add_child(ui)
		else:
			var v: Array = VIEWS[s] if s != "start" else [p + Vector3(0, Player.EYE, 0), p + Vector3(0, Player.EYE - 0.4, -10), 75.0]
			cam.fov = v[2]; cam.look_at_from_position(v[0], v[1]); pl.pos = Vector3(v[0].x, 0, v[0].z)
			if s == "troops":   # (the first six, four men and two women, and the colonel, side by side facing you)
				var row: Array = en.list.filter(func(q): return q.who.sex == "m").slice(0, 5) + en.list.filter(func(q): return q.who.sex == "f").slice(0, 2)
				for i in row.size(): row[i].pos = Vector3(-53.0 + i * 1.0, Korea.top(-53.0 + i, -40.0), -40.0); row[i].yaw = 0.35 * (i - 3); row[i].g.rotation.y = row[i].yaw
			for e in en.list: e.g.visible = true; e.g.position = e.pos
			w.update_world(0.016, 1.0, v[0].x + (v[1].x - v[0].x) * 0.5, v[0].z + (v[1].z - v[0].z) * 0.5)
		w.ao.follow(cam, get_viewport().get_visible_rect().size)
		for i in 4: await RenderingServer.frame_post_draw
		var im := get_viewport().get_texture().get_image(); im.resize(960, 960 * im.get_height() / im.get_width(), Image.INTERPOLATE_LANCZOS); pics.push_back(im)
	var pw := pics[0].get_width(); var ph := pics[0].get_height(); var sheet := Image.create(pw * mini(2, pics.size()), ph * ((pics.size() + 1) / 2), false, pics[0].get_format())
	for i in pics.size(): sheet.blit_rect(pics[i], Rect2i(0, 0, pw, ph), Vector2i((i % 2) * pw, (i / 2) * ph))
	sheet.save_jpg(str(A.out) + ".jpg", 0.85)
	print("calls %d, triangles %d" % [Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)]); get_tree().quit()
