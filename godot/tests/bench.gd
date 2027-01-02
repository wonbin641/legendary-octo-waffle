extends "res://tests/fight.gd"
## How heavy the game is (1.105.0, the owner's C-23: "낮은 그래픽은 최적화에 신경을 많이써. 렉이 안걸리고 낮은 사양에서도 원활하게
## 돌아가도록"): a stage played by the auto-player (tests/fight.gd's bot) through the game's own frames, each one timed.
## Not a check: it tells numbers, to be put beside those of another version, stage, level or renderer on the same computer.
##   the game's own work (no picture drawn, the processor alone):
##     godot --headless --fixed-fps 60 --path godot res://tests/bench.tscn -- --stage=2 --secs=60
##   the picture (a real window; --level: low, medium, good, great or high; --rendering-driver opengl3 or vulkan):
##     xvfb-run ... godot --rendering-driver vulkan --resolution 1280x720 --path godot res://tests/bench.tscn -- --stage=2 --draw --level=low
## It tells: the frame's work by its middle, its 95th and 99th of a hundred and its worst, how many frames took longer than
## a sixtieth of a second, and the ten worst with what had just happened, and how long a small sum, always the same, took
## meanwhile ("sum_ms": a computer that others work on too is not always equally fast; divide by it); with --draw the picture's own cost: draw calls,
## triangles, the memory of its textures and meshes, and how long the engine took to make it (processor and graphics card);
## with --draw --hitch=30 every frame that took 30 ms more than those about it; with --clock=<a file> each frame's time of day
## and what happened in it, to be put beside what another program wrote down meanwhile (Mesa's MESA_SHADER_DUMP_PATH: which
## shaders were made for the first time, and when). --first tells the looks (a material's shader, by what sets it apart) that are
## shown for the first time in the middle of the fight, and on what: the light renderer makes a look's shaders as it is first
## drawn, so each of these can hold the game up a moment (no picture needed; slower than play). --arms: every gun in turn and
## stage 5's things thrown; --bare: without what is drawn ahead (Rehearsal); --ends: the stage brought to its end;
## --every=30, with --draw: only every thirtieth frame's picture is drawn, where a renderer in software is too slow for them all
## (the most of its draw calls and triangles, and its memory, are right then; its means and its times are not; 1.110.0), and none of
## those before --skip=<s> (1.121.0); --from=<s>: 최종장2's night begun at that second (its end: 262)
var o := {"stage": "1", "secs": "60", "level": "high", "out": "", "skip": "0"}
func _ready() -> void:
	OS.add_logger(watch); Store.ephemeral = true; Cloud.mute()
	for a: String in OS.get_cmdline_user_args():
		var i := a.find("="); o[a.substr(2, i - 2) if i > 0 else a.substr(2)] = a.substr(i + 1) if i > 0 else "1"
	var t0 := Time.get_ticks_msec()
	if o.has("first"): get_tree().node_added.connect(_who)
	main = load("res://main.tscn").instantiate(); add_child(main); await get_tree().process_frame
	var t1 := Time.get_ticks_msec()
	Store.save = Store.save0(); Store.save.owned = ["rifle"]; Store.save.loadout = ["rifle", "pistol", null, null, null, null, null]
	if o.has("arms"): Store.save.owned = Weapons.ORDER.duplicate(); Store.save.loadout = ["rifle", "shotgun", "smg", "sniper", "gl", "lmg", "rocket"]
	Store.save.items.helmet = 1; Store.save.items.vest = 10; Store.fix_save()
	main.command("gfx " + str(o.level)); main.set_process(false)
	if o.has("under"): main.world.gfx_set_under(int(o.under))   # (--under=0..3: below 낮음)
	if o.has("first") and main.game.rehearsal == null: main.game.rehearsal = Rehearsal.new(); main.add_child(main.game.rehearsal)
	if o.has("bare") and main.game.rehearsal != null: main.game.rehearsal.queue_free(); main.game.rehearsal = null   # (--bare: as it was without it)
	var st := int(o.stage); seed(7000 + st)
	for k in ["toyMode", "realmMode", "altarMode", "realmRace"]:   # (a mode of its own: --toyMode=rush, --realmMode=siege, --altarMode=plain)
		if o.has(k): Store.settings[k] = o[k]
	var t2 := Time.get_ticks_usec(); main.command("start %d" % st); var built := (Time.get_ticks_usec() - t2) / 1000.0
	if st == 7: main.command("stampede")
	Store.settings.dev = true; Store.settings.god = true; cur = null   # (never down: the fight goes on as long as it is asked to)
	if main.game.rm != null: main.game.rm.auto = true   # (stage 6's battles play themselves, your fighter too)
	if o.has("msaa"): main.picture.set_msaa(int(o.msaa))   # (--msaa=0..3: another smoothing than the level's own)
	var draw := o.has("draw"); var vp: RID = main.picture.scene_vp.get_viewport_rid()
	if draw: RenderingServer.viewport_set_measure_render_time(vp, true)
	var rd := RenderingServer.get_rendering_device(); var passes := {}; var pn := 0   # (--passes, with godot -d: what each of the picture's passes costs the graphics card)
	if o.has("passes") and rd != null and EngineDebugger.is_active(): EngineDebugger.profiler_enable("visual", true)
	if o.has("funcs") and EngineDebugger.is_active(): EngineDebugger.profiler_enable("scripts", true)   # (--funcs, with godot -d: which functions the time goes to, told each second and at the end)
	var ms := PackedFloat32Array(); var whole := PackedFloat32Array(); var worst: Array = []; var dr := {"calls": [], "tris": [], "shade_calls": [], "shade_tris": [], "gpu": [], "cpu": [], "setup": []}
	var path_t := 0.0; var path := Vector2.ZERO; var side := KEY_A; var side_t := 0.0; var last := Vector3.ZERO; var stuck := 0.0
	var pl = main.player; var g = main.game; var en = main.enemies; var fd := 1.0 / 60.0; var was := _note()
	var hits: Array = []; var pc := _pipes()   # (--hitch, with --draw: the frames much longer than those about them, what had just happened, and what the renderer made ready in them)
	var clock: FileAccess = FileAccess.open(str(o.clock), FileAccess.WRITE) if o.has("clock") else null
	var firsts: Array = []
	if main.game.rehearsal != null:   # (behind the briefing, as a player reads it)
		var rt := Time.get_ticks_usec(); var long := 0.0; var rn := 0
		while main.game.rehearsal.busy():
			var r0 := Time.get_ticks_usec(); main.game.rehearsal.step(); await get_tree().process_frame; long = maxf(long, (Time.get_ticks_usec() - r0) / 1000.0); rn += 1
			if o.has("first"): _first()
		print("rehearsal: %d looks, %.0f ms in %d frames, the longest %.0f ms" % [main.game.rehearsal.shown, (Time.get_ticks_usec() - rt) / 1000.0, rn, long])
	if o.has("first"): await get_tree().process_frame; _first()   # (what is there as the fight begins)
	if o.has("from") and main.world.airbase != null: load("res://tests/raid_bot.gd").begin(main.world.airbase.raid, float(o.from))
	var still := PackedFloat32Array()   # (how fast this computer was meanwhile: the same small sum over and over)
	for i in int(float(o.secs) * 60.0):
		if i % 15 == 0:
			var s0 := Time.get_ticks_usec(); var q := 0.0
			for j in 4000: q += sqrt(float(j)) * 0.5
			still.push_back((Time.get_ticks_usec() - s0) / 1000.0)
		if main.state == "cutscene": main.cut.skip()
		if o.has("ends") and g.rm == null: _ending(i)
		if g.ended or main.state != "playing": break
		var eye: Vector3 = main.cam.global_position; var t = null
		if g.rm == null:
			t = _target(en, eye) if i % 6 == 0 or cur == null or not cur.alive else cur
			if int(main.guns.st().mag) == 0: _tap(KEY_R)
			if o.has("arms") and i % 150 == 149: _tap(KEY_1 + (i / 150 + 1) % 7)   # (--arms: every gun in turn, and stage 5's things thrown)
			if o.has("arms") and i % 150 == 75 and main.guns.throws.on: _tap([KEY_G, KEY_T, KEY_Z][(i / 150) % 3])
		if g.rm != null: pass
		elif t != null:
			var to: Vector3 = _aim_at(t) - eye
			_turn(pl, wrapf(atan2(-to.x, -to.z) - pl.yaw, -PI, PI), asin(clampf(to.y / maxf(to.length(), 0.001), -1.0, 1.0)) - pl.pitch)
			_fire(true); _key(KEY_W, to.length() > 26.0); side_t -= fd
			if side_t <= 0.0: side_t = 1.4; _key(side, false); side = KEY_D if side == KEY_A else KEY_A; _key(side, true)
		else:
			_fire(false); _key(KEY_A, false); _key(KEY_D, false); path_t -= fd
			if path_t <= 0.0: path_t = 0.5; path = _path_to_nearest(en, pl)
			if path != Vector2.ZERO: _turn(pl, wrapf(atan2(-path.x, -path.y) - pl.yaw, -PI, PI), -pl.pitch); _key(KEY_W, true)
			else: _key(KEY_W, false)
		stuck = stuck + fd if (pl.pos as Vector3).distance_to(last) < 0.01 and keys.get(KEY_W, false) else 0.0
		if stuck > 0.6: stuck = 0.0; _tap(KEY_SPACE)
		last = Vector3(pl.pos)
		if o.has("every"):   # (--every: the picture, and the one its shade in the corners is made of)
			for v: SubViewport in [main.picture.scene_vp, main.world.ao]: if v != null and (v != main.world.ao or v.blur_h.render_target_update_mode != SubViewport.UPDATE_DISABLED): v.render_target_update_mode = SubViewport.UPDATE_ALWAYS if i % int(o.every) == 0 and float(i) * fd >= float(o.skip) - 1.0 else SubViewport.UPDATE_DISABLED
		var a := Time.get_ticks_usec(); main._process(fd); var b := Time.get_ticks_usec()
		await get_tree().process_frame
		var c := Time.get_ticks_usec(); var now := _note()
		if o.has("first"):
			for f: Array in _first(): firsts.push_back([snappedf(i * fd, 0.01)] + f)
			var made := _pipes(pc)
			if int(made.get("draw", 0)) + int(made.get("surface", 0)) + int(made.get("mesh", 0)) > 0: firsts.push_back([snappedf(i * fd, 0.01), "pipelines " + str(made), " ".join(_fresh.map(func(q: Array) -> String: return "[%s %s %s]" % q)) if i > 0 else "", ""])
		if clock != null: clock.store_line("%.3f %.2f%s" % [Time.get_unix_time_from_system(), i * fd, _since(was, now)])
		if float(i) * fd >= float(o.skip):
			ms.push_back((b - a) / 1000.0); whole.push_back((c - a) / 1000.0)
			worst.push_back([snappedf((b - a) / 1000.0, 0.1), snappedf(i * fd, 0.01), _since(was, now)])
			if worst.size() > 400: worst.sort_custom(func(p, q): return p[0] > q[0]); worst.resize(12)
			if draw and o.has("hitch"): hits.push_back([snappedf((c - a) / 1000.0, 0.1), snappedf(i * fd, 0.01), _since(was, now), _pipes(pc)])
			if draw and (not o.has("every") or i % int(o.every) == 0):   # (with --every: of the pictures drawn alone)
				dr.calls.push_back(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)); dr.tris.push_back(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
				# (of them the light renderer's own shadow picture: at 낮음 it is drawn four times a second and not with every picture, so with --every=<k> it is told too often)
				var sv: RID = main.world.moon_shadow.get_viewport_rid(); var once: bool = main.world.moon_shadow.render_target_update_mode != SubViewport.UPDATE_DISABLED
				dr.shade_calls.push_back(RenderingServer.viewport_get_render_info(sv, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME) if once else 0); dr.shade_tris.push_back(RenderingServer.viewport_get_render_info(sv, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME) if once else 0)
				dr.gpu.push_back(RenderingServer.viewport_get_measured_render_time_gpu(vp)); dr.cpu.push_back(RenderingServer.viewport_get_measured_render_time_cpu(vp)); dr.setup.push_back(RenderingServer.get_frame_setup_time_cpu())
			if o.has("passes") and rd != null:
				pn += 1; var n := rd.get_captured_timestamps_count()
				for j in n - 1:
					var nm := rd.get_captured_timestamp_name(j); var gt := (rd.get_captured_timestamp_gpu_time(j + 1) - rd.get_captured_timestamp_gpu_time(j)) / 1e6
					var u: Array = passes.get(nm, [0.0, 0]); passes[nm] = [u[0] + gt, u[1] + 1]
		was = now; pc = _pipes()
	if o.has("funcs") and EngineDebugger.is_active(): EngineDebugger.profiler_enable("scripts", false)
	if o.has("parts"): await _parts(vp)
	_let_go(); worst.sort_custom(func(p, q): return p[0] > q[0]); worst.resize(mini(worst.size(), 10))
	var r := {"stage": st, "level": o.level, "renderer": RenderingServer.get_current_rendering_method(), "boot_ms": t1 - t0, "build_ms": snappedf(built, 1.0), "frames": ms.size(), "work": _spread(ms), "frame": _spread(whole), "kills": g.kills, "enemies": en.list.size(), "worst": worst}
	if draw:
		for k in dr: r[k] = _spread(PackedFloat32Array(dr[k]))
		r["tex_mb"] = snappedf(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0, 0.1); r["buf_mb"] = snappedf(Performance.get_monitor(Performance.RENDER_BUFFER_MEM_USED) / 1048576.0, 0.1); r["vid_mb"] = snappedf(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0, 0.1)
		r["size"] = [main.picture.render_size().x, main.picture.render_size().y]
	if o.has("hitch"):
		var out: Array = []
		for i in hits.size():
			var by := PackedFloat32Array()
			for j in range(maxi(0, i - 6), mini(hits.size(), i + 7)): by.push_back(hits[j][0])
			by.sort(); var extra: float = hits[i][0] - by[by.size() / 2]
			if extra > float(o.hitch): out.push_back([snappedf(extra, 0.1)] + hits[i])
		out.sort_custom(func(p, q): return p[0] > q[0]); r["hitches"] = out.slice(0, 40)
	if pn > 0:
		var ps: Array = []
		for k in passes: ps.push_back([snappedf(passes[k][0] / pn, 0.01), k, snappedf(float(passes[k][1]) / pn, 0.1)])
		ps.sort_custom(func(p, q): return p[0] > q[0]); r["passes"] = ps.slice(0, 28)
	if o.has("first"): r["first"] = firsts
	r["sum_ms"] = _spread(still).get("mid", 0.0)
	r["ram_mb"] = snappedf(OS.get_static_memory_usage() / 1048576.0, 0.1); r["nodes"] = int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	print("BENCH ", JSON.stringify(r)); get_tree().quit()

## --ends: the stage brought to its end, for what is only seen there (a boss' later part, its fall, its chest, the way out):
## everyone else down after 4 seconds, the boss hurt past its half after 7 and down after 13 (and again, those who get up), the chest opened
func _ending(i: int) -> void:
	var en = main.enemies
	if i == 240: main.command("killall")
	elif i == 420:
		for e in en.list.duplicate():
			if e.boss: en.damage(e, e.hp * 0.62, e.pos + Vector3(0, 1.2, 0), Vector3(0, 0, -1), false)
	elif i >= 780 and i % 180 == 60: main.command("killall boss")
	elif i > 780 and i % 60 == 0 and not main.loot.chests.is_empty(): var c: Dictionary = main.loot.chests[0]; main.player.pos = Vector3(c.x, c.y, c.z)

## the pipelines the renderer has made so far, by where it had to (none in the compatibility renderer, which does not say); or how many since then
const PIPES := {"canvas": Performance.PIPELINE_COMPILATIONS_CANVAS, "mesh": Performance.PIPELINE_COMPILATIONS_MESH, "surface": Performance.PIPELINE_COMPILATIONS_SURFACE, "draw": Performance.PIPELINE_COMPILATIONS_DRAW, "special": Performance.PIPELINE_COMPILATIONS_SPECIALIZATION}
func _pipes(since: Dictionary = {}) -> Dictionary:
	var out := {}
	for k: String in PIPES:
		var n := int(Performance.get_monitor(PIPES[k])) - int(since.get(k, 0))
		if since.is_empty() or n > 0: out[k] = n
	return out

## (--first) who put this into the scene: the function and its line, and the one that called it
var _by := {}
func _who(n: Node) -> void:
	if not n is GeometryInstance3D: return
	var s: Array = []
	for t: ScriptBacktrace in Engine.capture_script_backtraces():
		for i in t.get_frame_count():
			if t.get_frame_file(i).get_file() != "bench.gd" and s.size() < 3: s.push_back("%s:%d %s" % [t.get_frame_file(i).get_file(), t.get_frame_line(i), t.get_frame_function(i)])
	_by[n.get_instance_id()] = " < ".join(s)

## the looks shown now that were not shown before: [what it is, on which node (and who put it there), its mesh]
var _looks := {}; var _known := {}; var _seen := {}; var _fresh: Array = []   # (and what is there now that was not a frame ago: where, its mesh, its look)
func _first() -> Array:
	var out: Array = []; var go: Array[Node] = [main]; var seen := {}; _fresh = []
	while not go.is_empty():
		var n: Node = go.pop_back()
		if n is Node3D and not (n as Node3D).visible: continue
		go.append_array(n.get_children(true))
		if not (n is GeometryInstance3D): continue
		seen[n.get_instance_id()] = true
		if not _seen.has(n.get_instance_id()) and not _seen.is_empty(): _fresh.push_back([_by.get(n.get_instance_id(), str(main.get_path_to(n)).right(40)), (n as MeshInstance3D).mesh.get_class() if n is MeshInstance3D and (n as MeshInstance3D).mesh != null else n.get_class(), _look((n as GeometryInstance3D).material_override).left(60) if (n as GeometryInstance3D).material_override != null else "-"])
		if n is Label3D:
			var lk := "Label3D %s %s %s %s %s" % [n.billboard, n.fixed_size, n.no_depth_test, n.font_size, n.outline_size]
			if not _looks.has(lk): _looks[lk] = true; out.push_back([lk, str(main.get_path_to(n)), "Label3D"])
			continue
		var ms: Array = []; var g := n as GeometryInstance3D; var mesh: Mesh = (n as MeshInstance3D).mesh if n is MeshInstance3D else ((n as MultiMeshInstance3D).multimesh.mesh if n is MultiMeshInstance3D and (n as MultiMeshInstance3D).multimesh != null else null)
		if mesh != null and mesh.get_surface_count() == 0: continue   # (no shape yet: nothing is drawn)
		if g.material_override != null: ms.push_back(g.material_override)
		elif mesh != null:
			for i in mesh.get_surface_count(): ms.push_back((n as MeshInstance3D).get_active_material(i) if n is MeshInstance3D else mesh.surface_get_material(i))
		if g.material_overlay != null: ms.push_back(g.material_overlay)
		for m: Material in ms:
			while m != null:
				var k := _look(m) + (" (many %d)" % Rehearsal.many_of(n) if n is MultiMeshInstance3D else "") + (" (mirrored)" if Gfx.fplus and (n as Node3D).global_basis.determinant() < 0.0 and not _both(m) else "") + (" #%x" % Rehearsal.shape(mesh, 0) if Gfx.fplus and mesh != null and mesh.get_surface_count() > 0 else "")
				if not _looks.has(k): _looks[k] = true; out.push_back([k, "%s (%s)" % [main.get_path_to(n), _by.get(n.get_instance_id(), "?")], mesh.get_class() if mesh != null else n.get_class()])
				m = m.next_pass
	_seen = seen
	return out
## drawn from both its sides: whichever way round, one and the same to the renderer
static func _both(m: Material) -> bool:
	return (m as ShaderMaterial).shader.code.contains("cull_disabled") if m is ShaderMaterial and (m as ShaderMaterial).shader != null else (m is BaseMaterial3D and (m as BaseMaterial3D).cull_mode == BaseMaterial3D.CULL_DISABLED)
var _alike := {}   # a shader's text, as a number: the shaders that have it
func _look(m: Material) -> String:
	var id := m.get_instance_id()
	var now := Rehearsal.look(m) if m is StandardMaterial3D else 0   # (its switches may change while it is worn: a plastic soldier blinking out)
	if _known.has(id) and _known[id][0] == m and _known[id][2] == now: return _known[id][1]
	var s := ""
	if m is ShaderMaterial:
		var sh: Shader = (m as ShaderMaterial).shader
		s = "none" if sh == null else "%08x" % sh.code.hash()
		if sh != null:
			var alike: Array = _alike.get_or_add(s, [])   # (another shader with the same text is made ready anew: told apart, "~2")
			if not alike.has(sh): alike.push_back(sh)
			if alike.find(sh) > 0: s += "~%d" % (alike.find(sh) + 1)
			var us: Array = []
			for u: Dictionary in sh.get_shader_uniform_list(): us.push_back(str(u.name))
			s += " " + " ".join(us.slice(0, 5))
	else:
		for p: Dictionary in m.get_property_list():   # (what a ready-made material's shader is made by: its switches, not its colours)
			if (int(p.type) == TYPE_BOOL or int(p.type) == TYPE_INT) and int(p.usage) & PROPERTY_USAGE_STORAGE and str(p.name) not in ["render_priority", "resource_local_to_scene"]:
				var v = m.get(p.name)
				if v != ClassDB.class_get_property_default_value("StandardMaterial3D", p.name): s += "%s%s%s" % ["" if s == "" else " ", p.name, "" if v is bool else "=" + str(v)]
	_known[id] = [m, s, now]
	return s

## what there is to be told of this frame, and what of it is new since the one before
func _note() -> Dictionary:
	return {"kills": main.game.kills, "nodes": int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)), "shots": main.game.stats.shots, "res": int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)), "state": main.state}
