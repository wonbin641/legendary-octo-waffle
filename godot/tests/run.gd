extends Node
## Checks the port against numbers taken from the browser game (tests/dump_reference.js writes reference_stage1.json).
## Run: godot --headless --path godot res://tests/run.tscn

var fails := 0

## stands in for a control when the checks draw the tactical map: keeps the round marks and the words
class MapRec:
	var circles: Array = []
	var texts: Array = []
	var lines: Array = []
	func draw_rect(_r: Rect2, _c: Color, _f := true, _w := -1.0, _aa := false) -> void: pass
	func draw_circle(p: Vector2, r: float, c: Color, _f := true, _w := -1.0, _aa := false) -> void: circles.push_back([p, r, c])
	func draw_arc(_c: Vector2, _r: float, _a0: float, _a1: float, _n: int, _col: Color, _w := -1.0, _aa := false) -> void: pass
	func draw_line(a: Vector2, b: Vector2, c: Color, w := -1.0, _aa := false) -> void: lines.push_back([a, b, c, w])
	func draw_dashed_line(_a: Vector2, _b: Vector2, _c: Color, _w := -1.0, _d := 2.0, _al := true, _aa := false) -> void: pass
	func draw_polyline(_p: PackedVector2Array, _c: Color, _w := -1.0, _aa := false) -> void: pass
	func draw_polygon(_p: PackedVector2Array, _c: PackedColorArray, _uv := PackedVector2Array(), _t = null) -> void: pass
	func draw_colored_polygon(_p: PackedVector2Array, _c: Color, _uv := PackedVector2Array(), _t = null) -> void: pass
	func draw_string(_f: Font, _p: Vector2, t: String, _a := 0, _w := -1.0, _s := 16, _m := Color.WHITE) -> void: texts.push_back(t)
	func draw_string_outline(_f: Font, _p: Vector2, _t: String, _a := 0, _w := -1.0, _s := 16, _o := 1, _m := Color.WHITE) -> void: pass
	## the enemy marks at a 600-pixel map: dots of 3.2, 4.2 and 5.5, the boss's 7
	func dots() -> int:
		var n := 0
		for c: Array in circles:
			var r: float = c[1]
			var col: Color = c[2]
			if (absf(r - 3.2) < 1e-3 or absf(r - 4.2) < 1e-3 or absf(r - 5.5) < 1e-3 or absf(r - 7.0) < 1e-3) and col.a > 0.4 and not col.is_equal_approx(Color(58 / 255.0, 74 / 255.0, 34 / 255.0, 0.85)): n += 1   # (not a tree)
		return n
## stands in for the control the fight's screen is drawn on: keeps what was drawn (the words and the font they were in,
## the round marks, the boxes and the rounded pieces) and counts the rest
class DrawRec:
	var size := Vector2(1280, 720)
	var texts: Array = []      # [words, font, size, colour]
	var circles: Array = []    # [middle, radius, colour]
	var rects: Array = []      # [rectangle, colour]
	var boxes: Array = []      # [style box, rectangle]
	var blits: Array = []      # rectangles cut from a picture: [rectangle, the part cut, colour, the picture]
	var order := ""            # "b" for a rectangle off a picture, "t" for words, in the order drawn
	var polys := 0; var lines := 0; var arcs := 0; var xforms := 0; var textures := 0
	func draw_rect(r: Rect2, c: Color, _f := true, _w := -1.0, _aa := false) -> void: rects.push_back([r, c])
	func draw_circle(p: Vector2, r: float, c: Color, _f := true, _w := -1.0, _aa := false) -> void: circles.push_back([p, r, c])
	func draw_arc(_c: Vector2, _r: float, _a0: float, _a1: float, _n: int, _col: Color, _w := -1.0, _aa := false) -> void: arcs += 1
	var line_cols: Array = []  # each line's colour, in the order drawn
	func draw_line(_a: Vector2, _b: Vector2, c: Color, _w := -1.0, _aa := false) -> void: lines += 1; line_cols.push_back(c)
	func draw_dashed_line(_a: Vector2, _b: Vector2, _c: Color, _w := -1.0, _d := 2.0, _al := true, _aa := false) -> void: lines += 1
	func draw_polyline(_p: PackedVector2Array, _c: Color, _w := -1.0, _aa := false) -> void: lines += 1
	func draw_polyline_colors(_p: PackedVector2Array, _c: PackedColorArray, _w := -1.0, _aa := false) -> void: lines += 1
	func draw_polygon(_p: PackedVector2Array, _c: PackedColorArray, _uv := PackedVector2Array(), _t = null) -> void: polys += 1
	func draw_colored_polygon(_p: PackedVector2Array, _c: Color, _uv := PackedVector2Array(), _t = null) -> void: polys += 1
	func draw_string(f: Font, _p: Vector2, t: String, _a := 0, _w := -1.0, sz := 16, m := Color.WHITE) -> void: texts.push_back([t, f, sz, m]); order += "t"
	func draw_string_outline(_f: Font, _p: Vector2, _t: String, _a := 0, _w := -1.0, _s := 16, _o := 1, _m := Color.WHITE) -> void: pass
	func draw_style_box(sb: StyleBox, r: Rect2) -> void: boxes.push_back([sb, r])
	func draw_texture_rect(t: Texture2D, r: Rect2, _tile: bool, m := Color.WHITE, _tr := false) -> void: textures += 1; blits.push_back([r, Rect2(), m, t]); order += "b"
	func draw_texture_rect_region(t: Texture2D, r: Rect2, src: Rect2, m := Color.WHITE, _tr := false, _clip := true) -> void: textures += 1; blits.push_back([r, src, m, t]); order += "b"
	func draw_set_transform(_p: Vector2, _r := 0.0, _s := Vector2.ONE) -> void: xforms += 1
	func draw_set_transform_matrix(_x: Transform2D) -> void: xforms += 1
	func has(t: String) -> bool: return texts.any(func(q): return q[0] == t)
	## the sheet's pieces put down: a named shape (in a colour, if given), a picture
	func spr_of(name: String, c = null) -> int: return blits.filter(func(q): return q[1] == ToyKit.SPR[name] and (c == null or (q[2] as Color).is_equal_approx(c))).size()
	func tex_of(t: Texture2D) -> int: return blits.filter(func(q): return q[3] == t).size()
	## how many times the drawing went from shapes to words or back (each is a call of its own to the renderer)
	func switches() -> int:
		var n := 0
		for i in range(1, order.length()):
			if order[i] != order[i - 1]: n += 1
		return n

## stands in for Main where the fight's screen asks it things: the game's parts, the fonts, the look mode, the phone's edges
class HudMain:
	var game: Game; var player: Player; var guns: Guns; var enemies: Enemies; var world: World; var loot; var proj; var cam: Camera3D; var hud = null
	var state := "playing"; var time := 0.0; var look_mode := "mouse"; var safe_in := [0.0, 0.0, 0.0, 0.0]
	var f_title: Font; var f_body: Font; var f_bold: Font; var f_mono: Font
	func key_hint() -> String: return ""
	func get_process_delta_time() -> float: return 1.0 / 60.0

func check(name: String, ok: bool, info = "") -> void:
	print(("ok   " if ok else "FAIL ") + name + ((" " + str(info)) if str(info) != "" else ""))
	if not ok: fails += 1

## the state the checks share put back to a fresh player's: the save and settings (in memory only), the stage's locks on
## what you carry, the specks' exposure and colour cache, the sound and music volumes. At the start, and between blocks of
## checks that each set up what they need on top of it
func reset_test_state() -> void:
	Store.save = Store.save0(); Store.money_lock = null; Store.own_lock = null; Store.ivory_lock = null
	Store.settings = Store.settings0(false); Store.settings.toyMode = "sweep"
	Fx.exposure = 1.15; Fx._shown.clear(); Snd.volume = 0.7; Music.volume = 0.7

func _ready() -> void:
	Store.ephemeral = true   # (nothing the checks write reaches this machine's own save and settings)
	Cloud.mute()   # (whoever is signed in on this machine: the checks' saves go to no account)
	reset_test_state()   # (whatever this machine kept from playing: the checks start from a fresh player)
	var ref: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/reference_stage1.json"))
	var r := World.Rng.new(7)
	var got := [r.next(), r.next(), r.next(), r.next()]; var want := [0.011704753153026104, 0.06195825757458806, 0.97690763277933, 0.6990287057124078]
	var same_rng := true
	for i in 4: same_rng = same_rng and absf(got[i] - want[i]) < 1e-15
	check("seeded random numbers match the browser's", same_rng, got)
	var w := World.new(); add_child(w); w.build_stage(1)
	check("world size and navigation grid", Phys.HALF == ref.half and Phys.nav_n == int(ref.nav.n) and Phys.nav_cs == ref.nav.cs)
	check("collider count", Phys.colliders.size() == ref.colliders.size(), "%d / %d" % [Phys.colliders.size(), ref.colliders.size()])
	var bad := 0; var first := ""
	for i in mini(Phys.colliders.size(), ref.colliders.size()):
		var b = Phys.colliders[i]; var q: Array = ref.colliders[i]; var v := [b.minx, b.miny, b.minz, b.maxx, b.maxy, b.maxz]
		var same: bool = b.kind == q[6]
		for k in 6: same = same and absf(v[k] - q[k]) < 2e-6
		if not same:
			bad += 1
			if first == "": first = "#%d %s vs %s" % [i, str(v), str(q)]
	check("every collider stands where the browser game has it", bad == 0, first)
	bad = 0
	for i in mini(w.crates.size(), ref.crates.size()):
		if absf(w.crates[i].x - ref.crates[i][0]) > 2e-6 or absf(w.crates[i].z - ref.crates[i][1]) > 2e-6: bad += 1
	check("40 crates in the same places", w.crates.size() == ref.crates.size() and bad == 0)
	var blocked := 0; var h := 0
	for i in Phys.nav_blocked.size():
		if Phys.nav_blocked[i] != 0: blocked += 1; h = (h * 31 + i) % 1000000007
	check("navigation grid is identical", blocked == int(ref.navBlocked) and h == int(ref.navHash), "%d cells" % blocked)
	# the flow field leads to the player from every spawn
	Phys.update_flow(0, 6); var reach := 0
	for s in w.spawns:
		if Phys.flow_dir(s.x, s.z) != Vector2.ZERO: reach += 1
	check("every spawn point has a path to the player", reach == w.spawns.size() and reach >= 12, "%d of %d" % [reach, w.spawns.size()])
	# a crate breaking: patching the grid round it gives the same grid as rebuilding it all
	var c = w.crates[5]; Phys.remove_collider(c.b); Phys.nav_patch(c.b.minx, c.b.minz, c.b.maxx, c.b.maxz)
	var patched: PackedByteArray = Phys.nav_blocked.duplicate(); var patched_p: PackedByteArray = Phys._pblk.duplicate(); var patched_d: PackedInt32Array = Phys._pdist0.duplicate(); Phys.build_nav()
	check("patching the grid after a crate breaks equals a full rebuild (the grid, and the walled one with the starting field the search walks on)", patched == Phys.nav_blocked and patched_p == Phys._pblk and patched_d == Phys._pdist0)
	Phys.add_collider(c.b.minx, c.b.miny, c.b.minz, c.b.maxx, c.b.maxy, c.b.maxz, "wood"); Phys.build_nav()
	# rays
	check("a ray down the open lane hits nothing for 20 m", not Phys.raycast_static(Vector3(0, 1.6, 6), Vector3(0, 0, -1).normalized(), 8.0))
	check("a ray at the west wall stops on it", Phys.raycast_static(Vector3(-60, 1.6, -11), Vector3(-1, 0, 0), 30.0) and absf(Phys.rh_t - 7.0) < 0.01 and Phys.rh_n == Vector3(1, 0, 0), Phys.rh_t)
	# movement: the same key presses give the same end position
	var keymap := {"KeyW": [1, 0], "KeyS": [-1, 0], "KeyD": [0, 1], "KeyA": [0, -1]}
	for run in ref.runs:
		var p := Player.new(); p.reset(run.at[0], run.at[2], run.yaw)
		for k in run.keys:
			if keymap.has(k): p.in_f += keymap[k][0]; p.in_s += keymap[k][1]
			if k == "ShiftLeft": p.in_run = true
		if run.get("jump", false): p.jump_buf = 0.15
		for i in roundi(run.sec * 30): p.update(1.0 / 30.0, null, 0.0)
		var e := Vector3(run.end[0], run.end[1], run.end[2])
		check("move: " + run.name, p.pos.distance_to(e) < 1e-4 and p.grounded == run.grounded, "%s (browser %s)" % [str(p.pos), str(e)])
	# a stage (and coming back in a team battle) starts the stride afresh. It ran on from the stage before: the first footstep,
	# and the random number its sound takes, came sooner or later after how far you had walked there
	var sp_p := Player.new(); sp_p.step_phase = 37.0; sp_p.step_dist = 1.7; sp_p.sprint_blend = 0.8; sp_p.reset(0, 0, 0)
	check("a start puts the stride back to its beginning: no step phase, step distance or sprint lean carried over", sp_p.step_phase == 0.0 and sp_p.step_dist == 0.0 and sp_p.sprint_blend == 0.0, [sp_p.step_phase, sp_p.step_dist, sp_p.sprint_blend])
	# ---------------- weapons ----------------
	var nbad := 0; var which := ""
	# numbers the owner of this port set apart from the browser game's: tests/balance_overrides.json (with the browser game's own beside them):
	# the rocket's price and rental, the machine gun's box of 120 (1.43.3)
	var overrides: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/balance_overrides.json"))
	for id in ref.weapons:
		var a: Dictionary = ref.weapons[id]; var b: Dictionary = Weapons.LIST.get(id, {}); var ow: Dictionary = overrides.weapons.get(id, {})
		for k in a:
			if k == "rent" or k == "noise" or k == "parts": continue   # set while playing by the attachments (stage 6 of the port)
			var av = a[k]; var bv = b.get(k)
			if k == "reserve" and str(av) == "inf": av = INF
			if ow.has(k): av = ow[k]   # (the owner's number in the place of the browser game's)
			if k == "note" and overrides.get("notes", {}).has(id): av = overrides.notes[id].note   # (words the owner changed with a rule: the machine gun's heat)
			var same := false
			if av is Array: same = bv is Array and av.size() == bv.size() and absf(av[0] - bv[0]) < 1e-9 and absf(av[1] - bv[1]) < 1e-9
			elif av is float or av is int: same = (bv is float or bv is int) and (av == bv or absf(av - bv) < 1e-9)
			else: same = av == bv
			if not same: nbad += 1; which += " %s.%s" % [id, k]
		if Weapons.rent(id) != (int(ow.rent) if ow.has("rent") else int(a.rent)): nbad += 1; which += " %s.rent" % id
	check("all 8 weapons have the browser game's numbers and wording (the owner's where tests/balance_overrides.json sets them)", nbad == 0 and ref.weapons.size() == Weapons.LIST.size(), which)
	var cam := Camera3D.new(); cam.rotation_order = EULER_ORDER_YXZ; add_child(cam)
	var pl := Player.new(); var en := Enemies.new(); add_child(en); var pr := Proj.new(); add_child(pr); en.player = pl; en.proj = pr; en.cam = cam
	var g := Guns.new(); g.player = pl; g.cam = cam; g.world = w; g.enemies = en; g.proj = pr; g.auto_reload = false
	pr.player = pl; pr.world = w; pr.enemies = en
	var all: Array = Weapons.ORDER.duplicate()
	var step := func(sec: float) -> void:
		for i in roundi(sec * 30): g.update(1.0 / 30.0); pl.update(1.0 / 30.0, cam, 0.0); pr.update(1.0 / 30.0)
	for f in ref.fire:
		g.reset(all); pl.reset(0, 6, 0); pl.pitch = 1.2; pl.update(0.0, cam, 0.0); g.cur = f.id; g.cooldown = 0.0
		g.trigger = true; g.trigger_edge = true; step.call(f.sec); g.trigger = false
		var s2: Dictionary = g.wstate[f.id]
		var res_ok: bool = (s2.reserve == INF) if str(f.reserve) == "inf" else (s2.reserve == int(f.reserve))
		var want_mag := int(f.mag); var want_hot: bool = f.hot; var want_rl: bool = f.reloading; var why := ""
		if f.id == "lmg":   # (the owner's heat rule since 1.34.0, where the browser game emptied its box of 240 in one go and overheated; its box of 120 since
			# 1.43.3 and the jam at 100°C since 1.45.0: at this step's 15 shots a second the 100th shot jams it at 6.7 s, 20 left in the box; free again at
			# 12.7 s, cold, the trigger still held fires those 20 (the box empty at 14 s) and starts the reload (5.2 s): at 17 s still reloading, the box
			# empty, the 1200 untouched, not jammed)
			want_mag = 0; want_hot = false; want_rl = true; why = " (the machine gun as the owner's rules have it: a six-second jam at 100°C since 1.45.0 (120 from 1.34.0), a box of 120 since 1.43.3, then the reload)"
		check("hold the trigger %d s: %s%s" % [f.sec, f.id, why], s2.mag == want_mag and res_ok and (g.reload_t > 0.0) == want_rl and s2.hot == want_hot,
			"mag %d reserve %s reloading %s hot %s (browser %s)" % [s2.mag, str(s2.reserve), str(g.reload_t > 0.0), str(s2.hot), JSON.stringify(f)])
	# the machine gun's heat (1.34.0, the owner's rule): 1°C a shot; at 100 (since 1.45.0; 120 before) it jams for six seconds, neither firing nor reloading; off the
	# trigger it cools 40°C a second; another gun in the hands and it is cold again, jam and all
	var lmg_box := int(Weapons.LIST.lmg.mag)   # (120 since 1.43.3, the owner's rule; the browser game's box held 240)
	g.reset(all); pl.reset(0, 6, 0); pl.pitch = 1.2; pl.update(0.0, cam, 0.0); g.cur = "lmg"; g.cooldown = 0.0
	var lh_fresh := [int(g.wstate.lmg.mag), g.wstate.lmg.reserve]; g.trigger = true; step.call(4.0); g.trigger = false
	var lh_shots := lmg_box - int(g.wstate.lmg.mag); var lh_deg := g.heat_deg()
	step.call(0.5); var lh_a := g.heat_deg(); step.call(0.5); var lh_b := g.heat_deg()
	check("the machine gun heats 1°C a shot (to 100, the owner's since 1.45.0); off the trigger it cools 40°C a second",
		lh_shots > 20 and absf(lh_deg - float(lh_shots)) < 1e-3 and absf((lh_a - lh_b) - Guns.HEAT_COOL * 0.5) < 0.05 and Guns.HEAT_COOL == 40.0 and Guns.HEAT_MAX == 100.0 and not g.wstate.lmg.hot, [lh_shots, lh_deg, lh_a, lh_b])
	g.switch_to("pistol"); step.call(0.5); var lh_away := g.heat_deg(); g.switch_to("lmg"); step.call(0.5); var lh_back := g.heat_deg()
	g.wstate.lmg.mag = lmg_box; var lh_m0 := int(g.wstate.lmg.mag); var lh_n := 0; g.trigger = true
	while not g.wstate.lmg.hot and lh_n < 900: step.call(1.0 / 30.0); lh_n += 1
	var lh_jam := lh_m0 - int(g.wstate.lmg.mag); var lh_left := int(g.wstate.lmg.mag)   # (a full box in one go: its 100th shot jams it, 20 left in it)
	g.wstate.lmg.mag = 40   # (rounds put in by hand: it is the heat that holds it, not the empty box; and a box not full, that a reload would fill)
	var lh_m1 := int(g.wstate.lmg.mag); step.call(1.0); var lh_held := lh_m1 - int(g.wstate.lmg.mag)
	g.trigger = false; g.start_reload(); var lh_noreload: bool = g.reload_t == 0.0
	step.call(4.8); var lh_still: bool = g.wstate.lmg.hot; var lh_cold := g.heat_deg(); step.call(0.4); var lh_free: bool = not g.wstate.lmg.hot
	check("at 100°C (the owner's since 1.45.0; 120 before), 100 shots from cold (a full box of 120 in one go: 20 left in it), the machine gun jams for six seconds: no shot while the trigger is held and no reloading; it is cold long before the jam is over, and free after it",
		lh_away == 0.0 and lh_back == 0.0 and lh_jam == 100 and lh_left == lmg_box - 100 and lh_held == 0 and lh_noreload and lh_still and lh_cold == 0.0 and lh_free and Guns.JAM_T == 6.0, [lh_away, lh_back, lh_jam, lh_left, lh_held, lh_noreload, lh_still, lh_cold, lh_free])
	g.wstate.lmg.mag = lmg_box; g.trigger = true; lh_n = 0
	while not g.wstate.lmg.hot and lh_n < 900: step.call(1.0 / 30.0); lh_n += 1
	g.trigger = false; var lh_jam2: bool = g.wstate.lmg.hot; g.wstate.lmg.mag = 40   # (rounds by hand again)
	g.switch_to("pistol"); step.call(0.5); g.switch_to("lmg"); step.call(0.5)
	var lh_m2 := int(g.wstate.lmg.mag); g.trigger = true; step.call(0.5); g.trigger = false; var lh_after := lh_m2 - int(g.wstate.lmg.mag)
	check("jammed, another gun in the hands and back, and the machine gun is cold and fires again at once",
		lh_jam2 and lh_after > 3 and absf(g.heat_deg() - float(lh_after)) < 1e-3, [lh_jam2, lh_after, g.heat_deg()])
	g.wstate.lmg.mag = 0; g.start_reload()
	step.call(5.3); check("the machine gun's reload takes 5.2 s and fills the box: 120 from the 1200", g.reload_t == 0.0 and g.wstate.lmg.mag == 120 and g.wstate.lmg.reserve == 1080, [g.wstate.lmg.mag, g.wstate.lmg.reserve])
	check("the machine gun's box holds 120 (1.43.3, the owner's rule; the browser game's 240): a fresh one 120 and 1200 more, and its words say so",
		lmg_box == 120 and int(lh_fresh[0]) == 120 and float(lh_fresh[1]) == 1200.0 and str(Weapons.LIST.lmg.note).begins_with("탄창 120발 · "), [lmg_box, lh_fresh, Weapons.LIST.lmg.note])
	# (1.43.3: when the box's last shot is the one that jams it, the reload an emptied gun takes by itself a quarter second on waits the jam out, and
	# comes then; since 1.45.0 a full box jams at its 100th, so here the box has 100 left, fired in one go from cold)
	g.reset(all); pl.reset(0, 6, 0); pl.pitch = 1.2; pl.update(0.0, cam, 0.0); g.cur = "lmg"; g.cooldown = 0.0; g.wstate.lmg.mag = 100; g.trigger = true; lh_n = 0
	g.auto_reload = true   # (as in the game: these checks run with it off, so that a box empties and stays empty, and get it back off after this one)
	while not g.wstate.lmg.hot and lh_n < 900: step.call(1.0 / 30.0); lh_n += 1
	g.trigger = false; var ar_shots := 100 - int(g.wstate.lmg.mag); step.call(1.0); var ar_wait: bool = g.wstate.lmg.hot and g.reload_t == 0.0 and g.wstate.lmg.mag == 0
	step.call(4.8); var ar_still: bool = g.wstate.lmg.hot and g.reload_t == 0.0; step.call(0.4); var ar_on: bool = not g.wstate.lmg.hot and g.reload_t > 0.0
	step.call(5.3)
	check("100 left in the box, fired in one go from cold: its last shot jams the machine gun, the reload waits out the six seconds and then comes by itself (5.2 s), the box full again",
		ar_shots == 100 and ar_wait and ar_still and ar_on and g.reload_t == 0.0 and g.wstate.lmg.mag == 120 and g.wstate.lmg.reserve == 1080 and not g.wstate.lmg.hot, [ar_shots, ar_wait, ar_still, ar_on, g.wstate.lmg.mag, g.wstate.lmg.reserve])
	g.auto_reload = false
	var hb0 := Hud.heat_color(0.0); var hb5 := Hud.heat_color(0.5); var hb1 := Hud.heat_color(1.0); var hbr := Hud.heat_rect(Vector2(1280, 720), false); var hbt := Hud.heat_rect(Vector2(900, 405), true)
	check("the machine gun's heat bar: a third of the screen wide, at the bottom middle (a phone's too); yellow when cool, orange halfway, a bright red at 100°C",
		hb0.is_equal_approx(Color("ffd21f")) and hb1.is_equal_approx(Color("ff1006")) and hb5.r > 0.99 and hb5.g > 0.45 and hb5.g < 0.65 and hb5.b < 0.12
		and absf(hbr.size.x - 1280.0 / 3.0) < 0.01 and absf(hbr.get_center().x - 640.0) < 0.01 and hbr.end.y <= 720.0 - 18.0 and hbr.position.y > 680.0
		and absf(hbt.size.x - 300.0) < 0.01 and absf(hbt.get_center().x - 450.0) < 0.01 and hbt.end.y <= 405.0 - 12.0, [hb0, hb5, hb1, hbr, hbt])
	# ...and lifted clear of whatever else lies low in the middle: a long row of the chips of what you carry; a phone's alchemist's
	# bomb (or the soda cans, the rune altar) at the bottom; riding, the two pills one over the other; nothing near, and it stays put
	var hbp_desk := Vector2(1280, 720); var hbp_ph := Vector2(914.3, 411.4)
	var hbp_chips := Rect2(16, 720 - 18 - 18, 560, 18); var hbp_flask := Rect2(392, hbp_ph.y - 16 - 46, 130, 46)
	var hbp_car := Rect2(370, hbp_ph.y - 16 - 50, 175, 50); var hbp_off := Rect2(420, hbp_ph.y - 76 - 40, 75, 40)
	var hbp0 := Hud.heat_place(hbp_desk, false, [Rect2(0, 0, 40, 40), Rect2(1200, 600, 60, 100)]); var hbp1 := Hud.heat_place(hbp_desk, false, [hbp_chips])
	var hbp2 := Hud.heat_place(hbp_ph, true, [hbp_flask]); var hbp3 := Hud.heat_place(hbp_ph, true, [hbp_car, hbp_off])
	var hbp_clear := func(hbp_r: Rect2, hbp_av: Array) -> bool:
		var hbp_foot := Rect2(hbp_r.position.x, hbp_r.position.y - 26.0, hbp_r.size.x + 52.0, hbp_r.size.y + 26.0)
		return hbp_av.all(func(hbp_q: Rect2) -> bool: return not hbp_q.intersects(hbp_foot)) and absf(hbp_r.get_center().x - (hbp_desk.x if hbp_r.size.x > 400.0 else hbp_ph.x) / 2.0) < 0.01
	check("the heat bar keeps clear of what else lies low in the middle: lifted over a long row of carried things' chips, a phone's alchemist's bomb, and the riding pills one over the other; otherwise where it was",
		hbp0 == Hud.heat_rect(hbp_desk, false) and hbp_clear.call(hbp1, [hbp_chips]) and hbp1.end.y > 720.0 - 60.0 and hbp_clear.call(hbp2, [hbp_flask]) and hbp2.end.y > hbp_ph.y - 80.0
		and hbp_clear.call(hbp3, [hbp_car, hbp_off]) and hbp3.end.y < hbp_off.position.y and hbp3.position.y > hbp_ph.y * 0.5, [hbp0, hbp1, hbp2, hbp3])
	# reload and switch timing
	g.reset(all); g.wstate.pistol.mag = 3; g.start_reload(); step.call(1.0); var before: int = g.wstate.pistol.mag; step.call(0.2)
	check("the pistol reloads in 1.1 s", before == 3 and g.wstate.pistol.mag == 12)
	g.switch_slot(2); step.call(0.1); var mid := g.cur; step.call(0.3)
	check("switching takes 0.36 s and changes hands half way", mid == "pistol" and g.cur == "rifle" and g.switch_t == 0.0)
	g.cycle(1); step.call(0.4); check("cycling goes to the next gun in the layout", g.cur == "smg")
	# crates: find one with open ground to its south and stand there facing it
	var crate = null
	for c2 in w.crates:
		if not c2.dead and Phys.collide_at(c2.x, 0, c2.z + 2.0, 0.4, 1.7) == null and Phys.collide_at(c2.x, 0, c2.z + 9.0, 0.4, 1.7) == null and Phys.line_of_sight(Vector3(c2.x, 1.6, c2.z + 9.0), Vector3(c2.x, 0.6, c2.z + 0.7)): crate = c2; break
	check("a crate with room in front of it exists", crate != null)
	var face := func(c9: Dictionary, dist: float) -> void:
		pl.reset(c9.x, c9.z + dist, 0.0); pl.pitch = -atan2(1.62 - 0.6, dist - 0.6); pl.update(0.0, cam, 0.0); g.reset(all)
	face.call(crate, 2.0); g.cur = "pistol"; g.trigger = true; g.trigger_edge = true; step.call(0.1); g.trigger = false
	check("one pistol round (34) leaves a crate (45) standing", not crate.dead and absf(crate.hp - 11.0) < 0.01, crate.hp)
	step.call(0.2); g.trigger = true; g.trigger_edge = true; step.call(0.3); g.trigger = false
	check("the second round breaks it and its collider goes", crate.dead and not Phys.colliders.has(crate.b))
	# the jab
	crate = null
	for c2 in w.crates:
		if not c2.dead and Phys.collide_at(c2.x, 0, c2.z + 2.0, 0.4, 1.7) == null and Phys.collide_at(c2.x, 0, c2.z + 9.0, 0.4, 1.7) == null and Phys.line_of_sight(Vector3(c2.x, 1.6, c2.z + 9.0), Vector3(c2.x, 0.6, c2.z + 0.7)): crate = c2; break
	face.call(crate, 1.6)
	g.melee_start(); step.call(0.5)
	check("a jab (60) breaks a crate in reach", crate.dead, "hp %s cd %s on %s at %s" % [str(crate.hp), str(g.melee_cd), str(g.melee_on), str(pl.pos)])
	for c2 in w.crates:
		if not c2.dead and Phys.collide_at(c2.x, 0, c2.z + 2.0, 0.4, 1.7) == null and Phys.collide_at(c2.x, 0, c2.z + 3.2, 0.4, 1.7) == null and Phys.collide_at(c2.x, 0, c2.z + 8.0, 0.4, 1.7) == null and Phys.collide_at(c2.x, 0, c2.z + 13.8, 0.4, 1.7) == null \
				and Phys.line_of_sight(Vector3(c2.x, 1.62, c2.z + 13.8), Vector3(c2.x, 0.6, c2.z + 0.7)) and Phys.line_of_sight(Vector3(c2.x, 1.62, c2.z + 8.0), Vector3(c2.x, 0.6, c2.z + 0.7)): crate = c2; break
	face.call(crate, 3.2); g.melee_start(); step.call(0.5)
	check("a jab from 3.2 m does not reach", not crate.dead)
	# touch: auto-fire only within 12 m, auto-jab within reach
	g.look_mode = "touch"; g.auto_fire = true; g.auto_jab = false
	face.call(crate, 13.8); g.look_mode = "touch"; step.call(0.6)
	check("touch auto-fire leaves a crate 13 m away alone", not crate.dead and g.wstate.pistol.mag == 12)
	face.call(crate, 8.0); step.call(0.8)
	check("touch auto-fire shoots a crate 8 m away", crate.dead and g.wstate.pistol.mag < 12, "hp %s mag %s dead %s" % [str(crate.hp), str(g.wstate.pistol.mag), str(crate.dead)])
	for c2 in w.crates:
		if not c2.dead and Phys.collide_at(c2.x, 0, c2.z + 2.0, 0.4, 1.7) == null: crate = c2; break
	g.auto_jab = true; pl.reset(crate.x, crate.z + 2.0, 0.0); pl.update(0.0, cam, 0.0); g.reset(all); step.call(0.6)
	check("touch auto-jab breaks a crate that comes within reach, without a shot", crate.dead and g.wstate.pistol.mag == 12)
	# but not a crate behind a wall: one in reach on the other side of a thin wall is left alone, and taken once nothing is between
	for c2 in w.crates:
		if not c2.dead and Phys.collide_at(c2.x, 0, c2.z + 1.6, 0.4, 1.7) == null: crate = c2; break
	pl.reset(crate.x, crate.z + 1.6, 0.0); pl.update(0.0, cam, 0.0); g.reset(all); g.auto_jab = true
	var aj_wall := Phys.add_collider(crate.x - 1.0, 0, crate.z + 0.75, crate.x + 1.0, 2.5, crate.z + 0.85, "concrete")
	g._auto_crate(); var aj_blocked: bool = not g.melee_on
	Phys.remove_collider(aj_wall); g._auto_crate(); var aj_free: bool = g.melee_on; g.reset(all)
	check("touch auto-jab leaves a crate in reach behind a wall alone (it jabbed through walls), and takes it once nothing is between", aj_blocked and aj_free, [aj_blocked, aj_free])
	g.melee_start(); var ms_on: bool = g.melee_on; g.switch_to("smg"); var ms_pending = g.pending; g.reset(all)
	g.cur = "shotgun"; g._pump_t = 0.3; g.switch_to("pistol"); var ms_pump: float = g._pump_t; g.reset(all)
	check("no changing guns in the middle of a jab; and a gun put away does not pump after it (the shotgun's pump, heard from the next gun)", ms_on and ms_pending == null and ms_pump == -1.0, [ms_on, ms_pending, ms_pump])
	g.look_mode = "lock"; g.auto_fire = false; g.auto_jab = false
	# a grenade: arms after 8 m, blasts crates within 5 m, hurts you on stage 1 when close
	g.reset(all); pl.reset(0, 6, 0); pl.pitch = -0.05; pl.update(0.0, cam, 0.0); g.cur = "gl"; g.cooldown = 0.0
	var alive0 := w.crates.filter(func(c3): return not c3.dead).size()
	g.trigger = true; g.trigger_edge = true; step.call(0.1); g.trigger = false
	check("the launcher sends a grenade on its way", pr.list.size() == 1 and g.wstate.gl.mag == 5)
	step.call(4.0); check("the grenade goes off and is gone", pr.list.is_empty())
	# a rocket fired at the ground at your feet: the blast hurts you
	g.reset(all); pl.reset(0, 6, 0); pl.pitch = -0.7; pl.update(0.0, cam, 0.0); g.cur = "rocket"; g.cooldown = 0.0
	g.trigger = true; g.trigger_edge = true; step.call(1.0); g.trigger = false
	check("a rocket into the ground nearby hurts you (35-100% of 500)", pl.hp < 1000.0 and pl.hp >= 500.0, pl.hp)
	check("one rocket in the tube, eleven carried", Weapons.LIST.rocket.mag == 1 and Weapons.LIST.rocket.reserve == 11)
	# ---------------- a run of stage 1 ----------------
	reset_test_state()
	var fxn := Fx.new(); add_child(fxn); var lt := Loot.new(); add_child(lt); lt.player = pl
	var gm := Game.new(); gm.world = w; gm.player = pl; gm.enemies = en; gm.guns = g; gm.proj = pr; gm.loot = lt; gm.fx = fxn
	en.on_bite = gm.bitten; en.on_poison = gm.poison; en.on_stun = gm.stun
	en.on_kill = gm.on_kill; w.on_crate = gm.on_crate; lt.take = gm.take_loot; lt.open_chest = gm.open_chest; g.auto_reload = true
	var shown := []; gm.on_result = func(kind: String) -> void: shown.push_back(kind)
	gm.begin(1)
	check("stage 1 holds 100 enemies, one of them the boss", en.list.size() == 100 and int(ref.goal) == gm.goal and gm.boss != null and gm.boss.max_hp == 1600.0 and gm.boss.dmg_mul == 1.6)
	bad = 0; first = ""
	for i in mini(en.list.size(), ref.enemies.size()):
		var e2 = en.list[i]; var q: Array = ref.enemies[i]
		if absf(e2.pos.x - q[0]) > 1e-4 or absf(e2.pos.z - q[1]) > 1e-4 or (1 if e2.boss else 0) != int(q[2]) or e2.max_hp != q[3] or absf(e2.scale - q[4]) > 1e-6:
			bad += 1
			if first == "": first = "#%d %s vs %s" % [i, str(e2.pos), str(q)]
	check("every enemy stands where the browser game puts it", bad == 0, first)
	var near = en.list[5]; pl.reset(near.pos.x + 9.0, near.pos.z, 0.0); pl.update(0.0, cam, 0.0); en.noise(pl.pos, 30.0)
	var sim := func(sec: float) -> void:
		for i in roundi(sec * 30): g.update(1.0 / 30.0); pl.update(1.0 / 30.0, cam, 0.0); en.update(1.0 / 30.0, 0.0); pr.update(1.0 / 30.0); lt.update(1.0 / 30.0); gm.update(1.0 / 30.0)
	pl.invuln = 0.0; pl.hp = 100000.0   # (plenty of health, to watch the whole fight)
	var tr := []
	for q9 in 5: sim.call(2.0); tr.push_back(maxi(1, int(pl.hp - 99000.0)))
	# the browser game, same spot, three runs: [1000,703,514,289,91], [964,694,433,190,1], [1000,730,379,172,0]
	check("standing still near a group: they close in and shoot you down as fast as in the browser game", tr[1] < 900 and tr[1] > 500 and tr[2] < 650 and tr[2] > 250 and tr[4] < 200, str(tr))
	Store.save = Store.save0(); Store.money_lock = null; Store.own_lock = null; Store.ivory_lock = null; gm.begin(1)
	var fb = gm.boss; var ft = en.list[1] if en.list[0].boss else en.list[0]
	check("a person's and the boss's footprints match the browser game", absf(ft.foot.x1 - ref.foot.thug.x1) < 1e-6 and absf(ft.foot.z0 - ref.foot.thug.z0) < 1e-6 and absf(ft.foot.z1 - ref.foot.thug.z1) < 1e-6 and absf(ft.foot_r - ref.foot.thug.R) < 1e-6 \
		and absf(fb.foot.x1 - ref.foot.boss.x1) < 1e-6 and absf(fb.foot.z1 - ref.foot.boss.z1) < 1e-6 and absf(fb.foot_r - ref.foot.boss.R) < 1e-6 and absf(fb.mass - ref.foot.boss.mass) < 1e-9)
	check("the pistol is all you carry on a new save", g.slots == ["pistol"])
	check("all income is twice the browser game's (the owner's rule): the boss's pay on the briefing is what it really pays, 20,000 doubled",
		Store.PAY == 2 and gm.boss_msg.ends_with(Store.won(40000)) and Game.boss_pay(Game.BOSS[3]) == 2500 * 20 * 2 and Game.boss_pay(Game.BOSS[15]) == 2000 * 20 * 2, gm.boss_msg)
	# hits: body 34, head 85; three body shots or two head shots kill a man (100)
	var t0 = ft; var hd: Vector3 = en.part_centre(t0, t0.parts[0]); var bd: Vector3 = en.part_centre(t0, t0.parts[1])
	var rh = en.raycast(hd + Vector3(0, 0, 5), Vector3(0, 0, -1), 20.0); var rb = en.raycast(bd + Vector3(0, 0, 5), Vector3(0, 0, -1), 20.0)
	check("a ray at the head finds the head, a ray at the chest the body", rh != null and rh.enemy == t0 and rh.weak and rb != null and rb.enemy == t0 and not rb.weak and rb.mult == 1.0)
	var money0: int = Store.save.money
	en.damage(t0, 34, bd, Vector3(0, 0, -1), false); en.damage(t0, 34, bd, Vector3(0, 0, -1), false)
	check("two body shots leave him standing, and he is awake now", t0.alive and t0.hp == 32.0 and t0.alert)
	check("the third kills him and pays 1,000, doubled", en.damage(t0, 34, bd, Vector3(0, 0, -1), false) and not t0.alive and Store.save.money == money0 + 1000 * Store.PAY and gm.kills == 1)
	var t1 = en.list[2]
	en.damage(t1, 85, hd, Vector3(0, 0, -1), true); en.damage(t1, 85, hd, Vector3(0, 0, -1), true)
	check("a kill by a shot to the head pays 1,500, doubled", not t1.alive and Store.save.money == money0 + 2500 * Store.PAY and gm.stats.heads == 1)
	# they come for you and shoot: stand still near a group and lose health
	near = en.list[5]; pl.reset(near.pos.x + 9.0, near.pos.z, 0.0); pl.update(0.0, cam, 0.0); en.noise(pl.pos, 30.0)
	pl.invuln = 0.0; sim.call(3.0)
	var closest := 999.0
	for e3 in en.list: closest = minf(closest, Vector2(e3.pos.x - pl.pos.x, e3.pos.z - pl.pos.z).length())
	check("nobody stands inside you", closest > 0.5, closest)
	# dying loses what was earned in there
	pl.hp = 1.0; pl.invuln = 0.0; pl.hurt(50, Vector3.ZERO); sim.call(1.2)
	check("falling ends the run and forfeits the money earned in it", gm.ended and shown == ["dead"] and Store.save.money == money0 and not Store.save.cleared.has(1), "%s money %d" % [str(shown), Store.save.money])
	# clear it: kill everyone, the boss last; the chest must be opened before the helicopter comes
	shown.clear(); gm.begin(1); pl.invuln = 1e9
	var bossy = gm.boss
	for e4 in en.list.duplicate():
		if e4 != bossy: en.damage(e4, 1000, e4.pos, Vector3(0, 0, -1), false)
	check("99 down: 99,000 doubled in the bag, the boss still to go", gm.kills == 99 and Store.save.money == 99000 * Store.PAY and not gm.ended)
	var bp: Vector3 = bossy.pos
	en.damage(bossy, 5000, bossy.pos, Vector3(0, 0, -1), false)
	check("the boss pays 20,000 doubled and leaves a chest; the stage waits for it", Store.save.money == 119000 * Store.PAY and lt.chests.size() == 1 and not gm.ended)
	pl.pos = Vector3(bp.x, 0, bp.z + 1.0); sim.call(0.2); var ch_card: bool = Store.save.owned.size() == 1 and not gm.ended and gm.party_t > 0.0
	sim.call(Game.PARTY)
	check("opening the chest gives a gun for good; its card is shown (Game.PARTY), then the stage ends", ch_card and Store.save.owned.size() == 1 and gm.ended and gm.result == "clear", [ch_card, gm.ended])
	sim.call(2.0)
	check("cleared: recorded, best time kept, money and gun stay, 2 and 1-1 offered next", shown == ["clear"] and Store.save.cleared == [1] and Store.save.best.has("t1") and Store.save.money == 119000 * Store.PAY and Store.save.owned.size() == 1 \
		and Store.next_stages(1) == [2, 6], str(Store.next_stages(1)))
	var keep_save: Dictionary = Store.save; var keep_dev: bool = Store.settings.dev; Store.save = Store.save0(); Store.settings.dev = false
	var ul_open := Store.STAGE_ORDER.filter(func(s): return Store.stage_open(s))
	Store.save.cleared = [1]; var ul_1 := [Store.stage_open(6), Store.stage_open(5)]; Store.save.cleared = [1, 6]; ul_1.push_back(Store.stage_open(5))
	Store.save.cleared = [3]; var ul_3 := [Store.stage_open(7), Store.stage_open(8)]; Store.save.cleared = [3, 7]; ul_3.push_back(Store.stage_open(8))
	Store.save.cleared = [5, 8]; var ul_kept := [Store.stage_open(5), Store.stage_open(8), Store.stage_open(6), Store.stage_open(7)]; Store.save.cleared = []
	Store.save.cleared = [10]; var ul_6 := [Store.stage_open(10), Store.stage_open(11), Store.stage_open(12), Store.stage_open(13), Store.stage_open(16)]; var ul_6n := [Store.next_stages(9), Store.next_stages(10)]
	Store.save.cleared = [10, 11]; ul_6.append_array([Store.stage_open(13), Store.stage_open(16)]); ul_6n.push_back(Store.next_stages(11))
	Store.save.cleared = [13]; ul_6.push_back(Store.stage_open(16)); ul_6n.push_back(Store.next_stages(13)); Store.save.cleared = []
	Store.save.cleared = [4]; var ul_4 := [Store.stage_open(14), Store.stage_open(15)]; Store.save.cleared = [4, 14]; ul_4.push_back(Store.stage_open(15)); var ul_4n := [Store.next_stages(4), Store.next_stages(14), Store.next_stages(15)]; Store.save.cleared = []
	check("the five main stages (1 to 5) and stage 6's first place (6-1) are open from the start; a side stage opens when the one before it is cleared (1-1 after 1, 1-2 after 1-1, 3-1 after 3, 3-2 after 3-1), and a stage once cleared stays open",
		Store.STAGE_ORDER.size() == 16 and Store.playable().size() == 15 and ul_open == [1, 2, 3, 4, 9, 10] and ul_1 == [true, false, true] and ul_3 == [true, false, true] and ul_kept == [true, true, false, false] and not Store.stage_open(17), [ul_open, ul_1, ul_3, ul_kept])
	check("stage 4 is three parts on the one ship (4-1 the corridor, 4-2 the bridge, 4-3 the main hall): 4-1 is open as a main stage is (it keeps stage 4's own number: a stage 4 cleared before is 4-1's), 4-2 opens once 4-1 is cleared, 4-3 once 4-2 is; after 4-3 comes stage 5",
		[4, 14, 15].map(func(s4): return Store.STAGE_TAG[s4]) == ["4-1", "4-2", "4-3"] and [4, 14, 15].map(func(s4): return Store.ship(s4)) == ["corr", "bridge", "hall"] and [4, 14, 15].all(func(s4): return Store.map_of(s4) == 4)
		and Store.map_of(9) == 9 and Store.ship(9) == "" and not Store.NEEDS.has(4) and Store.NEEDS[14] == 4 and Store.NEEDS[15] == 14 and ul_4 == [true, false, true] and ul_4n == [[14], [15], [9]]
		and Store.STAGE_ORDER.slice(7, 10) == [4, 14, 15] and Game.STAGES[14].enemy == "robot" and Game.STAGES[15].enemy == "robot" and Game.BOSS.has(15) and not Game.BOSS.has(4) and not Game.BOSS.has(14), [ul_4, ul_4n])
	check("stage 6 is the peoples' places (6-1 the elves' wood, 6-2 the plain where all four peoples meet, 6-3 the orcs', and the demons' two: 6-A the road to the fallen tower, 6-B the obsidian altar): 6-2 opens once 6-1 is cleared, 6-A once 6-2 is, 6-B once 6-A is; 6-3, not made yet, is named on the board and does not open",
		[10, 11, 12, 13, 16].map(func(s6): return Store.STAGE_TAG[s6]) == ["6-1", "6-2", "6-3", "6-A", "6-B"] and [10, 11, 12, 13, 16].map(func(s6): return Store.realm(s6)) == ["elf", "plain", "orc", "demon", "demon"] and Store.realm(9) == ""
		and Store.ST_ROAD == 13 and Store.ST_ALTAR == 16 and Store.STAGE_ORDER.slice(11) == [10, 11, 12, 13, 16]
		and not Store.NEEDS.has(10) and Store.NEEDS[11] == 10 and Store.NEEDS[12] == 11 and Store.NEEDS[13] == 11 and Store.NEEDS[16] == 13 and Store.SOON == [12]
		and ul_6 == [true, true, false, false, false, true, false, true] and ul_6n == [[10], [11], [13], [16]]
		and Game.STAGES[10].enemy == "elf" and Game.STAGES[11].enemy == "realm" and Game.STAGES[12].enemy == "orc" and Game.STAGES[13].enemy == "demon" and Game.STAGES[16].enemy == "demon", [ul_6, ul_6n])
	Store.save = keep_save; Store.settings.dev = keep_dev
	# a grenade passing low by a man (knee high) bursts on him: his body found by its height and girth (it was a ball round his
	# middle, and a grenade at his knees flew on to burst on the ground behind him)
	gm.begin(1); var gn_e = null; var gn_from := Vector3.ZERO
	for e9 in en.list:
		if e9.boss or not e9.alive or e9.fly: continue
		var f9 := Vector3(e9.pos.x - 9.0, e9.pos.y + 0.6, e9.pos.z)
		if Phys.collide_at(f9.x, f9.y, f9.z, 0.1, 0.1) == null and Phys.line_of_sight(f9, Vector3(e9.pos.x - 0.6, e9.pos.y + 0.35, e9.pos.z)) \
				and Phys.line_of_sight(Vector3(e9.pos.x + 0.6, e9.pos.y + 0.3, e9.pos.z), Vector3(e9.pos.x + 6.0, e9.pos.y + 0.1, e9.pos.z)): gn_e = e9; gn_from = f9; break
	var gn_last := Vector3.ZERO; pr.list.clear()
	if gn_e != null:
		pr.grenade(gn_from, Vector3(1, 0, 0), Weapons.LIST.gl)
		for i in 90:
			if pr.list.is_empty(): break
			gn_last = pr.list[0].pos; pr.update(1.0 / 120.0)
	check("a grenade passing a man knee high bursts on him: his body found by its height and girth, not a ball round his middle",
		gn_e != null and pr.list.is_empty() and absf(gn_last.x - gn_e.pos.x) < gn_e.R + 0.6 and gn_last.y < gn_e.pos.y + 0.6, [gn_last, gn_e.pos if gn_e != null else null])
	pr.list.clear()
	# a sniper's red laser goes with him, killed or gone without a kill (it hung on in the air after him)
	gm.begin(1); var lz_a = en.list[1]; var lz_b = en.list[2]
	for lz_e in [lz_a, lz_b]: lz_e.laser = MeshInstance3D.new(); en.add_child(lz_e.laser); lz_e.laser.visible = true
	var lz_na: MeshInstance3D = lz_a.laser; var lz_nb: MeshInstance3D = lz_b.laser
	en.kill(lz_a, false, null); en.vanish(lz_b)
	check("a sniper's laser goes with him, killed or vanished (it hung in the air after him)", lz_a.laser == null and lz_b.laser == null and lz_na.is_queued_for_deletion() and lz_nb.is_queued_for_deletion())
	gm.begin(1); en.damage(en.list[3], 1000, en.list[3].pos, Vector3(0, 0, -1), false)
	check("a stage played again pays nothing", gm.replay and Store.save.money == 119000 * Store.PAY)
	check("money reads with thousands separators", Store.won(119000) == "119,000원" and Store.fmt_time(252) == "4:12")
	# ---------------- save codes ----------------
	nbad = 0; which = ""
	for cd in ref.codes:
		var sv: Dictionary = cd.save
		for i in 7:
			if sv.loadout[i] == null: sv.loadout[i] = null
		var code := SaveCode.encode_v8(sv)
		if code != cd.code: nbad += 1; which += " wrote %s for %s" % [code, cd.code]
		var back = SaveCode.decode(cd.code)
		if back == null or int(back.money) != int(sv.money) or back.loadout != sv.loadout or back.owned.size() != sv.owned.size() or back.cleared.size() != sv.cleared.size() or int(back.items.vest) != int(sv.items.vest) or int(back.items.ivory) != int(sv.items.ivory) \
			or int(back.best.get("t1", 0)) != int(sv.best.get("t1", 0)) or int(back.best.get("t8", 0)) != int(sv.best.get("t8", 0)): nbad += 1; which += " read %s wrongly: %s" % [cd.code, str(back)]
	check("save codes: writes what the browser game writes, and reads its codes back", nbad == 0 and ref.codes.size() == 3, which)
	check("a mistyped code is refused; O, I, L and spaces are forgiven", SaveCode.decode("20000-000R7-W1DC0-00000-00000-00000-00333-E000Y-M") == null and SaveCode.decode("2oooo ooor7 w1dco ooooo ooooo ooooo oo333 eoooy n") != null and SaveCode.decode("hello") == null)
	# the Godot version's own code also carries each gun's customisation
	Store.save = Store.save0(); Store.save.money = 54321; Store.save.cleared = [1]; Store.save.owned = ["rifle"]; Store.save.loadout = ["pistol", "rifle", null, null, null, null, null]
	Custom.set_part("rifle", "sight", "holo"); Custom.set_part("rifle", "muzzle", "sup"); Custom.set_part("rifle", "under", "vgrip"); Custom.set_part("rifle", "paint", "gold"); Custom.set_part("pistol", "under", "vgrip"); Custom.set_part("smg", "paint", "pink")
	var code9 := SaveCode.encode(Store.save); var back9 = SaveCode.decode(code9)
	check("the save code carries gun customisation (57 letters)", code9.replace("-", "").length() == 57 and back9 != null and back9.custom.rifle == {"sight": "holo", "muzzle": "sup", "under": "vgrip", "paint": "gold"} and back9.custom.smg.paint == "pink" and int(back9.money) == 54321 and back9.owned == ["rifle"], code9)
	check("a part that does not fit a gun is not kept (a pistol takes only a laser underneath)", Custom.setup("pistol").under == "none" and not back9.custom.has("pistol") and Custom.setup("rocket").sight == "iron")
	# a made-up code (no game writes it): the pistol given a vertical grip, the sniper rifle a 2x sight, the rocket launcher a
	# silencer. Read back, each gun keeps only what it takes
	var sc_v := {}
	for f9: Array in SaveCode.F9: sc_v[f9[0]] = 0
	sc_v.ver = 9; sc_v.money = 1234
	sc_v["c%d" % Weapons.ORDER.find("pistol")] = (Custom.part_index("sight", "dot") << 8) | (Custom.part_index("under", "vgrip") << 4) | 1
	sc_v["c%d" % Weapons.ORDER.find("sniper")] = (Custom.part_index("sight", "x2") << 8) | 2
	sc_v["c%d" % Weapons.ORDER.find("rocket")] = (Custom.part_index("muzzle", "sup") << 6) | 3
	var sc_bits := []
	for f9: Array in SaveCode.F9: SaveCode._push(sc_bits, int(sc_v[f9[0]]), int(f9[1]))
	SaveCode._push(sc_bits, SaveCode._check(sc_bits), 12)
	while sc_bits.size() < 57 * 5: sc_bits.push_front(0)
	var sc_txt := ""
	for i9 in 57:
		var k9 := 0
		for j9 in 5: k9 = k9 * 2 + int(sc_bits[i9 * 5 + j9])
		sc_txt += SaveCode.AL[k9]
	var sc_back = SaveCode.decode(sc_txt)
	check("a made-up code: each gun gets back only the parts it takes (the pistol's grip, the sniper rifle's 2x sight and the launcher's silencer go; the pistol's red dot stays)",
		sc_back != null and sc_back.money == 1234 and sc_back.custom.pistol.under == "none" and sc_back.custom.pistol.sight == "dot" and sc_back.custom.sniper.sight == "iron"
		and sc_back.custom.rocket.muzzle == "none", sc_back.custom if sc_back != null else null)
	var wr := Custom.weapon("rifle"); var w0: Dictionary = Weapons.LIST.rifle
	check("parts change the gun's numbers as the browser game's do", absf(wr.dmg - 42 * 0.92) < 1e-9 and absf(wr.adsSpread - 0.0008 * 0.7) < 1e-12 and absf(wr.adsSpeed - 6 * 1.1) < 1e-9 and absf(wr.recoil - 0.021 * 0.8) < 1e-12 and absf(wr.bloom - 0.0045 * 0.75) < 1e-12 and wr.noise == 0.4 and w0.dmg == 42 and Custom.weapon("shotgun") == Weapons.LIST.shotgun)
	Custom.reset("rifle"); check("resetting a gun puts it back as it was", Custom.weapon("rifle") == Weapons.LIST.rifle)
	check("the developer password is checked by its hash only", SaveCode.dev_hash("1234") != SaveCode.DEV_HASH and SaveCode.dev_hash("") != SaveCode.DEV_HASH)
	# ---------------- the recommended kit, the shop, the layout ----------------
	reset_test_state()
	check("stage 1 wants the pistol: a new save fits", Meta.fits(1) and Meta.missing(1).is_empty())
	check("stage 2 (and 1-1) want the launcher and one of rifle, SMG, machine gun", not Meta.fits(2) and Meta.missing(2) == ["gl", "rifle", "smg", "lmg"] and Meta.missing(6) == Meta.missing(2))
	check("1-2: everything but the jetpack, rocket launcher, shotgun and pistol", Meta.spec(5).all == ["rifle", "smg", "sniper", "gl", "lmg", "helmet", "vest"])
	check("3: everything but the jetpack, shotgun and pistol", Meta.spec(3).all == ["rifle", "smg", "sniper", "gl", "lmg", "rocket", "helmet", "vest"] and Meta.spec(4).all == Meta.spec(3).all)
	check("3-1 and 3-2: everything but the pistol", Meta.spec(7).all == ["shotgun", "rifle", "smg", "sniper", "gl", "lmg", "rocket", "helmet", "vest", "jet"] and Meta.spec(8).all == Meta.spec(7).all)
	check("renting needs the money", Meta.rent("gl", false).ends_with("더 필요합니다") and Store.save.rented.is_empty())
	Store.save.money = 100000
	var line := Meta.rent("gl", false)
	check("renting the launcher costs 21,000 and it goes into slot 2", Store.save.money == 79000 and Store.save.rented == ["gl"] and Store.save.loadout[1] == "gl" and line.contains("2번 칸"), line)
	check("the launcher alone is not enough for stage 2", not Meta.fits(2) and Meta.missing(2) == ["rifle", "smg", "lmg"])
	Meta.rent("smg", false)
	check("with an SMG too, stage 2 fits", Meta.fits(2) and Meta.fits(6) and Store.save.money == 79000 - 8400)
	Meta.set_slot(2, null)
	check("a gun taken out of the layout no longer counts", not Meta.fits(2))
	Meta.set_slot(5, "smg"); Meta.set_slot(0, "smg")
	check("a gun sits in one slot only", Store.save.loadout[0] == "smg" and Store.save.loadout[5] == null and Meta.fits(2))
	# the weapon order, in the menu or the middle of a stage: a gun swaps with the next gun before or after it in your hands
	var wo_keep: Array = Store.save.loadout.duplicate(); Store.save.loadout = ["pistol", "gl", null, "smg", null, null, null]
	var wo_moves := [Meta.move_gun("smg", -1), Meta.move_gun("pistol", -1), Meta.move_gun("smg", -1)]; var wo_a: Array = Store.save.loadout.duplicate()
	Meta.swap_slots(3, 2); var wo_b: Array = Store.save.loadout.duplicate(); Meta.swap_slots(0, -1)
	check("the weapon order: a gun moves ahead of the gun before it (the empty slots stay put), not past the first; the loadout screen swaps neighbouring slots",
		wo_moves == [true, false, true] and wo_a == ["smg", "pistol", null, "gl", null, null, null] and wo_b == ["smg", "pistol", "gl", null, null, null, null] and Store.save.loadout == wo_b, [wo_moves, wo_a, wo_b])
	Store.save.loadout = wo_keep
	line = Meta.cancel_rent("smg")
	check("cancelling a rental gives the fee back", Store.save.money == 79000 and not Store.save.rented.has("smg") and not Meta.fits(2))
	# renting a gun you have, or one you have rented: nothing (no second fee); cancelling one not rented: nothing back; in developer
	# mode a rental is free and its cancelling gives back nothing
	var rg_m: int = Store.save.money; var rg_own := Meta.rent("pistol", false); Store.save.owned.push_back("rifle"); var rg_has := Meta.rent("rifle", false); Store.save.owned.erase("rifle")
	Meta.rent("smg", false); var rg_m1: int = Store.save.money; var rg_twice := Meta.rent("smg", false); var rg_n: int = Store.save.rented.count("smg"); var rg_m2: int = Store.save.money
	Meta.cancel_rent("smg"); var rg_none := Meta.cancel_rent("smg"); var rg_m3: int = Store.save.money
	Store.settings.dev = true; Meta.rent("shotgun", false); var rg_dm: int = Store.save.money; Meta.cancel_rent("shotgun"); var rg_dc: int = Store.save.money; Store.settings.dev = false
	check("renting a gun you have or have rented already does nothing (no second fee); cancelling one not rented gives nothing; in developer mode renting is free and cancelling gives nothing back",
		rg_own.ends_with("이미 가진 무기입니다") and rg_has.ends_with("이미 가진 무기입니다") and rg_twice.ends_with("이미 대여 중입니다") and rg_n == 1 and rg_m1 == rg_m - Weapons.rent("smg") and rg_m2 == rg_m1
		and rg_none == "" and rg_m3 == rg_m and rg_dm == rg_m and rg_dc == rg_m and not Store.save.rented.has("shotgun"), [rg_own, rg_has, rg_twice, rg_n, rg_m1 - rg_m, rg_m3 - rg_m, rg_dm - rg_m, rg_dc - rg_m])
	# ammo in a stage: no more than the gun's full reserve (the last pack only what still fits, for its share of the price); a rocket
	# to 12 in all; the pistol's endless rounds: none to buy
	var am_keep: Dictionary = g.wstate.smg.duplicate(); var am_res: int = int(Weapons.LIST.smg.reserve); g.wstate.smg.reserve = am_res - 30
	var am_pk := Meta.ammo_pack("smg", g); var am_m0: int = Store.save.money; var am_msg := Meta.buy_ammo("smg", g); var am_m1: int = Store.save.money
	var am_full: bool = int(g.wstate.smg.reserve) == am_res; var am_more := Meta.buy_ammo("smg", g)
	g.wstate.smg.reserve = 0; var am_pk100 := Meta.ammo_pack("smg", g); g.wstate.smg = am_keep; Store.save.money = am_m0   # (the bag as it was, for the checks after)
	check("ammo in a stage: up to the gun's full reserve, the last part pack (30 rounds) for its share of a pack's price, then no more; 100 a pack below that; none for the pistol",
		am_pk == [30, ceili(Weapons.AMMO100.smg * 30 / 100.0)] and am_full and am_m0 - am_m1 == am_pk[1] and am_more.ends_with("더 들 수 없습니다") and am_pk100 == [100, Weapons.AMMO100.smg]
		and Meta.ammo_room("pistol", g) == 0, [am_pk, am_msg, am_more, am_pk100, Meta.ammo_room("pistol", g)])
	Meta.buy_item("helmet"); Meta.buy_item("vest")
	check("items: a helmet (1,000) and a vest (5,000, ten blocks)", Store.save.money == 73000 and Store.save.items.helmet == 1 and Store.save.items.vest == 10 and Meta.item_state("vest") == "착용 중 · 내구 10/10" and Meta.buy_item("helmet").contains("이미"))
	Store.save.items.ivory = 3
	check("ivory sells for 50,000 a piece, doubled", Meta.sell_ivory(2).contains("+200,000원") and Store.save.money == 273000 and Store.save.items.ivory == 1 and Meta.ivory_price() == 100000)
	# the shop: what the stage's recommended kit still lacks is filled amber, up top and again in the lists below (the owner's rule)
	var sh_keep: Dictionary = Store.save; Store.save = Store.save0()
	var sh_ui := Ui.new(); add_child(sh_ui); sh_ui._build_shop(); sh_ui.shop_ctx = 3; sh_ui.render_shop()
	var sh_rec := 0; var sh_plain := 0; var sh_ok := true
	for c9 in sh_ui.shop_list.get_children():
		if not (c9 is PanelContainer) or not c9.has_meta("rec"): continue
		var sb9: StyleBoxFlat = (c9 as PanelContainer).get_theme_stylebox("panel")
		if bool(c9.get_meta("rec")): sh_rec += 1; sh_ok = sh_ok and sb9.bg_color == Ui.REC_FILL
		else: sh_plain += 1; sh_ok = sh_ok and sb9.bg_color != Ui.REC_FILL
	var sh_miss: Array = Meta.missing(3)
	check("the shop: the guns and items stage 3's recommended kit lacks are filled amber, up top and again in the lists below; the rest as ever",
		sh_miss.size() == 8 and sh_rec == 2 * sh_miss.size() and sh_plain > 0 and sh_ok, [sh_rec, sh_plain, sh_miss])
	# drawn again in its place (a rent or a buy down the list), the shop stays where it was scrolled to
	sh_ui.size = Vector2(1280, 720); sh_ui.layout(); (sh_ui.screens.shop as Control).visible = true; sh_ui.cur = "shop"
	for i in 3: await get_tree().process_frame
	var sh_sc := sh_ui.shop_list.get_parent() as ScrollContainer; var sh_room := int(sh_sc.get_v_scroll_bar().max_value - sh_sc.get_v_scroll_bar().page)
	sh_sc.scroll_vertical = mini(240, sh_room); var sh_at := sh_sc.scroll_vertical
	sh_ui.render_shop()
	for i in 3: await get_tree().process_frame
	check("the shop drawn again in its place stays scrolled where it was (a rent or a buy down the list), not sent back to the top", sh_at > 100 and sh_sc.scroll_vertical == sh_at, [sh_room, sh_at, sh_sc.scroll_vertical])
	sh_ui.queue_free(); Store.save = sh_keep
	check("the guided rocket launcher rents for 45,000 (half the browser game's 90,000)", Weapons.rent("rocket") == 45000 and Weapons.LIST.rocket.price == 150000)
	Store.settings.dev = true
	var dv_cl: Array = Store.save.cleared.duplicate(); Store.save.cleared = []
	check("developer mode: every stage there is to play is open (the side stages too, nothing cleared; not those only named so far), every gun free to carry", Store.playable().all(func(s9): return Store.stage_open(s9)) and not Store.stage_open(12) and Store.gun_available("rocket"))
	Store.settings.god = true; var dv_chips: Array = Hud.new()._items(false); Store.settings.god = false; var dv_off: Array = Hud.new()._items(false)
	var hg_hud := Hud.new(); var hg_ok := true
	for hg_k: String in Hud.GLOW_STOPS:
		var hg_t := hg_hud._radial_tex(hg_k); var hg_st: Array = Hud.GLOW_STOPS[hg_k]
		hg_ok = hg_ok and hg_t == hg_hud._radial_tex(hg_k) and hg_t.gradient.colors.size() == hg_st.size() and hg_t.gradient.colors[hg_st.size() - 1] == hg_st[hg_st.size() - 1][1] and is_equal_approx(hg_t.gradient.offsets[1], hg_st[1][0])
	check("the view's glows (hurt, low health, poison, stun, down, watched, wind, burning): each key has its one picture, made once from the one table", hg_ok and Hud.GLOW_STOPS.size() == 8 and Hud.GLOW_STOPS.has("burn"))
	check("developer mode's invincibility is shown on the screen while it is on", dv_chips.size() > 0 and dv_chips[0][0] == "무적 · 개발자 모드" and not dv_off.any(func(c): return c[0] == "무적 · 개발자 모드"), [dv_chips, dv_off])
	Store.save.cleared = dv_cl
	Store.settings.dev = false
	# rentals go back when a stage you went into ends; a briefing left, or the app started again, keeps them for the next (as the browser game's)
	Store.save.loadout = ["pistol", "gl", null, null, null, null, null]; gm.begin(1); gm.return_rentals()
	var rt_brief: bool = Store.save.rented == ["gl"]
	var rt_app := Game.new(); rt_app.return_rentals(); var rt_start: bool = Store.save.rented == ["gl"]   # (a fresh game, as when the app starts)
	check("a rental is kept when you leave the briefing (or the back button) and when the app starts again: it is for the next stage you go into", rt_brief and rt_start and not gm.deployed, Store.save.rented)
	gm.deployed = true   # (출동: into the stage)
	check("a rented gun is in your hands for the stage", g.slots == ["pistol", "gl"])
	pl.invuln = 0.0; pl.hp = 1.0; pl.hurt(50, Vector3.ZERO); sim.call(1.2)
	check("and goes back when the stage ends", Store.save.rented.is_empty() and gm.layout() == ["pistol", null, null, null, null, null, null])
	# an elephant's ivory, as the browser game's: one for each elephant killed for pay (a first clear), none on a replay
	var iv_cl: Array = Store.save.cleared.duplicate(); Store.save.cleared = []; Store.save.items.ivory = 0; gm.begin(7)
	var iv_el: Array = en.list.filter(func(e): return e.alive and e.type == "elephant")
	if not iv_el.is_empty(): en.damage(iv_el[0], 1e6, iv_el[0].pos, Vector3(0, 0, 1), false)
	var iv1 := int(Store.save.items.ivory)
	Store.save.cleared = [7]; gm.begin(7); var iv_el2: Array = en.list.filter(func(e): return e.alive and e.type == "elephant")
	if not iv_el2.is_empty(): en.damage(iv_el2[0], 1e6, iv_el2[0].pos, Vector3(0, 0, 1), false)
	check("an elephant killed leaves its ivory, one to sell at the shop (100,000원); none on a replay", iv_el.size() > 0 and iv1 == 1 and int(Store.save.items.ivory) == 1, [iv_el.size(), iv1, Store.save.items.ivory])
	Store.save.cleared = iv_cl; Store.save.items.ivory = 0; Store.ivory_lock = null
	# ---------------- stages 1-1 and 1-2 ----------------
	# (stage 4's ship is the owner's own since 1.37.0, the browser game's bridge and 5.16 hall turned to their doors: checked further on)
	for stn in [6, 5, 2, 3, 7, 8]:
		var R9: Dictionary = ref.stages[str(Store.map_of(stn))]; Store.save = Store.save0(); gm.begin(stn)
		var cb := 0
		for i in mini(60, Phys.colliders.size()):
			var b9 = Phys.colliders[i]; var q9: Array = R9.first[i]
			if absf(b9.minx - q9[0]) > 2e-6 or absf(b9.minz - q9[1]) > 2e-6 or absf(b9.maxy - q9[2]) > 2e-6: cb += 1
		# (stage 2: the browser game's crates out in the village are gone, the antidotes are indoors; put back for a moment, the yard is the browser game's)
		var gh9: Array = w.village.ghost_at if stn == 2 else []; var ghb9: Array = []
		for gp9: Vector2 in gh9: ghb9.push_back(Phys.add_collider(gp9.x - 0.6, 0, gp9.y - 0.6, gp9.x + 0.6, 1.2, gp9.y + 0.6, "wood"))
		if not ghb9.is_empty(): Phys.build_nav()
		var nb := 0; var nh := 0; var ncol9 := Phys.colliders.size()
		for i in Phys.nav_blocked.size():
			if Phys.nav_blocked[i] != 0: nb += 1; nh = (nh * 31 + i) % 1000000007
		for b9 in ghb9: Phys.remove_collider(b9)
		if not ghb9.is_empty(): Phys.build_nav()
		check("stage %s: the docks are laid out as in the browser game" % Store.STAGE_TAG[stn], ncol9 == int(R9.colliders) and cb == 0 and nb == int(R9.navBlocked) and nh == int(R9.navHash) and w.crates.size() + gh9.size() == R9.crates.size(), "%d colliders" % ncol9)
		# (stages 3, 3-1 and 3-2: the lions are fewer and bigger, the owner's rule: the lab keeps six of its twelve in a checkerboard, the savanna every other of its fourteen;
		# and since 1.43.1 stage 3 keeps six of every twelve so, the zebras, buffalo, hippos, rhinos, cheetahs and tigers too: the owner's rule again; and since 1.43.3
		# every animal but the lowland gorillas has two thirds of the health it had, the owner's rule once more; and since 1.45.0 the zebras are back to
		# theirs, the first mount as it was: the owner's rule, the giraffes and elephants left at two thirds)
		var E9: Array = R9.enemies
		if stn == 3 or stn == 7 or stn == 8:
			var lion0: int = 73 if stn == 7 else 75; var keep9: Array = [0, 2, 4, 6, 8, 10, 12] if stn == 7 else [0, 2, 5, 7, 8, 10]; E9 = []
			var nth3 := {}   # (each kind's place in its cage of twelve, in the browser game's order)
			for i in R9.enemies.size():
				var q9: Array = (R9.enemies[i] as Array).duplicate()
				var lk3: int = nth3.get(q9[7], 0); nth3[q9[7]] = lk3 + 1
				if q9[7] == "lionM":
					if not keep9.has(i - lion0): continue
					q9[5] = 340.0 * Lab.LION_SCALE
				elif stn == 3 and ["zebra", "buffalo", "hippo", "rhino", "cheetah", "tiger"].has(q9[7]) and not keep9.has(lk3): continue
				if q9[7] != "gorilla" and q9[7] != "zebra": q9[5] = roundf(float(q9[5]) * 2.0 / 3.0)
				E9.push_back(q9)
			var lz9: Array = en.list.filter(func(e): return e.type == "lionM")
			check("stage %s: the lions are fewer and bigger: %d of the browser game's %d, half as big again and as tough, then two thirds of that (1.43.3): 340" % [Store.STAGE_TAG[stn], keep9.size(), 14 if stn == 7 else 12],
				lz9.size() == keep9.size() and lz9.all(func(e): return absf(e.scale - Lab.LION_SCALE) < 1e-6 and e.max_hp == 340.0 and e.hp == e.max_hp), lz9.size())
			# (1.43.3, the owner's rule: two thirds of the health, the browser game's 440, 620, 720, 160, 320, 340 (the port's lions 510), 5,200 and 12,000;
			# the lowland gorillas as they were: the giant one in the lab, 3-1's troops; its minions, a quarter of it, are checked with it below; and the
			# zebras' 150 as it was since 1.45.0, the owner's rule for the mounts: the giraffes' and elephants' stay at two thirds)
			var hpk3 := {}
			for e3h in en.list:
				var k3h: String = "boss" if e3h.boss else str(e3h.type)
				if not hpk3.has(k3h): hpk3[k3h] = []
				if not (hpk3[k3h] as Array).has(e3h.max_hp): hpk3[k3h].push_back(e3h.max_hp)
			var hpk3w := {"zebra": [150.0], "buffalo": [293.0], "hippo": [413.0], "rhino": [480.0], "cheetah": [107.0], "tiger": [213.0], "lionM": [340.0], "giraffe": [3467.0], "elephant": [8000.0]}
			if stn == 7: hpk3w["gorilla"] = [1000.0]
			else: hpk3w["boss"] = [5200.0]
			check("stage %s: every animal has two thirds of its health (1.43.3, the owner's rule): buffalo 293, hippo 413, rhino 480, cheetah 107, tiger 213, lion 340, giraffe 3,467, elephant 8,000; the zebras' 150 as it was (1.45.0, the owner's rule: the first mount) and the lowland gorillas as they were (%s)" % [Store.STAGE_TAG[stn], "1,000 each" if stn == 7 else "the giant one 5,200"],
				hpk3.size() == hpk3w.size() and hpk3w.keys().all(func(k): return hpk3.has(k) and str(hpk3[k]) == str(hpk3w[k])) and en.list.all(func(e): return e.hp == e.max_hp), hpk3)
			if stn != 7:
				var six3: Array = w.lab.cages.filter(func(c): return not c.boss).map(func(c): return [c.type, c.animals.size()])
				var cage3w: Array = [["zebra", 6], ["buffalo", 6], ["hippo", 6], ["rhino", 6], ["cheetah", 6], ["giraffe", 3], ["tiger", 6], ["lionM", 6], ["elephant", 2]] if stn == 3 else [["zebra", 12], ["buffalo", 12], ["hippo", 12], ["rhino", 12], ["cheetah", 12], ["giraffe", 3], ["tiger", 12], ["lionM", 6], ["elephant", 2]]
				var cell3 := func(c: Dictionary, e) -> int:   # (which of its cage's twelve places an animal was put in: four across, three deep)
					var cw3: float = (float(c.w) - 1.2) / 4.0; var ch3: float = (float(c.d) - 1.2) / 3.0
					return int(floorf((e.pos.z - (float(c.z) - (float(c.d) - 1.2) / 2.0)) / ch3)) * 4 + int(floorf((e.pos.x - (float(c.x) - (float(c.w) - 1.2) / 2.0)) / cw3))
				var cells3: Array = w.lab.cages.filter(func(c): return not c.boss and not c.has("count")).map(func(c): return [c.type, c.animals.map(func(e): return cell3.call(c, e))])
				var cells3w: Array = []
				for ty3: String in ["zebra", "buffalo", "hippo", "rhino", "cheetah", "tiger", "lionM"]: cells3w.push_back([ty3, Lab.SIX if stn == 3 or ty3 == "lionM" else range(12)])
				check("stage %s: %s" % [Store.STAGE_TAG[stn], "every cage of twelve holds six (1.43.1, the owner's rule) in a checkerboard of its twelve places, as the lions always were; each with two thirds of the browser game's health (1.43.3; the zebras all of it since 1.45.0) and shut in" if stn == 3 else "its cages of twelve still hold twelve, one in each place (only stage 3's were halved), the lions six"],
					str(six3) == str(cage3w) and str(cells3) == str(cells3w) and (stn != 3 or w.lab.cages.filter(func(c): return not c.boss and c.type != "lionM").all(func(c): return c.animals.all(func(e): return e.max_hp == roundf(float(Animals.ANIMALS[c.type].hp) * (1.0 if c.type == "zebra" else 2.0 / 3.0)) and e.hp == e.max_hp and e.caged))), [six3, cells3])
		var eb := 0; var efirst := ""
		for i in mini(en.list.size(), E9.size()):
			var e9 = en.list[i]; var q9: Array = E9[i]
			var moved9: bool = (stn == 3 or stn == 8) and (absf(e9.pos.x - q9[0]) > 11.0 or absf(e9.pos.z - q9[1]) > 11.0)   # the lab's animals had paced about their cages by the time they were written down
			var still9: bool = stn != 3 and stn != 8
			if (still9 and (absf(e9.pos.x - q9[0]) > 1e-4 or absf(e9.pos.z - q9[1]) > 1e-4)) or moved9 or e9.type != q9[7] or absf(e9.pos.y - q9[2]) > 1e-3 or e9.kit != q9[3] or (1 if e9.boss else 0) != int(q9[4]) or e9.max_hp != q9[5] or (1 if e9.helmet else 0) != int(q9[6]):
				eb += 1
				if efirst == "": efirst = "#%d %s %s vs %s" % [i, str(e9.pos), e9.kit, str(q9)]
		check("stage %s: all %d stand where the browser game puts them, with the same weapons" % [Store.STAGE_TAG[stn], E9.size()], en.list.size() == E9.size() and eb == 0 and gm.goal == int(R9.goal) - (R9.enemies.size() - E9.size()), efirst)
		var cb9 := 0
		for i in mini(w.crates.size(), R9.crates.size()):
			if absf(w.crates[i].x - R9.crates[i][0]) > 1e-4 or absf(w.crates[i].z - R9.crates[i][1]) > 1e-4: cb9 += 1
		for j in gh9.size():   # (stage 2: where the ones out in the village would be)
			var gq9: Array = R9.crates[w.crates.size() + j]
			if absf(gh9[j].x - gq9[0]) > 1e-4 or absf(gh9[j].y - gq9[1]) > 1e-4: cb9 += 1
		check("stage %s: every crate is where the browser game has it" % Store.STAGE_TAG[stn], cb9 == 0, cb9)
		if stn == 5:   # 1-2 puts you down in the bottom right corner of the map (the owner's choice); the enemies are as there
			check("stage 1-2: you start in the corner at the bottom right of the map, not at the browser game's south edge", w.start.x > 54.0 and w.start.z > 54.0 and Vector2(R9.start[0], R9.start[1]).distance_to(Vector2(w.start.x, w.start.z)) > 40.0, w.start)
		else: check("stage %s: you start where the browser game starts you" % Store.STAGE_TAG[stn], absf(w.start.x - R9.start[0]) < 1e-4 and absf(w.start.z - R9.start[1]) < 1e-4 and absf(w.start.yaw - R9.start[2]) < 1e-4, w.start)
	# ---------------- stage 2: the burning village ----------------
	gm.begin(2); var s2_V2: Dictionary = ref.stages["2"]
	var s2_cbad := 0
	for i in mini(w.crates.size(), s2_V2.crates.size()):
		if absf(w.crates[i].x - s2_V2.crates[i][0]) > 1e-4 or absf(w.crates[i].z - s2_V2.crates[i][1]) > 1e-4: s2_cbad += 1
	var s2_out := 0
	for cr2 in w.crates:
		var in2 := false
		for h2 in w.village.huts:
			var dx2: float = cr2.x - h2.x; var dz2: float = cr2.z - h2.z; var c2 := cos(float(h2.yaw)); var sn2 := sin(float(h2.yaw))
			if absf(dx2 * c2 - dz2 * sn2) < float(h2.W) / 2 and absf(dx2 * sn2 + dz2 * c2) < float(h2.D) / 2: in2 = true
		if not in2: s2_out += 1
	check("stage 2: 15 huts, two crates in every one and none out in the village (the antidotes are indoors: the owner's rule), each where the browser game has it",
		w.village.huts.size() == int(s2_V2.huts) and s2_cbad == 0 and w.crates.size() == 2 * w.village.huts.size() and s2_out == 0 and w.village.ghosts.is_empty() and w.village.ghost_at.size() == s2_V2.crates.size() - w.crates.size(),
		"%d huts %d crates %d off %d outside" % [w.village.huts.size(), w.crates.size(), s2_cbad, s2_out])
	check("stage 2: the crates out in the village leave no wall behind them", w.village.ghost_at.all(func(gp: Vector2): return Phys.collide_at(gp.x, 0.05, gp.y, 0.3, 1.0) == null))
	check("stage 2: zombies, one giant among them", en.list.all(func(e): return e.type == "zombie") and gm.boss != null and gm.boss.max_hp == 2200.0 and gm.boss.scale == 1.7 and en.list[1].max_hp == 180.0 and gm.antidotes == 1)
	check("stage 2: a zombie stoops from the moment it is put down, asleep or not (the browser game's spawn: 0.28 forward)", en.list.all(func(z9): return absf(z9.upper.rotation.x - 0.28) < 1e-6))
	# people, animals, robots and loot take no moon shadow, as in the browser game: their solid materials mark the stencil
	var s2_probe := MeshInstance3D.new(); s2_probe.mesh = BoxMesh.new(); var s2_pm := StandardMaterial3D.new(); s2_probe.material_override = s2_pm; en.add_child(s2_probe)
	var s2_glass := MeshInstance3D.new(); s2_glass.mesh = BoxMesh.new(); var s2_gm9 := StandardMaterial3D.new(); s2_gm9.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; s2_glass.material_override = s2_gm9; en.add_child(s2_glass)
	var s2_roots: Array = w.caster_roots; w.caster_roots = [en]   # (as the game sets them: what is under the enemies)
	w._flush_fresh(); w.caster_roots = s2_roots
	check("people, animals and robots take no moon shadow: their solid materials write the stencil the shadow layer passes by (see-through ones do not)",
		s2_pm.stencil_mode == BaseMaterial3D.STENCIL_MODE_CUSTOM and s2_pm.stencil_reference == MoonShadow.UNSHADOWED and (s2_pm.stencil_flags & BaseMaterial3D.STENCIL_FLAG_WRITE) != 0
		and s2_gm9.stencil_mode == BaseMaterial3D.STENCIL_MODE_DISABLED and MoonShadow.LAYER_SHADER.contains("stencil_mode read, compare_greater, %d;" % MoonShadow.UNSHADOWED)
		and MoonShadow.GRASS > MoonShadow.UNSHADOWED)   # (the layer draws only where the mark is below 2: neither people's 2 nor the savanna grass's 3)
	s2_probe.queue_free(); s2_glass.queue_free()
	var s2_up: MeshInstance3D = en.list[1].upper.get_child(0); var s2_cols: PackedColorArray = s2_up.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
	check("stage 2: a zombie has no hair, only its two pale eyes (the browser game's build: body, head, eyes)",
		s2_cols.size() == 4 * 24 and s2_cols[2 * 24].is_equal_approx(Color("fff0a0")) and s2_cols[3 * 24].is_equal_approx(Color("fff0a0")) and not s2_cols.has(Color("2c2c2a")))
	# no health in the village
	pl.invuln = 0.0; pl.hurt(500, Vector3.ZERO)
	check("stage 2: nothing takes health away", pl.hp == Player.MAX_HP)
	# a zombie drops, and gets back up unless it is shot again
	var s2_z1 = en.list[5]; var s2_zdir := Vector3(0, 0, 1)
	var s2_zk := en.damage(s2_z1, 500, s2_z1.pos, s2_zdir, false)
	check("stage 2: a zombie out of health drops but is not dead yet", not s2_zk and s2_z1.alive and s2_z1.downed and gm.kills == 0)
	pl.pos = Vector3(s2_z1.pos.x + 60, 0, s2_z1.pos.z); pl.invuln = 1e9
	for i in 190: en.update(0.02, 0.0)
	check("stage 2: left alone for 3.7 s it is back on its feet at full health", not s2_z1.downed and s2_z1.hp == 180.0 and s2_z1.revived and s2_z1.alert)
	var s2_m0: int = Store.save.money
	en.damage(s2_z1, 500, s2_z1.pos, s2_zdir, false); en.damage(s2_z1, 1, s2_z1.pos, s2_zdir, false)
	check("stage 2: shot again on the ground it is gone, and one that had got up pays 1,000, doubled", not s2_z1.alive and gm.kills == 1 and Store.save.money == s2_m0 + 1000 * Store.PAY, Store.save.money - s2_m0)
	var s2_z2 = en.list[5]; s2_m0 = Store.save.money
	en.damage(s2_z2, 500, s2_z2.pos, s2_zdir, true); en.damage(s2_z2, 1, s2_z2.pos, s2_zdir, true)
	check("stage 2: finished before it ever rose, with a shot to the head: 1,000 x 1.5 x 1.5, doubled", Store.save.money == s2_m0 + 2250 * Store.PAY, Store.save.money - s2_m0)
	# a bite: 5 seconds; the antidote takes 0.82 s to work and the gun is busy for 1.35 s
	pl.invuln = 0.0; gm.bitten(en.list[0])
	check("stage 2: a bite starts a 5 second countdown", gm.infected and gm.infect_t == 5.0)
	gm.bitten(en.list[0])
	check("stage 2: another bite takes a second off", absf(gm.infect_t - 4.0) < 1e-6)
	gm.use_antidote()
	check("stage 2: the syringe goes in: no shooting meanwhile, and the countdown holds", gm.inject_on and gm.antidotes == 0 and g.busy > 1.3)
	for i in 45: gm.update(0.02)
	check("stage 2: cured 0.82 s into the injection", not gm.infected and gm.inject_on)
	for i in 30: gm.update(0.02)
	check("stage 2: the hands are free again after 1.35 s", not gm.inject_on and g.busy == 0.0)
	# poison from a dash: 8 seconds, and with no antidote left it is the end
	gm.poison(en.list[0])
	check("stage 2: a dash poisons for 8 seconds", gm.poison_t == 8.0)
	gm.use_antidote()
	check("stage 2: with no antidote there is nothing to inject", not gm.inject_on)
	check("stage 2: a crate gives an antidote, up to five", gm.take_loot("anti") and gm.antidotes == 1)
	gm.antidotes = 5; check("stage 2: a sixth stays on the ground", not gm.take_loot("anti"))
	gm.antidotes = 0
	for i in 410: gm.update(0.02)
	check("stage 2: the poison runs out and so do you", gm.ended and gm.result == "poison")
	gm.begin(2); pl.invuln = 0.0; gm.bitten(en.list[0])
	for i in 260: gm.update(0.02)
	check("stage 2: five seconds after a bite with no cure you are one of them", gm.ended and gm.result == "zombie")
	# an ordinary zombie dashes once at 30% health; the boss rages at half and charges
	gm.begin(2); var s2_z3 = en.list[7]; pl.invuln = 1e9; pl.pos = Vector3(s2_z3.pos.x, 0, s2_z3.pos.z + 6.0)
	s2_z3.lod = 0.0; en.damage(s2_z3, 130, s2_z3.pos, s2_zdir, false); en.update(0.02, 0.0)
	check("stage 2: at 30% health a zombie screams and dashes", s2_z3.state == "dash" and s2_z3.dash_used, s2_z3.state)
	pl.invuln = 0.0; var s2_hitp := false
	for i in 60:
		en.update(0.02, 0.0)
		if gm.poison_t > 0.0: s2_hitp = true; break
	check("stage 2: the dash reaches you and poisons", s2_hitp and s2_z3.state == "move")
	gm.begin(2); var s2_zb = gm.boss; pl.invuln = 1e9; pl.pos = Vector3(s2_zb.pos.x, 0, s2_zb.pos.z + 12.0); s2_zb.yaw = 0.0
	var s2_sp0: float = s2_zb.speed; s2_zb.lod = 0.0; en.damage(s2_zb, 1200, s2_zb.pos, s2_zdir, false); en.update(0.02, 0.0)
	check("stage 2: at half health the boss rages and is 1.9 times as fast", s2_zb.rage and absf(s2_zb.speed - s2_sp0 * 1.9) < 1e-5)
	var s2_ft: float = s2_zb.flash_t; s2_zb.flash_t = 0.0; en._glow(s2_zb, "rage")   # (as the next frame does once the hit's flash is over)
	var s2_rm: StandardMaterial3D = (s2_zb.upper.get_child(0) as MeshInstance3D).material_override; var s2_ov: StandardMaterial3D = (s2_zb.upper.get_child(0) as MeshInstance3D).material_overlay
	check("stage 2: raging it turns red as the browser game's (its colours times 1, 0.4, 0.36, and a red glow that pulses about 0.3)",
		s2_rm.albedo_color.is_equal_approx(World.lin(Color(1, 0.4, 0.36))) and not s2_rm.emission_enabled and s2_ov != null and s2_ov.blend_mode == BaseMaterial3D.BLEND_MODE_ADD
		and absf(s2_ov.albedo_color.srgb_to_linear().r - 0.3) <= 0.141 and absf(s2_ov.albedo_color.srgb_to_linear().g - 0.02) < 0.002, s2_ft)
	pl.invuln = 0.0; var s2_stunned := false
	for i in 400:
		pl.pos = Vector3(s2_zb.pos.x, 0, s2_zb.pos.z + 8.0) if s2_zb.state == "move" else pl.pos
		en.update(0.02, 0.0)
		if pl.stun_t > 0.0: s2_stunned = true; break
	check("stage 2: its charge knocks you out for 2 seconds", s2_stunned and absf(pl.stun_t - 2.0) < 0.05 and pl.hp == Player.MAX_HP, pl.stun_t)
	pl.in_f = 1.0; var s2_before2 := pl.pos; pl.vel = Vector3.ZERO; pl.update(0.02, null, 0.0)
	check("stage 2: knocked out, you cannot walk", pl.pos.distance_to(s2_before2) < 0.01)
	pl.in_f = 0.0; pl.stun_t = 0.0
	# zombies hear gunfire half as far again as anyone (the owner's rule)
	gm.begin(2); pl.invuln = 1e9
	var s2_ea = en.list[9]; var s2_ea0: bool = s2_ea.alert; var s2_np: Vector3 = s2_ea.pos + Vector3(13.0, 0, 0)
	en.noise(s2_np, 10.0); var s2_heard: bool = s2_ea.alert
	var s2_eb = null
	for z9 in en.list:
		if not z9.alert and Vector2(z9.pos.x - s2_np.x, z9.pos.z - s2_np.z).length() > 16.0 and not z9.boss: s2_eb = z9; break
	en.noise(s2_eb.pos + Vector3(16.0, 0, 0), 10.0)
	check("stage 2: zombies hear a shot half as far again as anyone: 13 m off a 10 m shot one comes, 16 m off one sleeps on", Enemies.ZOMBIE_EAR == 1.5 and not s2_ea0 and s2_heard and not s2_eb.alert, [s2_ea0, s2_heard])
	# stage 2's looks, as the browser game's village
	check("stage 2: no harbour behind the village (skyline, water, the ship), no blinking mast, and a bigger moon (92 to the docks' 62)",
		w._port.size() == 8 and w._port.all(func(n9): return not n9.visible) and w.blink.is_empty() and (w.moon_spr.mesh as QuadMesh).size == Vector2(92, 92))
	var s2_ground: MeshInstance3D = null; var s2_sil: MultiMeshInstance3D = null; var s2_crowns: MeshInstance3D = null; var s2_cards := {}
	for n9 in w.group.get_children():
		if n9 is MeshInstance3D and (n9 as MeshInstance3D).mesh is PlaneMesh and ((n9 as MeshInstance3D).mesh as PlaneMesh).size == Vector2(260, 260): s2_ground = n9
		if n9 is MultiMeshInstance3D and (n9 as MultiMeshInstance3D).multimesh.instance_count == 170: s2_sil = n9
		if n9 is MeshInstance3D and n9.name == "Crowns": s2_crowns = n9
		if n9 is MeshInstance3D and (n9 as MeshInstance3D).material_override is ShaderMaterial and w.fire_mats.has((n9 as MeshInstance3D).material_override): s2_cards[(n9 as MeshInstance3D).material_override] = n9
	var s2_gm: StandardMaterial3D = s2_ground.material_override if s2_ground else null
	check("stage 2: the ground is the browser game's earth-and-grass picture, 24 times each way, roughness 1",
		s2_gm != null and s2_gm.albedo_texture != null and s2_gm.uv1_scale == Vector3(24, 24, 1) and s2_gm.roughness == 1.0)
	var s2_sm: StandardMaterial3D = s2_sil.material_override if s2_sil else null
	check("stage 2: the black forest on the horizon takes no fog (drawn after the fog layer)", s2_sm != null and s2_sm.render_priority == Gfx.PRIO_BACKDROP and s2_sm.disable_fog)
	var s2_cab: AABB = Village.crown_mesh().get_aabb(); var s2_cc: Array = w.village.crown_colors; var s2_hsl_ok := s2_cc.size() == 95 + 150
	for cc9: Color in s2_cc:
		var mx := maxf(cc9.r, maxf(cc9.g, cc9.b)); var mn := minf(cc9.r, minf(cc9.g, cc9.b)); var ll := (mx + mn) / 2.0
		if absf((mx - mn) / (1.0 - absf(2.0 * ll - 1.0)) - 0.35) > 0.002 or ll < 0.0899 or ll > 0.1401 or cc9.g <= cc9.r: s2_hsl_ok = false
	check("stage 2: a pine's crown is three cones stacked (0.11 to 1.10 of its height), green as the browser game's (HSL: saturation 0.35, lightness 0.09 to 0.14)",
		absf(s2_cab.position.y - 0.11) < 1e-3 and absf(s2_cab.end.y - 1.10) < 1e-3 and absf(s2_cab.size.x - 1.95) < 0.01 and s2_hsl_ok, [s2_cab, s2_hsl_ok])
	var s2_cn: PackedVector3Array = s2_crowns.mesh.surface_get_arrays(0)[Mesh.ARRAY_NORMAL] if s2_crowns else PackedVector3Array(); var s2_upn := 0
	for nn9 in s2_cn: if nn9.y > 0.9: s2_upn += 1
	check("stage 2: the crowns, stretched tall, light as three.js lights them (their slopes face out, not up at the sky)",
		s2_crowns != null and s2_cn.size() > 0 and s2_upn == 0 and (s2_crowns.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR] as PackedColorArray).size() == s2_cn.size(), s2_upn)
	var s2_want := [0, 0, 0]
	for f9 in w.village.fires: s2_want[0] += roundi(5 + f9[3] * 5); s2_want[1] += roundi(4 + f9[3] * 4); s2_want[2] += roundi(6 + f9[3] * 8)
	var s2_fire_ok := w.fire_mats.size() == 3 and s2_cards.size() == 3
	if s2_fire_ok:
		for k9 in 3:
			var fm9: ShaderMaterial = w.fire_mats[k9]; var verts: int = ((s2_cards[fm9] as MeshInstance3D).mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
			var want9: Array = [[9.0, 6.5, 2.2, "blend_mix", 2], [0.0, 1.0, 0.0, "blend_add", 3], [5.0, 2.2, 1.4, "blend_add", 4]][k9]
			if verts != s2_want[k9] * 4 or absf(fm9.get_shader_parameter("rise") - want9[0]) > 1e-6 or absf(fm9.get_shader_parameter("life") - want9[1]) > 1e-6 or absf(fm9.get_shader_parameter("spread") - want9[2]) > 1e-6 \
					or not fm9.shader.code.contains(want9[3]) or fm9.render_priority != want9[4] or absf(fm9.get_shader_parameter("fogD") - 0.019) > 1e-6: s2_fire_ok = false
	check("stage 2: each fire is the browser game's cards: smoke (5 + 5p, rising 9 m over 6.5 s), flames (4 + 4p, added light), embers (6 + 8p, rising 5 m over 2.2 s)", s2_fire_ok, s2_want)
	gm.begin(1)
	check("stage 1: the harbour is back behind the yard, the mast blinks, the moon is the docks' size", w._port.all(func(n9): return n9.visible) and not w.blink.is_empty() and (w.moon_spr.mesh as QuadMesh).size == Vector2(62, 62) and w.fire_mats.is_empty())
	# ---------------- stage 3: the lab ----------------
	gm.begin(3); var lab: Lab = w.lab; var an: Animals = en.animals; pl.invuln = 0.0
	check("stage 3: 48 animals in ten cages (six of each kind where the browser game has twelve: the owner's rule, the lions big), the giant gorilla in the last", en.list.size() == 48 and gm.goal == 48 and lab.cages[7].animals.size() == 6 and gm.boss != null and gm.boss.max_hp == 5200.0 and gm.boss.scale == 3.0 and lab.cages[5].animals.size() == 3 and lab.cages[8].animals.size() == 2
		and [0, 1, 2, 3, 4, 6].all(func(i): return lab.cages[i].animals.size() == 6), en.list.size())
	var zb3 = lab.cages[0].animals[0]; var gb3 = lab.cages[9].animals[0]
	# the lab as the browser game draws it
	var l3_tex := {}   # what each lab picture is put on
	for n9 in w.group.find_children("*", "MeshInstance3D", true, false):
		var m9 = (n9 as MeshInstance3D).material_override
		if m9 is StandardMaterial3D and (m9 as StandardMaterial3D).albedo_texture != null:
			var tx9: Texture2D = (m9 as StandardMaterial3D).albedo_texture; l3_tex[tx9] = int(l3_tex.get(tx9, 0)) + 1
	check("stage 3: the floor is pale tiles (27 times each way), the walls white panels with the teal band and dark skirting, and stencilled signs on three walls",
		l3_tex.has(Lab.tiles_tex()) and l3_tex.get(Lab.wall_tex(), 0) >= 8 and l3_tex.has(Lab._tx.sign1) and l3_tex.get(Lab._tx.sign1, 0) == 2 and l3_tex.has(Lab._tx.sign2), l3_tex.size())
	check("stage 3: hazard paint round every cage, on its kick plates and under the window; each cage's number on the floor; straw inside",
		l3_tex.get(Lab.hazard_tex(), 0) >= 40 + 40 + 1 and range(1, 11).all(func(n9): return l3_tex.has(Lab.num_tex(n9))) and l3_tex.get(Lab.straw_tex(), 0) == 10 and l3_tex.has(Lab.door_tex()))
	var l3_untoned := w.group.find_children("*", "MultiMeshInstance3D", true, false).filter(func(n9): return n9.material_override is ShaderMaterial)
	check("stage 3: the ceiling panels shine white as the browser game's (1.6, 1.7, 1.8, not tone mapped)",
		l3_untoned.size() == 1 and (l3_untoned[0].material_override as ShaderMaterial).get_shader_parameter("mul") == Vector3(1.6, 1.7, 1.8))
	check("stage 3: the scientist has his wild white hair, goggles, ears and legs (the browser game's monkey)", lab._mk_head != null and lab._mk_head.get_child_count() == 2 and lab._leg_l != null and lab._leg_r != null)
	# the animals, part for part as AnimalKit.quad
	var zs3: Dictionary = Animals.quad_spec("zebra"); var ts3: Dictionary = Animals.quad_spec("tiger"); var hs3: Dictionary = Animals.quad_spec("hippo")
	check("stage 3: a zebra is an egg-shaped striped body (a sphere scaled 0.66 x 0.84 x 1.95) on hoofed legs, stripes on its body and neck, its mane plain",
		zs3.P[0][9] == true and zs3.P[0][8] == false and zs3.P[3][8] == true and zs3.plain and zs3.legs.size() == 4 and Animals.kit_tex("zebra") != null and zb3.legs.size() == 4
		and ((zb3.legs[0].get_child(0) as MeshInstance3D).mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() == 48)
	check("stage 3: cats open their jaws (a jaw on its own pivot), the hippo tips its head and drops its jaw",
		ts3.subs.size() == 1 and ts3.subs[0].name == "jaw" and hs3.subs.map(func(sb): return sb.name) == ["head", "jaw"] and lab.cages[6].animals[0].jaw != null and lab.cages[2].animals[0].head != null and lab.cages[2].animals[0].jaw != null)
	# the gorillas: KongKit's rig, the head and chest hit spheres riding on it (D7)
	check("stage 3: the giant gorilla is the browser game's rig (hips, torso, head, arms and forearms, legs and shins)",
		gb3.rig.has("torso") and gb3.rig.has("foreL") and gb3.rig.has("shinR") and gb3.legs.is_empty() and gb3.parts[0].has("node") and gb3.parts[1].has("node"))
	var g3_o0: Vector3 = gb3.parts[0].o
	gb3.k = {"mode": "beat", "t": 0.3, "combo": 0, "arm": 1, "hit": true, "chargeCd": 9.0, "jumpCd": 9.0, "summonCd": 9.0, "summons": 0, "engaged": 0.0, "called": true}
	for i in 30: en.animals._kong(gb3, 0.02, 0.0, 10.0, 0.0)
	check("stage 3: rearing up to beat its chest, its head's hit sphere goes up with it (it follows the pose)", gb3.parts[0].o.y > g3_o0.y + 0.15, [g3_o0, gb3.parts[0].o])
	var mb3 := Gfx.merge_boxes([[1, 1, 1, 0, 0, 0, "ffffff", [0.5, 0.5, 0]]]).surface_get_arrays(0)[Mesh.ARRAY_NORMAL] as PackedVector3Array
	var want3 := (Basis(Vector3.UP, 0.5) * Basis(Vector3.RIGHT, 0.5)) * Vector3(0, 1, 0)
	check("merged boxes turn as three.js turns a geometry: x first, then y, then z", mb3.has(want3) or Array(mb3).any(func(nn): return nn.distance_to(want3) < 1e-4))
	check("stage 3: bullets pass between the bars but stop on the boss's glass", not Phys.raycast_static(Vector3(-37.5, 1.5, 20.0), Vector3(0, 0, 1), 10.0) and Phys.raycast_static(Vector3(14.7, 1.5, -20.0), Vector3(0, 0, -1), 12.0))
	en.damage(gb3, 500, gb3.pos, Vector3(0, 0, 1), false)
	check("stage 3: nothing hurts the boss behind its glass", gb3.hp == 5200.0)
	for i in 495: lab.update(0.02)
	check("stage 3: 9.9 s in every cage is still shut", not lab.cages[0].open and lab.next_cage().n == 1)
	var col3: int = Phys.colliders.size()
	# the grid redone only round what went must be the one a whole new grid would be (then the whole one is kept, as before)
	var nav_as_whole := func(px: float, pz: float) -> bool:
		var nb := Phys.nav_blocked.duplicate(); var pb := Phys._pblk.duplicate(); var pd := Phys._pdist0.duplicate(); var fl := Phys.nav_dist.duplicate()
		Phys.build_nav(); Phys.update_flow(px, pz)
		return nb == Phys.nav_blocked and pb == Phys._pblk and pd == Phys._pdist0 and fl == Phys.nav_dist and nb.count(1) > 0
	var nav_before := Phys.nav_blocked.duplicate()
	for i in 10: lab.update(0.02)
	check("stage 3: at 10 s the first cage opens: its four walls stop blocking and the zebras are let out", lab.cages[0].open and Phys.colliders.size() == col3 - 4 and not zb3.caged and zb3.release_t > 0.0 and lab.next_cage().n == 2)
	check("stage 3: an opened cage's walls leave the grid round them only, and it is the grid a whole new one would be", nav_before != Phys.nav_blocked and nav_as_whole.call(pl.pos.x, pl.pos.z))
	for i in 750: lab.update(0.02)
	check("stage 3: the second opens 15 s later", lab.cages[1].open and not lab.cages[2].open)
	# riding: a zebra from the floor, a giraffe only from a zebra
	for i in 60: en.update(0.02, 0.0)
	pl.pos = Vector3(zb3.pos.x, 0, zb3.pos.z + 1.5); pl.yaw = 0.0; pl.grounded = true
	var gf3 = lab.cages[5].animals[0]
	check("stage 3: a zebra can be mounted from the floor, a giraffe cannot", an.ride_find() == zb3 and not an.ride_ok(gf3) == true or gf3.caged)
	an.ride_on(zb3)
	check("stage 3: riding a zebra tames it, and that counts like a kill", an.m == zb3 and zb3.tamed and gm.calm == 1 and an.tier == 1)
	check("stage 3: the zebra under you has its whole 150 (1.45.0, the owner's rule: the first mount as it was, where the giraffe's 5,200 and the elephant's 12,000 stay at two thirds)",
		zb3.max_hp == 150.0 and zb3.hp == 150.0 and float(Animals.ANIMALS.zebra.hp) == 150.0 and Animals.hp_of("zebra", 150.0) == 150.0
		and Animals.hp_of("giraffe", float(Animals.ANIMALS.giraffe.hp)) == 3467.0 and Animals.hp_of("elephant", float(Animals.ANIMALS.elephant.hp)) == 8000.0, [zb3.max_hp, zb3.hp])
	pl.in_f = 1.0; var p3: Vector3 = zb3.pos
	for i in 50: pl.update(0.02, null, 0.0)
	check("stage 3: it goes where you steer it, and you sit on its back", zb3.pos.distance_to(p3) > 2.0 and absf(pl.pos.y - (zb3.pos.y + 1.62 - 0.7)) < 1e-4, zb3.pos.distance_to(p3))
	pl.in_f = 0.0
	# a blow meant for you lands on the animal under you, and it bleeds
	var bf3 = lab.cages[1].animals[0]; bf3.caged = false; var hp3: float = zb3.hp
	an.hit(bf3, "gore")
	check("stage 3: up on a zebra the buffalo's horns hit the zebra: 25, and it bleeds", zb3.hp == hp3 - 25.0 and pl.hp == Player.MAX_HP and zb3.bleed_n == 1 and pl.stun_t == 0.0, zb3.hp)
	# the browser game's ridden mount glows a moment when it is hit (its body's emissive 0.6, 0.35, 0.2 for the flash)
	en.damage(zb3, 1.0, zb3.pos, Vector3(0, 0, 1), false); en.update(0.02, 0.0)
	var fl3_on := 0; var fl3_body := 0
	for fl3_n in (zb3.g as Node3D).find_children("*", "MeshInstance3D", true, false):
		if fl3_n.has_meta("body"): fl3_body += 1; fl3_on += 1 if (fl3_n as MeshInstance3D).material_overlay == en._flash_mat else 0
	for i in 5: en.update(0.02, 0.0)
	var fl3_off := true
	for fl3_n in (zb3.g as Node3D).find_children("*", "MeshInstance3D", true, false):
		if fl3_n.has_meta("body") and (fl3_n as MeshInstance3D).material_overlay != null: fl3_off = false
	check("stage 3: the zebra you ride glows a moment when it is hit, as there (the hit flash on its whole body, then gone)", fl3_body >= 5 and fl3_on == fl3_body and fl3_off, [fl3_body, fl3_on])
	an.ride_off(false)
	check("stage 3: off again, standing beside it", an.m == null and pl.grounded and not zb3.ridden)
	# boxed in on every side: down where it stood, on the floor, not up on a low box at its middle (the review's rule; beside it
	# a step up to 0.6 m is still taken, as the browser game's)
	var bx_p0 := pl.pos; an.ride_on(zb3); var bx_g: float = zb3.R + Player.R + 0.35; var bx_cy := cos(zb3.yaw); var bx_sy := sin(zb3.yaw); var bx_cols := []
	for o in [[bx_cy, -bx_sy], [-bx_cy, bx_sy], [-bx_sy, -bx_cy], [bx_sy, bx_cy]]:
		var bx_x: float = zb3.pos.x + o[0] * bx_g; var bx_z: float = zb3.pos.z + o[1] * bx_g
		bx_cols.push_back(Phys.add_collider(bx_x - 0.3, zb3.pos.y, bx_z - 0.3, bx_x + 0.3, zb3.pos.y + 2.0, bx_z + 0.3))
	bx_cols.push_back(Phys.add_collider(zb3.pos.x + 0.1, zb3.pos.y, zb3.pos.z - 0.2, zb3.pos.x + 0.5, zb3.pos.y + 0.4, zb3.pos.z + 0.2))   # a low box at its middle
	an.ride_off(false); var bx_y: float = pl.pos.y - zb3.pos.y; var bx_at := Vector2(pl.pos.x - zb3.pos.x, pl.pos.z - zb3.pos.z).length()
	for b in bx_cols: Phys.remove_collider(b)
	check("stage 3: boxed in on every side you get down where it stood, on the floor, not up on a low box there", an.m == null and bx_at < 0.001 and absf(bx_y) < 0.05, [bx_at, bx_y])
	pl.pos = bx_p0
	# on foot: gored (25, out cold 3 s, a wound), bitten, tossed
	an.hit(bf3, "gore")
	check("stage 3: on foot the buffalo's charge takes 25, knocks you out for 3 s and opens a wound", pl.hp == Player.MAX_HP - 25.0 and absf(pl.stun_t - 3.0) < 1e-6 and an.bleed_n == 1 and an.bleed_t == 10.0)
	pl.stun_t = 0.0; var hp4: float = pl.hp
	for i in 100: an.bleed_update(0.02)
	check("stage 3: a wound takes 5 a second", absf((hp4 - pl.hp) - 10.0) <= 1.0, hp4 - pl.hp)
	an.bleed_add(); check("stage 3: a second wound stacks and restarts the clock", an.bleed_n == 2 and an.bleed_t == 10.0)
	gm.take_loot("hp"); check("stage 3: a potion stops the bleeding", an.bleed_n == 0 and an.bleed_t == 0.0)
	var rh3 = lab.cages[3].animals[0]; pl.pos = Vector3(0, 0, 0); pl.vel = Vector3.ZERO
	an.toss(rh3)
	check("stage 3: a rhino's horn sends you straight up at 13 m/s", pl.toss_on and pl.vel == Vector3(0, 13, 0))
	var top3 := 0.0
	for i in 200:
		pl.update(0.02, null, 0.0); top3 = maxf(top3, pl.pos.y)
		if not pl.toss_on: break
	check("stage 3: up about 4.4 m and down again: 50 and a wound", not pl.toss_on and top3 > 4.0 and top3 < 4.8 and an.bleed_n == 1, top3)
	var tg3 = lab.cages[6].animals[0]; pl.invuln = 0.0
	check("stage 3: a tiger's roar makes you run for a second", an.fear(tg3) and pl.fear_t == 1.0)
	pl.fear_t = 0.0; an.bleed_stop()
	# the male lion's roar
	var ln3 = lab.cages[7].animals[0]; ln3.caged = false; var el3 = lab.cages[8].animals[0]; el3.caged = false; el3.hp = 1000.0; el3.pos = ln3.pos + Vector3(5, 0, 0)
	an.king_roar(ln3)
	check("stage 3: the lion's roar gives the others a third of their health back and makes them faster (an elephant: of its 8,000 since 1.43.3)", el3.max_hp == 8000.0 and el3.hp == 1000.0 + 8000.0 * 0.35 and absf(el3.buff - 1.1) < 1e-6 and el3.kneel_t == 1.2, [el3.max_hp, el3.hp])
	# money: an animal's own price, a giraffe's head takes ten times
	gm.begin(3); var m3: int = Store.save.money; var z3b = w.lab.cages[0].animals[1]; z3b.caged = false
	en.damage(z3b, 999, z3b.pos, Vector3(0, 0, 1), false)
	var r3b = w.lab.cages[3].animals[1]; r3b.caged = false; en.damage(r3b, 9999, r3b.pos, Vector3(0, 0, 1), false)
	check("stage 3: a zebra pays 1,000, a rhino 3,000, both doubled", Store.save.money == m3 + 4000 * Store.PAY and gm.kills == 2, Store.save.money - m3)
	check("stage 3: a giraffe's head takes ten times the damage", w.lab.cages[5].animals[0].head_x == 10.0)
	# the gorilla: out of its cage it punches for 500
	var kg = gm.boss; kg.caged = false; kg.release_t = 0.0; kg.fury = true; kg.angry = true; kg.alert = true; kg.lod = 0.0; pl.invuln = 0.0; pl.hp = Player.MAX_HP
	pl.pos = Vector3(kg.pos.x, 0, kg.pos.z + en.stop_dist(kg) + 1.0); kg.yaw = 0.0; kg.k = {}
	var hit3 := false
	for i in 150:
		en.update(0.02, 0.0); pl.pos = Vector3(kg.pos.x, 0, kg.pos.z + en.stop_dist(kg) + 1.0); pl.vel = Vector3.ZERO
		if pl.hp < Player.MAX_HP: hit3 = true; break
	check("stage 3: the giant gorilla's haymaker takes 500", hit3 and pl.hp == Player.MAX_HP - 500.0, pl.hp)
	kg.k.mode = "beat"; kg.k.t = 1.49; kg.k.called = false; var g3: int = gm.goal; pl.invuln = 1e9
	en.update(0.02, 0.0); en.update(0.02, 0.0)
	check("stage 3: its chest-beating calls seven gorillas down, a quarter of its health each", an.minions() == 7 and gm.goal == g3 + 7 and en.list[en.list.size() - 1].max_hp == 1300.0, an.minions())
	pl.invuln = 0.0; pl.hp = Player.MAX_HP; gm.slam(kg)
	check("stage 3: under its leap you are done for", gm.ended and gm.result == "slam")
	# ---------------- stage 3-2: the lab, one cage at a time ----------------
	gm.begin(8); var lb8: Lab = w.lab; pl.invuln = 1e9
	check("stage 3-2: every cage is glass, and only the first is on a clock (5 s)", lb8.seq and lb8.cages[0].open_at == 5.0 and lb8.cages[1].held and lb8.cages[0].animals[0].glassed and lb8.cages[0].panels[0].col.glass)
	var z8 = lb8.cages[0].animals[0]; en.damage(z8, 999, z8.pos, Vector3(0, 0, 1), false)
	check("stage 3-2: nothing behind the glass can be hurt (a zebra: its whole 150 since 1.45.0, the owner's rule)", z8.alive and z8.hp == z8.max_hp and z8.max_hp == 150.0, [z8.hp, z8.max_hp])
	for i in 260: lb8.update(0.02)
	check("stage 3-2: the first cage opens at 5 s; the second waits for it to be emptied", lb8.cages[0].open and not lb8.cages[1].open and lb8.wait_left(lb8.cages[1]) == 12 and lb8.next_cage().n == 2)
	for e in lb8.cages[0].animals.slice(1): en.damage(e, 999, e.pos, Vector3(0, 0, 1), false)
	for i in 100: lb8.update(0.02)
	check("stage 3-2: one zebra left: the second cage stays shut", not lb8.cages[1].open and lb8.wait_left(lb8.cages[1]) == 1)
	en.animals.ride_on(z8)
	for i in 30: lb8.update(0.02)
	check("stage 3-2: taming the last one counts too: the monkey reaches for his button", lb8.wait_left(lb8.cages[1]) == 0 and (lb8.reach != null or lb8.cages[1].open_at < INF))
	for i in 60: lb8.update(0.02)
	check("stage 3-2: and half a second after the push the second cage opens", lb8.cages[1].open and not lb8.cages[2].open)
	en.animals.ride_off(true)
	# ---------------- stage 3-1: the safari ----------------
	gm.begin(7); var sf: Safari = w.safari; pl.invuln = 0.0
	check("stage 3-1: 93 animals living wild (seven big lions where the browser game has fourteen), a tower of 10,000, three crates up on it", en.list.size() == 93 and gm.goal == 93 and en.list.all(func(e): return e.wild) and sf.hp == 10000.0 and sf.slots.size() == 16 and w.crates[0].y == 3.84, sf.slots.size())
	check("stage 3-1: the stampede is five minutes away", sf.left() == 300.0 and not sf.stampede)
	pl.pos = Vector3(0, 3.84, 0); sf.update(0.02)
	check("stage 3-1: up on the platform counts as holding the tower", sf.on and sf.holds())
	sf.t = 299.99; sf.update(0.02)
	check("stage 3-1: at five minutes every wild animal is set off", sf.stampede and en.list.all(func(e): return e.fury and e.alert))
	var bf7 = null
	for e in en.list:
		if e.type == "buffalo": bf7 = e; break
	var s7 = sf.slots[0]; bf7.pos = Vector3(s7.x + s7.nx * 3.0, 0, s7.z + s7.nz * 3.0); bf7.lod = 0.0
	for i in 400:
		en.update(0.02, 0.0)
		if sf.hp < 10000.0: break
	check("stage 3-1: with you on the tower a buffalo rams the tower: 20 a blow", sf.hp == 9980.0, sf.hp)
	var col7: int = Phys.colliders.size(); sf.hurt(9990.0, Vector3.ZERO)
	check("stage 3-1: at zero the tower comes down and you fall with it", not sf.standing and Phys.colliders.size() == col7 - 16 and pl.stun_t >= 1.0 and not sf.holds())
	# ---------------- stage 4: the spaceship, one ship in three parts (1.37.0, the owner's): 4-1 its ┌ corridor, 4-2 the control room at its end, 4-3 the main hall beyond the control room's left door ----------------
	gm.begin(4); var s4_sh: Ship = w.ship; var s4_rb: Robots = en.robots; pl.invuln = 0.0
	var s4_kinds := {}
	for e in en.list: s4_kinds[e.type] = int(s4_kinds.get(e.type, 0)) + 1
	check("4-1: from the airlock, the corridor's robots alone (18 cameras, 12 patrols, 24 drones, 16 buried mines), no bee and no boss",
		s4_sh.part == "corr" and s4_kinds == {"cctv": 18, "patrol": 12, "droneA": 24, "mine": 16} and gm.goal == 70 and gm.boss == null and gm.mid == null
		and Vector2(pl.pos.x - Ship.START.x, pl.pos.z - Ship.START.z).length() < 0.01 and not s4_sh.key_obj.visible, s4_kinds)
	# the owner's 4-1 (1.27.0): a corridor bent like a ㄱ turned over to the right (┌), no crates and so no health potions; at its end
	# the control room's door, behind it the control room, in its left wall the door onto a passage north to the main hall (1.37.0)
	var s4_V: Array = Ship.ROOMS[Ship.LEG_W]; var s4_E: Array = Ship.ROOMS[Ship.LEG_E]; var s4_BRm: Array = Ship.ROOMS[0]; var s4_P: Array = Ship.ROOMS[Ship.PASS]; var s4_H: Array = Ship.ROOMS[2]
	var s4_legs: bool = s4_V[3] - s4_V[1] >= 90.0 and s4_E[2] - s4_E[0] >= 90.0 and is_equal_approx(s4_E[0], s4_V[2]) and is_equal_approx(s4_E[1], s4_V[1])
	var s4_walk := [Ship.room_at(Ship.START.x, 10.0), Ship.room_at(Ship.START.x, -65.0), Ship.room_at(20.0, -65.0), Ship.room_at(75.0, -65.0), Ship.room_at(61.0, -92.0), Ship.room_at(66.5, -146.5)]
	var s4_off := [Ship.room_at(-41.75, -80.0), Ship.room_at(0.0, -7.5), Ship.room_at(20.0, -40.0), Ship.room_at(-30.0, 10.0), Ship.room_at(-55.0, -65.0), Ship.room_at(70.0, -92.0), Ship.room_at(100.0, -40.0)]
	var s4_join: bool = is_equal_approx(s4_BRm[0], s4_E[2]) and s4_BRm[1] < s4_E[1] and s4_BRm[3] > s4_E[3] and is_equal_approx(s4_P[3], s4_BRm[1]) and is_equal_approx(s4_P[1], s4_H[3]) and s4_P[0] > s4_BRm[0] and s4_P[2] < s4_BRm[0] + 6.0
	check("stage 4 is one ship: from the airlock straight north up the corridor's west leg (95 m), right along its east leg (95 m) to the control room behind the door at its end; by that door, in the control room's left (north) wall, a door onto a passage north to the main hall",
		s4_legs and s4_join and s4_walk.all(func(r): return not r.is_empty()) and s4_off.all(func(r): return r.is_empty()) and s4_walk[1] == s4_V and s4_walk[2] == s4_E
		and s4_walk[3] == s4_BRm and s4_walk[4] == s4_P and s4_walk[5] == s4_H and s4_sh.doors.size() == 3 and s4_sh.doors.map(func(d): return d.mode) == ["shut", "shut", "shut"],
		[s4_legs, s4_join, s4_walk.map(func(r): return r.size()), s4_off.map(func(r): return r.size())])
	# the same ship whichever part is played: the same walls, floors and fittings (only the crates within reach, 4-2's blocks under the crates on its stairs, and the doors' states differ)
	var s4_sig := func() -> Array:
		var n := 0; var hsh := 0
		for b: Phys.Box in Phys.colliders:
			if b.kind == "wood" or b.door: continue
			n += 1
			for v: float in [b.minx, b.miny, b.minz, b.maxx, b.maxy, b.maxz]: hsh = (hsh * 31 + roundi(v * 100.0) + 1000003) % 1000000007
		return [n, hsh, Phys.PIT != null, w.lamps.size(), w.blink.size()]
	var s4_sig41: Array = s4_sig.call()
	gm.begin(15); var s4_sig43: Array = s4_sig.call(); var one_c43: Array = w.crates.map(func(c): return Vector3(c.x, c.y, c.z))
	gm.begin(14); var s4_sig42: Array = s4_sig.call(); var one_c42: Array = w.crates.map(func(c): return Vector3(c.x, c.y, c.z))
	gm.begin(4); s4_sh = w.ship
	check("stage 4's three parts are played on the same ship: the same walls and fittings, the same lamps, the hall's pit in its floor in each (4-2 has the four blocks under the crates on its stairs besides)",
		s4_sig41 == s4_sig43 and s4_sig42[0] == s4_sig41[0] + 4 and s4_sig42.slice(2) == s4_sig41.slice(2) and bool(s4_sig41[2]), [s4_sig41, s4_sig42, s4_sig43])
	# the crates (none in 4-1): each part has those within its reach, as before 1.37.0 (thirteen along the corridor in 4-2 and in 4-3,
	# the same in both; 4-2's four on the control room's floor, four on its stairs and three up on its gallery; 4-3's seven on the hall's walkway)
	var one_by := func(one_list: Array) -> Dictionary:
		var one_bm := {}
		for one_v: Vector3 in one_list:
			var one_r := Ship.room_at(one_v.x, one_v.z); var one_k := ("" if one_r.is_empty() else str(one_r[5])) + (" up" if one_v.y > 0.1 else ""); one_bm[one_k] = int(one_bm.get(one_k, 0)) + 1
		return one_bm
	var one_corr := func(one_list: Array) -> Array: return one_list.filter(func(one_v: Vector3) -> bool: return not Ship.room_at(one_v.x, one_v.z).is_empty() and str(Ship.room_at(one_v.x, one_v.z)[5]) == "corr")
	var one_cbad := []; var one_BRc: Dictionary = Ship.BRIDGE; var one_hdm := Ship.door_mid(Ship.DOORS[1])
	for one_v: Vector3 in one_c42 + one_c43:
		if one_v.y > 0.1: continue   # (4-2's on its stairs and gallery: checked with them, below)
		var one_r := Ship.room_at(one_v.x, one_v.z); var one_k: String = "" if one_r.is_empty() else str(one_r[5]); var one_ok := one_k != "" and one_k != "pass"
		one_ok = one_ok and one_v.x > one_r[0] + 1.2 and one_v.x < one_r[2] - 1.2 and one_v.z > one_r[1] + 1.2 and one_v.z < one_r[3] - 1.2 and Ship.DOORS.all(func(D): return Ship.door_mid(D).distance_to(Vector2(one_v.x, one_v.z)) >= 4.0)
		if one_k == "corr":
			one_ok = one_ok and Vector2(one_v.x - Ship.START.x, one_v.z - Ship.START.z).length() > 12.0
			for one_q: Array in Ship.BARS_41:
				var one_hx: float = Ship.BAR_HALF[0] if one_q[2] else Ship.BAR_HALF[1]; var one_hz: float = Ship.BAR_HALF[1] if one_q[2] else Ship.BAR_HALF[0]
				if absf(one_v.x - one_q[0]) < one_hx + 0.6 and absf(one_v.z - one_q[1]) < one_hz + 0.6: one_ok = false
		if one_k == "bridge": one_ok = one_ok and one_v.x < one_BRc.winX - 1.2 and one_v.z > one_BRc.z0 + 6.2 and one_v.z < one_BRc.z1 - 6.2   # (not under its gallery, not on its stairs)
		if one_k == "hall":
			one_ok = one_ok and not Ship.in_pit(one_v.x, one_v.z, 1.4) and one_hdm.distance_to(Vector2(one_v.x, one_v.z)) >= 8.0
			for one_hb in Ship.HALL_BEATS: one_ok = one_ok and Geometry2D.get_closest_point_to_segment(Vector2(one_v.x, one_v.z), Vector2(one_hb[0], one_hb[1]), Vector2(one_hb[2], one_hb[3])).distance_to(Vector2(one_v.x, one_v.z)) >= 1.8
		if not one_ok: one_cbad.push_back(one_v)
	check("the ship's crates: none in 4-1; in 4-2 the corridor's thirteen, four on the control room's floor (not under its gallery), four on its stairs and three up on its gallery; in 4-3 the same thirteen along the corridor and seven on the hall's walkway, clear of the pit's rim, its door and the patrols' beats; along the corridor clear of the barricades and the airlock",
		one_by.call(one_c42) == {"corr": 13, "bridge": 4, "bridge up": 7} and one_by.call(one_c43) == {"corr": 13, "hall": 7} and one_corr.call(one_c42) == one_corr.call(one_c43) and one_cbad.is_empty(),
		[one_by.call(one_c42), one_by.call(one_c43), one_cbad])
	check("4-1: no crates anywhere (so no health potions to be had); 4-2 and 4-3 keep theirs", w.crates.is_empty() and w.crate_mm == null, w.crates.size())
	var s4_bars: Array = Phys.colliders.filter(func(b: Phys.Box) -> bool: return absf(b.maxy - 1.15) < 1e-4 and b.miny < 0.01 and absf((b.maxx - b.minx) * (b.maxz - b.minz) - 3.0 * 0.7) < 1e-3)
	check("4-1: thirteen barricades (3 m long, 0.7 m thick, 1.15 m high) along the walls, alternating sides: six up the west leg, seven along the east", s4_bars.size() == 13 and Ship.BARS_41.size() == 13
		and s4_bars.filter(func(b: Phys.Box) -> bool: return b.maxz - b.minz > b.maxx - b.minx).size() == 6, s4_bars.size())
	# its mines: most of them buried behind barricades, in the strip between the barricade and its wall, where it hides them
	var s4_mn: Array = en.list.filter(func(e): return e.type == "mine"); var s4_hid := 0; var s4_seen := 0; var s4_in := 0
	for m in s4_mn:
		var cv: int = m.k.get("cover", -9)
		if cv < 0: continue
		var q: Array = Ship.BARS_41[cv]; var along_x: bool = q[2]; var bm := Vector2(m.pos.x, m.pos.z)
		var wall_d: float = minf(absf(bm.y - s4_E[1]), absf(bm.y - s4_E[3])) if along_x else minf(absf(bm.x - s4_V[0]), absf(bm.x - s4_V[2]))
		if wall_d < 1.35 and absf((bm.x - q[0]) if along_x else (bm.y - q[1])) < 0.7: s4_in += 1
		for off in [-6.0, -3.0, 0.0, 3.0, 6.0]:   # from the corridor's middle line, level with it and either way along
			var eye := Vector3(bm.x + off, 1.6, -65.0) if along_x else Vector3(-41.75, 1.6, bm.y + off)
			if Phys.line_of_sight(eye, Vector3(bm.x, 0.2, bm.y)): s4_seen += 1
			else: s4_hid += 1
	check("4-1: twelve of its sixteen mines lie buried behind barricades, between each and its wall, out of sight from the corridor's middle (one barricade has none); four out on the open floor",
		s4_mn.size() == 16 and s4_mn.filter(func(m): return int(m.k.get("cover", -9)) >= 0).size() == 12 and s4_in == 12 and s4_hid >= 12 * 5 * 0.85 and s4_mn.all(func(m): return m.bs == "hidden")
		and s4_mn.filter(func(m): return int(m.k.get("cover", -9)) == -1).size() == 4, [s4_in, s4_hid, s4_seen])
	# one of those: you walk past it down the middle of the corridor and it stays put; come round its barricade and it springs
	var s4_bm = s4_mn.filter(func(m): return int(m.k.get("cover", -9)) >= 0 and not Ship.BARS_41[int(m.k.cover)][2])[0]; var s4_bq: Array = Ship.BARS_41[int(s4_bm.k.cover)]
	var s4_far_x: float = -41.75 + (2.4 if s4_bm.pos.x < -41.75 else -2.4)
	var s4_cam0: Vector3 = cam.global_position   # (what the robots look at: the camera, at your eyes)
	for i in 30: pl.pos = Vector3(s4_far_x, 0, s4_bq[1] + 7.0 - i * 0.5); cam.global_position = pl.pos + Vector3(0, Player.EYE, 0); s4_bm.lod = 0.0; s4_bm.los_t = 0.0; en.update(0.02, 0.0)
	var s4_still: String = s4_bm.bs
	pl.pos = Vector3(s4_bm.pos.x, 0, s4_bq[1] - 4.5); cam.global_position = pl.pos + Vector3(0, Player.EYE, 0); s4_bm.los_t = 0.0
	for i in 3: en.update(0.02, 0.0)
	cam.global_position = s4_cam0
	check("4-1: a mine behind a barricade lies still while you walk past down the corridor on the far side, and springs once you come round the barricade's end",
		s4_still == "hidden" and s4_bm.bs != "hidden", [s4_still, s4_bm.bs])
	gm.begin(4); s4_sh = w.ship
	# the control room's door at the end of the east leg: shut, stops bullets, and says it is 4-2's
	var s4_D: Dictionary = s4_sh.doors[0]
	check("4-1: the control room's door closes the end of the corridor, shut, and stops bullets", s4_sh.doors.size() == 3 and s4_D.room == "bridge" and s4_D.part == "bridge" and s4_D.mode == "shut"
		and absf(float(s4_D.x) - (s4_E[2] - 0.3)) < 1e-4 and Phys.raycast_static(Vector3(50, 1.5, -65), Vector3(1, 0, 0), 20.0) and absf(Phys.rh_t - 7.5) < 0.01, Phys.rh_t)
	var s4_hints := []; var s4_keep_hint: Callable = gm.hint; gm.hint = func(t: String, _s: float) -> void: s4_hints.push_back(t)
	pl.pos = Vector3(float(s4_D.x) - 0.8, 0, -65.0); s4_sh.key_hint_t = 0.0; s4_sh.update(0.02, 0.0); gm.hint = s4_keep_hint
	check("4-1: walk up to it and it stays shut: you go through it in 4-2", s4_D.mode == "shut" and s4_hints.size() == 1 and str(s4_hints[0]).contains("4-2"), s4_hints)
	pl.invuln = 1e9; var s4_last = null
	for e in en.list.duplicate():
		if not e.alive: continue
		if s4_last == null: s4_last = e; continue
		en.damage(e, 1e6, e.pos, Vector3(0, 0, 1), false)
	var s4_hold: bool = not gm.ended and gm.goal - gm.kills == 1
	en.damage(s4_last, 1e6, s4_last.pos, Vector3(0, 0, 1), false)
	check("4-1 is cleared when the last of its seventy robots is down, mines and all (not before)", s4_hold and gm.ended and gm.result == "clear" and Store.save.cleared.has(4) and not Store.save.cleared.has(14), [s4_hold, gm.kills, gm.ended])
	gm.begin(14); s4_sh = w.ship; var bee4 = gm.mid; var s42_kinds := {}
	for s4_e in en.list: s42_kinds[s4_e.type] = int(s42_kinds.get(s4_e.type, 0)) + 1
	var one_fw := Vector2(-sin(pl.yaw), -cos(pl.yaw)); var one_toD: Vector2 = (Ship.door_mid(s4_sh.doors[0]) - Vector2(pl.pos.x, pl.pos.z)).normalized()
	check("4-2: the queen bee (여왕벌드론, 5,000) sealed in the control room with her escort, ten drones and five drone bees (the owner's: thirty drones in 1.29.0, ten since 1.31.0); you start in the corridor a few steps from its door, facing it; the hall's key in the commander's console",
		s4_sh.part == "bridge" and s42_kinds == {"gdrone": 1, "droneA": 10, "mbee": 5} and en.list[0] == bee4 and bee4 != null and bee4.name == "여왕벌드론" and bee4.max_hp == 5000.0 and bee4.scale == 1.25
		and en.list.all(func(e): return e.sealed) and en.list.filter(func(e): return e.from_bee).size() == 15 and gm.boss == null and gm.goal == 16 and Ship.room_at(pl.pos.x, pl.pos.z) == s4_E
		and Vector2(pl.pos.x - float(Ship.STARTS.bridge.x), pl.pos.z - float(Ship.STARTS.bridge.z)).length() < 0.01 and one_fw.dot(one_toD) > 0.99 and Ship.door_mid(s4_sh.doors[0]).distance_to(Vector2(pl.pos.x, pl.pos.z)) < 9.0
		and s4_sh.key_obj.visible and not s4_sh.key, [s42_kinds, pl.pos, one_fw])
	# where they are: the queen high over the commander's platform, facing the door; her ten drones about her; her drone bees in an arc
	# between her and the door (the browser game's bridge and its gold bee turned round to face the door you come in at)
	var one_esc: Array = en.list.filter(func(e): return e.type == "droneA"); var one_mb: Array = en.list.filter(func(e): return e.type == "mbee"); var one_BR: Dictionary = Ship.BRIDGE
	var one_q_ok: bool = bee4.pos.distance_to(Ship.BEE_AT) < 1e-4 and Phys.ground_at(bee4.pos.x, 3.0, bee4.pos.z, 0.2) > 0.4 and absf(angle_difference(bee4.yaw, -PI / 2)) < 1e-4
	check("4-2: the queen hangs 9.5 m over the commander's platform in the middle of the control room, facing the door you come in at; her ten drones within 5 m of her, none between her and that door; her five drone bees in an arc between her and it, higher than a man",
		one_q_ok and one_esc.all(func(e): return e.pos.distance_to(bee4.pos) < 5.0 and Ship.room_at(e.pos.x, e.pos.z) == s4_BRm) and one_esc.filter(func(e): return e.pos.x < bee4.pos.x - 1.5 and absf(e.pos.z - bee4.pos.z) < 1.0).is_empty()
		and one_mb.all(func(e): return e.pos.x < bee4.pos.x - 4.0 and e.pos.x > one_BR.x0 + 6.0 and e.pos.y > 8.0 and absf(e.pos.z - bee4.pos.z) < 7.5), [bee4.pos, bee4.yaw])
	en.damage(bee4, 100, bee4.pos, Vector3(0, 0, 1), false)
	pl.pos = Vector3(56.9, 0, -65.0); s4_sh.update(0.02, 0.0)
	check("4-2: at the control room's door you are let in and locked in with the queen and her escort; she wakes", s4_sh.doors[0].mode == "locked" and pl.pos.x > 59.5 and absf(angle_difference(pl.yaw, -PI / 2)) < 1e-4 and en.list.all(func(e): return not e.sealed) and bee4.alert, pl.pos)
	# the door in its left (north) wall, by the one you came in at: shut, it stops bullets and says why; the hall's door beyond it shut
	var one_LD: Dictionary = s4_sh.doors[2]; var one_lm := Ship.door_mid(one_LD); var one_hints := []; var one_keep_hint: Callable = gm.hint; gm.hint = func(t: String, _s: float) -> void: one_hints.push_back(t)
	pl.pos = Vector3(one_lm.x, 0, one_lm.y + 0.8); s4_sh.key_hint_t = 0.0; s4_sh.update(0.02, 0.0); gm.hint = one_keep_hint
	var one_shut: bool = Phys.raycast_static(Vector3(one_lm.x, 1.5, one_lm.y + 6.0), Vector3(0, 0, -1), 12.0) and absf(Phys.rh_t - (6.0 - 0.2)) < 0.01
	check("4-2: in the control room's left (north) wall, right by the door you came in at, a door with the main hall's sign over it: shut while she lives (walk up to it: it stays shut and says so), and it stops bullets; the hall's door past it shut too",
		one_LD.get("left", false) and one_LD.mode == "shut" and one_hints.size() == 1 and str(one_hints[0]).contains("메인홀") and one_shut and s4_sh.doors[1].mode == "shut"
		and one_lm.y < s4_BRm[1] and one_lm.x < s4_BRm[0] + 5.0 and pl.pos.distance_to(Vector3(one_lm.x, 0, one_lm.y + 0.8)) < 0.01, [one_hints, one_shut, Phys.rh_t])
	var s4_m4: int = Store.save.money; pl.invuln = 1e9
	en.damage(bee4, 1e6, bee4.pos, Vector3(0, 0, 1), false)
	check("4-2: the queen pays ten times her price, doubled; her escort falls with her (counted, paying nothing); the door opens for good, the hall's key comes off the console with it, and 4-2 is cleared (no chest); the left door is left for the ending",
		Store.save.money == s4_m4 + 15000 * Store.PAY and s4_sh.doors[0].mode == "open" and gm.mid == null and s4_sh.key and not s4_sh.key_obj.visible and gm.ended and gm.result == "clear"
		and Store.save.cleared.has(14) and lt.pending() == null and en.list.all(func(e): return not e.alive) and gm.kills == 16 and one_LD.mode == "shut", [Store.save.money - s4_m4, gm.kills])
	# ---- 4-2's bees (the owner's, 1.29.0): her drone bees and their arrows, her three ways, the escort round her ----
	gm.begin(14); s4_sh = w.ship; var bz_q = gm.mid; var bz_B: Bees = en.robots.bees; var bz_R: Dictionary = Robots.ROBOTS; var bz_vest = Store.save.items.vest; Store.save.items.vest = 0
	var bz_mb = en.list.filter(func(e): return e.type == "mbee")[0]
	check("4-2: the drone bees (수컷벌 드론) are sized between the little drone and the queen; archers in a great helm (their weak spot) with a bow, an arrow on its string and four wings; the queen with her spear, her hive and its hole",
		float(bz_R.droneA.r) < float(bz_R.mbee.r) and float(bz_R.mbee.r) < float(bz_R.gdrone.r) * 1.25 and float(bz_R.droneA.h) < float(bz_R.mbee.h) and float(bz_R.mbee.h) < float(bz_R.gdrone.h) * 1.25
		and bz_mb.name == "수컷벌 드론" and bz_mb.parts[0].weak and bz_mb.k.D.has("bow") and bz_mb.k.D.has("nock") and bz_mb.k.D.wings.size() == 4 and bz_q.k.Q.has("spear") and bz_q.k.Q.has("hive") and bz_q.k.Q.has("hole"),
		[bz_R.mbee.r, bz_R.mbee.h])
	# an arrow at you hits for 35; one into a wall sticks there for three seconds
	pl.invuln = 0.0; pl.hp = 1000.0; bz_B.arrows.clear()
	var bz_from := pl.pos + Vector3(sin(float(w.start.yaw)), 0.0, cos(float(w.start.yaw))) * 12.0 + Vector3(0.0, 1.3, 0.0); var bz_t := 12.0 / float(Bees.ARROW.speed); var bz_aim := pl.pos + Vector3(0.0, 1.2 + 0.5 * float(Bees.ARROW.grav) * bz_t * bz_t, 0.0)   # (from 12 m behind you down the corridor)
	bz_B.shoot(bz_from, (bz_aim - bz_from).normalized() * float(Bees.ARROW.speed), float(Bees.ARROW.dmg))
	for i in 40: bz_B.tick(1.0 / 60.0)
	var bz_hit := 1000.0 - pl.hp; var bz_left := bz_B.arrows.size(); pl.invuln = 1e9
	bz_B.shoot(pl.pos + Vector3(3.0, 2.0, 0.0), Vector3(0.0, 0.0, -float(Bees.ARROW.speed)), float(Bees.ARROW.dmg))
	for i in 20: bz_B.tick(1.0 / 60.0)
	var bz_stuck: bool = bz_B.arrows.size() == 1 and bz_B.arrows[0].stuck and absf(float(bz_B.arrows[0].p.z) - float(s4_E[1])) < 0.4   # (in the corridor's north wall)
	for i in 190: bz_B.tick(1.0 / 60.0)
	check("4-2: a drone bee's arrow flies as an arrow (a little drop) and hits you for 35; one that misses sticks in the wall it meets, and is gone three seconds later",
		is_equal_approx(bz_hit, float(Bees.ARROW.dmg)) and bz_left == 0 and bz_stuck and bz_B.arrows.is_empty(), [bz_hit, bz_left, bz_stuck])
	# aimed true (the owner's, 1.37.0): twenty loosed at you standing still 15 m down the corridor behind you, a little above, all hit
	# (until then a little off on purpose: about half hit)
	pl.invuln = 0.0; pl.hp = 1000.0; pl.vel = Vector3.ZERO; bz_B.arrows.clear()
	var at_back := Vector3(sin(float(w.start.yaw)), 0.0, cos(float(w.start.yaw))); var at_mp0: Vector3 = bz_mb.pos; var at_hits := 0
	bz_mb.pos = pl.pos + at_back * 15.0 + Vector3(0.0, 3.5, 0.0); bz_mb.g.position = bz_mb.pos   # (its bow is on its model: moved with it)
	for at_i in 20:
		var at_hp0 := pl.hp; bz_B._loose(bz_mb, 15.0)
		for at_j in 60: bz_B.tick(1.0 / 60.0)
		if pl.hp < at_hp0: at_hits += 1
	bz_mb.pos = at_mp0; bz_mb.g.position = at_mp0; pl.hp = 1000.0; pl.invuln = 1e9; bz_B.arrows.clear()
	check("4-2: a drone bee's arrows are aimed true (the owner's, 1.37.0): twenty loosed at you standing still 15 m off all hit (they were a little off on purpose before, and about half hit)", at_hits == 20, at_hits)
	# its bow: it draws (the arrow on the string), looses at you, reaches over its shoulder for the next
	bz_mb.sealed = false; bz_mb.alert = true; bz_mb.los = true; bz_mb.k.bow_m = "rest"; bz_mb.k.bow_t = 0.0
	var bz_seen := ["rest"]; var bz_nock := false; var bz_shot := 0
	for i in 150:
		var bz_n0 := bz_B.arrows.size(); bz_B.drone(bz_mb, 1.0 / 60.0, 10.0, Vector2(10.0, 0.0), 0.0)
		if bz_B.arrows.size() > bz_n0: bz_shot += 1
		if bz_seen[bz_seen.size() - 1] != str(bz_mb.k.bow_m): bz_seen.push_back(str(bz_mb.k.bow_m))
		if str(bz_mb.k.bow_m) == "draw" and float(bz_mb.k.draw) > 0.5 and (bz_mb.k.D.nock as Node3D).visible: bz_nock = true
	check("4-2: a drone bee draws its bow slowly (the arrow seen on the string), looses one arrow at you, then reaches over its shoulder to the quiver for the next",
		bz_seen.slice(0, 5) == ["rest", "draw", "loose", "reach", "rest"] and bz_nock and bz_shot == 1, bz_seen)
	bz_B.arrows.clear()
	# her hive: three drone bees out of its hole, one after another, small at first and growing to their size as they fly out; each counts
	var bz_n := en.list.size(); var bz_g0: int = gm.goal; var bz_new: Array = []; var bz_s0 := 0.0; var bz_d0 := 99.0
	bz_q.sealed = false; bz_q.alert = true; bz_q.los = true; bz_q.k.roused = true; bz_q.k.skillT = 1e9; bz_q.k.mode = "call"; bz_q.k.t = 0.0; bz_q.k.left = 3; bz_q.k.next = 0.0; bz_B._set_pose(bz_q, "call")
	var bz_out_t := []
	for i in 240:
		var bz_n1 := en.list.size()
		bz_B.queen(bz_q, 1.0 / 60.0, 12.0, Vector2(-12.0, 0.0), 0.0)
		if en.list.size() > bz_n1: bz_out_t.push_back(snappedf(float(bz_q.k.t), 0.01))
		for bz_k in range(bz_n + bz_new.size(), en.list.size()):
			bz_new.push_back(en.list[bz_k])
			if bz_new.size() == 1: bz_s0 = en.list[bz_k].scale; bz_d0 = en.list[bz_k].pos.distance_to(bz_B.hole(bz_q)[0])
		for bz_b in bz_new: bz_B.drone(bz_b, 1.0 / 60.0, 12.0, Vector2(-12.0, 0.0), 0.0)
	var bz_call_ok: bool = bz_out_t.size() == 3 and absf(float(bz_out_t[0]) - float(Bees.QUEEN.call_at)) < 0.03 and absf(float(bz_out_t[1]) - float(bz_out_t[0]) - float(Bees.QUEEN.call_gap)) < 0.03
	check("4-2: the queen holds up her hive and three drone bees come out of its hole one after another (from a second on, 0.55 s apart, since 1.32.0), a seventh of their size as they come out and their own size once clear; each one counts",
		bz_call_ok and bz_new.size() == 3 and bz_new.all(func(e): return e.type == "mbee" and e.from_bee and is_equal_approx(e.scale, 1.0) and is_equal_approx(e.R, float(bz_R.mbee.r)))
		and bz_s0 < 0.2 and bz_d0 < 0.05 and gm.goal == bz_g0 + 3 and str(bz_q.k.mode) == "move", [bz_out_t, bz_new.size(), bz_s0, bz_d0, gm.goal - bz_g0, bz_q.k.mode])
	# her honey: under 60% she drinks: a tenth of her health back each second for five seconds (half in all); fifteen seconds 30% quicker, a green aura round her
	bz_q.k.mode = "move"; bz_q.k.skillT = 0.0; bz_q.k.honey_cd = 0.0; bz_q.k.last = "call"; bz_q.hp = bz_q.max_hp * 0.4; bz_q.pos = Vector3(76.0, 6.0, -65.0)
	bz_B.queen(bz_q, 1.0 / 60.0, 12.0, Vector2(-12.0, 0.0), 0.0)
	var bz_mode := str(bz_q.k.mode); var bz_hp := []; var bz_aura := false
	for i in 360:
		bz_q.k.skillT = 1e9; bz_B.queen(bz_q, 1.0 / 60.0, 12.0, Vector2(-12.0, 0.0), 0.0)
		if i == 59 or i == 299 or i == 359: bz_hp.push_back(snappedf(bz_q.hp / bz_q.max_hp, 0.001))
		if i == 200: bz_aura = (bz_q.k.Q.aura as Node3D).visible and float((bz_q.k.Q.mats.flat as ShaderMaterial).get_shader_parameter("aura")) > 0.3
	var bz_d := []
	for bz_k in 2:
		bz_q.pos = Vector3(78.0, 6.0, -65.0); bz_q.k.mode = "move"; bz_q.k.skillT = 1e9; bz_q.k.buff_t = 10.0 if bz_k == 0 else 0.0; bz_q.strafe = 1.0; bz_q.strafe_t = 1e9
		var bz_p0: Vector3 = bz_q.pos
		for i in 30: bz_B.queen(bz_q, 1.0 / 60.0, 30.0, Vector2(-30.0, 0.0), 0.0)
		bz_d.push_back(Vector2(bz_q.pos.x - bz_p0.x, bz_q.pos.z - bz_p0.z).length())
	bz_q.k.buff_t = 0.5
	for i in 40: bz_q.k.skillT = 1e9; bz_B.queen(bz_q, 1.0 / 60.0, 30.0, Vector2(-30.0, 0.0), 0.0)
	var bz_gone: bool = not (bz_q.k.Q.aura as Node3D).visible and float(bz_q.k.buff_t) == 0.0
	check("4-2: under 60% the queen drinks the honey from her hive: a tenth of her health back each second for five seconds (half in all), then fifteen seconds 30% quicker with a green aura round her",
		bz_mode == "honey" and bz_hp == [0.5, 0.9, 0.9] and bz_aura and absf(bz_d[0] / bz_d[1] - float(Bees.QUEEN.buff)) < 0.01 and is_equal_approx(float(Bees.QUEEN.buff), 1.3) and bz_gone, [bz_mode, bz_hp, bz_aura, bz_d])
	# her charge: the spear couched, a shake as she winds up, then straight at where you stood: 220 and a hard shove
	pl.invuln = 0.0; pl.hp = 1000.0; pl.pos = Vector3(62.0, 0.0, -56.5); pl.vel = Vector3.ZERO; bz_q.pos = Vector3(74.0, 2.2, -56.5); bz_q.k.buff_t = 0.0
	bz_q.k.mode = "wind"; bz_q.k.t = 0.0; bz_q.k.dash = {"mode": "wind", "at": Vector3(pl.pos.x, pl.pos.y + 1.2, pl.pos.z), "hit": false, "v": Vector3.ZERO}; bz_B._set_pose(bz_q, "charge")
	var bz_spear := 0.0; var bz_hurt := 0.0; var bz_push := 0.0
	for i in 200:
		var bz_to := Vector2(pl.pos.x - bz_q.pos.x, pl.pos.z - bz_q.pos.z); bz_q.k.skillT = 1e9
		bz_B.queen(bz_q, 1.0 / 60.0, bz_to.length(), bz_to, 0.0)
		if str(bz_q.k.mode) == "wind": bz_spear = float(bz_q.k.pose.spear)
		if bz_hurt == 0.0 and pl.hp < 1000.0: bz_hurt = 1000.0 - pl.hp; bz_push = -pl.vel.x   # (she comes from the east)
	pl.invuln = 1e9; Store.save.items.vest = bz_vest
	check("4-2: the queen's charge: her spear couched as she winds up, then straight at where you stood: 220 and a hard shove",
		bz_spear > 0.9 and is_equal_approx(bz_hurt, float(Bees.QUEEN.dash_dmg)) and bz_push > 10.0, [bz_spear, bz_hurt, bz_push])
	# her pace (the owner's, 1.32.0: she was too strong): her charge wound up 1.3 s, long enough to step three metres out of its way
	# at a walk, so it flies past; a stop of 1.5 s after it; and six to eight seconds about you between one way and the next
	pl.invuln = 0.0; pl.hp = 1000.0; pl.pos = Vector3(62.0, 0.0, -56.5); pl.vel = Vector3.ZERO; bz_q.pos = Vector3(74.0, 2.2, -56.5); bz_q.k.buff_t = 0.0
	bz_q.k.mode = "wind"; bz_q.k.t = 0.0; bz_q.k.dash = {"mode": "wind", "at": Vector3(pl.pos.x, pl.pos.y + 1.2, pl.pos.z), "hit": false, "v": Vector3.ZERO}; bz_B._set_pose(bz_q, "charge")
	var bz_wind_t := -1.0; var bz_rest_t := -1.0; var bz_stop_t := -1.0; var bz_clock := 0.0; var bz_hp0 := pl.hp
	for i in 300:
		if i < 48: pl.pos.z -= 3.0 / 48.0   # (in the first 0.8 s of her wind-up: three metres aside, a walk)
		var bz_to2 := Vector2(pl.pos.x - bz_q.pos.x, pl.pos.z - bz_q.pos.z); bz_q.k.skillT = 1e9
		var bz_m0 := str(bz_q.k.mode); bz_B.queen(bz_q, 1.0 / 60.0, bz_to2.length(), bz_to2, 0.0); bz_clock += 1.0 / 60.0
		if bz_m0 == "wind" and str(bz_q.k.mode) == "go": bz_wind_t = bz_clock
		if bz_m0 == "go" and str(bz_q.k.mode) == "rest": bz_rest_t = bz_clock
		if bz_m0 == "rest" and str(bz_q.k.mode) == "move" and bz_stop_t < 0.0: bz_stop_t = bz_clock
	var bz_missed: bool = pl.hp == bz_hp0
	bz_q.k.mode = "move"; bz_q.k.skillT = 0.0; bz_q.k.last = "call"; bz_q.hp = bz_q.max_hp; bz_q.los = true; pl.pos = Vector3(62.0, 0.0, -56.5); bz_q.pos = Vector3(74.0, 2.2, -56.5)
	var bz_to3 := Vector2(pl.pos.x - bz_q.pos.x, pl.pos.z - bz_q.pos.z); bz_B.queen(bz_q, 1.0 / 60.0, bz_to3.length(), bz_to3, 0.0)
	var bz_next := float(bz_q.k.skillT)
	pl.invuln = 1e9
	check("4-2: the queen gives you time (the owner's, 1.32.0): her charge winds up 1.3 s (was 0.75), long enough to walk three metres out of its way so it flies past you; 1.5 s still after it (was 1); 6 to 8 s about you between one way and the next (was 3.5 to 5), 4 s before her first",
		absf(bz_wind_t - float(Bees.QUEEN.wind)) < 0.03 and is_equal_approx(float(Bees.QUEEN.wind), 1.3) and is_equal_approx(float(Bees.QUEEN.dash_speed), 20.0) and bz_missed
		and bz_rest_t > 0.0 and absf(bz_stop_t - bz_rest_t - float(Bees.QUEEN.rest_t)) < 0.03 and is_equal_approx(float(Bees.QUEEN.rest_t), 1.5)
		and str(bz_q.k.mode) == "wind" and bz_next >= 6.0 and bz_next <= 8.0 and Bees.QUEEN.gap == [6.0, 8.0] and is_equal_approx(float(Bees.QUEEN.first), 4.0)
		and is_equal_approx(float(Bees.QUEEN.drink), 2.5) and is_equal_approx(float(Bees.QUEEN.honey_cd), 40.0), [bz_wind_t, bz_missed, bz_rest_t, bz_stop_t, bz_q.k.mode, bz_next])
	# the escort (the owner's, 1.31.0): ten drones in a swarm about her, guarding her, never coming after you
	gm.begin(14); s4_sh = w.ship; bz_q = gm.mid; pl.pos = Vector3(56.9, 0, -65.0); s4_sh.on_cut = Callable(); s4_sh.update(0.02, 0.0)
	var bz_esc: Array = en.list.filter(func(e): return e.alive and e.type == "droneA"); var bz_far := 0.0
	for i in 75:   # (two and a half seconds: before her first charge could take her off)
		en.update(1.0 / 30.0, 0.0)
		for e in bz_esc: bz_far = maxf(bz_far, Vector2(e.pos.x - bz_q.pos.x, e.pos.z - bz_q.pos.z).length())
	check("4-2: ten little drones (드론 A, thirty before) are her escort once you are inside: all awake, each with a place of its own in the swarm about her, none ever farther from her than 7 m",
		s4_sh.doors[0].mode == "locked" and bz_esc.size() == Ship.ESCORT_N and Ship.ESCORT_N == 10 and bz_esc.all(func(e): return e.alert and e.k.has("swarm") and e.from_bee)
		and bz_far <= float(Robots.SWARM.far) + 0.5 and float(Robots.SWARM.far) == 7.0, [bz_esc.size(), bz_far])
	# they shoot as often as a drone of their own (the owner's, 1.37.0): the same draws, as many shots in ten seconds from the swarm's
	# way as from a drone A's own (until then the swarm's bursts came less than half as often)
	var gf_count := func(gf_swarm: bool) -> int:
		var gf_e = bz_esc[0]; seed(7171); gf_e.fire_t = 0.0; gf_e.burst = 0; gf_e.burst_t = 0.0; pr.clear()
		for gf_i in 300:
			gf_e.alert = true; gf_e.los = true; gf_e.react = 0.0
			if gf_swarm: s4_rb._swarm(gf_e, 1.0 / 30.0, 10.0, 0.0, 2.4, 15.0)
			else: s4_rb.fire(gf_e, 1.0 / 30.0, 10.0)
		var gf_n: int = pr.list.size(); pr.clear(); return gf_n
	var gf_sw: int = gf_count.call(true); var gf_own: int = gf_count.call(false)
	check("4-2: her escort shoots at you as often as a drone of its own (the owner's, 1.37.0; their bursts came less than half as often before): in ten seconds as many shots from the swarm as from a drone A by itself",
		gf_sw > 10 and gf_sw == gf_own, [gf_sw, gf_own])
	# held where she is, you off to the west (by the door) and then up on the gallery to the east (before the windows): the swarm stays
	# about her, leaning to your side of her (between you and her), and never comes after you
	var bz_hold := Vector3(76.0, 9.5, -65.0)
	var bz_sw := func(you: Vector3) -> Array:
		pl.pos = you; var bz_ny := INF; var bz_fq := 0.0
		for bzi in 90:
			bz_q.pos = bz_hold; bz_q.k.mode = "rest"; bz_q.k.t = 0.0; en.update(1.0 / 30.0, 0.0); bz_q.pos = bz_hold
			if bzi >= 45:
				for bze in bz_esc: bz_ny = minf(bz_ny, bze.pos.distance_to(you + Vector3(0, 1.6, 0))); bz_fq = maxf(bz_fq, bze.pos.distance_to(bz_hold))
		var bz_md := Vector3.ZERO; var bz_gp := INF
		for bze in bz_esc: bz_md += bze.pos / float(bz_esc.size())
		for bza in bz_esc.size():
			for bzb in range(bza + 1, bz_esc.size()): bz_gp = minf(bz_gp, (bz_esc[bza].pos as Vector3).distance_to(bz_esc[bzb].pos))
		return [bz_ny, bz_fq, bz_md.x - bz_hold.x, bz_gp]
	var bz_e: Array = bz_sw.call(Vector3(61.0, 0.0, -65.0)); var bz_w: Array = bz_sw.call(Vector3(87.0, Ship.BRIDGE.gy, -65.0))
	check("4-2: the swarm guards her and never comes after you: held where she is, with you to the west of her (by the door) it hangs on her west side, with you up on the gallery before the windows on her east side; never more than 7 m from her, never near you, the drones apart from one another",
		float(bz_e[0]) > 9.0 and float(bz_e[1]) <= float(Robots.SWARM.far) and float(bz_e[2]) < -0.8 and float(bz_w[0]) > 4.0 and float(bz_w[1]) <= float(Robots.SWARM.far) and float(bz_w[2]) > 0.8
		and float(bz_e[3]) > 0.7 and float(bz_w[3]) > 0.7, [bz_e, bz_w])
	# the control room's stairs rise the way you come in (the owner's, 1.31.0): from by the door up to the gallery round the window end
	# (the east since 1.37.0, the room turned round to face the end of the corridor), and on them four crates you climb past (two on
	# each, across a pair of steps, the lower one built up under it)
	var BRg: Dictionary = Ship.BRIDGE; var gyb: float = BRg.gy
	var st_n: Array = _wood_walk(Vector3(60.0, 0.0, -83.2), [[75.0, -83.2]]); var st_s: Array = _wood_walk(Vector3(60.0, 0.0, -46.8), [[75.0, -46.8]])
	var st_way := [Phys.ground_at(64.3, gyb + 1.0, -47.0, 0.1), Phys.ground_at(73.3, gyb + 1.0, -47.0, 0.1), Phys.ground_at(86.5, gyb + 1.0, -65.0, 0.1), Phys.ground_at(60.5, gyb + 1.0, -65.0, 0.1)]
	var st_cr: Array = w.crates.filter(func(stk): return float(stk.y) > 0.1 and float(stk.y) < gyb - 0.1); var st_bad := []
	for stc in st_cr:
		var st_u1 := Phys.ground_at(float(stc.x) + 0.5, float(stc.y) - 0.01, float(stc.z), 0.05); var st_u2 := Phys.ground_at(float(stc.x) - 0.5, float(stc.y) - 0.01, float(stc.z), 0.05)
		var st_on: bool = float(stc.x) > BRg.stairLo and float(stc.x) < BRg.stairHi and (float(stc.z) < BRg.z0 + 5.0 or float(stc.z) > BRg.z1 - 5.0)
		if not st_on or absf(st_u1 - float(stc.y)) > 0.01 or absf(st_u2 - float(stc.y)) > 0.01: st_bad.push_back([stc.x, stc.y, stc.z, st_u1, st_u2])
	check("4-2: the control room's stairs rise the way you come in: from by the door (their foot) up to the east, where the gallery runs round the window end; both can be climbed past their crates to the top (7 m); nothing up over the door. Four crates on the stairs, two on each, each sitting level on its steps",
		st_n[0] and st_s[0] and absf((st_n[1] as Vector3).y - gyb) < 0.1 and absf((st_s[1] as Vector3).y - gyb) < 0.1 and absf(float(st_way[0]) - gyb / BRg.steps) < 0.01 and absf(float(st_way[1]) - gyb) < 0.01
		and absf(float(st_way[2]) - gyb) < 0.01 and float(st_way[3]) < 0.1 and s4_sh.doors[0].inward > 0.0 and BRg.stairLo > BRg.x0 and BRg.stairHi > BRg.stairLo and st_cr.size() == 4 and st_bad.is_empty() and Ship.stair_crates().size() == 4, [st_n, st_s, st_way, st_cr.size(), st_bad])
	# and up on the gallery three more (the owner's, 1.32.0): one on each of its runs, by the railing, sitting on its floor, and the way
	# along the wall past the consoles still clear all round, from the top of the north stairs to the top of the south ones
	var gc_cr: Array = w.crates.filter(func(gck): return absf(float(gck.y) - gyb) < 0.01); var gc_bad := []; var gc_runs := {}
	for gcc in gc_cr:
		var gc_x: float = gcc.x; var gc_z: float = gcc.z
		var gc_run := "north" if gc_z <= BRg.z0 + 5.0 and gc_x >= BRg.stairHi else ("south" if gc_z >= BRg.z1 - 5.0 and gc_x >= BRg.stairHi else ("windows" if gc_x >= BRg.winX else ""))
		gc_runs[gc_run] = true
		var gc_under := []
		for gco: Vector2 in [Vector2(0.55, 0.55), Vector2(-0.55, 0.55), Vector2(0.55, -0.55), Vector2(-0.55, -0.55)]: gc_under.push_back(Phys.ground_at(gc_x + gco.x, gyb - 0.01, gc_z + gco.y, 0.05))
		var gc_rail: float = minf(absf(gc_z - (BRg.z0 + 5.0)), minf(absf(gc_z - (BRg.z1 - 5.0)), absf(gc_x - BRg.winX)))
		if gc_run == "" or gc_under.any(func(gu): return absf(float(gu) - gyb) > 0.01) or gc_rail > 2.0: gc_bad.push_back([gc_x, gc_z, gc_run, gc_under, gc_rail])
	var gc_walk: Array = _wood_walk(Vector3(74.5, gyb, -46.3), [[87.3, -46.3], [87.3, -83.5], [74.5, -83.5]])
	check("4-2: up on the control room's gallery three crates more (1.32.0): one on its north run, one on its south and one before the windows, each by the railing and sitting on the floor; the way along the wall past them and the consoles is clear all round",
		gc_cr.size() == 3 and gc_bad.is_empty() and gc_runs.size() == 3 and Ship.gallery_crates().size() == 3 and gc_walk[0] and absf((gc_walk[1] as Vector3).y - gyb) < 0.05, [gc_cr.size(), gc_bad, gc_runs.keys(), gc_walk])
	# the words: '메인 메뉴' where the game said '처음 화면' (the owner's, 1.29.0)
	var bz_old := []
	for bz_f in DirAccess.get_files_at("res://scripts"):
		if bz_f.ends_with(".gd") and FileAccess.get_file_as_string("res://scripts/" + bz_f).contains("처음 화면"): bz_old.push_back(bz_f)
	check("'처음 화면' is '메인 메뉴' everywhere in the game now", bz_old.is_empty() and FileAccess.get_file_as_string("res://scripts/ui.gd").contains("메인 메뉴"), bz_old)
	gm.begin(15); s4_sh = w.ship; var boss4 = gm.boss
	var one_fw3 := Vector2(-sin(pl.yaw), -cos(pl.yaw)); var one_toH: Vector2 = (Ship.door_mid(s4_sh.doors[1]) - Vector2(pl.pos.x, pl.pos.z)).normalized()
	check("4-3: 응애 (27,000: three times its first 9,000 since 1.40.0, the owner's) waits sealed in the hall, its giant robot down in the pit, with the hall's eight patrols and twenty buried mines; you start in the passage from the control room, a few steps from the hall's door, facing it",
		s4_sh.part == "hall" and boss4 != null and boss4.type == "mite" and boss4.name == "응애" and boss4.max_hp == 27000.0 and Robots.ROBOTS.mite.hp == 27000 and boss4.sealed and str(boss4.k.get("form", "")) == "robot" and gm.mid == null
		and en.list.filter(func(e): return e.type == "patrol").size() == 8 and en.list.filter(func(e): return e.type == "mine").size() == 20 and en.list.size() == 29 and Vector2(pl.pos.x - float(Ship.STARTS.hall.x), pl.pos.z - float(Ship.STARTS.hall.z)).length() < 0.01
		and Ship.room_at(pl.pos.x, pl.pos.z) == s4_P and one_fw3.dot(one_toH) > 0.99 and Ship.door_mid(s4_sh.doors[1]).distance_to(Vector2(pl.pos.x, pl.pos.z)) < 9.0 and not s4_sh.key_obj.visible, [en.list.size(), pl.pos])
	# the control room behind you open as 4-2 left it (the owner's: 4-2 ends with its left door opening onto the way to the hall)
	check("4-3: behind you the control room's left door stands open, and the control room's door onto the corridor too, as 4-2 left them (nothing in the way back)",
		s4_sh.doors[2].mode == "open" and s4_sh.doors[0].mode == "open" and s4_sh.doors[2].col == null and s4_sh.doors[0].col == null and float(s4_sh.doors[2].open) == 1.0
		and Phys.line_of_sight(Vector3(61.0, 1.6, -91.5), Vector3(61.0, 1.6, -75.0)) and Phys.line_of_sight(Vector3(62.0, 1.6, -65.0), Vector3(50.0, 1.6, -65.0)))
	# the main hall as the browser game's 5.16 had it (the owner's wish again, 1.28.0), turned to face its door in the south wall: its pit open from the start
	var s4_PIT: Dictionary = Phys.PIT if Phys.PIT != null else {}; var s4_lands: Array = s4_sh.steps.filter(func(st): return int(st.land) > 0).map(func(st): return st.y)
	var s4_gy := func(x: float, z: float) -> float: return Phys.ground_at(x, 1.0, z, 0.05)
	var s4_hc := Ship.HALL_C
	check("4-3: the hall's pit is open from the start, as in the browser game's 5.16 hall: 76 x 77 m at its rim and 12 m deep, four flights of eight 37.5 cm steps down every side with a landing 3, 6 and 9 m down, the gravity device on its dais at the bottom; a pyramid roof over it from the 20 m walls to 46 m",
		s4_sh.pit_open and s4_PIT.get("x0") == s4_hc.x - 38.0 and s4_PIT.get("x1") == s4_hc.x + 38.0 and s4_PIT.get("z0") == s4_hc.y - 38.5 and s4_PIT.get("z1") == s4_hc.y + 38.5 and s4_PIT.get("y") == -12.0 and s4_sh.steps.size() == 31 and s4_lands == [-3.0, -6.0, -9.0]
		and s4_gy.call(48.5, -103.5) == 0.0 and s4_gy.call(s4_hc.x, -108.3) == -0.375 and s4_gy.call(s4_hc.x, -114.125) == -3.0 and s4_gy.call(s4_hc.x, -122.025) == -6.0 and s4_gy.call(s4_hc.x, -129.675) == -9.0 and s4_gy.call(s4_hc.x, -137.5) == -12.0
		and absf(s4_gy.call(s4_hc.x, s4_hc.y - 2.5) + 11.65) < 1e-5 and Ship.ceil_at(s4_hc.x, s4_hc.y) == 45.0 and Ship.hall_roof(s4_hc.x, s4_H[3]) == 20.0 and Ship.pillars().size() == 8, [s4_PIT, s4_lands])
	var s4_dn: Array = _wood_walk(Vector3(s4_hc.x, 0.0, -103.5), [[s4_hc.x, -137.5]]); var s4_up: Array = _wood_walk(s4_dn[1], [[s4_hc.x, -103.5]])
	check("4-3: you walk off the walkway down the pit's steps and landings to its floor 12 m below, and back up them", s4_dn[0] and absf(s4_dn[1].y + 12.0) < 0.01 and s4_up[0] and absf(s4_up[1].y) < 0.01, [s4_dn, s4_up])
	# who waits there (1.39.0): 응애's giant robot at the bottom of the pit on the door's side of the gravity device, facing the door,
	# its eight feet set on the floor round it; the patrols on their beats (round the walkway, on the landings), each on its floor; the
	# twenty mines buried on flat floor round the walkway and the upper landings, a few metres apart, clear of the hatches, the device's
	# dais, the door and where the robot walks
	var hp_bad := []; var hp_floors := {}; var hp_at: Array[Vector2] = []; var one_hd := Ship.door_mid(s4_sh.doors[1]); var hp_legs: Array = boss4.k.art.legs
	if Vector2(boss4.pos.x - Ship.BOSS_AT.x, boss4.pos.z - Ship.BOSS_AT.z).length() > 1e-4 or absf(angle_difference(boss4.yaw, 0.0)) > 1e-4 or boss4.pos.y < Ship.BOSS_AT.y - 0.01 or boss4.pos.y > -9.0: hp_bad.push_back("boss %s" % str(boss4.pos))
	if absf(Vector2(boss4.pos.x - Ship.REACTOR.x, boss4.pos.z - Ship.REACTOR.z).length() - Mite.TRACK) > 0.01 or boss4.pos.z <= Ship.REACTOR.z or hp_legs.size() != 8: hp_bad.push_back("its track %s, legs %d" % [str(boss4.pos), hp_legs.size()])
	for hp_L in hp_legs:
		var hp_f: Vector3 = hp_L.foot
		if absf(hp_f.y - Phys.ground_at(hp_f.x, hp_f.y + 0.5, hp_f.z, 0.3)) > 0.05: hp_bad.push_back("foot %s" % str(hp_f))
	for k9 in 8:
		var e9 = en.list[1 + k9]; var bt9: Array = Ship.HALL_BEATS[k9]
		if e9.type != "patrol" or Vector3(e9.pos.x - bt9[0], e9.pos.y - bt9[4], e9.pos.z - bt9[1]).length() > 1e-4 or absf(Phys.ground_at(e9.pos.x, e9.pos.y + 0.5, e9.pos.z, 0.3) - bt9[4]) > 1e-4 or e9.k.wp != [Vector2(bt9[0], bt9[1]), Vector2(bt9[2], bt9[3])] or absf(Phys.ground_at(bt9[2], float(bt9[4]) + 0.5, bt9[3], 0.3) - bt9[4]) > 1e-4:
			hp_bad.push_back("patrol %d %s" % [k9, str(e9.pos)])
	for k9 in range(9, 29):
		var e9 = en.list[k9]; var fy9: float = e9.k.baseY; hp_floors[fy9] = true
		var flat9 := true
		for o9 in [[0.8, 0.0], [-0.8, 0.0], [0.0, 0.8], [0.0, -0.8], [0.0, 0.0]]: flat9 = flat9 and Phys.ground_at(e9.pos.x + o9[0], 1.0, e9.pos.z + o9[1], 0.05) == fy9
		var near9: bool = hp_at.any(func(m: Vector2) -> bool: return m.distance_to(Vector2(e9.pos.x, e9.pos.z)) < 3.0) or Ship.HATCHES.any(func(hq: Array) -> bool: return Vector2(hq[0], hq[1]).distance_to(Vector2(e9.pos.x, e9.pos.z)) < 2.2) or one_hd.distance_to(Vector2(e9.pos.x, e9.pos.z)) < 6.0
		var yard9: bool = absf(e9.pos.x - Ship.HALL_C.x) < Ship.MITE_YARD and absf(e9.pos.z - Ship.HALL_C.y) < Ship.MITE_YARD
		if e9.type != "mine" or e9.bs != "hidden" or not flat9 or near9 or yard9 or absf(e9.pos.y - (fy9 - 0.16)) > 1e-4 or Ship.room_at(e9.pos.x, e9.pos.z) != s4_H or (absf(e9.pos.x - Ship.REACTOR.x) < Ship.REACTOR.dais + 0.8 and absf(e9.pos.z - Ship.REACTOR.z) < Ship.REACTOR.dais + 0.8):
			hp_bad.push_back("mine %d %s" % [k9, str(e9.pos)])
		hp_at.push_back(Vector2(e9.pos.x, e9.pos.z))
	check("4-3: 응애's giant robot waits at the bottom of the pit 10.5 m south of the gravity device (on its track round it), facing the hall's door, its eight feet set on the floor round it; the eight patrols walk the 5.16 beats (three round the walkway, three on the first landing 3 m down, two on the second), each end of each on its floor; the twenty mines lie buried on flat floor round the walkway and the upper landings, a few metres apart, clear of the hatches, the device's dais, the door and where the robot walks (19.5 m each way from the hall's middle)",
		hp_bad.is_empty() and hp_floors.keys().all(func(f): return f in [0.0, -3.0, -6.0]) and hp_floors.size() >= 2, [hp_bad, hp_floors.keys(), boss4.pos])
	pl.pos = Vector3(one_hd.x, 0, one_hd.y + 0.8); s4_sh.update(0.02, 0.0)
	check("4-3: the hall's door lets you in (no key to find: 4-2 took it) and locks; 응애 and the hall's patrols wake", s4_sh.doors[1].mode == "locked" and pl.pos.z < s4_H[3] - 1.0 and absf(angle_difference(pl.yaw, 0.0)) < 1e-4 and not boss4.sealed and en.list.filter(func(e): return e.sealed).is_empty(), pl.pos)
	# ---- 응애's fight (1.39.0, the owner's design), run as the game runs it: you, the ship, the enemies and what flies, the chests, the stage ----
	var m4_clock := [0.0]
	var m4_run := func(sec: float) -> void:
		for m4_i in roundi(sec * 30.0):
			m4_clock[0] = float(m4_clock[0]) + 1.0 / 30.0; var m4_now: float = m4_clock[0]
			pl.update(1.0 / 30.0, cam, m4_now); w.ship.update(1.0 / 30.0, m4_now); en.update(1.0 / 30.0, m4_now); lt.update(1.0 / 30.0); gm.update(1.0 / 30.0)
	var m4_mt: Mite = en.robots._mite(); seed(4303)
	for m4_o in en.list.duplicate():   # (its first phase on its own: the hall's other robots out of the way; they are back for the gravity going)
		if m4_o != boss4: en.vanish(m4_o)
	pl.invuln = 1e9; boss4.lod = 0.0; m4_run.call(0.1); boss4.k.cd = 99.0
	var m4_woke: String = boss4.k.mode
	# it walks round its track after you, stepping its legs a group at a time
	pl.pos = Vector3(66.5, 0.0, -186.5); pl.vel = Vector3.ZERO   # (across the pit from it, on the walkway)
	var m4_feet0: Array = hp_legs.map(func(L): return L.foot); var m4_most := 0; var m4_both := false
	for m4_i in 90:
		m4_run.call(1.0 / 30.0)
		var m4_up := 0; var m4_g := [false, false]
		for m4_j in hp_legs.size():
			if float(hp_legs[m4_j].t) >= 0.0: m4_up += 1; m4_g[Mite._grp(m4_j)] = true
		m4_most = maxi(m4_most, m4_up); m4_both = m4_both or (m4_g[0] and m4_g[1])
	var m4_moved := 0
	for m4_j in hp_legs.size():
		if (hp_legs[m4_j].foot as Vector3).distance_to(m4_feet0[m4_j]) > 1.0: m4_moved += 1
	var m4_r := Vector2(boss4.pos.x - Ship.REACTOR.x, boss4.pos.z - Ship.REACTOR.z).length()
	check("4-3: 응애's robot wakes as you come in and walks round the gravity device after you, on its track at the bottom of its pit (10.5 m out): its legs step a group at a time (front and back on one side with the middle on the other), never more than four off the floor, each set down a stride on",
		m4_woke == "walk" and boss4.k.mode == "walk" and absf(m4_r - Mite.TRACK) < 0.5 and boss4.pos.y < -9.0 and m4_moved >= 4 and m4_most >= 1 and m4_most <= 4 and not m4_both, [m4_woke, boss4.k.mode, m4_r, boss4.pos.y, m4_moved, m4_most, m4_both])
	# its spikes: shot off its back one after another, up a moment, then after you; a burst where they meet something; they grow back
	pl.invuln = 0.0; pl.hp = Player.MAX_HP; boss4.k.mode = "spikes"; boss4.k.t = 0.0; boss4.k.n = 8; boss4.k.fired = 0
	var m4_most_sp := 0
	for m4_i in 120:
		m4_run.call(1.0 / 30.0); m4_most_sp = maxi(m4_most_sp, m4_mt.spikes.size())
		if boss4.k.mode == "walk": break
	boss4.k.cd = 99.0
	var m4_shot: int = (boss4.k.art.spikes as Array).filter(func(s): return not s.out).size()
	m4_run.call(6.0); boss4.k.cd = 99.0
	var m4_back: int = (boss4.k.art.spikes as Array).filter(func(s): return s.out).size()
	check("4-3: 응애's spikes: after a wind-up it shoots eight off its back one after another; they climb, turn after you and burst on what they meet, and a burst at you hurts (60 at its middle, 2.6 m round); they grow back where they were (5.5 s)",
		m4_shot == 8 and m4_most_sp >= 6 and pl.hp < Player.MAX_HP and pl.hp >= Player.MAX_HP - 8 * Mite.SPIKE.dmg and m4_mt.spikes.is_empty() and m4_back == MiteArt.SPIKES.size() and boss4.k.mode == "walk", [m4_shot, m4_most_sp, Player.MAX_HP - pl.hp, m4_back])
	# the spikes shot down (1.40.0, the owner's): a shot that meets one in flight brings it down there and then (its pieces, a pop:
	# no harm to you), nearer than whatever else it would hit; a shot beside it does not; a blast of yours takes those near it down;
	# on a phone the gun fires by itself at one under the crosshair
	pl.invuln = 0.0; pl.hp = Player.MAX_HP; pl.vel = Vector3.ZERO; pl.yaw = PI; pl.pitch = 0.0; pl.update(0.0, cam, 0.0); boss4.k.cd = 99.0; m4_mt.spikes.clear(); m4_mt.shot_down = 0   # (looking out over the pit from its north side)
	var m4_eye0 := cam.global_position; var m4_fw := -cam.global_basis.z; var m4_rt := cam.global_basis.x
	var m4_spike := func(at: Vector3) -> void: m4_mt.spikes.push_back({"p": at, "v": -m4_fw * Mite.SPIKE.speed, "life": 7.0, "hold": 0.0, "sees": true, "see_t": 0.15})
	g.reset(all); g.cur = "rifle"; g.cooldown = 0.0; g.reload_t = 0.0; var m4_hits0: int = g.hits
	m4_spike.call(m4_eye0 + m4_fw * 12.0 + m4_rt * 1.4)   # (beside the line of the shot: missed; the shots sent along it exactly, as the corpse shot sends its)
	g.fire(m4_fw); var m4_beside: int = m4_mt.spikes.size()
	m4_mt.spikes.clear(); m4_spike.call(m4_eye0 + m4_fw * 12.0); g.cooldown = 0.0
	g.fire(m4_fw)
	var m4_down: Array = [m4_mt.spikes.size(), m4_mt.shot_down, g.hits - m4_hits0, pl.hp]
	m4_spike.call(m4_eye0 + m4_fw * 30.0 + Vector3(0, 2.0, 0)); m4_spike.call(m4_eye0 + m4_fw * 30.0 + Vector3(0, 2.6, 1.0)); m4_spike.call(m4_eye0 + m4_fw * 30.0 + Vector3(9.0, 2.0, 0))
	pr.blast(m4_eye0 + m4_fw * 30.0 + Vector3(0, 2.0, 0), 3.0, 0.0, true); var m4_blasted: Array = [m4_mt.spikes.size(), m4_mt.shot_down]
	m4_mt.spikes.clear(); m4_spike.call(m4_eye0 + m4_fw * 4.0)
	var m4_lm: String = g.look_mode; var m4_af: bool = g.auto_fire; g.look_mode = "touch"; g.auto_fire = true; g.cooldown = 0.0; g.bloom = 0.0
	g.update(1.0 / 30.0); var m4_auto: Array = [m4_mt.spikes.size(), m4_mt.shot_down]; g.look_mode = m4_lm; g.auto_fire = m4_af
	check("4-3: 응애's spike missiles can be shot down (1.40.0): a shot that meets one in flight brings it down there with a pop (no harm to you), one beside it misses; a grenade's or rocket's blast takes those near it down; on a phone the gun fires by itself at one under the crosshair",
		m4_beside == 1 and m4_down == [0, 1, 1, Player.MAX_HP] and m4_blasted == [1, 3] and m4_auto == [0, 4], [m4_beside, m4_down, m4_blasted, m4_auto])
	m4_mt.spikes.clear(); pl.invuln = 0.0; pl.hp = Player.MAX_HP
	# its young: out of the hatch in its belly, down to the floor, at you; next to you, a bite every 0.9 s
	boss4.k.mode = "babies"; boss4.k.t = 0.0; boss4.k.n = 5; boss4.k.born = 0
	m4_run.call(2.2); boss4.k.cd = 99.0
	var m4_kids: Array = en.list.filter(func(e): return e.alive and e.type == "babymite")
	var m4_kid_ok: bool = m4_kids.size() == 5 and m4_kids.all(func(e): return e.extra and e.alert and not e.boss and e.max_hp == 45.0)
	m4_run.call(1.0)
	var m4_landed: bool = m4_kids.all(func(e): return not e.alive or e.bs == "run")
	for m4_kid in m4_kids.slice(1): en.vanish(m4_kid)
	var m4_kid0 = m4_kids[0]; m4_kid0.pos = pl.pos + Vector3(0.9, 0.0, 0.0); m4_kid0.k.bite = 0.0; pl.hp = Player.MAX_HP
	m4_run.call(0.1); var m4_bit1 := Player.MAX_HP - pl.hp
	m4_run.call(1.0); var m4_bit2 := Player.MAX_HP - pl.hp
	check("4-3: 응애's young: five drop out of the hatch in its belly, land and run at you (they are no part of the stage's count); next to you one bites, 18 every 0.9 s",
		m4_kid_ok and m4_landed and m4_bit1 == Mite.BABIES.bite and m4_bit2 == 2.0 * Mite.BABIES.bite and Robots.ROBOTS.babymite.money == 0, [m4_kids.size(), m4_landed, m4_bit1, m4_bit2])
	en.vanish(m4_kid0)
	# the stomp (1.42.0, the owner's, in place of the roll): it rears up and brings its front feet down on the floor, one, the other,
	# then both together, each a little ahead of its place; from where they come down a shock runs out along the floor, up the pit's
	# steps and across the walkway to the walls. On your feet as it passes you it throws you up and hurts (90, 90, both feet 150); in
	# the air (a jump) it passes under you
	var m4_vest: int = int(Store.save.items.vest); Store.save.items.vest = 0
	pl.invuln = 0.0; pl.hp = Player.MAX_HP; pl.pos = Vector3(66.5, 0.0, -186.5); pl.vel = Vector3.ZERO
	m4_run.call(0.5); boss4.k.cd = 99.0   # (on its track across the pit from you, facing you)
	for m4_i in 60:   # (its feet all set down first)
		if hp_legs.all(func(L): return float(L.t) < 0.0): break
		m4_run.call(1.0 / 30.0); boss4.k.cd = 99.0
	Snd.keep_log = true; Snd.played.clear(); m4_mt._start_stomp(boss4)
	var m4_slam: Dictionary = boss4.k.slam.duplicate(); var m4_lift0: Dictionary = boss4.k.lift0.duplicate()
	var m4_warned := Snd.played.has("mite_rear") and Snd.played.has("mite_warn")
	var m4_fwd := Vector3(sin(boss4.yaw), 0, cos(boss4.yaw)); var m4_gt := Transform3D(Basis(Vector3.UP, boss4.yaw), boss4.pos); var m4_slam_ok := m4_slam.size() == 2
	for m4_li: int in [4, 0]:   # (its two front legs: each a stride's 1.4 m ahead of its own place, on the floor there)
		var m4_L: Dictionary = hp_legs[m4_li]; var m4_a: float = m4_L.a; var m4_spt: Vector3 = m4_slam.get(m4_li, Vector3.ZERO)
		var m4_place: Vector3 = m4_gt * Vector3(sin(m4_a) * float(m4_L.reach), 0.0, cos(m4_a) * float(m4_L.reach) * 0.92) + m4_fwd * float(Mite.STOMP.ahead)
		m4_slam_ok = m4_slam_ok and Vector2(m4_spt.x - m4_place.x, m4_spt.z - m4_place.z).length() < 1e-3 and absf(m4_spt.y - Phys.ground_at(m4_spt.x, m4_spt.y + 0.5, m4_spt.z, 0.3)) < 1e-3
	var m4_lifted := [0.0, 0.0]; var m4_kept := 0.0; var m4_beats := []; var m4_n0 := 0; var m4_rear := 0.0; var m4_hits := []; var m4_toss := 99.0
	var m4_drawn := false; var m4_on_floor := 0; var m4_off_floor := 0; var m4_walked := -1.0; var m4_gone := -1.0
	for m4_i in 330:
		var m4_hp_was := pl.hp
		m4_run.call(1.0 / 30.0)
		var m4_t: float = boss4.k.t; var m4_f4: Vector3 = hp_legs[4].foot; var m4_f0: Vector3 = hp_legs[0].foot
		if str(boss4.k.mode) != "stomp" and m4_walked < 0.0: m4_walked = m4_t
		if str(boss4.k.mode) == "walk": boss4.k.cd = 99.0
		if m4_t < float(Mite.STOMP.hits[0]): m4_lifted[0] = maxf(m4_lifted[0], m4_f4.y - (m4_slam[4] as Vector3).y); m4_kept = maxf(m4_kept, m4_f0.distance_to(m4_lift0[0]))
		elif m4_t < float(Mite.STOMP.hits[1]): m4_lifted[1] = maxf(m4_lifted[1], m4_f0.y - (m4_slam[0] as Vector3).y); m4_kept = maxf(m4_kept, m4_f4.distance_to(m4_slam[4]))
		m4_rear = maxf(m4_rear, float(boss4.k.up))
		if m4_mt.rings.size() > m4_n0:
			var m4_g: Dictionary = m4_mt.rings[-1]
			m4_beats.push_back([m4_t, m4_mt.rings.size(), m4_f4.distance_to(m4_slam[4]), m4_f0.distance_to(m4_slam[0]), m4_g.c, m4_g.dmg, m4_g.big])
		m4_n0 = m4_mt.rings.size()
		if pl.hp < m4_hp_was: m4_hits.push_back(m4_hp_was - pl.hp); m4_toss = minf(m4_toss, pl.vel.y)
		if not m4_drawn and m4_mt.rings.size() == 3 and m4_mt._ring_mi != null and m4_mt._ring_mi.visible and m4_mt._ring_mi.mesh.get_surface_count() == 1:
			m4_drawn = true; var m4_vs: PackedVector3Array = m4_mt._ring_mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
			for m4_v in range(1, m4_vs.size(), 4):   # (each point's front, on the floor where the shock has got to: up the steps too)
				var m4_p := m4_vs[m4_v]
				if m4_p.x < float(s4_H[0]) + 0.2 or m4_p.x > float(s4_H[2]) - 0.2 or m4_p.z < float(s4_H[1]) + 0.2 or m4_p.z > float(s4_H[3]) - 0.2: continue   # (inside the walls)
				if absf(m4_p.y - (Ship.hall_floor(m4_p.x, m4_p.z) + 0.05)) < 1e-3: m4_on_floor += 1
				else: m4_off_floor += 1
		if m4_t > 3.5 and m4_mt.rings.is_empty(): m4_gone = m4_t; break
	var m4_bt: Array = Mite.STOMP.hits; var m4_beat_ok := m4_beats.size() == 3
	if m4_beat_ok:
		var m4_both_c: Vector3 = ((m4_slam[4] as Vector3) + (m4_slam[0] as Vector3)) / 2.0
		for m4_bi in 3:
			var m4_b: Array = m4_beats[m4_bi]; var m4_c: Vector3 = m4_b[4]; var m4_wants: Array = [m4_slam[4], m4_slam[0], m4_both_c]; var m4_want: Vector3 = m4_wants[m4_bi]
			m4_beat_ok = m4_beat_ok and float(m4_b[0]) >= float(m4_bt[m4_bi]) and float(m4_b[0]) < float(m4_bt[m4_bi]) + 1.0 / 30.0 + 1e-4 and int(m4_b[1]) == m4_bi + 1
			m4_beat_ok = m4_beat_ok and (float(m4_b[2]) < 1e-3 if m4_bi != 1 else true) and (float(m4_b[3]) < 1e-3 if m4_bi != 0 else true) and float(m4_b[5]) == float(Mite.STOMP.dmg[m4_bi]) and bool(m4_b[6]) == (m4_bi == 2)
			m4_beat_ok = m4_beat_ok and Vector2(m4_c.x - m4_want.x, m4_c.z - m4_want.z).length() < 1e-3 and absf(m4_c.y - Ship.hall_floor(m4_c.x, m4_c.z)) < 1e-4
	var m4_last_c: Vector3 = m4_beats[-1][4] if not m4_beats.is_empty() else Vector3.ZERO
	var m4_gone_at: float = (float(m4_beats[-1][0]) if not m4_beats.is_empty() else 0.0) + (Mite._ring_far(m4_last_c) + 1.0) / float(Mite.STOMP.speed)
	check("4-3: 응애's stomp: it beeps and rears up, a front foot lifted high and brought down a stride ahead of its place (0.95 s), then the other (1.9 s), then both together (2.95 s); each time a shock starts out along the floor from where they came down (the last, of both, the biggest), and the hall booms and shakes; a second later it walks on",
		m4_warned and m4_slam_ok and m4_lifted[0] > 3.0 and m4_lifted[1] > 3.0 and m4_kept < 1e-3 and m4_rear > 1.3 and m4_beat_ok and absf(m4_walked - (float(m4_bt[-1]) + float(Mite.STOMP.rest))) < 1.0 / 30.0 + 1e-4
		and Snd.played.has("mite_stomp") and Snd.played.has("mite_quake"),
		[m4_warned, m4_slam_ok, m4_lifted, m4_kept, m4_rear, m4_beats, m4_walked])
	check("4-3: its shocks run out along the floor at 12 m/s, drawn as walls of light on the floor where they have got to (down into the pit and up its steps, cut off at the walls); across the walkway each meets you on your feet: 90, 90, then 150, each throwing you up; past the hall's farthest corner they are gone",
		m4_hits == [90.0, 90.0, 150.0] and m4_toss >= float(Mite.STOMP.toss) - 1e-4 and m4_drawn and m4_on_floor > 100 and m4_off_floor == 0 and absf(m4_gone - m4_gone_at) < 0.1 and not m4_mt._ring_mi.visible,
		[m4_hits, m4_toss, m4_drawn, m4_on_floor, m4_off_floor, m4_gone, m4_gone_at])
	# a shock reaching you: on your feet you are thrown up and hurt; jump as it comes and it passes under you
	var m4_jumps := []
	for m4_jump: bool in [false, true]:
		m4_mt.rings.clear(); pl.invuln = 0.0; pl.hp = Player.MAX_HP; pl.pos = Vector3(66.5, 0.0, -186.5); pl.vel = Vector3.ZERO; m4_run.call(0.3); boss4.k.cd = 99.0
		var m4_c: Vector3 = m4_slam[4]; var m4_d := Vector2(pl.pos.x - m4_c.x, pl.pos.z - m4_c.z).length()
		m4_mt.rings.push_back({"c": m4_c, "r": m4_d - 9.0, "prev": m4_d - 9.0, "dmg": 90.0, "h": 0.9, "big": false, "hit": false, "rumble": false, "t": 0.0})
		var m4_g: Dictionary = m4_mt.rings[0]; var m4_up := -1.0; var m4_went := false
		for m4_i in 45:
			if m4_jump and not m4_went and float(m4_g.r) >= m4_d - 3.0: pl.jump_buf = 0.15; m4_went = true   # (a quarter of a second before it gets to you)
			m4_run.call(1.0 / 30.0); boss4.k.cd = 99.0
			if m4_up < 0.0 and float(m4_g.r) >= m4_d: m4_up = pl.pos.y   # (how high you were as it passed)
		m4_jumps.push_back([Player.MAX_HP - pl.hp, m4_g.hit, snappedf(m4_up, 0.01)])
	check("4-3: a shock reaching you on your feet throws you up and hurts; jump as it comes and it passes under you, doing nothing",
		m4_jumps[0][0] == 90.0 and m4_jumps[0][1] and m4_jumps[1][0] == 0.0 and not m4_jumps[1][1] and float(m4_jumps[1][2]) > float(Mite.STOMP.hop), m4_jumps)
	Snd.keep_log = false; Store.save.items.vest = m4_vest; m4_mt.rings.clear(); pl.hp = Player.MAX_HP
	# the floor a shock runs along (Ship.hall_floor) is the hall's own: along its middle each way, and off it
	var m4_fl_bad := []; var m4_fl_n := 0; var m4_hc: Vector2 = Ship.HALL_C
	for m4_j in roundi(46.0 / Ship.FLOOR_RES):
		var m4_m := (m4_j + 0.5) * Ship.FLOOR_RES
		for m4_p: Vector2 in [m4_hc + Vector2(m4_m, 0.0), m4_hc - Vector2(m4_m, 0.0), m4_hc + Vector2(0.0, 0.5 + m4_m), m4_hc - Vector2(0.0, 0.5 + m4_m), m4_hc + Vector2(10.025, 0.5 + m4_m), m4_hc + Vector2(m4_m, 12.025)]:
			if m4_p.distance_to(m4_hc) < float(Ship.REACTOR.r) + 0.3 or Ship.room_at(m4_p.x, m4_p.y) != s4_H: continue   # (not the device's column)
			m4_fl_n += 1; var m4_want := Phys.ground_at(m4_p.x, 1.0, m4_p.y, 0.01)
			if absf(Ship.hall_floor(m4_p.x, m4_p.y) - m4_want) > 1e-4: m4_fl_bad.push_back([m4_p, Ship.hall_floor(m4_p.x, m4_p.y), m4_want])
	check("4-3: the floor 응애's shocks run along is the hall's own, everywhere: the walkway, every step and landing down, the pit's floor, the device's dais and the housing at its foot",
		m4_fl_bad.is_empty() and m4_fl_n > 5000, [m4_fl_n, m4_fl_bad.slice(0, 6)])
	# ---- at 30%: its front feet down on the gravity device, and both blow up; the hall floats; the saucer ----
	Store.save.cleared.erase(15); gm.begin(15); s4_sh = w.ship; boss4 = gm.boss; m4_mt = en.robots._mite()
	var m4_d1 := Ship.door_mid(s4_sh.doors[1]); pl.pos = Vector3(m4_d1.x, 0, m4_d1.y + 0.8); s4_sh.update(0.02, 0.0); pl.invuln = 1e9; boss4.lod = 0.0
	m4_run.call(0.1); boss4.k.cd = 99.0
	var m4_pay0: int = gm.stats.earned
	m4_mt._start_stomp(boss4)   # (brought down while it stomps: it finishes the stomp first)
	en.damage(boss4, 15000.0, boss4.pos, Vector3(0, 0, 1), false); var m4_hp1: float = boss4.hp
	en.damage(boss4, 5000.0, boss4.pos, Vector3(0, 0, 1), false); var m4_hp2: float = boss4.hp
	en.damage(boss4, 500.0, boss4.pos, Vector3(0, 0, 1), false); var m4_hp3: float = boss4.hp
	check("4-3: no blow takes 응애's robot below 30% of its health: there it takes no more (8,100 of 27,000)", m4_hp1 == 12000.0 and m4_hp2 == 8100.0 and m4_hp3 == 8100.0 and boss4.k.p2_due, [m4_hp1, m4_hp2, m4_hp3])
	var m4_modes: Array = []; var m4_hall_n := 0; var m4_feet_dev := []; var m4_rings_pre := 0; var m4_rings_p2 := -1
	Snd.keep_log = true; Snd.played.clear()
	for m4_i in 300:
		m4_run.call(1.0 / 30.0)
		var m4_md := str(boss4.k.mode)
		if m4_modes.is_empty() or m4_modes[-1] != m4_md:
			m4_modes.push_back(m4_md)
			if m4_md == "blowup":   # (where its front feet came down: on the device's dais, either side of its column)
				for m4_li: int in [4, 0]: var m4_ft: Vector3 = boss4.k.art.legs[m4_li].foot; m4_feet_dev.push_back(m4_ft)
		if m4_md == "blowup" and m4_hall_n == 0: m4_hall_n = en.list.filter(func(e): return e.alive and e != boss4).size()
		if not s4_sh.gravity_broken: m4_rings_pre = m4_mt.rings.size()
		elif m4_rings_p2 < 0: m4_rings_p2 = m4_mt.rings.size()
		if str(boss4.k.form) == "saucer": break
	var m4_smashed := m4_feet_dev.size() == 2 and Snd.played.has("mite_falter") and Snd.played.has("mite_crash") and Snd.played.has("mite_overload"); Snd.keep_log = false
	for m4_ft: Vector3 in m4_feet_dev:
		var m4_rel := Vector2(m4_ft.x - Ship.REACTOR.x, m4_ft.z - Ship.REACTOR.z)
		m4_smashed = m4_smashed and absf(m4_rel.x) < float(Ship.REACTOR.dais) and absf(m4_rel.y) < float(Ship.REACTOR.dais) and m4_rel.length() > float(Ship.REACTOR.r) + 0.3 and absf(m4_ft.y - float(Ship.REACTOR.base)) < 1e-3
	if m4_smashed: m4_smashed = Vector2((m4_feet_dev[0] as Vector3).x - Ship.REACTOR.x, (m4_feet_dev[0] as Vector3).z - Ship.REACTOR.z).dot(Vector2((m4_feet_dev[1] as Vector3).x - Ship.REACTOR.x, (m4_feet_dev[1] as Vector3).z - Ship.REACTOR.z)) < 0.0
	var m4_rise: Array = [str(boss4.k.form), str(boss4.k.mode), boss4.fly, boss4.hp]
	en.damage(boss4, 300.0, boss4.pos, Vector3(0, 0, 1), false); var m4_hp_rise: float = boss4.hp
	Store.save.items.jet = 1; pl.jet_tap(50.0); pl.jet_tap(50.1); var m4_jet := pl.jet_on; Store.save.items.jet = 0
	var m4_core: Color = s4_sh.core_mat.albedo_color
	check("4-3: at 30% 응애 (a stomp under way finished first) falters, turns on the gravity device, rears up and brings both front feet down on its dais either side of its column, and blows up with it: the device goes out (its column a dull red), its shocks die with the floor's gravity, the hall loses its gravity and you float off the floor (the jetpack no use there); its saucer comes up out of the wreck, nothing getting through while it rises",
		m4_modes == ["stomp", "walk", "smash", "blowup", "rise"] and m4_smashed and m4_rings_pre > 0 and m4_rings_p2 == 0 and m4_rise == ["saucer", "rise", true, 8100.0] and m4_hp_rise == 8100.0 and s4_sh.gravity_broken and s4_sh.zero_g and pl.zero_g and pl.vel.y > 0.0 and not m4_jet and m4_core.r > m4_core.b * 2.0,
		[m4_modes, m4_feet_dev, m4_rings_pre, m4_rings_p2, m4_rise, m4_hp_rise, s4_sh.zero_g, pl.zero_g, m4_jet, m4_core])
	for m4_i in 150:
		m4_run.call(1.0 / 30.0)
		if str(boss4.k.mode) == "fly": break
	boss4.k.cd = 99.0
	m4_run.call(2.0); boss4.k.cd = 99.0
	var m4_left: int = en.list.filter(func(e): return e.alive and e != boss4).size()
	en.damage(boss4, 300.0, boss4.pos, Vector3(0, 0, 1), false)
	check("4-3: the hall's other robots break down one after another as the gravity goes (nobody paid for them); once up, the saucer takes your hits (the rest of the boss's health)",
		m4_hall_n == 28 and m4_left == 0 and gm.stats.earned == m4_pay0 and boss4.hp == 7800.0 and boss4.alive, [m4_hall_n, m4_left, gm.stats.earned - m4_pay0, boss4.hp])
	# the saucer: steering by bursts of its jets round you, kept inside the hall, off its walls, floor and roof and the device's column
	var m4_out := []; var m4_H2: Array = Ship.ROOMS[2]; var m4_at0: Vector3 = boss4.pos; var m4_far := 0.0; var m4_jets := false
	for m4_i in 240:
		m4_run.call(1.0 / 30.0); boss4.k.cd = 99.0
		var m4_q: Vector3 = boss4.pos; m4_far = maxf(m4_far, m4_q.distance_to(m4_at0))
		m4_jets = m4_jets or (boss4.k.art2.jets as Array).any(func(f): return (f as Node3D).visible)
		if m4_q.x < m4_H2[0] + 3.5 or m4_q.x > m4_H2[2] - 3.5 or m4_q.z < m4_H2[1] + 3.5 or m4_q.z > m4_H2[3] - 3.5 or m4_q.y > Ship.hall_roof(m4_q.x, m4_q.z) - 2.9 or Vector2(m4_q.x - Ship.REACTOR.x, m4_q.z - Ship.REACTOR.z).length() < Ship.REACTOR.r + 3.5: m4_out.push_back(m4_q)
	check("4-3: 응애's saucer flies about you by bursts of its jets (their flames show which way it pushes), kept inside the hall, under its roof and off the device's column", m4_out.is_empty() and m4_far > 4.0 and m4_jets, [m4_out.slice(0, 3), m4_far, m4_jets])
	# its star barrage
	var m4_mid := Vector3(45.0, 8.0, -125.0)
	pl.pos = m4_mid; pl.vel = Vector3.ZERO; boss4.pos = m4_mid + Vector3(0, 0, -16.0); boss4.k.v = Vector3.ZERO
	m4_mt.stars.clear(); boss4.k.mode = "stars"; boss4.k.t = 0.0; boss4.k.waves = 0
	m4_run.call(1.0 / 30.0); var m4_w1 := m4_mt.stars.size()
	var m4_aim2: Vector3 = (pl.pos + Vector3(0, 1.1, 0) - boss4.pos).normalized(); var m4_spd := true; var m4_cone := 0.0
	for m4_s in m4_mt.stars:
		m4_spd = m4_spd and absf((m4_s.v as Vector3).length() - Mite.STAR.speed) < 1e-3; m4_cone = maxf(m4_cone, (m4_s.v as Vector3).normalized().angle_to(m4_aim2))
	m4_run.call(1.3); var m4_w3 := m4_mt.stars.size()
	m4_mt.stars.clear(); boss4.k.mode = "spiral"; boss4.k.t = 0.0; boss4.k.emit = 0.0
	m4_run.call(0.5); var m4_sp1 := m4_mt.stars.size()
	m4_mt.stars.clear(); boss4.k.mode = "fly"; boss4.k.cd = 99.0
	pl.invuln = 0.0; pl.hp = Player.MAX_HP; m4_mt.stars.push_back({"p": pl.pos + Vector3(0, 1.0, 0), "v": Vector3(0.1, 0, 0), "life": 1.0, "c": Color.WHITE})
	m4_run.call(1.0 / 30.0); var m4_star_hit := Player.MAX_HP - pl.hp; pl.invuln = 1e9
	check("4-3: 응애's star barrage: a star of stars at you (its five arms and its outline, 60 stars spreading as they come: between two arms is the way out), three waves 0.6 s apart; a turning spiral of five streams; a star that meets you hurts (12)",
		m4_w1 == 60 and m4_spd and m4_cone < 0.32 and m4_cone > 0.2 and m4_w3 > 120 and m4_sp1 >= 25 and m4_sp1 <= 40 and m4_star_hit == Mite.STAR.dmg, [m4_w1, m4_spd, m4_cone, m4_w3, m4_sp1, m4_star_hit])
	# its dash
	pl.pos = m4_mid; pl.vel = Vector3.ZERO; boss4.pos = m4_mid + Vector3(0, 0, -14.0); boss4.k.v = Vector3.ZERO; boss4.k.mode = "windup"; boss4.k.t = 0.0
	pl.invuln = 0.0; pl.hp = Player.MAX_HP; var m4_push := 0.0
	for m4_i in 48:
		m4_run.call(1.0 / 30.0); m4_push = maxf(m4_push, pl.vel.length())
	var m4_bump := Player.MAX_HP - pl.hp; pl.invuln = 1e9
	check("4-3: the saucer's dash: it winds up (0.8 s), then flies straight at you; a hit is 35 and throws you", m4_bump == Mite.FLY.bump and m4_push > 6.0, [m4_bump, m4_push])
	# moving without gravity: only by your guns' kick, and by kicking off what you touch
	boss4.pos = m4_mid + Vector3(30.0, 0, -30.0); boss4.k.v = Vector3.ZERO; boss4.k.mode = "fly"; boss4.k.cd = 99.0
	pl.pos = m4_mid; pl.vel = Vector3.ZERO; pl.yaw = 0.0; pl.pitch = 0.0
	pl.push(Vector3(0, 0, -1), "shotgun"); var m4_v1 := pl.vel
	pl.update(1.0, cam, 0.0); var m4_drift := pl.pos - m4_mid; var m4_v2 := pl.vel
	pl.pos = m4_mid; pl.vel = Vector3.ZERO; pl.yaw = 0.0; pl.pitch = 0.0; g.reset(all); g.cur = "sniper"; g.cooldown = 0.0; g.reload_t = 0.0
	g.trigger = true; g.trigger_edge = true; g.update(1.0 / 30.0); g.trigger = false; var m4_v3 := pl.vel
	var m4_W: float = Ship.ROOMS[2][0]
	pl.pos = Vector3(m4_W + Player.R + 0.05, 8.0, -125.0); pl.vel = Vector3(-3.0, 0, 0); pl.yaw = -PI / 2.0; pl.pitch = 0.0
	pl.update(1.0 / 30.0, cam, 0.0); var m4_bounce := pl.vel.x
	pl.jump_buf = 0.2; pl.update(1.0 / 30.0, cam, 0.0); var m4_kick := pl.vel
	check("without gravity: a shot kicks you back the other way (the shotgun 4.2 m/s, the sniper rifle 5.5, the rocket 7.5) and you drift on, slowed only a little by the hall's air; you bounce softly off what you meet (30%), and jump kicks you off it the way you look (5 m/s)",
		m4_v1.is_equal_approx(Vector3(0, 0, 4.2)) and m4_drift.z > 3.5 and m4_v2.z > 3.6 and m4_v2.z < 4.2 and m4_v3.length() > 5.0 and m4_v3.length() < 6.0 and m4_v3.z > 4.5
		and m4_bounce > 0.8 and m4_bounce < 1.0 and m4_kick.x > 4.9 and m4_kick.x < 5.5 and Player.RECOIL_PUSH.rocket == 7.5, [m4_v1, m4_drift, m4_v2, m4_v3, m4_bounce, m4_kick])
	# nothing else moves you there (the owner's, 1.40.0: 1.39.0's spacesuit with its thrusters, to pick on the briefing, is gone): not
	# walking, not jumping with nothing to kick off, not the jetpack's keys
	pl.pos = m4_mid; pl.vel = Vector3.ZERO; pl.yaw = 0.0; pl.pitch = 0.0; pl.in_f = 1.0; pl.in_s = 1.0; pl.in_up = true; pl.jump_buf = 0.2
	for m4_i in 30: pl.update(1.0 / 30.0, cam, 0.0)
	var m4_still: Vector3 = pl.pos - m4_mid; pl.in_f = 0.0; pl.in_s = 0.0; pl.in_up = false; pl.jump_buf = 0.0
	check("without gravity your guns' kick is the only way to move (no spacesuit any more): walking, jumping with nothing to kick off and the jetpack's keys move you not at all; the briefing and the banner say so",
		m4_still.length() < 0.01 and not "zg_mode" in pl and not Player.ZG.has("suit_top") and Player.zg_hint() == "총을 쏘면 반대쪽으로 밀려납니다 · 벽이나 바닥에 닿았을 때 점프로 박차기", m4_still)
	# its health gone: the saucer breaks, its dome flies off and the mite itself comes up to you and begs; then the question
	var m4_asked := []; gm.on_ask = func(e) -> void: m4_asked.push_back(e)
	pl.pos = m4_mid; pl.vel = Vector3.ZERO; pl.yaw = 0.0; pl.pitch = 0.0; boss4.pos = m4_mid + Vector3(0, 0, -15.0); boss4.k.v = Vector3.ZERO; boss4.k.mode = "fly"; boss4.k.cd = 99.0; m4_mt.stars.clear()
	en.damage(boss4, 1e6, boss4.pos, Vector3(0, 0, 1), false)
	var m4_brk: Array = [boss4.hp, str(boss4.k.mode), boss4.alive]; var m4_S2: Dictionary = boss4.k.art2
	m4_run.call(1.0)
	var m4_M: Dictionary = boss4.k.art3 if boss4.k.has("art3") else {}
	var m4_beg: Array = [str(boss4.k.form), str(boss4.k.mode), m4_mt.floaters.any(func(f): return f.n == m4_S2.g), m4_mt.floaters.any(func(f): return f.n == m4_S2.glass)]
	var m4_face: Array = [(m4_M.tears[0] as Node3D).visible, (m4_M.mouths.wobble as Node3D).visible, (m4_M.mouths.smile as Node3D).visible] if not m4_M.is_empty() else []
	en.damage(boss4, 500.0, boss4.pos, Vector3(0, 0, 1), false); var m4_hp_beg: float = boss4.hp
	m4_run.call(Mite.BEG_T + 0.3)
	var m4_eye: Vector3 = pl.pos + Vector3(0, Player.EYE, 0); var m4_near := Vector2(boss4.pos.x - m4_eye.x, boss4.pos.z - m4_eye.z).length()
	check("4-3: 응애's health gone, its saucer sputters and breaks (nothing more gets through): its dome and its disc float off, and the mite itself comes out, tears in its eyes and its mouth wavering, floats up in front of you and begs; then the question is put",
		m4_brk == [1.0, "break", true] and m4_beg == ["mite", "beg", true, true] and m4_face == [true, true, false] and m4_hp_beg == 1.0 and str(boss4.k.mode) == "ask" and m4_asked == [boss4] and absf(m4_near - 2.7) < 0.4 and boss4.alive,
		[m4_brk, m4_beg, m4_face, m4_hp_beg, boss4.k.mode, m4_asked.size(), m4_near])
	# let go: it thanks you and gets away through the nearest hatch; the emergency gravity comes on and the stage is won, without its chest
	var m4_money := int(Store.save.money); var m4_earned: int = gm.stats.earned
	gm.mite_answer(true)
	var m4_sp: Array = [str(Store.save.mite), str(boss4.k.mode), (m4_M.mouths.smile as Node3D).visible]
	var m4_hatch := -1; var m4_open_seen := false; var m4_minvy := 0.0; var m4_back_on := false
	for m4_i in 600:
		m4_run.call(1.0 / 30.0)
		if m4_hatch < 0 and boss4.k.has("hatch"): m4_hatch = int(boss4.k.hatch)
		if m4_hatch >= 0 and s4_sh.hatches[m4_hatch].open: m4_open_seen = true
		if not s4_sh.zero_g: m4_back_on = true; m4_minvy = minf(m4_minvy, pl.vel.y)
		if gm.ended: break
	check("4-3: let go, 응애 thanks you (smiling now), and gets away through the nearest hatch in the floor, which shuts behind it; the emergency gravity comes on (you come down softly) and the stage is won, without its chest or its pay (remembered: it may be met again elsewhere)",
		m4_sp == ["spared", "thanks", true] and m4_hatch >= 0 and m4_open_seen and not s4_sh.hatches[m4_hatch].open and not boss4.alive and m4_back_on and not pl.zero_g and m4_minvy >= -7.01
		and gm.ended and gm.result == "clear" and Store.save.cleared.has(15) and lt.pending() == null and int(Store.save.money) == m4_money and gm.stats.earned == m4_earned,
		[m4_sp, m4_hatch, m4_open_seen, boss4.alive, m4_back_on, m4_minvy, gm.ended, gm.result, lt.pending() == null, int(Store.save.money) - m4_money])
	# finished instead: it cries, and is gone in a puff of sparkles; the boss's chest and its pay
	Store.save.cleared.erase(15); m4_asked.clear(); gm.begin(15); s4_sh = w.ship; boss4 = gm.boss; m4_mt = en.robots._mite()
	var m4_d2 := Ship.door_mid(s4_sh.doors[1]); pl.pos = Vector3(m4_d2.x, 0, m4_d2.y + 0.8); s4_sh.update(0.02, 0.0); pl.invuln = 1e9; boss4.lod = 0.0
	m4_run.call(0.1); boss4.k.cd = 99.0
	boss4.hp = boss4.max_hp * Mite.SPLIT; boss4.k.p2_due = true; boss4.k.mode = "blowup"; boss4.k.t = 0.0; boss4.k.boom_n = 0
	m4_run.call(4.0); boss4.k.cd = 99.0
	en.damage(boss4, 1e6, boss4.pos, Vector3(0, 0, 1), false)
	m4_run.call(0.9 + Mite.BEG_T + 0.5)
	var m4_k_ask := str(boss4.k.mode); var m4_earned2: int = gm.stats.earned
	gm.mite_answer(false)
	var m4_kl: Array = [str(Store.save.mite), str(boss4.k.mode), (boss4.k.art3.tears[1] as Node3D).visible, (boss4.k.art3.mouths.wobble as Node3D).visible]
	m4_run.call(2.0)
	var m4_ch = lt.pending()
	check("4-3: finished instead, 응애 cries a moment and is gone in a puff of sparkles: the boss's chest lies on the floor under where it was and its pay is yours (the owner's own reward for it is to come); the emergency gravity comes on",
		m4_k_ask == "ask" and m4_asked == [boss4] and m4_kl == ["killed", "poof", true, true] and not boss4.alive and gm.boss == null and m4_ch != null and float(m4_ch.y) <= 0.01
		and gm.stats.earned - m4_earned2 == int(Robots.ROBOTS.mite.money) * 20 * Store.PAY and not s4_sh.zero_g and not gm.ended and gm._chest_wait,
		[m4_k_ask, m4_kl, boss4.alive, m4_ch, gm.stats.earned - m4_earned2, s4_sh.zero_g, gm.ended])
	if m4_ch != null:
		pl.pos = Vector3(float(m4_ch.x), float(m4_ch.y), float(m4_ch.z) + 1.0); lt.update(0.02); gm.update(0.02)
	var s4_wait: bool = not gm.ended and gm.party_t > Game.PARTY - 0.1
	for i in roundi(Game.PARTY / 0.1) + 1: gm.update(0.1)
	check("4-3: its chest opened: what it gave is shown first (the new gun's card, as long as it is on), then the ship is cleared", s4_wait and gm.ended and gm.result == "clear" and Store.save.cleared.has(15), [s4_wait, gm.ended, gm.result])
	gm.on_ask = Callable(); Store.save.mite = ""
	# the question on the screen, and the briefing's pick of how you move without gravity
	var m4_u := Ui.new(); m4_u.game = gm
	m4_u.f_title = load("res://fonts/blackhansans_BlackHanSans-Regular.ttf"); m4_u.f_body = load("res://fonts/ibmplexsanskr_IBMPlexSansKR-Regular.ttf")
	m4_u.f_bold = load("res://fonts/ibmplexsanskr_IBMPlexSansKR-SemiBold.ttf"); m4_u.f_mono = load("res://fonts/ibmplexmono_IBMPlexMono-SemiBold.ttf")
	add_child(m4_u); m4_u._build_brief(); m4_u._build_loadout(); m4_u._build_shop(); m4_u._build_over(); m4_u._build_dialog(); m4_u._build_ask()
	m4_u.tac = TacMap.new(); m4_u.tac.game = gm; m4_u.tac.f_mono = m4_u.f_mono; m4_u.tac.f_bold = m4_u.f_bold
	var m4_said := []; m4_u.show_ask(func(spare: bool) -> void: m4_said.push_back(spare))
	var m4_ask_texts: Array = m4_u.ask_root.find_children("*", "Label", true, false).map(func(l): return (l as Label).text)
	var m4_ask_on: bool = m4_u.ask_root.visible; var m4_btns := [m4_u.ask_spare.text, m4_u.ask_kill.text]
	m4_u.ask_kill.pressed.emit(); m4_u.ask_spare.pressed.emit(); m4_u.hide_ask()
	m4_u.open_brief(15)
	var m4_picks: Array = m4_u.br_modes.find_children("*", "Button", true, false).filter(func(b2): return b2.has_meta("pick"))
	var m4_zt: Array = m4_u.br_modes.find_children("*", "Label", true, false).map(func(l): return (l as Label).text)
	m4_u.queue_free()
	var m4_tell: Array = (m4_ask_texts + m4_zt + [gm.boss_msg]).filter(func(t): return str(t).contains("도망") or str(t).contains("보상") or str(t).contains("보물상자") or str(t).contains("원"))
	var m4_card: Dictionary = Codex.foes().filter(func(c): return c.get("name", "") == "응애")[0]
	check("4-3's question on the screen: '응애가 살려 달라고 빕니다' and its two answers (let it go [1], finish it [2]), and nothing of what either brings: not there, not on the briefing or the stage's banner (no boss's pay named), not in the book (the owner's, 1.41.0); the briefing says how you move once the hall has no gravity (your guns' kick: nothing to pick any more, 1.40.0)",
		m4_ask_on and m4_ask_texts.has("응애가 살려 달라고 빕니다") and m4_tell.is_empty() and gm.boss_msg == "보스 응애가 메인홀에 있습니다" and not m4_card.has("pay") and not m4_card.has("reward")
		and not str(m4_card.trait).contains("도망") and not str(m4_card.trait).contains("보물상자") and m4_btns == ["살려준다  [1]", "처치한다  [2]"] and m4_said == [false, true] and not m4_u.ask_root.visible
		and m4_picks.is_empty() and m4_zt.has("무중력 이동 · 2페이즈") and m4_zt.has(Player.zg_hint() + " · 제트팩은 쓸 수 없습니다") and str(Store.save0().get("mite", "?")) == "" and not Store.settings0(false).has("zerog"),
		[m4_ask_texts, m4_tell, gm.boss_msg, m4_btns, m4_said, m4_picks.size(), m4_zt])
	# a reach measured along a whole length (응애's rolling ball over a frame, a star bullet against you standing)
	check("stage 4: a reach is measured along its whole length", absf(Robots.seg_dist(Vector3(0, 1, 0), Vector3(10, 1, 0), Vector3(5, 0, 0.4), Vector3(5, 1.7, 0.4)) - 0.4) < 1e-5)
	# a mine: buried, wakes when you come close, and goes off for 100 (one out on the open floor)
	gm.begin(4); pl.invuln = 0.0; pl.hp = Player.MAX_HP
	var mn4 = null
	for e in en.list:
		if e.type == "mine" and int(e.k.get("cover", 0)) == -1: mn4 = e; break
	pl.pos = Vector3(mn4.pos.x + 2.0, 0, mn4.pos.z); mn4.lod = 0.0; Phys.update_flow(pl.pos.x, pl.pos.z); var s4_went := false
	for i in 150:
		en.update(0.02, 0.0); pl.pos = Vector3(pl.pos.x, 0, pl.pos.z)
		if not mn4.alive and pl.hp < Player.MAX_HP: s4_went = true; break
	check("stage 4: a buried mine springs up, runs at you and goes off: 100, and no money for it", s4_went and pl.hp == Player.MAX_HP - 100.0 and gm.kills == 1 and gm.stats.earned == 0, "%s %s %s d=%.2f bt=%.2f kills=%d blasts=%d" % [pl.hp, mn4.bs, mn4.alive, Vector2(pl.pos.x - mn4.pos.x, pl.pos.z - mn4.pos.z).length(), mn4.bt, gm.kills, en.robots.blasts.size()])
	# rockets home on you and burst
	pl.hp = Player.MAX_HP; pl.pos = Vector3(0, 0, -65.0); s4_rb.rocket(Vector3(-10, 3, -65.0), Vector3(1, 0, 0), 100.0, 15.0)
	for i in 100:
		s4_rb.tick(0.02)
		if s4_rb.rockets.is_empty(): break
	check("stage 4: a homing rocket finds you: 100 at the centre of the blast", s4_rb.rockets.is_empty() and pl.hp <= Player.MAX_HP - 50.0, pl.hp)
	gm.begin(4); var s4_cam = null
	for e in en.list:
		if e.type == "cctv": s4_cam = e; break
	check("stage 4: a ceiling camera shoots from its own lens, not from where a man's gun would be", en.muzzle_of(s4_cam).distance_to(s4_cam.pos) < 0.5, en.muzzle_of(s4_cam) - s4_cam.pos)
	# no save point any more: each part is a stage of its own, and trying 4-3 again starts you at the hall's door
	gm.begin(15); pl.invuln = 0.0; pl.hp = 1.0; pl.hurt(50, Vector3.ZERO); gm.update(0.02); var s4_fell: bool = gm.ended and gm.result == "dead"
	gm.begin(15)
	check("4-3 lost and tried again: back at the hall's door with everything as it was (no save point: the bridge and the corridor are stages of their own)",
		s4_fell and not gm.ended and absf(pl.pos.x - float(Ship.STARTS.hall.x)) < 0.01 and gm.boss != null and gm.boss.hp == gm.boss.max_hp and not gm.has_method("take_save"), [s4_fell, pl.pos])
	# ---------------- stage 5: the toy room ----------------
	gm.begin(9); var s5_tf: ToyFoes = en.toys; pl.invuln = 1e9
	var s5_kinds := {}
	for e in en.list: s5_kinds[e.type] = int(s5_kinds.get(e.type, 0)) + 1
	var s5_guards := en.list.filter(func(e): return e.type == "soldier" and e.k.role == "guard"); var s5_units := en.list.filter(func(e): return e.type == "rc")
	check("stage 5: a hundred toys: 42 plastic soldiers (12 of them on guard, one by each of the 12 wind-up units), 22 action figures, 24 brick figures",
		en.list.size() == 100 and gm.goal == 100 and s5_kinds.get("soldier", 0) == 42 and s5_kinds.get("figure", 0) == 22 and s5_kinds.get("rc", 0) == 12 and s5_kinds.get("brick", 0) == 24
		and s5_guards.size() == 12 and s5_guards.all(func(gd): return s5_units.any(func(u): return Vector2(u.pos.x - gd.pos.x, u.pos.z - gd.pos.z).length() < 5.0)), s5_kinds)
	var s5_bad := ""
	for e in en.list:
		var gy5 := Phys.ground_at(e.pos.x, e.pos.y + 0.1, e.pos.z, e.R)
		if absf(gy5 - e.pos.y) > 0.05 or Phys.collide_at(e.pos.x, e.pos.y + 0.05, e.pos.z, e.R, 1.5) != null: s5_bad = "%s %s" % [e.type, str(e.pos)]; break
	check("stage 5: every toy stands on something and inside nothing", s5_bad == "", s5_bad)
	# the plastic soldier (1.44.0, the owner's photographs): a body of rounded parts on his peanut-shaped base, at port arms; far
	# off one mesh of him as he stands; all of him in his one plastic
	var s5_sd = en.list.filter(func(e): return e.type == "soldier" and e.k.role == "trooper")[0]; var s5_R: Dictionary = s5_sd.k.rig
	var s5_fb: AABB = (s5_sd.far.mesh as Mesh).get_aabb() if s5_sd.far != null else AABB()
	var s5_one: bool = (s5_R.parts as Array).all(func(it): return (it[0] as MeshInstance3D).material_override == s5_sd.k.mat)
	check("stage 5: a plastic soldier is the photographs' toy: his base and his body under him, standing on his base at port arms; far off one mesh of him so (base to helmet top, 0 to 1.8 m); all of him his one plastic",
		s5_sd.g.get_child(0) == s5_R.base and s5_sd.g.get_child(1) == s5_R.pelvis and bool(s5_R.on_base) and str(s5_sd.k.act) == "stand" and str(s5_sd.k.far_key) == "stand|011"
		and absf(s5_fb.position.y) < 0.03 and absf(s5_fb.end.y - 1.8) < 0.12 and s5_one, [s5_sd.k.far_key, s5_fb, s5_one])
	var s5_first: Vector3 = en.list[0].pos; var s5_last: Vector3 = en.list[99].pos; gm.begin(9); s5_tf = en.toys
	check("stage 5: the same toys in the same places every time", en.list[0].pos == s5_first and en.list[99].pos == s5_last)
	var s5_hi := {"soldier": 0.0, "figure": 0.0}
	for e in en.list:
		if s5_hi.has(e.type): s5_hi[e.type] = maxf(s5_hi[e.type], e.pos.y)
	check("stage 5: soldiers up on the bookshelf, figures up on the wardrobe", s5_hi.soldier >= 19.9 and s5_hi.figure >= 23.9, s5_hi)
	# plastic soldier: still for 2 s it fades, and aim help reaches only half as far; a hit shows it again; blasts barely move it
	var s5_s = en.list.filter(func(e): return e.type == "soldier")[0]
	s5_s.pos = Vector3(2, 0, 50); s5_s.k.post = s5_s.pos; s5_s.alert = false; s5_s.los = false; s5_s.k.reveal = 0.0; s5_s.k.salute_cd = 99.0   # (no idle salute just now)
	for i in 25: s5_tf.update(s5_s, 0.1, 50.0, Vector2(50, 0), 0.0)
	var s5_eye: Vector3 = s5_s.pos + Vector3(20, 1.2, 0)
	var s5_off := func() -> Vector3:   # just off the body: where the aim help would pull your shot onto it
		var d0: Vector3 = (en.part_centre(s5_s, s5_s.parts[1]) - s5_eye).normalized(); return d0.rotated(d0.cross(Vector3.UP).normalized(), 0.035)
	var s5_a1 = en.assist(s5_eye, s5_off.call(), 0.05, 30.0)
	check("stage 5: a soldier still for 2 s fades, standing at port arms on his base (1.44.0: no longer crouching); aim help no longer reaches it from 20 m",
		s5_tf.camo(s5_s) and float(s5_s.k.alpha) < 0.5 and str(s5_s.k.act) == "stand" and bool(s5_s.k.rig.on_base) and s5_a1 == null, [s5_s.k.alpha, s5_s.k.act])
	s5_s.vel = Vector3.ZERO; en.damage(s5_s, 1, s5_s.pos, Vector3(1, 0, 0), false)
	check("stage 5: a hit gives it away (aim help finds it again) and barely shoves it", not s5_tf.camo(s5_s) and en.assist(s5_eye, s5_off.call(), 0.05, 30.0) != null and absf(s5_s.vel.x - 0.18) < 1e-4, s5_s.vel)
	# having seen you, he kneels to fire (the film's): his head lower, the hit spheres down with it
	s5_s.alert = true; s5_s.los = true; s5_s.k.nade_cd = 99.0; s5_s.fire_t = 9.0
	for i in 5: s5_tf.update(s5_s, 0.1, 50.0, Vector2(50, 0), 0.0)
	var s5_sy: float = s5_s.k.sy
	check("stage 5: having seen you a soldier kneels to fire: off his base, his head lower (about three quarters up), the hit spheres down with it",
		str(s5_s.k.act) == "kneel" and s5_sy < 0.8 and s5_sy > 0.6 and not (s5_s.k.rig.base as Node3D).visible and absf(en.part_centre(s5_s, s5_s.parts[0]).y - s5_s.pos.y - 1.72 * s5_sy) < 0.01, [s5_s.k.act, s5_sy])
	# ...and still, it blinks: out of sight for a second, back for a second, over and over (not drawn at all while out of sight)
	var s5_bl = en.list.filter(func(e): return e.type == "soldier")[3]
	s5_bl.pos = Vector3(-2, 0, 50); s5_bl.k.post = s5_bl.pos; s5_bl.alert = false; s5_bl.los = false; s5_bl.k.reveal = 0.0; s5_bl.k.still = 0.0; s5_bl.k.blink = 0.0; s5_bl.k.move_t = 0.0
	var s5_seen := []; var s5_drawn := []
	for i in 112:
		s5_tf.update(s5_bl, 0.05, 50.0, Vector2(50, 0), 0.0)
		if i in [51, 71, 91, 111]: s5_seen.push_back(not s5_tf.gone(s5_bl)); s5_drawn.push_back((s5_bl.g.get_child(1) as Node3D).visible)
	check("stage 5: a soldier gone still blinks: out of sight for a second, back for a second, and so on", s5_seen == [false, true, false, true] and s5_drawn == s5_seen and s5_tf.camo(s5_bl), [s5_seen, s5_drawn])
	# action figure: a second jump at the top of the first; coming down a long way it glides on its cape
	var s5_f = en.list.filter(func(e): return e.type == "figure")[0]
	s5_f.pos = Vector3(-2, 0, 12); s5_f.vy = 0.0; s5_f.alert = true; s5_f.los = true; s5_f.k.jumps = 0; s5_f.k.glide = false; s5_f.k.jump_cd = 0.0; pl.pos = Vector3(40, 6, 12)
	var s5_peak := 0.0; var s5_two := false
	for i in 70:
		var t5 := Vector2(pl.pos.x - s5_f.pos.x, pl.pos.z - s5_f.pos.z); s5_tf.update(s5_f, 0.02, t5.length(), t5, atan2(t5.x, t5.y)); s5_peak = maxf(s5_peak, s5_f.pos.y)
		if int(s5_f.k.jumps) == 2: s5_two = true
	check("stage 5: an action figure jumps twice: higher than one jump can take it", s5_two and s5_peak > 4.5, s5_peak)
	s5_f.pos = Vector3(-2, 20, 12); s5_f.vy = 0.0; s5_f.k.glide = false; s5_f.k.jumps = 2
	for i in 50:
		var t6 := Vector2(pl.pos.x - s5_f.pos.x, pl.pos.z - s5_f.pos.z); s5_tf.update(s5_f, 0.02, t6.length(), t6, atan2(t6.x, t6.y))
	check("stage 5: falling from high up it spreads its cape: a second's drop is under 3 m (not 9.5)", bool(s5_f.k.glide) and s5_f.pos.y > 17.0, s5_f.pos.y)
	# wind-up car: faster the longer it runs; it rams; broken, its battery bursts; toys near it shoot faster
	var s5_r = en.list.filter(func(e): return e.type == "rc")[0]
	s5_r.pos = Vector3(-30, 0, 48.5); s5_r.yaw = PI / 2; s5_r.vel = Vector3.ZERO; s5_r.k.v = 0.0; s5_r.k.back_t = 0.0; s5_r.alert = true; s5_r.los = true; pl.pos = Vector3(-5, 0, 48.5)   # (25 m: close and in its sight, so it comes at you)
	var s5_x0: float = s5_r.pos.x
	for i in 150:
		var t7 := Vector2(pl.pos.x - s5_r.pos.x, pl.pos.z - s5_r.pos.z); s5_tf.update(s5_r, 0.02, t7.length(), t7, atan2(t7.x, t7.y))
	check("stage 5: a wind-up car picks up speed as it runs (about 9.6 m/s after 3 s)", absf(float(s5_r.k.v) - 9.6) < 0.2 and s5_r.pos.x - s5_x0 > 12.0, [s5_r.k.v, s5_r.pos.x - s5_x0])
	pl.invuln = 0.0; pl.hp = Player.MAX_HP; s5_r.k.v = 10.0; s5_r.k.back_t = 0.0; pl.pos = Vector3(s5_r.pos.x + 1.4, 0, s5_r.pos.z); s5_r.yaw = PI / 2
	var t8 := Vector2(pl.pos.x - s5_r.pos.x, pl.pos.z - s5_r.pos.z); s5_tf.update(s5_r, 0.02, t8.length(), t8, atan2(t8.x, t8.y))
	check("stage 5: at 10 m/s its ram takes about 21", absf((Player.MAX_HP - pl.hp) - 21.0) <= 1.0 and float(s5_r.k.v) == 0.0, Player.MAX_HP - pl.hp)
	var s5_near = en.list.filter(func(e): return e.type == "soldier")[1]; s5_near.pos = s5_r.pos + Vector3(0, 0, 3.0)
	check("stage 5: a toy within 8 m of a car shares its battery: it shoots 1.4 times as fast", s5_tf._share(s5_near) == ToyFoes.SHARE_MUL and s5_tf._share(s5_s) == 1.0)
	pl.hp = Player.MAX_HP; pl.pos = Vector3(s5_r.pos.x + 1.5, 0, s5_r.pos.z); en.damage(s5_r, 999, s5_r.pos, Vector3(0, 0, 1), false)
	check("stage 5: broken, its battery bursts: sparks for you close by", not s5_r.alive and Player.MAX_HP - pl.hp >= 15.0 and Player.MAX_HP - pl.hp <= 25.0, Player.MAX_HP - pl.hp)
	# guards (1.44.0, the owner's film: the soldier and the unit are toys of their own): a plastic soldier posted by each wind-up
	# unit, each with his own health; seeing you he kneels and fires, a green flash at his muzzle; the unit drives itself
	var s5_c2 = en.list.filter(func(e): return e.type == "rc" and e.alive)[0]; var s5_h0: float = s5_c2.hp
	var s5_r2 = en.list.filter(func(e): return e.type == "soldier" and e.k.role == "guard" and e.alive).reduce(func(a, b): return b if a == null or b.pos.distance_to(s5_c2.pos) < a.pos.distance_to(s5_c2.pos) else a, null)
	var s5_on_post: bool = s5_r2 != null and s5_r2.pos.distance_to(s5_c2.pos) < 5.0 and str(s5_r2.k.act) == "stand" and bool(s5_r2.k.rig.on_base)
	en.damage(s5_r2, 30, s5_r2.pos, Vector3(0, 0, 1), false)
	check("stage 5: a guard stands at port arms on his base by his unit, a toy of his own: a shot at him leaves the unit whole", s5_on_post and s5_r2.hp == s5_r2.max_hp - 30.0 and s5_c2.hp == s5_h0 and s5_r2.alive and s5_c2.alive)
	seed(5149)   # (out of sight the car drives about at random from here on: the same draws every run, so the car below starts where it always does)
	s5_c2.pos = Vector3(-30, 0, 48.5); s5_c2.yaw = PI / 2; s5_c2.k.v = 0.0; s5_c2.k.back_t = 0.0; s5_c2.k.wander_t = 0.0; s5_c2.vel = Vector3.ZERO; s5_c2.alert = true; s5_c2.los = false
	s5_r2.pos = Vector3(-26, 0, 52.0); s5_r2.g.position = s5_r2.pos; s5_r2.k.post = s5_r2.pos; s5_r2.k.move_t = 0.0; s5_r2.k.back_t = 0.0; s5_r2.k.nade_cd = 99.0
	s5_r2.alert = true; s5_r2.los = true; s5_r2.react = 0.0; s5_r2.fire_t = 0.0; s5_r2.burst = 0; pl.pos = Vector3(-30, 0, 70.0); pr.clear(); var s5_shot := 0
	var s5_flashes := func() -> int:   # (the flash: a quick green glow at his muzzle, ToyFoes.flash)
		return fxn._glow.p.filter(func(s): return is_equal_approx(float(s[1]), 0.07) and is_equal_approx(float(s[4]), 0.38) and (s[2] as Vector3).distance_to(s5_r2.pos) < 2.0 and (s[6] as Color).g > (s[6] as Color).r and (s[6] as Color).g > (s[6] as Color).b).size()
	var s5_fl0: int = s5_flashes.call()
	for i in 90:
		var s5_tc := Vector2(pl.pos.x - s5_c2.pos.x, pl.pos.z - s5_c2.pos.z); s5_tf.update(s5_c2, 0.02, s5_tc.length(), s5_tc, atan2(s5_tc.x, s5_tc.y))
		var s5_tr := Vector2(pl.pos.x - s5_r2.pos.x, pl.pos.z - s5_r2.pos.z); s5_tf.update(s5_r2, 0.02, s5_tr.length(), s5_tr, atan2(s5_tr.x, s5_tr.y))
		s5_shot = maxi(s5_shot, pr.list.size())
	var s5_fl: int = s5_flashes.call() - s5_fl0
	check("stage 5: a guard who sees you kneels and fires, off his base, a green flash at his muzzle with each shot (the film's); his unit drives itself",
		s5_shot > 0 and s5_fl >= 1 and str(s5_r2.k.act) == "kneel" and not (s5_r2.k.rig.base as Node3D).visible and s5_c2.pos.distance_to(Vector3(-30, 0, 48.5)) > 1.0, [s5_shot, s5_fl, s5_r2.k.act])
	# a trooper's grenade (1.44.0, the film's): now and then, you neither too near nor too far, he throws one at you over the top of
	# his arc; it lands, ticks three times and goes off in a green puff, hurting you by how near you are
	var s5_gn = en.list.filter(func(e): return e.type == "soldier" and e.k.role == "trooper" and e.alive)[6]; var s5_gc: Color = (s5_gn.k.mat as StandardMaterial3D).albedo_color
	s5_gn.pos = Vector3(-28, 0, 48.5); s5_gn.g.position = s5_gn.pos; s5_gn.yaw = PI / 2; s5_gn.k.post = s5_gn.pos; s5_gn.k.move_t = 0.0; s5_gn.k.back_t = 0.0; s5_gn.alert = true; s5_gn.los = true
	var s5_inv: float = pl.invuln; var s5_php: float = pl.hp; s5_gn.react = 0.0; s5_gn.burst = 0; s5_gn.fire_t = 9.0; s5_gn.k.nade_cd = 0.0; pl.pos = Vector3(-14, 0, 48.5); pl.vel = Vector3.ZERO; pl.invuln = 0.0; pl.hp = Player.MAX_HP; pr.clear()
	var s5_kl: bool = Snd.keep_log; Snd.keep_log = true; Snd.played.clear(); var s5_nade = null; var s5_rel := -1.0; var s5_acts := {}
	for i in 60:
		var s5_tg := Vector2(pl.pos.x - s5_gn.pos.x, pl.pos.z - s5_gn.pos.z); s5_tf.update(s5_gn, 0.02, s5_tg.length(), s5_tg, atan2(s5_tg.x, s5_tg.y)); s5_acts[str(s5_gn.k.act)] = true
		if s5_nade == null:
			for q in pr.list:
				if q.kind == "egren" and str(q.get("mode", "")) == "toy": s5_nade = q; s5_rel = (i + 1) * 0.02
	var s5_ncol: Color = ((s5_nade.m as MeshInstance3D).material_override as StandardMaterial3D).albedo_color if s5_nade != null else Color.BLACK; var s5_hp0: float = pl.hp
	for i in 100: pr.update(1.0 / 30.0)
	var s5_lost: float = s5_hp0 - pl.hp
	check("stage 5: a trooper throws a grenade at you now and then (you 7 to 24 m off): he winds up and lets it go at about 0.6 s, in his colour; it lands by you, ticks three times and goes off in a green puff, hurting you by how near (up to 30)",
		s5_nade != null and absf(s5_rel - ToyArt.RELEASE * ToyFoes.NADE_T) < 0.05 and s5_acts.has("throw") and Color(s5_ncol, 1.0).is_equal_approx(Color(s5_gc, 1.0))
		and pr.list.filter(func(q): return q.kind == "egren").is_empty() and Snd.played.count("toy_click") == 4 and Snd.played.count("toy_boom") == 1 and s5_lost > 5.0 and s5_lost <= 30.0,
		[s5_nade != null, s5_rel, s5_acts.keys(), s5_lost, Snd.played.count("toy_click"), Snd.played.count("toy_boom")])
	Snd.keep_log = s5_kl; pl.hp = s5_php; pl.invuln = s5_inv
	# the car out of your sight: it drives about at random and never stops, and not faster than 6 m/s
	seed(5150)   # (its turns are drawn at random: the same draws every run)
	s5_c2.alert = false; s5_c2.los = false; pl.pos = Vector3(-30, 0, -60.0); var s5_prev: Vector3 = s5_c2.pos; var s5_path := 0.0; var s5_vmax := 0.0; var s5_vmin := INF; pr.clear()
	for i in 300:
		var s5_tw := Vector2(pl.pos.x - s5_c2.pos.x, pl.pos.z - s5_c2.pos.z); s5_tf.update(s5_c2, 0.02, s5_tw.length(), s5_tw, atan2(s5_tw.x, s5_tw.y))
		s5_path += s5_c2.pos.distance_to(s5_prev); s5_prev = s5_c2.pos; s5_vmax = maxf(s5_vmax, float(s5_c2.k.v))
		if i > 150: s5_vmin = minf(s5_vmin, float(s5_c2.k.v))
	check("stage 5: with you out of its sight a car keeps driving about at random (it never stops), no faster than 6 m/s", s5_path > 8.0 and s5_vmax <= ToyFoes.RC_WANDER + 1e-6 and s5_vmin > 0.0, [s5_path, s5_vmax, s5_vmin])
	en.damage(s5_r2, 999, s5_r2.pos, Vector3(0, 0, 1), false)
	s5_c2.pos = Vector3(-30, 0, 48.5); s5_c2.yaw = PI / 2; s5_c2.vel = Vector3.ZERO; s5_c2.k.v = 0.0; s5_c2.k.back_t = 0.0; s5_c2.k.heading = PI / 2; s5_c2.k.wander_t = 3.0   # (off along the open carpet)
	var s5_cp: Vector3 = s5_c2.pos
	for i in 50:
		var s5_tz := Vector2(pl.pos.x - s5_c2.pos.x, pl.pos.z - s5_c2.pos.z); s5_tf.update(s5_c2, 0.02, s5_tz.length(), s5_tz, atan2(s5_tz.x, s5_tz.y))
	check("stage 5: its guard down, the unit drives on by itself", not s5_r2.alive and s5_c2.alive and s5_c2.pos.distance_to(s5_cp) > 1.0)
	# its driving (1.35.0, the owner's: "left alone they are always in a corner, running into the wall"): it feels its way, picks
	# the open ways, and backs out of a wall or a corner. Out of your sight from here on
	seed(5151); pl.pos = Vector3(0, 0, -200.0)
	var s5_drive := func(s5dv_sec: float) -> Array:   # [stalled seconds, s5dv_path], driving about with you out of sight
		var s5dv_st := 0.0; var s5dv_path := 0.0
		for i in roundi(s5dv_sec / 0.02):
			var s5dv_pv: Vector3 = s5_c2.pos; var s5dv_tw := Vector2(pl.pos.x - s5_c2.pos.x, pl.pos.z - s5_c2.pos.z); s5_tf.update(s5_c2, 0.02, s5dv_tw.length(), s5dv_tw, atan2(s5dv_tw.x, s5dv_tw.y))
			var s5dv_mv: float = s5_c2.pos.distance_to(s5dv_pv); s5dv_path += s5dv_mv
			if s5dv_mv < maxf(float(s5_c2.k.v), 1.0) * 0.02 * 0.3: s5dv_st += 0.02
		return [s5dv_st, s5dv_path]
	var s5_put := func(s5p_x: float, s5p_z: float, s5p_yaw: float, s5p_v: float, s5p_head: float) -> void:
		s5_c2.pos = Vector3(s5p_x, 0, s5p_z); s5_c2.yaw = s5p_yaw; s5_c2.vel = Vector3.ZERO; s5_c2.k.v = s5p_v; s5_c2.k.back_t = 0.0; s5_c2.k.heading = s5p_head; s5_c2.k.wander_t = 5.0; s5_c2.k.probe_t = 0.0; s5_c2.k.stuck = 0.0; s5_c2.alert = false; s5_c2.los = false
	# driving at the south wall from 11 m: it swings away before it gets there, never pressed into it
	s5_put.call(4.0, 58.0, 0.0, ToyFoes.RC_WANDER, 0.0); s5_c2.vel = Vector3(0, 0, ToyFoes.RC_WANDER); var s5_zmax := 0.0; var s5_st1 := 0.0
	for i in 150:
		var s5_d1: Array = s5_drive.call(0.02); s5_st1 += float(s5_d1[0]); s5_zmax = maxf(s5_zmax, s5_c2.pos.z)
	check("stage 5: a car driving at a wall feels it coming and swings away before it gets there: never pressed into it, never stalled", s5_zmax < 68.5 and s5_st1 == 0.0 and absf(wrapf(s5_c2.yaw, -PI, PI)) > 1.0, [s5_zmax, s5_st1, s5_c2.yaw])
	# its nose right against the wall: it backs out (backwards, away from it), turning, then drives off the open way
	s5_put.call(4.0, 69.3, 0.0, 2.0, 0.0); var s5_backed := false; var s5_zlo := 69.3
	for i in 50:
		s5_drive.call(0.02); s5_backed = s5_backed or float(s5_c2.k.back_t) > 0.0; s5_zlo = minf(s5_zlo, s5_c2.pos.z)
	s5_drive.call(4.0)
	check("stage 5: its nose against a wall, a car backs out (back from the wall within a second, turning) and drives off: 8 m and more from there 5 s on", s5_backed and s5_zlo < 68.8 and s5_c2.pos.distance_to(Vector3(4.0, 0.0, 69.3)) > 8.0, [s5_backed, s5_zlo, s5_c2.pos])
	# left in a room's corner, its nose to it: out of it at once, and it does not go back to stay there
	var s5_cr := []; var s5_cok := true
	for s5_cc: Vector2 in [Vector2(66, 66), Vector2(-66, 66), Vector2(66, 36), Vector2(-66, 30)]:
		s5_put.call(s5_cc.x - signf(s5_cc.x) * 1.6, s5_cc.y - signf(s5_cc.y) * 1.6, atan2(signf(s5_cc.x), signf(s5_cc.y)), 0.0, atan2(signf(s5_cc.x), signf(s5_cc.y))); s5_c2.k.wander_t = 0.0
		var s5_out := -1.0; var s5_in := 0.0
		for i in 1000:
			s5_drive.call(0.02); var s5_dc := Vector2(s5_c2.pos.x - s5_cc.x, s5_c2.pos.z - s5_cc.y).length()
			if s5_dc < 6.0: s5_in += 0.02
			elif s5_out < 0.0: s5_out = i * 0.02
		s5_cr.push_back([s5_cc, snappedf(s5_out, 0.1), snappedf(s5_in, 0.1)]); s5_cok = s5_cok and s5_out >= 0.0 and s5_out < 4.0 and s5_in < 6.0
	check("stage 5: a car left in a corner of the room, its nose to it, is out of it within 4 s, and in 20 s spends under 6 s near it", s5_cok, s5_cr)
	# held at the room's edge (HALF - R, as en._ground_move keeps it), a toy's 32-bit position is a hair inside the wall. Up to
	# 1.34.1 that blocked its next step along the wall, and the push back out of the wall's long side threw it to the wall's far
	# end: a car crawling along the south wall went to the north-west corner of the room in one step
	var s5_edge := Vector3(-42.7, 0, Phys.HALF - s5_c2.R)
	var s5_sl1: Array = Phys.move_xz(s5_edge, 0.0005, 0.0005, s5_c2.R, s5_c2.H, 0.45); var s5_sl2: Array = Phys.move_xz(s5_edge, -0.01, 0.0, s5_c2.R, s5_c2.H, 0.45)
	var s5_sp1: Vector3 = s5_sl1[0]; var s5_sp2: Vector3 = s5_sl2[0]
	check("stage 5: a toy held at the room's edge (its position a hair inside the wall as it rounds) slides along the wall as asked, stopped only going into it, never thrown to the wall's far end",
		s5_edge.z + s5_c2.R > Phys.HALF and absf(s5_sp1.x + 42.6995) < 1e-4 and absf(s5_sp1.z - (Phys.HALF - s5_c2.R - 0.001)) < 1e-4 and s5_sl1[1] and absf(s5_sp2.x + 42.71) < 1e-4 and absf(s5_sp2.z - s5_edge.z) < 1e-6 and not s5_sl2[1], [s5_sp1, s5_sl1[1], s5_sp2, s5_sl2[1]])
	pl.invuln = 1e9
	# brick figure: a brick off at every quarter of its health; a brick picked up goes back on; a quiet moment and it is whole
	var s5_b = en.list.filter(func(e): return e.type == "brick")[0]
	s5_b.pos = Vector3(-2, 0, 49); s5_b.alert = true; s5_b.los = true; var s5_n0: int = s5_tf.bricks.size()
	en.damage(s5_b, 45, s5_b.pos, Vector3(0, 0, 1), false); en.damage(s5_b, 40, s5_b.pos, Vector3(0, 0, 1), false)
	check("stage 5: a brick figure drops a brick at every quarter of its health lost", s5_tf.bricks.size() == s5_n0 + 2 and s5_b.hp == 75.0, s5_tf.bricks.size() - s5_n0)
	s5_tf.bricks[s5_n0].pos = s5_b.pos; s5_b.k.quiet = 0.0; pl.pos = Vector3(30, 0, 49)
	s5_tf.update(s5_b, 0.02, 32.0, Vector2(32, 0), PI / 2)
	check("stage 5: picking a brick up puts its quarter back", s5_b.hp == 115.0 and s5_tf.bricks.size() == s5_n0 + 1, s5_b.hp)
	s5_b.k.quiet = 6.0; s5_b.los = false; s5_tf.update(s5_b, 0.02, 32.0, Vector2(32, 0), PI / 2)
	check("stage 5: out of the fight for 5 s it snaps back together all at once", s5_b.hp == 160.0 and int(s5_b.k.shed) == 0)
	var s5_c0: int = w.crates.size(); s5_tf._build_wall(s5_b, Vector2(1, 0)); var s5_w = w.crates[w.crates.size() - 1] if w.crates.size() > s5_c0 else null
	check("stage 5: it puts up a little brick wall towards you, and it stands in the way", s5_w != null and s5_w.wall and Phys.collide_at(s5_w.x, s5_w.y + 0.3, s5_w.z, 0.2, 0.5) == s5_w.b)
	var s5_l0: int = lt.list.size(); w.damage_crate(s5_w, 60, Vector3(s5_w.x, 0.6, s5_w.z))
	check("stage 5: shot down it is gone, and nothing falls out of it", s5_w.dead and Phys.collide_at(s5_w.x, s5_w.y + 0.3, s5_w.z, 0.2, 0.5) == null and lt.list.size() == s5_l0)
	for b in s5_tf.bricks: (b.n as Node3D).queue_free()
	s5_tf.bricks.clear(); s5_b.pos = Vector3(7.4, 0, 41); s5_b.yaw = PI / 2; s5_b.los = false; s5_b.vel = Vector3.ZERO; pl.pos = Vector3(30, 3, 41)
	for i in 70:
		var t9 := Vector2(pl.pos.x - s5_b.pos.x, pl.pos.z - s5_b.pos.z); s5_tf.update(s5_b, 0.02, t9.length(), t9, atan2(t9.x, t9.y))
	check("stage 5: blocked by a toy block, it climbs straight up the side and onto the top", absf(s5_b.pos.y - 2.0) < 0.05 and s5_b.pos.x > 8.0, s5_b.pos)
	s5_b.pos = Vector3(9.3, 0, -28.8); var s5_post := s5_tf._climb_top(s5_b, Vector2(1, 0))      # against a bunk bed post (26 m)
	s5_b.pos = Vector3(-69.3, 0, 40.0); var s5_room := s5_tf._climb_top(s5_b, Vector2(-1, 0))    # against the room's west wall
	s5_b.pos = Vector3(7.4, 0, 41.0); var s5_blk := s5_tf._climb_top(s5_b, Vector2(1, 0))        # against a toy block (2 m)
	check("stage 5: it climbs a toy block, but not a bed post or the room's wall", s5_post < 0.0 and s5_room < 0.0 and absf(s5_blk - 2.0) < 1e-4, [s5_post, s5_room, s5_blk])
	# a fight: on the carpet the toys come and shoot; then all hundred down is a clear
	gm.begin(9); pl.reset(0.0, 50.0, 0.0); pl.update(0.0, cam, 0.0); pl.invuln = 1e9; var s5_shots := 0   # your eyes (the camera) where you stand
	for i in 600:
		en.update(0.02, i * 0.02); pr.update(0.02); gm.update(0.02)
		if pr.list.size() > 0: s5_shots += 1
	check("stage 5: within 12 s on the carpet the toys wake, come and shoot", s5_shots > 0 and en.list.filter(func(e): return e.alert).size() >= 10, [s5_shots, en.list.filter(func(e): return e.alert).size()])
	for e in en.list.duplicate(): en.damage(e, 1e6, e.pos, Vector3(0, 0, 1), false)
	for i in 120: gm.update(0.02)
	check("stage 5: all hundred down is a clear", gm.ended and gm.result == "clear" and gm.kills == 100, [gm.kills, gm.result])
	pr.clear()
	_team_modes(gm, en, pl, g, pr, w, cam)
	_team_bots(gm, en, pl, g, pr, w, cam)
	_fall_reads(gm, en, pl, g, pr, w, cam)
	_music(gm, en, pl, w)
	_yard_music(gm, en, pl, w, pr)
	_mobile()
	_fixes_153(gm, en, pl, g, pr, cam, fxn)
	_fixes_154(gm, en, pl, w)
	_aim_clear()
	_rifle_art()
	_shotgun_art()
	_smg_art()
	_sniper_art()
	_rocket_art()
	_gl_art()
	_pistol_art()
	_lmg_art()
	_menu_links()
	_realm_pick_sound()
	_realm_boss_sounds()
	_hp_bars(gm, en, pl, g, cam)
	_hp_numbers(gm, en, pl, cam)
	_ads_and_lists(gm, pl, g, cam)
	_corpse_shot(gm, en, pl, g, cam)
	_lmg_sound()
	_toy_screen(gm, en, pl, g, pr, w, cam, lt)
	_toy_breaks(gm, en, pl, g, pr, w, cam, fxn)
	_toy_far(gm, en, pl, g, pr, w, cam)
	_toy_bot(gm, en, pl, pr, fxn)
	_elf_wood(gm, en, pl, g, pr, w, cam, fxn, lt)
	_swap_mode(gm, en, pl, g, pr, w, cam, fxn, lt)
	_realm_fights(gm, en, pl, g, pr, w, cam, fxn, lt)
	_plain_fights(gm, en, pl, g, pr, w, cam, fxn, lt)
	_raid_fights(gm, en, pl, g, pr, w, cam, fxn, lt)
	_raid_spoils(gm, pl, w, cam)
	_realm_art(gm, pl, w, cam)
	_caldera(gm, en, pl, g, pr, w, cam, fxn, lt)
	_caldera_team(gm, en, pl, g, pr, w, cam)
	_caldera_plain(gm, en, pl, w, cam)
	_reward_card(gm, en, pl)
	await _accounts()
	# 1-1: the helmet takes the first shot to the head
	gm.begin(6); var hm = en.list[3]; var hd9: Vector3 = en.part_centre(hm, hm.parts[0])
	var hm_mi: MeshInstance3D = (hm.helmet_node as Node3D).get_child(0); var hm_mat: StandardMaterial3D = hm_mi.material_override
	check("1-1: the helmet is the browser game's MotoHelmet: its fourteen boxes, glossy (roughness 0.18, metalness 0.35)",
		(hm_mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() == 14 * 24 and absf(hm_mat.roughness - 0.18) < 1e-6 and absf(hm_mat.metallic - 0.35) < 1e-6)
	var k9 := en.damage(hm, 85, hd9, Vector3(0, 0, -1), true)
	check("1-1: the first shot to the head only knocks the helmet off", not k9 and hm.alive and hm.hp == 100.0 and not hm.helmet and en.flying.size() == 1)
	en.damage(hm, 85, hd9, Vector3(0, 0, -1), true); check("1-1: after that the head is hit as usual", hm.hp == 15.0)
	check("1-1: the boss wears one too", gm.boss.helmet and gm.boss.name == "헬멧 두목")
	# 1-2: who is there
	gm.begin(5); var count := {}
	for e9 in en.list: count[e9.kit] = int(count.get(e9.kit, 0)) + 1
	check("1-2: 5 snipers, 9 desert eagles, 10 bombers, 3 flamethrowers, 12 rifles, 20 knives, 10 + 5 lightsabers, 10 grenadiers, 15 bats, a machine-gun boss",
		count == {"sniper": 5, "deagle": 9, "bomber": 10, "flame": 3, "rifle": 12, "dagger": 20, "saber": 10, "saber2": 5, "nade": 10, "bat": 15, "lmg": 1} and gm.boss.kit == "lmg" and gm.boss.max_hp == 2600.0, count)
	var sn = en.list.filter(func(e8): return e8.kit == "sniper")
	check("1-2: the snipers stand up on container stacks", sn.all(func(e8): return e8.pos.y > 2.0))
	# 1-2's looks, as the browser game's build: the gold desert eagle in gold metal apart from the arm, the lightsabers' blades in a halo, the vest's red light
	var vcount9 := func(n: Node3D) -> int: return ((n.get_child(0) as MeshInstance3D).mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	var dg9 = en.list.filter(func(e8): return e8.kit == "deagle")[0]
	var gold9: Array = dg9.arm_r.get_children().filter(func(ch9): return ch9 is MeshInstance3D and ch9.material_override is StandardMaterial3D and ch9.material_override.metallic > 0.5)
	var gmat9: StandardMaterial3D = gold9[0].material_override if gold9.size() == 1 else null
	check("1-2: the gold desert eagle is gold metal, not a tint (e2b23c, roughness 0.22, metalness 0.9, a 4a3300 glow at 0.55), apart from the arm's boxes",
		gmat9 != null and gmat9.albedo_color.is_equal_approx(World.lin("e2b23c")) and absf(gmat9.roughness - 0.22) < 1e-6 and absf(gmat9.metallic - 0.9) < 1e-6 and gmat9.emission_enabled
		and gmat9.emission.is_equal_approx(World.lin("4a3300")) and absf(gmat9.emission_energy_multiplier - 0.55) < 1e-6 and vcount9.call(dg9.arm_r) == 2 * 24 and not gmat9.vertex_color_use_as_albedo)
	var blades9 := func(e8) -> Array:
		var found := []
		for arm9 in [e8.arm_r, e8.arm_l]:
			for ch9 in arm9.get_children():
				if ch9 is MeshInstance3D and ch9.mesh is BoxMesh: found.push_back(ch9)
		return found
	var sabre_ok := func(got9: Array, n9: int, core9: String, glow9: String, al9: float) -> bool:
		if got9.size() != n9 * 2: return false
		for bx9 in got9:
			var mt9: StandardMaterial3D = bx9.material_override; var halo9: bool = (bx9.mesh as BoxMesh).size.x > 0.05
			if not (bx9.mesh as BoxMesh).size.is_equal_approx(Vector3(0.09, 1.22, 0.09) if halo9 else Vector3(0.035, 1.15, 0.035)) or not bx9.position.is_equal_approx(Vector3(0, -1.38, 0.03)): return false
			if mt9.shading_mode != BaseMaterial3D.SHADING_MODE_UNSHADED: return false
			if halo9 and not (mt9.blend_mode == BaseMaterial3D.BLEND_MODE_ADD and mt9.depth_draw_mode == BaseMaterial3D.DEPTH_DRAW_DISABLED and absf(mt9.albedo_color.a - al9) < 1e-6 and Color(mt9.albedo_color, 1.0).is_equal_approx(World.lin(glow9))): return false
			if not halo9 and not mt9.albedo_color.is_equal_approx(World.lin(core9)): return false
		return true
	check("1-2: a lightsaber is a thin blade (a8d4ff) in a halo of added light (2a62ff at 42%); the dual wielders' two are red (ff8a8a in ff2a3a at 38%)",
		sabre_ok.call(blades9.call(en.list.filter(func(e8): return e8.kit == "saber")[0]), 1, "a8d4ff", "2a62ff", 0.42) and sabre_ok.call(blades9.call(en.list.filter(func(e8): return e8.kit == "saber2")[0]), 2, "ff8a8a", "ff2a3a", 0.38))
	var vb9 = en.list.filter(func(e8): return e8.kit == "bomber")[0]
	check("1-2: a bomber's vest light is the browser game's red (ff2a1a)", (vb9.vest_light.material_override as StandardMaterial3D).albedo_color.is_equal_approx(World.lin("ff2a1a")))
	en._glow(dg9, "flash"); var fl9: StandardMaterial3D = (dg9.arm_r.get_child(0) as MeshInstance3D).material_overlay
	check("1-2: a hit's flash (the browser game's 0.6, 0.35, 0.2 glow) lights the body, not the gold gun",
		fl9 != null and fl9.albedo_color.is_equal_approx(World.lin(Color(0.6, 0.35, 0.2))) and gold9[0].material_overlay == null and (dg9.upper.get_child(0) as MeshInstance3D).material_overlay == fl9)
	en._glow(dg9, "")
	# a bomber's vest: shot in the bomb it goes off at once and the kill pays; reaching you he blows himself up and pays nothing
	var bm9 = en.list.filter(func(e8): return e8.kit == "bomber"); var b1 = bm9[0]; var m0: int = Store.save.money; pl.invuln = 1e9
	var rb9 = en.raycast(en.part_centre(b1, b1.parts[1]) + Vector3(sin(b1.yaw), 0, cos(b1.yaw)) * 4.0, -Vector3(sin(b1.yaw), 0, cos(b1.yaw)), 10.0)
	check("1-2: a ray at a bomber's chest finds the bomb", rb9 != null and rb9.enemy == b1 and rb9.bomb)
	en.blow_vest(b1, Vector3(0, 0, -1)); check("1-2: a bullet in the bomb kills him and pays", not b1.alive and Store.save.money == m0 + 1000 * Store.PAY and pr.list.size() == 1 and pr.list[0].kind == "bomb")
	for i in 60: pr.update(1.0 / 30.0)
	check("1-2: and the vest goes off (others caught in it go off too)", pr.list.is_empty())
	gm.begin(5); pl.invuln = 1e9; bm9 = en.list.filter(func(e8): return e8.kit == "bomber")
	var b2 = bm9[1]; pl.reset(b2.pos.x + 1.2, b2.pos.z, 0.0); pl.pos.y = b2.pos.y; pl.invuln = 0.0; pl.hp = 1000.0; pl.update(0.0, cam, 0.0); en.alarm(b2); b2.state = "engage"; b2.react = 0.0; m0 = Store.save.money; var kills0 := gm.kills
	for i in 60: en.update(1.0 / 30.0, 0.0); pr.update(1.0 / 30.0)
	check("1-2: a bomber who reaches you blows himself up: it hurts, it counts, and he pays nothing (others caught in the blast do)", not b2.alive and b2.self_det and pl.hp < 1000.0 and gm.kills >= kills0 + 1 and Store.save.money == m0 + (gm.kills - kills0 - 1) * 1000 * Store.PAY,
		"hp %d kills +%d money +%d" % [int(pl.hp), gm.kills - kills0, Store.save.money - m0])
	# a lightsaber and a bat hit hard and aim at the head; a helmet you wear stops one such blow
	var sb9 = en.list.filter(func(e8): return e8.kit == "saber")[0]; Store.save.items.helmet = 1
	pl.reset(sb9.pos.x + 1.0, sb9.pos.z, 0.0); pl.pos.y = sb9.pos.y; pl.hp = 1000.0; pl.invuln = 0.0; pl.update(0.0, cam, 0.0); en.alarm(sb9); sb9.state = "engage"; sb9.react = 0.0
	for e8 in en.list:
		if e8 != sb9: e8.awake = false; e8.lod = 99.0; e8.alert = false
	for i in 20: en.update(1.0 / 30.0, 0.0)
	check("1-2: your motorcycle helmet takes the first lightsaber cut", pl.hp == 1000.0 and int(Store.save.items.helmet) == 0, pl.hp)
	for i in 50: en.update(1.0 / 30.0, 0.0)
	check("1-2: the next cut is 300", pl.hp == 700.0 or pl.hp == 400.0, pl.hp)
	# a grenade thrown by a grenadier: it bounces, beeps and bursts
	pr.clear(); pl.reset(0.0, 0.0, 0.0); pl.hp = 1000.0; pl.invuln = 0.0; pr.egrenade(Vector3(8, 1.5, 0), Vector3(0, 0.3, 0), "nade")
	for i in 100: pr.update(1.0 / 30.0)
	check("1-2: a thrown grenade goes off beside you (up to 100)", pr.list.is_empty() and pl.hp < 1000.0 and pl.hp >= 900.0, pl.hp)
	# 1-2: always put down in the corner at the bottom right of the map (it was the bottom left up to 1.6.0: the owner's choice)
	gm.begin(5); var c9 := Vector2(pl.pos.x, pl.pos.z); var near9 := INF
	for e9 in en.list: near9 = minf(near9, Vector2(e9.pos.x, e9.pos.z).distance_to(c9))
	var in9 := Vector2(-sin(pl.yaw), -cos(pl.yaw)).dot(-c9.normalized())
	check("1-2: you always come down in the corner at the bottom right of the map (the east and south ends) on open ground, facing in, with nobody close",
		c9.x > 54.0 and c9.y > 54.0 and Phys.collide_at(pl.pos.x, 0.05, pl.pos.z, 0.36, 1.7) == null and Vector2(w.start.x, w.start.z).distance_to(c9) < 0.01 and in9 > 0.9 and near9 > 12.0, [c9, in9, near9])
	gm.begin(5); check("1-2: and there again on the next go", Vector2(pl.pos.x, pl.pos.z).distance_to(c9) < 0.01)
	# stage 5's twelve cars left alone for 30 s each (1.35.0): driving about, hardly ever stalled against anything (it was nearly
	# half the time, at 1.8 m/s), at about their 6 m/s
	gm.begin(9); seed(5152); pl.pos = Vector3(0, 0, -200.0); var s5_all := 0.0; var s5_go := 0.0; var s5_cars := en.list.filter(func(e): return e.type == "rc")
	for s5_car5: Enemies.Foe in s5_cars:
		s5_car5.alert = false; s5_car5.los = false
		for i in 1500:
			var s5_pv5: Vector3 = s5_car5.pos; var s5_tw5 := Vector2(pl.pos.x - s5_car5.pos.x, pl.pos.z - s5_car5.pos.z); en.toys.update(s5_car5, 0.02, s5_tw5.length(), s5_tw5, atan2(s5_tw5.x, s5_tw5.y))
			var s5_mv5: float = s5_car5.pos.distance_to(s5_pv5); s5_go += s5_mv5
			if s5_mv5 < maxf(float(s5_car5.k.v), 1.0) * 0.02 * 0.3: s5_all += 0.02
	var s5_frac := s5_all / (s5_cars.size() * 30.0); var s5_mean := s5_go / (s5_cars.size() * 30.0)
	check("stage 5: its twelve cars left alone for 30 s each keep driving about: stalled against something under 5% of the time, about 5 m/s on average", s5_cars.size() == 12 and s5_frac < 0.05 and s5_mean > 4.5, [snappedf(s5_frac, 0.001), snappedf(s5_mean, 0.01)])
	# ---------------- stage 5: the toy room ----------------
	Store.save = Store.save0(); gm.begin(9); var toy: ToyRoom = w.toy
	check("the toy room: a hundred toys in it, every toy gun in hand", toy != null and en.list.size() == 100 and g.loadout == Toys.ORDER and Store.stage_open(9))
	var to_moved := Meta.move_gun("rocket", -1, true); var to_lay: Array = gm.layout(); var to_first := Meta.move_gun("pistol", -1, true)
	check("the toy room's nine toy guns change order too (keys 1-9), and keep it", to_moved and not to_first and to_lay[6] == "rocket" and to_lay[7] == "lmg" and to_lay.size() == 9 and Store.save.toy_order == to_lay, to_lay)
	Store.save.toy_order = Toys.ORDER.duplicate(); g.reset(gm.layout())
	# the toy room follows the weapon layout (무기 편성): its guns' toys first, in its order (an empty slot takes no key), then the rest
	var lo_keep: Array = (Store.save.loadout as Array).duplicate(); Store.save.loadout = ["sniper", null, "rifle", null, "lmg", null, null]
	gm.begin(9); var lo_toys: Array = g.loadout.duplicate(); var lo_cur := g.cur; g.switch_slot(1)
	check("stage 5 follows the weapon layout: the toys of the guns in it come first in its order (keys 1-3 here), the rest after; you start with the first",
		lo_toys == ["sniper", "rifle", "lmg", "pistol", "shotgun", "smg", "gl", "rocket", "flame"] and lo_cur == "sniper" and g.pending == "rifle", [lo_toys, lo_cur, g.pending])
	var lo_sw := Meta.move_gun("rifle", -1, true); var lo_cross := Meta.move_gun("lmg", 1, true); var lo_rest := Meta.move_gun("rocket", -1, true)
	check("moving one of those toys moves its gun in the weapon layout itself (two of them swap slots); the others keep their own order after them, and neither passes the other",
		lo_sw and not lo_cross and lo_rest and Store.save.loadout == ["rifle", null, "sniper", null, "lmg", null, null] and gm.layout() == ["rifle", "sniper", "lmg", "pistol", "shotgun", "smg", "rocket", "gl", "flame"], [Store.save.loadout, gm.layout()])
	Store.save.loadout = lo_keep; Store.save.toy_order = Toys.ORDER.duplicate(); gm.begin(9); toy = w.toy
	var simt := func(sec: float) -> void:
		for i in roundi(sec * 30): pl.update(1.0 / 30.0, cam, 0.0); toy.update(1.0 / 30.0, pl); g.update(1.0 / 30.0)
	pl.in_f = 0.0; pl.in_s = 0.0; pl.in_run = false; simt.call(4.0)
	check("you come down under a parachute", pl.pos.y > 8.0 and pl.pos.y < 20.0 and not pl.grounded, pl.pos.y)
	simt.call(4.0); check("and land on the carpet", pl.grounded and pl.pos.y < 0.2, pl.pos)
	var walk := func(x: float, y: float, z: float, yaw: float, sec: float, run := false) -> Vector3:
		pl.reset(x, z, yaw); pl.pos.y = y; pl.in_f = 1.0; pl.in_run = run; simt.call(sec); pl.in_f = 0.0; pl.in_run = false; return pl.pos
	var q1: Vector3 = walk.call(-2.0, 0.0, 20.0, -PI / 2, 4.0)
	check("up the hanging blanket onto the mattress", absf(q1.y - ToyRoom.BED_Y) < 0.05 and q1.x > 10.0, q1)
	q1 = walk.call(-22.0, 0.0, 24.0, PI / 2, 3.2)
	check("up the stacked books beside the desk", q1.y > 8.5 and q1.x < -36.0, q1)
	q1 = walk.call(-26.0, ToyRoom.DESK_Y, 0.0, -PI / 2, 9.0)
	check("across the block bridge from the desk to the bed", absf(q1.y - ToyRoom.BED_Y) < 0.05 and q1.x > 12.0, q1)
	q1 = walk.call(-34.0, ToyRoom.DESK_Y + 1.01, -22.5, 0.0, 7.0)
	check("up the lamp's neck to the top of the bookshelf", absf(q1.y - ToyRoom.SHELF_Y) < 0.05 and q1.z < -56.0, q1)
	q1 = walk.call(-5.0, ToyRoom.SHELF_Y, -61.5, -PI / 2, 3.0)
	check("from the bookshelf up the books to the wardrobe's top", absf(q1.y - ToyRoom.WARD_Y) < 0.05 and q1.x > 8.0, q1)
	check("the upper bunk is the room's highest ground, above the wardrobe's top", ToyRoom.BUNK_Y > ToyRoom.WARD_Y + 2.0 and ToyRoom.WARD_Y > ToyRoom.SHELF_Y, ToyRoom.BUNK_Y)
	q1 = walk.call(60.5, ToyRoom.BED_Y, 31.7, PI / 2, ToyRoom.STAIRS * ToyRoom.STAIR_RUN / 5.4 + 2.0); var q1top := q1; q1 = walk.call(q1.x, q1.y, 31.7, 0.0, 1.0)
	check("up the long stairs along the bed's south side to the landing, then in onto the upper bunk", absf(q1top.y - ToyRoom.BUNK_Y) < 0.05 and q1top.x < 21.0 and absf(q1.y - ToyRoom.BUNK_Y) < 0.05 and q1.z < 28.5, [q1top, q1])
	# springs
	pl.reset(6.0, -22.0, -PI / 2); pl.pos.y = 0.45; simt.call(0.1); var up0 := pl.vel.y; pl.in_f = 1.0; simt.call(2.2); pl.in_f = 0.0
	check("the spring by the bed throws you onto the mattress", up0 > 15.0 and absf(pl.pos.y - ToyRoom.BED_Y) < 0.05, "%s %s" % [str(up0), str(pl.pos)])
	pl.reset(9.0, -32.5, 0.0); pl.pos.y = ToyRoom.BED_Y + 0.45; simt.call(0.1); var peak := 0.0
	for i in 40: simt.call(0.05); peak = maxf(peak, pl.pos.y)
	check("the spring on the stool by the mattress reaches the upper bunk's height, over its rail", peak > ToyRoom.BUNK_Y + 2.5, peak)
	pl.reset(9.0, -32.5, -PI * 0.75); pl.pos.y = ToyRoom.BED_Y + 0.45; pl.in_f = 1.0; simt.call(3.0); pl.in_f = 0.0
	check("and holding forward from it toward the bed (past the corner post) puts you down on the upper bunk", absf(pl.pos.y - ToyRoom.BUNK_Y) < 0.05 and pl.grounded and pl.pos.z > -29.0 and pl.pos.x > 10.6, pl.pos)
	# catapults
	pl.reset(-14.0, 30.0, 0.0); pl.pos.y = 0.45; simt.call(4.0)
	check("the catapult lands you on top of the bookshelf", absf(pl.pos.y - ToyRoom.SHELF_Y) < 0.6 and pl.pos.z < -56.0 and pl.grounded, pl.pos)
	pl.reset(52.0, 41.0, 0.0); pl.pos.y = 0.45; simt.call(4.0)
	check("the other catapult lands you on the upper bunk", absf(pl.pos.y - ToyRoom.BUNK_Y) < 0.6 and pl.grounded, pl.pos)
	# the tape measure
	var tape: Dictionary = toy.ziplines.filter(func(L): return (L.a as Vector3).y > ToyRoom.BUNK_Y)[0] if toy.ziplines.any(func(L): return (L.a as Vector3).y > ToyRoom.BUNK_Y) else {}
	check("the tape measure runs the other way now: from the upper bunk (the high end) down to the wardrobe", not tape.is_empty() and (tape.b as Vector3).y < (tape.a as Vector3).y and (tape.b as Vector3).z < -56.0, tape)
	pl.reset(40.0, -26.5, 0.0); pl.pos.y = ToyRoom.BUNK_Y; pl.in_f = 1.0; simt.call(0.6); pl.in_f = 0.0; var onzip: bool = toy.riding != null; simt.call(5.0)
	check("walk to its end by the upper bunk's north rail and it carries you down onto the wardrobe's top", onzip and toy.riding == null and absf(pl.pos.y - ToyRoom.WARD_Y) < 0.6 and pl.pos.z < -56.0 and pl.grounded, pl.pos)
	pl.reset(28.0, -61.0, PI); pl.pos.y = ToyRoom.WARD_Y; pl.in_f = 1.0; simt.call(1.0); pl.in_f = 0.0
	check("and its hooked end on the wardrobe takes nobody back up", toy.riding == null and absf(pl.pos.y - ToyRoom.WARD_Y) < 0.05, pl.pos)
	# mattress, tacks, train
	pl.reset(30.0, 0.0, 0.0); pl.pos.y = ToyRoom.BED_Y; simt.call(0.1); var jm := pl.jump_mul; pl.reset(0.0, 56.0, 0.0); simt.call(0.1)
	check("a springier jump on the mattress, an ordinary one on the floor", jm > 1.1 and pl.jump_mul == 1.0)
	pl.reset(-4.0, 46.0, 0.0); pl.hp = 1000.0; simt.call(2.0)
	check("thumbtacks slow you and prick", pl.slow_mul < 0.6 and pl.hp < 1000.0 and pl.hp > 800.0, pl.hp)
	var car: Dictionary = toy.train.cars[1]; pl.reset(car.pos.x, car.pos.z, 0.0); pl.pos.y = 0.45; var p0 := pl.pos; simt.call(3.0)
	check("a wagon of the toy train carries you along", pl.pos.distance_to(p0) > 20.0 and absf(pl.pos.y - 0.45) < 0.05 and Vector2(pl.pos.x - car.pos.x, pl.pos.z - car.pos.z).length() < 1.0, pl.pos)
	# the toy guns
	var okm := true
	for id in Toys.ORDER + ["ruler"]:
		var n := Toys.build(id); okm = okm and n.get_child_count() >= 5 and Toys.NAMES.has(id) and Toys.LENGTH.has(id); n.free()
	check("nine toy guns and the ruler are modelled", okm and Toys.ORDER.size() == 9)
	g.reset(Toys.ORDER.duplicate()); g.cur = "flame"; g.cooldown = 0.0; pl.reset(0.0, 56.0, 0.0); pl.update(0.0, cam, 0.0); g.trigger = true; simt.call(1.0); g.trigger = false
	check("the toy flamethrower fires (20 a second)", g.wstate.flame.mag < 120 and g.wstate.flame.mag >= 104, g.wstate.flame.mag)
	# ---- the toys' sounds, reloads and effects ----
	gm.begin(9); pl.reset(0.0, 56.0, 0.0); pl.pitch = -0.25; pl.update(0.0, cam, 0.0); Snd.keep_log = true; g.fx = fxn; pr.fx = fxn
	check("in the toy room the guns are toys", g.toy)
	var missing_snd := []
	for id in Toys.ORDER:
		if not ResourceLoader.exists("res://sounds/toy_shot_%s.wav" % id): missing_snd.push_back("shot " + id)
		for st9 in Toys.RELOAD_SND.get(id, []):
			if not ResourceLoader.exists("res://sounds/%s.wav" % st9[1]): missing_snd.push_back(st9[1])
	for id in Toys.SHOT_SND:
		for st9 in Toys.SHOT_SND[id]:
			if not ResourceLoader.exists("res://sounds/%s.wav" % st9[1]): missing_snd.push_back(st9[1])
	for nm in ["toy_hit_rifle", "toy_hit_shotgun", "toy_hit_sniper", "toy_boom", "toy_ruler", "toy_pump", "toy_stretch", "toy_boing", "toy_peony", "toy_flint"]:
		if not ResourceLoader.exists("res://sounds/%s.wav" % nm): missing_snd.push_back(nm)
	check("every toy sound exists", missing_snd.is_empty(), missing_snd)
	# the toy flamethrower: a wide cone every way round, 15 m, eight jets of 2.5 a shot, and what it hits burns on
	var FW: Dictionary = Custom.weapon("flame")
	check("the toy flamethrower: 15 m, a cone 0.24 wide every way round (0.18 down the sights), eight jets of 2.5 a shot, 20 shots a second (400 a second when all of it lands; it was 75)",
		FW.range == 15.0 and FW.spread == 0.24 and FW.adsSpread == 0.18 and int(FW.pellets) == 8 and FW.dmg == 2.5 and FW.rate == 0.05 and FW.flame)
	var fl_t = en.list.filter(func(e): return e.alive and e.type == "soldier")[0]; fl_t.hp = 2000.0; fl_t.max_hp = 2000.0; fl_t.burn_t = 0.0
	pl.reset(0.0, 56.0, 0.0); pl.update(0.0, cam, 0.0); var fl_eye := cam.global_position; fl_t.pos = Vector3(fl_eye.x, 0.0, fl_eye.z - 7.0)
	var fl_aim: Vector3 = Vector3(fl_t.pos.x, fl_t.pos.y + 1.0, fl_t.pos.z) - fl_eye; pl.pitch = atan2(fl_aim.y, Vector2(fl_aim.x, fl_aim.z).length()); pl.update(0.0, cam, 0.0)
	g.reset(Toys.ORDER.duplicate()); g.cur = "flame"; g.cooldown = 0.0; var fl_n0: int = fxn.torches; var fl_f0: int = fxn.fires(); var fl_h0: float = fl_t.hp; var fl_m0: int = int(g.wstate.flame.mag)
	seed(5300); g.trigger = true; g.trigger_edge = true
	for i in 18: g.update(1.0 / 60.0)   # (0.3 s: six shots, the fire along the middle of its cone)
	g.trigger = false
	var fl_shots: int = fl_m0 - int(g.wstate.flame.mag); var fl_l: Array = fxn.torch_last; var fl_ok: bool = fl_l.size() == 7
	var fl_dir: Vector3 = (fl_l[5] as Vector3) if fl_ok else Vector3.FORWARD; var fl_o := cam.global_position
	var fl_want: float = ((Phys.rh_t if Phys.raycast_static(fl_o, fl_dir, 15.0) else 15.0) - ((fl_l[0] as Vector3) - fl_o).dot(fl_dir)) if fl_ok else 0.0
	var fl_sent: float = float(fl_l[6]) if fl_ok else 0.0; var fl_reach: float = float(fl_l[3]) if fl_ok else 0.0
	var fl_past: float = ((Vector3(fl_t.pos.x, fl_t.pos.y + 1.0, fl_t.pos.z) - (fl_l[0] as Vector3)).dot(fl_dir) + 0.5) if fl_ok else 99.0
	check("0.3 s of fire at a toy 7 m off hurts it and sets it alight; every shot throws %d balls of burning gas out of the burner, one after another, along the middle of its cone, each sent as far as the first wall or floor in its way or else 15 m from your eye (on through the toy: it does not stop it), and burning out about there (1.47.0)" % Fx.FIRE_PER,
		fl_t.hp < fl_h0 and fl_t.burn_t > 2.6 and fl_shots >= 5 and fxn.torches - fl_n0 == Fx.FIRE_PER * fl_shots and fxn.fires() - fl_f0 == Fx.FIRE_PER * fl_shots
		and fl_ok and absf(fl_sent - maxf(0.5, fl_want)) < 1e-3 and fl_want > fl_past and fl_reach > fl_want * 0.88 and fl_reach < fl_want * 1.08,
		[fl_h0 - fl_t.hp, fl_t.burn_t, fl_shots, fxn.torches - fl_n0, fxn.fires() - fl_f0, fl_sent, fl_want, fl_past, fl_reach])
	var fl_h1: float = fl_t.hp
	for i in 160: en._burns(0.02)
	check("a toy alight burns on for 3 s after the fire leaves it: 12 every half second, six times", is_equal_approx(fl_h1 - fl_t.hp, 6.0 * Enemies.BURN_DMG) and fl_t.burn_t == 0.0 and Enemies.BURN_DMG == 12.0, fl_h1 - fl_t.hp)
	en.ignite(fl_t); for i in 50: en._burns(0.02)
	en.ignite(fl_t); for i in 60: en._burns(0.02)
	check("each touch of the fire starts its 3 s over (it does not stack)", fl_t.burn_t > 1.7 and fl_t.burn_t < 1.9, fl_t.burn_t)
	fl_t.burn_t = 0.0; fl_t.hp = 10.0; var fl_k0: int = gm.kills; en.ignite(fl_t); for i in 30: en._burns(0.02)
	check("a toy the burning finishes is your kill", not fl_t.alive and gm.kills == fl_k0 + 1, [fl_t.alive, gm.kills - fl_k0])
	var bu := Ui.new(); bu.game = gm; add_child(bu); bu._build_brief(); var bu_keep: Array = (Store.save.toy_order as Array).duplicate()
	Store.save.toy_order = ["pistol", "shotgun", "rifle", "smg", "sniper", "gl", "flame", "lmg", "rocket"]; bu.sel = 9; bu.br_gear.text = ""; bu.br_go.disabled = true; bu._brief_gear()
	check("stage 5's briefing with the flamethrower moved onto keys 1-7: its toy guns as ever, and 출동 open", bu.br_gear.text.begins_with("장난감 무기 9종") and not bu.br_go.disabled, bu.br_gear.text)
	Store.save.toy_order = bu_keep; bu.free()
	for id in ["rifle", "shotgun", "sniper", "smg", "rocket"]:
		g.reset(Toys.ORDER.duplicate()); g.cur = id; g.cooldown = 0.0; Snd.played.clear(); pl.pitch = -0.25; pl.update(0.0, cam, 0.0)
		g.trigger = true; g.trigger_edge = true; simt.call(0.1); g.trigger = false; simt.call(2.5); pr.update(3.0)
		var shot_ok: bool = Snd.played.has("toy_shot_" + id) and not Snd.played.has("shot_" + str(Weapons.LIST[id].sound))
		var land_ok: bool = Snd.played.has("toy_peony") if id == "rocket" else (Snd.played.has("toy_hit_" + id))
		g.reload_t = 0.0; g.wstate[id].mag = 0; Snd.played.clear(); g.start_reload(); var W9: Dictionary = Custom.weapon(id)
		var model := Toys.build(id); var seen := {}
		for i in roundi(W9.reload * 30) + 2:
			var f9: float = (1.0 - g.reload_t / W9.reload) if g.reload_t > 0.0 else -1.0; Toys.pose(model, id, f9, g.wstate[id].mag, W9.mag, g.since_shot)
			match id:
				"rifle":
					if f9 > 0.25 and f9 < 0.4 and not model.get_node("mag").visible: seen.out = true
					if f9 > 0.8 and model.get_node("slide").position.z > 0.05: seen.rack = true
				"shotgun":
					if f9 > 0.3 and model.get_node("bottle").visible: seen.bottle = true
					if f9 > 0.05 and f9 < 0.1: seen.low = model.get_node("water").scale.z
					if f9 > 0.58: seen.high = model.get_node("water").scale.z
					if f9 > 0.7 and model.get_node("pump").position.z > 0.04: seen.pump = true
				"sniper":
					if f9 > 0.6 and model.get_node("band").position.z > 0.3: seen.drawn = true
					if f9 > 0.9 and model.get_node("tack").visible: seen.tack = true
				"smg":
					if f9 > 0.2 and f9 < 0.5 and model.get_node("cyl").position.x > 0.05: seen.open = true
					if f9 > 0.42 and f9 < 0.5 and not model.get_node("ring").visible: seen.gone = true
				"rocket":
					if f9 > 0.3 and model.get_node("rocket").visible: seen.inn = true
					if f9 > 0.15 and f9 < 0.5 and (model.get_node("lhand/pinch") as Node3D).visible and not (model.get_node("lhand/grip") as Node3D).visible: seen.pinch = true
					if f9 > 0.9 and is_zero_approx((model.get_node("hammer") as Node3D).rotation.x) and (model.get_node("rocket") as Node3D).position.is_equal_approx(BottleArt.ROCKET_AT) and (model.get_node("lhand/grip") as Node3D).visible: seen.cocked = true
			simt.call(1.0 / 30.0)
		model.free()
		var steps: Array = Toys.RELOAD_SND[id].map(func(st8): return st8[1]); var heard := Snd.played.filter(func(nm8): return steps.has(nm8))
		var anim_ok: bool = {"rifle": seen.has("out") and seen.has("rack"), "shotgun": seen.has("bottle") and seen.has("pump") and float(seen.get("low", 1.0)) < 0.2 and float(seen.get("high", 0.0)) > 0.95,
			"sniper": seen.has("drawn") and seen.has("tack"), "smg": seen.has("open") and seen.has("gone"), "rocket": seen.has("inn") and seen.has("pinch") and seen.has("cocked")}[id]
		check("toy %s: its own shot and landing sounds, a reload in steps (%s), the parts move" % [id, ", ".join(steps)], shot_ok and land_ok and heard == steps and g.wstate[id].mag == int(W9.mag) and anim_ok,
			"shot %s land %s heard %s anim %s %s" % [str(shot_ok), str(land_ok), str(heard), str(anim_ok), str(seen)])
	g.reset(Toys.ORDER.duplicate()); g.cur = "shotgun"; var wm := Toys.build("shotgun"); Toys.pose(wm, "shotgun", -1.0, 3.0, 6.0, 9.0)
	check("the water gun's tank shows what is left (half full with 3 of 6)", absf(wm.get_node("water").scale.z - 0.5) < 0.01); wm.free()
	# ---- the bouncy-ball slingshot (1.42.0; after a shot as the moving picture shows it, 1.42.1): its parts, its cycle after a shot, the reload's steps and sounds, the ball it shoots ----
	var sl_m := Toys.build("gl"); var sl_miss := []
	for nm in ["frame", "fork", "rhand", "rarm", "pouch/leather", "pouch/ball", "band_l", "band_r", "wave_l", "wave_r", "lhand/pinch", "lhand/open", "tube/glass", "tube/ends", "tube/follower", "tube/ball5", "feed",
			"spring", "shutter"]:
		if sl_m.get_node_or_null(nm) == null: sl_miss.push_back(nm)
	var sl_ball: MeshInstance3D = sl_m.get_node("pouch/ball"); var sl_frame: Node3D = sl_m.get_node("frame"); var sl_tube: Node3D = sl_m.get_node("tube"); var sl_hand: Node3D = sl_m.get_node("lhand")
	check("the bouncy-ball slingshot is the picture's: a frame with its fork, your right hand on the grip (its forearm apart), the pouch with a swirled ball in it on two yellow bands, your left hand pinching it, a clear tube of six balls (a magazine's worth) up the grip, a spring in a window down the frame with a shutter over it",
		sl_miss.is_empty() and sl_ball.material_override == SlingArt.ball_mat(true) and SlingArt.TUBE_N == 6 and int(Custom.weapon("gl").mag) == SlingArt.TUBE_N, sl_miss)
	var sl_pic: Dictionary = ToyKit.gun_shape("gl"); var sl_cols := {}
	for sl_q: Array in sl_pic.parts: var sl_h: String = (sl_q[sl_q.size() - 1] as Color).to_html(false); sl_cols[sl_h] = int(sl_cols.get(sl_h, 0)) + 1
	check("its shelf picture is the slingshot too, seen from the side: both fork arms with their caps, two yellow bands drawn back (each a run of short steps) to the black pouch with its pink swirled ball, a short clear tube of balls under the grip; wider than it is tall, as every toy's",
		sl_cols.get("f3c21f", 0) >= 10 and sl_cols.get("d9a514", 0) >= 8 and sl_cols.get("1d1b1a", 0) == 1 and sl_cols.get("f0479f", 0) >= 2 and sl_cols.get("d7f0ff", 0) == 1 and sl_cols.get("7a7e84", 0) == 1
		and sl_cols.get("5e6268", 0) == 1 and (sl_pic.box as Rect2).size.x > (sl_pic.box as Rect2).size.y, [sl_cols, sl_pic.box])
	var sl_at := func(s9: float, mag9: float) -> Dictionary: return SlingArt.pose(sl_m, -1.0, mag9, 6.0, s9)
	var sl_d: Dictionary = sl_at.call(9.0, 6.0); var sl_tie := SlingArt.POUCH_DRAWN + Vector3(-SlingArt.TIE.x, SlingArt.TIE.y, SlingArt.TIE.z)
	var sl_band_ok: bool = absf((sl_m.get_node("band_l") as Node3D).transform.basis.z.length() - SlingArt.anchor(-1.0).distance_to(sl_tie)) < 1e-3 and (sl_m.get_node("band_l") as Node3D).transform.origin.is_equal_approx(SlingArt.anchor(-1.0))
	var sl_drawn_ok: bool = sl_d.has and sl_d.shut and (sl_d.pouch as Vector3).is_equal_approx(SlingArt.POUCH_DRAWN) and sl_d.tube == 5 and sl_ball.visible and (sl_m.get_node("lhand/pinch") as Node3D).visible and sl_band_ok
	var sl_rel: Dictionary = sl_at.call(0.03, 5.0); var sl_rot: float = (sl_m.get_node("pouch") as Node3D).rotation.x; var sl_spr: float = sl_at.call(0.04, 5.0).spring
	var sl_fly: Dictionary = sl_at.call(0.05, 5.0)
	var sl_wave_on: bool = (sl_m.get_node("wave_l") as Node3D).visible and (sl_m.get_node("wave_r") as Node3D).visible and not (sl_m.get_node("band_l") as Node3D).visible and not (sl_m.get_node("band_r") as Node3D).visible
	var sl_swing: Dictionary = sl_at.call(0.2, 5.0); var sl_shut0: float = (sl_m.get_node("shutter") as Node3D).transform.origin.y
	var sl_pop: Dictionary = sl_at.call(0.33, 5.0); var sl_feed_on: bool = (sl_m.get_node("feed") as Node3D).visible; var sl_feed_at: Vector3 = (sl_m.get_node("feed") as Node3D).position
	var sl_ret: Dictionary = sl_at.call(0.46, 5.0); var sl_draw: Dictionary = sl_at.call(0.65, 5.0); var sl_back: Dictionary = sl_at.call(0.9, 5.0)
	var sl_full: Dictionary = sl_at.call(3.0, 5.0); var sl_shut1: float = (sl_m.get_node("shutter") as Node3D).transform.origin.y
	var sl_still: bool = (sl_m.get_node("band_l") as Node3D).visible and (sl_m.get_node("band_r") as Node3D).visible and not (sl_m.get_node("wave_l") as Node3D).visible and not (sl_m.get_node("wave_r") as Node3D).visible
	var sl_none: Dictionary = sl_at.call(0.9, 0.0)
	check("after a shot, as the moving picture shows it: let go, the pouch is flung forward over the frame turning over, empty, your hand opening, the bands waving; pulled back, it comes to stand in its cradle behind the frame's end as your hand goes down out of the way; the next ball pops up into it out of the hole at the frame's back (the tube one fewer); your hand comes back for it and draws it, the last of it slowly; with none left it stands in its cradle, empty, your hand away",
		sl_drawn_ok and not sl_rel.has and not sl_rel.shut and (sl_rel.pouch as Vector3).z < 0.0 and (sl_rel.pouch as Vector3).y > 0.030 and sl_rot < -0.5 and sl_rel.tube == 5
		and (sl_fly.pouch as Vector3).is_equal_approx(SlingArt.POUCH_FLY) and sl_fly.wave and sl_wave_on
		and not sl_swing.has and not sl_swing.shut and (sl_swing.pouch as Vector3).distance_to(SlingArt.POUCH_REST) < 0.006 and (sl_swing.hand as Vector3).distance_to(sl_swing.pouch) > 0.1
		and SlingArt.POUCH_REST.z > 0.052 and SlingArt.POUCH_REST.y > 0.030 and SlingArt.PORT.z > 0.0 and SlingArt.PORT.y < 0.030
		and sl_pop.pop > 0.0 and sl_pop.pop < 1.0 and sl_feed_on and sl_feed_at.z > 0.0 and not sl_pop.shut and sl_pop.tube == 4 and (sl_pop.pouch as Vector3).is_equal_approx(SlingArt.POUCH_REST)
		and sl_ret.has and (sl_ret.pouch as Vector3).is_equal_approx(SlingArt.POUCH_REST) and (sl_ret.hand as Vector3).distance_to(sl_ret.pouch) < (sl_swing.hand as Vector3).distance_to(sl_swing.pouch) - 0.05
		and sl_draw.has and sl_draw.shut and (sl_draw.pouch as Vector3).z > SlingArt.POUCH_REST.z + 0.01 and (sl_draw.pouch as Vector3).z < SlingArt.POUCH_DRAWN.z - 0.01
		and sl_back.has and sl_back.tube == 4 and (sl_back.pouch as Vector3).z >= SlingArt.POUCH_DRAWN.z - SlingArt.CREEP and (sl_back.pouch as Vector3).z < SlingArt.POUCH_DRAWN.z - 0.01
		and (sl_full.pouch as Vector3).is_equal_approx(SlingArt.POUCH_DRAWN) and sl_full.has and sl_full.shut and sl_full.tube == 4 and not sl_full.wave and sl_still
		and not sl_none.has and (sl_none.pouch as Vector3).is_equal_approx(SlingArt.POUCH_REST) and sl_none.tube == 0 and not sl_none.shut and (sl_none.hand as Vector3).distance_to(sl_none.pouch) > 0.1,
		[sl_drawn_ok, sl_rel, sl_rot, sl_fly, sl_wave_on, sl_swing, sl_pop, sl_feed_on, sl_feed_at, sl_ret, sl_draw, sl_back, sl_full, sl_still, sl_none])
	check("down each side of the frame a window: drawn, a shutter over it and the spring in it pressed short; let go, the shutters drop and the spring jumps out to its length and past it, and settles; drawn again, they come up as it is pressed; the next ball's pop and the draw are heard at their moments",
		sl_d.cover == 1.0 and is_equal_approx(sl_d.spring, SlingArt.SPRING_SET) and sl_spr > 1.05 and sl_swing.cover == 0.0 and is_equal_approx(sl_shut0, -SlingArt.SHUT_DROP) and absf(sl_pop.spring - 1.0) < 0.01
		and sl_draw.cover > 0.1 and sl_draw.cover < 0.9 and sl_full.cover == 1.0 and is_equal_approx(sl_full.spring, SlingArt.SPRING_SET) and is_zero_approx(sl_shut1) and sl_none.cover == 0.0 and is_equal_approx(sl_none.spring, 1.0)
		and is_equal_approx(float(Toys.SHOT_SND.gl[0][0]), float(SlingArt.CYCLE[2])) and Toys.SHOT_SND.gl[0][1] == "toy_ball_pop" and is_equal_approx(float(Toys.SHOT_SND.gl[1][0]), float(SlingArt.CYCLE[4])) and Toys.SHOT_SND.gl[1][1] == "toy_draw",
		[sl_d.cover, sl_d.spring, sl_spr, sl_swing.cover, sl_shut0, sl_pop.spring, sl_draw.cover, sl_full.cover, sl_full.spring, sl_shut1, sl_none.cover, sl_none.spring])
	var W_gl: Dictionary = Custom.weapon("gl"); var sl_cap := Vector3(0.0, -(SlingArt.TUBE_LEN + 0.004), 0.0)
	for sl_left: int in [0, 3]:   # emptied, and reloaded with three still in it
		g.reset(Toys.ORDER.duplicate()); g.cur = "gl"; g.cooldown = 0.0; g.wstate.gl.mag = sl_left; Snd.played.clear(); g.start_reload()
		var sl_seen := {"out": 0.0, "away": 0.0, "tip": 0.0, "over": 0.0, "old": [], "full": [], "pops": 0, "held": 0.0, "arm": true, "had": true, "end": {}}
		for i in roundi(W_gl.reload * 30) + 3:
			var sl_f: float = (1.0 - g.reload_t / W_gl.reload) if g.reload_t > 0.0 else -1.0
			var sl_r: Dictionary = SlingArt.pose(sl_m, sl_f, g.wstate.gl.mag, W_gl.mag, g.since_shot)
			if sl_f >= 0.0:
				sl_seen.out = maxf(sl_seen.out, sl_r.out); sl_seen.away = maxf(sl_seen.away, sl_r.away); sl_seen.tip = maxf(sl_seen.tip, sl_r.tip); sl_seen.over = maxf(sl_seen.over, sl_frame.transform.basis.y.x)
				if sl_f < SlingArt.RL[3]: (sl_seen.old as Array).push_back(sl_r.tube)
				elif sl_f > SlingArt.RL[4] and sl_f < SlingArt.RL[6]: (sl_seen.full as Array).push_back(sl_r.tube)
				if sl_r.pop > 0.0: sl_seen.pops += 1
				if sl_f > SlingArt.RL[1] and sl_f < SlingArt.RL[5]: sl_seen.held = maxf(sl_seen.held, sl_hand.position.distance_to(sl_tube.transform * sl_cap))
				sl_seen.had = sl_seen.had and (sl_r.has or sl_left == 0)
			sl_seen.arm = sl_seen.arm and (sl_m.get_node("rarm") as Node3D).transform == Transform3D.IDENTITY
			sl_seen.end = sl_r
			simt.call(1.0 / 30.0)
		var sl_steps: Array = (Toys.RELOAD_SND.gl as Array).filter(func(st7): return (st7 as Array).size() < 3 or sl_left == 0).map(func(st7): return st7[1])
		var sl_heard := Snd.played.filter(func(nm7): return ["toy_mag_out", "toy_mag_in", "toy_ball_pop", "toy_draw"].has(nm7))
		var sl_end: Dictionary = sl_seen.end
		check("slingshot reload %s: it is turned over on your wrist (your forearm stays), the old tube (%s left in it) slides out of the grip and is taken away, a full one of six brought and pushed in, your left hand on its cap all the while; %sthen drawn back; %s; full again" % [
				"when emptied" if sl_left == 0 else "with %d still in it" % sl_left, "none" if sl_left == 0 else str(sl_left - 1), "a ball pops up into the empty pouch, " if sl_left == 0 else "the ball in the pouch kept, ", ", ".join(sl_steps)],
			sl_seen.out >= SlingArt.TUBE_OUT * 0.99 and sl_seen.away >= 0.99 and sl_seen.tip >= 0.99 and sl_seen.over > 0.8 and sl_seen.arm and sl_seen.held < 1e-4
			and (sl_seen.old as Array).all(func(n7): return n7 == maxi(0, sl_left - 1)) and (sl_seen.full as Array).all(func(n7): return n7 == (6 if sl_left == 0 else 5)) and not (sl_seen.full as Array).is_empty()
			and (sl_seen.pops > 0) == (sl_left == 0) and sl_seen.had and sl_heard == sl_steps and g.wstate.gl.mag == 6
			and sl_end.has and sl_end.tube == 5 and (sl_end.pouch as Vector3).is_equal_approx(SlingArt.POUCH_DRAWN) and sl_end.tip == 0.0 and sl_frame.transform == Transform3D.IDENTITY,
			[sl_seen, sl_heard])
	# a reload begun at any moment after a shot takes up from where that had got to (nothing jumps), and what was going on goes on
	var sl_jump := []
	for sl_s0: float in [0.02, 0.1, 0.2, 0.35, 0.45, 0.6, 1.0, 9.0]:
		for sl_mg: float in [3.0, 0.0]:
			var sl_a: Dictionary = SlingArt.pose(sl_m, -1.0, sl_mg, 6.0, sl_s0); var sl_b: Dictionary = SlingArt.pose(sl_m, 0.0, sl_mg, 6.0, sl_s0)
			if not ((sl_a.pouch as Vector3).is_equal_approx(sl_b.pouch) and (sl_a.hand as Vector3).is_equal_approx(sl_b.hand) and sl_a.has == sl_b.has and sl_a.tube == sl_b.tube
					and is_equal_approx(sl_a.cover, sl_b.cover) and is_equal_approx(sl_a.pop, sl_b.pop) and sl_a.shut == sl_b.shut):
				sl_jump.push_back([sl_s0, sl_mg, sl_a, sl_b])
	var sl_go1: Dictionary = SlingArt.pose(sl_m, (0.35 - 0.1) / W_gl.reload, 3.0, 6.0, 0.35); var sl_go2: Dictionary = SlingArt.pose(sl_m, (0.55 - 0.1) / W_gl.reload, 3.0, 6.0, 0.55)
	pr.clear(); g.reset(Toys.ORDER.duplicate()); g.cur = "gl"; g.cooldown = 0.0; g.wstate.gl.mag = 4; pl.reset(0.0, 56.0, 0.0); pl.pitch = -0.25; pl.update(0.0, cam, 0.0); Snd.played.clear()
	g.trigger = true; g.trigger_edge = true; g.update(1.0 / 30.0); g.trigger = false; g.update(1.0 / 30.0); g.start_reload()
	var sl_early := {"mag": g.wstate.gl.mag, "s0": g.since_shot, "on": g.reload_t > 0.0}
	for i in roundi(W_gl.reload * 30) + 3: g.update(1.0 / 30.0)
	var sl_heard_early := Snd.played.filter(func(nm7): return ["toy_shot_gl", "toy_mag_out", "toy_mag_in", "toy_ball_pop", "toy_draw"].has(nm7))
	pr.clear()
	check("a reload begun as soon as it has shot (or at any moment after) takes up from where the slingshot had got to, nothing jumping, and what was going on goes on: the pouch swings on into its cradle, the next ball still pops up into it out of the old tube (heard), and your hand, let go, goes straight down to the tube (no draw till the tube is changed)",
		sl_jump.is_empty() and sl_go1.pop > 0.0 and sl_go1.pop < 1.0 and not sl_go1.has and sl_go1.tube == 2 and (sl_go1.pouch as Vector3).is_equal_approx(SlingArt.POUCH_REST)
		and sl_go2.has and sl_go2.pop < 0.0 and (sl_go2.pouch as Vector3).is_equal_approx(SlingArt.POUCH_REST) and not sl_go2.shut and (sl_go2.hand as Vector3).distance_to(SlingArt.POUCH_REST) > 0.05
		and sl_early.mag == 3 and sl_early.s0 < 0.1 and sl_early.on and sl_heard_early == ["toy_shot_gl", "toy_ball_pop", "toy_mag_out", "toy_mag_in", "toy_draw"] and g.wstate.gl.mag == 6,
		[sl_jump, sl_go1, sl_go2, sl_early, sl_heard_early])
	sl_m.free()
	# its shot: the swirled ball flies spinning and boings off the floor before it is armed; the pouch made ready again by sound, after its own shot only
	pr.clear(); g.reset(Toys.ORDER.duplicate()); g.cur = "gl"; g.cooldown = 0.0; pl.reset(0.0, 56.0, 0.0); pl.pitch = -0.6; pl.update(0.0, cam, 0.0); Snd.played.clear(); var sl_n0: int = pr.list.size()
	g.trigger = true; g.trigger_edge = true; g.update(1.0 / 30.0); g.trigger = false
	var sl_gr: Dictionary = pr.list[pr.list.size() - 1] if pr.list.size() > sl_n0 else {}
	var sl_gm: MeshInstance3D = sl_gr.get("m") as MeshInstance3D; var sl_b0: Basis = sl_gm.basis if sl_gm != null else Basis(); var sl_spun := 0.0
	for i in 18:
		g.update(1.0 / 30.0); pr.update(1.0 / 30.0)
		if is_instance_valid(sl_gm) and sl_gm.is_inside_tree(): sl_spun = maxf(sl_spun, (sl_gm.basis.orthonormalized().x - sl_b0.orthonormalized().x).length())
	var sl_after := Snd.played.filter(func(nm7): return ["toy_shot_gl", "toy_ball_pop", "toy_draw"].has(nm7))
	check("the slingshot's shot: a swirled bouncy ball (its own material) that spins as it flies and boings off the floor short of arming (no metal clank); and after it, its next ball pops up into the pouch and is drawn back, by sound",
		sl_gr.get("kind", "") == "grenade" and sl_gm != null and sl_gm.material_override == SlingArt.ball_mat(false) and sl_spun > 0.3 and Snd.played.has("toy_boing") and not Snd.played.has("metal")
		and sl_after == ["toy_shot_gl", "toy_ball_pop", "toy_draw"] and g.shot_by == "gl", [sl_gr.get("kind", ""), sl_spun, sl_after, Snd.played])
	# its rainbow (1.42.1): a band along where the flying ball has been, fading behind it, left to fade where it went once the
	# ball is gone; twinkles along it; the ball leaving the pouch the size it was in it; in the toy room only
	pr.clear(); var sl_tw0: int = fxn.twinkles; var sl_from := Vector3(0.0, 35.0, 56.0); pr.grenade(sl_from, Vector3.FORWARD, Custom.weapon("gl")); var sl_rb: Dictionary = pr.list[0]   # (high over the room, clear of all)
	var sl_small: float = (sl_rb.m as MeshInstance3D).scale.x; var sl_tr: Dictionary = sl_rb.get("trail", {}); var sl_started: bool = not sl_tr.is_empty() and ((sl_tr.hist[0][0]) as Vector3).is_equal_approx(sl_from)
	for i in 12: pr.update(1.0 / 30.0)
	var sl_whole: float = (sl_rb.m as MeshInstance3D).scale.x; var sl_pts: int = (sl_tr.get("hist", []) as Array).size()
	var sl_rbm: MeshInstance3D = sl_tr.get("node") as MeshInstance3D; var sl_rbv := PackedVector3Array(); var sl_rbc := PackedColorArray()
	if sl_rbm != null and (sl_rbm.mesh as ImmediateMesh).get_surface_count() == 1:
		var sl_arr: Array = (sl_rbm.mesh as ImmediateMesh).surface_get_arrays(0); sl_rbv = sl_arr[Mesh.ARRAY_VERTEX]; sl_rbc = sl_arr[Mesh.ARRAY_COLOR]
	var sl_far := 0.0; var sl_behind := not sl_rbv.is_empty(); var sl_dir: Vector3 = (sl_rb.get("vel", Vector3.FORWARD) as Vector3).normalized(); var sl_hi := 0.0; var sl_lo := 1.0
	for sl_v in sl_rbv: sl_far = maxf(sl_far, sl_v.distance_to(sl_rb.pos)); sl_behind = sl_behind and (sl_v - (sl_rb.pos as Vector3)).dot(sl_dir) <= 0.01
	var sl_pink := false; var sl_teal := false; var sl_near := func(a: Color, b: Color) -> bool: return absf(a.r - b.r) < 0.01 and absf(a.g - b.g) < 0.01 and absf(a.b - b.b) < 0.01   # (a vertex's colour is kept in 8 bits)
	for sl_c in sl_rbc: sl_pink = sl_pink or sl_near.call(sl_c, Proj.TRAIL_COLS[0]); sl_teal = sl_teal or sl_near.call(sl_c, Proj.TRAIL_COLS[3]); sl_hi = maxf(sl_hi, sl_c.a); sl_lo = minf(sl_lo, sl_c.a)
	var sl_span: float = 40.0 * (sl_pts - 1) / 30.0   # (as far as the ball flies in the steps the band keeps: the ones within TRAIL_T and the one before)
	var sl_tw: int = fxn.twinkles - sl_tw0; sl_rb.life = 0.0; pr.update(1.0 / 30.0)
	var sl_lingers: bool = pr.list.is_empty() and pr.rainbows.size() == 1 and is_instance_valid(sl_rbm) and not sl_rbm.is_queued_for_deletion() and (sl_rbm.mesh as ImmediateMesh).get_surface_count() == 1
	for i in 9: pr.update(1.0 / 30.0)
	var sl_faded: bool = pr.rainbows.is_empty() and sl_rbm.is_queued_for_deletion()
	pr.grenade(sl_from, Vector3.FORWARD, Custom.weapon("gl")); pr.update(1.0 / 30.0); var sl_node: MeshInstance3D = pr.rainbows[0].node; pr.clear(); var sl_cleared: bool = pr.rainbows.is_empty() and sl_node.is_queued_for_deletion()
	pr.stage = 1; pr.grenade(sl_from, Vector3.FORWARD, Custom.weapon("gl")); pr.update(1.0 / 30.0); var sl_no: bool = pr.list.size() == 1 and not (pr.list[0] as Dictionary).has("trail") and pr.rainbows.is_empty(); pr.clear(); pr.stage = Store.ST_TOY
	check("the bouncy ball flies with a rainbow behind it, as the moving picture shows: a band along where it has been from where it left the slingshot, its last %.2f s, pink down one edge and teal down the other, fading out behind; left to fade where it went once the ball is gone (all at once as the room is cleared); twinkles along it (%d a second); the ball leaving the pouch the size it was there and whole once it has flown %.1f m; the 40 mm grenade elsewhere has none" % [Proj.TRAIL_T, roundi(Proj.TWINKLES), Proj.GROW],
		sl_rb.get("kind", "") == "grenade" and sl_started and sl_pts == int(Proj.TRAIL_T * 30.0) + 2 and sl_rbv.size() == 18 * (sl_pts - 1) and absf(sl_far - sl_span) < 0.5 and sl_behind
		and sl_pink and sl_teal and sl_hi > 0.9 and sl_lo == 0.0 and absf(sl_small - 0.05 * Proj.BALL_FROM) < 1e-4 and absf(sl_whole - 0.05) < 1e-4
		and sl_tw >= 12 * int(Proj.TWINKLES / 30.0) and sl_lingers and sl_faded and sl_cleared and sl_no, [sl_started, sl_pts, sl_rbv.size(), sl_far, sl_span, sl_behind, sl_pink, sl_teal, sl_hi, sl_lo, sl_small, sl_whole, sl_tw, sl_lingers, sl_faded, sl_cleared, sl_no])
	pr.clear(); g.wstate.gl.mag = 1; g.cooldown = 0.0; pl.pitch = -0.25; pl.update(0.0, cam, 0.0); Snd.played.clear(); g.trigger = true; g.trigger_edge = true; g.update(1.0 / 30.0); g.trigger = false
	for i in 15: g.update(1.0 / 30.0)
	var sl_last := Snd.played.filter(func(nm7): return ["toy_ball_pop", "toy_draw"].has(nm7))
	g.reset(Toys.ORDER.duplicate()); var sl_reset := g.shot_by; g.cur = "pistol"; g.cooldown = 0.0; Snd.played.clear(); g.trigger = true; g.trigger_edge = true; g.update(1.0 / 30.0); g.trigger = false; g.cur = "gl"
	for i in 30: g.update(1.0 / 30.0)
	var sl_other := Snd.played.filter(func(nm7): return ["toy_ball_pop", "toy_draw"].has(nm7))
	check("no ball pops up after the last one is shot; a shot of another gun is not the slingshot's (it stays drawn, silent), and a fresh start has no shot behind it",
		sl_last.is_empty() and sl_other.is_empty() and g.shot_by == "pistol" and sl_reset == "", [sl_last, sl_other, g.shot_by, sl_reset])
	pr.clear()
	# ---- the bottle-rocket launcher (1.45.0): the moving picture's launcher, its shot (a fuse that burns down before the rocket goes), its rocket in flight with its fire and smoke, its peony ----
	var bt_m := Toys.build("rocket"); var bt_miss := []
	for nm in ["front", "rear", "glass", "gauge/case", "gauge/needle", "gauge/gauge_glass", "rhand", "rarm", "hammer", "trigger", "gear", "ring", "lever", "spring", "rocket/body", "rocket/fuse",
			"lhand/grip", "lhand/pinch", "sparks", "flint_core", "flint_s0", "flint_s1", "flint_s2", "ember", "motor", "muzzle", "mouth", "cone"]:
		if bt_m.get_node_or_null(nm) == null: bt_miss.push_back(nm)
	var bt_rk: Node3D = bt_m.get_node("rocket"); var bt_hand: Node3D = bt_m.get_node("lhand")
	check("the bottle-rocket launcher is the picture's: a clear bottle on an iron receiver (its neck into a galvanised muzzle), a gauge on top with its needle and glass, your right hand on the grip (its forearm apart), the hammer, trigger, flint wheel, toothed ring, lever and spring, a paper rocket loaded with its fuse, your left hand on the foregrip (and the one that pinches a rocket), the sparks and flashes of its shot; loaded and cocked as it comes",
		bt_miss.is_empty() and bt_rk.visible and bt_rk.position.is_equal_approx(BottleArt.ROCKET_AT) and is_zero_approx((bt_m.get_node("hammer") as Node3D).rotation.x)
		and (bt_hand.get_node("grip") as Node3D).visible and not (bt_hand.get_node("pinch") as Node3D).visible and not (bt_m.get_node("sparks") as Node3D).visible, bt_miss)
	var bt_pic: Dictionary = ToyKit.gun_shape("rocket"); var bt_cols := {}
	for bt_q: Array in bt_pic.parts: var bt_h: String = (bt_q[bt_q.size() - 1] as Color).to_html(false); bt_cols[bt_h] = int(bt_cols.get(bt_h, 0)) + 1
	check("its shelf picture is the launcher too, from the side: the red paper rocket with its yellow flames, red nose and white fuse in the clear bottle, the galvanised muzzle, copper pipes and the copper stock, the brass gauge; wider than it is tall",
		bt_cols.has("c4161c") and bt_cols.has("f4c430") and bt_cols.has("b01218") and bt_cols.has("d9cfb8") and bt_cols.has("d7f0ff") and bt_cols.has("8a8d90") and int(bt_cols.get("b8653c", 0)) >= 6 and bt_cols.has("c9a046")
		and (bt_pic.box as Rect2).size.x > (bt_pic.box as Rect2).size.y, bt_cols)
	var bt_at := func(s9: float) -> Dictionary: return BottleArt.pose(bt_m, -1.0, 0.0, 1.0, s9)
	var bt_p0: Dictionary = bt_at.call(0.05); var bt_p1: Dictionary = bt_at.call(0.15); var bt_p2: Dictionary = bt_at.call(BottleArt.FUSE + BottleArt.SLIDE * 0.6)
	var bt_p3: Dictionary = bt_at.call(BottleArt.LAUNCH + 0.02); var bt_p4: Dictionary = bt_at.call(3.0)
	check("its shot as the picture fires it: the hammer falls and the trigger is pulled, the flint wheel spins throwing sparks; the fuse burns down (%.2f s) with the needle creeping up; the motor catches, the bottle lights up and the rocket slides forward in it, the needle jumping; out of the muzzle at %.3f s in a burst of flame that lights the room; then the bottle empty, the needle fallen back, the hammer still down" % [BottleArt.FUSE, BottleArt.LAUNCH],
		is_equal_approx(bt_p0.hammer, BottleArt.HAMMER_DOWN) and bt_p0.trigger < -0.1 and bt_p0.spin > 0.1 and bt_p0.sparks > 0 and bt_p0.rocket and bt_p0.burn > 0.0 and bt_p0.burn < 0.3
		and bt_p1.burn > 0.5 and bt_p1.burn < 1.0 and bt_p1.needle > 0.18 and bt_p1.needle < 0.42 and bt_p1.rocket and (bt_p1.rocket_at as Vector3).is_equal_approx(BottleArt.ROCKET_AT)
		and bt_p2.rocket and (bt_p2.rocket_at as Vector3).z < BottleArt.ROCKET_AT.z - 0.02 and bt_p2.fire > 0.5 and bt_p2.needle > 0.42 and bt_p2.burn == 1.0
		and not bt_p3.rocket and bt_p3.launch and bt_p3.light > 1.0 and bt_p3.sparks > 0
		and not bt_p4.rocket and is_equal_approx(bt_p4.hammer, BottleArt.HAMMER_DOWN) and bt_p4.fire == 0.0 and bt_p4.sparks == 0 and bt_p4.light == 0.0 and absf(bt_p4.needle - 0.08) < 0.01,
		[bt_p0, bt_p1, bt_p2, bt_p3, bt_p4])
	bt_m.free()
	pr.clear(); fxn.clear(); g.reset(Toys.ORDER.duplicate()); g.cur = "rocket"; g.cooldown = 0.0; g.wstate.rocket.mag = 1; pl.reset(0.0, 56.0, 0.0); pl.pitch = 0.1; pl.update(0.0, cam, 0.0); Snd.played.clear()
	var bt_rockets := func() -> int: return pr.list.filter(func(q): return q.kind == "rocket").size()
	g.trigger = true; g.trigger_edge = true; g.update(1.0 / 60.0); g.trigger = false
	var bt_lit: float = g.fuse_t; var bt_heard: Array = Snd.played.filter(func(nm7): return ["toy_shot_rocket", "toy_flint"].has(nm7)); var bt_early: int = bt_rockets.call()
	g.start_reload(); var bt_no_reload: bool = g.reload_t == 0.0; g.melee_start(); var bt_no_jab: bool = not g.melee_on
	var bt_frames := 0
	while bt_rockets.call() == 0 and bt_frames < 60: g.update(1.0 / 60.0); bt_frames += 1
	var bt_r: Dictionary = pr.list[0] if not pr.list.is_empty() else {}; var bt_mi: MeshInstance3D = bt_r.get("m") as MeshInstance3D
	var bt_fly_ok: bool = bt_mi != null and bt_mi.mesh == BottleArt.flying_mesh() and bt_mi.material_override == BottleArt.mat(false) and absf(bt_mi.scale.x - BottleArt.FLY_SCALE) < 1e-4 and bt_r.has("tail")
	var bt_b0: Basis = bt_mi.basis.orthonormalized() if bt_mi != null else Basis(); var bt_pf0: int = fxn.puffs()
	for i in 6: pr.update(1.0 / 60.0)
	var bt_turned: float = (bt_mi.basis.orthonormalized().x - bt_b0.x).length() if is_instance_valid(bt_mi) and bt_mi.is_inside_tree() else 0.0
	var bt_trail := [fxn.puffs() - bt_pf0, fxn.trail_sparks(), fxn._tongues.size()]
	check("its shot in your hands: the hammer falls and the flint wheel strikes at once (heard), and the rocket goes only when the fuse has burnt down, %.3f s after (not reloaded or put to a jab meanwhile); in flight it is the picture's rocket, drawn bigger, turning about its length, smoke left behind it, sparks off it and its tongue of fire" % BottleArt.LAUNCH,
		bt_heard == ["toy_shot_rocket", "toy_flint"] and is_equal_approx(bt_lit, BottleArt.LAUNCH) and bt_early == 0 and bt_no_reload and bt_no_jab and absf(bt_frames / 60.0 - BottleArt.LAUNCH) <= 1.0 / 60.0 + 1e-4
		and g.fuse_t == 0.0 and bt_fly_ok and bt_turned > 0.3 and int(bt_trail[0]) >= 6 and int(bt_trail[1]) >= 12 and int(bt_trail[2]) >= 1, [bt_heard, bt_lit, bt_early, bt_no_reload, bt_no_jab, bt_frames, bt_fly_ok, bt_turned, bt_trail])
	pr.clear(); g.reset(Toys.ORDER.duplicate()); g.cur = "rocket"; g.cooldown = 0.0; g.wstate.rocket.mag = 1
	g.trigger = true; g.trigger_edge = true; g.update(1.0 / 60.0); g.trigger = false; g.update(1.0 / 60.0)
	var bt_held: int = bt_rockets.call(); g.switch_to("pistol"); var bt_away: int = bt_rockets.call()
	check("its fuse alight, put away for another gun: the rocket goes at once (a lit fuse does not wait)", bt_held == 0 and bt_away == 1 and g.fuse_t == 0.0, [bt_held, bt_away, g.fuse_t])
	pr.clear(); pr.stage = 1; pr.rocket(Vector3(0.0, 30.0, 56.0), Vector3.FORWARD, Custom.weapon("rocket"), null); var bt_out: Dictionary = pr.list[0]; fxn.clear(); pr.update(1.0 / 60.0)
	var bt_plain: bool = not bt_out.has("tail") and (bt_out.m as MeshInstance3D).mesh != BottleArt.flying_mesh() and fxn.puffs() == 0 and fxn.trail_sparks() == 0
	pr.clear(); pr.stage = Store.ST_TOY
	check("outside the toy room the guided rocket is as before (no bottle rocket, no peony smoke)", bt_plain)
	# its burst: a peony as wide as its blast, glitter, smoke and a light, all gone in about three seconds; its trail drawn and cleared
	fxn.clear(); var bt_pk0: int = fxn.peonies; var bt_l0: int = fxn._lights.size(); var bt_c := Vector3(0.0, 30.0, 56.0); fxn.peony(bt_c)
	var bt_n: int = fxn.stars(); var bt_pf: int = fxn.puffs(); var bt_l: Array = fxn._lights[fxn._lights.size() - 1] if fxn._lights.size() > bt_l0 else []
	for i in 21: fxn.update(1.0 / 60.0)
	var bt_e: float = (bt_l[0] as OmniLight3D).light_energy if not bt_l.is_empty() and is_instance_valid(bt_l[0]) else -1.0
	for i in 39: fxn.update(1.0 / 60.0)   # (1 s in all)
	var bt_near := INF; var bt_far := 0.0
	for bt_s: Array in fxn.live_stars(): var bt_d: float = Fx._star_at(bt_s, float(bt_s[0])).distance_to(bt_c); bt_near = minf(bt_near, bt_d); bt_far = maxf(bt_far, bt_d)
	var bt_mid := [fxn.stars(), fxn.glitter(), fxn._lights.size() - bt_l0, fxn.burst_shown() == [true, true]]
	for i in 150: fxn.update(1.0 / 60.0)   # (3.5 s)
	var bt_end := [fxn.stars(), fxn.glitter(), fxn.puffs(), fxn.burst_shown() != [false, false]]
	var bt_splash: float = Custom.weapon("rocket").splash
	check("where its rocket bursts in the toy room, a peony: a flash and a light (%.0f, out in %.1f s), %d stars flung out every way that slow to about the blast's reach (%.0f m) at a second, shedding glitter, smoke where it burst; all gone in 3.5 s" % [7.0, 0.7, Fx.PEONY_STARS, bt_splash],
		fxn.peonies == bt_pk0 + 1 and bt_n == Fx.PEONY_STARS and bt_pf == 8 and bt_l.size() == 4 and absf(bt_e - 3.5) < 0.4 and int(bt_mid[0]) == Fx.PEONY_STARS and int(bt_mid[1]) > 40 and int(bt_mid[2]) == 0 and bt_mid[3]
		and bt_near > bt_splash * 0.7 and bt_far < bt_splash * 1.4 and bt_end == [0, 0, 0, false], [bt_n, bt_pf, bt_l.size(), bt_e, bt_mid, bt_near, bt_far, bt_end])
	fxn.rocket_trail(bt_c, bt_c + Vector3(0.0, 0.0, -1.0), Vector3.FORWARD); var bt_tr := [fxn.puffs(), fxn._tongues.size(), fxn.trail_sparks()]
	fxn.update(1.0 / 60.0); var bt_drawn: bool = fxn._burst_mix.visible and fxn._burst_add.visible and fxn._tongues.is_empty()
	fxn.peony(bt_c); fxn.clear()
	check("a rocket's trail over a metre: a puff of smoke every %.2f m, its tongue of fire (drawn the frame it is made), two sparks to a puff; and all of it, and a peony, gone when the effects are cleared" % Fx.TRAIL_STEP,
		bt_tr == [ceili(1.0 / Fx.TRAIL_STEP), 1, 2 * ceili(1.0 / Fx.TRAIL_STEP)] and bt_drawn and fxn.stars() == 0 and fxn.glitter() == 0 and fxn.puffs() == 0 and fxn.trail_sparks() == 0 and fxn._tongues.is_empty()
		and not fxn._burst_mix.visible and not fxn._burst_add.visible and fxn.burst_shown() == [false, false], [bt_tr, bt_drawn])
	# drawn by the screen (FxLayer): written down once as they are let go, moved by the screen, nothing made for them each frame
	fxn.peony(bt_c); var bt_s0: Array = fxn._stars[0]; var bt_rw := []
	for x in 4: bt_rw.push_back(fxn._star_l.img.get_pixel(x, 0))
	var bt_rows: bool = (Vector3(bt_rw[0].r, bt_rw[0].g, bt_rw[0].b).is_equal_approx(bt_c) and is_equal_approx(bt_rw[0].a, float(bt_s0[0])) and Vector3(bt_rw[1].r, bt_rw[1].g, bt_rw[1].b).is_equal_approx(bt_s0[3])
		and is_equal_approx(bt_rw[1].a, float(bt_s0[1])) and Color(bt_rw[2].r, bt_rw[2].g, bt_rw[2].b).is_equal_approx(bt_s0[4]) and is_equal_approx(bt_rw[2].a, float(bt_s0[5])) and is_zero_approx(bt_rw[3].g))
	for i in 30: fxn.update(1.0 / 60.0)
	var bt_quads := [(fxn._star_l.nodes[0][0].mesh as ArrayMesh).surface_get_array_len(0), (fxn._star_l.nodes[0][1].mesh as ArrayMesh).surface_get_array_len(0), (fxn._puff_l.nodes[0][0].mesh as ArrayMesh).surface_get_array_len(0)]
	var bt_codes := true
	for bt_k in ["puff", "spark", "star", "fire"]:
		for bt_add in [false, true]: bt_codes = bt_codes and not FxLayer._shader(bt_k, bt_add).code.contains("$")
	check("drawn by the screen: a peony's stars (where it burst and when, how fast, how long, its colour and glitter), its smoke and the rockets' sparks are written down once, as they are let go, and the screen moves them; a frame on the game makes nothing for them. A block a peony: each star its streak, its head, %d specks of glitter and 4 last ones (and its white-hot middle); the smoke %d puffs at most (the oldest gives way)" % [Fx.GLITTER_N, Fx.PUFFS_MAX],
		bt_rows and fxn._bn == [0, 0] and not fxn._star_l.dirty and fxn._star_l.shown() == [true, true] and fxn._puff_l.shown() == [true, false]
		and bt_quads == [Fx.PEONY_STARS * (2 + Fx.GLITTER_N + 4) * 4, Fx.PEONY_STARS * 4, Fx.PUFF_BLOCK * 4] and fxn._puff_l.cap == Fx.PUFFS_MAX and bt_codes
		and ceili((Fx.STAR_LIFE.y - 0.1) / Fx.GLITTER_DT) <= Fx.GLITTER_N, [bt_rows, fxn._bn, fxn._star_l.shown(), fxn._puff_l.shown(), bt_quads, bt_codes])
	# (1.45.0) the toy room's start builds the flying bottle rocket and draws it a few frames as a speck (its look made ready then): the
	# first launch builds nothing (it took 6 ms there)
	fxn.clear(); M4Art._meshes.erase("bt_fly"); gm.begin(Store.ST_TOY)
	var wr_made: bool = M4Art._meshes.has("bt_fly") and fxn.warm_rocket != null and fxn.warm_rocket.mesh == BottleArt.flying_mesh() and fxn.warm_rocket.material_override == BottleArt.mat(false) and fxn.warm_rocket.visible and fxn.warm_rocket.scale.x < 0.01
	var wr_vis := []
	for i in Fx.WARM_FRAMES + 1: fxn.update(1.0 / 60.0); wr_vis.push_back(fxn.warm_rocket.visible)
	check("the toy room's start builds the flying bottle rocket (1.45.0: at the first launch it took 6 ms) and draws it as a speck for %d frames, so its look is made ready too; then it is hidden" % Fx.WARM_FRAMES,
		wr_made and wr_vis == [true, true, false, false], [wr_made, wr_vis])
	fxn.clear()
	# ---- the toy flamethrower (1.47.0): the photographs' toy (a gas can laid in a cradle, a lighter over its burner), its fire (balls of burning gas), its reload (the can changed where it lies) ----
	var tc_m := Toys.build("flame"); var tc_miss := []
	for tc_nm in ["front", "rear", "can/body", "strap0/band", "strap1/band", "lid", "wheel", "spring", "trigger", "rhand", "rarm", "lhand/point", "lhand/hold", "sparks", "pilot", "pilot_glow",
			"strike", "core", "tongue", "tongue2", "mouth"]:
		if tc_m.get_node_or_null(tc_nm) == null: tc_miss.push_back(tc_nm)
	check("the toy flamethrower is the photographs' toy: a red and blue gas can laid in a cradle on an iron rail under two hinged straps, its back in a cup against a spring, its valve into the brass fittings ahead of it, the burner, a chrome lighter on top (its lid, its wheel, its pilot flame on the wick), the grip and trigger, your right hand on it, your left out of sight; as it comes the can is in its place, the lid open, the pilot burning, no fire",
		tc_miss.is_empty() and (tc_m.get_node("can") as Node3D).position.is_equal_approx(TorchArt.CAN_AT) and is_equal_approx((tc_m.get_node("lid") as Node3D).rotation.x, TorchArt.LID_OPEN)
		and (tc_m.get_node("pilot") as Node3D).visible and not (tc_m.get_node("lhand") as Node3D).visible and not (tc_m.get_node("sparks") as Node3D).visible
		and not (tc_m.get_node("tongue") as Node3D).visible and not (tc_m.get_node("mouth") as Node3D).visible and Toys.NAMES.flame == "장난감 화염방사기" and Weapons.EXTRA.flame.name == "장난감 화염방사기", tc_miss)
	var tc_pic: Dictionary = ToyKit.gun_shape("flame"); var tc_cols := {}
	for tc_q: Array in tc_pic.parts: var tc_h: String = (tc_q[tc_q.size() - 1] as Color).to_html(false); tc_cols[tc_h] = int(tc_cols.get(tc_h, 0)) + 1
	check("its shelf picture is the toy too, from the side: the can red ahead and blue behind with its badge, the copper stock and pipe, the brass fittings and burner, the chrome lighter with its pilot flame, the olive grip; wider than it is tall",
		tc_cols.has("d0262b") and tc_cols.has("2a3c9c") and tc_cols.has("1d2a6b") and int(tc_cols.get("c27f60", 0)) >= 10 and tc_cols.has("bf9c68") and tc_cols.has("c5c8cb") and tc_cols.has("ffb347")
		and tc_cols.has("35382f") and (tc_pic.box as Rect2).size.x > (tc_pic.box as Rect2).size.y, tc_cols)
	var tc_at := func(tc_fa: float, tc_ma: float, tc_sa: float) -> Dictionary:
		var tc_ra: Dictionary = TorchArt.pose(tc_m, tc_fa, tc_ma, 120.0, tc_sa)
		for tc_na in ["core", "tongue", "tongue2", "mouth", "pilot", "sparks", "strike", "lhand"]: tc_ra["v_" + tc_na] = (tc_m.get_node(tc_na) as Node3D).visible
		tc_ra["spring"] = (tc_m.get_node("spring") as Node3D).scale.z
		return tc_ra
	tc_at.call(-1.0, 100.0, 9.0)
	var tc_f0: Dictionary = tc_at.call(-1.0, 100.0, 0.01); var tc_f1: Dictionary = tc_at.call(-1.0, 100.0, 0.2); var tc_heat := 0.0
	for i in 20:
		tc_at.call(-1.0, 99.0 - i, 0.0); tc_heat = tc_at.call(-1.0, 99.0 - i, 0.05).heat
	var tc_cool: float = tc_at.call(-1.0, 79.0, 2.05).heat; var tc_cold: float = tc_at.call(-1.0, 79.0, 9.0).heat; var tc_dry: Dictionary = tc_at.call(-1.0, 0.0, 0.01)
	check("its shot as the moving picture shows it: the trigger pulled and the gas out of the burner in a roar of fire (its blue root, two orange tongues, the mouth's flash) that lights the room; at 0.2 s the trigger back and that fire gone (it fires 20 times a second: held, it burns on); the pilot burning while the can has gas; the burner's mouth red-hot after a second of fire, cooling over about 4 s; the can empty: no fire, the pilot out",
		tc_f0.firing and is_equal_approx(tc_f0.trigger, -0.24) and tc_f0.v_core and tc_f0.v_tongue and tc_f0.v_tongue2 and tc_f0.v_mouth and tc_f0.light > 1.0 and tc_f0.pilot and tc_f0.v_pilot
		and not tc_f1.firing and tc_f1.trigger == 0.0 and not tc_f1.v_tongue and not tc_f1.v_mouth and tc_f1.light == 0.0 and tc_f1.pilot
		and tc_heat > 0.9 and tc_cool > 0.3 and tc_cool < 0.6 and tc_cold == 0.0 and not tc_dry.firing and not tc_dry.pilot and not tc_dry.v_pilot and not tc_dry.v_tongue,
		[tc_f0, tc_f1, tc_heat, tc_cool, tc_cold, tc_dry])
	# its reload: the can changed where it lies (it was a can screwed on at the front in one of the moving pictures: wrong, the user said)
	var tc_rl := {"lid_open_at_0": false, "lid_shut": 0.0, "pilot_lit_wrong": [], "straps_open": 9.0, "straps_shut_at_end": true, "away": 0.0, "fwd": 0.0, "home_off": 0.0,
		"spring": 1.0, "spring_end": 0.0, "hold": [], "sparks_early": 0, "sparks": 0, "flash": false, "spin_end": 0.0, "lid_end": 0.0, "pilot_end": false, "hand_seen": true}
	for i in 201:
		var tcf := i / 200.0; var tcr: Dictionary = tc_at.call(tcf, 30.0, 9.0 + tcf * TorchArt.RELOAD)
		if i == 0: tc_rl.lid_open_at_0 = is_equal_approx(tcr.lid, TorchArt.LID_OPEN) and tcr.pilot
		if tcf > TorchArt.R_LID.y + 0.005 and tcf < TorchArt.R_FLICK.x: tc_rl.lid_shut = maxf(tc_rl.lid_shut, absf(tcr.lid))
		if bool(tcr.pilot) != (tcf < TorchArt.R_LID.x + 0.035 or tcf >= TorchArt.R_STRIKE.y): (tc_rl.pilot_lit_wrong as Array).push_back(tcf)
		if tcf > TorchArt.R_LATCH[1] + TorchArt.R_SWING and tcf < TorchArt.R_SHUT[0] - 0.04: tc_rl.straps_open = minf(tc_rl.straps_open, minf(absf(tcr.straps[0]), absf(tcr.straps[1])) / absf(TorchArt.STRAP_OPEN))
		if (tcf < TorchArt.R_LATCH[0] or tcf >= TorchArt.R_SHUT[1]) and (absf(tcr.straps[0]) > 1e-4 or absf(tcr.straps[1]) > 1e-4): tc_rl.straps_shut_at_end = false
		tc_rl.away = maxf(tc_rl.away, (tcr.can_at as Vector3).distance_to(TorchArt.CAN_AT)); tc_rl.fwd = minf(tc_rl.fwd, (tcr.can_at as Vector3).z - TorchArt.CAN_Z)
		if tcf < TorchArt.R_BACK.x or tcf >= TorchArt.R_HOME.y: tc_rl.home_off = maxf(tc_rl.home_off, (tcr.can_at as Vector3).distance_to(TorchArt.CAN_AT))
		if tcf >= TorchArt.R_BACK.x and tcf < TorchArt.R_HOME.y: tc_rl.spring = minf(tc_rl.spring, tcr.spring)
		if tcf >= TorchArt.R_HOME.y: tc_rl.spring_end = maxf(tc_rl.spring_end, absf(tcr.spring - 1.0))
		if bool(tcr.hand) != (tcf >= TorchArt.R_GRAB and tcf < TorchArt.R_HOME.y): (tc_rl.hold as Array).push_back(tcf)
		if not tcr.v_lhand: tc_rl.hand_seen = false
		if tcf < TorchArt.R_STRIKE.x: tc_rl.sparks_early += int(tcr.sparks)
		else: tc_rl.sparks = maxi(tc_rl.sparks, int(tcr.sparks))
		if tcf >= TorchArt.R_STRIKE.x and tcf < TorchArt.R_STRIKE.x + 0.02 and tcr.v_strike: tc_rl.flash = true
		if i == 200: tc_rl.spin_end = tcr.spin; tc_rl.lid_end = tcr.lid; tc_rl.pilot_end = tcr.pilot
	var tc_same: bool = TorchArt.can_xf(0.44).is_equal_approx(TorchArt.can_xf(0.55))
	check("its reload as the moving pictures show it, the can changed where it lies (never screwed on at the front): your left hand shuts the lighter's lid (the pilot goes out under it), flips each strap's latch and the straps swing open; takes the can, pushes it back against the spring off the valve, lifts its front out of the cradle and takes it away; the next comes back the same way into the same place, its back in the cup, the spring pushing it home onto the valve; each strap pressed shut, the lid flicked open, the wheel struck (sparks, a flash) and the pilot lit again",
		tc_rl.lid_open_at_0 and tc_rl.lid_shut < 0.01 and (tc_rl.pilot_lit_wrong as Array).is_empty() and tc_rl.straps_open > 0.99 and tc_rl.straps_shut_at_end and tc_rl.away > 0.25 and tc_rl.fwd > -1e-4
		and tc_rl.home_off < 1e-5 and tc_same and tc_rl.spring < 0.5 and tc_rl.spring_end < 1e-5 and (tc_rl.hold as Array).is_empty() and tc_rl.hand_seen and tc_rl.sparks_early == 0 and tc_rl.sparks > 20 and tc_rl.flash
		and is_equal_approx(tc_rl.spin_end, 1.0) and is_equal_approx(tc_rl.lid_end, TorchArt.LID_OPEN) and tc_rl.pilot_end, tc_rl)
	var tc_up := []
	for tcf: float in [TorchArt.R_LID.x, TorchArt.R_LID.y, TorchArt.R_LATCH[0], TorchArt.R_LATCH[1], TorchArt.R_GRAB - 0.01, TorchArt.R_SHUT[0], TorchArt.R_SHUT[1], TorchArt.R_FLICK.x, TorchArt.R_FLICK.y,
			TorchArt.R_STRIKE.x, TorchArt.R_STRIKE.y]:
		var tc_hd: Array = TorchArt.left_hand(tcf); var tc_xf: Transform3D = tc_hd[1]
		if tc_hd[0] or (tc_xf * TorchArt.ARM_END).y > tc_xf.origin.y - 0.25: tc_up.push_back([tcf, (tc_xf * TorchArt.ARM_END).y - tc_xf.origin.y])
	check("your left hand reaches each thing it does from your elbow low on the left: its forearm comes up into sight from the bottom (not down from above, nor a big sleeve before your eyes)", tc_up.is_empty(), tc_up)
	var tc_snd: Array = Toys.RELOAD_SND.flame; var tc_names: Array = tc_snd.map(func(tc_q8): return tc_q8[1]); var tc_files := true
	for tc_n8 in tc_names: tc_files = tc_files and ResourceLoader.exists("res://sounds/%s.wav" % tc_n8)
	check("its reload heard as it is seen: the lid clicked shut as it shuts, each latch as it is flipped and pressed, the can out as it is lifted and in as it goes home, the lid flicked open, the wheel struck, the pilot lit as the strike ends; each sound made from its recipe",
		tc_names == ["toy_zippo_close", "toy_latch", "toy_latch", "toy_can_out", "toy_can_in", "toy_latch", "toy_latch", "toy_zippo_open", "toy_zippo_strike", "toy_torch_light"] and tc_files
		and float(tc_snd[0][0]) >= TorchArt.R_LID.x and float(tc_snd[0][0]) <= TorchArt.R_LID.y and is_equal_approx(float(tc_snd[1][0]), TorchArt.R_LATCH[0]) and is_equal_approx(float(tc_snd[2][0]), TorchArt.R_LATCH[1])
		and float(tc_snd[3][0]) >= TorchArt.R_LIFT.x and float(tc_snd[3][0]) <= TorchArt.R_LIFT.y and float(tc_snd[4][0]) >= TorchArt.R_HOME.x and float(tc_snd[4][0]) <= TorchArt.R_HOME.y
		and is_equal_approx(float(tc_snd[5][0]), TorchArt.R_SHUT[0]) and is_equal_approx(float(tc_snd[6][0]), TorchArt.R_SHUT[1]) and float(tc_snd[7][0]) >= TorchArt.R_FLICK.x and float(tc_snd[7][0]) <= TorchArt.R_FLICK.y
		and is_equal_approx(float(tc_snd[8][0]), TorchArt.R_STRIKE.x) and is_equal_approx(float(tc_snd[9][0]), TorchArt.R_STRIKE.y) and is_equal_approx(TorchArt.RELOAD, float(Weapons.EXTRA.flame.reload)), tc_names)
	tc_m.free()
	# in your hands: a reload heard in its steps, the can full after; its fire up against a wall; its smoke
	gm.begin(Store.ST_TOY); pl.reset(0.0, 56.0, 0.0); pl.update(0.0, cam, 0.0); g.reset(Toys.ORDER.duplicate()); g.cur = "flame"; g.cooldown = 0.0; g.wstate.flame.mag = 0; Snd.played.clear(); g.start_reload()
	for i in roundi(float(Weapons.EXTRA.flame.reload) * 30.0) + 4: g.update(1.0 / 30.0)
	var tc_heard := Snd.played.filter(func(tc_n8): return tc_names.has(tc_n8))
	check("in your hands its reload is heard in those steps, in their order, and the can is full after it", tc_heard == tc_names and int(g.wstate.flame.mag) == int(Custom.weapon("flame").mag), [tc_heard, g.wstate.flame.mag])
	fxn.clear(); pl.reset(0.0, 64.0, PI); pl.update(0.0, cam, 0.0); var tw_o := cam.global_position; var tw_wall: float = Phys.rh_t if Phys.raycast_static(tw_o, -cam.global_basis.z, 15.0) else 99.0
	g.reset(Toys.ORDER.duplicate()); g.cur = "flame"; g.cooldown = 0.0; seed(5301); var tw_s0: int = g.shots; var tw_m0: int = int(g.wstate.flame.mag)
	g.trigger = true; g.trigger_edge = true; g.update(1.0 / 60.0)
	var tw_l: Array = fxn.torch_last; var tw_ok: bool = tw_l.size() == 7; var tw_dir: Vector3 = (tw_l[5] as Vector3) if tw_ok else Vector3.FORWARD
	var tw_want: float = ((Phys.rh_t if Phys.raycast_static(tw_o, tw_dir, 15.0) else 15.0) - ((tw_l[0] as Vector3) - tw_o).dot(tw_dir)) if tw_ok else 0.0
	var tw_reach: float = float(tw_l[3]) if tw_ok else 0.0; var tw_w: float = float(tw_l[4]) if tw_ok else 99.0; var tw_sent: float = float(tw_l[6]) if tw_ok else 0.0
	var tw_p0: int = fxn.puffs(); var tw_e0: int = fxn.trail_sparks()
	for i in 11: g.update(1.0 / 60.0)
	g.trigger = false
	var tw_n: int = tw_m0 - int(g.wstate.flame.mag); var tw_even := 0
	for tw_i in range(tw_s0 + 2, tw_s0 + tw_n + 1):
		if tw_i % 2 == 0: tw_even += 1
	check("fired at the wall 6 m off its fire burns out at the wall (not through it), less wide than the %.1f m it opens to in the open (under 60%% of it); every other shot leaves a little dark smoke where it burns out, an ember flying up out of it" % Fx.TORCH_W.y,
		tw_wall > 5.0 and tw_wall < 7.0 and tw_ok and tw_want < 6.5 and absf(tw_sent - maxf(0.5, tw_want)) < 1e-3 and tw_reach > tw_want * 0.88 and tw_reach < tw_want * 1.08 and tw_w < Fx.TORCH_W.y * 0.6 and tw_n >= 3 and tw_even >= 1
		and fxn.puffs() - tw_p0 == tw_even and fxn.trail_sparks() - tw_e0 == tw_even, [tw_wall, tw_sent, tw_want, tw_reach, tw_w, tw_n, tw_even, fxn.puffs() - tw_p0, fxn.trail_sparks() - tw_e0])
	# and down the open room, level, with nothing standing in its 15 m: each ball goes the whole way
	fxn.clear(); pl.reset(0.0, 56.0, 0.0); pl.pitch = 0.0; pl.update(0.0, cam, 0.0); var tq_o := cam.global_position
	g.reset(Toys.ORDER.duplicate()); g.cur = "flame"; g.cooldown = 0.0; seed(5302); g.trigger = true; g.trigger_edge = true; g.update(1.0 / 60.0); g.trigger = false
	var tq_l: Array = fxn.torch_last; var tq_ok: bool = tq_l.size() == 7; var tq_dir: Vector3 = (tq_l[5] as Vector3) if tq_ok else Vector3.FORWARD
	var tq_open: bool = tq_ok and not Phys.raycast_static(tq_o, tq_dir, 15.0); var tq_want: float = (15.0 - ((tq_l[0] as Vector3) - tq_o).dot(tq_dir)) if tq_ok else 0.0
	var tq_sent: float = float(tq_l[6]) if tq_ok else 0.0; var tq_reach: float = float(tq_l[3]) if tq_ok else 0.0
	check("fired level down the open toy room (nothing standing in 15 m of its way) each ball is sent its whole 15 m from your eye, %.2f m from the burner, and burns out about there" % tq_want,
		tq_open and absf(tq_sent - tq_want) < 1e-3 and tq_want > 14.0 and tq_reach > tq_want * 0.88 and tq_reach < tq_want * 1.08, [tq_open, tq_sent, tq_want, tq_reach])
	var tw_life: float = (Fx.TORCH_LIFE.x + Fx.TORCH_LIFE.y) / 2.0; var tw_ws := []
	for tw_j in 11: tw_ws.push_back(Fx.torch_w(Fx.TORCH_W.x, 4.0, tw_life, tw_life * tw_j / 10.0))
	var tw_grows := true
	for tw_j in 10: tw_grows = tw_grows and float(tw_ws[tw_j + 1]) > float(tw_ws[tw_j])
	var tw_code: String = FxLayer._shader("fire", false).code; var tw_img: Image = Fx._fire_tex().get_image(); var tw_px := Fx.FIRE_PX; var tw_c: int = Fx.FIRE_PX >> 1
	var tw_tex: bool = tw_img.get_width() == tw_px * (1 + Fx.FIRE_KINDS) and tw_img.get_height() == tw_px and tw_img.get_pixel(tw_c, tw_c).a > 0.5 and tw_img.get_pixel(0, 0).a < 0.05
	for tw_k in Fx.FIRE_KINDS: tw_tex = tw_tex and tw_img.get_pixel(tw_px * (tw_k + 1) + tw_c, tw_c).a > 0.5 and tw_img.get_pixel(tw_px * (tw_k + 1) + 1, 1).a < 0.05
	check("each ball of fire swells from a narrow jet out of the burner (%.2f m at first) to a billow where it burns out, slowly at first (under a fifth of the way a tenth of its life in), as the screen draws it too; drawn from pictures of its own: a soft glow and %d balls of burning gas" % [Fx.TORCH_W.x, Fx.FIRE_KINDS],
		tw_grows and is_equal_approx(float(tw_ws[0]), Fx.TORCH_W.x) and is_equal_approx(float(tw_ws[10]), 4.0) and float(tw_ws[1]) < 0.2 * 4.0 and float(tw_ws[5]) > 0.4 * 4.0 and float(tw_ws[5]) < 0.9 * 4.0
		and tw_code.contains("(0.8 * gone + 0.2 * gone * gone)") and tw_code.contains("pow(k, 1.5)") and tw_tex, [tw_ws, tw_tex])
	fxn.clear(); g.reset(Toys.ORDER.duplicate()); pl.reset(0.0, 56.0, 0.0); pl.update(0.0, cam, 0.0)
	gm.begin(1); Snd.played.clear(); g.reset(["pistol", "rifle"]); g.cur = "rifle"; g.cooldown = 0.0; pl.reset(0, 6, 0); pl.pitch = 1.2; pl.update(0.0, cam, 0.0); g.trigger = true; simt.call(0.2); g.trigger = false
	check("outside the toy room the guns sound as before", not g.toy and Snd.played.has("shot_rifle") and not Snd.played.has("toy_shot_rifle"))
	Snd.keep_log = false
	# ---------------- the tactical map ----------------
	var tm := TacMap.new(); tm.game = gm; tm.cam = cam; tm.f_mono = SystemFont.new(); tm.f_bold = SystemFont.new()
	var map_of := func(st: int) -> MapRec:
		var rc := MapRec.new(); tm.setup(st); tm.draw(rc, Vector2(600, 600)); return rc
	var shown_of := func() -> int:
		return en.list.filter(func(e): return e.alive and not e.ridden and not (e.type == "mine" and (e.bs == "hidden" or e.bs == ""))).size()
	var map_bad := []
	for st9 in [1, 6, 5, 2, 3, 7, 8, 4, 14, 15, 9, 10]:
		gm.begin(st9); var rc9: MapRec = map_of.call(st9)
		var where9: String = {3: "출입문", 8: "출입문", 4: "에어록", 14: "시작하는 곳", 15: "시작하는 곳", 10: "시작하는 곳"}.get(st9, "내리는 곳")
		if rc9.dots() != shown_of.call() or not rc9.texts.has("N ↑") or not rc9.texts.has(where9): map_bad.push_back("%d: %d dots / %d, %s" % [st9, rc9.dots(), shown_of.call(), str(rc9.texts.slice(0, 4))])
	check("the tactical map opens on all twelve stages there are to fight alone: a mark for every enemy, north, the scale and the drop point (4-2 and 4-3 start by their door)", map_bad.is_empty(), map_bad)
	gm.begin(9); var nm_rc: MapRec = map_of.call(9); var nm_bad := []
	var nm_h := {"책장": ToyRoom.SHELF_Y, "옷장": ToyRoom.WARD_Y, "책상": ToyRoom.DESK_Y, "2층침대": ToyRoom.BUNK_Y}
	for nm: Array in ToyRoom.NAMES:
		var nm_on := Phys.colliders.any(func(b: Phys.Box) -> bool: return float(nm[1]) > b.minx and float(nm[1]) < b.maxx and float(nm[2]) > b.minz and float(nm[2]) < b.maxz and b.maxy >= float(nm_h.get(nm[0], 99.0)) - 0.01)
		if not nm_rc.texts.has(nm[0]) or not nm_on: nm_bad.push_back(nm)
	var nm_p := {}
	for nm: Array in ToyRoom.NAMES: nm_p[nm[0]] = Vector2(nm[1], nm[2])
	check("5: the map names the furniture as the owner drew it: 책장 and 옷장 along the top (north), 책상 on the left, 2층침대 on the right, each over its piece; no other stage has them",
		nm_bad.is_empty() and nm_p.size() == 4 and nm_p["책장"].x < nm_p["옷장"].x and nm_p["책상"].x < nm_p["2층침대"].x and maxf(nm_p["책장"].y, nm_p["옷장"].y) < minf(nm_p["책상"].y, nm_p["2층침대"].y)
		and not (map_of.call(1) as MapRec).texts.has("책장"), nm_bad)
	gm.begin(1); var m_before: int = (map_of.call(1) as MapRec).dots(); var m_one = en.list.filter(func(e): return e.alive and not e.boss)[0]
	en.damage(m_one, 5000, m_one.pos, Vector3(0, 0, -1), false)
	check("an enemy shot dead is gone from the map", (map_of.call(1) as MapRec).dots() == m_before - 1, [m_before, (map_of.call(1) as MapRec).dots()])
	gm.begin(14); tm.setup(14); var m_px := Vector2(300, 300); var m_w := tm.to_world(Vector2(600, 600), m_px)
	var m_k := 600.0 / (2.0 * (tm.H + TacMap.PAD)); var m_back := Vector2((m_w.x - tm.CX + tm.H + TacMap.PAD) * m_k, (m_w.y - tm.CZ + tm.H + TacMap.PAD) * m_k)
	check("a point on the map leads back to the ground it shows (the ship's map is centred on the whole ship)", m_back.distance_to(m_px) < 1e-3 and absf(m_w.x - float(Ship.MAP.cx)) < 1e-3 and absf(m_w.y - float(Ship.MAP.cz)) < 1e-3, m_w)
	# the one ship on every stage-4 map (1.37.0, the owner's): the same frame for its three parts, from the airlock to the main hall's
	# far wall; its rooms named, the part's own picked out; its doors marked across their openings, shut ones bold, open ones faint
	var m_frames := []; var m_doors := {}; var m_names := {}; var m_41: MapRec = null
	for st9: int in [4, 14, 15]:
		gm.begin(st9); var rc9: MapRec = map_of.call(st9); m_frames.push_back([tm.to_world(Vector2(600, 600), Vector2(0, 0)), tm.to_world(Vector2(600, 600), Vector2(600, 600))])
		if st9 == 4: m_41 = rc9
		var shut9 := rc9.lines.filter(func(l): return (l[2] as Color).is_equal_approx(TacMap.DOOR_SHUT)).size(); var open9 := rc9.lines.filter(func(l): return (l[2] as Color).is_equal_approx(TacMap.DOOR_OPEN)).size()
		m_doors[st9] = [shut9, open9]; m_names[st9] = ["복도", "운전실", "통로", "메인홀"].all(func(t): return rc9.texts.has(t))
	var m_box := Rect2(m_frames[0][0], m_frames[0][1] - m_frames[0][0]); tm.setup(4); var m_leg41: Array = tm.legend(true)
	check("stage 4's map is the one ship in all three parts: the same frame (from the airlock to the main hall's far wall, all of it in), its rooms named (복도, 운전실, 통로, 메인홀), its doors marked: all three shut in 4-1 and 4-2, the hall's shut and the control room's two open in 4-3; 4-1's legend has the barricades, not crates",
		m_frames[1] == m_frames[0] and m_frames[2] == m_frames[0] and m_box.has_point(Vector2(-47.1, 30.1)) and m_box.has_point(Vector2(113.6, -194.1)) and m_names.values().all(func(v): return v)
		and m_doors[4] == [3, 0] and m_doors[14] == [3, 0] and m_doors[15] == [1, 2] and m_41.texts.has("에어록")
		and m_leg41.any(func(it): return str(it[1]).begins_with("바리케이드")) and not m_leg41.any(func(it): return str(it[1]) == "나무 상자") and m_leg41.any(func(it): return str(it[1]) == "닫힌 문"),
		[m_frames, m_doors, m_names])
	gm.begin(3); var m_lab: MapRec = map_of.call(3); var m_cage_tags := m_lab.texts.filter(func(t: String): return t.contains(" ") and t.split(" ")[0].is_valid_int())
	check("the lab's map: every cage numbered with its animal, and the seconds until it opens", m_cage_tags.size() == 10 and m_lab.texts.has("10초") and m_lab.texts.has("%d초" % ceili(Lab.FIRST + Lab.STEP * 9)), m_cage_tags)
	gm.begin(8); var m_seq: MapRec = map_of.call(8)
	check("3-2's map: the cages that wait for the one before them say so", m_seq.texts.filter(func(t: String): return t == "앞 우리를 비우면").size() == 9 and m_seq.texts.has("5초"))
	gm.begin(7); var m_t0: MapRec = map_of.call(7); w.safari.hp = 5000.0; var m_t1: MapRec = map_of.call(7); w.safari.standing = false; var m_t2: MapRec = map_of.call(7); w.safari.standing = true; w.safari.hp = 10000.0
	check("3-1's map: the watchtower and how much it has left, and when it is down", m_t0.texts.has("감시탑 100%") and m_t1.texts.has("감시탑 50%") and m_t2.texts.has("감시탑 무너짐"))
	gm.begin(7); w.safari.collapse()
	check("3-1: the fallen watchtower leaves the grid round it only, and it is the grid a whole new one would be", not w.safari.standing and w.safari.cols.is_empty() and nav_as_whole.call(pl.pos.x, pl.pos.z))
	gm.begin(15); var m_s0: MapRec = map_of.call(15)
	Phys.update_flow(Ship.HALL_C.x, Ship.HALL_C.y + 9.0); var m_way: Vector2 = Phys.flow_dir(48.5, -103.5); var m_wd: int = Phys.nav_dist[(Phys.nav_i(-103.5) + 1) * (Phys.nav_n + 2) + Phys.nav_i(48.5) + 1]
	check("stage 4-3: the robots' way leads from the hall's walkway down the pit's steps to you at its bottom (the steps block no cell of the walking grid; the reactor does)",
		m_way != Vector2.ZERO and m_wd >= 34 and Phys.nav_blocked[Phys.nav_i(Ship.HALL_C.y) * Phys.nav_n + Phys.nav_i(Ship.HALL_C.x)] == 1 and Phys.nav_blocked[Phys.nav_i(-122.025) * Phys.nav_n + Phys.nav_i(Ship.HALL_C.x)] == 0, [m_way, m_wd])
	check("the ship's map: the hall's pit drawn from the start, its landings and its floor marked with their depths (3, 6, 9 and 12 m)", m_s0.texts.has("-3m") and m_s0.texts.has("-6m") and m_s0.texts.has("-9m") and m_s0.texts.has("-12m"), m_s0.texts.filter(func(t: String): return t.ends_with("m")))
	tm.setup(4); var m_l4: Array = tm.legend(true).map(func(it): return it[1]); tm.setup(5); var m_l5: Array = tm.legend(false).map(func(it): return it[1]); tm.setup(9); var m_l9: Array = tm.legend(true).map(func(it): return it[1])
	check("the legend: each stage's kinds, 1-2's drop point in its fixed corner (the bottom right: no longer one to pick), who is after you while you play; the toy room has no boss",
		m_l4.has("스파이더 마인 (움직일 때만)") and m_l4.has("흰 테두리 · 나를 쫓는 중") and m_l4.has("에어록 · 시작하는 곳") and m_l5.has("헬기에서 내리는 곳 · 오른쪽 아래 구석") and not m_l5.any(func(t): return str(t).contains("눌러")) and not m_l5.has("흰 테두리 · 나를 쫓는 중")
		and m_l9.has("플라스틱 군인") and m_l9.has("조립 블록 피규어") and not m_l9.has("보스"), [m_l4.size(), m_l5.size(), m_l9])
	# ---------------- the cutscenes: played through or skipped, they end the same ----------------
	var ct := Cut.new(); add_child(ct); ct.cam = cam; ct.player = pl; ct.game = gm; ct.world = w; ct.enemies = en; ct.fx = fxn
	var c_done := [0]; var c_end := func() -> void: c_done[0] += 1
	var c_run := func(sec: float) -> void:
		for i in roundi(sec * 30.0):
			if not ct.active(): break
			ct.update(1.0 / 30.0); fxn.update(1.0 / 30.0)
			if w.ship != null: w.ship.anim_door(1.0 / 30.0)
	# in by helicopter: down the rope, on the ground at the drop point looking the way you will face
	gm.begin(1); Snd.keep_log = true; Snd.played.clear(); c_done[0] = 0; ct.start_intro(1, c_end); var c_rope := false
	for i in 230:
		ct.update(1.0 / 30.0)
		if ct.rope.visible: c_rope = true
		if not ct.active(): break
	var c_st: Dictionary = w.start
	check("in by helicopter: down the rope beside it, then on the ground where the stage starts (7.2 s)", c_done[0] == 1 and not ct.active() and c_rope and Snd.played.has("land") and Snd.played.has("rotor")
		and Vector2(cam.global_position.x - c_st.x, cam.global_position.z - c_st.z).length() < 0.01 and absf(cam.global_position.y - Player.EYE) < 0.01 and not ct.heli.visible, [c_done[0], c_rope, cam.global_position])
	gm.begin(1); c_done[0] = 0; ct.start_intro(1, c_end); c_run.call(1.0); ct.skip()
	check("skipped, the helicopter is gone and play starts the same", c_done[0] == 1 and not ct.active() and not ct.heli.visible and not ct.rope.visible and ct.fade_to == 0.0)
	pl.reset(5, 30, 0.7); c_done[0] = 0; ct.start_outro(c_end); var c_climb := false
	for i in 270:
		ct.update(1.0 / 30.0)
		if ct.fig.visible and ct.fig.position.y > 1.0: c_climb = true
		if not ct.active(): break
	check("out by helicopter: up the rope ladder, then black (8.6 s)", c_done[0] == 1 and c_climb and ct.fade_to == 1.0 and not ct.fig.visible)
	# the lab: the monkey slams his button and the boards light up; the clock itself starts with play
	gm.begin(3); var L3: Lab = w.lab
	var c_dark: bool = not L3.pressed and not L3.clock and str(L3.cages[0].shown) == "- -"
	c_done[0] = 0; Snd.played.clear(); ct.start_intro(3, c_end); var c_press_t := -1.0
	for i in 330:
		ct.update(1.0 / 30.0)
		if L3.pressed and c_press_t < 0.0: c_press_t = float(ct.C.t)
		if not ct.active(): break
	check("the lab's opening: dark boards, the monkey's button at 4.1 s, the boards count, and the cages' clock waits for play", c_dark and c_done[0] == 1 and absf(c_press_t - 4.13) < 0.05 and L3.clock and L3.t == 0.0
		and Snd.played.has("press") and Snd.played.has("siren") and str(L3.cages[0].shown) == "10", [c_dark, c_press_t, L3.t, L3.cages[0].shown])
	gm.begin(3); L3 = w.lab; c_done[0] = 0; ct.start_intro(3, c_end); c_run.call(1.0); ct.skip()
	L3.update(1.0)
	check("skipped before the button: it is pressed for you, and the first cage still opens 10 s into play", c_done[0] == 1 and L3.pressed and absf(L3.t - 1.0) < 1e-6 and not L3.cages[0].open and float(L3.cages[0].open_at) == 10.0)
	c_done[0] = 0; ct.start_outro(c_end); c_run.call(8.0)
	check("out of the lab: the alarm stops, the sealed door rolls up, black", c_done[0] == 1 and not L3.alarm and L3.door_open == 1.0 and ct.fade_to == 1.0)
	# the ship: the airlock's inner door rolls up, you step out, it shuts behind you
	gm.begin(4); var S4: Ship = w.ship; c_done[0] = 0; ct.start_intro(4, c_end); var c_up := 0.0
	for i in 200:
		ct.update(1.0 / 30.0); S4.anim_door(1.0 / 30.0); c_up = maxf(c_up, S4.door_open)
		if not ct.active(): break
	var c_shut0: bool = S4.closing and S4.door_open > 0.9
	for i in 45: S4.anim_door(1.0 / 30.0)
	check("the ship's opening: the airlock door rolls up, then shuts behind you", c_done[0] == 1 and c_up == 1.0 and c_shut0 and S4.door_open == 0.0 and S4.air_door.position.y == 2.25, [c_up, S4.door_open])
	gm.begin(4); S4 = w.ship; c_done[0] = 0; ct.start_intro(4, c_end); c_run.call(0.5); ct.skip()
	for i in 45: S4.anim_door(1.0 / 30.0)
	check("skipped, the airlock ends shut just the same", c_done[0] == 1 and not S4.closing and S4.door_open == 0.0)
	# 4-1 cleared (the owner's wish, 1.27.0): its end door, the control room's, slides open and the gold bee comes out to the doorway; then black
	for c_skip41 in [false, true]:
		if c_skip41: gm.begin(4); S4 = w.ship
		var c_D: Dictionary = S4.doors[0]; var c_n0: int = en.list.size(); Snd.played.clear(); c_done[0] = 0; ct.start_outro(c_end); var c_k41 := ct.kind()
		var c_bee = en.list[en.list.size() - 1] if en.list.size() > c_n0 else null; var c_open_mid := -1.0; var c_bee_mid := Vector3.ZERO
		if c_skip41: c_run.call(0.5); ct.skip()
		else: c_run.call(2.0); c_open_mid = c_D.open; c_bee_mid = c_bee.pos if c_bee != null else Vector3.ZERO; c_run.call(6.5)
		var c_face := 9.0
		if c_bee != null: c_face = absf(angle_difference(float(c_bee.yaw), atan2(cam.global_position.x - c_bee.pos.x, cam.global_position.z - c_bee.pos.z)))
		check("4-1's ending: down the corridor the control room's door at its end slides open, the gold bee comes out to the doorway and turns its eyes on you; then black, the airlock left shut (%s)" % ("skipped" if c_skip41 else "watched"),
			c_k41 == "beedoor" and c_bee != null and c_bee.type == "gdrone" and c_bee.scale == 1.25 and c_bee.no_pay and not c_bee.bar.visible and c_done[0] == 1 and not ct.active()
			and is_equal_approx(float(c_D.open), 1.0) and c_D.mode == "open" and absf(c_bee.pos.x - (float(c_D.x) + 2.8)) < 0.05 and absf(c_bee.pos.z - (c_D.z0 + c_D.z1) / 2.0) < 0.5 and c_face < 0.05
			and ct.fade_to == 1.0 and S4.door_open == 0.0 and (c_skip41 or (c_open_mid > 0.3 and c_open_mid < 1.0 and c_bee_mid.x > float(c_D.x) + 4.0 and Snd.played.has("clank") and Snd.played.has("alarm"))),
			[c_k41, c_open_mid, c_bee_mid, c_bee.pos if c_bee != null else null, c_face, c_D.mode])
	# 4-2 cleared (the owner's, 1.37.0): in the control room the door in its left wall slides open onto the way to the main hall; then black
	for c_skip42 in [false, true]:
		gm.begin(14); S4 = w.ship; var c_LD: Dictionary = S4.doors[2]; Snd.played.clear(); c_done[0] = 0; ct.start_outro(c_end); var c_k42 := ct.kind(); var c_lmid := -1.0; var c_cam42 := Vector3.ZERO; var c_look42 := Vector3.ZERO
		if c_skip42: c_run.call(0.5); ct.skip()
		else:
			c_run.call(1.6); c_lmid = float(c_LD.open); c_run.call(3.0); c_cam42 = cam.global_position; c_look42 = -cam.global_transform.basis.z; c_run.call(3.5)
		var c_lm := Ship.door_mid(c_LD)
		check("4-2's ending: in the control room the door in its left wall, by the one you came in at, slides open on the passage to the main hall's door, the view drawn up to it; then black, the door open for good, the airlock left shut (%s)" % ("skipped" if c_skip42 else "watched"),
			c_k42 == "leftdoor" and c_LD.get("left", false) and c_done[0] == 1 and not ct.active() and is_equal_approx(float(c_LD.open), 1.0) and c_LD.mode == "open" and c_LD.col == null
			and (c_LD.a as Node3D).position.x < c_lm.x - 2.4 and (c_LD.b as Node3D).position.x > c_lm.x + 2.4 and ct.fade_to == 1.0 and S4.door_open == 0.0 and S4.doors[1].mode == "shut"
			and Phys.line_of_sight(Vector3(c_lm.x, 1.6, c_lm.y + 5.0), Vector3(c_lm.x, 1.6, c_lm.y - 12.0))
			and (c_skip42 or (c_lmid > 0.3 and c_lmid < 1.0 and Snd.played.has("clank") and Ship.room_at(c_cam42.x, c_cam42.z) == Ship.ROOMS[0] and c_look42.z < -0.8)),
			[c_k42, c_lmid, c_LD.open, c_LD.mode, c_cam42, c_look42])
	# a sealed door: a look at the bee, its name, then you are inside and it locks
	for c_skip in [false, true]:
		gm.begin(14); S4 = w.ship; var D4: Dictionary = S4.doors[0]; var bee = S4.drone(D4)
		S4.on_cut = func(D: Dictionary, e: Enemies.Foe, done: Callable) -> void: ct.start_boss_intro(D, e, done)
		bee.bar.visible = true   # (as if it had been hit before: its health bar showing)
		S4.enter(D4); var c_mid: String = D4.mode; var c_kind := ct.kind(); var c_bar_hid: bool = not bee.bar.visible
		if c_skip: c_run.call(0.4); ct.skip()
		else: c_run.call(2.0)
		check("the bridge door: a second and a half looking at the queen bee, then locked in with her (%s)" % ("skipped" if c_skip else "watched"),
			c_kind == "boss" and c_mid == "cut" and D4.mode == "locked" and not bee.sealed and absf(pl.pos.x - (D4.x + D4.inward * 2.4)) < 1e-4 and not ct.active(), [c_kind, c_mid, D4.mode, pl.pos])
		check("the bee's health bar is out of the picture while it is shown, and back as it was once that is over (%s)" % ("skipped" if c_skip else "watched"), c_bar_hid and bee.bar.visible)
	S4.on_cut = Callable(); Snd.keep_log = false
	# 4-2 starts in the corridor, 4-3 in the passage beyond the control room's left door: their opening comes down to your eyes from behind
	# you (4-3's through that door, open), the airlock left shut; out of 4-3 through the airlock
	for c_part in [14, 15]:
		gm.begin(c_part); S4 = w.ship; c_done[0] = 0; ct.start_intro(c_part, c_end); var c_k := ct.kind(); var c_back := 0.0
		for i in 200:
			ct.update(1.0 / 30.0); S4.anim_door(1.0 / 30.0); c_back = maxf(c_back, cam.global_position.distance_to(Vector3(w.start.x, Player.EYE, w.start.z)))
			if not ct.active(): break
		check("%s's opening: down to your eyes from behind you, its door ahead; the airlock stays shut" % Store.STAGE_TAG[c_part],
			c_k == "shipdoor" and c_done[0] == 1 and c_back > 10.0 and S4.door_open == 0.0 and cam.global_position.distance_to(Vector3(w.start.x, Player.EYE, w.start.z)) < 0.3, [c_k, c_back, cam.global_position])
	c_done[0] = 0; ct.start_outro(c_end); c_run.call(7.5)
	check("out of 4-3 too through the airlock, and it shuts", c_done[0] == 1 and S4.door_open == 0.0 and ct.fade_to == 1.0)
	# 6-A and 6-B alone open with a look over the place, its cuts dipped in black, down to your eyes at the end; skipped, the same
	var c_ov := Control.new(); c_ov.size = Vector2(1280, 720); add_child(c_ov); ct.build_overlay(c_ov, ThemeDB.fallback_font, ThemeDB.fallback_font)   # (the screen's part: the fade, the name)
	gm.begin(4); var c_ov41: Array = []; ct.start_outro(func() -> void: pass)
	for i in 120:
		ct.update(1.0 / 30.0)
		if ct.card.visible and c_ov41.is_empty(): c_ov41 = [ct.card.text, ct.card.get_theme_color("font_color"), float(ct.C.t), ct.cap_title.visible]
	ct.skip()
	check("4-1's ending: once the queen bee is in the doorway her name (여왕벌드론) stands big in gold in the bottom right (the clear's line gives way to it)",
		c_ov41.size() == 4 and c_ov41[0] == "여왕벌드론" and (c_ov41[1] as Color).is_equal_approx(Color("ffd23a")) and float(c_ov41[2]) > 3.0 and float(c_ov41[2]) < 3.6 and not c_ov41[3], c_ov41)
	var c_alt0: String = str(Store.settings.get("altarMode", "solo")); Store.settings.altarMode = "solo"
	for c_s6 in [Store.ST_ROAD, Store.ST_ALTAR]:
		gm.begin(c_s6); c_done[0] = 0
		var c_shots: Array = ct.road_shots() if c_s6 == Store.ST_ROAD else ct.caldera_shots()
		var c_eye := pl.pos + Vector3(0, pl.eye, 0); var c_fw := Vector3(-sin(pl.yaw), 0, -cos(pl.yaw)); var c_dur := 0.0
		for c_q: Dictionary in c_shots: c_dur += float(c_q.dur)
		ct.start_tour(c_s6, c_shots, c_end); var c_k6 := ct.kind(); var c_seen := {}; var c_far := 0.0; var c_dips := 0; var c_in := 0; var c_boss := INF; var c_tt := 0.0
		for i in 450:
			var c_a0: float = ct.fade.color.a
			ct.update(1.0 / 30.0); ct.tick_fade(1.0 / 30.0)
			if not ct.active(): break
			c_tt = float(ct.C.t); c_seen[int(ct.C.i)] = true; var c_p := cam.global_position; c_far = maxf(c_far, c_p.distance_to(c_eye))
			if ct.fade.color.a > c_a0 + 0.3: c_dips += 1
			if Phys.collide_at(c_p.x, c_p.y - 0.25, c_p.z, 0.2, 0.5) != null: c_in += 1
			if gm.boss != null: c_boss = minf(c_boss, c_p.distance_to(gm.boss.pos))
		var c_fwd := -cam.global_transform.basis.z
		check("%s opens with a look over the place: %d shots, %.1f s, a dip into black at each cut, the camera never inside a wall; down to your eyes where you stand at the end, looking the way you face%s" % [Store.STAGE_TAG[c_s6], c_shots.size(), c_dur, " (the Inquisitor seen close on the north gallery)" if c_s6 == Store.ST_ALTAR else ""],
			c_k6 == "tour" and c_done[0] == 1 and not ct.active() and c_seen.size() == c_shots.size() and c_dips == c_shots.size() - 1 and c_in == 0 and c_far > 60.0 and absf(c_tt + 1.0 / 30.0 - c_dur) < 0.05
			and cam.global_position.distance_to(c_eye) < 0.01 and c_fwd.dot(c_fw) > 0.99 and ct.fade_to == 0.0 and (c_s6 != Store.ST_ALTAR or c_boss < 15.0), [c_k6, c_seen.keys(), c_dips, c_in, c_far, c_boss, cam.global_position, c_eye])
		gm.begin(c_s6); c_done[0] = 0; ct.start_tour(c_s6, ct.road_shots() if c_s6 == Store.ST_ROAD else ct.caldera_shots(), c_end); c_run.call(1.0); ct.skip()
		check("%s's look over the place skipped: play starts the same" % Store.STAGE_TAG[c_s6], c_done[0] == 1 and not ct.active() and ct.fade_to == 0.0)
	Store.settings.altarMode = c_alt0
	# a lord waking: a short look at him, his name big, then play again (watched or skipped)
	for c_skip in [false, true]:
		gm.begin(Store.ST_ALTAR); var c_iq: Enemies.Foe = gm.boss; var c_at := c_iq.pos + Vector3(0, 1.3, 0); c_done[0] = 0
		ct.start_card("심연의 고문관", Hellfolk.CARD_COL, c_at, c_iq.pos + Vector3(6.0, 3.0, 8.0), c_end); var c_ck := ct.kind(); var c_look := 1.0; var c_n := 0
		var c_name: bool = ct.card.visible and ct.card.text == "심연의 고문관" and ct.card.get_theme_color("font_color") == Hellfolk.CARD_COL and not ct.cap_title.visible
		for i in 120:
			if c_skip and i == 12: ct.skip()
			ct.update(1.0 / 30.0)
			if not ct.active(): break
			c_n += 1; c_look = minf(c_look, (-cam.global_transform.basis.z).dot((c_at - cam.global_position).normalized()))
		check("a lord's name as he wakes (6-A's Karnok and Baal, 6-B's Inquisitor): big in his colour over %s s looking at him, the fight holding still, then play again (%s)" % [Codex.num(Cut.CARD_T), "skipped" if c_skip else "watched"],
			c_ck == "card" and c_name and c_done[0] == 1 and not ct.active() and not ct.card.visible and not ct.overlay.visible and c_look > 0.999 and (c_n == 12 if c_skip else absf((c_n + 1) / 30.0 - Cut.CARD_T) < 0.05), [c_ck, c_name, c_done[0], c_look, c_n])
	c_ov.queue_free(); ct.overlay = null; ct.fade = null; ct.card = null; ct.cap = null; ct.cap_title = null; ct.cap_sub = null; ct.skip_lbl = null   # (back as the other checks have it)
	# ---------------- the save code by mail ----------------
	var ms := Store.save0(); ms.cleared = [1, 6]; ms.money = 119000; var mcode := SaveCode.encode(ms)
	var mt := SaveCode.mail_text(ms, mcode, "2026-11-16 09:30"); var mlines: PackedStringArray = str(mt.body).split("\r\n")
	check("the mail: the code, when it was saved, the stages cleared and the bag, as the browser game writes it",
		mt.subject == "야르 07 저장 코드 · 2026-11-16 09:30" and mlines[0] == "야르 07 저장 코드" and mlines[2] == mcode and mlines[4] == "저장한 때: 2026-11-16 09:30" and mlines[5] == "깬 스테이지: 1, 1-1"
		and mlines[6] == "가방: 119,000원" and mlines[8].begins_with("게임 메인 메뉴의 '불러오기'"), mlines)
	var ml := SaveCode.mail_links(" someone@example.com ", mt.subject, mt.body); var mn := SaveCode.mail_links("not an address", mt.subject, mt.body)
	check("the mail app and Gmail links: to the address when it is one, the code in the body",
		str(ml.mailto).begins_with("mailto:someone@example.com?subject=") and str(ml.mailto).contains(mcode) and str(ml.gmail).begins_with("https://mail.google.com/mail/?view=cm&fs=1&to=someone%40example.com&su=")
		and str(mn.mailto).begins_with("mailto:?subject=") and not str(mn.gmail).contains("&to=") and str(mn.gmail).contains("&body="), [ml.mailto.left(60), mn.gmail.left(70)])
	# ---------------- the codex ----------------
	var cx_all := Codex.foes(); var cx_by := {}
	for e in cx_all: cx_by[e.name] = e
	var cx_fields := cx_all.all(func(e): return e.has("st") and e.has("hp") and e.has("speed") and e.has("arms") and e.has("dmg") and e.has("trait") and e.has("skill"))
	check("the enemy book: every enemy of the stages, 58 cards (the browser game's eight stages' 35 and 4-2's drone bees since 1.29.0, then stage 5's toys, 6-1's elves, 6-A's and 6-B's demons), each with health, speed, arms, damage, traits and skills", cx_all.size() == 58 and cx_fields, cx_all.size())
	var cx_of := func(tag: String) -> Array: return cx_all.filter(func(e): return (e.st as Array).has(tag))
	var cx_one6 := func(tag: String, nm: String) -> Dictionary:
		for e in cx_of.call(tag):
			if e.name == nm: return e
		return {}
	var cx_n := [cx_of.call("5").size(), cx_of.call("6-1").size(), cx_of.call("6-A").size(), cx_of.call("6-B").size()]
	var cx_qb: Dictionary = cx_one6.call("4-2", "여왕벌드론"); var cx_mb: Dictionary = cx_one6.call("4-2", "수컷벌 드론"); var cx_d42: Dictionary = cx_one6.call("4-2", "드론 A")
	check("the enemy book's 4-2 (1.29.0): the queen bee with her spear and hive and her three ways (the charge's 220, three drone bees, the honey's 10% a second and 30%), her drone bees with their 35-a-shot arrows, the little drones of her escort",
		int(cx_qb.get("boss", 0)) == 2 and str(cx_qb.get("arms", "")) == "창 · 벌집" and str(cx_qb.get("dmg", "")).contains("220") and str(cx_qb.get("skill", "")).contains("3마리") and str(cx_qb.get("skill", "")).contains("초당 10%")
		and str(cx_qb.get("skill", "")).contains("30%") and str(cx_mb.get("dmg", "")).begins_with("화살 35") and str(cx_mb.get("arms", "")) == "장궁" and str(cx_mb.get("hp", "")) == "300" and not cx_d42.is_empty(),
		[cx_qb.get("skill", ""), cx_mb.get("dmg", "")])
	var cx_ka: Dictionary = cx_one6.call("6-A", Fiends.KINDS.karnok.name); var cx_ba: Dictionary = cx_one6.call("6-A", Fiends.KINDS.baal.name); var cx_iq: Dictionary = cx_one6.call("6-B", "심연의 고문관")
	var cx_ag: Dictionary = cx_one6.call("6-A", "악마 경비병"); var cx_bg: Dictionary = cx_one6.call("6-B", "악마 경비병")
	check("the stages the browser game has not got have theirs: stage 5's four toys, 6-1's four elves and the Archmage, 6-A's five demons with Karnok (the middle boss) and Baal (the boss), 6-B's five demons and the Inquisitor; each card from its own table, the bosses' pay what they pay",
		cx_n == [4, 5, 7, 6] and str(cx_by["플라스틱 군인"].hp) == "110" and int(cx_by["액션 피규어"].pay) == int(ToyFoes.TOYS.figure.money) and str(cx_by["태엽·RC 유닛"].dmg).contains("스파크 최대 25")
		and str(cx_by["엘프 저격수"].dmg) == "화살 70" and str(cx_by["엘프 바람검사"].dmg) == "베기 40 (2.3 m)" and int(cx_by["대마법사"].boss) == 1 and int(cx_by["대마법사"].pay) * Store.PAY == Game.boss_pay(Game.BOSS[10])
		and int(cx_ka.get("boss", 0)) == 2 and int(cx_ba.get("boss", 0)) == 1 and str(cx_ba.get("hp", "")) == "22,000 + 화염 방어막 3,000" and str(cx_ka.get("hp", "")) == "8,000 + 흑요석 보호막 2,000"
		and str(cx_ag.get("hp", "")) == "420" and str(cx_bg.get("hp", "")) == "300" and int(cx_bg.get("pay", 0)) == 1600 and str(cx_bg.get("dmg", "")).contains("화상 (초당 8)")
		and int(cx_iq.get("boss", 0)) == 1 and int(cx_iq.get("pay", 0)) * Store.PAY == Game.boss_pay(Game.BOSS[16]) and str(cx_one6.call("6-B", "사슬 감시자").get("trait", "")).contains("75%만"),
		[cx_n, cx_ka.get("hp"), cx_ba.get("hp"), cx_bg.get("dmg")])
	check("6-A's demons are the party's foes: a kill gives the whole party shards (30, the beast 250, an imp 10), not you money; the book says so",
		cx_of.call("6-A").all(func(e): return not e.has("pay") and str(e.get("reward", "")).begins_with("마력 파편 +")) and str(cx_one6.call("6-A", "용암 거수").reward) == "마력 파편 +250 (파티 모두)"
		and str(cx_one6.call("6-A", "흑요석 임프").reward) == "마력 파편 +10 (파티 모두)" and str(cx_ka.reward).contains("파편 +400") and Codex.INFO_FOE.contains("마력 파편"), cx_of.call("6-A").map(func(e): return e.get("reward", "")))
	var cxu := Ui.new(); add_child(cxu); cxu._build_codex(); var cx_dev0: bool = Store.settings.dev; Store.settings.dev = true
	cxu.cx_tab = "enemy"; cxu.cx_st = "6-A"; cxu.render_codex()
	var cx_texts: Array = cxu.cx_list.find_children("*", "Label", true, false).map(func(l): return (l as Label).text)
	var cx_chips: Array = cxu.cx_list.find_children("*", "Button", true, false).map(func(b): return (b as Button).text)
	Store.settings.dev = cx_dev0; cxu.queue_free()
	check("the book's screen: a chip for each new stage (5, 6-1, 6-A, 6-B); 6-A's seven cards each with what a kill gives the party, none in money",
		["스테이지 5", "스테이지 6-1", "스테이지 6-A", "스테이지 6-B"].all(func(t): return cx_chips.has(t)) and cx_texts.filter(func(t): return t == "처치 보상").size() == 7 and cx_texts.has("마력 파편 +250 (파티 모두)")
		and not cx_texts.any(func(t): return str(t).ends_with("원")), [cx_chips.size(), cx_texts.filter(func(t): return t == "처치 보상").size()])
	check("its numbers come from the game's tables, as the browser game writes them",
		str(cx_by["조직 두목"].dmg).begins_with("한 발 14 ·") and str(cx_by["코뿔소"].dmg).begins_with("떨어질 때 50 +") and str(cx_by["코끼리"].dmg).begins_with("엄니 36 · 돌진 43 +")
		and str(cx_by["기린"].trait).begins_with("머리를 맞히면 데미지 10배") and int(cx_by["거대 로랜드고릴라"].pay) == 50000 and str(cx_by["응애"].hp) == "27,000 (거대 로봇 70% · 비행접시 30%)"
		and str(cx_by["CCTV 포탑"].dmg) == "한 발 4 · 1발씩, 1~1.6초마다", [cx_by["조직 두목"].dmg, cx_by["코끼리"].dmg, cx_by["CCTV 포탑"].dmg])
	var cx_g := Codex.guns(); var cx_rk: Dictionary = cx_g[Weapons.ORDER.find("rocket")]; var cx_rkw := Custom.weapon("rocket")
	var cx_dps := Codex.n(float(cx_rkw.dmg) / (float(cx_rkw.rate) + float(cx_rkw.reload)))
	check("the gun book: a one-round magazine counts its reload in the DPS, and every gun shows DPS with the reload too", cx_g.size() == 9 and str(cx_rk.rows[2][1]) == cx_dps + " · 재장전 포함 " + cx_dps
		and str(cx_g[0].rows[2][1]).contains(" · 재장전 포함 ") and cx_g[8].name == "근접 공격", [cx_rk.rows[2][1], cx_dps])
	var cx_keep: Dictionary = Store.save; var cx_dev: bool = Store.settings.dev; Store.settings.dev = false; Store.save = Store.save0()
	var cx_fresh := Codex.ready() and cx_all.all(func(e): return Codex.seen(e.st)) and Codex.seen(["3", "3-2"]) and Codex.seen(["6-B"])
	var cxm := Ui.new(); cxm.f_title = load("res://fonts/blackhansans_BlackHanSans-Regular.ttf"); cxm.f_body = load("res://fonts/ibmplexsanskr_IBMPlexSansKR-Regular.ttf")
	cxm.f_bold = load("res://fonts/ibmplexsanskr_IBMPlexSansKR-SemiBold.ttf"); cxm.f_mono = load("res://fonts/ibmplexmono_IBMPlexMono-SemiBold.ttf"); cxm.on_settings = func() -> void: pass
	add_child(cxm); cxm._build_menu(); cxm.refresh_menu(); var cx_btn: Button = cxm.rail_btns[4]; var cx_btn_ok := not cx_btn.disabled and str(cx_btn.get_meta("label")) == "도감"
	cxm.queue_free()
	var cxu2 := Ui.new(); add_child(cxu2); cxu2._build_codex(); cxu2.cx_tab = "enemy"; cxu2.cx_st = "all"; cxu2.render_codex()
	var cx_locked := 0
	for lb2 in cxu2.cx_list.find_children("*", "Label", true, false):
		if str(lb2.text) == "???" or str(lb2.text).ends_with("깨면 열립니다"): cx_locked += 1
	var cx_tabs: Array = cxu2.cx_list.find_children("*", "Button", true, false).map(func(b2): return str(b2.text)).filter(func(t2): return t2.begins_with("적 도감"))
	cxu2.queue_free()
	Store.save = cx_keep; Store.settings.dev = cx_dev
	check("the book and every card in it are open from the start (1.37.0, the owner's): with nothing cleared and not in developer mode, the menu's button reads '도감' and opens it, and no enemy's card is hidden ('???')",
		cx_fresh and cx_btn_ok and cx_locked == 0 and cx_tabs.size() == 1 and str(cx_tabs[0]) == "적 도감 %d/%d" % [cx_all.size(), cx_all.size()], [cx_fresh, cx_btn_ok, cx_locked, cx_tabs])
	# ---------------- the fight's screen and its effects ----------------
	var hud_m := {"game": gm, "player": pl, "enemies": en, "loot": lt, "guns": g, "state": "playing", "time": 0.0}
	var hud9 := Hud.new(); hud9.m = hud_m; gm.begin(1); pl.reset(0, 6, 0.0)
	hud9.hurt(30.0, Vector3(10, 0, 6)); var h_arc: float = hud9.arcs[0][0]; var h_t := hud9.hurt_t
	for i in 40: hud9.update(1.0 / 30.0)
	check("a hit: the red edge (0.2 + 1.2 % of the damage, at most 0.6 s) and an arc towards where it came from, gone after 1.2 s", absf(h_t - 0.56) < 1e-6 and h_arc == 1.2 and hud9.arcs[0][0] == 0.0, [h_t, h_arc])
	var h_none := hud9.aims(gm).size()
	for e in en.list.duplicate():
		if en.list.size() > 10 and not e.boss: en.vanish(e); gm.kills += 1
	var h_three := hud9.aims(gm).size(); gm.begin(4); for e in en.list.duplicate():
		if en.list.size() > 10: en.vanish(e); gm.kills += 1
	var h_corr := hud9.aims(gm).size(); gm.begin(15); for e in en.list.duplicate():
		if en.list.size() > 10: en.vanish(e); gm.kills += 1
	var h_hall := hud9.aims(gm).size()
	check("arrows: none while many are left, the nearest three once ten or fewer are (4-1's last robots too, to be found: it is cleared with them all); never in 4-2 or 4-3", h_none == 0 and h_three == 3 and h_corr == 3 and h_hall == 0, [h_none, h_three, h_corr, h_hall])
	gm.begin(2); Snd.keep_log = true; Snd.played.clear(); gm.infected = true; gm.infect_t = 5.0
	for i in 60: hud9.update(1.0 / 30.0)
	var h_beats := Snd.played.filter(func(n): return n == "heart").size(); gm.infected = false; Snd.keep_log = false
	check("infected: a heartbeat (about every 1.05 s with 5 s to go)", h_beats == 2, h_beats)
	gm.begin(1); var h_thug = en.list.filter(func(e): return not e.boss)[0]; h_thug.lod = 0.0
	en.damage(h_thug, 10.0, h_thug.pos + Vector3(0, 1.3, 0), Vector3(0, 0, -1), false); var h_f: float = h_thug.flash_t
	en.update(0.02, 0.0); var h_on: String = h_thug.glow
	for i in 6: en.update(0.02, 0.0)
	check("a man hit glows orange for 0.08 s", h_f == 0.08 and h_on == "flash" and h_thug.glow == "" and (h_thug.g.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).material_overlay == null, [h_f, h_on, h_thug.glow])
	fxn.clear(); for i in 60: fxn.update(1.0 / 30.0)
	var h_n0: int = fxn._debris.size() + fxn.live(); fxn.chunks(Vector3(0, 1, 0), 9, 0.28, "wood"); fxn.sparks(Vector3(0, 1, 0), 4, [1.0, 0.8, 0.5], 2.5)
	var h_n1: int = fxn._debris.size() + fxn.live(); var h_low := 9.0
	for i in 150:
		fxn.update(1.0 / 30.0)
		for d in fxn._debris: h_low = minf(h_low, (d[0] as Node3D).position.y)
	check("splinters and sparks fly, bounce off the ground, and are gone (debris in 4 s at most)", h_n1 == h_n0 + 13 and fxn._debris.size() + fxn.live() == 0 and h_low > -0.01, [h_n0, h_n1, h_low])
	fxn.clear(); fxn.explode(Vector3(0, 2, 0), true); var h_ex := [fxn._glow.p.size(), fxn._smoke.p.size(), fxn._boom.visible]
	fxn.update(1.0 / 30.0); var h_drawn := [fxn._glow.shown, fxn._smoke.shown]
	var h_once: bool = fxn._glow._whole and fxn._smoke._whole and fxn._glow.mesh.get_surface_count() == 1 and fxn._glow.mesh.surface_get_array_len(0) == 900 * 4 and fxn._smoke.mesh.surface_get_array_len(0) == 260 * 4
	for i in 3: fxn.update(1.0 / 30.0)
	h_once = h_once and fxn._glow.mesh.get_surface_count() == 1 and fxn._glow.mesh.surface_get_array_len(0) == 900 * 4 and fxn._glow._lit == fxn._glow.shown
	check("the specks' pools make their surface once, at its full size, and only send their corners and colours again each frame (drawn the same, pixel for pixel, on both renderers)", h_once)
	for i in 3000: fxn.sparks(Vector3.ZERO, 1, [1.0, 1.0, 1.0], 1.0)
	for i in 400: fxn.puff(Vector3.ZERO, 1, 0.5, 0.3)
	var h_full := [fxn._glow.p.size(), fxn._smoke.p.size()]
	for i in 70: fxn.decal(Vector3(0, 1, 5), Vector3(0, 0, -1))
	var h_hole: Transform3D = fxn.hole_xf[0]
	for i in 20: fxn.update(1.0 / 30.0)
	check("a blast as the browser game's: 70 sparks and 14 balls of fire, 16 puffs of smoke, a light that dies in 0.35 s; the pools hold 900 and 260 specks at most",
		h_ex == [84, 16, true] and h_drawn == [84, 16] and h_full == [900, 260] and not fxn._boom.visible, [h_ex, h_drawn, h_full, fxn._boom.visible])
	check("bullet holes: the newest 64 stay, each lying flat on the wall it struck", fxn.hole_xf.size() == 64 and fxn._holes.get_surface_count() == 1 and h_hole.basis.z.normalized().dot(Vector3(0, 0, -1)) > 0.99 and h_hole.origin.distance_to(Vector3(0, 1, 4.98)) < 0.001,
		[fxn.hole_xf.size(), h_hole.basis.z.normalized(), h_hole.origin])
	g.shots = 40; g.hits = 12; gm.begin(1); gm.update(0.02)
	check("a new stage counts its shots and hits from nothing (the result's accuracy is that stage's alone)", g.shots == 0 and g.hits == 0 and gm.stats.shots == 0 and gm.stats.hits == 0, [g.shots, g.hits, gm.stats.shots])
	gm.begin(1); var h_old: MultiMesh = w.crate_mm; var h_cr: Dictionary = w.crates[0]; var h_cr2: Dictionary = w.crates[1]
	w.damage_crate(h_cr, 9999.0, Vector3(h_cr.x, 0.6, h_cr.z)); w.damage_crate(h_cr2, 9999.0, Vector3(h_cr2.x, 0.6, h_cr2.z))
	var h_waits: bool = w.crate_mm == h_old and w.crate_mmi.multimesh == h_old   # two broken in one frame: drawn again once, at the frame's end
	await get_tree().process_frame
	var h_gone := func(c: Dictionary) -> bool: return (w.crate_xf[c.idx] as Transform3D).basis.get_scale().length() < 0.001   # (what the new MultiMesh is made from: the checks' renderer keeps no instances)
	check("broken crates leave the picture: the crates are drawn from a new MultiMesh with those at no size (on the web one changed in place kept showing it), made once at the end of the frame however many broke",
		h_cr.dead and h_cr2.dead and h_waits and w.crate_mm != h_old and w.crate_mmi.multimesh == w.crate_mm and h_gone.call(h_cr) and h_gone.call(h_cr2) and not h_gone.call(w.crates[2])
		and w.crate_mm.instance_count == w.crate_xf.size() and not w._crate_dirty,
		[h_cr.dead, h_waits, w.crate_mm != h_old, h_gone.call(h_cr), h_gone.call(h_cr2), w._crate_dirty])
	var v_ok := true
	for v_st: int in [2, 14]:   # every crate knows its own place among those drawn (the village's ghosts outside are not drawn; 4-1 has no crates, 4-2 the ship's)
		gm.begin(v_st)
		for v_c in w.crates:
			if not v_c.has("node") and ((w.crate_xf[v_c.idx] as Transform3D).origin - Vector3(v_c.x, v_c.y + 0.6, v_c.z)).length() > 0.001: v_ok = false
	check("each crate's place in the picture is its own, in the village too (where the ghost crates outside are counted but not drawn)", v_ok and w.crates.size() > 0)
	gm.begin(3); var f_tile: ImageTexture = Lab.tiles_tex(); gm.begin(3); var f_kept: bool = Lab.tiles_tex() == f_tile and Lab._tx.size() > 5
	gm.begin(2); var f_v: bool = Gfx._tex_cache.has("dirt") and Lab._tx.is_empty() and Gfx._tex_cache.keys().filter(func(k: String): return k.begins_with("side:")).is_empty()
	gm.begin(1); var f_sides: Array = Gfx._tex_cache.keys().filter(func(k: String): return k.begins_with("side:"))
	var f_side0: ImageTexture = Gfx._tex_cache[f_sides[0]] if not f_sides.is_empty() else null; gm.begin(1)
	var f_same: bool = f_side0 != null and Gfx._tex_cache.get(f_sides[0]) == f_side0 and Gfx._tex_cache.has("asphalt") and Gfx._tex_cache.has("crate")
	check("a place keeps the textures it paints while it is played again (the containers' sides too), and lets them go once a stage of another kind is built",
		f_kept and f_v and f_same and f_sides.size() >= 4 and Lab._tx.is_empty() and Ship._tx.is_empty() and Safari._tx.is_empty() and not Gfx._tex_cache.has("dirt")
		and World.stage_kind(4) == "ship" and World.stage_kind(7) == "safari" and World.stage_kind(8) == "lab" and World.stage_kind(5) == "docks" and World.stage_kind(9) == "toy",
		[f_kept, f_v, f_same, f_sides.size(), Lab._tx.size(), Ship._tx.size(), Safari._tx.size()])
	gm.begin(1)
	# ---- E: the browser game's picture ----
	var e_fit := func(x: float) -> float: return (x * (x + 0.0245786) - 0.000090537) / (x * (0.983729 * x + 0.432951) + 0.238081)
	check("Godot's ACES draws three.js's curve: exposure e/0.6/1.8 and a white (14.26) at which Godot's divide-by-white is 1",
		absf(Gfx.exposure(1.15) * 1.8 - 1.15 / 0.6) < 1e-9 and absf(e_fit.call(Gfx.TONE_WHITE * 1.8) - 1.0) < 1e-3, e_fit.call(Gfx.TONE_WHITE * 1.8))
	var e_ramp := []; var e_ok := true
	for q: Array in [[0.035, 41.1], [0.2, 145.4], [0.5, 204.2], [1.0, 230.4]]:
		var dv := Gfx.display(Vector3(q[0], q[0], q[0]), 1.15).x * 255.0; e_ramp.push_back(snappedf(dv, 0.1)); e_ok = e_ok and absf(dv - float(q[1])) < 0.6
	check("the display curve gives the browser game's grey ramp (0.035, 0.2, 0.5, 1.0 -> 41, 145, 204, 230 of 255)", e_ok, e_ramp)
	var e_f := Vector3(0.026, 0.033, 0.052); var e_l := Gfx.scene_for(e_f, 1.15); var e_back := Gfx.display(e_l, 1.15)
	check("the fog: the scene colour mixed in by the fog layer tone maps back to the browser game's fog colour (it mixed fog in after tone mapping)",
		e_back.distance_to(e_f) < 1e-5 and w.fog_mat.get_shader_parameter("density") == 0.016, [e_back, w.fog_mat.get_shader_parameter("density")])
	var e_al := Gfx.albedo_of(Vector3(0.01, 0.2, 0.8)); var e_dec := func(v: float) -> float: return v * (v * (v * 0.305306011 + 0.682171111) + 0.012522878)
	check("colours sent to a shader come back through the compatibility renderer's sRGB decode as asked",
		absf(e_dec.call(e_al.x) - 0.01) < 1e-6 and absf(e_dec.call(e_al.y) - 0.2) < 1e-6 and absf(e_dec.call(e_al.z) - 0.8) < 1e-6)
	check("the exposures are the browser game's (3-1 0.82, lab 1.08, night lab 1.02, ship 1.12, others 1.15)",
		World.STAGE_STYLE[7].exposure == 0.82 and World.STAGE_STYLE[3].exposure == 1.08 and World.STAGE_STYLE[8].exposure == 1.02 and World.STAGE_STYLE[4].exposure == 1.12 and not World.STAGE_STYLE[1].has("exposure"))
	var e_worst := 0.0
	for d in [6.0, 10.0, 15.2, 20.0, 24.0]:
		var nd := pow(d / World.LAMP_RANGE, 4.0); var godot := World.LAMP_K * pow(maxf(1.0 - nd, 0.0), 2.0) * pow(d, -World.LAMP_ATTEN)
		e_worst = maxf(e_worst, absf(godot - pow(1.0 - d / 30.0, 2.0)))
	check("a lamp falls off as three.js's point light (1 - d/30)^2 within 0.035 from 6 to 24 m", e_worst < 0.035, snappedf(e_worst, 0.0001))
	check("the moon lights in the main pass (a shadowed light gets a pass of its own, tone mapped alone); its shadow comes from the shadow picture; moon and lamps gloss as three.js's (1.0 directional, 0.5 point)",
		not w.moon.shadow_enabled and w.shadow_layer.visible and w.moon_shadow.render_target_update_mode == SubViewport.UPDATE_ALWAYS and absf(w.moon.light_specular - 1.0) < 1e-6 and absf((w.lights[0] as OmniLight3D).light_specular - 0.5) < 1e-6,
		[w.moon.shadow_enabled, w.shadow_layer.visible, w.moon_shadow.render_target_update_mode, w.moon.light_specular])
	w.moon_shadow.place(10.3, -5.7, [-30, 50, -20]); var e_tx := MoonShadow.BOX / w.moon_shadow.size.x; var e_cp := w.moon_shadow.cam.global_position
	check("the shadow box as the browser game's: 80 m across, near 1, far 160, on the player and snapped to its texels",
		w.moon_shadow.cam.size == 80.0 and w.moon_shadow.cam.near == 1.0 and w.moon_shadow.cam.far == 160.0 and e_cp.distance_to(Vector3(roundf(10.3 / e_tx) * e_tx - 30, 50, roundf(-5.7 / e_tx) * e_tx - 20)) < 1e-4, e_cp)
	var e_cast := 0; var e_cont := 0; var e_ground_casts := false
	for n in w.group.get_children():
		if n is VisualInstance3D and (n as VisualInstance3D).get_layer_mask_value(MoonShadow.CASTER): e_cast += 1
		if n is MultiMeshInstance3D and (n as MultiMeshInstance3D).multimesh.mesh.get_surface_count() == 3: e_cont += 1 if (n as VisualInstance3D).get_layer_mask_value(MoonShadow.CASTER) else -1000
		if n is MeshInstance3D and (n as MeshInstance3D).mesh is PlaneMesh and ((n as MeshInstance3D).mesh as PlaneMesh).size.x >= 240: e_ground_casts = (n as VisualInstance3D).get_layer_mask_value(MoonShadow.CASTER)
	check("what casts the moon's shadow is what the browser game marks: containers, crates, cranes, poles, barriers, not the ground", e_cont > 0 and e_cast >= e_cont + 4 and not e_ground_casts, [e_cast, e_cont])
	var e_box := Gfx.box(Vector3(2, 3, 4)); var e_uv: PackedVector2Array = e_box.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV]; var e_uvok := e_uv.size() == 24
	for i in e_uv.size(): e_uvok = e_uvok and e_uv[i] == [Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 1)][i % 4]
	check("a textured box shows the whole picture on every face, as three.js's BoxGeometry (Godot's BoxMesh shows a sixth)", e_uvok)
	var e_side: Image = Gfx.side_tex(Color("8c3a2b"), Store.iso_code("BNK", 382794), "BNK", true).get_image(); var e_ink := 0; var e_mark := 0
	for y in range(14, 44):
		for x in range(330, 500): var e_c := e_side.get_pixel(x, y); e_ink += 1 if e_c.r > 0.75 and e_c.g > 0.75 else 0
	for y in range(56, 92):
		for x in range(18, 110): var e_c := e_side.get_pixel(x, y); e_mark += 1 if e_c.g > 0.5 and e_c.b > 0.45 else 0
	check("a container's side carries its ISO code, size-type code and owner's mark, as the browser game paints them", e_ink > 150 and e_mark > 150, [e_ink, e_mark])
	var e_labels := w.group.find_children("*", "Label3D", true, false).size(); var e_07 := false
	for n in w.group.get_children():
		if n is MeshInstance3D and (n as MeshInstance3D).mesh is PlaneMesh and ((n as MeshInstance3D).mesh as PlaneMesh).size == Vector2(10, 5) and (n as Node3D).position.distance_to(Vector3(0, 0.014, 1)) < 1e-4: e_07 = true
	check("the yard's 07 is paint on the ground, lit like it (10 x 5 m at the start), not a floating label", e_07 and e_labels == 0)
	Fx.exposure = 1.15; var e_sc := Fx.shown(Color(1.0, 0.55, 0.2, 0.7)); var e_sd := Gfx.display(Vector3(e_dec.call(e_sc.r), e_dec.call(e_sc.g), e_dec.call(e_sc.b)), 1.15)
	check("specks show on screen the colour asked for (the browser game writes theirs with no tone mapping)", e_sd.distance_to(Vector3(0.97, 0.55, 0.2)) < 0.004 and absf(e_sc.a - 0.7) < 1e-6, e_sd)
	var e_fp_was := Gfx.fplus; Gfx.fplus = true; Fx._shown.clear(); var e_fp := Fx.shown(Color(1.0, 0.55, 0.2, 0.7)); Gfx.fplus = e_fp_was; Fx._shown.clear()
	var e_sdec := func(v: float) -> float: return v / 12.92 if v <= 0.04045 else pow((v + 0.055) / 1.055, 2.4)   # (as SEE_SHADER decodes a vertex colour)
	var e_fpd := Gfx.display(Vector3(e_sdec.call(e_fp.r), e_sdec.call(e_fp.g), e_sdec.call(e_fp.b)), 1.15)
	check("on Forward+ too a speck shows the colour asked for: encoded for the see-through shader's one sRGB decode, not decoded twice", e_fpd.distance_to(Vector3(0.97, 0.55, 0.2)) < 0.004 and absf(e_fp.a - 0.7) < 1e-6, e_fpd)
	Fx.exposure = 1.12; var e_so := Fx.shown(Color(1.0, 0.3, 0.05)); var e_sod := Gfx.display(Vector3(e_dec.call(e_so.r), e_dec.call(e_so.g), e_dec.call(e_so.b)), 1.12); Fx.exposure = 1.15
	check("a speck redder than the screen can show (a robot's burning bits) still comes out nearest to it", absf(e_sod.x - 0.97) < 0.003 and absf(e_sod.y - 0.3) < 0.003 and absf(e_sod.z - 0.05) < 0.04, e_sod)
	w.set_ao(false); var e_off := not w.ao_layer.visible and w.ao.render_target_update_mode == SubViewport.UPDATE_DISABLED; w.set_ao(true)
	check("the computer's ambient occlusion can be switched off (phones and stage 5 go without)", e_off and w.ao_layer.visible)
	w.gfx_mode = "auto"; w.gfx_apply(4)
	for i in 81: w.govern(1.0 / 40.0)   # two seconds at 40 a second: one step down, the occlusion stays
	var e_l1 := [w.gfx_level, w.ao_layer.visible]
	for i in 81: w.govern(1.0 / 40.0)   # another: level 2, the occlusion goes
	var e_l2 := [w.gfx_level, w.ao_layer.visible]
	for i in 3 * 121: w.govern(1.0 / 60.0)   # three good spells: back up to 3, the occlusion returns
	var e_l3 := [w.gfx_level, w.ao_layer.visible]
	check("the occlusion follows the browser game's quality ladder: down a step per sagging two seconds, gone below level 3, back after three good spells",
		e_l1 == [3, true] and e_l2 == [2, false] and e_l3[1] == true and int(e_l3[0]) >= 3, [e_l1, e_l2, e_l3])
	# the whole ladder, as the browser game's Gfx: what each level sets, the three settings, a computer drawing without its card
	var gl_want := [[0.85, false, 1024, 0.0, false], [1.0, false, 2048, 28.0, false], [1.0, true, 2048, 28.0, false], [1.5, true, 4096, 45.0, true], [2.0, true, 4096, 45.0, true]]
	var gl_ok := World.GFX_LEVELS.size() == 5 and World.GFX_LEVELS.map(func(L): return L.name) == ["낮음", "보통", "높음", "매우 높음", "최고"]
	var gl_seen := []
	for gl_i in 5:
		var L: Dictionary = World.GFX_LEVELS[gl_i]; gl_ok = gl_ok and [L.pr, L.post, L.shadow, L.esh, L.ao] == gl_want[gl_i] and Enemies.ESH[gl_i] == L.esh
		w.gfx_apply(gl_i); gl_seen.push_back([w.gfx_level, w.moon_shadow.size.x, w.ao_layer.visible])
	check("the quality ladder's five levels as the browser game's (pixel ratio, bloom, shadow picture, enemies' shadow reach, occlusion), and each sets its shadow picture and occlusion",
		gl_ok and gl_seen == [[0, 1024, false], [1, 2048, false], [2, 2048, false], [3, 4096, true], [4, 4096, true]], gl_seen)
	w.gfx_apply(4); w.gfx_set_mode("fast"); var gl_fast := w.gfx_level
	for i in 3 * 121: w.govern(1.0 / 60.0)
	var gl_fast2 := w.gfx_level; w.gfx_set_mode("high"); var gl_high := w.gfx_level
	for i in 3 * 81: w.govern(1.0 / 20.0)
	var gl_high2 := w.gfx_level; w.gfx_set_mode("auto"); var gl_auto := w.gfx_level
	w.gfx_soft = true; w.gfx_init(3); var gl_soft := w.gfx_level; w.gfx_mode = "high"; w.gfx_init(3); var gl_soft_hi := w.gfx_level
	w.gfx_soft = false; w.gfx_mode = "auto"; w.gfx_init(2); var gl_saved := [w.gfx_level, Store.level_saved()]; w.gfx_init(-1); var gl_first := w.gfx_level
	check("the 그래픽 setting: 프레임 우선 stays at level 1 or below, 최고 화질 holds the top whatever the frame rate, 자동 starts from the top; without a graphics card level 0 unless told the top; the level it settled at is kept for next time",
		gl_fast == 1 and gl_fast2 == 1 and gl_high == 4 and gl_high2 == 4 and gl_auto == 4 and gl_soft == 0 and gl_soft_hi == 4 and gl_saved == [2, 2] and gl_first == 4,
		[gl_fast, gl_fast2, gl_high, gl_high2, gl_auto, gl_soft, gl_soft_hi, gl_saved, gl_first])
	var gl_main = load("res://scripts/main.gd")
	var gl_txt: String = gl_main.perf_format(59.6, 16.78, 21.4, 3.26, false, "최고", "auto", 1280, 720, 1.0, true, true, 4096, 312, 120400, "ANGLE (NVIDIA, NVIDIA GeForce RTX 3060 Direct3D11 vs_5_0 ps_5_0, D3D11)")
	var gl_soft_txt: String = gl_main.perf_format(30.0, 33.3, 40.0, 9.0, false, "낮음", "fast", 1088, 612, 0.85, false, false, 1024, 90, 40000, "ANGLE (Google, Vulkan 1.3.0 (SwiftShader Device (Subzero) (0x0000C0DE)), SwiftShader driver)")
	check("the FPS readout's four lines word for word as the browser game's (the graphics card's name shortened as there, the warning when the CPU draws)",
		gl_txt == "FPS 60 · 16.8ms (최악 21) · CPU 3.3ms\n그래픽 최고 (자동) · 해상도 1280×720 (1.00배) · 블룸 · AO · 그림자 4096\n드로우콜 312 · 삼각형 120k\nGPU NVIDIA GeForce RTX 3060"
		and gl_soft_txt.ends_with("· 그래픽 가속 꺼짐: CPU로 그리는 중") and gl_soft_txt.contains("그래픽 낮음 (프레임 우선) · 해상도 1088×612 (0.85배) · 그림자 1024"), [gl_txt, gl_soft_txt])
	w.gfx_mode = "auto"; w.gfx_apply(4)
	var e_gr := Grade.new(); add_child(e_gr); e_gr.tune(World.STAGE_STYLE[9]); var e_toy := e_gr.visible; e_gr.tune(World.STAGE_STYLE[1]); var e_yard := e_gr.visible
	e_gr.allowed = false; e_gr.tune(World.STAGE_STYLE[1]); var e_phone := e_gr.visible; e_gr.queue_free()
	check("the finishing pass: on a computer in the browser game's stages, never in stage 5 (this port's own room keeps its light) nor on phones", not e_toy and e_yard and not e_phone, [e_toy, e_yard, e_phone])
	# the 3D picture of its own and the finishing pass worked from it, pass by pass as the browser game's Post
	var pc := Picture.new(); add_child(pc); var pc_cam := Camera3D.new(); add_child(pc_cam); pc_cam.position = Vector3(3, 2, 1); pc_cam.fov = 61.0
	pc.follow = pc_cam; pc.share = 0.5; pc._sync(); var pc_win := Vector2(get_viewport().size)
	var pc_ok: bool = pc.scene_vp.size == Vector2i(roundi(pc_win.x * 0.5), roundi(pc_win.y * 0.5)) and pc.scene_cam.global_position.is_equal_approx(Vector3(3, 2, 1)) and pc.scene_cam.fov == 61.0 and pc.scene_cam.current
	pc_ok = pc_ok and pc.scene_vp.world_3d == get_viewport().find_world_3d() and pc.show.texture == pc.scene_vp.get_texture() and pc.layer < 0
	pc.share = 1.0; pc.scene_vp.size = Vector2i(1280, 720); pc.follow = null
	var gp := Grade.new(); add_child(gp); gp.attach(pc.scene_vp); gp.visible = true; gp._size = Vector2i.ZERO; gp._sync()
	var gp_sizes: Array = gp.mips.map(func(m): return m.size)
	var gp_ok: bool = gp_sizes == [Vector2i(640, 360), Vector2i(320, 180), Vector2i(160, 90), Vector2i(80, 45), Vector2i(40, 22)] and gp.final_vp.size == Vector2i(1280, 720)
	gp_ok = gp_ok and (gp.mat_bright.get_shader_parameter("texel") as Vector2).is_equal_approx(Vector2(1.0 / 1280.0, 1.0 / 720.0)) and gp.mat_bright.get_shader_parameter("tex") == pc.scene_vp.get_texture()
	for gi in range(1, 5):
		var gd: ShaderMaterial = gp._mats_down[gi - 1]; var gu: ShaderMaterial = gp._mats_up[gi - 1]
		gp_ok = gp_ok and gd.get_shader_parameter("tex") == gp.mips[gi - 1].get_texture() and (gd.get_shader_parameter("texel") as Vector2).is_equal_approx(Vector2(1.0 / gp.mips[gi - 1].size.x, 1.0 / gp.mips[gi - 1].size.y))
		gp_ok = gp_ok and gu.get_shader_parameter("tex") == gp.ups[gi].get_texture() and gu.get_shader_parameter("base") == gp.mips[gi - 1].get_texture() and gp.ups[gi - 1].size == gp.mips[gi - 1].size
		gp_ok = gp_ok and (gu.get_shader_parameter("texel") as Vector2).is_equal_approx(Vector2(0.5 / gp.mips[gi].size.x, 0.5 / gp.mips[gi].size.y))
	var gp_order := gp.get_children().filter(func(c): return c is SubViewport)
	var gp_want := []; gp_want.append_array(gp.mips); gp_want.append_array([gp.ups[3], gp.ups[2], gp.ups[1], gp.ups[0], gp.final_vp])
	gp_ok = gp_ok and gp_order.size() == gp_want.size()
	for gi in mini(gp_order.size(), gp_want.size()): gp_ok = gp_ok and gp_order[gi] == gp_want[gi]   # each made after the one it reads, so drawn after it
	gp_ok = gp_ok and gp.mat_final.get_shader_parameter("scene") == pc.scene_vp.get_texture() and gp.mat_final.get_shader_parameter("bloom") == gp.ups[0].get_texture() and gp.show.texture == gp.final_vp.get_texture()
	gp.tune(World.STAGE_STYLE[1]); var gp_night: Dictionary = gp._tuned.duplicate(); gp.tune(World.STAGE_STYLE[7]); var gp_day: Dictionary = gp._tuned.duplicate()
	gp_ok = gp_ok and gp_night == {"threshold": 0.76, "knee": 0.14, "strength": 0.55, "vig": 0.6, "sat": 1.07} and gp_day == {"threshold": 0.9, "knee": 0.08, "strength": 0.3, "vig": 0.4, "sat": 1.04}
	gp_ok = gp_ok and Grade.BRIGHT.contains("s = s * s / (4.0 * knee + 1e-4);") and Grade.DOWN.contains("* 0.125") and Grade.UP.contains("s / 12.0") and Grade.FINAL.contains("43758.5453) - 0.5) / 255.0")
	gp.visible = false; var gp_off: bool = gp.mips.all(func(m): return m.render_target_update_mode == SubViewport.UPDATE_DISABLED) and gp.final_vp.render_target_update_mode == SubViewport.UPDATE_DISABLED
	check("the finishing pass as the browser game's Post, from a 3D picture of its own (the window's world, the main camera's view, its share of the window's size): the bright pass at half size, four halvings down, four back up each adding the one below, then bloom, saturation, vignette and dither at the picture's size; night and day tuned as there; off, its passes stop",
		pc_ok and gp_ok and gp_off, [pc.scene_vp.size, gp_sizes, gp_night, gp_day])
	gp.queue_free(); pc.queue_free(); pc_cam.queue_free()
	# ---- E 3-1: the savanna by day, as the browser game draws it ----
	gm.begin(7); var sv := func(nm: String) -> Node: return w.group.find_child(nm, true, false)
	var sv_cam := Camera3D.new(); add_child(sv_cam); sv_cam.position = Vector3(5, 2, 7); sv_cam.current = true; w._process(0.0)
	var sv_sm := w.sun_spr.material_override as StandardMaterial3D; var sv_off: Array = World.STAGE_STYLE[7].sunOff
	var sv_want := Vector3(5, 2, 7) + Vector3(sv_off[0], sv_off[1], sv_off[2]).normalized() * 330.0
	check("3-1: a low sun, a glow 70 across with no fog and no depth, kept 330 m out along the sunlight from the camera",
		w.sun_spr.visible and (w.sun_spr.mesh as QuadMesh).size == Vector2(70, 70) and sv_sm.billboard_mode == BaseMaterial3D.BILLBOARD_ENABLED and sv_sm.disable_fog
		and sv_sm.depth_draw_mode == BaseMaterial3D.DEPTH_DRAW_DISABLED and w.sun_spr.global_position.distance_to(sv_want) < 1e-3, w.sun_spr.global_position)
	sv_cam.queue_free()
	var sv_tu: MultiMeshInstance3D = sv.call("Tufts"); var sv_tm := sv_tu.material_override as StandardMaterial3D
	check("3-1: 3200 tufts of three crossed cards, both sides drawn, cut out at 0.3 with alpha to coverage, casting no shadow",
		sv_tu.multimesh.instance_count == 3200 and sv_tu.multimesh.mesh.get_faces().size() == 18 and sv_tm.cull_mode == BaseMaterial3D.CULL_DISABLED
		and sv_tm.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR and is_equal_approx(sv_tm.alpha_scissor_threshold, 0.3)
		and sv_tm.alpha_antialiasing_mode == BaseMaterial3D.ALPHA_ANTIALIASING_ALPHA_TO_COVERAGE and not sv_tu.get_layer_mask_value(MoonShadow.CASTER))
	check("3-1: no moon shadow on the tufts and no occlusion on their blades: marked (3), kept out of the occlusion's picture, and both layers pass them by (the occlusion passes by every mark from 3 up: the grass, and the gun in hand at 4)",
		sv_tm.stencil_mode == BaseMaterial3D.STENCIL_MODE_CUSTOM and sv_tm.stencil_reference == MoonShadow.GRASS and (sv_tu.layers & w.ao.cam.cull_mask) == 0
		and sv_tu.layers == 1 << (Gfx.MAIN_ONLY - 1) and AoView.APPLY_SHADER.contains("stencil_mode read, compare_greater, 3;") and MoonShadow.HAND > MoonShadow.GRASS
		and MoonShadow.LAYER_SHADER.contains("stencil_mode read, compare_greater, 2;") and MoonShadow.GRASS == 3 and MoonShadow.UNSHADOWED == 2)
	w.ao.follow(w.ao.cam, Vector2i(1280, 720)); var ao_bh: ShaderMaterial = (w.ao.blur_h.get_child(0) as ColorRect).material; var ao_bv: ShaderMaterial = (w.ao.blur_v.get_child(0) as ColorRect).material
	check("the occlusion is blurred as the browser game's two seven-tap passes: across, then down, each at half size and weighed by depth, then enlarged smoothly and multiplied in",
		AoView.BLUR_SHADER.contains("for (int i = -3; i <= 3; i++)") and AoView.BLUR_SHADER.contains("exp(-float(i * i) / 8.0) * max(0.0, 1.0 - abs(z - zc) / (0.04 * zc + 0.08))")
		and w.ao.size == Vector2i(640, 360) and w.ao.blur_h.size == w.ao.size and w.ao.blur_v.size == w.ao.size
		and ao_bh.get_shader_parameter("src") == w.ao.get_texture() and ao_bv.get_shader_parameter("src") == w.ao.blur_h.get_texture()
		and (ao_bh.get_shader_parameter("dir") as Vector2).is_equal_approx(Vector2(1.0 / 640.0, 0.0)) and (ao_bv.get_shader_parameter("dir") as Vector2).is_equal_approx(Vector2(0.0, 1.0 / 360.0))
		and w.ao_mat.get_shader_parameter("ao_tex") == w.ao.blur_v.get_texture() and AoView.APPLY_SHADER.contains("uniform sampler2D ao_tex : filter_linear")
		and w.get_children().find(w.ao) < w.get_children().find(w.ao.blur_h) and w.get_children().find(w.ao.blur_h) < w.get_children().find(w.ao.blur_v))
	var ao_gun := MeshInstance3D.new(); var ao_glass := Gfx.unlit(Color(0.6, 0.8, 1.0, 0.2), false); ao_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; ao_gun.material_override = ao_glass
	var ao_steel := MeshInstance3D.new(); var ao_sm := Gfx.std(Color.GRAY, 0.5); ao_steel.material_override = ao_sm; World._after_ao(ao_gun); World._after_ao(ao_steel)
	check("the occlusion is multiplied over everything drawn, see-through things too (the browser game multiplies its whole picture after the world); only the gun's see-through parts come after it",
		w.ao_mat.render_priority == Gfx.PRIO_AO and Gfx.PRIO_AO > 0 and Gfx.PRIO_AO > Gfx.PRIO_SKY and Gfx.PRIO_AO > Gfx.PRIO_FOG and ao_glass.render_priority == Gfx.PRIO_HAND and Gfx.PRIO_HAND > Gfx.PRIO_AO and ao_sm.render_priority == 0)
	ao_gun.free(); ao_steel.free()
	var sv_bl := Safari.blade_tex().get_image(); var sv_clear := 0; var sv_dark := 0
	for sv_y in 128:
		for sv_x in 128:
			var sv_c := sv_bl.get_pixel(sv_x, sv_y)
			if sv_c.a == 0.0: sv_clear += 1; sv_dark += 1 if sv_c.r < 0.3 else 0
	check("3-1: the blades' picture is clear between the blades, its clear texels the blades' own colour (a far tuft is not darkened toward black)", sv_clear > 4000 and sv_dark == 0, [sv_clear, sv_dark])
	var sv_rd: MeshInstance3D = sv.call("Roads"); var sv_rv: PackedVector3Array = sv_rd.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var sv_p0 := Vector2(0, -170); var sv_p1 := Vector2(sin(0.5) * 8.0, -170.0 + 14.2); var sv_len := sv_p0.distance_to(sv_p1); var sv_d0 := (sv_p1 - sv_p0) / sv_len
	var sv_mid := (sv_p0 + sv_p1) / 2; var sv_d := Vector2(sv_d0.x, -sv_d0.y); var sv_nn := Vector2(sv_d0.y, sv_d0.x); var sv_hl := (sv_len + 0.6) / 2
	var sv_road_ok := sv_rv.size() == (72 + 24) * 4
	for sv_q in [[-1, -1], [1, -1], [-1, 1], [1, 1]]:
		var sv_pp: Vector2 = sv_mid + sv_nn * 3.0 * sv_q[0] + sv_d * sv_hl * sv_q[1]; var sv_found := false
		for sv_k in range(72 * 4, 72 * 4 + 4): sv_found = sv_found or sv_rv[sv_k].distance_to(Vector3(sv_pp.x, 0.015, sv_pp.y)) < 1e-4
		sv_road_ok = sv_road_ok and sv_found
	check("3-1: the dirt tracks: 96 pieces 6 m wide, each laid as the browser game lays it (tilted the other way about its middle, so they zigzag)", sv_road_ok)
	var sv_nr := []
	for sv_name in ["Hills", "Posts", "Wire", "Water", "Sign", "SignFace", "SignPosts", "TowerSign"]:
		var sv_m := (sv.call(sv_name) as GeometryInstance3D).material_override as BaseMaterial3D
		if not (sv_m.stencil_reference == MoonShadow.UNSHADOWED and sv_m.stencil_flags == BaseMaterial3D.STENCIL_FLAG_WRITE): sv_nr.push_back(sv_name)
	check("3-1: what takes no shadow there takes none here: the far hills, the fence, the waterhole, the park's sign and the tower's", sv_nr.is_empty(), sv_nr)
	var sv_pk: MeshInstance3D = sv.call("Planks"); var sv_bm: MeshInstance3D = sv.call("Beams"); var sv_rf: MeshInstance3D = sv.call("Roof"); var sv_ts: MeshInstance3D = sv.call("TowerSign")
	var sv_t1 := SurfaceTool.new(); sv_t1.begin(Mesh.PRIMITIVE_TRIANGLES); sv_t1.append_from(Gfx.box(Vector3.ONE), 0, Transform3D.IDENTITY); var sv_per_p: int = sv_t1.commit().surface_get_array_len(0)
	var sv_t2 := SurfaceTool.new(); sv_t2.begin(Mesh.PRIMITIVE_TRIANGLES); sv_t2.append_from(BoxMesh.new(), 0, Transform3D.IDENTITY); var sv_per_b: int = sv_t2.commit().surface_get_array_len(0)
	var sv_uv: PackedVector2Array = sv_pk.mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV]; var sv_umax := 0.0
	for sv_k in sv_per_p: sv_umax = maxf(sv_umax, sv_uv[sv_k].x)
	var sv_bb := sv_bm.mesh.get_aabb()
	check("3-1: the tower in planks (skirt, platform, eight steps; the picture 2.5 times round the skirt) and 53 beams (legs, sill, joists, braces, railing, roof poles, stringers, handrails, posts)",
		sv_pk.mesh.surface_get_array_len(0) == 10 * sv_per_p and is_equal_approx(sv_umax, 2.5) and (sv_pk.material_override as StandardMaterial3D).albedo_texture == Safari.plank_tex()
		and sv_bm.mesh.surface_get_array_len(0) == 53 * sv_per_b and absf(sv_bb.end.z - 6.70) < 0.02 and absf(sv_bb.end.y - 6.7) < 1e-3,
		[sv_pk.mesh.surface_get_array_len(0) / sv_per_p, sv_umax, sv_bm.mesh.surface_get_array_len(0) / float(sv_per_b), sv_bb])
	var sv_ra: Array = sv_rf.mesh.surface_get_arrays(0); var sv_rp: PackedVector3Array = sv_ra[Mesh.ARRAY_VERTEX]; var sv_rn: PackedVector3Array = sv_ra[Mesh.ARRAY_NORMAL]
	var sv_tin := sv_rf.material_override as StandardMaterial3D; var sv_roof_ok := sv_rp.size() == 12; var sv_cr := 2.6 * 1.55 * sqrt(0.5)
	for sv_k in sv_rp.size():
		var sv_v := sv_rp[sv_k]
		sv_roof_ok = sv_roof_ok and sv_rn[sv_k].y > 0.9 and (absf(sv_v.y - 8.0) < 1e-4 or (absf(sv_v.y - 6.7) < 1e-4 and absf(absf(sv_v.x) - sv_cr) < 1e-3 and absf(absf(sv_v.z) - sv_cr) < 1e-3))
	check("3-1: its roof a tin pyramid (four faces, open underneath, square to the tower, shaded round as three.js's cone), both sides drawn",
		sv_roof_ok and sv_tin.cull_mode == BaseMaterial3D.CULL_DISABLED and is_equal_approx(sv_tin.metallic, 0.55) and is_equal_approx(sv_tin.roughness, 0.55))
	check("3-1: the tower casts the moon's shadow (planks, beams, roof); its name board, up on the railing, casts none",
		sv_pk.get_layer_mask_value(MoonShadow.CASTER) and sv_bm.get_layer_mask_value(MoonShadow.CASTER) and sv_rf.get_layer_mask_value(MoonShadow.CASTER)
		and not sv_ts.get_layer_mask_value(MoonShadow.CASTER) and (sv_ts.mesh as QuadMesh).size == Vector2(1.5, 0.56) and sv_ts.position.distance_to(Vector3(-1.7, 3.84 + 0.8, 2.6 + 0.07)) < 1e-4
		and Safari.plank_tex().get_width() == 256 and Safari.tower_sign_tex().get_height() == 96)
	check("textures are filtered 16 times across slopes on a computer and 8 times on a phone, as the browser game's MAX_ANISO",
		ProjectSettings.get_setting("rendering/textures/default_filters/anisotropic_filtering_level") == 4 and ProjectSettings.get_setting("rendering/textures/default_filters/anisotropic_filtering_level.mobile", 0) == 3)
	gm.begin(1); var sv_night := not w.sun_spr.visible; gm.begin(7); gm.begin(9); var sv_toyroom := not w.sun_spr.visible; gm.begin(1)
	check("the sun is for the day: gone again by night, and not in stage 5's room", sv_night and sv_toyroom)
	# ---- E 4: the ship and its crew, as the browser game draws them (the one ship of all three parts since 1.37.0; 4-1 played on it after) ----
	gm.begin(14); var e4_find := func(nm: String) -> Node: return w.group.find_child(nm, true, false)
	var e4_w := []
	for t: ImageTexture in [Ship.plate_tex(), Ship.hall_tex(), Ship.panel_tex(), Ship.grate_tex(), Ship.carpet_tex(), Ship.ceil_tex(), Ship.step_tex(), Ship.space_tex(0.62), Ship.shaft_tex()]: e4_w.push_back(t.get_width())
	var e4_pn := Ship.panel_tex().get_image(); var e4_yl := e4_pn.get_pixel(128, 249); var e4_sp := Ship.space_tex(0.62).get_image(); var e4_pl := e4_sp.get_pixel(int(1024 * 0.62), 250)
	check("4: the ship's pictures at the browser game's sizes, the wall panels with their yellow line near the foot, space with a blue planet rising",
		e4_w == [512, 512, 256, 128, 256, 256, 256, 1024, 4] and e4_yl.r > e4_yl.b + 0.1 and e4_yl.g > e4_yl.b and e4_pl.b > 0.45 and e4_pl.b > e4_pl.r and Ship.grate_tex().get_image().get_pixel(1, 1).is_equal_approx(Color("4a5260")), [e4_w, e4_yl, e4_pl])
	# the doors as the owner of this port drew them: a blue seam down the middle that crosses the black ring in the middle in an S;
	# the bridge's and the hall's two leaves part along it
	var dr_w := 10.0; var dr_h := 6.0; var dr_R := Ship.RING_R * dr_h
	var dr_s := [Ship.seam_u(dr_h * 0.5 + dr_R * 0.5, dr_w, dr_h) - dr_w * 0.5, Ship.seam_u(dr_h * 0.5 - dr_R * 0.5, dr_w, dr_h) - dr_w * 0.5, Ship.seam_u(dr_h * 0.9, dr_w, dr_h) - dr_w * 0.5]
	var dr_img: Image = (Ship.door_face(dr_w, dr_h)[0] as ImageTexture).get_image(); var dr_pw := dr_img.get_width(); var dr_ph := dr_img.get_height()
	var dr_top := dr_img.get_pixel(dr_pw / 2, int(dr_ph * 0.15)); var dr_ring := dr_img.get_pixel(dr_pw / 2 + roundi(dr_ph * Ship.RING_R), dr_ph / 2); var dr_panel := dr_img.get_pixel(int(dr_pw * 0.25), int(dr_ph * 0.3))
	var dr_D: Dictionary = w.ship.doors[0]; var dr_o0: float = dr_D.open; dr_D.open = 1.0; w.ship._slide(dr_D); var dr_gap: float = (dr_D.b as Node3D).position.z - (dr_D.a as Node3D).position.z
	dr_D.open = dr_o0; w.ship._slide(dr_D)
	var al_img: Image = Ship.airlock_tex().get_image(); var al_mat = (w.ship.air_door as MeshInstance3D).material_override
	var al_foot := al_img.get_pixel(5, 250); var al_red := 0
	for al_y in range(95, 112):
		for al_x in range(70, 186): var al_c := al_img.get_pixel(al_x, al_y); al_red += 1 if al_c.r > 0.8 and al_c.g < 0.4 and al_c.b < 0.35 else 0
	check("4: the door you start at (the airlock's inner door) wears its own face again, as before 1.2.0 (the owner's wish): striped yellow at its foot, 에어록 in red; the others keep the drawn face",
		al_mat is StandardMaterial3D and (al_mat as StandardMaterial3D).albedo_texture == Ship.airlock_tex() and al_img.get_width() == 256 and al_foot.r > 0.8 and al_foot.g > 0.6 and al_foot.b < 0.4 and al_red > 150
		and (dr_D.a as MeshInstance3D).material_override != al_mat, [al_foot, al_red])
	check("4: the doors as drawn: a blue seam down the middle, crossing the black ring in the middle in an S; the bridge's and the hall's two leaves part along it, all the way",
		dr_s[0] > 0.2 and dr_s[1] < -0.2 and absf(dr_s[2]) < 1e-6 and dr_pw == 640 and dr_top.b > dr_top.r + 0.3 and dr_ring.r < 0.1 and dr_ring.b < 0.1 and absf(dr_panel.r - Color("434a5a").r) < 0.02
		and absf(dr_gap - dr_w) < 0.01 and (dr_D.a as MeshInstance3D).mesh.get_faces().size() > 100, [dr_s, dr_top, dr_ring, dr_panel, dr_gap])
	var e4_sg := Ship.sign_tex("운전실", "up", Color("f2a33a")).get_image(); var e4_or := 0
	for e4_y in range(70, 260, 3):
		for e4_x in range(100, 640, 3): var e4_c := e4_sg.get_pixel(e4_x, e4_y); e4_or += 1 if e4_c.r > 0.8 and e4_c.g > 0.5 and e4_c.b < 0.4 else 0
	var e4_ar := e4_sg.get_pixel(836, 110); var e4_fr := e4_sg.get_pixel(20, 160)
	check("4: the signs in the browser game's letters (its own six-letter font), framed, with a block arrow", e4_or > 400 and e4_ar.r > 0.8 and e4_ar.b < 0.4 and e4_fr.r > 0.8 and e4_fr.b < 0.4, [e4_or, e4_ar, e4_fr])
	var e4_wm: MeshInstance3D = e4_find.call("Walls"); var e4_wa: Array = e4_wm.mesh.surface_get_arrays(0); var e4_uv_ok := true
	for e4_i in range(0, (e4_wa[Mesh.ARRAY_VERTEX] as PackedVector3Array).size(), 97):
		var e4_v: Vector3 = e4_wa[Mesh.ARRAY_VERTEX][e4_i]; var e4_n: Vector3 = e4_wa[Mesh.ARRAY_NORMAL][e4_i]; var e4_u: Vector2 = e4_wa[Mesh.ARRAY_TEX_UV][e4_i]
		var e4_want := Vector2(e4_v.z, e4_v.y) if absf(e4_n.x) > 0.5 else (Vector2(e4_v.x, e4_v.z) if absf(e4_n.y) > 0.5 else Vector2(e4_v.x, e4_v.y))
		e4_uv_ok = e4_uv_ok and e4_u.distance_to(Vector2(e4_want.x / 3.0, 1.0 - e4_want.y / 3.0)) < 1e-4
	var e4_fc: MeshInstance3D = e4_find.call("Floor_corr")
	check("4: walls in panels laid by the metre (3 m a picture on every face, as uvBox), the corridor's floor in plates, the passage's a grating, the control room carpeted",
		e4_uv_ok and (e4_wm.material_override as StandardMaterial3D).albedo_texture == Ship.panel_tex() and (e4_fc.material_override as StandardMaterial3D).albedo_texture == Ship.plate_tex()
		and ((e4_find.call("Floor_pass") as MeshInstance3D).material_override as StandardMaterial3D).albedo_texture == Ship.grate_tex() and ((e4_find.call("Floor_bridge") as MeshInstance3D).material_override as StandardMaterial3D).albedo_texture == Ship.carpet_tex())
	var e4_pm: MeshInstance3D = e4_find.call("Pipes"); var e4_pmat := e4_pm.material_override as StandardMaterial3D; var e4_gl: MeshInstance3D = e4_find.call("Glow")
	check("4: pipes along the corridor and the passage (from the west leg's wall, x -46.4), the control room's railings with posts (to x 84.0, its gallery before the windows), rings up the reactor's column from the bottom of the pit to 40 m (steel, no shadow on them); the glowing strips unlit and unshadowed",
		absf(e4_pm.mesh.get_aabb().position.x + 46.36) < 0.01 and absf(e4_pm.mesh.get_aabb().end.x - 84.04) < 0.01 and absf(e4_pm.mesh.get_aabb().position.y + 9.254) < 0.01 and absf(e4_pm.mesh.get_aabb().end.y - 40.454) < 0.01 and e4_pmat.albedo_color.is_equal_approx(World.lin("59627a")) and is_equal_approx(e4_pmat.roughness, 0.45) and is_equal_approx(e4_pmat.metallic, 0.6)
		and e4_pmat.stencil_reference == MoonShadow.UNSHADOWED and (e4_gl.material_override as StandardMaterial3D).shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED and (e4_gl.material_override as StandardMaterial3D).stencil_reference == MoonShadow.UNSHADOWED,
		e4_pm.mesh.get_aabb())
	var e4_bw: MeshInstance3D = e4_find.call("BridgeWindow"); var e4_hw: MeshInstance3D = e4_find.call("HallWindow"); var e4_signs := 0
	for e4_n2 in w.group.find_children("*", "MeshInstance3D", true, false):
		var e4_q = (e4_n2 as MeshInstance3D).mesh
		if e4_q is QuadMesh and ((e4_q as QuadMesh).size.is_equal_approx(Vector2(4.3, 4.3 * 0.3125)) or (e4_q as QuadMesh).size.is_equal_approx(Vector2(4.4, 4.4 * 0.3125))): e4_signs += 1
	var e4_hwW: MeshInstance3D = e4_find.call("HallWindowW"); var e4_hwE: MeshInstance3D = e4_find.call("HallWindowE"); var e4_HR: Array = Ship.ROOMS[2]
	check("4: windows onto space across the control room's far end (27 x 11) and on three sides of the hall (46 x 10 across from its door, 40 x 7 west and east), four signs (one at the top of the corridor's west leg, one hung before each of the two doors you go in at, one over the control room's left door), six red lamps blinking (four along the corridor, two before the hall's door)",
		(e4_bw.mesh as QuadMesh).size == Vector2(27, 11) and (e4_hw.mesh as QuadMesh).size == Vector2(46, 10) and (e4_hwW.mesh as QuadMesh).size == Vector2(40, 7) and (e4_hwE.mesh as QuadMesh).size == Vector2(40, 7) and (e4_bw.material_override as StandardMaterial3D).albedo_texture == Ship.space_tex(0.62)
		and absf(e4_bw.position.x - (Ship.BRIDGE.x1 - 0.03)) < 1e-4 and absf(e4_hw.position.z - (e4_HR[1] + 0.03)) < 1e-4 and absf(e4_hwW.position.x - (e4_HR[0] + 0.03)) < 1e-4 and absf(e4_hwE.position.x - (e4_HR[2] - 0.03)) < 1e-4
		and e4_signs == 4 and w.blink.size() == 6, [e4_signs, w.blink.size()])
	var e4_sh: Ship = w.ship; e4_sh.update(0.01, 0.3); var e4_k := 0.85 + 0.15 * sin(4.3 * 0.3); var e4_ry0: float = e4_sh.ring.rotation.y; var e4_ry2: float = e4_sh.ring2.rotation.y; e4_sh.update(0.5, 0.8)
	var e4_rt: TorusMesh = (e4_sh.ring as MeshInstance3D).mesh; var e4_rt2: TorusMesh = (e4_sh.ring2 as MeshInstance3D).mesh
	check("4: the control room's screens flicker, two rings of light over the reactor (9 and 3.6 m round, 31.7 and 41 m up, lamps on them) turn slowly opposite ways, the key is a gold bow and shaft with an added glow",
		e4_sh.screens_mat.albedo_color.is_equal_approx(World.lin(Color(0.85 + 0.15 * sin(4.3 * 0.8), 0.85 + 0.15 * sin(4.3 * 0.8), 0.85 + 0.15 * sin(4.3 * 0.8)))) and e4_k > 0.0
		and is_equal_approx(e4_sh.ring.rotation.y - e4_ry0, 0.5 * 0.35) and is_equal_approx(e4_sh.ring2.rotation.y - e4_ry2, -0.5 * 0.6) and is_equal_approx(e4_rt.outer_radius, 9.2) and is_equal_approx(e4_rt2.outer_radius, 3.8)
		and e4_sh.ring.position.distance_to(Vector3(Ship.HALL_C.x, 31.7, Ship.HALL_C.y)) < 1e-4 and e4_sh.ring2.position.distance_to(Vector3(Ship.HALL_C.x, 41, Ship.HALL_C.y)) < 1e-4 and e4_sh.ring.get_child_count() == 12 and e4_sh.ring2.get_child_count() == 6
		and e4_sh.key_obj.get_child(0).mesh is TorusMesh and (e4_sh.key_glow.material_override as StandardMaterial3D).blend_mode == BaseMaterial3D.BLEND_MODE_ADD)
	var e4_pit: Array = ["PitSteps", "PitLandings", "PitFloor", "Roof", "Core"].map(func(nm: String): return e4_find.call(nm))
	var e4_rf: MeshInstance3D = e4_pit[3]; var e4_rfa: Array = e4_rf.mesh.surface_get_arrays(0); var e4_rfm := e4_rf.material_override as ShaderMaterial
	e4_sh.open_hatch(0); e4_sh.open_hatch(7); e4_sh.update(1.0, 2.0); var e4_h0: Dictionary = e4_sh.hatches[0]; var e4_h7: Dictionary = e4_sh.hatches[7]
	check("4: the hall's pit shown from the start (its steps, landings and floor), the reactor's column of light from its dais at the bottom to the roof, the pyramid roof's four faces of glass in a lattice with space beyond them (1.39.0: stars and planets, drawn after the fog, in no shadow), facing down into the hall; an open hatch stands up a column of red light, at the bottom of the pit too",
		e4_pit.all(func(n): return n != null and (n as Node3D).visible) and absf((e4_pit[4] as MeshInstance3D).get_aabb().size.y - 56.05) < 1e-3 and (e4_rfa[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() == 12
		and Array(e4_rfa[Mesh.ARRAY_NORMAL]).all(func(nv: Vector3): return nv.y < -0.8) and e4_rfm != null and e4_rfm.shader == Ship.roof_shader() and e4_rfm.shader.code.contains("cull_disabled") and e4_rfm.render_priority == Gfx.PRIO_BACKDROP and e4_rfm.get_shader_parameter("noise_tex") == RaceArt.noise_tex() and e4_rf.layers == 1 << (Gfx.MAIN_ONLY - 1)
		and (e4_h0.shaft as Node3D).visible and (e4_h0.shaft as Node3D).scale.y > 0.5 and ((e4_h0.shaft as MeshInstance3D).mesh as CylinderMesh).cap_top == false and e4_sh.hatches.size() == 8
		and float(e4_h7.y) == -12.0 and (e4_h7.shaft as Node3D).visible and absf((e4_h7.shaft as Node3D).position.y - (-12.0 + 1.7 * (e4_h7.shaft as Node3D).scale.y)) < 1e-4)
	# 4-1 played on the same ship (1.37.0; a ship of its own from 1.27.0): the ┌ corridor from the airlock, the control room behind the door at its end, the hall beyond
	gm.begin(4); var e41_signs := []
	var e41_find := func(nm: String) -> Node: return w.group.find_child(nm, true, false)
	for e4_n4 in w.group.find_children("*", "MeshInstance3D", true, false):
		var e4_q4 = (e4_n4 as MeshInstance3D).mesh
		if e4_q4 is QuadMesh and ((e4_q4 as QuadMesh).size.is_equal_approx(Vector2(4.3, 4.3 * 0.3125)) or (e4_q4 as QuadMesh).size.is_equal_approx(Vector2(4.4, 4.4 * 0.3125))): e41_signs.push_back(e4_n4)
	var e41_fl := [e41_find.call("Floor_corr"), e41_find.call("Floor_lock"), e41_find.call("Floor_bridge")]
	var e41_right: bool = e41_signs.any(func(n): return ((n as MeshInstance3D).material_override as StandardMaterial3D).albedo_texture == Ship.sign_tex("운전실", "right", Color("f2a33a")))
	check("4-1's ship is the whole ship: plates down its corridor, the airlock's grating, carpet in the control room behind the door at its end with its window onto space, the hall and its pit beyond; the same four signs (at the top of the west leg the control room to the right) and six red lamps; the key unseen, no crates",
		e41_fl.all(func(n): return n != null) and ((e41_fl[0] as MeshInstance3D).material_override as StandardMaterial3D).albedo_texture == Ship.plate_tex() and ((e41_fl[1] as MeshInstance3D).material_override as StandardMaterial3D).albedo_texture == Ship.grate_tex()
		and ((e41_fl[2] as MeshInstance3D).material_override as StandardMaterial3D).albedo_texture == Ship.carpet_tex() and e41_find.call("BeeWindow") == null and e41_signs.size() == 4 and e41_right and w.blink.size() == 6
		and e41_find.call("BridgeWindow") != null and e41_find.call("HallWindow") != null and e41_find.call("PitSteps") != null and w.ship.hatches.size() == 8 and not w.ship.key_obj.visible and w.crate_mmi == null, [e41_signs.size(), e41_right, w.blink.size()])
	# the crew (4-1's corridor has neither the bee nor the boss: those two are put on board here to be looked at, as 4-2 and 4-3 put them)
	var q4_t := {}
	for q4_e in en.list:
		if not q4_t.has(q4_e.type): q4_t[q4_e.type] = q4_e
	if not q4_t.has("gdrone"): q4_t.gdrone = en.spawn("gdrone", Ship.BEE_AT.x, Ship.BEE_AT.z, {"y": Ship.BEE_AT.y, "scale": 1.25, "yaw": -PI / 2})
	if not q4_t.has("mite"): var q4_bo: Dictionary = Game.BOSS[15].duplicate(); q4_bo.merge({"boss": true, "yaw": 0.0, "y": Ship.BOSS_AT.y}, true); q4_t.mite = en.spawn("mite", Ship.BOSS_AT.x, Ship.BOSS_AT.z, q4_bo)
	var q4_body := 0; var q4_kit_ok := true
	for q4_n in (q4_t.patrol.g as Node3D).find_children("*", "MeshInstance3D", true, false):
		if q4_n == q4_t.patrol.far: continue   # (the whole baked for far away, which D10 checks below)
		if q4_n.has_meta("body"): q4_body += 1; var q4_m := (q4_n as MeshInstance3D).material_override as StandardMaterial3D; q4_kit_ok = q4_kit_ok and is_equal_approx(q4_m.roughness, 0.42) and is_equal_approx(q4_m.metallic, 0.55)
	check("4: the robots' plating as the browser game's (roughness 0.42, metalness 0.55), and it shows the hit flash", q4_body == 5 and q4_kit_ok, q4_body)
	var q4_d = q4_t.droneA; var q4_ro: Node3D = q4_d.k.rotors[0]; var q4_ry := q4_ro.rotation.y; en.robots.update(q4_d, 0.1, 80.0, Vector2(1, 0), 0.0)
	var q4_m2 = q4_t.mine; en.robots.update(q4_m2, 0.1, 80.0, Vector2(1, 0), 0.0)
	check("4: the little drone's four propellers turn (and it flies level when it has not seen you); the spider mine's six legs lie folded while it is buried",
		q4_d.k.rotors.size() == 4 and is_equal_approx(q4_ro.rotation.y - q4_ry, 4.2) and is_equal_approx(q4_d.g.rotation.x, 0.08) and q4_m2.k.cl.size() == 6 and is_equal_approx((q4_m2.k.cl[0] as Node3D).rotation.z, -0.75))
	var q4_b = q4_t.gdrone; var q4_w0: Node3D = q4_b.k.wings[0].g; var q4_wr := q4_w0.rotation; en.robots.update(q4_b, 0.05, 80.0, Vector2(1, 0), 0.0)
	var q4_Q: Dictionary = q4_b.k.Q; var q4_line: ShaderMaterial = q4_Q.mats.line; var q4_out := q4_line.next_pass as ShaderMaterial
	var q4_body_n: int = (q4_b.g as Node3D).find_children("*", "MeshInstance3D", true, false).filter(func(n): return n.has_meta("body")).size()
	check("4: the queen bee drone as the owner's pictures (1.29.0): a cartoon bee with a crown, her spear in her right hand and a hive in her left, four wings beating; drawn flat with a dark outline that keeps its width on the web renderer too, and the hit flash on her",
		q4_b.name == "여왕벌드론" and q4_Q.arms.size() == 2 and q4_Q.has("spear") and q4_Q.has("hive") and q4_Q.has("hole") and q4_Q.wings.size() == 4 and not q4_w0.rotation.is_equal_approx(q4_wr)
		and q4_out != null and q4_out.shader.code.contains("cull_front") and q4_out.shader.code.contains("abs(PROJECTION_MATRIX[1][1])") and q4_line.shader.code.contains("unshaded") and q4_body_n >= 12 and q4_b.no_far,
		[q4_body_n, q4_wr, q4_w0.rotation])
	var q4_bs = q4_t.mite; var q4_A: Dictionary = q4_bs.k.art; var q4_gc: PackedVector3Array = MiteArt.robot_mat().get_shader_parameter("glow_col"); var q4_el := MiteArt.EYE.srgb_to_linear()
	var q4_sp := Node3D.new(); var q4_S := MiteArt.saucer(q4_sp); var q4_M: Dictionary = q4_S.mite
	check("4: 응애's giant robot as the owner's picture (1.39.0): a spiked rusty-bronze dome on eight armoured legs (each an upper and a lower part and a knee), red eyes glowing in its face (its weak spot), spikes along its back; its saucer as the second picture (a glass dome over the mite at its wheel, three jets behind) and the mite as the first (big eyes, cheeks and brows, a mouth for each of its moods, its tears and arms)",
		(q4_A.legs as Array).size() == 8 and (q4_A.legs as Array).all(func(L): return L.up is MeshInstance3D and L.low is MeshInstance3D and L.knee is MeshInstance3D) and (q4_A.spikes as Array).size() == MiteArt.SPIKES.size()
		and not q4_A.has("ball") and (q4_A.body as Node3D).visible and Vector3(q4_gc[1].x, q4_gc[1].y, q4_gc[1].z).is_equal_approx(Vector3(q4_el.r, q4_el.g, q4_el.b)) and q4_bs.parts.size() == 2 and q4_bs.parts[1].weak and q4_bs.giant and q4_bs.no_far
		and (q4_S.jets as Array).size() == 3 and q4_S.glass is MeshInstance3D and (q4_M.eyes as Array).size() == 2 and (q4_M.mouths as Dictionary).size() == 3 and (q4_M.tears as Array).size() == 2 and (q4_M.arms as Array).size() == 2 and (q4_M.mouths.smile as Node3D).visible,
		[(q4_A.legs as Array).size(), (q4_A.spikes as Array).size(), q4_bs.parts.size()])
	q4_sp.free()
	check("the shiny robots take no moon shadow either (their own shader writes the mark)", BotLook.SHINE.contains("stencil_mode write, compare_always, 2;") and Gfx.unlit(Color.WHITE).stencil_reference == MoonShadow.UNSHADOWED)
	# ---------------- sounds: the browser game's own, made by its own code, mixed as it mixes them ----------------
	var sd_rifle := Snd.takes("shot_rifle"); var sd_coin := Snd.takes("coin"); var sd_toy := Snd.takes("toy_boom")
	var sd_p0 := Snd.pan_as_web(0.0); var sd_p8 := Snd.pan_as_web(0.8)
	var sd_l := (1.0 - sd_p8.x) * sd_p8.y; var sd_r := (1.0 + sd_p8.x) * sd_p8.y   # (what Godot's panner then gives each ear)
	var sd_lis := Snd.listener; var sd_yaw := Snd.listener_yaw
	Snd.listener = Vector3.ZERO; Snd.listener_yaw = 0.0; var sd_a := Snd.place(Vector3(5, 0, 0)); var sd_b := Snd.place(Vector3(-20, 0, 0))
	Snd.listener_yaw = PI / 2.0; var sd_c := Snd.place(Vector3(0, 0, -4)); Snd.listener = sd_lis; Snd.listener_yaw = sd_yaw
	var sd_comp := AudioServer.get_bus_effect(AudioServer.get_bus_index("Mix"), 0) as AudioEffectCompressor
	check("sounds: the browser game's own takes (four of one it varies each time, one of one it never does), panned as its StereoPanner (equal power) and quietened with distance as its spatial(), through its master compressor as measured",
		sd_rifle.size() == 4 and sd_coin.size() == 1 and sd_toy.size() == 1 and (sd_rifle[0] as AudioStreamWAV).mix_rate == 44100
		and absf(sd_p0.x) < 1e-6 and absf(sd_p0.y - sqrt(0.5)) < 1e-5 and absf(sd_l - cos(0.45 * PI)) < 1e-5 and absf(sd_r - sin(0.45 * PI)) < 1e-5
		and is_equal_approx(sd_a.x, 1.0) and absf(sd_a.y - 5.0 / 7.0) < 1e-5 and absf(sd_b.x - 1.6 / 2.8) < 1e-5 and is_equal_approx(sd_b.y, -0.8) and absf(sd_c.y - 4.0 / 6.0) < 1e-5
		and sd_comp != null and is_equal_approx(sd_comp.threshold, -5.6) and is_equal_approx(sd_comp.ratio, 1.3) and is_equal_approx(sd_comp.gain, 0.74)
		and AudioServer.get_bus_send(AudioServer.get_bus_index("Voice0")) == "Mix" and AudioServer.get_bus_effect(AudioServer.get_bus_index("Voice0"), 0) is AudioEffectPanner,
		[sd_rifle.size(), sd_coin.size(), sd_p8, sd_a, sd_b, sd_c])
	var sd_vol := Snd.volume; Snd.volume = 0.7
	Snd.jet(0.8); var sd_j1 := Snd._jet; Snd.jet(0.45, 1.0); var sd_j2 := Snd._jet; Snd.jet(0.85, 0.08); var sd_j3 := Snd._jet
	var sd_jl: AudioStreamWAV = (Snd._loops["jet_hi"] as AudioStreamPlayer).stream; Snd.jet(0.0); var sd_j4 := Snd._jet; Snd.volume = sd_vol
	var sd_rot: AudioStreamWAV = load("res://sounds/rotor.wav")
	check("sounds: the jetpack as the browser game's jet (0.8 lit, 0.45 hovering, 0.85 climbing, eased a tenth of a second), from its two takes, each looping whole (3 s; the rotor 6 s)",
		sd_j1.is_equal_approx(Vector2(0.0, 0.8 / 0.85)) and sd_j2.is_equal_approx(Vector2(1.0, 0.0)) and absf(sd_j3.y - (1.0 - exp(-1.0))) < 1e-4 and sd_j4 == Vector2.ZERO
		and Snd.takes("jet_lo").size() == 1 and Snd.takes("jet_hi").size() == 1 and sd_jl.loop_mode == AudioStreamWAV.LOOP_FORWARD and sd_jl.loop_end == 3 * 44100
		and roundi(sd_rot.get_length() * sd_rot.mix_rate) == 6 * 44100 and not (Snd._loops["jet_hi"] as AudioStreamPlayer).playing, [sd_j1, sd_j2, sd_j3, sd_jl.loop_end])
	Snd.keep_log = true; Snd.played.clear(); en.damage(q4_t.patrol, 1.0, q4_t.patrol.pos, Vector3(0, 0, 1), false); var sd_metal := Snd.played.has("metal")
	Snd.keep_log = false
	var sd_mite: Array = ["mite_roar", "mite_step", "mite_charge", "mite_spike", "mite_chitter", "mite_bite", "mite_rear", "mite_warn", "mite_stomp", "mite_quake", "mite_crash", "mite_falter", "mite_overload", "mite_gravity", "mite_gravity_on", "mite_saucer",
		"mite_jet", "mite_stars", "mite_star", "mite_star_hit", "mite_dash", "mite_bump", "mite_sputter", "mite_glass", "mite_beg", "mite_thanks", "mite_yay", "mite_cry", "mite_poof", "zg_kick"].filter(func(nm: String): return Snd.takes(nm).is_empty())
	check("sounds where the browser game plays them: a robot rings of metal when hit; 응애's own, made by the sound tool (its roar and steps, its spikes, young, stomps and their shocks, its faltering and crash, the gravity going and coming back, the saucer's jets, stars and dash, its begging, thanks and tears) and a kick off a wall without gravity; each enemy gun its own far voice",
		sd_metal and sd_mite.is_empty() and Enemies.FAR_SHOT == {"deagle": "far_deagle", "smg": "far_smg", "rifle": "far_rifle", "lmg": "far_rifle", "shotgun": "far_shotgun", "sniper": "far_sniper"},
		[sd_metal, sd_mite])
	# ---------------- D10: far away one baked mesh (the browser game's bakeFar and setFar); the moon's shadow as there ----------------
	check("D10: the ship's crew is drawn baked far away, all but 응애 (its parts move each frame) and the queen bee (her cartoon paint and outline whole), the bake drawn with the plating's material",
		q4_bs.far == null and q4_bs.no_far and q4_t.patrol.far != null and q4_t.patrol.far.material_override == en.robots._kit() and q4_t.cctv.far != null and q4_t.gdrone.far == null and q4_t.gdrone.no_far and q4_t.mine.far != null)
	gm.begin(1); en.phone = false; en.esh = 45.0
	var d10_px := pl.pos.x; var d10_pz := pl.pos.z
	var d10_a: Enemies.Foe = en.spawn("thug", d10_px + 27.0, d10_pz, {"kit": "pistol"})
	var d10_vc := 0; var d10_parts := 0
	for d10_n in d10_a.g.find_children("*", "MeshInstance3D", true, false):
		var d10_m = (d10_n as MeshInstance3D).mesh
		if d10_n != d10_a.far and d10_m is ArrayMesh and ((d10_m as ArrayMesh).surface_get_format(0) & Mesh.ARRAY_FORMAT_COLOR) != 0:
			d10_vc += (d10_m.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size(); d10_parts += 1
	var d10_fm: ArrayMesh = d10_a.far.mesh; var d10_bb := d10_fm.get_aabb()
	check("D10: a person far away is one mesh, his five parts merged where they stand as built (feet to hair, -0.005 to 1.9 m), hidden until then, drawn with the body's material",
		d10_parts == 5 and d10_fm.get_surface_count() == 1 and (d10_fm.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() == d10_vc and not d10_a.far.visible
		and d10_a.far.material_override == en._mat and d10_a.far.has_meta("body") and absf(d10_bb.position.y + 0.005) < 1e-4 and absf(d10_bb.end.y - 1.9) < 1e-4, [d10_parts, d10_bb])
	d10_a.lod = 0.0; en.update(0.001, 0.0); var d10_near := not d10_a.is_far and not d10_a.far.visible and d10_a.upper.visible
	d10_a.pos = Vector3(d10_px + 29.0, d10_a.pos.y, d10_pz); d10_a.lod = 0.0; en.update(0.001, 0.0)
	var d10_only := true
	for d10_c in d10_a.g.get_children(): d10_only = d10_only and (d10_c as Node3D).visible == (d10_c == d10_a.far)
	check("D10: past 28 m only the baked mesh shows (setFar); a beast's line is 45 m, in the lab 46 (18 on a phone), a boss's half as far again",
		d10_near and d10_a.is_far and d10_only and Enemies.far_line(false, false, false, false) == 28.0 and Enemies.far_line(true, false, false, false) == 45.0
		and Enemies.far_line(true, false, true, false) == 46.0 and Enemies.far_line(true, false, true, true) == 18.0 and Enemies.far_line(false, true, false, false) == 42.0
		and Enemies.far_line(true, true, false, true) == 67.5)
	en._glow(d10_a, "flash"); var d10_flash: bool = d10_a.far.material_overlay != null and d10_a.far.material_overlay == en._flash_mat; en._glow(d10_a, "")
	check("D10: a hit's flash shows on the baked mesh too (it is the body's material there)", d10_flash and d10_a.far.material_overlay == null)
	# the moon's shadow: on a computer only within esh (0, 28, 28, 45, 45 m by quality level), never on a phone, never from a health bar
	var d10_roots: Array = w.caster_roots; w.caster_roots = [en]; w._flush_fresh()
	var d10_cast := func(e) -> int:
		var k := 0
		for d10_q in (e.g as Node3D).find_children("*", "GeometryInstance3D", true, false):
			if (d10_q as VisualInstance3D).get_layer_mask_value(MoonShadow.CASTER): k += 1
		return k
	var d10_all: int = (d10_a.g as Node3D).find_children("*", "GeometryInstance3D", true, false).size()
	var d10_c29: int = d10_cast.call(d10_a)
	d10_a.pos = Vector3(d10_px + 50.0, d10_a.pos.y, d10_pz); d10_a.lod = 0.0; en.update(0.001, 0.0); var d10_c50: int = d10_cast.call(d10_a)
	en.esh = Enemies.ESH[1]; d10_a.pos = Vector3(d10_px + 30.0, d10_a.pos.y, d10_pz); d10_a.lod = 0.0; en.update(0.001, 0.0); var d10_c30: int = d10_cast.call(d10_a)
	d10_a.pos = Vector3(d10_px + 20.0, d10_a.pos.y, d10_pz); d10_a.lod = 0.0; en.update(0.001, 0.0); var d10_c20: int = d10_cast.call(d10_a)
	var d10_bar := 0
	for d10_q in d10_a.bar.find_children("*", "GeometryInstance3D", true, false):
		if (d10_q as VisualInstance3D).get_layer_mask_value(MoonShadow.CASTER): d10_bar += 1
	en.esh = 45.0; en.phone = true
	var d10_b: Enemies.Foe = en.spawn("thug", d10_px + 8.0, d10_pz + 2.0, {"kit": "pistol"}); w._flush_fresh(); d10_b.lod = 0.0; en.update(0.001, 0.0)
	var d10_cp: int = d10_cast.call(d10_b); en.phone = false
	check("D10: enemies cast the moon's shadow within 45 m at the top quality and 28 m below it, never on a phone; their health bars never",
		d10_c29 == d10_all and d10_all >= 6 and d10_c50 == 0 and d10_c30 == 0 and d10_c20 == d10_all and d10_bar == 0 and d10_cp == 0 and Enemies.ESH == [0.0, 28.0, 28.0, 45.0, 45.0],
		[d10_all, d10_c29, d10_c50, d10_c30, d10_c20, d10_bar, d10_cp])
	# a helmet is in the bake; knocked off, the bake is made again without it
	var d10_h: Enemies.Foe = en.spawn("thug", d10_px + 12.0, d10_pz + 3.0, {"kit": "pistol", "helmet": true})
	var d10_n0: int = (d10_h.far.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	var d10_hv: int = ((d10_h.helmet_node.get_child(0) as MeshInstance3D).mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	en._knock_helmet(d10_h, Vector3(0, 0, 1)); var d10_n1: int = (d10_h.far.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	var d10_fly: Node3D = en.flying.back()[0]
	check("D10: a helmet is in the baked mesh, and knocking it off bakes it again without (as there); the tumbling helmet casts the moon's shadow, not on a phone",
		d10_n0 - d10_n1 == d10_hv and d10_hv == 14 * 24 and not d10_h.is_far and d10_fly.get_meta("shadow", false) == true, [d10_n0, d10_n1, d10_hv])
	# a striped beast keeps its picture; the boss intro shows a drone whole even if it was drawn baked
	var d10_z: Enemies.Foe = en.spawn("zebra", d10_px + 60.0, d10_pz + 60.0, {})
	var d10_za: Array = d10_z.far.mesh.surface_get_arrays(0)
	var d10_zok: bool = d10_z.far.material_override == en.animals._kit_mats["zebra"] and (d10_za[Mesh.ARRAY_TEX_UV] as PackedVector2Array).size() == (d10_za[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	en.list.erase(d10_z); d10_z.g.queue_free(); d10_z.bar.queue_free()
	en.set_far(d10_a, true); ct.start_boss_intro({"x": 0.0, "inward": 1.0, "z0": 0.0, "z1": 1.0, "title": "", "tone": "bee"}, d10_a, Callable()); var d10_cut := not d10_a.is_far and d10_a.upper.visible and not d10_a.far.visible; ct.skip()
	check("D10: a striped beast's baked mesh keeps its picture (the same material, the parts' picture coordinates); a boss intro shows the drone whole", d10_zok and d10_cut)
	w.caster_roots = d10_roots
	# ---------------- quicker, with the same answers as the browser game's own ways of finding them (kept below as _ref_*) ----------------
	gm.begin(1); seed(21)
	var sp_n: int = Phys.nav_n; var sp_P: int = Phys._np; var sp_bad := 0; var sp_ways := 0; var sp_reached := 0
	var sp_blk := -1; var sp_cs: float = Phys.nav_cs; var sp_off: float = Phys.nav_off
	for sp_c in range(sp_n + 1, sp_n * sp_n - sp_n - 1):   # a blocked cell beside an open one (as beside a container)
		if Phys.nav_blocked[sp_c] == 1 and Phys.nav_blocked[sp_c + 1] == 0 and sp_c % sp_n < sp_n - 1: sp_blk = sp_c; break
	var sp_starts := [Vector2(pl.pos.x, pl.pos.z), Vector2(-40, 25), Vector2(55, -50), Vector2(((sp_blk % sp_n) + 0.5) * sp_cs - sp_off, ((sp_blk / sp_n) + 0.5) * sp_cs - sp_off)]
	for sp_s: Vector2 in sp_starts:   # (the last stands in a blocked cell, as you can beside a wall)
		var sp_ref := _ref_flow(sp_s.x, sp_s.y)
		Phys.flow_start(sp_s.x, sp_s.y)
		var sp_slices := 0
		while not Phys.flow_step(0): sp_slices += 1   # a slice at a time
		var sp_cells := 0
		for sp_j in sp_n:
			for sp_i in sp_n:
				if maxi(sp_ref[sp_j * sp_n + sp_i], -1) != maxi(Phys.nav_dist[(sp_j + 1) * sp_P + sp_i + 1], -1): sp_bad += 1
				if sp_ref[sp_j * sp_n + sp_i] >= 0: sp_cells += 1
		sp_reached += sp_cells
		for sp_k in 400:
			var sp_x := randf_range(-sp_off - 2, sp_off + 2); var sp_z := randf_range(-sp_off - 2, sp_off + 2)
			if _ref_flow_dir(sp_ref, sp_x, sp_z) != Phys.flow_dir(sp_x, sp_z): sp_ways += 1
		if sp_cells > 2048 and sp_slices < 2: sp_bad += 1   # (a big search really went in slices; one shut in a small space ends at once)
	check("the enemies' way to you: the same steps from every cell and the same way at every point as the browser game's search, four starts (one in a blocked cell), searched a slice at a time",
		sp_bad == 0 and sp_ways == 0 and sp_reached > 3 * 10000 and sp_blk > 0, [sp_bad, sp_ways, sp_reached])
	var sep_bad := 0; var sep_moved := 0
	for sep_t in 4:
		var sep_c := Vector2(pl.pos.x + randf_range(-15, 15), pl.pos.z + randf_range(-15, 15)); var sep_r: float = [3.0, 6.0, 14.0, 40.0][sep_t]
		for sep_e in en.list: sep_e.pos = Vector3(sep_c.x + randf_range(-sep_r, sep_r), sep_e.pos.y, sep_c.y + randf_range(-sep_r, sep_r)); sep_e.awake = randf() < 0.8
		en.list[1].downed = true
		var sep_at := en.list.map(func(fo): return fo.pos)
		_ref_separate(en.list); var sep_want := en.list.map(func(fo): return fo.pos)
		for sep_i in en.list.size(): en.list[sep_i].pos = sep_at[sep_i]
		en._separate()
		for sep_i in en.list.size():
			if en.list[sep_i].pos != sep_want[sep_i]: sep_bad += 1
			if sep_want[sep_i] != sep_at[sep_i]: sep_moved += 1
		en.list[1].downed = false
	check("bodies pushed apart pair by pair exactly as the browser game's loop over every pair, on four crowds (the awake and the not, one lying down)", sep_bad == 0 and sep_moved > 100, [sep_bad, sep_moved])
	var ph_bad := [0, 0, 0, 0]; var ph_hits := [0, 0]
	for ph_k in 3000:
		var ph_b: Phys.Box = Phys.colliders[randi() % Phys.colliders.size()]
		var ph_x := randf_range(ph_b.minx - 2, ph_b.maxx + 2); var ph_z := randf_range(ph_b.minz - 2, ph_b.maxz + 2); var ph_y := randf_range(-1, ph_b.maxy + 1)
		var ph_r := randf_range(0.1, 2.5); var ph_h := randf_range(0.3, 4.0)
		var ph_cref = _ref_collide(ph_x, ph_y, ph_z, ph_r, ph_h)
		if ph_cref != Phys.collide_at(ph_x, ph_y, ph_z, ph_r, ph_h): ph_bad[0] += 1
		if ph_cref != null: ph_hits[0] += 1
		if _ref_ground(ph_x, ph_y, ph_z, ph_r) != Phys.ground_at(ph_x, ph_y, ph_z, ph_r): ph_bad[1] += 1
		if _ref_ceil(ph_x, ph_y, ph_z, ph_r, ph_h) != Phys.ceil_at(ph_x, ph_y, ph_z, ph_r, ph_h): ph_bad[2] += 1
		var ph_dv := Vector3(randf_range(-1, 1), randf_range(-0.5, 0.3), randf_range(-1, 1)) if ph_k % 5 != 0 else Vector3(randf_range(-1, 1), 0, 0)
		if ph_dv.length() < 0.01: continue
		var ph_o := Vector3(ph_x, randf_range(0.2, 6.0), ph_z); ph_dv = ph_dv.normalized(); var ph_mt := randf_range(1, 80)
		var ph_href := _ref_ray(ph_o, ph_dv, ph_mt); var ph_hnew := Phys.raycast_static(ph_o, ph_dv, ph_mt)
		if ph_href: ph_hits[1] += 1
		if ph_href != ph_hnew or _rr_t != Phys.rh_t or (ph_href and (_rr_n != Phys.rh_n or _rr_box != Phys.rh_box)): ph_bad[3] += 1
	check("bumping into boxes, the ground and ceiling under and over you, and rays: the same answers as the browser game's (3000 of each)", ph_bad == [0, 0, 0, 0] and ph_hits[0] > 500 and ph_hits[1] > 1000, [ph_bad, ph_hits])
	w._gv = {"acc": 0.0, "n": 0, "good": 0, "t": 0.0, "up_at": -1e9, "hold": 0.0}; w.gfx_mode = "auto"; w.gfx_apply(0)
	for un_i in 3 * 81: w.govern(1.0 / 40.0)   # the computer's game: never below level 0, and 자동 starts at the top
	var un_desk := [w.gfx_level, w.gfx_under]; w.gfx_init(-1); un_desk.push_back(w.gfx_level); w.gfx_init(3); un_desk.push_back(w.gfx_level)
	w.web = true; w.gfx_init(-1); un_desk.push_back(w.gfx_level); w.gfx_init(3); un_desk.push_back(w.gfx_level); w.gfx_set_mode("auto"); un_desk.push_back(w.gfx_level)
	w._gv = {"acc": 0.0, "n": 0, "good": 0, "t": 0.0, "up_at": -1e9, "hold": 0.0}; w.gfx_apply(0); var un_seen := []
	for un_k in 3:
		for un_i in 81: w.govern(1.0 / 40.0)   # two seconds under 50 a second, at level 0
		un_seen.push_back([w.gfx_level, w.gfx_under])
	for un_i in 3 * 121: w.govern(1.0 / 60.0)   # three good spells: a step back
	un_seen.push_back([w.gfx_level, w.gfx_under])
	for un_i in 6 * 121: w.govern(1.0 / 60.0)   # six more: level 0 whole again, then level 1
	un_seen.push_back([w.gfx_level, w.gfx_under])
	w.gfx_apply(0); w.gfx_set_under(2); w.gfx_set_mode("high"); var un_high := [w.gfx_level, w.gfx_under]
	for un_i in 3 * 81: w.govern(1.0 / 20.0)
	un_high.append_array([w.gfx_level, w.gfx_under]); w.web = false; w.gfx_mode = "auto"; w.gfx_apply(4)
	check("the web is the taster: 자동 starts at level 0 there (the computer's game at the top, or where it settled) and only there goes below it: the picture three quarters, then three fifths of level 0's size while the frame rate still sags, back a step per three good spells before the ladder climbs; never on 최고 화질",
		un_desk == [0, 0, 4, 3, 0, 0, 0] and un_seen == [[0, 1], [0, 2], [0, 2], [0, 1], [1, 0]] and un_high == [4, 0, 4, 0] and World.UNDER_SHARE == [1.0, 0.75, 0.6], [un_desk, un_seen, un_high])
	# ---- the computer's game on Forward+ (these run on the compatibility path: Gfx.fplus is false here, as on the web)
	var fp_main = load("res://scripts/main.gd")
	var fp_share := [fp_main.level_share(2.0, 2.0, true), fp_main.level_share(2.0, 1.0, true), fp_main.level_share(0.85, 1.0, true), fp_main.level_share(2.0, 1.0, false), fp_main.level_share(1.5, 1.0, false), fp_main.level_share(0.85, 1.0, false)]
	var fp_fine := [Picture.fine_share(2.0, 1280.0), Picture.fine_share(2.0, 1920.0), Picture.fine_share(2.0, 2560.0), Picture.fine_share(2.0, 3840.0), Picture.fine_share(1.5, 1920.0), Picture.fine_share(0.85, 3840.0)]
	check("the picture's size up the ladder: on the web the level's pixel ratio, at most the screen's; the computer's game draws its top levels finer than the window (1.5 and 2 times each way) and no wider than 3840 pixels",
		fp_share == [1.0, 1.0, 0.85, 2.0, 1.5, 0.85] and fp_fine == [2.0, 2.0, 1.5, 1.0, 1.5, 0.85], [fp_share, fp_fine])
	var fp_tex := Gfx.glow_tex(Color(1, 1, 1, 1), Color(1, 1, 1, 0))
	var fp_m := StandardMaterial3D.new(); fp_m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; fp_m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	fp_m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; fp_m.albedo_color = Color(1, 0.5, 0.25, 0.4); fp_m.albedo_texture = fp_tex; fp_m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; fp_m.render_priority = 3
	var fp_same: bool = Gfx.see_through(fp_m) == fp_m and not Gfx.fplus
	Gfx.fplus = true; var fp_s = Gfx.see_through(fp_m); var fp_mix_m := StandardMaterial3D.new(); fp_mix_m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; fp_mix_m.disable_fog = true
	var fp_mix = Gfx.see_through(fp_mix_m); Gfx.fplus = false
	var fp_code: String = (fp_s as ShaderMaterial).shader.code if fp_s is ShaderMaterial else ""; var fp_mix_code: String = (fp_mix as ShaderMaterial).shader.code if fp_mix is ShaderMaterial else ""
	var fp_param := [fp_s.get_shader_parameter("albedo") == fp_m.albedo_color, fp_s.get_shader_parameter("tex") == fp_tex, fp_s.render_priority] if fp_s is ShaderMaterial else []
	Gfx.set_alpha(fp_s, 0.7); var fp_a: float = Gfx.get_tint(fp_s).a; Gfx.tint(fp_m, Color(1, 0, 0, 0.5)); Gfx.set_alpha(fp_m, 0.25)
	check("a see-through glow as three.js mixes it: the material itself on the web's renderer; on Forward+ a shader with its colour, picture, billboard and fog that adds the light showing it as the screen adds it (a mixed one laid over), whose colour and alpha change the same way",
		fp_same and fp_s is ShaderMaterial and fp_param == [true, true, 3] and fp_code.contains("#define SHOWN_ADD") and fp_code.contains("#define BILLBOARD") and fp_code.contains("#define TEX") and fp_code.contains("#define FOG")
		and fp_code.contains("hint_screen_texture") and fp_mix is ShaderMaterial and not fp_mix_code.contains("#define SHOWN_ADD") and not fp_mix_code.contains("#define FOG")
		and absf(fp_a - 0.7) < 1e-6 and fp_m.albedo_color == Color(1, 0, 0, 0.25), [fp_param, fp_a, fp_m.albedo_color])
	var fp_vm := StandardMaterial3D.new(); fp_vm.vertex_color_use_as_albedo = true; var fp_vn := MeshInstance3D.new(); fp_vn.mesh = BoxMesh.new(); fp_vn.material_override = fp_vm
	Gfx.three_like(fp_vn); var fp_vc := fp_vm.vertex_color_is_srgb; fp_vn.free()
	var fp_globals := ["yard_exposure", "yard_tone_k", "yard_fog_density", "yard_fog_disp", "yard_fog_scene", "yard_fog_end"].filter(func(g): return ProjectSettings.has_setting("shader_globals/" + g))
	check("vertex colours are screen colours (the compatibility renderer reads them so, Forward+ only when told); the see-through layers' globals are declared, and the tone mapping's white comes out as Godot's: 1 at the browser game's white, 1.28 at the toy room's",
		fp_vc and fp_globals.size() == 6 and absf(Gfx.tone_k(Gfx.TONE_WHITE) - 1.0) < 0.002 and absf(Gfx.tone_k(1.0) - 1.2803) < 0.002, [fp_vc, fp_globals, Gfx.tone_k(Gfx.TONE_WHITE), Gfx.tone_k(1.0)])
	gm.begin(1)
	print("ALL OK" if fails == 0 else "%d FAILED" % fails)
	get_tree().quit(1 if fails else 0)

# ---------------- the browser game's own ways (src/04b_physics.js, src/07b_ai.js), as this port had them line for line: the
# quicker ones in the game must give the same answers ----------------
const _REF_DIRS := [[1, 0], [-1, 0], [0, 1], [0, -1], [1, 1], [1, -1], [-1, 1], [-1, -1]]
# ---------------- stage 5's team modes ----------------
## the whole fight for a while, as the game's frame runs it
func _tick(gm: Game, en: Enemies, pl: Player, g: Guns, pr: Proj, w: World, cam: Camera3D, sec: float) -> void:
	for i in roundi(sec * 30.0):
		pl.update(1.0 / 30.0, cam, 0.0); w.toy.update(1.0 / 30.0, pl); g.update(1.0 / 30.0); en.update(1.0 / 30.0, 0.0); pr.update(1.0 / 30.0); gm.update(1.0 / 30.0)

## every way of a mode's waypoints can be walked: a toy put at one end and steered at the other gets there (one-way drops too)
func _walk_edges(tm: ToyMatch) -> Array:
	var u: Enemies.Foe = tm.allies[0]; var bad: Array = []; var seen := {}
	for a in tm.adj:
		var pa: Vector3 = tm.nodes[a]; var gy := Phys.ground_at(pa.x, pa.y + 0.6, pa.z, u.R)
		if absf(gy - pa.y) > 0.3 or Phys.collide_at(pa.x, gy + 0.05, pa.z, u.R, u.H) != null: bad.push_back("node " + a); continue
		pa.y = gy   # (on a stepped ramp the step under it can be a little higher)
		for ed: Array in tm.adj[a]:
			var b: String = ed[0]
			if seen.has(a + ">" + b): continue
			seen[a + ">" + b] = true
			var pb: Vector3 = tm.nodes[b]; u.pos = pa; u.vy = 0.0; u.vel = Vector3.ZERO; var ok := false
			for i in roundi((float(ed[1]) / 3.4 + 6.0) * 30.0):
				var d := Vector2(pb.x - u.pos.x, pb.z - u.pos.z)
				if d.length() < 1.0 and absf(pb.y - u.pos.y) < 1.0: ok = true; break
				var dn := d.normalized(); tm._move(u, dn.x * 3.4, dn.y * 3.4, 1.0 / 30.0)
			if not ok: bad.push_back("%s>%s at %s" % [a, b, str(u.pos.snapped(Vector3.ONE * 0.1))])
	return bad

func _team_modes(gm: Game, en: Enemies, pl: Player, g: Guns, pr: Proj, w: World, cam: Camera3D) -> void:
	var run := func(sec: float) -> void: _tick(gm, en, pl, g, pr, w, cam, sec)
	var money0: int = Store.save.money; var best0: Dictionary = (Store.save.best as Dictionary).duplicate()
	check("stage 5's modes: the sweep by default; a team mode is picked in the briefing and kept in the settings", ToyMatch.picked() == "sweep" and ToyMatch.MODES == ["sweep", "rush", "escort", "freeze"])
	# ---- the shared part, in the battery rush ----
	Store.settings.toyMode = "rush"; gm.begin(9); var tm: ToyMatch = gm.tm
	check("battery rush: our six blue soldiers and two robots (kept off the enemies' list) against twelve of the room's toys and two robots, each on its side", tm != null and tm.mode is ModeRush and tm.allies.size() == 8 and en.list.size() == 14 and gm.goal == 0
		and tm.allies.all(func(a): return a.k.team == "us" and not en.list.has(a)) and en.list.all(func(e): return e.k.team == "them"), [tm.allies.size(), en.list.size()])
	var a0: Enemies.Foe = tm.allies[0]; var ray_o := a0.pos + Vector3(0, 1.2, 5.0)
	check("our soldiers are blue, and nothing of yours hits them (your shots pass through)", (a0.k.mat as StandardMaterial3D).albedo_color.is_equal_approx(World.lin("203f8a")) and en.raycast(ray_o, Vector3(0, 0, -1), 20.0) == null)
	# each side in its colour, whatever kind of toy: theirs reds, ours blues (the sweep's toys keep the colours they came in)
	var hue_of := func(u: Enemies.Foe) -> Array:   # the hues of what it wears
		if u.type == "soldier": return [(u.k.mat as StandardMaterial3D).albedo_color.h]
		return [Color(str(u.k.tint)).h] + ([Color(str(u.k.acc)).h] if u.k.has("acc") else [])
	var is_red := func(h: float) -> bool: return h < 0.03 or h > 0.95
	var is_blue := func(h: float) -> bool: return h > 0.57 and h < 0.65
	var sides_ok := true; var kinds_seen := {}; var side_bad := []
	for kk: String in ["rush", "escort", "freeze"]:
		Store.settings.toyMode = kk; gm.begin(9)
		for u: Enemies.Foe in gm.tm.units("them"):
			kinds_seen[u.type] = true
			for h: float in hue_of.call(u):
				if not is_red.call(h): sides_ok = false; side_bad.push_back([kk, u.type, h])
		for u: Enemies.Foe in gm.tm.units("us"):
			for h: float in hue_of.call(u):
				if not is_blue.call(h): sides_ok = false; side_bad.push_back([kk, "us " + u.type, h])
	Store.settings.toyMode = "sweep"; gm.begin(9); var sweep_hues := {}
	for u: Enemies.Foe in en.list:
		if u.type != "soldier": sweep_hues[str(u.k.tint)] = true
	var sweep_green: bool = en.list.any(func(u): return u.type == "soldier" and (u.k.mat as StandardMaterial3D).albedo_color.is_equal_approx(World.lin("3f7a3a")))
	check("a team match's two sides wear their side's colour, whatever kind of toy: every one of theirs reds (suit, cape, hat, car), ours blues; the sweep's toys keep the colours they came in (green and tan soldiers, a blue hero, an orange car)",
		sides_ok and kinds_seen.size() >= 3 and sweep_green and sweep_hues.has("1d4ed8") and sweep_hues.has("f77f00") and ToyFoes.side_of({}).is_empty() and ToyFoes.side_of({"side": "them"}) == ToyFoes.THEIRS,
		[side_bad.slice(0, 6), kinds_seen.keys(), sweep_hues.keys()])
	Store.settings.toyMode = "rush"; gm.begin(9); tm = gm.tm; a0 = tm.allies[0]; ray_o = a0.pos + Vector3(0, 1.2, 5.0)   # (the rush again, as it was begun above)
	var bad_r := _walk_edges(tm)
	check("battery rush: every way the toys take round the room can be walked (floor, under the bed, desk, bridge, mattress, the stairs, the drops)", bad_r.is_empty(), bad_r)
	# their round hits ours; ours hits theirs and pays you nothing
	pl.invuln = 1e9; var e0: Enemies.Foe = en.list[0]; a0 = tm.allies[1]
	e0.pos = Vector3(-6, 0, 20); a0.pos = Vector3(-6, 0, 28); e0.g.position = e0.pos; a0.g.position = a0.pos; var hp_a := a0.hp
	pr.bullet(e0.pos + Vector3(0, 1.4, 0.6), a0.pos + Vector3(0, 1.0, 0), 80.0, 10.0, 0.0, "them")
	for i in 20: pr.update(1.0 / 30.0)
	check("their round hits one of ours", a0.hp < hp_a, [hp_a, a0.hp])
	var hp_e := e0.hp; var m_before: int = Store.save.money
	pr.bullet(a0.pos + Vector3(0, 1.4, -0.6), e0.pos + Vector3(0, 1.0, 0), 80.0, 2000.0, 0.0, "us")
	for i in 20: pr.update(1.0 / 30.0)
	check("ours hits theirs; downed by one of ours it pays you nothing (and comes back at its base later)", not e0.alive and Store.save.money == m_before and tm.queue.size() == 1 and int(tm.score.us) == 1, [hp_e, Store.save.money - m_before, tm.queue.size()])
	for u in tm.units("us") + tm.units("them"):   # (the robots stand: on their treads they are in the middle of the room in seconds, and in a fight)
		if u.type == "rc": u.speed = 0.0
	run.call(float(ToyMatch.BACK.them) + 0.2)
	check("...back at its base", en.list.filter(func(e): return e.alive).size() == 14 and en.list.any(func(e): return e.type != "rc" and e.pos.z < -40.0))
	# you fall: down a few seconds, then back at the base, fresh
	var them0 := int(tm.score.them); pl.invuln = 0.0; pl.hp = 0.0; gm.update(0.02)
	check("you fall: down (no moving, no shooting), a point to them, not the end", pl.out and not gm.ended and int(tm.score.them) == them0 + 1, [them0, tm.score.them])
	var sh0 := g.shots; g.fire(); check("down, your gun does nothing", g.shots == sh0)
	run.call(ToyMatch.PLAYER_BACK + 0.2)
	check("...and back at your base a few seconds later, at full health", not pl.out and pl.hp == Player.MAX_HP and pl.pos.z > 40.0)
	# the batteries
	var R: ModeRush = tm.mode; pl.invuln = 1e9
	gm.begin(9); tm = gm.tm; R = tm.mode; pl.invuln = 1e9
	for u in tm.units("us") + tm.units("them"): u.speed = 0.0   # (everyone stands, so the checks are yours alone)
	run.call(ModeRush.FIRST_DROP + 0.1)
	check("battery rush: the first battery comes down %d s in, on the block bridge or the rug in the middle" % int(ModeRush.FIRST_DROP), R.batteries.size() == 1 and R.batteries[0].state == "fall")
	run.call(3.5)
	var bat: Dictionary = R.batteries[0]; var bp: Vector3 = bat.pos
	check("...and lands there, a light over it so you can find it", bat.state == "ground" and ((absf(bp.y - 9.0) < 0.1 and absf(bp.x + 14.0) < 3.0) or (absf(bp.y) < 0.1 and absf(bp.x + 6.0) < 3.0)) and (bat.beacon as Node3D).visible, bp)
	pl.reset(bp.x + 1.0, bp.z, 0.0); pl.pos.y = bp.y; pl.invuln = 1e9; g.reset(gm.layout()); g.cur = "rifle"
	run.call(0.6); var half := R.carry == null and R.pull > 0.3
	run.call(0.6)
	check("a second beside it pulls it free: in your arms", half and R.carry == bat and bat.state == "carried" and R.player_carrying())
	run.call(0.5)
	check("carrying it: the dart pistol and the ruler only, and a little slower", g.cur == "pistol" and g.lock_to == "pistol" and pl.carry_mul == ModeRush.CARRY_MUL)
	g.switch_to("rifle"); run.call(0.5); check("...the rifle stays away", g.cur == "pistol")
	var m1: int = Store.save.money; pl.pos = Vector3(0, 0, 50); run.call(0.2)
	check("in our fortress, by the robot: it goes into its chest (1 of 3), you are paid, your hands are free", int(R.slots.us) == 1 and R.carry == null and g.lock_to == "" and pl.carry_mul == 1.0 and Store.save.money == m1 + ModeRush.DELIVER_PAY * Store.PAY, [R.slots, Store.save.money - m1])
	# a carrier who falls drops it where he fell
	R.cmd(["carry"]); pl.pos = Vector3(-6, 0, 20); pl.invuln = 0.0; pl.hp = 0.0; gm.update(0.02); pl.invuln = 1e9
	var dropped: Array = R.batteries.filter(func(b): return b.state == "ground")
	check("down with a battery: it falls where you fell", dropped.size() >= 1 and Vector2(dropped[dropped.size() - 1].pos.x + 6.0, dropped[dropped.size() - 1].pos.z - 20.0).length() < 1.0 and R.carry == null and g.lock_to == "")
	run.call(ToyMatch.PLAYER_BACK + 0.2)
	# their carrier at their gate plugs his in, whether or not you are carrying one yourself
	pl.pos = Vector3(-6, 0, 20); R.cmd(["carry"]); R._drop(); var rb_b: Dictionary = R.batteries[R.batteries.size() - 1]; R._land(rb_b, (rb_b.land as Vector3).y)
	var rb_u = tm.units("them")[0]; R._take(rb_b, rb_u); rb_u.pos = ModeRush.ZONE.them; var rb_s0 := int(R.slots.them); run.call(0.2)
	check("battery rush: their carrier at their gate plugs his battery in even while you carry one", R.carry != null and int(R.slots.them) == rb_s0 + 1 and rb_u.k.carrying == null, [R.slots, R.carry != null])
	pl.pos = Vector3(0, 0, 50); run.call(0.2)   # (and yours goes in too, so the rest starts with your hands free)
	# three in: the robot wakes, knocks its own fortress's gate out and walks out to the block bridge; the fight goes on meanwhile
	var fort_box: Phys.Box = R.forts.them.boxes[0]; var gr_gate: Phys.Box = R.forts.us.gate_boxes[0]; var m2: int = Store.save.money; Store.save.best.erase("t9r")
	R.cmd(["give", "us", "3"]); run.call(1.0)
	check("three in: our robot wakes (eyes lit, arms going up), and the fight goes on (nobody is held, nothing ends)", R.robots.us.state == "wake" and (R.robots.us.eye_mat as StandardMaterial3D).emission_energy_multiplier > 2.0
		and not R.hold(tm.allies[0]) and R.phase == "play" and not gm.ended, [R.robots.us.state, R.phase])
	run.call(2.5)
	check("...a rocket fist knocks its fortress's gate out (posts, lintel, the battlement over it: gone), and it starts out", bool(R.forts.us.open) and R.forts.us.gate_boxes.is_empty() and not Phys.colliders.has(gr_gate)
		and not (R.forts.us.gate as Node3D).visible and R.robots.us.state == "march" and not bool(R.forts.us.down) and float(R.forts.us.hp) == ModeRush.FORT_HP, [R.robots.us.state, R.forts.us.open])
	run.call(20.0)
	var gr_end: Vector3 = ModeRush.LANE.us[ModeRush.LANE.us.size() - 1]
	check("...and walks out round the catapult to the block bridge's side (11 m tall: not under it), %.1f m a second, where it stands and fights" % ModeRush.WALK,
		R.robots.us.state == "fight" and (R.robots.us.pos as Vector3).distance_to(gr_end) < 0.1 and R.robots.us.box != null and absf(R.robots.us.box.minx - (gr_end.x - 4.0)) < 0.5, [R.robots.us.state, R.robots.us.pos])
	var gr_fh0 := float(R.forts.them.hp); run.call(12.0)
	check("at the bridge, their robot asleep: its lasers and foam missiles knock their fortress about (a couple of missiles at their robot)",
		float(R.forts.them.hp) < gr_fh0 - 2000.0 and int(R.stats.lasers) >= 1 and int(R.stats.missiles) >= 8 and float(R.robots.them.hp) < ModeRush.ROBOT_HP and R.phase == "play", [gr_fh0, R.forts.them.hp, R.robots.them.hp, R.stats])
	R.cmd(["hurt", "them", "fort", 99999]); var gr_now: bool = gm.ended
	check("their fortress knocked down: its walls gone, the win a moment later", bool(R.forts.them.down) and not Phys.colliders.has(fort_box) and R.phase == "end" and R.winner == "us" and not gr_now)
	run.call(ModeRush.END_T + 0.3)
	check("...a win", gm.ended and gm.result == "clear", [gm.ended, gm.result])
	check("the win: its best time kept, the first win's bonus paid", Store.save.best.has("t9r") and Store.save.money == m2 + ModeRush.new().bonus(), Store.save.money - m2)
	# their three: their robot walks out; ours down (asleep or not): a loss
	gm.begin(9); tm = gm.tm; R = tm.mode; pl.invuln = 1e9
	check("once won it pays no more (a replay)", gm.replay)
	var m3: int = Store.save.money; Store.save.money += 777; gm.stats.earned += 777
	R.cmd(["give", "them", "3"]); run.call(4.0)
	check("their three: their robot wakes, knocks their gate out and walks out", R.robots.them.state == "march" and bool(R.forts.them.open) and R.phase == "play" and not gm.ended, R.robots.them.state)
	R.cmd(["hurt", "us", "robot", 99999]); var gr_down: Array = [R.robots.us.state, R.robots.us.box == null, R.phase, R.winner]; run.call(ModeRush.END_T + 0.3)
	check("our robot knocked down (even asleep): it topples, and it is a loss; what you earned in there is gone", gr_down == ["down", true, "end", "them"] and gm.ended and gm.result == "lost"
		and R.lose_title == "아군 로봇이 쓰러졌습니다" and Store.save.money == m3, [gr_down, gm.result, Store.save.money - m3])
	gm.begin(9); tm = gm.tm; R = tm.mode; pl.invuln = 1e9
	R.cmd(["hurt", "us", "fort", 99999]); run.call(ModeRush.END_T + 0.3)
	check("our fortress knocked down: a loss too", gm.ended and gm.result == "lost" and bool(R.forts.us.down) and R.lose_title == "아군 요새가 무너졌습니다", [gm.result, R.lose_title])
	gm.begin(9); tm = gm.tm; R = tm.mode; pl.invuln = 1e9; run.call(3.0)
	check("no time limit: nothing counts down (the clock shows the time gone) and nothing ends by the clock", R.clock_up() and R.time_left == 0.0 and not gm.ended and R.phase == "play" and not ToyMode.new().clock_up())
	# anyone hits a robot or a fortress at any time (asleep too): a shot or the ruler a share of what it does, a blast all of it
	# (a fortress half); nobody hurts his own side's
	var gr_away: Array = tm.units("us") + tm.units("them")   # (the toys out of the way, standing, seeing nothing: the checks are yours and the robots')
	for gr_k in gr_away.size():
		var gr_u: Enemies.Foe = gr_away[gr_k]; gr_u.speed = 0.0; gr_u.k.sight = 0.0; gr_u.pos = Vector3(-44.0 + (gr_k % 6) * 1.6, 0.0, 24.0 + floorf(gr_k / 6.0) * 1.6); gr_u.g.position = gr_u.pos
	g.reset(["rifle"]); g.cur = "rifle"; g.cooldown = 0.0; g.reload_t = 0.0; var gr_w: Dictionary = g.w()
	pl.reset(0.0, -50.0, 0.0); pl.update(0.0, cam, 0.0); var gr_h0 := float(R.robots.them.hp); var gr_hits0: int = g.hits
	g.fire(Vector3(0, 0, -1)); var gr_shot := gr_h0 - float(R.robots.them.hp); var gr_marked: bool = g.hits == gr_hits0 + 1
	pl.reset(0.0, 50.0, PI); pl.update(0.0, cam, 0.0); g.cooldown = 0.0; g.fire(Vector3(0, 0, 1)); var gr_own := float(R.robots.us.hp)
	pl.reset(0.0, -54.6, 0.0); pl.update(0.0, cam, 0.0); g.melee_cd = 0.0; var gr_h1 := float(R.robots.them.hp); g.melee_start(); g._melee_strike(); g.melee_on = false; var gr_jab := gr_h1 - float(R.robots.them.hp)
	pl.reset(20.0, 0.0, 0.0); pl.update(0.0, cam, 0.0); var gr_h2 := float(R.robots.them.hp)
	pr.bullet(Vector3(0, 5, -50), Vector3(0, 5, -58), 80.0, 20.0, 0.0, "us"); pr.bullet(Vector3(1, 6, -50), Vector3(1, 6, -58), 80.0, 20.0, 0.0, "them")
	for i in 20: pr.update(1.0 / 30.0)
	var gr_toy := gr_h2 - float(R.robots.them.hp); var gr_h3 := float(R.robots.them.hp)
	pr._explode({"kind": "grenade", "pos": Vector3(0, 5, -56.0), "vel": Vector3(0, 0, -1), "dmg": 100.0, "radius": 4.0}); var gr_on := gr_h3 - float(R.robots.them.hp); var gr_h4 := float(R.robots.them.hp)
	pr._explode({"kind": "grenade", "pos": Vector3(0, 5, -54.2), "vel": Vector3(0, 0, -1), "dmg": 100.0, "radius": 4.0}); var gr_by := gr_h4 - float(R.robots.them.hp)
	pl.reset(-7.0, -36.0, 0.0); pl.update(0.0, cam, 0.0); g.cooldown = 0.0; var gr_f0 := float(R.forts.them.hp); g.fire(Vector3(0, 0, -1)); var gr_wall := gr_f0 - float(R.forts.them.hp); var gr_f1 := float(R.forts.them.hp)
	pr._explode({"kind": "grenade", "pos": Vector3(-7, 2, -43.3), "vel": Vector3(0, 0, -1), "dmg": 100.0, "radius": 4.0}); var gr_fb := gr_f1 - float(R.forts.them.hp)
	check("anyone hits the robots and the fortresses at any time, their robot asleep too: your shot does half its damage to a robot (a quarter to a fortress, and your hit mark shows), the ruler half, our soldiers' rounds half, a blast all of it on the spot and less further off (half that to a fortress); nobody hurts his own side's (your shot at ours, their round at theirs)",
		absf(gr_shot - float(gr_w.dmg) * ModeRush.SMALL.robot) < 0.01 and gr_shot > 0.0 and gr_marked and gr_own == ModeRush.ROBOT_HP and absf(gr_jab - Weapons.MELEE_DMG * 0.5) < 0.01 and absf(gr_toy - 10.0) < 0.01
		and absf(gr_on - 100.0) < 0.01 and absf(gr_by - 50.0) < 0.01 and absf(gr_wall - float(gr_w.dmg) * ModeRush.SMALL.fort) < 0.01 and absf(gr_fb - 50.0) < 0.01 and float(R.forts.us.hp) == ModeRush.FORT_HP,
		[gr_shot, gr_marked, gr_own, gr_jab, gr_toy, gr_on, gr_by, gr_wall, gr_fb])
	# the toys, nobody of the other side about: they shoot the other side's robot, else its fortress, whichever they can see
	var gr_e: Enemies.Foe = tm.units("them")[0]; gr_e.pos = Vector3(0, 0, 38); gr_e.k.sight = ToyMatch.SIGHT; gr_e.k.erase("st_t"); var gr_st = R.spare_target(gr_e)
	var gr_a: Enemies.Foe = tm.units("us")[0]; gr_a.pos = Vector3(-7, 0, -30); gr_a.k.sight = ToyMatch.SIGHT; gr_a.k.erase("st_t"); var gr_st2 = R.spare_target(gr_a)
	gr_e.k.sight = 0.0; gr_a.k.sight = 0.0; gr_e.pos = Vector3(-44, 0, 30); gr_a.pos = Vector3(-40, 0, 30)
	check("a toy with nobody of the other side in sight shoots at the other side's robot (theirs through our gate at ours), else at its fortress",
		gr_st != null and ModeRush._box_dist(R.robots.us.box, gr_st) < 0.6 and gr_st2 != null and ModeRush._fort_dist(R.forts.them, gr_st2) < 0.6, [gr_st, gr_st2])
	# the robots' blows: a laser after a thin line shows where it will strike, foam missiles, a rocket fist; a stamp of the foot
	R.cmd(["front", "us"]); R.cmd(["front", "them"]); var gr_l0 := int(R.stats.lasers); var gr_fi0 := int(R.stats.fists)
	pl.reset(30.0, 0.0, 0.0); pl.invuln = 1e9; run.call(1.3); var gr_warn: bool = float(R.robots.us.charge) >= 0.0 and float(R.robots.us.charge) < ModeRush.LASER.charge and (R.robots.us.beams[0] as Node3D).visible
	run.call(8.0)
	check("at the bridge the two robots fight: lasers (a thin line first, where it will strike), foam missiles and rocket fists, each knocking the other about",
		gr_warn and int(R.stats.lasers) >= gr_l0 + 2 and int(R.stats.fists) >= gr_fi0 + 2 and float(R.robots.us.hp) < ModeRush.ROBOT_HP - 3000.0 and float(R.robots.them.hp) < ModeRush.ROBOT_HP - 3000.0 and R.phase == "play",
		[gr_warn, R.stats, R.robots.us.hp, R.robots.them.hp])
	var gr_rt: Dictionary = R.robots.them; var gr_rp: Vector3 = gr_rt.pos; var gr_ally: Enemies.Foe = tm.allies[2]; gr_ally.pos = gr_rp + Vector3(4.0, 0, 3.0); gr_ally.vel = Vector3.ZERO; var gr_ahp := gr_ally.hp
	var gr_vest: int = int(Store.save.items.vest); Store.save.items.vest = 0; pl.invuln = 0.0; pl.hp = Player.MAX_HP; pl.reset(gr_rp.x - 3.0, gr_rp.z + 4.5, 0.0); pl.vel = Vector3.ZERO
	R._stomp("them", gr_rt); var gr_hurt := Player.MAX_HP - pl.hp; var gr_thrown: bool = pl.vel.y > 3.0 and pl.vel.z > 0.0; var gr_pushed: bool = gr_ally.vel.length() > 3.0
	pl.hp = Player.MAX_HP; pl.pos.y = gr_rp.y + 1.2; pl.vel = Vector3.ZERO; R._stomp("them", gr_rt); var gr_jumped: bool = pl.hp == Player.MAX_HP
	Store.save.items.vest = gr_vest; pl.reset(30.0, 0.0, 0.0); pl.invuln = 1e9
	check("a stamp of its foot: whoever of the other side is near is hurt and thrown back (you three times what a toy takes); in the air you are not touched",
		absf(gr_hurt - ModeRush.STAMP.dmg * ModeRush.PLAYER_MUL) < 0.5 and gr_thrown and gr_ally.hp < gr_ahp and gr_pushed and gr_jumped, [gr_hurt, gr_thrown, gr_ahp, gr_ally.hp, gr_pushed, gr_jumped])
	R.cmd(["hurt", "them", "robot", 99999])
	check("their robot down: it topples over (its box gone), the win a moment later", R.robots.them.state == "down" and R.robots.them.box == null and R.phase == "end" and R.winner == "us" and not gm.ended)
	run.call(ModeRush.END_T + 0.3)
	check("...a win", gm.ended and gm.result == "clear")
	# a side whose robot is up has no use for batteries; with both up none come down
	gm.begin(9); tm = gm.tm; R = tm.mode; pl.invuln = 1e9
	for u in tm.units("us") + tm.units("them"): u.speed = 0.0
	R.cmd(["give", "us", "3"]); R._drop(); var gr_b: Dictionary = R.batteries[R.batteries.size() - 1]; R._land(gr_b, (gr_b.land as Vector3).y)
	pl.reset(gr_b.pos.x + 1.0, gr_b.pos.z, 0.0); pl.pos.y = gr_b.pos.y; run.call(1.5)
	check("our robot up: none of ours pulls a battery free (you neither)", R.carry == null and gr_b.state == "ground" and float(gr_b.pull) == 0.0, [gr_b.state, gr_b.pull])
	R.cmd(["give", "them", "3"]); var gr_n := R.batteries.size(); R.drop_t = 0.1; run.call(1.0)
	check("both robots up: no more batteries come down", R.batteries.size() == gr_n and R.robots.them.state == "wake")
	var gr_close: Array = []
	for gr_cr in w.crates:
		if gr_cr.dead or gr_cr.get("wall", false): continue
		for gr_t: String in ["us", "them"]:
			var gr_l: Array = ModeRush.LANE[gr_t]
			for gr_i in gr_l.size() - 1:
				if ToyMatch._seg_d(Vector2(gr_cr.x, gr_cr.z), Vector2(gr_l[gr_i].x, gr_l[gr_i].z), Vector2(gr_l[gr_i + 1].x, gr_l[gr_i + 1].z)) < 5.5: gr_close.push_back([gr_cr.x, gr_cr.z])
	check("no toy box stands on the robots' ways out (it would be crushed)", gr_close.is_empty(), gr_close)
	# ---- the train escort ----
	Store.settings.toyMode = "escort"; gm.begin(9); tm = gm.tm; var E: ModeEscort = tm.mode; pl.invuln = 1e9
	check("train escort: six of ours by the train on the carpet and two robots, twelve of theirs (three snipers up on the bookshelf and the wardrobe) and two robots", tm.allies.size() == 8 and en.list.size() == 14 and en.list.filter(func(e): return e.k.job == "nest" and e.pos.y >= 19.9).size() == 3)
	var bad_e := _walk_edges(tm)
	check("train escort: every way can be walked, up the spiral to the desk and down", bad_e.is_empty(), bad_e)
	check("the track: from the carpet's station through the tunnel under the bed, round the spiral, on along the desk (about 316 m); the spiral takes it 9 m up",
		absf(E.total - 316.6) < 1.0 and E.at(0.0).distance_to(Vector3(-38, 0, 52)) < 0.01 and absf(E.at(E.total).y - 9.0) < 0.01 and E.at(120.0).x == 28.0 and absf(E.at(120.0).z) < 30.0, [E.total, E.at(120.0)])
	for u in tm.units("us") + tm.units("them"): u.speed = 0.0; u.pos.x += 200.0 if false else 0.0
	for u in tm.units("us"): u.pos = Vector3(-60, 0, 60) + Vector3(randf(), 0, randf()); u.g.position = u.pos
	for u in tm.units("them"):
		if u.k.job != "nest": u.pos = Vector3(-50, 9, 0) + Vector3(randf(), 0, randf()); u.g.position = u.pos
	var wp := E.wagon_pos(); pl.reset(wp.x, wp.z + 4.0, 0.0); var d0 := E.d
	run.call(2.0)
	check("one of us beside it and none of them: it goes (1.6 m/s)", absf((E.d - d0) / 2.0 - ModeEscort.SPEED) < 0.15, (E.d - d0) / 2.0)
	var foe: Enemies.Foe = tm.units("them").filter(func(e): return e.k.job != "nest")[0]; wp = E.wagon_pos(); foe.pos = wp + Vector3(0, 0, -5); foe.g.position = foe.pos
	var d1 := E.d; run.call(1.0)
	check("one of them beside it too: it stands", absf(E.d - d1) < 0.01 and E.near_them >= 1)
	foe.pos = Vector3(-50, 9, 2); pl.pos = Vector3(-60, 0, 30); var d2 := E.d; run.call(ModeEscort.BACK_AFTER + 2.0)
	check("left alone it rolls back after %d s (half a metre a second)" % int(ModeEscort.BACK_AFTER), E.d < d2 - 0.6 and E.d > d2 - 1.5, d2 - E.d)
	# riding the wagon, the ammo box, a checkpoint
	E.cmd(["at", "150"]); wp = E.wagon_pos(); pl.reset(wp.x, wp.z, 0.0); pl.pos.y = wp.y + 0.46; pl.vel = Vector3.ZERO; pl.update(1.0 / 30.0, cam, 0.0)
	var p_on := pl.pos; var t0 := E.time_left; var m4: int = Store.save.money
	g.wstate.rifle.reserve = 0; run.call(4.0)
	check("you on the wagon go with it (stood behind its block walls)", pl.pos.distance_to(p_on) > 4.0 and absf(pl.pos.y - (E.wagon_pos().y + 0.45)) < 0.2, pl.pos.distance_to(p_on))
	check("past the corner after the tunnel: checkpoint 1, more time, paid", E.cp == 1 and E.time_left > t0 and Store.save.money == m4 + (0 if gm.replay else ModeEscort.CP_PAY * Store.PAY))
	check("by the ammo box on the wagon every gun fills up", float(g.wstate.rifle.reserve) == float(Custom.weapon("rifle").reserve))
	# traps
	pl.pos = Vector3(-60, 0, 30); E.cmd(["at", "60"]); E.idle_t = 0.0; wp = E.wagon_pos(); pl.reset(wp.x, wp.z - 3.0, 0.0)
	E.cmd(["trap", "tack", str(E.d + ModeEscort.ENGINE_AHEAD + 5.0)]); E.cmd(["trap", "mouse", str(E.d + ModeEscort.ENGINE_AHEAD + 8.5)])
	check("their traps lie on the track ahead: thumbtacks and a mousetrap", E.traps.size() == 2)
	run.call(2.0); var slow: bool = E.slow_t > 0.0
	run.call(6.0); var stopped: bool = E.stop_t > 0.0 or E.state().stop > 0.0
	check("the train crawls over the thumbtacks, and the mousetrap stops it dead", slow and (stopped or E.traps.is_empty()), [slow, E.stop_t])
	E.cmd(["trap", "mouse", str(E.d + 30.0)]); var tr: Dictionary = E.traps[E.traps.size() - 1]
	w.damage_crate(tr.rec, 200.0, tr.pos)
	check("a trap shot to bits is gone", tr.dead and E.traps.filter(func(t): return not t.dead).size() < E.traps.size() + 1 and not Phys.colliders.has(tr.rec.b))
	E.cmd(["at", str(E.total)]); run.call(0.2)
	check("the engine at the terminal: a win", gm.ended and gm.result == "clear")
	gm.begin(9); tm = gm.tm; E = tm.mode; pl.invuln = 1e9; pl.pos = Vector3(-60, 0, 30)
	for u in tm.units("us"): u.pos = Vector3(60, 0, -60); u.speed = 0.0
	E.time_left = 0.3; run.call(1.0)
	check("out of time with nobody of ours by the train: a loss", gm.ended and gm.result == "lost")
	# ---- bedtime ----
	Store.settings.toyMode = "freeze"; gm.begin(9); tm = gm.tm; var F: ModeFreeze = tm.mode; pl.invuln = 1e9
	check("bedtime: five of ours and two robots, eleven of theirs and two robots; the south wall has the room's door, and the hall behind it", tm.allies.size() == 7 and en.list.size() == 13 and F.door != null and F.giant != null)
	var bad_f := _walk_edges(tm)
	check("bedtime: every way can be walked", bad_f.is_empty(), bad_f)
	pl.reset(-20.0, 40.0, 0.0); pl.update(0.0, cam, 0.0)
	# (who is slow to notice is drawn as the footsteps begin: those draws the same every run, one toy in fifteen slow with
	# them. Where the fights before leave the random numbers is not the same on every machine, and one time in forty that
	# was five slow ones, more than the check below allows for)
	seed(5163); F.cmd(["visit"]); run.call(0.2)
	check("footsteps, the knob turns, an alarm: the warning", F.phase == "warn" and F.visits == 1)
	run.call(ModeFreeze.WARN + ModeFreeze.OPEN + 0.1)
	check("three seconds later the door is open and the owner leans in to look", F.phase == "look" and F.door.rotation.y < -1.5 and F.giant.rotation.x < -0.5 and w.toy.train_hold)
	var held_n := (tm.units("us") + tm.units("them")).filter(func(u): return F.hold(u)).size(); var all_n := (tm.units("us") + tm.units("them")).size()
	check("the toys keep still once they have heard it (now and then one is slow to)", held_n >= all_n - 4 and held_n > 0, [held_n, all_n])
	var box_us := int(F.boxed.us); var sc_them := int(tm.score.them)
	pl.in_f = 1.0; run.call(1.0); pl.in_f = 0.0
	check("you move while it looks: caught", F._is_caught(pl) or pl.out)
	run.call(1.5)
	check("the hand comes down and picks you up", pl.out and (pl.held or int(F.boxed.us) > box_us))
	run.call(4.0)
	check("...into the toy box: out of the fight, a point to them", pl.out and not pl.held and int(F.boxed.us) == box_us + 1 and int(tm.score.them) >= sc_them + 1 and absf(absf(pl.pos.x) - 47.0) < 3.0, [pl.pos, F.boxed])
	for i in roundi((ModeFreeze.BOX_BACK_YOU + 4.0) / 0.5):   # (no new visit meanwhile: coming back while it looks in would be another catch)
		if F.phase == "calm": F.next_t = 999.0
		run.call(0.5)
	check("...back at your base a long while later", not pl.out and pl.pos.z > 30.0 and pl.pos.x < 0.0, pl.pos)
	# back at your base in the middle of a look: it sees you where you are now (not where you were when it looked in), so standing still is safe
	for i in 20:
		if F.grab == null and F.caught.is_empty(): break
		run.call(0.5)
	F.phase = "calm"; F.caught.clear(); pl.reset(-20.0, 0.0, 0.0); pl.update(0.0, cam, 0.0); F.cmd(["look"])
	# (everyone else keeping still, as they are by the time it looks in for real: the shortcut to the look skips the four
	# seconds of footsteps they stop in, and one of ours still walking about could bump into you there: shoved, you had moved)
	for u in tm.units("us") + tm.units("them"): u.k.freeze_at = 0.0; u.k.erase("can_at"); u.k.slip = Vector2.ZERO; u.k.slip_t = 0.0
	run.call(0.1)
	var lk_on: bool = F.phase == "look"; pl.out = true; tm.down_t = 0.0; tm._player_back(); run.call(1.5)
	check("bedtime: back at your base while it looks in (40 m from where it first saw you), standing still: not caught", lk_on and not F._is_caught(pl) and not pl.out and not pl.held, [lk_on, F._is_caught(pl), pl.pos])
	# a toy of theirs moving while it looks is boxed: a point to us (everyone else keeping still: no soda on the floor or in the air, nobody still sliding)
	for i in 20:
		if F.grab == null: break
		run.call(0.5)
	for q in F.puddles + F.flying: (q.node as Node3D).queue_free()
	F.puddles.clear(); F.flying.clear()
	F.phase = "calm"; F.caught.clear(); F.cmd(["look"])
	for u in tm.units("us") + tm.units("them"): u.k.freeze_at = 0.0; u.k.erase("can_at"); u.k.slip = Vector2.ZERO; u.k.slip_t = 0.0
	var mover: Enemies.Foe = tm.units("them")[0]; mover.k.freeze_at = 99.0; mover.speed = 6.0; mover.k.hot = mover.pos + Vector3(8, 0, 0); mover.k.hot_t = 99.0
	var sc_us := int(tm.score.us); var bx_them := int(F.boxed.them); tm.queue.clear(); var mv_t := 0.0
	while mv_t < 30.0 and (en.list.has(mover) or (F.grab != null and F.grab.get("unit") == mover)): run.call(0.5); mv_t += 0.5   # (the hand takes them one at a time: off the field when it is picked up, counted when it is dropped in the box)
	check("one of theirs that moves while it looks goes into the box: off the field, a point to us (a point for every one of theirs boxed)",
		not en.list.has(mover) and int(F.boxed.them) >= bx_them + 1 and int(tm.score.us) - sc_us == int(F.boxed.them) - bx_them, [F.boxed, tm.score, mv_t])
	check("...and back on their side after a long wait", tm.queue.any(func(q): return q.team == "them" and float(q.t) > ModeFreeze.BOX_BACK - 3.0))
	# soda cans: whoever is in the puddle slides about
	for i in 20:
		if F.grab == null: break
		run.call(0.5)
	F.phase = "calm"; F.phase_t = 0.0; F.next_t = 999.0; F.visit_t = 0.0; tm.down_t = 0.0; pl.reset(-20.0, 30.0, 0.0); pl.invuln = 1e9; pl.update(0.0, cam, 0.0); cam.rotation = Vector3(-0.3, 0.0, 0.0); cam.position = pl.pos + Vector3(0, 1.62, 0)
	var cans0 := F.cans; var thrown := F.throw_can(); run.call(2.0)
	var vic: Enemies.Foe = tm.units("them")[0]; vic.speed = 0.0
	if not F.puddles.is_empty(): vic.pos = F.puddles[0].pos; vic.g.position = vic.pos
	var vp := vic.pos; run.call(1.0)
	check("a soda can: thrown, it bursts and the floor there gets slippery; a toy in it slides about", thrown and F.cans == cans0 - 1 and F.puddles.size() == 1 and vic.pos.distance_to(vp) > 0.8, [F.puddles.size(), vic.pos.distance_to(vp)])
	tm.score.us = ModeFreeze.TARGET; run.call(0.1)
	check("bedtime: the first side to %d points wins" % ModeFreeze.TARGET, gm.ended and gm.result == "clear")
	# back to the sweep for whatever follows
	Store.settings.toyMode = "sweep"; Store.save.money = money0; Store.save.best = best0; pl.in_f = 0.0
	gm.begin(9); check("the sweep again: the hundred toys, no team mode", gm.tm == null and en.list.size() == 100)

## a mode's floor ways, driven by one of its robots (its own width): every one can be driven, end to end, on the floor
func _walk_floor(tm: ToyMatch) -> Array:
	var u: Enemies.Foe = tm.units("us").filter(func(a): return a.type == "rc")[0]; var bad: Array = []; var p0 := u.pos
	for a in tm.adj_floor:
		var pa: Vector3 = tm.nodes[a]
		if pa.y >= 0.5 or Phys.collide_at(pa.x, 0.05, pa.z, u.R, u.H) != null: bad.push_back("node " + a); continue
		for ed: Array in tm.adj_floor[a]:
			var pb: Vector3 = tm.nodes[ed[0]]; u.pos = pa; u.vy = 0.0; u.vel = Vector3.ZERO; var ok := false
			for i in roundi((float(ed[1]) / 3.4 + 6.0) * 30.0):
				var d := Vector2(pb.x - u.pos.x, pb.z - u.pos.z)
				if d.length() < 1.0: ok = true; break
				var dn := d.normalized(); tm._move(u, dn.x * 3.4, dn.y * 3.4, 1.0 / 30.0)
			if not ok or u.pos.y > 0.5: bad.push_back("%s>%s at %s" % [a, ed[0], str(u.pos.snapped(Vector3.ONE * 0.1))])
	u.pos = p0; u.g.position = p0
	return bad

## the wind-up robots of the team modes (1.46.0): two a side in each of the three; on the floor only (they cannot climb);
## each side's in its colours; they fight for their side (a blaster, missiles and a bomb, ramming, a battery that bursts as
## they fall) and share their battery with their side's toys; the bedtime's rules are theirs too
func _team_bots(gm: Game, en: Enemies, pl: Player, g: Guns, pr: Proj, w: World, cam: Camera3D) -> void:
	var run := func(sec: float) -> void: _tick(gm, en, pl, g, pr, w, cam, sec)
	var money0: int = Store.save.money; var best0: Dictionary = (Store.save.best as Dictionary).duplicate()
	var bots_of := func(tm0: ToyMatch, team: String) -> Array: return tm0.units(team).filter(func(u): return u.type == "rc")
	var free_at := func(p: Vector3) -> bool: return absf(p.y) < 0.05 and absf(Phys.ground_at(p.x, 1.0, p.z, 0.6)) < 0.05 and Phys.collide_at(p.x, 0.05, p.z, 0.7, 2.1) == null
	# ---- two a side in each mode: at their side's base on the floor, in their side's colours ----
	var per := {}; var bad := []; var tints := {}; var walk_bad := {}; var conn := {}
	for kk: String in ["rush", "escort", "freeze"]:
		Store.settings.toyMode = kk; gm.begin(9); var tm0: ToyMatch = gm.tm
		var us_b: Array = bots_of.call(tm0, "us"); var th_b: Array = bots_of.call(tm0, "them")
		per[kk] = [us_b.size(), th_b.size()]
		for u: Enemies.Foe in us_b + th_b:
			var ours: bool = str(u.k.team) == "us"; tints[str(u.k.tint)] = true
			if not free_at.call(u.pos): bad.push_back([kk, u.k.team, "spawn", u.pos])
			if u.hp != (ToyMatch.ALLY_HP if ours else 90.0) or u.max_hp != u.hp: bad.push_back([kk, u.k.team, "hp", u.hp, u.max_hp])
			if not (str(u.k.tint) in (["3d7dca", "1d4ed8"] if ours else ["e63946", "c1121f"])): bad.push_back([kk, u.k.team, "tint", u.k.tint])
			if str(u.k.job) != "bot" or str(u.k.gun) != "blaster" or not u.k.has("bot"): bad.push_back([kk, u.k.team, "job", u.k.job, u.k.gun])
			if ours == en.list.has(u) or ours != tm0.allies.has(u): bad.push_back([kk, u.k.team, "list"])
			if u.bar.color != (HpBar.OURS if ours else Enemies.BAR_RED): bad.push_back([kk, u.k.team, "bar"])
		# the floor's ways, as a robot has them: each can be driven by one, and they all hang together
		walk_bad[kk] = _walk_floor(tm0)
		var reach := {}; var todo: Array = [tm0.nearest_node(us_b[0].pos, true)]
		while not todo.is_empty():
			var n: String = todo.pop_back()
			if reach.has(n): continue
			reach[n] = true
			for ed: Array in tm0.adj_floor.get(n, []): todo.push_back(ed[0])
		conn[kk] = [reach.size(), tm0.adj_floor.size(), tm0.adj_floor.keys().all(func(n): return (tm0.nodes[n] as Vector3).y < 0.5), tm0.nearest_node(th_b[0].pos, true) in reach]
	var warm_ok: bool = ["3d7dca", "1d4ed8", "e63946", "c1121f"].all(func(t): return RaceArt._meshes.has("bot_lower_%s_1" % t) and RaceArt._meshes.has("bot_chest_%s_1" % t))
	check("the team modes' wind-up robots (1.46.0): two a side in each of the three, at their side's base on the floor; theirs a robot's 90 strong in reds, ours an ally's 130 in blues, both with a robot's blaster; ours on our side's list with our blue bar; both sides' colours made ready as the room starts",
		bad.is_empty() and per == {"rush": [2, 2], "escort": [2, 2], "freeze": [2, 2]} and tints.size() == 4 and warm_ok, [per, bad, tints.keys(), warm_ok])
	check("a robot's ways in each mode are the floor's only, every one wide enough for its body to drive, and they hang together (from our base to theirs)",
		walk_bad.values().all(func(b): return (b as Array).is_empty()) and conn.values().all(func(c): return c[0] == c[1] and c[1] >= 15 and c[2] and c[3]), [walk_bad, conn])
	# ---- the battery rush ----
	Store.settings.toyMode = "rush"; gm.begin(9); var tm: ToyMatch = gm.tm; var R: ModeRush = tm.mode; pl.invuln = 1e9; pl.reset(-40.0, 58.0, 0.0)
	for u in tm.units("us") + tm.units("them"): u.speed = 0.0; u.k.sight = 0.0
	var z_n: Vector3 = tm.nodes.z_n; var x_n: Vector3 = tm.nodes.x_n
	# (and one it gets by: under the block bridge, between its towers of blocks)
	var gate := [(tm.adj.z_n as Array).any(func(ed): return ed[0] == "x_n"), not (tm.adj_floor.get("z_n", []) as Array).any(func(ed): return ed[0] == "x_n"), not tm.clear_for(z_n, x_n, ToyMatch.BOT_BODY),
		tm.clear_for(Vector3(-11, 0, 10), Vector3(-11, 0, -10), ToyMatch.BOT_BODY), not tm.clear_for(Vector3(-6, 0, 10), Vector3(-6, 0, -10), ToyMatch.BOT_BODY)]
	check("a way past a post that a soldier slips by but a robot's body would not (the north fort's gate post) is not one of a robot's ways; under the bridge it gets by between the towers of blocks, not through one",
		gate.all(func(b): return b), gate)
	var rg_bad := []
	for u: Enemies.Foe in bots_of.call(tm, "us") + bots_of.call(tm, "them"):
		var gl: Dictionary = R.goal(u)
		if (gl.at as Vector3).distance_to(ModeRush.BOT_POST[str(u.k.team)][int(u.k.spawn_opts.idx) % 2]) > 0.01: rg_bad.push_back([u.k.team, gl.at])
	var ub0: Enemies.Foe = bots_of.call(tm, "us")[0]; var idx0 := int(ub0.k.spawn_opts.idx) % 2
	var cr: Enemies.Foe = tm.units("them").filter(func(u): return u.type == "soldier")[0]
	cr.pos = ub0.pos + Vector3(4.0, 0.0, -12.0); cr.k.carrying = {"test": true}
	var chase_ok: bool = ((R.goal(ub0).at as Vector3)).distance_to(tm.feet(cr)) < 0.01
	cr.pos = Vector3(-14.0, 9.0, 0.0); var high_ok: bool = ((R.goal(ub0).at as Vector3)).distance_to(ModeRush.BOT_POST.us[idx0]) < 0.01
	cr.k.carrying = null
	R.cmd(["wake", "us"])
	var siege_ok: bool = bots_of.call(tm, "us").all(func(u): return ((R.goal(u).at as Vector3)).distance_to(ModeRush.BOT_SIEGE.them[int(u.k.spawn_opts.idx) % 2]) < 0.01)
	var th_post: bool = bots_of.call(tm, "them").all(func(u): return ((R.goal(u).at as Vector3)).distance_to(ModeRush.BOT_POST.them[int(u.k.spawn_opts.idx) % 2]) < 0.01)
	var spots_ok: bool = (ModeRush.BOT_POST.us + ModeRush.BOT_POST.them + ModeRush.BOT_SIEGE.us + ModeRush.BOT_SIEGE.them + ModeRush.BOT_SPAWN.us + ModeRush.BOT_SPAWN.them).all(func(p): return free_at.call(p))
	check("battery rush: the robots hold the middle of the room on the floor, off the giant robots' way; one of ours goes after a carrier of theirs on the floor (not one up on the bridge: it cannot climb); our giant robot awake, ours make for their gate, theirs stay; every one of those places has room for a robot",
		rg_bad.is_empty() and chase_ok and high_ok and siege_ok and th_post and spots_ok, [rg_bad, chase_ok, high_ok, siege_ok, th_post, spots_ok])
	gm.begin(9); tm = gm.tm; R = tm.mode; pl.invuln = 1e9; pl.reset(-40.0, 58.0, 0.0)
	for u in tm.units("us") + tm.units("them"): u.speed = 0.0; u.k.sight = 0.0
	R._drop(); var rb: Dictionary = R.batteries[R.batteries.size() - 1]; R._land(rb, (rb.land as Vector3).y)
	var ubb: Enemies.Foe = bots_of.call(tm, "us")[0]; ubb.pos = Vector3(rb.pos.x + 1.0, rb.pos.y, rb.pos.z); ubb.g.position = ubb.pos
	run.call(2.5)
	var jobs_ok: bool = (bots_of.call(tm, "us") + bots_of.call(tm, "them")).all(func(u): return str(u.k.job) == "bot" and u.k.carrying == null)
	check("battery rush: a robot never carries a battery: one of ours by one on the ground does not pull it free, and none is sent for one", rb.state == "ground" and float(rb.pull) == 0.0 and R.carry == null and jobs_ok, [rb.state, rb.pull, jobs_ok])
	var lg_ok := true
	for md: ToyMode in [ModeRush.new(), ModeEscort.new(), ModeFreeze.new()]:
		var lg: Array = md.legend()
		if not lg.any(func(it): return str(it[1]) == "c77dff" and str(it[2]).contains("태엽 로봇")) or not md.brief().contains("태엽 로봇 2"): lg_ok = false
	var vt: Enemies.Foe = bots_of.call(tm, "them")[0]
	check("on the map theirs are violet (blue would read as ours), and each mode's legend and briefing tell of the robots", TacMap.enemy_color(vt) == Color("c77dff") and lg_ok)
	# ---- the train escort ----
	Store.settings.toyMode = "escort"; gm.begin(9); tm = gm.tm; var E: ModeEscort = tm.mode; pl.invuln = 1e9; pl.reset(-60.0, 30.0, 0.0)
	for u in tm.units("us") + tm.units("them"): u.speed = 0.0; u.k.sight = 0.0
	var eg_bad := []; var foot := float(E.cum[3])
	for dd: float in [0.0, foot * 0.1, foot * 0.2, foot * 0.3, foot * 0.4, foot * 0.5, foot * 0.6, foot * 0.7, foot * 0.8, foot * 0.9, foot - 2.5, foot - 1.0, foot + 20.0, E.total - 10.0]:
		E.cmd(["at", str(dd)]); var wp := E.wagon_pos(); var hd := E.heading(E.d); var fwd := Vector2(sin(hd), cos(hd))
		for u: Enemies.Foe in bots_of.call(tm, "us") + bots_of.call(tm, "them"):
			var t: String = u.k.team; var at: Vector3 = E.goal(u).at; var rel := Vector2(at.x - wp.x, at.z - wp.z)
			if E.d >= foot - 2.0:
				if at.distance_to(ModeEscort.BOT_HOLD[t][int(u.k.spawn_opts.idx) % 2]) > 0.01: eg_bad.push_back([snappedf(dd, 0.1), t, "hold", at])
			elif not free_at.call(at): eg_bad.push_back([snappedf(dd, 0.1), t, "no room", at])
			elif t == "us" and rel.length() > ModeEscort.PUSH_R + 0.01: eg_bad.push_back([snappedf(dd, 0.1), t, "far", rel.length()])
			elif t == "them" and rel.dot(fwd) < 3.9: eg_bad.push_back([snappedf(dd, 0.1), t, "not ahead", rel.dot(fwd)])
	var holds_ok: bool = (ModeEscort.BOT_HOLD.us + ModeEscort.BOT_HOLD.them + ModeEscort.BOT_SPAWN.us + ModeEscort.BOT_SPAWN.them).all(func(p): return free_at.call(p))
	check("train escort: ours drive beside the train (near enough to push it), theirs before it, on the floor wherever it goes, under the bed too; once it climbs the spiral both wait at its foot (they cannot climb); every place has room for a robot",
		eg_bad.is_empty() and holds_ok, [eg_bad.slice(0, 6), holds_ok])
	# ---- the bedtime: where they go, how they fight ----
	Store.settings.toyMode = "freeze"; gm.begin(9); tm = gm.tm; var F: ModeFreeze = tm.mode; pl.invuln = 1e9; F.next_t = 999.0; pl.reset(-40.0, 58.0, 0.0)
	var sp := {}
	for u in tm.units("us") + tm.units("them"): sp[u] = u.speed; u.speed = 0.0; u.k.sight = 0.0
	var fz_bad := []; var high_soldier := false
	for i in 40:
		for u: Enemies.Foe in tm.units("us") + tm.units("them"):
			u.k.hot_t = 0.0; var fat: Vector3 = F.goal(u).at
			if u.type == "rc" and not ModeFreeze.FLOOR_HOT.has(fat): fz_bad.push_back(fat)
			if u.type != "rc" and fat.y > 0.5: high_soldier = true
	check("bedtime: a robot is sent only to the room's spots on the floor (a soldier to any, up on the furniture too); each of those has room for a robot",
		fz_bad.is_empty() and high_soldier and ModeFreeze.FLOOR_HOT.all(func(p): return free_at.call(p) and ModeFreeze.HOT.has(p)) and ModeFreeze.HOT.filter(func(p): return p.y < 0.5).size() == ModeFreeze.FLOOR_HOT.size()
		and (ModeFreeze.BOT_SPAWN.us + ModeFreeze.BOT_SPAWN.them).all(func(p): return free_at.call(p)), fz_bad.slice(0, 4))
	var dv: Enemies.Foe = bots_of.call(tm, "us")[0]; var tv: Enemies.Foe = bots_of.call(tm, "them")[0]
	var ally: Enemies.Foe = tm.units("us").filter(func(u): return u.type == "soldier")[0]; var foe: Enemies.Foe = tm.units("them").filter(func(u): return u.type == "soldier")[0]
	var put := func(u: Enemies.Foe, p: Vector3) -> void: u.pos = p; u.vel = Vector3.ZERO; u.g.position = p
	var c := Vector3(-6.0, 0.0, 10.0)
	# its blaster: ours blue bolts, theirs green, each its side's
	var nb := pr.list.size(); tm._shot_at(dv, dv.pos + Vector3(0, 1, -10), ToyMatch.GUNS.blaster); tm._shot_at(tv, tv.pos + Vector3(0, 1, 10), ToyMatch.GUNS.blaster)
	var b1: Dictionary = pr.list[pr.list.size() - 2]; var b2: Dictionary = pr.list[pr.list.size() - 1]
	check("a robot's blaster bolt is its side's: ours blue (it hits theirs), theirs the film's green",
		pr.list.size() == nb + 2 and b1.team == "us" and b1.gun == "blaster" and b2.team == "them" and b2.gun == "blaster" and (b1.m as MeshInstance3D).material_override == pr._bolt_mat(true)
		and (b2.m as MeshInstance3D).material_override == pr._bolt_mat(false) and pr._bolt_mat(true) != pr._bolt_mat(false))
	pr.clear()
	# a blast of ours (a robot's bomb or missile) hurts theirs and never you nor ours; one of theirs, you and ours
	pl.invuln = 0.0; pl.reset(c.x, c.z + 2.0, 0.0); pl.hp = Player.MAX_HP; put.call(ally, c + Vector3(1.5, 0, -1.2)); put.call(foe, c + Vector3(-1.5, 0, -1.2))
	var hp := [pl.hp, ally.hp, foe.hp]; pr.toy_blast(c + Vector3(0, 0.5, 0), 4.0, 30.0, [0.5, 1.0, 0.4], "us"); var by_us := [pl.hp - hp[0], ally.hp - hp[1], foe.hp - hp[2]]
	hp = [pl.hp, ally.hp, foe.hp]; pr.toy_blast(c + Vector3(0, 0.5, 0), 4.0, 30.0, [0.5, 1.0, 0.4], "them"); var by_them := [pl.hp - hp[0], ally.hp - hp[1], foe.hp - hp[2]]
	check("a blast of our robot's hurts only theirs (never you, never ours); one of theirs hurts you and ours, never their own", by_us[0] == 0.0 and by_us[1] == 0.0 and by_us[2] < 0.0 and by_them[0] < 0.0 and by_them[1] < 0.0 and by_them[2] == 0.0, [by_us, by_them])
	# its battery bursting as it falls: the same, by its side
	put.call(dv, c); pl.hp = Player.MAX_HP; hp = [pl.hp, ally.hp, foe.hp]; en.toys.rc_burst(dv); var bu_us := [pl.hp - hp[0], ally.hp - hp[1], foe.hp - hp[2]]
	put.call(tv, c); hp = [pl.hp, ally.hp, foe.hp]; en.toys.rc_burst(tv); var bu_them := [pl.hp - hp[0], ally.hp - hp[1], foe.hp - hp[2]]
	check("a robot's battery bursting as it falls: one of ours sparks theirs only; one of theirs sparks you and ours", bu_us[0] == 0.0 and bu_us[1] == 0.0 and bu_us[2] < 0.0 and bu_them[0] < 0.0 and bu_them[1] < 0.0 and bu_them[2] == 0.0, [bu_us, bu_them])
	pl.invuln = 1e9; pl.hp = Player.MAX_HP
	# where a missile of ours goes off: by any of theirs it meets, not by ours
	check("a missile of ours goes off by one of theirs it meets, not by one of ours", tm.body_near(foe.pos + Vector3(0, 1.0, 0), "them", 0.5) and not tm.body_near(foe.pos + Vector3(0, 1.0, 0), "us", 0.5) and tm.body_near(ally.pos + Vector3(0, 1.0, 0), "us", 0.5))
	# ramming: flat out into one of theirs, a blow by how fast it goes (10 to 25) and a shove, then it backs off
	put.call(dv, c); dv.yaw = 0.0; put.call(foe, c + Vector3(0, 0, 1.2)); foe.hp = foe.max_hp; dv.k.v = ToyFoes.RC_TOP; dv.k.back_t = 0.0
	var rammed: bool = tm._ram(dv, foe); var ram_hit := foe.max_hp - foe.hp
	put.call(tv, c + Vector3(6, 0, 0)); tv.yaw = 0.0; put.call(ally, c + Vector3(6, 0, 1.2)); ally.hp = ally.max_hp; tv.k.v = ToyFoes.RC_TOP * 0.5; tv.k.back_t = 0.0
	var rammed2: bool = tm._ram(tv, ally); var ram_hit2 := ally.max_hp - ally.hp
	put.call(tv, c + Vector3(12, 0, 0)); tv.k.v = 4.0; tv.k.back_t = 0.0; put.call(ally, c + Vector3(12, 0, 1.2)); var slow: bool = tm._ram(tv, ally)
	check("ramming: one of ours flat out into one of theirs, 25 and a shove, and it backs off; one of theirs at half speed into one of ours, 17.5; too slow, no ram",
		rammed and absf(ram_hit - 25.0 * dv.dmg_mul) < 0.01 and foe.vel.z > 0.0 and float(dv.k.back_t) > 0.0 and rammed2 and absf(ram_hit2 - 17.5 * tv.dmg_mul) < 0.01 and not slow, [ram_hit, ram_hit2, slow])
	# its battery shared: our toys by one of our robots shoot 1.4 times as fast (theirs by it do not; the robot itself does not)
	put.call(dv, c); put.call(tv, c + Vector3(40, 0, 0)); put.call(ally, c + Vector3(0, 0, ToyFoes.SHARE_R * 0.5)); put.call(foe, c + Vector3(0, 0, -ToyFoes.SHARE_R * 0.5))
	ally.k.share_at = -1.0; foe.k.share_at = -1.0; var sh_a := tm.share(ally); var sh_f := tm.share(foe); var sh_b := tm.share(dv)
	put.call(dv, c + Vector3(0, 0, -ToyFoes.SHARE_R * 2.0)); ally.k.share_at = -1.0; var sh_far := tm.share(ally)
	check("a robot shares its battery: our soldier by one of our robots shoots %.1f times as fast; theirs by it, and one of ours out of its reach, as ever; the robot itself as it does" % ToyFoes.SHARE_MUL,
		sh_a == ToyFoes.SHARE_MUL and sh_f == 1.0 and sh_b == 1.0 and sh_far == 1.0, [sh_a, sh_f, sh_b, sh_far])
	# on its treads to where it is sent: from our base to the middle of the room
	for u in tm.units("us") + tm.units("them"): u.k.slip = Vector2.ZERO; u.k.slip_t = 0.0
	put.call(dv, ModeFreeze.BOT_SPAWN.us[0]); dv.speed = sp[dv]; dv.k.hot = ModeFreeze.FLOOR_HOT[0]; dv.k.hot_t = 999.0; dv.k.path = []; dv.k.gat = null
	var dv0 := dv.pos; run.call(16.0)
	check("a robot of ours on its treads from our base to where it is sent, across the room on the floor", Vector2(dv.pos.x - dv.k.hot.x, dv.pos.z - dv.k.hot.z).length() < 3.5 and dv.pos.y < 0.1 and dv0.distance_to(dv.pos) > 30.0, [dv0, dv.pos, dv.k.get("unstick", 0)])
	# the owner looks in: a robot keeps still as the toys do (and is not caught); one that moves is boxed, a point to the other side
	F.phase = "calm"; F.caught.clear(); F.cmd(["look"])
	for u in tm.units("us") + tm.units("them"): u.k.freeze_at = 0.0; u.k.erase("can_at"); u.k.slip = Vector2.ZERO; u.k.slip_t = 0.0
	dv.speed = sp[dv]; dv.k.hot = ModeFreeze.FLOOR_HOT[3]; dv.k.hot_t = 999.0
	tv.speed = sp[tv]; put.call(tv, ModeFreeze.BOT_SPAWN.them[0]); tv.k.freeze_at = 99.0; tv.k.hot = tv.pos + Vector3(8, 0, 0); tv.k.hot_t = 999.0; tv.k.path = []; tv.k.gat = null
	F.ref[tv] = tv.pos; var dvp := dv.pos; var sc_us := int(tm.score.us); var bx_them := int(F.boxed.them); tm.queue.clear()
	run.call(2.5)
	var dv_still: bool = dv.pos.distance_to(dvp) < 0.05 and not F._is_caught(dv) and F.hold(dv) and F.phase == "look"
	var mv_t := 0.0
	while mv_t < 30.0 and (en.list.has(tv) or (F.grab != null and F.grab.get("unit") == tv)): run.call(0.5); mv_t += 0.5
	var rq: Array = tm.queue.filter(func(q): return q.team == "them" and q.type == "rc")
	check("bedtime: the owner looking in, one of our robots keeps still (not caught); one of theirs that drives on is picked up and boxed: a point to us, and it is back on their side as a robot after a long wait",
		dv_still and not en.list.has(tv) and int(F.boxed.them) >= bx_them + 1 and int(tm.score.us) > sc_us and rq.size() == 1 and float(rq[0].t) > ModeFreeze.BOX_BACK - 3.0 and str(rq[0].opts.job) == "bot", [dv_still, F.boxed, tm.score, rq.size(), mv_t])
	# back: the boxed one, and one of ours that fell, each a robot again at its side's base
	for i in 20:
		if F.grab == null: break
		run.call(0.5)
	F.phase = "calm"; F.next_t = 999.0
	tm.hurt_ally(dv, 1e6, dv.pos + Vector3(0, 0, -3))
	var uq: Array = tm.queue.filter(func(q): return q.team == "us" and q.type == "rc")
	for q in tm.queue: q.t = 0.1
	run.call(0.5)
	var back_us: Array = bots_of.call(tm, "us").filter(func(u): return u != dv); var back_th: Array = bots_of.call(tm, "them").filter(func(u): return u != tv)
	var at_base := func(u: Enemies.Foe, L: Array) -> bool: return L.any(func(p): return Vector2(u.pos.x - p.x, u.pos.z - p.z).length() < 1.6) and u.pos.y < 0.1
	check("a robot that fell (or was boxed) is back as a robot at its side's base, on the floor, at full strength",
		uq.size() == 1 and back_us.size() == 2 and back_th.size() == 2 and back_us.any(func(u): return at_base.call(u, ModeFreeze.BOT_SPAWN.us) and u.hp == ToyMatch.ALLY_HP)
		and back_th.any(func(u): return at_base.call(u, ModeFreeze.BOT_SPAWN.them) and u.hp == 90.0), [uq.size(), back_us.map(func(u): return u.pos), back_th.map(func(u): return u.pos)])
	# back to the sweep for whatever follows
	Store.settings.toyMode = "sweep"; Store.save.money = money0; Store.save.best = best0; pl.invuln = 0.0
	gm.begin(9); check("the sweep again after the robots: the hundred toys, no team mode", gm.tm == null and en.list.size() == 100)

## what a falling toy reads of its pieces (the corners it is laid down by; what its one mesh is made of once it lies still):
## read once as a level starts (ToyFoes.warm, ToyBot.warm: ToyArt/ToyBot.corners, RaceArt.arrays), not at each fall, and
## every answer the same to the last bit as when each fall read every piece back from the graphics card afresh
func _fall_reads(gm: Game, en: Enemies, pl: Player, g: Guns, pr: Proj, w: World, cam: Camera3D) -> void:
	var money0: int = Store.save.money; var best0: Dictionary = (Store.save.best as Dictionary).duplicate()
	# what is kept of a made mesh is what the card holds of it; a mesh made anywhere else (one that changes) read afresh
	var bm := ToyArt.part("thigh_l", 1); var a1 := RaceArt.arrays(bm)
	var am := ArrayMesh.new(); var tri := []; tri.resize(Mesh.ARRAY_MAX); tri[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3.ZERO, Vector3.RIGHT, Vector3.UP])
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, tri); var t1 := RaceArt.arrays(am)
	check("a made mesh read back once and kept with it, the same as reading it again; any other mesh read afresh each time",
		bm.has_meta("built") and a1 == bm.surface_get_arrays(0) and is_same(RaceArt.arrays(bm), a1)
		and not am.has_meta("built") and not am.has_meta("arrays") and t1 == am.surface_get_arrays(0) and not is_same(RaceArt.arrays(am), t1), [bm.get_meta_list(), am.get_meta_list()])
	# a piece's corners: each corner of its coarsest mesh, once
	var uniq := func(m: ArrayMesh) -> Dictionary:
		var dd := {}
		for v: Vector3 in (m.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array): dd[v] = true
		return dd
	var same_set := func(c: PackedVector3Array, want: Dictionary) -> bool:
		var have := {}
		for v: Vector3 in c:
			if have.has(v) or not want.has(v): return false
			have[v] = true
		return have.size() == want.size()
	var cbad := []
	for nm: String in ToyFoes.SOLDIER_PARTS:
		if not same_set.call(ToyArt.corners(nm), uniq.call(ToyArt.part(nm, 2))): cbad.push_back(nm)
	for t: String in [ToyBot.COPPER, "e63946", "3d7dca"]:
		for nm: String in ["lower", "chest", "wheel_l", "wheel_r", "helmet", "farm", "cover", "key", "gear_big", "uarm", "blaster"]:
			if not same_set.call(ToyBot.corners(nm, t), uniq.call(ToyBot.part(nm, 2, t))): cbad.push_back([nm, t])
	check("a soldier's and a robot's pieces' corners (what a fall lays them down by): every corner of the coarsest mesh, each once", cbad.is_empty(), cbad)
	# as a level starts all of it is made and read, so that the first soldier a little way off, the first helmet shot off and
	# the first fall make none of it (some of it let go first, to be made again)
	for key: String in ["toy_s_head_bare_mid", "toy_s_flat_r_far", "toy_s_rifle_sniper_mid", "toy_s_canteen_mid", "bot_chest_e63946_1", "bot_chest_c1121f_1"]: RaceArt._meshes.erase(key)
	for nm: String in ["head_bare", "flat_r"]: ToyArt._corners.erase(nm)
	for t: String in ["e63946", "c1121f"]: ToyBot._corners.erase("lower_" + t)
	Store.settings.toyMode = "rush"; gm.begin(9); var tm: ToyMatch = gm.tm
	var all: Array = tm.units("us") + tm.units("them"); var tints := {}
	for u: Enemies.Foe in all:
		if u.k.has("bot"): tints[str(u.k.tint)] = true
	var has_read := func(key: String) -> bool: return RaceArt._meshes.has(key) and (RaceArt._meshes[key] as ArrayMesh).has_meta("arrays")
	var wbad := []
	for nm: String in ToyFoes.SOLDIER_PARTS:
		for sfx: String in ["", "_mid", "_far"]:
			if not RaceArt._meshes.has("toy_s_" + nm + sfx): wbad.push_back("toy_s_" + nm + sfx)
		if not ToyArt._corners.has(nm): wbad.push_back(["corners", nm])
		if not has_read.call("toy_s_" + nm + "_mid"): wbad.push_back(["arrays", nm])
	for key: String in ["toy_s_helmet", "toy_s_helmet_mid", "toy_s_canteen", "toy_s_canteen_mid"]:
		if not RaceArt._meshes.has(key): wbad.push_back(key)
	for t: String in tints:
		for nm: String in ["lower", "chest", "wheel_l", "wheel_r", "helmet", "farm"]:
			if not ToyBot._corners.has(nm + "_" + t): wbad.push_back(["corners", nm, t])
			if not has_read.call("bot_%s_%s_1" % [nm, t]): wbad.push_back(["arrays", nm, t])
	for nm: String in ["cover", "key", "gear_big", "uarm", "blaster"]:
		if not ToyBot._corners.has(nm): wbad.push_back(["corners", nm])
		if not has_read.call("bot_%s_1" % nm): wbad.push_back(["arrays", nm])
	check("battery rush starts with all a soldier is drawn with at its three levels of detail, and the robots' pieces in their four colours, made; with their corners and what they are made of read",
		wbad.is_empty() and tints.size() == 4 and tints.has("e63946") and tints.has("c1121f") and tints.has("3d7dca") and tints.has("1d4ed8"), [wbad, tints.keys()])
	# laid down the same: every robot and soldier in the room near (its parts shown), each way it can go over
	var B: ToyBreak = en.toys.brk; var lbad := []; var nb := 0; var ns := 0
	for u: Enemies.Foe in all:
		if not u.alive: continue
		u.is_far = false; en.toys.show(u)
		if u.k.has("bot"):
			nb += 1
			for ry: float in [0.0, 0.8]:
				(u.k.bot.upper as Node3D).rotation.y = ry
				for side: float in [-1.0, 1.0]:
					var a := B._bot_lie(u, side); var b := _ref_bot_lie(u, side)
					if a != b: lbad.push_back([u.k.team, "bot", ry, side, a, b])
		elif u.k.has("rig"):
			ns += 1
			for i in 8:
				var d := Vector3(cos(i * TAU / 8.0), 0.0, sin(i * TAU / 8.0)); var a := B.lie_angle(u, d); var b := _ref_lie(B, u, d)
				if a != b: lbad.push_back([u.k.team, "soldier", i, a, b])
	check("a robot (over either way, its upper body turned or not) and a soldier (eight ways over) lie down at the very angle they did when every fall read its pieces afresh",
		lbad.is_empty() and nb == 4 and ns >= 6, [lbad.slice(0, 6), nb, ns])
	# drawn as one mesh once it lies still: the very mesh it was when its pieces were read afresh (a soldier with stress
	# marks on him: theirs, which change, read afresh still)
	var rb: Enemies.Foe = null; var sd: Enemies.Foe = null
	for u: Enemies.Foe in tm.units("them"):
		if not u.alive: continue
		if rb == null and u.k.has("bot"): rb = u
		if sd == null and u.k.has("rig"): sd = u
	for i in 3: B.struck(sd, sd.pos + Vector3(0, 1.0 + 0.2 * i, 0.1), Vector3(0, 0, -1), false, 1.0)
	var marked: bool = sd.k.has("marks") and not (sd.k.marks as Dictionary).is_empty()
	ToyBot.set_lod(rb.k.bot, 1); ToyArt.set_lod(sd.k.rig, 1)
	var fbad := []; var nmat := []
	for u: Enemies.Foe in [rb, sd]:
		var p := B.take(u.g, Vector3.ZERO, Vector3.ZERO, "plastic"); var want := _ref_fuse(p.n)
		B.fuse(p)
		var got := {}
		for c in p.n.get_children():
			if c is MeshInstance3D and not c.is_queued_for_deletion(): got[(c as MeshInstance3D).material_override] = ((c as MeshInstance3D).mesh as ArrayMesh).surface_get_arrays(0)
		nmat.push_back(want.size())
		if got.size() != want.size(): fbad.push_back([u.k.team, "meshes", got.size(), want.size()])
		for m in want:
			if not got.has(m) or got[m] != want[m]: fbad.push_back([u.k.team, str(m)])
	check("a robot, and a soldier with stress marks, lying still: drawn as the very meshes they were when each of their pieces was read afresh",
		fbad.is_empty() and marked and nmat[0] >= 2 and nmat[1] >= 2, [fbad, marked, nmat])
	# back to the sweep for whatever follows
	Store.settings.toyMode = "sweep"; Store.save.money = money0; Store.save.best = best0; pl.invuln = 0.0
	gm.begin(9); check("the sweep again after the falls' reads: the hundred toys, no team mode", gm.tm == null and en.list.size() == 100)

## ToyBreak._bot_lie as it was: every piece's coarsest mesh read back afresh, each corner as often as faces meet there
func _ref_bot_lie(e: Enemies.Foe, side: float) -> float:
	var R: Dictionary = e.k.bot; var best := PI / 2.0
	for it: Array in R.parts:
		var mi: MeshInstance3D = it[0]
		if not mi.visible or not (mi.get_parent() as Node3D).visible: continue
		var t := Transform3D.IDENTITY; var a: Node = mi
		while a != e.g and a != null: t = (a as Node3D).transform * t; a = a.get_parent()
		for v: Vector3 in (ToyBot.part(str(it[1]), 2, str(R.tint)).surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array):
			var q: Vector3 = t * v
			if q.y > 0.08: best = minf(best, atan2(q.y, q.x * side - ToyBreak.TIP_X))
	return clampf(best, 1.0, PI / 2.0)

## ToyBreak.lie_angle as it was for a soldier (the same)
func _ref_lie(B: ToyBreak, e: Enemies.Foe, d: Vector3) -> float:
	var pivot: Vector3 = B._pivot(e, d); var best := PI / 2.0 + 0.35
	for it: Array in e.k.rig.parts:
		var mi: MeshInstance3D = it[0]
		if not mi.is_visible_in_tree(): continue
		var gt := mi.global_transform
		for v: Vector3 in (ToyArt.part(str(it[1]), 2).surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array):
			var p: Vector3 = gt * v; var h := p.y - pivot.y
			if h > 0.08: best = minf(best, PI / 2.0 + atan2((pivot - p).dot(d), h))
	return clampf(best, 0.9, PI / 2.0 + 0.35)

## ToyBreak.fuse as it was, left undone: each piece read back afresh, each corner moved one at a time; what each material's
## one mesh would hold (as the card holds it)
func _ref_fuse(n: Node3D) -> Dictionary:
	var groups := {}; var cnt := 0; var made := {}
	for c in n.find_children("*", "MeshInstance3D", true, false):
		var mi := c as MeshInstance3D
		if mi.mesh == null or not (mi.mesh is ArrayMesh) or mi.mesh.get_surface_count() == 0 or not mi.is_visible_in_tree() or mi.material_override == null: continue
		var t := Transform3D.IDENTITY; var a: Node = mi
		while a != n: t = (a as Node3D).transform * t; a = a.get_parent()
		if not groups.has(mi.material_override): groups[mi.material_override] = []
		(groups[mi.material_override] as Array).push_back([mi, t]); cnt += 1
	if cnt < 2: return made
	for mat: Material in groups:
		var vs := PackedVector3Array(); var ns := PackedVector3Array(); var cs := PackedColorArray(); var uv := PackedVector2Array(); var uv2 := PackedVector2Array(); var idx := PackedInt32Array(); var has2 := false
		for it: Array in groups[mat]:
			var arr: Array = ((it[0] as MeshInstance3D).mesh as ArrayMesh).surface_get_arrays(0); var t: Transform3D = it[1]; var nb := t.basis.inverse().transposed(); var o := vs.size()
			var v0: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			for v in v0: vs.push_back(t * v)
			for nv: Vector3 in arr[Mesh.ARRAY_NORMAL]: ns.push_back((nb * nv).normalized())
			if arr[Mesh.ARRAY_COLOR] != null: cs.append_array(arr[Mesh.ARRAY_COLOR])
			else:
				for k in v0.size(): cs.push_back(Color.WHITE)
			if arr[Mesh.ARRAY_TEX_UV] != null: uv.append_array(arr[Mesh.ARRAY_TEX_UV])
			else: uv.resize(vs.size())
			if arr[Mesh.ARRAY_TEX_UV2] != null: uv2.resize(o); uv2.append_array(arr[Mesh.ARRAY_TEX_UV2]); has2 = true
			for k: int in arr[Mesh.ARRAY_INDEX]: idx.push_back(k + o)
		var out := []; out.resize(Mesh.ARRAY_MAX); out[Mesh.ARRAY_VERTEX] = vs; out[Mesh.ARRAY_NORMAL] = ns; out[Mesh.ARRAY_COLOR] = cs; out[Mesh.ARRAY_TEX_UV] = uv; out[Mesh.ARRAY_INDEX] = idx
		if has2: uv2.resize(vs.size()); out[Mesh.ARRAY_TEX_UV2] = uv2
		var one := ArrayMesh.new(); one.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, out); made[mat] = one.surface_get_arrays(0)
	return made

## stage 5's music (tools/make_music.py, scripts/music.gd): the files, and the player's states fed by hand with the audio's
## time (Music.update's dt), as Main feeds them a frame at a time
func _music(gm: Game, en: Enemies, pl: Player, w: World) -> void:
	var M := Music; M.keep_log = true; M.log.clear()
	var keep_vol := M.volume; var keep_svol := Snd.volume; var keep_lis := Snd.listener; M.volume = 0.6; Snd.volume = 0.7
	# the files: the march's six layers are 16 bars at 120 (32 s), the overtime's seven the same 16 bars at 150 (25.6 s), the
	# briefing's music box 24 s, each looping whole; the drum's lead-in, the bell and the two trumpets once
	var bad := []
	for k in Music.LAYERS + ["alarm"]:
		for pre in ["m_", "o_"]:
			if pre == "m_" and k == "alarm": continue
			var s: AudioStream = (M._n if pre == "m_" else M._o)[k].stream
			var want := Music.LOOP if pre == "m_" else Music.OT_LOOP
			if s == null or not (s is AudioStreamOggVorbis) or absf(s.get_length() - want) > 0.001 or not (s as AudioStreamOggVorbis).loop: bad.push_back(pre + k)
	for one in ["leadin", "ot_bell", "trumpet_us", "trumpet_them"]:
		if not ResourceLoader.exists("res://music/%s.ogg" % one): bad.push_back(one)
	var lob: AudioStream = M._lobby.stream
	check("stage 5's music: the march's six layers 16 bars at 120 (32 s), the overtime's seven at 150 (25.6 s), the briefing's music box (24 s), all looping; the lead-in, bell and trumpets",
		bad.is_empty() and lob != null and absf(lob.get_length() - 24.0) < 0.001 and (lob as AudioStreamOggVorbis).loop and Music.LOOP == 32.0 and is_equal_approx(Music.OT_LOOP, 25.6), bad)
	var mb := AudioServer.get_bus_index("Music"); var mlp := AudioServer.get_bus_effect(mb, 0) as AudioEffectLowPassFilter
	check("the music has its own bus, straight to the master (past the sounds' compressor), with a low-pass that is off until needed",
		mb == Snd.music_bus and mb > 0 and AudioServer.get_bus_send(mb) == "Master" and mlp != null and not AudioServer.is_bus_effect_enabled(mb, 0) and M._n.war.bus == &"Music", mb)
	var run := func(ctx: Dictionary, sec: float) -> void:
		for i in roundi(sec / 0.05): M.update(0.05, ctx, 0.05)
	var base := {"what": "march", "paused": false, "spawn": false, "bed": false, "near": 0, "shots": 0, "hp": 1000.0, "ot": false, "teams": true}
	run.call({}, 3.0)
	run.call({"what": "lobby"}, 1.5); var s_lob: Dictionary = M.status()
	check("the music: the briefing plays the music box alone", s_lob.what == "lobby" and s_lob.playing == ["lobby"], s_lob.playing)
	run.call(base, 0.05); var s_lead: Dictionary = M.status()
	check("going in: the tin drum, the march's six layers already going round with it, silent, two bars before their first",
		s_lead.what == "leadin" and s_lead.playing.has("leadin") and Music.LAYERS.all(func(k): return s_lead.playing.has("m_" + k)) and absf(s_lead.t - (Music.LOOP - Music.LEADIN + 0.05)) < 1e-3
		and M.fade == 0.0 and M._n.war.volume_db < -80.0, s_lead)
	run.call(base, Music.LEADIN - 0.05); var s_kick: Dictionary = M.status()
	check("the drum done: the march from its first bar, the whole band for its first four bars", s_kick.what == "march" and s_kick.state == "battle" and s_kick.t < 0.06 and s_kick.level.war == 1.0 and M.fade == 1.0
		and M._n.war.volume_db > -30.0, s_kick)
	run.call(base, Music.KICKOFF + 3.0); var s_ex: Dictionary = M.status()
	check("then, on the move: the xylophone and pizzicato over the wood block, the boomwhackers lightly; no kazoos, no music box",
		s_ex.state == "explore" and absf(s_ex.level.xylo - 1.0) < 0.02 and absf(s_ex.level.beat - 0.85) < 0.02 and absf(s_ex.level.bass - 0.55) < 0.02 and s_ex.level.war < 0.02 and s_ex.level.box < 0.02, s_ex)
	var bed := base.duplicate(); bed.bed = true; run.call(bed, 3.0); var s_bed: Dictionary = M.status()
	check("under the bed: only the boomwhackers and the clock's tick-tock, the music's bus through a low-pass (900 Hz)",
		s_bed.state == "bed" and s_bed.level.bass > 0.98 and s_bed.level.tick > 0.98 and s_bed.level.xylo < 0.02 and s_bed.level.war < 0.02 and absf(s_bed.lp - 900.0) < 5.0
		and AudioServer.is_bus_effect_enabled(mb, 0) and absf(mlp.cutoff_hz / s_bed.lp - 1.0) < 0.02, s_bed)
	run.call(base, 3.0)
	check("out from under it: the filter opens and goes off", M.lp > 18000.0 and not AudioServer.is_bus_effect_enabled(mb, 0), M.lp)
	var fight := base.duplicate(); fight.near = 3; run.call(fight, 2.0); var f1: String = M.state; var fw: float = M.level.war
	fight.near = 0; run.call(fight, 1.0); var f2: String = M.state; run.call(fight, 8.0); var f3: String = M.state
	check("three enemies about you: the whole band (kazoos and recorders, tin drum, toy piano); it holds a moment after, then back to the march on the move",
		f1 == "battle" and fw > 0.9 and f2 == "battle" and f3 == "explore", [f1, fw, f2, f3])
	var shoot := base.duplicate(); var sh := 0
	for i in 40: sh += 1; shoot.shots = sh; M.update(0.05, shoot, 0.05)
	var f4: String = M.state; run.call(shoot, 10.0)
	var hurt := base.duplicate(); hurt.shots = sh; run.call(hurt, 0.5)
	for i in 3: hurt.hp = 1000.0 - 100.0 * (i + 1); run.call(hurt, 0.3)
	check("firing away (20 shots in two seconds) is a fight too, and so is being hit", f4 == "battle" and M.state == "battle", [f4, M.state, M.heat])
	run.call(hurt, 10.0)
	var down := base.duplicate(); down.spawn = true; run.call(down, 3.0); var s_sp: Dictionary = M.status()
	run.call(base, 2.0); var sp2: String = M.state; run.call(base, 4.0); var sp3: String = M.state
	check("down and waiting to come back: the music box, its wood block, a clock far off; back at your base a few seconds more, then the march on the move",
		s_sp.state == "spawn" and s_sp.level.box > 0.9 and absf(s_sp.level.tick - 0.45) < 0.03 and s_sp.level.xylo < 0.05 and sp2 == "spawn" and sp3 == "explore", [s_sp.state, sp2, sp3])
	# the overtime: the other set started silent where it will be at the next bar line, heard from that bar line
	var ot := base.duplicate(); ot.ot = true; M.log.clear()
	M.update(0.05, ot, 0.05); var o_prep: bool = M.switching; var o_at: float = M.t_next; var o_in: float = M.switch_in; var o_play: bool = M._o.war.playing and M._o.alarm.playing
	var o_wait := 0.0
	while not M.ot and o_wait < 3.0: M.update(0.05, ot, 0.05); o_wait += 0.05
	run.call(ot, 0.3); var s_ot: Dictionary = M.status()
	check("the last 30 seconds: the march 1.25 times as fast and a semitone up, its set started silent and taken over at the next bar line (the same bar), the alarm clock hurrying, the bell",
		o_prep and o_play and o_in > -0.06 and o_in <= Music.BAR + 1e-6 and absf(o_at / Music.OT_BAR - roundf(o_at / Music.OT_BAR)) < 1e-6 and o_wait <= Music.BAR + 0.06 and s_ot.ot and s_ot.w_ot == 1.0
		and not M._n.war.playing and M._o.alarm.playing and M._o.alarm.volume_db > -40.0 and M.log.has("shot ot_bell") and absf(s_ot.t - (o_at + 0.3)) < 0.06, [o_in, o_at, o_wait, s_ot.t, M.log])
	run.call(ot, 12.0)
	check("and the two sides' toy trumpets now and then", M.log.any(func(l): return str(l).begins_with("shot trumpet_")), M.log)
	var back := base.duplicate(); var b_wait := 0.0
	while M.ot and b_wait < 3.0: M.update(0.05, back, 0.05); b_wait += 0.05
	run.call(back, 0.3)
	check("time put back on the clock (a checkpoint): the march as it was, at the next bar line", not M.ot and b_wait <= Music.OT_BAR + 0.06 and M._n.war.playing and not M._o.war.playing, [b_wait, M.ot])
	# a long frame (the page's audio asleep three seconds, say): where the march is follows all of it, as the players went on
	var lf_t0: float = M.t; M.update(0.05, base, 3.0)
	check("a long frame (3 s at once): where the march is follows all of it (the players played on through it), not just its first second", absf(M.t - fposmod(lf_t0 + 3.0, Music.LOOP)) < 1e-6, [lf_t0, M.t])
	# asked for the overtime 0.02 s before a bar line: the other set starts at the bar line after (too late to start it for this one)
	M.t = (int(floorf(M.t / Music.BAR)) % (Music.BARS - 2) + 1) * Music.BAR - 0.02; var bl_t: float = M.t; M.update(0.05, ot, 0.0)
	var bl_in: float = M.switch_in; var bl_sw: bool = M.switching; var bl_wait := 0.0
	while (M.switching or M.ot) and bl_wait < 10.0: M.update(0.05, base, 0.05); bl_wait += 0.05
	check("asked for the overtime 0.02 s before a bar line, its set comes in at the bar line after, not one it could not be started in time for", bl_sw and absf(bl_in - (Music.BAR + 0.02)) < 1e-4 and not M.ot, [bl_t, bl_in, bl_wait])
	# a blast close by: the tape stretches
	Snd.listener = Vector3.ZERO; M.blast(Vector3(10, 0, 0)); run.call(base, 0.5); var tp0: float = M.pitch
	M.blast(Vector3(3, 0, 0)); run.call(base, 0.5); var tp1: float = M.pitch; var tpv: float = M._n.xylo.pitch_scale
	run.call(base, 1.1); var tp2: float = M.pitch
	check("a blast within 6 m: the music's tape stretches (down to 0.62 and back up over 1.5 s); one 10 m off leaves it be",
		tp0 == 1.0 and absf(tp1 - Music.TAPE_LOW) < 1e-6 and absf(tpv - tp1) < 1e-5 and tp2 == 1.0 and Music.tape_pitch(0.0) == 1.0 and Music.tape_pitch(Music.TAPE) == 1.0 and Music.tape_pitch(1.1) > Music.TAPE_LOW, [tp0, tp1, tp2])
	var ps := base.duplicate(); ps.paused = true; var v_play: float = M._n.xylo.volume_db; run.call(ps, 0.2); var v_pause: float = M._n.xylo.volume_db
	M.volume = 0.0; run.call(base, 0.2); var v_off: float = M._n.xylo.volume_db; M.volume = 0.6
	check("paused, the music goes quieter (-8 dB); the 음악 setting at 0, silent", absf((v_pause - v_play) - linear_to_db(0.4)) < 0.2 and v_off < -90.0, [v_play, v_pause, v_off])
	# a new sound takes a voice that is free, not the next in turn while that one still plays (a long siren was cut off by a click)
	var fv_v := Snd.volume; Snd.volume = 0.7; var fv_long: AudioStream = Snd.takes("siren")[0]
	for i9 in Snd._players.size():
		Snd._players[i9].stop()
		if i9 != 5: Snd._players[i9].stream = fv_long; Snd._players[i9].play()
	Snd._next = 2; Snd.play("coin"); var fv_used := (Snd._next - 1 + Snd._players.size()) % Snd._players.size()
	var fv_kept: bool = Snd._players[2].playing and Snd._players[2].stream == fv_long and Snd._players[5].stream != fv_long
	Snd.play("toy_boom"); var ty_p: AudioStreamPlayer = Snd._players[(Snd._next - 1 + Snd._players.size()) % Snd._players.size()]; var ty_db: float = ty_p.volume_db
	for p9 in Snd._players: p9.stop()
	Snd.volume = fv_v
	check("stage 5's own sounds are kept at half level as all the rest (tools/make_sounds.py) and turned back up as they play: as loud as before", absf(ty_db - linear_to_db(0.7 / Snd.SCALE)) < 0.01, ty_db)
	check("a new sound takes a free voice (the sixth here), not the next one in turn while that one still plays", fv_used == 5 and fv_kept, [fv_used, fv_kept])
	var st_ui := Ui.new(); add_child(st_ui); var st_box := VBoxContainer.new(); st_ui.add_child(st_box); st_ui._settings_rows(st_box, true)
	var st_labels := []
	for n9 in st_box.find_children("*", "Label", true, false): st_labels.push_back((n9 as Label).text)
	st_ui.queue_free()
	check("the settings: 음악 under 음량 (stage 5's music, 70 to start with)", st_labels.has("음악") and st_labels.find("음악") == st_labels.find("음량") + 2 and float(Store.settings.get("music", -1.0)) >= 0.0
		and str(load("res://scripts/store.gd").source_code).contains('"music": 0.7'), st_labels)
	# the web's lead: there the layers started in one frame begin a moment later, all at the one moment of the browser's audio
	# clock (Snd.music_together), and the music reckons with it. A long lead here (0.4 s), to tell it from a frame
	run.call({}, 2.5); var ld_keep: float = M.lead; var ld_none: float = Snd.music_together([M._leadin.stream]); M.lead = 0.4
	M.update(0.05, base, 0.05); var ld_t0: float = M.t; var ld_wait := 0.05
	while M.what == "leadin" and ld_wait < 10.0: M.update(0.05, base, 0.05); ld_wait += 0.05
	M.t = 5.0; M.update(0.05, ot, 0.0); var ld_in: float = M.switch_in; var ld_from: float = M.started; var ld_next: float = M.t_next
	var ld_w := 0.0
	while (M.switching or M.ot) and ld_w < 10.0: M.update(0.05, base, 0.05); ld_w += 0.05
	M.t = 3.0 * Music.BAR - 0.3; M.update(0.05, ot, 0.0); var ld_in2: float = M.switch_in
	ld_w = 0.0
	while (M.switching or M.ot) and ld_w < 10.0: M.update(0.05, base, 0.05); ld_w += 0.05
	M.lead = ld_keep
	check("the web's lead (there the layers begin a moment after they are started, all at the one moment): the march's first bar comes that much later, the other set is started from that much further on so it still meets its bar line, and a bar line nearer than the lead is left for the one after; none of it anywhere else",
		ld_keep == 0.0 and ld_none == 0.0 and absf(ld_t0 - (Music.LOOP - Music.LEADIN - 0.4 + 0.05)) < 1e-3 and absf(ld_wait - (Music.LEADIN + 0.4)) < 0.06
		and absf(ld_in - 1.0) < 1e-6 and absf(ld_next - 3.0 * Music.OT_BAR) < 1e-6 and absf(ld_from - (ld_next - ld_in + 0.4)) < 1e-6 and absf(ld_in2 - (Music.BAR + 0.3)) < 1e-4,
		[ld_keep, ld_none, ld_t0, ld_wait, ld_in, ld_next, ld_from, ld_in2])
	run.call({}, 2.5); var s_end: Dictionary = M.status()
	check("anywhere but stage 5: nothing", s_end.what == "" and s_end.playing.is_empty(), s_end.playing)
	# what Main tells it (Main.music_for), and the blasts that reach it from the toy room
	var mn = load("res://scripts/main.gd")
	Store.settings.toyMode = "escort"; gm.begin(9); var m_tm = gm.tm
	var c_play: Dictionary = mn.music_for("playing", true, m_tm, false, Vector3(30, 0, 0), false, 2, 5, 900.0)
	var c_bed_up: Dictionary = mn.music_for("playing", true, m_tm, false, Vector3(30, 6.5, 0), false, 0, 0, 1000.0)
	var c_out: Dictionary = mn.music_for("playing", true, m_tm, false, Vector3(5, 0, 0), true, 0, 0, 1000.0)
	var under := Phys.raycast_static(Vector3(30, 1, 0), Vector3.UP, 10.0); var under_t := Phys.rh_t
	check("Main's word to it: the briefing's and the results' music box; in play the march, under the bed beneath the bed's frame (not on the mattress), down and waiting, paused; nothing elsewhere",
		mn.music_for("brief", true, null, false, Vector3.ZERO, false, 0, 0, 0.0) == {"what": "lobby"} and mn.music_for("gameover", true, null, false, Vector3.ZERO, false, 0, 0, 0.0) == {"what": "lobby"}
		and mn.music_for("playing", false, null, false, Vector3.ZERO, false, 0, 0, 0.0).is_empty() and mn.music_for("menu", true, null, false, Vector3.ZERO, false, 0, 0, 0.0).is_empty()
		and c_play.what == "march" and c_play.bed and c_play.near == 2 and c_play.shots == 5 and not c_play.spawn and not c_bed_up.bed and not c_out.bed and c_out.spawn
		and mn.music_for("paused", true, null, false, Vector3.ZERO, false, 0, 0, 0.0).paused and under and absf(under_t - 3.4) < 0.01, [c_play, under_t])
	if m_tm != null:
		m_tm.mode.time_left = 25.0; var c_ot: Dictionary = mn.music_for("playing", true, m_tm, false, Vector3.ZERO, false, 0, 0, 0.0)
		m_tm.mode.time_left = 31.0; var c_no: Dictionary = mn.music_for("playing", true, m_tm, false, Vector3.ZERO, false, 0, 0, 0.0)
		var c_end: Dictionary = mn.music_for("playing", true, m_tm, true, Vector3.ZERO, false, 0, 0, 0.0)
		check("the overtime is the clock's last 30 seconds of a team mode (not after it is over)", c_ot.ot and not c_no.ot and not c_end.ot and c_ot.teams, [c_ot.ot, c_no.ot])
	# a wind-up car's battery bursting by you, in a match: the tape
	Store.settings.toyMode = "sweep"; gm.begin(9); run.call(base, Music.LEADIN + 0.5); M.log.clear()
	var rc = en.list.filter(func(e): return e.type == "rc")[0]
	pl.pos = Vector3(rc.pos.x + 1.5, rc.pos.y, rc.pos.z); Snd.listener = pl.pos; pl.invuln = 1e9; en.toys.rc_burst(rc); var t_rc: bool = M.log.has("tape")
	check("a wind-up car's battery bursting by you: the music's tape stretches", t_rc, M.log)
	run.call({}, 2.5)
	M.volume = keep_vol; Snd.volume = keep_svol; Snd.listener = keep_lis; M.keep_log = false; pl.invuln = 0.0

## stage 1's theme (tools/make_yard_music.py, scripts/music.gd; 1.38.0, after the owner's design brief): the files, and the
## player fed by hand with the audio's time, as Main feeds it a frame at a time
func _yard_music(gm: Game, en: Enemies, pl: Player, w: World, pr: Proj) -> void:
	var M := Music; M.keep_log = true; M.log.clear()
	var keep_vol := M.volume; var keep_svol := Snd.volume; var keep_lis := Snd.listener; M.volume = 0.6; Snd.volume = 0.7; Snd.listener = Vector3.ZERO
	# the files: five stems of the 16-bar loop at 160 (24 s), looping; the opening (30 s) and the door slam once
	var ybad := []
	for k in Music.Y_LAYERS:
		var st: AudioStream = M._y[k].stream
		if st == null or not (st is AudioStreamOggVorbis) or absf(st.get_length() - Music.Y_LOOP) > 0.001 or not (st as AudioStreamOggVorbis).loop or M._y[k].bus != &"Music": ybad.push_back(k)
	var yop: AudioStream = M._y_open.stream
	check("stage 1's theme \"the steel maze\": five stems of its 16-bar loop at 160 BPM (24 s: beat, bass, synth, air, tick), looping, on the music's bus; the opening (20 bars, 30 s) once; a door slam",
		ybad.is_empty() and yop != null and absf(yop.get_length() - Music.Y_OPEN) < 0.001 and not (yop as AudioStreamOggVorbis).loop and ResourceLoader.exists("res://music/y_slam.ogg")
		and Music.Y_LOOP == 16.0 * Music.Y_BAR and is_equal_approx(Music.Y_BAR, 240.0 / 160.0) and is_equal_approx(fposmod(Music.Y_PRE + Music.Y_OPEN, Music.Y_LOOP), 0.0), ybad)
	var dt := 1.0 / 30.0
	var yc := {"what": "yard", "shots": 0, "hp": 1000.0, "max_hp": 1000.0, "left": 100, "total": 100}
	var yrun := func(sec: float) -> void:
		for i in roundi(sec / dt): M.update(dt, yc, dt)
	for i in 91: M.update(dt, {}, dt)
	yrun.call(dt); var y0: Dictionary = M.status()
	check("going in (from the helicopter's landing): the opening from its start and, silent, the loop's five stems 12 bars in (so the loop is at its first bar as the opening ends), all in the one frame",
		y0.what == "yard" and y0.y_phase == "open" and y0.playing.has("y_open") and Music.Y_LAYERS.all(func(k): return y0.playing.has("y_" + k)) and Music.Y_LAYERS.all(func(k): return M.y_level[k] == 0.0)
		and absf(M.y_clock - dt) < 1e-6 and M.y_open_level == 1.0, y0)
	yrun.call(Music.Y_OPEN - 2.0 * dt - Music.Y_EDGE - 0.02); var y1 := [M.y_phase, M.y_open_level]
	yrun.call(0.2); var y2: Dictionary = M.status()
	check("the opening done (30 s): the loop from its first bar, the beat, the bass, the synths and the air (no ticks), the opening stopped; the change made 0.05 s before the bar line, so its downbeat (a door slammed) is whole",
		y1[0] == "open" and y1[1] == 1.0 and y2.y_phase == "main" and M.y_level.beat == 1.0 and M.y_level.bass == 1.0 and M.y_level.synth == 1.0 and M.y_level.air == 1.0 and M.y_level.tick == 0.0
		and not y2.playing.has("y_open") and fposmod(M.y_clock + Music.Y_PRE, Music.Y_LOOP) < 0.25, [y1, y2.y_phase, M.y_level, y2.playing])
	# the breakdown: three seconds without a shot or a hurt (all along here): after 8 bars of the loop, at a bar line, the beat, bass
	# and synths stop, the air and the ticks left; still calm, it lasts 8 bars
	var b_at := -1.0; var b_end := -1.0; var b_lv := {}
	for i in roundi(30.0 / dt):
		M.update(dt, yc, dt)
		if M.y_break and b_at < 0.0: b_at = M.y_clock
		if b_at > 0.0 and M.y_clock > b_at + 1.0 and b_lv.is_empty(): b_lv = M.y_level.duplicate()
		if b_at > 0.0 and not M.y_break and b_end < 0.0: b_end = M.y_clock
	var b_pos := fposmod(b_at + Music.Y_EDGE + Music.Y_PRE, Music.Y_LOOP)
	check("calm (no shot, no hurt): after 8 bars of the loop the breakdown, at a bar line: the beat, the bass and the synths out, the air and a stopwatch's ticks left; still calm, back after 8 bars",
		b_at > 0.0 and absf(b_pos - roundf(b_pos / Music.Y_BAR) * Music.Y_BAR) < 0.04 and absf(b_at - (Music.Y_OPEN + 8.0 * Music.Y_BAR - Music.Y_EDGE)) < 0.04
		and b_lv.get("beat", 1.0) == 0.0 and b_lv.get("bass", 1.0) == 0.0 and b_lv.get("synth", 1.0) == 0.0 and b_lv.get("air", 0.0) == 1.0 and b_lv.get("tick", 0.0) == 1.0
		and absf(b_end - b_at - 8.0 * Music.Y_BAR) < 0.05, [b_at, b_pos, b_end, b_lv])
	# a fight in a breakdown: back at the next bar line, a door slammed there if it is not a phrase's first bar
	var f_at := -1.0
	for i in roundi(20.0 / dt):
		M.update(dt, yc, dt)
		if M.y_break and fposmod(M.y_clock + Music.Y_PRE, Music.Y_LOOP) > 0.0 and f_at < 0.0 and int(floorf(fposmod(M.y_clock + Music.Y_PRE, Music.Y_LOOP) / Music.Y_BAR)) % 4 == 1: f_at = M.y_clock; break
	M.log.clear(); yc.shots = 3; M.update(dt, yc, dt); var f_still: bool = M.y_break
	yrun.call(Music.Y_BAR + 0.2); var f_lv := M.y_level.duplicate(); var f_log := M.log.duplicate()
	check("a shot in the breakdown: the beat, the bass and the synths back at the next bar line, a door slammed on it (not a phrase's first bar)",
		f_at > 0.0 and f_still and not M.y_break and f_lv.beat == 1.0 and f_lv.tick == 0.0 and f_log.has("break off") and f_log.has("shot y_slam"), [f_at, f_lv, f_log])
	# the brief's filter and level: your health under 35% sinks it; with it whole, the enemies left brighten it
	yc.shots = 3; yc.hp = 100.0; yrun.call(3.0); var lo := [M.y_cut, M.y_db]
	yc.hp = 1000.0; yc.left = 0; yrun.call(3.0); var few := [M.y_cut, M.y_db]
	yc.left = 50; yrun.call(3.0); var half := [M.y_cut, M.y_db]
	yc.left = 100; yrun.call(3.0); var all_ := [M.y_cut, M.y_db]
	var mb := AudioServer.get_bus_index("Music"); var mlp := AudioServer.get_bus_effect(mb, 0) as AudioEffectLowPassFilter
	var hot := [mlp.cutoff_hz, mlp.resonance, AudioServer.is_bus_effect_enabled(mb, 0)]
	yc.hp = 100.0; yrun.call(3.0); var hot_lo := [mlp.cutoff_hz, mlp.resonance, AudioServer.is_bus_effect_enabled(mb, 0)]
	yc.hp = 1000.0; yrun.call(3.0)
	var lo_want := lerpf(20000.0, 750.0, (0.35 - 0.1) / 0.35)
	check("the brief's filter and level: at 10% of your health (under 35%) the low-pass down to 6250 Hz and 3.6 dB under (750 Hz, 5 dB at none); whole, with none left 5.5 kHz and 3.5 dB under, with half 12.75 kHz and 1.75 under, all 100 open",
		absf(lo[0] - lo_want) < 5.0 and absf(lo[1] - lerpf(0.0, -5.0, 0.25 / 0.35)) < 0.01 and absf(few[0] - 5500.0) < 5.0 and absf(few[1] + 3.5) < 0.01
		and absf(half[0] - 12750.0) < 5.0 and absf(half[1] + 1.75) < 0.01 and absf(all_[0] - 20000.0) < 5.0 and absf(all_[1]) < 0.01, [lo, few, half, all_])
	check("the music's bus filter follows it (to within the 1% it waits for) with the brief's resonance (0.75), off while open", hot[0] > 19700.0 and absf(hot[1] - 0.75) < 1e-6 and not hot[2] and absf(hot_lo[0] - lo_want) < lo_want * 0.012 and absf(hot_lo[1] - 0.75) < 1e-6 and hot_lo[2], [hot, hot_lo])
	# the ducks: a hurt (0.45: 20 ms in, none held, back in 0.2 s), a blast by how near in 12 m (held 0.08 s, back in 0.55 s); the stronger
	# not cut short by a weaker
	yc.hp = 900.0; M.update(dt, yc, dt); M.update(dt, yc, dt); var d1 := [M.y_cut, M.y_db]
	yrun.call(0.3); var d1b := M.y_db
	Snd.listener = Vector3.ZERO; M.blast(Vector3(3, 0, 0)); M.update(dt, yc, dt); var d2 := M.y_db
	yc.hp = 800.0; M.update(dt, yc, dt); var d3 := M.y_db; M.update(dt, yc, dt); var d4 := M.y_db
	yrun.call(1.0); var d5 := M.y_db; M.blast(Vector3(20, 0, 0)); M.update(dt, yc, dt); var d6 := M.y_db
	check("the brief's ducking: a hurt takes it 4.5 dB under and toward 350 Hz in 20 ms and back within 0.2 s; a blast 3 m off 7.5 dB under (0.75), held, back in 0.55 s, a hurt in it not cutting it short; one 20 m off (past 12 m), nothing",
		d1[1] < -3.0 and d1[0] < 14000.0 and absf(d1b) < 0.05 and absf(d2 + 7.5) < 0.05 and absf(d3 + 7.5) < 0.05 and absf(d4 + 7.5) < 0.6 and absf(d5) < 0.05 and absf(d6) < 0.05, [d1, d1b, d2, d3, d4, d5, d6])
	# a fight in the opening: into the loop at the next four-bar line (the loop at a phrase's first bar there)
	yc.merge({"shots": 0, "hp": 1000.0, "left": 100}, true)   # (the same dictionary: yrun holds it)
	for i in 90: M.update(dt, {}, dt)
	yrun.call(4.0); yc.shots = 1; M.update(dt, yc, dt); var e_cut: float = M.y_cut_at; var e_ph: String = M.y_phase
	yrun.call(2.2); var e_pos := fposmod(M.y_clock + Music.Y_PRE, Music.Y_LOOP)
	check("a shot of yours 4 s into the opening: into the loop at the next four-bar line (6 s), at a phrase's first bar", e_ph == "open" and absf(e_cut - 6.0) < 1e-6 and M.y_phase == "main" and e_pos < 0.5, [e_cut, e_ph, M.y_phase, e_pos])
	# Main's word to it, and blasts reaching it from the game
	var mn = load("res://scripts/main.gd")
	var yw = mn.yard_for("brief", 1, 1, false, false, 0, 0.0, 1000.0, 100, 100); var yw5 = mn.yard_for("brief", 9, 1, false, false, 0, 0.0, 1000.0, 100, 100)
	var yp = mn.yard_for("playing", 0, 1, false, false, 7, 640.0, 1000.0, 60, 100); var yq = mn.yard_for("paused", 0, 1, false, false, 7, 640.0, 1000.0, 60, 100)
	var yct = mn.yard_for("cutscene", 0, 1, false, false, 0, 1000.0, 1000.0, 100, 100); var yend = mn.yard_for("playing", 0, 1, false, true, 7, 640.0, 1000.0, 0, 100)
	var y6 = mn.yard_for("playing", 0, 6, false, false, 0, 1000.0, 1000.0, 100, 100); var ymenu = mn.yard_for("menu", 0, 1, false, false, 0, 1000.0, 1000.0, 100, 100)
	check("Main's word to it: stage 1's briefing makes it ready; in stage 1 (from the landing, paused or fallen too) the theme with your shots, health and the enemies left; gone once won; not 1-1 or elsewhere",
		yw == {"warm": "yard"} and yw5 == null and yp.what == "yard" and yp.shots == 7 and yp.hp == 640.0 and yp.left == 60 and yp.total == 100 and not yp.paused and yq.paused and yct.what == "yard"
		and yend == {} and y6 == null and ymenu == null, [yw, yp, yend, y6])
	gm.begin(1); yrun.call(0.5); M.log.clear()
	Snd.listener = pl.pos; pl.invuln = 1e9; pr.blast(pl.pos + Vector3(4, 0, 0), 6.0, 10.0, false); var bl_log := M.log.duplicate()
	check("a blast in stage 1 (an enemy's grenade) reaches the theme: ducked by how near", bl_log.any(func(l): return str(l).begins_with("duck")), bl_log)
	for i in 90: M.update(dt, {}, dt)
	var y_end: Dictionary = M.status(); var lp_end := [mlp.resonance, mlp.cutoff_hz]
	check("out of stage 1: it fades over two seconds and stops; the music's filter back as the rest have it (open, 0.5)", y_end.what == "" and y_end.y_phase == "" and not y_end.playing.any(func(n): return str(n).begins_with("y_")) and lp_end[0] == 0.5 and lp_end[1] > 19900.0, [y_end.playing, lp_end])
	M.volume = keep_vol; Snd.volume = keep_svol; Snd.listener = keep_lis; M.keep_log = false; pl.invuln = 0.0

## the phone app (tools/build_android.sh): what the game does differently there, and how its export is set up
func _mobile() -> void:
	var mn = load("res://scripts/main.gd")
	var acts := [mn.back_action("playing", "", false), mn.back_action("paused", "map", false), mn.back_action("paused", "pause", false), mn.back_action("paused", "shop", true),
		mn.back_action("menu", "shop", true), mn.back_action("menu", "menu", false), mn.back_action("brief", "brief", false), mn.back_action("gameover", "over", false),
		mn.back_action("cutscene", "", false), mn.back_action("shot", "", false)]
	check("the phone's back button, as Esc: a fight pauses; the map, a screen opened from another and the pause itself close; the briefing and the results go back to the menu; the menu leaves the app; a cutscene is skipped",
		acts == ["pause", "close_map", "resume", "close", "close", "quit", "menu", "menu", "skip", "none"], acts)
	check("a phone app's page units are its screen's density over 160 dpi (a 420 dpi phone: 2.625, its browser's pixel ratio)",
		is_equal_approx(mn.phone_ratio(420), 2.625) and mn.phone_ratio(100) == 1.0 and mn.phone_ratio(160) == 1.0 and mn.phone_ratio(2000) == 4.0)
	check("the phone app: landscape either way round (as the old app), the back button left to the game, ETC2/ASTC as Android's export asks",
		int(ProjectSettings.get_setting("display/window/handheld/orientation")) == DisplayServer.SCREEN_SENSOR_LANDSCAPE and not bool(ProjectSettings.get_setting("application/config/quit_on_go_back"))
		and bool(ProjectSettings.get_setting("rendering/textures/vram_compression/import_etc2_astc")))
	var cfg := ConfigFile.new(); var err := cfg.load("res://export_presets.cfg"); var sec := ""
	for s9 in cfg.get_sections():
		if s9.begins_with("preset.") and not s9.ends_with(".options") and cfg.get_value(s9, "platform", "") == "Android": sec = s9 + ".options"
	var keys: PackedStringArray = cfg.get_section_keys(sec) if sec != "" else PackedStringArray()
	var secret := false
	for k in keys:
		if (k.begins_with("keystore/") or k.contains("password")) and str(cfg.get_value(sec, k)) != "": secret = true
	check("the Android export: the old app's package (the new app updates it), signed, a version code past the old app's 29, vibration, full screen, 64-bit and 32-bit ARM; no key or password in the file",
		err == OK and sec != "" and cfg.get_value(sec, "package/unique_name") == "app.yard07.game" and cfg.get_value(sec, "package/signed") == true and int(cfg.get_value(sec, "version/code")) > 29
		and cfg.get_value(sec, "permissions/vibrate") == true and cfg.get_value(sec, "screen/immersive_mode") == true and cfg.get_value(sec, "architectures/arm64-v8a") == true
		and cfg.get_value(sec, "architectures/armeabi-v7a") == true and not secret, sec)
	var ins: Array = mn.insets_of(Rect2(96, 0, 2304, 1080), Vector2(2400, 1080), 2.625)   # (a camera hole on the left: 96 px of a 2400 x 1080 screen)
	var s9 := Vector2(914, 411); var z4 := [0.0, 0.0, 0.0, 0.0]
	var r0: Dictionary = mn.touch_rects_for(s9, z4); var r1: Dictionary = mn.touch_rects_for(s9, ins)
	var b0: Dictionary = mn.touch_buttons_for(s9, z4, false); var b1: Dictionary = mn.touch_buttons_for(s9, [0.0, 0.0, 30.0, 12.0], false)
	check("a phone app keeps its touch controls clear of a camera hole (Android 15 on draws the game under it): the pad and the pause move in by the hole; without one, all where they were",
		absf(ins[0] - 96.0 / 2.625) < 1e-4 and ins[1] == 0.0 and ins[2] == 0.0 and ins[3] == 0.0 and r0.pad == Rect2(10, s9.y / 2.0 - 78.0, 156, 156) and r0.pause == Rect2(16, 14, 42, 42)
		and r0.map == Rect2(s9.x - 60.0, 14, 46, 46) and is_equal_approx(r1.pad.position.x, 10.0 + ins[0]) and is_equal_approx(r1.pause.position.x, 16.0 + ins[0])
		and is_equal_approx((b1.fire[0] as Vector2).x, (b0.fire[0] as Vector2).x - 30.0) and is_equal_approx((b1.fire[0] as Vector2).y, (b0.fire[0] as Vector2).y - 12.0), [ins, r1.pad])
	# a finger on the menus (the phone app, a phone's browser): Godot's lists, sliders, gun boxes and text boxes follow a finger
	# only as the mouse it also comes as; the game itself reads the finger (tests/touch.tscn drags a real finger over them)
	var fm := InputEventMouseButton.new(); fm.device = InputEvent.DEVICE_ID_EMULATION; var rm := InputEventMouseButton.new(); var ft := InputEventScreenTouch.new()
	check("a finger also comes as the mouse, so the menus' lists scroll, sliders slide, gun boxes pick and text boxes type; the game itself reads only the finger (its mouse copy never aims or fires)",
		bool(ProjectSettings.get_setting("input_devices/pointing/emulate_mouse_from_touch")) and not mn.game_reads(fm) and mn.game_reads(rm) and mn.game_reads(ft))
	var tu := Ui.new(); tu.is_touch = true; add_child(tu); tu._build_loadout(); tu._build_shop(); tu._build_settings(); tu._build_dialog()
	tu.render_loadout(); tu.shop_ctx = 1; tu.render_shop(); tu.render_settings(); tu.open_dialog("load")
	var t_lists: Array = []
	for k9 in ["loadout", "shop", "settings", "dlg"]:   # (each sheet's own list, not those inside a gun box's drop-down, a window of its own)
		t_lists.append_array((tu.screens[k9] as Control).find_children("*", "ScrollContainer", true, false).filter(func(s): return (s as Node).get_viewport() == tu.get_viewport()))
	var t_pass := true; var t_keep := 0; var t_obs := 0; var t_rel := true; var t_slop := true; var t_rows := 0
	for sc9 in t_lists:
		t_slop = t_slop and is_equal_approx((sc9 as ScrollContainer).scroll_deadzone, Ui.TOUCH_SLOP)
		for c9 in (sc9 as Node).find_children("*", "Control", true, false):
			if c9 is ScrollBar or (c9 as Node).get_viewport() != tu.get_viewport(): continue
			if c9 is Slider or c9 is LineEdit:
				if (c9 as Control).mouse_filter == Control.MOUSE_FILTER_STOP: t_keep += 1
				else: t_pass = false
				continue
			if (c9 as Control).mouse_filter == Control.MOUSE_FILTER_STOP: t_pass = false
			if c9 is PanelContainer: t_rows += 1
			if c9 is OptionButton: t_obs += 1; t_rel = t_rel and (c9 as BaseButton).action_mode == BaseButton.ACTION_MODE_BUTTON_RELEASE
	var du := Ui.new(); add_child(du); du._build_loadout(); du.render_loadout(); var d_obs: Array = (du.screens.loadout as Control).find_children("*", "OptionButton", true, false)
	var d_press := d_obs.size() == 7 and d_obs.all(func(o): return (o as BaseButton).action_mode == BaseButton.ACTION_MODE_BUTTON_PRESS and (o as Control).mouse_filter == Control.MOUSE_FILTER_PASS)
	check("the menus' lists on a phone: all in them (buttons, gun boxes, shop rows) lets a finger's press through to the list, so a drag that starts on any of it scrolls; sliders and text boxes keep their own; a gun box opens as the finger lifts; a finger moves 10 points before it scrolls; a computer's gun boxes still open as the mouse goes down",
		t_lists.size() == 4 and t_pass and t_keep >= 4 and t_obs >= 7 and t_rel and t_slop and t_rows > 10 and d_press, [t_lists.size(), t_pass, t_keep, t_obs, t_rel, t_slop, t_rows, d_press])
	tu.close_sub(); tu.queue_free(); du.queue_free()
	var fg := Image.load_from_file("res://mobile/icon_fg.png"); var bg := Image.load_from_file("res://mobile/icon_bg.png")
	check("the app's adaptive icon: the old app's foreground on its night blue, 432 px each", fg != null and bg != null and fg.get_size() == Vector2i(432, 432) and bg.get_size() == Vector2i(432, 432)
		and bg.get_pixel(10, 10).is_equal_approx(Color("0d1220")))

# ---------------- the bug note's 15-20 (godot/BUGS.md), fixed in 1.5.3 ----------------
func _fixes_153(gm: Game, en: Enemies, pl: Player, g: Guns, pr: Proj, cam: Camera3D, fxn: Fx) -> void:
	var keep_save: Dictionary = Store.save.duplicate(true); var keep_cam := cam.global_transform
	# 15: the briefing and the result sheet are drawn again when you come back to them
	Store.save = Store.save0(); Store.save.loadout = [null, null, null, null, null, null, null]; Store.save.money = 50000
	var fu := Ui.new(); var fg := Game.new(); fu.game = fg   # (with the game's own fonts; freed at once when done, so it is never drawn without its map)
	fu.f_title = load("res://fonts/blackhansans_BlackHanSans-Regular.ttf"); fu.f_body = load("res://fonts/ibmplexsanskr_IBMPlexSansKR-Regular.ttf")
	fu.f_bold = load("res://fonts/ibmplexsanskr_IBMPlexSansKR-SemiBold.ttf"); fu.f_mono = load("res://fonts/ibmplexmono_IBMPlexMono-SemiBold.ttf")
	add_child(fu); fu._build_brief(); fu._build_loadout(); fu._build_shop(); fu._build_over(); fu._build_dialog()
	fu.sel = 1; fu.show_screen("brief"); var b_shut: bool = fu.br_go.disabled
	fu.open_sub("loadout"); Store.save.loadout[0] = "pistol"; fu.back()   # (a gun put in, the layout left by Esc or the back button)
	check("bug 15: a briefing come back to from the weapon layout is drawn again: the gun put in is listed and 출동 opens",
		b_shut and fu.cur == "brief" and not fu.br_go.disabled and fu.br_gear.text.contains("1 " + Weapons.LIST.pistol.short), [b_shut, fu.cur, fu.br_go.disabled, fu.br_gear.text])
	fu.show_result("dead"); var ov0: String = (fu.ov.best as Label).text
	fu.shop_ctx = 1; fu.open_sub("shop"); Store.save.money += 120000; fu.back()   # (as if ivory were sold in the shop)
	check("bug 15: the result sheet come back to from the shop shows the bag as it is now",
		ov0.ends_with("가방 " + Store.won(50000)) and fu.cur == "over" and (fu.ov.best as Label).text.ends_with("가방 " + Store.won(170000)), [ov0, (fu.ov.best as Label).text])
	# 16: the reset and the save start on 취소/닫기, the load and the password on 확인 (and then their box)
	var focus_on := {}
	for kd in ["reset", "save", "load", "dev"]:
		fu.open_dialog(kd); fu._focus_first(fu.screens.dlg)
		focus_on[kd] = "cancel" if fu.dlg_cancel.has_focus() else ("ok" if fu.dlg_ok.has_focus() else "none")
		fu.close_sub()
	check("bug 16: the reset's and the save's first focus is 취소/닫기 (one Enter or Space wipes nothing), as the browser game's; the load and the password start on their own button",
		focus_on == {"reset": "cancel", "save": "cancel", "load": "ok", "dev": "ok"}, focus_on)
	# 17: in a fight the weapon layout is not left with no gun in it, however it is closed
	fu.in_stage = true; fu.show_screen("brief"); fu.back_stack.clear(); Store.save.loadout = [null, null, null, null, null, null, null]
	fu.open_sub("loadout"); fu.lo_msg.text = ""; fu.back(); var l_back: String = fu.cur; var l_msg: String = fu.lo_msg.text
	var done_b: Button = null
	for b9 in (fu.screens.loadout as Control).find_children("*", "Button", true, false):
		if (b9 as Button).text == "완료": done_b = b9
	fu.lo_msg.text = ""; done_b.pressed.emit(); var l_done: String = fu.cur; var l_msg2: String = fu.lo_msg.text
	Store.save.loadout[0] = "pistol"; fu.back(); var l_ok: String = fu.cur; fu.in_stage = false
	check("bug 17: in a fight the weapon layout is not shut with no gun in it, by Esc or the back button as by 완료; with a gun in it, it shuts",
		l_back == "loadout" and l_done == "loadout" and l_msg == "싸우는 중에는 무기를 하나 이상 넣어야 합니다" and l_msg2 == l_msg and l_ok == "brief", [l_back, l_done, l_msg, l_ok])
	# 18: stage 5's shop rents no gun (the toy room hands you its nine toy guns), and what you rented waits for the next stage
	var presses := func() -> Array:
		var out := []
		for b9 in fu.shop_list.find_children("*", "Button", true, false):
			var t9: String = (b9 as Button).text
			if t9 == "대여" or t9 == "대여 취소" or t9 == "무기 편성" or t9.begins_with("총알 +100") or t9.begins_with("로켓 +1"): out.push_back(t9)
		return out
	var says := func() -> String:
		var out := ""
		for l9 in fu.shop_list.get_children():
			if l9 is Label: out += (l9 as Label).text + "|"
		return out
	Store.save = Store.save0(); Store.save.money = 1000000; Store.save.rented = ["gl"]; Store.save.loadout = ["pistol", "gl", null, null, null, null, null]
	fg.stage = 9; fu.back_stack = ["brief"]; fu.shop_ctx = 9; fu.render_shop(); var t_brief: Array = presses.call(); var t_say: String = says.call()
	fu.in_stage = true; fu.back_stack = ["pause"]; fu.render_shop(); var t_pause: Array = presses.call(); fu.in_stage = false
	fg.stage = 1; fu.back_stack = ["brief"]; fu.shop_ctx = 1; fu.render_shop(); var t_one: Array = presses.call()
	check("bug 18: stage 5's shop (from its briefing or its pause) has no gun to rent, cancel, load or put in the layout, and says why; another stage's has",
		t_brief.is_empty() and t_pause.is_empty() and t_say.contains("장난감 방에서는 장난감 총만 씁니다") and t_one.has("대여") and t_one.has("대여 취소"), [t_brief, t_pause, t_one.size(), t_say.left(160)])
	var rr := Game.new(); rr.stage = 9; rr.deployed = true; rr.return_rentals(); var r9: Array = (Store.save.rented as Array).duplicate()
	rr.stage = 1; rr.deployed = true; rr.return_rentals()
	check("bug 18: a rental is not used up by stage 5 (its toy guns only): it waits for the next stage, and goes back when that one ends",
		r9 == ["gl"] and not rr.deployed and (Store.save.rented as Array).is_empty(), [r9, Store.save.rented])
	fu.back_stack.clear(); fu.free()
	# 19: what the guided rocket locks on to
	var fk := Enemies.Foe.new(); fk.g = Node3D.new(); fk.dist = 100.0
	var lk := [en.lockable(fk)]
	fk.ridden = true; lk.push_back(en.lockable(fk)); fk.ridden = false
	fk.caged = true; lk.push_back(en.lockable(fk)); fk.caged = false
	fk.g.visible = false; lk.push_back(en.lockable(fk)); fk.g.visible = true
	fk.T = {"mode": "mine"}; fk.bs = "hidden"; lk.push_back(en.lockable(fk)); fk.bs = ""; lk.push_back(en.lockable(fk)); fk.bs = "run"; lk.push_back(en.lockable(fk)); fk.T = {}; fk.bs = ""
	fk.toy = true; fk.type = "soldier"; fk.k = {"still": ToyFoes.CAMO_AFTER + 1.0, "reveal": 0.0, "gone": false}; lk.push_back(en.lockable(fk))
	fk.dist = 5.0; lk.push_back(en.lockable(fk)); fk.k.gone = true; lk.push_back(en.lockable(fk)); fk.g.free()
	check("bug 19: what a guided rocket may lock on to, as the browser game's: not a beast you ride, one in a cage, one too far off to be drawn, a spider mine lying buried or not yet set (one running at you it may), nor in stage 5 a toy soldier gone in its blink or hiding farther off than its bar shows",
		lk == [true, false, false, false, false, false, true, false, true, false], lk)
	Store.save = Store.save0(); gm.begin(4); var lm = null; var lo := Vector3.ZERO
	for e9 in en.list:
		if not (e9.alive and e9.type == "mine" and e9.bs == "hidden"): continue
		e9.pos.y = float(e9.k.baseY)   # (on the floor, as when it wakes: only its state differs between the two looks)
		var c9: Vector3 = pr.rocket_centre(e9)
		for off: Vector3 in [Vector3(0, 1.6, 6), Vector3(6, 1.6, 0), Vector3(0, 1.6, -6), Vector3(-6, 1.6, 0)]:
			if Phys.line_of_sight(c9 + off, c9): lm = e9; lo = c9 + off; break
		if lm != null: break
		e9.pos.y = float(e9.k.baseY) - 0.16
	var lk_hid = null; var lk_run = null
	if lm != null:
		cam.global_position = lo; cam.look_at(pr.rocket_centre(lm)); lk_hid = g.rocket_lock(); lm.bs = "run"; lk_run = g.rocket_lock(); lm.bs = "hidden"
	check("bug 19: in stage 4 the lock passes over a spider mine lying buried in the middle of the sights, and takes it once it is up and running",
		lm != null and lk_hid != lm and lk_run == lm, [lm != null, lk_hid == lm, lk_run == lm])
	# 20: 1-2's flamethrower man's fire, and the cache of screen colours
	var keep_fx = en.fx; en.fx = fxn; gm.begin(5); pl.invuln = 1e9; var fm = null
	for e9 in en.list:
		if e9.alive and e9.kit == "flame": fm = e9; break
	Fx._shown.clear(); var f_cols := -1; var f_specks := 0
	if fm != null:
		for i in 120: fm.flame_on = 1.0; en._fight(fm, 1.0 / 60.0, 5.0)
		f_cols = Fx._shown.size(); f_specks = fxn._glow.p.size()
	en.fx = keep_fx
	Fx._shown.clear()
	for i in 200: Fx.shown(Color(1.0, 0.5 + i * 1e-5, 0.1))
	var f_near := Fx._shown.size()
	for i in Fx.SHOWN_MAX + 40: Fx.shown(Color(float(i & 63) / 63.0, float((i >> 6) & 63) / 63.0, 0.5))
	check("bug 20: 1-2's flamethrower man's fire (360 specks in 2 s) has its screen colours worked out six times at most; colours nearer than 1/255 share one; and the cache is let go of past 2,048 colours",
		fm != null and f_specks > 0 and f_cols >= 1 and f_cols <= Enemies.FLAME_COLS.size() and f_near == 1 and Fx._shown.size() <= Fx.SHOWN_MAX, [f_cols, f_specks, f_near, Fx._shown.size()])
	Fx._shown.clear(); Store.save = keep_save; cam.global_transform = keep_cam

# ---------------- the bug note's 11-14 (godot/BUGS.md), fixed in 1.5.4 (the fight standing still once you fall, and the
# touch buttons let go in a pause, are checked with the whole game in tests/fight.gd and tests/touch.gd) ----------------
func _fixes_154(gm: Game, en: Enemies, pl: Player, w: World) -> void:
	var keep_save: Dictionary = Store.save.duplicate(true); var keep_down: Callable = gm.on_down
	# 11: falling tells the game's frame at once (it stops the fight there and then), and a run already over gets nothing
	Store.save = Store.save0(); gm.begin(1); var downs := []
	gm.on_down = func(k: String) -> void: downs.push_back(k)
	pl.jet_on = true; gm.over("dead")
	var c_owned: Array = (Store.save.owned as Array).duplicate(); gm.open_chest()
	check("bug 11: falling tells the game's frame at once (as the browser game's, the fight stops there and then) and ends the jetpack; a chest opened after takes nothing",
		downs == ["dead"] and not pl.jet_on and Store.save.owned == c_owned, [downs, pl.jet_on, Store.save.owned])
	gm.on_down = keep_down
	gm.begin(14); var shp: Ship = w.ship; var k_bee = gm.mid
	pl.invuln = 0.0; pl.hp = 1.0; pl.hurt(50, Vector3.ZERO); gm.update(0.02); var k_over: bool = gm.ended
	en.damage(k_bee, 1e6, k_bee.pos, Vector3(0, 0, 1), false)
	check("bug 11: in 4-2 the hall's key comes only with the queen bee, and not once the run is over (fallen, the queen shot after gets you nothing)",
		k_over and not shp.key and not Store.save.cleared.has(14), [k_over, shp.key])
	var mn = load("res://scripts/main.gd")
	check("bug 11: in the second after you fall the phone's back button does nothing (the result is on its way)", mn.back_action("down", "", false) == "none", mn.back_action("down", "", false))
	# 12: a stage cleared in the air: the jetpack off and down on the floor for the way out
	Store.save = Store.save0(); gm.begin(1); pl.invuln = 1e9
	var gy := Phys.ground_at(pl.pos.x, pl.pos.y + 1.0, pl.pos.z, Player.R); var g_exp := Phys.ground_at(pl.pos.x, gy + 7.0, pl.pos.z, Player.R)
	pl.pos.y = gy + 7.0; pl.jet_on = true; pl.grounded = false; pl.vel.y = 2.0
	gm.finish()
	check("bug 12: a stage cleared while flying turns the jetpack off and sets you on the floor for the way out, as the browser game's",
		gm.ended and not pl.jet_on and g_exp < gy + 6.0 and absf(pl.pos.y - g_exp) < 1e-4 and pl.vel.y == 0.0, [gm.ended, pl.jet_on, pl.pos.y, g_exp])
	# 13: the jetpack does not start on an animal, thrown, down (stage 5) or held (bedtime); on your feet it does
	Store.save = Store.save0(); gm.begin(1); var fake := Enemies.Foe.new(); var jt := []
	for how in ["none", "ride", "toss", "out", "held"]:
		pl.jet_end(); Store.save.items.jet = 1; pl.stun_t = 0.0; pl.jet_last_tap = -9.0
		en.animals.m = fake if how == "ride" else null; pl.toss_on = how == "toss"; pl.out = how == "out"; pl.held = how == "held"
		pl.jet_tap(100.0); pl.jet_tap(100.1); jt.push_back([pl.jet_on, int(Store.save.items.jet)])
	en.animals.m = null; pl.toss_on = false; pl.out = false; pl.held = false; pl.jet_end()
	check("bug 13: the jetpack does not start (nor use up its one go) on an animal or thrown, as the browser game's, nor down or held in stage 5; on your feet it does",
		jt == [[true, 0], [false, 1], [false, 1], [false, 1], [false, 1]], jt)
	Store.save = keep_save

# ---------------- aimed, no gun hides what you aim at (1.5.5) ----------------
## the triangles of what is drawn under root (but not under skip, nor a part marked "no_clear"), in the eye's space with root at `at`
func _tris(root: Node3D, at: Vector3, skip: Node = null) -> PackedVector3Array:
	var out := PackedVector3Array()
	for n in root.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null or mi.has_meta("no_clear") or (skip != null and skip.is_ancestor_of(mi)): continue
		var t := mi.transform; var p := mi.get_parent(); var shown := mi.visible
		while p != null and p != root: shown = shown and (p as Node3D).visible; t = (p as Node3D).transform * t; p = p.get_parent()
		if not shown: continue
		for v in mi.mesh.get_faces(): out.push_back(t * v + at)
	return out
## the rays from the eye through the middle of the screen and two rings about it (radius r, a tangent): those that hit something
func _hits(tris: PackedVector3Array, r: float) -> int:
	var dirs := [Vector3(0, 0, -1)]
	for ring: float in [0.5, 0.97]:
		for i in 12: dirs.push_back(Vector3(cos(i * TAU / 12.0) * r * ring, sin(i * TAU / 12.0) * r * ring, -1.0).normalized())
	var hit := 0
	for d: Vector3 in dirs:
		for i in range(0, tris.size(), 3):
			if Geometry3D.ray_intersects_triangle(Vector3.ZERO, d, tris[i], tris[i + 1], tris[i + 2]) != null: hit += 1; break
	return hit
func _aim_clear() -> void:
	var holder := Node3D.new(); add_child(holder); var gmm := GunModels.new(); gmm.build(holder); var bad := []; var lifted := 0
	for id in Weapons.ORDER:
		var M: Dictionary = gmm.models[id]; var g: Node3D = M.g; g.visible = true
		var sights := ["iron"]
		for pid in (M.parts.sight as Dictionary).keys(): sights.push_back(pid)
		for sg in sights:
			gmm.apply_look(id, {"sight": sg, "muzzle": "none", "under": "none", "paint": "base"})
			for slot in ["muzzle", "under"]:   # (the biggest of each on at once: the worst it can be)
				for k in M.parts[slot]: (M.parts[slot][k] as Node3D).visible = true
			var optic: Node3D = M.parts.sight.get(sg)
			var at: Vector3 = gmm.ads(id); var n := _hits(_tris(g, at, optic), GunModels.CLEAR * 0.999)
			if sg == "iron" and _hits(_tris(g, Vector3(0, -GunModels.MUZZLE[id][2], GunModels.HIP[id][3])), GunModels.CLEAR * 0.999) > 0: lifted += 1   # (held as before: on the sight line)
			if n > 0: bad.push_back("%s %s: %d" % [id, sg, n])
			if optic != null and _hits(_tris(optic, at + optic.position), 0.0) == 0: bad.push_back("%s %s: the optic is off the eye line" % [id, sg])
		g.visible = false
	# the parts' materials are one set for all eight guns; the machine gun's heat as the browser game's (in its linear numbers)
	var pm_with := Weapons.ORDER.filter(func(i): return (gmm.models[i].parts.muzzle as Dictionary).has("sup"))
	var pm_mat := func(i) -> Material: return ((gmm.models[i].parts.muzzle.sup as Node3D).get_child(0) as MeshInstance3D).material_override
	var pm_same: bool = pm_with.size() >= 2 and pm_with.all(func(i): return pm_mat.call(i) == pm_mat.call(pm_with[0]))
	# (since 1.26.0 the machine gun is of M4Art's make: its metal heats in that shader, its polymer does not)
	gmm.heat("lmg", 1.0); var ht_art: ShaderMaterial = gmm.models.lmg.art; var ht_k1 := float(ht_art.get_shader_parameter("heat")); var ht_code: String = M4Art.SHADER
	var ht_ok: bool = absf(ht_k1 - 1.0) < 1e-6 and ht_code.contains("float hot = (pat == 1 || pat == 2) ? heat : 0.0;") and ht_code.contains("base = mix(base, vec3(0.5412, 0.0510, 0.0235), hot * 0.85);") \
		and ht_code.contains("+ vec3(0.42, 0.012, 0.004) * hot);") and absf(0.5412 - 0x8a / 255.0) < 1e-4 and absf(0.0510 - 0x0d / 255.0) < 1e-4 and absf(0.0235 - 0x06 / 255.0) < 1e-4 and (gmm.models.lmg.hot as Array).is_empty()
	gmm.heat("lmg", 0.0); ht_ok = ht_ok and absf(float(ht_art.get_shader_parameter("heat"))) < 1e-6 and (gmm.models.rifle.art.get_shader_parameter("heat") == null or absf(float(gmm.models.rifle.art.get_shader_parameter("heat"))) < 1e-6)
	var hd_all := 0; var hd_bad := 0
	for hd_n in holder.find_children("*", "MeshInstance3D", true, false):
		var hd_m = (hd_n as MeshInstance3D).material_override
		if hd_m is BaseMaterial3D and (hd_m as BaseMaterial3D).transparency == BaseMaterial3D.TRANSPARENCY_DISABLED:
			hd_all += 1; hd_bad += 0 if (hd_m as BaseMaterial3D).stencil_reference == MoonShadow.HAND and (hd_m as BaseMaterial3D).stencil_flags == BaseMaterial3D.STENCIL_FLAG_WRITE else 1
	check("the gun in your hands marks its pixels (MoonShadow.HAND), and the occlusion passes them by from the mark alone (no 0.9 m cut, so a wall you stand against keeps its occlusion)",
		hd_all > 100 and hd_bad == 0 and MoonShadow.HAND == 4 and AoView.APPLY_SHADER.contains("compare_greater, 3") and not AoView.APPLY_SHADER.contains("near_skip"), [hd_all, hd_bad])
	check("the guns' parts share one set of materials; the machine gun's metal heats to the browser game's red (its paint towards 0x8a0d06 by 0.85, a glow of 0.42, 0.012, 0.004, in their linear numbers) and cools back, no other gun with it", pm_same and ht_ok, [pm_with, ht_k1])
	var MS = load("res://scripts/main.gd")
	for id in Toys.ORDER:
		var t := Toys.build(id); holder.add_child(t)
		var off: Vector2 = GunModels.clear_offset(t, MS.TOY_ADS, GunModels.CLEAR, MS.TOY_TURNS)
		var n2 := _hits(_tris(t, MS.TOY_ADS + Vector3(off.x, off.y, 0)), GunModels.CLEAR * 0.999); var n0 := _hits(_tris(t, MS.TOY_ADS), GunModels.CLEAR * 0.999)
		if n2 > 0: bad.push_back("toy %s: %d" % [id, n2])
		if n0 > 0: lifted += 1
	check("aimed, no gun hides what you aim at: nothing of the eight guns (iron sights or any optic, the biggest muzzle and under-barrel parts on) nor the nine toy guns comes within 6 %% of the screen's height of the middle, by rays through the middle; an optic's window stays on the eye line; held as before, %d of the 17 covered it" % lifted,
		bad.is_empty() and lifted >= 12, bad)
	holder.free()

# ---------------- the rifle remodelled as the reference pictures' M4 (1.19.0) ----------------
func _rifle_art() -> void:
	var holder := Node3D.new(); add_child(holder); var gmm := GunModels.new(); gmm.build(holder)
	var M: Dictionary = gmm.models.rifle; var g: Node3D = M.g; g.visible = true
	var piece := func(n: String) -> Node3D: return g.get_node_or_null("m4_" + n) as Node3D
	var names: Array = M4Art.pieces().map(func(pc): return str(pc[0]))
	var all_there := names.all(func(n): return piece.call(n) is MeshInstance3D and ((piece.call(n) as MeshInstance3D).material_override == M.art))
	var box := AABB(); var first := true
	gmm.apply_look("rifle", {"sight": "iron", "muzzle": "none", "under": "none", "paint": "base"})
	for n in names:
		var mi: MeshInstance3D = piece.call(n)
		if not mi.visible: continue
		var b := mi.get_aabb(); box = b if first else box.merge(b); first = false
	check("the rifle is the pictures' M4: %d pieces of M4Art's, each its own mesh on the rifle's one material, as long as the rifle always was (the muzzle at -0.56 m, the butt at +0.38 m)" % names.size(),
		M.has("art") and names.size() == 17 and all_there and absf(box.position.z - (-0.56)) < 0.002 and absf(box.end.z - 0.38) < 0.004 and box.size.x < 0.08, [box])
	var shown := func(list: Array) -> Array: return list.map(func(n): return (piece.call(n) as Node3D).visible)
	var iron_up: Array = shown.call(["fsb_frame", "fsb_post", "buis_up", "peq_top", "fsb_fold", "buis_down", "peq_left", "hider"])
	var lift_i: float = gmm.lift.rifle
	gmm.apply_look("rifle", {"sight": "holo", "muzzle": "sup", "under": "vgrip", "paint": "base"})
	var optic_on: Array = shown.call(["fsb_frame", "fsb_post", "buis_up", "peq_top", "fsb_fold", "buis_down", "peq_left", "hider"])
	var lift_o: float = gmm.lift.rifle
	check("as the pictures show it: with the iron sights up, the front sight's frame and post stand, the rear sight is up and the tan laser box rides on top; with an optic on, the front sight lies folded, the rear sight is down and the laser box goes to the left rail (out of the sight's way); the A2 flash hider only when no muzzle part takes its place",
		iron_up == [true, true, true, true, false, false, false, true] and optic_on == [false, false, false, false, true, true, true, false], [iron_up, optic_on])
	var ys: float = GunModels.MUZZLE.rifle[2] + float(M.lift_optic); var riser := ys - M4Art.WIN_UP - M4Art.RAIL_TOP
	var fold_top := 0.0
	var fb := (piece.call("fsb_fold") as MeshInstance3D).get_aabb(); fold_top = fb.end.y
	check("aimed, the rifle goes down only as far as it must: with the iron sights over the front sight (%.1f cm), with an optic only past its rails and parts (%.1f cm), the folded front sight lying low on the barrel (its top %.1f cm over the bore line); so the holographic sight stands on the rail as the picture's (%.1f mm under it), its window's middle on your eye" % [lift_i * 100.0, lift_o * 100.0, (fold_top - M4Art.BORE) * 100.0, riser * 1000.0],
		lift_o < lift_i - 0.02 and absf(lift_o - float(M.lift_optic)) < 1e-6 and riser >= 0.0 and riser < 0.006 and fold_top < M4Art.RAIL_TOP - 0.01, [lift_i, lift_o, riser, fold_top])
	gmm.apply_look("rifle", {"sight": "iron", "muzzle": "none", "under": "none", "paint": "tan"})
	var art: ShaderMaterial = M.art
	var tan_on: bool = float(art.get_shader_parameter("paint_on")) > 0.5 and (art.get_shader_parameter("paint") as Color).is_equal_approx(Color("b39466"))
	gmm.apply_look("rifle", {"sight": "iron", "muzzle": "none", "under": "none", "paint": "gold"})
	var gold_on: bool = absf(float(art.get_shader_parameter("paint_metal")) - 0.95) < 1e-6 and absf(float(art.get_shader_parameter("paint_rough")) - 0.2) < 1e-6
	gmm.apply_look("rifle", {"sight": "iron", "muzzle": "none", "under": "none", "paint": "base"})
	var base_off: bool = float(art.get_shader_parameter("paint_on")) < 0.5 and float(art.get_shader_parameter("paint_metal")) < 0.0
	var other: ShaderMaterial = M4Art.mat()
	check("the customisation's paint goes onto the rifle's own material (desert tan, gold with its own shine) and comes off again; each rifle has its own (one gun's paint is not another's), the parts one shared",
		tan_on and gold_on and base_off and other != art and other.get_shader_parameter("paint_on") in [null, 0.0] and M4Art.parts_mat() == M4Art.parts_mat(), [tan_on, gold_on, base_off])
	holder.free()

# ---------------- the shotgun remodelled as the reference pictures' pump gun (1.20.0) ----------------
func _shotgun_art() -> void:
	var holder := Node3D.new(); add_child(holder); var gmm := GunModels.new(); gmm.build(holder)
	var M: Dictionary = gmm.models.shotgun; var g: Node3D = M.g; g.visible = true
	var piece := func(n: String) -> Node3D: return g.get_node_or_null("sg_" + n) as Node3D
	var names: Array = ShotgunArt.pieces().map(func(pc): return str(pc[0]))
	var all_there := names.all(func(n): return piece.call(n) is MeshInstance3D and ((piece.call(n) as MeshInstance3D).material_override == M.art))
	gmm.apply_look("shotgun", {"sight": "iron", "muzzle": "none", "under": "none", "paint": "base"})
	var box := AABB(); var first := true
	for n in names:
		var mi: MeshInstance3D = piece.call(n)
		if not mi.visible: continue
		var b := mi.get_aabb(); box = b if first else box.merge(b); first = false
	check("the shotgun is the pictures' pump gun: %d pieces of ShotgunArt's, each its own mesh on the gun's one material (M4Art's make, not the rifle's own), as long as the shotgun always was (the muzzle at -0.62 m, the butt at +0.40 m)" % names.size(),
		M.has("art") and names.size() == 12 and all_there and M.art != gmm.models.rifle.art and absf(box.position.z - (-0.62)) < 0.002 and absf(box.end.z - 0.40) < 0.004 and box.size.x < 0.08, [box])
	var shown := func(list: Array) -> Array: return list.map(func(n): return (piece.call(n) as Node3D).visible)
	var sights := ["fsight", "ghost", "fsight_fold", "ghost_down"]
	var iron_up: Array = shown.call(sights); var lift_i: float = gmm.lift.shotgun
	gmm.apply_look("shotgun", {"sight": "holo", "muzzle": "sup", "under": "vgrip", "paint": "base"})
	var optic_on: Array = shown.call(sights); var lift_o: float = gmm.lift.shotgun
	check("with the iron sights the front sight's ears and the ghost ring stand; with an optic on both lie folded out of its way, so aimed the gun goes down only as far as its barrel and parts need (iron sights %.1f cm, an optic %.1f cm), and the optic stands that much over the rail" % [lift_i * 100.0, lift_o * 100.0],
		iron_up == [true, true, false, false] and optic_on == [false, false, true, true] and lift_o < lift_i and absf(lift_o - float(M.lift_optic)) < 1e-6, [iron_up, optic_on, lift_i, lift_o])
	# the pump: back after a shot (with what hangs under it and your left hand), home by the pump's sound
	var pm: Node3D = piece.call("pump"); var vg: Node3D = M.parts.under.vgrip; var lh: Node3D = M.hands[2]
	var z0 := [pm.position.z, vg.position.z, lh.position.z]
	var MS = load("res://scripts/main.gd")
	var ks := [MS.pump_k(0.0), MS.pump_k(0.16), MS.pump_k(0.3), MS.pump_k(9.0)]
	gmm.pump("shotgun", MS.pump_k(0.16))
	var back := [pm.position.z - z0[0], vg.position.z - z0[1], lh.position.z - z0[2]]
	gmm.pump("shotgun", MS.pump_k(0.3))
	var home := [pm.position.z - z0[0], vg.position.z - z0[1], lh.position.z - z0[2]]
	check("after each shot the pump goes back %.0f cm, what hangs under it and your left hand with it, and is home again by 0.28 s, as the pump's sound plays; the rifle has no pump" % (ShotgunArt.PUMP_STROKE * 100.0),
		ks[0] == 0.0 and ks[1] > 0.95 and ks[2] == 0.0 and ks[3] == 0.0 and back.all(func(d): return absf(d - ShotgunArt.PUMP_STROKE) < 1e-4) and home.all(func(d): return absf(d) < 1e-6)
		and (gmm.models.rifle.pump as Array).is_empty(), [ks, back, home])
	# the flash at the end of whatever is on the muzzle; the paint on the gun's own material
	var fz := {}; var tips := {}
	for mz in ["none", "sup", "comp", "hider"]:
		gmm.apply_look("shotgun", {"sight": "iron", "muzzle": mz, "under": "none", "paint": "base"}); fz[mz] = float(M.flash_z)
		if mz != "none":
			var t := 0.0
			for c in (M.parts.muzzle[mz] as Node3D).get_children(): t = minf(t, (c as MeshInstance3D).get_aabb().position.z)
			tips[mz] = t
	gmm.apply_look("shotgun", {"sight": "iron", "muzzle": "none", "under": "none", "paint": "olive"})
	var art: ShaderMaterial = M.art
	var olive_on: bool = float(art.get_shader_parameter("paint_on")) > 0.5 and (art.get_shader_parameter("paint") as Color).is_equal_approx(Color("59633f"))
	check("the muzzle's flash comes out of the end of whatever is on it (the barrel at -0.62 m, the can at -0.72, the brake at -0.66, the hider at -0.67), and the customisation's paint goes onto the shotgun's own material",
		absf(float(fz.none) - (-0.62)) < 1e-6 and absf(float(fz.sup) - float(tips.sup)) < 0.002 and absf(float(fz.comp) - float(tips.comp)) < 0.002 and absf(float(fz.hider) - float(tips.hider)) < 0.002 and olive_on, [fz, tips])
	holder.free()

# ---------------- the SMG remodelled as the reference pictures' MP5-style gun (1.21.0) ----------------
func _smg_art() -> void:
	var holder := Node3D.new(); add_child(holder); var gmm := GunModels.new(); gmm.build(holder)
	var M: Dictionary = gmm.models.smg; var g: Node3D = M.g; g.visible = true
	var piece := func(n: String) -> Node3D: return g.get_node_or_null("smg_" + n) as Node3D
	var names: Array = SmgArt.pieces().map(func(pc): return str(pc[0]))
	var all_there := names.all(func(n): return piece.call(n) is MeshInstance3D and ((piece.call(n) as MeshInstance3D).material_override == M.art))
	gmm.apply_look("smg", {"sight": "iron", "muzzle": "none", "under": "none", "paint": "base"})
	var box := AABB(); var first := true
	for n in names:
		var mi: MeshInstance3D = piece.call(n)
		if not mi.visible: continue
		var b := mi.get_aabb(); box = b if first else box.merge(b); first = false
	check("the SMG is the pictures' gun of the MP5's kind: %d pieces of SmgArt's, each its own mesh on the gun's one material (M4Art's make, not the rifle's nor the shotgun's own), as long as the SMG always was (the muzzle at -0.26 m, the butt at +0.316 m)" % names.size(),
		M.has("art") and names.size() == 16 and all_there and M.art != gmm.models.rifle.art and M.art != gmm.models.shotgun.art and absf(box.position.z - (-0.26)) < 0.002
		and absf(box.end.z - 0.316) < 0.004 and box.size.x < 0.07, [box])
	var shown := func(list: Array) -> Array: return list.map(func(n): return (piece.call(n) as Node3D).visible)
	var sw := ["fsight", "peq_top", "fsight_fold", "peq_left", "hider"]
	var iron_up: Array = shown.call(sw); var lift_i: float = gmm.lift.smg
	var lifts := {}; var sights_on := {}
	for sg in ["dot", "holo", "x2"]:
		gmm.apply_look("smg", {"sight": sg, "muzzle": "sup", "under": "vgrip", "paint": "base"}); lifts[sg] = float(gmm.lift.smg)
		sights_on[sg] = shown.call(sw)
	var optic_on: Array = sights_on.dot
	check("as the pictures show it: with the iron sights the hooded front sight stands and the tan laser box rides on the cocking tube; with an optic on, the hood lies folded flat and the laser box goes to the left rail (out of the sight's way); the slotted flash hider only when no muzzle part takes its place",
		iron_up == [true, true, false, false, true] and sights_on.values().all(func(v): return v == [false, false, true, true, false]), [iron_up, optic_on])
	var ys_d: float = GunModels.MUZZLE.smg[2] + float(lifts.dot); var ys_h: float = GunModels.MUZZLE.smg[2] + float(lifts.holo)
	var riser := ys_h - M4Art.WIN_UP - SmgArt.RAIL_TOP
	var fold_top := (piece.call("fsight_fold") as MeshInstance3D).get_aabb().end.y
	var own_dot: Node3D = M.parts.sight.dot; var dot_box := AABB(); var lens_y := -1.0
	for c in own_dot.get_children():
		var mi := c as MeshInstance3D
		if mi.mesh is ArrayMesh: dot_box = mi.get_aabb()
		elif mi.mesh is CylinderMesh: lens_y = mi.position.y
	check("aimed, the SMG goes down only as far as it must: past the hood with the iron sights (%.1f cm), with an optic only past its tube, rails and parts (%.1f cm), the folded hood no higher than the block it lies on (%.1f cm over the bore); the holographic sight stands on its rail as low as it can (%.1f mm over it), so the gun goes down further for it (%.1f cm); the red dot is the pictures' own micro sight on its mount, its lens on the eye line; the rifle's and the shotgun's optics as before" % [lift_i * 100.0, float(lifts.dot) * 100.0, (fold_top - SmgArt.BORE) * 100.0, riser * 1000.0, float(lifts.holo) * 100.0],
		float(lifts.dot) < lift_i - 0.02 and absf(float(lifts.dot) - float(M.lift_optic)) < 1e-6 and absf(float(lifts.x2) - float(M.lift_optic)) < 1e-6 and float(lifts.holo) > float(lifts.dot)
		and absf(float(lifts.holo) - float(M.lift_sight.holo)) < 1e-6 and riser >= 0.0 and riser < 0.001 and fold_top < SmgArt.TUBE_Y + SmgArt.TUBE_R + 0.001
		and dot_box.position.y < SmgArt.RAIL_TOP and dot_box.position.y > SmgArt.RAIL_TOP - 0.01 and absf(lens_y - ys_d) < 1e-6 and absf(dot_box.get_center().z - SmgArt.SIGHT_Z) < 0.01
		and [gmm.models.rifle, gmm.models.shotgun].all(func(R): return (R.lift_sight as Dictionary).values().all(func(v): return absf(float(v) - float(R.lift_optic)) < 1e-6)),
		[lift_i, lifts, riser, fold_top, dot_box, lens_y, ys_d])
	var fz := {}; var tips := {}; var off := []
	for gid in ["smg", "rifle", "shotgun"]:   # (each art gun's: its muzzle parts its own, not its own hider's mesh)
		var GM: Dictionary = gmm.models[gid]
		for mz in ["none", "sup", "comp", "hider"]:
			gmm.apply_look(gid, {"sight": "iron", "muzzle": mz, "under": "none", "paint": "base"})
			if gid == "smg": fz[mz] = float(GM.flash_z)
			if mz != "none":
				var t := 0.0
				for c in (GM.parts.muzzle[mz] as Node3D).get_children(): t = minf(t, (c as MeshInstance3D).get_aabb().position.z)
				if gid == "smg": tips[mz] = t
				if absf(t - float(GM.flash_z)) > 0.002: off.push_back("%s %s: %.3f, the flash at %.3f" % [gid, mz, t, float(GM.flash_z)])
	var ug := (((M.parts.under.vgrip as Node3D).get_child(0) as MeshInstance3D).get_aabb() as AABB)
	gmm.apply_look("smg", {"sight": "iron", "muzzle": "none", "under": "none", "paint": "pink"})
	var art: ShaderMaterial = M.art
	var pink_on: bool = float(art.get_shader_parameter("paint_on")) > 0.5 and (art.get_shader_parameter("paint") as Color).is_equal_approx(Color("e27aa8"))
	check("the muzzle's flash comes out of the end of whatever is on it (the hider at -0.26 m, the can at -0.37, the brake at -0.30, the three-prong hider at -0.31; the rifle's and the shotgun's parts each their own too); the grips clamp onto the handguard's bottom rail; the customisation's paint goes onto the SMG's own material",
		absf(float(fz.none) - (-0.26)) < 1e-6 and absf(float(fz.sup) - (-0.37)) < 1e-6 and absf(float(fz.comp) - (-0.30)) < 1e-6 and absf(float(fz.hider) - (-0.31)) < 1e-6 and off.is_empty()
		and absf(ug.end.y - SmgArt.UNDER_TEETH) < 0.003 and absf(ug.get_center().z - SmgArt.UNDER_Z) < 0.01 and pink_on, [fz, tips, off, ug])
	holder.free()

# ---------------- the sniper rifle remodelled as the reference pictures' bolt-action rifle (1.22.0) ----------------
func _sniper_art() -> void:
	var holder := Node3D.new(); add_child(holder); var gmm := GunModels.new(); gmm.build(holder)
	var M: Dictionary = gmm.models.sniper; var g: Node3D = M.g; g.visible = true
	var piece := func(n: String) -> Node3D: return g.get_node_or_null("sn_" + n) as Node3D
	var names: Array = SniperArt.pieces().map(func(pc): return str(pc[0]))
	var all_there := names.all(func(n): return piece.call(n) is MeshInstance3D and ((piece.call(n) as MeshInstance3D).material_override == M.art))
	gmm.apply_look("sniper", {"sight": "iron", "muzzle": "none", "under": "none", "paint": "base"})
	var box := AABB(); var first := true
	for n in names:
		var mi: MeshInstance3D = piece.call(n)
		if not mi.visible: continue
		var b := mi.get_aabb(); box = b if first else box.merge(b); first = false
	check("the sniper rifle is the pictures' bolt-action rifle: %d pieces of SniperArt's (its scope among them: it has no sight to change), each its own mesh on the gun's one material, as long as it always was (the muzzle at -0.70 m, the butt at +0.42 m); aimed it still goes down out of what you aim at (%.1f cm) before the scope's view comes up" % [names.size(), float(gmm.lift.sniper) * 100.0],
		M.has("art") and names.size() == 13 and all_there and [gmm.models.rifle, gmm.models.shotgun, gmm.models.smg].all(func(R): return R.art != M.art) and absf(box.position.z - (-0.70)) < 0.002
		and absf(box.end.z - 0.42) < 0.004 and box.size.x < 0.1 and (M.parts.sight as Dictionary).is_empty() and float(gmm.lift.sniper) > 0.03, [box, gmm.lift.sniper])
	var fz := {}; var off := []
	for mz in ["none", "sup", "comp", "hider"]:
		gmm.apply_look("sniper", {"sight": "iron", "muzzle": mz, "under": "none", "paint": "base"}); fz[mz] = float(M.flash_z)
		if mz != "none":
			var t := 0.0
			for c in (M.parts.muzzle[mz] as Node3D).get_children(): t = minf(t, (c as MeshInstance3D).get_aabb().position.z)
			if absf(t - float(M.flash_z)) > 0.002: off.push_back("%s %.3f" % [mz, t])
	var brake_alone: bool = (piece.call("brake") as Node3D).visible == false
	gmm.apply_look("sniper", {"sight": "iron", "muzzle": "none", "under": "none", "paint": "base"}); brake_alone = brake_alone and (piece.call("brake") as Node3D).visible
	var ug := (((M.parts.under.vgrip as Node3D).get_child(0) as MeshInstance3D).get_aabb() as AABB)
	var rails := (M.parts.under as Dictionary).values().all(func(u): return (u as Node3D).get_child_count() >= 2)
	gmm.apply_look("sniper", {"sight": "iron", "muzzle": "none", "under": "none", "paint": "olive"})
	var art: ShaderMaterial = M.art
	var olive_on: bool = float(art.get_shader_parameter("paint_on")) > 0.5 and (art.get_shader_parameter("paint") as Color).is_equal_approx(Color("59633f"))
	check("the three-port brake only when no muzzle part takes its place; the flash comes out of the end of whatever is on the muzzle (the brake at -0.70 m, the can at -0.85, the brake part at -0.74, the hider at -0.75); the grips and the laser clamp onto a short rail they bring under the fore-end; the customisation's paint goes onto the rifle's own material",
		brake_alone and absf(float(fz.none) - (-0.70)) < 1e-6 and absf(float(fz.sup) - (-0.85)) < 1e-6 and absf(float(fz.comp) - (-0.74)) < 1e-6 and absf(float(fz.hider) - (-0.75)) < 1e-6
		and off.is_empty() and absf(ug.end.y - (SniperArt.UNDER_TEETH + 0.001)) < 0.002 and absf(ug.get_center().z - SniperArt.UNDER_Z) < 0.01 and rails and olive_on, [fz, off, ug, rails])
	# the bolt's cycle after a shot: the hand onto its ball, the handle up, back (the case out), forward, down, the hand home
	var cy := [SniperArt.cycle(0.0), SniperArt.cycle(0.33), SniperArt.cycle(0.4), SniperArt.cycle(0.52), SniperArt.cycle(0.7)]
	var bolt: Node3D = piece.call("bolt"); var sleeve: Node3D = piece.call("sleeve"); var glove: Node3D = M.hands[0]; var case_n: Node3D = M.case
	var p0: Vector3 = glove.position
	gmm.bolt("sniper", 0.25); var case_in := case_n.visible
	gmm.bolt("sniper", 0.33)
	var knob_at: Vector3 = bolt.transform * SniperArt.KNOB
	var back_ok := absf(bolt.transform.origin.z - SniperArt.BOLT_BACK * cy[1].z) < 1e-4 and absf(sleeve.position.z - SniperArt.BOLT_BACK * cy[1].z) < 1e-4 and knob_at.y > SniperArt.KNOB.y + 0.03
	var hand_on := glove.position.distance_to(knob_at) < 1e-4
	gmm.bolt("sniper", 0.42); var case_out := case_n.visible and case_n.position.distance_to(SniperArt.PORT) > 0.05
	gmm.bolt("sniper", 2.0)
	var home := bolt.transform.is_equal_approx(Transform3D.IDENTITY) and sleeve.position.is_zero_approx() and glove.position.is_equal_approx(p0) and not case_n.visible
	check("after each shot the bolt works, as the first picture shows it: your hand goes from the grip onto its ball, the handle comes up, the bolt back %.1f cm (its sleeve with it) and the empty case is thrown out of the port, then forward and down by the bolt's sound (0.52 s), your hand back on the grip" % (SniperArt.BOLT_BACK * 100.0),
		cy[0] == Vector3.ZERO and cy[1].is_equal_approx(Vector3.ONE) and cy[2].z < cy[1].z and cy[3].y < 0.01 and cy[3].z == 0.0 and cy[4] == Vector3.ZERO
		and back_ok and hand_on and not case_in and case_out and home and (gmm.models.rifle.bolt as Array).is_empty(), [cy, back_ok, hand_on, case_in, case_out, home])
	holder.free()

func _rocket_art() -> void:
	var holder := Node3D.new(); add_child(holder); var gmm := GunModels.new(); gmm.build(holder)
	var M: Dictionary = gmm.models.rocket; var g: Node3D = M.g; g.visible = true
	var piece := func(n: String) -> MeshInstance3D: return g.get_node_or_null("rk_" + n) as MeshInstance3D
	var names: Array = RocketArt.pieces().map(func(pc): return str(pc[0]))
	var all_there := names.all(func(n): return piece.call(n) != null and (piece.call(n) as MeshInstance3D).material_override == M.art and (piece.call(n) as MeshInstance3D).visible)
	gmm.apply_look("rocket", {"sight": "iron", "muzzle": "none", "under": "none", "paint": "base"})
	var box := AABB(); var first := true
	for n in names:
		var b := (piece.call(n) as MeshInstance3D).get_aabb(); box = b if first else box.merge(b); first = false
	var no_parts := ["sight", "muzzle", "under"].all(func(sl): return (M.parts[sl] as Dictionary).is_empty())
	var others_own := [gmm.models.rifle, gmm.models.shotgun, gmm.models.smg, gmm.models.sniper].all(func(R): return R.art != M.art)
	check("the rocket launcher is the pictures' launcher: %d pieces of RocketArt's (the bumpers, the tube, the sight unit, its day sight, the straps, the handle, the trigger housing and three grips), each its own mesh on its one material, as long as it always was (its front at -0.72 m, its back at +0.24 m); nothing of the customisation's goes on it; aimed it goes down out of what you aim at (%.1f cm)" % [names.size(), float(gmm.lift.rocket) * 100.0],
		M.has("art") and names.size() == 10 and all_there and others_own and absf(box.position.z - (-0.72)) < 0.004 and absf(box.end.z - 0.24) < 0.004 and box.size.x < 0.2
		and no_parts and float(gmm.lift.rocket) > 0.05 and GunModels.clear_lift(g, gmm.ads("rocket"), GunModels.CLEAR) < 1e-4, [box, gmm.lift.rocket])
	# the rocket in the tube's mouth while one is loaded, none while it is empty; your hands on its pistol grip and its fore grip
	var tip: MeshInstance3D = M.tip; var tb := tip.get_aabb()
	gmm.load_rocket("rocket", -1.0, true); var shown := tip.visible and tip.position == Vector3.ZERO
	gmm.load_rocket("rocket", -1.0, false); var gone := not tip.visible
	var in_mouth := tb.position.z > box.position.z and tb.position.z < RocketArt.zp(RocketArt.NOSE) and Vector2(tb.get_center().x, tb.get_center().y - RocketArt.BORE).length() < 0.002 and tb.size.x < RocketArt.MOUTH_R * 2.0
	var gp := (piece.call("grip") as MeshInstance3D).get_aabb(); var fg := (piece.call("fgrip") as MeshInstance3D).get_aabb()
	var right: Vector3 = (M.hands[0] as Node3D).position; var left: Vector3 = (M.hands[2] as Node3D).position
	var on_grips := gp.has_point(right) and fg.has_point(left) and right.is_equal_approx(RocketArt.GRIP) and left.is_equal_approx(RocketArt.FORE)
	check("while a rocket is loaded its seeker shows in the tube's mouth, a little inside the bumper's face; fired, the mouth is empty; your right hand is on the pistol grip and your left on the fore grip under the sight unit",
		shown and gone and in_mouth and on_grips, [shown, gone, tb, right, left])
	# the reload, as the first picture shows it: the left hand off the grip, back with the next rocket beside the mouth, in line, pushed in, back on the grip
	var p0: Vector3 = (M.hands[2] as Node3D).get_meta("p0"); var arm: Node3D = M.hands[3]; var a0: Vector3 = arm.get_meta("p0")
	var caps := (piece.call("caps") as MeshInstance3D).get_aabb()
	var st := {}
	for k: float in [0.2, 0.44, 0.54, 0.7, 0.8, 1.0]:
		gmm.load_rocket("rocket", k, false)
		st[k] = [tip.visible, tip.position, (M.hands[2] as Node3D).position, arm.position - a0]
	var off_grip: bool = not st[0.2][0] and (st[0.2][2] as Vector3).distance_to(p0) > 0.15
	var beside: bool = st[0.44][0] and (st[0.44][1] as Vector3).x < -0.1 and absf((st[0.44][1] as Vector3).z + RocketArt.LOAD_SLIDE) < 1e-4 and not AABB(tb.position + st[0.44][1], tb.size).intersects(caps)
	var in_line: bool = (st[0.54][1] as Vector3).is_equal_approx(Vector3(0, 0, -RocketArt.LOAD_SLIDE)) and AABB(tb.position + st[0.54][1], tb.size).position.z + tb.size.z < box.position.z + 0.01
	var pushing: bool = (st[0.7][1] as Vector3).z > -RocketArt.LOAD_SLIDE and (st[0.7][1] as Vector3).z < 0.0 and (st[0.7][2] as Vector3).is_equal_approx(st[0.7][1] + RocketArt.PALM)
	var home: bool = (st[0.8][1] as Vector3).is_zero_approx() and (st[1.0][2] as Vector3).is_equal_approx(p0) and (st[1.0][3] as Vector3).is_zero_approx() and st[1.0][0]
	var arm_with := (st[0.44][3] as Vector3).is_equal_approx((st[0.44][2] as Vector3) - p0)
	gmm.load_rocket("rocket", -1.0, true)
	var hold: Vector4 = GunModels.reload_tip("rocket", 0.5); var arch: Vector4 = GunModels.reload_tip("rifle", 0.5)
	var turned := absf(hold.w - 0.42) < 1e-6 and hold.x < 0.1 and GunModels.reload_tip("rocket", 0.0) == Vector4.ZERO and GunModels.reload_tip("rocket", 1.0).is_zero_approx() and GunModels.reload_tip("rocket", 0.7).is_equal_approx(hold)
	var others := arch.is_equal_approx(Vector4(0.5, 0.6, 0.06, 0.0)) and GunModels.reload_tip("sniper", 0.0).is_zero_approx()
	var shoulder: bool = GunModels.hip("rocket").z + box.end.z > 0.0 and float(GunModels.HIP_YAW.rocket) > 0.0 and GunModels.HIP_YAW.keys().all(func(k): return k in ["rocket", "pistol", "lmg"])   # (the pistol turned in too since 1.25.0, the machine gun since 1.26.0)
	check("its reload, as the first picture shows it: your left hand leaves the fore grip, comes back with the next rocket beside the tube's mouth on your side, brings it in line %.0f cm ahead of the mouth, pushes it in by its nose (your arm going with it) and goes back to the grip; the launcher is held turned in a little while you do (its front %.2f rad in, others still tip and roll over), and on your shoulder its back is past your eye" % [RocketArt.LOAD_SLIDE * 100.0, hold.w],
		off_grip and beside and in_line and pushing and home and arm_with and turned and others and shoulder, [st, hold, arch])
	gmm.apply_look("rocket", {"sight": "iron", "muzzle": "none", "under": "none", "paint": "tan"})
	var art: ShaderMaterial = M.art
	check("the customisation's paint goes onto the launcher's own material (its tube and sight unit; its grips darker)",
		float(art.get_shader_parameter("paint_on")) > 0.5 and (art.get_shader_parameter("paint") as Color).is_equal_approx(Color(Custom.PAINTS[Custom.paint_index("tan")].c)), [art.get_shader_parameter("paint")])
	holder.free()

func _gl_art() -> void:
	var holder := Node3D.new(); add_child(holder); var gmm := GunModels.new(); gmm.build(holder)
	var M: Dictionary = gmm.models.gl; var g: Node3D = M.g; g.visible = true
	var piece := func(n: String) -> MeshInstance3D: return g.get_node_or_null("gl_" + n) as MeshInstance3D
	var names: Array = GlArt.pieces().map(func(pc): return str(pc[0]))
	var all_there := names.all(func(n): return piece.call(n) != null and (piece.call(n) as MeshInstance3D).material_override == M.art)
	gmm.apply_look("gl", {"sight": "iron", "muzzle": "none", "under": "none", "paint": "base"})
	var box := AABB(); var first := true
	for n in names:
		var mi: MeshInstance3D = piece.call(n)
		if not mi.visible: continue
		var b := mi.get_aabb(); box = b if first else box.merge(b); first = false
	var others_own := [gmm.models.rifle, gmm.models.shotgun, gmm.models.smg, gmm.models.sniper, gmm.models.rocket].all(func(R): return R.art != M.art)
	var slots := (M.parts.sight as Dictionary).keys().size() == 3 and (M.parts.under as Dictionary).keys() == ["laser"] and (M.parts.muzzle as Dictionary).is_empty()
	check("the grenade launcher is the pictures' revolving launcher: %d pieces of GlArt's (its cylinder, its crane and a round's brass for each of its six chambers among them), each its own mesh on its one material, its muzzle where it always was (-0.40 m) and no stock behind its grip (+0.21 m); the three optics go on its strap's rail, only the laser under its barrel" % names.size(),
		M.has("art") and names.size() == 18 and all_there and others_own and absf(box.position.z - (-0.40)) < 0.002 and absf(box.end.z - 0.21) < 0.01 and slots, [box, (M.parts.under as Dictionary).keys()])
	# the sights: up for the iron sights, folded under an optic (the launcher going down less for it, the optic's window on the eye line)
	var fs: MeshInstance3D = piece.call("fsight"); var fsd: MeshInstance3D = piece.call("fsight_fold"); var rs: MeshInstance3D = piece.call("rsight"); var rsd: MeshInstance3D = piece.call("rsight_fold")
	var iron_up := fs.visible and rs.visible and not fsd.visible and not rsd.visible; var li := float(gmm.lift.gl)
	gmm.apply_look("gl", {"sight": "holo", "muzzle": "none", "under": "laser", "paint": "base"})
	var folded := not fs.visible and not rs.visible and fsd.visible and rsd.visible and fsd.get_aabb().end.y < fs.get_aabb().end.y - 0.015 and rsd.get_aabb().end.y < rs.get_aabb().end.y - 0.015
	var lo := float(gmm.lift.gl)
	var lb := (((M.parts.under.laser as Node3D).get_child(0) as MeshInstance3D).get_aabb() as AABB)
	var laser_on := lb.end.y < GlArt.UNDER_TEETH + 0.002 and lb.end.y > GlArt.UNDER_TEETH - 0.004 and absf(lb.get_center().z - GlArt.UNDER_Z) < 0.01 and (M.parts.under.laser as Node3D).get_child_count() >= 2
	gmm.apply_look("gl", {"sight": "iron", "muzzle": "none", "under": "none", "paint": "base"})
	check("the front sight's hood and the rear sight's ring stand up for the iron sights and fold flat under an optic (aimed, the launcher goes down %.1f cm with the iron sights, %.1f cm with an optic); the laser clamps onto a short rail it brings under the barrel's front" % [li * 100.0, lo * 100.0],
		iron_up and folded and li > lo + 0.01 and lo > 0.02 and laser_on, [iron_up, folded, li, lo, lb])
	# the cylinder: a chamber on after each shot, the fired chamber's brass gone; out on its crane to be loaded, the rounds pushed in by pairs
	var cyl: Node3D = piece.call("cyl"); var rounds: Array = M.rounds
	var shown := func() -> int: return rounds.filter(func(r): return (r as Node3D).visible).size()
	var axis := func() -> Vector3: return cyl.transform * Vector3(0, GlArt.CYL_Y, 0)
	gmm.revolver("gl", 9.0, 6, 40, -1.0); var full: int = shown.call(); var t0 := cyl.transform
	gmm.revolver("gl", 0.0, 5, 40, -1.0); var just := cyl.transform.is_equal_approx(t0)
	gmm.revolver("gl", 0.3, 5, 40, -1.0); var turned_by := absf(cyl.transform.basis.get_euler().z - t0.basis.get_euler().z); var after: int = shown.call()
	for m in [4, 3, 2]: gmm.revolver("gl", 9.0, m, 40, -1.0)
	var two: int = shown.call()
	var p0: Vector3 = (M.hands[0] as Node3D).get_meta("p0")
	gmm.revolver("gl", 9.0, 0, 40, -1.0); var none: int = shown.call()
	gmm.revolver("gl", 9.0, 0, 40, 0.16); var out_x: float = (axis.call() as Vector3).x
	gmm.revolver("gl", 9.0, 0, 40, 0.205); var hand_off := (M.hands[0] as Node3D).position.distance_to(p0) > 0.15
	gmm.revolver("gl", 9.0, 0, 40, 0.29); var in_hand: int = (M.hand_rounds as Array).filter(func(r): return (r as Node3D).visible).size()
	var counts := []
	for k: float in [0.34, 0.51, 0.68]: gmm.revolver("gl", 9.0, 0, 40, k); counts.push_back(shown.call())
	gmm.revolver("gl", 9.0, 0, 3, 0.75); var short: int = shown.call()
	gmm.revolver("gl", 9.0, 0, 40, 0.95); var home := (axis.call() as Vector3).distance_to(Vector3(0, GlArt.CYL_Y, 0)) < 1e-4
	gmm.revolver("gl", 9.0, 6, 40, -1.0); var back: bool = (M.hands[0] as Node3D).position.is_equal_approx(p0) and int(shown.call()) == 6 and not (M.hand_rounds[0] as Node3D).visible
	var tip: Vector4 = GunModels.reload_tip("gl", 0.5)
	check("after each shot the cylinder turns a chamber on (%.0f degrees, done by 0.2 s) and the fired round's brass is gone from its chamber; reloading, as the first picture shows it, the cylinder swings out to your side (its axis %.1f cm out), your right hand brings two rounds at a time and pushes them in (shown: %s), only as many as you carry, the cylinder swings home and your hand goes back to the grip; the launcher is held tipped up and turned in while you do" % [rad_to_deg(turned_by), -out_x * 100.0, str(counts)],
		full == 6 and just and absf(turned_by - PI / 3.0) < 0.01 and after == 5 and two == 2 and none == 0 and out_x < -0.04 and hand_off and in_hand == 2 and counts == [2, 4, 6]
		and short == 3 and home and back and tip.x < 0.0 and tip.w > 0.2, [full, just, turned_by, after, two, none, out_x, in_hand, counts, short, home, back])
	gmm.apply_look("gl", {"sight": "iron", "muzzle": "none", "under": "none", "paint": "olive"})
	var art: ShaderMaterial = M.art
	check("the customisation's paint goes onto the launcher's own material (its frame, barrel and cylinder; its grips darker)",
		float(art.get_shader_parameter("paint_on")) > 0.5 and (art.get_shader_parameter("paint") as Color).is_equal_approx(Color("59633f")), [art.get_shader_parameter("paint")])
	holder.free()

# ---------------- the pistol remodelled as the reference pictures' Desert Eagle-style pistol (1.25.0) ----------------
func _pistol_art() -> void:
	var holder := Node3D.new(); add_child(holder); var gmm := GunModels.new(); gmm.build(holder)
	var M: Dictionary = gmm.models.pistol; var g: Node3D = M.g; g.visible = true
	var piece := func(n: String) -> MeshInstance3D: return g.get_node_or_null("ps_" + n) as MeshInstance3D
	var names: Array = PistolArt.pieces().map(func(pc): return str(pc[0]))
	var all_there := names.all(func(n): return piece.call(n) != null and (piece.call(n) as MeshInstance3D).material_override == M.art and (piece.call(n) as MeshInstance3D).visible)
	gmm.apply_look("pistol", {"sight": "iron", "muzzle": "none", "under": "none", "paint": "base"})
	var box := AABB(); var first := true
	for n in names:
		var b := (piece.call(n) as MeshInstance3D).get_aabb(); box = b if first else box.merge(b); first = false
	var others_own := [gmm.models.rifle, gmm.models.shotgun, gmm.models.smg, gmm.models.sniper, gmm.models.rocket, gmm.models.gl].all(func(R): return R.art != M.art)
	var slide_box := (piece.call("slide") as MeshInstance3D).get_aabb()
	var slots := (M.parts.sight as Dictionary).keys().size() == 3 and (M.parts.under as Dictionary).keys() == ["laser"] and (M.parts.muzzle as Dictionary).keys().size() == 3
	check("the pistol is the pictures' Desert Eagle-style pistol: %d pieces of PistolArt's (its barrel's block, rail and front sight, the slide with its rear sight and safeties, the frame, the beavertail, the hammer, the guard, the trigger, the grip's panels and the magazine), each its own mesh on its one material, its muzzle where it always was (-0.16 m), its slide's back where the old one's was (+0.05 m), the beavertail past it over your hand; three optics, the laser and three muzzle parts go on it" % names.size(),
		M.has("art") and names.size() == 13 and all_there and others_own and absf(box.position.z - (-0.16)) < 0.002 and absf(slide_box.end.z - 0.05) < 0.002 and box.end.z > 0.06 and box.end.z < 0.075
		and box.size.x < 0.04 and slots, [box, slide_box, (M.parts.under as Dictionary).keys()])
	# where the parts go: the optics on the barrel's rail, the laser on a short rail under the dust cover, the muzzle parts out of the bore ending at the flash
	var fz := {}; var off := []
	for mz in ["none", "sup", "comp", "hider"]:
		gmm.apply_look("pistol", {"sight": "iron", "muzzle": mz, "under": "none", "paint": "base"}); fz[mz] = float(M.flash_z)
		if mz != "none":
			var t := 0.0
			for c in (M.parts.muzzle[mz] as Node3D).get_children(): t = minf(t, (c as MeshInstance3D).get_aabb().position.z)
			if absf(t - float(M.flash_z)) > 0.002: off.push_back("%s %.3f" % [mz, t])
	var lb := (((M.parts.under.laser as Node3D).get_child(0) as MeshInstance3D).get_aabb() as AABB)
	var laser_on := lb.end.y < PistolArt.UNDER_TEETH + 0.002 and lb.end.y > PistolArt.UNDER_TEETH - 0.004 and absf(lb.get_center().z - PistolArt.UNDER_Z) < 0.01 and (M.parts.under.laser as Node3D).get_child_count() >= 2
	var on_rail := true
	for pid in ["holo", "dot", "x2"]:
		var om: MeshInstance3D = (M.parts.sight[pid] as Node3D).get_child(0); var ob: AABB = om.transform * om.get_aabb()   # (shrunk to a handgun's size about its foot)
		on_rail = on_rail and ob.position.y < PistolArt.RAIL_TOP + 0.001 and ob.position.y > PistolArt.RAIL_TOP - 0.008 and absf(ob.get_center().z - PistolArt.SIGHT_Z) < 0.03
	var small := ["holo", "dot", "x2"].all(func(pid): return ((M.parts.sight[pid] as Node3D).get_child(0) as Node3D).transform.basis.get_scale().is_equal_approx(Vector3.ONE * PistolArt.OPTIC_SCALE))
	on_rail = on_rail and small and absf(PistolArt.OPTIC_SCALE - 0.65) < 1e-6
	check("the flash comes out of the end of whatever is on the muzzle (the bore at -0.16 m, the can at -0.24, the brake at -0.20, the hider at -0.21); the laser clamps onto a short rail it brings under the dust cover; the optics, at a handgun's size (0.65 of a rifle's), sit on the rail along the barrel's top",
		absf(float(fz.none) - (-0.16)) < 1e-6 and absf(float(fz.sup) - (-0.24)) < 1e-6 and absf(float(fz.comp) - (-0.20)) < 1e-6 and absf(float(fz.hider) - (-0.21)) < 1e-6 and off.is_empty()
		and laser_on and on_rail, [fz, off, lb, on_rail])
	gmm.apply_look("pistol", {"sight": "iron", "muzzle": "none", "under": "none", "paint": "base"})
	# after a shot: the slide back and home, the empty case out of the port to the right and up
	var sl: Array = ["slide", "rsight", "safety"].map(func(n): return piece.call(n))
	var at_back := func() -> bool: return sl.all(func(n): return absf((n as Node3D).position.z - PistolArt.SLIDE_BACK) < 1e-4)
	var at_home := func() -> bool: return sl.all(func(n): return (n as Node3D).position.is_zero_approx())
	var cs: Node3D = M.case
	gmm.pistol("pistol", 0.0, -1.0); var still: bool = at_home.call() and not cs.visible
	gmm.pistol("pistol", 0.035, -1.0); var back: bool = at_back.call() and cs.visible and cs.position.distance_to(PistolArt.PORT) < 0.04   # (just out of the port)
	gmm.pistol("pistol", 0.12, -1.0); var flying := cs.visible and cs.position.x > PistolArt.PORT.x + 0.05 and cs.position.y > PistolArt.PORT.y + 0.05; var home1: bool = at_home.call()
	gmm.pistol("pistol", 0.7, -1.0); var gone := not cs.visible
	check("after each shot the slide comes back %.1f cm (its rear sight and safeties with it) and home by 0.11 s, and the empty case flies out of the port on its right, up and out, gone by 0.62 s" % (PistolArt.SLIDE_BACK * 100.0),
		still and back and flying and home1 and gone, [still, back, flying, home1, gone, cs.position])
	# the reload, as the first picture shows it
	var mag: Node3D = M.mag[0]; var hm: Node3D = M.hand_mag; var hand: Node3D = M.hands[2]; var arm: Node3D = M.hands[3]
	var p0: Vector3 = hand.get_meta("p0"); var a0: Vector3 = arm.get_meta("p0"); var right0: Vector3 = (M.hands[0] as Node3D).position
	var st := {}
	for k: float in [0.14, 0.3, 0.47, 0.6, 0.7, 0.73, 1.0]:
		gmm.pistol("pistol", 9.0, k)
		st[k] = [mag.visible, mag.position, hm.visible, hm.position, hand.position, arm.position - a0, (sl[0] as Node3D).position.z]
	var dropped: bool = (st[0.14][1] as Vector3).dot(PistolArt.MAG_AXIS) > 0.05 and (st[0.14][4] as Vector3).distance_to(p0) > 0.15
	var brought: bool = st[0.3][2] and not st[0.3][0] and (st[0.3][3] as Vector3).is_equal_approx(st[0.3][4] - PistolArt.MAG_HOLD) and (st[0.3][3] as Vector3).dot(PistolArt.MAG_AXIS) > 0.08
	var pushing: bool = st[0.47][2] and (st[0.47][3] as Vector3).dot(PistolArt.MAG_AXIS) > 0.0 and (st[0.47][3] as Vector3).dot(PistolArt.MAG_AXIS) < 0.08
	var seated: bool = st[0.6][0] and (st[0.6][1] as Vector3).is_zero_approx() and not st[0.6][2]
	var racked: bool = absf(float(st[0.7][6]) - PistolArt.SLIDE_BACK) < 1e-4 and (st[0.7][4] as Vector3).is_equal_approx(PistolArt.RACK + Vector3(0, 0, PistolArt.SLIDE_BACK))
	var let_go: bool = absf(float(st[0.73][6])) < 1e-6
	var done: bool = (st[1.0][4] as Vector3).is_equal_approx(p0) and (st[1.0][5] as Vector3).is_zero_approx() and st[1.0][0] and not st[1.0][2]
	var arm_with: bool = (st[0.3][5] as Vector3).is_equal_approx(st[0.3][4] - p0)
	var right_stays := (M.hands[0] as Node3D).position.is_equal_approx(right0) and right0.is_equal_approx(PistolArt.GRIP) and p0.is_equal_approx(PistolArt.SUPPORT)
	gmm.pistol("pistol", 9.0, -1.0)
	var tip: Vector4 = GunModels.reload_tip("pistol", 0.5)
	var tipped := tip.x < 0.0 and tip.z < 0.0 and tip.w > 0.2 and GunModels.reload_tip("pistol", 0.0).is_zero_approx() and GunModels.reload_tip("pistol", 1.0).is_zero_approx() and float(GunModels.HIP_YAW.get("pistol", 0.0)) > 0.2
	check("its reload, as the first picture shows it: the magazine drops out of the grip as your left hand leaves it, your left hand brings the next one up under the grip and pushes it in, reaches over the slide's back, pulls it back and lets it go home, and goes back under your right hand, which stays on the grip; the pistol is held turned in at the hip as that picture holds it, and while you reload raised, nose up and turned in further, its left side toward you",
		dropped and brought and pushing and seated and racked and let_go and done and arm_with and right_stays and tipped, [st, tip])
	gmm.apply_look("pistol", {"sight": "iron", "muzzle": "none", "under": "none", "paint": "gold"})
	var art: ShaderMaterial = M.art
	check("the customisation's paint goes onto the pistol's own material (its slide, barrel and frame; its grip darker)",
		float(art.get_shader_parameter("paint_on")) > 0.5 and (art.get_shader_parameter("paint") as Color).is_equal_approx(Color(Custom.PAINTS[Custom.paint_index("gold")].c)), [art.get_shader_parameter("paint")])
	holder.free()

# ---------------- the machine gun of the reference pictures (1.26.0) ----------------
func _lmg_art() -> void:
	var holder := Node3D.new(); add_child(holder); var gmm := GunModels.new(); gmm.build(holder)
	var M: Dictionary = gmm.models.lmg; var g: Node3D = M.g; g.visible = true
	var piece := func(n: String) -> MeshInstance3D: return g.get_node_or_null("lm_" + n) as MeshInstance3D
	var names: Array = LmgArt.pieces().map(func(pc): return str(pc[0]))
	var all_there := names.all(func(n): return piece.call(n) != null and (piece.call(n) as MeshInstance3D).material_override == M.art)
	gmm.apply_look("lmg", {"sight": "iron", "muzzle": "none", "under": "none", "paint": "base"})
	var box := AABB(); var first := true
	for n in names:
		var b := (piece.call(n) as MeshInstance3D).get_aabb(); box = b if first else box.merge(b); first = false
	var others_own := [gmm.models.rifle, gmm.models.pistol, gmm.models.shotgun, gmm.models.smg, gmm.models.sniper, gmm.models.rocket, gmm.models.gl].all(func(R): return R.art != M.art)
	var roles: bool = M.mag == [piece.call("drum")] and M.legs == [piece.call("legs")] and M.bolt_slide == [piece.call("carrier")] and M.muzzle_base == [piece.call("hider")] \
		and (M.iron as Array).has(piece.call("fsight")) and (M.iron as Array).has(piece.call("rsight")) and (M.iron_off as Array).has(piece.call("fsight_fold")) and (M.iron_off as Array).has(piece.call("rsight_fold"))
	var slots: bool = (M.parts.sight as Dictionary).keys().size() == 3 and (M.parts.under as Dictionary).keys().size() == 3 and (M.parts.muzzle as Dictionary).keys().size() == 3
	var drum_box := (piece.call("drum") as MeshInstance3D).get_aabb()
	check("the machine gun is the pictures' drum-fed machine gun of the AK's make: %d pieces of LmgArt's (its slotted hider, barrel, gas block, front sight up or folded, handguard, bipod and its legs, receiver, dust cover, bolt carrier, rear sight up or folded, guard, trigger, grip, hinge, tube, stock, drum), each its own mesh on its one material, its muzzle where it always was (-0.62 m) and its butt where the old one's was (+0.46 m), the drum under it down to 0.23 m below the bore; three optics, two grips and the laser, three muzzle parts go on it" % names.size(),
		M.has("art") and names.size() == 20 and all_there and others_own and roles and slots and absf(box.position.z - (-0.62)) < 0.002 and absf(box.end.z - 0.46) < 0.003
		and drum_box.position.y < -0.2 and drum_box.position.y > -0.24 and box.end.y > 0.08 and box.end.y < 0.095, [box, drum_box, roles])
	# where the parts go: the optics on the dust cover's rail (the sights folding under them), the grips and the laser on the rail under the handguard
	# behind the bipod, the muzzle parts in the hider's place ending at the flash
	var fz := {}; var off := []
	for mz in ["none", "sup", "comp", "hider"]:
		gmm.apply_look("lmg", {"sight": "iron", "muzzle": mz, "under": "none", "paint": "base"}); fz[mz] = float(M.flash_z)
		if mz != "none":
			var t := 0.0
			for c in (M.parts.muzzle[mz] as Node3D).get_children(): t = minf(t, (c as MeshInstance3D).get_aabb().position.z)
			if absf(t - float(M.flash_z)) > 0.002: off.push_back("%s %.3f" % [mz, t])
		if (piece.call("hider") as Node3D).visible != (mz == "none"): off.push_back("hider shown with " + mz)
		var fa: Node3D = M.flash_art
		if not fa.position.is_equal_approx(Vector3(0, GunModels.MUZZLE.lmg[1], float(M.flash_z))): off.push_back("flash at %s" % fa.position)
	var lb := (((M.parts.under.laser as Node3D).get_child(0) as MeshInstance3D).get_aabb() as AABB)
	var under_on := lb.end.y < LmgArt.UNDER_TEETH + 0.002 and lb.end.y > LmgArt.UNDER_TEETH - 0.004 and absf(lb.get_center().z - LmgArt.UNDER_Z) < 0.02 and LmgArt.UNDER_Z > LmgArt.PIVOT.z + 0.03
	for pid in ["vgrip", "agrip"]:
		var ub := (((M.parts.under[pid] as Node3D).get_child(0) as MeshInstance3D).get_aabb() as AABB)
		under_on = under_on and ub.end.y < LmgArt.UNDER_TEETH + 0.002 and ub.end.y > LmgArt.UNDER_TEETH - 0.006 and absf(ub.get_center().z - LmgArt.UNDER_Z) < 0.04
	var on_rail := true
	for pid in ["holo", "dot", "x2"]:
		var ob := (((M.parts.sight[pid] as Node3D).get_child(0) as MeshInstance3D).get_aabb() as AABB)
		on_rail = on_rail and ob.position.y < LmgArt.RAIL_TOP + 0.001 and ob.position.y > LmgArt.RAIL_TOP - 0.008 and absf(ob.get_center().z - LmgArt.SIGHT_Z) < 0.04
	gmm.apply_look("lmg", {"sight": "holo", "muzzle": "none", "under": "none", "paint": "base"})
	var folded: bool = not (piece.call("fsight") as Node3D).visible and (piece.call("fsight_fold") as Node3D).visible and not (piece.call("rsight") as Node3D).visible and (piece.call("rsight_fold") as Node3D).visible
	check("the flash comes out of the end of whatever is on the muzzle (its own hider's face at -0.62 m, the can at -0.72, the brake at -0.66, the three-prong hider at -0.67, its own hider hidden under them) and the gun's own flash goes with it; the grips and the laser clamp on the rail under the handguard behind the bipod; the optics sit on the dust cover's rail, the front sight and the rear sight folded down under them",
		absf(float(fz.none) - (-0.62)) < 1e-6 and absf(float(fz.sup) - (-0.72)) < 1e-6 and absf(float(fz.comp) - (-0.66)) < 1e-6 and absf(float(fz.hider) - (-0.67)) < 1e-6 and off.is_empty()
		and under_on and on_rail and folded, [fz, off, lb, on_rail, folded])
	gmm.apply_look("lmg", {"sight": "iron", "muzzle": "none", "under": "none", "paint": "base"})
	# a shot: the carrier (and the handle) back and home, the case out of the port to the right and up, the legs shaking and settling, the gun's jolt
	var car: Node3D = piece.call("carrier"); var legs: Node3D = piece.call("legs"); var dt := 1.0 / 60.0
	gmm.lmg("lmg", 9.0, 0, -1.0, dt, 0.0); var still: bool = car.position.is_zero_approx() and legs.transform.is_equal_approx(Transform3D.IDENTITY) and (M.cases as Array).all(func(c): return not (c as Node3D).visible)
	var jolt: Array = gmm.lmg("lmg", 0.0, 1, -1.0, dt, 0.0)
	var cs: Array = (M.cases as Array).filter(func(c): return (c as Node3D).visible)
	var case0: Node3D = cs[0] if cs.size() == 1 else null; var c_at := case0.position if case0 != null else Vector3.INF
	gmm.lmg("lmg", 0.018, 1, -1.0, dt, 0.0); var back := absf(car.position.z - LmgArt.CARRIER_BACK) < 1e-4 and (legs.transform.basis.get_euler() as Vector3).length() > 0.002
	var swung := (legs.transform.basis.get_euler() as Vector3).length()
	gmm.lmg("lmg", 0.05, 1, -1.0, dt, 0.0); var home := car.position.is_zero_approx()
	var flying := case0 != null and case0.visible and case0.position.y > c_at.y + 0.01 and case0.position.z > c_at.z + 0.02 and case0.position.x > c_at.x
	for i in 60: gmm.lmg("lmg", 0.05 + i * dt, 1, -1.0, dt, 0.0)
	var settled := (legs.transform.basis.get_euler() as Vector3).length() < 0.0005 and not (M.cases as Array).any(func(c): return (c as Node3D).visible)
	var jolted: bool = (jolt[1] as Vector3).x > 0.003 and absf((jolt[1] as Vector3).z) > 0.0 and (jolt[0] as Vector3).z > 0.002
	var calm: Array = gmm.lmg("lmg", 9.0, 1, -1.0, dt, 0.0); var calm_ok := (calm[1] as Vector3).length() < 0.001 and (calm[0] as Vector3).length() < 0.001
	check("after each shot the bolt carrier and the charging handle come back %.1f cm and home by 0.05 s, the empty case flies out of the port on the right, up and back over the gun (as the moving picture's), gone by 0.6 s, the folded bipod's legs shake on their pivot and settle, and the gun jolts (up, back, rolled its own way) and is still again" % (LmgArt.CARRIER_BACK * 100.0),
		still and c_at.distance_to(LmgArt.PORT) < 0.05 and back and home and flying and settled and jolted and calm_ok, [still, c_at, back, swung, home, flying, settled, jolt, calm])
	# a long burst: up to twelve cases in the air at once, the gun climbing, then easing back; each shot's flash its own, the first the biggest
	var fl: MuzzleFlash = M.flash_art; var in_air := 0; var scales := []; var kinds := {}; var lights := {}
	for i in 30:
		var sn := 2 + i
		gmm.lmg("lmg", 0.0, sn, -1.0, dt, 0.0); fl.show_k(1.0, true); scales.push_back(fl.reach()); kinds[fl.shape()] = int(kinds.get(fl.shape(), 0)) + 1; lights[fl.shape()] = fl.light()
		for j in 2: gmm.lmg("lmg", (j + 1) * dt, sn, -1.0, dt, 0.0)
		in_air = maxi(in_air, (M.cases as Array).filter(func(c): return (c as Node3D).visible).size())
	var climb: float = float(M.lm.climb)
	for i in 90: gmm.lmg("lmg", 0.06 + i * dt, 31, -1.0, dt, 0.0)
	var eased := float(M.lm.climb) < climb * 0.25
	var varied: bool = scales.size() == 30 and float(scales.max()) - float(scales.min()) > 0.1 and float(scales[0]) >= float((scales.slice(1) as Array).max()) and float(scales[0]) > 0.45
	var three: bool = int(kinds.get("plume", 0)) >= 8 and int(kinds.get("ball", 0)) >= 3 and int(kinds.get("spark", 0)) >= 3 and kinds.keys().size() == 3 and float(lights.get("spark", 9.0)) < float(lights.get("ball", 0.0))
	check("a long burst keeps up to twelve empty cases in the air (one a shot, a shot each 0.05 s), the gun climbs a little the longer it fires and eases back after; each shot's flash is its own, one of the moving picture's three: a long plume of fire reaching out a third of a metre and more (the most often), a round fireball, or a small glow (lighting the gun less), the burst's first a plume, the longest",
		in_air >= 10 and in_air <= GunModels.LMG_CASES and climb > 0.01 and eased and varied and three, [in_air, climb, M.lm.climb, scales.slice(0, 4), kinds, lights])
	# the flash's shape, by what is on the muzzle; none down the sights
	var shapes := {}
	for mz in ["none", "hider", "comp", "sup"]:
		gmm.apply_look("lmg", {"sight": "iron", "muzzle": mz, "under": "none", "paint": "base"}); fl.show_k(0.8, true); shapes[mz] = fl.shape() if mz != "none" else ("own" if fl.shape() in ["plume", "ball", "spark"] else fl.shape())
	fl.show_k(0.8, false); var aimed_off := not fl.visible
	fl.show_k(0.0, true); var gone := not fl.visible
	gmm.apply_look("lmg", {"sight": "iron", "muzzle": "none", "under": "none", "paint": "base"})
	check("the machine gun's own flash is shaped by its muzzle: out of its own hider the moving picture's flames, out of the three-prong hider three points, out of the brake the flame thrown out sideways, out of the can a dull glow; none down the sights, none when the shot's flash is over",
		shapes == {"none": "own", "hider": "star3", "comp": "jets", "sup": "glow"} and aimed_off and gone, [shapes])
	# the smoke: off the overheated barrel as the browser game's, out of the muzzle with each shot, wisps from the muzzle and the port after a burst
	var sm := GunSmoke.new(); holder.add_child(sm); var xf := Transform3D.IDENTITY
	for i in 60: gmm.lmg_smoke("lmg", sm, xf, true, 1.0, dt, 0.0); sm.step(dt)
	var hot_n := sm.count("hot"); var hot_ok := hot_n >= 10 and hot_n <= 20
	var hot_rise := sm.p.filter(func(q): return str(q[9]) == "hot").all(func(q): return (q[3] as Vector3).y >= 0.05 and (q[3] as Vector3).y <= 0.1 and absf((q[2] as Vector3).z) < 0.6)
	sm.clear(); gmm.lmg("lmg", 9.0, 31, -1.0, dt, 0.0)
	for i in 8: gmm.lmg("lmg", 0.0, 32 + i, -1.0, dt, 0.0); gmm.lmg_smoke("lmg", sm, xf, false, 0.2, dt, 0.0); gmm.lmg("lmg", 0.05, 32 + i, -1.0, 0.05, 0.0)
	var shot_n := sm.count("shot")
	gmm.lmg("lmg", 0.3, 39, -1.0, dt, 0.0)
	for i in 30: gmm.lmg_smoke("lmg", sm, xf, false, 0.2, dt, 0.0); sm.step(dt)
	var wisps := sm.count("wisp"); var port := sm.count("port"); var cloud := sm.count("cloud")
	var shot_big: bool = sm.p.filter(func(q): return str(q[9]) == "shot").all(func(q): return float(q[5]) >= 0.3 and float(q[1]) >= 1.1)
	sm.step(0.0); var drawn := (sm.mesh as ArrayMesh).get_surface_count() == 1
	sm.clear(); sm.step(dt); var empty := (sm.mesh as ArrayMesh).get_surface_count() == 0
	var lens := Node3D.new(); holder.add_child(lens); var sm2 := GunSmoke.new(); lens.add_child(sm2)
	sm2.emit(Vector3(0, 0, -1), Vector3.ZERO, 2.0, 0.1, 0.1, 0.5, "t"); var w0: Vector3 = sm2.p[0][2]
	lens.position = Vector3(1, 0, 0); lens.rotation.y = 0.5; sm2.step(0.1); var w1: Vector3 = sm2.p[0][2]
	var hangs := w0.is_equal_approx(Vector3(0, 0, -1)) and w1.is_equal_approx(w0) and (sm2.mesh as ArrayMesh).get_surface_count() == 1
	check("the machine gun's smoke: off its overheated barrel a puff every 0.06 s, twenty at most at once, rising 0.05 to 0.1 m a second as the browser game's; a puff out of the muzzle with each shot, growing to a third of a metre and more and lasting a second and more, so that they gather into a cloud before the gun as it fires on (as the moving picture's); a burst over, that cloud hanging there, wisps curling up from the muzzle and out of the port; each puff kept where it was let out as you turn away; drawn as one mesh, none when there is none",
		hot_ok and hot_rise and shot_n >= 6 and shot_big and cloud >= 1 and wisps >= 10 and port >= 2 and hangs and drawn and empty, [hot_n, shot_n, shot_big, cloud, wisps, port, hangs, drawn, empty])
	# the reload, as the moving picture: your left hand up from out of sight to the drum, the drum rocked out and pulled away out of sight,
	# the next one brought up, hooked in and rocked home, the hand over the top to the charging handle, pulled and let go, and away again
	var drum: Node3D = piece.call("drum"); var hd: Node3D = M.hand_drum; var hand: Node3D = M.hands[2]; var arm: Node3D = M.hands[3]
	var p0: Vector3 = hand.get_meta("p0"); var a0: Vector3 = arm.get_meta("p0"); var right0: Vector3 = (M.hands[0] as Node3D).position
	var grab := LmgArt.DRUM_C + GunModels.LMG_GRAB; var away := p0 + GunModels.LMG_AWAY
	for i in 20: gmm.lmg("lmg", 9.0, 39, -1.0, 0.1, 0.0)   # (the last burst's climb settled)
	var st := {}
	for k: float in [0.0, 0.07, 0.12, 0.2, 0.3, 0.42, 0.5, 0.56, 0.6, 0.66, 0.72, 0.78, 0.9, 1.0]:
		var mv: Array = gmm.lmg("lmg", 9.0, 39, k, dt, 0.0)
		st[k] = [drum.visible, drum.transform, hd.visible, hd.transform, hand.position, arm.position - a0, car.position.z, mv]
	var tilt := func(x: Transform3D) -> float: return x.basis.get_euler().x
	var from_below: bool = (st[0.0][4] as Vector3).is_equal_approx(away) and away.y < LmgArt.DRUM_C.y - 0.2
	var took: bool = (st[0.07][4] as Vector3).distance_to(grab) < 0.002 and (st[0.07][1] as Transform3D).is_equal_approx(Transform3D.IDENTITY)
	var rocked: bool = tilt.call(st[0.12][1]) > 0.2 and ((st[0.12][1] as Transform3D) * LmgArt.LUG).distance_to(LmgArt.LUG) < 1e-4
	var pulled_out: bool = st[0.2][0] and ((st[0.2][1] as Transform3D) * LmgArt.DRUM_C).y < LmgArt.DRUM_C.y - 0.1 and (st[0.2][4] as Vector3).distance_to((st[0.2][1] as Transform3D) * grab) < 1e-4
	var gone_out: bool = not st[0.3][0] and not st[0.3][2] and (st[0.3][4] as Vector3).y < LmgArt.DRUM_C.y - 0.3
	var brought: bool = st[0.42][2] and not st[0.42][0] and tilt.call(st[0.42][3]) > 0.3 and (st[0.42][4] as Vector3).distance_to((st[0.42][3] as Transform3D) * grab) < 1e-4
	var hooked: bool = st[0.5][2] and ((st[0.5][3] as Transform3D) * LmgArt.LUG).distance_to(LmgArt.LUG) < 0.03 and tilt.call(st[0.5][3]) > 0.3
	var rocking: bool = st[0.56][2] and tilt.call(st[0.56][3]) > 0.0 and tilt.call(st[0.56][3]) < 0.3
	var home_d: bool = st[0.6][0] and (st[0.6][1] as Transform3D).is_equal_approx(Transform3D.IDENTITY) and not st[0.6][2]
	var over_top: bool = (st[0.66][4] as Vector3).y > LmgArt.RAIL_TOP
	var pulled: bool = absf(float(st[0.72][6]) - LmgArt.CARRIER_BACK * smoothstep(0.69, 0.75, 0.72)) < 1e-4 and float(st[0.72][6]) > 0.03 and (st[0.72][4] as Vector3).x > 0.03
	var let_go: bool = absf(float(st[0.78][6])) < 1e-6
	var back_down: bool = (st[0.9][4] as Vector3).y < LmgArt.RAIL_TOP and (st[0.9][4] as Vector3).x < -0.03
	var done: bool = (st[1.0][4] as Vector3).is_equal_approx(away) and (st[1.0][5] as Vector3).is_equal_approx(away - p0) and st[1.0][0] and not st[1.0][2]
	var arm_with: bool = ((st[0.3][5] as Vector3) + a0).is_equal_approx((st[0.3][4] as Vector3) + (GunModels.LMG_ELBOW - (st[0.3][4] as Vector3)).normalized() * 0.2)
	var moved: bool = ((st[0.2][7] as Array)[0] as Vector3).y > 0.06 and ((st[0.42][7] as Array)[1] as Vector3).x > 0.04 and ((st[0.72][7] as Array)[0] as Vector3).z < -0.02 and ((st[1.0][7] as Array)[0] as Vector3).length() < 0.001
	var right_stays := (M.hands[0] as Node3D).position.is_equal_approx(right0) and right0.is_equal_approx(LmgArt.GRIP) and p0.is_equal_approx(LmgArt.SUPPORT)
	gmm.lmg("lmg", 9.0, 39, -1.0, dt, 0.0)
	var tip_a: Vector4 = GunModels.reload_tip("lmg", 0.3); var tip_b: Vector4 = GunModels.reload_tip("lmg", 0.72)
	var tipped := tip_a.y < -0.15 and tip_b.y > 0.15 and GunModels.reload_tip("lmg", 0.0).is_zero_approx() and GunModels.reload_tip("lmg", 1.0).is_zero_approx() and float(GunModels.HIP_YAW.get("lmg", 0.0)) > 0.3
	check("its reload, as the moving picture: your left hand comes up from out of sight to the drum and takes hold of it, rocks it forward out of the well about its front lug and pulls it down and away out of sight, brings the next one up, hooks its front in and rocks it home, goes up the side and over the top to the charging handle, pulls it back and lets it go, comes down the side and away out of sight, your forearm reaching to it from your elbow down to the left, your right hand on the grip all the while; the gun brought up and in as the drums are changed, its nose up as the next one goes in, then forward as the handle is worked; held turned in at the hip as the first picture holds it, and while you reload rolled to show the drum, then the other way for the handle",
		from_below and took and rocked and pulled_out and gone_out and brought and hooked and rocking and home_d and over_top and pulled and let_go and back_down and done and arm_with and moved and right_stays and tipped,
		[from_below, took, rocked, pulled_out, gone_out, brought, hooked, rocking, home_d, over_top, pulled, let_go, back_down, done, arm_with, moved, right_stays, tip_a, tip_b])
	# your left hand as it fires: off the gun, down out of sight (as the moving picture), or on the fore grip when one is fitted
	gmm.lmg("lmg", 9.0, 39, -1.0, dt, 0.0); var off_hand := hand.position.is_equal_approx(away) and (arm.position - a0).is_equal_approx(away - p0)
	var hip_at: Vector3 = GunModels.hip("lmg") + Basis(Vector3.UP, float(GunModels.HIP_YAW.lmg)) * away; var unseen := hip_at.y / -hip_at.z < -1.0   # (well below the bottom of the picture)
	gmm.apply_look("lmg", {"sight": "iron", "muzzle": "none", "under": "vgrip", "paint": "base"}); gmm.lmg("lmg", 9.0, 39, -1.0, dt, 0.0); var on_grip := hand.position.is_equal_approx(p0)
	gmm.lmg("lmg", 9.0, 39, 0.5, dt, 0.0); gmm.lmg("lmg", 9.0, 39, 1.0, dt, 0.0); var back_on := hand.position.is_equal_approx(p0)
	gmm.apply_look("lmg", {"sight": "iron", "muzzle": "none", "under": "none", "paint": "base"}); gmm.lmg("lmg", 9.0, 39, -1.0, dt, 0.0)
	check("as it fires your left hand is off the machine gun, down out of sight (the moving picture holds it at the hip by its grip alone); with a fore grip on it your left hand holds that, and goes back to it after a reload",
		off_hand and unseen and on_grip and back_on, [off_hand, hip_at, on_grip, back_on])
	# the customisation screen: the gun at rest, whatever it was doing when the fight ended
	gmm.lmg("lmg", 0.0, 60, 0.3, dt, 0.0); fl.show_k(1.0, true); gmm.lmg("lmg", 0.01, 61, 0.3, dt, 0.0)
	var busy := (M.cases as Array).any(func(c): return (c as Node3D).visible) and fl.visible and not (piece.call("drum") as Node3D).transform.is_equal_approx(Transform3D.IDENTITY)
	gmm.rest("lmg")
	var at_rest: bool = (M.cases as Array).all(func(c): return not (c as Node3D).visible) and not fl.visible and (piece.call("drum") as Node3D).transform.is_equal_approx(Transform3D.IDENTITY) \
		and (piece.call("drum") as Node3D).visible and not (M.hand_drum as Node3D).visible and car.position.is_zero_approx() and legs.transform.is_equal_approx(Transform3D.IDENTITY) and (M.hands[2] as Node3D).position.is_equal_approx(away)
	var PM: Dictionary = gmm.models.pistol; gmm.pistol("pistol", 0.02, 0.3); var p_busy: bool = (PM.hand_mag as Node3D).visible
	gmm.rest("pistol"); var p_rest: bool = not (PM.hand_mag as Node3D).visible and (PM.mag[0] as Node3D).position.is_zero_approx() and (PM.bolt_slide as Array).all(func(n): return (n as Node3D).position.is_zero_approx()) and not (PM.case as Node3D).visible
	var GM_: Dictionary = gmm.models.gl; gmm.revolver("gl", 9.0, 2, 10, 0.5); var g_busy: bool = not (GM_.cyl[0] as Node3D).transform.is_equal_approx(GlArt.cyl_xf(float(GM_.cyl_turn), 0.0))
	gmm.rest("gl"); var g_rest: bool = (GM_.cyl[0] as Node3D).transform.is_equal_approx(GlArt.cyl_xf(float(GM_.cyl_turn), 0.0)) and ((GM_.hands[0] as Node3D).position as Vector3).is_equal_approx((GM_.hands[0] as Node3D).get_meta("p0"))
	check("the customisation screen shows a gun at rest whatever it was doing when the fight ended: the machine gun's drum home and its cases, flash and shaking legs gone, the pistol's magazine home and its slide forward, the revolving launcher's cylinder shut",
		busy and at_rest and p_busy and p_rest and g_busy and g_rest, [busy, at_rest, p_busy, p_rest, g_busy, g_rest])
	# the tracers: out of the gun's own muzzle where the view knows it
	var gn := Guns.new(); var cm := Camera3D.new(); holder.add_child(cm); gn.cam = cm
	var fixed := gn.muzzle(); gn.muzzle_at = Vector3(1, 2, 3); var own := gn.muzzle()
	check("a shot's tracer and smoke start at the gun's own muzzle where the view knows it (the machine gun's, turned in), else at the old point out to your right", fixed.is_finite() and own == Vector3(1, 2, 3), [fixed, own])
	gmm.apply_look("lmg", {"sight": "iron", "muzzle": "none", "under": "none", "paint": "gold"})
	var art: ShaderMaterial = M.art
	check("the customisation's paint goes onto the machine gun's own material (its receiver, dust cover and handguard; its grip, stock and drum darker)",
		float(art.get_shader_parameter("paint_on")) > 0.5 and (art.get_shader_parameter("paint") as Color).is_equal_approx(Color(Custom.PAINTS[Custom.paint_index("gold")].c)), [art.get_shader_parameter("paint")])
	holder.free()

# ---------------- the menu's links (1.26.2) ----------------
func _menu_links() -> void:
	var au := Ui.new(); au.f_title = load("res://fonts/blackhansans_BlackHanSans-Regular.ttf"); au.f_body = load("res://fonts/ibmplexsanskr_IBMPlexSansKR-Regular.ttf")
	au.f_bold = load("res://fonts/ibmplexsanskr_IBMPlexSansKR-SemiBold.ttf"); au.f_mono = load("res://fonts/ibmplexmono_IBMPlexMono-SemiBold.ttf"); au.on_settings = func() -> void: pass
	add_child(au); au._build_menu(); au._build_settings()
	var opened := []; au.opener = func(u: String) -> void: opened.push_back(u)
	var web: Array = Ui.menu_links(true); var app: Array = Ui.menu_links(false)
	var lists_ok: bool = web.size() == 2 and str(web[0][2]) == Ui.LINK_WINDOWS and str(web[1][2]) == Ui.LINK_POST and app.size() == 1 and str(app[0][2]) == Ui.LINK_POST
	var addr_ok := Ui.LINK_POST == "https://www.fmkorea.com/10589972531" and Ui.LINK_WINDOWS == "https://wonbin641.github.io/legendary-octo-waffle/download/Yarr07-Setup.exe"
	au.show_screen("menu"); au.size = Vector2(1280, 720); au._layout_menu()
	var top: Array = au.strip_links
	var top_ok: bool = top.size() == 1 and str((top[0] as Button).get_meta("url")) == Ui.LINK_POST and (top[0] as Button).is_visible_in_tree() and (top[0] as Button).text.contains("에펨코리아")
	(top[0] as Button).pressed.emit(); var pressed_ok: bool = opened == [Ui.LINK_POST] and au.last_link == Ui.LINK_POST
	au.size = Vector2(760, 400); au._layout_menu(); var short_ok: bool = (top[0] as Button).text.contains("펨코") and not (top[0] as Button).text.contains("에펨코리아")
	au.open_sub("settings")
	var set_btns: Array = (au.screens.settings as Control).find_children("*", "Button", true, false).filter(func(b): return (b as Button).has_meta("url"))
	var set_ok: bool = set_btns.size() == 1 and str((set_btns[0] as Button).get_meta("url")) == Ui.LINK_POST
	if set_ok: (set_btns[0] as Button).pressed.emit()
	var set_press: bool = opened.size() == 2 and str(opened[1]) == Ui.LINK_POST
	au.close_sub()
	check("the menu links to the game's post on FM Korea in every build (at the right end of its top line, shorter on a phone, and in the settings), and on the web to the Windows version's installer as well; pressing one opens its page",
		lists_ok and addr_ok and top_ok and pressed_ok and short_ok and set_ok and set_press, [lists_ok, addr_ok, top_ok, pressed_ok, short_ok, set_ok, set_press, opened])
	au.free()

# ---------------- stage 2's zombie corpse shot on a touch screen (1.5.6) ----------------
## a zombie knocked down 30 degrees off to the side, then the game's frames for a second: the most the aim came onto the body (degrees
## off), the shots fired, whether the body is gone, and how far the aim is from where it was (degrees)
func _cs_try(gm: Game, en: Enemies, pl: Player, g: Guns, cam: Camera3D, look: String, on: bool, stage_as := 2) -> Array:
	gm.begin(2); pl.invuln = 1e9; g.look_mode = look; g.corpse_shot = on; g.auto_fire = false; g.stage = stage_as
	pl.update(0.0, cam, 0.0)
	var eye := cam.global_position; var spot := Vector3.ZERO; var face := 0.0
	for i in 16:   # an open way from where you stand
		var a := pl.yaw + i * TAU / 16.0; var p := Vector3(pl.pos.x - sin(a) * 7.0, 0.0, pl.pos.z - cos(a) * 7.0)
		p.y = Phys.ground_at(p.x, 1.0, p.z, 0.4)
		if Phys.line_of_sight(eye, p + Vector3(0, 0.3, 0)) and Phys.line_of_sight(eye, p + Vector3(0, 1.4, 0)): spot = p; face = a; break
	var z = null
	for e in en.list:
		if e.alive and e.type == "zombie" and not e.boss: z = e; break
	z.pos = spot; z.g.position = spot; pl.yaw = face + deg_to_rad(30.0); pl.pitch = 0.0; pl.update(0.0, cam, 0.0)
	var home := Vector2(pl.yaw, pl.pitch); var shots0 := g.shots
	en.damage(z, z.hp + 1.0, z.pos + Vector3(0, 1, 0), Vector3(0, 0, 1), false)
	var best := 180.0; var t := 0.0
	for i in 60:
		t += 1.0 / 60.0; pl.update(1.0 / 60.0, cam, t); g.update(1.0 / 60.0)   # (the enemies stand still: none walks into the shot; the body would lie 3 s)
		if z.alive and z.downed: best = minf(best, rad_to_deg((-cam.global_basis.z).angle_to(g._cs_point(z) - cam.global_position)))
	var back := rad_to_deg(Vector2(wrapf(pl.yaw - home.x, -PI, PI), pl.pitch - home.y).length())
	g.look_mode = "drag"; g.corpse_shot = false; g.stage = 2
	return [snappedf(best, 0.1), g.shots - shots0, not z.alive, snappedf(back, 0.1)]
func _corpse_shot(gm: Game, en: Enemies, pl: Player, g: Guns, cam: Camera3D) -> void:
	var keep_save: Dictionary = Store.save.duplicate(true); Store.save = Store.save0()
	var on := _cs_try(gm, en, pl, g, cam, "touch", true)
	check("stage 2 on a touch screen: a zombie you knock down gets the aim turned onto its body and one shot, so it is gone for good, and the aim goes back to where it was",
		on[0] < 2.0 and on[1] == 1 and on[2] and on[3] < 0.5, on)
	var off := _cs_try(gm, en, pl, g, cam, "touch", false); var mouse := _cs_try(gm, en, pl, g, cam, "drag", true); var other := _cs_try(gm, en, pl, g, cam, "touch", true, 1)
	check("the corpse shot does nothing with the option off, on a computer (mouse) or in another stage",
		[off, mouse, other].all(func(r): return r[1] == 0 and not r[2] and r[3] < 0.01), [off, mouse, other])
	var cu := Ui.new(); cu.f_title = load("res://fonts/blackhansans_BlackHanSans-Regular.ttf"); cu.f_body = load("res://fonts/ibmplexsanskr_IBMPlexSansKR-Regular.ttf")
	cu.f_bold = load("res://fonts/ibmplexsanskr_IBMPlexSansKR-SemiBold.ttf"); cu.f_mono = load("res://fonts/ibmplexmono_IBMPlexMono-SemiBold.ttf"); add_child(cu)
	var found := func(touch: bool) -> Array:
		cu.is_touch = touch; var box := VBoxContainer.new(); cu.add_child(box); cu._settings_rows(box, true); var out := []
		for c in box.find_children("*", "CheckBox", true, false):
			if (c as CheckBox).text.begins_with("좀비 시체 자동 사격"): out.push_back((c as CheckBox).button_pressed)
		box.free(); return out
	var on_touch: Array = found.call(true); var on_pc: Array = found.call(false); cu.free()
	check("the corpse shot is a setting on a touch screen (the phone app), on for a new player; a computer's settings do not show it",
		bool(Store.settings0(true).corpseShot) and bool(Store.settings0(false).corpseShot) and on_touch == [bool(Store.settings.get("corpseShot", true))] and on_pc.is_empty(), [on_touch, on_pc])
	Store.save = keep_save

func _ref_flow(px: float, pz: float) -> PackedInt32Array:
	var n: int = Phys.nav_n; var dist := PackedInt32Array(); dist.resize(n * n); dist.fill(-1); var q := PackedInt32Array(); q.resize(n * n)
	var blk := Phys.nav_blocked; var s := Phys.nav_i(pz) * n + Phys.nav_i(px); var head := 0; var tail := 0
	q[tail] = s; tail += 1; dist[s] = 0
	while head < tail:
		var c := q[head]; head += 1
		var i := c % n; var j := c / n; var d := dist[c] + 1
		for k in 8:
			var di: int = _REF_DIRS[k][0]; var dj: int = _REF_DIRS[k][1]; var ni := i + di; var nj := j + dj
			if ni < 0 or nj < 0 or ni >= n or nj >= n: continue
			var nc := nj * n + ni
			if dist[nc] != -1 or blk[nc] != 0: continue
			if di != 0 and dj != 0 and (blk[j * n + ni] != 0 or blk[nj * n + i] != 0): continue
			dist[nc] = d; q[tail] = nc; tail += 1
	return dist
func _ref_flow_dir(dist: PackedInt32Array, x: float, z: float) -> Vector2:
	var n: int = Phys.nav_n; var i := Phys.nav_i(x); var j := Phys.nav_i(z); var blk := Phys.nav_blocked
	var bd := dist[j * n + i]
	if bd < 0: bd = 1000000000
	var bi := -1; var bj := -1
	for k in 8:
		var di: int = _REF_DIRS[k][0]; var dj: int = _REF_DIRS[k][1]; var ni := i + di; var nj := j + dj
		if ni < 0 or nj < 0 or ni >= n or nj >= n: continue
		var d := dist[nj * n + ni]
		if d < 0 or d >= bd: continue
		if di != 0 and dj != 0 and (blk[j * n + ni] != 0 or blk[nj * n + i] != 0): continue
		bd = d; bi = ni; bj = nj
	if bi < 0: return Vector2.ZERO
	return Vector2((bi + 0.5) * Phys.nav_cs - Phys.nav_off - x, (bj + 0.5) * Phys.nav_cs - Phys.nav_off - z).normalized()
func _ref_separate(list: Array) -> void:
	for i in list.size():
		var a = list[i]
		for j in range(i + 1, list.size()):
			var b = list[j]
			if (not a.awake and not b.awake) or a.downed or b.downed or a.fly or b.fly: continue
			var dx: float = b.pos.x - a.pos.x; var dz: float = b.pos.z - a.pos.z
			if absf(dx) > 5.0 or absf(dz) > 5.0: continue
			var d := sqrt(dx * dx + dz * dz); var m: float = a.R + b.R + 0.1
			if d < m and d > 0.001:
				var push := (m - d) * 0.5
				a.pos = Phys.move_xz(a.pos, -dx / d * push, -dz / d * push, a.R, a.H, 0.0)[0]; b.pos = Phys.move_xz(b.pos, dx / d * push, dz / d * push, b.R, b.H, 0.0)[0]
func _ref_near(minx: float, minz: float, maxx: float, maxz: float) -> Array:
	var out := []; Phys.qstamp += 1; var st: int = Phys.qstamp
	for i in range(Phys._ci(minx), Phys._ci(maxx) + 1):
		for j in range(Phys._ci(minz), Phys._ci(maxz) + 1):
			for b in Phys.cells[j * Phys.SPN + i]:
				if b.q != st: b.q = st; out.push_back(b)
	return out
func _ref_collide(x: float, y: float, z: float, r: float, h: float):
	for b in _ref_near(x - r, z - r, x + r, z + r):
		if x + r <= b.minx or x - r >= b.maxx or z + r <= b.minz or z - r >= b.maxz: continue
		if y + h <= b.miny or y >= b.maxy - 0.001: continue
		return b
	return null
func _ref_ground(x: float, y: float, z: float, r: float) -> float:
	var g := Phys.floor_y(x, z)
	for b in _ref_near(x - r, z - r, x + r, z + r):
		if x + r <= b.minx or x - r >= b.maxx or z + r <= b.minz or z - r >= b.maxz: continue
		if b.maxy <= y + 0.06 and b.maxy > g: g = b.maxy
	return g
func _ref_ceil(x: float, y: float, z: float, r: float, h: float) -> float:
	var c := INF
	for b in _ref_near(x - r, z - r, x + r, z + r):
		if x + r <= b.minx or x - r >= b.maxx or z + r <= b.minz or z - r >= b.maxz: continue
		if b.miny >= y + h - 0.05 and b.miny < c: c = b.miny
	return c
var _rr_t := 0.0; var _rr_n := Vector3.ZERO; var _rr_box = null
func _ref_ray(o: Vector3, d: Vector3, max_t: float) -> bool:
	var best := max_t; var hit := false
	if d.y < -1e-6:
		var fy := 0.0
		if Phys.PIT != null:
			var t0 := -o.y / d.y; var hx := o.x + d.x * t0; var hz := o.z + d.z * t0
			if o.y < 0.0 or (hx > Phys.PIT.x0 and hx < Phys.PIT.x1 and hz > Phys.PIT.z0 and hz < Phys.PIT.z1): fy = Phys.PIT.y
		var tg := (fy - o.y) / d.y
		if tg >= 0.0 and tg < best: best = tg; _rr_n = Vector3.UP; _rr_box = null; hit = true
	var ex := o.x + d.x * best; var ez := o.z + d.z * best
	for b in _ref_near(minf(o.x, ex), minf(o.z, ez), maxf(o.x, ex), maxf(o.z, ez)):
		if b.grate and not b.glass: continue
		var t0 := 0.0; var t1 := best; var ax := -1; var sg := 0.0
		var lo := [b.minx, b.miny, b.minz]; var hi := [b.maxx, b.maxy, b.maxz]
		var miss := false
		for k in 3:
			var ok: float = o[k]; var dk: float = d[k]
			if absf(dk) < 1e-9:
				if ok < lo[k] or ok > hi[k]: miss = true; break
			else:
				var ta: float = (lo[k] - ok) / dk; var tb: float = (hi[k] - ok) / dk; var s := -1.0
				if ta > tb: var q := ta; ta = tb; tb = q; s = 1.0
				if ta > t0: t0 = ta; ax = k; sg = s
				if tb < t1: t1 = tb
				if t0 > t1: miss = true; break
		if miss: continue
		if t0 < best:
			best = t0; hit = true; _rr_box = b
			_rr_n = Vector3(sg if ax == 0 else 0.0, sg if ax == 1 else 0.0, sg if ax == 2 else 0.0)
	_rr_t = best
	return hit

# ---------------- the account: sign in with an id, the progress kept on the server too (1.6.0) ----------------
## stands in for the account server in these checks (server/src/index.js, checked on its own in server/test): the same
## answers, kept in memory
class Accounts:
	var users := {}; var sessions := {}; var down := false; var wait := 0; var calls: Array = []; var bodies: Array = []; var n := 0
	func _j(x): return JSON.parse_string(JSON.stringify(x))   # (as over the wire: every number comes back a float)
	func _open(id: String) -> String:
		n += 1; var t := "t%042d" % n; sessions[t] = id; return t
	func _end(id: String) -> void:
		for t in sessions.keys():
			if sessions[t] == id: sessions.erase(t)
	func handle(method: String, path: String, body, tok: String) -> Dictionary:
		calls.push_back(method + " " + path); bodies.push_back(JSON.stringify(body))
		if down: return {"status": 0, "json": {}}
		var b: Dictionary = _j(body) if body is Dictionary else {}
		var id := str(b.get("id", ""))
		match path:
			"/register":
				if users.has(id): return {"status": 409, "json": {"error": "taken"}}
				n += 1; users[id] = {"key": b.get("key"), "code": "CODE-%04d-AAAA-BBBB" % n, "save": null}
				return {"status": 201, "json": {"id": id, "token": _open(id), "recovery": users[id].code}}
			"/login":
				if wait > 0: return {"status": 429, "json": {"error": "wait", "wait": wait}}
				if not users.has(id) or users[id].key != b.get("key"): return {"status": 401, "json": {"error": "wrong"}}
				return {"status": 200, "json": {"id": id, "token": _open(id), "save": _j(users[id].save)}}
			"/recover":
				if not users.has(id) or users[id].code != b.get("recovery"): return {"status": 401, "json": {"error": "wrong"}}
				n += 1; users[id].key = b.get("key"); users[id].code = "CODE-%04d-CCCC-DDDD" % n; _end(id)
				return {"status": 200, "json": {"id": id, "token": _open(id), "recovery": users[id].code, "save": _j(users[id].save)}}
		if not sessions.has(tok): return {"status": 401, "json": {"error": "auth"}}
		var me: String = sessions[tok]
		match method + " " + path:
			"GET /save": return {"status": 200, "json": {"save": _j(users[me].save)}}
			"PUT /save": return put(me, b.get("data"), int(b.get("base", 0)), bool(b.get("force", false)))
			"POST /logout": sessions.erase(tok); return {"status": 200, "json": {"ok": true}}
			"POST /delete":
				if users[me].key != b.get("key"): return {"status": 401, "json": {"error": "wrong"}}
				users.erase(me); _end(me)
				return {"status": 200, "json": {"ok": true}}
		return {"status": 404, "json": {"error": "nope"}}
	## a save written: by this device, or (called by the checks) by another device of the same account
	func put(me: String, data, base: int, force := false) -> Dictionary:
		var cur = users[me].save; var rev := int(cur.rev) if cur != null else 0
		if cur != null and not force and base != rev: return {"status": 409, "json": {"error": "conflict", "save": _j(cur)}}
		users[me].save = {"data": _j(data), "rev": rev + 1, "updated": 1795000000 + rev * 60}
		return {"status": 200, "json": {"rev": rev + 1, "updated": 1795000000 + rev * 60}}

func _accounts() -> void:
	var C = Cloud; var K = load("res://scripts/cloud.gd")
	var v1 = K.Kdf.new("password".to_utf8_buffer(), "salt".to_utf8_buffer(), 1); var v2 = K.Kdf.new("password".to_utf8_buffer(), "salt".to_utf8_buffer(), 4096); v2.step(v2.left)
	var k_all: String = K.key_of("someone", "correct horse")
	C.rounds = K.ROUNDS; var t_k := Time.get_ticks_msec(); var k_parts: String = await C.stretch("  SomeOne ", "correct horse"); t_k = Time.get_ticks_msec() - t_k
	check("the account's key is PBKDF2-HMAC-SHA256 as the standard has it (its known answers for 1 and 4096 rounds; a password longer than a hash block; one in Korean), salted with the id in lower case, 100,000 rounds, the same worked out a part each frame",
		v1.out().hex_encode() == "120fb6cffcf8b32c43e7225256c4f837a86548c92ccc35480805987cb70be17b" and v2.out().hex_encode() == "c5e478d59288c841aa530db6845c4c8d962893a001ce4e11a4963873aa98134a"
		and K.key_of("someone", "p".repeat(80), 50) == "cf688ec702d574e984a811c122bad245d3697ba59de47fc8d7529237d85ae233" and K.key_of("someone", "비밀번호 한글", 50) == "14236e01f17c6e8279a15daee04875f3e902b5bebff28527bea1b7335f92b62f"
		and k_all == "2891b140f4147d4ea1a2f5cc779f1cb15a3e2fcdf76d61be2c908745fa65c6a9" and k_parts == k_all and K.key_of("someone", "Correct horse", 50) != K.key_of("someone", "correct horse", 50), "%d ms" % t_k)
	var web_re := RegEx.new(); web_re.compile("^https://[a-z0-9.-]+\\.[a-z]+$")
	check("the game's account server is an https address out on the net (never one on this machine), and the checks have it switched off", web_re.search(K.BASE) != null and not K.BASE.contains("127.0.0.1") and not K.BASE.contains("localhost") and not C.enabled(), K.BASE)
	var toml := FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://").path_join("../server/wrangler.toml"))
	var orx := RegEx.new(); orx.compile("(?m)^ORIGINS = \"([^\"]*)\""); var om := orx.search(toml)
	var listed: Array = Array(om.get_string(1).split(",")).map(func(x): return str(x).strip_edges()) if om != null else []
	check("the web game turns its account on only on the pages the server answers from a browser (the same list as server/wrangler.toml's ORIGINS)", om != null and listed == K.WEB_PAGES, [listed, K.WEB_PAGES])
	check("an id is 3 to 16 of a-z, 0-9 and _, a password 8 to 64 letters of any kind",
		K.id_error("ab") != "" and K.id_error("has space") != "" and K.id_error("한글아이디") != "" and K.id_error("a".repeat(17)) != "" and K.id_error("Upper") != "" and K.id_error("good_id_1") == ""
		and K.pw_error("1234567") != "" and K.pw_error("12345678") == "" and K.pw_error("한글 비밀번호도") == "" and K.pw_error("p".repeat(65)) != "")
	var keep_save: Dictionary = Store.save.duplicate(true); var keep_locks := [Store.money_lock, Store.ivory_lock, Store.own_lock]
	Store.money_lock = null; Store.ivory_lock = null; Store.own_lock = null   # (not in a stage, whatever the checks before left)
	var srv := Accounts.new(); var events: Array = []; var on_ev := func(w: String) -> void: events.push_back(w)
	C.changed.connect(on_ev)
	C.store_key = "account_check"; C.base = "http://check"; C.transport = srv.handle; C.rounds = 300; C.idle = Callable(); C._forget()
	var progress := func(money: int, cleared: Array) -> void:   # this device's progress, written as the game writes it
		Store.save = Store.save0(); Store.save.money = money; Store.save.cleared = cleared.duplicate(); Store.fix_save(); Store.persist()
	var acct := func() -> Dictionary: return srv.users.get("mina_07", {})
	# ---- signing up; saves go up by themselves
	progress.call(5000, [1])
	var up: Dictionary = await C.sign_up("Mina_07", "pass word 1")
	check("signing up: the id in lower case, a recovery code to keep, and this device's progress on the account as its first save; the server is sent a key, never the password",
		up.ok and str(up.recovery).begins_with("CODE-") and C.signed_in() and C.id == "mina_07" and acct.call().get("key") == K.key_of("mina_07", "pass word 1", 300) and acct.call().save != null
		and int(acct.call().save.rev) == 1 and int(acct.call().save.data.money) == 5000 and C.rev == 1 and not C.dirty and not srv.bodies.any(func(b): return str(b).contains("pass word 1")), [up, C.id, C.rev, C.dirty])
	Store.save.money = 7000; Store.persist()
	var was_dirty: bool = C.dirty; var n_before := srv.calls.size()
	C._process(1.0); var held_back: bool = srv.calls.size() == n_before   # (a moment first, so a run of saves goes up as one)
	C._process(1.5)
	check("a save on the device goes up to the account by itself a moment later, as the next rev",
		was_dirty and held_back and not C.dirty and int(acct.call().save.rev) == 2 and int(acct.call().save.data.money) == 7000 and C.rev == 2 and C.status_text().begins_with("계정에 저장됨"), [was_dirty, held_back, C.dirty, C.rev, C.status_text()])
	Store.money_lock = 7000; Store.save.money = 9999; Store.persist(); C._process(3.0)   # in a stage: what you pick up there is not yours yet
	var in_stage_money := int(acct.call().save.data.money); Store.money_lock = null; Store.save.money = 7000
	check("inside a stage the account gets what the device keeps: what you came in with, not what you have picked up there", in_stage_money == 7000 and int(acct.call().save.rev) == 3, [in_stage_money, acct.call().save.rev])
	await C.sign_out()
	var n_out := srv.calls.size(); Store.save.money = 7100; Store.persist(); C._process(9.0)
	check("signing out: the device forgets the account and its sign-in is ended on the server; the progress stays on the device, and saves after that go nowhere",
		not C.signed_in() and srv.sessions.is_empty() and int(Store.save.money) == 7100 and srv.calls.size() == n_out and srv.calls[-1] == "POST /logout" and C.status_text().begins_with("게스트"), [C.signed_in(), srv.sessions.size(), srv.calls.slice(-2)])
	# ---- signing in: which progress
	progress.call(0, [])   # a device with no progress of its own
	events.clear()
	var in1: Dictionary = await C.sign_in("MINA_07", "pass word 1")
	var aside = Store._read("account_check_before")
	check("signing in on a device with no progress of its own: the account's comes down, and is written on the device",
		in1.ok and int(Store.save.money) == 7000 and Store.save.cleared == [1] and C.rev == 3 and not C.dirty and not C.asking() and events.has("applied") and aside is Dictionary and int(Store._read("save").money) == 7000, [in1, Store.save.money, C.rev, events])
	await C.sign_out()
	var n_bad := srv.calls.size()
	var bad: Dictionary = await C.sign_in("mina_07", "not the one"); var nobody: Dictionary = await C.sign_in("nobody_here", "pass word 1")
	srv.wait = 840; var slow: Dictionary = await C.sign_in("mina_07", "pass word 1"); srv.wait = 0
	var taken: Dictionary = await C.sign_up("mina_07", "another pass"); var n_asked := srv.calls.size() - n_bad
	var short: Dictionary = await C.sign_up("new_one", "short"); var odd: Dictionary = await C.sign_up("Bad Id!", "long enough pw")
	check("a wrong password and an unknown id get the same words and sign nobody in; too many tries: how long to wait; an id already taken is refused; a short password or an id of other letters does not even go to the server",
		not bad.ok and bad.error == nobody.error and str(bad.error).contains("맞지 않습니다") and not slow.ok and str(slow.error).contains("14분") and not taken.ok and str(taken.error).contains("이미 있는")
		and not short.ok and str(short.error).contains("8자") and not odd.ok and str(odd.error).contains("아이디는") and srv.calls.size() - n_bad == n_asked and n_asked == 4 and not C.signed_in(), [bad, slow, taken, short, odd, n_asked])
	progress.call(100, [2])   # this device has gone its own way
	events.clear(); var n_ask := srv.calls.size()
	var in2: Dictionary = await C.sign_in("mina_07", "pass word 1")
	Store.save.money = 150; Store.persist(); C._process(9.0)   # (a save while the question stands)
	check("signing in where the device and the account both have progress: neither is written over, the player is asked, and until the answer no save goes up",
		in2.ok and C.asking() and events.has("ask") and int(Store.save.money) == 150 and int(acct.call().save.data.money) == 7000 and int(acct.call().save.rev) == 3 and not srv.calls.slice(n_ask).has("PUT /save") and C.status_text().contains("골라야"),
		[in2, C.asking(), events, srv.calls.slice(n_ask)])
	await C.choose("account")
	check("the answer 'the account's': its progress is now this device's", not C.asking() and int(Store.save.money) == 7000 and Store.save.cleared == [1] and C.rev == 3 and not C.dirty and int(acct.call().save.rev) == 3, [C.asking(), Store.save.money, C.rev])
	await C.sign_out(); progress.call(100, [2]); await C.sign_in("mina_07", "pass word 1"); var asked2: bool = C.asking()
	await C.choose("device")
	check("the answer 'this device's': it goes over the account's, as the next rev", asked2 and not C.asking() and int(acct.call().save.data.money) == 100 and int(acct.call().save.rev) == 4 and C.rev == 4 and not C.dirty and int(Store.save.money) == 100, [asked2, C.asking(), acct.call().save.rev, C.rev])
	await C.sign_out(); events.clear(); await C.sign_in("mina_07", "pass word 1")
	check("signing in where both hold the same progress asks nothing and moves nothing", C.signed_in() and not C.asking() and not events.has("ask") and not events.has("applied") and C.rev == 4 and not C.dirty, [events, C.rev])
	# ---- two devices
	var other := func(money: int) -> void:   # another device of the same account plays on and saves
		var d: Dictionary = Store.save0(); d.money = money; d.cleared = [1, 2]; srv.put("mina_07", d, int(acct.call().save.rev))
	other.call(900)
	C.idle = func() -> bool: return false   # (this device is in a stage)
	await C.refresh(); var waits: bool = int(Store.save.money) == 100 and not C.incoming.is_empty()
	C.idle = func() -> bool: return true
	C._process(0.1)
	check("another device has played on: its newer progress comes down here, but only when the game is at rest in the menu, never under a stage in play",
		waits and int(Store.save.money) == 900 and Store.save.cleared == [1, 2] and C.rev == 5 and C.incoming.is_empty() and not C.asking() and not C.dirty, [waits, Store.save.money, C.rev])
	other.call(1200); Store.save.money = 950; Store.persist(); C._process(3.0)   # both have played since
	check("both devices have played since: this one's save is not written over the other's (the server refuses it), and the player is asked",
		C.asking() and int(C.ask.data.money) == 1200 and int(acct.call().save.data.money) == 1200 and int(acct.call().save.rev) == 6 and int(Store.save.money) == 950 and C.dirty, [C.asking(), acct.call().save.rev, C.dirty])
	await C.choose("device")
	# ---- the server out of reach; the device signed out by the server
	srv.down = true; Store.save.money = 1000; Store.persist(); C._process(3.0)
	var w1: float = C._wait; var off1: bool = C.offline and C.dirty and C.status_text().begins_with("서버에 연결하지 못했습니다")
	C._process(16.0); var w2: float = C._wait
	srv.down = false; C._process(31.0)
	check("the server out of reach: the save is on the device all the same and the game says so; it tries again after 15 seconds, then 30, and when the server answers the save goes up",
		off1 and is_equal_approx(w1, 15.0) and is_equal_approx(w2, 30.0) and int(Store._read("save").money) == 1000 and not C.offline and not C.dirty and int(acct.call().save.data.money) == 1000, [off1, w1, w2, C.offline, C.dirty])
	var kept = Store._read("account_check"); var n_again := srv.calls.size()
	var again = K.new(); again.store_key = "account_check"; again.base = "http://check"; again.transport = srv.handle; add_child(again)
	for i in 2: await get_tree().process_frame   # (its first look at the account comes right after it starts)
	check("the sign-in is kept on the device (the id and a token, never the password): the game started again is still signed in, and looks at once at what the account holds",
		kept is Dictionary and kept.get("id") == "mina_07" and str(kept.get("token")) == C.token and not JSON.stringify(kept).contains("pass") and again.signed_in() and again.id == "mina_07" and again.rev == C.rev and srv.calls.slice(n_again).has("GET /save"),
		[kept is Dictionary, again.signed_in(), srv.calls.slice(n_again)])
	again.free()
	srv.sessions.clear(); Store.save.money = 1100; Store.persist(); C._process(3.0)
	check("the server no longer knows this device (the password was set again elsewhere, or half a year away): it is signed out and told to sign in again, its progress untouched",
		not C.signed_in() and C.lost and int(Store.save.money) == 1100 and C.status_text().begins_with("다시 로그인"), [C.signed_in(), C.lost, C.status_text()])
	# ---- the recovery code; deleting
	var code: String = acct.call().code
	var rc_bad: Dictionary = await C.recover("mina_07", "WRONG-CODE-0000-0000", "new pass word"); var rc: Dictionary = await C.recover("Mina_07", code, "new pass word")
	check("the recovery code sets a new password and signs in, and a new code comes back in its place; a wrong code is refused",
		not rc_bad.ok and str(rc_bad.error).contains("복구 코드") and rc.ok and str(rc.recovery) != code and str(rc.recovery).begins_with("CODE-") and C.signed_in() and not C.lost and acct.call().key == K.key_of("mina_07", "new pass word", 300),
		[rc_bad, rc, C.signed_in()])
	if C.asking(): await C.choose("device")
	var del_bad: Dictionary = await C.delete_account("not it"); var still: bool = C.signed_in() and srv.users.has("mina_07"); var mine := int(Store.save.money)
	var del: Dictionary = await C.delete_account("new pass word")
	check("deleting the account asks for the password again; then the id, its progress and its sign-ins are gone from the server, and the device, signed out, keeps its own progress",
		not del_bad.ok and str(del_bad.error).contains("비밀번호가 맞지") and still and del.ok and not srv.users.has("mina_07") and srv.sessions.is_empty() and not C.signed_in() and not C.lost and int(Store.save.money) == mine and mine == 1100,
		[del_bad, still, del, srv.users.keys()])
	# ---- the screens
	var au := Ui.new(); au.f_title = load("res://fonts/blackhansans_BlackHanSans-Regular.ttf"); au.f_body = load("res://fonts/ibmplexsanskr_IBMPlexSansKR-Regular.ttf")
	au.f_bold = load("res://fonts/ibmplexsanskr_IBMPlexSansKR-SemiBold.ttf"); au.f_mono = load("res://fonts/ibmplexmono_IBMPlexMono-SemiBold.ttf"); au.on_settings = func() -> void: pass
	add_child(au); au._build_menu(); au._build_settings(); au._build_dialog(); au._build_account()
	var shown := func(t: String) -> bool: return (au.screens[au.cur] as Control).find_children("*", "Button", true, false).any(func(b): return (b as Button).text == t and (b as Button).is_visible_in_tree())
	au.show_screen("menu"); var badge0: String = au.strip_l.text; var rail0 := str(au.rail_btns[5].get_meta("label"))
	au.open_sub("settings"); var set_in: bool = shown.call("로그인 · 회원가입"); au.close_sub()
	au.in_stage = true; au.open_sub("settings"); var set_stage: bool = not shown.call("로그인 · 회원가입"); au.open_account(); var no_open: bool = au.cur == "settings"; au.close_sub(); au.in_stage = false
	C.base = ""; au.open_sub("settings"); var set_off: bool = not shown.call("로그인 · 회원가입"); au.close_sub(); var badge_off: String = au.strip_l.text; var rail_off := str(au.rail_btns[5].get_meta("label")); C.base = "http://check"
	check("the menu: the top line says 게스트 and the settings (now 설정 · 계정) have the way to sign in; in a stage, or with no server set for the game, there is no account to see",
		badge0.contains("게스트") and rail0 == "설정 · 계정" and set_in and set_stage and no_open and set_off and not badge_off.contains("게스트") and rail_off == "설정 · 저장", [badge0, rail0, set_in, set_stage, no_open, set_off, badge_off, rail_off])
	progress.call(300, [1])
	au.show_screen("menu"); au.open_account(); var m0: String = au.ac_mode
	au._account_mode("up"); au.ac_id.text = "Screen_Kid"; au.ac_pw.text = "screen pass"; au.ac_pw2.text = "screen pasS"
	await au._account_ok(); var mismatch: String = au.ac_msg.text; var not_yet: bool = not C.signed_in()
	au.ac_pw2.text = "screen pass"; await au._account_ok()
	var code_shown: bool = au.ac_mode == "code" and (au.screens.account as Control).find_children("*", "Label", true, false).any(func(l): return (l as Label).text == srv.users.screen_kid.code)
	au.back(); var stays: bool = au.cur == "account" and au.ac_mode == "code"   # (Esc, the phone's back button)
	await au._account_ok(); var me_now: bool = au.ac_mode == "me" and au.ac_code == ""
	au.back(); var badge1: String = au.strip_l.text
	au.open_dialog("reset"); var warned: bool = au.dlg_text.text.contains("계정에 저장된 진행 상황도"); au.close_sub()
	check("the account screen: signing up needs the password twice the same; then the recovery code is on show, and stays until 적어 두었습니다 is pressed (Esc and the back button do not put it away); the menu's top line then has the id, and the reset says the account's progress goes too",
		m0 == "in" and mismatch.contains("서로 다릅니다") and not_yet and code_shown and stays and me_now and au.cur == "menu" and badge1.contains("screen_kid") and C.signed_in() and warned, [m0, mismatch, not_yet, code_shown, stays, me_now, au.cur, badge1, warned])
	var d2: Dictionary = Store.save0(); d2.money = 4444; srv.put("screen_kid", d2, 1)   # another device saves
	Store.save.money = 350; Store.persist(); C._process(3.0)                            # and this one has earned something too
	var popped: bool = au.cur == "account" and au.ac_mode == "ask"
	var sides: Array = (au.screens.account as Control).find_children("*", "Button", true, false).filter(func(b): return (b as Button).is_visible_in_tree() and (b as Button).text.ends_with("이어 하기")).map(func(b): return (b as Button).text)
	var bags: Array = (au.screens.account as Control).find_children("*", "Label", true, false).filter(func(l): return (l as Label).text.begins_with("가방 ")).map(func(l): return (l as Label).text.get_slice("\n", 0))
	au.back(); var later: bool = au.cur == "menu" and C.asking() and au.strip_l.text.contains("골라야 함")
	au.open_sub("settings"); var set_ask: bool = shown.call("진행 상황 고르기"); au.open_account()
	await au._account_choose("account")
	check("the question of which progress opens by itself over the menu, with each side's bag and a button for each; put off (나중에), the menu and the settings go on saying it must be answered; answered, the account's progress is on the device",
		popped and sides == ["이 기기 것으로 이어 하기", "계정 것으로 이어 하기"] and bags == ["가방 " + Store.won(350), "가방 " + Store.won(4444)] and later and set_ask and not C.asking() and int(Store.save.money) == 4444 and au.ac_mode == "me",
		[popped, sides, bags, later, set_ask, C.asking(), Store.save.money, au.ac_mode])
	au._account_mode("del"); au.back(); var del_back: bool = au.cur == "account" and au.ac_mode == "me"   # (취소, Esc)
	au._account_mode("del"); au.ac_pw.text = "screen pass"; await au._account_ok()
	var gone: bool = au.ac_mode == "in" and not C.signed_in() and not srv.users.has("screen_kid") and au.ac_msg.text.contains("지웠습니다")
	srv.users["old_hand"] = {"key": K.key_of("old_hand", "hand pass 1", 300), "code": "CODE-0000-EEEE-FFFF", "save": {"data": d2, "rev": 9, "updated": 1795000000}}
	progress.call(0, []); au.ac_id.text = "old_hand"; au.ac_pw.text = "wrong pass"; await au._account_ok(); var said: String = au.ac_msg.text
	au.ac_pw.text = "hand pass 1"; await au._account_ok()
	check("deleting from the account screen: 취소 goes back to the account, the password again deletes it; signing in there: a wrong password says so, the right one signs in and brings the account's progress",
		del_back and gone and said.contains("맞지 않습니다") and C.signed_in() and C.id == "old_hand" and au.ac_mode == "me" and int(Store.save.money) == 4444 and C.rev == 9, [del_back, gone, said, C.id, au.ac_mode, Store.save.money, C.rev])
	au.free()
	C.changed.disconnect(on_ev); C._forget()
	for f in ["account_check", "account_check_before"]: DirAccess.remove_absolute(ProjectSettings.globalize_path("user://%s.json" % f))
	C.store_key = "account"; C.rounds = K.ROUNDS; C.idle = Callable(); C.mute()   # (and nothing goes to a server for the rest of the checks either)
	Store.save = keep_save; Store.fix_save(); Store.money_lock = keep_locks[0]; Store.ivory_lock = keep_locks[1]; Store.own_lock = keep_locks[2]; Store.persist()

# ---------------- the machine gun's shot: the Godot version's own since 1.6.1 (tools/render_sounds.js, godotLmg) ----------------
## a WAV file as tools/render_sounds.js writes it (16-bit mono): [samples, rate]
func _wav(path: String) -> Array:
	var b := FileAccess.get_file_as_bytes(path); var n := b.decode_u32(40) / 2; var x := PackedFloat32Array(); x.resize(n)
	for i in n: x[i] = b.decode_s16(44 + i * 2) / 32767.0
	return [x, b.decode_u32(24)]
## how high a sound sits (its RMS frequency: how fast it changes against how big it is), its peak and its length in seconds
func _pitch_of(path: String) -> Vector3:
	var w := _wav(path); var x: PackedFloat32Array = w[0]; var e := 0.0; var d := 0.0; var pk := 0.0
	for i in x.size():
		e += x[i] * x[i]; pk = maxf(pk, absf(x[i]))
		if i > 0: d += (x[i] - x[i - 1]) * (x[i] - x[i - 1])
	return Vector3(float(w[1]) / TAU * sqrt(d / maxf(e, 1e-12)), pk, x.size() / float(w[1]))

# ---------------- stage 6's briefing: a pick sounds one clear bell-like note (1.26.5; the oriole's call of 1.26.3 before) ----------------
## how loud a sound is between two moments (s), and its pitch there from its zero crossings
func _rms_at(x: PackedFloat32Array, sr: float, a: float, b: float) -> float:
	var e := 0.0; var i0 := clampi(int(a * sr), 0, x.size()); var i1 := clampi(int(b * sr), 0, x.size())
	for i in range(i0, i1): e += x[i] * x[i]
	return sqrt(e / maxf(1.0, i1 - i0))
func _zc_hz(x: PackedFloat32Array, sr: float, a: float, b: float) -> float:
	var n := 0; var i0 := clampi(int(a * sr), 1, x.size()); var i1 := clampi(int(b * sr), 1, x.size())
	for i in range(i0, i1):
		if (x[i - 1] < 0.0) != (x[i] < 0.0): n += 1
	return n / 2.0 / maxf(b - a, 1e-6)
func _realm_pick_sound() -> void:
	var path := "res://sounds/rm_pick.wav"; var p := _pitch_of(path)
	var w := _wav(path); var x: PackedFloat32Array = w[0]; var sr := float(w[1])
	var f1 := _zc_hz(x, sr, 0.02, 0.12); var f2 := _zc_hz(x, sr, 0.12, 0.25); var r0 := _rms_at(x, sr, 0.0, 0.05); var r1 := _rms_at(x, sr, 0.15, 0.2)
	var click := _pitch_of("res://sounds/reload0.wav"); var pure := p.x / maxf(f1, 1.0)
	check("stage 6's briefing picks (your people, your bomb, the battle, the difficulty) sound one clear, bright note a little like a small bell (no more the oriole's call): one take, the same every time; a single steady pitch, G6 (1568 Hz), from start to end (the oriole's slid up and down), clear (its RMS frequency its pitch: only faint overtones beside it), ringing out (under half as loud a sixth of a second on, gone by half a second), gentle; the gun's click far above it, a noise",
		Ui.PICK_SOUND == "rm_pick" and Snd.takes("rm_pick").size() == 1 and absf(f1 - 1568.0) < 30.0 and absf(f2 - f1) < f1 * 0.01 and pure > 0.97 and pure < 1.08
		and p.x > 1400.0 and p.x < 1800.0 and r1 < r0 * 0.45 and p.z > 0.3 and p.z < 0.5 and p.y < 0.3 and click.x > 5000.0, [f1, f2, pure, p, r0, r1, click])

# ---------------- 6-A's lords appear to a bell (their name cards' cutscenes, 1.26.5) ----------------
## how sharp a sound's edges are: the RMS frequency of its slope (a buzzing saw or a hiss of noise sits in the thousands, a few
## pure deep notes in the hundreds)
func _edge_hz(path: String) -> float:
	var w := _wav(path); var x: PackedFloat32Array = w[0]; var e1 := 0.0; var e2 := 0.0
	for i in range(2, x.size()):
		var d1 := x[i] - x[i - 1]; var d2 := x[i] - 2.0 * x[i - 1] + x[i - 2]; e1 += d1 * d1; e2 += d2 * d2
	return float(w[1]) / TAU * sqrt(e2 / maxf(e1, 1e-12))
func _realm_boss_sounds() -> void:
	var out := {}; var ok := true
	for n: String in ["rd_boss"]:
		var path := "res://sounds/%s.wav" % n; var w := _wav(path); var x: PackedFloat32Array = w[0]; var sr := float(w[1]); var L := x.size() / sr
		var head := _rms_at(x, sr, 0.0, 0.3); var tail := _rms_at(x, sr, L - 0.3, L); var edge := _edge_hz(path); var p := _pitch_of(path)
		out[n] = [snappedf(edge, 1.0), snappedf(head, 0.001), snappedf(tail, 0.001), snappedf(p.y, 0.001), snappedf(L, 0.01)]
		ok = ok and edge < 600.0 and tail < head * 0.3 and p.y < 0.28 and L > 1.2 and L < 3.0
	var edge_ref := _edge_hz("res://sounds/rd_crash.wav")   # (a crash, as it should be: noise)
	check("6-A's lords (Karnok, the middle one, and Baal, the last) appear, as their name cards' cutscenes start, to a great bell tolling once over a soft dark chord: no saw's buzz and no hiss of noise in it (the edge of its sound in the hundreds of Hz; the old one's, a buzzing horn over noise, was in the thousands, as a crash's still is), dying away (its last 0.3 s under a third of its first), gentle at its peak; both lords' waking plays it",
		ok and edge_ref > 1500.0 and FileAccess.get_file_as_string("res://scripts/mode_raid.gd").contains('Snd.play("rd_boss"') and FileAccess.get_file_as_string("res://scripts/fiends.gd").count("mode.boss_awake(f)") == 2, [out, edge_ref])

# ---------------- the health bars over heads, in every stage (scripts/hpbar.gd) ----------------
func _hp_bars(gm: Game, en: Enemies, pl: Player, g: Guns, cam: Camera3D) -> void:
	var set0: Dictionary = (Store.settings as Dictionary).duplicate(true); var k0 := HpBar.screen_k; HpBar.screen_k = 1.0
	var cam0 := cam.global_transform; var fov0 := cam.fov; cam.fov = 74.0
	gm.begin(1); pl.invuln = 1e9
	var vh := float(cam.get_viewport().get_visible_rect().size.y)
	var b := HpBar.new(Enemies.BAR_RED); en.add_child(b); b.visible = true
	var at := Vector3(3.0, 2.3, -4.0); b.position = at
	var ends := func() -> Array:   # where the bar's two ends fall on the screen
		var t: Transform3D = b.pivot.global_transform
		return [cam.unproject_position(t * Vector3(-HpBar.W * 0.5, HpBar.H * 0.5, 0)), cam.unproject_position(t * Vector3(HpBar.W * 0.5, HpBar.H * 0.5, 0))]
	var look_from := func(yaw: float, d: float) -> void:
		cam.global_position = at + Vector3(sin(yaw), 0.0, cos(yaw)) * d + Vector3(0, -0.5, 0); cam.look_at(at, Vector3.UP)
		HpBar.face_all(get_tree(), cam, 0.0)
	var sides := []; var sides_ok := true
	for yaw: float in [0.0, PI / 2, PI, -PI / 2]:
		look_from.call(yaw, 8.0); var e2: Array = ends.call(); var l: Vector2 = e2[0]; var r: Vector2 = e2[1]
		sides.push_back([snappedf(l.x, 0.1), snappedf(r.x, 0.1), snappedf(r.y - l.y, 0.01)])
		sides_ok = sides_ok and r.x - l.x > vh * 0.09 and absf(r.y - l.y) < 0.05 and b.pivot.global_basis.orthonormalized().is_equal_approx(cam.global_basis.orthonormalized())
	check("a health bar is turned to face you as a whole, from every side: its left end on your left and level, looked at from the north, east, south or west (the old bars' colour ran from the right seen from the south, and hid behind their own dark from the east and the west)",
		sides_ok, sides)
	var widths := []
	for d: float in [3.0, 8.0, 20.0, 30.0, 60.0]:
		look_from.call(0.3, d); var e3: Array = ends.call(); widths.push_back(snappedf((e3[1] as Vector2).x - (e3[0] as Vector2).x, 0.01))
	var w0: float = widths[1]; HpBar.screen_k = HpBar.TOUCH; look_from.call(0.3, 8.0); var e4: Array = ends.call(); var w_touch := (e4[1] as Vector2).x - (e4[0] as Vector2).x; HpBar.screen_k = 1.0
	var p20: Vector3 = HpBar.placed(Vector3.ZERO, Vector3(0, 0, -20), 1.0)[0]; var p4: Vector3 = HpBar.placed(Vector3.ZERO, Vector3(0, 0, -4), 1.0)[0]
	check("a health bar keeps one size on the screen from 2.5 m out to 30 m (a tenth of the screen's height long), farther shrinks only half as fast as what it is over, and on a phone is drawn 1.7 times as big; it is drawn up to 2.5 m nearer you than whom it is over, so a wall beside them does not cut it",
		widths.slice(0, 4).all(func(x: float) -> bool: return absf(x - w0) < w0 * 0.01) and w0 > vh * 0.09 and w0 < vh * 0.13 and widths[4] > w0 * 0.7 and widths[4] < w0 * 0.8
		and absf(w_touch - w0 * HpBar.TOUCH) < w0 * 0.02 and p20.is_equal_approx(Vector3(0, 0, -17.5)) and p4.is_equal_approx(Vector3(0, 0, -2.6)), [widths, vh, w_touch])
	# what it shows: the colour to how much is left, the part a hit took pale for a moment, then drained
	b.reset(1.0); b.set_frac(0.6); var g0 := [b.frac, b.ghost]; HpBar.face_all(get_tree(), cam, 0.2); var g1 := b.ghost
	HpBar.face_all(get_tree(), cam, 0.3); HpBar.face_all(get_tree(), cam, 0.1); var g_mid := b.ghost
	for i in 8: HpBar.face_all(get_tree(), cam, 0.1)
	var g2 := b.ghost; b.set_frac(0.9); var g3 := [b.frac, b.ghost]; var sm: ShaderMaterial = b.mat
	check("a hit leaves the part it took pale for a moment (0.35 s), then drains it away (0.9 of the bar a second); a mend shows nothing pale; the bar's shader is told each (how much is left, the pale part's end) and draws no marks along it",
		is_equal_approx(g0[0], 0.6) and is_equal_approx(g0[1], 1.0) and is_equal_approx(g1, 1.0) and g_mid < 0.97 and g_mid > 0.85 and is_equal_approx(g2, 0.6) and is_equal_approx(g3[0], 0.9) and is_equal_approx(g3[1], 0.9)
		and is_equal_approx(float(sm.get_shader_parameter("frac")), 0.9) and is_equal_approx(float(sm.get_shader_parameter("ghost")), 0.9) and sm.shader == HpBar.bar_shader()
		and HpBar.bar_shader().code.contains("stencil_mode write, compare_always, %d;" % MoonShadow.UNSHADOWED) and b.quad.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		and not HpBar.SHADER.contains("tick") and not HpBar.SHADER.contains("0.25"), [g0, g1, g_mid, g2, g3])   # (1.26.5: no marks at the quarters)
	b.queue_free()
	# the number over whoever you last hurt
	var foes: Array = en.list.filter(func(q): return q.alive and not q.boss and q.type != "zombie")
	var e: Enemies.Foe = foes[0]; var e2b: Enemies.Foe = foes[1]; e.hp = e.max_hp; e2b.hp = e2b.max_hp
	cam.global_position = e.pos + Vector3(0, 1.6, 6.0); cam.look_at(e.pos + Vector3(0, 1.5, 0), Vector3.UP)
	en.yours = true; en.damage(e, 37.0, e.pos + Vector3(0, 1.0, 0), Vector3(0, 0, -1), false); en.yours = false
	en.damage(e2b, 20.0, e2b.pos + Vector3(0, 1.0, 0), Vector3(0, 0, -1), false)   # (not yours: an ally's shot, a fire, a fall)
	e.bar.visible = true; e.bar.set_frac(e.hp / e.max_hp); e2b.bar.visible = true; e2b.bar.set_frac(e2b.hp / e2b.max_hp)
	HpBar.face_all(get_tree(), cam, 0.016); var n1 := HpBar.number_text(); var lab_ok: bool = HpBar._num != null and HpBar._num.visible and HpBar._num.text == n1 and HpBar._num.global_position.y > e.bar.global_position.y
	HpBar.face_all(get_tree(), cam, 3.1); var n2 := HpBar.number_text(); var lab_gone: bool = not HpBar._num.visible
	var big := HpBar.new(); en.add_child(big); big.visible = true; big.reset(0.5); HpBar.mark(big, 12500.0); var n3 := HpBar.number_text(); big.visible = false; var n4 := HpBar.number_text(); big.queue_free()
	check("over the bar of whoever you last hurt, what is left of its health shows as a number (left / all, with thousands marked) for 3 seconds; nobody else's hit moves it, and a bar out of sight shows none",
		n1 == "%d / %d" % [roundi(e.max_hp) - 37, roundi(e.max_hp)] and lab_ok and n2 == "" and lab_gone and n3 == "6,250 / 12,500" and n4 == "", [n1, n2, n3, n4, lab_ok])
	# a blast of yours: the number over the one nearest it
	e.hp = e.max_hp; e2b.hp = e2b.max_hp; var spot := pl.pos + Vector3(0, 0, -6.0); spot.y = Phys.ground_at(spot.x, 2.0, spot.z, 0.4)
	e.pos = spot + Vector3(0.6, 0, 0); e2b.pos = spot + Vector3(-3.0, 0, 0); HpBar.clear()
	en.yours = true; en.splash(spot + Vector3(0.3, 1.0, 0), 6.0, 10.0); en.yours = false
	check("a grenade or rocket of yours that hurts several: the number shows over the one nearest the blast", HpBar._focus == e.bar and e2b.hp < e2b.max_hp and e.hp < e.max_hp, [e.hp, e2b.hp])
	# a real shot of yours, through the gun: the one it hits shows its number
	e.hp = e.max_hp; e.pos = spot; e.g.position = spot; e2b.pos = spot + Vector3(30.0, 0, 0); e2b.g.position = e2b.pos; HpBar.clear()
	g.reset(Weapons.ORDER.duplicate()); pl.reset(spot.x, spot.z + 5.0, 0.0); pl.pitch = -atan2(1.62 - 1.3, 5.0); pl.update(0.0, cam, 0.0)
	g.cur = "pistol"; g.cooldown = 0.0; g.trigger = true; g.trigger_edge = true
	for i in 3: g.update(1.0 / 30.0); pl.update(1.0 / 30.0, cam, 0.0)
	g.trigger = false
	check("a shot of yours through the gun that hits: the number shows over whom it hit", HpBar._focus == e.bar and e.hp < e.max_hp and not en.yours, [e.hp, e.max_hp])
	# every kind's bar: the new bar, in its own colour
	var kinds := {}
	Store.settings.toyMode = "sweep"; Store.settings.realmMode = "solo"; Store.settings.altarMode = "solo"
	for st: int in [1, 2, 7, 4, 9, 10, 16]:
		gm.begin(st); var q = null
		for o in en.list:
			if o.alive and not o.boss: q = o; break
		kinds[st] = [q.type, (q.bar as Object).get_class() if q.bar != null else "none", q.bar is HpBar and q.bar.get_parent() != null, q.bar.color.to_html(false) if q.bar is HpBar else "", q.bar.base if q.bar is HpBar else 0.0]
	var want := {1: "ff5260", 2: "9be88f", 7: "f2a33a", 4: "8ec8ff", 9: "ff5260", 10: "ff5260", 16: "ff5260"}
	var kinds_ok := true
	for st: int in want: kinds_ok = kinds_ok and bool(kinds[st][2]) and str(kinds[st][3]) == want[st]
	gm.begin(1); var boss = null
	for o in en.list:
		if o.boss: boss = o
	check("every stage's enemies wear the new bar, each kind in its own colour: people, toys, elves and demons red, zombies green, the lab's animals amber (and a little bigger), the ship's robots pale blue; a boss's half as big again",
		kinds_ok and is_equal_approx(float(kinds[7][4]), 1.2) and boss != null and is_equal_approx(boss.bar.base, 1.6), kinds)
	# a zombie on the ground: its bar amber, counting down to when it gets up (nothing pale: a countdown is no wound), then green again
	gm.begin(2); var z = null
	for o in en.list:
		if o.alive and o.type == "zombie" and not o.boss: z = o; break
	z.hp = z.max_hp * 0.5; z.bar.set_frac(0.5); z.bar.visible = true; HpBar.mark(z.bar, z.max_hp); en._down(z, null); var zc0: Color = z.bar.color; var zf0 := [z.bar.frac, z.bar.ghost]; var z_num := HpBar.number_text()
	en._update_downed(z, 1.0); var zf1 := [z.bar.frac, z.bar.ghost]; en._update_downed(z, Enemies.REVIVE); var zc2: Color = z.bar.color
	check("a zombie knocked down: its bar turns amber and counts down to when it gets back up, with nothing pale and no number (it is no health); up again, it is green and full and hidden",
		z_num == "" and zc0 == Enemies.BAR_AMBER and is_equal_approx(zf0[0], 1.0) and is_equal_approx(zf0[1], 1.0) and is_equal_approx(zf1[0], 1.0 - 1.0 / Enemies.REVIVE) and is_equal_approx(zf1[1], zf1[0])
		and zc2 == Enemies.BAR_GREEN and not z.bar.visible and is_equal_approx(z.bar.frac, 1.0), [zf0, zf1])
	# the team fights: ours blue, theirs red; a fighter's shield the thin bar over it; your hit there shows the number too
	Store.settings.toyMode = "rush"; gm.begin(9); var tm: ToyMatch = gm.tm
	var toys_ok: bool = tm != null and tm.allies.size() > 0 and tm.allies.all(func(a): return a.bar is HpBar and a.bar.color == HpBar.OURS) and en.list.all(func(o): return o.bar is HpBar and o.bar.color == Enemies.BAR_RED)
	Store.settings.realmMode = "sanctum"; gm.begin(10); var rm: Realm = gm.rm; rm.mode.set_phase("fight")
	var fb := rm.all.filter(func(f): return f.body.has("bar"))
	var realm_ok := fb.size() >= 9 and fb.all(func(f): return f.body.bar is HpBar and f.body.bar.with_extra and f.body.bar.color == (HpBar.OURS if f.team == rm.me.team else Enemies.BAR_RED))
	var ally = null; var foe = null
	for f in rm.all:
		if f == rm.me or not f.body.has("bar"): continue
		if f.team == rm.me.team and ally == null: ally = f
		elif f.team != rm.me.team and foe == null: foe = f
	ally.hp = ally.max_hp * 0.5; ally.shield = 50.0; rm.look._place(ally, 0.016); var ally_bar: HpBar = ally.body.bar
	foe.inv = 0.0; HpBar.clear(); rm.hurt(foe, 5.0, "physical", rm.me, {"fixed": true}); var foe_marked: bool = HpBar._focus == foe.body.bar
	check("stage 5's and stage 6's team fights: our side's bars blue, theirs red (stage 6's with the thin white bar of a shield over it: 50 of 125 shows 40 %); a hit of yours on one of theirs shows its number",
		toys_ok and realm_ok and ally_bar.visible and is_equal_approx(ally_bar.frac, 0.5) and is_equal_approx(ally_bar.extra_frac, 0.4) and foe_marked, [toys_ok, fb.size(), realm_ok, ally_bar.frac, ally_bar.extra_frac, foe_marked])
	Store.settings = set0; HpBar.screen_k = k0; cam.global_transform = cam0; cam.fov = fov0; gm.begin(1)

# ---------------- 상세 옵션 (1.31.0): the number over whoever you hit, over everyone's, the boss-class' only, or nobody's ----------------
func _hp_numbers(gm: Game, en: Enemies, pl: Player, cam: Camera3D) -> void:
	var set0: Dictionary = (Store.settings as Dictionary).duplicate(true); var cam0 := cam.global_transform
	check("상세 옵션: the number over whoever you hit is on for everyone, as it always was, until you choose otherwise (a computer and a phone alike)",
		Store.settings0(false).hpNum == "all" and Store.settings0(true).hpNum == "all")
	# who is boss-class: a stage's boss, the 4-2 queen (its middle boss), 6-A's bosses and its elite; nobody else
	gm.begin(1); pl.invuln = 1e9
	var hn_boss = null; var hn_one = null
	for hn_e in en.list:
		if hn_e.boss and hn_boss == null: hn_boss = hn_e
		elif not hn_e.boss and hn_one == null: hn_one = hn_e
	var hn_s1: bool = hn_boss != null and hn_one != null and en.list.all(func(hn_a): return hn_a.bar.boss == hn_a.boss)
	gm.begin(14); var hn_q = gm.mid
	var hn_s42: bool = hn_q != null and hn_q.bar.boss and en.list.filter(func(hn_b): return hn_b.bar.boss).size() == 1
	gm.begin(13); var hn_md: ModeRaid = gm.rm.mode; var hn_fk := {}
	for hn_f: Realm.Fighter in hn_md.demons():
		var hn_k: String = Fiends.kind_of(hn_f); var hn_big: bool = bool(Fiends.KINDS[hn_k].get("boss", false)) or bool(Fiends.KINDS[hn_k].get("elite", false))
		if hn_f.body.has("bar") and (hn_f.body.bar as HpBar).boss != hn_big: hn_fk[hn_k] = true
	var hn_has_big: bool = hn_md.demons().any(func(hn_g): return hn_g.body.has("bar") and (hn_g.body.bar as HpBar).boss)
	check("boss-class are a stage's boss (stage 1's here), the 4-2 queen bee (its middle boss; not her escort) and 6-A's bosses and its elite (용암 거수); nobody else",
		hn_s1 and hn_s42 and hn_fk.is_empty() and hn_has_big, [hn_s1, hn_s42, hn_fk.keys(), hn_has_big])
	# the number itself, by the setting: on (everyone's), boss-class only, off
	gm.begin(1); pl.invuln = 1e9
	hn_boss = null; hn_one = null
	for hn_e2 in en.list:
		if hn_e2.boss and hn_boss == null: hn_boss = hn_e2
		elif not hn_e2.boss and hn_one == null: hn_one = hn_e2
	var hn_hit := func(hn_t, hn_fresh := true) -> String:   # a shot of yours at it, its bar in view; then what the number reads and whether it is drawn
		if hn_fresh: HpBar.clear()
		en.yours = true; en.damage(hn_t, 10.0, hn_t.pos + Vector3(0, 1.0, 0), Vector3(0, 0, -1), false); en.yours = false
		hn_t.bar.visible = true; hn_t.bar.position = hn_t.pos + Vector3(0, hn_t.H + 0.4, 0); hn_t.bar.set_frac(hn_t.hp / hn_t.max_hp)
		cam.global_position = hn_t.pos + Vector3(0, 1.6, 6.0); cam.look_at(hn_t.pos + Vector3(0, 1.5, 0), Vector3.UP)
		HpBar.face_all(get_tree(), cam, 0.016)
		var hn_txt := HpBar.number_text(); var hn_drawn: bool = HpBar._num != null and is_instance_valid(HpBar._num) and HpBar._num.visible
		return hn_txt if hn_drawn else ("" if hn_txt == "" else "(not drawn) " + hn_txt)
	var hn_want := func(hn_t2) -> String: return "%s / %s" % [Store.won(ceili(hn_t2.hp - 0.001)).trim_suffix("원"), Store.won(roundi(hn_t2.max_hp)).trim_suffix("원")]
	Store.settings.hpNum = "all"; var hn_a1: String = hn_hit.call(hn_one); var hn_a1w: String = hn_want.call(hn_one); var hn_a2: String = hn_hit.call(hn_boss); var hn_a2w: String = hn_want.call(hn_boss)
	Store.settings.hpNum = "boss"; var hn_b1: String = hn_hit.call(hn_one); var hn_b2: String = hn_hit.call(hn_boss); var hn_b2w: String = hn_want.call(hn_boss)
	hn_hit.call(hn_one, false); var hn_b3 := HpBar.number_text(); var hn_kept: bool = HpBar._focus == hn_boss.bar and hn_b3 == hn_b2w   # (a hit on the escort after: the boss's number stays up)
	Store.settings.hpNum = "off"; var hn_c1: String = hn_hit.call(hn_one); var hn_c2: String = hn_hit.call(hn_boss)
	en.update(1.0 / 30.0, 0.0); var hn_bar_on: bool = hn_one.hp < hn_one.max_hp and hn_one.bar.visible == hn_one.g.visible and hn_one.bar.frac < 1.0   # (its bar as ever: shown while it is hurt and in sight)
	Store.settings.hpNum = "boss"; HpBar.mark(hn_boss.bar, hn_boss.max_hp); HpBar.face_all(get_tree(), cam, 0.016); var hn_back: bool = HpBar._num.visible   # (chosen again in the middle of a fight: it shows again)
	check("켜기 shows the number over everyone you hit, 보스급만 over the boss-class only (a hit on the others after leaves the boss's number up), 끄기 over nobody; the bars themselves show all the same",
		hn_a1 == hn_a1w and hn_a2 == hn_a2w and hn_b1 == "" and hn_b2 == hn_b2w and hn_kept and hn_c1 == "" and hn_c2 == "" and hn_bar_on and hn_back, [hn_a1, hn_a2, hn_b1, hn_b2, hn_b3, hn_c1, hn_c2, hn_bar_on, hn_back])
	# the settings' own section, in the menu's settings and the pause alike: 상세 옵션, 체력 숫자 with its three choices
	var fb: Font = load("res://fonts/ibmplexsanskr_IBMPlexSansKR-Regular.ttf")
	var hu := Ui.new(); hu.f_title = load("res://fonts/blackhansans_BlackHanSans-Regular.ttf"); hu.f_body = fb; hu.f_bold = load("res://fonts/ibmplexsanskr_IBMPlexSansKR-SemiBold.ttf")
	hu.f_mono = load("res://fonts/ibmplexmono_IBMPlexMono-SemiBold.ttf"); hu.on_settings = func() -> void: pass; add_child(hu)
	var hv := VBoxContainer.new(); hu.add_child(hv); Store.settings.hpNum = "boss"; hu._settings_rows(hv, false)
	var hn_ob: OptionButton = null; var hn_head := -1; var hn_row := -1
	for i in hv.get_child_count():
		var hc := hv.get_child(i)
		if hc is Label and (hc as Label).text == "상세 옵션": hn_head = i
		for o in hc.find_children("*", "OptionButton", true, false):
			if o.has_meta("hp_num"): hn_ob = o; hn_row = i
	var hn_items: Array = [] if hn_ob == null else range(hn_ob.item_count).map(func(j): return hn_ob.get_item_text(j))
	var hn_sel: int = -1 if hn_ob == null else hn_ob.selected
	if hn_ob != null: hn_ob.item_selected.emit(2)
	var hn_off: String = str(Store.settings.hpNum)
	check("the settings end in 상세 옵션: 체력 숫자 with 켜기, 보스급만 and 끄기, showing what is chosen; a choice there is kept",
		hn_head >= 0 and hn_row == hn_head + 1 and hn_items == ["켜기", "보스급만", "끄기"] and hn_sel == 1 and hn_off == "off", [hn_head, hn_row, hn_items, hn_sel, hn_off])
	hu.queue_free(); HpBar.clear(); Store.settings = set0; cam.global_transform = cam0; gm.begin(1)

# ---------------- the aim's own mark once aimed, one colour for every gun; the drop-downs' lists in the game's font (1.27.0) ----------------
func _ads_and_lists(gm: Game, pl: Player, g: Guns, cam: Camera3D) -> void:
	var set0: Dictionary = (Store.settings as Dictionary).duplicate(true)
	var fb: Font = load("res://fonts/ibmplexsanskr_IBMPlexSansKR-Regular.ttf")
	var cu := Ui.new(); cu.f_title = load("res://fonts/blackhansans_BlackHanSans-Regular.ttf"); cu.f_body = fb; cu.f_bold = load("res://fonts/ibmplexsanskr_IBMPlexSansKR-SemiBold.ttf")
	cu.f_mono = load("res://fonts/ibmplexmono_IBMPlexMono-SemiBold.ttf"); cu.on_settings = func() -> void: pass
	add_child(cu); cu._build_custom(); cu._build_loadout(); cu.cu_gun = "rifle"; Store.settings.adsColor = Ui.ADS_COL[0][0]; cu.render_custom(); cu.render_loadout()
	var ob: OptionButton = cu.cu_body.find_child("AdsColor", true, false); var sw: ColorRect = cu.cu_body.find_child("AdsSwatch", true, false)
	var first_ok: bool = ob != null and sw != null and ob.item_count == Ui.ADS_COL.size() and ob.selected == 0 and sw.color == Color("ff4b3a")
	# the drop-downs' lists: the gun, its parts, its paint, the aim's colour, and the loadout's seven
	var obs: Array = cu.cu_body.find_children("*", "OptionButton", true, false) + (cu.screens.loadout as Control).find_children("*", "OptionButton", true, false)
	var pops_ok := obs.all(func(o): return (o as OptionButton).get_popup().get_theme_font("font") == fb and (o as OptionButton).get_popup().get_theme_font_size("font_size") == 15)
	check("the drop-downs' lists (the gun, its parts and paint, the aim's colour, the loadout's guns) are in the game's own font, which has the Korean in them (on the web they came out as boxes: a list is a window of its own and took no font from its button)",
		pops_ok and obs.size() >= 12 and fb.has_char("총".unicode_at(0)) and fb.has_char("탄".unicode_at(0)), [obs.size(), pops_ok])
	ob.item_selected.emit(1); var green_saved := str(Store.settings.adsColor) == Ui.ADS_COL[1][0]
	cu.cu_gun = "sniper"; cu.render_custom(); var ob2: OptionButton = cu.cu_body.find_child("AdsColor", true, false); var sw2: ColorRect = cu.cu_body.find_child("AdsSwatch", true, false)
	var all_guns: bool = ob2 != null and ob2.selected == 1 and sw2.color == Color(Ui.ADS_COL[1][0])   # (the sniper's page shows the same choice: one colour for them all)
	# drawn on the screen: the dot when aimed, the scope's fine cross
	var M := HudMain.new(); M.game = gm; M.player = pl; M.guns = g; M.cam = cam; var H := Hud.new(); H.m = M
	gm.begin(1); g.reset(Weapons.ORDER.duplicate()); pl.sprint_blend = 0.0
	g.cur = "rifle"; g.ads = 1.0; var r1 := DrawRec.new(); H._scope_and_cross(r1, r1.size, r1.size / 2.0, g.w(), g, pl)
	g.cur = "sniper"; g.ads = 1.0; var sc2 := g.scoped(); var r2 := DrawRec.new(); H._scope_and_cross(r2, r2.size, r2.size / 2.0, g.w(), g, pl)
	Store.settings.adsColor = Ui.ADS_COL[0][0]; g.cur = "rifle"; var r3 := DrawRec.new(); H._scope_and_cross(r3, r3.size, r3.size / 2.0, g.w(), g, pl)
	var green := Color(Ui.ADS_COL[1][0])
	var dot1: Array = r1.circles.filter(func(q): return is_equal_approx(float(q[1]), 3.0)); var halo1: Array = r1.circles.filter(func(q): return is_equal_approx(float(q[1]), 6.0))
	var dot3: Array = r3.circles.filter(func(q): return is_equal_approx(float(q[1]), 3.0))
	check("aimed down the sights, the aim's own mark takes the colour chosen in 총기 커스텀, one for every gun: the dot in the middle (and its glow), through the sniper's scope its fine cross; red as it always was until another is chosen",
		first_ok and green_saved and all_guns and dot1.size() == 1 and (dot1[0][2] as Color).is_equal_approx(green) and halo1.size() == 1 and (halo1[0][2] as Color).is_equal_approx(Color(green, 0.35))
		and sc2 and r2.line_cols.size() == 2 and r2.line_cols.all(func(c): return (c as Color).is_equal_approx(Color(green, 0.9))) and dot3.size() == 1 and (dot3[0][2] as Color).is_equal_approx(Color("ff4b3a"))
		and str(Store.settings0(false).adsColor) == "ff4b3a" and Ui.ADS_COL[0][0] == "ff4b3a" and Ui.ADS_COL.size() >= 6, [first_ok, green_saved, all_guns, dot1, r2.line_cols, dot3])
	g.ads = 0.0; Store.settings = set0; cu.queue_free()

func _lmg_sound() -> void:
	var takes: Array = ["shot_lmg", "shot_lmg__1", "shot_lmg__2", "shot_lmg__3"].map(func(n): return _pitch_of("res://sounds/%s.wav" % n))
	var rifle := _pitch_of("res://sounds/shot_rifle.wav")
	check("the machine gun's shot is lower, duller and quieter than before (the owner's wish): four takes, each sitting far below the rifle's (no bright crack, no clack of the belt), lower at its peak and short",
		takes.size() == 4 and takes.all(func(t: Vector3) -> bool: return t.x < 600.0 and t.y < rifle.y * 0.7 and t.z < 0.35) and rifle.x > 1500.0, [takes, rifle])

# ---------------- stage 5's own screen: the toy room's things on the glass (scripts/toyhud.gd, scripts/toykit.gd) ----------------
func _toy_screen(gm: Game, en: Enemies, pl: Player, g: Guns, pr: Proj, w: World, cam: Camera3D, lt) -> void:
	var save0: Dictionary = (Store.save as Dictionary).duplicate(true); var set0: Dictionary = (Store.settings as Dictionary).duplicate(true); var feed0: Callable = gm.feed
	var M := HudMain.new(); M.game = gm; M.player = pl; M.guns = g; M.enemies = en; M.world = w; M.loot = lt; M.proj = pr; M.cam = cam
	M.f_title = load("res://fonts/blackhansans_BlackHanSans-Regular.ttf"); M.f_body = load("res://fonts/ibmplexsanskr_IBMPlexSansKR-Regular.ttf")
	M.f_bold = load("res://fonts/ibmplexsanskr_IBMPlexSansKR-SemiBold.ttf"); M.f_mono = load("res://fonts/ibmplexmono_IBMPlexMono-SemiBold.ttf")
	var H := Hud.new(); H.m = M; var T: ToyHud = H.toy; T.m = M; var hand := ToyKit.hand(); var mn = load("res://scripts/main.gd")
	# ---- only the toy room's ----
	Store.settings.toyMode = "sweep"; Store.save.items = Store.save0().items; gm.begin(1); pl.reset(0, 6, 0.0); H.reset(); H.update(0.016); var r1 := DrawRec.new(); H.draw(r1)
	gm.begin(9); pl.chute = false; H.reset(); H.update(0.016); var r9 := DrawRec.new(); H.draw(r9)
	check("the toy room's screen is its own: stage 1's is drawn as it was (its box, 체력, the bag in the game's fonts, no piece of the toy kit), stage 5's all in the hand, with the battery, the tray, the paper map",
		r1.has("체력") and r1.has("스테이지") and r1.has("가방") and r1.boxes.is_empty() and r1.xforms == 0 and r1.textures == 0 and not r1.texts.any(func(q): return q[1] == hand)
		and r9.has("체력") and r9.has("AA") and r9.has("다트 권총") and not r9.has("스테이지") and r9.tex_of(ToyHud.plan_tex()) == 1 and r9.tex_of(ToyKit.kraft_tex()) == 1 and r9.texts.all(func(q): return q[1] == hand),
		[r1.boxes.size(), r1.xforms, r1.textures, r9.textures, r9.texts.filter(func(q): return q[1] != hand).map(func(q): return q[0])])
	# what it costs to draw: rectangles off one sheet and words, nothing the renderer has to send off one by one
	var sh := ToyKit.sheet_image(); var dsc: Rect2 = ToyKit.SPR.disc; var stp: Rect2 = ToyKit.SPR.star
	var sheet_ok := sh.get_size() == ToyKit.SHEET and sh.has_mipmaps() and sh.get_pixel(int(dsc.position.x) + 32, int(dsc.position.y) + 32).a == 1.0 and sh.get_pixel(int(dsc.position.x) + 1, int(dsc.position.y) + 1).a == 0.0 \
		and sh.get_pixel(int(stp.position.x) + 32, int(stp.position.y) + 30).a == 1.0 and sh.get_pixel(7, 7) == Color.WHITE and sh.get_pixel(100, 100).a == 0.0 and ToyKit.sheet() == ToyKit.sheet()
	var rb_cost := DrawRec.new(); T.battery(rb_cost, rb_cost.size, false, []); var rt_cost := DrawRec.new(); T.tray(rt_cost, rt_cost.size, false)
	check("the toy screen is put down as rectangles off one small sheet of white shapes (a disc, a ring, a star, round corners...) and words: in the sweep no polygon, circle, arc, line or stretching box at all, and each piece's words after its shapes (a piece of it: one change from shapes to words)",
		sheet_ok and r9.polys == 0 and r9.circles.is_empty() and r9.arcs == 0 and r9.lines == 0 and r9.rects.is_empty() and r9.boxes.is_empty() and r9.spr_of("disc") > 20 and r9.spr_of("px") > 40
		and rb_cost.switches() == 1 and rt_cost.switches() == 1 and rb_cost.order.begins_with("b") and rb_cost.order.ends_with("t"), [sheet_ok, r9.polys, r9.circles.size(), r9.arcs, r9.lines, r9.rects.size(), rb_cost.switches(), rt_cost.switches()])
	# ---- health: the charge strip on an AA battery ----
	var cell := Color("5fe07a")
	pl.hp = Player.MAX_HP; H.ghost = 1.0; var rb := DrawRec.new(); T.battery(rb, rb.size, false, [])
	pl.hp = Player.MAX_HP * 0.55; H.ghost = 0.55; var rb2 := DrawRec.new(); T.battery(rb2, rb2.size, false, [])
	pl.hp = Player.MAX_HP * 0.18; H.ghost = 0.18; T.t = 0.0; var rb3 := DrawRec.new(); T.battery(rb3, rb3.size, false, [])
	check("health is the charge strip on an AA battery: ten green cells full, six at 55 %; from 20 % down the cells left are red (blinking) and the LOW BATTERY sticker is on it",
		rb.spr_of("px", cell) == 10 and rb2.spr_of("px", cell) == 6 and ToyHud.cells_lit(100.0) == 10 and ToyHud.cells_lit(20.0) == 2 and ToyHud.cells_lit(0.4) == 1 and ToyHud.cells_lit(0.0) == 0
		and not rb.has("LOW BATTERY") and not rb2.has("방전 경고") and rb3.has("LOW BATTERY") and rb3.has("방전 경고") and rb3.spr_of("px", ToyKit.RED) == 2 and rb3.spr_of("px", cell) == 0 and rb3.has(str(ceili(pl.hp))),
		[rb.spr_of("px", cell), rb2.spr_of("px", cell), rb3.spr_of("px", ToyKit.RED)])
	Store.save.items.vest = 6; Store.save.items.jet = 1; Store.save.items.helmet = 1; pl.hp = Player.MAX_HP; H.ghost = 1.0
	var ri := DrawRec.new(); T.battery(ri, ri.size, false, H._items(false)); var gone_blocks := ri.spr_of("px", Color(0, 0, 0, 0.22))
	check("above it what you carry: the vest as spare building blocks (six left of ten), the jetpack as a wind-up dial with how to start it, the helmet a sticker",
		gone_blocks == 4 and ri.has("조끼") and ri.has("헬멧") and ri.has("Space 두 번") and ri.spr_of("bar") >= 10, [gone_blocks, ri.spr_of("bar"), ri.texts.map(func(q): return q[0])])
	Store.save.items = Store.save0().items
	# ---- the gun's card: the toy's name and the numbers, no pictures of the rounds ----
	var gc_caps := true
	for id: String in Toys.ORDER: gc_caps = gc_caps and ToyKit.ROUND.has(id) and ToyHud.CROSS.has(id)
	gm.begin(9); pl.chute = false; H.reset(); g.cur = "rifle"; g.pending = null; g.reload_t = 0.0; g.st().mag = 30; g.st().reserve = 480; T.update(0.016); var gc_k0 := T.tray_kick
	g.st().mag = 29; T.update(0.016); var gc_k1 := T.tray_kick
	var gc_d := DrawRec.new(); T.tray(gc_d, gc_d.size, false); var gc_t := DrawRec.new(); T.tray(gc_t, Vector2(914, 411), true); var gc_o := DrawRec.new(); T.over(gc_o, gc_o.size, false)
	var gc_name_d: Array = gc_d.texts.filter(func(q): return q[0] == "너프 블래스터"); var gc_name_t: Array = gc_t.texts.filter(func(q): return q[0] == "너프 블래스터")
	g.st().mag = 5; T.update(0.016); var gc_t5 := DrawRec.new(); T.tray(gc_t5, Vector2(914, 411), true)   # (fewer rounds in it: nothing less is drawn, only another number)
	g.cur = "sniper"; T.update(0.016); var gc_s := DrawRec.new(); T.tray(gc_s, Vector2(914, 411), true); var gc_two: Array = gc_s.texts.map(func(q): return q[0])
	g.cur = "rifle"; g.st().mag = 30; T.update(0.016)
	check("the gun's card: the toy's name 1.6 times as large as it was (24 for 15, a phone's 18 for 11; a long name on gc_two lines there), what is in the gun and what you carry as numbers, and no pictures of the rounds (nothing drawn for each, nothing flying off at a shot); a shot jolts the card; each toy keeps its round for its capsule and its own crosshair",
		gc_caps and ToyKit.ROUND.size() == 9 and gc_k0 == 0.0 and gc_k1 > 0.8 and gc_name_d.size() == 1 and int(gc_name_d[0][2]) == ToyHud.NAME_FS and ToyHud.NAME_FS == 24 and ToyHud.NAME_FS_TOUCH == 18
		and gc_name_t.size() == 1 and int(gc_name_t[0][2]) == 18 and gc_d.has("29") and gc_d.has("/ 480") and gc_t.has("29") and gc_t.has("/ 480") and gc_t5.has("5") and gc_t5.blits.size() == gc_t.blits.size()
		and gc_o.blits.is_empty() and gc_o.texts.is_empty() and gc_two.has("레이저") and gc_two.has("포인터 라이플"), [gc_caps, gc_k0, gc_k1, gc_name_d, gc_name_t, gc_t.blits.size(), gc_t5.blits.size(), gc_o.blits.size(), gc_two])
	# ---- the clock and the boards ----
	var tops := {}
	for k: String in ["rush", "escort", "freeze"]: Store.settings.toyMode = k; gm.begin(9); tops[k] = ToyHud.top_model(gm.tm.mode.hud_cells())
	Store.settings.toyMode = "escort"; gm.begin(9); gm.tm.mode.overtime = true; var ot: Dictionary = ToyHud.top_model(gm.tm.mode.hud_cells())
	var sw: Dictionary = ToyHud.top_model([["스테이지", "5", Color.WHITE], ["처치", "12 / 100", ToyKit.INK], ["가방", "0원", ToyKit.INK]])
	check("the box at the top is sorted into the toy screen's pieces: the clock, our flip board and theirs, small tags, the bag (the sweep's kills take our board; the escort's overtime is on the clock's tag)",
		tops.rush.time == null and tops.rush.us.label == "아군 로봇" and str(tops.rush.us.tail).begins_with("/") and tops.rush.them.label == "상대 로봇" and tops.rush.tags.is_empty() and str(tops.rush.money).ends_with("원")
		and tops.escort.us.tail == "%" and tops.escort.them == null and tops.escort.tags[0][0] == "체크포인트" and tops.freeze.us.label == "아군" and tops.freeze.them.label == "상대" and tops.freeze.tags[0][0] == "목표"
		and ot.time.text == "연장전" and sw.time == null and int(sw.us.n) == 12 and sw.us.tail == "/100" and sw.us.col == ToyKit.YELLOW and sw.them == null, [tops.rush, tops.escort, sw])
	Store.settings.toyMode = "freeze"; gm.begin(9); H.reset(); Snd.keep_log = true; Snd.played.clear()
	gm.tm.mode.time_left = 200.0; T.update(0.016); var full := T.dial_full; gm.tm.mode.time_left = 31.0; T.update(0.016); var r31 := T.ringing
	gm.tm.mode.time_left = 30.0; T.update(0.016); var r30 := T.ringing; gm.tm.mode.time_left = 12.0; T.update(0.016); T.update(0.016)
	var rings := Snd.played.filter(func(n): return n == "toy_alarm").size(); gm.ended = true; T.update(0.016); var r_end := T.ringing; gm.ended = false
	Store.settings.toyMode = "sweep"; gm.begin(9); H.reset(); T.update(0.016); var r_sweep := T.ringing; var no_clock := T.time_left()
	Store.settings.toyMode = "rush"; gm.begin(9); H.reset(); Snd.played.clear(); gm.tm.mode.time_left = 12.0; T.update(0.016); T.update(0.016)
	var rz_ring := T.ringing; var rz_clock := T.time_left(); var rz_bell := Snd.played.filter(func(n): return n == "toy_alarm").size(); Snd.keep_log = false
	check("the alarm clock: its dial's full turn is the longest time it has shown; it rings through the last 30 seconds (the bell once), not after the end, never in the sweep or the battery rush (which have no time to run down)",
		is_equal_approx(full, 200.0) and not r31 and r30 and rings == 1 and not r_end and not r_sweep and no_clock == -1.0 and not rz_ring and rz_clock == -1.0 and rz_bell == 0
		and ResourceLoader.exists("res://sounds/toy_alarm.wav") and ResourceLoader.exists("res://sounds/toy_rip.wav"),
		[full, r31, r30, rings, r_end, r_sweep, no_clock, rz_ring, rz_clock, rz_bell])
	var rz_g0: Array = gm.tm.mode.hud_gauges(); var rz_t0 := DrawRec.new(); T.top(rz_t0, rz_t0.size, false)
	gm.tm.mode.hurt("them", "fort", 5000.0, Vector3(0, 3, -44)); var rz_g1: Array = gm.tm.mode.hud_gauges()
	gm.tm.clock += 1.0; var rz_g2: Array = gm.tm.mode.hud_gauges(); var rz_free: Array = []
	for rz_k: String in ["escort", "freeze", "sweep"]: Store.settings.toyMode = rz_k; gm.begin(9); rz_free.push_back(gm.tm.mode.hud_gauges().size() if gm.tm != null else 0)
	check("the battery rush's health gauges: under each board its robot and its fortress, full at the start; a blow on their fortress takes it down to what is left (and the bar blinks for a moment); no other mode has them",
		rz_g0.size() == 4 and rz_g0.map(func(q): return str(q[0]) + str(q[1])) == ["us로봇", "us요새", "them로봇", "them요새"] and rz_g0.all(func(q): return float(q[2]) == 1.0 and not q[3])
		and rz_t0.has("로봇") and rz_t0.has("요새") and is_equal_approx(float(rz_g1[3][2]), 0.75) and rz_g1[3][3] and float(rz_g1[1][2]) == 1.0 and not rz_g1[1][3] and not rz_g2[3][3]
		and rz_free == [0, 0, 0], [rz_g0, rz_g1, rz_g2, rz_free])
	Store.settings.toyMode = "freeze"; gm.begin(9); pl.chute = false; H.reset(); T.update(0.016); var rf := DrawRec.new(); T.top(rf, rf.size, false)
	var b0: Dictionary = (T.boards.us as Dictionary).duplicate(); gm.tm.score.us = 3; var rf2 := DrawRec.new(); T.top(rf2, rf2.size, false); var b1: Dictionary = (T.boards.us as Dictionary).duplicate()
	T.update(0.16); var mid := float(T.boards.us.f); var rf3 := DrawRec.new(); T.top(rf3, rf3.size, false); T.update(0.2); var b2: Dictionary = T.boards.us
	check("the scores are on flip boards: a new number turns the cards over (the old one until half way, then the new) in a third of a second",
		int(b0.n) == 0 and float(b0.f) == 1.0 and int(b1.n) == 3 and int(b1.old) == 0 and float(b1.f) == 0.0 and mid > 0.5 and mid < 0.6 and float(b2.f) == 1.0 and rf.has("0") and not rf2.has("3") and rf3.has("3"), [b0, b1, mid, b2])
	# ---- the kill lines ----
	var lines: Array = []; gm.feed = func(tx: String, _p := 0, _r := false) -> void: lines.push_back(tx)
	Store.settings.toyMode = "rush"; gm.begin(9); var e9: Enemies.Foe = en.list[0]; var nm9 := str(e9.T.name); gm.tm.on_kill(e9, false)
	var e10: Enemies.Foe = en.list[1]; e10.k["by_ally"] = true; gm.tm.on_kill(e10, false); gm.tm.on_kill(en.list[2], true); gm.tm.ally_down(gm.tm.allies[0], "them")
	var parts: Array = lines.map(func(tx): return ToyHud.kill_parts(tx)); gm.feed = feed0
	check("the kill lines are told apart for the tape: who, whom and whether it was the head (your kill, one of ours', a head shot, one of ours down); any other line is left as it is",
		parts.size() == 4 and parts[0] == ["나", nm9, false] and parts[1][0] == "아군" and parts[2][2] == true and parts[3] == ["상대", "아군 병정", false] and ToyHud.kill_parts("건전지를 떨어뜨렸습니다").is_empty(), [lines, parts])
	H.reset(); H.say_feed("플라스틱 군인 · 머리 명중", 3000, true); H.say_feed("건전지를 떨어뜨렸습니다"); var rfd := DrawRec.new(); T.feed(rfd, rfd.size, false)
	check("they go on strips of masking tape: the killer, a picture of the toy that did it, the one who fell, a star for the head and the pay on a sticker; any other line as it is",
		rfd.has("나") and rfd.has("플라스틱 군인") and rfd.has("+" + Store.won(3000)) and rfd.has("건전지를 떨어뜨렸습니다") and not rfd.has("플라스틱 군인 · 머리 명중") and rfd.spr_of("zig") == 8 and rfd.spr_of("star") == 1
		and rfd.switches() == 1, [rfd.texts.map(func(q): return q[0]), rfd.spr_of("zig"), rfd.spr_of("star"), rfd.switches()])
	# ---- the little map ----
	var img := ToyHud.plan_image(); var half := ToyRoom.HALF + 2.0
	var at := func(x: float, z: float) -> Color:   # (the colour about a place: the crayon's strokes let the paper through)
		var sum := Color(0, 0, 0, 0); var px := int((x + half) * ToyHud.PLAN_PX / (2.0 * half)); var pz := int((z + half) * ToyHud.PLAN_PX / (2.0 * half))
		for dy in 9:
			for dx in 9: sum += img.get_pixel(px - 4 + dx, pz - 4 + dy)
		return sum / 81.0
	var bed: Color = at.call(30.0, 0.0); var desk: Color = at.call(-42.0, -4.0); var bare: Color = at.call(0.0, 20.0)
	Store.settings.toyMode = "rush"; gm.begin(9); pl.chute = false; H.reset(); T.update(0.016); var rm := DrawRec.new(); T.minimap(rm, rm.size, false)
	var reds := rm.spr_of("disc", ToyKit.RED) + rm.spr_of("disc", Color(ToyKit.RED, 0.45)); var blues := rm.spr_of("disc", ToyKit.US)
	check("the little map is the room in crayon on squared paper (the bed blue, the desk brown), made once; the toys are pushpins on it, theirs red and ours blue, with the mode's own marks",
		img.get_width() == ToyHud.PLAN_PX and bed.b > bed.r + 0.15 and desk.r > desk.b + 0.15 and bare.r > 0.9 and bare.b > 0.85 and bare.r - bare.b < 0.1 and ToyHud.plan_tex() == ToyHud.plan_tex()
		and reds == en.list.filter(func(e): return e.alive).size() and reds > 0 and blues == gm.tm.allies.size() and blues > 0 and rm.tex_of(ToyHud.plan_tex()) == 1 and rm.arcs >= 2, [bed, desk, bare, reds, blues, rm.arcs])
	# ---- a phone: nothing of it under a finger's controls, and the paper map is the map button ----
	var clash: Array = []; var none := [0.0, 0.0, 0.0, 0.0]
	for sz: Vector2 in [Vector2(914, 411), Vector2(800, 360), Vector2(740, 340), Vector2(1024, 600)]:
		var L := ToyHud.layout(sz, true, none); var tr: Dictionary = mn.touch_rects_for(sz, none, true); var tb: Dictionary = mn.touch_buttons_for(sz, none, true)
		var mine := {"battery": L.battery, "tray": L.tray, "map": L.map}; var theirs := {"pad": tr.pad, "pause": (tr.pause as Rect2).grow(4)}
		for k in tb: theirs[k] = Rect2((tb[k][0] as Vector2) - Vector2(tb[k][1], tb[k][1]), Vector2(tb[k][1], tb[k][1]) * 2.0)
		for a in mine:
			if not Rect2(Vector2.ZERO, sz).encloses(mine[a]): clash.push_back([sz, a, "off the screen"])
			for b in theirs:
				if (mine[a] as Rect2).intersects(theirs[b]): clash.push_back([sz, a, b])
		if tr.map != L.map: clash.push_back([sz, "the map", "is not the button"])
	var plain: Dictionary = mn.touch_rects_for(Vector2(914, 411), none); var desk_l := ToyHud.layout(Vector2(1280, 720), false)
	check("on a phone the battery, the tray and the paper map lie clear of the arrows, the pause and every round button at four screen sizes, the paper map is the map button (bigger than the plain one, which other stages keep); on a computer they keep to the corners",
		clash.is_empty() and plain.map == Rect2(914.0 - 60.0, 14.0, 46, 46) and ToyHud.touch_map(Vector2(914, 411), none).size.x == 74.0
		and (desk_l.battery as Rect2).end.y == 702.0 and (desk_l.tray as Rect2).end == Vector2(1262, 702) and (desk_l.map as Rect2).position == Vector2(18, 16), [clash, desk_l])
	# ---- the middle ----
	var ink := Color("ece6d8"); var c0 := Vector2(640, 360)
	var rc := DrawRec.new(); T.cross(rc, c0, 12.0, ink, "sniper"); var laser := rc.blits.any(func(q): return q[1] == ToyKit.SPR.disc and (q[2] as Color).r > 0.95 and (q[2] as Color).g < 0.3 and (q[2] as Color).a > 0.9)
	var rw := DrawRec.new(); T.cross(rw, c0, 12.0, ink, "shotgun"); var rk := DrawRec.new(); T.cross(rk, c0, 12.0, ink, "rocket")
	T.stickers.clear(); T.hit(false, false); var s1 := T.stickers.size(); T.stickers.clear(); T.hit(false, true); var s2 := T.stickers.size()
	T.stickers.clear(); T.hit(true, true); var s3 := T.stickers.size(); var dd := T.stickers.filter(func(q): return q.kind == "ddakji").size(); var rs := DrawRec.new(); T.stickers_draw(rs, c0)
	for i in 30: T.update(0.02)
	var s_end := T.stickers.size(); gm.begin(1); H.hitmark(true, false); var none1 := T.stickers.size(); gm.begin(9); H.hitmark(false, false); var one9 := T.stickers.size()
	check("each toy its own crosshair (the water gun a ring of eight drops, the laser pointer a red dot whatever colour is chosen, the bottle rocket a target's three rings); a hit pops a star sticker by it, the head two, a kill a ddakji and three stars, gone in half a second; only in the toy room",
		ToyHud.CROSS.shotgun == "drops" and ToyHud.CROSS.sniper == "laser" and ToyHud.CROSS.rocket == "target" and laser and rw.spr_of("drop", ink) == 8 and rk.spr_of("ring") + rk.spr_of("ring2") == 3
		and s1 == 1 and s2 == 2 and s3 == 4 and dd == 1 and rs.spr_of("star") == 3 and s_end == 0 and none1 == 0 and one9 == 1, [laser, rw.spr_of("drop", ink), rk.spr_of("ring"), s1, s2, s3, dd, rs.spr_of("star"), s_end, none1, one9])
	# ---- the hand ----
	var ff := FontFile.new(); ff.data = FileAccess.get_file_as_bytes("res://fonts/jua_Jua-Regular.ttf"); var missing := {}   # (the file by itself: no other font behind it)
	for f in DirAccess.get_files_at("res://scripts"):
		if not f.ends_with(".gd"): continue
		var txt := FileAccess.get_file_as_string("res://scripts/" + f)
		for i in txt.length():
			var ch := txt.unicode_at(i)
			if ch >= 0xAC00 and ch <= 0xD7A3 and not ff.has_char(ch): missing[String.chr(ch)] = true
	check("the hand (Jua, cut down to the game's own letters by tools/make_toy_font.py) has every Korean letter the scripts use; what it has not (the middle dot) the body font draws",
		missing.is_empty() and ff.has_char("가".unicode_at(0)) and not ff.has_char("·".unicode_at(0)) and (hand as FontFile).fallbacks.size() == 1, "".join(missing.keys()))
	# ---- the toy shop's shelf: the modes on the briefing, the nine toys in the layout ----
	var bu := Ui.new(); bu.game = gm; bu.guns = g; bu.f_title = M.f_title; bu.f_body = M.f_body; bu.f_bold = M.f_bold; bu.f_mono = M.f_mono; add_child(bu); bu._build_brief(); bu.size = Vector2(1280, 720)
	Store.settings.toyMode = "sweep"; Store.save.best["t9e"] = 100; gm.begin(9); bu._mode_buttons(9)
	var packs: Array = bu.br_modes.get_children().filter(func(c): return c.has_meta("mode")); var order: Array = packs.map(func(c): return c.get_meta("mode"))
	var ps_pc: Vector2 = bu._pack_size(); bu.size = Vector2(914, 411); var ps_ph: Vector2 = bu._pack_size(); bu.size = Vector2(400, 800); var ps_tall: Vector2 = bu._pack_size(); bu.size = Vector2(1280, 720)
	var rp := DrawRec.new(); rp.size = ps_pc; ToyKit.pack(rp, rp.size, ToyMatch.NAMES.escort, Color.WHITE, "다시 하기", true, false, true, func(r: Rect2) -> void: ToyKit.scene(rp, "escort", r))
	var shapes_ok: bool = (Toys.ORDER + ["ruler"]).all(func(id): var Sh: Dictionary = ToyKit.gun_shape(id); return (Sh.parts as Array).size() >= 3 and (Sh.box as Rect2).size.x > (Sh.box as Rect2).size.y)
	check("stage 5's modes stand as packages on a toy shop's shelf, in their order, four to a row on a computer and on a phone (two on a narrow upright screen): the card, what the mode is about under a bubble, its name, a price tag, a star once won, 선택 on the one picked",
		order == ToyMatch.MODES and packs.all(func(c): return (c as Control).custom_minimum_size == ps_pc) and ps_pc.x == 160.0 and 4.0 * ps_ph.x + 30.0 <= 914.0 - 48.0 - 24.0 - 285.0 and ps_ph.x >= 120.0 and ps_tall.x >= 150.0
		and rp.has(ToyMatch.NAMES.escort) and rp.has("다시 하기") and rp.has("선택") and rp.spr_of("star") == 1 and rp.spr_of("tag") == 2 and rp.tex_of(ToyKit.kraft_tex()) == 1 and ToyKit.two_lines("취침 시간 술래잡기", 15, 60.0) == ["취침 시간", "술래잡기"] and shapes_ok,
		[order, ps_pc, ps_ph, ps_tall, rp.texts.map(func(q): return q[0]), shapes_ok])
	var vb := VBoxContainer.new(); bu.add_child(vb); Store.save.toy_order = Toys.ORDER.duplicate(); var again := [0]; var sh_lo: Array = (Store.save.loadout as Array).duplicate()
	Store.save.loadout = ["sniper", null, "rifle", null, null, null, null]; bu._toy_shelf(vb, func() -> void: again[0] += 1)
	var flows: Array = vb.get_children().filter(func(c): return c is HFlowContainer); var cells: Array = []
	for fl in flows: cells.append_array((fl as Node).get_children())
	var toys_in: Array = cells.map(func(c): return (c as Node).get_child(0).get_meta("toy")); var arr := func(i: int, k: int) -> Button: return (cells[i] as Node).get_child(1).get_child(k)
	var sh_dis: Array = [arr.call(0, 0).disabled, arr.call(0, 1).disabled, arr.call(1, 1).disabled, arr.call(2, 0).disabled, arr.call(2, 1).disabled, arr.call(8, 1).disabled]
	arr.call(0, 1).pressed.emit(); var sh_lo1: Array = (Store.save.loadout as Array).duplicate(); arr.call(2, 1).pressed.emit()
	check("the nine toys are on the shelf too, each in its package in key order: the weapon layout's toys on a shelf of their own first, then the rest; arrows move one a place within its own shelf (the first cannot go forward, the last cannot go back, none across)",
		flows.size() == 2 and (flows[0] as Node).get_child_count() == 2 and cells.size() == 9 and toys_in == ["sniper", "rifle", "pistol", "shotgun", "smg", "gl", "lmg", "rocket", "flame"]
		and sh_dis == [true, false, true, true, false, true] and sh_lo1 == ["rifle", null, "sniper", null, null, null, null] and Store.save.toy_order.find("shotgun") < Store.save.toy_order.find("pistol") and again[0] == 2,
		[toys_in, sh_dis, sh_lo1, Store.save.toy_order, again])
	Store.save.loadout = sh_lo; Store.save.toy_order = Toys.ORDER.duplicate()
	bu.free()
	# ---- under Main's HUD each piece is a control of its own, drawn again only when what it shows has changed ----
	var holder := Control.new(); add_child(holder); holder.size = Vector2(1280, 720); M.hud = holder
	Store.settings.toyMode = "rush"; gm.begin(9); pl.chute = false; pl.hp = Player.MAX_HP; H.reset(); H.update(0.016); var made: Array = T.nodes.keys(); var sig0: Dictionary = T.sigs.duplicate(true)
	H.update(0.016); var same: bool = ["battery", "tray", "top", "feed", "over"].all(func(k): return T.sigs[k] == sig0[k])   # (nothing has changed: nothing to draw again but the map's pins and the clock's hand in their own time)
	pl.hp = Player.MAX_HP * 0.15; H.update(0.016); var bat_new: bool = T.sigs.battery != sig0.battery and T.sigs.tray == sig0.tray and T.sigs.top == sig0.top; var low_on: bool = (T.nodes.low as Control).visible
	g.st().mag = int(g.st().mag) - 1; H.update(0.016); var tray_new: bool = T.sigs.tray != sig0.tray; var kicked: bool = (T.nodes.tray as Control).position.y > ToyHud.layout(Vector2(1280, 720), false).tray.position.y
	pl.hp = Player.MAX_HP; H.update(0.016); var low_off: bool = not (T.nodes.low as Control).visible
	var top0: Array = (T.sigs.top as Array).duplicate(); gm.tm.mode.hurt("them", "fort", 5000.0, Vector3(0, 3, -44)); H.update(0.016)   # (the rush's gauges under the boards: their fortress hit)
	var gauge_new: bool = str(T.sigs.top[6]) != str(top0[6]) and str(T.sigs.top[6]).contains("75, true")
	var shown_9: bool = (T.nodes.battery as Control).visible and (T.nodes.map as Control).get_parent() == holder and (T.nodes.clock as Control).get_parent() == T.nodes.top
	gm.begin(1); H.update(0.016); var hidden_1: bool = not (T.nodes.battery as Control).visible and not (T.nodes.map as Control).visible and not (T.nodes.over as Control).visible
	var r1b := DrawRec.new(); gm.begin(9); H.update(0.016); H.draw(r1b)   # (the HUD's own drawing there: the crosshair and such, none of the pieces)
	check("under the HUD each piece of the toy screen is a control of its own (the glass itself, for water running down it; on it the paper map, the top group with the clock in it, the kill lines, the battery with its sticker, the tray; one over them all): drawn again only when what it shows changes (the battery when you are hit, the tray when you shoot, the top when a robot or a fortress of the battery rush is hit), shaken and kicked by its own place and turn, and put away out of the toy room",
		made.size() == 9 and made[0] == "glass" and same and bat_new and low_on and tray_new and kicked and low_off and gauge_new and shown_9 and hidden_1 and not r1b.has("체력") and not r1b.has("AA"), [made, same, bat_new, low_on, tray_new, kicked, low_off, gauge_new, shown_9, hidden_1])
	M.hud = null; T.nodes.clear(); holder.free()
	# ---- the march's word from every team mode (found while the clock was made: 1.6.2 stumbled here every frame) ----
	var ots := []
	for k: String in ["rush", "freeze", "escort"]:
		Store.settings.toyMode = k; gm.begin(9); gm.tm.mode.time_left = 100.0; var ctx = mn.music_for("playing", true, gm.tm, false, Vector3.ZERO, false, 0, 0, 1000.0); ots.push_back(ctx.get("ot") if ctx is Dictionary else null)
	gm.tm.mode.overtime = true; ots.push_back(mn.music_for("playing", true, gm.tm, false, Vector3.ZERO, false, 0, 0, 1000.0).ot)
	check("the march has its word from every team mode: the battery rush and bedtime have no overtime of their own (asking them for one stopped the word every frame), the escort's overtime is one", ots == [false, false, false, true], ots)
	Store.save = save0; Store.settings = set0; gm.feed = feed0; gm.begin(1)

## stage 5: toys break (scripts/toybreak.gd). What a hit leaves on each kind, what the water gun, a soda can and the spray
## can leave, how each kind falls, the pieces lying about and who treads on them, the claw and the broom's shadow, the
## package a toy comes back out of, water on the glass; and that none of it takes from the game's own random numbers
## stage 5's toys drawn cheaply: far off each is one mesh, its parts merged; a toy casts the sun's shadow only from near, by
## the quality level and never on a phone (as people elsewhere); nothing still is told again where it is; and the walking
## grid's search, which no toy reads, is left out
func _toy_far(gm: Game, en: Enemies, pl: Player, g: Guns, pr: Proj, w: World, cam: Camera3D) -> void:
	var set0: Dictionary = (Store.settings as Dictionary).duplicate(true); var esh0 := en.esh; var phone0 := en.phone
	Store.settings.toyMode = "sweep"; gm.begin(9); pl.chute = false; pl.reset(0.0, 60.0, 0.0); pl.invuln = 1e9
	var tf: ToyFoes = en.toys; var B: ToyBreak = tf.brk
	var verts := func(mi: MeshInstance3D) -> int:
		var n := 0
		for si in mi.mesh.get_surface_count(): n += (mi.mesh as ArrayMesh).surface_get_array_len(si)
		return n
	var parts_of := func(e: Enemies.Foe) -> Array: return e.g.find_children("*", "MeshInstance3D", true, false).filter(func(n): return n != e.far)
	var shown := func(e: Enemies.Foe) -> Array:   # [the far mesh is drawn, how many of its parts are]
		return [e.far != null and e.far.is_visible_in_tree(), parts_of.call(e).filter(func(n): return (n as MeshInstance3D).is_visible_in_tree()).size()]
	var look := func(e: Enemies.Foe) -> void: e.dist = Vector2(pl.pos.x - e.pos.x, pl.pos.z - e.pos.z).length(); tf.lod(e, en.phone, en.esh)
	var kinds := {}; var made_ok := true
	for e in en.list:
		if kinds.has(e.type): continue
		kinds[e.type] = e; var sum := 0
		if e.k.has("rig"):   # (a plastic soldier: his far mesh is his parts at their coarsest, ToyArt.far_of)
			for it: Array in e.k.rig.parts: sum += (ToyArt.part(str(it[1]), 2) as Mesh).surface_get_array_len(0)
		elif e.k.has("bot"):   # (a wind-up robot: three, its parts at their coarsest: its lower body; its upper body as it stands, but for its clear cover and the screws on it; the cover)
			var fb_R: Dictionary = e.k.bot; var fb_up := 0
			for it: Array in fb_R.parts:
				var fb_mi: MeshInstance3D = it[0]; var fb_n: int = (ToyBot.part(str(it[1]), 2, str(fb_R.tint)) as Mesh).surface_get_array_len(0)
				if (fb_R.lower as Node3D).is_ancestor_of(fb_mi): sum += fb_n
				elif fb_mi != fb_R.glass and fb_mi != fb_R.trim and fb_mi.visible: fb_up += fb_n
			var fb_glass := (e.k.far_up as Node3D).get_node("FarGlass") as MeshInstance3D
			made_ok = made_ok and int(verts.call(e.k.far_mi)) == fb_up and int(verts.call(fb_glass)) == (ToyBot.part("cover", 2) as Mesh).surface_get_array_len(0) and (e.k.far_up as Node3D).get_parent() == e.far
		else:
			for n in parts_of.call(e): sum += int(verts.call(n))
		made_ok = made_ok and e.far != null and int(verts.call(e.far)) == sum and not e.is_far
	check("every toy is made with its far mesh: all its parts merged into one (as many corners as they have together; a plastic soldier's at their coarsest; a wind-up robot's at their coarsest in three: its lower body, its upper body as it stands, its clear cover), not yet drawn", made_ok and kinds.size() == 4, kinds.keys())
	var so: Enemies.Foe = kinds.soldier; var bk: Enemies.Foe = kinds.brick; var car: Enemies.Foe = kinds.rc; en.phone = false; en.esh = 28.0
	for e: Enemies.Foe in [so, bk, car]: e.g.visible = true
	so.pos = Vector3(0, 0, 20); so.g.position = so.pos; look.call(so); var far40: Array = shown.call(so); var is40 := so.is_far
	so.pos = Vector3(0, 0, 50); so.g.position = so.pos; look.call(so); var near10: Array = shown.call(so)
	so.pos = Vector3(0, 0, 38); so.g.position = so.pos; look.call(so); var at22: Array = shown.call(so)
	en.phone = true; look.call(so); var at22_phone: Array = shown.call(so); en.phone = false; look.call(so)
	check("a toy 40 m off is drawn as its one mesh and none of its parts; 10 m off as its parts; 22 m off as its parts on a computer and as the one mesh on a phone (28 m and 18 m, as people in the other stages)",
		is40 and far40 == [true, 0] and near10[0] == false and near10[1] >= 5 and at22[0] == false and at22_phone == [true, 0] and ToyFoes.FAR == Enemies.far_line(false, false, false, false) and ToyFoes.FAR_PHONE == 18.0, [far40, near10, at22, at22_phone])
	# far off nothing is posed (the mesh stands as it was made); its steps still count
	so.pos = Vector3(0, 0, 20); so.g.position = so.pos; look.call(so); var leg0: float = so.leg_l.rotation.x; var walk0 := so.walk; tf._walk(so, 3.0, 0.1, false); var leg_far: float = so.leg_l.rotation.x; var walk1 := so.walk
	so.pos = Vector3(0, 0, 50); so.g.position = so.pos; look.call(so); tf._walk(so, 3.0, 0.1, false); var leg_near: float = so.leg_l.rotation.x
	check("far off a toy's legs and arms are not posed (nobody sees them), though its steps are counted; near they swing", leg_far == leg0 and walk1 > walk0 and leg_near != leg0, [leg0, leg_far, leg_near])
	# what is on it changes: the far mesh is made again without it
	var v_far0: int = verts.call(so.far); B._shed_soldier(so, "helmet", Vector3(0, 0, -1)); var v_far1: int = verts.call(so.far)
	var v_bk0: int = verts.call(bk.far); bk.hp = bk.max_hp * 0.5; B.dress(bk); var v_bk1: int = verts.call(bk.far); bk.hp = bk.max_hp; B.dress(bk); var v_bk2: int = verts.call(bk.far)
	check("a helmet shot off, a hat lost and put back: the far mesh is made again as the toy now is", v_far1 < v_far0 and v_bk1 < v_bk0 and v_bk2 == v_bk0 and so.far != null and not so.far.visible, [v_far0, v_far1, v_bk0, v_bk1, v_bk2])
	# a soldier blinked out is not drawn at all, far or near; back, it is drawn as its distance says
	so.pos = Vector3(0, 0, 20); so.g.position = so.pos; look.call(so); so.k.gone = true; tf.show(so); var gone_far: Array = shown.call(so)
	so.k.gone = false; tf.show(so); var back_far: Array = shown.call(so)
	check("a soldier blinked out is not drawn, far off either; back, it is its one mesh again", gone_far == [false, 0] and back_far == [true, 0], [gone_far, back_far])
	# the sun's shadow: from near only, by the level (none at the lowest), never on a phone; marks never
	var casts := func(e: Enemies.Foe) -> Array:   # [how many of its meshes cast, how many do not]
		var on := 0; var off := 0
		for n in e.g.find_children("*", "GeometryInstance3D", true, false):
			if (n as GeometryInstance3D).cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF: off += 1
			else: on += 1
		return [on, off]
	bk.pos = Vector3(2, 0, 52); bk.g.position = bk.pos; en.esh = 28.0; look.call(bk); var c_near: Array = casts.call(bk)
	en.esh = 0.0; look.call(bk); var c_low: Array = casts.call(bk)
	en.esh = 28.0; en.phone = true; look.call(bk); var c_phone: Array = casts.call(bk); en.phone = false
	bk.pos = Vector3(2, 0, 10); bk.g.position = bk.pos; look.call(bk); var c_far: Array = casts.call(bk)
	so.pos = Vector3(0, 0, 52); so.g.position = so.pos; look.call(so); en.damage(so, 4.0, so.pos + Vector3(0.05, 1.2, 0.3), Vector3(0, 0, -1), false); var marks: Dictionary = so.k.get("marks", {})
	var mark_off := not marks.is_empty() and marks.values().all(func(q): return (q.mi as MeshInstance3D).cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	check("a toy casts the sun's shadow from within the level's reach only (28 m here): not at the lowest level, not on a phone, not from 50 m; a stress mark on it never does",
		c_near[1] == 0 and c_near[0] >= 5 and c_low[0] == 0 and c_phone[0] == 0 and c_far[0] == 0 and mark_off and so.casts == 1, [c_near, c_low, c_phone, c_far, mark_off])
	# what has broken off follows the same rule
	en.esh = 28.0; B.tick(0.02); var pc := B.make("t_far_piece", [[0.3, 0.3, 0.3, 0, 0, 0, "ffffff"]], Transform3D(Basis.IDENTITY, Vector3(3, 0.5, 52)), Vector3.ZERO, Vector3.ZERO, "plastic")
	var pm := pc.n.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D; var p_on := pm.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	en.esh = 0.0; B.tick(0.02); var p_low: bool = pm.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF and B.root.get_meta("shadow") == false
	en.esh = 28.0; B.tick(0.02); var p_back := pm.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	check("the pieces lying about cast it where the toys do: not at the lowest level, and again above it", p_on and p_low and p_back, [p_on, p_low, p_back])
	# a wind-up robot far off: its upper body's one mesh is the pose it is in (made as the room starts), turned on its waist as
	# its rig's upper body is; soaked or scorched, its far meshes wear it too (not its clear cover)
	car.pos = Vector3(-3, 0, 20); car.g.position = car.pos; look.call(car); var fr_R: Dictionary = car.k.bot; var fr_tint := str(car.k.tint); var fr_mi: MeshInstance3D = car.k.far_mi
	var fr_drive: bool = car.is_far and car.far.is_visible_in_tree() and not (fr_R.upper as Node3D).is_visible_in_tree() and fr_mi.mesh == ToyBot.far_upper("drive", fr_tint)
	var fr_made: bool = ToyBot.POSES.all(func(fr_p): return ToyBot._far.has("up|%s|%s" % [fr_p, fr_tint])) and ToyBot._far.has("low|" + fr_tint) and ToyBot._far.has("glass")
	car.k.act = "aim"; (fr_R.upper as Node3D).rotation.y = 0.7; tf._bot_far(car)
	var fr_aim: bool = fr_mi.mesh == ToyBot.far_upper("aim", fr_tint) and absf((car.k.far_up as Node3D).rotation.y - 0.7) < 1e-5 and str(car.k.far_key) == "aim"
	car.k.act = "drive"; (fr_R.upper as Node3D).rotation.y = 0.0; tf._bot_far(car)
	B.wet(car); var fr_skin: Material = (car.far as MeshInstance3D).material_override
	var fr_wet: bool = fr_skin != ToyBot.mat() and fr_skin == ToyBot._skins.get(str(car.k.skin)) and fr_mi.material_override == fr_skin and ((car.k.far_up as Node3D).get_node("FarGlass") as MeshInstance3D).material_override == ToyBot.glass_mat() and (fr_R.chest as MeshInstance3D).material_override == fr_skin
	car.k.wet = 0.0; B._skin(car); var fr_dry: bool = (car.far as MeshInstance3D).material_override == ToyBot.mat() and fr_mi.material_override == ToyBot.mat()
	check("a wind-up robot far off is its three meshes: its upper body's is the pose it is in (all six made as the room starts, not at the first sight of one), turned on its waist as its rig's is; soaked, its far meshes are soaked too (its clear cover is not), and dry again with it",
		fr_drive and fr_made and fr_aim and fr_wet and fr_dry, [fr_drive, fr_made, fr_aim, fr_wet, fr_dry])
	# it falls: its parts are what breaks, and the far mesh is gone
	car.pos = Vector3(-3, 0, 20); car.g.position = car.pos; look.call(car); var car_far := car.is_far
	en.damage(car, 1e6, car.pos + Vector3(0, 0.5, 0.3), Vector3(0, 0, -1), false)
	check("a toy that falls far off falls as its parts (the far mesh is gone)", car_far and car.far == null and not car.is_far and car.body.is_visible_in_tree(), [car_far, car.far == null])
	check("the room has no lamps: its six are not there to be reckoned with for everything drawn; and the walking grid's search, which no toy reads, is not run", w.lights.all(func(l): return not l.visible), w.lights.map(func(l): return l.visible))
	var ft0 := gm.flow_t; gm.update(0.4); var ft1 := gm.flow_t; var busy9 := Phys.flow_busy
	gm.begin(1); var lamps_back: bool = w.lights.all(func(l): return l.visible); var f1 := gm.flow_t; gm.update(0.4); var f1b := gm.flow_t
	check("...the search is left alone in stage 5; in the yard it runs as ever, and the lamps are back", ft1 == ft0 and not busy9 and lamps_back and f1b > 0.0 and f1b <= 0.3 + 1e-6, [ft0, ft1, busy9, lamps_back, f1, f1b])
	en.esh = esh0; en.phone = phone0; Store.settings = set0; pl.invuln = 0.0


## stage 5's wind-up robot (1.44.0, the owner's film) as it fights: its blaster's green bolts, its two missiles, its silver
## bomb, its salute, its treads and its waist, its steam; a team match's in its side's colour; its card in the book
func _toy_bot(gm: Game, en: Enemies, pl: Player, pr: Proj, fxn: Fx) -> void:
	var set0: Dictionary = (Store.settings as Dictionary).duplicate(true); var log0: bool = Snd.keep_log; var fx0 = en.fx; var pfx0 = pr.fx; en.fx = fxn; pr.fx = fxn
	Store.settings.toyMode = "sweep"; gm.begin(9); pl.chute = false; pl.reset(-12.0, 48.5, 0.0); pl.invuln = 1e9; var tf: ToyFoes = en.toys; Snd.keep_log = true; seed(4401)
	var bot: Enemies.Foe = en.list.filter(func(e): return e.type == "rc")[0]; var R: Dictionary = bot.k.bot
	var put := func(at: Vector3, yaw: float) -> void:   # (on the open carpet, facing +x)
		bot.pos = at; bot.g.position = at; bot.yaw = yaw; bot.g.rotation = Vector3(0, yaw, 0); bot.vel = Vector3.ZERO; bot.k.v = 0.0; bot.k.back_t = 0.0
		bot.k.last_pos = at; bot.k.last_yaw = yaw; bot.k.waist = 0.0; bot.k.throw_t = -1.0; bot.k.launch_t = -1.0; bot.k.salute_t = 0.0; pr.clear()
	# its turns as the fight runs them, you where pl.pos is, with what it fires flying; held: where it stands and which way it faces kept
	var step := func(sec: float, held: bool) -> void:
		for i in roundi(sec / 0.02):
			var at: Vector3 = bot.pos; var yw: float = bot.yaw; var to := Vector2(pl.pos.x - bot.pos.x, pl.pos.z - bot.pos.z); bot.dist = to.length()
			tf.update(bot, 0.02, to.length(), to, atan2(to.x, to.y))
			if held: bot.pos = at; bot.vel = Vector3.ZERO; bot.k.v = 0.0; bot.yaw = yw; bot.k.last_pos = at; bot.k.last_yaw = yw
			bot.g.position = bot.pos; bot.g.rotation.y = bot.yaw; pr.update(0.02)
	var mixed := func(m: Material) -> bool:   # (drawn over what is behind it, not added to it)
		if m is BaseMaterial3D: return (m as BaseMaterial3D).blend_mode == BaseMaterial3D.BLEND_MODE_MIX
		return not (m as ShaderMaterial).shader.code.contains("#define SHOWN_ADD")

	# ---- its blaster: having seen you it turns to you and fires in threes and fours, a green bolt each out of its muzzle ----
	put.call(Vector3(-30, 0, 48.5), PI / 2); pl.pos = Vector3(-12, 0, 48.5); pl.vel = Vector3.ZERO
	bot.alert = true; bot.los = true; bot.react = 0.0; bot.fire_t = 0.0; bot.burst = 0; bot.k.pod_cd = 99.0; bot.k.bomb_cd = 99.0; Snd.played.clear(); fxn.clear()
	var bolts := []; var aimed := false
	for i in 100:
		step.call(0.02, true); aimed = aimed or str(bot.k.act) == "aim"
		for q in pr.list:
			if q.kind == "bullet" and not bolts.has(q): bolts.push_back(q)
	var flashes: int = fxn._glow.p.filter(func(sp): return is_equal_approx(float(sp[1]), 0.07) and (sp[6] as Color).is_equal_approx(Fx.shown(ToyFoes.FLASH))).size()
	var bolt_m: Material = pr._bolt_mat(); var bolt_c: Color = Gfx.get_tint(bolt_m)
	var green: bool = bolts.size() >= 3 and bolts.all(func(q): return (str(q.gun) == "blaster" and (q.m as MeshInstance3D).material_override == bolt_m and (q.m as MeshInstance3D).mesh == pr._bolt_mesh()
		and absf(float(q.dmg) - ToyFoes.BOLT_DMG * bot.dmg_mul) < 1e-4 and absf((q.vel as Vector3).length() - ToyFoes.BOLT_V) < 0.01 and (q.src as Vector3).y > bot.pos.y + 1.0 and (q.src as Vector3).y < bot.pos.y + 2.0))
	var bolt_look: bool = bolt_c.g > 0.9 and bolt_c.r < 0.5 and bolt_c.b < 0.5 and mixed.call(bolt_m) and (pr._bolt_mesh() as BoxMesh).size.z > 0.55 and (pr._bolt_mesh() as BoxMesh).size.x > 0.05
	check("stage 5: a wind-up robot that sees you aims its blaster and fires it in threes and fours: a green bolt each (longer and thicker than a round, drawn over the bright floor, not added to it), 6 a hit at 42 m/s out of its muzzle at its shoulder's height, a green flash there and the blaster's zap",
		aimed and green and bolt_look and flashes == bolts.size() and Snd.played.count("toy_blaster") == bolts.size(), [bolts.size(), aimed, green, bolt_look, flashes, Snd.played.count("toy_blaster")])

	# ---- its two missiles: up out of its back, over in an arc and down either side of you ----
	put.call(Vector3(-30, 0, 48.5), PI / 2); pl.pos = Vector3(-14, 0, 48.5); bot.react = 0.0; bot.burst = 0; bot.fire_t = 9.0; bot.k.pod_cd = 0.0; bot.k.bomb_cd = 99.0
	pl.invuln = 0.0; pl.hp = Player.MAX_HP; Snd.played.clear(); var pods := []; var pod_top := -INF; var pod_end := [Vector3.ZERO, Vector3.ZERO]; var launched := false
	for i in 200:
		step.call(0.02, true); launched = launched or str(bot.k.act) == "launch"
		for q in pr.list:
			if q.kind != "pod": continue
			if not pods.has(q): pods.push_back(q)
			pod_top = maxf(pod_top, (q.pos as Vector3).y); pod_end[pods.find(q)] = q.pos
		if pods.size() == 2 and pr.list.filter(func(q): return q.kind == "pod").is_empty(): break
	var pod_lost: float = Player.MAX_HP - pl.hp; pl.invuln = 1e9
	var pod_ok: bool = pods.size() == 2 and launched and Snd.played.count("toy_pods") == 2 and Snd.played.count("toy_boom") == 2 and pods.all(func(q): return absf(float(q.dmg) - ToyFoes.POD_DMG * bot.dmg_mul) < 1e-4 and float(q.radius) == ToyFoes.POD_R)
	var dz0: float = pod_end[0].z - pl.pos.z; var dz1: float = pod_end[1].z - pl.pos.z
	var either: bool = dz0 * dz1 < 0.0 and absf(dz0) > 0.5 and absf(dz1) > 0.5 and absf(dz0) < 2.0 and absf(dz1) < 2.0 and absf(pod_end[0].x - pl.pos.x) < 1.5 and absf(pod_end[1].x - pl.pos.x) < 1.5
	check("stage 5: now and then (you 8 to 28 m off) a wind-up robot sends its two missiles up out of the pods on its back, one and then the other: they go up (no higher than a few metres over it), over and down either side of you and go off there (15 each at most, 2.4 m round)",
		pod_ok and pod_top > bot.pos.y + 3.0 and pod_top < bot.pos.y + 9.0 and either and pod_lost > 4.0 and pod_lost <= 2.0 * ToyFoes.POD_DMG, [pods.size(), launched, pod_top, dz0, dz1, pod_lost])
	# ...you step aside as they come: where they come down follows you, no faster than 2.5 m/s, still either side of you
	put.call(Vector3(-30, 0, 48.5), PI / 2); pl.pos = Vector3(-14, 0, 48.5); bot.react = 0.0; bot.burst = 0; bot.fire_t = 9.0; bot.k.pod_cd = 0.0
	var stepped := false; var fol := [Vector3.ZERO, Vector3.ZERO]; var fol_q := []; var fol_v := 0.0
	for i in 200:
		var was_t: Array = fol_q.map(func(q): return q.target)
		step.call(0.02, true)
		for q in pr.list:
			if q.kind == "pod" and not fol_q.has(q): fol_q.push_back(q)
		for j in fol_q.size():
			var q = fol_q[j]
			if pr.list.has(q): fol[j] = q.pos
			if j < was_t.size() and pr.list.has(q): fol_v = maxf(fol_v, ((q.target as Vector3) - (was_t[j] as Vector3)).length() / 0.02)
		if not stepped and fol_q.size() == 2: stepped = true; pl.pos = Vector3(-14, 0, 52.5)   # (4 m aside the moment both are up)
		if stepped and pr.list.filter(func(q): return q.kind == "pod").is_empty(): break
	var fz0: float = fol[0].z - 52.5; var fz1: float = fol[1].z - 52.5
	check("stage 5: ...and if you move as they come, where they come down follows you (no faster than 2.5 m/s, so you can run out from under them), still one either side of you",
		stepped and fol_v <= Proj.POD_FOLLOW + 1e-3 and fol_v > 1.0 and fz0 * fz1 < 0.0 and fol[0].z > 49.5 and fol[1].z > 49.5 and absf(fol[0].z - fol[1].z) > 1.2, [fol_v, fol[0], fol[1]])

	# ---- its silver bomb: you 6 to 18 m off, it winds up with its right claw and lets it go over the top of the arc ----
	put.call(Vector3(-30, 0, 48.5), PI / 2); pl.pos = Vector3(-18, 0, 48.5); bot.react = 0.0; bot.burst = 0; bot.fire_t = 9.0; bot.k.pod_cd = 99.0; bot.k.bomb_cd = 0.0
	pl.invuln = 0.0; pl.hp = Player.MAX_HP; Snd.played.clear(); var bomb = null; var rel := -1.0; var held := false; var hand_hi := -INF
	for i in 80:
		step.call(0.02, true)
		if bomb == null:
			held = held or (R.bomb as Node3D).visible; hand_hi = maxf(hand_hi, (R.hand_r as Node3D).global_position.y - bot.pos.y)
			for q in pr.list:
				if q.kind == "egren" and str(q.get("mode", "")) == "toy": bomb = q; rel = (i + 1) * 0.02
	var bomb_mi: MeshInstance3D = bomb.m if bomb != null else null; var hp_b: float = pl.hp
	for i in 120: pr.update(1.0 / 30.0)
	var bomb_lost: float = hp_b - pl.hp; pl.invuln = 1e9
	check("stage 5: now and then (you 6 to 18 m off, about its own height) a wind-up robot throws its silver bomb: it winds up with it in its right claw, up behind its shoulder, and lets it go over the top (at 0.6 of its throw); it lands by you, ticks and goes off (25 at most, 3 m round)",
		bomb != null and absf(rel - ToyBot.RELEASE * ToyFoes.BOMB_T) < 0.05 and held and hand_hi > 1.45 and not (R.bomb as Node3D).visible and bomb_mi.mesh == ToyBot.part("bomb", 1) and bomb_mi.material_override == ToyBot.mat()
		and absf(float(bomb.dmg) - ToyFoes.BOMB_DMG * bot.dmg_mul) < 1e-4 and float(bomb.radius) == ToyFoes.BOMB_R and pr.list.filter(func(q): return q.kind == "egren").is_empty() and Snd.played.count("toy_boom") == 1
		and bomb_lost > 5.0 and bomb_lost <= ToyFoes.BOMB_DMG, [bomb != null, rel, held, hand_hi, bomb_lost])

	# ---- before it has seen you: it salutes now and then as it drives about, its right claw flat at its brow ----
	put.call(Vector3(-30, 0, 48.5), PI / 2); pl.pos = Vector3(-30, 0, -60.0); bot.alert = false; bot.los = false; bot.k.salute_cd = 0.05; bot.k.heading = PI / 2; bot.k.wander_t = 3.0
	var sal := 0.0; var sal_hand := -INF; var sal_grip := ""
	for i in 120:
		step.call(0.02, false)
		if str(bot.k.act) == "salute":
			sal += 0.02
			if float(bot.k.act_w) >= 1.0: sal_hand = maxf(sal_hand, (R.hand_r as Node3D).global_position.y - bot.pos.y); sal_grip = str(R.hands.r)
	check("stage 5: a wind-up robot that has not seen you salutes now and then as it drives about (1.6 s, its right claw flat at its brow; the next some 9 to 18 s on)",
		absf(sal - ToyFoes.SALUTE_T) < 0.05 and sal_grip == "flat" and sal_hand > 1.55 and float(bot.k.salute_cd) > ToyFoes.SALUTE_GAP.x - 1.0, [sal, sal_grip, sal_hand, bot.k.salute_cd])

	# ---- its treads: as it goes the lugs go round (six steps of its belts) and the wheels turn; turning on the spot they run against each other ----
	put.call(Vector3(-30, 0, 48.5), PI / 2); bot.alert = false; bot.k.heading = PI / 2; bot.k.wander_t = 3.0; bot.k.salute_cd = 99.0
	var phs := {}; var wheel0: float = (R.wheel_lf as Node3D).rotation.x
	for i in 25:
		step.call(0.02, false); phs[int(R.phase[0])] = true
	var belts_ok: bool = (R.belt_l as MeshInstance3D).mesh == ToyBot.part("belt%d" % int(R.phase[0]), int(R.lod)) and (R.belt_r as MeshInstance3D).mesh == ToyBot.part("belt%d" % int(R.phase[1]), int(R.lod))
	var bl0: float = R.belt_s[0]; var br0: float = R.belt_s[1]; ToyBot.roll(R, -0.01, 0.01); var sp := ToyBot.lug_sp()
	var against: bool = absf(wrapf(float(R.belt_s[0]) - bl0, -sp / 2.0, sp / 2.0) - 0.01) < 1e-5 and absf(wrapf(float(R.belt_s[1]) - br0, -sp / 2.0, sp / 2.0) + 0.01) < 1e-5
	check("stage 5: a wind-up robot's treads run as it goes (the lugs round its belts, six steps of them, and the wheels turn); turned on the spot they run against each other",
		phs.size() == ToyBot.PHASES and absf((R.wheel_lf as Node3D).rotation.x - wheel0) > 1.0 and belts_ok and against, [phs.keys(), (R.wheel_lf as Node3D).rotation.x - wheel0, belts_ok, against])

	# ---- its waist: having seen you its upper body turns to you on its own, as far round as 2.4 radians either way, 3 a second ----
	put.call(Vector3(-30, 0, 48.5), PI / 2); bot.alert = true; bot.los = true; bot.fire_t = 9.0; bot.k.pod_cd = 99.0; bot.k.bomb_cd = 99.0; bot.react = 1.0
	pl.pos = Vector3(-30, 0, 63.5); var tw := Vector2(pl.pos.x - bot.pos.x, pl.pos.z - bot.pos.z)   # (15 m to its left: a quarter turn)
	tf._bot_act(bot, 0.1, tw.length(), tw); var w_first: float = bot.k.waist
	for i in 20: tf._bot_act(bot, 0.05, tw.length(), tw)
	var w_side: float = bot.k.waist; var w_up: float = (R.upper as Node3D).rotation.y; var w_key: Vector3 = (bot.parts[5] as Dictionary).o
	pl.pos = Vector3(-45, 0, 48.5); tw = Vector2(pl.pos.x - bot.pos.x, pl.pos.z - bot.pos.z)   # (right behind it)
	for i in 40: tf._bot_act(bot, 0.05, tw.length(), tw)
	var w_back: float = bot.k.waist
	check("stage 5: a wind-up robot that has seen you turns its upper body to you on its waist (3 radians a second; its key's hit sphere goes round with it), as far round as 2.4 radians either way",
		absf(w_first + ToyFoes.WAIST * 0.1) < 1e-4 and absf(w_side + PI / 2.0) < 1e-3 and absf(w_up - w_side) < 1e-5 and w_key.is_equal_approx(Basis(Vector3.UP, w_side) * ToyFoes.KEY_HIT)
		and absf(absf(w_back) - ToyFoes.WAIST_MAX) < 1e-5 and bot.yaw == PI / 2, [w_first, w_side, w_up, w_back])

	# ---- steam from its exhaust as it drives, more the faster it goes; a flame there at full speed ----
	put.call(Vector3(-30, 0, 48.5), PI / 2); pl.pos = Vector3(-24, 0, 40.0); bot.alert = false; bot.los = false; bot.k.heading = PI / 2; bot.k.wander_t = 3.0; bot.k.salute_cd = 99.0; fxn.clear()
	for i in 50: step.call(0.02, false)
	var puffs: int = fxn._smoke.p.filter(func(sp2): return (sp2[6] as Color).is_equal_approx(ToyFoes.STEAM) and (sp2[2] as Vector3).distance_to(bot.pos) < 8.0).size()
	fxn.clear(); bot.k.v = ToyFoes.RC_TOP; bot.k.steam_t = 0.3; tf._bot_steam(bot, 0.02)
	var flame: bool = fxn._glow.p.any(func(sp3): return (sp3[6] as Color).r > 0.9 and (sp3[6] as Color).b < 0.3) and fxn._smoke.p.is_empty()
	bot.k.v = 0.0; bot.dist = 40.0; fxn.clear(); bot.k.steam_t = 0.0; tf._bot_steam(bot, 0.6); var far_none: bool = fxn._smoke.p.is_empty() and fxn._glow.p.is_empty()
	check("stage 5: a wind-up robot puffs steam out of its exhaust as it drives about (a puff every 0.15 to 0.5 s, the faster the more), a flame there at full speed; none more than 30 m off",
		puffs >= 2 and flame and far_none, [puffs, flame, far_none])

	# ---- a team match's robots are in their side's colours ----
	var red: Enemies.Foe = en.spawn("rc", -20.0, 40.0, {"side": "them", "tint": 1}); var blue: Enemies.Foe = en.spawn("rc", -16.0, 40.0, {"side": "us", "tint": 2})
	var tinted := func(e: Enemies.Foe, col: String) -> bool:
		var tr_R: Dictionary = e.k.bot
		return str(e.k.tint) == col and (tr_R.chest as MeshInstance3D).mesh == ToyBot.part("chest", int(tr_R.lod), col) and (tr_R.helmet as MeshInstance3D).mesh == ToyBot.part("helmet", int(tr_R.lod), col) and (e.far as MeshInstance3D).mesh == ToyBot.far_lower(col)
	check("stage 5: a team match's wind-up robots wear their side's colour (red for theirs, blue for ours) on their copper parts, far meshes too",
		tinted.call(red, str(ToyFoes.THEIRS.car[1])) and tinted.call(blue, str(ToyFoes.OURS.car[2])) and tinted.call(bot, ToyBot.COPPER), [red.k.tint, blue.k.tint])

	# ---- its card in the enemy book ----
	var card: Dictionary = Codex.foes().filter(func(c): return c.get("name", "") == "태엽·RC 유닛")[0]
	check("the enemy book's wind-up robot (1.44.0): its blaster, back missiles, silver bomb and treads, with their numbers",
		str(card.arms) == "블래스터 · 등 미사일 · 은색 폭탄 · 궤도 몸통" and str(card.dmg).begins_with("블래스터 한 발 6 · ") and str(card.dmg).contains("미사일 15 × 2 (반경 2.4 m)") and str(card.dmg).contains("폭탄 25 (반경 3 m)")
		and str(card.skill).contains("30 m 안에서 블래스터") and str(card.trait).contains("투명한 가슴"), [card.arms, card.dmg])
	pr.clear(); pl.invuln = 0.0; en.fx = fx0; pr.fx = pfx0; Snd.keep_log = log0; Store.settings = set0

func _toy_breaks(gm: Game, en: Enemies, pl: Player, g: Guns, pr: Proj, w: World, cam: Camera3D, fxn: Fx) -> void:
	var save0: Dictionary = (Store.save as Dictionary).duplicate(true); var set0: Dictionary = (Store.settings as Dictionary).duplicate(true); var log0: bool = Snd.keep_log
	var fx0 = en.fx; var pfx0 = pr.fx; var wet0: Callable = pr.on_wet; en.fx = fxn; pr.fx = fxn
	Store.settings.toyMode = "sweep"; gm.begin(9); pl.chute = false; pl.reset(52.0, 62.0, 0.0); pl.invuln = 1e9
	var tf: ToyFoes = en.toys; var B: ToyBreak = tf.brk; B.rng.seed = 11; Snd.keep_log = true; Snd.played.clear(); Snd.listener = Vector3(0, 1, 52)
	var front := Vector3(0, 0, -1)   # (the toys below face +z: a shot from in front goes into them along -z)
	# a clear place on the floor near a point
	var spot := func(x: float, z: float) -> Vector3:
		for r: float in [0.0, 0.6, 1.2, 1.8, 2.4, 3.0, 3.6]:
			for a in 8:
				var q := Vector3(x + cos(a * TAU / 8.0) * r, 0.0, z + sin(a * TAU / 8.0) * r)
				if Phys.collide_at(q.x, 0.05, q.z, 0.9, 1.9) == null and Phys.ground_at(q.x, 1.0, q.z, 0.9) == 0.0: return q
		return Vector3(x, 0.0, z)
	# a toy of a kind not used yet, stood there facing +z
	var pick := func(type: String, x: float, z: float) -> Enemies.Foe:
		for e in en.list:
			if e.type != type or not e.alive or e.k.has("used"): continue
			var at: Vector3 = spot.call(x, z)
			e.k.used = true; e.pos = at; e.yaw = 0.0; e.g.position = at; e.g.rotation = Vector3.ZERO; e.g.visible = true; e.vel = Vector3.ZERO; return e
		return null
	var run := func(sec: float) -> void:
		for i in roundi(sec * 30.0): en.update_dying(1.0 / 30.0); B.tick(1.0 / 30.0)
	var heard := func(name: String) -> int: return Snd.played.count(name)
	var live := func() -> int: return B.pieces.filter(func(p): return p.state != ToyBreak.GOING and p.state != ToyBreak.HELD).size()
	# the mesh a lying piece is drawn with (what is being freed left out), and how many it is drawn with
	var meshes := func(p: ToyBreak.Piece) -> Array:
		return p.n.find_children("*", "MeshInstance3D", true, false).filter(func(c):
			var a: Node = c
			while a != p.n:
				if a.is_queued_for_deletion(): return false
				a = a.get_parent()
			return true)
	var box_of := func(p: ToyBreak.Piece) -> AABB:
		var out := AABB(); var any := false
		for mi: MeshInstance3D in meshes.call(p):
			var bb: AABB = mi.global_transform * mi.mesh.get_aabb(); out = out.merge(bb) if any else bb; any = true
		return out
	# (by its vertices, those with x from x0 to x1: a box round a box turned part way over stands out past what it holds)
	var vbox_of := func(p: ToyBreak.Piece, x0 := -INF, x1 := INF) -> AABB:
		var vb_lo := Vector3(INF, INF, INF); var vb_hi := -vb_lo
		for vb_mi: MeshInstance3D in meshes.call(p):
			for vb_s in vb_mi.mesh.get_surface_count():
				for vb_v: Vector3 in (vb_mi.mesh.surface_get_arrays(vb_s)[Mesh.ARRAY_VERTEX] as PackedVector3Array):
					var vb_q: Vector3 = vb_mi.global_transform * vb_v
					if vb_q.x >= x0 and vb_q.x <= x1: vb_lo = vb_lo.min(vb_q); vb_hi = vb_hi.max(vb_q)
		return AABB(vb_lo, vb_hi - vb_lo)
	var new_sounds := ["toy_clatter", "toy_pop", "toy_unwind", "toy_puff", "toy_crumble", "toy_rattle", "toy_squeak", "toy_fizz", "toy_zap", "toy_stud", "toy_crane", "toy_sweep"]
	check("the breakages have their sounds (twelve new ones, one take each, made by tools/make_sounds.py)", new_sounds.all(func(n): return Snd.takes(n).size() == 1), new_sounds.filter(func(n): return Snd.takes(n).size() != 1))

	# ---- a plastic soldier: stress marks where it is struck, the helmet off to a shot at the head, the canteen to a hard one ----
	var so: Enemies.Foe = pick.call("soldier", -12.0, 50.0); var R: Dictionary = so.k.rig; var lod: int = int(R.lod); var chest: Vector3 = so.pos + Vector3(0.05, 1.3, 0.3)
	var whole: bool = bool(so.k.helmet) and bool(so.k.canteen) and (R.face as MeshInstance3D).mesh == ToyArt.part("head", lod) and (R.torso as MeshInstance3D).mesh == ToyArt.part("torso", lod)
	en.damage(so, 4.0, chest, front, false)
	var mk: Dictionary = so.k.get("marks", {}); var ul: Array = mk.up.list if mk.has("up") else []; var mark_mi: MeshInstance3D = mk.up.mi if mk.has("up") else null
	var corners := func(mi: MeshInstance3D) -> int: return (mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() if mi != null and mi.mesh.get_surface_count() > 0 else 0
	var on_front := ul.size() == 1
	if on_front:   # (every point of it on the chest's curved skin, a few millimetres out, on its front)
		for q: Vector3 in (ul[0][0] as PackedVector3Array): on_front = on_front and float(ToyArt.skin_near(ToyArt.TORSO, ToyArt.SQ_TORSO, q)[3]) < 0.01 and q.z > 0.0
	var drawn_1: bool = mark_mi != null and mark_mi.get_parent() == R.torso and mark_mi.mesh.get_surface_count() == 1 and corners.call(mark_mi) == ToyBreak.MARK_GRID * ToyBreak.MARK_GRID
	for i in 6: en.damage(so, 4.0, chest + Vector3(0.02 * i - 0.05, -0.04 * i, 0), front, false)
	en.damage(so, 4.0, so.pos + Vector3(-0.11, 0.45, 0.2), front, false)
	var kept: bool = ul.size() == ToyBreak.MARKS and corners.call(mark_mi) == ToyBreak.MARK_GRID * ToyBreak.MARK_GRID * ToyBreak.MARKS and mk.has("sr") and (mk.sr.mi as MeshInstance3D).get_parent() == R.shin_r
	B.fade(so, 0.25); var fades: bool = is_equal_approx(mark_mi.transparency, 0.75); B.fade(so, 1.0)
	check("a plastic soldier's skin whitens where it is struck: a pale mark lying on the curved skin of the part nearest the shot (the chest's front; low on his right, his right shin), five kept to a part, fading with him when he goes see-through",
		whole and on_front and drawn_1 and kept and fades, [whole, on_front, drawn_1, ul.size(), mk.keys(), fades])
	var n0: int = B.pieces.size(); en.damage(so, 4.0, so.pos + Vector3(0, 1.72, 0.1), front, true)
	var hel: ToyBreak.Piece = B.pieces[B.pieces.size() - 1] if B.pieces.size() > n0 else null; var hel_m: Array = meshes.call(hel) if hel != null else []
	var helmet_off: bool = not bool(so.k.helmet) and bool(so.k.canteen) and (R.face as MeshInstance3D).mesh == ToyArt.part("head_bare", lod) and B.pieces.size() == n0 + 1 and hel.v.y > 4.0 and hel.state == ToyBreak.FLY and hel_m.size() == 1 and (hel_m[0] as MeshInstance3D).mesh == ToyArt.part("helmet", lod)
	en.damage(so, 4.0, so.pos + Vector3(0, 1.72, 0.1), front, true); var once: bool = B.pieces.size() == n0 + 1
	en.damage(so, 34.0, chest, front, false); var canteen_off: bool = not bool(so.k.canteen) and (R.torso as MeshInstance3D).mesh == ToyArt.part("torso_bare", lod) and B.pieces.size() == n0 + 2 and so.alive
	check("a shot at its head knocks the helmet off (once), a hard one (a third of its health at a blow, or the one that takes it under half) the canteen: each flies off as the piece it was on him, and the soldier is drawn without it",
		helmet_off and once and canteen_off, [helmet_off, once, canteen_off, so.hp])

	# ---- a brick figure: studs at every hit, the hat at two thirds, the cape at one third, back on when mended ----
	var bk: Enemies.Foe = pick.call("brick", -6.0, 50.0); var bup := bk.upper.get_child(0) as MeshInstance3D; var cb: String = bk.k.tint; var bchest: Vector3 = bk.pos + Vector3(0, 1.15, 0.3)
	var s0: int = fxn._smoke.p.size(); B.tick(0.2); n0 = B.pieces.size(); Snd.played.clear()
	en.damage(bk, 10.0, bchest, front, false); var studs: bool = fxn._smoke.p.size() >= s0 + 3 and heard.call("toy_stud") == 1 and bool(bk.k.hat) and bool(bk.k.cape) and bup.mesh == en._box_mesh("tb_uphc" + cb, [])
	en.damage(bk, 50.0, bchest, front, false); var hat_off: bool = not bool(bk.k.hat) and bool(bk.k.cape) and bup.mesh == en._box_mesh("tb_upc" + cb, []) and B.pieces.size() == n0 + 1
	en.damage(bk, 50.0, bchest, front, false); var cape_off: bool = not bool(bk.k.cape) and bup.mesh == en._box_mesh("tb_up" + cb, []) and B.pieces.size() == n0 + 2
	bk.hp = bk.max_hp; B.dress(bk); var mended: bool = bool(bk.k.hat) and bool(bk.k.cape) and bup.mesh == en._box_mesh("tb_uphc" + cb, []) and B.pieces.size() == n0 + 2
	en.damage(bk, 1.0, bk.pos + Vector3(0, 1.6, 0.1), front, true); var hat_shot: bool = not bool(bk.k.hat) and bool(bk.k.cape) and bk.hp > bk.max_hp * 0.9
	check("a brick figure sheds studs of its own colour at every hit (a tick each), its hat at two thirds of its health (or to a shot at the head), its cape at one third; mended, it wears them again",
		studs and hat_off and cape_off and mended and hat_shot, [studs, hat_off, cape_off, mended, hat_shot])

	# ---- a wind-up robot (1.44.0): its clear cover jumps open on its hinge over the gears and the board, its face winces, and
	# the cover gapes the wider the worse off it is ----
	var car: Enemies.Foe = pick.call("rc", 0.0, 50.0); var car_R: Dictionary = car.k.bot; var car_hinge: Node3D = car_R.hinge; Snd.played.clear()
	var shut: bool = not car.k.has("panel") and absf(car_hinge.rotation.x) < 1e-4 and str(car_R.face) == "happy" and (car_R.glass as Node).get_parent() == car_hinge
	en.damage(car, 10.0, car.pos + Vector3(0, 1.1, 0.6), front, false)
	var opened: bool = car.k.has("panel") and car.k.panel == car_hinge and B.active.has(car) and heard.call("toy_zap") == 1
	var winced: bool = str(car_R.face) == "hurt" and float(car_R.face_hold) > 0.0; tf._bot_pose(car, "drive", 0.5); var smiles: bool = str(car_R.face) == "happy"
	run.call(0.1); var jumped: bool = opened and car_hinge.rotation.x > 0.15
	run.call(2.5); var settled: bool = opened and absf(car_hinge.rotation.x) < 0.01 and not B.active.has(car)
	en.damage(car, 40.0, car.pos + Vector3(0, 1.1, 0.6), front, false); Snd.played.clear(); run.call(4.0); var car_rest: float = ToyBreak.rc_gape(car.hp / car.max_hp)
	var gapes: bool = opened and absf(car_rest - 0.16) < 1e-6 and absf(car_hinge.rotation.x - car_rest) < 0.02 and B.active.has(car) and heard.call("toy_zap") >= 1
	check("a wind-up robot's clear cover jumps open on its hinge (along its foot, in front) over the gears and the board when it is hit, with sparks, and its face winces for a moment; the cover settles shut while it is sound, a little open under two thirds of its health, wider under a third (and under half it goes on sparking)",
		shut and opened and winced and smiles and jumped and settled and gapes and ToyBreak.rc_gape(0.9) == 0.0 and ToyBreak.rc_gape(0.2) > ToyBreak.rc_gape(0.5), [shut, opened, winced, smiles, jumped, settled, gapes, car.hp / car.max_hp, car_hinge.rotation.x])

	# ---- the pump water gun: wet and shining, squeaking as it walks, dry again in seven seconds ----
	var bw: Enemies.Foe = pick.call("brick", 6.0, 50.0); var leg_mi := bw.leg_l.get_child(0) as MeshInstance3D
	en.cause = "rifle"; en.damage(bw, 3.0, bw.pos + Vector3(0, 1.1, 0.3), front, false); en.cause = ""; var dry0: bool = not bw.k.has("wet") and leg_mi.material_override == en._mat
	en.cause = "shotgun"; en.damage(bw, 3.0, bw.pos + Vector3(0, 1.1, 0.3), front, false); en.cause = ""
	var wet_on: bool = float(bw.k.get("wet", 0.0)) == ToyBreak.WET_T and leg_mi.material_override != en._mat and (leg_mi.material_override as StandardMaterial3D).roughness < 0.1 and B.active.has(bw)
	Snd.played.clear(); Snd.listener = bw.pos
	for i in 24: bw.walk += 0.6; B.tick(0.05)
	var squeaks: int = heard.call("toy_squeak")
	for i in 130: B.tick(0.05)
	var dried: bool = float(bw.k.wet) <= 0.0 and leg_mi.material_override == en._mat and not B.active.has(bw)
	var sm: StandardMaterial3D = so.k.mat; var rough0 := sm.roughness; var col0 := sm.albedo_color; B.wet(so); var sol_wet: bool = sm.roughness < 0.1 and sm.albedo_color.g < col0.g
	for i in 150: B.tick(0.05)
	var sol_dry: bool = is_equal_approx(sm.roughness, rough0) and sm.albedo_color.is_equal_approx(col0)
	check("the pump water gun (and no other toy) leaves what it hits wet: a darker, shining skin, drips, a squeak at every step; dry again after seven seconds (a soldier's own plastic, the others' shared skin)",
		dry0 and wet_on and squeaks >= 3 and dried and sol_wet and sol_dry, [dry0, wet_on, squeaks, dried, sol_wet, sol_dry])

	# ---- a soda can: syrup on everyone in its puddle, strings from the lifted foot, bubbles ----
	var bs: Enemies.Foe = pick.call("brick", 12.0, 50.0); var ss: Enemies.Foe = pick.call("soldier", 13.5, 50.0); var far: Enemies.Foe = pick.call("brick", 12.0, 60.0)
	var can_at: Vector3 = (bs.pos + ss.pos) * 0.5; var fl := ToyBreak.flavour(can_at); Snd.played.clear(); Snd.listener = can_at; var ssm: StandardMaterial3D = ss.k.mat; var scol0 := ssm.albedo_color
	B.soda(can_at, 4.0, [bs, ss, far]); var bs_mi := bs.leg_l.get_child(0) as MeshInstance3D
	var sticky: bool = float(bs.k.goo_t) == ToyBreak.GOO_T and str(bs.k.goo) == fl and float(ss.k.goo_t) == ToyBreak.GOO_T and not far.k.has("goo_t") and heard.call("toy_fizz") >= 1
	var stained: bool = (bs_mi.material_override as StandardMaterial3D).albedo_color.is_equal_approx(ToyBreak.skin_col(Color.WHITE, false, fl, 0)) and not ssm.albedo_color.is_equal_approx(scol0)
	bs.leg_l.rotation.x = 0.7; bs.leg_r.rotation.x = 0.0; s0 = fxn._smoke.p.size(); B.tick(0.05)
	var strands: Array = bs.k.get("strands", []); var hip := bs.leg_l.position.y
	var strung: bool = strands.size() == 2 and (strands[0] as Node3D).visible and absf((strands[0] as Node3D).scale.y - (hip - (hip - 0.02) * cos(0.7) - 0.1)) < 0.001 and absf((strands[1] as Node3D).scale.y - 0.02) < 0.001 and is_equal_approx((strands[0] as Node3D).position.y, 0.1)   # (on the rug's top)
	for i in 20: B.tick(0.05)
	var bubbles: bool = fxn._smoke.p.size() > s0 + 4
	for i in 130: B.tick(0.05)
	var clean: bool = float(bs.k.goo_t) <= 0.0 and not bs.k.has("strands") and bs_mi.material_override == en._mat and ssm.albedo_color.is_equal_approx(scol0)
	check("a soda can's syrup (cola brown or grape purple, by where it bursts) is on everyone in its puddle: a sticky skin of its colour, a blob on the floor under each foot and a string up to the foot that is lifted, bubbles and a fizz; gone after seven seconds",
		sticky and stained and strung and bubbles and clean and ToyBreak.GOO_COL.has(fl), [fl, sticky, stained, strung, bubbles, clean])

	# ---- the toy flamethrower's fire: scorched darker the longer it burns, smoke over it ----
	var bf: Enemies.Foe = pick.call("brick", 18.0, 50.0); var bf_mi := bf.leg_l.get_child(0) as MeshInstance3D; en.ignite(bf); s0 = fxn._smoke.p.size(); var hp_f := bf.hp
	for i in 20: en._burns(0.1); B.tick(0.1)
	var scorch_1: bool = str(bf.k.skin) == "s01" and (bf_mi.material_override as StandardMaterial3D).albedo_color.r < 0.7
	for i in 12: en._burns(0.1); B.tick(0.1)
	var scorch_2: bool = str(bf.k.skin) == "s02" and (bf_mi.material_override as StandardMaterial3D).albedo_color.r < 0.4 and (bf_mi.material_override as StandardMaterial3D).roughness > 0.9 and bf.burn_t <= 0.0
	var smoked: bool = fxn._smoke.p.size() > s0 + 20 and B.active.has(bf)
	for i in 40: B.tick(0.1)
	var stays: bool = str(bf.k.skin) == "s02" and not B.active.has(bf) and bf.hp == hp_f - 72.0
	B.burning(ss, ToyBreak.CHAR_T); var sol_black: bool = str(ss.k.skin) == "s03" and ssm.albedo_color.r < scol0.r * 0.2 + 0.04 and ssm.albedo_color.g < scol0.g * 0.2 + 0.04
	check("the toy flamethrower's fire scorches a toy's plastic: darker the longer it burns (one burn of three seconds: two steps of three; held in the fire, black), smoke standing over it while it burns and a while after; the scorch stays, the burn hurts as it did",
		scorch_1 and scorch_2 and smoked and stays and sol_black, [bf.k.skin, scorch_1, scorch_2, smoked, stays, sol_black])

	# ---- a plastic soldier falls stiff on its base; a blast throws it up, turning ----
	var st: Enemies.Foe = pick.call("soldier", -12.0, 56.0); st.leg_l.rotation.x = 0.3; st.arm_r.rotation.x = -1.2; Snd.played.clear(); Snd.listener = st.pos; n0 = B.pieces.size()
	en.damage(st, 1e6, st.pos + Vector3(0, 1.3, 0), Vector3(1, 0, 0), false)
	var toppling: bool = str(st.k.dead) == "topple" and en.dying.has(st) and not en.list.has(st) and B.pieces.size() == n0 + 1 and not bool(st.k.canteen)   # (the blow that fells him knocks his canteen off)
	n0 = B.pieces.size(); run.call(0.25); var up_mid: Vector3 = st.g.global_transform.basis.y.normalized()
	var mid_way: bool = up_mid.x > 0.2 and up_mid.y > 0.5 and is_equal_approx(st.leg_l.rotation.x, 0.3) and is_equal_approx(st.arm_r.rotation.x, -1.2) and absf(st.g.global_transform.origin.y - st.pos.y) < 0.3
	run.call(0.7); var body: ToyBreak.Piece = B.pieces[B.pieces.size() - 1] if B.pieces.size() > n0 else null
	var lying: bool = body != null and not en.dying.has(st) and body.heavy and body.state == ToyBreak.REST and body.filed
	var bb7: AABB = vbox_of.call(body) if body != null else AABB()
	var near7: float = (vbox_of.call(body, st.pos.x, st.pos.x + 0.6) as AABB).position.y - st.pos.y if body != null else INF   # (the edge of his base)
	var far7: float = (vbox_of.call(body, st.pos.x + 0.9) as AABB).position.y - st.pos.y if body != null else INF   # (what met the floor first)
	var rug7 := ToyRoom.rug(st.pos.x, st.pos.z)
	var along_x: bool = bb7.size.x > 1.5 and bb7.size.y < 1.1 and bb7.position.x > st.pos.x - 0.1 and absf(bb7.position.y - st.pos.y - rug7) < 0.03 and absf(near7 - rug7) < 0.03 and absf(far7 - rug7) < 0.03 and float(st.k.lie) > 1.2 and rug7 == 0.1   # (nothing of him under the rug's top, and he rests at both ends)
	var s_back: Enemies.Foe = pick.call("soldier", -12.0, 62.0); var lie_back: float = B.lie_angle(s_back, Vector3(0, 0, -1)); var lie_face: float = B.lie_angle(s_back, Vector3(0, 0, 1))
	ToyArt.pose(s_back.k.rig, ToyArt.aim(0.0, 0.0)); var lie_aim: float = B.lie_angle(s_back, Vector3(0, 0, 1)); ToyArt.pose(s_back.k.rig, ToyArt.stand())   # (aiming as he stood)
	# (on its back its helmet meets the floor just past flat; on its face its head does; aiming, its rifle long before)
	var lies_right: bool = lie_back > PI / 2.0 and lie_back < PI / 2.0 + 0.2 and lie_face > PI / 2.0 and lie_face < PI / 2.0 + 0.3 and lie_aim < PI / 2.0 - 0.2 and lie_aim >= 0.9
	var fused: bool = body != null and meshes.call(body).size() == 2   # (his body's parts one mesh, and his marks)
	check("a plastic soldier that falls topples as it stood, legs and arms unbent, over the edge of its base away from the shot, with a hollow clatter; then it lies there on the edge of its base and whatever of it met the floor first, as one piece, drawn as one mesh (and its marks)",
		toppling and mid_way and lying and along_x and lies_right and fused and heard.call("toy_clatter") >= 1, [toppling, mid_way, up_mid, lying, bb7, near7, far7, st.k.lie, lie_back, lie_face, lie_aim, fused, heard.call("toy_clatter")])
	var sb: Enemies.Foe = pick.call("soldier", -18.0, 56.0); n0 = B.pieces.size(); en.splash(sb.pos + Vector3(-1.2, 0.6, 0), 3.0, 1e6)
	var thrown: Array = B.pieces.slice(n0).filter(func(p): return p.heavy); var tb: ToyBreak.Piece = thrown[0] if thrown.size() > 0 else null
	var up_it_goes: bool = tb != null and str(sb.k.dead) == "thrown" and tb.state == ToyBreak.FLY and tb.v.y > 9.0 and tb.w.length() > 8.0 and tb.v.x > 2.5 and not en.blast
	run.call(0.45); var high: bool = tb != null and tb.n.position.y > sb.pos.y + 3.5
	run.call(6.0); var down_again: bool = tb != null and tb.state == ToyBreak.REST and meshes.call(tb).size() == 2 and (box_of.call(tb) as AABB).size.y < 1.1   # (his body one mesh, and the blast's mark on it)
	check("a blast (anything that hurts by its splash) throws a plastic soldier up and away, turning over and over; it comes down, bounces and lies flat",
		up_it_goes and high and down_again, [sb.k.get("dead"), up_it_goes, high, down_again, meshes.call(tb).size() if tb != null else -1, box_of.call(tb) if tb != null else null])

	# ---- an action figure pops apart at its joints; its head rolls off ----
	var fg: Enemies.Foe = pick.call("figure", -24.0, 50.0); n0 = B.pieces.size(); Snd.played.clear(); Snd.listener = fg.pos; var fg_at := fg.pos
	en.damage(fg, 1e6, fg.pos + Vector3(0, 1.3, 0), Vector3(1, 0, 0), false)
	var parts8: Array = B.pieces.slice(n0); var heads: Array = parts8.filter(func(p): return p.roll > 0.0); var head: ToyBreak.Piece = heads[0] if heads.size() > 0 else null
	var apart: bool = parts8.size() == 7 and heads.size() == 1 and str(fg.k.dead) == "apart" and heard.call("toy_pop") == 1 and parts8.all(func(p): return p.state == ToyBreak.FLY and p.v.y > 1.9) and fg.g.get_child_count() == 0
	run.call(0.1); var foe_gone: bool = not en.dying.has(fg)
	run.call(8.0); var all_down: bool = parts8.all(func(p): return p.state == ToyBreak.REST)
	var rolled: bool = head != null and head.n.position.x - fg_at.x > 1.5 and absf(head.n.position.y - head.half.y - ToyBreak.floor_at(head.n.position.x, head.n.position.y, head.n.position.z)) < 0.06
	check("an action figure's joints pop and it is seven pieces flying apart (head, body, two arms, two legs, cape); they fall and lie flat, and the head rolls on the way the shot went",
		apart and foe_gone and all_down and rolled, [parts8.size(), heads.size(), apart, foe_gone, all_down, head.n.position - fg_at if head != null else null])
	var wall_x := Phys.HALF - 0.15; var ball := B.make("tf_headd62828", [[0.22, 0.25, 0.24, 0, 0, 0, "e0b895"]], Transform3D(Basis.IDENTITY, Vector3(wall_x - 2.0, 0.14, 62.0)), Vector3(6.0, 0.0, 0.0), Vector3.ZERO)
	ball.roll = 0.13; run.call(0.5); var struck_wall: bool = ball.n.position.x > wall_x - 0.6 and ball.v.x <= 0.0 and absf(ball.v.x) < 1.0
	run.call(4.0); var stops: bool = ball.state == ToyBreak.REST and ball.n.position.x > wall_x - 1.2
	check("a rolling head that reaches a wall stops against it", struck_wall and stops, [ball.n.position, ball.v, ball.state])

	# ---- a wind-up robot: the key runs wild, three whirls, a black puff as its face goes out, over on its side, a wheel rolling away ----
	var cw: Enemies.Foe = pick.call("rc", 0.0, 58.0); cw.yaw = 0.5; cw.g.rotation.y = 0.5; n0 = B.pieces.size(); Snd.played.clear(); Snd.listener = cw.pos; var key_z := cw.head.rotation.z; var hp_pl := pl.hp
	en.damage(cw, 1e6, cw.pos + Vector3(0, 1.1, 0), Vector3(0, 0, 1), false)
	var wild: bool = str(cw.k.dead) == "haywire" and heard.call("toy_unwind") == 1 and heard.call("toy_boom") == 1 and en.dying.has(cw) and str(cw.k.bot.face) == "wow" and not (cw.k.bot.bomb as Node3D).visible
	var turned := 0.0; var last_yaw := 0.5
	for i in 34:
		run.call(1.0 / 30.0); var yy: float = cw.g.global_transform.basis.get_euler().y; turned += wrapf(yy - last_yaw, -PI, PI); last_yaw = yy
	var whirled: bool = absf(turned - TAU * 3.0) < 0.4 and cw.head.rotation.z < key_z - 20.0 and heard.call("toy_puff") == 0 and en.dying.has(cw)
	run.call(1.0); var after9: Array = B.pieces.slice(n0); var wheels: Array = after9.filter(func(p): return p.roll > 0.0); var wrecks: Array = after9.filter(func(p): return p.heavy)
	var wreck: ToyBreak.Piece = wrecks[0] if wrecks.size() > 0 else null; var wheel: ToyBreak.Piece = wheels[0] if wheels.size() > 0 else null
	var cw_tilt: float = cw.g.global_transform.basis.y.normalized().angle_to(Vector3.UP); var cw_lie := float(cw.k.lie); var cw_uv2 := 0; var cw_low := INF
	for cw_mi: MeshInstance3D in (meshes.call(wreck) if wreck != null else []):
		var cw_a: Array = (cw_mi.mesh as ArrayMesh).surface_get_arrays(0)
		if cw_a[Mesh.ARRAY_TEX_UV2] != null and (cw_a[Mesh.ARRAY_TEX_UV2] as PackedVector2Array).size() == (cw_a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size(): cw_uv2 += 1
	if wreck != null: cw_low = (box_of.call(wreck) as AABB).position.y - ToyBreak.floor_at(cw.pos.x, cw.pos.y + 0.5, cw.pos.z)
	var over: bool = not en.dying.has(cw) and heard.call("toy_puff") == 1 and str(cw.k.bot.face) == "dead" and wreck != null and cw.g.get_parent() == wreck.n and wreck.state == ToyBreak.REST and int(cw.k.step) == 2
	var lies: bool = over and meshes.call(wreck).size() == 2 and cw_uv2 == 2 and cw_lie >= 1.0 and cw_lie <= PI / 2.0 and absf(cw_tilt - cw_lie) < 0.03 and cw_low > -0.1
	run.call(7.0); var cw_w_at: Vector3 = wheel.n.position if wheel != null else Vector3.ZERO
	var wheel_off: bool = wheel != null and wheel.kind == "metal" and wheel.state == ToyBreak.REST and Vector2(cw_w_at.x - cw.pos.x, cw_w_at.z - cw.pos.z).length() > 1.5 and cw_w_at.y < ToyBreak.floor_at(cw_w_at.x, cw_w_at.y, cw_w_at.z) + 0.15
	check("a broken wind-up robot's battery bursts as before; then its key runs wild, it whirls three times round on its treads where it stands (its face startled), puffs black smoke as its face goes out, tips over onto its side as far as what stands out of it lets it and lies there as two meshes (its paint and its clear cover, its art kept), and the front wheel of the side that came up rolls away and falls flat",
		wild and whirled and over and lies and wheel_off and pl.hp == hp_pl, [wild, turned / TAU, whirled, over, lies, cw_lie, cw_tilt, cw_uv2, cw_low, wheel_off, cw_w_at.y - ToyBreak.floor_at(cw_w_at.x, cw_w_at.y, cw_w_at.z)])

	# ---- a brick figure comes apart into its bricks; they lie about and rattle underfoot ----
	var bx: Enemies.Foe = pick.call("brick", -24.0, 58.0); n0 = B.pieces.size(); Snd.played.clear(); Snd.listener = bx.pos
	en.damage(bx, 1e6, bx.pos + Vector3(0, 1.1, 0), Vector3(0, 0, 1), false)
	var bricks: Array = B.pieces.slice(n0)
	var shattered: bool = bricks.size() == 14 and heard.call("toy_crumble") == 1 and not bx.g.visible and bricks.all(func(p): return p.kind == "brick" and p.state == ToyBreak.FLY)
	run.call(7.0); var lie: bool = bricks.all(func(p): return p.state == ToyBreak.REST and p.filed and p.n.position.y - ToyBreak.floor_at(p.n.position.x, p.n.position.y, p.n.position.z) < 0.2) and not en.dying.has(bx)
	var q10: ToyBreak.Piece = bricks[1]; var q_at := q10.n.position
	pl.pos = Vector3(q_at.x - 0.1, 0.0, q_at.z); pl.grounded = true; pl.out = false; pl.vel = Vector3.ZERO; Snd.played.clear(); B.tick(1.0 / 30.0); var still_quiet: bool = q10.state == ToyBreak.REST and heard.call("toy_rattle") == 0
	pl.vel = Vector3(3.0, 0.0, 0.0); B.tick(1.0 / 30.0); var kicked: bool = q10.state == ToyBreak.FLY and q10.v.x > 0.5 and heard.call("toy_rattle") == 1 and not q10.filed
	pl.pos = Vector3(52.0, 0.0, 62.0); pl.vel = Vector3.ZERO; run.call(3.0)
	var q11: ToyBreak.Piece = bricks[2]; var walker: Enemies.Foe = pick.call("soldier", q11.n.position.x - 1.5, q11.n.position.z); walker.pos = Vector3(q11.n.position.x - 1.2, 0.0, q11.n.position.z)
	B._tread_t = 0.0; B.tick(0.02); walker.pos = Vector3(q11.n.position.x - 0.1, 0.0, q11.n.position.z); B._tread_t = 0.0; B.tick(0.02); var toy_kicks: bool = q11.state == ToyBreak.FLY
	check("a brick figure that falls is all its bricks at once (head, two of the body, arms, hands, the legs in two each, its gun, the hat and cape it still wore: fourteen), scattering with a clatter; they lie where they stop, and rattle and skip away when you or a toy walk over them (not while you stand)",
		shattered and lie and still_quiet and kicked and toy_kicks, [bricks.size(), shattered, lie, still_quiet, kicked, toy_kicks])

	# ---- no more lying about than the limit; gone after their time ----
	B.clear(); en.phone = true; var spare := [[0.2, 0.37, 0.24, 0, 0, 0, "24272c"]]
	for i in 60: B.make("tbp_leg", spare, Transform3D(Basis.IDENTITY, Vector3(-30.0 + i * 0.2, 3.0, 44.0)), Vector3.ZERO, Vector3.ZERO, "brick")
	var capped_phone: bool = live.call() == ToyBreak.CAP_PHONE and B.cap() == ToyBreak.CAP_PHONE
	en.phone = false; B.clear()
	for i in 100: B.make("tbp_leg", spare, Transform3D(Basis.IDENTITY, Vector3(-30.0 + i * 0.2, 3.0, 44.0)), Vector3.ZERO, Vector3.ZERO, "brick")
	var capped: bool = live.call() == ToyBreak.CAP; run.call(0.3); var freed: bool = B.pieces.size() == ToyBreak.CAP
	run.call(3.0); var old: ToyBreak.Piece = B.pieces[0]; old.age = ToyBreak.LIFE + 0.1; B.sweep_t = 99.0; B.tick(0.02); var going: bool = old.state == ToyBreak.GOING and not old.filed
	run.call(0.4); var gone: bool = not B.pieces.has(old)
	# many falling in the same moment: the first few break apart, the rest go in a burst of specks
	B.clear(); B.tick(0.02); var fallen := 0; var bursts0: int = B.stats.bursts; var before_many: int = en.list.size()
	for e in en.list.duplicate():
		if e.type == "brick" and e.alive: e.g.visible = true; en.damage(e, 1e6, e.pos + Vector3(0, 1.1, 0), Vector3(0, 0, 1), false); fallen += 1
	var burst: bool = fallen >= 10 and B.pieces.size() >= ToyBreak.BURST and B.pieces.size() < ToyBreak.BURST + 14 and int(B.stats.bursts) - bursts0 == fallen - 3 and en.list.size() == before_many - fallen
	run.call(0.2); var none_left: bool = en.dying.is_empty()
	check("no more than 84 pieces lie about at once (44 on a phone): the oldest makes room for a new one; a piece nobody clears away shrinks and is gone after 36 seconds; and when many fall in the same moment only the first few break apart (forty pieces' worth), the rest go in a burst of specks",
		capped_phone and capped and freed and going and gone and burst and none_left, [capped_phone, live.call(), freed, going, gone, fallen, B.pieces.size(), burst, none_left])

	# ---- clearing up: the claw in the open, the broom's shadow under the bed ----
	B.clear(); var open_at: Vector3 = spot.call(-8.0, 46.0); var sweeps0: int = B.stats.sweeps
	for i in 5: B.make("tbp_leg", spare, Transform3D(Basis.IDENTITY, open_at + Vector3((i % 3) * 0.5 - 0.5, 0.4, floorf(i / 3.0) * 0.5)), Vector3.ZERO, Vector3.ZERO, "brick")
	run.call(2.0); B.sweep_t = 0.5; run.call(2.0); var waits: bool = B.lying() == 5 and B.sweep_t == 0.5 and B.claw.is_empty() and B.broom.is_empty()
	B.sweep_t = 99.0
	for i in 4: B.make("tbp_leg", spare, Transform3D(Basis.IDENTITY, open_at + Vector3(i * 0.5 - 0.7, 0.4, 1.2)), Vector3.ZERO, Vector3.ZERO, "brick")
	run.call(2.0); var nine: bool = B.lying() == 9; var heap = B.pile()
	B.sweep_t = 0.02; Snd.played.clear(); Snd.listener = open_at; B.tick(0.05)
	var comes: bool = not B.claw.is_empty() and B.broom.is_empty() and heard.call("toy_crane") == 1 and heap != null and (heap as Vector3).distance_to(open_at) < 1.5 and B.sweep_t == ToyBreak.SWEEP_EVERY and int(B.stats.sweeps) == sweeps0 + 1
	run.call(ToyBreak.CLAW_DOWN + ToyBreak.CLAW_GRAB * 0.6); var held: int = B.pieces.filter(func(p): return p.state == ToyBreak.HELD).size()
	run.call(ToyBreak.CLAW_GRAB + ToyBreak.CLAW_UP + 0.2); var taken: bool = B.pieces.is_empty() and B.claw.is_empty() and B.cells.is_empty()
	check("with eight or more pieces lying about the fullest corner is cleared every quarter of a minute (with fewer nothing comes): in the open a toy claw comes down its cable, closes on everything within five metres and carries it off",
		waits and nine and comes and held == 9 and taken, [waits, nine, comes, held, taken])
	var bed_at := Vector3(30.0, 0.0, 2.0)
	for i in 9: B.make("tbp_leg", spare, Transform3D(Basis.IDENTITY, bed_at + Vector3((i % 3) * 0.5, 2.5, floorf(i / 3.0) * 0.5)), Vector3.ZERO, Vector3.ZERO, "brick")   # (dropped onto whatever lies there)
	B.sweep_t = 99.0; run.call(3.0); var under: bool = B.lying() == 9 and Phys.ceil_at(bed_at.x, 2.0, bed_at.z, 0.8, 1.0) < 9.0
	B.sweep_t = 0.02; Snd.played.clear(); Snd.listener = bed_at; B.tick(0.05); var sweeps: bool = not B.broom.is_empty() and B.claw.is_empty() and heard.call("toy_sweep") == 1
	run.call(ToyBreak.BROOM_T + 0.6); var swept: bool = B.pieces.is_empty() and B.broom.is_empty()
	check("under something low (the bed) it is the shadow of a broom that sweeps through, and what it passes over goes with it",
		under and sweeps and swept, [under, sweeps, swept, B.pieces.size()])

	# ---- nothing here takes from the game's own random numbers ----
	Store.settings.toyMode = "sweep"; gm.begin(9); pl.chute = false; pl.reset(52.0, 62.0, 0.0); B.rng.seed = 5
	seed(4242); var want := [randf(), randf(), randf()]; seed(4242)
	var fall := func(e: Enemies.Foe, d: Vector3) -> void: e.alive = false; en.list.erase(e); en.dying.push_back(e); B.fell(e, false, d, true)   # (as Enemies.kill, without its own sounds)
	var r_so: Enemies.Foe = pick.call("soldier", -12.0, 50.0); var r_s2: Enemies.Foe = pick.call("soldier", -15.0, 50.0); var r_fg: Enemies.Foe = pick.call("figure", -6.0, 50.0); var r_rc: Enemies.Foe = pick.call("rc", 0.0, 50.0); var r_bk: Enemies.Foe = pick.call("brick", 6.0, 50.0)
	for e: Enemies.Foe in [r_so, r_s2, r_fg, r_rc, r_bk]:
		B.struck(e, e.pos + Vector3(0, 1.2, 0.3), front, false, 50.0); B.struck(e, e.pos + Vector3(0, 1.7, 0.1), front, true, 5.0)
		B.wet(e); B.goo(e, "cola"); B.burning(e, 1.5)
	run.call(1.0); B.soda(r_bk.pos, 4.0, [r_bk, r_fg]); B.goo_feet(pl.pos, "grape", 0.5); B.pack(Vector3(10, 0, 50), Vector3(0, 0, 1), "us", true)
	fall.call(r_so, Vector3(1, 0, 0)); en.blast = true; fall.call(r_s2, Vector3(1, 0, 0)); en.blast = false; fall.call(r_fg, Vector3(1, 0, 0)); fall.call(r_rc, Vector3(1, 0, 0)); fall.call(r_bk, Vector3(1, 0, 0))
	run.call(4.0); pl.pos = Vector3(6.0, 0.0, 50.0); pl.grounded = true; pl.vel = Vector3(3, 0, 0); run.call(1.0); B.sweep_t = 0.0; run.call(3.0)
	var got := [randf(), randf(), randf()]
	check("the breakages take nothing from the game's own random numbers (hits, soakings, falls of every kind, treading, the package, the claw: the next numbers are the ones that would have come), so a fight goes as it went without them",
		got == want and int(B.stats.sweeps) > sweeps0 + 1 and int(B.stats.pieces) > 30, [got, want, B.stats])

	# ---- a team mode: toys and you come back out of a package; ours break as theirs do; a toy's water gun wets you ----
	Store.settings.toyMode = "rush"; gm.begin(9); pl.chute = false; pl.invuln = 1e9; var tm: ToyMatch = gm.tm; B.rng.seed = 3; Snd.played.clear()
	var foe: Enemies.Foe = tm.units("them")[0]; en.damage(foe, 1e6, foe.pos + Vector3(0, 1.2, 0), Vector3(0, 0, 1), false)
	var qn: int = tm.queue.size(); tm.queue[qn - 1].t = 0.01; var packs0: int = B.stats.packs; var n_them: int = en.list.size(); Snd.listener = tm.mode.spawn_at("them", "")
	tm.update(0.02); var back: Enemies.Foe = en.list[en.list.size() - 1]
	var packed: bool = en.list.size() == n_them + 1 and B.packs.size() == 1 and int(B.stats.packs) == packs0 + 1 and (B.packs[0].n as Node3D).position == back.pos and not bool(B.packs[0].mine) and heard.call("toy_rip") == 1
	var back_at := back.pos; B.tick(0.5); var hv: Array = B.packs[0].halves if B.packs.size() == 1 else [null, null]
	var opens: bool = B.packs.size() == 1 and (hv[0] as Node3D).rotation.y < -1.0 and (hv[1] as Node3D).rotation.y > 1.0 and back.pos == back_at
	for i in 12: B.tick(0.1)
	var pack_gone: bool = B.packs.is_empty()
	tm.player_down("dead", 0.05); Snd.played.clear(); Snd.listener = tm.mode.spawn_at("us", "player") + Vector3(0, 1.6, 0); tm.update(0.1); var p_back := pl.pos
	var mine: bool = not pl.out and B.packs.size() == 1 and bool(B.packs[0].mine) and (B.packs[0].n as Node3D).position == pl.pos and heard.call("toy_rip") == 1 and pl.shake >= 0.25
	for i in 16: B.tick(0.1)
	check("in a team mode whoever comes back to his base (a toy of either side, or you) comes out of a package: a card behind and clear plastic round him that tears down the middle and swings away in two halves; nobody is held or moved by it",
		packed and opens and pack_gone and mine and pl.pos == p_back and B.packs.is_empty(), [packed, opens, pack_gone, mine])
	var al: Enemies.Foe = tm.allies[0]; al.g.visible = true; tm.hurt_ally(al, 5.0, al.pos + Vector3(0, 1.0, 4.0), al.pos + Vector3(0, 1.3, 0.3), false); var ally_marked: bool = al.k.has("marks")
	tm.hurt_ally(al, 1e6, al.pos + Vector3(0, 1.0, 4.0), al.pos + Vector3(0, 1.3, 0.3), false); var ally_topples: bool = str(al.k.get("dead", "")) == "topple" and en.dying.has(al)
	var al2: Enemies.Foe = tm.allies[0]; al2.g.visible = true; pr.clear()
	pr.bullet(al2.pos + Vector3(0, 1.0, 3.0), al2.pos + Vector3(0, 1.0, 0), 60.0, 2.0, 0.0, "them", "smg")
	for i in 12: pr.update(1.0 / 60.0)
	var no_wet: bool = not al2.k.has("wet") and al2.hp < al2.max_hp
	pr.bullet(al2.pos + Vector3(0, 1.0, 3.0), al2.pos + Vector3(0, 1.0, 0), 60.0, 2.0, 0.0, "them", "shotgun")
	for i in 12: pr.update(1.0 / 60.0)
	var ally_wet: bool = float(al2.k.get("wet", 0.0)) > 0.0 and en.cause == ""
	check("our own soldiers break as theirs do: marked where they are hit, toppling when they fall, and soaked by an action figure's water gun (not by its other guns)", ally_marked and ally_topples and no_wet and ally_wet, [ally_marked, ally_topples, no_wet, ally_wet])
	var soaked := [0]; pr.on_wet = func() -> void: soaked[0] += 1
	pr.clear(); pl.out = false; pr.bullet(pl.pos + Vector3(0, 1.2, -3.0), pl.pos + Vector3(0, 1.2, 0), 60.0, 1.0, 0.0, "them", "smg")
	for i in 12: pr.update(1.0 / 60.0)
	var dry_hit: bool = soaked[0] == 0
	pr.bullet(pl.pos + Vector3(0, 1.2, -3.0), pl.pos + Vector3(0, 1.2, 0), 60.0, 1.0, 0.0, "them", "shotgun")
	for i in 12: pr.update(1.0 / 60.0)
	var M := HudMain.new(); M.game = gm; M.player = pl; M.guns = g; M.enemies = en; M.world = w; M.proj = pr; M.cam = cam
	var H := Hud.new(); H.m = M; var T: ToyHud = H.toy; T.m = M; T.reset(); T.splash()
	var four: bool = T.drops.size() == 4 and T.wet_t == ToyHud.WET and T.drops.all(func(d): return minf(minf(d.p.x, 1.0 - d.p.x), minf(d.p.y, 1.0 - d.p.y)) < 0.131)
	T.update(0.2); var rg := DrawRec.new(); T.glass(rg, rg.size, false); var y_was: float = T.drops[0].p.y; T.update(0.2)
	var drawn: bool = rg.spr_of("drop") == 8 and rg.spr_of("disc") == 4 and rg.texts.is_empty() and rg.polys == 0 and T.drops[0].p.y > y_was
	for i in 7: T.splash()
	var capped_d: bool = T.drops.size() == ToyHud.DROPS
	for i in 60: T.update(0.1)
	var dried_d: bool = T.drops.is_empty() and T.wet_t > 0.0
	for i in 20: T.update(0.1)
	check("a toy's water gun that hits you (and no other gun) puts water on the glass: four drops a hit at the screen's edges, each two shapes and a glint off the sheet, running down and gone in a few seconds, 26 at most; your shoes squeak for seven seconds",
		dry_hit and soaked[0] == 1 and four and drawn and capped_d and dried_d and T.wet_t == 0.0, [dry_hit, soaked[0], four, drawn, capped_d, dried_d])

	# ---- the bedtime mode's can: its puddle is the soda's colour, and whoever stands in it is sticky ----
	Store.settings.toyMode = "freeze"; gm.begin(9); pl.chute = false; pl.invuln = 1e9; tm = gm.tm; var fm = tm.mode
	var u9: Enemies.Foe = tm.units("them")[0]; u9.g.visible = true; var burst_at := Vector3(u9.pos.x + 0.5, u9.pos.y, u9.pos.z); fm._burst(burst_at)
	var pud: Dictionary = fm.puddles[fm.puddles.size() - 1]; var flav := ToyBreak.flavour(burst_at)
	var puddle: bool = str(pud.fl) == flav and float(u9.k.get("goo_t", 0.0)) == ToyBreak.GOO_T and str(u9.k.goo) == flav
	var u10: Enemies.Foe = tm.units("them")[1]; u10.pos = burst_at + Vector3(1.0, 0, 1.0); fm._puddles(0.02); var walks_in: bool = float(u10.k.get("goo_t", 0.0)) == ToyBreak.GOO_T and float(u10.k.slip_t) > 0.0
	check("bedtime's soda can: the puddle is the soda's colour, everyone in it when it bursts is sticky with it, and so is whoever walks into it after (and slides, as before)", puddle and walks_in, [flav, puddle, walks_in])

	# ---- other stages: nothing of this ----
	gm.begin(1); var th = en.list[0]; th.g.visible = true; en.damage(th, 1e6, th.pos + Vector3(0, 1.2, 0), Vector3(0, 0, 1), false)
	for i in 20: en.update_dying(1.0 / 30.0); en.toys.tick(1.0 / 30.0)
	check("in the other stages nothing breaks: someone who falls tips over as ever, no piece is made, and the toy room's leavings are cleared when a stage begins",
		not th.k.has("dead") and absf(absf(th.g.rotation.x) - 1.45) < 0.01 and B.pieces.is_empty() and B.root == null and not B.on(), [th.k.has("dead"), th.g.rotation.x, B.pieces.size()])
	Store.save = save0; Store.settings = set0; Snd.keep_log = log0; Snd.played.clear(); en.fx = fx0; pr.fx = pfx0; pr.on_wet = wet0; pl.invuln = 0.0; gm.begin(1)

# ---------------- stage 6-1: the elves' Silverwood ----------------
## the whole fight for a while on stage 6-1, as the game's frame runs it
func _wood_tick(gm: Game, en: Enemies, pl: Player, g: Guns, pr: Proj, w: World, cam: Camera3D, sec: float, lt = null) -> void:
	for i in roundi(sec * 30.0):
		pl.update(1.0 / 30.0, cam, 0.0); w.wood.update(1.0 / 30.0, pl); g.update(1.0 / 30.0); en.update(1.0 / 30.0, 0.0); pr.update(1.0 / 30.0)
		if lt != null: lt.update(1.0 / 30.0)
		gm.update(1.0 / 30.0)

## a walk along waypoints with your own size and step (Player.R, HEIGHT; a step up of half a metre on the ground): [got there, where it ended]
func _wood_walk(p: Vector3, pts: Array, speed := 5.4) -> Array:
	var vy := 0.0; var grounded := true; var dt := 1.0 / 60.0
	for i in pts.size():
		var to := Vector2(pts[i][0], pts[i][1]); var t := 0.0; var best := 1e9; var best_t := 0.0
		while true:
			var d := to - Vector2(p.x, p.z); var dist := d.length()
			if dist < 0.25: break
			if dist < best - 0.02: best = dist; best_t = t
			if t - best_t > 2.5: return [false, p]
			var dir := d / dist
			p = Phys.move_xz(p, dir.x * speed * dt, dir.y * speed * dt, Player.R, Player.HEIGHT, 0.5 if grounded else 0.2)[0]
			var gy := Phys.ground_at(p.x, p.y, p.z, Player.R)
			vy -= 19.0 * dt; p.y += vy * dt
			if p.y <= gy: p.y = gy; vy = 0.0; grounded = true
			elif p.y > gy + 0.05: grounded = false
			t += dt
	return [true, p]

## nobody on the map but those a check puts there
func _wood_alone(en: Enemies) -> void:
	for e in en.list.duplicate(): en.vanish(e)
	en.folk.dealt.clear(); en.folk.sent.clear()

func _wood_elf(en: Enemies, type: String, x: float, y: float, z: float, perch := true) -> Enemies.Foe:
	var e := en.spawn(type, x, z, {"y": y, "yaw": -PI / 2.0, "post": {"x": x, "y": y, "z": z, "perch": perch}})
	e.lod = 0.0; e.los_t = 0.0; return e

## your health in the wood, set for a check: in 6-1's swap mode it is your fighter's (the four peoples' one health), the
## player only showing it, so both are set
func _wood_hp(gm: Game, pl: Player, v: float) -> void:
	pl.hp = v
	if gm.rm != null and gm.rm.me != null: gm.rm.me.hp = v

func _elf_wood(gm: Game, en: Enemies, pl: Player, g: Guns, pr: Proj, w: World, cam: Camera3D, fxn: Fx, lt) -> void:
	reset_test_state(); seed(610)
	var save0: Dictionary = Store.save
	gm.begin(10); var W: ElfWood = w.wood; var fk: Folk = en.folk; var T := ElfWood.TC
	# ---- the stage and its map ----
	var kinds := {}
	for e in en.list: kinds[e.type] = int(kinds.get(e.type, 0)) + 1
	check("stage 6-1 is the elves' Silverwood: a strip seven times as long as it is wide (308 m by 44), walked from the west end, where you start on a terrace facing east, to the Archmage's tower at the east end; a ravine across it; 60 elves at their posts (32 crossbows, 13 blade dancers, 9 longbows, 6 mages) and the Archmage",
		World.stage_kind(10) == "wood" and W != null and absf((ElfWood.X1 - ElfWood.X0) / (2.0 * ElfWood.WZ) - 7.0) < 1e-6 and Phys.HALF == ElfWood.HALF and absf(pl.pos.x - (ElfWood.X0 + 8.0)) < 0.01 and absf(pl.pos.y - ElfWood.START_Y) < 0.01
		and absf(-sin(pl.yaw) - 1.0) < 1e-6 and Phys.floor_y(67.0, 10.0) == ElfWood.PIT_Y and Phys.floor_y(40.0, 10.0) == 0.0 and gm.goal == 61 and en.list.size() == 61
		and kinds == {"elf_ranger": 32, "elf_blade": 13, "elf_sniper": 9, "elf_mage": 6, "archmage": 1} and gm.boss != null and gm.boss.type == "archmage" and absf(gm.boss.pos.y - ElfWood.T_F3) < 0.01, [kinds, pl.pos])
	check("no crate there holds a potion: the only things to break are the five gravity-spore puffballs, and nothing else on the map is a crate",
		w.crates.size() == 5 and w.crates.all(func(c): return c.get("puff", false)) and W.puffs.size() == 5 and lt.list.is_empty(), w.crates.size())
	var ring := func(r: float, deg0: float, deg1: float, n: int) -> Array:
		var out := []
		for i in n + 1: var a := deg_to_rad(lerpf(deg0, deg1, float(i) / n)); out.push_back([T.x + cos(a) * r, T.y + sin(a) * r])
		return out
	var f1: Array = [[T.x - 15.0, 0.0]]; f1.append_array(ring.call(10.0, 180.0, -178.0, 72))
	var routes := [
		["the terrace's north stair to the path", Vector3(-146, 3, 0), [[-140, -10], [-128, -10], [-120, 0]], 0.0],
		["the terrace's south stair", Vector3(-146, 3, 0), [[-140, 10], [-128, 10], [-120, 0]], 0.0],
		["the path to the moonwell's pond", Vector3(-120, 0, 0), [[-108, -2], [-90, 2.5], [-70, -1], [-44, 0], [-31, 0], [-22, 0]], 0.5],
		["the plank stair to the first deck", Vector3(-22, 0.5, 0), [[-13, 0], [-2, 13], [0.0, 13], [7.6, 13], [7.6, 15.4]], 8.0],
		["the south decks and their bridges", Vector3(7.6, 8, 15.4), [[12.4, 15.4], [12.4, 13], [27.6, 13], [27.6, 15.4], [32.4, 15.4], [32.4, 13], [45.6, 13], [45.6, 15.4]], 8.0],
		["the bridge across to the north decks", Vector3(27.6, 8, 15.4), [[27.6, 10.6], [30, 10.6], [30, -10.6], [32.4, -10.6]], 8.0],
		["the north decks over the ravine to the crags", Vector3(32.4, 8, -10.6), [[32.4, -13], [45.6, -13], [45.6, -10.6], [50.4, -10.6], [50.4, -13], [64.6, -13], [64.6, -10.6], [69.4, -10.6], [69.4, -13], [83.6, -13], [83.6, -10.6], [88.4, -10.6], [88.4, -13], [92, -13]], 7.0],
		["the crags' two tops", Vector3(92, 7, -13), [[94, -17], [101, -17], [104, -14]], 9.0],
		["the gate, the crystal bridge, the gate", Vector3(20, 0, 1), [[46, 0], [53, 0], [81, 0], [88, 0], [100, -3]], 0.0],
		["the west stair down into the ravine", Vector3(48, 0, 15), [[51.5, 15], [63, 15], [64, 8.5]], -6.0],
		["the east stair up out of it", Vector3(64, -6, 10), [[70, -10], [71.5, -15], [83, -15], [86, -8]], 0.0],
		["the hill of terraces to the round stone", Vector3(84, 0, 4), [[83, 9.5], [88.7, 9.5], [88.7, 13.3], [93.7, 13.3], [93.7, 16.9], [98.6, 16.9], [102, 16.5]], 10.42],
		["the plank bridge to the library", Vector3(102, 10.42, 16.5), [[105, 10.8], [121, 10.8], [124.5, 9.0]], 10.0],
		["the tower's first flight", Vector3(112, 0, 0), f1, 10.0],
		["the gallery round to the east", Vector3(T.x - 12.0, 10, 0.5), ring.call(12.0, 180.0, 0.0, 36), 10.0],
		["the second flight to the observatory", Vector3(T.x + 9.3, 10, 0), ring.call(9.3, 0.0, -355.0, 72), 20.0],
		["round the great sphere", Vector3(T.x - 5.0, 20, 0), ring.call(5.0, 180.0, -180.0, 36), 20.0]]
	var walk_bad := []
	for r: Array in routes:
		var res := _wood_walk(r[1], r[2]); var at: Vector3 = res[1]
		if not res[0] or absf(at.y - float(r[3])) > 0.35: walk_bad.push_back("%s: ended (%.1f, %.2f, %.1f)" % [r[0], at.x, at.y, at.z])
	check("every way of the map can be walked with your own size and step: the terrace's stairs, the path, the plank stair and the decks and bridges in the boughs, the gates and the crystal bridge, the stairs into and out of the ravine, the crags, the hill, the plank bridge, the tower's two flights round its outside, its gallery and its top (17 ways)",
		walk_bad.is_empty() and routes.size() == 17, walk_bad)
	var post_bad := []
	for e in en.list:
		if absf(Phys.ground_at(e.pos.x, e.pos.y + 0.3, e.pos.z, e.R) - e.pos.y) > 0.3 or Phys.collide_at(e.pos.x, e.pos.y + 0.05, e.pos.z, e.R, e.H) != null: post_bad.push_back("%s (%.1f, %.1f, %.1f)" % [e.type, e.pos.x, e.pos.y, e.pos.z])
	check("every elf stands on something and inside nothing; eight of them up on the decks in the boughs, eight on the tower's stair and gallery, the Archmage on top", post_bad.is_empty() and en.list.filter(func(e): return absf(e.pos.y - ElfWood.TOP) < 0.01 and e.pos.x < 90.0).size() == 8
		and en.list.filter(func(e): return Vector2(e.pos.x - T.x, e.pos.z - T.y).length() < ElfWood.T_DECK + 0.5).size() == 9, [post_bad, en.list.filter(func(e): return Vector2(e.pos.x - T.x, e.pos.z - T.y).length() < ElfWood.T_DECK + 0.5).size()])
	# a deck's floor is planks with gaps: a shot straight down between two planks goes through to the ground, one on a plank stops there
	var dk := Vector2(30.0, -13.0); var pw := 2.0 * ElfWood.DK / 8.0; var gap_z := dk.y - ElfWood.DK + 2.0 * pw
	var through := Phys.raycast_static(Vector3(dk.x + 2.4, 12.0, gap_z), Vector3.DOWN, 20.0); var through_t := Phys.rh_t
	var on_plank := Phys.raycast_static(Vector3(dk.x + 2.4, 12.0, gap_z + pw * 0.5), Vector3.DOWN, 20.0); var plank_t := Phys.rh_t
	check("a deck in the boughs is eight planks with gaps between them: a shot straight down through a gap reaches the ground, one on a plank stops at the deck (8 m up); you stand on it all the same",
		W.decks.size() == 8 and through and absf(through_t - 12.0) < 0.01 and on_plank and absf(plank_t - 4.0) < 0.01 and absf(Phys.ground_at(dk.x + 2.4, 8.5, gap_z, Player.R) - ElfWood.TOP) < 0.01, [through, through_t, plank_t])
	check("the tower: a core nothing walks through, the gallery (the library) 10 m up three quarters of the way round it, the observatory 20 m up, the great sphere's foot in its middle; the pavilion over the moonwell has a roof",
		Phys.collide_at(T.x, 5.0, T.y, 0.3, 1.7) != null and absf(Phys.ground_at(T.x + 12.0, 12.0, T.y, 0.3) - 10.0) < 0.01 and absf(Phys.ground_at(T.x - 5.0, 22.0, T.y, 0.3) - 20.0) < 0.01
		and Phys.ground_at(T.x + cos(deg_to_rad(-135.0)) * 12.5, 12.0, T.y + sin(deg_to_rad(-135.0)) * 12.5, 0.3) < 9.0 and absf(Phys.ground_at(ElfWood.WELL.x, 9.0, ElfWood.WELL.z, 0.3) - 6.5) < 0.01)
	# ---- what the place does ----
	_wood_alone(en); pl.reset(ElfWood.WIND[0] + 10.0, 0.0, -PI / 2.0); pl.invuln = 0.0
	_wood_tick(gm, en, pl, g, pr, w, cam, 0.2); var wind_on := pl.slow_mul
	pl.pos = Vector3(-60.0, 0.0, 0.0); _wood_tick(gm, en, pl, g, pr, w, cam, 2.0); var wind_after := pl.slow_mul
	_wood_tick(gm, en, pl, g, pr, w, cam, 2.5); var wind_gone := pl.slow_mul
	pl.pos = Vector3(ElfWood.WIND[0] + 10.0, 0.0, ElfWood.WIND[2] + 2.0); _wood_tick(gm, en, pl, g, pr, w, cam, 0.2); var wind_beside := pl.slow_mul
	check("the wind path (the first 35 m past the terrace): on its circles you are 30% faster on your feet, and for four seconds after you leave them; not beside it",
		absf(wind_on - 1.3) < 1e-6 and absf(wind_after - 1.3) < 1e-6 and wind_gone == 1.0 and wind_beside == 1.0 and absf(ElfWood.WIND[1] - ElfWood.WIND[0] - 35.0) < 0.01, [wind_on, wind_after, wind_gone, wind_beside])
	# the moonwell
	pl.reset(ElfWood.WELL.x, ElfWood.WELL.z + 0.5, -PI / 2.0); pl.pos.y = ElfWood.WELL.y; _wood_hp(gm, pl, 400.0)
	_wood_tick(gm, en, pl, g, pr, w, cam, 2.0); var well_hp := pl.hp; var mist_2s := W.mist; var hid_2s := W.hides(pl, 20.0)
	_wood_tick(gm, en, pl, g, pr, w, cam, 4.5); var mist_on := W.mist; var hid_far := W.hides(pl, 20.0); var hid_near := W.hides(pl, 8.0)
	var air_in := w.air_k(); var air_d: float = float(w.fog_mat.get_shader_parameter("density")); var air_c: Vector3 = w.fog_mat.get_shader_parameter("disp")
	g.shots += 1; _wood_tick(gm, en, pl, g, pr, w, cam, 0.1); var hid_shot := W.hides(pl, 20.0)
	_wood_tick(gm, en, pl, g, pr, w, cam, 2.2); var hid_again := W.hides(pl, 20.0)
	var full_hp: float = pl.max_hp   # (6-1 on your own is the swap mode, the elf to start: its own 500 since 1.36.0)
	_wood_hp(gm, pl, full_hp - 5.0); _wood_tick(gm, en, pl, g, pr, w, cam, 1.0); var well_full := pl.hp
	pl.pos = Vector3(ElfWood.WELL.x + 9.0, 0.0, ElfWood.WELL.z); _wood_hp(gm, pl, 400.0); _wood_tick(gm, en, pl, g, pr, w, cam, 1.0); var well_out := pl.hp; var hid_out := W.hides(pl, 20.0)
	var air_out := w.air_k(); var mist_out := W.mist; var air_d0: float = float(w.fog_mat.get_shader_parameter("density"))
	_wood_tick(gm, en, pl, g, pr, w, cam, 4.5); var mist_off := W.mist
	check("the moonwell: its water mends you 30 a second (the owner's, 1.33.0: twice the 15 it was; never past full: the elf's 500 here, 1.36.0), nowhere else does anything; hold it five seconds and mist rises over the pavilion, in which nobody farther off than 9 m sees you until you fire (two seconds, then hidden again); out of the water the mist thins away",
		absf(well_hp - 460.0) < 1.0 and is_equal_approx(ElfWood.WELL_HEAL, 30.0) and mist_2s == 0.0 and not hid_2s and mist_on == 1.0 and hid_far and not hid_near and not hid_shot and hid_again and full_hp == 500.0 and well_full == full_hp and well_out == 400.0 and not hid_out and mist_off == 0.0,
		[well_hp, mist_2s, mist_on, hid_far, hid_near, hid_shot, hid_again, full_hp, well_full, well_out, mist_off])
	check("inside the moonwell's mist the air itself thickens (the owner's, 1.33.0: so you cannot see ahead): the fog drawn to the mist's pale colour, half gone at 2.8 m and all at 5; a step out of its dome and the stage's own air again, though the mist itself still hangs there",
		air_in == 1.0 and is_equal_approx(air_d, ElfWood.MIST_DENSITY) and air_c.is_equal_approx(ElfWood.MIST_FOG) and 1.0 - exp(-pow(ElfWood.MIST_DENSITY * 5.0, 2.0)) > 0.89
		and air_out == 0.0 and mist_out > 0.5 and is_equal_approx(air_d0, float(w.style.density)), [air_in, air_d, air_c, air_out, mist_out, air_d0])
	# the veil ferns
	var fern: Dictionary = W.ferns[2]; var fmat: Material = fern.mat
	pl.pos = Vector3(float(fern.x), float(fern.y), float(fern.z)); _wood_tick(gm, en, pl, g, pr, w, cam, 2.5)
	var fern_in := [W.hides(pl, 20.0), W.hides(pl, 6.0), Gfx.get_tint(fmat).a]
	pl.pos = Vector3(float(fern.x) + float(fern.r) + 1.5, float(fern.y), float(fern.z)); _wood_tick(gm, en, pl, g, pr, w, cam, 2.5)
	var fern_out := [W.hides(pl, 20.0), Gfx.get_tint(fmat).a]
	check("a bed of veil ferns is a curtain from outside; stand in it and its fronds part (you see out through them) and nobody farther off than 9 m sees you; step out and it closes again (ten beds)",
		W.ferns.size() == 10 and fern_in[0] and not fern_in[1] and float(fern_in[2]) < 0.3 and not fern_out[0] and float(fern_out[1]) > 0.95, [fern_in, fern_out])
	Gfx.fplus = true; W.fern(-100.0, 19.0, 1.2); Gfx.fplus = false; var cf: Dictionary = W.ferns[W.ferns.size() - 1]   # (as the computer's renderer draws one: with a shader made from its material)
	pl.pos = Vector3(-100.0, 0.0, 19.0); _wood_tick(gm, en, pl, g, pr, w, cam, 1.0); var cf_a := Gfx.get_tint(cf.mat as Material).a
	W.ferns.erase(cf); (cf.n as Node).queue_free()
	check("on the computer's renderer, where a see-through thing is drawn with a shader made from its material, a bed of ferns parts all the same (its alpha is set on what it is drawn with)", cf.mat is ShaderMaterial and cf_a < 0.3 and W.ferns.size() == 10, [cf_a])
	# the tower's core (1.37.1, the owner's report: through the observatory's floor by its edge, down inside the core, and shut in
	# at the bottom for good): every 10 cm of the round core, at its foot, at the gallery's height and just under its top, has no
	# room for you; the top's floor, out to the core's wall, has no hole; nor where the old shafts were (r 7.4 m)
	var core_room := []; var core_holes := []
	for ci in range(-79, 80):
		for cj in range(-79, 80):
			var cv := Vector2(ci * 0.1, cj * 0.1)
			if cv.length() >= ElfWood.T_CORE: continue
			for cy: float in [0.0, ElfWood.T_F2 + 0.5, ElfWood.T_F3 - 2.0]:
				if Phys.collide_at(T.x + cv.x, cy + 0.01, T.y + cv.y, Player.R, Player.HEIGHT) == null: core_room.push_back(Vector3(cv.x, cy, cv.y))
			if Phys.collide_at(T.x + cv.x, ElfWood.T_F3 + 0.01, T.y + cv.y, Player.R, Player.HEIGHT) == null and Phys.ground_at(T.x + cv.x, ElfWood.T_F3 + 0.05, T.y + cv.y, Player.R) < ElfWood.T_F3 - 0.01: core_holes.push_back(cv)
	var shaft_at := Vector2(T.x + 6.2, T.y + 4.5)
	check("the tower's core is solid all the way round, as round as it is drawn: nowhere in it, at its foot, at the gallery's height or under its top, is there room for you, and the observatory's floor has no hole down into it, out to the wall (where until 1.37.1 there were eight shafts a body wide, from the top to the ground)",
		core_room.is_empty() and core_holes.is_empty() and Phys.collide_at(shaft_at.x, 0.01, shaft_at.y, Player.R, Player.HEIGHT) != null and absf(Phys.ground_at(shaft_at.x, ElfWood.T_F3 + 0.05, shaft_at.y, Player.R) - ElfWood.T_F3) < 0.01
		and ElfWood.core_boxes().size() == ElfWood.CORE_N, [core_room.slice(0, 6), core_room.size(), core_holes.slice(0, 6), core_holes.size()])
	var core_feeds: Array = []; var core_feed0: Callable = gm.feed; gm.feed = func(t: String, _k) -> void: core_feeds.push_back(t)
	pl.pos = Vector3(shaft_at.x, 0.0, shaft_at.y); pl.vel = Vector3.ZERO; _wood_tick(gm, en, pl, g, pr, w, cam, 0.1); var core_out := pl.pos
	pl.pos = Vector3(T.x + 5.0, ElfWood.T_F3, T.y); _wood_tick(gm, en, pl, g, pr, w, cam, 0.1); var core_top := pl.pos
	gm.feed = core_feed0
	check("should anything put you inside the tower's core all the same, you are at once out in the court by the foot of its stair, on the ground and inside nothing, and told so; on its top (the observatory) you stay where you are",
		core_out.distance_to(ElfWood.OUT_OF_CORE) < 0.3 and Phys.collide_at(core_out.x, core_out.y + 0.01, core_out.z, Player.R, Player.HEIGHT) == null and absf(Phys.ground_at(core_out.x, 1.0, core_out.z, Player.R)) < 0.01
		and Vector2(core_out.x - ElfWood.AMP.x, core_out.z - ElfWood.AMP.z).length() > ElfWood.AMP_R and core_feeds.has("탑 속에 갇혀 탑 아래 뜰로 나왔습니다")
		and core_top.distance_to(Vector3(T.x + 5.0, ElfWood.T_F3, T.y)) < 0.3, [core_out, core_top, core_feeds])
	# the portals
	var po0: Dictionary = W.portals[0]; var po1: Dictionary = W.portals[1]
	pl.pos = po0.a; pl.vel = Vector3.ZERO; W.port_cd = 0.0; _wood_tick(gm, en, pl, g, pr, w, cam, 0.1); var port_a := pl.pos
	pl.pos = po1.a; _wood_tick(gm, en, pl, g, pr, w, cam, 0.1); var port_wait := pl.pos.distance_to(po1.a) < 0.5
	_wood_tick(gm, en, pl, g, pr, w, cam, 1.6); var port_b := pl.pos
	W.port_cd = 0.0; pl.pos = po0.b; _wood_tick(gm, en, pl, g, pr, w, cam, 0.3); var port_one_way := pl.pos.distance_to(po0.b) < 0.5
	check("the portals: the circle by the stream down in the ravine puts you on the deck in the boughs over it, the one on the court's bastion in the tower's library; a second and a half before the next takes you; they go one way",
		W.portals.size() == 2 and (po0.a as Vector3).y == ElfWood.PIT_Y and port_a.distance_to(po0.b) < 0.3 and absf(port_a.y - ElfWood.TOP) < 0.1 and port_wait and port_b.distance_to(po1.b) < 0.3 and absf(port_b.y - ElfWood.T_F2) < 0.1 and port_one_way, [port_a, port_b])
	# a puffball
	var pf: Dictionary = W.puffs[0]; var n_crates := w.crates.size(); var loot0: int = lt.list.size()
	pl.pos = Vector3(float(pf.x) - 6.0, 0.0, float(pf.z)); _wood_tick(gm, en, pl, g, pr, w, cam, 0.1)
	w.damage_crate(pf.c, 20.0, Vector3(pf.x, float(pf.y) + 0.5, pf.z))
	var puff_now := [float(pf.lift), pf.c == null, w.crates.size(), lt.list.size() - loot0]
	pl.pos = Vector3(pf.x, pf.y, float(pf.z) + 0.8); pl.vel = Vector3.ZERO; var puff_top := 0.0
	for i in 90: _wood_tick(gm, en, pl, g, pr, w, cam, 1.0 / 30.0); puff_top = maxf(puff_top, pl.pos.y)
	_wood_tick(gm, en, pl, g, pr, w, cam, 1.5); var puff_spent := float(pf.lift) <= 0.0
	pl.pos = Vector3(pf.x, pf.y, float(pf.z) + 0.8); pl.vel = Vector3.ZERO; _wood_tick(gm, en, pl, g, pr, w, cam, 1.0); var puff_no_lift := pl.pos.y < 0.5
	pl.pos = Vector3(float(pf.x) - 6.0, 0.0, float(pf.z)); _wood_tick(gm, en, pl, g, pr, w, cam, 8.0); var puff_back := pf.c != null and w.crates.size() == n_crates
	check("a gravity-spore puffball: one hit bursts it (nothing drops), and for four seconds the air over it carries you up past the bridges in the boughs (8 m); then nothing; nine seconds after bursting it has grown back",
		absf(float(puff_now[0]) - 4.0) < 1e-6 and puff_now[1] and int(puff_now[2]) == n_crates - 1 and int(puff_now[3]) == 0 and puff_top > ElfWood.TOP + 0.5 and puff_top < ElfWood.TOP + 5.0 and puff_spent and puff_no_lift and puff_back, [puff_now, puff_top, puff_back])
	# an obelisk
	var ob: Dictionary = W.obelisks[3]; var omat: StandardMaterial3D = ob.mat
	pl.pos = Vector3(float(ob.x) - 20.0, 0.0, float(ob.z)); Snd.keep_log = true; Snd.played.clear(); _wood_tick(gm, en, pl, g, pr, w, cam, 0.5); var ob_calm := [bool(ob.hot), omat.albedo_color.b > omat.albedo_color.r, Snd.played.has("elf_chime")]
	var ob_elf := _wood_elf(en, "elf_blade", float(ob.x) + 5.0, 0.0, float(ob.z) + 1.0); _wood_tick(gm, en, pl, g, pr, w, cam, 0.5)
	var ob_hot := [bool(ob.hot), omat.albedo_color.r > omat.albedo_color.b * 2.0, Snd.played.has("elf_chime")]
	en.vanish(ob_elf); _wood_tick(gm, en, pl, g, pr, w, cam, 0.5); var ob_after := [bool(ob.hot), omat.albedo_color.b > omat.albedo_color.r]; Snd.keep_log = false
	check("a rune obelisk (2 m tall, eight of them at the corners): its runes are blue; an elf within 8 m of it and they blink red and it rings; the elf gone, blue again",
		W.obelisks.size() == 8 and ob_calm == [false, true, false] and ob_hot == [true, true, true] and ob_after == [false, true], [ob_calm, ob_hot, ob_after])
	# the lanterns
	var la: Dictionary = W.lanterns[4]; var lb: Dictionary = W.lanterns[9]; la.sway = 0.05; lb.sway = 0.05; var lat: Vector3 = la.at
	W.shot_by(lat + Vector3(-10.0, 0.4, 0.3), Vector3(1, 0, 0), 30.0); var lan_shot := [float(la.sway), float(lb.sway)]
	la.sway = 0.05; pl.reset(lat.x, lat.z, -PI / 2.0); pl.pos.y = 0.0; g.reset(["pistol"]); g.cur = "pistol"; g.cooldown = 0.0; pl.yaw = 0.0; pl.pitch = 0.0; pl.pos = Vector3(lat.x, lat.y - Player.EYE - 0.3, lat.z + 8.0); pl.update(0.0, cam, 0.0)
	g.fire(Vector3(0, 0, -1)); var lan_gun := float(la.sway)
	la.sway = 0.05; pl.pos = Vector3(lat.x, lat.y - 1.2, lat.z + 1.0); pl.vel = Vector3(7.0, 0, 0); W.update(1.0 / 30.0, pl); var lan_run := float(la.sway) > 0.05
	check("the lanterns on their threads (18): a shot that passes within a metre of one sets it swinging (a missed shot from your gun does), and so does running close by; one farther off hangs still",
		W.lanterns.size() == 18 and absf(lan_shot[0] - 0.6) < 1e-6 and absf(lan_shot[1] - 0.05) < 1e-6 and absf(lan_gun - 0.6) < 1e-6 and lan_run, [lan_shot, lan_gun, lan_run])
	# the amplifying circle
	pl.reset(-60.0, 0.0, 0.0); _wood_alone(en); fk.clear(); pr.clear()
	var amp := ElfWood.AMP
	fk.shoot("bolt", amp + Vector3(-6.0, 1.4, 0.0), Vector3(54.0, 0, 0), 11.0); fk.shoot("orb", amp + Vector3(-5.0, 1.4, 0.6), Vector3(13.0, 0, 0), 55.0); fk.shoot("bolt", amp + Vector3(-6.0, 1.4, 9.0), Vector3(54.0, 0, 0), 11.0)
	var amp_b: Dictionary = fk.shots[0]; var amp_o: Dictionary = fk.shots[1]; var amp_far: Dictionary = fk.shots[2]; (amp_o as Dictionary).turn = 0.0
	pr.flask(amp + Vector3(-4.0, 1.5, -0.5), Vector3(9.0, 3.0, 0), Game.FLASK); var amp_f: Dictionary = pr.list[0]
	for i in 12: W.update(1.0 / 30.0, pl); fk.tick(1.0 / 30.0); pr.update(1.0 / 30.0)
	var amp_got := [bool(amp_b.amp), (amp_b.vel as Vector3).length(), float(amp_b.r), bool(amp_o.amp), (amp_o.vel as Vector3).length(), float(amp_o.splash), bool(amp_far.amp), (amp_far.vel as Vector3).length(), amp_f.get("amp", false), float(amp_f.radius)]
	for i in 6: W.update(1.0 / 30.0, pl)
	check("the amplifying circle at the foot of the tower's stair: whatever flies through it goes half as fast again and bursts wider (an elf's bolt, a mage's ball, your alchemist's bomb), once each; what flies past beside it is left as it was",
		amp_got[0] and absf(float(amp_got[1]) - 81.0) < 0.01 and absf(float(amp_got[2]) - 0.25) < 1e-6 and amp_got[3] and absf(float(amp_got[4]) - 19.5) < 0.01 and absf(float(amp_got[5]) - Folk.ORB.splash * 1.5) < 1e-6
		and not amp_got[6] and absf(float(amp_got[7]) - 54.0) < 0.01 and amp_got[8] and absf(float(amp_got[9]) - Game.FLASK.splash * 1.5) < 1e-6 and (amp_b.vel as Vector3).length() < 81.1, amp_got)
	fk.clear(); pr.clear()
	# ---- the bomb: in 6-1's swap mode, your people's alchemy bomb (the gun solo's alchemist's bomb is 6-B's alone now: _caldera) ----
	_wood_alone(en); pl.reset(-60.0, 0.0, -PI / 2.0); _wood_hp(gm, pl, Player.MAX_HP); pl.invuln = 0.0; pl.update(0.0, cam, 0.0); pr.clear(); gm.flask_cd = 0.0
	var sw: Realm = gm.rm; var sw_me: Realm.Fighter = sw.me
	var bm_none := [gm.has_flask(), gm.throw_flask(), pr.list.size(), Hud.new()._items(false, gm).any(func(c): return str(c[0]).begins_with("연금술 폭탄"))]
	var bm_was := [sw_me.bomb_kinds.duplicate(), sw_me.bombs]
	sw.press["bomb"] = true; _wood_tick(gm, en, pl, g, pr, w, cam, 1.0 / 30.0)
	var bm_flying: Array = sw.kit.shots.filter(func(q): return str(q.get("kind", "")) == "flask" and q.get("by") == sw_me)
	var bm_left := [sw_me.bombs, sw_me.bomb_t]
	for q: Dictionary in bm_flying: sw.look.shot_gone(q); sw.kit.shots.erase(q)   # (it bursts nowhere: the checks after it are not about it)
	check("6-1's swap mode has no alchemist's bomb of the gun solo (6-B's alone now: nothing to throw, no chip for it); G throws your people's alchemy bomb, the one picked on the briefing, and the next is back in the pouch 16 seconds on",
		bm_none == [false, false, 0, false] and bm_was == [[Realm.picked_bomb()], 1] and bm_flying.size() == 1 and str(bm_flying[0].bomb) == Realm.picked_bomb() and int(bm_left[0]) == 0
		and absf(float(bm_left[1]) - Races.BOMB_CD) < 0.1 and Races.BOMB_CD == 16.0, [bm_none, bm_was, bm_flying.size(), bm_left])
	# a flask thrown onto the pavilion's roof does nothing to who stands under it
	_wood_alone(en); pr.clear(); var roof_elf := _wood_elf(en, "elf_ranger", ElfWood.WELL.x + 4.5, 0.5, ElfWood.WELL.z); roof_elf.T = roof_elf.T.duplicate(); roof_elf.T.sight = 0.0
	pl.reset(-60.0, 0.0, 0.0); pr.flask(Vector3(ElfWood.WELL.x + 4.5, 14.0, ElfWood.WELL.z), Vector3(0, -2.0, 0), Game.FLASK); _wood_tick(gm, en, pl, g, pr, w, cam, 2.0)
	var roof_safe := roof_elf.hp == roof_elf.max_hp and pr.list.is_empty()
	pr.flask(Vector3(ElfWood.WELL.x + 0.5, 2.6, ElfWood.WELL.z), Vector3(8.0, 0.0, 0), Game.FLASK); _wood_tick(gm, en, pl, g, pr, w, cam, 1.0)
	check("the pavilion's roof stops what is lobbed at it: a bomb that bursts on the roof leaves whoever stands under it unhurt; one thrown in between the columns does not", roof_safe and roof_elf.hp < roof_elf.max_hp, [roof_safe, roof_elf.hp])
	# the racks
	_wood_alone(en); pr.clear(); var rk: Dictionary = W.racks[0]; rk.t = 0.0; gm.flask_cd = 0.0
	pl.reset(float(rk.x) - 10.0, float(rk.z), 0.0); sw_me.bombs = 0; sw_me.bomb_t = 11.0; _wood_tick(gm, en, pl, g, pr, w, cam, 1.0); var rk_far := sw_me.bomb_t
	pl.pos = Vector3(float(rk.x) - 1.2, float(rk.y), float(rk.z) + 1.0); _wood_tick(gm, en, pl, g, pr, w, cam, 0.1); var rk_by := sw_me.bomb_t
	_wood_tick(gm, en, pl, g, pr, w, cam, 2.0); var rk_stay := sw_me.bomb_t
	_wood_tick(gm, en, pl, g, pr, w, cam, 3.1); var rk_again := sw_me.bomb_t
	sw_me.bombs = sw_me.bomb_kinds.size(); sw_me.bomb_t = 0.0; rk.t = 0.0; _wood_tick(gm, en, pl, g, pr, w, cam, 0.2); var rk_ready := float(rk.t) == 0.0
	check("a rack of white jade (five of them, by the decks and the gates and in the library): pass within reach while your bomb is not back in the pouch and it is two seconds sooner; the same rack does it again after five seconds; with the bomb in the pouch it does nothing",
		W.racks.size() == 5 and absf(rk_far - 10.0) < 0.01 and absf(rk_by - (10.0 - 0.1 - 2.0)) < 0.01 and absf(rk_stay - (rk_by - 2.0)) < 0.01 and absf(rk_again - (rk_stay - 3.1 - 2.0)) < 0.05 and rk_again > 0.5 and rk_ready, [rk_far, rk_by, rk_stay, rk_again])
	# ---- the elves ----
	var KD: Dictionary = {}   # (the elves' kinds of Folk's: the table holds 6-B's demons too, checked with their stage)
	for kd_t: String in Folk.KINDS:
		if str(Folk.KINDS[kd_t].race) == "elf": KD[kd_t] = Folk.KINDS[kd_t]
	var built_bad := []
	_wood_alone(en)
	for type: String in KD:
		var e := _wood_elf(en, type, -60.0, 0.0, 0.0)
		if not e.folk or e.far == null or e.parts.size() != 4 or not bool(e.parts[0].weak) or e.max_hp != float(KD[type].hp) or e.name != str(KD[type].name) or e.upper == null or e.arm_l == null or e.leg_r == null: built_bad.push_back(type)
		en.vanish(e)
	check("the elves: a crossbow (130), a blade dancer (150), a longbow (110), a mage (170) and the Archmage (6,500), each with a head to hit, a far-off shape and a name; the Archmage is the stage's boss and pays twenty times his kind, doubled (80,000)",
		built_bad.is_empty() and KD.size() == 5 and int(KD.elf_ranger.hp) == 130 and int(KD.elf_blade.hp) == 150 and int(KD.elf_sniper.hp) == 110 and int(KD.elf_mage.hp) == 170 and int(KD.archmage.hp) == 6500
		and Game.BOSS[10].type == "archmage" and int(Game.BOSS[10].hp) == int(KD.archmage.hp) and Game.boss_pay(Game.BOSS[10]) == 80000, built_bad)
	# the crossbow: three bolts at a time when it sees you
	_wood_alone(en); pl.reset(-68.0, 0.0, -PI / 2.0); pl.invuln = 0.0; Store.save.money = 0
	var rg := _wood_elf(en, "elf_ranger", -60.0, 0.0, 0.0); rg.k.cd = 0.5; _wood_tick(gm, en, pl, g, pr, w, cam, 1.6)
	var rg_sent := int(fk.sent.get("bolt", 0)); var rg_dealt := float(fk.dealt.get("bolt", 0.0)); var rg_alert := rg.alert
	en.damage(rg, 500.0, rg.pos, Vector3(1, 0, 0), false); var rg_pay := int(Store.save.money)
	check("a crossbow at its post: you in its sight and it looses three bolts, one after another (11 each: they hit you standing in the open 8 m off); it pays 1,200 doubled",
		rg_alert and rg_sent == 3 and rg_dealt >= 11.0 and rg_dealt <= 33.0 and fmod(rg_dealt, 11.0) == 0.0 and rg_pay == 1200 * Store.PAY, [rg_alert, rg_sent, rg_dealt, rg_pay])
	# ...and round a corner off a silverwood's mirror bark
	_wood_alone(en); fk.clear(); pl.reset(-86.0, 5.0, PI / 2.0); _wood_hp(gm, pl, Player.MAX_HP); pl.invuln = 0.0
	var wall := Phys.add_collider(-93.3, 0.0, 2.0, -92.7, 6.0, 8.0, "concrete")   # (something tall between the two of you, for the check)
	var gl_from := Vector3(-100.0, 1.4, 5.0); var gl_to := Vector3(-86.0, 1.0, 5.0); var gl = W.glance(gl_from, gl_to)
	var gl_q: Vector3 = gl[0] if gl != null else Vector3.ZERO
	var gl_law: bool = gl != null and (gl_q - gl_from).normalized().bounce(Vector3(0, 0, -1)).distance_to((gl_to - gl_q).normalized()) < 1e-4 and not Phys.line_of_sight(gl_from, gl_to)
	var tr := _wood_elf(en, "elf_ranger", -100.0, 0.0, 5.0); tr.yaw = PI / 2.0; en.alarm(tr); tr.k.trick = 0.2; tr.k.cd = 99.0
	var tr_lines := 0; var tr_t := 0.0
	while tr_t < 4.0 and int(fk.sent.get("trick", 0)) == 0: _wood_tick(gm, en, pl, g, pr, w, cam, 1.0 / 30.0); tr_t += 1.0 / 30.0; tr_lines = maxi(tr_lines, fk.lines.size())
	var tr_hp := pl.hp; _wood_tick(gm, en, pl, g, pr, w, cam, 1.0)
	Phys.remove_collider(wall)
	check("a silverwood's mirror bark: a crossbow that cannot see you sends a bolt off a trunk and round the corner, the way in and the way out shown first (two lines of light), the angle out the angle in; it costs you 22",
		gl_law and absf(gl_q.z - 9.54) < 0.01 and tr_lines == 2 and int(fk.sent.get("trick", 0)) == 1 and int(fk.sent.get("bolt", 0)) == 0 and tr_hp == Player.MAX_HP and float(fk.dealt.get("trick", 0.0)) == 22.0 and fk.lines.is_empty(), [gl, tr_lines, fk.sent, fk.dealt])
	# the blade dancer
	_wood_alone(en); fk.clear(); pl.reset(-66.0, -2.0, -PI / 2.0); pl.invuln = 0.0
	var bl := _wood_elf(en, "elf_blade", -46.0, 0.0, -2.0, false); var bl_at := bl.pos
	_wood_tick(gm, en, pl, g, pr, w, cam, 1.0); en.noise(pl.pos, 42.0); _wood_tick(gm, en, pl, g, pr, w, cam, 2.0)
	var bl_waits := [bool(bl.k.wait), bl.pos.distance_to(bl_at) < 0.05, bl.alert, bl.g.scale.y < 0.85]
	pl.pos = Vector3(-56.0, 0.0, -2.0); var bl_t := 0.0
	while bl_t < 6.0 and float(fk.dealt.get("cut", 0.0)) == 0.0: _wood_tick(gm, en, pl, g, pr, w, cam, 1.0 / 30.0); bl_t += 1.0 / 30.0; pl.pos = Vector3(-56.0, 0.0, -2.0)
	check("a blade dancer lies in wait, crouched: gunfire far off does not bring it out; you do, 10 m off in its sight, and then it comes in dashes and cuts for 40",
		bl_waits == [true, true, true, true] and not bool(bl.k.wait) and float(fk.dealt.get("cut", 0.0)) == 40.0 and bl_t < 5.0, [bl_waits, bl_t, fk.dealt])
	_wood_alone(en); fk.clear()
	var lp := _wood_elf(en, "elf_blade", -94.0, 0.0, -16.5, false); lp.k.wait = false; en.alarm(lp); lp.k.leap = 9.0; pl.pos = Vector3(-94.0, 0.0, -9.0); var lp_t := 0.0; var lp_top := 0.0
	while lp_t < 5.0 and lp.pos.z < -12.2: _wood_tick(gm, en, pl, g, pr, w, cam, 1.0 / 30.0); lp_t += 1.0 / 30.0; lp_top = maxf(lp_top, lp.pos.y); pl.pos = Vector3(-94.0, 0.0, -9.0)
	en.vanish(lp); var ws := _wood_elf(en, "elf_blade", 22.0, 0.0, -8.0, false); ws.k.wait = false; en.alarm(ws); ws.k.leap = 0.0
	var ws_at := Vector3(30.0 - 2.4, ElfWood.TOP, -13.0 + 2.4); pl.pos = ws_at; var ws_t := 0.0; var ws_on := false
	while ws_t < 8.0 and not ws_on: _wood_tick(gm, en, pl, g, pr, w, cam, 1.0 / 30.0); ws_t += 1.0 / 30.0; pl.pos = ws_at; ws_on = absf(ws.pos.y - ElfWood.TOP) < 0.05 and ws.vy == 0.0
	check("...over what stands in its way (a root a metre and a half high) and, on the wind step, up to where you stand in the boughs 8 m above it",
		lp_t < 3.0 and lp_top > 1.5 and ws_on and ws_t < 6.0, [lp_t, lp_top, ws_on, ws_t])
	# the longbow
	_wood_alone(en); fk.clear(); pl.reset(-30.0, 10.0, -PI / 2.0); pl.invuln = 0.0
	var sn := _wood_elf(en, "elf_sniper", 0.0, 0.0, 10.0); sn.k.cd = 0.0; _wood_tick(gm, en, pl, g, pr, w, cam, 1.0)
	var sn_aim := [sn.laser != null and sn.laser.visible, int(fk.sent.get("arrow", 0)), float(sn.k.aim) > 0.5]
	_wood_tick(gm, en, pl, g, pr, w, cam, 1.3); var sn_shot := [int(fk.sent.get("arrow", 0)), float(fk.dealt.get("arrow", 0.0)), sn.laser != null and not sn.laser.visible]
	_wood_tick(gm, en, pl, g, pr, w, cam, 3.6); var sn_draws := sn.laser.visible; en.damage(sn, 500.0, sn.pos, Vector3(1, 0, 0), false)
	check("a longbow up in the boughs: a line of light lies on you while it draws (1.7 s), then one arrow for 70; the line is gone with the arrow, back as it draws again, and gone with the elf",
		sn_aim == [true, 0, true] and sn_shot == [1, 70.0, true] and sn_draws and sn.laser == null and Folk.ARROW.draw == 1.7, [sn_aim, sn_shot, sn_draws])
	# the mage
	_wood_alone(en); fk.clear(); pl.reset(-58.0, -4.0, -PI / 2.0); pl.invuln = 0.0
	var mg := _wood_elf(en, "elf_mage", -40.0, 0.0, -4.0, false); mg.k.cd = 0.3; mg.k.blink = 0.0; _wood_tick(gm, en, pl, g, pr, w, cam, 0.5)
	var mg_orb: bool = fk.shots.size() == 1 and fk.shots[0].kind == "orb"; var mg_v0: Vector3 = (fk.shots[0].vel as Vector3) if mg_orb else Vector3.ZERO
	pl.pos = Vector3(-52.0, 0.0, 6.0); _wood_tick(gm, en, pl, g, pr, w, cam, 0.4)
	var mg_v1: Vector3 = (fk.shots[0].vel as Vector3) if not fk.shots.is_empty() else Vector3.ZERO; var mg_turn := mg_v0.normalized().angle_to(mg_v1.normalized())
	_wood_tick(gm, en, pl, g, pr, w, cam, 2.5); var mg_dealt := float(fk.dealt.get("orb", 0.0))
	var mg_was := mg.pos; pl.pos = Vector3(mg.pos.x - 5.0, 0.0, mg.pos.z); mg.k.blink = 0.0; _wood_tick(gm, en, pl, g, pr, w, cam, 0.2)
	check("a mage: a slow ball of light that turns after you (no faster than 1.4 rad a second) and bursts (55, less at its edge); come within 8 m and it steps away through the air, 8 m and more from you",
		mg_orb and absf(mg_v0.length() - Folk.ORB.speed) < 0.01 and mg_turn > 0.3 and mg_turn <= 1.4 * 0.4 + 0.01 and mg_dealt > 16.0 and mg_dealt <= 55.0 and mg.pos.distance_to(mg_was) > 2.0 and Vector2(mg.pos.x - pl.pos.x, mg.pos.z - pl.pos.z).length() >= 8.0,
		[mg_orb, mg_turn, mg_dealt, mg.pos.distance_to(mg_was)])
	# hidden from them: in a bed of ferns, far off
	_wood_alone(en); fk.clear(); var hf: Dictionary = W.ferns[2]; pl.reset(float(hf.x), float(hf.z), 0.0); pl.invuln = 0.0
	var hr := _wood_elf(en, "elf_ranger", float(hf.x) + 18.0, 0.0, float(hf.z)); hr.k.cd = 0.2; _wood_tick(gm, en, pl, g, pr, w, cam, 3.0); var hid_sent := int(fk.sent.get("bolt", 0)); var hid_alert := hr.alert
	g.shots += 1; hr.k.cd = 0.2; _wood_tick(gm, en, pl, g, pr, w, cam, 1.0)
	check("in the ferns you are not seen: a crossbow 18 m off, a clear line between you, does not notice you; fire, and it does and shoots", hid_sent == 0 and not hid_alert and hr.alert and int(fk.sent.get("bolt", 0)) == 3, [hid_sent, hid_alert, fk.sent])
	# ---- the Archmage ----
	gm.begin(10); W = w.wood; fk.clear(); Store.save.money = 0
	var am: Enemies.Foe = gm.boss; var n61: int = en.list.size()
	for e in en.list.duplicate():
		if e != am: en.vanish(e)
	var top_at := Vector3(T.x + 5.0, ElfWood.T_F3, T.y + 3.0); pl.reset(top_at.x, top_at.z, PI / 2.0); pl.pos.y = top_at.y; pl.invuln = 0.0; am.lod = 0.0; am.los_t = 0.0
	var am_t := 0.0; var am_kinds := {}; var am_moved := 0; var am_last := am.pos
	while am_t < 14.0:
		_wood_tick(gm, en, pl, g, pr, w, cam, 1.0 / 30.0); am_t += 1.0 / 30.0; pl.pos = top_at; _wood_hp(gm, pl, Player.MAX_HP)
		if am.pos.distance_to(am_last) > 1.0: am_moved += 1; am_last = am.pos
	for k9 in fk.sent: am_kinds[k9] = true
	var am_p1 := [int(am.k.phase), am_kinds.has("fan"), am_kinds.has("rune"), int(fk.sent.get("fan", 0)) % 5 == 0, am_moved >= 2, fk.beam_on, en.list.size()]
	en.damage(am, am.max_hp * 0.36, am.pos, Vector3(1, 0, 0), false); _wood_tick(gm, en, pl, g, pr, w, cam, 0.2)
	var am_extra := en.list.filter(func(e): return e.extra and e.alive and e.type == "elf_blade")
	var am_p2 := [int(am.k.phase), am_extra.size(), am_extra.all(func(e): return absf(e.pos.y - ElfWood.T_F3) < 0.1 and not bool(e.k.wait))]
	var kills0 := gm.kills; var money0 := int(Store.save.money)
	for e: Enemies.Foe in am_extra: en.damage(e, 999.0, e.pos, Vector3(1, 0, 0), false)
	var am_free := gm.kills == kills0 and int(Store.save.money) == money0
	en.damage(am, am.max_hp * 0.33, am.pos, Vector3(1, 0, 0), false); _wood_tick(gm, en, pl, g, pr, w, cam, 0.2); var am_p3 := int(am.k.phase)
	check("the Archmage on the observatory: he steps from place to place round the great sphere and never comes to blows; fans of five bolts and runes on the floor; at two thirds of his health two blade dancers called to the top (they pay and count for nothing), at one third his last part",
		n61 == 61 and am_p1 == [1, true, true, true, true, false, 1] and am_p2 == [2, 2, true] and am_free and am_p3 == 3 and am.alive, [am_p1, am_p2, am_free, am_p3, fk.sent])
	# a rune: it bursts where you stood when it was drawn
	fk.clear(); am.k.act = 99.0; am.k.port = 99.0; am.k.burst = 0; pl.pos = top_at; _wood_hp(gm, pl, Player.MAX_HP)
	fk._rune(pl.pos, 3.0, 1.4, 90.0); var rune_n := fk.runes.size(); _wood_tick(gm, en, pl, g, pr, w, cam, 1.5); var rune_hit := float(fk.dealt.get("rune", 0.0)); var rune_gone := fk.runes.is_empty()
	fk._rune(pl.pos, 3.0, 1.4, 90.0); _wood_tick(gm, en, pl, g, pr, w, cam, 0.5); pl.pos = top_at + Vector3(-1.0, 0, -4.0); var rune_out := pl.pos; _wood_tick(gm, en, pl, g, pr, w, cam, 1.0)
	check("a rune drawn under you bursts a second and a half later for 90: stand there and it has you, step off its circle (3 m) and it does not", rune_n == 1 and rune_hit == 90.0 and rune_gone and float(fk.dealt.get("rune", 0.0)) == 90.0 and fk.runes.is_empty(), [rune_hit, fk.dealt])
	# the sphere's beam: low over the floor, turning; jump it
	fk.clear(); am.k.act = 99.0; am.k.port = 99.0; pl.pos = top_at; _wood_hp(gm, pl, Player.MAX_HP); pl.vel = Vector3.ZERO
	var beam_to := atan2(top_at.z - T.y, top_at.x - T.x)
	fk.boss = am; fk.beam_on = true; fk.beam_t = 6.0; fk.beam_arms = 1; fk.beam_a = beam_to - 0.3
	for i in 24: fk.tick(1.0 / 30.0)
	var beam_hit := float(fk.dealt.get("beam", 0.0)); fk.dealt.clear()
	fk.beam_a = beam_to - 0.3; pl.pos = top_at + Vector3(0, 1.0, 0)
	for i in 24: fk.tick(1.0 / 30.0)
	var beam_jump := float(fk.dealt.get("beam", 0.0)); fk.beam_a = beam_to + 1.5; pl.pos = top_at
	for i in 24: fk.tick(1.0 / 30.0)
	var beam_away := float(fk.dealt.get("beam", 0.0)); fk.beam_t = 0.05; fk.tick(0.1)
	check("the great sphere's beam sweeps round the observatory half a metre over its floor: it burns you as it passes (60 a touch), not if you are in the air over it, not where it is not; it runs six and a half seconds",
		beam_hit >= 60.0 and beam_hit <= 180.0 and beam_jump == 0.0 and beam_away == 0.0 and not fk.beam_on and Folk.BEAM["for"] == 6.5 and Folk.BEAM.dmg == 60.0, [beam_hit, beam_jump, beam_away])
	# his fall: the chest, the sphere stopped, the stage won with the chest
	fk.clear(); pl.pos = top_at + Vector3(0, 0, 3.0); _wood_hp(gm, pl, Player.MAX_HP); var am_at := am.pos; Store.save.money = 0; var owned0: int = (Store.save.owned as Array).size()
	en.damage(am, 99999.0, am.pos, Vector3(1, 0, 0), true)
	var fall := [gm.boss == null, lt.pending() != null, W.spin == 0.0, int(Store.save.money), gm.ended, fk.beam_on]
	pl.pos = Vector3(am_at.x + 0.8, ElfWood.T_F3, am_at.z); _wood_tick(gm, en, pl, g, pr, w, cam, 0.3, lt); var am_card: bool = not gm.ended and gm.party_t > 0.0
	_wood_tick(gm, en, pl, g, pr, w, cam, Game.PARTY, lt)
	check("the Archmage down: 80,000 (a hit to the head half as much again), the great sphere runs down and stops, his chest stands where he fell on top of the tower, and the stage is won when you open it (6-1 cleared, a gun for good: its card shown first)",
		fall == [true, true, true, 120000, false, false] and am_card and gm.ended and gm.result == "clear" and (Store.save.cleared as Array).has(10) and (Store.save.owned as Array).size() == owned0 + 1 and Store.save.best.has("t10"), [fall, gm.ended, gm.result, Store.save.cleared])
	# ---- its screens ----
	check("the stage board: 6-1 stands at the end of the top row after stage 5 and can be played, and 6-2 (the plain of the four banners) under it; 6-3 (the orcs) under 6-2 is named on it and waits to be made; the demons' 6-A is to the left of 6-2, on its row, and 6-B under 6-A; no kit is recommended for 6-1 (stage 6 wants none of your guns or items, 1.30.0: you fight as the four peoples)",
		[10, 11, 12, 13, 16].all(func(s6): return Ui.NODE_AT.has(s6) and Ui.NOTE.has(s6)) and Ui.NODE_AT[10][1] == Ui.NODE_AT[9][1] and Ui.NODE_AT[10][0] > Ui.NODE_AT[9][0] and Ui.NODE_AT[11][0] == Ui.NODE_AT[10][0] and Ui.NODE_AT[11][1] > Ui.NODE_AT[10][1] and Ui.BUILT.has(10) and Ui.BUILT.has(11) and not Ui.BUILT.has(12)
		and Ui.NODE_AT[13][1] == Ui.NODE_AT[11][1] and Ui.NODE_AT[13][0] < Ui.NODE_AT[11][0] and Ui.NODE_AT[16][0] == Ui.NODE_AT[13][0] and Ui.NODE_AT[16][1] > Ui.NODE_AT[13][1]
		and [[9, 10], [10, 11], [11, 12], [11, 13], [13, 16]].all(func(t6): return Ui.TRACKS.has(t6)) and Meta.spec(10) == {"all": [], "any": []} and [11, 13, 16].all(func(s6): return Meta.spec(s6) == {"all": [], "any": []}) and Game.STAGES[10].name == "은빛 경계림")
	gm.begin(10); W = w.wood
	var tm6 := TacMap.new(); tm6.game = gm; tm6.cam = cam; tm6.f_mono = SystemFont.new(); tm6.f_bold = SystemFont.new(); tm6.setup(10)
	var rc6 := MapRec.new(); tm6.draw(rc6, Vector2(600, 600)); var k6 := 600.0 / (TacMap.STRIP_W + 2.0 * TacMap.PAD)
	var west := TacMap.strip_at(Vector2.ZERO, k6, -100.0, 5.0); var west2 := TacMap.strip_at(Vector2.ZERO, k6, -20.0, 5.0); var east := TacMap.strip_at(Vector2.ZERO, k6, 100.0, 5.0); var edge_w := TacMap.strip_at(Vector2.ZERO, k6, ElfWood.X0, 0.0); var edge_e := TacMap.strip_at(Vector2.ZERO, k6, ElfWood.X1, 0.0)
	var leg6: Array = tm6.legend(true).map(func(it): return str(it[1]))
	check("its map: the strip folded once on the square, the west half the upper band and the east half the lower one, both the picture's full width; the four parts of the way named, the moonwell and the boss marked, a mark for each of the 61; the legend names the four kinds of elf, the boss, the moonwell, the portals, the puffballs and the planks in the boughs",
		west.y < east.y and absf(west.y - west2.y) < 1e-6 and absf(west2.x - west.x - 80.0 * k6) < 1e-3 and absf(east.x - west.x - (100.0 - (-100.0 - ElfWood.X0)) * k6) < 1e-3 and edge_w.x >= 0.0 and edge_e.x <= 600.0 and east.y + (ElfWood.WZ - 5.0) * k6 < 600.0
		and rc6.dots() == 61 and ["은빛 경계림", "달샘 회랑", "공명 수정 협곡", "대마법사의 탑", "달샘", "보스", "시작하는 곳", "N ↑", "20m"].all(func(t6): return rc6.texts.has(t6))
		and ["석궁병", "바람검사", "저격수 · 나무 위", "비전술사", "보스 · 대마법사", "달샘 · 체력 회복", "포탈 · 점선 끝으로 이동", "포자 버섯 · 쏘면 상승 기류", "나무 위 발판과 다리"].all(func(t6): return leg6.has(t6)) and not leg6.has("나무 상자"), [west, east, rc6.dots(), leg6])
	var snd_bad := []; var snd_used := {}; var snd_re := RegEx.new(); snd_re.compile("\"(elf_[a-z]+)\"")
	for path: String in ["res://scripts/folk.gd", "res://scripts/elfwood.gd", "res://scripts/game.gd", "res://scripts/proj.gd"]:
		for m9: RegExMatch in snd_re.search_all(FileAccess.get_file_as_string(path)):
			if Folk.KINDS.has(m9.get_string(1)): continue
			snd_used[m9.get_string(1)] = true
			if not ResourceLoader.exists("res://sounds/%s.wav" % m9.get_string(1)): snd_bad.push_back(m9.get_string(1))
	check("every sound the Silverwood and its elves play is there (made by tools/make_sounds.py): bolts, arrows, the mage's ball and its burst, blades, the wind step, runes, the beam, chimes, the puffball, the portal, the bomb", snd_bad.is_empty() and snd_used.size() >= 13, [snd_bad, snd_used.size()])
	fk.clear(); pr.clear(); Store.save = save0; randomize()

## 6-1's swap mode (교대 모드, scripts/mode_swap.gd, 1.30.0): you alone on the field as the four peoples in turn, the elf first;
## each people its own health (1.36.0, the owner's: the elf 500, the dwarf 800, the orc 1000, the demon 700; one shared up to
## 1.35.0), a fallen one out and the next standing in its place, the last of them down and the stage is lost; each people's
## weapon kept as it was left; the elves struck through their shadows; the wood's well, portals and puffballs as they always
## were for one player (the well mending the one you are)
func _swap_mode(gm: Game, en: Enemies, pl: Player, g: Guns, pr: Proj, w: World, cam: Camera3D, _fxn: Fx, lt) -> void:
	reset_test_state(); seed(612)
	var save0: Dictionary = Store.save; var fk: Folk = en.folk
	var hints: Array = []; var hint0: Callable = gm.hint; gm.hint = func(t: String, _s: float) -> void: hints.push_back(t)
	Store.settings.realmMode = "solo"; Store.settings.realmRace = "orc"; Store.settings.realmBomb = "gravity"   # (the people the team battles were set to: not where the swap mode starts)
	gm.begin(10); var rm: Realm = gm.rm; var W: ElfWood = w.wood
	if rm == null or not (rm.mode is ModeSwap):
		check("6-1 on your own is the swap mode", false, [rm]); gm.hint = hint0; Store.save = save0; return
	var md: ModeSwap = rm.mode; var me: Realm.Fighter = rm.me
	var us0: int = rm.all.filter(func(f): return f.team == "us").size(); var px0: int = rm.all.filter(func(f): return f.brain.has("proxy")).size()
	var H0: Dictionary = md.hud(); var e0 = en.list[0]; var p0: Realm.Fighter = md.proxies.get(e0.get_instance_id())
	check("6-1 on your own is the swap mode (교대 모드): only you on the field, the elf to start (whatever people the team battles were set to) with its own 500 health (each people its own, 1.36.0: the dwarf 800, the orc 1000, the demon 700, all full), the bomb picked on the briefing; no team mates, no coming back, no rune altar",
		me.race == "elf" and me.hp == 500.0 and me.max_hp == 500.0 and pl.hp == 500.0 and pl.max_hp == 500.0 and ModeSwap.HP == {"elf": 500.0, "dwarf": 800.0, "orc": 1000.0, "demon": 700.0} and md.hp_of == ModeSwap.HP and md.fallen.is_empty()
		and us0 == 1 and not md.lineup() and md.back_time(me) == 0.0 and not md.altar_ok()
		and me.bomb_kinds == ["gravity"] and md.mode_name() == "교대 모드" and str(Realm.NAMES.solo) == "교대 모드" and gm.goal == 61 and gm.boss != null and gm.boss.type == "archmage", [me.race, me.hp, me.max_hp, md.hp_of, us0, me.bomb_kinds, gm.goal])
	check("the wood's 61 elves and its Archmage as they always were, each shadowed in the battle by a fighter of theirs with no body of its own: where the elf is, its size and its health",
		px0 == 61 and en.list.size() == 61 and p0 != null and p0.team == "them" and p0.pos == e0.pos and p0.hp == e0.hp and p0.max_hp == e0.max_hp and absf(p0.R - float(e0.R)) < 1e-6 and md.place(p0, 0.0), [px0, p0 != null])
	check("the screen's own panel for it: the four peoples in their order (1 to 4), yours lit, each one's own health under it (all full: 500, 800, 1000, 700); the elves left counted",
		H0.get("swap", false) and str(H0.title) == "스테이지 6-1 · 교대 모드" and (H0.party as Array).map(func(q): return q.race) == Races.ORDER and bool(H0.party[0].me) and not bool(H0.party[1].me)
		and (H0.party as Array).map(func(q): return float(q.hp)) == [500.0, 800.0, 1000.0, 700.0] and (H0.party as Array).all(func(q): return bool(q.alive) and absf(float(q.q) - 1.0) < 1e-6)
		and str(H0.sub).begins_with("엘프 61 남음"), [H0.get("title"), H0.get("sub"), (H0.party as Array).map(func(q): return [q.hp, q.q, q.alive])])
	# ---- swapping ----
	_wood_alone(en); pl.reset(-60.0, 0.0, -PI / 2.0); pl.invuln = 0.0; _wood_hp(gm, pl, 500.0); _wood_tick(gm, en, pl, g, pr, w, cam, 0.1)
	pl.hurt(100.0, pl.pos + Vector3(5.0, 1.0, 0.0), "body"); var hp_elf := [me.hp, pl.hp]
	me.gauge = 400.0; hints.clear()
	rm.press["switch"] = true; _wood_tick(gm, en, pl, g, pr, w, cam, 1.0 / 30.0)
	var to_dw := [me.race, me.hp, me.max_hp, pl.hp, pl.max_hp, absf(me.gauge - 400.0) < 1.0, absf(pl.eye - float(Races.R.dwarf.eye)) < 1e-6, absf(me.H - float(Races.R.dwarf.h)) < 1e-6, hints.any(func(t): return str(t).begins_with("드워프(으)로 교대 · 체력 800"))]
	var H_dw: Dictionary = md.hud(); var elf_waits := [float(md.hp_of.elf), float(H_dw.party[0].hp), absf(float(H_dw.party[0].q) - 0.8) < 1e-6, bool(H_dw.party[1].me), float(H_dw.party[1].hp)]
	rm.press["switch_2"] = true; _wood_tick(gm, en, pl, g, pr, w, cam, 1.0 / 30.0); var soon := [me.race, hints.any(func(t): return str(t).begins_with("교대 대기"))]
	_wood_tick(gm, en, pl, g, pr, w, cam, 1.0); rm.press["switch_2"] = true; _wood_tick(gm, en, pl, g, pr, w, cam, 1.0 / 30.0); var to_orc := [me.race, me.hp, me.max_hp, pl.max_hp]
	_wood_tick(gm, en, pl, g, pr, w, cam, 1.0); rm.press["switch"] = true; _wood_tick(gm, en, pl, g, pr, w, cam, 1.0 / 30.0); var to_dm := [me.race, me.hp, me.max_hp]
	_wood_tick(gm, en, pl, g, pr, w, cam, 1.0); rm.press["switch"] = true; _wood_tick(gm, en, pl, g, pr, w, cam, 1.0 / 30.0); var round_back := [me.race, me.hp, me.max_hp, pl.hp, pl.max_hp]
	_wood_tick(gm, en, pl, g, pr, w, cam, 1.0); var same := md.swap("elf"); var H1: Dictionary = md.hud()
	check("Tab makes you the next of the four where you stand (elf, dwarf, orc, demon, and round again), 1 to 4 that one: that people's body and its own health (1.36.0: the dwarf a full 800 though the elf had lost 100; the elf's 400 waits as it was and is there when you come back), the same gauge; once a second at most (the screen says how long to wait)",
		hp_elf == [400.0, 400.0] and to_dw == ["dwarf", 800.0, 800.0, 800.0, 800.0, true, true, true, true] and elf_waits == [400.0, 400.0, true, true, 800.0] and soon == ["dwarf", true]
		and to_orc == ["orc", 1000.0, 1000.0, 1000.0] and to_dm == ["demon", 700.0, 700.0] and round_back == ["elf", 400.0, 500.0, 400.0, 500.0] and not same
		and md.swaps == 4 and bool(H1.party[0].me) and not bool(H1.party[2].me) and (H1.party as Array).map(func(q): return float(q.hp)) == [400.0, 800.0, 1000.0, 700.0], [hp_elf, to_dw, elf_waits, soon, to_orc, to_dm, round_back, md.swaps])
	# ---- each people keeps its own weapon as it was left, cooling the while ----
	md.swap_t = 0.0; me.ammo = 3; me.reload_t = 0.0; me.skill_n = 0; me.skill_t = 5.0   # (the elf: three bolts left, Shift spent)
	md.swap("dwarf"); var dw_full := me.ammo == rm.kit.mag(me) and me.reload_t == 0.0; me.ammo = 1
	_wood_tick(gm, en, pl, g, pr, w, cam, 6.0); md.swap("elf"); var elf_back := [me.ammo, me.skill_n]
	_wood_tick(gm, en, pl, g, pr, w, cam, 1.1); md.swap("dwarf"); var dw_back := me.ammo
	md.swap_t = 0.0; md.swap("elf"); me.ammo = 0; me.reload_t = 1.0; md.swap_t = 0.0; md.swap("orc")   # (swapped away in the middle of a reload)
	_wood_tick(gm, en, pl, g, pr, w, cam, 1.5); md.swap("elf"); var reloaded := [me.ammo == rm.kit.mag(me), me.reload_t]
	check("each people keeps its own weapon while it waits, as it was left: the elf's three bolts are three when it comes back (no refill), its Shift came back the while; the dwarf's one shell is one; a reload under way when you swapped has ended by the time you are back",
		dw_full and int(elf_back[0]) == 3 and int(elf_back[1]) >= 1 and dw_back == 1 and reloaded[0] and float(reloaded[1]) == 0.0, [dw_full, elf_back, dw_back, reloaded])
	# ---- when you cannot swap ----
	_wood_tick(gm, en, pl, g, pr, w, cam, 1.1); hints.clear(); var race0 := me.race
	me.cast_t = 0.5; var no_cast := md.swap("dwarf"); me.cast_t = 0.0
	me.dash_t = 0.3; var no_dash := md.swap("dwarf"); me.dash_t = 0.0
	me.stun_t = 0.5; var no_stun := md.swap("dwarf"); me.stun_t = 0.0
	check("no swap in the middle of an ultimate, a dash or a stun (the screen says why); you stay who you are",
		not no_cast and not no_dash and not no_stun and me.race == race0 and ["비전 비기 중에는 교대할 수 없습니다", "이동기 중에는 교대할 수 없습니다", "경직 중에는 교대할 수 없습니다"].all(func(t): return hints.has(t)), [hints])
	# ---- your people's weapon strikes an elf through its shadow: each of the four, with its own weapon ----
	var hit_bad := []; var reach := {"elf": 12.0, "dwarf": 4.0, "orc": 1.8, "demon": 8.0}
	for race: String in Races.ORDER:
		_wood_alone(en); md.swap_t = 0.0
		if me.race != race: md.swap(race)
		pl.reset(-78.0, -4.0, -PI / 2.0); pl.invuln = 0.0; _wood_hp(gm, pl, float(ModeSwap.HP[me.race])); pl.update(0.0, cam, 0.0)   # (fifty metres of flat, open ground beside the path)
		me.ammo = rm.kit.mag(me); me.reload_t = 0.0; me.heat = 0.0; me.seal_t = 0.0; me.fire_t = 0.0
		var tg := _wood_elf(en, "elf_mage", -78.0 + float(reach[race]), 0.0, -4.0); tg.T = tg.T.duplicate(); tg.T.sight = 0.0
		_wood_tick(gm, en, pl, g, pr, w, cam, 0.1)
		var tgp: Realm.Fighter = md.proxies.get(tg.get_instance_id()); var dealt0 := me.dealt; var atk0 := me.atk; var ah0 := me.atk_hits
		g.trigger = true; _wood_tick(gm, en, pl, g, pr, w, cam, 0.8); g.trigger = false; _wood_tick(gm, en, pl, g, pr, w, cam, 0.5)
		var ok := tgp != null and tg.hp < tg.max_hp and me.dealt > dealt0 and (absf(tgp.hp - maxf(0.0, tg.hp)) < 1e-3 or not tg.alive)
		var counted := me.atk > atk0 and me.atk_hits > ah0 and me.atk_hits - ah0 <= me.atk - atk0
		if not (ok and counted): hit_bad.push_back([race, tg.hp, tgp != null, me.dealt - dealt0, me.atk - atk0, me.atk_hits - ah0])
	var sheet := [gm.stats.shots, gm.stats.hits, me.atk, me.atk_hits]
	check("each of the four peoples' weapons strikes an elf in front of you (the crossbow at 12 m, the cannon at 4, the sword at arm's length, the staff at 8): the elf takes it and its shadow shows it, it counts as yours, and the result sheet's aim counts your attacks and those that struck (as it counts a gun's shots and hits)",
		hit_bad.is_empty() and int(sheet[0]) == int(sheet[2]) and int(sheet[1]) == int(sheet[3]) and int(sheet[0]) > 0 and int(sheet[1]) <= int(sheet[0]), [hit_bad, sheet])
	# ---- a kill: the wood's pay and count, and your fighter's kill and gauge; its shadow gone with it ----
	_wood_alone(en); var kc := _wood_elf(en, "elf_ranger", -50.0, 0.0, 0.0); kc.T = kc.T.duplicate(); kc.T.sight = 0.0; _wood_tick(gm, en, pl, g, pr, w, cam, 0.1)
	var kcp: Realm.Fighter = md.proxies.get(kc.get_instance_id()); Store.save.money = 0; var kills0 := gm.kills; var mk0 := me.kills; me.gauge = 0.0
	var kd := rm.hurt(kcp, 130.0, "physical", me, {"head": 1.0}); _wood_tick(gm, en, pl, g, pr, w, cam, 1.0 / 30.0)
	check("a kill through the shadow is the wood's (it pays 1,200 doubled and counts toward the stage) and your fighter's (a kill, the gauge for the blow and for the kill); the shadow is gone with its elf",
		kd == 130.0 and not kc.alive and gm.kills == kills0 + 1 and int(Store.save.money) == 1200 * Store.PAY and me.kills == mk0 + 1 and absf(me.gauge - 230.0) < 1.0 and not rm.all.has(kcp) and not md.proxies.has(kc.get_instance_id()),
		[kd, kc.alive, gm.kills - kills0, Store.save.money, me.kills - mk0, me.gauge])
	# ---- the elves' blows land on the health of the people you are, and no other ----
	_wood_alone(en); fk.clear(); pl.reset(-68.0, 0.0, -PI / 2.0); pl.invuln = 0.0; md.swap_t = 0.0
	if me.race != "dwarf": md.swap("dwarf")
	_wood_hp(gm, pl, 800.0); var rgx_others := [md.hp_of.elf, md.hp_of.orc, md.hp_of.demon]
	var rgx := _wood_elf(en, "elf_ranger", -60.0, 0.0, 0.0); rgx.k.cd = 0.5; _wood_tick(gm, en, pl, g, pr, w, cam, 1.6); var rgx_dealt := float(fk.dealt.get("bolt", 0.0))
	check("the elves' blows land on the health of the people you are (a crossbow's bolts on the dwarf here, out of its own 800): what they took is what the dwarf has lost, the screen's health the same; the three waiting keep theirs",
		rgx_dealt > 0.0 and absf(me.hp - (800.0 - rgx_dealt)) < 1e-3 and pl.hp == me.hp and pl.max_hp == 800.0 and [md.hp_of.elf, md.hp_of.orc, md.hp_of.demon] == rgx_others, [rgx_dealt, me.hp, pl.hp, rgx_others])
	# ---- the moonwell mends the one you are, not the ones waiting; your people's weapon gives you away in its mist ----
	_wood_alone(en); md.swap_t = 0.0; md.hp_of.elf = 200.0; md.hp_of.orc = 300.0
	pl.reset(ElfWood.WELL.x, ElfWood.WELL.z + 0.5, -PI / 2.0); pl.pos.y = ElfWood.WELL.y; _wood_hp(gm, pl, 400.0)
	_wood_tick(gm, en, pl, g, pr, w, cam, 2.0); var wl_hp := me.hp; var wl_wait := [md.hp_of.elf, md.hp_of.orc]
	_wood_tick(gm, en, pl, g, pr, w, cam, 4.5); var wl_hid := W.hides(pl, 20.0)
	me.ammo = rm.kit.mag(me); me.fire_t = 0.0; g.trigger = true; _wood_tick(gm, en, pl, g, pr, w, cam, 1.0 / 30.0); g.trigger = false; _wood_tick(gm, en, pl, g, pr, w, cam, 1.0 / 30.0); var wl_shot := W.hides(pl, 20.0)
	_wood_tick(gm, en, pl, g, pr, w, cam, 2.2); var wl_again := W.hides(pl, 20.0)
	check("the moonwell mends the health of the people you are 30 a second (1.33.0; the dwarf here), not the ones waiting (the elf's 200 and the orc's 300 stay as they are; 1.36.0, the owner's); the team battles' well is not at it as well; in its mist your people's weapon gives you away as a gun did: two seconds, then hidden again",
		me.race == "dwarf" and absf(wl_hp - 460.0) < 1.0 and wl_wait == [200.0, 300.0] and wl_hid and not wl_shot and wl_again and not md.circles(), [me.race, wl_hp, wl_wait, wl_hid, wl_shot, wl_again])
	# ---- the portals carry you as they always did (the wood's: a second and a half between two); never the shadows ----
	var po0: Dictionary = W.portals[0]; var po1: Dictionary = W.portals[1]
	md.swap_t = 0.0; md.swap("orc"); pl.pos = po0.a; pl.vel = Vector3.ZERO; W.port_cd = 0.0; _wood_tick(gm, en, pl, g, pr, w, cam, 0.1)
	var sp_a := pl.pos.distance_to(po0.b) < 0.3 and me.pos.distance_to(po0.b) < 0.3
	pl.pos = po1.a; _wood_tick(gm, en, pl, g, pr, w, cam, 0.1); var sp_wait := pl.pos.distance_to(po1.a) < 0.5
	_wood_tick(gm, en, pl, g, pr, w, cam, 1.6); var sp_b := pl.pos.distance_to(po1.b) < 0.3
	var pe := _wood_elf(en, "elf_ranger", (po0.a as Vector3).x, (po0.a as Vector3).y, (po0.a as Vector3).z); pe.T = pe.T.duplicate(); pe.T.sight = 0.0
	_wood_tick(gm, en, pl, g, pr, w, cam, 0.5); var pe_px: Realm.Fighter = md.proxies.get(pe.get_instance_id())
	var pe_stay: bool = pe_px != null and pe_px.port_t == 0.0 and pe_px.pos.distance_to(pe.pos) < 0.01
	check("the portals carry you as they always did, whoever you are (the orc here): a second and a half before the next takes you (the wood's own, not the team battles' fifteen); an elf's shadow on a portal goes nowhere",
		sp_a and sp_wait and sp_b and pe_stay, [sp_a, sp_wait, sp_b, pe_stay])
	# ---- a puffball bursts to your people's weapons ----
	_wood_alone(en); var pf: Dictionary = W.puffs[0]; var pf_c = pf.c; var pf_th = md.puffs.get(pf_c)
	pl.pos = Vector3(float(pf.x) - 6.0, 0.0, float(pf.z)); pl.vel = Vector3.ZERO; _wood_tick(gm, en, pl, g, pr, w, cam, 0.1)
	var pf_hit: float = rm.kit.hurt_thing(pf_th, 5.0, "arcane", me) if pf_th != null else 0.0
	var pf_got := [pf_th != null, pf_hit > 0.0, pf.c == null, absf(float(pf.lift) - 4.0) < 1e-6]
	_wood_tick(gm, en, pl, g, pr, w, cam, 0.1); var pf_gone := not md.puffs.has(pf_c)
	_wood_tick(gm, en, pl, g, pr, w, cam, 13.5); var pf_back: bool = pf.c != null and md.puffs.has(pf.c)   # (its lift four seconds, then nine to grow)
	check("a gravity-spore puffball is something your people's weapons strike too: one blow bursts it (its lift as ever), and grown back it can be struck again",
		pf_got == [true, true, true, true] and pf_gone and pf_back, [pf_got, pf_gone, pf_back])
	# ---- a people that falls is out for good, and the next one standing takes its place there and then (1.36.0) ----
	_wood_alone(en); md.swap_t = 0.0
	if me.race != "orc": md.swap("orc")
	md.hp_of.elf = 300.0; md.hp_of.dwarf = 800.0; md.hp_of.demon = 650.0   # (the three waiting, as they were left)
	var fl_at := pl.pos; var banners: Array = []; var banner0: Callable = gm.banner; gm.banner = func(t: String, s: String, _sec: float) -> void: banners.push_back([t, s])
	var feeds: Array = []; var feed0: Callable = gm.feed; gm.feed = func(t: String, _k) -> void: feeds.push_back(t)   # (Game.say_feed: the words and a kind)
	hints.clear(); var deaths0 := me.deaths
	rm.hurt(me, 99999.0, "physical", null, {}); var fl1 := [me.alive, me.race, me.hp, me.max_hp, pl.hp, pl.max_hp, pl.out, gm.ended, md.phase, bool(md.fallen.get("orc", false)), md.standing()]
	_wood_tick(gm, en, pl, g, pr, w, cam, 1.0); var fl1b := [me.alive, me.race, gm.ended, pl.out, pl.pos.distance_to(fl_at) < 0.5]
	var fl_banner := banners.any(func(b): return str(b[0]) == "오크가 쓰러졌습니다" and str(b[1]).begins_with("악마로 교대 · 남은 종족 3")) and not banners.any(func(b): return str(b[0]) == "쓰러졌습니다")
	var fl_feed := feeds.has("오크가 쓰러졌습니다 · 악마로 교대") and not feeds.any(func(t): return str(t).ends_with("에게 쓰러졌습니다"))
	check("a people that falls is out for good, and the next of the four still standing takes its place there and then (1.36.0, the owner's): the orc down, the demon up where it fell with its own 650 as it was left, on your feet; the stage goes on; the screen (and the kill log) says who fell and who took over, not that you are down",
		fl1 == [true, "demon", 650.0, 700.0, 650.0, 700.0, false, false, "fight", true, 3] and fl1b == [true, "demon", false, false, true] and fl_banner and fl_feed and me.deaths == deaths0 + 1, [fl1, fl1b, banners, feeds])
	md.swap_t = 0.0; var no_orc := md.swap("orc"); var no_orc_hint := hints.has("오크는 쓰러져서 고를 수 없습니다")
	md.swap_t = 0.0; md.swap("dwarf"); _wood_tick(gm, en, pl, g, pr, w, cam, 1.1)
	rm.press["switch"] = true; _wood_tick(gm, en, pl, g, pr, w, cam, 1.0 / 30.0); var tab_skips := me.race   # (the dwarf's next is the orc, fallen: the demon)
	var H2: Dictionary = md.hud()
	check("a fallen people cannot be picked again (the screen says so) and Tab passes it by (from the dwarf to the demon, past the fallen orc); on the screen its place is crossed out, with no health",
		not no_orc and no_orc_hint and tab_skips == "demon" and not bool(H2.party[2].alive) and float(H2.party[2].hp) == 0.0 and float(H2.party[2].q) == 0.0
		and bool(H2.party[3].me) and bool(H2.party[0].alive) and bool(H2.party[1].alive) and bool(H2.party[3].alive), [no_orc, hints, tab_skips, H2.party])
	# ---- the last of the four down and the stage is lost ----
	rm.hurt(me, 99999.0, "physical", null, {}); var fl2 := [me.alive, me.race]   # (the demon down: the elf next)
	rm.hurt(me, 99999.0, "physical", null, {}); var fl3 := [me.alive, me.race]   # (the elf down: the dwarf next)
	var fl4_race := me.race; rm.hurt(me, 99999.0, "physical", null, {}); _wood_tick(gm, en, pl, g, pr, w, cam, 1.0)
	check("the last of the four down and the stage is lost there and then (the demon, the elf, then the dwarf, one after another): no coming back, no other of the four to go on with",
		fl2 == [true, "elf"] and fl3 == [true, "dwarf"] and fl4_race == "dwarf" and not me.alive and gm.ended and gm.result == "dead" and me.back_t == 0.0 and md.phase == "end" and md.standing() == 0 and md.falls == 4
		and pl.out and not md.swap("elf"), [fl2, fl3, fl4_race, me.alive, gm.ended, gm.result, md.phase, md.standing(), md.falls])
	gm.banner = banner0; gm.feed = feed0
	# ---- its words ----
	var fu := Ui.new(); fu.game = gm
	fu.f_title = load("res://fonts/blackhansans_BlackHanSans-Regular.ttf"); fu.f_body = load("res://fonts/ibmplexsanskr_IBMPlexSansKR-Regular.ttf")
	fu.f_bold = load("res://fonts/ibmplexsanskr_IBMPlexSansKR-SemiBold.ttf"); fu.f_mono = load("res://fonts/ibmplexmono_IBMPlexMono-SemiBold.ttf")
	add_child(fu); fu._build_brief(); fu._build_loadout(); fu._build_shop(); fu._build_over(); fu._build_dialog()
	fu.tac = TacMap.new(); fu.tac.game = gm; fu.tac.f_mono = fu.f_mono; fu.tac.f_bold = fu.f_bold
	fu.open_brief(10); var sw_picks := {}
	for b in fu.find_children("*", "Button", true, false):
		if b.has_meta("pick") and b.visible: sw_picks[str(b.get_meta("pick"))] = not b.disabled
	var sw_title: String = fu.br_title.text; var sw_note: String = fu.br_note.text; var sw_gear: String = fu.br_gear.text
	Store.settings.altarMode = "solo"; fu.open_brief(16); var b6_note: String = fu.br_note.text
	fu.queue_free()
	var s6_notes := [10, 11, 13, 16].all(func(s6): return str(Ui.NOTE[s6]).contains("보스전 총·헬멧·제트팩"))
	check("its words: the stage board and the briefing say you start as the elf and swap among the four with Tab (or 1 to 4), each people its own health (the briefing gives the four numbers), a fallen one gives way to the next and all four down is the end; the briefing's modes are the swap mode and the two team battles",
		str(Ui.NOTE[10]).contains("엘프로 시작") and str(Ui.NOTE[10]).contains("체력은 종족마다 따로") and str(Ui.NOTE[10]).contains("넷 다 쓰러지면 끝") and sw_title.contains("교대 모드") and sw_note.contains("엘프로 시작")
		and sw_note.contains("엘프 500 · 드워프 800 · 오크 1000 · 악마 700") and sw_note.contains("다음 종족이 그 자리에서 이어받습니다") and sw_note.contains("넷 다 쓰러지면 끝") and sw_note.contains("지금 싸우는 종족만")
		and sw_gear.contains("엘프로 시작") and sw_gear.contains("Tab(또는 1~4)") and sw_gear.contains("체력은 종족마다 따로")
		and md.brief_line().contains("넷 다 쓰러지면 끝") and md.brief().size() == 4 and sw_picks.get("solo", false) and sw_picks.get("sanctum", false) and sw_picks.get("siege", false), [sw_title, sw_note, sw_gear, sw_picks])
	check("stage 6's every part says no gun won from the bosses, no helmet, vest or jetpack is wanted there (the stage board's notes, the briefing); 6-B on your own with your guns: the basic and the rented ones do",
		s6_notes and sw_note.contains(Game.ST6_GEAR) and sw_note.contains("종족의 무기와 기술로 싸웁니다") and b6_note.contains(Game.ST6_GEAR) and b6_note.contains("기본 총과 빌린 총으로 충분합니다")
		and Game.ST6_GEAR.contains("헬멧") and Game.ST6_GEAR.contains("제트팩") and Game.ST6_GEAR.contains("필요 없습니다"), [sw_note, b6_note])
	gm.hint = hint0; Store.settings.realmRace = "elf"; Store.settings.realmBomb = "oil"; Store.settings.realmMode = "solo"; Store.settings.altarMode = "solo"
	gm.begin(1); Store.save = save0

## stage 6's team battles (scripts/realm*.gd, mode_sanctum.gd, mode_siege.gd): the four peoples and their arms, by the design
## papers' numbers; the elements; the ultimates and their gauge; the rune altar; the two matches by their rules; the music
func _realm_fights(gm: Game, en: Enemies, pl: Player, g: Guns, pr: Proj, w: World, cam: Camera3D, fxn: Fx, lt) -> void:
	reset_test_state(); seed(620)
	var save0: Dictionary = Store.save; var E := -PI / 2.0
	gm.begin(10); var sw0: Realm = gm.rm
	var sw0_us: int = sw0.all.filter(func(f): return f.team == "us").size() if sw0 != null else -1; var sw0_px: int = sw0.all.filter(func(f): return f.brain.has("proxy")).size() if sw0 != null else -1
	check("stage 6-1 on your own is the swap mode now (no team battle unless one is picked on the briefing): you alone on your side, the elf to start, with the elf's own 500 health (1.36.0; a thousand shared before); the wood's 61 elves (each shadowed by a fighter of theirs with no body of its own); no gun of yours",
		sw0 != null and sw0.mode is ModeSwap and Realm.picked() == "solo" and en.list.size() == 61 and sw0.me != null and sw0.me.race == "elf" and sw0.me.hp == float(ModeSwap.HP.elf) and float(ModeSwap.HP.elf) == 500.0
		and pl.max_hp == float(ModeSwap.HP.elf) and pl.realm and sw0_us == 1 and sw0_px == 61, [Realm.picked(), en.list.size(), sw0 != null, sw0_us, sw0_px])
	Store.settings.realmMode = "sanctum"; Store.settings.realmRace = "elf"; Store.settings.realmBomb = "oil"
	gm.begin(10); var rm: Realm = gm.rm; var kit: RealmKit = rm.kit; var md: ModeSanctum = rm.mode; var me: Realm.Fighter = rm.me
	rm.ai_off = true; rm.log_on = true; rm.look.base_shield(false)
	var A := Vector3(-78.0, 0.0, -4.0)   # the west end of fifty metres of flat, open ground beside the path
	var step := func(secs: float, dt := 1.0 / 120.0) -> void:
		var t := 0.0
		while t < secs - 1e-9: pl.update(dt, cam, 0.0); rm.update(dt); t += dt
	var foe := func(race: String) -> Realm.Fighter:
		for f: Realm.Fighter in rm.all:
			if f.team == "them" and f.race == race: return f
		return null
	var ally := func(race: String) -> Realm.Fighter:
		for f: Realm.Fighter in rm.all:
			if f.team == "us" and f.race == race and not f.me: return f
		return null
	# everyone whole, nothing on anyone, the others out of the way; you one of a people on the path, looking east
	var set_up := func(race: String) -> void:
		kit.clear(); rm.log.clear(); rm.marks.clear(); rm.resonant = ""; rm.flash.clear(); var i := 0
		md.gauge = {"us": 0.0, "them": 0.0}; md.overtime = false; md.resonated = false; md.set_phase("fight")
		for f: Realm.Fighter in rm.all:
			f.runes = {"a": "", "b": "", "c": ""}; f.max_hp = float(Races.R[f.race].hp); rm.mend(f); f.gauge = 0.0; f.kills = 0; f.deaths = 0; f.assists = 0; f.bonus = 0
			if not f.me: f.pos = Vector3(-132.0 + i * 3.0, 0.0, 18.0 if f.team == "us" else -18.0); f.aim = Vector3(1, 0, 0); f.vel = Vector3.ZERO; i += 1
		rm.become(me, race); rm.mend(me); me.gauge = 0.0; me.pos = A; pl.reset(A.x, A.z, E); pl.pos = A; g.trigger = false; g.ads_held = false; rm.press.clear(); pl.in_f = 0.0; pl.in_s = 0.0; rm.log.clear()
	var put := func(f: Realm.Fighter, x: float, z := 0.0, tough := true) -> void:   # someone set before you, facing you (tough: he will not fall to what a check throws at him)
		f.pos = A + Vector3(x, 0, z); f.aim = Vector3(-1, 0, 0); f.yaw = PI / 2.0
		if tough: f.max_hp = 9000.0; f.hp = 9000.0
	var aim := func(at: Vector3) -> void:
		var d := (at - (pl.pos + Vector3(0, me.eye, 0))).normalized(); pl.yaw = atan2(-d.x, -d.z); pl.pitch = asin(d.y)
	var hurts := func(v: Realm.Fighter, src := "") -> Array: return rm.log.filter(func(q): return q[0] == "hurt" and int(q[1]) == v.id and (src == "" or str(q[5]) == src))
	var total := func(v: Realm.Fighter, src := "") -> float:
		var s := 0.0
		for q: Array in rm.log:
			if q[0] == "hurt" and int(q[1]) == v.id and (src == "" or str(q[5]) == src): s += float(q[3])
		return s
	var noted := func(what: String) -> Array: return rm.log.filter(func(q): return q[0] == what)
	var near := func(a: float, b: float, tol := 0.01) -> bool: return absf(a - b) <= tol
	var tough_me := func() -> void: me.max_hp = 9000.0; me.hp = 9000.0
	# the result sheet as it is shown once a match is over: [the screen, its stamp, its title, its kills line] (a sheet of its own, freed at once)
	var sheet := func() -> Array:
		var fu := Ui.new(); fu.game = gm
		fu.f_title = load("res://fonts/blackhansans_BlackHanSans-Regular.ttf"); fu.f_body = load("res://fonts/ibmplexsanskr_IBMPlexSansKR-Regular.ttf")
		fu.f_bold = load("res://fonts/ibmplexsanskr_IBMPlexSansKR-SemiBold.ttf"); fu.f_mono = load("res://fonts/ibmplexmono_IBMPlexMono-SemiBold.ttf")
		add_child(fu); fu._build_brief(); fu._build_loadout(); fu._build_shop(); fu._build_over(); fu._build_dialog()
		fu.show_result(gm.result)
		var out := [fu.cur, (fu.ov.stamp as Label).text, (fu.ov.title as Label).text, (fu.ov.kills as Label).text]
		fu.queue_free()
		return out

	# ---- the peoples ----
	var per := {"us": {}, "them": {}}
	for f: Realm.Fighter in rm.all: per[f.team][f.race] = int(per[f.team].get(f.race, 0)) + 1
	set_up.call("orc"); me.stacks = 3; var orc3 := rm.speed_of(me)
	set_up.call("demon"); me.heat = 85.0; var hot_sp := rm.speed_of(me); me.heat = 10.0; var cold_sp := rm.speed_of(me)
	check("a team battle on the Silverwood is five a side: you and one of each of the four peoples against one of each and one more (no people more than twice on a side); and the peoples are the papers': an elf 175 health at 6.2 m/s, a demon 200 at 5.8 (6.5 at critical heat), a dwarf 225 at 5.3, an orc 275 at 5.7 (7.07 at three stacks of bloodlust)",
		rm.all.size() == 10 and rm.team_of("us").size() == 5 and rm.team_of("them").size() == 5 and me.team == "us" and per.us.values().max() <= 2 and per.them.values().max() <= 2 and per.us.size() == 4 and per.them.size() == 4
		and Races.R.elf.hp == 175.0 and Races.R.elf.speed == 6.2 and Races.R.demon.hp == 200.0 and Races.R.demon.speed == 5.8 and Races.R.dwarf.hp == 225.0 and Races.R.dwarf.speed == 5.3 and Races.R.orc.hp == 275.0 and Races.R.orc.speed == 5.7
		and near.call(orc3, 7.068, 0.005) and near.call(hot_sp, 6.496, 0.005) and near.call(cold_sp, 5.8), [per, orc3, hot_sp])
	check("each weapon held down deals what the papers reckon: the crossbow 84 a second with its reloads (34 a shot, 3.5 a second, twelve in it, 1.4 s to load), the staff 153 at critical heat (15 a shot, nine a second, and 18 of burning), the cannon about 110 (ten shards of 14, 1.1 a second, five in it, 1.8 s to load); the sword's three blows and its wave are 255 in 2.25 s, 113 a second (the papers' table says 133 for the same blows; their own sum of the blows, 65 + 65 + 80 + 45, is what is kept)",
		absf(Races.dps("elf") - 84.5) < 0.6 and Races.dps("demon") == 153.0 and absf(Races.dps("dwarf") - 110.3) < 0.5 and absf(Races.dps("orc") - 113.33) < 0.1, [Races.dps("elf"), Races.dps("dwarf"), Races.dps("orc"), Races.dps("demon")])
	check("the four elements swing a hit by 15% and no more: arcane up against a shield or an orc's bloodlust and down through fog or frost; fire up against oil and plants and down against a dwarf; physical up against made things (a turret, a trap, the nucleus' body) and down against a demon just out of his shadow step; alchemy up against a demon at critical heat; and arcane bites the nucleus' shield a fifth harder",
		Races.affinity("arcane", {"shield": true}) == 1.15 and Races.affinity("arcane", {"fog": true}) == 0.85 and Races.affinity("arcane", {}) == 1.0 and Races.affinity("fire", {"plant": true}) == 1.15 and Races.affinity("fire", {"dwarf": true}) == 0.85
		and Races.affinity("physical", {"made": true}) == 1.15 and Races.affinity("physical", {"phased": true}) == 0.85 and Races.affinity("alchemy", {"critical": true}) == 1.15 and Races.affinity("alchemy", {"dwarf": true}) == 1.0 and Races.SHIELD_ARCANE == 1.2)

	# ---- the elves' repeater ----
	set_up.call("elf"); var dm: Realm.Fighter = foe.call("demon"); put.call(dm, 15.0)
	aim.call(dm.pos + Vector3(0, 1.0, 0)); g.trigger = true; step.call(1.0)
	var first4: Array = hurts.call(dm, "arrow"); var ammo1 := me.ammo
	step.call(2.3); var all12: Array = hurts.call(dm, "arrow"); var empty := me.ammo == 0 and me.reload_t > 0.0
	step.call(1.45); var loaded := me.reload_t <= 0.0 and me.ammo >= 11
	check("the elf's arcane repeater: 3.5 arrows a second (four in the first second), 34 each to the body, twelve to the magazine, then 1.4 s while its core draws mana in",
		first4.size() == 4 and ammo1 == 8 and first4.all(func(q): return float(q[3]) == 34.0 and q[4] == "arcane") and all12.size() == 12 and empty and loaded, [first4.size(), ammo1, all12.size(), empty, loaded, me.ammo])
	set_up.call("elf"); put.call(dm, 15.0, 0.0, false); aim.call(dm.pos + Vector3(0, dm.H - 0.1, 0)); g.trigger = true; step.call(0.3)
	aim.call(dm.pos + Vector3(0, 1.0, 0)); var t_kill := 0.3
	while dm.alive and t_kill < 2.0: step.call(1.0 / 120.0); t_kill += 1.0 / 120.0
	var four: Array = hurts.call(dm, "arrow")
	check("two arrows to a demon's head (68 each, twice the body's) and two to his body are 204: more than his 200, the fourth arrow leaving the bow 0.86 s after the first",
		four.size() == 4 and float(four[0][3]) == 68.0 and float(four[1][3]) == 68.0 and float(four[2][3]) == 34.0 and not dm.alive and t_kill < 1.0 and t_kill > 0.86, [four.map(func(q): return q[3]), t_kill])
	g.trigger = false
	# the heavy shot: drawn 0.9 s, through everyone in its way; let go early it is not shot at all
	set_up.call("elf"); var oc: Realm.Fighter = foe.call("orc"); var dw: Realm.Fighter = foe.call("dwarf"); put.call(oc, 15.0); put.call(dw, 18.0)
	aim.call(A + Vector3(15.0, 1.0, 0)); g.ads_held = true; step.call(0.5); var half_drawn := not me.charged; g.ads_held = false; step.call(0.2); var none_yet := rm.log.is_empty() and me.ammo == 12
	g.ads_held = true; step.call(0.92); var drawn := me.charged; g.ads_held = false; step.call(0.4)
	var b1: Array = hurts.call(oc, "big"); var b2: Array = hurts.call(dw, "big")
	check("its heavy shot: the right button held 0.9 s, then let go: 95 to the body of everyone in its way, one after another (let go before it is drawn full, nothing is shot and no arrow spent)",
		half_drawn and none_yet and drawn and b1.size() == 1 and float(b1[0][3]) == 95.0 and b2.size() == 1 and float(b2[0][3]) == 95.0 and me.ammo == 11, [half_drawn, none_yet, drawn, b1, b2, me.ammo])
	set_up.call("elf"); put.call(dm, 20.0); aim.call(A + Vector3(10.0, 0.0, 0)); g.ads_held = true; step.call(0.92); g.ads_held = false; step.call(0.5)
	var gl: Array = noted.call("glance"); var bh: Array = hurts.call(dm, "big")
	check("the heavy shot glances off the ground or a wall once: shot at the ground half way to a demon, it comes up into his chest",
		gl.size() == 1 and bh.size() == 1 and float(bh[0][3]) == 95.0, [gl, bh])
	set_up.call("elf"); me.runes.a = "elf_prism"; aim.call(A + Vector3(10.0, 0.0, 0)); g.ads_held = true; step.call(0.92); g.ads_held = false
	var split := 0; var each := 0.0; var left := -1; var tt := 0.0
	while tt < 0.3 and split == 0:
		step.call(1.0 / 120.0); tt += 1.0 / 120.0
		if not (noted.call("glance") as Array).is_empty(): split = kit.shots.size(); each = float(kit.shots[0].dmg); left = int(kit.shots[0].bounces)
	check("the prism rune: at its first glance the heavy arrow becomes two, each 60% as strong, with one more glance left in them",
		split == 2 and near.call(each, 57.0) and left == 1, [split, each, left])
	# arcane sight
	set_up.call("elf"); var el: Realm.Fighter = foe.call("elf"); put.call(dm, 25.0, 0.0); put.call(oc, 25.0, 6.0); put.call(dw, 25.0, -6.0); put.call(el, 40.0, 3.0)
	dm.fired_t = 1.0; oc.fired_t = 9.0; dw.fired_t = 1.0; el.fired_t = 1.0; kit.lay("smoke", dw.pos, dw, 5.5, 9.0)
	aim.call(A + Vector3(25.0, 1.0, 0)); g.ads_held = true; step.call(0.75); var not_yet := dm.mark_t <= 0.0; step.call(0.1)
	check("the elf's arcane sight: the heavy shot held drawn 0.8 s shows, for 1.5 s, the foes within 35 m who fired in the last few seconds; not one who did not, nor one in smoke, nor one farther off",
		not_yet and near.call(dm.mark_t, 1.5, 0.06) and oc.mark_t <= 0.0 and dw.mark_t <= 0.0 and el.mark_t <= 0.0, [not_yet, dm.mark_t, oc.mark_t, dw.mark_t, el.mark_t])
	g.ads_held = false

	# ---- the dwarves' scatter-cannon ----
	set_up.call("dwarf"); put.call(oc, 3.0); aim.call(oc.pos + Vector3(0, 1.1, 0)); var rp0 := pl.recoil_pitch
	g.trigger = true; step.call(0.02); var one: Array = hurts.call(oc, "cannon"); var kickd := pl.recoil_pitch - rp0; var shoved := oc.push.length() > 1.0; var held_up := oc.delay_t > 0.2
	oc.pos = A + Vector3(3.0, 0, 0); oc.push = Vector3.ZERO; step.call(2.0); var three := (noted.call("blast") as Array).size()
	check("the dwarf's rune steam cannon: ten shards of 14 in a narrow cone, all 140 into an orc three metres off; the view kicks up 3.5 degrees when every shard is home; he is shoved back, and a bomb he was setting would lose 0.3 s; 1.1 blasts a second",
		one.size() == 1 and near.call(float(one[0][3]), 140.0, 0.001) and near.call(kickd, deg_to_rad(7.0), 0.02) and shoved and held_up and three == 3 and me.ammo == 2, [one, rad_to_deg(kickd), shoved, held_up, three, me.ammo])
	var guard := 0
	while me.reload_t <= 0.0 and guard < 600: step.call(1.0 / 120.0); guard += 1   # (the last two, then it is loaded)
	var loading := me.ammo == 0 and me.reload_t > 1.7
	oc.pos = A + Vector3(2.0, 0, 0); oc.push = Vector3.ZERO; me.skill_n = 0; me.skill_t = 6.0; rm.log.clear(); step.call(0.5)   # (the steam is let out 0.45 s in)
	var vented: Array = hurts.call(oc, "vent"); var dash_left := me.skill_t
	step.call(1.4); var reloaded := me.ammo >= 4
	check("five to the magazine, then 1.8 s to load, and as it is loaded its steam scalds whoever stands right by (15, fire) and gives two seconds back to the dwarf's dash",
		vented.size() == 1 and near.call(float(vented[0][3]), 15.0) and vented[0][4] == "fire" and loading and reloaded and near.call(dash_left, 6.0 - 0.5 - 2.0, 0.02), [vented, loading, reloaded, dash_left])
	g.trigger = false
	set_up.call("dwarf"); put.call(oc, 16.0); aim.call(oc.pos + Vector3(0, 1.1, 0)); g.trigger = true; step.call(0.02); g.trigger = false
	var far_d: float = total.call(oc, "cannon"); var per_far := 14.0 * lerpf(1.0, 0.3, (16.0 - oc.R - 9.0) / 15.0)
	check("far off its shards are weak and wide: at 16 m each is worth about two thirds, and not all of them find an orc", far_d > 0.0 and far_d < 10.0 * per_far + 0.5 and far_d < 100.0, [far_d, per_far])
	set_up.call("dwarf"); put.call(oc, 8.0); aim.call(oc.pos + Vector3(0, 1.0, 0)); g.ads_held = true; step.call(0.02); g.ads_held = false; step.call(0.8)
	var gd: float = total.call(oc, "gren"); var gb: float = total.call(oc, "gren_boom"); var oil := kit.fields.filter(func(fd): return fd.kind == "oil")
	check("the cannon's alchemical grenade: 45 where it strikes and 40 to everyone its burst reaches (85 to whom it struck), a slick of oil left on the ground, six seconds before the next",
		near.call(gd, 45.0) and near.call(gb, 40.0) and oil.size() == 1 and me.alt_cd > 5.0 and me.alt_cd < 5.3, [gd, gb, oil.size(), me.alt_cd])
	set_up.call("dwarf"); me.runes.a = "dw_frost"; put.call(dm, 8.0); dm.heat = 90.0; aim.call(dm.pos + Vector3(0, 1.0, 0)); g.ads_held = true; step.call(0.02); g.ads_held = false; step.call(0.8)
	var frost := kit.fields.filter(func(fd): return fd.kind == "frost")
	check("by the frost rune the grenade leaves frost for four seconds instead: who stands in it is 30% slower, a demon's staff goes cold at once, and (alchemy on a demon at critical heat) the burst bit 15% harder",
		frost.size() == 1 and float(frost[0].t) < 4.0 and float(frost[0].t) > 3.0 and dm.heat == 0.0 and near.call(rm.speed_of(dm), 5.8 * 0.7, 0.01) and near.call(total.call(dm, "gren"), 45.0 * 1.15, 0.01), [frost.size(), dm.heat, rm.speed_of(dm), total.call(dm, "gren")])
	set_up.call("dwarf"); put.call(oc, 3.0, 0.0, false); aim.call(oc.pos + Vector3(0, 1.1, 0)); g.trigger = true; step.call(0.05); rm.press["skill"] = true; pl.in_f = 1.0
	var t_orc := 0.05
	while oc.alive and t_orc < 2.0: aim.call(oc.pos + Vector3(0, 1.1, 0)); step.call(1.0 / 120.0); t_orc += 1.0 / 120.0   # (you turn to keep him before you)
	check("a dwarf on an orc first: a blast close by (140), the steam dash through him (20), a second blast (140): the orc's 275 gone in about a second",
		not oc.alive and t_orc < 1.0 and near.call(total.call(oc, "steam"), 20.0) and total.call(oc, "cannon") >= 255.0, [t_orc, total.call(oc, "cannon"), total.call(oc, "steam")])
	g.trigger = false; pl.in_f = 0.0

	# ---- the orcs' great sword ----
	set_up.call("orc"); put.call(dm, 2.0); aim.call(dm.pos + Vector3(0, 1.0, 0)); g.trigger = true
	var t1 := 0.0
	while (hurts.call(dm) as Array).is_empty() and t1 < 1.0: step.call(1.0 / 120.0); t1 += 1.0 / 120.0
	var stop1 := me.hold_t; var stun1 := dm.stun_t; step.call(2.2 - t1); g.trigger = false; step.call(0.3)
	var sw: Array = noted.call("swing"); var by_src := [total.call(dm, "sword1"), total.call(dm, "sword2"), total.call(dm, "sword3"), total.call(dm, "wave")]
	check("the orc's great sword: three blows, one every 0.75 s (each landing 0.3 of the way through its swing): 65, 65, and 80 with a wave of 45 from the blade, 255 in all; a blow that bites holds a moment (30 ms the first two, 55 ms the third), and each that bites is a stack of bloodlust",
		near.call(t1, 0.225, 0.03) and near.call(stop1, 0.03, 0.009) and stun1 > 0.0 and sw.size() == 3 and sw[0][2] == 0 and sw[1][2] == 1 and sw[2][2] == 2 and by_src == [65.0, 65.0, 80.0, 45.0] and me.stacks == 3 and near.call(rm.speed_of(me), 7.068, 0.005),
		[t1, stop1, sw, by_src, me.stacks])
	set_up.call("orc"); tough_me.call(); me.stacks = 3; me.stack_t = 9.0; me.aim = Vector3(1, 0, 0); var front := A + Vector3(10, 1.5, 0); var back := A + Vector3(-10, 1.5, 0)
	var h_front := rm.hurt(me, 100.0, "physical", dw, {"ranged": true, "from": front}); var h_back := rm.hurt(me, 100.0, "physical", dw, {"ranged": true, "from": back})
	var h_melee := rm.hurt(me, 100.0, "physical", dw, {"melee": true, "from": front}); var h_arc := rm.hurt(me, 100.0, "arcane", dw, {"ranged": true, "from": front})
	check("three stacks of bloodlust turn 15% of a shot that comes from the front, not one from behind and not a blade; and arcane, which bites armour the harder, gets some of that back",
		near.call(h_front, 85.0) and h_back == 100.0 and h_melee == 100.0 and near.call(h_arc, 100.0 * 1.15 * 0.85), [h_front, h_back, h_melee, h_arc])
	set_up.call("orc"); put.call(dm, 15.0); aim.call(dm.pos + Vector3(0, 1.0, 0)); g.ads_held = true; step.call(0.02); g.ads_held = false; step.call(1.0)
	var chain: Array = noted.call("chain")
	check("the chain axe, thrown: 55 where it bites, and the orc is hauled along the chain to it at speed (and it is six seconds before the next)",
		near.call(total.call(dm, "axe"), 55.0) and chain.size() == 1 and pl.pos.x > A.x + 12.0 and pl.pos.x < A.x + 14.6 and me.alt_cd > 4.9, [total.call(dm, "axe"), chain, pl.pos.x - A.x, me.alt_cd])
	set_up.call("orc"); me.runes.a = "orc_hook"; put.call(dm, 15.0); aim.call(dm.pos + Vector3(0, 1.0, 0)); g.ads_held = true; step.call(0.02); g.ads_held = false; step.call(1.0)
	check("by the hook rune it is the bitten one who is hauled, to two metres before the orc, who stays where he stood",
		(noted.call("hook") as Array).size() == 1 and absf(dm.pos.x - (A.x + 2.0)) < 0.2 and absf(pl.pos.x - A.x) < 0.05, [dm.pos.x - A.x, pl.pos.x - A.x])
	set_up.call("orc"); put.call(dm, 2.0, 0.0, false); dm.hp = 20.0; me.skill_n = 0; me.skill_t = 5.0; aim.call(dm.pos + Vector3(0, 1.0, 0)); g.trigger = true; step.call(0.4); g.trigger = false
	check("an orc who fells someone with his blade has his bound back at once", not dm.alive and me.skill_n == 1 and me.skill_t == 0.0 and me.kills == 1, [dm.alive, me.skill_n, me.skill_t])

	# ---- the demons' staff ----
	set_up.call("demon"); put.call(oc, 10.0); aim.call(oc.pos + Vector3(0, 1.0, 0)); g.trigger = true; step.call(1.0); g.trigger = false; var heat9 := me.heat; step.call(0.3)
	var em: Array = hurts.call(oc, "ember")
	check("the demon's hellfire staff: nine embers a second, 15 each to the body, and no magazine: each ember is heat instead",
		em.size() == 9 and em.all(func(q): return float(q[3]) == 15.0 and q[4] == "fire") and near.call(heat9, 9.0 * float(Races.STAFF.heat), 0.01), [em.size(), heat9])
	set_up.call("demon"); put.call(oc, 10.0); aim.call(oc.pos + Vector3(0, oc.H - 0.1, 0)); g.trigger = true; step.call(0.02); g.trigger = false; step.call(0.3)
	check("an ember to the head is 22.5", (hurts.call(oc, "ember") as Array).size() == 1 and near.call(total.call(oc, "ember"), 22.5), hurts.call(oc, "ember"))
	set_up.call("demon"); put.call(oc, 10.0); aim.call(oc.pos + Vector3(0, 1.0, 0)); me.heat = 79.0; g.trigger = true; step.call(0.02); g.trigger = false; step.call(0.2)
	var cool_one := oc.burn == 0.0 and (hurts.call(oc, "ember") as Array).size() == 1 and rm.critical(me)   # (shot from under 80%: no fire on it, though it took the staff over)
	me.heat = 80.0; g.trigger = true; step.call(0.4); var burning := oc.burn == 18.0 and oc.burn_t > 0.0; me.hp = 100.0; rm.log.clear()
	var t_seal := 0.0
	while me.seal_t <= 0.0 and t_seal < 3.0: step.call(1.0 / 120.0); t_seal += 1.0 / 120.0
	g.trigger = false
	var sealed_at := me.heat; var healed := me.hp - 100.0; var burnt: float = total.call(oc, "burn"); var shots_before := (hurts.call(oc, "ember") as Array).size()
	g.trigger = true; step.call(1.0); var none_while := (hurts.call(oc, "ember") as Array).size() <= shots_before + 2; g.trigger = false; step.call(1.05); var after_seal := me.heat; var open_again := me.seal_t <= 0.0
	check("at 80% heat and over (the critical state) its embers set the struck one burning, 18 a second, and 15% of what that burning takes comes back to the demon as health; past 100% the staff is sealed for two seconds and comes back at 55%",
		cool_one and burning and sealed_at == 100.0 and healed > 0.0 and near.call(healed, burnt * 0.15, 0.3) and none_while and open_again and after_seal <= 55.0 and after_seal > 50.0, [cool_one, burning, sealed_at, healed, burnt, none_while, after_seal])
	set_up.call("demon"); me.heat = 60.0; me.idle_t = 0.0; step.call(0.45); var held_heat := me.heat; step.call(1.0)
	check("left alone half a second the staff cools, 28% a second (40% faster by the core rune, which also widens the critical state to 75%)",
		held_heat == 60.0 and near.call(me.heat, 60.0 - 28.0 * 0.95, 0.5) and float(Races.RUNE.core_cool) == 1.4 and float(Races.RUNE.core_crit) == 75.0, [held_heat, me.heat])
	set_up.call("demon"); put.call(el, 6.0, 0.0, false); me.heat = 80.0; aim.call(el.pos + Vector3(0, 1.0, 0)); g.trigger = true; var t_elf := 0.0
	while el.alive and t_elf < 3.0: step.call(1.0 / 120.0); t_elf += 1.0 / 120.0
	g.trigger = false
	check("a demon at critical heat melts an elf's 175 in about 1.15 s (153 a second), eleven embers from 80%, without the staff sealing",
		not el.alive and t_elf > 1.05 and t_elf < 1.25 and me.seal_t <= 0.0 and me.heat < 100.0, [t_elf, me.heat, me.seal_t])
	set_up.call("demon"); put.call(oc, 10.0); aim.call(oc.pos + Vector3(0, 1.0, 0)); me.heat = 50.0; me.idle_t = 0.0; g.ads_held = true; step.call(1.0); g.ads_held = false
	var beam_d: float = total.call(oc, "beam"); var cost := 200.0 - me.hp; me.hp = 29.0; rm.log.clear(); g.ads_held = true; step.call(0.3); g.ads_held = false
	check("the soul-drain beam (the right button held): 70 a second to whom it rests on, 14 a second of the demon's own health for it, no heat (the staff cools meanwhile), and none of it at 30 health or under",
		near.call(beam_d, 70.0, 7.5) and near.call(cost, 14.0, 0.3) and me.heat < 50.0 and (hurts.call(oc) as Array).is_empty() and me.hp == 29.0, [beam_d, cost, me.heat])

	# ---- the rune dagger ----
	set_up.call("elf"); put.call(oc, 2.0, 0.0, false); oc.hp = 86.0; aim.call(oc.pos + Vector3(0, 1.0, 0)); rm.press["slash"] = true; step.call(0.02)
	var cut1 := oc.hp; rm.press["slash"] = true; step.call(0.3); var too_soon := oc.hp == cut1; step.call(0.45)
	oc.hp = 40.0; oc.shield = 60.0; rm.press["slash"] = true; step.call(0.02)
	check("the rune dagger everyone carries (V): a cut of 45, one every 0.7 s; and whoever is at 40 health or under it finishes at a blow, whatever shield he has up",
		cut1 == 41.0 and too_soon and not oc.alive and (noted.call("down") as Array).size() == 1 and rm.flash.has("execute"), [cut1, too_soon, oc.alive])
	set_up.call("elf"); put.call(el, 20.0); var arrow := func() -> Dictionary:
		return kit.shoot({"kind": "arrow", "pos": el.eye_at(), "vel": (pl.pos + Vector3(0, 1.0, 0) - el.eye_at()).normalized() * 150.0, "life": 1.2, "team": "them", "by": el, "r": 0.08, "dmg": 34.0, "head": 2.0, "elem": "arcane"})
	arrow.call(); step.call(0.3); var struck_me := 175.0 - me.hp
	aim.call(el.pos + Vector3(0, 1.0, 0)); arrow.call(); step.call(0.05); rm.press["parry"] = true; step.call(0.4); var pc := me.parry_cd
	var par: Array = noted.call("parry"); var sent_back: float = total.call(el, "arrow"); rm.press["parry"] = true; step.call(0.02)
	check("the dagger held up (F) for 0.4 s sends a missile back the way you look, yours now: an arrow that would have cost you 34 costs the elf who shot it 34; ten seconds before the dagger can be held up again",
		struck_me == 34.0 and par.size() == 1 and sent_back == 34.0 and me.hp == 175.0 - 34.0 and pc > 9.4 and me.parry_t <= 0.0, [struck_me, par, sent_back, me.hp, pc])
	set_up.call("elf"); me.runes.c = "c_mirror"; put.call(el, 20.0); aim.call(el.pos + Vector3(0, 1.0, 0)); rm.press["parry"] = true; step.call(0.02); var win := me.parry_t; arrow.call(); step.call(0.5)
	check("by the mirror rune it is held up 0.65 s and what it sends back is 30% the stronger", near.call(win, 0.65, 0.02) and near.call(total.call(el, "arrow"), 34.0 * 1.3), [win, total.call(el, "arrow")])

	# ---- the alchemical bombs ----
	set_up.call("demon"); put.call(oc, 10.0); aim.call(oc.pos + Vector3(0, 0.3, 0)); rm.press["bomb"] = true; step.call(1.4)
	var oilf := kit.fields.filter(func(fd): return fd.kind == "oil"); var slowed := rm.speed_of(oc)
	var bomb_gone := me.bombs == 0 and me.bomb_t > 0.0
	aim.call(oc.pos + Vector3(0, 1.0, 0)); g.trigger = true; step.call(0.3); g.trigger = false; var lit := kit.fields.filter(func(fd): return fd.kind == "fire"); rm.log.clear()
	var fire_t0: float = float(lit[0].t) if not lit.is_empty() else 0.0
	step.call(5.2); var fire_d: float = total.call(oc, "oil")
	check("the oil flask (Q): a slick four metres across that slows foes to three quarters of their pace; an ember (or a dwarf's steam shards) sets it alight, and then it burns 45 a second for five seconds, 225 to whoever stands in it; the bomb is back in the pouch 16 s after it is thrown",
		oilf.size() == 1 and float(oilf[0].r) == 4.0 and near.call(slowed, 5.7 * 0.75) and bomb_gone and lit.size() == 1 and fire_t0 > 4.5 and near.call(fire_d, 225.0, 14.0) and kit.fields.is_empty() and Races.BOMB_CD == 16.0, [oilf.size(), slowed, lit.size(), fire_t0, fire_d])
	set_up.call("demon"); put.call(dw, 6.0); var fdw := kit.lay("oil", dw.pos, me, 4.0, 10.0); kit.ignite(fdw, me); me.hp = 100.0; step.call(5.2)
	var dwarf_fire: float = total.call(dw, "oil"); var wellf := kit.lay("oil", ElfWood.WELL, me, 4.0, 10.0)
	check("a dwarf standing in that fire takes far less of it (fire is 15% the weaker on a dwarf, and he shrugs off a quarter of any burst or blaze): 143 of the 225; the demon whose fire it is has 15% of it back as health; and on the moonwell's water what alchemy lays lasts half as long",
		near.call(dwarf_fire, 225.0 * 0.85 * 0.75, 10.0) and near.call(me.hp - 100.0, dwarf_fire * 0.15, 0.5) and float(wellf.t) == 5.0, [dwarf_fire, me.hp, wellf.t])
	set_up.call("elf"); me.bomb_kinds = ["gravity"]; rm.refit(me); put.call(oc, 12.0, 4.0); put.call(dw, 12.0, -4.0); put.call(dm, 12.0, 9.0)
	kit.flask_burst({"bomb": "gravity", "by": me}, A + Vector3(12, 0.2, 0)); var g30 := [total.call(oc, "gravity"), total.call(dw, "gravity"), total.call(dm, "gravity")]
	var s9: Dictionary = kit.shoot({"kind": "arrow", "pos": A + Vector3(12, 1.0, -9), "vel": Vector3(60, 0, 0), "life": 1.0, "team": "us", "by": me, "r": 0.08, "dmg": 1.0, "elem": "arcane"})
	var s3: Dictionary = kit.shoot({"kind": "arrow", "pos": A + Vector3(9, 1.0, -3), "vel": Vector3(60, 0, 0), "life": 1.0, "team": "us", "by": me, "r": 0.08, "dmg": 1.0, "elem": "arcane"})
	step.call(0.03); var bent := (s3.vel as Vector3).z > 1.0 and absf((s9.vel as Vector3).z) < 0.001; step.call(1.6)
	var c0 := A + Vector3(12, 0, 0)
	check("the gravity sphere: 30 to every foe within five metres (30 whatever he is: nothing is taken off it), and for a second and a half they and whatever flies through are drawn to its middle, a dwarf only half as far",
		g30 == [30.0, 30.0, 0.0] and bent and oc.pos.distance_to(c0) < 0.8 and dw.pos.distance_to(c0) > 1.2 and dw.pos.distance_to(c0) < 2.2 and near.call(dm.pos.distance_to(c0), 9.0, 0.01) and kit.fields.is_empty(), [g30, bent, oc.pos.distance_to(c0), dw.pos.distance_to(c0)])
	set_up.call("elf"); put.call(oc, 20.0); kit.lay("smoke", A + Vector3(10, 0, 0), oc, 5.5, 9.0); var blind := not kit.sees(me, oc) and not kit.sees(oc, me); oc.mark_t = 1.0; var marked_seen := kit.sees(me, oc)
	aim.call(oc.pos + Vector3(0, 1.0, 0)); g.trigger = true; step.call(0.02); g.trigger = false; step.call(0.3)
	check("the smoke bomb: nobody sees through it (but someone marked is seen whatever), and an arcane arrow that flies through it is 15% the weaker",
		blind and marked_seen and near.call(total.call(oc, "arrow"), 34.0 * 0.85), [blind, marked_seen, total.call(oc, "arrow")])

	# ---- Shift ----
	set_up.call("elf"); pl.in_f = 1.0; rm.press["skill"] = true; step.call(0.02); pl.in_f = 0.0; step.call(0.5); var wind_x := pl.pos.x - A.x; var cd_e := me.skill_t; rm.press["skill"] = true; step.call(0.02)
	var no_second := absf(pl.pos.x - A.x - wind_x) < 0.05
	pl.jump_buf = 0.15; step.call(0.25); var up1 := pl.pos.y; pl.jump_buf = 0.15; step.call(0.03); var again := pl.vel.y > 5.0 and pl.air_n == 1; pl.jump_buf = 0.15; step.call(0.03); var no_third := pl.air_n == 1
	check("an elf's wind step (Shift): six metres the way you are walking, in a fifth of a second, then eight seconds before the next; and an elf has a second jump in the air (one)",
		near.call(wind_x, 6.0, 0.25) and cd_e > 7.3 and cd_e < 7.6 and no_second and up1 > 0.8 and again and no_third and float(Races.SKILL.elf.cd) == 8.0, [wind_x, cd_e, no_second, up1, again, no_third])
	set_up.call("dwarf"); put.call(oc, 3.5); pl.in_f = 1.0; rm.press["skill"] = true; step.call(0.02); pl.in_f = 0.0; step.call(0.6)
	check("a dwarf's steam dash: seven metres level; whoever is in its way takes 20 (alchemy) and is shoved off; ten seconds before the next",
		near.call(pl.pos.x - A.x, 7.0, 0.3) and near.call(total.call(oc, "steam"), 20.0) and (hurts.call(oc, "steam") as Array).size() == 1 and oc.pos.x > A.x + 3.6 and float(Races.SKILL.dwarf.cd) == 10.0, [pl.pos.x - A.x, total.call(oc, "steam"), oc.pos.x - A.x])
	set_up.call("orc"); put.call(dm, 11.5); pl.pitch = 0.0; rm.press["skill"] = true; step.call(0.02); var in_air := not pl.grounded and me.leaping; step.call(1.0)
	var landed: Array = noted.call("land"); var slow_dm := rm.speed_of(dm); g.trigger = true; step.call(0.02); g.trigger = false; var quick_len := me.swing_len; step.call(1.1)
	check("an orc's bound: ten metres forward in a low arc; those within 2.5 m of where he comes down are 20% slower for a second; his next blow is 30% the quicker; seven seconds before the next bound",
		in_air and landed.size() == 1 and near.call(pl.pos.x - A.x, 10.0, 0.6) and near.call(slow_dm, 5.8 * 0.8, 0.01) and near.call(quick_len, 0.75 * 0.7) and near.call(rm.speed_of(dm), 5.8) and float(Races.SKILL.orc.cd) == 7.0, [in_air, landed.size(), pl.pos.x - A.x, slow_dm, quick_len])
	set_up.call("demon"); me.heat = 90.0; pl.in_s = 1.0; rm.press["skill"] = true; step.call(0.02); pl.in_s = 0.0; var safe := rm.hurt(me, 50.0, "fire", oc, {}) == 0.0 and me.inv > 0.3; var cooled := me.heat; step.call(0.2)
	var side := pl.pos.z - A.z; var one_left := me.skill_n == 1; rm.press["skill"] = true; step.call(0.02); var gap := absf(pl.pos.z - A.z - side) < 0.05
	step.call(0.2); var soft := rm.hurt(me, 100.0, "physical", oc, {}); step.call(1.2); pl.in_s = 1.0; rm.press["skill"] = true; step.call(0.02); pl.in_s = 0.0; step.call(0.3)
	var second := pl.pos.z - A.z; var none_left := me.skill_n == 0; rm.press["skill"] = true; step.call(0.1); var third := absf(pl.pos.z - A.z - second) < 0.05
	check("a demon's shadow step: 6.5 m the way you are walking, at once; nothing touches him for 0.35 s; the staff cools 25%; for a second after it physical blows are 15% the weaker on him; two of them kept, 1.5 s apart, each nine seconds coming back",
		safe and near.call(side, 6.5, 0.3) and near.call(cooled, 65.0, 1.0) and one_left and gap and near.call(soft, 85.0) and near.call(second, 13.0, 0.6) and none_left and third and float(Races.SKILL.demon.cd) == 9.0, [safe, side, cooled, one_left, gap, soft, second, none_left, third])

	# ---- the dwarf's resilience ----
	set_up.call("dwarf"); tough_me.call(); var by_fire := rm.hurt(me, 100.0, "fire", oc, {"aoe": true}); var by_blast := rm.hurt(me, 100.0, "alchemy", oc, {"aoe": true, "blast": true}); var by_shot := rm.hurt(me, 100.0, "physical", oc, {"ranged": true})
	rm.shove(me, Vector3(1, 0, 0), 4.0); var p_dw := me.push.length(); rm.shove(oc, Vector3(1, 0, 0), 4.0); var p_orc := oc.push.length(); me.push = Vector3.ZERO
	me.max_hp = 225.0; rm.mend(me); kit.lay("oil", A + Vector3(2, 0, 0), me, 4.0, 60.0); step.call(2.0); var sh2 := me.shield; step.call(4.0); var sh_cap := me.shield
	me.runes.b = "dw_plate"; step.call(6.0); var sh_plate := me.shield; var head_plate := rm.hurt(me, 34.0, "arcane", el, {"head": 2.0, "ranged": true}); me.runes.b = ""; me.shield = 50.0; var head_bare := rm.hurt(me, 34.0, "arcane", el, {"head": 2.0, "ranged": true})
	check("a dwarf's resilience: a quarter off any blaze or burst (and fire is 15% the weaker on him besides), half as far when shoved or pulled; within four metres of something his side has laid a shield grows on him, five a second up to 25 (50 by the plate rune, which also holds a head shot through that shield to one and a half times); arcane bites a shield 15% the harder",
		near.call(by_fire, 63.75) and near.call(by_blast, 75.0) and by_shot == 100.0 and near.call(p_dw, p_orc * 0.5) and near.call(sh2, 10.0, 0.2) and sh_cap == 25.0 and sh_plate == 50.0 and near.call(head_plate, 34.0 * 1.15 * 1.5) and near.call(head_bare, 34.0 * 1.15 * 2.0),
		[by_fire, by_blast, by_shot, p_dw, p_orc, sh2, sh_cap, sh_plate, head_plate, head_bare])

	# ---- the ultimates' gauge ----
	set_up.call("elf"); step.call(2.0); var by_clock := me.gauge
	put.call(oc, 6.0); me.gauge = 0.0; rm.hurt(oc, 34.0, "arcane", me, {}); var by_hurt := me.gauge
	var thing := kit.add_thing({"kind": "turret", "pos": A + Vector3(4, 0, 3), "r": 0.75, "h": 1.7, "team": "them", "by": oc, "hp": 450.0, "max": 450.0}); me.gauge = 0.0; kit.hurt_thing(thing, 100.0, "arcane", me); var by_thing := me.gauge
	me.gauge = 0.0; me.hp = 100.0; rm.heal(me, 50.0, me); var by_heal := me.gauge
	put.call(dm, 6.0, 2.0, false); dm.hp = 1.0; me.gauge = 0.0; rm.hurt(dm, 1.0, "arcane", me, {}); var solo := me.gauge
	var al: Realm.Fighter = ally.call("orc"); put.call(dw, 6.0, -2.0, false); dw.hp = 11.0; me.gauge = 0.0; al.gauge = 0.0; rm.hurt(dw, 10.0, "physical", al, {}); rm.hurt(dw, 1.0, "arcane", me, {})
	check("the ultimate's gauge (1,000): five a second by the clock; a point for each point of hurt done to a foe, 0.3 for each done to a made thing; 0.8 for each point mended; 100 for felling someone alone, 50 each to all who had a hand in it otherwise",
		near.call(by_clock, 10.0, 0.1) and by_hurt == 34.0 and near.call(by_thing, 30.0) and near.call(by_heal, 40.0) and solo == 101.0 and me.gauge == 51.0 and al.gauge == 60.0 and al.assists == 1 and Races.GAUGE.max == 1000.0, [by_clock, by_hurt, by_thing, by_heal, solo, me.gauge, al.gauge])

	# ---- the four ultimates ----
	set_up.call("elf"); put.call(oc, 20.0); me.gauge = 1000.0; aim.call(oc.pos); rm.press["ult"] = true; step.call(0.02)
	var star := kit.fields.filter(func(fd): return fd.kind == "star"); var near_him: bool = not star.is_empty() and (star[0].pos as Vector3).distance_to(oc.pos) < 1.0
	step.call(0.7); var warned := (hurts.call(oc, "star") as Array).is_empty(); var locked := me.gauge == 0.0; step.call(3.3)
	var rain: Array = hurts.call(oc, "star"); var marked := oc.mark_t
	check("the elf's star rain (X, the gauge full): a ring nine metres across where you aim, a warning of 0.8 s, then 24 arcane arrows in three seconds on whoever of the other side is in it, 22 each (528 on one who stays), roof or no roof; whoever they strike is marked for four seconds; the gauge is empty and stays so while it falls",
		star.size() == 1 and near_him and float(star[0].r) == 9.0 and warned and locked and rain.size() == 24 and near.call(total.call(oc, "star"), 528.0) and marked > 3.0 and marked <= 4.0 and kit.fields.is_empty(), [star.size(), near_him, warned, locked, rain.size(), total.call(oc, "star"), marked])
	set_up.call("elf"); put.call(oc, 20.0); oc.parry_t = 99.0; me.gauge = 1000.0; aim.call(oc.pos); rm.press["ult"] = true; step.call(4.2)
	check("a dagger held up turns a falling star arrow", (hurts.call(oc, "star") as Array).is_empty() and (noted.call("parry") as Array).size() >= 20, [(hurts.call(oc) as Array).size(), (noted.call("parry") as Array).size()])
	set_up.call("dwarf"); me.gauge = 1000.0; pl.pitch = 0.0; rm.press["ult"] = true; step.call(0.02)
	var tur := kit.things.filter(func(th): return th.kind == "turret"); var dome := kit.fields.filter(func(fd): return fd.kind == "dome")
	var tp: Vector3 = tur[0].pos if not tur.is_empty() else Vector3.ZERO
	put.call(oc, 6.0); var al2: Realm.Fighter = ally.call("elf"); al2.pos = tp + Vector3(1.5, 0, 1.5); rm.log.clear(); step.call(3.0)
	var bolts: Array = hurts.call(oc, "bolt"); var steamd: float = total.call(oc, "steam"); var slow_in := rm.speed_of(oc); var sh_al := al2.shield
	var from_out := rm.hurt(al2, 100.0, "physical", oc, {"ranged": true, "from": tp + Vector3(20, 1, 0)}); al2.shield = 0.0; al2.hp = 175.0; var from_in := rm.hurt(al2, 100.0, "physical", oc, {"ranged": true, "from": tp + Vector3(1, 1, 0)})
	var t_phys := kit.hurt_thing(tur[0], 100.0, "physical", oc); var t_arc := kit.hurt_thing(tur[0], 100.0, "arcane", oc); step.call(9.2)
	check("the dwarf's watchtower: a turret (450) set down before him and a wall of steam six metres round it for twelve seconds. It sends a rune bolt of 28 every 0.6 s at a foe inside (or the nearest in sight); your side inside gains a shield, 15 a second up to 50, and takes a fifth less from shots that come from outside; foes inside are a fifth slower and scalded 10 a second; physical blows bite the turret 15% the harder",
		tur.size() == 1 and float(tur[0].max) == 450.0 and absf(tp.x - (A.x + 2.2)) < 0.05 and dome.size() == 1 and float(dome[0].r) == 6.0 and bolts.size() >= 4 and bolts.size() <= 5 and bolts.all(func(q): return float(q[3]) == 28.0) and near.call(steamd, 30.0, 1.0)
		and near.call(slow_in, 5.7 * 0.8) and near.call(sh_al, 45.0, 0.6) and near.call(from_out, 80.0) and from_in == 100.0 and near.call(t_phys, 115.0) and t_arc == 100.0 and kit.things.is_empty() and kit.fields.is_empty(),
		[tur.size(), tp.x - A.x, bolts.size(), steamd, slow_in, sh_al, from_out, from_in, t_phys, t_arc, kit.things.size(), kit.fields.size()])
	set_up.call("orc"); me.gauge = 1000.0; put.call(dm, 2.0); aim.call(dm.pos + Vector3(0, 1.0, 0)); rm.press["ult"] = true; step.call(0.02)
	var roar: bool = me.cast_t > 0.5 and me.stacks == 3 and me.over == 125.0 and near.call(me.ult_t, 9.6, 0.05); g.trigger = true; step.call(0.5); var no_blow := (noted.call("swing") as Array).is_empty(); step.call(0.2)
	rm.slow(me, "oil", 0.5, 5.0); rm.shove(me, Vector3(1, 0, 0), 5.0); var free: bool = me.slows.is_empty() and me.push == Vector3.ZERO and near.call(rm.speed_of(me), 7.068, 0.005)
	var fast := me.swing_len; step.call(0.4); var w1: float = total.call(dm, "wave"); var took := rm.hurt(me, 100.0, "physical", dm, {"melee": true}); var over_left := me.over
	me.skill_n = 0; me.skill_t = 0.0; var bound_cd := kit.skill_cd(me); g.trigger = false
	var left0 := me.ult_t; dw.pos = A + Vector3(2, 0, 1); dw.hp = 1.0; el.pos = A + Vector3(2, 0, -1); el.hp = 1.0; var el2: Realm.Fighter = rm.team_of("them")[4]; el2.pos = A + Vector3(2.5, 0, 0.5); el2.hp = 1.0
	rm.hurt(dw, 5.0, "physical", me, {}); rm.hurt(el, 5.0, "physical", me, {}); rm.hurt(el2, 5.0, "physical", me, {}); var more := me.ult_t - left0
	step.call(14.0)
	check("the orc's blood rage: a roar of 0.6 s, then nine seconds with three stacks of bloodlust and 125 health over his own; nothing slows or shoves him; his sword a third quicker and a wave from every blow; his bound back in 3.5 s; 2.5 s more for each one he fells, twice at most",
		roar and no_blow and free and near.call(fast, 0.75 / 1.35) and w1 == 45.0 and took == 100.0 and over_left == 25.0 and bound_cd == 3.5 and near.call(more, 5.0) and me.ult_t == 0.0 and me.over == 0.0,
		[roar, no_blow, free, fast, w1, took, over_left, bound_cd, more, me.ult_t, me.over])
	set_up.call("demon"); me.gauge = 1000.0; put.call(oc, 6.0); put.call(dw, 14.0); aim.call(oc.pos + Vector3(0, 1.0, 0)); rm.press["ult"] = true; step.call(0.02); rm.log.clear(); me.hp = 100.0
	oc.hp = 5000.0; var mended := rm.heal(oc, 100.0, oc); g.trigger = true; step.call(3.0); g.trigger = false
	var aura: float = total.call(oc, "furnace"); var none_far: float = total.call(dw, "furnace"); var held90 := me.heat == 90.0 and me.seal_t <= 0.0; var hot_all := (hurts.call(oc, "ember") as Array).size() >= 25
	var got_back := me.hp - 100.0; var dealt_burn: float = total.call(oc, "furnace") + total.call(oc, "burn")
	pl.pos = A + Vector3(0, 0, 20); step.call(0.1); var follows := not kit.fields.is_empty() and (kit.fields[0].pos as Vector3).distance_to(pl.pos) < 0.1; step.call(5.2)
	check("the demon's furnace: a ring of fire ten metres round him that goes where he goes, eight seconds; his staff held at 90% (every ember burning, and no sealing); foes in it burn 25 a second and are mended only half as much; a fifth of what his fire takes comes back to him",
		near.call(aura, 75.0, 2.0) and none_far == 0.0 and held90 and hot_all and near.call(mended, 50.0) and near.call(got_back, dealt_burn * 0.2, 2.0) and got_back > 15.0 and follows and kit.fields.is_empty() and me.ult_t == 0.0, [aura, none_far, held90, hot_all, mended, got_back, dealt_burn, follows])

	# ---- the altar: shards and runes ----
	set_up.call("elf"); me.shards = 300
	var costs := {}
	for id: String in Races.RUNES: costs[id] = int(Races.RUNES[id].cost)
	var dear := rm.buy(me, "elf_prism"); var got := rm.buy(me, "elf_rapid"); var left_s := me.shards; var mag16 := kit.mag(me) == 16 and me.ammo == 16
	put.call(oc, 15.0); aim.call(oc.pos + Vector3(0, 1.0, 0)); g.trigger = true; step.call(1.0); g.trigger = false; step.call(0.2); var rapid5 := (hurts.call(oc, "arrow") as Array).size()
	var not_his := rm.buy(me, "orc_hook"); rm.sell(me, "a"); var back_s := me.shards; rm.buy(me, "elf_rapid"); me.shards += 250; rm.buy(me, "c_ley"); rm.become(me, "dwarf")
	check("the rune altar: three slots (the weapon, the passive and Shift, one for everyone), fifteen runes at the papers' prices; a rune is cut for shards, given back for what it cost, and only your own people's; change people and the runes that were the other's come back as shards (the one for everyone stays). The elves' quick-string: 4.2 arrows a second and sixteen in the magazine",
		costs == {"elf_prism": 450, "elf_rapid": 250, "dw_wave": 450, "dw_frost": 300, "orc_giant": 450, "orc_hook": 300, "dm_core": 450, "dm_burst": 300, "elf_echo": 300, "dw_plate": 400, "orc_roar": 250, "dm_trail": 350, "c_pouch": 400, "c_mirror": 300, "c_ley": 250}
		and not dear and got and left_s == 50 and mag16 and rapid5 == 5 and not not_his and back_s == 300 and me.runes == {"a": "", "b": "", "c": "c_ley"} and me.shards == 300 and Races.runes_for("orc", "a").size() == 2 and Races.runes_for("orc", "b").size() == 1 and Races.runes_for("orc", "c").size() == 3,
		[dear, got, left_s, mag16, rapid5, not_his, back_s, me.runes, me.shards])
	set_up.call("elf"); me.shards = 400; rm.buy(me, "c_pouch"); var two: bool = me.bomb_kinds.size() == 2 and me.bomb_kinds[0] != me.bomb_kinds[1] and me.bombs == 2
	aim.call(A + Vector3(10, 1, 0)); rm.press["bomb"] = true; step.call(0.05); rm.press["bomb"] = true; step.call(0.05); var thrown: Array = noted.call("bomb")
	check("the double pouch: two bombs, of two kinds, thrown one after the other", two and thrown.size() == 2 and thrown[0][2] != thrown[1][2] and me.bombs == 0, [me.bomb_kinds, thrown])

	# ---- the sanctum's inscription ----
	set_up.call("elf"); var Z := ModeSanctum.AT; var into := func(f: Realm.Fighter, dx := 0.0, dz := 4.5) -> void: f.pos = Vector3(Z.x + dx, Phys.ground_at(Z.x + dx, 1.5, Z.z + dz, 0.3), Z.z + dz)
	var stepm := func(secs: float) -> void:   # (the match alone, in bigger steps: nobody walks)
		var t := 0.0
		while t < secs - 1e-9: rm.update(1.0 / 30.0); t += 1.0 / 30.0
	me.pos = Vector3(Z.x, Phys.ground_at(Z.x, 1.5, Z.z + 4.5, 0.3), Z.z + 4.5); pl.pos = me.pos; me.gauge = 0.0; stepm.call(8.0); var alone8 := float(md.gauge.us); var cap_g := me.gauge
	into.call(ally.call("orc"), 3.0); into.call(ally.call("dwarf"), -3.0); stepm.call(8.0); var three8 := float(md.gauge.us) - alone8
	into.call(oc, 0.0, -4.5); stepm.call(4.0); var held4 := float(md.gauge.us) - alone8 - three8; var theirs0 := float(md.gauge.them)
	for f: Realm.Fighter in rm.team_of("us"): f.pos = A + Vector3(0, 0, 3.0 * rm.team_of("us").find(f))
	pl.pos = me.pos; stepm.call(4.0); var theirs4 := float(md.gauge.them)
	check("성소 각인전: the Moonwell's pavilion is the sanctum; with only your side standing in it your gauge fills 1.25% a second (ten in eight seconds, 100 in eighty), no faster for three of you than for one; with both sides in it neither fills; alone in it, theirs does. Standing for it fills the ultimate's gauge, twelve a second",
		near.call(alone8, 10.0, 0.05) and near.call(three8, 10.0, 0.05) and held4 == 0.0 and theirs0 == 0.0 and near.call(theirs4, 5.0, 0.05) and near.call(cap_g, 8.0 * 17.0, 1.0) and ModeSanctum.RATE == 1.25, [alone8, three8, held4, theirs4, cap_g])
	set_up.call("elf"); me.pos = Vector3(Z.x, Phys.ground_at(Z.x, 1.5, Z.z + 4.5, 0.3), Z.z + 4.5); pl.pos = me.pos; md.gauge.us = 49.5; stepm.call(1.0)
	var res := md.resonated and rm.resonant == "them"; var q0: Dictionary = rm.world.wood.portals[0]
	var a_us: Realm.Fighter = ally.call("dwarf"); rm._port(a_us, q0); rm._port(oc, q0); var cd_us := a_us.port_t; var cd_them := oc.port_t
	a_us.pos = ElfWood.WELL + Vector3(1.0, 0, 0); a_us.hp = 100.0; var hp0 := a_us.hp; stepm.call(1.0); var well_up := a_us.hp - hp0
	md.resonated = true; rm.resonant = ""; a_us.hp = 100.0; stepm.call(1.0); var well_plain := a_us.hp - 100.0
	check("at 50% the sanctum's mana resounds: from then the side behind waits eight seconds at a portal, not fifteen, and the moonwell mends 50 a second, not 30 (once a round; both twice what they were since 1.33.0)",
		res and cd_us == 15.0 and cd_them == 8.0 and near.call(well_up, 50.0, 0.5) and near.call(well_plain, 30.0, 0.5), [res, cd_us, cd_them, well_up, well_plain])
	set_up.call("elf"); me.pos = Vector3(Z.x, Phys.ground_at(Z.x, 1.5, Z.z + 4.5, 0.3), Z.z + 4.5); pl.pos = me.pos; md.gauge.us = 98.9; md.resonated = true; stepm.call(0.2); into.call(oc, 0.0, -4.5); stepm.call(5.0)
	var ot := md.overtime and float(md.gauge.us) == 99.0 and md.phase == "fight"; var need0 := md.hold_need(); md.ot_t = 16.0; var need1 := md.hold_need(); md.ot_t = 31.0; var need2 := md.hold_need(); md.ot_t = 1.0
	oc.pos = A; stepm.call(2.5); var not_done := md.phase == "fight"; stepm.call(0.7)
	check("a leader at 99% with a foe still standing in the sanctum is held there: overtime. It ends when the sanctum has been clear of foes for three seconds (half that for each fifteen seconds the overtime has gone on), and the round is the leader's",
		ot and need0 == 3.0 and need1 == 1.5 and need2 == 0.75 and not_done and md.phase == "over" and int(md.wins.us) == 1 and int(md.wins.them) == 0, [ot, need0, need1, need2, not_done, md.phase, md.wins])
	# a whole match by the clock: the first round's parts, the shards, the second round, the match won
	set_up.call("elf"); md.start()
	var p0: bool = md.phase == "prep" and near.call(md.phase_t, 15.0) and me.shards == 300 and oc.shards == 0 and str(oc.runes.a) != ""; var safe0 := rm.hurt(oc, 50.0, "arcane", me, {}) == 0.0 and md.held(me)
	rm.altar_open = true; stepm.call(3.0); var waits: bool = near.call(md.phase_t, 15.0); rm.altar_open = false; stepm.call(15.1)
	var p1 := md.phase == "wait" and md.phase_t > 29.0 and md.fighting(); into.call(me); pl.pos = me.pos; stepm.call(5.0); var shut := float(md.gauge.us) == 0.0; stepm.call(25.1)
	var p2 := md.phase == "fight"; me.kills = 0; me.bonus = 0; md.gauge.us = 99.5; into.call(me); pl.pos = me.pos; stepm.call(1.0)
	var r1 := md.phase == "over" and int(md.wins.us) == 1; var sh_me := me.shards; var sh_ally: int = (ally.call("orc") as Realm.Fighter).shards; var sh_foe := oc.shards; stepm.call(4.2)
	var p3 := md.phase == "prep" and md.round_n == 2 and float(md.gauge.us) == 0.0 and me.alive and me.pos.distance_to(ModeSanctum.BASE.us) < 4.0
	stepm.call(15.1 + 30.1); md.gauge.us = 99.5; into.call(me); pl.pos = me.pos; stepm.call(1.0); var ended_soon := md.won == "us"; stepm.call(4.2)
	check("a round: 15 s in the base (nobody can be hurt; the altar open, and the clock waiting while you are at it; the others spend their shards), 30 s out with the sanctum shut, then the fight for it; the round's winners have 550 shards more and its losers 650, and each his own 50 for each foe felled or quarter of the gauge stood for (150 at most); two rounds win the match",
		p0 and safe0 and waits and p1 and shut and p2 and r1 and sh_me == 300 + 550 + 100 and sh_ally >= 550 and sh_foe >= 650 and p3 and ended_soon and gm.ended and gm.result == "clear" and Races.SHARDS.sanctum == [300, 0, 700],
		[p0, safe0, waits, p1, shut, p2, r1, sh_me, sh_ally, sh_foe, p3, ended_soon, gm.ended, gm.result])
	check("the match won, its record is kept under its own name and its first win pays a bonus", Store.save.best.has("t10sa") and md.record_key() == "t10sa" and md.bonus() == 30000 * Store.PAY, [Store.save.best, md.bonus()])
	var sh_sa: Array = sheet.call()
	check("the sanctum won, its result sheet comes up (1.9.0 stopped there): the stamp, the match's title, and the rounds as its score",
		sh_sa == ["over", "임무 완료", "성소 각인 완료", "%d · 2 대 0" % gm.stats.kills] and rm.score("us") == 2 and rm.score("them") == 0, sh_sa)
	# falling and coming back
	Store.settings.realmMode = "sanctum"; gm.begin(10); rm = gm.rm; kit = rm.kit; md = rm.mode; me = rm.me; rm.ai_off = true; rm.log_on = true; md.set_phase("fight")
	var o2: Realm.Fighter = rm.team_of("them")[2]; o2.pos = Vector3(-60, 0, -4); rm.slay(o2, me, {}); var wait7 := o2.back_t; var gone := not o2.alive
	for i in 205: rm.update(1.0 / 30.0)
	var not_back := not o2.alive
	for i in 10: rm.update(1.0 / 30.0)
	var haste := rm.speed_of(o2) / float(Races.R[o2.race].speed)
	for i in 125: rm.update(1.0 / 30.0)
	check("whoever falls is back at his side's base circle seven seconds later, whole, and a quarter quicker on his feet for the first four seconds",
		gone and wait7 == 7.0 and not_back and o2.alive and o2.hp == o2.max_hp and o2.pos.distance_to(ModeSanctum.BASE.them) < 4.0 and near.call(haste, 1.25) and near.call(rm.speed_of(o2), float(Races.R[o2.race].speed)), [wait7, not_back, o2.alive, haste])

	# ---- the siege of the nucleus ----
	Store.settings.realmMode = "siege"; gm.begin(10); rm = gm.rm; kit = rm.kit; me = rm.me; rm.ai_off = true; rm.log_on = true
	var sg: ModeSiege = rm.mode; var SA: Vector3 = ModeSiege.SITES.a; var SB: Vector3 = ModeSiege.SITES.b
	var stepg := func(secs: float) -> void:
		var t := 0.0
		while t < secs - 1e-9: rm.update(1.0 / 30.0); t += 1.0 / 30.0
	var at_ := func(f: Realm.Fighter, p: Vector3) -> void:
		f.pos = Vector3(p.x, Phys.ground_at(p.x, p.y + 0.9, p.z, 0.3), p.z)
		if f.me: pl.pos = f.pos
	var theirs: Array = rm.team_of("them"); var ours: Array = rm.team_of("us"); var d0: Realm.Fighter = theirs[0]
	var start_ok: bool = sg.phase == "prep" and near.call(sg.phase_t, 25.0) and sg.attackers == "us" and sg.half == 1 and sg.stage == 1 and sg.time_left == 240.0 and me.shards == 350 and str(sg.bomb.state) == "home" and sg.traps.size() == 2
	var bases_ok: bool = me.pos.distance_to(ModeSiege.ATT1) < 4.0 and d0.pos.distance_to(ModeSiege.DEF1) < 4.0 and sg.back_time(me) == 6.0 and sg.back_time(d0) == 9.0
	var is_sealed: bool = kit.hurt_thing(sg.nucleus, 100.0, "physical", me) == 0.0 and float(sg.nucleus.hp) == 3500.0 and float(sg.nucleus.shield) == 1000.0
	stepg.call(25.1); var went_out: bool = sg.phase == "fight"
	check("비전 핵 공성전: your side storms the tower first. 25 s in the bases_ok (the stormers' east of the ravine, the holders' behind the tower), then four minutes for the wards; everyone starts with 350 shards; the bomb lies at the stormers' base, the holders have laid two traps, and the nucleus (3,500 under a shield of 1,000) cannot be touched yet; stormers are back six seconds after they fall, holders nine",
		start_ok and bases_ok and is_sealed and went_out, [start_ok, bases_ok, is_sealed, went_out, sg.state()])
	at_.call(me, sg.bomb.pos); stepg.call(0.1); var took_it: bool = sg.bomb.by == me and me.carrying and near.call(rm.speed_of(me), 6.2 * 0.9)
	at_.call(me, SA + Vector3(1.2, 0, 0)); stepg.call(2.0); var half_set: bool = near.call(float(sg.bomb.t), 2.0, 0.05); me.delay_t = 0.3; stepg.call(0.3); var held_up2: bool = near.call(float(sg.bomb.t), 2.0, 0.05)
	at_.call(me, SA + Vector3(6, 0, 0)); stepg.call(0.2); var set_lost: bool = float(sg.bomb.t) == 0.0; at_.call(me, SA + Vector3(1.2, 0, 0)); me.gauge = 0.0; stepg.call(4.05)
	var set_ok: bool = str(sg.bomb.state) == "set" and str(sg.bomb.site) == "a" and not me.carrying and float(sg.bomb.fuse) > 34.5 and me.gauge >= 150.0
	check("one of the stormers takes the bomb by walking onto it (it slows him a tenth) and sets it by standing four seconds at a ward's altar, without leaving (a blast close by holds the setting up 0.3 s); set, it goes off 35 s later; setting it is 150 to the ultimate's gauge",
		took_it and half_set and held_up2 and set_lost and set_ok, [took_it, half_set, held_up2, set_lost, set_ok, sg.bomb])
	at_.call(me, SA + Vector3(8, 0, 0)); at_.call(d0, SA + Vector3(-1.2, 0, 0)); stepg.call(2.0); var no_save: bool = not bool(sg.bomb.saved); stepg.call(0.7); at_.call(d0, SA + Vector3(-9, 0, 0)); stepg.call(0.3)
	var half_kept: bool = bool(sg.bomb.saved) and float(sg.bomb.cut) == 2.5; d0.gauge = 0.0; at_.call(d0, SA + Vector3(-1.2, 0, 0)); stepg.call(2.4); var not_cut: bool = str(sg.bomb.state) == "set"; stepg.call(0.2)
	var was_cut: bool = str(sg.bomb.state) == "none" and sg.wards.a and d0.gauge >= 150.0; stepg.call(5.1); var again2: bool = str(sg.bomb.state) == "home" and (sg.bomb.pos as Vector3).distance_to(ModeSiege.ATT1) < 5.5
	check("a holder unsets it by standing five seconds at the altar; once 2.5 s are done that half is kept if he is driven off; unset, the ward stands and a new bomb is at the stormers' base five seconds later",
		no_save and half_kept and not_cut and was_cut and again2, [no_save, half_kept, not_cut, was_cut, again2])
	at_.call(d0, ModeSiege.DEF1); at_.call(me, sg.bomb.pos); stepg.call(0.1); at_.call(me, Vector3(110, 0, 0)); rm.slay(me, d0, {}); stepg.call(0.1)
	var fell_there: bool = str(sg.bomb.state) == "down" and (sg.bomb.pos as Vector3).distance_to(Vector3(110, 0, 0)) < 1.0 and not me.carrying
	var a1: Realm.Fighter = ours[1]; at_.call(a1, sg.bomb.pos); stepg.call(0.1); var picked_up: bool = sg.bomb.by == a1; at_.call(a1, SB + Vector3(0.8, 0, 0)); stepg.call(4.1)
	var tl0 := sg.time_left; var my0 := me.shards; var set_b: bool = str(sg.bomb.state) == "set" and str(sg.bomb.site) == "b"; at_.call(a1, SB + Vector3(1.0, 0, 0)); a1.hp = a1.max_hp; stepg.call(35.1)
	var ward_gone: bool = not sg.wards.b and sg.wards.a and sg.stage == 2 and not a1.alive and near.call(sg.time_left, tl0 - 35.0 + 210.0, 0.3) and sg.turn_t > 9.0 and me.shards == my0 + 600 and int(Races.SHARDS.siege_def) == 650
	var base_in: bool = sg.base_of("us") == ModeSiege.ATT2 and sg.amp_owner() == "them" and sg.altar_ok() and sg.traps.size() == 2; var tl1 := sg.time_left; stepg.call(5.0); var clock_waits: bool = sg.time_left == tl1; stepg.call(5.2)
	check("the bomb falls where its carrier fell, for another of his side to take up. When it goes off the ward is gone and whoever stood by it with it; the first ward down opens the second part: the observatory unsealed, 3 min 30 s more on the clock (which waits ten seconds first, the altar open for them), 600 shards more to the stormers and 650 to the holders, the stormers' base moved inside the tower (the gallery's east end, by the second flight), the holders' two traps laid anew",
		fell_there and picked_up and set_b and ward_gone and base_in and clock_waits and sg.time_left < tl1, [fell_there, picked_up, set_b, ward_gone, base_in, clock_waits, sg.state()])
	# the nucleus
	var nuc: Dictionary = sg.nucleus; for f: Realm.Fighter in rm.all: rm.mend(f)
	var n_arc := kit.hurt_thing(nuc, 100.0, "arcane", me); var n_phy := kit.hurt_thing(nuc, 100.0, "physical", me); var sh_left := float(nuc.shield); nuc.shield = 0.0
	var b_phy := kit.hurt_thing(nuc, 100.0, "physical", me); var b_arc := kit.hurt_thing(nuc, 100.0, "arcane", me); var b_fire := kit.hurt_thing(nuc, 100.0, "fire", me); var hp_left := float(nuc.hp)
	stepg.call(4.8); var no_regen: bool = float(nuc.shield) == 0.0; stepg.call(1.2); var sh_back := float(nuc.shield); stepg.call(7.0); var sh_full := float(nuc.shield)
	var three_on := Races.dps("demon") + Races.dps("dwarf") + Races.dps("orc"); var t3 := 4500.0 / three_on
	check("the nucleus up in the observatory is broken with weapons: its shield of 1,000 first, which arcane bites a fifth harder and which grows back 150 a second once it has not been struck for five seconds; then its body of 3,500, which physical blows bite 15% the harder; a demon, a dwarf and an orc on it together are through all 4,500 in about twelve seconds",
		n_arc == 120.0 and n_phy == 100.0 and sh_left == 780.0 and near.call(b_phy, 115.0) and b_arc == 100.0 and b_fire == 100.0 and near.call(hp_left, 3500.0 - 315.0) and no_regen and sh_back > 100.0 and sh_back < 200.0 and sh_full == 1000.0 and t3 > 11.0 and t3 < 12.5,
		[n_arc, n_phy, sh_left, b_phy, b_arc, b_fire, hp_left, no_regen, sh_back, sh_full, t3])
	# a trap; both_down wards down; the nucleus broken
	var tr: Dictionary = sg.traps[0]; var a2: Realm.Fighter = ours[2]; at_.call(a2, tr.pos); stepg.call(1.9); var was_caught: bool = tr.who == a2 and a2.pos.distance_to(tr.pos) < 0.5; stepg.call(0.2)
	var sent_down: bool = a2.pos.distance_to(ModeSiege.GATE) < 2.0 and sg.traps.size() == 1; var tr2: Dictionary = sg.traps[0]; var t_hp := kit.hurt_thing(tr2.thing, 100.0, "physical", me)
	check("a summoning trap: the first stormer to step in it is, two seconds later, at the tower's lower entrance, and the trap is spent; a trap is a made thing that can be broken (150; physical 15% the harder)",
		was_caught and sent_down and near.call(t_hp, 115.0) and ModeSiege.SLOTS.size() == 8, [was_caught, sent_down, t_hp])
	sg.bomb.state = "set"; sg.bomb.site = "a"; sg.bomb.fuse = 0.05; sg.bomb.pos = SA; stepg.call(0.2); var both_down: bool = not sg.wards.a and not sg.wards.b and sg.amp_owner() == "us" and sg.stage == 2
	var el_t := sg.elapsed; nuc.shield = 0.0; nuc.hp = 50.0; kit.hurt_thing(nuc, 100.0, "physical", me)
	var was_broken: bool = sg.phase == "over" and sg.results.size() == 1 and bool(sg.results[0].done) and str(sg.results[0].team) == "us" and near.call(float(sg.results[0].t), el_t) and int(sg.results[0].wards) == 2
	stepg.call(5.1); var sides_changed: bool = sg.half == 2 and sg.attackers == "them" and sg.phase == "prep" and sg.stage == 1 and sg.wards.a and sg.wards.b and me.shards == 850 and me.runes == {"a": "", "b": "", "c": ""} and me.pos.distance_to(ModeSiege.DEF1) < 4.0 and sg.back_time(me) == 9.0
	check("both wards down, the amplifying circle is the stormers'; the nucleus broken, the half is theirs and its time is kept. Then the sides change places: everyone's runes and shards are taken back and 850 shards given, and your side holds the tower",
		both_down and was_broken and sides_changed, [both_down, was_broken, sides_changed, sg.results, me.shards, me.runes])
	stepg.call(25.1); sg.time_left = 0.5; stepg.call(0.6); var timed_out: bool = sg.phase == "over" and sg.results.size() == 2 and not bool(sg.results[1].done); stepg.call(5.1)
	var D := func(done: bool, t: float, dmg: float, wards: int, team: String) -> Dictionary: return {"team": team, "done": done, "t": t, "dmg": dmg, "wards": wards}
	check("their four minutes run went_out with no ward down: their half is set_lost, and the match is yours. Who wins after both_down halves: who was_broken the nucleus; if both_down, who was_broken it sooner; if neither, who hurt it more, then who blew more wards; else nobody",
		timed_out and sg.won == "us" and gm.ended and gm.result == "clear" and Store.save.best.has("t10si")
		and ModeSiege.decide(D.call(true, 300.0, 3500.0, 1, "us"), D.call(false, 240.0, 0.0, 0, "them")) == "us" and ModeSiege.decide(D.call(true, 300.0, 3500.0, 1, "us"), D.call(true, 250.0, 3500.0, 2, "them")) == "them"
		and ModeSiege.decide(D.call(false, 450.0, 900.0, 1, "us"), D.call(false, 450.0, 1200.0, 1, "them")) == "them" and ModeSiege.decide(D.call(false, 240.0, 0.0, 1, "us"), D.call(false, 240.0, 0.0, 0, "them")) == "us" and ModeSiege.decide(D.call(false, 240.0, 0.0, 0, "us"), D.call(false, 240.0, 0.0, 0, "them")) == "",
		[timed_out, sg.won, gm.ended, gm.result])
	var us_k := 0; var them_k := 0
	for f: Realm.Fighter in rm.all:
		if f.team == "us": us_k += f.kills
		else: them_k += f.kills
	var sh_si: Array = sheet.call()
	check("the siege won, its result sheet comes up too: its title, and the falls each side dealt as its score",
		sh_si == ["over", "임무 완료", "비전 핵 공성전 승리", "%d · %d 대 %d" % [gm.stats.kills, us_k, them_k]] and rm.score("us") == us_k, sh_si)

	# ---- how you fell (1.43.2, the owner's): in the siege, who struck you down, with what and for how much ----
	Store.settings.realmMode = "siege"; Store.settings.realmRace = "elf"; gm.begin(10); rm = gm.rm; me = rm.me; rm.ai_off = true; rm.log_on = true
	var dk_feeds: Array = []; var dk_feed0: Callable = gm.feed; gm.feed = func(t: String, _k) -> void: dk_feeds.push_back(t)
	var dk_bans: Array = []; var dk_ban0: Callable = gm.banner; gm.banner = func(t: String, s2: String, _sec: float) -> void: dk_bans.push_back([t, s2])
	var dk_step := func(secs: float) -> void:
		var t := 0.0
		while t < secs - 1e-9: gm.rm.update(1.0 / 30.0); t += 1.0 / 30.0
	dk_step.call(25.1)   # (out of the bases: the fight is on)
	var dk_of := func(race: String) -> Realm.Fighter:
		for f: Realm.Fighter in gm.rm.all:
			if f.team == "them" and f.race == race: return f
		return null
	var dk_or: Realm.Fighter = dk_of.call("orc"); var dk_el: Realm.Fighter = dk_of.call("elf"); var dk_dm: Realm.Fighter = dk_of.call("demon")
	var dk_al: Realm.Fighter = rm.all.filter(func(f): return f.team == "us" and not f.me)[0]; rm.hurt(dk_al, 10.0, "physical", dk_or, {"melee": true, "src": "sword1"})
	me.hp = 900.0
	var dk1 := rm.hurt(me, 34.0, "arcane", dk_el, {"ranged": true, "src": "arrow", "head": 2.0}); var dk2 := rm.hurt(me, 34.0, "arcane", dk_el, {"ranged": true, "src": "arrow"})
	me.burn_src = "hot"; var dk3 := 0.0
	for i in 6: dk3 += rm.hurt(me, 3.0, "fire", dk_dm, {"dot": true, "src": "burn"})
	var dk_runs: int = me.took.size()
	var dk4 := rm.hurt(me, 65.0, "physical", dk_or, {"melee": true, "src": "sword1"}); var dk5 := rm.hurt(me, 65.0, "physical", dk_or, {"melee": true, "src": "sword2"})
	me.hp = 30.0; var dk6 := rm.hurt(me, 80.0, "physical", dk_or, {"melee": true, "src": "sword3"})
	var dkR: Dictionary = me.recap; var dk_rows: Array = dkR.get("rows", [])
	var dk_line := "%s에게 쓰러졌습니다 · 피의 룬 대검 3타 %d" % [dk_or.name, roundi(dk6)]
	var dk_ok: bool = (not me.alive and str(dkR.get("by", "")) == dk_or.name and dk_or.name == "적 오크" and str(dkR.get("race", "")) == "orc" and bool(dkR.get("foe", false)) and str(dkR.get("what", "")) == "피의 룬 대검 3타"
		and near.call(float(dkR.get("dmg", 0.0)), dk6) and dk6 == 80.0 and not bool(dkR.get("slay", true)) and not bool(dkR.get("dot", true)))
	var dk_rows_ok: bool = (dk_rows.size() == 3 and str(dk_rows[0].by) == "적 오크" and str(dk_rows[0].what) == "피의 룬 대검" and int(dk_rows[0].n) == 3 and near.call(float(dk_rows[0].d), dk4 + dk5 + dk6)
		and str(dk_rows[1].by) == "적 엘프" and str(dk_rows[1].what) == "비전 연발 석궁" and int(dk_rows[1].n) == 2 and int(dk_rows[1].head) == 1 and near.call(float(dk_rows[1].d), dk1 + dk2) and dk1 == 2.0 * dk2
		and str(dk_rows[2].by) == "적 악마" and str(dk_rows[2].what) == "지옥불 화상" and bool(dk_rows[2].dot) and near.call(float(dk_rows[2].d), dk3) and dk3 > 0.0 and dk_runs == 3
		and near.call(float(dkR.total), dk1 + dk2 + dk3 + dk4 + dk5 + dk6) and me.took.is_empty() and dk_al.took.is_empty() and dk_al.recap.is_empty())
	check("비전 핵 공성전: struck down (1.43.2, the owner's), you are told who did it, with what and for how much: the last blow by name (the great sword's third), its worth; and what struck you in the last ten seconds before it, a row for each striker and each weapon of his, the most first (the sword's three blows in one, the crossbow's two with the one to the head, a burn's ticks run together as one), all of it together; the kill line says it too; only yours are kept",
		dk_ok and dk_rows_ok and dk_feeds.has(dk_line), [dkR, dk_feeds])
	var dk_M := HudMain.new(); dk_M.f_title = load("res://fonts/blackhansans_BlackHanSans-Regular.ttf"); dk_M.f_bold = load("res://fonts/ibmplexsanskr_IBMPlexSansKR-SemiBold.ttf")
	dk_M.f_mono = load("res://fonts/ibmplexmono_IBMPlexMono-SemiBold.ttf"); dk_M.f_body = load("res://fonts/ibmplexsanskr_IBMPlexSansKR-Regular.ttf"); dk_M.game = gm; dk_M.player = pl; dk_M.cam = cam
	var dk_hud := Hud.new(); dk_hud.m = dk_M; var dk_rec := DrawRec.new(); dk_hud.realm.draw(dk_hud, dk_rec, Vector2(1280, 720), Vector2(640, 360), false)
	var dk_vit := "/ %d · %s" % [int(me.max_hp), str(Races.R[me.race].name)]; var dk_chip := str(dk_hud.realm.chips(rm, me)[0][1])   # (your health's line and your first skill's chip: only the living's)
	var dk_card := func(rec: DrawRec, sz: Vector2) -> bool:   # (the card's panel, whole on the screen)
		var cards: Array = rec.rects.filter(func(q): return absf((q[1] as Color).a - 0.94) < 0.001)
		return cards.size() == 1 and Rect2(Vector2.ZERO, sz).encloses(cards[0][0] as Rect2)
	var dk_drawn: bool = (dk_rec.has("사망 요약") and dk_rec.has("적 오크") and dk_rec.has("피의 룬 대검 3타") and dk_rec.has("80") and dk_rec.has("합계 %d" % roundi(float(dkR.total)))
		and dk_rec.has("피의 룬 대검 ×3") and dk_rec.has("비전 연발 석궁 ×2 · 머리 1") and dk_rec.has("지옥불 화상") and dk_rec.has(rm.mode.down_line(me)) and dk_rec.has("6초 뒤 본진 마법진에서 다시 일어납니다")
		and not dk_rec.texts.any(func(q): return str(q[0]).begins_with("쓰러짐 ·")) and dk_card.call(dk_rec, Vector2(1280, 720)) and not dk_rec.has(dk_vit) and not dk_rec.has(dk_chip) and dk_bans.has(["쓰러졌습니다", ""]))
	var dk_rec2 := DrawRec.new(); dk_rec2.size = Vector2(844, 390); dk_hud.realm.draw(dk_hud, dk_rec2, Vector2(844, 390), Vector2(422, 195), true)
	var dk_small: bool = dk_rec2.has("피의 룬 대검 3타") and dk_rec2.has("피의 룬 대검 ×3") and dk_rec2.has("비전 연발 석궁 ×2 · 머리 1") and not dk_rec2.has("지옥불 화상") and dk_card.call(dk_rec2, Vector2(844, 390)) and not dk_rec2.has(dk_vit)
	check("while you wait, a card under the middle of the view says it: who struck you down (a foe in red, his people's mark), the blow and its worth big, then the rows and their sum, and the seconds till you are back at its foot (the line under the crosshair gives way to it, the banner over it only says you fell); it takes the place of what only the living use (your health, your skills' chips); on a phone's small screen the two biggest rows, the card whole on the screen",
		dk_drawn and dk_small, [dk_drawn, dk_small, dk_bans, dk_rec.texts.map(func(q): return q[0]).slice(0, 40)])
	dk_step.call(6.1); var dk_rec3 := DrawRec.new(); dk_hud.realm.draw(dk_hud, dk_rec3, Vector2(1280, 720), Vector2(640, 360), false)
	var dk_back: bool = me.alive and me.recap.is_empty() and me.took.is_empty() and not dk_hud.realm.recap_on(rm, me) and dk_rec3.has(dk_vit) and dk_rec3.has(dk_chip) and not dk_rec3.has("사망 요약")
	me.inv = 0.0; me.hp = 30.0; rm.slay(me, dk_el, {"melee": true, "execute": true, "src": "dagger"}); var dkX: Dictionary = me.recap
	var dk_exec: bool = str(dkX.get("what", "")) == "룬 단검 처형" and near.call(float(dkX.get("dmg", 0.0)), 30.0) and bool(dkX.get("slay", false)) and (dkX.rows as Array).size() == 1 and near.call(float(dkX.total), 30.0) and str(dkX.by) == "적 엘프"
	dk_step.call(6.1); me.inv = 0.0; rm.hurt(me, 300.0, "alchemy", null, {"fixed": true, "aoe": true, "src": "bomb", "from": me.pos}); var dkB: Dictionary = me.recap
	var dk_bomb: bool = str(dkB.get("by", "?")) == "" and str(dkB.get("what", "")) == "파괴의 연금술 폭탄" and near.call(float(dkB.get("dmg", 0.0)), 300.0) and dk_feeds.has("파괴의 연금술 폭탄에 쓰러졌습니다 · 300")
	var dk_names: bool = (Races.blow("steam", {"dot": true})[0] == "증기 방벽" and Races.blow("steam", {})[0] == "증기 추진 돌진" and Races.blow("burn", {}, "hot")[0] == "지옥불 화상" and Races.blow("dagger", {"execute": true})[0] == "룬 단검 처형"
		and Races.blow("amp", {}, "", "지옥불 화로")[0] == "지옥불 화로 파편" and Races.blow("", {}, "", "", "룬 증기 산탄포")[0] == "룬 증기 산탄포" and Races.blow("sword2", {}) == ["피의 룬 대검 2타", "피의 룬 대검"] and Races.blow("gren_boom", {})[0] == "연금술 유탄 폭발")
	var dk_modes: bool = ModeSiege.new().recap() and ModeSiegeCaldera.new().recap() and not ModeSanctum.new().recap() and not RealmMode.new().recap()
	check("back on your feet the card is gone (your health and skills back in its place) and what struck you before is let go; the dagger's finishing blow is worth what you had left; the siege's bomb, with no one behind it, is named as itself; the blows' names (the dwarf's wall of steam from his dash, a burn by what lit it, the amplifying circle by the place's name, a blow with no name of its own by the striker's weapon); the siege on both maps shows it, the other battles not",
		dk_back and dk_exec and dk_bomb and dk_names and dk_modes, [dk_back, dk_exec, dkX, dk_bomb, dkB, dk_names, dk_modes])
	gm.feed = dk_feed0; gm.banner = dk_ban0

	# ---- the battles' sounds ----
	var rs_bad := []; var rs_used := {}; var rs_re := RegEx.new(); rs_re.compile("\"(rm_[a-z0-9_]*[a-z0-9])\"")
	for path: String in ["res://scripts/realm.gd", "res://scripts/realmkit.gd", "res://scripts/realmlook.gd", "res://scripts/mode_sanctum.gd", "res://scripts/mode_siege.gd", "res://scripts/ui.gd", "res://scripts/realmhud.gd"]:
		for line: String in FileAccess.get_file_as_string(path).split("\n"):
			if path.ends_with("realmlook.gd") and line.find("Snd.") < 0: continue   # (its other rm_ words name its meshes)
			for m9: RegExMatch in rs_re.search_all(line): rs_used[m9.get_string(1)] = true
	for r: String in Races.ORDER: rs_used["rm_die_" + r] = true
	for k: String in rs_used:
		if not ResourceLoader.exists("res://sounds/%s.wav" % k): rs_bad.push_back(k)
	check("every sound the battles play is there (made by tools/make_sounds.py): the four weapons, the dagger and the bombs, Shift, the ultimates, the circles and the objectives, the hits and each people's fall",
		rs_bad.is_empty() and rs_used.size() >= 60, [rs_bad, rs_used.size()])

	# ---- the battles' music ----
	var Mu := Music; Mu.keep_log = true; Mu.log.clear()
	var keep_mv := Mu.volume; var keep_sv := Snd.volume; Mu.volume = 0.6; Snd.volume = 0.7
	var mbad := []
	for s: String in Music.R_SETS:
		for i in 4:
			var st: AudioStream = Mu._r[s][i].stream
			if st == null or not (st is AudioStreamOggVorbis) or absf(st.get_length() - Music.R_LOOP) > 0.001 or not (st as AudioStreamOggVorbis).loop or Mu._r[s][i].bus != &"Music": mbad.push_back("%s_%d" % [s, i + 1])
	check("the battles' music (tools/make_realm_music.py): three sets of four stems, the wood's, the tower's and 6-2's plain, each 16 bars at 90 (42.67 s), looping, on the music's bus",
		mbad.is_empty() and Music.R_SETS == ["rf", "rt", "rp"] and absf(Music.R_LOOP - 128.0 / 3.0) < 1e-4, mbad)
	var runm := func(ctx: Dictionary, sec: float) -> void:
		for i in roundi(sec / 0.05): Mu.update(0.05, ctx, 0.05)
	var rc := {"what": "realm", "set": "rf", "stage": 1, "fight": false, "breaks": 0, "duck": false, "semis": 0}
	runm.call({}, 2.0); runm.call(rc, 2.0); var m1: Dictionary = Mu.status()
	check("a battle starts: the set's four stems go round together from their start, and exploring only the first is heard",
		m1.what == "realm" and m1.r_set == "rf" and ["rf_1", "rf_2", "rf_3", "rf_4"].all(func(k): return m1.playing.has(k)) and not m1.playing.has("rt_1") and m1.r_level == [1.0, 0.0, 0.0, 0.0]
		and absf(m1.r_t - 2.0) < 0.01 and Mu._r.rf[0].volume_db > -40.0 and Mu._r.rf[1].volume_db < -79.0, m1)
	var fc := rc.duplicate(); fc.fight = true; runm.call(fc, 1.0); var m2: Dictionary = Mu.status(); runm.call(rc, 3.0); var m3: Dictionary = Mu.status(); runm.call(rc, 3.2); var m4: Dictionary = Mu.status()
	check("a skirmish (a foe in sight, shots, a hurt): the second stem comes in; once it is over it goes out again over six seconds",
		m2.r_level == [1.0, 1.0, 0.0, 0.0] and absf(m3.r_level[1] - 0.5) < 0.02 and m4.r_level[1] == 0.0, [m2.r_level, m3.r_level, m4.r_level])
	var bc := rc.duplicate(); bc.stage = 3; bc.breaks = 1; runm.call(bc, 0.05); var m5: Dictionary = Mu.status()
	var bar_at := (floorf(float(m5.r_t) / Music.R_BAR) + 1.0) * Music.R_BAR
	if bar_at - float(m5.r_t) < 0.08: bar_at += Music.R_BAR
	var to_bar: float = m5.r_break_in; runm.call(bc, to_bar - 0.1); var m6: Dictionary = Mu.status(); runm.call(bc, 0.4); var m7: Dictionary = Mu.status()
	runm.call(bc, Music.R_BAR - 0.2); var m8: Dictionary = Mu.status()   # (0.1 s past the break's end)
	check("the sanctum resounds (or the siege's second part begins): from the next bar line a bar's silence, then the first three stems at once, the drums with them",
		absf(m5.r_t + to_bar - bar_at) < 1e-4 and m6.r_level[2] == 0.0 and m6.r_level[0] == 1.0 and m7.r_level == [0.0, 0.0, 0.0, 0.0] and m7.r_break > 0.0 and m8.r_level == [1.0, 1.0, 1.0, 0.0], [m5.r_break_in, m6.r_level, m7.r_level, m8.r_level])
	var cc := bc.duplicate(); cc.stage = 4; cc.duck = true; runm.call(cc, 1.0); var m9: Dictionary = Mu.status(); var db1: float = Mu._r.rf[0].volume_db
	cc.duck = false; runm.call(cc, 0.5); var db2: float = Mu._r.rf[0].volume_db
	cc.semis = 2; runm.call(cc, 0.1); var m10: Dictionary = Mu.status(); var ps: float = Mu._r.rf[3].pitch_scale
	check("the climax (a gauge at 90%, overtime, the nucleus nearly broken): all four; an ultimate called near you takes the music 6 dB under while it lasts; in overtime it climbs a semitone each time the hold shortens",
		m9.r_level == [1.0, 1.0, 1.0, 1.0] and absf(db2 - db1 - 6.02) < 0.1 and absf(m10.r_pitch - pow(2.0, 2.0 / 12.0)) < 1e-6 and absf(ps - m10.r_pitch) < 1e-6, [m9.r_level, db1, db2, m10.r_pitch])
	runm.call({"what": "realm", "set": "rt", "stage": 1}, 1.0); var m11: Dictionary = Mu.status()
	runm.call({}, 2.0); var m12: Dictionary = Mu.status()
	check("the siege has the tower's set; the battle over, the music fades out and stops", m11.r_set == "rt" and m11.playing.has("rt_1") and not m11.playing.has("rf_1") and m12.what == "" and m12.r_set == "" and not m12.playing.any(func(k): return str(k).begins_with("r")), [m11.playing, m12])
	Mu.volume = keep_mv; Snd.volume = keep_sv; Mu.keep_log = false
	# what a match tells the music
	Store.settings.realmMode = "sanctum"; gm.begin(10); rm = gm.rm; md = rm.mode; md.set_phase("fight"); md.gauge.us = 49.5; rm.ai_off = true
	var c1: Dictionary = rm.music(); md.gauge.us = 50.5; rm.update(0.05); var c2: Dictionary = rm.music(); md.gauge.us = 92.0; var c3: Dictionary = rm.music()
	md.overtime = true; md.ot_t = 16.0; var c4: Dictionary = rm.music()
	check("a match tells the music its set and how far it has come: the wood's for the sanctum; the objective's stem from the resonance on (one break asked for), the climax at 90% and in overtime (two semitones up once the hold has halved)",
		c1.set == "rf" and c1.stage == 1 and c2.stage == 3 and c2.breaks == 1 and c3.stage == 4 and c4.stage == 4 and c4.semis == 2, [c1, c2, c3, c4])
	Store.settings.realmMode = "solo"; gm.begin(1); Store.save = save0; randomize()

# ---------------- 6-2, the plain of the four banners ----------------
# ---------------- a boss's chest giving you a new gun: shown big (scripts/reward.gd) ----------------
## stage 6-B, the obsidian altar of the abyss (scripts/caldera.gd, hellfolk.gd): the caldera's three tiers and their ways,
## what the place does, the six kinds of demon and the inquisitor, the magma tide, the clear, its screens
func _altar_tick(gm: Game, en: Enemies, pl: Player, g: Guns, pr: Proj, w: World, cam: Camera3D, sec: float, lt = null) -> void:
	for i in roundi(sec * 30.0):
		pl.update(1.0 / 30.0, cam, 0.0); w.altar.update(1.0 / 30.0, pl); g.update(1.0 / 30.0); en.update(1.0 / 30.0, 0.0); pr.update(1.0 / 30.0)
		if lt != null: lt.update(1.0 / 30.0)
		gm.update(1.0 / 30.0)

func _altar_demon(en: Enemies, type: String, at: Vector3, yaw := 0.0) -> Enemies.Foe:
	var o := {"y": at.y, "yaw": yaw, "scale": Hellfolk.size_of(type), "post": {"x": at.x, "y": at.y, "z": at.z, "fly": type == "dm_imp"}}
	var e := en.spawn(type, at.x, at.z, o); e.lod = 0.0; e.los_t = 0.0; return e

func _caldera(gm: Game, en: Enemies, pl: Player, g: Guns, pr: Proj, w: World, cam: Camera3D, _fxn: Fx, lt) -> void:
	reset_test_state(); seed(616)
	var save0: Dictionary = Store.save
	gm.begin(16); var A: Caldera = w.altar; var fk: Folk = en.folk
	# ---- the stage and its map ----
	var kinds := {}
	for e in en.list: kinds[e.type] = int(kinds.get(e.type, 0)) + 1
	check("stage 6-B is the obsidian altar of the abyss: a round caldera of lava in three rings one above another (the gallery 14 m up, the sanctum and the middle ring 7 m, the trench's stones 1.2 m), the lava under it all; you start in the west soul foundry facing east; 37 demons at their posts (8 imps, 11 guards, 6 adepts, 10 snipers, 2 wardens) and the inquisitor on the north gallery; no crates",
		World.stage_kind(16) == "altar" and A != null and Phys.HALF == Caldera.HALF and Phys.floor_y(0.0, 26.0) == Caldera.PIT_Y and absf(pl.pos.y - Caldera.MID_Y) < 0.01 and absf(-sin(pl.yaw) - 1.0) < 1e-6
		and absf(Phys.ground_at(0.0, 15.0, 50.0, 0.3) - Caldera.GAL_Y) < 0.01 and absf(Phys.ground_at(0.0, 8.0, 36.0, 0.3) - Caldera.MID_Y) < 0.01 and absf(Phys.ground_at(1.0, 8.0, 1.0, 0.3) - Caldera.MID_Y) < 0.01
		and kinds == {"dm_imp": 8, "dm_guard": 11, "dm_adept": 6, "dm_sniper": 10, "dm_warden": 2, "inquisitor": 1} and gm.goal == 38 and gm.boss != null and gm.boss.type == "inquisitor"
		and absf(gm.boss.pos.y - Caldera.GAL_Y) < 0.01 and gm.boss.pos.z < -45.0 and w.crates.is_empty() and lt.list.is_empty(), [kinds, pl.pos, gm.goal])
	var routes := [["the west foundry's narrow way and the west bridge to the sanctum", Vector3(-39, 7, 0), [[-31, 0], [-12.5, 0], [-2, 0.5]], 7.0]]
	for side: String in ["e", "n", "s"]:
		var d := Caldera.at_deg(float(Caldera.ARCS[side]), 1.0, 0.0); routes.push_back(["the %s bridge out to its arc" % side, Vector3(d.x * 3.0, 7, d.z * 3.0), [[d.x * 35.0, d.z * 35.0]], 7.0])
	for deg: float in Caldera.SPIRES:
		var c := Caldera.at_deg(deg, Caldera.SPIRE_R, 0.0); var sx := signf(c.x); var sz := signf(c.z); var zc := c.z + sz * 2.85; var xr := sx * sqrt(Caldera.RING_R1 * Caldera.RING_R1 - zc * zc)
		var corners := [Vector2(-sx, sz), Vector2(sx, sz), Vector2(sx, -sz), Vector2(-sx, -sz)]; var up := [[c.x - sx * 2.85, zc]]
		for f in 8: var b: Vector2 = corners[(f + 1) % 4]; up.push_back([c.x + b.x * 2.85, c.z + b.y * 2.85])
		routes.push_back(["the causeway to the %d° spire, its stair round its column to the lookout" % int(deg), Vector3(xr - sx * 3.0, 7, zc), up, Caldera.LOOK_Y])
		var gal: Array = up.slice(0, 5); gal.push_back([c.x - sx * 2.85, c.z + sz * 7.5]); gal.push_back([Caldera.at_deg(90.0 if sz > 0 else 270.0, 51.0, 0.0).x, Caldera.at_deg(90.0 if sz > 0 else 270.0, 51.0, 0.0).z])
		routes.push_back(["the %d° spire's stair to the gallery's door and on along the gallery" % int(deg), Vector3(xr - sx * 3.0, 7, zc), gal, Caldera.GAL_Y])
	routes.push_back(["the north arc's stair down into the trench", Vector3(-9.0, 7, 31.0), [[-9.0, 22.0]], Caldera.LOW_Y])
	routes.push_back(["the south arc's stair down into the trench", Vector3(9.0, 7, -31.0), [[9.0, -22.0]], Caldera.LOW_Y])
	var walk_bad := []
	for r: Array in routes:
		var res := _wood_walk(r[1], r[2]); var at: Vector3 = res[1]
		if not res[0] or absf(at.y - float(r[3])) > 0.35: walk_bad.push_back("%s: ended (%.1f, %.2f, %.1f)" % [r[0], at.x, at.y, at.z])
	check("every way of the caldera can be walked with your own size and step: through the west foundry and over the west bridge to the sanctum, the other three bridges out to their arcs, each of the four spires' causeways and its stair two turns round its column to the lookout (22 m), and off it at the gallery's door (14 m) along the gallery, the two stairs down into the trench (14 ways)",
		walk_bad.is_empty() and routes.size() == 14, walk_bad)
	var post_bad := []
	for e in en.list:
		if e.fly:
			if e.pos.y < A.lava_y + 1.0: post_bad.push_back("%s low" % e.type)
		elif absf(Phys.ground_at(e.pos.x, e.pos.y + 0.3, e.pos.z, e.R) - e.pos.y) > 0.3 or Phys.collide_at(e.pos.x, e.pos.y + 0.05, e.pos.z, e.R, e.H) != null: post_bad.push_back("%s (%.1f, %.1f, %.1f)" % [e.type, e.pos.x, e.pos.y, e.pos.z])
	var on_gal := en.list.filter(func(e): return e.type == "dm_sniper" and absf(e.pos.y - Caldera.GAL_Y) < 0.1).size(); var on_look := en.list.filter(func(e): return e.type == "dm_sniper" and absf(e.pos.y - Caldera.LOOK_Y) < 0.1).size()
	check("every demon stands on something and inside nothing, the imps in the air over it; six snipers along the gallery and one on each spire's lookout", post_bad.is_empty() and on_gal == 6 and on_look == 4, [post_bad, on_gal, on_look])
	check("the sanctum hangs from four great chains up to the dead lord's spine across the sky; four horned pillars, four scrying slabs of black glass and eight braziers on it; the cooling circle in its middle; four bridges 3.5 m wide out to the ring, nothing under them but the lava",
		A.slabs.size() == 4 and A.braziers.size() == 8 and Phys.collide_at(Caldera.at_deg(45.0, 9.6, 0.0).x, 7.5, Caldera.at_deg(45.0, 9.6, 0.0).z, 0.2, 1.0) != null
		and absf(Phys.ground_at(20.0, 8.0, 1.6, 0.1) - Caldera.MID_Y) < 0.01 and Phys.ground_at(20.0, 8.0, 2.3, 0.1) < 1.0 and Phys.ground_at(20.0, 6.5, 0.0, 0.1) < 1.0)
	# ---- what the place does ----
	var all_off := func() -> void:
		for e in en.list.duplicate(): en.vanish(e)
		fk.dealt.clear(); fk.sent.clear(); fk.clear(); gm.burn_t = 0.0
	all_off.call(); pl.reset(-4.5, 25.6, 0.0); pl.pos.y = Caldera.PIT_Y; pl.invuln = 0.0; pl.hp = Player.MAX_HP
	A._scald = 0.0; _altar_tick(gm, en, pl, g, pr, w, cam, 1.0 / 30.0); var lava_got := [Player.MAX_HP - pl.hp, pl.vel.y > 5.0, gm.burn_t > 0.0]
	check("the lava: whoever is in it is scalded (90 a touch, set alight) and thrown up out of it, toward the stones", absf(float(lava_got[0]) - Caldera.LAVA.hit) < 1.0 and lava_got[1] and lava_got[2], lava_got)
	var gate: Vector3 = Caldera.GATES.n
	pl.reset(gate.x, gate.z, 0.0); pl.pos.y = gate.y; pl.hp = 500.0; A._gate_cd = 0.0; gm.burn_t = 0.0; _altar_tick(gm, en, pl, g, pr, w, cam, 0.1); var gate_got := [pl.pos.distance_to(Caldera.GATE_TO.n) < 0.5, pl.hp]
	pl.reset(gate.x, gate.z, 0.0); pl.pos.y = gate.y; pl.hp = 30.0; A._gate_cd = 0.0; _altar_tick(gm, en, pl, g, pr, w, cam, 0.1); var gate_poor := pl.pos.distance_to(gate) < 0.5
	check("a blood-pact gate in the trench: step into it and give 35 of your health, and you stand on the gallery above it (14 m up); with 35 or less to give it does not open",
		gate_got[0] and absf(float(gate_got[1]) - 465.0) < 0.01 and gate_poor and pl.hp == 30.0, [gate_got, gate_poor])
	var ch: Dictionary = A.chains[0]; var ch_at: Vector3 = ch.at
	pl.reset(ch_at.x, ch_at.z, 0.0); pl.pos.y = Caldera.LOW_Y; pl.hp = Player.MAX_HP; g.reset(["pistol"]); g.cur = "pistol"; g.cooldown = 0.0; var mag0: int = int(g.st().mag)
	pl.in_up = true; _altar_tick(gm, en, pl, g, pr, w, cam, 0.5); var climbing := A.climbing(); g.fire(Vector3(1, 0, 0)); var fired := int(g.st().mag) != mag0
	_altar_tick(gm, en, pl, g, pr, w, cam, 1.4); pl.in_up = false; _altar_tick(gm, en, pl, g, pr, w, cam, 0.3)
	check("a soul chain: hold jump by it and you climb it out of the trench on to the ring (7 m); while you climb nothing in your hands fires", climbing and not fired and absf(pl.pos.y - Caldera.MID_Y) < 0.2 and Vector2(pl.pos.x, pl.pos.z).length() > Caldera.RING_R0, [climbing, fired, pl.pos])
	g.reset(["lmg"]); g.cur = "lmg"; var ls: Dictionary = g.wstate.lmg
	pl.reset(0.5, 0.5, 0.0); pl.pos.y = Caldera.MID_Y; ls.heat = 0.8; ls.cool_t = 0.0; ls.hot = false; _altar_tick(gm, en, pl, g, pr, w, cam, 1.0); var cool_on: float = 0.8 - float(ls.heat)
	pl.reset(0.0, 8.0, 0.0); pl.pos.y = Caldera.MID_Y; ls.heat = 0.8; ls.cool_t = 0.0; _altar_tick(gm, en, pl, g, pr, w, cam, 1.0); var cool_off: float = 0.8 - float(ls.heat)
	var cool_k := Guns.HEAT_COOL / Guns.HEAT_MAX   # (1.34.0, the owner's rule: 40°C a second, where the browser game's cooled a fifth of the box's heat)
	check("the cooling circle in the sanctum's middle: on it the machine gun's heat goes half as fast again (60°C a second for 40)", absf(cool_off - cool_k) < 0.02 and absf(cool_on - cool_k * 1.5) < 0.02, [cool_on, cool_off])
	# a shot through a hellfire ring: a fifth harder, and its target burns
	var amp: Dictionary = A.amps[1]; var ac: Vector3 = amp.at; var an: Vector3 = amp.n
	var eye := ac - an * 1.6 - Vector3(0, 0.25, 0); var dir := (ac - eye).normalized()
	var imp1 := _altar_demon(en, "dm_imp", eye + dir * 14.0); imp1.T = imp1.T.duplicate(); imp1.T.sight = 0.0
	pl.reset(eye.x, eye.z, 0.0); pl.pos.y = eye.y - Player.EYE; pl.update(0.0, cam, 0.0); g.reset(["pistol"]); g.cur = "pistol"; g.cooldown = 0.0
	var hp0 := imp1.hp; g.fire((en.part_centre(imp1, imp1.parts[1]) - cam.global_position).normalized()); var amp_hit: float = hp0 - imp1.hp; var amp_burn: bool = imp1.burn_t > 0.0
	var ray_through := A.amp_ray(eye, dir, 30.0); var ray_by := A.amp_ray(eye + Vector3(0, 2.0, 0), dir, 30.0)
	check("a hellfire brazier's ring on the gallery's edge (four): a shot fired through it hits a fifth harder (a pistol's 34: 40.8) and sets what it hits alight; one that passes beside it does neither",
		A.amps.size() == 4 and absf(ray_through - 1.2) < 1e-6 and ray_by == 1.0 and absf(amp_hit - 40.8) < 0.6 and amp_burn, [amp_hit, amp_burn, ray_through, ray_by])
	all_off.call()
	var br: Dictionary = A.braziers[0]; var bat: Vector3 = br.at
	A.shot_by(bat + Vector3(-10.0, 0.9, 0.0), Vector3(1, 0, 0), 30.0); var br_down := [bool(br.down), A.fires.size(), Phys.colliders.has(br.box)]
	pl.reset(bat.x + 1.0, bat.z, 0.0); pl.pos.y = bat.y; pl.hp = Player.MAX_HP; pl.invuln = 0.0; gm.burn_t = 0.0; _altar_tick(gm, en, pl, g, pr, w, cam, 1.0); var br_burn := [Player.MAX_HP - pl.hp, gm.burn_t > 0.0]
	pl.pos = Vector3(-39, 7, 0); gm.burn_t = 0.0; _altar_tick(gm, en, pl, g, pr, w, cam, 20.5); var br_back := [bool(br.down), A.fires.size(), Phys.collide_at(bat.x, bat.y + 0.3, bat.z, 0.2, 0.5) != null]
	check("an unstable brimstone brazier: shot, it goes over and its fire spills 4 m round it for five seconds (it burns you there, and sets you alight); twenty seconds on it stands again",
		br_down == [true, 1, false] and float(br_burn[0]) > 10.0 and br_burn[1] and br_back == [false, 0, true], [br_down, br_burn, br_back])
	var cap: Dictionary = A.caps[A.caps.size() - 1]; var cat: Vector3 = cap.at
	A.burst(cap); pl.reset(cat.x, cat.z, 0.0); pl.pos.y = cat.y; var cap_got := [A.hides(pl, 20.0), A.hides(pl, 3.0), (cap.node as Node3D).visible]
	_altar_tick(gm, en, pl, g, pr, w, cam, 4.2); var cap_after := A.hides(pl, 20.0); pl.pos = cat + Vector3(6.0, 0, 0); _altar_tick(gm, en, pl, g, pr, w, cam, 14.0); var cap_back := (cap.node as Node3D).visible
	check("an ash-spore cap: burst (shot, trodden on, a blast), it fills 5 m round with ash for four seconds, in which no demon farther off than 4 m sees you; it grows back", cap_got == [true, false, false] and not cap_after and cap_back, [cap_got, cap_after, cap_back])
	var bri: Dictionary = A.briars[0]; var ba: Vector3 = bri.a; var bb: Vector3 = bri.b
	pl.reset((ba.x + bb.x) * 0.5, ba.z - signf(ba.z) * 0.6, 0.0); pl.pos.y = Caldera.MID_Y; pl.hp = Player.MAX_HP; pl.invuln = 0.0; A._vine_t = 0.0
	_altar_tick(gm, en, pl, g, pr, w, cam, 1.0); var bri_got := [pl.slow_mul, Player.MAX_HP - pl.hp]
	var fed := _altar_demon(en, "dm_guard", Vector3((ba.x + bb.x) * 0.5, Caldera.MID_Y, ba.z - signf(ba.z) * 1.5)); fed.T = fed.T.duplicate(); fed.T.sight = 0.0; fed.hp = 100.0
	pl.reset(-39, 0, 0); pl.pos.y = Caldera.MID_Y; _altar_tick(gm, en, pl, g, pr, w, cam, 2.0); var fed_hp := fed.hp
	check("sanguine briars on the foundries' walls: brush them and you are slowed (85%) and cut (5 a second); a demon by them is fed (4 a second)", absf(float(bri_got[0]) - 0.85) < 1e-6 and float(bri_got[1]) >= 4.0 and float(bri_got[1]) <= 7.0 and absf(fed_hp - 108.0) < 1.5, [bri_got, fed_hp])
	all_off.call()
	var cac: Dictionary = A.cacti[A.cacti.size() - 1]; var cact: Vector3 = cac.at
	var cut := _altar_demon(en, "dm_guard", cact + Vector3(1.0, 0, 0)); cut.T = cut.T.duplicate(); cut.T.sight = 0.0; var cut0 := cut.hp
	A.shot_by(cact + Vector3(0, 0.5, -10.0), Vector3(0, 0, 1), 30.0); var cac_got := [cut0 - cut.hp, (cac.node as Node3D).visible]
	check("a vitrified glass-cactus: shattered (by a shot, a blast, or whoever is thrown into it), its shards cut whoever stands by it for 40", absf(float(cac_got[0]) - 40.0) < 0.01 and not cac_got[1], cac_got)
	all_off.call()
	var tq: Vector3 = A.troughs[0]; gm.set_burn(5.0); var lit := gm.burn_t
	pl.reset(tq.x, tq.z, 0.0); pl.pos.y = tq.y; _altar_tick(gm, en, pl, g, pr, w, cam, 0.1)
	check("a quench trough at each foundry's inner door: through it, and what burns on you is out", absf(lit - 5.0) < 0.01 and gm.burn_t == 0.0 and A.troughs.size() == 2, [lit, gm.burn_t])
	# ---- the demons ----
	all_off.call(); var dm_bad := []; var dm_n := 0
	for type: String in Folk.KINDS:
		if str(Folk.KINDS[type].race) != "demon": continue
		dm_n += 1; var e := _altar_demon(en, type, Vector3(0.0, Caldera.MID_Y + (3.0 if type == "dm_imp" else 0.0), 8.0))
		if not e.folk or e.far == null or not bool(e.parts[0].weak) or e.max_hp != float(Folk.KINDS[type].hp) or e.name != str(Folk.KINDS[type].name) or absf(e.scale - Hellfolk.size_of(type)) > 1e-6 or e.upper == null or e.arm_r == null or e.leg_l == null: dm_bad.push_back(type)
		en.vanish(e)
	check("the six kinds of demon, each the art paper's demon body at its own size (an imp 0.58, a warden 1.38, the inquisitor 1.34) with its own gear, a head to hit, a far-off shape and its name: imp 100, guard 300, adept 200, sniper 160, warden 1,100, the inquisitor 8,000",
		dm_bad.is_empty() and dm_n == 6 and int(Folk.KINDS.dm_imp.hp) == 100 and int(Folk.KINDS.dm_guard.hp) == 300 and int(Folk.KINDS.dm_adept.hp) == 200 and int(Folk.KINDS.dm_sniper.hp) == 160 and int(Folk.KINDS.dm_warden.hp) == 1100 and int(Folk.KINDS.inquisitor.hp) == 8000
		and Game.BOSS[16].type == "inquisitor" and int(Game.BOSS[16].hp) == 8000 and Game.boss_pay(Game.BOSS[16]) == 80000, dm_bad)
	all_off.call(); pl.reset(0.0, -6.0, PI); pl.pos.y = Caldera.MID_Y; pl.hp = Player.MAX_HP; pl.invuln = 0.0
	var imp := _altar_demon(en, "dm_imp", Vector3(0.0, Caldera.MID_Y + 3.0, 6.0)); en.alarm(imp)
	_altar_tick(gm, en, pl, g, pr, w, cam, 6.0); var imp_got := [float(fk.dealt.get("fire", 0.0)) > 0.0, imp.pos.y > A.lava_y + 1.0, imp.fly]
	all_off.call(); pl.hp = Player.MAX_HP
	var gd := _altar_demon(en, "dm_guard", Vector3(0.0, Caldera.MID_Y, -3.6), 0.0); en.alarm(gd); gd.k.cd = 0.0
	_altar_tick(gm, en, pl, g, pr, w, cam, 1.5); var halb := [float(fk.dealt.get("halberd", 0.0)), pl.launched or pl.pos.distance_to(Vector3(0, Caldera.MID_Y, -6.0)) > 0.5]
	all_off.call(); pl.reset(0.0, -36.0, PI); pl.pos.y = Caldera.MID_Y; pl.hp = Player.MAX_HP
	var gd2 := _altar_demon(en, "dm_guard", Vector3(0.0, Caldera.MID_Y, -13.0), 0.0); en.alarm(gd2); gd2.k.cd2 = 0.0
	_altar_tick(gm, en, pl, g, pr, w, cam, 3.0); var spear := [int(fk.sent.get("spear", 0)), float(fk.dealt.get("spear", 0.0))]
	check("an imp darts about you in the air (over the lava, never down in it) with fire bolts; a guard close by sweeps its fire halberd (34, and it throws you back); from afar it throws a burning spear that falls as it flies",
		imp_got == [true, true, true] and absf(float(halb[0]) - Hellfolk.HALBERD.dmg) < 1.0 and halb[1] and int(spear[0]) >= 1, [imp_got, halb, spear])
	all_off.call(); pl.reset(0.0, -14.0, PI); pl.pos.y = Caldera.MID_Y; pl.hp = Player.MAX_HP; gm.burn_t = 0.0
	var ad := _altar_demon(en, "dm_adept", Vector3(0.0, Caldera.MID_Y, 6.0), PI); en.alarm(ad); ad.k.cd = 0.0
	_altar_tick(gm, en, pl, g, pr, w, cam, 2.0); var seal := [float(fk.dealt.get("rune", 0.0)), gm.burn_t > 0.0]
	_altar_tick(gm, en, pl, g, pr, w, cam, 5.0); var ember := int(fk.sent.get("ember", 0))
	var ad_at := ad.pos; pl.pos = ad.pos + Vector3(0, 0, -3.0); ad.k.blink = 0.0; _altar_tick(gm, en, pl, g, pr, w, cam, 0.5); var stepped := ad.pos.distance_to(ad_at) > 3.0
	check("a blood-moon adept: a burning seal drawn under you bursts a moment later (40, and sets you alight); a slow ember after you; come too close and it steps away in a burst of flame",
		absf(float(seal[0]) - Hellfolk.SEAL.dmg) < 1.0 and seal[1] and ember >= 1 and stepped, [seal, ember, stepped])
	all_off.call(); pl.reset(0.0, -10.0, PI); pl.pos.y = Caldera.MID_Y; pl.hp = Player.MAX_HP
	var sn := _altar_demon(en, "dm_sniper", Vector3(0.0, Caldera.MID_Y, 22.0), PI); en.alarm(sn); sn.k.cd = 0.0
	_altar_tick(gm, en, pl, g, pr, w, cam, 1.0); var sn_aims := sn.laser != null and sn.laser.visible
	_altar_tick(gm, en, pl, g, pr, w, cam, 1.5); var lance := float(fk.dealt.get("lance", 0.0))
	check("a brimstone sniper: a red line on you while it aims (1.8 s), then the lance (50, and it knocks you back)", sn_aims and absf(lance - Hellfolk.LANCE.dmg) < 1.0, [sn_aims, lance])
	all_off.call(); pl.reset(0.0, -14.0, PI); pl.pos.y = Caldera.MID_Y; pl.hp = Player.MAX_HP
	var wd := _altar_demon(en, "dm_warden", Vector3(0.0, Caldera.MID_Y, 6.0), PI); en.alarm(wd); wd.k.cd2 = 0.0; wd.k.cd = 9.0
	var d0 := pl.pos.distance_to(wd.pos); _altar_tick(gm, en, pl, g, pr, w, cam, 2.0); var hook := [int(fk.sent.get("hook", 0)), float(fk.dealt.get("hook", 0.0)), pl.pos.distance_to(wd.pos) < d0 - 4.0]
	wd.k.cd = 0.0; pl.pos = wd.pos + Vector3(0, 0, -2.0); pl.vel = Vector3.ZERO; _altar_tick(gm, en, pl, g, pr, w, cam, 1.2); var slam := float(fk.dealt.get("slam", 0.0))
	check("a chain warden (the elite): heavy plates (a shot to the body does three quarters); its hook from afar, a red line on you first, drags you in to it (30); close in, the slam of its mace (55, thrown out)",
		absf(float(wd.parts[1].mult) - Hellfolk.ARMOUR) < 1e-6 and int(hook[0]) >= 1 and absf(float(hook[1]) - Hellfolk.HOOK.dmg) < 1.0 and hook[2] and absf(slam - Hellfolk.SLAM.dmg) < 1.0, [hook, slam])
	# ---- the alchemist's bomb: the gun solo's throwable in stage 6 (6-B's alone now that 6-1 is the swap mode) ----
	all_off.call(); pr.clear(); pl.reset(0.0, -14.0, PI); pl.pos.y = Caldera.MID_Y; pl.hp = Player.MAX_HP; pl.invuln = 0.0; pl.update(0.0, cam, 0.0); gm.flask_cd = 0.0
	var fl_hit := _altar_demon(en, "dm_sniper", Vector3(0.0, Caldera.MID_Y, 2.0), PI); var fl_side := _altar_demon(en, "dm_adept", Vector3(4.0, Caldera.MID_Y, 2.0), PI)
	var fl_far := _altar_demon(en, "dm_guard", Vector3(-9.0, Caldera.MID_Y, 2.0), PI)
	for e: Enemies.Foe in [fl_hit, fl_side, fl_far]: e.T = e.T.duplicate(); e.T.sight = 0.0   # (they only stand there)
	var fl_first := gm.throw_flask(); var fl_cd := gm.flask_cd; var fl_again := gm.throw_flask(); var fl_n: int = pr.list.size()
	_altar_tick(gm, en, pl, g, pr, w, cam, 2.0)
	var fl_got := [fl_hit.alive, fl_side.alive and fl_side.hp < fl_side.max_hp, fl_far.hp == fl_far.max_hp, pl.hp == Player.MAX_HP, pr.list.is_empty()]
	all_off.call()
	_altar_tick(gm, en, pl, g, pr, w, cam, 9.5); var fl_wait := gm.throw_flask(); _altar_tick(gm, en, pl, g, pr, w, cam, 0.6); var fl_ready := gm.flask_cd == 0.0 and gm.throw_flask()
	var fl_chip := Hud.new()._items(false, gm); var fl_chip_t := Hud.new()._items(true, gm); gm.flask_cd = 0.0; var fl_chip_r := Hud.new()._items(false, gm); pr.clear()
	gm.begin(1); var fl_s1 := [gm.has_flask(), gm.throw_flask(), Hud.new()._items(false, gm).size()]
	gm.begin(10); var fl_s61 := [gm.rm != null and gm.rm.mode is ModeSwap, gm.has_flask(), gm.throw_flask()]
	check("the alchemist's bomb (6-B on your own, with your guns): thrown the way you look, it bursts on what it meets: 240 falling off over 5 m (the demon it hit is down, one 4 m off is hurt, one 9 m off is not, you are not); the next is ready 12 seconds after a throw, and your screen says so; none on stage 1, nor in 6-1's swap mode",
		fl_first and fl_cd == Game.FLASK.cd and Game.FLASK.cd == 12.0 and not fl_again and fl_n == 1 and fl_got == [false, true, true, true, true] and not fl_wait and fl_ready
		and fl_chip.any(func(c): return str(c[0]).begins_with("연금술 폭탄") and str(c[0]).ends_with("초")) and fl_chip_r.any(func(c): return c[0] == "연금술 폭탄 · G") and fl_chip_t.size() == fl_chip.size()
		and fl_s1 == [false, false, 0] and fl_s61 == [true, false, false], [fl_first, fl_cd, fl_again, fl_got, fl_wait, fl_ready, fl_chip, fl_s1, fl_s61])
	# ---- the inquisitor, the tide, the clear ----
	all_off.call(); gm.begin(16); A = w.altar
	var inq: Enemies.Foe = gm.boss; Store.save.money = 0; var owned0: int = (Store.save.owned as Array).size()
	var inq_cards: Array = []; gm.on_card = func(t: String, c: Color, at: Vector3, h: float) -> void: inq_cards.push_back([t, c, at, h])
	pl.reset(0.0, 30.0, 0.0); pl.pos.y = Caldera.MID_Y; _altar_tick(gm, en, pl, g, pr, w, cam, 1.0); var calm := not bool(inq.k.get("roused", false)) and inq_cards.is_empty()
	pl.pos = Vector3(-12.0, Caldera.GAL_Y, -49.0); Store.settings.dev = true; Store.settings.god = true
	_altar_tick(gm, en, pl, g, pr, w, cam, 1.5); var roused := bool(inq.k.get("roused", false))
	var inq_card: bool = inq_cards.size() == 1 and str(inq_cards[0][0]) == "심연의 고문관" and inq_cards[0][1] == Hellfolk.CARD_COL and (inq_cards[0][2] as Vector3).distance_to(inq.pos) < 3.0 and absf(float(inq_cards[0][3]) - float(Folk.KINDS.inquisitor.h)) < 1e-6
	var sent1 := int(fk.sent.get("fan", 0)) + int(fk.sent.get("judge", 0)) + int(fk.sent.get("rune", 0)); var perch1 := inq.pos
	en.damage(inq, inq.max_hp * 0.45, inq.pos + Vector3(0, 1.5, 0), Vector3.FORWARD, false); _altar_tick(gm, en, pl, g, pr, w, cam, 9.0)
	var p2 := [int(inq.k.phase), en.list.filter(func(e): return e.extra and e.type == "dm_imp").size() > 0, int(fk.sent.get("fan", 0)) + int(fk.sent.get("judge", 0)) + int(fk.sent.get("rune", 0)) > sent1, inq.pos.distance_to(perch1) > 3.0]
	var extra_pay := int(Store.save.money)
	for e in en.list.duplicate():
		if e.extra: en.damage(e, 1e6, e.pos, Vector3.UP, false)
	var extra_free := int(Store.save.money) == extra_pay and gm.kills == 0
	en.damage(inq, inq.max_hp * 0.3, inq.pos + Vector3(0, 1.5, 0), Vector3.FORWARD, false); _altar_tick(gm, en, pl, g, pr, w, cam, 5.0)
	var p3 := [int(inq.k.phase), absf(inq.pos.y - Caldera.MID_Y) < 0.3 and Vector2(inq.pos.x, inq.pos.z).length() < Caldera.DAIS_A, A.tide_on, absf(A.lava_y - Caldera.TIDE_Y) < 0.01]
	var fl_ok: bool = A.floats.all(func(f): return bool(f.up)) and A.floats.all(func(f): var m := Caldera.at_deg(float(f.deg), 21.0, 0.0); return absf(Phys.ground_at(m.x, 8.0, m.z, 0.3) - Caldera.MID_Y) < 0.01)
	var st_under: bool = A.stones.all(func(s0): return float(s0.top) < A.lava_y)
	check("the inquisitor looks down from the north gallery till you come near (or wound him, or the tide comes); then lances and brands; at 60% he steps from perch to perch with fans of fire and calls imps (they count and pay for nothing); at 30% he calls the tide and comes down on to the sanctum",
		calm and roused and p2 == [2, true, true, true] and extra_free and p3 == [3, true, true, true], [calm, roused, p2, extra_free, p3])
	check("as he wakes his name is shown big over a look at him (Game.boss_card: once, with where he stands and his height), not again as he goes on", inq_card and inq_cards.size() == 1, inq_cards.map(func(q): return q[0]))
	gm.on_card = Callable()
	check("the magma tide: the lava rises (to 1.85 m) over the trench's stones, and four floating slabs of obsidian come up out of it on the diagonals between the sanctum and the ring, stood on at 7 m", fl_ok and st_under and A.floats.size() == 4, [fl_ok, st_under])
	Store.settings.dev = false; Store.settings.god = false
	en.damage(inq, inq.hp + 10.0, inq.pos + Vector3(0, 1.5, 0), Vector3.FORWARD, false)
	var fall := [gm.boss == null, lt.pending() != null, int(Store.save.money), gm.ended]
	var left := en.list.filter(func(e): return e.alive and not e.extra).size()
	for e in en.list.duplicate():
		if e.alive and not e.extra: en.damage(e, e.hp + 10.0, e.pos, Vector3.FORWARD, false)
	var potions: int = lt.list.size(); var waits: bool = not gm.ended and gm._chest_wait
	for c in lt.chests: c.open = true
	gm.open_chest(); _altar_tick(gm, en, pl, g, pr, w, cam, Game.PARTY + 0.5, lt)
	check("the inquisitor down: 80,000, his chest where he fell; the stage is won once all 38 are down and the chest is open (6-B cleared, a gun for good); every third demon down left a health potion where it fell",
		fall == [true, true, 80000, false] and left == 37 and waits and gm.ended and gm.result == "clear" and (Store.save.cleared as Array).has(16) and (Store.save.owned as Array).size() == owned0 + 1 and potions >= 10, [fall, left, waits, gm.result, potions])
	# ---- its screens ----
	gm.begin(16)
	var tmB := TacMap.new(); tmB.game = gm; tmB.cam = cam; tmB.f_mono = SystemFont.new(); tmB.f_bold = SystemFont.new(); tmB.setup(16)
	var rcB := MapRec.new(); tmB.draw(rcB, Vector2(600, 600)); var legB: Array = tmB.legend(true).map(func(it): return str(it[1]))
	check("its map: drawn round, the three tiers named, the gates, the start and the inquisitor marked, a mark for each of the 38; the legend names the five kinds, the boss, the gates, the chains, the hellfire rings, the cooling circle and the troughs",
		rcB.dots() == 38 and ["상층 · 감시 회랑", "중층 · 심연 제단", "하층 · 유황 협곡", "차원문", "고문관", "시작 · 서쪽 용광로", "N ↑", "20m"].all(func(t): return rcB.texts.has(t))
		and ["흑요석 임프 · 날아다님", "악마 경비병", "혈월 주술사", "유황 저격병 · 회랑과 첨탑", "사슬 감시자 · 정예", "보스 · 심연의 고문관", "혈약의 차원문 · 체력 35로 회랑까지"].all(func(t): return legB.has(t)), [rcB.dots(), legB])
	check("its briefing: alone with your guns (총을 든 나 혼자); the three team battles on the caldera named and coming in the next update; the boss line says where the inquisitor is",
		Ui.ALTAR_MODES.size() == 4 and Ui.ALTAR_MODES[0][0] == "solo" and gm.boss_msg.contains("심연의 고문관") and gm.boss_msg.contains("북쪽 감시 회랑"), gm.boss_msg)
	var snd_bad := []; var snd_re := RegEx.new(); snd_re.compile("Snd\\.play\\(\"([a-z_0-9]+)\"")
	for path: String in ["res://scripts/caldera.gd", "res://scripts/hellfolk.gd"]:
		for m9: RegExMatch in snd_re.search_all(FileAccess.get_file_as_string(path)):
			if not ResourceLoader.exists("res://sounds/%s.wav" % m9.get_string(1)): snd_bad.push_back(m9.get_string(1))
	check("every sound the caldera and its demons play is there", snd_bad.is_empty(), snd_bad)
	fk.clear(); pr.clear(); Store.save = save0; Store.settings.dev = false; Store.settings.god = false; randomize()
	gm.begin(1)

func _reward_card(gm: Game, en: Enemies, pl: Player) -> void:
	var keep: Dictionary = (Store.save as Dictionary).duplicate(true); var keep_feed: Callable = gm.feed
	var M := HudMain.new(); M.f_title = load("res://fonts/blackhansans_BlackHanSans-Regular.ttf"); M.f_bold = load("res://fonts/ibmplexsanskr_IBMPlexSansKR-SemiBold.ttf"); M.f_mono = load("res://fonts/ibmplexmono_IBMPlexMono-SemiBold.ttf")
	var R := Reward.new(); R.m = M; add_child(R); Snd.keep_log = true; Snd.played.clear()
	R.start("sniper", Vector2(1280, 720)); R.update(0.8); var rec := DrawRec.new(); R.draw(rec)
	var W: Dictionary = Weapons.LIST.sniper
	check("a boss's chest's new gun is shown big: a card with 새 총 획득! on its ribbon, the gun's name in large letters and its model and kind, the gun itself turning in it (only that one, without the hands), confetti and fireworks, and a fanfare",
		R.on() and rec.has("새 총 획득!") and rec.has(str(W.name)) and rec.has("%s · %s" % [W.model, W.cls]) and rec.tex_of(R.vp.get_texture()) == 1 and rec.texts.any(func(q): return q[0] == W.name and int(q[2]) >= 60)
		and (R.models.models.sniper.g as Node3D).visible and not (R.models.models.rifle.g as Node3D).visible and not R.models.models.sniper.hands.any(func(h): return (h as Node3D).visible)
		and R.bits.size() == 180 and R.booms.size() == 7 and rec.polys > 120 and rec.lines > 30 and Snd.played.has("reward_fanfare") and ResourceLoader.exists("res://sounds/reward_fanfare.wav"),
		[rec.texts.map(func(q): return q[0]).slice(0, 8), R.bits.size(), R.booms.size(), rec.polys, rec.lines])
	var crs: Array = [Vector2(1280, 720), Vector2(2400, 1080), Vector2(960, 432), Vector2(1920, 1080)].map(func(sz: Vector2) -> Array: return [sz, Reward.card_rect(sz)])
	check("its card lies across the upper middle of any screen, above the crosshair (the middle stays clear to shoot), as big for the screen's height on a computer as on a phone",
		crs.all(func(q: Array) -> bool: var sz: Vector2 = q[0]; var cr: Rect2 = q[1]; return cr.position.y > 0.0 and cr.end.y < sz.y * 0.5 and cr.position.x >= 0.0 and cr.end.x <= sz.x and cr.size.y >= sz.y * 0.4 and absf(cr.get_center().x - sz.x / 2.0) < 1.0), crs)
	R.update(Reward.LONG); check("and it is gone after its time (Reward.LONG, which the game waits for: Game.PARTY)", not R.on() and R.bits.is_empty() and Reward.LONG == Game.PARTY)
	R.queue_free()
	# the game: it tells the screen, says it in the kill lines and on the result sheet, and the stage waits for it
	Store.save = Store.save0(); gm.begin(1); var told := []; var lines := []
	gm.on_reward = func(id: String) -> void: told.push_back(id)
	gm.feed = func(t: String, _p := 0, _r := false) -> void: lines.push_back(t)
	gm.open_chest(); var won: String = told[0] if told.size() == 1 else ""
	check("the chest's gun: the game hands it to the screen to show big (not the old banner), says it in the kill lines, and keeps it for the result sheet",
		won != "" and Store.save.owned.has(won) and str(gm.stats.get("prize", "")) == won and gm.party_t == Game.PARTY and lines.any(func(t): return str(t).contains("새 총") and str(t).contains(str(Weapons.LIST[won].name))), [told, lines])
	for e in en.list: e.alive = false
	gm.finish(); var held: bool = not gm.ended and gm._chest_wait
	for i in roundi(Game.PARTY / 0.1) - 3: gm.update(0.1)
	var still: bool = not gm.ended
	for i in 6: gm.update(0.1)
	check("the last enemy down while the card is on: the clear (its banner, the helicopter) waits until it has been seen", held and still and gm.ended and gm.result == "clear", [held, still, gm.ended])
	gm.on_reward = Callable(); gm.feed = keep_feed; Snd.keep_log = false; Store.save = keep; gm.begin(1)

func _plain_fights(gm: Game, _en: Enemies, pl: Player, _g: Guns, _pr: Proj, w: World, cam: Camera3D, _fxn: Fx, _lt) -> void:
	reset_test_state(); seed(621)
	Store.settings.realmRace = "orc"; Store.settings.realmBomb = "oil"
	gm.begin(11); var rm: Realm = gm.rm; var md: ModePlain = rm.mode; var kit: RealmKit = rm.kit; var me: Realm.Fighter = rm.me; var P: BannerPlain = w.plain
	rm.log_on = true
	var step := func(secs: float, dt := 1.0 / 60.0) -> void:   # (the battle as it is now: a lambda keeps what it was given, so it asks the game)
		var t := 0.0
		while t < secs - 1e-9: pl.update(dt, cam, 0.0); gm.rm.update(dt); w.plain.update(dt); t += dt
	var near_hall := func(p: Vector3, race: String, extra: float) -> bool: return Vector2(p.x - BannerPlain.at(race).x, p.z - BannerPlain.at(race).z).length() < float(BannerPlain.BODY[race][0]) + extra
	# ---- the map ----
	var corners_ok := true
	for r: String in Races.ORDER:
		var c := BannerPlain.at(r)
		if absf(absf(c.x) - 50.0) > 0.01 or absf(absf(c.z) - 50.0) > 0.01: corners_ok = false
	var spots_ok := BannerPlain.at("elf").x < 0 and BannerPlain.at("elf").z < 0 and BannerPlain.at("dwarf").x > 0 and BannerPlain.at("dwarf").z < 0 and BannerPlain.at("orc").x < 0 and BannerPlain.at("orc").z > 0 and BannerPlain.at("demon").x > 0 and BannerPlain.at("demon").z > 0
	var walled := Phys.collide_at(73.0, 0.05, 0.0, 0.4, 1.8) != null and Phys.collide_at(0.0, 0.05, -73.0, 0.4, 1.8) != null and Phys.collide_at(0.0, 0.05, -30.0, 0.4, 1.8) == null
	var boxed := true
	for r: String in Races.ORDER:
		var bx: Array = P.halls[r].boxes
		if bx.is_empty() or not bx.all(func(b): return is_same((b as Phys.Box).ref, md.halls[r])): boxed = false
	var way: Array = rm.ai.route(BannerPlain.spots("orc")[1], BannerPlain.spots("dwarf")[1])
	check("6-2's map: a square of grass 144 m a side inside cliffs (you are stopped at 72 m), a landmark in each corner 50 m out both ways (the elves' north-west, the dwarves' north-east, the orcs' south-west, the demons' south-east), each landmark's boxes carrying it, groves and boulders for cover, and waypoints over the open ground with a way across",
		corners_ok and spots_ok and walled and boxed and rm.ai.nodes.size() > 150 and way.size() >= 2 and P.trees.size() > 20 and P.rocks.size() >= 20, [corners_ok, spots_ok, walled, boxed, rm.ai.nodes.size(), way.size(), P.trees.size(), P.rocks.size()])
	# ---- who stands on it first ----
	var lone: bool = rm.all.size() == 1 and me.race == "orc" and md.mine == "orc" and md.halls.orc.team == "us" and ["elf", "dwarf", "demon"].all(func(r): return md.halls[r].team == "them")
	var at_home: bool = near_hall.call(me.pos, "orc", 12.0)
	var prep0 := md.phase == "prep" and absf(md.phase_t - ModePlain.PREP) < 0.5 and md.altar_ok() and md.held(me)
	step.call(ModePlain.PREP + 0.2)
	var fighting := md.phase == "fight"
	step.call(8.0)
	var first := {}
	for r: String in Races.ORDER: first[r] = md.of(r).size()
	var roles_first: Array = md.of("elf").map(func(f): return md.role[f.id])
	var hardy: bool = md.of("dwarf").all(func(f): return absf(f.max_hp - float(Races.R.dwarf.hp) * ModePlain.HARDY) < 0.01)
	var teams: bool = md.of("orc").all(func(f): return f.team == "us") and md.of("demon").all(func(f): return f.team == "them")
	check("6-2 begins with you alone at your own people's landmark with ten seconds to get ready (the rune altar open, no blows), then each landmark summons one of its people before its door: yours an ally, the other three foes, each the first of his to keep watch at home; the summoned three quarters as hardy as in a battle of five",
		lone and at_home and prep0 and fighting and first == {"elf": 1, "dwarf": 1, "orc": 1, "demon": 1} and roles_first == ["guard"] and hardy and teams and rm.all.size() == 5, [lone, at_home, prep0, fighting, first, roles_first, hardy, teams, rm.all.size()])
	# ---- the caps and the parts they play ----
	for i in 5:
		for r: String in Races.ORDER: md.summon(r)
	var capped: bool = Races.ORDER.all(func(r): return md.of(r).size() == 3)
	var their_roles: Array = md.of("dwarf").map(func(f): return md.role[f.id]); their_roles.sort()
	var our_roles: Array = md.of("orc").map(func(f): return md.role[f.id]); our_roles.sort()
	check("each landmark has no more than three of its own standing at once: of theirs two keep watch at home and the third raids; of yours one keeps watch and the other two go out",
		capped and their_roles == ["guard", "guard", "raid"] and our_roles == ["guard", "raid", "raid"], [their_roles, our_roles])
	rm.ai_off = true   # (from here the others stand still: the checks move them)
	for r: String in Races.ORDER: md.next[r] = 999.0
	var raider: Realm.Fighter = md.of("dwarf").filter(func(f): return md.role[f.id] == "raid")[0]
	var gr := md.goal(raider)
	var pusher: Realm.Fighter = md.of("orc").filter(func(f): return md.role[f.id] == "raid")[0]
	var keep_me := me.pos; me.pos = BannerPlain.at("elf") + Vector3(20, 0, 30)   # (you nearest the elves' spire)
	var gp := md.goal(pusher); me.pos = keep_me
	var guard: Realm.Fighter = md.of("demon").filter(func(f): return md.role[f.id] == "guard")[0]
	var gg := md.goal(guard)
	var raider_at := raider.pos; raider.pos = BannerPlain.at("dwarf") + Vector3(-30, 0, 20); md._hit_t["dwarf"] = 0.5
	var gb := md.goal(raider); md._hit_t["dwarf"] = 99.0; raider.pos = raider_at
	check("where they go: a raider of theirs to your landmark (it is his prize), yours to theirs nearest you, a guard about his own; a raider within 55 m of home goes back to it when it is struck",
		near_hall.call(gr.at, "orc", 16.0) and is_same(md.prize(raider), md.halls.orc) and near_hall.call(gp.at, "elf", 16.0) and is_same(md.prize(pusher), md.halls.elf) and near_hall.call(gg.at, "demon", 8.0) and md.prize(guard) == null and near_hall.call(gb.at, "dwarf", 8.0),
		[gr.at, gp.at, gg.at, gb.at])
	# ---- blows on a landmark, and on you ----
	var dw: Dictionary = md.halls.dwarf; dw.hp = ModePlain.HP; md._last_hp.dwarf = ModePlain.HP
	var a0 := kit.hurt_thing(dw, 100.0, "physical", me); var a1 := kit.hurt_thing(dw, 100.0, "physical", pusher)
	var fixed_inv := me.inv; me.inv = 0.0; var hero := rm.hurt(me, 100.0, "physical", raider); me.hp = me.max_hp; me.inv = fixed_inv
	# a bolt at the forge's west wall: what meets its boxes meets it
	rm.become(me, "elf"); rm.mend(me); dw.hp = ModePlain.HP
	me.pos = Vector3(BannerPlain.at("dwarf").x - 6.0 - 18.0, 0.0, BannerPlain.at("dwarf").z); me.aim = Vector3(1, 0, 0); me.yaw = -PI / 2.0
	var bolt_t := 0.0
	while bolt_t < 0.6: kit.act(me, {"fire": true}, 1.0 / 60.0); kit.step(1.0 / 60.0); bolt_t += 1.0 / 60.0
	while bolt_t < 1.2: kit.act(me, {}, 1.0 / 60.0); kit.step(1.0 / 60.0); bolt_t += 1.0 / 60.0   # (the last bolts land)
	var by_bolt := ModePlain.HP - float(dw.hp)
	rm.become(me, "orc"); rm.mend(me)
	check("a blow on a landmark: yours counts in full, one of the summoned's a fifth (walls, not flesh); no element bites it the harder; a bolt that meets its walls strikes it (its boxes are its body); the summoned strike you, the plain's hero, 55% as hard",
		is_equal_approx(a0, 100.0) and is_equal_approx(a1, 100.0 * ModePlain.TROOPS) and is_equal_approx(hero, 100.0 * ModePlain.HERO) and by_bolt > 30.0, [a0, a1, hero, by_bolt])
	# ---- a landmark left alone mends ----
	dw.hp = 3000.0; md._last_hp.dwarf = 3000.0; md._hit_t.dwarf = 0.0
	step.call(ModePlain.MEND_WAIT - 1.0); var still := float(dw.hp)
	step.call(3.0); var mended := float(dw.hp)
	check("a landmark unstruck for eight seconds mends 10 a second (not before)", absf(still - 3000.0) < 0.01 and mended > 3005.0 and mended < 3025.0, [still, mended])
	# ---- a landmark broken ----
	var n_boxes := Phys.colliders.size(); var dwarf_men: Array = md.of("dwarf"); var sh0 := me.shards; dw.hp = 1.0
	kit.hurt_thing(dw, 50.0, "physical", me)
	var fell: bool = P.halls.dwarf.fallen and not md.standing("dwarf") and Phys.colliders.size() < n_boxes and (P.halls.dwarf.ruin_boxes as Array).size() > 0
	var hunting: bool = dwarf_men.all(func(f): return md.role[f.id] == "hunt")
	var paid := me.shards - sh0 == int(ModePlain.SHARDS.hall)
	md.next.dwarf = 0.01; var w0: int = md.waves.dwarf; step.call(0.5); var no_more: bool = md.waves.dwarf == w0
	step.call(3.0); var sunk: bool = not (P.halls.dwarf.node as Node3D).visible and (P.halls.dwarf.ruin as Node3D).visible
	var stage3 := md.music_stage() == 3 and md.music_set() == "rp"
	check("a landmark broken: its boxes go and its ruin's come, it sinks into its dust and its ruin is left; it summons no more, what it had summoned comes for you, you have 250 shards for it, and the music climbs a step",
		fell and hunting and paid and no_more and sunk and stage3, [fell, hunting, paid, no_more, sunk, md.music_stage()])
	# ---- the fallen summoned leave the field ----
	var foe: Realm.Fighter = md.of("elf")[0]; var n0 := rm.all.size(); var sh1 := me.shards
	rm.slay(foe, me); var stays := rm.all.size() == n0 and rm.all.has(foe)
	step.call(ModePlain.GONE + 0.2); var gone_later: bool = rm.all.size() == n0 - 1 and not rm.all.has(foe) and foe.body.is_empty()
	check("one of the summoned fallen is taken off the field (his body too) once he has gone to dust, two and a half seconds after; and you have 50 shards for him",
		stays and gone_later and me.shards - sh1 == int(ModePlain.SHARDS.kill), [stays, gone_later, me.shards - sh1])
	# ---- the screens ----
	var H := md.hud()
	var hud_ok: bool = (H.halls as Array).size() == 4 and not bool(H.roster) and (H.halls as Array).filter(func(q): return bool(q.mine)).size() == 1 and str(H.title).begins_with("네 깃발 평원")
	check("6-2's screen: the four landmarks at the top (yours marked, a broken one crossed out) with no rosters; the map's four marks (yours blue), the view's marks on theirs still standing; the battle's own music",
		hud_ok and md.tac().size() == 4 and str(md.tac()[2].c) == "5f9cff" and md.marks().size() == 2 and TacMap.half_of(11) == BannerPlain.HALF, [H, md.marks().size()])
	# ---- falling, coming back, and the end of it ----
	reset_test_state(); Store.settings.realmRace = "demon"; gm.begin(11); rm = gm.rm; md = rm.mode; kit = rm.kit; me = rm.me; P = w.plain; rm.ai_off = true; md.set_phase("fight")
	for r: String in Races.ORDER: md.next[r] = 999.0
	md.summon("orc"); var orc_foe: Realm.Fighter = md.of("orc")[0]
	me.inv = 0.0; rm.slay(me, orc_foe); var will_back := me.back_t > ModePlain.BACK - 0.1
	step.call(ModePlain.BACK + 0.3); var came_back: bool = me.alive and near_hall.call(me.pos, "demon", 12.0)
	var mh: Dictionary = md.halls.demon; mh.hp = 1.0; kit.hurt_thing(mh, 10.0, "physical", orc_foe)
	var alive_still := md.outcome == "" and me.alive and not md.standing("demon")
	me.inv = 0.0; rm.slay(me, orc_foe); var no_back := me.back_t < 0.0
	step.call(0.2); var lost := md.outcome == "lost"; step.call(ModePlain.OVER + 0.2)
	check("falling while your landmark stands, you are back before it in 8 s; once it is down you fight on, but a fall is the end: the battle lost, nothing cleared",
		will_back and came_back and alive_still and no_back and lost and gm.ended and gm.result == "lost" and not Store.save.cleared.has(11), [will_back, came_back, alive_still, no_back, lost, gm.ended, gm.result])
	# ---- the plain taken, and who took it ----
	reset_test_state(); Store.settings.realmRace = "elf"; Store.save.cleared = [10]
	var take := func() -> Array:
		gm.begin(11); rm = gm.rm; md = rm.mode; kit = rm.kit; me = rm.me; P = w.plain; rm.ai_off = true; md.set_phase("fight")
		for r: String in Races.ORDER: md.next[r] = 999.0
		var theirs: Array = Races.ORDER.filter(func(r): return r != md.mine)
		for r: String in theirs: md.summon(r)
		var m0: int = Store.save.money
		for r: String in theirs: var th: Dictionary = md.halls[r]; th.hp = 1.0; kit.hurt_thing(th, 10.0, "physical", me)
		var waiting := md.outcome == "" and md.foes_left() > 0
		for f: Realm.Fighter in rm.all.duplicate():
			if f.team == "them" and f.alive: f.inv = 0.0; rm.slay(f, me)   # (past the two seconds no blow touches one just summoned)
		step.call(0.2); var decided := md.outcome == "won" and md.phase == "over"
		step.call(ModePlain.OVER + 0.2)
		return [waiting, decided, gm.ended and gm.result == "clear", Store.save.money - m0]
	var t1: Array = take.call(); var first_elf: bool = Store.save.cleared.has(11) and Store.save.best.has("t11elf") and Store.next_stages(11) == [13]   # (6-A opens after it; 6-3 is still to come)
	var t2: Array = take.call()
	Store.settings.realmRace = "orc"; var t3: Array = take.call()
	var by := ModePlain.cleared_by()
	check("the plain is taken when every landmark of theirs is broken and every one of theirs has fallen: the stage cleared (6-A opens next) and the record kept for the people you took it with; a first win with each people pays 100,000 (again with the same people, nothing), and the menu knows which peoples have taken it",
		t1[0] and t1[1] and t1[2] and int(t1[3]) == 50000 * Store.PAY and first_elf and t2[2] and int(t2[3]) == 0 and t3[2] and int(t3[3]) == 50000 * Store.PAY and by.keys() == ["elf", "orc"], [t1, t2, t3, by])
	# ---- the menu and the briefing ----
	var fu := Ui.new(); fu.game = gm
	fu.f_title = load("res://fonts/blackhansans_BlackHanSans-Regular.ttf"); fu.f_body = load("res://fonts/ibmplexsanskr_IBMPlexSansKR-Regular.ttf")
	fu.f_bold = load("res://fonts/ibmplexsanskr_IBMPlexSansKR-SemiBold.ttf"); fu.f_mono = load("res://fonts/ibmplexmono_IBMPlexMono-SemiBold.ttf")
	add_child(fu); fu._build_brief(); fu._build_loadout(); fu._build_shop(); fu._build_over(); fu._build_dialog()
	fu.tac = TacMap.new(); fu.tac.game = gm; fu.tac.f_mono = fu.f_mono; fu.tac.f_bold = fu.f_bold
	var status: Array = fu._status(11)
	Store.settings.realmRace = "dwarf"; fu.open_brief(11)
	var picks: Array = []; var stack: Array = [fu.br_modes]
	while not stack.is_empty():
		var nd: Node = stack.pop_back()
		if nd.has_meta("pick"): picks.push_back(str(nd.get_meta("pick")))
		stack.append_array(nd.get_children())
	var title: String = fu.br_title.text; var gear: String = fu.br_gear.text
	fu.queue_free()
	check("the stage board counts the peoples that have taken 6-2 (클리어 · 종족 2/4); its briefing has your people and your bomb to pick, no modes, and says which people you go out as",
		status == ["done", "클리어 · 종족 2/4"] and Races.ORDER.all(func(r): return picks.has(r)) and Races.BOMBS.all(func(b): return picks.has(b)) and not picks.has("sanctum") and not picks.has("solo")
		and title == "네 깃발 평원 · 드워프로 출전" and gear.contains("우리 건물 곁"), [status, picks, title])
	var snd_ok := true
	for nm: String in ["rm_summon_elf", "rm_summon_dwarf", "rm_summon_orc", "rm_summon_demon", "rm_hall_hit", "rm_hall_fall", "rm_hall_alarm"]:
		if not ResourceLoader.exists("res://sounds/%s.wav" % nm): snd_ok = false
	check("6-2's own sounds are there: each landmark's summoning (a harp's run, the anvil, the war horn, the rift's roar), a landmark struck, falling, and yours under attack", snd_ok)
	gm.begin(1)


## 6-A (scripts/demonroad.gd, fiends.gd, mode_raid.gd): the road and its seals, the party of four and the switching between
## them, the shared comebacks, the camp, the lava, Karnok's and Baal's tricks, the rank, the end, and the screens
## 6-A's spoils (the boss raid paper's second part): what a won raid gives by rank and difficulty, the difficulties
## themselves, the four legendary relics at work in the raid (and nowhere else), the mythic looks, the workshop, the screens
## a mesh painted somewhere in this screen colour
func _has_col(mesh: Mesh, hex: String) -> bool:
	if mesh == null: return false
	var want := Color(hex)
	for si in mesh.get_surface_count():
		var cols: PackedColorArray = mesh.surface_get_arrays(si)[Mesh.ARRAY_COLOR]
		for c in cols:
			if absf(c.r - want.r) + absf(c.g - want.g) + absf(c.b - want.b) < 0.02: return true
	return false

## the art paper's looks: each people's weapon in your hands with its moving parts and the gauges on it, the rune
## dagger's parry, the bombs, the bodies at their own sizes
## 6-B's team battles on the caldera: the sanctum and the siege with 6-1's rules, the caldera's places, its ways for the
## others, and what it does to everyone in the fight
func _caldera_team(gm: Game, en: Enemies, pl: Player, g: Guns, pr: Proj, w: World, cam: Camera3D) -> void:
	reset_test_state(); seed(1616)
	var save0: Dictionary = Store.save
	Store.settings.altarMode = "plain"; var plain_on := Realm.picked_altar() == "plain"
	Store.settings.altarMode = "sanctum"; Store.settings.realmRace = "demon"; Store.settings.realmBomb = "oil"
	gm.begin(16); var rm: Realm = gm.rm; var A: Caldera = w.altar; var ai: RealmAI = rm.ai
	check("6-B's briefing opens the sanctum, the siege and the building summon battle on the caldera; a team battle there is five a side with 6-1's rules and no demons at their posts, the inquisitor none",
		plain_on and rm != null and rm.mode is ModeSanctumCaldera and rm.altar == A and rm.all.size() == 10 and rm.team_of("us").size() == 5 and en.list.is_empty() and gm.boss == null
		and rm.mode.record_key() == "t16sa" and rm.mode.bonus() == 30000 * Store.PAY and rm.mode.music_set() == "rt", [rm.all.size(), en.list.size()])
	var md: ModeSanctumCaldera = rm.mode; var me: Realm.Fighter = rm.me
	rm.ai_off = true; rm.log_on = true; rm.look.base_shield(false)
	var step := func(secs: float, dt := 1.0 / 60.0) -> void:
		var t := 0.0
		while t < secs - 1e-9: pl.update(dt, cam, 0.0); A.update(dt, pl); rm.update(dt); t += dt
	var foe := func(race: String) -> Realm.Fighter:
		for f: Realm.Fighter in rm.all:
			if f.team == "them" and f.race == race: return f
		return null
	var park := func() -> void:   # everyone whole and out of the way on the two terraces, you on the west one
		rm.kit.clear(); rm.log.clear(); var i := 0
		for f: Realm.Fighter in rm.all:
			rm.mend(f); f.inv = 0.0; f.brain.clear()
			var b: Vector3 = md.base_of(f.team); f.pos = b + Vector3(0, 0, (i % 5 - 2) * 1.6); f.vel = Vector3.ZERO; i += 1
		pl.reset(me.pos.x, me.pos.z, 0.0); pl.pos = me.pos
	# ---- the bases, the ways ----
	var tw: Vector3 = Caldera.TERRACE.w; var te: Vector3 = Caldera.TERRACE.e
	var on_floor := absf(Phys.ground_at(tw.x, tw.y + 0.6, tw.z, 0.3) - Caldera.MID_Y) < 0.01 and absf(Phys.ground_at(te.x, te.y + 0.6, te.z, 0.3) - Caldera.MID_Y) < 0.01
	var door := CalderaField.walk_ok(Vector3(-43.5, 7.0, 0.0), Vector3(-30.8, 7.0, 0.0)); var side_shut := not CalderaField.walk_ok(Vector3(-44.0, 7.0, 6.6), Vector3(-38.0, 7.0, 7.6))
	check("each side's base is a terrace of obsidian behind its soul foundry (west yours, east theirs), floored at the middle ring's height, the foundry's narrow way the only way out of it (its outer door open through the ring's wall, the wall shut beside the foundry)",
		on_floor and door and side_shut and md.base_of("us") == tw and md.base_of("them") == te and A.terraces.size() == 2, [on_floor, door, side_shut])
	var reach := func(from: Vector3) -> Array:
		var s0: String = ai.nearest_node(from); var seen := {s0: true}; var open := [s0]
		while not open.is_empty():
			var c: String = open.pop_back()
			for ed: Array in ai.adj[c]:
				if not seen.has(ed[0]): seen[ed[0]] = true; open.push_back(ed[0])
		return [seen.size(), ai.nodes.size()]
	var rw: Array = reach.call(tw); var re: Array = reach.call(te)
	var ends := {}
	for q: Array in [["sanctum", Vector3(0, 7, 0)], ["the east base", te], ["ward A", Caldera.at_deg(290.0, 51.6, 14.0)], ["a lookout", Vector3(-41.3, 22.0, -30.0)], ["the trench", Caldera.at_deg(200.0, 21.5, 1.2)]]:
		var path: Array = ai.route(tw, q[1], true); ends[q[0]] = path.size() > 2 and (path[path.size() - 1] as Vector3).distance_to(q[1]) < 0.01
	var kinds := {}
	for k: String in ai.adj:
		for ed: Array in ai.adj[k]:
			if ed.size() > 2: kinds[ed[2]] = int(kinds.get(ed[2], 0)) + 1
	check("the others find their way about all three tiers: every waypoint reached from either base (the sanctum and its bridges, the ring's arcs, the foundries, the spires' stairs up to their lookouts, the gallery, the trench's stones), a way from the west base to each place; the chains climbed and slid, the gates stepped into",
		rw[0] == rw[1] and re[0] == re[1] and rw[1] > 300 and not ends.values().has(false) and int(kinds.get("climb", 0)) == 4 and int(kinds.get("slide", 0)) == 4 and int(kinds.get("port", 0)) == 2, [rw, re, ends, kinds])
	# ---- the sanctum ----
	park.call(); md.set_phase("fight"); md.gauge = {"us": 0.0, "them": 0.0}
	var dm: Realm.Fighter = rm.team_of("us")[1]; dm.pos = Vector3(1.0, Caldera.MID_Y, 0.5)
	step.call(2.0)
	check("the sanctum is the blood-moon dais in the middle, inside its horned pillars (not on a bridge, not in the trench under it): one of ours alone on it and our gauge fills, 1.25% a second",
		md.in_zone(Vector3(0, 7, 0)) and md.in_zone(Vector3(6.0, 7.0, 6.0)) and not md.in_zone(Vector3(0, 7, 10.5)) and not md.in_zone(Vector3(0, 1.2, 0)) and absf(float(md.gauge.us) - 2.5) < 0.1 and float(md.gauge.them) == 0.0, md.gauge)
	md.gauge.us = 49.95; step.call(0.2)
	var risen: bool = A.tide_on and absf(A.tide_time - ModeSanctumCaldera.TIDE_T) < 0.01; var behind: String = rm.resonant
	var back_us := md.back_time(dm); var back_them := md.back_time(foe.call("elf"))
	step.call(ModeSanctumCaldera.TIDE_T + 0.5)
	var no_stones := not ai.nodes.has("st_0") and ai.nodes.has("fl_45_0") and CalderaField.state_of(A) == 2
	check("at 50% the sanctum's mana resounds and the caldera answers: the magma tide (over twelve seconds; the trench's stones gone from the others' ways, the four floating slabs in them), and the side behind comes back in 5 s for 7",
		md.resonated and risen and behind == "them" and back_them == ModeSanctumCaldera.BACK_UP and back_us == ModeSanctum.BACK and no_stones and A.lava_y > Caldera.LOW_Y, [risen, behind, back_us, back_them, no_stones])
	md._won_round("us"); md._next(); step.call(0.1)
	check("a new round: the lava back down, the slabs sunk, the trench's stones in the others' ways again, the rune chains calm",
		md.round_n == 2 and not A.tide_on and A.lava_y == Caldera.LAVA_Y and ai.nodes.has("st_0") and not ai.nodes.has("fl_45_0") and A.pulse == 0.0, [md.round_n, A.tide_on])
	# ---- what the place does to everyone ----
	park.call(); md.set_phase("fight")
	var orc: Realm.Fighter = foe.call("orc"); orc.pos = Vector3(18.0, -0.3, 0.0); step.call(0.05)
	var lava_down := not orc.alive and rm.log.any(func(q): return q[0] == "lava" and int(q[1]) == orc.id)
	park.call(); md.set_phase("fight")
	var elf: Realm.Fighter = foe.call("elf"); var gn: Vector3 = Caldera.GATES.n; elf.pos = Vector3(gn.x, gn.y, gn.z); elf.hp = 100.0; elf.port_t = 0.0; step.call(0.05)
	var carried := elf.pos.distance_to(Caldera.GATE_TO.n) < 1.6 and absf(elf.hp - 65.0) < 0.5
	park.call(); md.set_phase("fight")
	var dw: Realm.Fighter = foe.call("dwarf"); var tq: Vector3 = A.troughs[0]; dw.pos = tq; dw.burn = 8.0; dw.burn_t = 4.0; step.call(0.05)
	var quenched := dw.burn_t <= 0.0
	check("whoever falls into the lava is gone (the paper's falls); a blood-pact gate takes 35 of one's health and sets him on the gallery over it; the foundry's quench trough puts out what burns on him",
		lava_down and carried and quenched, [lava_down, elf.pos, elf.hp, quenched])
	park.call(); md.set_phase("fight")
	var br: Dictionary = A.briars[0]; var mid_b: Vector3 = ((br.a as Vector3) + (br.b as Vector3)) * 0.5
	var dwarf2: Realm.Fighter = foe.call("dwarf"); dwarf2.pos = Vector3(mid_b.x, Caldera.MID_Y, mid_b.z); var hp0 := dwarf2.hp
	var dmn: Realm.Fighter = foe.call("demon"); dmn.pos = Vector3(mid_b.x, Caldera.MID_Y, mid_b.z + signf(mid_b.z) * 2.6); dmn.hp = 100.0   # (out of the briars' reach, within their six metres)
	step.call(1.0)
	check("the sanguine briars slow and cut whoever brushes them, and mend the demons by them",
		dwarf2.slows.has("briar") and dwarf2.hp < hp0 - 3.0 and dmn.hp > 102.0, [dwarf2.slows.keys(), hp0 - dwarf2.hp, dmn.hp])
	park.call(); md.set_phase("fight")
	var cac: Dictionary = {}
	for c: Dictionary in A.cacti:
		if (c.at as Vector3).y < 3.0 and float(c.t) <= 0.0: cac = c; break
	var shoved: Realm.Fighter = foe.call("orc"); var cat: Vector3 = cac.at; shoved.pos = Vector3(cat.x + 0.3, cat.y, cat.z); shoved.hp = 200.0
	var dwarf_me: Realm.Fighter = rm.team_of("us")[2]; shoved.hits[dwarf_me.id] = rm.clock; shoved.push = Vector3(-5.0, 0, 0)
	step.call(0.05)
	check("a glass-cactus a fighter is shoved into shatters on him: 40 to him, the one who sent him there the doer",
		float(cac.t) > 100.0 and absf(shoved.hp - 160.0) < 1.0 and rm.log.any(func(q): return q[0] == "hurt" and int(q[1]) == shoved.id and str(q[5]) == "cactus"), [cac.t, shoved.hp])
	park.call(); md.set_phase("fight")
	var ring: Dictionary = A.amps[0]; var n: Vector3 = ring.n
	var s := {"kind": "arrow", "vel": n * 100.0, "team": "us", "elem": "arcane"}
	rm.kit._through(s, (ring.at as Vector3) - n * 1.0, n * 2.0)
	var dmo: Realm.Fighter = rm.team_of("us")[3]; rm.become(dmo, "demon")
	var cools := []
	for at: Vector3 in [Vector3(0.0, Caldera.MID_Y, 0.0), Vector3(0.0, Caldera.MID_Y, 7.5)]:
		dmo.pos = at; dmo.heat = 60.0; dmo.idle_t = 9.0; dmo.seal_t = 0.0; rm.kit._staff(dmo, {}, 0.5); cools.push_back(60.0 - dmo.heat)
	check("a missile through one of the gallery's hellfire rings flies on as fire, a fifth faster; on the sanctum's cooling circle a demon's staff cools half as fast again",
		bool(s.get("hell", false)) and s.elem == "fire" and absf((s.vel as Vector3).length() - 120.0) < 0.1 and float(cools[1]) > 0.0 and absf(float(cools[0]) / float(cools[1]) - Caldera.COOL_K) < 0.01, [s, cools])
	park.call(); md.set_phase("fight")
	var cap: Dictionary = A.caps[0]; A.burst(cap); var cl: Dictionary = A.clouds[A.clouds.size() - 1]
	var hid: Realm.Fighter = foe.call("elf"); hid.pos = (cl.at as Vector3) - Vector3(0, 1.2, 0); hid.alive = true
	var far_seer: Realm.Fighter = rm.team_of("us")[1]; far_seer.pos = hid.pos + Vector3(9.0, 0, 0)
	var near_seer: Realm.Fighter = rm.team_of("us")[2]; near_seer.pos = hid.pos + Vector3(2.5, 0, 0)
	check("an ash-spore cap's cloud hides whoever stands in it from anyone four metres off or more (the elves' arcane sight blinded in it as in smoke); close by he is seen",
		not rm.kit.sees(far_seer, hid, 60.0) and rm.kit.in_smoke(hid.feet_mid()) and (rm.kit.sees(near_seer, hid, 60.0) or not Phys.line_of_sight(near_seer.eye_at(), hid.feet_mid())), [cl])
	park.call(); md.set_phase("fight")
	var bz: Dictionary = {}
	for b: Dictionary in A.braziers:
		if not bool(b.down): bz = b; break
	var by_ = rm.team_of("us")[0]; A.hit_at((bz.at as Vector3) + Vector3(0, 0.6, 0), by_)
	var fire_laid := rm.kit.fields.any(func(fd): return fd.kind == "fire" and fd.team == "us" and (fd.pos as Vector3).distance_to(bz.at) < 1.0)
	check("a brazier a missile strikes goes over, its fire out on the ground for five seconds: a fire field laid by whoever knocked it over (it burns his foes, and feeds a demon's kinship with fire)", bool(bz.down) and fire_laid, [bz.down, rm.kit.fields.size()])
	# ---- the others' feet: leaps, chains, the lava under a step ----
	park.call(); md.set_phase("fight")
	var lp: Realm.Fighter = foe.call("dwarf"); var st0: Dictionary = {}; var st1: Dictionary = {}
	for i in A.stones.size():   # two stones with a gap between them to be leapt
		for j in A.stones.size():
			if i == j: continue
			var p0: Vector3 = (A.stones[i].at as Vector3); var p1: Vector3 = (A.stones[j].at as Vector3)
			var gap := Vector2(p0.x - p1.x, p0.z - p1.z).length() - (float(A.stones[i].r) + float(A.stones[j].r)) * 0.92
			if gap > 1.6 and gap < 2.8 and absf(float(A.stones[i].top) - float(A.stones[j].top)) < 0.2 and st0.is_empty(): st0 = A.stones[i]; st1 = A.stones[j]
	var from := Vector3((st0.at as Vector3).x, float(st0.top), (st0.at as Vector3).z); var to := Vector3((st1.at as Vector3).x, float(st1.top), (st1.at as Vector3).z)
	var dirv := Vector3(to.x - from.x, 0, to.z - from.z).normalized()
	lp.pos = from; lp.grounded = true; lp.leaping = false; lp.brain = {"path": [to], "pi": 0}; var leapt := false
	for k in 60:   # (walking on toward it, till the lava is just ahead: then he leaps)
		leapt = CalderaField.leap(A, rm, lp)
		if leapt: break
		lp.pos += dirv * 0.05
	var t2 := 0.0
	while t2 < 1.5 and lp.leaping: rm.ai._fall(lp, 1.0 / 60.0); t2 += 1.0 / 60.0
	check("one of the others at a stone's edge with his next waypoint across the lava leaps it, as hard as sets him down on the far stone (the trench's stones are jumped between, not walked round)",
		leapt and not lp.leaping and Vector2(lp.pos.x - to.x, lp.pos.z - to.z).length() < float(st1.r) * 0.92 and absf(lp.pos.y - to.y) < 0.05, [leapt, lp.pos, to])
	park.call(); md.set_phase("fight")
	var cl1: Realm.Fighter = foe.call("orc"); var ch: Dictionary = A.chains[0]; var foot := Caldera.at_deg(float(ch.deg), Caldera.RING_R0 - 1.4, Caldera.LOW_Y)
	cl1.pos = Vector3(foot.x, Phys.ground_at(foot.x, 2.0, foot.z, 0.3), foot.z); cl1.grounded = true; cl1.brain = {"path": [ch.top], "pi": 0}
	var t3 := 0.0; var started := CalderaField.carry(A, rm, cl1, 1.0 / 60.0)
	while t3 < 3.0 and cl1.brain.has("chain"): CalderaField.carry(A, rm, cl1, 1.0 / 60.0); t3 += 1.0 / 60.0
	var up_ok := started and absf(cl1.pos.y - Caldera.MID_Y) < 0.1 and Vector2(cl1.pos.x - (ch.top as Vector3).x, cl1.pos.z - (ch.top as Vector3).z).length() < 0.2 and t3 > 1.0
	cl1.brain = {"path": [foot], "pi": 0}; cl1.grounded = true; var down_started := CalderaField.carry(A, rm, cl1, 1.0 / 60.0); var t4 := 0.0
	while t4 < 3.0 and cl1.brain.has("chain"): CalderaField.carry(A, rm, cl1, 1.0 / 60.0); t4 += 1.0 / 60.0
	check("one of the others climbs a soul chain from its foot to the ring's edge (as you would: about a second and a half) and slides down it the other way",
		up_ok and down_started and absf(cl1.pos.y - foot.y) < 0.4 and Vector2(cl1.pos.x - foot.x, cl1.pos.z - foot.z).length() < 0.3, [up_ok, t3, cl1.pos, foot])
	A.rise(12.0, true); A.tide = 0.3
	var trapped: Realm.Fighter = foe.call("elf"); trapped.pos = Vector3((st0.at as Vector3).x, float(st0.top), (st0.at as Vector3).z)
	var esc := CalderaField.escape(A, trapped); A.ebb()
	check("a step over the lava is a step the others do not take (save on their way to the stone they leap for; a bridge is no lava); while the tide rises those in the trench make for the nearest way up out of it",
		rm.mode.deadly(Vector3(16.0, 7.0, 8.0)) and not rm.mode.deadly(Vector3(16.0, 7.0, 0.0)) and not rm.mode.deadly(Vector3(36.0, 7.0, 0.0)) and not rm.mode.deadly(from) and not esc.is_empty() and absf((esc.at as Vector3).y - Caldera.MID_Y) < 0.1 and bool(esc.hurry), esc)
	# ---- the siege ----
	reset_test_state(); seed(1617)
	Store.settings.altarMode = "siege"; Store.settings.realmRace = "elf"
	gm.begin(16); rm = gm.rm; A = w.altar; ai = rm.ai; me = rm.me
	var sg: ModeSiegeCaldera = rm.mode; rm.ai_off = true; rm.log_on = true; rm.look.base_shield(false)
	step = func(secs: float, dt := 1.0 / 60.0) -> void:
		var t := 0.0
		while t < secs - 1e-9: pl.update(dt, cam, 0.0); A.update(dt, pl); rm.update(dt); t += dt
	step.call(0.1)
	var seal_at := Caldera.at_deg(180.0, ModeSiegeCaldera.SEAL_R, Caldera.MID_Y)
	var sealed_now: bool = A.sealed and Phys.collide_at(seal_at.x, seal_at.y + 0.2, seal_at.z, 0.3, 1.6) != null
	var around: Array = ai.route(tw, te, false); var crosses := false
	for q: Vector3 in around:
		if Vector2(q.x, q.z).length() < 12.0 and absf(q.y - Caldera.MID_Y) < 1.0: crosses = true
	check("the siege on the caldera: you storm from the west terrace, they hold from the east; the ward altars stand on the gallery's eastern halves (A on the north, B on the south), the nucleus over the sanctum's cooling circle, its four bridges sealed while both wards stand (the others' ways round it)",
		rm.mode is ModeSiegeCaldera and sg.base_of("us") == tw and sg.base_of("them") == te and absf((sg.sites.a as Vector3).y - Caldera.GAL_Y) < 0.01 and (sg.sites.a as Vector3).z < -40.0 and (sg.sites.b as Vector3).z > 40.0 and (sg.sites.a as Vector3).x > 0.0
		and sg.nuc == Vector3(0, Caldera.MID_Y, 0) and sealed_now and not crosses and sg.record_key() == "t16si" and sg.bonus() == 40000 * Store.PAY, [sealed_now, crosses, sg.sites])
	sg.set_phase("fight"); sg._ward_down("a"); step.call(0.1)
	var path_in: Array = ai.route(Vector3(-ModeSiegeCaldera.STRIP, 7.0, 0.0), Vector3(0.0, 7.0, 0.0), false)
	var spawn2: Vector3 = sg.spawn_at(me)
	check("the first ward down: the seals gone (a way over the bridges again), the caldera's tide rising, the second part's circles out on the arcs' inner edges by the bridges' heads",
		sg.stage == 2 and not A.sealed and Phys.collide_at(seal_at.x, seal_at.y + 0.2, seal_at.z, 0.3, 1.6) == null and A.tide_on and path_in.size() >= 2
		and absf(spawn2.x + ModeSiegeCaldera.STRIP) < 0.2 and absf(spawn2.y - Caldera.MID_Y) < 0.1, [sg.stage, A.sealed, A.tide_on, spawn2])
	var works_def: Array = sg.works(sg.defenders())
	var rings_def := works_def.any(func(p): return (p as Vector3).distance_to(A.amps[0].at) < 0.01)
	sg._ward_down("b")
	check("the four hellfire rings are the siege's amplifying circle: the holders' while a ward stands, the stormers' once both are down; the holders' traps send whoever steps in one back to the west arc's inner edge",
		rings_def and sg.amp_owner() == sg.attackers and sg.works(sg.attackers).any(func(p): return (p as Vector3).distance_to(A.amps[0].at) < 0.01) and absf(sg.gate.x + ModeSiegeCaldera.STRIP) < 0.01 and sg.trap_line().find("서쪽") >= 0, [rings_def, sg.amp_owner()])
	# how you fell on the caldera (1.43.2): shoved into the lava by a foe, it is his doing, and worth what you had left
	var dk_cor: Realm.Fighter = rm.all.filter(func(f): return f.team == "them" and f.race == "orc")[0]
	me.inv = 0.0; var dk_hp0 := me.hp; var dk_amp := rm.hurt(me, 20.0, "fire", dk_cor, {"aoe": true, "src": "amp"}); CalderaField._lava(A, rm, me); var dkL: Dictionary = me.recap
	check("on the caldera too, struck down you are told how: shoved into the lava by a foe (his hit just before), the lava is his doing and worth all you had left; the hellfire rings' splash named as the place calls them",
		not me.alive and str(dkL.get("by", "")) == dk_cor.name and str(dkL.get("what", "")) == "용암" and bool(dkL.get("slay", false)) and absf(float(dkL.get("dmg", 0.0)) - (dk_hp0 - dk_amp)) < 0.01 and dk_amp > 0.0
		and (dkL.rows as Array).any(func(q): return str(q.what) == "지옥불 화로 파편" and str(q.by) == dk_cor.name), [dkL, dk_amp])
	# ---- the screens ----
	var u := Ui.new(); u.game = gm
	u.f_title = load("res://fonts/blackhansans_BlackHanSans-Regular.ttf"); u.f_body = load("res://fonts/ibmplexsanskr_IBMPlexSansKR-Regular.ttf")
	u.f_bold = load("res://fonts/ibmplexsanskr_IBMPlexSansKR-SemiBold.ttf"); u.f_mono = load("res://fonts/ibmplexmono_IBMPlexMono-SemiBold.ttf")
	add_child(u); u._build_brief(); u.sel = Store.ST_ALTAR; Store.settings.altarMode = "sanctum"; u._mode_buttons(Store.ST_ALTAR)
	var picks := {}
	for b in u.find_children("*", "Button", true, false):
		if b.has_meta("pick"): picks[str(b.get_meta("pick"))] = not b.disabled
	u.queue_free()
	var tm := TacMap.new(); tm.game = gm; tm.setup(Store.ST_ALTAR); var leg: Array = tm.legend(true)
	var texts := leg.map(func(q): return str(q[1]))
	check("6-B's briefing: the four battles, all open, and for a team battle your people and your bomb; the round map's legend shows the two sides and the match's marks",
		picks.get("solo", false) and picks.get("sanctum", false) and picks.get("siege", false) and picks.get("plain", false) and picks.get("demon", false) and picks.get("oil", false)
		and texts.has("우리 편") and texts.has("적") and texts.has("우리 본진") and texts.has("비전 핵"), [picks, texts])   # (both wards down by now: the nucleus is what is left to show)
	var wood_sa := ModeSanctum.new(); var wood_si := ModeSiege.new()
	check("6-1's own sanctum and siege keep the Silverwood's places (the Moonwell's pavilion, the court's wards, the tower's nucleus)",
		wood_sa.center() == ElfWood.WELL and wood_sa.zone_r() == ModeSanctum.ZONE and wood_si.sites == ModeSiege.SITES and wood_si.nuc == ModeSiege.NUC and wood_si.slots == ModeSiege.SLOTS and wood_si.nuc_where() == "천문대의", [wood_sa.center()])
	Store.save = save0; reset_test_state(); gm.begin(16)

## 6-B's building summon battle (scripts/mode_plain_caldera.gd, caldera.gd's niches, plain.gd's landmarks raised): 6-2's
## rules on the caldera, each people's landmark in a niche cut into its wall, the others' places before them, the tide
## on the first fall, and the screens
func _caldera_plain(gm: Game, en: Enemies, pl: Player, w: World, cam: Camera3D) -> void:
	reset_test_state(); seed(1717)
	var save0: Dictionary = Store.save
	Store.settings.altarMode = "sanctum"; gm.begin(16)
	var shut_rim := not w.altar.bays and w.plain == null and Phys.collide_at(7.0, Caldera.GAL_Y + 3.0, 57.0, 0.4, 1.6) != null and Phys.collide_at(58.0, Caldera.MID_Y + 2.0, 8.0, 0.4, 1.6) != null
	Store.settings.altarMode = "plain"; Store.settings.realmRace = "dwarf"; Store.settings.realmBomb = "oil"
	gm.begin(16); var rm: Realm = gm.rm; var A: Caldera = w.altar; var md: ModePlainCaldera = rm.mode; var kit: RealmKit = rm.kit; var me: Realm.Fighter = rm.me; var P: BannerPlain = w.plain
	rm.log_on = true
	var step := func(secs: float, dt := 1.0 / 60.0) -> void:
		var t := 0.0
		while t < secs - 1e-9: pl.update(dt, cam, 0.0); A.update(dt, pl); gm.rm.update(dt); w.plain.update(dt); t += dt
	var near_hall := func(p: Vector3, race: String, extra: float) -> bool: return Vector2(p.x - Caldera.hall_at(race).x, p.z - Caldera.hall_at(race).z).length() < float(BannerPlain.BODY[race][0]) + extra and absf(p.y - Caldera.hall_at(race).y) < 1.0
	# ---- the niches and the landmarks in them ----
	var open_bays := A.bays and Phys.collide_at(7.0, Caldera.GAL_Y + 3.0, 57.0, 0.4, 1.6) == null and Phys.collide_at(58.0, Caldera.MID_Y + 2.0, 8.0, 0.4, 1.6) == null
	var walls := Phys.collide_at(9.8, Caldera.GAL_Y + 3.0, 60.0, 0.3, 1.6) != null and Phys.collide_at(0.0, Caldera.GAL_Y + 3.0, 65.5, 0.3, 1.6) != null and Phys.collide_at(-65.5, Caldera.MID_Y + 3.0, 0.0, 0.3, 1.6) != null and Phys.collide_at(-58.0, Caldera.MID_Y + 3.0, -9.8, 0.3, 1.6) != null
	var floors := absf(Phys.ground_at(7.0, Caldera.GAL_Y + 1.0, 62.0, 0.3) - Caldera.GAL_Y) < 0.01 and absf(Phys.ground_at(-58.0, Caldera.MID_Y + 1.0, 8.0, 0.3) - Caldera.MID_Y) < 0.01 and absf(Phys.ground_at(7.0, Caldera.GAL_Y + 1.0, -63.5, 0.3) - Caldera.GAL_Y) < 0.01
	var placed := true
	for r: String in Races.ORDER:
		var H: Dictionary = P.halls[r]; var bx: Array = H.boxes
		if (H.at as Vector3).distance_to(Caldera.hall_at(r)) > 0.01 or (md.halls[r].pos as Vector3).distance_to(Caldera.hall_at(r)) > 0.01 or bx.is_empty() or not bx.all(func(b): return is_same((b as Phys.Box).ref, md.halls[r])): placed = false
	var where_ok := Caldera.hall_at("orc").x < -50.0 and Caldera.hall_at("dwarf").x > 50.0 and Caldera.hall_at("demon").z < -50.0 and Caldera.hall_at("elf").z > 50.0 and Caldera.hall_at("orc").y == Caldera.MID_Y and Caldera.hall_at("dwarf").y == Caldera.MID_Y and Caldera.hall_at("demon").y == Caldera.GAL_Y and Caldera.hall_at("elf").y == Caldera.GAL_Y
	var forge_faces: bool = (P.halls.dwarf.boxes as Array).any(func(b): return absf((b as Phys.Box).minx - (Caldera.hall_at("dwarf").x - 5.0)) < 0.01 and absf((b as Phys.Box).maxz - 6.0) < 0.01)   # (the forge turned: its great door toward the middle)
	check("6-B's summon battle cuts four niches into the caldera's wall, open to the sky, walled at their sides and backs: the orcs' war totem behind the west terrace and the dwarves' rune forge behind the east one (the middle tier), the demons' rift gate off the north gallery and the elves' moon spire off the south one (the top tier), each landmark turned to the middle and its boxes carrying it; the caldera of the other battles keeps its wall whole",
		shut_rim and open_bays and walls and floors and placed and where_ok and forge_faces, [shut_rim, open_bays, walls, floors, placed, where_ok, forge_faces])
	# ---- who stands where first ----
	var lone: bool = rm.all.size() == 1 and me.race == "dwarf" and md.mine == "dwarf" and md.halls.dwarf.team == "us" and ["elf", "orc", "demon"].all(func(r): return md.halls[r].team == "them")
	var at_home: bool = near_hall.call(me.pos, "dwarf", 9.0)
	var prep0 := md.phase == "prep" and md.altar_ok() and md.held(me)
	step.call(ModePlain.PREP + 8.2)
	var first := {}
	for r: String in Races.ORDER: first[r] = md.of(r).size()
	var on_floors := true
	for r: String in Races.ORDER:
		for f: Realm.Fighter in md.of(r):
			if not near_hall.call(f.pos, r, 10.0): on_floors = false
	check("it begins as 6-2 does: you alone before your own people's landmark (the dwarves' forge, on the east terrace), ten seconds to get ready at its altar; then each landmark summons one of its people on its own floor before its niche",
		lone and at_home and prep0 and md.phase == "fight" and first == {"elf": 1, "dwarf": 1, "orc": 1, "demon": 1} and on_floors, [lone, at_home, prep0, md.phase, first, on_floors])
	# ---- the others' ways and places ----
	var ai: RealmAI = rm.ai; var ways := {}
	for r: String in ["elf", "orc", "demon"]:
		var path: Array = ai.route(md.hall_spots("dwarf")[1], md.hall_spots(r)[1], false)
		ways[r] = path.size() > 2 and (path[path.size() - 1] as Vector3).distance_to(md.hall_spots(r)[1]) < 0.01
	var stands_ok := true
	for r: String in Races.ORDER:
		var list: Array = md._stands[r]; var c := Caldera.hall_at(r)
		if list.size() < 6 or list.filter(func(q): return bool(q[2])).size() < 4 or (md._guards[r] as Array).is_empty(): stands_ok = false
		for q: Array in list:
			if Vector2(Caldera.hall_front(r).x, Caldera.hall_front(r).z).dot(Vector2((q[0] as Vector3).x - c.x, (q[0] as Vector3).z - c.z)) < 0.0: stands_ok = false
	for r: String in Races.ORDER:
		for i in 5: md.summon(r)
	rm.ai_off = true
	for r: String in Races.ORDER: md.next[r] = 999.0
	var raider: Realm.Fighter = md.of("orc").filter(func(f): return md.role[f.id] == "raid")[0]
	var gr := md.goal(raider)
	var axe: Realm.Fighter = md.of("dwarf").filter(func(f): return md.role[f.id] == "raid")[0]
	var keep_me := me.pos; me.pos = Caldera.hall_at("demon") + Vector3(0, 0, 9.0)   # (you by the demons' niche: ours go for it)
	rm.become(axe, "orc"); var g_close := md.goal(axe); rm.become(axe, "elf"); var g_far := md.goal(axe); rm.become(axe, "dwarf"); me.pos = keep_me
	var guard: Realm.Fighter = md.of("demon").filter(func(f): return md.role[f.id] == "guard")[0]
	var gg := md.goal(guard)
	var dc := Caldera.hall_at("demon"); var far_d := Vector2(g_far.at.x - dc.x, g_far.at.z - dc.z).length()
	var eye: Vector3 = (g_far.at as Vector3) + Vector3(0, 1.5, 0); var aim := dc + Vector3(0, 3.5, 0)
	var seen_far := not Phys.raycast_static(eye, (aim - eye).normalized(), (aim - eye).length()) or (Phys.rh_box != null and is_same(Phys.rh_box.ref, md.halls.demon))
	check("the others find their way from your landmark to each of theirs over the caldera's tiers; each landmark has its places before its niche, seen from: an orc strikes the demons' gate from its own floor up on the gallery, an elf from farther back where she sees it; their raider makes for yours, their guard keeps watch on his own floor before his niche",
		not ways.values().has(false) and stands_ok and near_hall.call(gr.at, "dwarf", 16.0) and is_same(md.prize(raider), md.halls.dwarf) and near_hall.call(g_close.at, "demon", 4.5) and absf(float(g_far.at.y) - Caldera.GAL_Y) < 1.0 and far_d > 4.8 + 8.0 and seen_far
		and near_hall.call(gg.at, "demon", 11.0) and Vector2(gg.at.x - dc.x, gg.at.z - dc.z).dot(Vector2(0, 1)) > 0.0 and md.prize(guard) == null, [ways, stands_ok, gr.at, g_close.at, g_far.at, far_d, seen_far, gg.at])
	# ---- blows on a landmark ----
	var tot: Dictionary = md.halls.orc
	var a0 := kit.hurt_thing(tot, 100.0, "physical", me); var a1 := kit.hurt_thing(tot, 100.0, "physical", axe); tot.hp = ModePlain.HP
	rm.become(me, "elf"); rm.mend(me)
	me.pos = Caldera.hall_at("orc") + Vector3(14.0, 0.0, 0.0); me.aim = Vector3(-1, 0, 0); me.yaw = PI / 2.0
	var bolt_t := 0.0
	while bolt_t < 0.6: kit.act(me, {"fire": true}, 1.0 / 60.0); kit.step(1.0 / 60.0); bolt_t += 1.0 / 60.0
	while bolt_t < 1.2: kit.act(me, {}, 1.0 / 60.0); kit.step(1.0 / 60.0); bolt_t += 1.0 / 60.0
	var by_bolt := ModePlain.HP - float(tot.hp)
	rm.become(me, "dwarf"); rm.mend(me); me.pos = keep_me
	check("a blow on a landmark is as on the plain: yours in full, one of the summoned's a fifth; a bolt from the west terrace that meets the war totem's boxes strikes it",
		is_equal_approx(a0, 100.0) and is_equal_approx(a1, 100.0 * ModePlain.TROOPS) and by_bolt > 30.0, [a0, a1, by_bolt])
	# ---- a landmark broken stirs the caldera ----
	var n_boxes := Phys.colliders.size(); var orc_men: Array = md.of("orc"); var sh0 := me.shards; tot.hp = 1.0
	kit.hurt_thing(tot, 50.0, "physical", me)
	var fell: bool = P.halls.orc.fallen and not md.standing("orc") and Phys.colliders.size() < n_boxes and (P.halls.orc.ruin_boxes as Array).size() > 0 and (P.halls.orc.ruin_boxes as Array).all(func(b): return (b as Phys.Box).miny >= Caldera.MID_Y - 0.01)
	var hunting: bool = orc_men.all(func(f): return md.role[f.id] == "hunt")
	var tide0: bool = A.tide_on and md.tided and absf(A.tide_time - ModePlainCaldera.TIDE_T) < 0.01
	step.call(ModePlainCaldera.TIDE_T + 0.5)
	var risen: bool = A.tide >= 1.0 and not ai.nodes.has("st_0") and ai.nodes.has("fl_45_0")
	var el: Dictionary = md.halls.elf; el.hp = 1.0; kit.hurt_thing(el, 50.0, "physical", me); step.call(0.5)
	check("a landmark broken, as on the plain (its boxes go, its ruin's come on its own floor, what it had summoned comes for you, 250 shards); and the first one down stirs the caldera: the magma tide rises over twelve seconds (the trench's stones out of the others' ways, the floating slabs in them) and stays up when another falls",
		fell and hunting and me.shards - sh0 >= int(ModePlain.SHARDS.hall) and tide0 and risen and A.tide_on and not md.standing("elf"), [fell, hunting, tide0, risen, A.tide_on])
	# ---- falling and coming back ----
	var foe: Realm.Fighter = md.of("demon")[0]
	me.inv = 0.0; rm.slay(me, foe); var will_back := me.back_t > ModePlain.BACK - 0.1
	step.call(ModePlain.BACK + 0.3); var came_back: bool = me.alive and near_hall.call(me.pos, "dwarf", 9.0)
	var lava_at := Vector3(0.0, A.lava_y - 0.4, -26.0); me.pos = lava_at; pl.pos = lava_at; me.inv = 0.0; step.call(0.05)
	var lava_down := not me.alive and rm.log.any(func(q): return q[0] == "lava" and int(q[1]) == me.id)
	step.call(ModePlain.BACK + 0.3); var back2: bool = me.alive and near_hall.call(me.pos, "dwarf", 9.0)
	check("falling while your landmark stands, you are back before it on the east terrace in 8 s; the lava takes you as it takes anyone, and you are back there all the same",
		will_back and came_back and lava_down and back2, [will_back, came_back, lava_down, back2])
	# ---- the screens ----
	var Hd := md.hud()
	var tac_ok: bool = md.tac().size() == 4 and md.tac().all(func(q): return Vector2(float(q.x), float(q.z)).length() > 55.0) and str(md.tac()[1].c) == "5f9cff"
	check("its screen: the four landmarks at the top under 건물 소환전 (yours marked); the map's four marks in the niches (yours blue) and the map wide enough for them; the caldera's battles' music; its own name on the map and the pause",
		(Hd.halls as Array).size() == 4 and str(Hd.title) == "건물 소환전 · 드워프" and tac_ok and TacMap.half_of(16) > Caldera.BAY_BACK and md.music_set() == "rt" and md.mode_name() == "건물 소환전" and md.pause_line().begins_with("건물 소환전 · 심연의 흑요석 제단"), [Hd.title, md.tac(), TacMap.half_of(16)])
	# ---- the battle won, and who won it ----
	reset_test_state(); Store.save.cleared = [10, 11, 13]; Store.settings.altarMode = "plain"; Store.settings.realmRace = "elf"
	var take := func() -> Array:
		gm.begin(16); rm = gm.rm; md = rm.mode; kit = rm.kit; me = rm.me; rm.ai_off = true; md.set_phase("fight")
		for r: String in Races.ORDER: md.next[r] = 999.0
		var theirs: Array = Races.ORDER.filter(func(r): return r != md.mine)
		for r: String in theirs: md.summon(r)
		var m0: int = Store.save.money
		for r: String in theirs: var th: Dictionary = md.halls[r]; th.hp = 1.0; kit.hurt_thing(th, 10.0, "physical", me)
		var waiting := md.outcome == "" and md.foes_left() > 0
		for f: Realm.Fighter in rm.all.duplicate():
			if f.team == "them" and f.alive: f.inv = 0.0; rm.slay(f, me)
		step.call(0.2); var decided := md.outcome == "won" and md.phase == "over"
		step.call(ModePlain.OVER + 0.2)
		return [waiting, decided, gm.ended and gm.result == "clear", Store.save.money - m0]
	var t1: Array = take.call(); var t2: Array = take.call()
	var rec: bool = Store.save.best.has("t16pelf") and not Store.save.best.has("t11elf") and not Store.save.cleared.has(16)
	check("the battle is won when every landmark of theirs is broken and every one of theirs has fallen: the record kept for the people you won it with (6-B itself is cleared alone with your guns), a first win with each people paying 100,000 and again with the same people nothing",
		t1[0] and t1[1] and t1[2] and int(t1[3]) == 50000 * Store.PAY and t2[2] and int(t2[3]) == 0 and rec and ModePlainCaldera.won_by().keys() == ["elf"], [t1, t2, rec])
	# ---- the briefing ----
	var fu := Ui.new(); fu.game = gm
	fu.f_title = load("res://fonts/blackhansans_BlackHanSans-Regular.ttf"); fu.f_body = load("res://fonts/ibmplexsanskr_IBMPlexSansKR-Regular.ttf")
	fu.f_bold = load("res://fonts/ibmplexsanskr_IBMPlexSansKR-SemiBold.ttf"); fu.f_mono = load("res://fonts/ibmplexmono_IBMPlexMono-SemiBold.ttf")
	add_child(fu); fu._build_brief(); fu._build_loadout(); fu._build_shop(); fu._build_over(); fu._build_dialog()
	fu.tac = TacMap.new(); fu.tac.game = gm; fu.tac.f_mono = fu.f_mono; fu.tac.f_bold = fu.f_bold
	Store.settings.realmRace = "orc"; fu.open_brief(16)
	var picks := {}
	for b in fu.find_children("*", "Button", true, false):
		if b.has_meta("pick"): picks[str(b.get_meta("pick"))] = not b.disabled
	var title: String = fu.br_title.text; var note: String = fu.br_note.text
	fu.queue_free()
	check("6-B's briefing for it: the four battles open (it picked), your people and your bomb; it says which people you go out as and what a first win with them pays; its lines tell of the niches and the tide",
		picks.get("plain", false) and picks.get("solo", false) and Races.ORDER.all(func(r): return picks.get(r, false)) and Races.BOMBS.all(func(b): return picks.get(b, false))
		and title == "심연의 흑요석 제단 · 오크로 출전" and note.contains("벽감") and note.contains("용암 조석") and note.contains("처음 이기면 보너스"), [picks, title, note.right(160)])
	Store.save = save0; reset_test_state(); gm.begin(16)

func _realm_art(gm: Game, pl: Player, w: World, cam: Camera3D) -> void:
	reset_test_state(); seed(1414)
	var mk := func(race: String) -> Realm:
		Store.settings.realmMode = "sanctum"; Store.settings.realmRace = race; gm.begin(10)
		var r: Realm = gm.rm; r.cam = cam; r.ai_off = true; r.mode.set_phase("fight"); r.look.base_shield(false); return r
	var step := func(secs: float, dt := 1.0 / 60.0) -> void:
		var t := 0.0
		while t < secs - 1e-9: pl.update(dt, cam, 0.0); gm.rm.update(dt); t += dt
	var rm: Realm = mk.call("elf"); step.call(0.1)
	var lk := rm.look; var me := rm.me
	# the arcane repeater: four crescents round the sight, closing on its middle as it charges; the string drawn back;
	# the core turning with the magazine's fill and rising to be filled on the reload, the lever thrown
	var X: Dictionary = lk.rigs.elf
	var parts_ok: bool = (X.crescents as Array).size() == 4 and X.has("core") and (X.string as Array).size() == 2 and X.has("lever") and X.has("lhand") and X.has("bolt") and (X.root as Node3D).visible
	var ring0 := ((X.crescents as Array)[0] as Node3D).position.length(); var str0 := ((X.string as Array)[0] as Node3D).transform.basis.z.length()
	rm.guns.ads_held = true; step.call(float(Races.XBOW.charge) * 0.95)
	var closed: bool = ((X.crescents as Array)[0] as Node3D).position.length() > ring0 + 0.01 and ((X.crescents as Array)[1] as Node3D).position.length() > 0.01
	var gc: PackedVector3Array = (X.mat as ShaderMaterial).get_shader_parameter("glow_col"); var purple := Color(RaceArt.PAL.elf.charge).srgb_to_linear()
	var violet: bool = absf(gc[3].x - purple.r) + absf(gc[3].z - purple.b) < 0.08
	var drawn: bool = ((X.string as Array)[0] as Node3D).transform.basis.z.length() < str0 - 0.02 or ((X.string as Array)[0] as Node3D).transform.basis.z.length() > str0 + 0.02
	rm.guns.ads_held = false; step.call(0.4)
	var spin := func(ammo: int) -> float:
		me.ammo = ammo; var a0 := (X.core as Node3D).rotation.y; step.call(0.1); return wrapf((X.core as Node3D).rotation.y - a0, -PI, PI)
	var fast: float = spin.call(12); var slow: float = spin.call(1)
	me.ammo = 0; me.reload_t = float(Races.XBOW.reload) * 0.55; step.call(1.0 / 60.0)
	var rose: bool = (X.core as Node3D).position.y > RaceArt.XB_CORE.y + 0.03 and (X.lever as Node3D).rotation.x < -0.8
	check("the art paper's arcane repeater in your hands (white marble and gold, the violet core in its open chamber): four gold crescents round its sight close on the middle as it charges and turn violet, the teal string is drawn back; the core turns faster the fuller the magazine; on the reload the gold lever is thrown and the spent core rises to be filled",
		parts_ok and closed and violet and drawn and fast > slow * 1.5 and rose, [parts_ok, ring0, closed, violet, drawn, fast, slow, rose])
	# the rune blunderbuss: its gauge's needle reads the pressure (the shells left), the mortar's glass fills as the grenade
	# comes back, the runes glow after a shot and cool; on the reload the barrel breaks open and five brass shells go in
	rm = mk.call("dwarf"); step.call(0.1); lk = rm.look; me = rm.me
	var D: Dictionary = lk.rigs.dwarf
	me.ammo = 5; step.call(0.05); var n5: float = (D.needle as Node3D).rotation.z
	me.ammo = 1; step.call(0.05); var n1: float = (D.needle as Node3D).rotation.z
	me.alt_cd = float(Races.CANNON.gren_cd) * 0.75; step.call(1.0 / 60.0); var low: float = (D.liquid as Node3D).scale.z
	me.alt_cd = 0.0; step.call(1.0 / 60.0); var full: float = (D.liquid as Node3D).scale.z
	lk.cannon(me, [], true); step.call(0.05); var hot: float = (D.mat as ShaderMaterial).get_shader_parameter("glow")[1]
	step.call(2.5); var cool: float = (D.mat as ShaderMaterial).get_shader_parameter("glow")[1]
	me.reload_t = float(Races.CANNON.reload) * 0.4; step.call(1.0 / 60.0)
	var opened: bool = (D.barrel as Node3D).rotation.x < -0.4 and (D.shells as Node3D).visible
	check("the art paper's rune blunderbuss: the needle on its boiler's gauge stands lower as the shells run out (and shivers), the glass under the barrel fills as the grenade comes back, its runes and bore glow amber after a shot and cool; the reload breaks it open on its hinge and five brass shells go in",
		n5 < n1 - 0.5 and low < 0.4 and full > 0.99 and hot > 2.0 and cool < 0.6 and opened, [n5, n1, low, full, hot, cool, opened])
	# the blood-rune greatsword: the fuller fills with crimson to the bloodlust's step; the chain hangs from the pommel to
	# the axe in your left hand; thrown, the axe leaves the hand
	rm = mk.call("orc"); step.call(0.1); lk = rm.look; me = rm.me
	var O: Dictionary = lk.rigs.orc
	me.stacks = 0; me.stack_t = 9.0; step.call(1.0); var f0: float = (O.mat as ShaderMaterial).get_shader_parameter("fill")
	me.stacks = 3; me.stack_t = 9.0; step.call(1.0); var f3: float = (O.mat as ShaderMaterial).get_shader_parameter("fill")
	var mm: MultiMesh = (O.chain as MultiMeshInstance3D).multimesh; var ends: Array = O.get("chain_ends", [Vector3.INF, Vector3.INF])
	var a0 := (O.sword as Node3D).transform * RaceArt.OR_POMMEL; var a1 := (O.axe as Node3D).transform * RaceArt.OR_AXE_TOP
	var hangs: bool = mm.instance_count >= 12 and (ends[0] as Vector3).distance_to(a0) < 0.1 and (ends[1] as Vector3).distance_to(a1) < 0.1 and (ends[2] as Vector3).y < (a0.y + a1.y) * 0.5 - 0.02
	rm.guns.ads_held = true; step.call(2.0 / 60.0); rm.guns.ads_held = false
	var thrown: bool = not (O.axe_mesh as Node3D).visible and rm.kit.shots.any(func(q): return q.kind == "axe")
	step.call(float(Races.SWORD.axe_range) / float(Races.SWORD.axe_speed) + 0.2)
	check("the art paper's blood-rune greatsword and chain axe: crimson fills the blade's fuller as far as the bloodlust has stacked (none at none, all of it at three); a heavy chain hangs from its pommel to the axe reversed in your left hand; thrown, the axe goes out of your hand",
		f0 < 0.05 and f3 > 0.95 and hangs and thrown and (O.axe_mesh as Node3D).visible, [f0, f3, hangs, thrown])
	# the hellfire staff: its core bigger and its horns wider as it heats; sealed, the horns shut and the rune lock shows
	rm = mk.call("demon"); step.call(0.1); lk = rm.look; me = rm.me
	var S: Dictionary = lk.rigs.demon
	me.heat = 10.0; step.call(0.5); var c10: float = (S.core as Node3D).scale.x; var o10: float = ((S.horns as Array)[0] as Node3D).rotation.x
	me.heat = 90.0; step.call(0.5); var c90: float = (S.core as Node3D).scale.x; var o90: float = ((S.horns as Array)[0] as Node3D).rotation.x
	me.heat = 100.0; me.seal_t = float(Races.STAFF.seal); step.call(0.5); var shut: float = ((S.horns as Array)[0] as Node3D).rotation.x
	check("the art paper's hellfire staff: the ember core in its obsidian crown grows and its three horns open wider as the heat rises (white-hot past 80%); at 100% the horns close on the core and the red rune lock hangs about it",
		c90 > c10 + 0.3 and o90 > o10 + 0.15 and shut < 0.0 and (S.lock as Node3D).visible, [c10, c90, o10, o90, shut])
	# the rune dagger's parry: the rune hexagon before you
	me.seal_t = 0.0; me.heat = 0.0; step.call(0.1); me.parry_cd = 0.0; rm.press["parry"] = true; step.call(0.05)
	var dg: Dictionary = lk.daggers.demon
	check("the rune dagger's parry: the dagger turned in your left hand, its flat before you, a hexagon of runes flashing out",
		(dg.root as Node3D).visible and (dg.shield as Node3D).visible, [me.parry_t])
	# the bombs, flying as what they are
	me.bomb_kinds = ["oil", "gravity", "smoke"]; me.bombs = 3; var kinds := {}
	for i in 3: rm.press["bomb"] = true; step.call(1.0 / 60.0)
	for s: Dictionary in rm.kit.shots:
		if s.kind == "flask" and s.has("bomb_rig"): kinds[str(s.bomb)] = (s.bomb_rig as Dictionary)
	var flask_ok: bool = kinds.has("oil") and (kinds.oil as Dictionary).has("oil") and kinds.has("gravity") and ((kinds.gravity as Dictionary).spin as Array).size() == 3 and kinds.has("smoke")
	check("the three alchemy bombs fly as the paper draws them: the oil flask with its black oil and lit wick, the gravity sphere's three bronze rings round its black hole, the crystal smoke capsule",
		flask_ok, [kinds.keys()])
	# the bodies: each people at its own size and silhouette, its side's colour on it, the demon's wings and tail
	var sized := true; var teams := true
	for f: Realm.Fighter in rm.all:
		if f.me or f.body.is_empty(): continue
		var g: Node3D = f.body.g; sized = sized and absf(g.scale.y - f.H / float(Races.R[f.race].h)) < 0.001 and absf(g.scale.x - g.scale.y) < 0.001
	for race: String in Races.ORDER:
		var bu: Dictionary = RaceArt.body(race, "us"); var bt: Dictionary = RaceArt.body(race, "them")
		teams = teams and _has_col(bu.up, RaceArt.BODY_TEAM.us) and not _has_col(bu.up, RaceArt.BODY_TEAM.them) and _has_col(bt.up, RaceArt.BODY_TEAM.them)
	var dm_f: Realm.Fighter = null
	for f: Realm.Fighter in rm.all:
		if not f.me and f.race == "demon" and not f.body.is_empty(): dm_f = f; break
	var wings: bool = dm_f != null and dm_f.body.has("wing_l") and dm_f.body.has("wing_r") and dm_f.body.has("tail")
	check("the bodies, as the paper's three views: each people at its own size (no longer one figure stretched), its side's colour on a cloak, sash or loincloth, the demon's bat wings and tail",
		sized and teams and wings, [sized, teams, wings])
	rm.look.clear(); Store.settings.realmMode = "solo"; Store.settings.realmRace = "elf"; gm.begin(1)

func _raid_spoils(gm: Game, pl: Player, w: World, cam: Camera3D) -> void:
	reset_test_state(); seed(729)
	var fresh := func() -> void: Store.save.raid = RaidLoot.blank()
	var rng := RandomNumberGenerator.new(); rng.seed = 4242
	# ---- what is kept ----
	var junk := {"mat": {"heart": -5, "shard": 3.7, "sulfur": "12", "gold": 9}, "coins": -1, "relics": ["rl_wing", "rl_wing", "nope"], "looks": ["skin_elf", "x"], "wear": ["skin_elf", "skin_orc"],
		"titles": ["eclipse_breaker", "king"], "title": "king", "ward": "goblin", "cleared": ["normal", "hard"], "boxes": 500}
	var fixed := RaidLoot.fix(junk)
	var s0: Dictionary = Store.save0(); Store.save.raid = junk; Store.fix_save()
	check("6-A's spoils are kept in the save (the materials, coins, relics, looks, titles, the difficulties won), brought into shape: known things only, each once, nothing below nothing, what is worn only what is had; a fresh save starts with none",
		s0.has("raid") and (s0.raid as Dictionary) == RaidLoot.blank() and fixed.mat == {"heart": 0, "shard": 3, "sulfur": 12} and int(fixed.coins) == 0 and fixed.relics == ["rl_wing"] and fixed.looks == ["skin_elf"] and fixed.wear == ["skin_elf"]
		and fixed.titles == ["eclipse_breaker"] and str(fixed.title) == "" and str(fixed.ward) == "dwarf" and fixed.cleared == ["normal"] and int(fixed.boxes) == 99 and (Store.save.raid as Dictionary) == fixed, [fixed])
	# ---- by rank: the paper's table ----
	fresh.call(); var sS := RaidLoot.grant("S", "normal", rng); var dS := RaidLoot.data().duplicate(true)
	fresh.call(); var sC := RaidLoot.grant("C", "normal", rng); var dC := RaidLoot.data().duplicate(true)
	fresh.call(); var sA := RaidLoot.grant("A", "nightmare", rng); var dA := RaidLoot.data().duplicate(true)
	fresh.call(); var sB := RaidLoot.grant("B", "normal", rng); var dB := RaidLoot.data().duplicate(true)
	var relics_of := func(list: Array) -> int: return list.filter(func(r): return str(r.kind) == "relic").size()
	check("a won raid gives, by its rank (the paper's table): S 2 of Baal's obsidian hearts, 4 of Karnok's chain shards, 15 sulphur crystals and 500 renown coins, a relic sure (and the title 「일식을 부순 자」 the first time); A 1 · 3 · 10 and 350; B 0 · 2 · 6 and 220; C 4 crystals and 120; the Nightmare's materials half as many again (A: 1 · 4 · 15)",
		dS.mat == {"heart": 2, "shard": 4, "sulfur": 15} and int(dS.coins) == 500 and relics_of.call(sS) >= 1 and (dS.titles as Array).has("eclipse_breaker")
		and dC.mat == {"heart": 0, "shard": 0, "sulfur": 4} and int(dC.coins) == 120 and dB.mat == {"heart": 0, "shard": 2, "sulfur": 6} and int(dB.coins) == 220
		and dA.mat == {"heart": 1, "shard": 4, "sulfur": 15} and int(dA.coins) == 350, [dS.mat, dS.relics, dC.mat, dB.mat, dA.mat, sS.map(func(r): return RaidLoot.line(r))])
	# each of the party rolls for his people's relic: over many raids, the paper's chances (B 8% each, so 0.32 a raid; S at least one)
	var got_b := 0; var got_s := 0; var s_none := 0; var by_race := {}
	for i in 600:
		fresh.call(); var l := RaidLoot.grant("B", "normal", rng); got_b += relics_of.call(l)
		for r: Dictionary in l:
			if str(r.kind) == "relic": by_race[str(RaidLoot.RELICS[str(r.id)].of)] = true
		fresh.call(); var l2 := RaidLoot.grant("S", "normal", rng); var n2: int = relics_of.call(l2); got_s += n2
		if n2 == 0: s_none += 1
	check("each of the party rolls for his own people's relic (the elf the abyss wings, the dwarf the obsidian ward, the orc Karnok's axe, the demon Baal's core): at B 8%% each (%.2f a raid over 600, the paper's 0.32), at S 35%% each with one sure (%.2f a raid, never none)" % [got_b / 600.0, got_s / 600.0],
		absf(got_b / 600.0 - 0.32) < 0.08 and s_none == 0 and got_s / 600.0 > 1.45 and got_s / 600.0 < 1.75 and by_race.size() == 4, [got_b, got_s, s_none, by_race.keys()])
	# a relic you have, come again: ten crystals; the Abyssal's S: a choice box and its title; deeds: the looks
	fresh.call(); RaidLoot.data().relics = RaidLoot.RELICS.keys().duplicate()
	var dup := RaidLoot.grant("S", "normal", rng); var dup_n: int = dup.filter(func(r): return str(r.kind) == "dup").size()
	var dup_ok: bool = dup_n >= 1 and int(RaidLoot.data().mat.sulfur) == 15 + 10 * dup_n
	fresh.call(); var ab := RaidLoot.grant("S", "abyss", rng, 6.5); var dab := RaidLoot.data()
	var ab_ok: bool = int(dab.boxes) == 1 and (dab.titles as Array).has("abyss_tamer") and (dab.looks as Array).has("vfx_eclipse") and (dab.looks as Array).has("frame_obsidian") and RaidLoot.wearing("vfx_eclipse") and not (dab.looks as Array).has("charm_mace")
	fresh.call(); RaidLoot.grant("C", "nightmare", rng); var nm_first: bool = RaidLoot.has_look("charm_mace") and RaidLoot.has_look("frame_obsidian")
	fresh.call(); RaidLoot.data().looks = RaidLoot.SKINS.duplicate(); RaidLoot.grant("S", "abyss", rng); var all_skins: bool = int(RaidLoot.data().boxes) == 0 and int(RaidLoot.data().coins) == 500 + 2000
	check("a relic you have already comes as ten sulphur crystals; an S on the Abyssal gives a mythic skin's choice box and 「심연을 길들인 대마법사」 (2,000 coins when every skin is yours); the eclipse ended within 8 s gives the eclipse elimination, a win past the Normal the obsidian frame, the first on the Nightmare Karnok's miniature mace",
		dup_ok and ab_ok and nm_first and all_skins, [dup_ok, dab, nm_first, all_skins])
	# ---- the workshop ----
	fresh.call(); var d := RaidLoot.data()
	var poor: bool = not RaidLoot.craft_relic("rl_chain") and not RaidLoot.craft_skin("skin_orc")
	d.mat.heart = 17; d.mat.sulfur = 30; d.mat.shard = 20; d.coins = 2000
	var made1 := RaidLoot.craft_relic("rl_chain"); var again := RaidLoot.craft_relic("rl_chain"); var left1: Dictionary = d.mat.duplicate()
	var made2 := RaidLoot.craft_skin("skin_orc"); var worn := RaidLoot.wearing("skin_orc") and RaidLoot.skin_of("orc") == "skin_orc"
	RaidLoot.wear("skin_orc", false); var off := RaidLoot.skin_of("orc") == ""
	d.boxes = 1; var boxed := RaidLoot.craft_skin("skin_elf", true); var boxed2 := RaidLoot.craft_skin("skin_dwarf", true)
	check("the tower's alchemy workshop: a relic made for sure for 5 hearts and 30 crystals (the one you pick, not one you have); a mythic skin smelted for 12 hearts, 20 chain shards and 2,000 coins, worn at once and taken off at will; a choice box gives one free",
		poor and made1 and not again and left1 == {"heart": 12, "shard": 20, "sulfur": 0} and made2 and worn and off and d.mat == {"heart": 0, "shard": 0, "sulfur": 0} and int(d.coins) == 0 and boxed and not boxed2 and RaidLoot.has_look("skin_elf"),
		[made1, again, left1, made2, worn, off, boxed, boxed2])
	# ---- the difficulties ----
	fresh.call(); var open0: Array = RaidLoot.DIFF_ORDER.map(func(k): return RaidLoot.diff_open(k))
	RaidLoot.data().cleared = ["normal"]; var open1: Array = RaidLoot.DIFF_ORDER.map(func(k): return RaidLoot.diff_open(k))
	Store.settings.raidDiff = "abyss"; var fall_back := RaidLoot.picked() == "nightmare" or RaidLoot.picked() == "normal"
	RaidLoot.data().cleared = ["normal", "nightmare"]; var picked_abyss := RaidLoot.picked() == "abyss"
	var made := {}
	for k: String in RaidLoot.DIFF_ORDER:
		Store.settings.raidDiff = k; gm.begin(13); var md2: ModeRaid = gm.rm.mode
		made[k] = [md2.revives, int(md2.karnok.max_hp), int(md2.baal.max_hp), md2.record_key(), md2.eclipse_time(), md2.boss_speed()]
	var dmg_k := 0.0
	if true:   # (a lord's blow by the Abyssal: half as hard again)
		var md3: ModeRaid = gm.rm.mode; dmg_k = md3.dmg_mul(md3.baal, md3.party()[0])
	check("the difficulties (the paper's): the Normal (10 comebacks), the Nightmare (the lords' health +45%, their blows +25%, their moves 15% quicker, 5 comebacks) and the Abyssal (+90%, +50%, no comebacks, the eclipse 9 s); each opens once the one before it is won; each keeps its own best time and rank",
		open0 == [true, false, false] and open1 == [true, true, false] and fall_back and picked_abyss
		and made.normal == [10, 8000, 22000, "t13", 12.0, 1.0] and made.nightmare == [5, 11600, 31900, "t13n", 12.0, 1.15] and made.abyss == [0, 15200, 41800, "t13a", 9.0, 1.15] and is_equal_approx(dmg_k, 1.5), [open0, open1, made, dmg_k])
	# ---- the relics at work (the raid only) ----
	Store.settings.raidDiff = "normal"; fresh.call(); RaidLoot.data().relics = RaidLoot.RELICS.keys().duplicate(); RaidLoot.data().ward = "elf"
	Store.settings.realmRace = "demon"; gm.begin(13)
	var rm: Realm = gm.rm; var md: ModeRaid = rm.mode; var kit: RealmKit = rm.kit; rm.log_on = true; rm.ai_off = true
	var step := func(secs: float, dt := 1.0 / 60.0) -> void:
		var t := 0.0
		while t < secs - 1e-9: pl.update(dt, cam, 0.0); gm.rm.update(dt); w.road.update(dt, pl); t += dt
	var party: Array = md.party(); var EL: Realm.Fighter = party[0]; var DW: Realm.Fighter = party[1]; var OR: Realm.Fighter = party[2]; var DM: Realm.Fighter = party[3]
	var carried: bool = DM.rune("rl_eclipse") and OR.rune("rl_chain") and EL.rune("rl_wing") and EL.rune("rl_ward") and not DW.rune("rl_ward") and kit.charges(EL) == 2 and kit.charges(DW) == 1
	# the demon's eclipse core: at 80% heat the overload, 95% held four seconds, its embers through and a quarter again as hard
	var put := func(f: Realm.Fighter, p: Vector3) -> void:
		f.pos = p; f.vel = Vector3.ZERO; f.vy = 0.0; rm.astray(f)
		if f.me: pl.pos = p; pl.vel = Vector3.ZERO
	var A := DemonRoad.CHECK[0] + Vector3(6, 0, 0)
	put.call(DM, A); DM.heat = 81.0; DM.fire_t = 0.0
	kit.act(DM, {"fire": true}, 1.0 / 60.0); var over_on: bool = DM.relic_t > 3.9 and is_equal_approx(DM.heat, 95.0) or (DM.relic_t > 3.9 and DM.heat >= 95.0)
	var em: Dictionary = kit.shots[kit.shots.size() - 1] if not kit.shots.is_empty() else {}
	var em_ok: bool = em.get("pierce", false) and absf(float(em.get("dmg", 0.0)) - float(Races.STAFF.dmg) * 1.25) < 0.01
	for k in 200: DM.fire_t = 0.0; kit.act(DM, {"fire": true}, 1.0 / 60.0)
	var held95: bool = DM.seal_t <= 0.0 and DM.heat <= 95.0 + 0.01
	for k in 80: kit.act(DM, {}, 1.0 / 60.0)
	var over_off: bool = DM.relic_t <= 0.0 and DM.relic_cd > 0.0 and DM.relic_cd <= 12.0 - 4.0 + 0.1
	check("Baal's eclipse furnace core (the demon's, slot A): at 80% heat the eclipse overload, four seconds held at 95% with no sealing however much he fires, embers that go through whoever they meet, a quarter again as hard; twelve seconds before it comes again",
		carried and over_on and em_ok and held95 and over_off, [carried, over_on, em, held95, DM.relic_t, DM.relic_cd])
	kit.clear()
	# Karnok's axe (the orc's, slot A): through three of them, each hauled to two metres before him; one of them felled by the sword within three seconds: the axe again at once
	var G := DemonRoad.CHECK[1]; put.call(OR, G + Vector3(-12, 0, 0)); OR.aim = Vector3(1, 0, 0); OR.yaw = atan2(-OR.aim.x, -OR.aim.z); OR.alt_cd = 0.0
	var foes: Array = md.demons().filter(func(f): return Fiends.kind_of(f) == "guard").slice(0, 3)
	for i in foes.size():
		var e: Realm.Fighter = foes[i]; put.call(e, G + Vector3(-4.0 + i * 3.0, 0, 0)); e.brain.awake = true; e.hp = e.max_hp
	kit.act(OR, {"alt": true}, 1.0 / 60.0)
	for k in 40: kit.step(1.0 / 60.0)
	var hauled: Array = foes.map(func(e: Realm.Fighter) -> float: return Vector2(e.pos.x - (OR.pos.x + 2.0), e.pos.z - OR.pos.z).length())
	var hauled_ok: bool = hauled.all(func(dd: float) -> bool: return dd < 1.5) and foes.all(func(e: Realm.Fighter) -> bool: return e.chain_by == OR.id)
	var cd_was := OR.alt_cd; var V: Realm.Fighter = foes[0]; V.hp = 1.0
	rm.hurt(V, 99.0, "physical", OR, {"melee": true, "src": "sword1"}); var reset: bool = cd_was > 1.0 and not V.alive and OR.alt_cd == 0.0
	check("Karnok's chain execution axe (the orc's, slot A): his chain axe goes through three of them and hauls them all to two metres before him; one it holds felled by the great sword within three seconds, and the axe is ready again at once",
		hauled_ok and reset, [hauled, cd_was, OR.alt_cd])
	# the abyss wings (the elf's, slot B): two wind steps, two jumps in the air for you; a head shot from the air at 2.5
	EL.grounded = false; var head_air := kit._xbow_head(EL); EL.grounded = true; var head_ground := kit._xbow_head(EL)
	rm.switch_me(EL); step.call(1.0 / 60.0); var air2: bool = pl.air_max == 2
	check("the abyss wings' constellation (the elf's, slot B): Shift twice before it needs to come back, two jumps in the air before you land, and the crossbow's head shots from the air at 2.5 (2.0 on the ground)",
		kit.charges(EL) == 2 and EL.skill_n == 2 and air2 and is_equal_approx(head_air, 2.5) and is_equal_approx(head_ground, 2.0), [EL.skill_n, pl.air_max, head_air, head_ground])
	# the obsidian ward (anyone's, slot C; here the elf carries it): a parry shields those within six metres with 50 and the turned missile bursts where it lands
	put.call(EL, A); put.call(DW, A + Vector3(-1, 0, 2.5)); put.call(OR, A + Vector3(0, 0, 9)); EL.shield = 0.0; DW.shield = 0.0; OR.shield = 0.0
	EL.aim = Vector3(1, 0, 0); EL.parry_t = 0.4
	var foe: Realm.Fighter = foes[1]; put.call(foe, A + Vector3(14, 0, 0)); foe.hp = foe.max_hp; foe.inv = 0.0
	var b2: Realm.Fighter = foes[2]; put.call(b2, A + Vector3(15.5, 0, 1.5)); b2.hp = b2.max_hp; b2.inv = 0.0
	kit.shoot({"kind": "fspear", "pos": A + Vector3(3.0, 1.2, 0), "vel": Vector3(-30, 0, 0), "life": 2.0, "team": "them", "by": foe, "r": 0.1, "dmg": 26.0, "elem": "fire"})
	for k in 60: kit.step(1.0 / 60.0)
	var shielded: bool = EL.shield >= 49.0 and DW.shield >= 49.0 and OR.shield < 1.0
	var burst_hit: bool = b2.hp < b2.max_hp - 100.0 or not b2.alive
	check("the obsidian ward's relic (anyone's, slot C: with whoever you gave it to in the workshop): a parry gives each of the party within six metres a shield of 50, and the missile turned back bursts where it lands, 180 of fire four metres round",
		shielded and burst_hit and rm.log.any(func(e): return str(e[0]) == "ward_boom"), [EL.shield, DW.shield, OR.shield, b2.hp, b2.max_hp])
	# the relics are the raid's: nowhere else does one go into a slot
	Store.settings.realmMode = "sanctum"; Store.settings.realmRace = "orc"; gm.begin(10)
	var not_there: bool = gm.rm != null and not gm.rm.mode.relics() and not gm.rm.fit_relic(gm.rm.me, "rl_chain") and not gm.rm.me.rune("rl_chain") and not gm.rm.buy(gm.rm.me, "rl_chain")
	check("the legendary relics are for the raid (PvE, as the paper says): in the four peoples' battles none goes into a slot", not_there)
	# ---- the looks ----
	fresh.call(); var dd2 := RaidLoot.data(); dd2.looks = ["skin_orc", "skin_demon", "skin_elf", "skin_dwarf", "vfx_eclipse", "frame_obsidian", "charm_mace"]; dd2.wear = dd2.looks.duplicate()
	Store.settings.realmRace = "orc"; gm.begin(13); rm = gm.rm; md = rm.mode; rm.cam = cam; step.call(1.0 / 60.0)   # (the weapon in your hands hangs from the camera)
	var lk := rm.look; var held_keys: Array = lk.models.keys()
	var skin_m: String = RaceArt.SKIN_PAL.elf.marble   # (the corrupted starlight crossbow: black-violet stone for white marble)
	var recolored: bool = _has_col((RaceArt.body("elf", "us", true).ar as Mesh), skin_m) and not _has_col((RaceArt.body("elf", "us", false).ar as Mesh), skin_m) \
		and _has_col(((lk.rigs.elf.root as Node3D).get_child(0) as MeshInstance3D).mesh, skin_m)
	var ally: Realm.Fighter = md.party()[0]; lk.build(ally); var ally_sk: bool = rm.kit.mine(ally)
	var gauge_ok: bool = lk.gauge != null and lk.orbit != null and lk.charm != null
	var victim: Realm.Fighter = md.demons()[0]; victim.inv = 0.0; var g0: int = lk._ghosts.size(); rm.slay(victim, rm.me)
	var popped: bool = lk._ghosts.size() > g0 and lk._ghosts.any(func(q): return q.has("pop"))
	check("the mythic looks, worn: each people's weapon in its skin's colours in your hands and on the party's bodies (6-A: all of them yours), the furnace cannon's pressure gauge and the obsidian staff's shards, Karnok's mace hanging from the weapon; felled by you, a small black sun over the head bursts",
		recolored and ally_sk and gauge_ok and popped, [held_keys, recolored, ally_sk, gauge_ok, popped])
	var M := HudMain.new(); M.f_title = load("res://fonts/blackhansans_BlackHanSans-Regular.ttf"); M.f_bold = load("res://fonts/ibmplexsanskr_IBMPlexSansKR-SemiBold.ttf"); M.f_mono = load("res://fonts/ibmplexmono_IBMPlexMono-SemiBold.ttf"); M.f_body = M.f_bold
	M.game = gm; M.player = pl; M.cam = cam
	var hud := Hud.new(); hud.m = M; var rh: RealmHud = hud.realm
	var rec := DrawRec.new(); rh.draw(hud, rec, Vector2(1280, 720), Vector2(640, 360), false); var with_frame := rec.polys
	RaidLoot.wear("frame_obsidian", false); var rec2 := DrawRec.new(); rh.draw(hud, rec2, Vector2(1280, 720), Vector2(640, 360), false)
	check("the tower conqueror's obsidian frame: gold-edged runes round your health and your weapon at the bottom of the screen, while it is on", with_frame >= rec2.polys + 8, [with_frame, rec2.polys])
	# ---- the screens ----
	var R := Reward.new(); R.m = M; add_child(R); Snd.keep_log = true; Snd.played.clear()
	var list := [{"kind": "mat", "id": "heart", "n": 2, "name": RaidLoot.MAT_NAME.heart}, {"kind": "coins", "id": "coins", "n": 500, "name": RaidLoot.COIN_NAME}, {"kind": "relic", "id": "rl_wing", "n": 1, "name": str(RaidLoot.RELICS.rl_wing.name)}]
	R.start_spoils(list, "S", "nightmare", Vector2(1280, 720)); R.update(1.5); var rc := DrawRec.new(); R.draw(rc)
	var cr := Reward.card_rect(Vector2(1280, 720), 3)
	check("a raid won: its spoils shown big over the fight, the rank on the ribbon, a row for each (the relic in gold), the difficulty and where it is kept under them, a fanfare and the relic's chord",
		R.on() and R.kind == "spoils" and rc.has("토벌 보상 · 등급 S") and rc.has(RaidLoot.line(list[0])) and rc.has(RaidLoot.line(list[2])) and rc.texts.any(func(q): return str(q[0]).begins_with("난이도 악몽")) and Snd.played.has("reward_fanfare") and Snd.played.has("rd_relic") and cr.end.y < 720.0,
		[rc.texts.map(func(q): return q[0]).slice(0, 8)])
	R.queue_free(); Snd.keep_log = false
	var wu := Ui.new(); wu.game = gm; wu.f_title = M.f_title; wu.f_body = M.f_bold; wu.f_bold = M.f_bold; wu.f_mono = M.f_mono; add_child(wu); wu._build_workshop(); wu.size = Vector2(1280, 720)
	fresh.call(); RaidLoot.data().mat = {"heart": 5, "shard": 0, "sulfur": 30}; wu.render_workshop()
	var crafts: Array = wu.ws_list.find_children("*", "Button", true, false).filter(func(b): return b.has_meta("craft"))
	var relic_btn: Button = crafts.filter(func(b): return RaidLoot.RELICS.has(str(b.get_meta("craft"))))[0]
	var skin_btn: Button = crafts.filter(func(b): return RaidLoot.SKINS.has(str(b.get_meta("craft"))))[0]
	var en_ok: bool = not relic_btn.disabled and skin_btn.disabled
	relic_btn.pressed.emit(); var after: Array = wu.ws_list.find_children("*", "Button", true, false).filter(func(b): return b.has_meta("craft") and RaidLoot.RELICS.has(str(b.get_meta("craft"))))
	var made_ok: bool = RaidLoot.data().relics.size() == 1 and after.all(func(b): return b.disabled)
	check("the workshop's screen: what you have, a card for each relic, skin, look and title; a making you can pay for is pressable and makes it (then the rest wait for more), one you cannot is not",
		en_ok and made_ok and wu.ws_list.find_children("*", "Label", true, false).any(func(l): return str(l.text).contains("바알의 흑요석 심장 0")), [en_ok, made_ok])
	wu.queue_free()
	# the briefing's difficulties (the ones not open yet shown, not pressable) and the result sheet's spoils
	var fu := Ui.new(); fu.game = gm; fu.f_title = M.f_title; fu.f_body = M.f_bold; fu.f_bold = M.f_bold; fu.f_mono = M.f_mono
	add_child(fu); fu._build_brief(); fu._build_loadout(); fu._build_shop(); fu._build_over(); fu._build_dialog()
	fu.tac = TacMap.new(); fu.tac.game = gm; fu.tac.f_mono = fu.f_mono; fu.tac.f_bold = fu.f_bold
	var diff_btns := func() -> Dictionary:
		var out := {}; var stack: Array = [fu.br_modes]
		while not stack.is_empty():
			var nd: Node = stack.pop_back()
			if nd is Button and nd.has_meta("pick") and RaidLoot.DIFF.has(str(nd.get_meta("pick"))): out[str(nd.get_meta("pick"))] = not (nd as Button).disabled
			stack.append_array(nd.get_children())
		return out
	fresh.call(); Store.settings.raidDiff = "normal"; fu.open_brief(13); var b0: Dictionary = diff_btns.call()
	RaidLoot.data().cleared = ["normal"]; fu.open_brief(13); var b1: Dictionary = diff_btns.call()
	Store.settings.raidDiff = "nightmare"; fu.open_brief(13); var nm_note: String = fu.br_note.text; var nm_title := str((gm.rm.mode as ModeRaid).diff)
	gm.rm.mode.rank = "A"; gm.spoils = [{"kind": "mat", "id": "shard", "n": 4, "name": RaidLoot.MAT_NAME.shard}, {"kind": "relic", "id": "rl_chain", "n": 1, "name": str(RaidLoot.RELICS.rl_chain.name)}]
	fu.show_result("clear"); var loot_line: String = (fu.ov.loot as Label).text; var loot_on: bool = (fu.ov.loot as Label).visible
	fu.queue_free(); gm.spoils = []
	check("6-A's briefing has the three difficulties to pick, each but the Normal shut till the one before it is won (said on its button), and says what the picked one is; the result sheet lists what the raid gave and what is kept",
		b0 == {"normal": true, "nightmare": false, "abyss": false} and b1 == {"normal": true, "nightmare": true, "abyss": false} and nm_title == "nightmare" and nm_note.contains("난이도 악몽") and nm_note.contains("파티 부활 5회")
		and loot_on and loot_line.contains("카르녹의 룬 사슬 파편 ×4") and loot_line.contains("전설 룬 유물 · 카르녹의 연쇄 집행 도끼") and loot_line.contains("보관 중"), [b0, b1, nm_title, loot_line])
	Store.settings.raidDiff = "normal"; Store.settings.realmRace = "elf"; Store.settings.realmMode = "solo"
	reset_test_state(); rm = null

func _raid_fights(gm: Game, _en: Enemies, pl: Player, _g: Guns, _pr: Proj, w: World, cam: Camera3D, _fxn: Fx, _lt) -> void:
	reset_test_state(); seed(613)
	Store.settings.realmRace = "dwarf"; Store.settings.realmBomb = "oil"
	gm.begin(13); var rm: Realm = gm.rm; var md: ModeRaid = rm.mode; var kit: RealmKit = rm.kit; var R: DemonRoad = w.road; var fd: Fiends = md.fiends
	rm.log_on = true; var raid_cards: Array = []; gm.on_card = func(t: String, c: Color, at: Vector3, h: float) -> void: raid_cards.push_back([t, c, at, h])
	var step := func(secs: float, dt := 1.0 / 60.0) -> void:
		var t := 0.0
		while t < secs - 1e-9: pl.update(dt, cam, 0.0); gm.rm.update(dt); w.road.update(dt, pl); t += dt
	var party: Array = md.party(); var EL: Realm.Fighter = party[0]; var DW: Realm.Fighter = party[1]; var OR: Realm.Fighter = party[2]; var DM: Realm.Fighter = party[3]
	var put := func(f: Realm.Fighter, p: Vector3) -> void:   # (someone set down somewhere: you, through the player)
		f.pos = p; f.vel = Vector3.ZERO; f.vy = 0.0; rm.astray(f)
		if f.me: pl.pos = p; pl.vel = Vector3.ZERO
	var logged := func(what: String, src: String) -> int:
		var n := 0
		for e: Array in rm.log:
			if str(e[0]) == what and (src == "" or str(e[e.size() - 1]) == src): n += 1
		return n
	# ---- the road ----
	var kinds := {}
	for f: Realm.Fighter in md.demons(): kinds[Fiends.kind_of(f)] = int(kinds.get(Fiends.kind_of(f), 0)) + 1
	var seals_up: bool = R.seals.size() == 3 and R.seals.all(func(q): return not q.open)
	var gate_shut := Phys.collide_at(DemonRoad.GATE_X1, 0.05, 0.0, 0.4, 1.8) != null
	var door_shut := Phys.collide_at(DemonRoad.TC.x - DemonRoad.T_OUT + 0.3, 0.05, 0.0, 0.3, 1.8) != null
	var top_shut := Phys.collide_at(DemonRoad.TC.x + DemonRoad.T_OUT - 0.4, DemonRoad.T_TOP + 0.05, 0.0, 0.3, 1.6) != null
	var way: Array = rm.ai.route(DemonRoad.CHECK[0], DemonRoad.altar_point(180.0, 14.0))
	# a walk up the stair from its foot to the top floor, as the others walk (their body, a step of half a metre): no
	# fall off it and nothing overhead in the way (the top floor's edge leaves room above the last steps)
	var sw := {"p": DemonRoad.stair_point(4.0, 13.0), "fell": 0, "stuck": 0, "top": 0.0}
	var su := 4.0
	while su < 575.0:
		var to := DemonRoad.stair_point(su, 13.0); var p0: Vector3 = sw.p
		for k in 8:
			var d := Vector2(to.x - p0.x, to.z - p0.z)
			if d.length() < 0.05: break
			var mvv := d.normalized() * minf(0.3, d.length())
			p0 = Phys.move_xz(p0, mvv.x, mvv.y, RealmAI.MOVE_R, RealmAI.MOVE_H, 0.5)[0]
			var gy := Phys.ground_at(p0.x, p0.y, p0.z, RealmAI.MOVE_R)
			if p0.y - gy > 1.0: sw.fell = int(sw.fell) + 1
			p0.y = gy
		if Vector2(to.x - p0.x, to.z - p0.z).length() > 0.6: sw.stuck = int(sw.stuck) + 1
		sw.p = p0; sw.top = maxf(float(sw.top), p0.y); su += 2.0
	check("6-A's road: from the camp in the wood to the sky altar, each way on shut by a seal of red light (the ruined gate's east way, the tower's door, its top floor's east door); the waypoints lead all the way; the stair round the tower's inside climbs to its top floor (24 m) with nothing overhead in the way and nobody walking off it into the well",
		seals_up and gate_shut and door_shut and top_shut and way.size() > 40 and int(sw.fell) == 0 and int(sw.stuck) == 0 and float(sw.top) > DemonRoad.T_TOP - 0.2 and Phys.PIT.y == DemonRoad.LAVA,
		[seals_up, gate_shut, door_shut, top_shut, way.size(), sw])
	# ---- the party ----
	var races: Array = party.map(func(f): return f.race)
	var party_ok: bool = races == Races.ORDER and DW.me and rm.me == DW and party.all(func(f): return f.alive and f.name == str(Races.R[f.race].name) and f.pos.distance_to(DemonRoad.CHECK[0]) < 4.0)
	var asleep: bool = md.demons().all(func(f): return not f.brain.get("awake", false))
	check("the party: one of each people in the peoples' order (the keys 1 to 4), you the one picked on the briefing (here the dwarf), all at the camp; the demons at their posts and asleep: 15 guards (12 at the gate, 3 on the bridge's landing), 4 snipers on their pillars, the lava beast, 6 tower defenders, Karnok on the balcony, Baal on the altar; ten comebacks for the party",
		party_ok and kinds == {"guard": 15, "sniper": 4, "beast": 1, "defender": 6, "karnok": 1, "baal": 1} and asleep and md.cp == 0 and md.revives == 10 and rm.all.size() == 32, [races, kinds, asleep])
	# ---- into another's shoes ----
	rm.press["switch"] = true; step.call(1.0 / 60.0)
	var sw1: bool = rm.me == OR and OR.me and not DW.me and not DW.body.is_empty() and OR.body.is_empty() and is_equal_approx(pl.max_hp, OR.max_hp) and pl.pos.distance_to(OR.pos) < 0.05 and is_equal_approx(pl.eye, OR.eye)
	rm.press["switch_0"] = true; step.call(1.0 / 60.0); var held_back := rm.me == OR   # (not again so soon)
	step.call(ModeRaid.SWITCH_CD); rm.press["switch_0"] = true; step.call(1.0 / 60.0)
	var sw2: bool = rm.me == EL and pl.air_max == 1 and is_equal_approx(pl.hp, EL.hp)
	DW.inv = 0.0; rm.slay(DW, null); step.call(ModeRaid.SWITCH_CD + 0.05); rm.press["switch"] = true; step.call(1.0 / 60.0)
	var sw3: bool = rm.me == OR   # (the dwarf down: passed over)
	check("Tab (or 1 to 4) puts you into another of the party's shoes: you see from where he stands, with his health, his height and his people's own jumps, and the one you were goes on by himself, seen again; not twice in half a second; one who is down is passed over",
		sw1 and held_back and sw2 and sw3, [sw1, held_back, sw2, sw3])
	# ---- falling and coming back ----
	var back0: bool = DW.back_t > ModeRaid.BACK - 1.0 and md.revives == 9 and md.deaths == 1
	step.call(ModeRaid.BACK + 0.2)
	var back1: bool = DW.alive and DW.pos.distance_to(DemonRoad.CHECK[0]) < 4.0 and md.revives == 9
	md.revives = 0; OR.inv = 0.0; rm.slay(OR, null)
	var none_left: bool = OR.back_t < 0.0 and rm.me == OR
	step.call(ModeRaid.AUTO_SWITCH + 0.1)
	var moved_on: bool = rm.me != OR and rm.me.alive and rm.me.me and md.outcome == ""
	check("the party's ten comebacks are shared: a fallen one is back at the last checkpoint 8 s later, one comeback the fewer; with none left he stays down, and if he was you, you are in the shoes of another still standing a moment later",
		back0 and back1 and none_left and moved_on, [back0, back1, none_left, moved_on, md.revives])
	md.revives = 10; rm.back(OR); OR.inv = 0.0
	# ---- the camp ----
	var you: Realm.Fighter = rm.me; var guard: Realm.Fighter = null
	for f: Realm.Fighter in md.demons():
		if Fiends.kind_of(f) == "guard": guard = f; break
	var plain_mul := md.dmg_mul(you, guard)
	put.call(you, R.bless_at); step.call(0.1)
	var blessed_mul := md.dmg_mul(you, guard)
	put.call(DM, R.crates[0] + Vector3(0, 0, 1.0)); DM.bombs = 0; DM.bomb_t = 9.0; step.call(0.1)
	put.call(EL, R.crates[1] + Vector3(0, 0, 1.0)); EL.ammo = 0; EL.reload_t = 0.0; step.call(0.1)
	var supplied: bool = DM.bombs == DM.bomb_kinds.size() and EL.ammo == kit.mag(EL)
	var altar_here := false
	put.call(you, R.altar_at + Vector3(0, 0, 1.6)); altar_here = md.altar_ok()
	put.call(you, DemonRoad.CHECK[1]); var altar_away := md.altar_ok()
	check("the camp: its blessing circle (whoever steps in it does 15% more for a minute and a half), its supply crates (the weapon loaded and the bombs back), its rune altar (open beside it, not out on the road)",
		is_equal_approx(plain_mul, 1.0) and is_equal_approx(blessed_mul, 1.15) and supplied and altar_here and not altar_away, [plain_mul, blessed_mul, supplied, altar_here, altar_away])
	# ---- the gate: its guards wake, its seal lifts once they are down, and whoever stands is whole again ----
	for f: Realm.Fighter in party: put.call(f, DemonRoad.CHECK[1] + Vector3(0, 0, party.find(f) * 1.5 - 2.0))
	step.call(0.3)
	var woke := 0
	for f: Realm.Fighter in md.demons():
		if int(f.brain.get("sec", -1)) == 1 and f.brain.get("awake", false): woke += 1
	EL.hp = 20.0; EL.burn = 5.0; EL.burn_t = 3.0
	for f: Realm.Fighter in md.demons():
		if int(f.brain.get("sec", -1)) == 1: f.inv = 0.0; rm.slay(f, you)
	for s9: Dictionary in kit.shots: rm.look.shot_gone(s9)
	kit.shots.clear()   # (their spears still in the air: not to land after)
	step.call(0.2)
	var gate_open := Phys.collide_at(DemonRoad.GATE_X1, 0.05, 0.0, 0.4, 1.8) == null
	check("the ruined gate: its twelve guards wake as the party comes in; once they are down its seal lifts (the checkpoint moves on with the party) and whoever of the party stands is whole again, the fire on him out",
		woke == 12 and md.cleared.has(1) and gate_open and md.cp == 1 and is_equal_approx(EL.hp, EL.max_hp) and EL.burn_t <= 0.0, [woke, md.cleared, gate_open, md.cp, EL.hp])
	# ---- the lava ----
	var rev0 := md.revives
	put.call(DM, Vector3(0.0, DemonRoad.LAVA + 0.2, 20.0)); DM.inv = 2.0; step.call(0.1)
	check("whoever falls into the lava is done for, a comeback or not (not even the moments after coming back keep him)", not DM.alive and logged.call("down", "lava") >= 1 and md.revives == rev0 - 1, [DM.alive, md.revives])
	step.call(ModeRaid.BACK + 0.2)
	# ---- Karnok ----
	for f: Realm.Fighter in md.demons():
		if int(f.brain.get("sec", -1)) == 2 or Fiends.kind_of(f) == "defender": f.inv = 0.0; rm.slay(f, you)
	step.call(0.2)
	var K: Realm.Fighter = md.karnok
	var door_open := Phys.collide_at(DemonRoad.TC.x - DemonRoad.T_OUT + 0.3, 0.05, 0.0, 0.3, 1.8) == null
	for f: Realm.Fighter in party: put.call(f, Vector3(DemonRoad.TC.x - 4.0 + party.find(f) * 1.5, 0.0, 2.0))
	step.call(0.5)
	var anchors: Array = kit.things.filter(func(th): return str(th.kind) == "anchor" and float(th.hp) > 0.0)
	var k_awake: bool = K.brain.get("awake", false) and md.boss_up == K and anchors.size() == 2
	var k_card: bool = raid_cards.size() == 1 and str(raid_cards[0][0]) == str(K.name) and raid_cards[0][1] == ModeRaid.CARD_COL.karnok and (raid_cards[0][2] as Vector3).distance_to(K.pos) < 3.0 and absf(float(raid_cards[0][3]) - float(Fiends.KINDS.karnok.h)) < 1e-6
	K.shield = 500.0; step.call(1.0); var regen := K.shield - 500.0
	var a0: Dictionary = anchors[0] if anchors.size() > 0 else {}
	var by_fire := kit.hurt_thing(a0, 100.0, "fire", you) if not a0.is_empty() else -1.0
	var by_arcane := kit.hurt_thing(a0, 100.0, "arcane", you) if not a0.is_empty() else -1.0
	for th: Dictionary in anchors: kit.hurt_thing(th, 99999.0, "physical", you)
	K.shield = 500.0; step.call(1.0); var regen2 := K.shield - 500.0
	check("Karnok: the section's seal at the tower's door lifted with the bridge cleared; he wakes as the party comes into the tower (his bar up at the screen's top), and his two obsidian crystals in the well mend his shield 200 a second; only arcane and physical blows break them (fire does nothing to them); once both are broken his shield mends no more",
		door_open and k_awake and absf(regen - 200.0) < 20.0 and by_fire == 0.0 and by_arcane > 0.0 and regen2 <= 0.01, [door_open, k_awake, regen, by_fire, by_arcane, regen2])
	# his javelin turned back by a dagger held up: 450 whatever, and 1,000 off his shield
	rm.ai_off = true   # (the others stand by: what is done to him is only this)
	var ka := atan2(K.pos.z - DemonRoad.TC.y, K.pos.x - DemonRoad.TC.x) + 0.45
	put.call(you, Vector3(DemonRoad.TC.x + cos(ka) * 12.0, DemonRoad.T_TOP, DemonRoad.TC.y + sin(ka) * 12.0)); step.call(1.0 / 60.0)
	K.shield = 1200.0; var kh0 := K.hp; var p0 := md.parries
	var face := func() -> void:   # (you look at him: the dagger turns it back the way you look)
		var dv := (K.feet_mid() - you.eye_at()).normalized(); pl.yaw = atan2(-dv.x, -dv.z); pl.pitch = asin(clampf(dv.y, -1.0, 1.0)); you.aim = dv
	face.call(); you.parry_t = 0.4; you.parry_cd = 9.0
	var jv := fd._throw(K, "jav", you.feet_mid(), float(Fiends.KARNOK.jav_speed), float(Fiends.KARNOK.jav), {"shove": 4.0, "turned_dmg": float(Fiends.KARNOK.jav_back), "turned_cut": float(Fiends.KARNOK.jav_cut), "r": 0.22, "life": 4.0})
	var tt := 0.0
	while tt < 3.0 and kit.shots.has(jv): face.call(); you.parry_t = maxf(you.parry_t, 0.05); step.call(1.0 / 60.0); tt += 1.0 / 60.0
	rm.ai_off = false
	check("…his chain javelin, met by the rune dagger held up (F), goes back into him: 450 whatever his armour, and a thousand off his shield (the rank counts these)",
		md.parries == p0 + 1 and is_equal_approx(K.shield, 0.0) and absf((kh0 - K.hp) - (float(Fiends.KARNOK.jav_back) - 200.0)) < 1.0, [md.parries, K.shield, kh0 - K.hp])
	# his second phase: down off the balcony onto the stair's middle
	rm.ai_off = true   # (the others stand by again: only what the checks do reaches him)
	K.hp = K.max_hp * 0.49; step.call(float(Fiends.KARNOK.roar) + 0.6)
	var on_st := DemonRoad.on_stair(K.pos)
	var phase2: bool = int(K.brain.get("phase", 1)) == 2 and not on_st.is_empty() and absf(float(on_st[0]) - DemonRoad.SPIRAL * 0.5) < 40.0
	# the hook: someone hauled to him, then the axe; his chest's core shot through (700) or a bomb on him stops it
	var hook := func() -> Realm.Fighter:
		K.brain.hook_t = 0.0; K.brain.spin_t = 99.0; K.brain.state = "idle"; K.brain.stagger = 0.0
		for f: Realm.Fighter in party:
			if f.alive: put.call(f, DemonRoad.stair_point(float(DemonRoad.on_stair(K.pos)[0]) + 6.0 + party.find(f) * 3.0, 13.0))
		var t2 := 0.0
		while t2 < 3.0 and str(K.brain.get("state", "")) != "hook_wind": step.call(1.0 / 60.0); t2 += 1.0 / 60.0
		return K.brain.get("victim")
	var v1: Realm.Fighter = hook.call()
	var hauled: bool = v1 != null and v1.pos.distance_to(K.pos) < K.R + 2.5 and v1.stun_t > 0.0
	rm.hurt(K, 750.0, "physical", you, {"fixed": true}); step.call(0.05)
	var cut1: bool = float(K.brain.get("stagger", 0.0)) > 0.0 and str(K.brain.state) != "hook_wind" and v1 != null and v1.alive
	step.call(float(Fiends.KARNOK.stagger) + 0.1)
	var v2: Realm.Fighter = hook.call()
	var bomb_at := K.pos + Vector3(1.0, 0.5, 0.0)
	kit.flask_burst({"bomb": "oil", "by": you, "team": "us"}, bomb_at); step.call(0.05)
	var cut2: bool = float(K.brain.get("stagger", 0.0)) > 0.0 and v2 != null and v2.alive
	step.call(float(Fiends.KARNOK.stagger) + 0.1)
	var v3: Realm.Fighter = hook.call(); var ex0: int = logged.call("down", "execute")
	if v3 != null: v3.inv = 0.0
	step.call(float(Fiends.KARNOK.hook_wind) + 0.2)
	var axed: bool = v3 != null and logged.call("down", "execute") == ex0 + 1
	rm.ai_off = false
	check("…at half his health he roars and comes down onto the stair's middle; his hook hauls one of the party to his feet and holds him, and 2.2 s later the axe falls on him (an end, whoever it is); 700 into him meanwhile (his chest's red core), or an alchemical bomb bursting on him, stops it and he reels",
		phase2 and hauled and cut1 and cut2 and axed, [phase2, on_st, hauled, cut1, cut2, axed, v1.pos.distance_to(K.pos) if v1 != null else -1.0, v3 != null])
	step.call(ModeRaid.BACK + 0.3)
	# Karnok down: the top floor's door opens; the corrupted core: the party's ultimates ready, 400 shards each, the altar
	K.inv = 0.0; rm.slay(K, you); step.call(0.2)
	var top_open := Phys.collide_at(DemonRoad.TC.x + DemonRoad.T_OUT - 0.4, DemonRoad.T_TOP + 0.05, 0.0, 0.3, 1.6) == null
	var shards0 := rm.me.shards   # (yours: the others spend theirs on runes as soon as they have it)
	for f: Realm.Fighter in party: f.gauge = 0.0
	put.call(you, ModeRaid.ALTAR_B); step.call(0.1)
	var shards1 := rm.me.shards
	var cored: bool = md.core_taken and party.all(func(f): return f.gauge >= float(Races.GAUGE.max)) and shards1 - shards0 == int(ModeRaid.SHARDS.core)
	put.call(you, ModeRaid.ALTAR_B + Vector3(1.8, 0, 2.2)); var altar_b := md.altar_ok()
	check("Karnok down: the top floor's east door opens and he leaves the corrupted core there: whoever takes it fills every one of the party's ultimates and gives each 400 shards, and the rune altar beside it wakes",
		md.cleared.has(3) and top_open and cored and altar_b, [md.cleared, top_open, cored, altar_b, shards0, shards1])
	# ---- Baal ----
	var B: Realm.Fighter = md.baal; var BB := B.brain
	for f: Realm.Fighter in party:
		if not f.alive: rm.back(f)
		put.call(f, DemonRoad.altar_point(150.0 + party.find(f) * 55.0, 14.0))
	step.call(0.3)
	var b_awake: bool = BB.get("awake", false) and md.boss_up == B and md.cp == 4
	check("6-A's lords show their names big as they wake (Game.boss_card): Karnok as the party comes into the tower, Baal as it comes up on to his altar, each once, each in his own colour",
		k_card and raid_cards.size() == 2 and str(raid_cards[1][0]) == str(B.name) and raid_cards[1][1] == ModeRaid.CARD_COL.baal and absf(float(raid_cards[1][3]) - float(Fiends.KINDS.baal.h)) < 1e-6, raid_cards.map(func(q): return q[0]))
	gm.on_card = Callable()
	rm.ai_off = true; BB.bind_t = 99.0; BB.rift_t = 99.0; BB.fan_t = 99.0; BB.claw_t = 99.0
	B.shield = 2000.0; BB.calm = 0.0; BB.last = B.hp + B.shield; step.call(float(Fiends.BAAL.barrier_wait) - 0.5); var held_sh := B.shield
	step.call(2.0); var mended := B.shield - held_sh
	# the binding chains: two of the party tied to the stakes; four seconds to break each
	fd._bind(B)
	var binds: Array = BB.get("binds", []); var bound := binds.size() == 2
	var freed: Realm.Fighter = null; var dragged: Realm.Fighter = null
	if bound:
		freed = binds[0].v; dragged = binds[1].v; dragged.inv = 0.0
		kit.hurt_thing(binds[0].thing, 9999.0, "physical", you)
	var bd0: int = logged.call("down", "bind")
	step.call(float(Fiends.BAAL.bind_t) + 0.2)
	var bind_ok: bool = bound and freed.alive and logged.call("down", "bind") == bd0 + 1 and not dragged.alive
	rm.ai_off = false
	check("Baal: he wakes as the party comes up onto the altar; his fire barrier mends (80 a second) once he is left alone four seconds; his binding chains tie two of the party to the stakes at the edge: one broken in time sets its man free, the other drags his over into the lava",
		b_awake and held_sh <= 2000.0 + 0.01 and absf(mended - float(Fiends.BAAL.barrier_regen) * 1.5) < 20.0 and bind_ok, [b_awake, held_sh, mended, bound, bind_ok])
	# the sulfur rifts: red cracks over four tenths of the altar's floor (the paper's), none on the cooling circles; the
	# others step out of them onto bare floor
	var rg0 := fd.rings.size(); fd._rifts(B); var rifts: Array = fd.rings.slice(rg0)
	var cells := 0; var under := 0
	for ix in range(-26, 27):
		for iz in range(-26, 27):
			if ix * ix + iz * iz > 26 * 26: continue
			cells += 1
			for q: Dictionary in rifts:
				if Vector2(DemonRoad.AC.x + ix - q.at.x, DemonRoad.AC.y + iz - q.at.z).length() < float(q.r): under += 1; break
	var cover := float(under) / float(cells)
	var cool_free := rifts.all(func(q): return R.cools.all(func(c: Vector3): return Vector2(c.x - q.at.x, c.z - q.at.z).length() > float(q.r) + 2.0))
	var dodger: Realm.Fighter = party[1]; if not dodger.alive: rm.back(dodger)
	put.call(dodger, rifts[0].at + Vector3(0.5, 0, 0.3))
	var out_g: Dictionary = md.goal(dodger)
	var out_ok: bool = out_g.has("at") and fd.danger_at(out_g.at) == Vector3.INF and absf(float(out_g.at.y) - DemonRoad.A_Y) < 1.0 and Vector2(out_g.at.x - DemonRoad.AC.x, out_g.at.z - DemonRoad.AC.y).length() < DemonRoad.AR - 0.5
	for q: Dictionary in rifts: q.done = Callable(); q.t = 0.0
	step.call(0.05)
	check("…his sulfur rifts crack four tenths of the floor (%d circles), none on the cooling circles; one of the others standing in one steps out to bare floor" % rifts.size(),
		cover > 0.37 and cover < 0.5 and cool_free and out_ok, [cover, rifts.size(), cool_free, out_g])
	step.call(ModeRaid.BACK + 0.3)
	for f: Realm.Fighter in party:
		if f.alive: put.call(f, DemonRoad.altar_point(150.0 + party.find(f) * 55.0, 14.0))
	# the second phase: wings, up into the air, three pillars broken; the sun's cores broken bring him down
	B.hp = B.max_hp * 0.64; step.call(2.5)
	var up_now: Array = R.pillars.map(func(q): return q.up)
	var phase2b: bool = int(BB.phase) == 2 and BB.get("air", false) and B.pos.y > DemonRoad.A_Y + 10.0 and up_now == [false, true, false, true, false, true]
	fd._sun_start(B); step.call(1.0 / 60.0)
	var cores: Array = kit.things.filter(func(th): return str(th.kind) == "wcore" and float(th.hp) > 0.0)
	var imps := md.demons().filter(func(f): return f.alive and Fiends.kind_of(f) == "imp").size()
	for th: Dictionary in cores: kit.hurt_thing(th, 9999.0, "arcane", you)
	step.call(0.1)
	var crashed: bool = float(BB.get("crash", 0.0)) > 0.0 and is_equal_approx(fd.dmg_mul(you, B), float(Fiends.BAAL.crash_mul)) and md.cores_first
	put.call(you, R.pads[0]); you.inv = 0.0; step.call(0.05)
	var lifted: bool = pl.vel.y > 20.0 or you.vy > 20.0
	step.call(float(Fiends.BAAL.crash_t) + 0.5)
	check("…at 65% he spreads his wings and rises 15 m, three of the six pillars broken; the abyssal sun charges with four imps called and two violet cores on his wings: broken both, he crashes onto the floor and takes half as much again for five seconds; the altar's gravity circles throw you up at him meanwhile",
		phase2b and cores.size() == 2 and imps == 4 and crashed and lifted, [phase2b, up_now, cores.size(), imps, crashed, lifted])
	# under his sun the orc (and the dwarf) of the others make for the nearer gravity circle; thrown up and carried across
	# at the nearer wing core, it is what he strikes as he passes it
	step.call(4.0); fd._sun_start(B); step.call(1.0 / 60.0)
	var orc: Realm.Fighter = party.filter(func(f): return f.race == "orc")[0]
	if not orc.alive: rm.back(orc)
	put.call(orc, DemonRoad.altar_point(0.0, 12.0)); step.call(1.0 / 60.0)
	var orc_g: Dictionary = md.goal(orc); var to_pad: bool = orc_g.has("at") and R.pads.has(orc_g.at)
	put.call(orc, R.pads[0]); md.lift_t[orc.id] = 0.0; orc.inv = 99.0; step.call(1.0 / 60.0)
	var flung: bool = orc.leaping and orc.vy > 15.0 and Vector2(orc.vel.x, orc.vel.z).length() > 1.0
	var struck_core := false; var nearest := INF
	for k in 30:
		step.call(0.05)
		for th: Dictionary in kit.things:
			if str(th.kind) == "wcore" and float(th.hp) > 0.0: nearest = minf(nearest, orc.eye_at().distance_to(th.pos))
		var fo = md.focus(orc)
		if fo is Dictionary and str(fo.kind) == "wcore": struck_core = true
	orc.inv = 0.0
	for th: Dictionary in kit.things.filter(func(th): return str(th.kind) == "wcore" and float(th.hp) > 0.0): kit.hurt_thing(th, 9999.0, "arcane", you)
	step.call(float(Fiends.BAAL.crash_t) + 0.5)
	check("…under his sun the orc of the others makes for the nearer gravity circle; thrown up, it carries him across at the nearer wing core, and that is what he strikes as he passes it (%.1f m from it at the nearest)" % nearest,
		to_pad and flung and struck_core and nearest < 6.0, [to_pad, orc_g, flung, struck_core, nearest])
	# the third phase: down, the rim falls, no cover; his furnace halves what mends
	B.hp = B.max_hp * 0.29; step.call(2.6)
	var phase3: bool = int(BB.phase) == 3 and R.rim_down and R.pillars.all(func(q): return not q.up)
	var near_f: Realm.Fighter = null
	for f: Realm.Fighter in party:
		if f.alive: near_f = f; break
	put.call(near_f, B.pos + Vector3(3.0, 0.0, 0.0)); near_f.hp = 50.0; near_f.burn_t = 0.0
	var healed := rm.heal(near_f, 40.0)
	check("…at 30% he comes down with a slam: the altar's rim falls into the lava (the floor 30% smaller) and the last pillars with it; about him the furnace burns, and what mends there mends half as much",
		phase3 and absf(healed - 20.0) < 0.01 and md.furnace(near_f), [phase3, R.rim_down, healed])
	# the eclipse of doom: at 10%, twelve seconds to bring him down; every blow twice; a bomb on him puts it off 2.5 s
	B.hp = B.max_hp * 0.09; step.call(1.0 / 60.0)
	var ecl: bool = str(BB.state) == "eclipse" and absf(float(BB.cast) - float(Fiends.BAAL.eclipse_t)) < 0.1 and is_equal_approx(fd.dmg_mul(you, B), 2.0)
	var c0 := float(BB.cast); kit.flask_burst({"bomb": "smoke", "by": you, "team": "us"}, B.pos + Vector3(1.0, 0.5, 0.0)); var delayed := float(BB.cast) - c0
	check("…at 10% the eclipse of doom: he kneels, twelve seconds to his end of you all; every blow on him counts twice, and an alchemical bomb bursting on him puts it off 2.5 s",
		ecl and absf(delayed - float(Fiends.BAAL.eclipse_bomb)) < 0.01, [ecl, BB.get("cast"), delayed])
	# the end: Baal down, the raid won; its rank; the stage cleared, the first win's bonus, the rank kept
	var m0 := int(Store.save.money)
	B.inv = 0.0; rm.slay(B, you); step.call(0.1)
	var won: bool = md.outcome == "won" and md.rank in ["S", "A", "B", "C"] and md.eclipse_kill >= 0.0
	step.call(ModeRaid.OVER + 0.2)
	check("Baal down: the raid is won and ranked (S to C); what he called goes with him; the stage is cleared (6-B opens next), the best time and the best rank kept, and a first win pays 300,000",
		won and gm.ended and gm.result == "clear" and Store.save.cleared.has(13) and Store.save.best.has("t13") and int(Store.save.best.get("r13", 0)) == int(ModeRaid.RANK_N[md.rank]) and Store.stage_open(16)
		and int(Store.save.money) - m0 == 150000 * Store.PAY and md.demons().filter(func(f): return f.alive).is_empty(), [won, md.rank, gm.result, Store.save.best, int(Store.save.money) - m0])
	# ---- the rank, by the paper's Normal ----
	var rk := func(clock: float, deaths: int, parries: int, cores: bool, ecl_t: float) -> String:
		md.clock = clock; md.deaths = deaths; md.parries = parries; md.cores_first = cores; md.eclipse_t0 = 1.0; md.eclipse_kill = ecl_t
		return md.rank_now()
	var ranks := [rk.call(700.0, 2, 2, true, 9.0), rk.call(700.0, 2, 1, true, 7.0), rk.call(950.0, 5, 0, false, 8.0), rk.call(950.0, 5, 0, false, 8.5), rk.call(1190.0, 9, 0, false, 11.0), rk.call(1210.0, 0, 3, true, 1.0), rk.call(900.0, 10, 3, true, 1.0)]
	check("the rank (the paper's Normal): S within 12 minutes and 2 falls with two javelins turned back and the first sun's cores broken; A within 16 minutes and 5 falls with the eclipse stopped in 8 s; B within 20 minutes and 9 falls; C otherwise",
		ranks == ["S", "A", "A", "B", "B", "C", "C"], ranks)
	# ---- the eclipse completed: the raid lost ----
	reset_test_state(); seed(614); Store.settings.realmRace = "elf"
	gm.begin(13); rm = gm.rm; md = rm.mode; R = w.road; B = md.baal; BB = B.brain
	for f: Realm.Fighter in md.demons():
		if f != B: f.inv = 0.0; rm.slay(f, null)
	md.core = {"pos": ModeRaid.ALTAR_B}; md.core_taken = true; md.cleared = {1: true, 2: true, 3: true}
	for f: Realm.Fighter in md.party(): put.call(f, DemonRoad.altar_point(150.0 + md.party().find(f) * 55.0, 14.0))
	step.call(0.3); B.hp = B.max_hp * 0.25; step.call(2.6); B.hp = B.max_hp * 0.09; step.call(1.0 / 60.0); BB.cast = 0.05; step.call(0.2)
	var all_down: bool = md.party().all(func(f): return not f.alive and f.back_t < 0.0)
	step.call(ModeRaid.OVER + 0.2)
	check("the eclipse completed: the tower's top is gone and the party with it, no comebacks left: the raid is lost",
		all_down and md.outcome == "lost" and gm.ended and gm.result == "lost" and not Store.save.cleared.has(13), [all_down, md.outcome, gm.result])
	# ---- the screens ----
	reset_test_state(); Store.settings.realmRace = "orc"
	gm.begin(13); rm = gm.rm; md = rm.mode
	var H := md.hud()
	var hud_ok: bool = H.party.size() == 4 and int(H.revives) == 10 and not H.get("roster", true) and not H.has("boss") and str(H.title).contains("숲속 캠프")
	rm.me.inv = 0.0; rm.slay(rm.me, null)
	var line := RealmHud.new().prompt(rm, rm.me, false)
	var tb: Dictionary = load("res://scripts/main.gd").touch_buttons_for(Vector2(1280, 720), [0.0, 0.0, 0.0, 0.0], false, true, true)
	var tb_short: Dictionary = load("res://scripts/main.gd").touch_buttons_for(Vector2(760, 320), [0.0, 0.0, 0.0, 0.0], false, true, true)
	var apart := func(bs: Dictionary) -> bool:
		var ks: Array = bs.keys()
		for i in ks.size():
			for j in range(i + 1, ks.size()):
				if (bs[ks[i]][0] as Vector2).distance_to(bs[ks[j]][0]) < float(bs[ks[i]][1]) + float(bs[ks[j]][1]) - 0.5: return false
		return true
	var plain_tb: Dictionary = load("res://scripts/main.gd").touch_buttons_for(Vector2(1280, 720), [0.0, 0.0, 0.0, 0.0], false, true)
	check("6-A's screen: the party's four at the top (no five-a-side roster), the comebacks and the clock, the section's name and what it asks of you; fallen, it says when and where you are back and that Tab puts you into another; on a touch screen a 교대 button beside the others, clear of them (not in the other battles)",
		hud_ok and line.contains("다시 일어납니다") and line.contains("Tab") and tb.has("switch") and str(tb.switch[2]) == "교대" and apart.call(tb) and tb_short.has("switch") and apart.call(tb_short) and not plain_tb.has("switch"), [hud_ok, line, tb.keys()])
	var tm := TacMap.new(); tm.game = gm; tm.cam = cam; tm.f_mono = SystemFont.new(); tm.f_bold = SystemFont.new(); tm.setup(13)
	var rc := MapRec.new(); tm.draw(rc, Vector2(600, 600)); var lg: Array = tm.legend(true).map(func(it): return str(it[1]))
	var a_w := TacMap.road_at(Vector2.ZERO, 600.0 / (TacMap.ROAD_W + 2.0 * TacMap.PAD), -100.0, 0.0); var a_e := TacMap.road_at(Vector2.ZERO, 600.0 / (TacMap.ROAD_W + 2.0 * TacMap.PAD), 100.0, 0.0)
	check("its map: the road folded once as 6-1's (the west half the upper band), the five parts of the way named, the checkpoints and the lords marked, the party and the demons; the legend says what the camp's things, the seals and the altar's circles are",
		a_w.y < a_e.y and ["숲속 캠프", "무너진 외성문", "용암 사슬 다리", "마탑", "심연의 제단", "N ↑", "20m", "카르녹", "바알"].all(func(t): return rc.texts.has(t)) and rc.circles.size() > 30
		and ["파티 (나머지 셋)", "악마", "거점 · 쓰러지면 여기서", "보급 상자", "붉은 선 · 아직 닫힌 봉인", "냉각진 · 화상 해제", "중력진 · 위로 솟구침"].all(func(t): return lg.has(t)), [rc.texts.size(), lg])
	var snd_bad := []; var snd_used := {}; var re := RegEx.new(); re.compile("\"(rd_[a-z_]*[a-z])\"")
	for path: String in ["res://scripts/fiends.gd", "res://scripts/mode_raid.gd", "res://scripts/realmkit.gd"]:
		for ln: String in FileAccess.get_file_as_string(path).split("\n"):
			if ln.find("Snd.") < 0: continue
			for m9: RegExMatch in re.search_all(ln):
				snd_used[m9.get_string(1)] = true
				if not ResourceLoader.exists("res://sounds/%s.wav" % m9.get_string(1)): snd_bad.push_back(m9.get_string(1))
	check("every sound 6-A plays is there (made by tools/make_sounds.py): the switch, the checkpoint, the camp, the lava, the seals, the lords coming and going, their javelins, chains, hooks and axes, the waves of fire, the rifts, the meteors, the sun and the eclipse", snd_bad.is_empty() and snd_used.size() >= 45, [snd_bad, snd_used.size()])
	var fu := Ui.new(); fu.game = gm
	fu.f_title = load("res://fonts/blackhansans_BlackHanSans-Regular.ttf"); fu.f_body = load("res://fonts/ibmplexsanskr_IBMPlexSansKR-Regular.ttf")
	fu.f_bold = load("res://fonts/ibmplexsanskr_IBMPlexSansKR-SemiBold.ttf"); fu.f_mono = load("res://fonts/ibmplexmono_IBMPlexMono-SemiBold.ttf")
	add_child(fu); fu._build_brief(); fu._build_loadout(); fu._build_shop(); fu._build_over(); fu._build_dialog()
	fu.tac = TacMap.new(); fu.tac.game = gm; fu.tac.f_mono = fu.f_mono; fu.tac.f_bold = fu.f_bold
	Store.settings.realmRace = "demon"; fu.open_brief(13)
	var picks: Array = []; var stack: Array = [fu.br_modes]
	while not stack.is_empty():
		var nd: Node = stack.pop_back()
		if nd.has_meta("pick"): picks.push_back(str(nd.get_meta("pick")))
		stack.append_array(nd.get_children())
	var title: String = fu.br_title.text; var gear: String = fu.br_gear.text; var note: String = fu.br_note.text
	fu.queue_free()
	check("6-A's briefing: the one of the party you start as and your bomb to pick, no modes; it says the others are played for you and that Tab switches, the road's five parts, the shared comebacks, the lords' tricks and the ranks, and the first win's bonus",
		Races.ORDER.all(func(r): return picks.has(r)) and Races.BOMBS.all(func(b): return picks.has(b)) and not picks.has("solo") and title == "타락한 마탑의 진격로 · 타락한 마탑 토벌전"
		and gear.contains("악마로 시작") and gear.contains("Tab") and note.contains("공유 부활 10회") and note.contains("등급 S") and note.contains("첫 승리 보너스"), [picks, title, gear])
	gm.begin(1)
