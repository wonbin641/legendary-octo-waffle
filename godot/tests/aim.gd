extends Node
## Aiming, in the whole game with a real window: each gun you can take into stage 1 (iron sights), aimed all the way, leaves the
## middle of the screen as it is without the gun (held on its sight line, as before 1.5.5, the top of most guns sat right under
## the aim), and the gun is drawn no bigger for the zoom (the world zooms, the gun in your hands does not, as the browser
## game's own camera for it). The toy guns and the optics are checked by rays in tests/run.gd. Needs a real window:
## xvfb-run -a -s "-screen 0 1280x720x24" godot --rendering-driver opengl3 --resolution 1280x720 --path godot res://tests/aim.tscn

const R := 0.05   # the middle: a disc 5 % of the screen's height across each way from the aim
var fails := 0
var main

func check(name: String, ok: bool, info = "") -> void:
	print(("ok   " if ok else "FAIL ") + name + ((" " + str(info)) if str(info) != "" else ""))
	if not ok: fails += 1

func _frames(n := 2) -> void:
	for i in n: await get_tree().process_frame
func _wait(s: float) -> void:
	await get_tree().create_timer(s).timeout
## the share of the middle that differs between two pictures
func _differs(a: Image, b: Image) -> float:
	var c := Vector2(a.get_width() / 2.0, a.get_height() / 2.0); var r := a.get_height() * R; var n := 0; var hit := 0
	for y in range(int(c.y - r), int(c.y + r) + 1):
		for x in range(int(c.x - r), int(c.x + r) + 1):
			if Vector2(x, y).distance_to(c) > r: continue
			n += 1; var p := a.get_pixel(x, y); var q := b.get_pixel(x, y)
			if absf(p.r - q.r) + absf(p.g - q.g) + absf(p.b - q.b) > 0.06: hit += 1
	return float(hit) / maxf(1.0, n)

func _ready() -> void:
	Store.ephemeral = true   # (nothing the checks write reaches this machine's own save and settings)
	Cloud.mute()   # (whoever is signed in on this machine: the checks' saves go to no account)
	main = load("res://main.tscn").instantiate(); add_child(main)
	await _frames(3)
	if DisplayServer.get_name() == "headless": print("FAIL needs a real window: run under xvfb-run as at the top of this file"); get_tree().quit(1); return
	var keep_save: Dictionary = Store.save.duplicate(true); var keep_settings: Dictionary = Store.settings.duplicate(true)   # (put back at the end)
	Store.save = Store.save0(); Store.settings.dev = true; Store.settings.god = true   # (every gun to hand; nothing hurts you while you look)
	var ids := ["pistol", "shotgun", "rifle", "smg", "gl", "lmg", "rocket"]; Store.save.loadout = ids.duplicate()
	main.command("start 1"); await _wait(1.0); main.player.invuln = 1e9
	var covered := {}
	for id in ids:
		main.guns.switch_to(id); await _wait(0.6)
		main.guns.ads_held = true; await _wait(1.0)
		var a := get_viewport().get_texture().get_image()
		main.view.visible = false; await _frames(3)
		var b := get_viewport().get_texture().get_image(); main.view.visible = true
		covered[id] = snappedf(_differs(a, b), 0.001)
		if id == "rifle": await _lens_check()
		main.guns.ads_held = false; await _wait(0.4)
	check("aimed all the way, no gun hides what you aim at: the middle of the screen looks the same with the gun as without it, for every gun of stage 1",
		covered.values().all(func(v): return v <= 0.01), covered)
	main.guns.ads_held = false; await _bar_check()
	await _heat_check()
	await _laser_light_check()
	await _toy_glare_check()
	check("whatever names no font of its own (a drop-down's list, a tooltip) is drawn in the game's body font, which has the Korean (on the web, with no system fonts behind Godot's own, it came out as boxes)",
		ThemeDB.fallback_font == main.f_body and main.f_body.has_char("총".unicode_at(0)) and main.f_body.has_char("탄".unicode_at(0)))
	main.to_menu(); Store.save = keep_save; Store.settings = keep_settings; Store.persist(); Store.persist_settings()
	print("ALL OK" if fails == 0 else "%d FAILED" % fails)
	get_tree().quit(1 if fails > 0 else 0)