func _since(p: Dictionary, q: Dictionary) -> String:
	var s := ""
	for k in q:
		if str(p[k]) != str(q[k]): s += " %s %s" % [k, ("%+d" % (int(q[k]) - int(p[k]))) if not (q[k] is String) else q[k]]
	return s.strip_edges()
static func _spread(a: PackedFloat32Array) -> Dictionary:
	if a.is_empty(): return {}
	var s := a.duplicate(); s.sort(); var n := s.size(); var sum := 0.0; var over := 0
	for v in s:
		sum += v
		if v > 1000.0 / 60.0: over += 1
	return {"mean": snappedf(sum / n, 0.01), "mid": snappedf(s[n >> 1], 0.01), "p95": snappedf(s[mini(n - 1, int(n * 0.95))], 0.01), "p99": snappedf(s[mini(n - 1, int(n * 0.99))], 0.01), "max": snappedf(s[n - 1], 0.01), "slow": over}

## --parts (with --draw): the game stopped where it is, the same picture drawn with one thing left out at a time, turn about
## with the whole: what each costs a frame, in milliseconds and as a share of it (the middle of the frames of each)
func _parts(vp: RID) -> void:
	var w: World = main.world; var pic = main.picture; var tell: Array = []; var alls: Array = []
	var one := func(nm: String, off: Callable, on: Callable) -> void:
		var with := PackedFloat32Array(); var without := PackedFloat32Array()
		for turn in 2:
			with.append_array(await _wall()); off.call(); without.append_array(await _wall()); on.call()
		with.sort(); without.sort(); var a := with[with.size() / 2]; alls.push_back(a)
		tell.push_back([snappedf(a - without[without.size() / 2], 0.1), nm])
	var hide := func(nm: String, ns: Array) -> void:
		var was: Array = []
		for n in ns: was.push_back(n.visible)
		await one.call(nm, func() -> void: for n in ns: n.visible = false, func() -> void: for i in ns.size(): ns[i].visible = was[i])
	var vq: SubViewport = pic.scene_vp; var ms: int = vq.msaa_3d
	if ms != Viewport.MSAA_DISABLED: await one.call("msaa", func() -> void: vq.msaa_3d = Viewport.MSAA_DISABLED, func() -> void: vq.msaa_3d = ms)
	await hide.call("hemisphere lights", [w.hemi_up, w.hemi_dn])
	await hide.call("moon", [w.moon]); await hide.call("lamps", w.lights.duplicate())
	if w.fill.visible: await hide.call("fill light", [w.fill])
	if w.moon.shadow_enabled: await one.call("moon's shadow", func() -> void: w.moon.shadow_enabled = false, func() -> void: w.moon.shadow_enabled = true)
	if w.shadow_layer.visible:
		var um: int = w.moon_shadow.render_target_update_mode
		await one.call("moon's shadow, its picture (as if drawn every frame)", func() -> void: w.moon_shadow.render_target_update_mode = SubViewport.UPDATE_DISABLED, func() -> void: w.moon_shadow.render_target_update_mode = SubViewport.UPDATE_ALWAYS)
		w.moon_shadow.render_target_update_mode = SubViewport.UPDATE_DISABLED
		await hide.call("moon's shadow, its layer", [w.shadow_layer]); w.moon_shadow.render_target_update_mode = um
	if w.ao_layer.visible: await one.call("occlusion", func() -> void: w.set_ao(false), func() -> void: w.set_ao(true))
	if main.grade.visible: await hide.call("finishing pass", [main.grade])
	for q: Array in [["fog layer", [w.fog_layer]], ["sky", [w.dome]], ["enemies", [main.enemies]], ["gun in hand", [main.view]], ["fx", [main.fx]], ["HUD", [main.hud]]]:
		if q[1][0].visible: await hide.call(q[0], q[1])
	var clear: Array = []; var solid: Array = []; var by := {}
	for n in _drawn(w):
		(clear if _see(n) else solid).push_back(n)
		var a: Node = n
		while a.get_parent() != null and a.get_parent() != w.group and a.get_parent() != w: a = a.get_parent()
		var k := str(a.name).rstrip("0123456789").replace("@", "") + (":" + a.get_class() if str(a.name).begins_with("@") else "")
		if n == a and _mat(n) != null: k += " " + (str(_mat(n).get_meta("what")) if _mat(n).has_meta("what") else ("tex " + str(_mat(n).get("albedo_texture").get_size()) if _mat(n) is BaseMaterial3D and _mat(n).albedo_texture != null else _mat(n).get_class()))
		if not by.has(k): by[k] = []
		by[k].push_back(n)
	await hide.call("everything see-through of the place (%d)" % clear.size(), clear); await hide.call("everything solid of the place (%d)" % solid.size(), solid)
	if o.parts != "1":   # (--parts=more: the place's own things too, one kind at a time)
		for k in by: await hide.call("%s (%d)" % [k, by[k].size()], by[k])
	tell.sort_custom(func(a, b): return a[0] > b[0]); alls.sort()
	print("PARTS ", JSON.stringify({"stage": o.stage, "level": o.level, "renderer": RenderingServer.get_current_rendering_method(), "all": snappedf(alls[alls.size() / 2], 0.1), "least": snappedf(alls[0], 0.1), "most": snappedf(alls[-1], 0.1), "parts": tell.slice(0, 40)}))