## the health bars, as drawn: an enemy at 60 % seven metres ahead, looked at from the north, east, south and west: along its
## bar, the colour runs unbroken from its left end to 60 % of it (no marks at the quarters: 1.26.5) and the rest is dark (the
## old bars' colour ran from the right seen from the south, and hid behind the bar's own dark from the east and the west)
func _bar_check() -> void:
	main.command("start 1"); await _wait(0.6); main.player.invuln = 1e9; main.hold = true; main.hud.visible = false; HpBar.clear()
	var en = main.enemies; var p: Vector3 = main.player.pos; var e = null
	for q in en.list:
		if q.alive and not q.boss and e == null: e = q
		elif q.alive: q.pos += Vector3(400, 0, 400); q.g.position = q.pos; q.bar.visible = false
	var cam: Camera3D = main.cam; var out := {}; var ok := true
	for d: Array in [["north", 0.0], ["east", -PI / 2], ["south", PI], ["west", PI / 2]]:
		var yaw: float = d[1]; var fwd := Vector3(-sin(yaw), 0, -cos(yaw))
		e.pos = p + fwd * 7.0; e.pos.y = Phys.ground_at(e.pos.x, 2.0, e.pos.z, 0.4); e.g.position = e.pos; e.g.visible = true
		e.hp = e.max_hp * 0.6; e.bar.visible = true; e.bar.position = e.pos + Vector3(0, e.H + 0.4 * e.scale, 0); e.bar.reset(0.6)
		main.player.yaw = yaw; main.player.pitch = 0.0; main.player.update(0.0, cam, 0.0)
		await _frames(4)
		var img := get_viewport().get_texture().get_image(); var sc := Vector2(img.get_size()) / cam.get_viewport().get_visible_rect().size
		var t: Transform3D = e.bar.pivot.global_transform; var row := []
		var lit := 0; var dark := 0
		for q: float in [0.06, 0.15, 0.25, 0.34, 0.42, 0.5, 0.54, 0.67, 0.75, 0.84, 0.93]:   # (along the inside, the quarters too: nothing marks them)
			var at := cam.unproject_position(t * Vector3(-HpBar.W * 0.5 + HpBar.BX + q * (HpBar.W - 2.0 * HpBar.BX), HpBar.H * 0.5, 0)) * sc
			var c := img.get_pixelv(Vector2i(at.round()))
			var red := c.r > 0.5 and c.r > c.g + 0.2 and c.r > c.b + 0.15; var black := c.r + c.g + c.b < 0.45
			row.push_back("R" if red else ("." if black else "?"))
			if q < 0.6: lit += int(red)
			else: dark += int(black)
		out[d[0]] = "".join(row); ok = ok and lit == 7 and dark == 4
	main.hold = false; main.hud.visible = true
	check("the health bars as drawn: an enemy at 60 %, looked at from the north, east, south and west, its bar coloured from the left end to 60 % with no marks at the quarters, and dark beyond, every way", ok, out)

## the machine gun's heat bar, as drawn (1.34.0): warm in your hands, low in the middle of the screen; its bright part yellow going
## orange at 25°C, an orange-red at 85°C (the rest of it dark), a bright red when it jams at 100 (since 1.45.0; the shares 0.25, 0.85, 1 of it)
func _heat_check() -> void:
	main.command("start 1"); await _wait(0.6); main.player.invuln = 1e9
	main.guns.switch_to("lmg"); await _wait(0.8)
	var s: Dictionary = main.guns.wstate.lmg; var out := {}; var ok: bool = main.guns.cur == "lmg"
	for d: Array in [["25", 0.25, false], ["85", 0.85, false], ["jam", 1.0, true]]:
		s.heat = d[1]; s.cool_t = 99.0; s.hot = d[2]; s.hot_t = 0.0
		await _wait(0.3)
		var img := get_viewport().get_texture().get_image(); var vs: Vector2 = main.hud.size; var sc := Vector2(img.get_size()) / vs
		var r: Rect2 = main.hudd.heat_where(vs, main.look_mode == "touch")
		var c := img.get_pixelv(Vector2i(((r.position + Vector2(r.size.x * 0.12, r.size.y * 0.5)) * sc).round()))
		var e := img.get_pixelv(Vector2i(((r.position + Vector2(r.size.x * 0.97, r.size.y * 0.5)) * sc).round()))
		var good := false
		if d[0] == "25": good = c.r > 0.9 and c.g > 0.6 and c.b < 0.3 and e.r + e.g + e.b < c.r + c.g + c.b - 0.3
		elif d[0] == "85": good = c.r > 0.9 and c.g > 0.2 and c.g < 0.45 and c.b < 0.2 and e.r + e.g + e.b < c.r + c.g + c.b - 0.3
		else: good = c.r > 0.5 and c.r > c.g + 0.3 and c.r > c.b + 0.3
		out[d[0]] = [c.to_html(false), e.to_html(false)]; ok = ok and good and r.position.y > vs.y * 0.8 and absf(r.get_center().x - vs.x / 2.0) < 1.0
	s.heat = 0.0; s.hot = false; s.cool_t = 0.0
	check("the machine gun's heat bar as drawn: low in the middle of the screen, its bright part yellow going orange at 25°C, orange-red at 85°C with the rest of it dark, a bright red when it jams at 100", ok, out)

## 응애's laser pointer rifle's light (1.54.0): held down, its burst lights your hands and round you green, and each shot's light
## dies away green too (it went the warm orange of a gun's flash as it faded, between the shots and after the burst)
func _laser_light_check() -> void:
	Store.save.owned = ["laser"]; Store.save.loadout = ["laser", "pistol", null, null, null, null, null]
	main.command("start 1"); await _wait(0.6); main.player.invuln = 1e9
	main.guns.switch_to("laser"); await _wait(0.8)
	var fl: OmniLight3D = main.flash_light; var lit := 0; var warm := 0; var seen := []; var m0: int = int(main.guns.st().mag)
	main.guns.trigger = true
	for i in 90:   # (held for 30 frames, then its light dying away)
		if i == 30: main.guns.trigger = false
		await _frames(1)
		if fl.light_energy > 0.05:
			lit += 1
			if not (fl.light_color.g > fl.light_color.r + 0.3): warm += 1; seen.push_back(fl.light_color.to_html(false))
	main.guns.trigger = false
	var shots: int = m0 - int(main.guns.st().mag)
	check("응애's laser rifle: held down, its burst (%d shots) lights what is round you green, and each shot's light dies away green too, never a gun flash's warm orange" % shots,
		main.guns.cur == "laser" and shots >= 3 and lit >= 3 and warm == 0, [main.guns.cur, shots, lit, warm, seen.slice(0, 4)])

## stage 5 not dazzling (1.34.1, the owner's): from where you start, over the lower bunk and on the upper bunk, hardly anything on
## the screen comes out near white (it was a sixth, a third and two thirds: the sun on every pale thing), and the room is still a
## bright one
func _toy_glare_check() -> void:
	Store.settings.toyMode = "sweep"; main.command("start 9"); await _wait(2.0); main.player.invuln = 1e9; main.command("hudoff")
	var out := {}; var ok := true
	for v: Array in [["start", "0 1.7 56 0 0"], ["lower bunk", "-6 10 40 -0.75 -0.15"], ["upper bunk", "36 31 2 1.9 -0.25"]]:
		main.command("cam " + str(v[1])); await _frames(20)
		var img := get_viewport().get_texture().get_image(); var n := 0; var white := 0; var sum := 0.0
		for y in range(0, img.get_height(), 4):
			for x in range(0, img.get_width(), 4):
				var c := img.get_pixel(x, y); var l := 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b; n += 1; sum += l
				if l > 0.92: white += 1
		var wf := float(white) / n; var mean := sum / n
		out[v[0]] = [snappedf(wf * 100.0, 0.1), snappedf(mean, 0.001)]; ok = ok and wf < 0.03 and mean > 0.45 and mean < 0.9
	main.hud.visible = true; main.view.visible = true   # (what hudoff hid)
	check("stage 5 is no longer dazzling: from the start, over the lower bunk and on the upper bunk under 3% of the screen near white, and still a bright room (% near white, mean brightness)", ok, out)

## the rifle aimed (the world zoomed to 42 degrees): two points of it fall on the screen just where a camera at the hip's angle
## of view, with no zoom, would put them
func _lens_check() -> void:
	var cam: Camera3D = main.cam; var g: Node3D = main.gun_models.rifle
	var ref := Camera3D.new(); cam.get_parent().add_child(ref); ref.global_transform = cam.global_transform; ref.fov = main.base_fov; ref.near = cam.near; ref.far = cam.far
	var off := []
	for i: int in [0, g.get_child_count() - 1]:
		var mi: Node3D = g.get_child(i)
		var plain: Vector3 = cam.global_transform * (main.view.transform * g.transform * mi.transform).origin   # (where it is held, before the lens)
		off.push_back(snappedf(cam.unproject_position(mi.global_position).distance_to(ref.unproject_position(plain)), 0.01))
	ref.free()
	check("aimed, the world zooms but the gun in your hands is drawn as at the hip's angle of view (the rifle: %.0f degrees of view, %.0f for the gun)" % [cam.fov, main.base_fov],
		cam.fov < main.base_fov - 20.0 and off.all(func(d): return d < 0.5), off)