func _wall() -> PackedFloat32Array:
	var t := PackedFloat32Array()
	for i in 2: await get_tree().process_frame
	for i in 5: var a := Time.get_ticks_usec(); await get_tree().process_frame; t.push_back((Time.get_ticks_usec() - a) / 1000.0)
	return t
func _drawn(n: Node, out: Array = []) -> Array:
	if n is GeometryInstance3D and (n as Node3D).is_visible_in_tree(): out.push_back(n)
	for c in n.get_children(): _drawn(c, out)
	return out
func _mat(n: Node) -> Material:
	var g := n as GeometryInstance3D
	if g.material_override: return g.material_override
	var me: Mesh = (n as MeshInstance3D).mesh if n is MeshInstance3D else ((n as MultiMeshInstance3D).multimesh.mesh if n is MultiMeshInstance3D and (n as MultiMeshInstance3D).multimesh else null)
	if n is MeshInstance3D and (n as MeshInstance3D).get_surface_override_material_count() > 0 and (n as MeshInstance3D).get_surface_override_material(0): return (n as MeshInstance3D).get_surface_override_material(0)
	return me.surface_get_material(0) if me != null and me.get_surface_count() > 0 else null
func _see(n: Node) -> bool:
	var m := _mat(n)
	if m is BaseMaterial3D: return (m as BaseMaterial3D).transparency == BaseMaterial3D.TRANSPARENCY_ALPHA
	if m is ShaderMaterial and (m as ShaderMaterial).shader: return "ALPHA" in (m as ShaderMaterial).shader.code and not "ALPHA_SCISSOR" in (m as ShaderMaterial).shader.code
	return false
