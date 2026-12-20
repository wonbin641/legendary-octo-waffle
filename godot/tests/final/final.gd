extends "res://tests/run.gd"
## The final test: run.gd's checks that ran 50 times or more and never failed (the owner's rule, after 1.74.0: they run only when
## the owner says "최종 테스트 돌려", and (after 1.78.1) with the full tests of a version whose middle number is a
## multiple of 30: CLAUDE.md). It runs run.gd's _ready as it is, every step in its order, so each check sees what
## it always saw, and tells only the final checks (README.md here: what they are and how they were counted).
## Run: godot --headless --path godot res://tests/final/final.tscn   (-- --only=accounts: that block's final checks)
## Here: the functions whose checks are all final, and the helpers only they use; run.gd's _ready calls them by name.

func _init() -> void:
	final_mode = true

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
	final_check("the team modes' wind-up robots (1.46.0): two a side in each of the three, at their side's base on the floor; theirs a robot's 90 strong in reds, ours an ally's 130 in blues, both with a robot's blaster; ours on our side's list with our blue bar; both sides' colours made ready as the room starts",
		bad.is_empty() and per == {"rush": [2, 2], "escort": [2, 2], "freeze": [2, 2]} and tints.size() == 4 and warm_ok, [per, bad, tints.keys(), warm_ok])
	final_check("a robot's ways in each mode are the floor's only, every one wide enough for its body to drive, and they hang together (from our base to theirs)",
		walk_bad.values().all(func(b): return (b as Array).is_empty()) and conn.values().all(func(c): return c[0] == c[1] and c[1] >= 15 and c[2] and c[3]), [walk_bad, conn])
	# ---- the battery rush ----
	Store.settings.toyMode = "rush"; gm.begin(9); var tm: ToyMatch = gm.tm; var R: ModeRush = tm.mode; pl.invuln = 1e9; pl.reset(-40.0, 58.0, 0.0)
	for u in tm.units("us") + tm.units("them"): u.speed = 0.0; u.k.sight = 0.0
	var z_n: Vector3 = tm.nodes.z_n; var x_n: Vector3 = tm.nodes.x_n
	# (and one it gets by: under the block bridge, between its towers of blocks)
	var gate := [(tm.adj.z_n as Array).any(func(ed): return ed[0] == "x_n"), not (tm.adj_floor.get("z_n", []) as Array).any(func(ed): return ed[0] == "x_n"), not tm.clear_for(z_n, x_n, ToyMatch.BOT_BODY),
		tm.clear_for(Vector3(-11, 0, 10), Vector3(-11, 0, -10), ToyMatch.BOT_BODY), not tm.clear_for(Vector3(-6, 0, 10), Vector3(-6, 0, -10), ToyMatch.BOT_BODY)]
	final_check("a way past a post that a soldier slips by but a robot's body would not (the north fort's gate post) is not one of a robot's ways; under the bridge it gets by between the towers of blocks, not through one",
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
	final_check("battery rush: the robots hold the middle of the room on the floor, off the giant robots' way; one of ours goes after a carrier of theirs on the floor (not one up on the bridge: it cannot climb); our giant robot awake, ours make for their gate, theirs stay; every one of those places has room for a robot",
		rg_bad.is_empty() and chase_ok and high_ok and siege_ok and th_post and spots_ok, [rg_bad, chase_ok, high_ok, siege_ok, th_post, spots_ok])
	gm.begin(9); tm = gm.tm; R = tm.mode; pl.invuln = 1e9; pl.reset(-40.0, 58.0, 0.0)
	for u in tm.units("us") + tm.units("them"): u.speed = 0.0; u.k.sight = 0.0
	R._drop(); var rb: Dictionary = R.batteries[R.batteries.size() - 1]; R._land(rb, (rb.land as Vector3).y)
	var ubb: Enemies.Foe = bots_of.call(tm, "us")[0]; ubb.pos = Vector3(rb.pos.x + 1.0, rb.pos.y, rb.pos.z); ubb.g.position = ubb.pos
	run.call(2.5)
	var jobs_ok: bool = (bots_of.call(tm, "us") + bots_of.call(tm, "them")).all(func(u): return str(u.k.job) == "bot" and u.k.carrying == null)
	final_check("battery rush: a robot never carries a battery: one of ours by one on the ground does not pull it free, and none is sent for one", rb.state == "ground" and float(rb.pull) == 0.0 and R.carry == null and jobs_ok, [rb.state, rb.pull, jobs_ok])
	var lg_ok := true
	for md: ToyMode in [ModeRush.new(), ModeEscort.new(), ModeFreeze.new()]:
		var lg: Array = md.legend()
		if not lg.any(func(it): return str(it[1]) == "c77dff" and str(it[2]).contains("태엽 로봇")) or not md.brief().contains("태엽 로봇 2"): lg_ok = false
	var vt: Enemies.Foe = bots_of.call(tm, "them")[0]
	final_check("on the map theirs are violet (blue would read as ours), and each mode's legend and briefing tell of the robots", TacMap.enemy_color(vt) == Color("c77dff") and lg_ok)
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
	final_check("train escort: ours drive beside the train (near enough to push it), theirs before it, on the floor wherever it goes, under the bed too; once it climbs the spiral both wait at its foot (they cannot climb); every place has room for a robot",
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
	final_check("bedtime: a robot is sent only to the room's spots on the floor (a soldier to any, up on the furniture too); each of those has room for a robot",
		fz_bad.is_empty() and high_soldier and ModeFreeze.FLOOR_HOT.all(func(p): return free_at.call(p) and ModeFreeze.HOT.has(p)) and ModeFreeze.HOT.filter(func(p): return p.y < 0.5).size() == ModeFreeze.FLOOR_HOT.size()
		and (ModeFreeze.BOT_SPAWN.us + ModeFreeze.BOT_SPAWN.them).all(func(p): return free_at.call(p)), fz_bad.slice(0, 4))
	var dv: Enemies.Foe = bots_of.call(tm, "us")[0]; var tv: Enemies.Foe = bots_of.call(tm, "them")[0]
	var ally: Enemies.Foe = tm.units("us").filter(func(u): return u.type == "soldier")[0]; var foe: Enemies.Foe = tm.units("them").filter(func(u): return u.type == "soldier")[0]
	var put := func(u: Enemies.Foe, p: Vector3) -> void: u.pos = p; u.vel = Vector3.ZERO; u.g.position = p
	var c := Vector3(-6.0, 0.0, 10.0)
	# its blaster: ours blue bolts, theirs green, each its side's
	var nb := pr.list.size(); tm._shot_at(dv, dv.pos + Vector3(0, 1, -10), ToyMatch.GUNS.blaster); tm._shot_at(tv, tv.pos + Vector3(0, 1, 10), ToyMatch.GUNS.blaster)
	var b1: Dictionary = pr.list[pr.list.size() - 2]; var b2: Dictionary = pr.list[pr.list.size() - 1]
	final_check("a robot's blaster bolt is its side's: ours blue (it hits theirs), theirs the film's green",
		pr.list.size() == nb + 2 and b1.team == "us" and b1.gun == "blaster" and b2.team == "them" and b2.gun == "blaster" and (b1.m as MeshInstance3D).material_override == pr._bolt_mat(true)
		and (b2.m as MeshInstance3D).material_override == pr._bolt_mat(false) and pr._bolt_mat(true) != pr._bolt_mat(false))
	pr.clear()
	# a blast of ours (a robot's bomb or missile) hurts theirs and never you nor ours; one of theirs, you and ours
	pl.invuln = 0.0; pl.reset(c.x, c.z + 2.0, 0.0); pl.hp = Player.MAX_HP; put.call(ally, c + Vector3(1.5, 0, -1.2)); put.call(foe, c + Vector3(-1.5, 0, -1.2))
	var hp := [pl.hp, ally.hp, foe.hp]; pr.toy_blast(c + Vector3(0, 0.5, 0), 4.0, 30.0, [0.5, 1.0, 0.4], "us"); var by_us := [pl.hp - hp[0], ally.hp - hp[1], foe.hp - hp[2]]
	hp = [pl.hp, ally.hp, foe.hp]; pr.toy_blast(c + Vector3(0, 0.5, 0), 4.0, 30.0, [0.5, 1.0, 0.4], "them"); var by_them := [pl.hp - hp[0], ally.hp - hp[1], foe.hp - hp[2]]
	final_check("a blast of our robot's hurts only theirs (never you, never ours); one of theirs hurts you and ours, never their own", by_us[0] == 0.0 and by_us[1] == 0.0 and by_us[2] < 0.0 and by_them[0] < 0.0 and by_them[1] < 0.0 and by_them[2] == 0.0, [by_us, by_them])
	# its battery bursting as it falls: the same, by its side
	put.call(dv, c); pl.hp = Player.MAX_HP; hp = [pl.hp, ally.hp, foe.hp]; en.toys.rc_burst(dv); var bu_us := [pl.hp - hp[0], ally.hp - hp[1], foe.hp - hp[2]]
	put.call(tv, c); hp = [pl.hp, ally.hp, foe.hp]; en.toys.rc_burst(tv); var bu_them := [pl.hp - hp[0], ally.hp - hp[1], foe.hp - hp[2]]
	final_check("a robot's battery bursting as it falls: one of ours sparks theirs only; one of theirs sparks you and ours", bu_us[0] == 0.0 and bu_us[1] == 0.0 and bu_us[2] < 0.0 and bu_them[0] < 0.0 and bu_them[1] < 0.0 and bu_them[2] == 0.0, [bu_us, bu_them])
	pl.invuln = 1e9; pl.hp = Player.MAX_HP
	# where a missile of ours goes off: by any of theirs it meets, not by ours
	final_check("a missile of ours goes off by one of theirs it meets, not by one of ours", tm.body_near(foe.pos + Vector3(0, 1.0, 0), "them", 0.5) and not tm.body_near(foe.pos + Vector3(0, 1.0, 0), "us", 0.5) and tm.body_near(ally.pos + Vector3(0, 1.0, 0), "us", 0.5))
	# ramming: flat out into one of theirs, a blow by how fast it goes (10 to 25) and a shove, then it backs off
	put.call(dv, c); dv.yaw = 0.0; put.call(foe, c + Vector3(0, 0, 1.2)); foe.hp = foe.max_hp; dv.k.v = ToyFoes.RC_TOP; dv.k.back_t = 0.0
	var rammed: bool = tm._ram(dv, foe); var ram_hit := foe.max_hp - foe.hp
	put.call(tv, c + Vector3(6, 0, 0)); tv.yaw = 0.0; put.call(ally, c + Vector3(6, 0, 1.2)); ally.hp = ally.max_hp; tv.k.v = ToyFoes.RC_TOP * 0.5; tv.k.back_t = 0.0
	var rammed2: bool = tm._ram(tv, ally); var ram_hit2 := ally.max_hp - ally.hp
	put.call(tv, c + Vector3(12, 0, 0)); tv.k.v = 4.0; tv.k.back_t = 0.0; put.call(ally, c + Vector3(12, 0, 1.2)); var slow: bool = tm._ram(tv, ally)
	final_check("ramming: one of ours flat out into one of theirs, 25 and a shove, and it backs off; one of theirs at half speed into one of ours, 17.5; too slow, no ram",
		rammed and absf(ram_hit - 25.0 * dv.dmg_mul) < 0.01 and foe.vel.z > 0.0 and float(dv.k.back_t) > 0.0 and rammed2 and absf(ram_hit2 - 17.5 * tv.dmg_mul) < 0.01 and not slow, [ram_hit, ram_hit2, slow])
	# its battery shared: our toys by one of our robots shoot 1.4 times as fast (theirs by it do not; the robot itself does not)
	put.call(dv, c); put.call(tv, c + Vector3(40, 0, 0)); put.call(ally, c + Vector3(0, 0, ToyFoes.SHARE_R * 0.5)); put.call(foe, c + Vector3(0, 0, -ToyFoes.SHARE_R * 0.5))
	ally.k.share_at = -1.0; foe.k.share_at = -1.0; var sh_a := tm.share(ally); var sh_f := tm.share(foe); var sh_b := tm.share(dv)
	put.call(dv, c + Vector3(0, 0, -ToyFoes.SHARE_R * 2.0)); ally.k.share_at = -1.0; var sh_far := tm.share(ally)
	final_check("a robot shares its battery: our soldier by one of our robots shoots %.1f times as fast; theirs by it, and one of ours out of its reach, as ever; the robot itself as it does" % ToyFoes.SHARE_MUL,
		sh_a == ToyFoes.SHARE_MUL and sh_f == 1.0 and sh_b == 1.0 and sh_far == 1.0, [sh_a, sh_f, sh_b, sh_far])
	# on its treads to where it is sent: from our base to the middle of the room
	for u in tm.units("us") + tm.units("them"): u.k.slip = Vector2.ZERO; u.k.slip_t = 0.0
	put.call(dv, ModeFreeze.BOT_SPAWN.us[0]); dv.speed = sp[dv]; dv.k.hot = ModeFreeze.FLOOR_HOT[0]; dv.k.hot_t = 999.0; dv.k.path = []; dv.k.gat = null
	var dv0 := dv.pos; run.call(16.0)
	final_check("a robot of ours on its treads from our base to where it is sent, across the room on the floor", Vector2(dv.pos.x - dv.k.hot.x, dv.pos.z - dv.k.hot.z).length() < 3.5 and dv.pos.y < 0.1 and dv0.distance_to(dv.pos) > 30.0, [dv0, dv.pos, dv.k.get("unstick", 0)])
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
	final_check("bedtime: the owner looking in, one of our robots keeps still (not caught); one of theirs that drives on is picked up and boxed: a point to us, and it is back on their side as a robot after a long wait",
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
	final_check("a robot that fell (or was boxed) is back as a robot at its side's base, on the floor, at full strength",
		uq.size() == 1 and back_us.size() == 2 and back_th.size() == 2 and back_us.any(func(u): return at_base.call(u, ModeFreeze.BOT_SPAWN.us) and u.hp == ToyMatch.ALLY_HP)
		and back_th.any(func(u): return at_base.call(u, ModeFreeze.BOT_SPAWN.them) and u.hp == 90.0), [uq.size(), back_us.map(func(u): return u.pos), back_th.map(func(u): return u.pos)])
	# back to the sweep for whatever follows
	Store.settings.toyMode = "sweep"; Store.save.money = money0; Store.save.best = best0; pl.invuln = 0.0
	gm.begin(9); final_check("the sweep again after the robots: the hundred toys, no team mode", gm.tm == null and en.list.size() == 100)

## what a falling toy reads of its pieces (the corners it is laid down by; what its one mesh is made of once it lies still):
## read once as a level starts (ToyFoes.warm, ToyBot.warm: ToyArt/ToyBot.corners, RaceArt.arrays), not at each fall, and
## every answer the same to the last bit as when each fall read every piece back from the graphics card afresh
func _fall_reads(gm: Game, en: Enemies, pl: Player, g: Guns, pr: Proj, w: World, cam: Camera3D) -> void:
	var money0: int = Store.save.money; var best0: Dictionary = (Store.save.best as Dictionary).duplicate()
	# what is kept of a made mesh is what the card holds of it; a mesh made anywhere else (one that changes) read afresh
	var bm := ToyArt.part("thigh_l", 1); var a1 := RaceArt.arrays(bm)
	var am := ArrayMesh.new(); var tri := []; tri.resize(Mesh.ARRAY_MAX); tri[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3.ZERO, Vector3.RIGHT, Vector3.UP])
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, tri); var t1 := RaceArt.arrays(am)
	final_check("a made mesh read back once and kept with it, the same as reading it again; any other mesh read afresh each time",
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
	final_check("a soldier's and a robot's pieces' corners (what a fall lays them down by): every corner of the coarsest mesh, each once", cbad.is_empty(), cbad)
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
	final_check("battery rush starts with all a soldier is drawn with at its three levels of detail, and the robots' pieces in their four colours, made; with their corners and what they are made of read",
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
	final_check("a robot (over either way, its upper body turned or not) and a soldier (eight ways over) lie down at the very angle they did when every fall read its pieces afresh",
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
	final_check("a robot, and a soldier with stress marks, lying still: drawn as the very meshes they were when each of their pieces was read afresh",
		fbad.is_empty() and marked and nmat[0] >= 2 and nmat[1] >= 2, [fbad, marked, nmat])
	# back to the sweep for whatever follows
	Store.settings.toyMode = "sweep"; Store.save.money = money0; Store.save.best = best0; pl.invuln = 0.0
	gm.begin(9); final_check("the sweep again after the falls' reads: the hundred toys, no team mode", gm.tm == null and en.list.size() == 100)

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
	final_check("bug 15: a briefing come back to from the weapon layout is drawn again: the gun put in is listed and 출동 opens",
		b_shut and fu.cur == "brief" and not fu.br_go.disabled and fu.br_gear.text.contains("1 " + Weapons.LIST.pistol.short), [b_shut, fu.cur, fu.br_go.disabled, fu.br_gear.text])
	fu.show_result("dead"); var ov0: String = (fu.ov.best as Label).text
	fu.shop_ctx = 1; fu.open_sub("shop"); Store.save.money += 120000; fu.back()   # (as if ivory were sold in the shop)
	final_check("bug 15: the result sheet come back to from the shop shows the bag as it is now",
		ov0.ends_with("가방 " + Store.won(50000)) and fu.cur == "over" and (fu.ov.best as Label).text.ends_with("가방 " + Store.won(170000)), [ov0, (fu.ov.best as Label).text])
	# 16: the reset and the save start on 취소/닫기, the load and the password on 확인 (and then their box)
	var focus_on := {}
	for kd in ["reset", "save", "load", "dev"]:
		fu.open_dialog(kd); fu._focus_first(fu.screens.dlg)
		focus_on[kd] = "cancel" if fu.dlg_cancel.has_focus() else ("ok" if fu.dlg_ok.has_focus() else "none")
		fu.close_sub()
	final_check("bug 16: the reset's and the save's first focus is 취소/닫기 (one Enter or Space wipes nothing), as the browser game's; the load and the password start on their own button",
		focus_on == {"reset": "cancel", "save": "cancel", "load": "ok", "dev": "ok"}, focus_on)
	# 17: in a fight the weapon layout is not left with no gun in it, however it is closed
	fu.in_stage = true; fu.show_screen("brief"); fu.back_stack.clear(); Store.save.loadout = [null, null, null, null, null, null, null]
	fu.open_sub("loadout"); fu.lo_msg.text = ""; fu.back(); var l_back: String = fu.cur; var l_msg: String = fu.lo_msg.text
	var done_b: Button = null
	for b9 in (fu.screens.loadout as Control).find_children("*", "Button", true, false):
		if (b9 as Button).text == "완료": done_b = b9
	fu.lo_msg.text = ""; done_b.pressed.emit(); var l_done: String = fu.cur; var l_msg2: String = fu.lo_msg.text
	Store.save.loadout[0] = "pistol"; fu.back(); var l_ok: String = fu.cur; fu.in_stage = false
	final_check("bug 17: in a fight the weapon layout is not shut with no gun in it, by Esc or the back button as by 완료; with a gun in it, it shuts",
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
	final_check("bug 18: stage 5's shop (from its briefing or its pause) has no gun to rent, cancel, load or put in the layout, and says why; another stage's has",
		t_brief.is_empty() and t_pause.is_empty() and t_say.contains("장난감 방에서는 장난감 총만 씁니다") and t_one.has("대여") and t_one.has("대여 취소"), [t_brief, t_pause, t_one.size(), t_say.left(160)])
	var rr := Game.new(); rr.stage = 9; rr.deployed = true; rr.return_rentals(); var r9: Array = (Store.save.rented as Array).duplicate()
	rr.stage = 1; rr.deployed = true; rr.return_rentals()
	final_check("bug 18: a rental is not used up by stage 5 (its toy guns only): it waits for the next stage, and goes back when that one ends",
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
	final_check("bug 19: what a guided rocket may lock on to, as the browser game's: not a beast you ride, one in a cage, one too far off to be drawn, a spider mine lying buried or not yet set (one running at you it may), nor in stage 5 a toy soldier gone in its blink or hiding farther off than its bar shows",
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
	final_check("bug 19: in stage 4 the lock passes over a spider mine lying buried in the middle of the sights, and takes it once it is up and running",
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
	final_check("bug 20: 1-2's flamethrower man's fire (360 specks in 2 s) has its screen colours worked out six times at most; colours nearer than 1/255 share one; and the cache is let go of past 2,048 colours",
		fm != null and f_specks > 0 and f_cols >= 1 and f_cols <= Enemies.FLAME_COLS.size() and f_near == 1 and Fx._shown.size() <= Fx.SHOWN_MAX, [f_cols, f_specks, f_near, Fx._shown.size()])
	Fx._shown.clear(); Store.save = keep_save; cam.global_transform = keep_cam

# touch buttons let go in a pause, are checked with the whole game in tests/fight.gd and tests/touch.gd) ----------------
func _fixes_154(gm: Game, en: Enemies, pl: Player, w: World) -> void:
	var keep_save: Dictionary = Store.save.duplicate(true); var keep_down: Callable = gm.on_down
	# 11: falling tells the game's frame at once (it stops the fight there and then), and a run already over gets nothing
	Store.save = Store.save0(); gm.begin(1); var downs := []
	gm.on_down = func(k: String) -> void: downs.push_back(k)
	pl.jet_on = true; gm.over("dead")
	var c_owned: Array = (Store.save.owned as Array).duplicate(); gm.open_chest()
	final_check("bug 11: falling tells the game's frame at once (as the browser game's, the fight stops there and then) and ends the jetpack; a chest opened after takes nothing",
		downs == ["dead"] and not pl.jet_on and Store.save.owned == c_owned, [downs, pl.jet_on, Store.save.owned])
	gm.on_down = keep_down
	gm.begin(14); var shp: Ship = w.ship; var k_bee = gm.mid
	pl.invuln = 0.0; pl.hp = 1.0; pl.hurt(50, Vector3.ZERO); gm.update(0.02); var k_over: bool = gm.ended
	en.damage(k_bee, 1e6, k_bee.pos, Vector3(0, 0, 1), false)
	final_check("bug 11: in 4-2 the hall's key comes only with the queen bee, and not once the run is over (fallen, the queen shot after gets you nothing)",
		k_over and not shp.key and not Store.save.cleared.has(14), [k_over, shp.key])
	var mn = load("res://scripts/main.gd")
	final_check("bug 11: in the second after you fall the phone's back button does nothing (the result is on its way)", mn.back_action("down", "", false) == "none", mn.back_action("down", "", false))
	# 12: a stage cleared in the air: the jetpack off and down on the floor for the way out
	Store.save = Store.save0(); gm.begin(1); pl.invuln = 1e9
	var gy := Phys.ground_at(pl.pos.x, pl.pos.y + 1.0, pl.pos.z, Player.R); var g_exp := Phys.ground_at(pl.pos.x, gy + 7.0, pl.pos.z, Player.R)
	pl.pos.y = gy + 7.0; pl.jet_on = true; pl.grounded = false; pl.vel.y = 2.0
	gm.finish()
	final_check("bug 12: a stage cleared while flying turns the jetpack off and sets you on the floor for the way out, as the browser game's",
		gm.ended and not pl.jet_on and g_exp < gy + 6.0 and absf(pl.pos.y - g_exp) < 1e-4 and pl.vel.y == 0.0, [gm.ended, pl.jet_on, pl.pos.y, g_exp])
	# 13: the jetpack does not start on an animal, thrown, down (stage 5) or held (bedtime); on your feet it does
	Store.save = Store.save0(); gm.begin(1); var fake := Enemies.Foe.new(); var jt := []
	for how in ["none", "ride", "toss", "out", "held"]:
		pl.jet_end(); Store.save.items.jet = 1; pl.stun_t = 0.0; pl.jet_last_tap = -9.0
		en.animals.m = fake if how == "ride" else null; pl.toss_on = how == "toss"; pl.out = how == "out"; pl.held = how == "held"
		pl.jet_tap(100.0); pl.jet_tap(100.1); jt.push_back([pl.jet_on, int(Store.save.items.jet)])
	en.animals.m = null; pl.toss_on = false; pl.out = false; pl.held = false; pl.jet_end()
	final_check("bug 13: the jetpack does not start (nor use up its one go) on an animal or thrown, as the browser game's, nor down or held in stage 5; on your feet it does",
		jt == [[true, 0], [false, 1], [false, 1], [false, 1], [false, 1]], jt)
	Store.save = keep_save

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
	final_check("the gun in your hands marks its pixels (MoonShadow.HAND), and the occlusion passes them by from the mark alone (no 0.9 m cut, so a wall you stand against keeps its occlusion)",
		hd_all > 100 and hd_bad == 0 and MoonShadow.HAND == 4 and AoView.APPLY_SHADER.contains("compare_greater, 3") and not AoView.APPLY_SHADER.contains("near_skip"), [hd_all, hd_bad])
	final_check("the guns' parts share one set of materials; the machine gun's metal heats to the browser game's red (its paint towards 0x8a0d06 by 0.85, a glow of 0.42, 0.012, 0.004, in their linear numbers) and cools back, no other gun with it", pm_same and ht_ok, [pm_with, ht_k1])
	var MS = load("res://scripts/main.gd")
	for id in Toys.ORDER:
		var t := Toys.build(id); holder.add_child(t)
		var at: Vector3 = MS.toy_ads(id)   # (where it is aimed: the water gun's further out, Toys.ADS)
		var off: Vector2 = GunModels.clear_offset(t, at, GunModels.CLEAR, MS.TOY_TURNS)
		var n2 := _hits(_tris(t, at + Vector3(off.x, off.y, 0)), GunModels.CLEAR * 0.999); var n0 := _hits(_tris(t, at), GunModels.CLEAR * 0.999)
		if n2 > 0: bad.push_back("toy %s: %d" % [id, n2])
		if n0 > 0: lifted += 1
	final_check("aimed, no gun hides what you aim at: nothing of the eight guns (iron sights or any optic, the biggest muzzle and under-barrel parts on) nor the nine toy guns comes within 6 %% of the screen's height of the middle, by rays through the middle; an optic's window stays on the eye line; held as before, %d of the 17 covered it" % lifted,
		bad.is_empty() and lifted >= 12, bad)
	holder.free()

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
	final_check("the rifle is the pictures' M4: %d pieces of M4Art's, each its own mesh on the rifle's one material, as long as the rifle always was (the muzzle at -0.56 m, the butt at +0.38 m)" % names.size(),
		M.has("art") and names.size() == 17 and all_there and absf(box.position.z - (-0.56)) < 0.002 and absf(box.end.z - 0.38) < 0.004 and box.size.x < 0.08, [box])
	var shown := func(list: Array) -> Array: return list.map(func(n): return (piece.call(n) as Node3D).visible)
	var iron_up: Array = shown.call(["fsb_frame", "fsb_post", "buis_up", "peq_top", "fsb_fold", "buis_down", "peq_left", "hider"])
	var lift_i: float = gmm.lift.rifle
	gmm.apply_look("rifle", {"sight": "holo", "muzzle": "sup", "under": "vgrip", "paint": "base"})
	var optic_on: Array = shown.call(["fsb_frame", "fsb_post", "buis_up", "peq_top", "fsb_fold", "buis_down", "peq_left", "hider"])
	var lift_o: float = gmm.lift.rifle
	final_check("as the pictures show it: with the iron sights up, the front sight's frame and post stand, the rear sight is up and the tan laser box rides on top; with an optic on, the front sight lies folded, the rear sight is down and the laser box goes to the left rail (out of the sight's way); the A2 flash hider only when no muzzle part takes its place",
		iron_up == [true, true, true, true, false, false, false, true] and optic_on == [false, false, false, false, true, true, true, false], [iron_up, optic_on])
	var ys: float = GunModels.MUZZLE.rifle[2] + float(M.lift_optic); var riser := ys - M4Art.WIN_UP - M4Art.RAIL_TOP
	var fold_top := 0.0
	var fb := (piece.call("fsb_fold") as MeshInstance3D).get_aabb(); fold_top = fb.end.y
	final_check("aimed, the rifle goes down only as far as it must: with the iron sights over the front sight (%.1f cm), with an optic only past its rails and parts (%.1f cm), the folded front sight lying low on the barrel (its top %.1f cm over the bore line); so the holographic sight stands on the rail as the picture's (%.1f mm under it), its window's middle on your eye" % [lift_i * 100.0, lift_o * 100.0, (fold_top - M4Art.BORE) * 100.0, riser * 1000.0],
		lift_o < lift_i - 0.02 and absf(lift_o - float(M.lift_optic)) < 1e-6 and riser >= 0.0 and riser < 0.006 and fold_top < M4Art.RAIL_TOP - 0.01, [lift_i, lift_o, riser, fold_top])
	gmm.apply_look("rifle", {"sight": "iron", "muzzle": "none", "under": "none", "paint": "tan"})
	var art: ShaderMaterial = M.art
	var tan_on: bool = float(art.get_shader_parameter("paint_on")) > 0.5 and (art.get_shader_parameter("paint") as Color).is_equal_approx(Color("b39466"))
	gmm.apply_look("rifle", {"sight": "iron", "muzzle": "none", "under": "none", "paint": "gold"})
	var gold_on: bool = absf(float(art.get_shader_parameter("paint_metal")) - 0.95) < 1e-6 and absf(float(art.get_shader_parameter("paint_rough")) - 0.2) < 1e-6
	gmm.apply_look("rifle", {"sight": "iron", "muzzle": "none", "under": "none", "paint": "base"})
	var base_off: bool = float(art.get_shader_parameter("paint_on")) < 0.5 and float(art.get_shader_parameter("paint_metal")) < 0.0
	var other: ShaderMaterial = M4Art.mat()
	final_check("the customisation's paint goes onto the rifle's own material (desert tan, gold with its own shine) and comes off again; each rifle has its own (one gun's paint is not another's), the parts one shared",
		tan_on and gold_on and base_off and other != art and other.get_shader_parameter("paint_on") in [null, 0.0] and M4Art.parts_mat() == M4Art.parts_mat(), [tan_on, gold_on, base_off])
	holder.free()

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
	final_check("the shotgun is the pictures' pump gun: %d pieces of ShotgunArt's, each its own mesh on the gun's one material (M4Art's make, not the rifle's own), as long as the shotgun always was (the muzzle at -0.62 m, the butt at +0.40 m)" % names.size(),
		M.has("art") and names.size() == 12 and all_there and M.art != gmm.models.rifle.art and absf(box.position.z - (-0.62)) < 0.002 and absf(box.end.z - 0.40) < 0.004 and box.size.x < 0.08, [box])
	var shown := func(list: Array) -> Array: return list.map(func(n): return (piece.call(n) as Node3D).visible)
	var sights := ["fsight", "ghost", "fsight_fold", "ghost_down"]
	var iron_up: Array = shown.call(sights); var lift_i: float = gmm.lift.shotgun
	gmm.apply_look("shotgun", {"sight": "holo", "muzzle": "sup", "under": "vgrip", "paint": "base"})
	var optic_on: Array = shown.call(sights); var lift_o: float = gmm.lift.shotgun
	final_check("with the iron sights the front sight's ears and the ghost ring stand; with an optic on both lie folded out of its way, so aimed the gun goes down only as far as its barrel and parts need (iron sights %.1f cm, an optic %.1f cm), and the optic stands that much over the rail" % [lift_i * 100.0, lift_o * 100.0],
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
	final_check("after each shot the pump goes back %.0f cm, what hangs under it and your left hand with it, and is home again by 0.28 s, as the pump's sound plays; the rifle has no pump" % (ShotgunArt.PUMP_STROKE * 100.0),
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
	final_check("the muzzle's flash comes out of the end of whatever is on it (the barrel at -0.62 m, the can at -0.72, the brake at -0.66, the hider at -0.67), and the customisation's paint goes onto the shotgun's own material",
		absf(float(fz.none) - (-0.62)) < 1e-6 and absf(float(fz.sup) - float(tips.sup)) < 0.002 and absf(float(fz.comp) - float(tips.comp)) < 0.002 and absf(float(fz.hider) - float(tips.hider)) < 0.002 and olive_on, [fz, tips])
	holder.free()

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
	final_check("the SMG is the pictures' gun of the MP5's kind: %d pieces of SmgArt's, each its own mesh on the gun's one material (M4Art's make, not the rifle's nor the shotgun's own), as long as the SMG always was (the muzzle at -0.26 m, the butt at +0.316 m)" % names.size(),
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
	final_check("as the pictures show it: with the iron sights the hooded front sight stands and the tan laser box rides on the cocking tube; with an optic on, the hood lies folded flat and the laser box goes to the left rail (out of the sight's way); the slotted flash hider only when no muzzle part takes its place",
		iron_up == [true, true, false, false, true] and sights_on.values().all(func(v): return v == [false, false, true, true, false]), [iron_up, optic_on])
	var ys_d: float = GunModels.MUZZLE.smg[2] + float(lifts.dot); var ys_h: float = GunModels.MUZZLE.smg[2] + float(lifts.holo)
	var riser := ys_h - M4Art.WIN_UP - SmgArt.RAIL_TOP
	var fold_top := (piece.call("fsight_fold") as MeshInstance3D).get_aabb().end.y
	var own_dot: Node3D = M.parts.sight.dot; var dot_box := AABB(); var lens_y := -1.0
	for c in own_dot.get_children():
		var mi := c as MeshInstance3D
		if mi.mesh is ArrayMesh: dot_box = mi.get_aabb()
		elif mi.mesh is CylinderMesh: lens_y = mi.position.y
	final_check("aimed, the SMG goes down only as far as it must: past the hood with the iron sights (%.1f cm), with an optic only past its tube, rails and parts (%.1f cm), the folded hood no higher than the block it lies on (%.1f cm over the bore); the holographic sight stands on its rail as low as it can (%.1f mm over it), so the gun goes down further for it (%.1f cm); the red dot is the pictures' own micro sight on its mount, its lens on the eye line; the rifle's and the shotgun's optics as before" % [lift_i * 100.0, float(lifts.dot) * 100.0, (fold_top - SmgArt.BORE) * 100.0, riser * 1000.0, float(lifts.holo) * 100.0],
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
	final_check("the muzzle's flash comes out of the end of whatever is on it (the hider at -0.26 m, the can at -0.37, the brake at -0.30, the three-prong hider at -0.31; the rifle's and the shotgun's parts each their own too); the grips clamp onto the handguard's bottom rail; the customisation's paint goes onto the SMG's own material",
		absf(float(fz.none) - (-0.26)) < 1e-6 and absf(float(fz.sup) - (-0.37)) < 1e-6 and absf(float(fz.comp) - (-0.30)) < 1e-6 and absf(float(fz.hider) - (-0.31)) < 1e-6 and off.is_empty()
		and absf(ug.end.y - SmgArt.UNDER_TEETH) < 0.003 and absf(ug.get_center().z - SmgArt.UNDER_Z) < 0.01 and pink_on, [fz, tips, off, ug])
	holder.free()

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
	final_check("the sniper rifle is the pictures' bolt-action rifle: %d pieces of SniperArt's (its scope among them: it has no sight to change), each its own mesh on the gun's one material, as long as it always was (the muzzle at -0.70 m, the butt at +0.42 m); aimed it still goes down out of what you aim at (%.1f cm) before the scope's view comes up" % [names.size(), float(gmm.lift.sniper) * 100.0],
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
	final_check("the three-port brake only when no muzzle part takes its place; the flash comes out of the end of whatever is on the muzzle (the brake at -0.70 m, the can at -0.85, the brake part at -0.74, the hider at -0.75); the grips and the laser clamp onto a short rail they bring under the fore-end; the customisation's paint goes onto the rifle's own material",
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
	final_check("after each shot the bolt works, as the first picture shows it: your hand goes from the grip onto its ball, the handle comes up, the bolt back %.1f cm (its sleeve with it) and the empty case is thrown out of the port, then forward and down by the bolt's sound (0.52 s), your hand back on the grip" % (SniperArt.BOLT_BACK * 100.0),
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
	final_check("the rocket launcher is the pictures' launcher: %d pieces of RocketArt's (the bumpers, the tube, the sight unit, its day sight, the straps, the handle, the trigger housing and three grips), each its own mesh on its one material, as long as it always was (its front at -0.72 m, its back at +0.24 m); nothing of the customisation's goes on it; aimed it goes down out of what you aim at (%.1f cm)" % [names.size(), float(gmm.lift.rocket) * 100.0],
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
	final_check("while a rocket is loaded its seeker shows in the tube's mouth, a little inside the bumper's face; fired, the mouth is empty; your right hand is on the pistol grip and your left on the fore grip under the sight unit",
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
	final_check("its reload, as the first picture shows it: your left hand leaves the fore grip, comes back with the next rocket beside the tube's mouth on your side, brings it in line %.0f cm ahead of the mouth, pushes it in by its nose (your arm going with it) and goes back to the grip; the launcher is held turned in a little while you do (its front %.2f rad in, others still tip and roll over), and on your shoulder its back is past your eye" % [RocketArt.LOAD_SLIDE * 100.0, hold.w],
		off_grip and beside and in_line and pushing and home and arm_with and turned and others and shoulder, [st, hold, arch])
	gmm.apply_look("rocket", {"sight": "iron", "muzzle": "none", "under": "none", "paint": "tan"})
	var art: ShaderMaterial = M.art
	final_check("the customisation's paint goes onto the launcher's own material (its tube and sight unit; its grips darker)",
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
	final_check("the grenade launcher is the pictures' revolving launcher: %d pieces of GlArt's (its cylinder, its crane and a round's brass for each of its six chambers among them), each its own mesh on its one material, its muzzle where it always was (-0.40 m) and no stock behind its grip (+0.21 m); the three optics go on its strap's rail, only the laser under its barrel" % names.size(),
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
	final_check("the front sight's hood and the rear sight's ring stand up for the iron sights and fold flat under an optic (aimed, the launcher goes down %.1f cm with the iron sights, %.1f cm with an optic); the laser clamps onto a short rail it brings under the barrel's front" % [li * 100.0, lo * 100.0],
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
	final_check("after each shot the cylinder turns a chamber on (%.0f degrees, done by 0.2 s) and the fired round's brass is gone from its chamber; reloading, as the first picture shows it, the cylinder swings out to your side (its axis %.1f cm out), your right hand brings two rounds at a time and pushes them in (shown: %s), only as many as you carry, the cylinder swings home and your hand goes back to the grip; the launcher is held tipped up and turned in while you do" % [rad_to_deg(turned_by), -out_x * 100.0, str(counts)],
		full == 6 and just and absf(turned_by - PI / 3.0) < 0.01 and after == 5 and two == 2 and none == 0 and out_x < -0.04 and hand_off and in_hand == 2 and counts == [2, 4, 6]
		and short == 3 and home and back and tip.x < 0.0 and tip.w > 0.2, [full, just, turned_by, after, two, none, out_x, in_hand, counts, short, home, back])
	gmm.apply_look("gl", {"sight": "iron", "muzzle": "none", "under": "none", "paint": "olive"})
	var art: ShaderMaterial = M.art
	final_check("the customisation's paint goes onto the launcher's own material (its frame, barrel and cylinder; its grips darker)",
		float(art.get_shader_parameter("paint_on")) > 0.5 and (art.get_shader_parameter("paint") as Color).is_equal_approx(Color("59633f")), [art.get_shader_parameter("paint")])
	holder.free()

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
	final_check("the pistol is the pictures' Desert Eagle-style pistol: %d pieces of PistolArt's (its barrel's block, rail and front sight, the slide with its rear sight and safeties, the frame, the beavertail, the hammer, the guard, the trigger, the grip's panels and the magazine), each its own mesh on its one material, its muzzle where it always was (-0.16 m), its slide's back where the old one's was (+0.05 m), the beavertail past it over your hand; three optics, the laser and three muzzle parts go on it" % names.size(),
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
	final_check("the flash comes out of the end of whatever is on the muzzle (the bore at -0.16 m, the can at -0.24, the brake at -0.20, the hider at -0.21); the laser clamps onto a short rail it brings under the dust cover; the optics, at a handgun's size (0.65 of a rifle's), sit on the rail along the barrel's top",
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
	final_check("after each shot the slide comes back %.1f cm (its rear sight and safeties with it) and home by 0.11 s, and the empty case flies out of the port on its right, up and out, gone by 0.62 s" % (PistolArt.SLIDE_BACK * 100.0),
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
	final_check("its reload, as the first picture shows it: the magazine drops out of the grip as your left hand leaves it, your left hand brings the next one up under the grip and pushes it in, reaches over the slide's back, pulls it back and lets it go home, and goes back under your right hand, which stays on the grip; the pistol is held turned in at the hip as that picture holds it, and while you reload raised, nose up and turned in further, its left side toward you",
		dropped and brought and pushing and seated and racked and let_go and done and arm_with and right_stays and tipped, [st, tip])
	gmm.apply_look("pistol", {"sight": "iron", "muzzle": "none", "under": "none", "paint": "gold"})
	var art: ShaderMaterial = M.art
	final_check("the customisation's paint goes onto the pistol's own material (its slide, barrel and frame; its grip darker)",
		float(art.get_shader_parameter("paint_on")) > 0.5 and (art.get_shader_parameter("paint") as Color).is_equal_approx(Color(Custom.PAINTS[Custom.paint_index("gold")].c)), [art.get_shader_parameter("paint")])
	holder.free()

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
	final_check("the machine gun is the pictures' drum-fed machine gun of the AK's make: %d pieces of LmgArt's (its slotted hider, barrel, gas block, front sight up or folded, handguard, bipod and its legs, receiver, dust cover, bolt carrier, rear sight up or folded, guard, trigger, grip, hinge, tube, stock, drum), each its own mesh on its one material, its muzzle where it always was (-0.62 m) and its butt where the old one's was (+0.46 m), the drum under it down to 0.23 m below the bore; three optics, two grips and the laser, three muzzle parts go on it" % names.size(),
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
	final_check("the flash comes out of the end of whatever is on the muzzle (its own hider's face at -0.62 m, the can at -0.72, the brake at -0.66, the three-prong hider at -0.67, its own hider hidden under them) and the gun's own flash goes with it; the grips and the laser clamp on the rail under the handguard behind the bipod; the optics sit on the dust cover's rail, the front sight and the rear sight folded down under them",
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
	final_check("after each shot the bolt carrier and the charging handle come back %.1f cm and home by 0.05 s, the empty case flies out of the port on the right, up and back over the gun (as the moving picture's), gone by 0.6 s, the folded bipod's legs shake on their pivot and settle, and the gun jolts (up, back, rolled its own way) and is still again" % (LmgArt.CARRIER_BACK * 100.0),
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
	final_check("a long burst keeps up to twelve empty cases in the air (one a shot, a shot each 0.05 s), the gun climbs a little the longer it fires and eases back after; each shot's flash is its own, one of the moving picture's three: a long plume of fire reaching out a third of a metre and more (the most often), a round fireball, or a small glow (lighting the gun less), the burst's first a plume, the longest",
		in_air >= 10 and in_air <= GunModels.LMG_CASES and climb > 0.01 and eased and varied and three, [in_air, climb, M.lm.climb, scales.slice(0, 4), kinds, lights])
	# the flash's shape, by what is on the muzzle; none down the sights
	var shapes := {}
	for mz in ["none", "hider", "comp", "sup"]:
		gmm.apply_look("lmg", {"sight": "iron", "muzzle": mz, "under": "none", "paint": "base"}); fl.show_k(0.8, true); shapes[mz] = fl.shape() if mz != "none" else ("own" if fl.shape() in ["plume", "ball", "spark"] else fl.shape())
	fl.show_k(0.8, false); var aimed_off := not fl.visible
	fl.show_k(0.0, true); var gone := not fl.visible
	gmm.apply_look("lmg", {"sight": "iron", "muzzle": "none", "under": "none", "paint": "base"})
	final_check("the machine gun's own flash is shaped by its muzzle: out of its own hider the moving picture's flames, out of the three-prong hider three points, out of the brake the flame thrown out sideways, out of the can a dull glow; none down the sights, none when the shot's flash is over",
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
	final_check("the machine gun's smoke: off its overheated barrel a puff every 0.06 s, twenty at most at once, rising 0.05 to 0.1 m a second as the browser game's; a puff out of the muzzle with each shot, growing to a third of a metre and more and lasting a second and more, so that they gather into a cloud before the gun as it fires on (as the moving picture's); a burst over, that cloud hanging there, wisps curling up from the muzzle and out of the port; each puff kept where it was let out as you turn away; drawn as one mesh, none when there is none",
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
	final_check("its reload, as the moving picture: your left hand comes up from out of sight to the drum and takes hold of it, rocks it forward out of the well about its front lug and pulls it down and away out of sight, brings the next one up, hooks its front in and rocks it home, goes up the side and over the top to the charging handle, pulls it back and lets it go, comes down the side and away out of sight, your forearm reaching to it from your elbow down to the left, your right hand on the grip all the while; the gun brought up and in as the drums are changed, its nose up as the next one goes in, then forward as the handle is worked; held turned in at the hip as the first picture holds it, and while you reload rolled to show the drum, then the other way for the handle",
		from_below and took and rocked and pulled_out and gone_out and brought and hooked and rocking and home_d and over_top and pulled and let_go and back_down and done and arm_with and moved and right_stays and tipped,
		[from_below, took, rocked, pulled_out, gone_out, brought, hooked, rocking, home_d, over_top, pulled, let_go, back_down, done, arm_with, moved, right_stays, tip_a, tip_b])
	# your left hand as it fires: off the gun, down out of sight (as the moving picture), or on the fore grip when one is fitted
	gmm.lmg("lmg", 9.0, 39, -1.0, dt, 0.0); var off_hand := hand.position.is_equal_approx(away) and (arm.position - a0).is_equal_approx(away - p0)
	var hip_at: Vector3 = GunModels.hip("lmg") + Basis(Vector3.UP, float(GunModels.HIP_YAW.lmg)) * away; var unseen := hip_at.y / -hip_at.z < -1.0   # (well below the bottom of the picture)
	gmm.apply_look("lmg", {"sight": "iron", "muzzle": "none", "under": "vgrip", "paint": "base"}); gmm.lmg("lmg", 9.0, 39, -1.0, dt, 0.0); var on_grip := hand.position.is_equal_approx(p0)
	gmm.lmg("lmg", 9.0, 39, 0.5, dt, 0.0); gmm.lmg("lmg", 9.0, 39, 1.0, dt, 0.0); var back_on := hand.position.is_equal_approx(p0)
	gmm.apply_look("lmg", {"sight": "iron", "muzzle": "none", "under": "none", "paint": "base"}); gmm.lmg("lmg", 9.0, 39, -1.0, dt, 0.0)
	final_check("as it fires your left hand is off the machine gun, down out of sight (the moving picture holds it at the hip by its grip alone); with a fore grip on it your left hand holds that, and goes back to it after a reload",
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
	final_check("the customisation screen shows a gun at rest whatever it was doing when the fight ended: the machine gun's drum home and its cases, flash and shaking legs gone, the pistol's magazine home and its slide forward, the revolving launcher's cylinder shut",
		busy and at_rest and p_busy and p_rest and g_busy and g_rest, [busy, at_rest, p_busy, p_rest, g_busy, g_rest])
	# the tracers: out of the gun's own muzzle where the view knows it
	var gn := Guns.new(); var cm := Camera3D.new(); holder.add_child(cm); gn.cam = cm
	var fixed := gn.muzzle(); gn.muzzle_at = Vector3(1, 2, 3); var own := gn.muzzle()
	final_check("a shot's tracer and smoke start at the gun's own muzzle where the view knows it (the machine gun's, turned in), else at the old point out to your right", fixed.is_finite() and own == Vector3(1, 2, 3), [fixed, own])
	gmm.apply_look("lmg", {"sight": "iron", "muzzle": "none", "under": "none", "paint": "gold"})
	var art: ShaderMaterial = M.art
	final_check("the customisation's paint goes onto the machine gun's own material (its receiver, dust cover and handguard; its grip, stock and drum darker)",
		float(art.get_shader_parameter("paint_on")) > 0.5 and (art.get_shader_parameter("paint") as Color).is_equal_approx(Color(Custom.PAINTS[Custom.paint_index("gold")].c)), [art.get_shader_parameter("paint")])
	holder.free()

## how high a sound sits (its RMS frequency: how fast it changes against how big it is), its peak and its length in seconds
func _pitch_of(path: String) -> Vector3:
	var w := _wav(path); var x: PackedFloat32Array = w[0]; var e := 0.0; var d := 0.0; var pk := 0.0
	for i in x.size():
		e += x[i] * x[i]; pk = maxf(pk, absf(x[i]))
		if i > 0: d += (x[i] - x[i - 1]) * (x[i] - x[i - 1])
	return Vector3(float(w[1]) / TAU * sqrt(d / maxf(e, 1e-12)), pk, x.size() / float(w[1]))

func _realm_pick_sound() -> void:
	var path := "res://sounds/rm_pick.wav"; var p := _pitch_of(path)
	var w := _wav(path); var x: PackedFloat32Array = w[0]; var sr := float(w[1])
	var f1 := _zc_hz(x, sr, 0.02, 0.12); var f2 := _zc_hz(x, sr, 0.12, 0.25); var r0 := _rms_at(x, sr, 0.0, 0.05); var r1 := _rms_at(x, sr, 0.15, 0.2)
	var click := _pitch_of("res://sounds/reload0.wav"); var pure := p.x / maxf(f1, 1.0)
	final_check("stage 6's briefing picks (your people, your bomb, the battle, the difficulty) sound one clear, bright note a little like a small bell (no more the oriole's call): one take, the same every time; a single steady pitch, G6 (1568 Hz), from start to end (the oriole's slid up and down), clear (its RMS frequency its pitch: only faint overtones beside it), ringing out (under half as loud a sixth of a second on, gone by half a second), gentle; the gun's click far above it, a noise",
		Ui.PICK_SOUND == "rm_pick" and Snd.takes("rm_pick").size() == 1 and absf(f1 - 1568.0) < 30.0 and absf(f2 - f1) < f1 * 0.01 and pure > 0.97 and pure < 1.08
		and p.x > 1400.0 and p.x < 1800.0 and r1 < r0 * 0.45 and p.z > 0.3 and p.z < 0.5 and p.y < 0.3 and click.x > 5000.0, [f1, f2, pure, p, r0, r1, click])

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
	final_check("6-A's lords (Karnok, the middle one, and Baal, the last) appear, as their name cards' cutscenes start, to a great bell tolling once over a soft dark chord: no saw's buzz and no hiss of noise in it (the edge of its sound in the hundreds of Hz; the old one's, a buzzing horn over noise, was in the thousands, as a crash's still is), dying away (its last 0.3 s under a third of its first), gentle at its peak; both lords' waking plays it",
		ok and edge_ref > 1500.0 and FileAccess.get_file_as_string("res://scripts/mode_raid.gd").contains('Snd.play("rd_boss"') and FileAccess.get_file_as_string("res://scripts/fiends.gd").count("mode.boss_awake(f)") == 2, [out, edge_ref])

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
	final_check("a health bar is turned to face you as a whole, from every side: its left end on your left and level, looked at from the north, east, south or west (the old bars' colour ran from the right seen from the south, and hid behind their own dark from the east and the west)",
		sides_ok, sides)
	var widths := []
	for d: float in [3.0, 8.0, 20.0, 30.0, 60.0]:
		look_from.call(0.3, d); var e3: Array = ends.call(); widths.push_back(snappedf((e3[1] as Vector2).x - (e3[0] as Vector2).x, 0.01))
	var w0: float = widths[1]; HpBar.screen_k = HpBar.TOUCH; look_from.call(0.3, 8.0); var e4: Array = ends.call(); var w_touch := (e4[1] as Vector2).x - (e4[0] as Vector2).x; HpBar.screen_k = 1.0
	var p20: Vector3 = HpBar.placed(Vector3.ZERO, Vector3(0, 0, -20), 1.0)[0]; var p4: Vector3 = HpBar.placed(Vector3.ZERO, Vector3(0, 0, -4), 1.0)[0]
	final_check("a health bar keeps one size on the screen from 2.5 m out to 30 m (a tenth of the screen's height long), farther shrinks only half as fast as what it is over, and on a phone is drawn 1.7 times as big; it is drawn up to 2.5 m nearer you than whom it is over, so a wall beside them does not cut it",
		widths.slice(0, 4).all(func(x: float) -> bool: return absf(x - w0) < w0 * 0.01) and w0 > vh * 0.09 and w0 < vh * 0.13 and widths[4] > w0 * 0.7 and widths[4] < w0 * 0.8
		and absf(w_touch - w0 * HpBar.TOUCH) < w0 * 0.02 and p20.is_equal_approx(Vector3(0, 0, -17.5)) and p4.is_equal_approx(Vector3(0, 0, -2.6)), [widths, vh, w_touch])
	# what it shows: the colour to how much is left, the part a hit took pale for a moment, then drained
	b.reset(1.0); b.set_frac(0.6); var g0 := [b.frac, b.ghost]; HpBar.face_all(get_tree(), cam, 0.2); var g1 := b.ghost
	HpBar.face_all(get_tree(), cam, 0.3); HpBar.face_all(get_tree(), cam, 0.1); var g_mid := b.ghost
	for i in 8: HpBar.face_all(get_tree(), cam, 0.1)
	var g2 := b.ghost; b.set_frac(0.9); var g3 := [b.frac, b.ghost]; var sm: ShaderMaterial = b.mat
	final_check("a hit leaves the part it took pale for a moment (0.35 s), then drains it away (0.9 of the bar a second); a mend shows nothing pale; the bar's shader is told each (how much is left, the pale part's end) and draws no marks along it",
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
	final_check("over the bar of whoever you last hurt, what is left of its health shows as a number (left / all, with thousands marked) for 3 seconds; nobody else's hit moves it, and a bar out of sight shows none",
		n1 == "%d / %d" % [roundi(e.max_hp) - 37, roundi(e.max_hp)] and lab_ok and n2 == "" and lab_gone and n3 == "6,250 / 12,500" and n4 == "", [n1, n2, n3, n4, lab_ok])
	# a blast of yours: the number over the one nearest it
	e.hp = e.max_hp; e2b.hp = e2b.max_hp; var spot := pl.pos + Vector3(0, 0, -6.0); spot.y = Phys.ground_at(spot.x, 2.0, spot.z, 0.4)
	e.pos = spot + Vector3(0.6, 0, 0); e2b.pos = spot + Vector3(-3.0, 0, 0); HpBar.clear()
	en.yours = true; en.splash(spot + Vector3(0.3, 1.0, 0), 6.0, 10.0); en.yours = false
	final_check("a grenade or rocket of yours that hurts several: the number shows over the one nearest the blast", HpBar._focus == e.bar and e2b.hp < e2b.max_hp and e.hp < e.max_hp, [e.hp, e2b.hp])
	# a real shot of yours, through the gun: the one it hits shows its number
	e.hp = e.max_hp; e.pos = spot; e.g.position = spot; e2b.pos = spot + Vector3(30.0, 0, 0); e2b.g.position = e2b.pos; HpBar.clear()
	g.reset(Weapons.ORDER.duplicate()); pl.reset(spot.x, spot.z + 5.0, 0.0); pl.pitch = -atan2(1.62 - 1.3, 5.0); pl.update(0.0, cam, 0.0)
	g.cur = "pistol"; g.cooldown = 0.0; g.trigger = true; g.trigger_edge = true
	for i in 3: g.update(1.0 / 30.0); pl.update(1.0 / 30.0, cam, 0.0)
	g.trigger = false
	final_check("a shot of yours through the gun that hits: the number shows over whom it hit", HpBar._focus == e.bar and e.hp < e.max_hp and not en.yours, [e.hp, e.max_hp])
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
	final_check("every stage's enemies wear the new bar, each kind in its own colour: people, toys, elves and demons red, zombies green, the lab's animals amber (and a little bigger), the ship's robots pale blue; a boss's half as big again",
		kinds_ok and is_equal_approx(float(kinds[7][4]), 1.2) and boss != null and is_equal_approx(boss.bar.base, 1.6), kinds)
	# a zombie on the ground: its bar amber, counting down to when it gets up (nothing pale: a countdown is no wound), then green again
	gm.begin(2); var z = null
	for o in en.list:
		if o.alive and o.type == "zombie" and not o.boss: z = o; break
	z.hp = z.max_hp * 0.5; z.bar.set_frac(0.5); z.bar.visible = true; HpBar.mark(z.bar, z.max_hp); en._down(z, null); var zc0: Color = z.bar.color; var zf0 := [z.bar.frac, z.bar.ghost]; var z_num := HpBar.number_text()
	en._update_downed(z, 1.0); var zf1 := [z.bar.frac, z.bar.ghost]; en._update_downed(z, Enemies.REVIVE); var zc2: Color = z.bar.color
	final_check("a zombie knocked down: its bar turns amber and counts down to when it gets back up, with nothing pale and no number (it is no health); up again, it is green and full and hidden",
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
	final_check("stage 5's and stage 6's team fights: our side's bars blue, theirs red (stage 6's with the thin white bar of a shield over it: 50 of 125 shows 40 %); a hit of yours on one of theirs shows its number",
		toys_ok and realm_ok and ally_bar.visible and is_equal_approx(ally_bar.frac, 0.5) and is_equal_approx(ally_bar.extra_frac, 0.4) and foe_marked, [toys_ok, fb.size(), realm_ok, ally_bar.frac, ally_bar.extra_frac, foe_marked])
	Store.settings = set0; HpBar.screen_k = k0; cam.global_transform = cam0; cam.fov = fov0; gm.begin(1)

func _hp_numbers(gm: Game, en: Enemies, pl: Player, cam: Camera3D) -> void:
	var set0: Dictionary = (Store.settings as Dictionary).duplicate(true); var cam0 := cam.global_transform
	final_check("상세 옵션: the number over whoever you hit is on for everyone, as it always was, until you choose otherwise (a computer and a phone alike)",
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
	final_check("boss-class are a stage's boss (stage 1's here), the 4-2 queen bee (its middle boss; not her escort) and 6-A's bosses and its elite (용암 거수); nobody else",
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
	final_check("켜기 shows the number over everyone you hit, 보스급만 over the boss-class only (a hit on the others after leaves the boss's number up), 끄기 over nobody; the bars themselves show all the same",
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
	final_check("the settings end in 상세 옵션: 체력 숫자 with 켜기, 보스급만 and 끄기, showing what is chosen; a choice there is kept",
		hn_head >= 0 and hn_row == hn_head + 1 and hn_items == ["켜기", "보스급만", "끄기"] and hn_sel == 1 and hn_off == "off", [hn_head, hn_row, hn_items, hn_sel, hn_off])
	hu.queue_free(); HpBar.clear(); Store.settings = set0; cam.global_transform = cam0; gm.begin(1)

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
	final_check("the drop-downs' lists (the gun, its parts and paint, the aim's colour, the loadout's guns) are in the game's own font, which has the Korean in them (on the web they came out as boxes: a list is a window of its own and took no font from its button)",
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
	final_check("aimed down the sights, the aim's own mark takes the colour chosen in 총기 커스텀, one for every gun: the dot in the middle (and its glow), through the sniper's scope its fine cross; red as it always was until another is chosen",
		first_ok and green_saved and all_guns and dot1.size() == 1 and (dot1[0][2] as Color).is_equal_approx(green) and halo1.size() == 1 and (halo1[0][2] as Color).is_equal_approx(Color(green, 0.35))
		and sc2 and r2.line_cols.size() == 2 and r2.line_cols.all(func(c): return (c as Color).is_equal_approx(Color(green, 0.9))) and dot3.size() == 1 and (dot3[0][2] as Color).is_equal_approx(Color("ff4b3a"))
		and str(Store.settings0(false).adsColor) == "ff4b3a" and Ui.ADS_COL[0][0] == "ff4b3a" and Ui.ADS_COL.size() >= 6, [first_ok, green_saved, all_guns, dot1, r2.line_cols, dot3])
	g.ads = 0.0; Store.settings = set0; cu.queue_free()

func _lmg_sound() -> void:
	var takes: Array = ["shot_lmg", "shot_lmg__1", "shot_lmg__2", "shot_lmg__3"].map(func(n): return _pitch_of("res://sounds/%s.wav" % n))
	var rifle := _pitch_of("res://sounds/shot_rifle.wav")
	final_check("the machine gun's shot is lower, duller and quieter than before (the owner's wish): four takes, each sitting far below the rifle's (no bright crack, no clack of the belt), lower at its peak and short",
		takes.size() == 4 and takes.all(func(t: Vector3) -> bool: return t.x < 600.0 and t.y < rifle.y * 0.7 and t.z < 0.35) and rifle.x > 1500.0, [takes, rifle])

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
	final_check("stage 5: a wind-up robot that sees you aims its blaster and fires it in threes and fours: a green bolt each (longer and thicker than a round, drawn over the bright floor, not added to it), 6 a hit at 42 m/s out of its muzzle at its shoulder's height, a green flash there and the blaster's zap",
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
	final_check("stage 5: now and then (you 8 to 28 m off) a wind-up robot sends its two missiles up out of the pods on its back, one and then the other: they go up (no higher than a few metres over it), over and down either side of you and go off there (15 each at most, 2.4 m round)",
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
	final_check("stage 5: ...and if you move as they come, where they come down follows you (no faster than 2.5 m/s, so you can run out from under them), still one either side of you",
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
	final_check("stage 5: now and then (you 6 to 18 m off, about its own height) a wind-up robot throws its silver bomb: it winds up with it in its right claw, up behind its shoulder, and lets it go over the top (at 0.6 of its throw); it lands by you, ticks and goes off (25 at most, 3 m round)",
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
	final_check("stage 5: a wind-up robot that has not seen you salutes now and then as it drives about (1.6 s, its right claw flat at its brow; the next some 9 to 18 s on)",
		absf(sal - ToyFoes.SALUTE_T) < 0.05 and sal_grip == "flat" and sal_hand > 1.55 and float(bot.k.salute_cd) > ToyFoes.SALUTE_GAP.x - 1.0, [sal, sal_grip, sal_hand, bot.k.salute_cd])

	# ---- its treads: as it goes the lugs go round (six steps of its belts) and the wheels turn; turning on the spot they run against each other ----
	put.call(Vector3(-30, 0, 48.5), PI / 2); bot.alert = false; bot.k.heading = PI / 2; bot.k.wander_t = 3.0; bot.k.salute_cd = 99.0
	var phs := {}; var wheel0: float = (R.wheel_lf as Node3D).rotation.x
	for i in 25:
		step.call(0.02, false); phs[int(R.phase[0])] = true
	var belts_ok: bool = (R.belt_l as MeshInstance3D).mesh == ToyBot.part("belt%d" % int(R.phase[0]), int(R.lod)) and (R.belt_r as MeshInstance3D).mesh == ToyBot.part("belt%d" % int(R.phase[1]), int(R.lod))
	var bl0: float = R.belt_s[0]; var br0: float = R.belt_s[1]; ToyBot.roll(R, -0.01, 0.01); var sp := ToyBot.lug_sp()
	var against: bool = absf(wrapf(float(R.belt_s[0]) - bl0, -sp / 2.0, sp / 2.0) - 0.01) < 1e-5 and absf(wrapf(float(R.belt_s[1]) - br0, -sp / 2.0, sp / 2.0) + 0.01) < 1e-5
	final_check("stage 5: a wind-up robot's treads run as it goes (the lugs round its belts, six steps of them, and the wheels turn); turned on the spot they run against each other",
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
	final_check("stage 5: a wind-up robot that has seen you turns its upper body to you on its waist (3 radians a second; its key's hit sphere goes round with it), as far round as 2.4 radians either way",
		absf(w_first + ToyFoes.WAIST * 0.1) < 1e-4 and absf(w_side + PI / 2.0) < 1e-3 and absf(w_up - w_side) < 1e-5 and w_key.is_equal_approx(Basis(Vector3.UP, w_side) * ToyFoes.KEY_HIT)
		and absf(absf(w_back) - ToyFoes.WAIST_MAX) < 1e-5 and bot.yaw == PI / 2, [w_first, w_side, w_up, w_back])

	# ---- steam from its exhaust as it drives, more the faster it goes; a flame there at full speed ----
	put.call(Vector3(-30, 0, 48.5), PI / 2); pl.pos = Vector3(-24, 0, 40.0); bot.alert = false; bot.los = false; bot.k.heading = PI / 2; bot.k.wander_t = 3.0; bot.k.salute_cd = 99.0; fxn.clear()
	for i in 50: step.call(0.02, false)
	var puffs: int = fxn._smoke.p.filter(func(sp2): return (sp2[6] as Color).is_equal_approx(ToyFoes.STEAM) and (sp2[2] as Vector3).distance_to(bot.pos) < 8.0).size()
	fxn.clear(); bot.k.v = ToyFoes.RC_TOP; bot.k.steam_t = 0.3; tf._bot_steam(bot, 0.02)
	var flame: bool = fxn._glow.p.any(func(sp3): return (sp3[6] as Color).r > 0.9 and (sp3[6] as Color).b < 0.3) and fxn._smoke.p.is_empty()
	bot.k.v = 0.0; bot.dist = 40.0; fxn.clear(); bot.k.steam_t = 0.0; tf._bot_steam(bot, 0.6); var far_none: bool = fxn._smoke.p.is_empty() and fxn._glow.p.is_empty()
	final_check("stage 5: a wind-up robot puffs steam out of its exhaust as it drives about (a puff every 0.15 to 0.5 s, the faster the more), a flame there at full speed; none more than 30 m off",
		puffs >= 2 and flame and far_none, [puffs, flame, far_none])

	# ---- a team match's robots are in their side's colours ----
	var red: Enemies.Foe = en.spawn("rc", -20.0, 40.0, {"side": "them", "tint": 1}); var blue: Enemies.Foe = en.spawn("rc", -16.0, 40.0, {"side": "us", "tint": 2})
	var tinted := func(e: Enemies.Foe, col: String) -> bool:
		var tr_R: Dictionary = e.k.bot
		return str(e.k.tint) == col and (tr_R.chest as MeshInstance3D).mesh == ToyBot.part("chest", int(tr_R.lod), col) and (tr_R.helmet as MeshInstance3D).mesh == ToyBot.part("helmet", int(tr_R.lod), col) and (e.far as MeshInstance3D).mesh == ToyBot.far_lower(col)
	final_check("stage 5: a team match's wind-up robots wear their side's colour (red for theirs, blue for ours) on their copper parts, far meshes too",
		tinted.call(red, str(ToyFoes.THEIRS.car[1])) and tinted.call(blue, str(ToyFoes.OURS.car[2])) and tinted.call(bot, ToyBot.COPPER), [red.k.tint, blue.k.tint])

	# ---- its card in the enemy book ----
	var card: Dictionary = Codex.foes().filter(func(c): return c.get("name", "") == "태엽·RC 유닛")[0]
	final_check("the enemy book's wind-up robot (1.44.0): its blaster, back missiles, silver bomb and treads, with their numbers",
		str(card.arms) == "블래스터 · 등 미사일 · 은색 폭탄 · 궤도 몸통" and str(card.dmg).begins_with("블래스터 한 발 6 · ") and str(card.dmg).contains("미사일 15 × 2 (반경 2.4 m)") and str(card.dmg).contains("폭탄 25 (반경 3 m)")
		and str(card.skill).contains("30 m 안에서 블래스터") and str(card.trait).contains("투명한 가슴"), [card.arms, card.dmg])
	pr.clear(); pl.invuln = 0.0; en.fx = fx0; pr.fx = pfx0; Snd.keep_log = log0; Store.settings = set0

func _elf_wood(gm: Game, en: Enemies, pl: Player, g: Guns, pr: Proj, w: World, cam: Camera3D, fxn: Fx, lt) -> void:
	reset_test_state(); seed(610)
	var save0: Dictionary = Store.save
	gm.begin(10); var W: ElfWood = w.wood; var fk: Folk = en.folk; var T := ElfWood.TC
	# ---- the stage and its map ----
	var kinds := {}
	for e in en.list: kinds[e.type] = int(kinds.get(e.type, 0)) + 1
	final_check("stage 6-1 is the elves' Silverwood: a strip seven times as long as it is wide (308 m by 44), walked from the west end, where you start on a terrace facing east, to the Archmage's tower at the east end; a ravine across it; 60 elves at their posts (32 crossbows, 13 blade dancers, 9 longbows, 6 mages) and the Archmage",
		World.stage_kind(10) == "wood" and W != null and absf((ElfWood.X1 - ElfWood.X0) / (2.0 * ElfWood.WZ) - 7.0) < 1e-6 and Phys.HALF == ElfWood.HALF and absf(pl.pos.x - (ElfWood.X0 + 8.0)) < 0.01 and absf(pl.pos.y - ElfWood.START_Y) < 0.01
		and absf(-sin(pl.yaw) - 1.0) < 1e-6 and Phys.floor_y(67.0, 10.0) == ElfWood.PIT_Y and Phys.floor_y(40.0, 10.0) == 0.0 and gm.goal == 61 and en.list.size() == 61
		and kinds == {"elf_ranger": 32, "elf_blade": 13, "elf_sniper": 9, "elf_mage": 6, "archmage": 1} and gm.boss != null and gm.boss.type == "archmage" and absf(gm.boss.pos.y - ElfWood.T_F3) < 0.01, [kinds, pl.pos])
	final_check("no crate there holds a potion: the only things to break are the five gravity-spore puffballs, and nothing else on the map is a crate",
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
	final_check("every way of the map can be walked with your own size and step: the terrace's stairs, the path, the plank stair and the decks and bridges in the boughs, the gates and the crystal bridge, the stairs into and out of the ravine, the crags, the hill, the plank bridge, the tower's two flights round its outside, its gallery and its top (17 ways)",
		walk_bad.is_empty() and routes.size() == 17, walk_bad)
	var post_bad := []
	for e in en.list:
		if absf(Phys.ground_at(e.pos.x, e.pos.y + 0.3, e.pos.z, e.R) - e.pos.y) > 0.3 or Phys.collide_at(e.pos.x, e.pos.y + 0.05, e.pos.z, e.R, e.H) != null: post_bad.push_back("%s (%.1f, %.1f, %.1f)" % [e.type, e.pos.x, e.pos.y, e.pos.z])
	final_check("every elf stands on something and inside nothing; eight of them up on the decks in the boughs, eight on the tower's stair and gallery, the Archmage on top", post_bad.is_empty() and en.list.filter(func(e): return absf(e.pos.y - ElfWood.TOP) < 0.01 and e.pos.x < 90.0).size() == 8
		and en.list.filter(func(e): return Vector2(e.pos.x - T.x, e.pos.z - T.y).length() < ElfWood.T_DECK + 0.5).size() == 9, [post_bad, en.list.filter(func(e): return Vector2(e.pos.x - T.x, e.pos.z - T.y).length() < ElfWood.T_DECK + 0.5).size()])
	# a deck's floor is planks with gaps: a shot straight down between two planks goes through to the ground, one on a plank stops there
	var dk := Vector2(30.0, -13.0); var pw := 2.0 * ElfWood.DK / 8.0; var gap_z := dk.y - ElfWood.DK + 2.0 * pw
	var through := Phys.raycast_static(Vector3(dk.x + 2.4, 12.0, gap_z), Vector3.DOWN, 20.0); var through_t := Phys.rh_t
	var on_plank := Phys.raycast_static(Vector3(dk.x + 2.4, 12.0, gap_z + pw * 0.5), Vector3.DOWN, 20.0); var plank_t := Phys.rh_t
	final_check("a deck in the boughs is eight planks with gaps between them: a shot straight down through a gap reaches the ground, one on a plank stops at the deck (8 m up); you stand on it all the same",
		W.decks.size() == 8 and through and absf(through_t - 12.0) < 0.01 and on_plank and absf(plank_t - 4.0) < 0.01 and absf(Phys.ground_at(dk.x + 2.4, 8.5, gap_z, Player.R) - ElfWood.TOP) < 0.01, [through, through_t, plank_t])
	final_check("the tower: a core nothing walks through, the gallery (the library) 10 m up three quarters of the way round it, the observatory 20 m up, the great sphere's foot in its middle; the pavilion over the moonwell has a roof",
		Phys.collide_at(T.x, 5.0, T.y, 0.3, 1.7) != null and absf(Phys.ground_at(T.x + 12.0, 12.0, T.y, 0.3) - 10.0) < 0.01 and absf(Phys.ground_at(T.x - 5.0, 22.0, T.y, 0.3) - 20.0) < 0.01
		and Phys.ground_at(T.x + cos(deg_to_rad(-135.0)) * 12.5, 12.0, T.y + sin(deg_to_rad(-135.0)) * 12.5, 0.3) < 9.0 and absf(Phys.ground_at(ElfWood.WELL.x, 9.0, ElfWood.WELL.z, 0.3) - 6.5) < 0.01)
	# ---- what the place does ----
	_wood_alone(en); pl.reset(ElfWood.WIND[0] + 10.0, 0.0, -PI / 2.0); pl.invuln = 0.0
	_wood_tick(gm, en, pl, g, pr, w, cam, 0.2); var wind_on := pl.slow_mul
	pl.pos = Vector3(-60.0, 0.0, 0.0); _wood_tick(gm, en, pl, g, pr, w, cam, 2.0); var wind_after := pl.slow_mul
	_wood_tick(gm, en, pl, g, pr, w, cam, 2.5); var wind_gone := pl.slow_mul
	pl.pos = Vector3(ElfWood.WIND[0] + 10.0, 0.0, ElfWood.WIND[2] + 2.0); _wood_tick(gm, en, pl, g, pr, w, cam, 0.2); var wind_beside := pl.slow_mul
	final_check("the wind path (the first 35 m past the terrace): on its circles you are 30% faster on your feet, and for four seconds after you leave them; not beside it",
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
	final_check("the moonwell: its water mends you 30 a second (the owner's, 1.33.0: twice the 15 it was; never past full: the elf's 500 here, 1.36.0), nowhere else does anything; hold it five seconds and mist rises over the pavilion, in which nobody farther off than 9 m sees you until you fire (two seconds, then hidden again); out of the water the mist thins away",
		absf(well_hp - 460.0) < 1.0 and is_equal_approx(ElfWood.WELL_HEAL, 30.0) and mist_2s == 0.0 and not hid_2s and mist_on == 1.0 and hid_far and not hid_near and not hid_shot and hid_again and full_hp == 500.0 and well_full == full_hp and well_out == 400.0 and not hid_out and mist_off == 0.0,
		[well_hp, mist_2s, mist_on, hid_far, hid_near, hid_shot, hid_again, full_hp, well_full, well_out, mist_off])
	final_check("inside the moonwell's mist the air itself thickens (the owner's, 1.33.0: so you cannot see ahead): the fog drawn to the mist's pale colour, half gone at 2.8 m and all at 5; a step out of its dome and the stage's own air again, though the mist itself still hangs there",
		air_in == 1.0 and is_equal_approx(air_d, ElfWood.MIST_DENSITY) and air_c.is_equal_approx(ElfWood.MIST_FOG) and 1.0 - exp(-pow(ElfWood.MIST_DENSITY * 5.0, 2.0)) > 0.89
		and air_out == 0.0 and mist_out > 0.5 and is_equal_approx(air_d0, float(w.style.density)), [air_in, air_d, air_c, air_out, mist_out, air_d0])
	# the veil ferns
	var fern: Dictionary = W.ferns[2]; var fmat: Material = fern.mat
	pl.pos = Vector3(float(fern.x), float(fern.y), float(fern.z)); _wood_tick(gm, en, pl, g, pr, w, cam, 2.5)
	var fern_in := [W.hides(pl, 20.0), W.hides(pl, 6.0), Gfx.get_tint(fmat).a]
	pl.pos = Vector3(float(fern.x) + float(fern.r) + 1.5, float(fern.y), float(fern.z)); _wood_tick(gm, en, pl, g, pr, w, cam, 2.5)
	var fern_out := [W.hides(pl, 20.0), Gfx.get_tint(fmat).a]
	final_check("a bed of veil ferns is a curtain from outside; stand in it and its fronds part (you see out through them) and nobody farther off than 9 m sees you; step out and it closes again (ten beds)",
		W.ferns.size() == 10 and fern_in[0] and not fern_in[1] and float(fern_in[2]) < 0.3 and not fern_out[0] and float(fern_out[1]) > 0.95, [fern_in, fern_out])
	Gfx.fplus = true; W.fern(-100.0, 19.0, 1.2); Gfx.fplus = false; var cf: Dictionary = W.ferns[W.ferns.size() - 1]   # (as the computer's renderer draws one: with a shader made from its material)
	pl.pos = Vector3(-100.0, 0.0, 19.0); _wood_tick(gm, en, pl, g, pr, w, cam, 1.0); var cf_a := Gfx.get_tint(cf.mat as Material).a
	W.ferns.erase(cf); (cf.n as Node).queue_free()
	final_check("on the computer's renderer, where a see-through thing is drawn with a shader made from its material, a bed of ferns parts all the same (its alpha is set on what it is drawn with)", cf.mat is ShaderMaterial and cf_a < 0.3 and W.ferns.size() == 10, [cf_a])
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
	final_check("the tower's core is solid all the way round, as round as it is drawn: nowhere in it, at its foot, at the gallery's height or under its top, is there room for you, and the observatory's floor has no hole down into it, out to the wall (where until 1.37.1 there were eight shafts a body wide, from the top to the ground)",
		core_room.is_empty() and core_holes.is_empty() and Phys.collide_at(shaft_at.x, 0.01, shaft_at.y, Player.R, Player.HEIGHT) != null and absf(Phys.ground_at(shaft_at.x, ElfWood.T_F3 + 0.05, shaft_at.y, Player.R) - ElfWood.T_F3) < 0.01
		and ElfWood.core_boxes().size() == ElfWood.CORE_N, [core_room.slice(0, 6), core_room.size(), core_holes.slice(0, 6), core_holes.size()])
	var core_feeds: Array = []; var core_feed0: Callable = gm.feed; gm.feed = func(t: String, _k) -> void: core_feeds.push_back(t)
	pl.pos = Vector3(shaft_at.x, 0.0, shaft_at.y); pl.vel = Vector3.ZERO; _wood_tick(gm, en, pl, g, pr, w, cam, 0.1); var core_out := pl.pos
	pl.pos = Vector3(T.x + 5.0, ElfWood.T_F3, T.y); _wood_tick(gm, en, pl, g, pr, w, cam, 0.1); var core_top := pl.pos
	gm.feed = core_feed0
	final_check("should anything put you inside the tower's core all the same, you are at once out in the court by the foot of its stair, on the ground and inside nothing, and told so; on its top (the observatory) you stay where you are",
		core_out.distance_to(ElfWood.OUT_OF_CORE) < 0.3 and Phys.collide_at(core_out.x, core_out.y + 0.01, core_out.z, Player.R, Player.HEIGHT) == null and absf(Phys.ground_at(core_out.x, 1.0, core_out.z, Player.R)) < 0.01
		and Vector2(core_out.x - ElfWood.AMP.x, core_out.z - ElfWood.AMP.z).length() > ElfWood.AMP_R and core_feeds.has("탑 속에 갇혀 탑 아래 뜰로 나왔습니다")
		and core_top.distance_to(Vector3(T.x + 5.0, ElfWood.T_F3, T.y)) < 0.3, [core_out, core_top, core_feeds])
	# the portals
	var po0: Dictionary = W.portals[0]; var po1: Dictionary = W.portals[1]
	pl.pos = po0.a; pl.vel = Vector3.ZERO; W.port_cd = 0.0; _wood_tick(gm, en, pl, g, pr, w, cam, 0.1); var port_a := pl.pos
	pl.pos = po1.a; _wood_tick(gm, en, pl, g, pr, w, cam, 0.1); var port_wait := pl.pos.distance_to(po1.a) < 0.5
	_wood_tick(gm, en, pl, g, pr, w, cam, 1.6); var port_b := pl.pos
	W.port_cd = 0.0; pl.pos = po0.b; _wood_tick(gm, en, pl, g, pr, w, cam, 0.3); var port_one_way := pl.pos.distance_to(po0.b) < 0.5
	final_check("the portals: the circle by the stream down in the ravine puts you on the deck in the boughs over it, the one on the court's bastion in the tower's library; a second and a half before the next takes you; they go one way",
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
	final_check("a gravity-spore puffball: one hit bursts it (nothing drops), and for four seconds the air over it carries you up past the bridges in the boughs (8 m); then nothing; nine seconds after bursting it has grown back",
		absf(float(puff_now[0]) - 4.0) < 1e-6 and puff_now[1] and int(puff_now[2]) == n_crates - 1 and int(puff_now[3]) == 0 and puff_top > ElfWood.TOP + 0.5 and puff_top < ElfWood.TOP + 5.0 and puff_spent and puff_no_lift and puff_back, [puff_now, puff_top, puff_back])
	# an obelisk
	var ob: Dictionary = W.obelisks[3]; var omat: StandardMaterial3D = ob.mat
	pl.pos = Vector3(float(ob.x) - 20.0, 0.0, float(ob.z)); Snd.keep_log = true; Snd.played.clear(); _wood_tick(gm, en, pl, g, pr, w, cam, 0.5); var ob_calm := [bool(ob.hot), omat.albedo_color.b > omat.albedo_color.r, Snd.played.has("elf_chime")]
	var ob_elf := _wood_elf(en, "elf_blade", float(ob.x) + 5.0, 0.0, float(ob.z) + 1.0); _wood_tick(gm, en, pl, g, pr, w, cam, 0.5)
	var ob_hot := [bool(ob.hot), omat.albedo_color.r > omat.albedo_color.b * 2.0, Snd.played.has("elf_chime")]
	en.vanish(ob_elf); _wood_tick(gm, en, pl, g, pr, w, cam, 0.5); var ob_after := [bool(ob.hot), omat.albedo_color.b > omat.albedo_color.r]; Snd.keep_log = false
	final_check("a rune obelisk (2 m tall, eight of them at the corners): its runes are blue; an elf within 8 m of it and they blink red and it rings; the elf gone, blue again",
		W.obelisks.size() == 8 and ob_calm == [false, true, false] and ob_hot == [true, true, true] and ob_after == [false, true], [ob_calm, ob_hot, ob_after])
	# the lanterns
	var la: Dictionary = W.lanterns[4]; var lb: Dictionary = W.lanterns[9]; la.sway = 0.05; lb.sway = 0.05; var lat: Vector3 = la.at
	W.shot_by(lat + Vector3(-10.0, 0.4, 0.3), Vector3(1, 0, 0), 30.0); var lan_shot := [float(la.sway), float(lb.sway)]
	la.sway = 0.05; pl.reset(lat.x, lat.z, -PI / 2.0); pl.pos.y = 0.0; g.reset(["pistol"]); g.cur = "pistol"; g.cooldown = 0.0; pl.yaw = 0.0; pl.pitch = 0.0; pl.pos = Vector3(lat.x, lat.y - Player.EYE - 0.3, lat.z + 8.0); pl.update(0.0, cam, 0.0)
	g.fire(Vector3(0, 0, -1)); var lan_gun := float(la.sway)
	la.sway = 0.05; pl.pos = Vector3(lat.x, lat.y - 1.2, lat.z + 1.0); pl.vel = Vector3(7.0, 0, 0); W.update(1.0 / 30.0, pl); var lan_run := float(la.sway) > 0.05
	final_check("the lanterns on their threads (18): a shot that passes within a metre of one sets it swinging (a missed shot from your gun does), and so does running close by; one farther off hangs still",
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
	final_check("the amplifying circle at the foot of the tower's stair: whatever flies through it goes half as fast again and bursts wider (an elf's bolt, a mage's ball, your alchemist's bomb), once each; what flies past beside it is left as it was",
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
	final_check("6-1's swap mode has no alchemist's bomb of the gun solo (6-B's alone now: nothing to throw, no chip for it); G throws your people's alchemy bomb, the one picked on the briefing, and the next is back in the pouch 16 seconds on",
		bm_none == [false, false, 0, false] and bm_was == [[Realm.picked_bomb()], 1] and bm_flying.size() == 1 and str(bm_flying[0].bomb) == Realm.picked_bomb() and int(bm_left[0]) == 0
		and absf(float(bm_left[1]) - Races.BOMB_CD) < 0.1 and Races.BOMB_CD == 16.0, [bm_none, bm_was, bm_flying.size(), bm_left])
	# a flask thrown onto the pavilion's roof does nothing to who stands under it
	_wood_alone(en); pr.clear(); var roof_elf := _wood_elf(en, "elf_ranger", ElfWood.WELL.x + 4.5, 0.5, ElfWood.WELL.z); roof_elf.T = roof_elf.T.duplicate(); roof_elf.T.sight = 0.0
	pl.reset(-60.0, 0.0, 0.0); pr.flask(Vector3(ElfWood.WELL.x + 4.5, 14.0, ElfWood.WELL.z), Vector3(0, -2.0, 0), Game.FLASK); _wood_tick(gm, en, pl, g, pr, w, cam, 2.0)
	var roof_safe := roof_elf.hp == roof_elf.max_hp and pr.list.is_empty()
	pr.flask(Vector3(ElfWood.WELL.x + 0.5, 2.6, ElfWood.WELL.z), Vector3(8.0, 0.0, 0), Game.FLASK); _wood_tick(gm, en, pl, g, pr, w, cam, 1.0)
	final_check("the pavilion's roof stops what is lobbed at it: a bomb that bursts on the roof leaves whoever stands under it unhurt; one thrown in between the columns does not", roof_safe and roof_elf.hp < roof_elf.max_hp, [roof_safe, roof_elf.hp])
	# the racks
	_wood_alone(en); pr.clear(); var rk: Dictionary = W.racks[0]; rk.t = 0.0; gm.flask_cd = 0.0
	pl.reset(float(rk.x) - 10.0, float(rk.z), 0.0); sw_me.bombs = 0; sw_me.bomb_t = 11.0; _wood_tick(gm, en, pl, g, pr, w, cam, 1.0); var rk_far := sw_me.bomb_t
	pl.pos = Vector3(float(rk.x) - 1.2, float(rk.y), float(rk.z) + 1.0); _wood_tick(gm, en, pl, g, pr, w, cam, 0.1); var rk_by := sw_me.bomb_t
	_wood_tick(gm, en, pl, g, pr, w, cam, 2.0); var rk_stay := sw_me.bomb_t
	_wood_tick(gm, en, pl, g, pr, w, cam, 3.1); var rk_again := sw_me.bomb_t
	sw_me.bombs = sw_me.bomb_kinds.size(); sw_me.bomb_t = 0.0; rk.t = 0.0; _wood_tick(gm, en, pl, g, pr, w, cam, 0.2); var rk_ready := float(rk.t) == 0.0
	final_check("a rack of white jade (five of them, by the decks and the gates and in the library): pass within reach while your bomb is not back in the pouch and it is two seconds sooner; the same rack does it again after five seconds; with the bomb in the pouch it does nothing",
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
	final_check("the elves: a crossbow (130), a blade dancer (150), a longbow (110), a mage (170) and the Archmage (6,500), each with a head to hit, a far-off shape and a name; the Archmage is the stage's boss and pays twenty times his kind, doubled (80,000)",
		built_bad.is_empty() and KD.size() == 5 and int(KD.elf_ranger.hp) == 130 and int(KD.elf_blade.hp) == 150 and int(KD.elf_sniper.hp) == 110 and int(KD.elf_mage.hp) == 170 and int(KD.archmage.hp) == 6500
		and Game.BOSS[10].type == "archmage" and int(Game.BOSS[10].hp) == int(KD.archmage.hp) and Game.boss_pay(Game.BOSS[10]) == 80000, built_bad)
	# the crossbow: three bolts at a time when it sees you
	_wood_alone(en); pl.reset(-68.0, 0.0, -PI / 2.0); pl.invuln = 0.0; Store.save.money = 0
	var rg := _wood_elf(en, "elf_ranger", -60.0, 0.0, 0.0); rg.k.cd = 0.5; _wood_tick(gm, en, pl, g, pr, w, cam, 1.6)
	var rg_sent := int(fk.sent.get("bolt", 0)); var rg_dealt := float(fk.dealt.get("bolt", 0.0)); var rg_alert := rg.alert
	en.damage(rg, 500.0, rg.pos, Vector3(1, 0, 0), false); var rg_pay := int(Store.save.money)
	final_check("a crossbow at its post: you in its sight and it looses three bolts, one after another (11 each: they hit you standing in the open 8 m off); it pays 1,200 doubled",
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
	final_check("a silverwood's mirror bark: a crossbow that cannot see you sends a bolt off a trunk and round the corner, the way in and the way out shown first (two lines of light), the angle out the angle in; it costs you 22",
		gl_law and absf(gl_q.z - 9.54) < 0.01 and tr_lines == 2 and int(fk.sent.get("trick", 0)) == 1 and int(fk.sent.get("bolt", 0)) == 0 and tr_hp == Player.MAX_HP and float(fk.dealt.get("trick", 0.0)) == 22.0 and fk.lines.is_empty(), [gl, tr_lines, fk.sent, fk.dealt])
	# the blade dancer
	_wood_alone(en); fk.clear(); pl.reset(-66.0, -2.0, -PI / 2.0); pl.invuln = 0.0
	var bl := _wood_elf(en, "elf_blade", -46.0, 0.0, -2.0, false); var bl_at := bl.pos
	_wood_tick(gm, en, pl, g, pr, w, cam, 1.0); en.noise(pl.pos, 42.0); _wood_tick(gm, en, pl, g, pr, w, cam, 2.0)
	var bl_waits := [bool(bl.k.wait), bl.pos.distance_to(bl_at) < 0.05, bl.alert, bl.g.scale.y < 0.85]
	pl.pos = Vector3(-56.0, 0.0, -2.0); var bl_t := 0.0
	while bl_t < 6.0 and float(fk.dealt.get("cut", 0.0)) == 0.0: _wood_tick(gm, en, pl, g, pr, w, cam, 1.0 / 30.0); bl_t += 1.0 / 30.0; pl.pos = Vector3(-56.0, 0.0, -2.0)
	final_check("a blade dancer lies in wait, crouched: gunfire far off does not bring it out; you do, 10 m off in its sight, and then it comes in dashes and cuts for 40",
		bl_waits == [true, true, true, true] and not bool(bl.k.wait) and float(fk.dealt.get("cut", 0.0)) == 40.0 and bl_t < 5.0, [bl_waits, bl_t, fk.dealt])
	_wood_alone(en); fk.clear()
	var lp := _wood_elf(en, "elf_blade", -94.0, 0.0, -16.5, false); lp.k.wait = false; en.alarm(lp); lp.k.leap = 9.0; pl.pos = Vector3(-94.0, 0.0, -9.0); var lp_t := 0.0; var lp_top := 0.0
	while lp_t < 5.0 and lp.pos.z < -12.2: _wood_tick(gm, en, pl, g, pr, w, cam, 1.0 / 30.0); lp_t += 1.0 / 30.0; lp_top = maxf(lp_top, lp.pos.y); pl.pos = Vector3(-94.0, 0.0, -9.0)
	en.vanish(lp); var ws := _wood_elf(en, "elf_blade", 22.0, 0.0, -8.0, false); ws.k.wait = false; en.alarm(ws); ws.k.leap = 0.0
	var ws_at := Vector3(30.0 - 2.4, ElfWood.TOP, -13.0 + 2.4); pl.pos = ws_at; var ws_t := 0.0; var ws_on := false
	while ws_t < 8.0 and not ws_on: _wood_tick(gm, en, pl, g, pr, w, cam, 1.0 / 30.0); ws_t += 1.0 / 30.0; pl.pos = ws_at; ws_on = absf(ws.pos.y - ElfWood.TOP) < 0.05 and ws.vy == 0.0
	final_check("...over what stands in its way (a root a metre and a half high) and, on the wind step, up to where you stand in the boughs 8 m above it",
		lp_t < 3.0 and lp_top > 1.5 and ws_on and ws_t < 6.0, [lp_t, lp_top, ws_on, ws_t])
	# the longbow
	_wood_alone(en); fk.clear(); pl.reset(-30.0, 10.0, -PI / 2.0); pl.invuln = 0.0
	var sn := _wood_elf(en, "elf_sniper", 0.0, 0.0, 10.0); sn.k.cd = 0.0; _wood_tick(gm, en, pl, g, pr, w, cam, 1.0)
	var sn_aim := [sn.laser != null and sn.laser.visible, int(fk.sent.get("arrow", 0)), float(sn.k.aim) > 0.5]
	_wood_tick(gm, en, pl, g, pr, w, cam, 1.3); var sn_shot := [int(fk.sent.get("arrow", 0)), float(fk.dealt.get("arrow", 0.0)), sn.laser != null and not sn.laser.visible]
	_wood_tick(gm, en, pl, g, pr, w, cam, 3.6); var sn_draws := sn.laser.visible; en.damage(sn, 500.0, sn.pos, Vector3(1, 0, 0), false)
	final_check("a longbow up in the boughs: a line of light lies on you while it draws (1.7 s), then one arrow for 70; the line is gone with the arrow, back as it draws again, and gone with the elf",
		sn_aim == [true, 0, true] and sn_shot == [1, 70.0, true] and sn_draws and sn.laser == null and Folk.ARROW.draw == 1.7, [sn_aim, sn_shot, sn_draws])
	# the mage
	_wood_alone(en); fk.clear(); pl.reset(-58.0, -4.0, -PI / 2.0); pl.invuln = 0.0
	var mg := _wood_elf(en, "elf_mage", -40.0, 0.0, -4.0, false); mg.k.cd = 0.3; mg.k.blink = 0.0; _wood_tick(gm, en, pl, g, pr, w, cam, 0.5)
	var mg_orb: bool = fk.shots.size() == 1 and fk.shots[0].kind == "orb"; var mg_v0: Vector3 = (fk.shots[0].vel as Vector3) if mg_orb else Vector3.ZERO
	pl.pos = Vector3(-52.0, 0.0, 6.0); _wood_tick(gm, en, pl, g, pr, w, cam, 0.4)
	var mg_v1: Vector3 = (fk.shots[0].vel as Vector3) if not fk.shots.is_empty() else Vector3.ZERO; var mg_turn := mg_v0.normalized().angle_to(mg_v1.normalized())
	_wood_tick(gm, en, pl, g, pr, w, cam, 2.5); var mg_dealt := float(fk.dealt.get("orb", 0.0))
	var mg_was := mg.pos; pl.pos = Vector3(mg.pos.x - 5.0, 0.0, mg.pos.z); mg.k.blink = 0.0; _wood_tick(gm, en, pl, g, pr, w, cam, 0.2)
	final_check("a mage: a slow ball of light that turns after you (no faster than 1.4 rad a second) and bursts (55, less at its edge); come within 8 m and it steps away through the air, 8 m and more from you",
		mg_orb and absf(mg_v0.length() - Folk.ORB.speed) < 0.01 and mg_turn > 0.3 and mg_turn <= 1.4 * 0.4 + 0.01 and mg_dealt > 16.0 and mg_dealt <= 55.0 and mg.pos.distance_to(mg_was) > 2.0 and Vector2(mg.pos.x - pl.pos.x, mg.pos.z - pl.pos.z).length() >= 8.0,
		[mg_orb, mg_turn, mg_dealt, mg.pos.distance_to(mg_was)])
	# hidden from them: in a bed of ferns, far off
	_wood_alone(en); fk.clear(); var hf: Dictionary = W.ferns[2]; pl.reset(float(hf.x), float(hf.z), 0.0); pl.invuln = 0.0
	var hr := _wood_elf(en, "elf_ranger", float(hf.x) + 18.0, 0.0, float(hf.z)); hr.k.cd = 0.2; _wood_tick(gm, en, pl, g, pr, w, cam, 3.0); var hid_sent := int(fk.sent.get("bolt", 0)); var hid_alert := hr.alert
	g.shots += 1; hr.k.cd = 0.2; _wood_tick(gm, en, pl, g, pr, w, cam, 1.0)
	final_check("in the ferns you are not seen: a crossbow 18 m off, a clear line between you, does not notice you; fire, and it does and shoots", hid_sent == 0 and not hid_alert and hr.alert and int(fk.sent.get("bolt", 0)) == 3, [hid_sent, hid_alert, fk.sent])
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
	final_check("the Archmage on the observatory: he steps from place to place round the great sphere and never comes to blows; fans of five bolts and runes on the floor; at two thirds of his health two blade dancers called to the top (they pay and count for nothing), at one third his last part",
		n61 == 61 and am_p1 == [1, true, true, true, true, false, 1] and am_p2 == [2, 2, true] and am_free and am_p3 == 3 and am.alive, [am_p1, am_p2, am_free, am_p3, fk.sent])
	# a rune: it bursts where you stood when it was drawn
	fk.clear(); am.k.act = 99.0; am.k.port = 99.0; am.k.burst = 0; pl.pos = top_at; _wood_hp(gm, pl, Player.MAX_HP)
	fk._rune(pl.pos, 3.0, 1.4, 90.0); var rune_n := fk.runes.size(); _wood_tick(gm, en, pl, g, pr, w, cam, 1.5); var rune_hit := float(fk.dealt.get("rune", 0.0)); var rune_gone := fk.runes.is_empty()
	fk._rune(pl.pos, 3.0, 1.4, 90.0); _wood_tick(gm, en, pl, g, pr, w, cam, 0.5); pl.pos = top_at + Vector3(-1.0, 0, -4.0); var rune_out := pl.pos; _wood_tick(gm, en, pl, g, pr, w, cam, 1.0)
	final_check("a rune drawn under you bursts a second and a half later for 90: stand there and it has you, step off its circle (3 m) and it does not", rune_n == 1 and rune_hit == 90.0 and rune_gone and float(fk.dealt.get("rune", 0.0)) == 90.0 and fk.runes.is_empty(), [rune_hit, fk.dealt])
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
	final_check("the great sphere's beam sweeps round the observatory half a metre over its floor: it burns you as it passes (60 a touch), not if you are in the air over it, not where it is not; it runs six and a half seconds",
		beam_hit >= 60.0 and beam_hit <= 180.0 and beam_jump == 0.0 and beam_away == 0.0 and not fk.beam_on and Folk.BEAM["for"] == 6.5 and Folk.BEAM.dmg == 60.0, [beam_hit, beam_jump, beam_away])
	# his fall: the chest, the sphere stopped, the stage won with the chest
	fk.clear(); pl.pos = top_at + Vector3(0, 0, 3.0); _wood_hp(gm, pl, Player.MAX_HP); var am_at := am.pos; Store.save.money = 0; var owned0: int = (Store.save.owned as Array).size()
	en.damage(am, 99999.0, am.pos, Vector3(1, 0, 0), true)
	var fall := [gm.boss == null, lt.pending() != null, W.spin == 0.0, int(Store.save.money), gm.ended, fk.beam_on]
	pl.pos = Vector3(am_at.x + 0.8, ElfWood.T_F3, am_at.z); _wood_tick(gm, en, pl, g, pr, w, cam, 0.3, lt); var am_card: bool = not gm.ended and gm.party_t > 0.0
	_wood_tick(gm, en, pl, g, pr, w, cam, Game.PARTY, lt)
	final_check("the Archmage down: 80,000 (a hit to the head half as much again), the great sphere runs down and stops, his chest stands where he fell on top of the tower, and the stage is won when you open it (6-1 cleared, a gun for good: its card shown first)",
		fall == [true, true, true, 120000, false, false] and am_card and gm.ended and gm.result == "clear" and (Store.save.cleared as Array).has(10) and (Store.save.owned as Array).size() == owned0 + 1 and Store.save.best.has("t10"), [fall, gm.ended, gm.result, Store.save.cleared])
	# ---- its screens ----
	final_check("the stage board: 6-1 stands at the end of the top row after stage 5 and can be played, and 6-2 (the plain of the four banners) under it; 6-3 (the orcs) under 6-2 is named on it and waits to be made; the demons' 6-A is two rows under 6-2 and a column to its left (under 5-3 since 1.89.0; a row under it, under 5-2, in 1.88.0), and 6-B on 6-A's row to its left; no kit is recommended for 6-1 (stage 6 wants none of your guns or items, 1.30.0: you fight as the four peoples)",
		[10, 11, 12, 13, 16].all(func(s6): return Ui.NODE_AT.has(s6) and Ui.NOTE.has(s6)) and Ui.NODE_AT[10][1] == Ui.NODE_AT[9][1] and Ui.NODE_AT[10][0] > Ui.NODE_AT[9][0] and Ui.NODE_AT[11][0] == Ui.NODE_AT[10][0] and Ui.NODE_AT[11][1] > Ui.NODE_AT[10][1] and Ui.BUILT.has(10) and Ui.BUILT.has(11) and not Ui.BUILT.has(12)
		and Ui.NODE_AT[13][1] == Ui.NODE_AT[11][1] + 2 and Ui.NODE_AT[13][0] == Ui.NODE_AT[11][0] - 1 and Ui.NODE_AT[16][1] == Ui.NODE_AT[13][1] and Ui.NODE_AT[16][0] == Ui.NODE_AT[13][0] - 1
		and [[9, 10], [10, 11], [11, 12], [11, 13], [13, 16]].all(func(t6): return Ui.TRACKS.has(t6)) and Meta.spec(10) == {"all": [], "any": []} and [11, 13, 16].all(func(s6): return Meta.spec(s6) == {"all": [], "any": []}) and Game.STAGES[10].name == "은빛 경계림")
	gm.begin(10); W = w.wood
	var tm6 := TacMap.new(); tm6.game = gm; tm6.cam = cam; tm6.f_mono = SystemFont.new(); tm6.f_bold = SystemFont.new(); tm6.setup(10)
	var rc6 := MapRec.new(); tm6.draw(rc6, Vector2(600, 600)); var k6 := 600.0 / (TacMap.STRIP_W + 2.0 * TacMap.PAD)
	var west := TacMap.strip_at(Vector2.ZERO, k6, -100.0, 5.0); var west2 := TacMap.strip_at(Vector2.ZERO, k6, -20.0, 5.0); var east := TacMap.strip_at(Vector2.ZERO, k6, 100.0, 5.0); var edge_w := TacMap.strip_at(Vector2.ZERO, k6, ElfWood.X0, 0.0); var edge_e := TacMap.strip_at(Vector2.ZERO, k6, ElfWood.X1, 0.0)
	var leg6: Array = tm6.legend(true).map(func(it): return str(it[1]))
	final_check("its map: the strip folded once on the square, the west half the upper band and the east half the lower one, both the picture's full width; the four parts of the way named, the moonwell and the boss marked, a mark for each of the 61; the legend names the four kinds of elf, the boss, the moonwell, the portals, the puffballs and the planks in the boughs",
		west.y < east.y and absf(west.y - west2.y) < 1e-6 and absf(west2.x - west.x - 80.0 * k6) < 1e-3 and absf(east.x - west.x - (100.0 - (-100.0 - ElfWood.X0)) * k6) < 1e-3 and edge_w.x >= 0.0 and edge_e.x <= 600.0 and east.y + (ElfWood.WZ - 5.0) * k6 < 600.0
		and rc6.dots() == 61 and ["은빛 경계림", "달샘 회랑", "공명 수정 협곡", "대마법사의 탑", "달샘", "보스", "시작하는 곳", "N ↑", "20m"].all(func(t6): return rc6.texts.has(t6))
		and ["석궁병", "바람검사", "저격수 · 나무 위", "비전술사", "보스 · 대마법사", "달샘 · 체력 회복", "포탈 · 점선 끝으로 이동", "포자 버섯 · 쏘면 상승 기류", "나무 위 발판과 다리"].all(func(t6): return leg6.has(t6)) and not leg6.has("나무 상자"), [west, east, rc6.dots(), leg6])
	var snd_bad := []; var snd_used := {}; var snd_re := RegEx.new(); snd_re.compile("\"(elf_[a-z]+)\"")
	for path: String in ["res://scripts/folk.gd", "res://scripts/elfwood.gd", "res://scripts/game.gd", "res://scripts/proj.gd"]:
		for m9: RegExMatch in snd_re.search_all(FileAccess.get_file_as_string(path)):
			if Folk.KINDS.has(m9.get_string(1)): continue
			snd_used[m9.get_string(1)] = true
			if not ResourceLoader.exists("res://sounds/%s.wav" % m9.get_string(1)): snd_bad.push_back(m9.get_string(1))
	final_check("every sound the Silverwood and its elves play is there (made by tools/make_sounds.py): bolts, arrows, the mage's ball and its burst, blades, the wind step, runes, the beam, chimes, the puffball, the portal, the bomb", snd_bad.is_empty() and snd_used.size() >= 13, [snd_bad, snd_used.size()])
	fk.clear(); pr.clear(); Store.save = save0; randomize()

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
	final_check("stage 6-B is the obsidian altar of the abyss: a round caldera of lava in three rings one above another (the gallery 14 m up, the sanctum and the middle ring 7 m, the trench's stones 1.2 m), the lava under it all; you start in the west soul foundry facing east; 37 demons at their posts (8 imps, 11 guards, 6 adepts, 10 snipers, 2 wardens) and the inquisitor on the north gallery; no crates",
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
	final_check("every way of the caldera can be walked with your own size and step: through the west foundry and over the west bridge to the sanctum, the other three bridges out to their arcs, each of the four spires' causeways and its stair two turns round its column to the lookout (22 m), and off it at the gallery's door (14 m) along the gallery, the two stairs down into the trench (14 ways)",
		walk_bad.is_empty() and routes.size() == 14, walk_bad)
	var post_bad := []
	for e in en.list:
		if e.fly:
			if e.pos.y < A.lava_y + 1.0: post_bad.push_back("%s low" % e.type)
		elif absf(Phys.ground_at(e.pos.x, e.pos.y + 0.3, e.pos.z, e.R) - e.pos.y) > 0.3 or Phys.collide_at(e.pos.x, e.pos.y + 0.05, e.pos.z, e.R, e.H) != null: post_bad.push_back("%s (%.1f, %.1f, %.1f)" % [e.type, e.pos.x, e.pos.y, e.pos.z])
	var on_gal := en.list.filter(func(e): return e.type == "dm_sniper" and absf(e.pos.y - Caldera.GAL_Y) < 0.1).size(); var on_look := en.list.filter(func(e): return e.type == "dm_sniper" and absf(e.pos.y - Caldera.LOOK_Y) < 0.1).size()
	final_check("every demon stands on something and inside nothing, the imps in the air over it; six snipers along the gallery and one on each spire's lookout", post_bad.is_empty() and on_gal == 6 and on_look == 4, [post_bad, on_gal, on_look])
	final_check("the sanctum hangs from four great chains up to the dead lord's spine across the sky; four horned pillars, four scrying slabs of black glass and eight braziers on it; the cooling circle in its middle; four bridges 3.5 m wide out to the ring, nothing under them but the lava",
		A.slabs.size() == 4 and A.braziers.size() == 8 and Phys.collide_at(Caldera.at_deg(45.0, 9.6, 0.0).x, 7.5, Caldera.at_deg(45.0, 9.6, 0.0).z, 0.2, 1.0) != null
		and absf(Phys.ground_at(20.0, 8.0, 1.6, 0.1) - Caldera.MID_Y) < 0.01 and Phys.ground_at(20.0, 8.0, 2.3, 0.1) < 1.0 and Phys.ground_at(20.0, 6.5, 0.0, 0.1) < 1.0)
	# ---- what the place does ----
	var all_off := func() -> void:
		for e in en.list.duplicate(): en.vanish(e)
		fk.dealt.clear(); fk.sent.clear(); fk.clear(); gm.burn_t = 0.0
	all_off.call(); pl.reset(-4.5, 25.6, 0.0); pl.pos.y = Caldera.PIT_Y; pl.invuln = 0.0; pl.hp = Player.MAX_HP
	A._scald = 0.0; _altar_tick(gm, en, pl, g, pr, w, cam, 1.0 / 30.0); var lava_got := [Player.MAX_HP - pl.hp, pl.vel.y > 5.0, gm.burn_t > 0.0]
	final_check("the lava: whoever is in it is scalded (90 a touch, set alight) and thrown up out of it, toward the stones", absf(float(lava_got[0]) - Caldera.LAVA.hit) < 1.0 and lava_got[1] and lava_got[2], lava_got)
	var gate: Vector3 = Caldera.GATES.n
	pl.reset(gate.x, gate.z, 0.0); pl.pos.y = gate.y; pl.hp = 500.0; A._gate_cd = 0.0; gm.burn_t = 0.0; _altar_tick(gm, en, pl, g, pr, w, cam, 0.1); var gate_got := [pl.pos.distance_to(Caldera.GATE_TO.n) < 0.5, pl.hp]
	pl.reset(gate.x, gate.z, 0.0); pl.pos.y = gate.y; pl.hp = 30.0; A._gate_cd = 0.0; _altar_tick(gm, en, pl, g, pr, w, cam, 0.1); var gate_poor := pl.pos.distance_to(gate) < 0.5
	final_check("a blood-pact gate in the trench: step into it and give 35 of your health, and you stand on the gallery above it (14 m up); with 35 or less to give it does not open",
		gate_got[0] and absf(float(gate_got[1]) - 465.0) < 0.01 and gate_poor and pl.hp == 30.0, [gate_got, gate_poor])
	var ch: Dictionary = A.chains[0]; var ch_at: Vector3 = ch.at
	pl.reset(ch_at.x, ch_at.z, 0.0); pl.pos.y = Caldera.LOW_Y; pl.hp = Player.MAX_HP; g.reset(["pistol"]); g.cur = "pistol"; g.cooldown = 0.0; var mag0: int = int(g.st().mag)
	pl.in_up = true; _altar_tick(gm, en, pl, g, pr, w, cam, 0.5); var climbing := A.climbing(); g.fire(Vector3(1, 0, 0)); var fired := int(g.st().mag) != mag0
	_altar_tick(gm, en, pl, g, pr, w, cam, 1.4); pl.in_up = false; _altar_tick(gm, en, pl, g, pr, w, cam, 0.3)
	final_check("a soul chain: hold jump by it and you climb it out of the trench on to the ring (7 m); while you climb nothing in your hands fires", climbing and not fired and absf(pl.pos.y - Caldera.MID_Y) < 0.2 and Vector2(pl.pos.x, pl.pos.z).length() > Caldera.RING_R0, [climbing, fired, pl.pos])
	g.reset(["lmg"]); g.cur = "lmg"; var ls: Dictionary = g.wstate.lmg
	pl.reset(0.5, 0.5, 0.0); pl.pos.y = Caldera.MID_Y; ls.heat = 0.8; ls.cool_t = 0.0; ls.hot = false; _altar_tick(gm, en, pl, g, pr, w, cam, 1.0); var cool_on: float = 0.8 - float(ls.heat)
	pl.reset(0.0, 8.0, 0.0); pl.pos.y = Caldera.MID_Y; ls.heat = 0.8; ls.cool_t = 0.0; _altar_tick(gm, en, pl, g, pr, w, cam, 1.0); var cool_off: float = 0.8 - float(ls.heat)
	var cool_k := Guns.HEAT_COOL / Guns.HEAT_MAX   # (1.34.0, the owner's rule: 40°C a second, where the browser game's cooled a fifth of the box's heat)
	final_check("the cooling circle in the sanctum's middle: on it the machine gun's heat goes half as fast again (60°C a second for 40)", absf(cool_off - cool_k) < 0.02 and absf(cool_on - cool_k * 1.5) < 0.02, [cool_on, cool_off])
	# a shot through a hellfire ring: a fifth harder, and its target burns
	var amp: Dictionary = A.amps[1]; var ac: Vector3 = amp.at; var an: Vector3 = amp.n
	var eye := ac - an * 1.6 - Vector3(0, 0.25, 0); var dir := (ac - eye).normalized()
	var imp1 := _altar_demon(en, "dm_imp", eye + dir * 14.0); imp1.T = imp1.T.duplicate(); imp1.T.sight = 0.0
	pl.reset(eye.x, eye.z, 0.0); pl.pos.y = eye.y - Player.EYE; pl.update(0.0, cam, 0.0); g.reset(["pistol"]); g.cur = "pistol"; g.cooldown = 0.0
	var hp0 := imp1.hp; g.fire((en.part_centre(imp1, imp1.parts[1]) - cam.global_position).normalized()); var amp_hit: float = hp0 - imp1.hp; var amp_burn: bool = imp1.burn_t > 0.0
	var ray_through := A.amp_ray(eye, dir, 30.0); var ray_by := A.amp_ray(eye + Vector3(0, 2.0, 0), dir, 30.0)
	final_check("a hellfire brazier's ring on the gallery's edge (four): a shot fired through it hits a fifth harder (a pistol's 34: 40.8) and sets what it hits alight; one that passes beside it does neither",
		A.amps.size() == 4 and absf(ray_through - 1.2) < 1e-6 and ray_by == 1.0 and absf(amp_hit - 40.8) < 0.6 and amp_burn, [amp_hit, amp_burn, ray_through, ray_by])
	all_off.call()
	var br: Dictionary = A.braziers[0]; var bat: Vector3 = br.at
	A.shot_by(bat + Vector3(-10.0, 0.9, 0.0), Vector3(1, 0, 0), 30.0); var br_down := [bool(br.down), A.fires.size(), Phys.colliders.has(br.box)]
	pl.reset(bat.x + 1.0, bat.z, 0.0); pl.pos.y = bat.y; pl.hp = Player.MAX_HP; pl.invuln = 0.0; gm.burn_t = 0.0; _altar_tick(gm, en, pl, g, pr, w, cam, 1.0); var br_burn := [Player.MAX_HP - pl.hp, gm.burn_t > 0.0]
	pl.pos = Vector3(-39, 7, 0); gm.burn_t = 0.0; _altar_tick(gm, en, pl, g, pr, w, cam, 20.5); var br_back := [bool(br.down), A.fires.size(), Phys.collide_at(bat.x, bat.y + 0.3, bat.z, 0.2, 0.5) != null]
	final_check("an unstable brimstone brazier: shot, it goes over and its fire spills 4 m round it for five seconds (it burns you there, and sets you alight); twenty seconds on it stands again",
		br_down == [true, 1, false] and float(br_burn[0]) > 10.0 and br_burn[1] and br_back == [false, 0, true], [br_down, br_burn, br_back])
	var cap: Dictionary = A.caps[A.caps.size() - 1]; var cat: Vector3 = cap.at
	A.burst(cap); pl.reset(cat.x, cat.z, 0.0); pl.pos.y = cat.y; var cap_got := [A.hides(pl, 20.0), A.hides(pl, 3.0), (cap.node as Node3D).visible]
	_altar_tick(gm, en, pl, g, pr, w, cam, 4.2); var cap_after := A.hides(pl, 20.0); pl.pos = cat + Vector3(6.0, 0, 0); _altar_tick(gm, en, pl, g, pr, w, cam, 14.0); var cap_back := (cap.node as Node3D).visible
	final_check("an ash-spore cap: burst (shot, trodden on, a blast), it fills 5 m round with ash for four seconds, in which no demon farther off than 4 m sees you; it grows back", cap_got == [true, false, false] and not cap_after and cap_back, [cap_got, cap_after, cap_back])
	var bri: Dictionary = A.briars[0]; var ba: Vector3 = bri.a; var bb: Vector3 = bri.b
	pl.reset((ba.x + bb.x) * 0.5, ba.z - signf(ba.z) * 0.6, 0.0); pl.pos.y = Caldera.MID_Y; pl.hp = Player.MAX_HP; pl.invuln = 0.0; A._vine_t = 0.0
	_altar_tick(gm, en, pl, g, pr, w, cam, 1.0); var bri_got := [pl.slow_mul, Player.MAX_HP - pl.hp]
	var fed := _altar_demon(en, "dm_guard", Vector3((ba.x + bb.x) * 0.5, Caldera.MID_Y, ba.z - signf(ba.z) * 1.5)); fed.T = fed.T.duplicate(); fed.T.sight = 0.0; fed.hp = 100.0
	pl.reset(-39, 0, 0); pl.pos.y = Caldera.MID_Y; _altar_tick(gm, en, pl, g, pr, w, cam, 2.0); var fed_hp := fed.hp
	final_check("sanguine briars on the foundries' walls: brush them and you are slowed (85%) and cut (5 a second); a demon by them is fed (4 a second)", absf(float(bri_got[0]) - 0.85) < 1e-6 and float(bri_got[1]) >= 4.0 and float(bri_got[1]) <= 7.0 and absf(fed_hp - 108.0) < 1.5, [bri_got, fed_hp])
	all_off.call()
	var cac: Dictionary = A.cacti[A.cacti.size() - 1]; var cact: Vector3 = cac.at
	var cut := _altar_demon(en, "dm_guard", cact + Vector3(1.0, 0, 0)); cut.T = cut.T.duplicate(); cut.T.sight = 0.0; var cut0 := cut.hp
	A.shot_by(cact + Vector3(0, 0.5, -10.0), Vector3(0, 0, 1), 30.0); var cac_got := [cut0 - cut.hp, (cac.node as Node3D).visible]
	final_check("a vitrified glass-cactus: shattered (by a shot, a blast, or whoever is thrown into it), its shards cut whoever stands by it for 40", absf(float(cac_got[0]) - 40.0) < 0.01 and not cac_got[1], cac_got)
	all_off.call()
	var tq: Vector3 = A.troughs[0]; gm.set_burn(5.0); var lit := gm.burn_t
	pl.reset(tq.x, tq.z, 0.0); pl.pos.y = tq.y; _altar_tick(gm, en, pl, g, pr, w, cam, 0.1)
	final_check("a quench trough at each foundry's inner door: through it, and what burns on you is out", absf(lit - 5.0) < 0.01 and gm.burn_t == 0.0 and A.troughs.size() == 2, [lit, gm.burn_t])
	# ---- the demons ----
	all_off.call(); var dm_bad := []; var dm_n := 0
	for type: String in Folk.KINDS:
		if str(Folk.KINDS[type].race) != "demon": continue
		dm_n += 1; var e := _altar_demon(en, type, Vector3(0.0, Caldera.MID_Y + (3.0 if type == "dm_imp" else 0.0), 8.0))
		if not e.folk or e.far == null or not bool(e.parts[0].weak) or e.max_hp != float(Folk.KINDS[type].hp) or e.name != str(Folk.KINDS[type].name) or absf(e.scale - Hellfolk.size_of(type)) > 1e-6 or e.upper == null or e.arm_r == null or e.leg_l == null: dm_bad.push_back(type)
		en.vanish(e)
	final_check("the six kinds of demon, each the art paper's demon body at its own size (an imp 0.58, a warden 1.38, the inquisitor 1.34) with its own gear, a head to hit, a far-off shape and its name: imp 100, guard 300, adept 200, sniper 160, warden 1,100, the inquisitor 8,000",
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
	final_check("an imp darts about you in the air (over the lava, never down in it) with fire bolts; a guard close by sweeps its fire halberd (34, and it throws you back); from afar it throws a burning spear that falls as it flies",
		imp_got == [true, true, true] and absf(float(halb[0]) - Hellfolk.HALBERD.dmg) < 1.0 and halb[1] and int(spear[0]) >= 1, [imp_got, halb, spear])
	all_off.call(); pl.reset(0.0, -14.0, PI); pl.pos.y = Caldera.MID_Y; pl.hp = Player.MAX_HP; gm.burn_t = 0.0
	var ad := _altar_demon(en, "dm_adept", Vector3(0.0, Caldera.MID_Y, 6.0), PI); en.alarm(ad); ad.k.cd = 0.0
	_altar_tick(gm, en, pl, g, pr, w, cam, 2.0); var seal := [float(fk.dealt.get("rune", 0.0)), gm.burn_t > 0.0]
	_altar_tick(gm, en, pl, g, pr, w, cam, 5.0); var ember := int(fk.sent.get("ember", 0))
	var ad_at := ad.pos; pl.pos = ad.pos + Vector3(0, 0, -3.0); ad.k.blink = 0.0; _altar_tick(gm, en, pl, g, pr, w, cam, 0.5); var stepped := ad.pos.distance_to(ad_at) > 3.0
	final_check("a blood-moon adept: a burning seal drawn under you bursts a moment later (40, and sets you alight); a slow ember after you; come too close and it steps away in a burst of flame",
		absf(float(seal[0]) - Hellfolk.SEAL.dmg) < 1.0 and seal[1] and ember >= 1 and stepped, [seal, ember, stepped])
	all_off.call(); pl.reset(0.0, -10.0, PI); pl.pos.y = Caldera.MID_Y; pl.hp = Player.MAX_HP
	var sn := _altar_demon(en, "dm_sniper", Vector3(0.0, Caldera.MID_Y, 22.0), PI); en.alarm(sn); sn.k.cd = 0.0
	_altar_tick(gm, en, pl, g, pr, w, cam, 1.0); var sn_aims := sn.laser != null and sn.laser.visible
	_altar_tick(gm, en, pl, g, pr, w, cam, 1.5); var lance := float(fk.dealt.get("lance", 0.0))
	final_check("a brimstone sniper: a red line on you while it aims (1.8 s), then the lance (50, and it knocks you back)", sn_aims and absf(lance - Hellfolk.LANCE.dmg) < 1.0, [sn_aims, lance])
	all_off.call(); pl.reset(0.0, -14.0, PI); pl.pos.y = Caldera.MID_Y; pl.hp = Player.MAX_HP
	var wd := _altar_demon(en, "dm_warden", Vector3(0.0, Caldera.MID_Y, 6.0), PI); en.alarm(wd); wd.k.cd2 = 0.0; wd.k.cd = 9.0
	var d0 := pl.pos.distance_to(wd.pos); _altar_tick(gm, en, pl, g, pr, w, cam, 2.0); var hook := [int(fk.sent.get("hook", 0)), float(fk.dealt.get("hook", 0.0)), pl.pos.distance_to(wd.pos) < d0 - 4.0]
	wd.k.cd = 0.0; pl.pos = wd.pos + Vector3(0, 0, -2.0); pl.vel = Vector3.ZERO; _altar_tick(gm, en, pl, g, pr, w, cam, 1.2); var slam := float(fk.dealt.get("slam", 0.0))
	final_check("a chain warden (the elite): heavy plates (a shot to the body does three quarters); its hook from afar, a red line on you first, drags you in to it (30); close in, the slam of its mace (55, thrown out)",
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
	final_check("the alchemist's bomb (6-B on your own, with your guns): thrown the way you look, it bursts on what it meets: 240 falling off over 5 m (the demon it hit is down, one 4 m off is hurt, one 9 m off is not, you are not); the next is ready 12 seconds after a throw, and your screen says so; none on stage 1, nor in 6-1's swap mode",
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
	final_check("the inquisitor looks down from the north gallery till you come near (or wound him, or the tide comes); then lances and brands; at 60% he steps from perch to perch with fans of fire and calls imps (they count and pay for nothing); at 30% he calls the tide and comes down on to the sanctum",
		calm and roused and p2 == [2, true, true, true] and extra_free and p3 == [3, true, true, true], [calm, roused, p2, extra_free, p3])
	final_check("as he wakes his name is shown big over a look at him (Game.boss_card: once, with where he stands and his height), not again as he goes on", inq_card and inq_cards.size() == 1, inq_cards.map(func(q): return q[0]))
	gm.on_card = Callable()
	final_check("the magma tide: the lava rises (to 1.85 m) over the trench's stones, and four floating slabs of obsidian come up out of it on the diagonals between the sanctum and the ring, stood on at 7 m", fl_ok and st_under and A.floats.size() == 4, [fl_ok, st_under])
	Store.settings.dev = false; Store.settings.god = false
	en.damage(inq, inq.hp + 10.0, inq.pos + Vector3(0, 1.5, 0), Vector3.FORWARD, false)
	var fall := [gm.boss == null, lt.pending() != null, int(Store.save.money), gm.ended]
	var left := en.list.filter(func(e): return e.alive and not e.extra).size()
	for e in en.list.duplicate():
		if e.alive and not e.extra: en.damage(e, e.hp + 10.0, e.pos, Vector3.FORWARD, false)
	var potions: int = lt.list.size(); var waits: bool = not gm.ended and gm._chest_wait
	for c in lt.chests: c.open = true
	gm.open_chest(); _altar_tick(gm, en, pl, g, pr, w, cam, Game.PARTY + 0.5, lt)
	final_check("the inquisitor down: 80,000, his chest where he fell; the stage is won once all 38 are down and the chest is open (6-B cleared, a gun for good); every third demon down left a health potion where it fell",
		fall == [true, true, 80000, false] and left == 37 and waits and gm.ended and gm.result == "clear" and (Store.save.cleared as Array).has(16) and (Store.save.owned as Array).size() == owned0 + 1 and potions >= 10, [fall, left, waits, gm.result, potions])
	# ---- its screens ----
	gm.begin(16)
	var tmB := TacMap.new(); tmB.game = gm; tmB.cam = cam; tmB.f_mono = SystemFont.new(); tmB.f_bold = SystemFont.new(); tmB.setup(16)
	var rcB := MapRec.new(); tmB.draw(rcB, Vector2(600, 600)); var legB: Array = tmB.legend(true).map(func(it): return str(it[1]))
	final_check("its map: drawn round, the three tiers named, the gates, the start and the inquisitor marked, a mark for each of the 38; the legend names the five kinds, the boss, the gates, the chains, the hellfire rings, the cooling circle and the troughs",
		rcB.dots() == 38 and ["상층 · 감시 회랑", "중층 · 심연 제단", "하층 · 유황 협곡", "차원문", "고문관", "시작 · 서쪽 용광로", "N ↑", "20m"].all(func(t): return rcB.texts.has(t))
		and ["흑요석 임프 · 날아다님", "악마 경비병", "혈월 주술사", "유황 저격병 · 회랑과 첨탑", "사슬 감시자 · 정예", "보스 · 심연의 고문관", "혈약의 차원문 · 체력 35로 회랑까지"].all(func(t): return legB.has(t)), [rcB.dots(), legB])
	final_check("its briefing: alone with your guns (총을 든 나 혼자); the three team battles on the caldera named and coming in the next update; the boss line says where the inquisitor is",
		Ui.ALTAR_MODES.size() == 4 and Ui.ALTAR_MODES[0][0] == "solo" and gm.boss_msg.contains("심연의 고문관") and gm.boss_msg.contains("북쪽 감시 회랑"), gm.boss_msg)
	var snd_bad := []; var snd_re := RegEx.new(); snd_re.compile("Snd\\.play\\(\"([a-z_0-9]+)\"")
	for path: String in ["res://scripts/caldera.gd", "res://scripts/hellfolk.gd"]:
		for m9: RegExMatch in snd_re.search_all(FileAccess.get_file_as_string(path)):
			if not ResourceLoader.exists("res://sounds/%s.wav" % m9.get_string(1)): snd_bad.push_back(m9.get_string(1))
	final_check("every sound the caldera and its demons play is there", snd_bad.is_empty(), snd_bad)
	fk.clear(); pr.clear(); Store.save = save0; Store.settings.dev = false; Store.settings.god = false; randomize()
	gm.begin(1)

func _reward_card(gm: Game, en: Enemies, pl: Player) -> void:
	var keep: Dictionary = (Store.save as Dictionary).duplicate(true); var keep_feed: Callable = gm.feed
	var M := HudMain.new(); M.f_title = load("res://fonts/blackhansans_BlackHanSans-Regular.ttf"); M.f_bold = load("res://fonts/ibmplexsanskr_IBMPlexSansKR-SemiBold.ttf"); M.f_mono = load("res://fonts/ibmplexmono_IBMPlexMono-SemiBold.ttf")
	var R := Reward.new(); R.m = M; add_child(R); Snd.keep_log = true; Snd.played.clear()
	R.start("sniper", Vector2(1280, 720)); R.update(0.8); var rec := DrawRec.new(); R.draw(rec)
	var W: Dictionary = Weapons.LIST.sniper
	final_check("a boss's chest's new gun is shown big: a card with 새 총 획득! on its ribbon, the gun's name in large letters and its model and kind, the gun itself turning in it (only that one, without the hands), confetti and fireworks, and a fanfare",
		R.on() and rec.has("새 총 획득!") and rec.has(str(W.name)) and rec.has("%s · %s" % [W.model, W.cls]) and rec.tex_of(R.vp.get_texture()) == 1 and rec.texts.any(func(q): return q[0] == W.name and int(q[2]) >= 60)
		and (R.models.models.sniper.g as Node3D).visible and not (R.models.models.rifle.g as Node3D).visible and not R.models.models.sniper.hands.any(func(h): return (h as Node3D).visible)
		and R.bits.size() == 180 and R.booms.size() == 7 and rec.polys > 120 and rec.lines > 30 and Snd.played.has("reward_fanfare") and ResourceLoader.exists("res://sounds/reward_fanfare.wav"),
		[rec.texts.map(func(q): return q[0]).slice(0, 8), R.bits.size(), R.booms.size(), rec.polys, rec.lines])
	var crs: Array = [Vector2(1280, 720), Vector2(2400, 1080), Vector2(960, 432), Vector2(1920, 1080)].map(func(sz: Vector2) -> Array: return [sz, Reward.card_rect(sz)])
	final_check("its card lies across the upper middle of any screen, above the crosshair (the middle stays clear to shoot), as big for the screen's height on a computer as on a phone",
		crs.all(func(q: Array) -> bool: var sz: Vector2 = q[0]; var cr: Rect2 = q[1]; return cr.position.y > 0.0 and cr.end.y < sz.y * 0.5 and cr.position.x >= 0.0 and cr.end.x <= sz.x and cr.size.y >= sz.y * 0.4 and absf(cr.get_center().x - sz.x / 2.0) < 1.0), crs)
	R.update(Reward.LONG); final_check("and it is gone after its time (Reward.LONG, which the game waits for: Game.PARTY)", not R.on() and R.bits.is_empty() and Reward.LONG == Game.PARTY)
	R.queue_free()
	# the game: it tells the screen, says it in the kill lines and on the result sheet, and the stage waits for it
	Store.save = Store.save0(); gm.begin(1); var told := []; var lines := []
	gm.on_reward = func(id: String) -> void: told.push_back(id)
	gm.feed = func(t: String, _p := 0, _r := false) -> void: lines.push_back(t)
	gm.open_chest(); var won: String = told[0] if told.size() == 1 else ""
	final_check("the chest's gun: the game hands it to the screen to show big (not the old banner), says it in the kill lines, and keeps it for the result sheet",
		won != "" and Store.save.owned.has(won) and str(gm.stats.get("prize", "")) == won and gm.party_t == Game.PARTY and lines.any(func(t): return str(t).contains("새 총") and str(t).contains(str(Weapons.LIST[won].name))), [told, lines])
	for e in en.list: e.alive = false
	gm.finish(); var held: bool = not gm.ended and gm._chest_wait
	for i in roundi(Game.PARTY / 0.1) - 3: gm.update(0.1)
	var still: bool = not gm.ended
	for i in 6: gm.update(0.1)
	final_check("the last enemy down while the card is on: the clear (its banner, the helicopter) waits until it has been seen", held and still and gm.ended and gm.result == "clear", [held, still, gm.ended])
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
	final_check("6-2's map: a square of grass 144 m a side inside cliffs (you are stopped at 72 m), a landmark in each corner 50 m out both ways (the elves' north-west, the dwarves' north-east, the orcs' south-west, the demons' south-east), each landmark's boxes carrying it, groves and boulders for cover, and waypoints over the open ground with a way across",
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
	final_check("6-2 begins with you alone at your own people's landmark with ten seconds to get ready (the rune altar open, no blows), then each landmark summons one of its people before its door: yours an ally, the other three foes, each the first of his to keep watch at home; the summoned three quarters as hardy as in a battle of five",
		lone and at_home and prep0 and fighting and first == {"elf": 1, "dwarf": 1, "orc": 1, "demon": 1} and roles_first == ["guard"] and hardy and teams and rm.all.size() == 5, [lone, at_home, prep0, fighting, first, roles_first, hardy, teams, rm.all.size()])
	# ---- the caps and the parts they play ----
	for i in 5:
		for r: String in Races.ORDER: md.summon(r)
	var capped: bool = Races.ORDER.all(func(r): return md.of(r).size() == 3)
	var their_roles: Array = md.of("dwarf").map(func(f): return md.role[f.id]); their_roles.sort()
	var our_roles: Array = md.of("orc").map(func(f): return md.role[f.id]); our_roles.sort()
	final_check("each landmark has no more than three of its own standing at once: of theirs two keep watch at home and the third raids; of yours one keeps watch and the other two go out",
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
	final_check("where they go: a raider of theirs to your landmark (it is his prize), yours to theirs nearest you, a guard about his own; a raider within 55 m of home goes back to it when it is struck",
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
	final_check("a blow on a landmark: yours counts in full, one of the summoned's a fifth (walls, not flesh); no element bites it the harder; a bolt that meets its walls strikes it (its boxes are its body); the summoned strike you, the plain's hero, 55% as hard",
		is_equal_approx(a0, 100.0) and is_equal_approx(a1, 100.0 * ModePlain.TROOPS) and is_equal_approx(hero, 100.0 * ModePlain.HERO) and by_bolt > 30.0, [a0, a1, hero, by_bolt])
	# ---- a landmark left alone mends ----
	dw.hp = 3000.0; md._last_hp.dwarf = 3000.0; md._hit_t.dwarf = 0.0
	step.call(ModePlain.MEND_WAIT - 1.0); var still := float(dw.hp)
	step.call(3.0); var mended := float(dw.hp)
	final_check("a landmark unstruck for eight seconds mends 10 a second (not before)", absf(still - 3000.0) < 0.01 and mended > 3005.0 and mended < 3025.0, [still, mended])
	# ---- a landmark broken ----
	var n_boxes := Phys.colliders.size(); var dwarf_men: Array = md.of("dwarf"); var sh0 := me.shards; dw.hp = 1.0
	kit.hurt_thing(dw, 50.0, "physical", me)
	var fell: bool = P.halls.dwarf.fallen and not md.standing("dwarf") and Phys.colliders.size() < n_boxes and (P.halls.dwarf.ruin_boxes as Array).size() > 0
	var hunting: bool = dwarf_men.all(func(f): return md.role[f.id] == "hunt")
	var paid := me.shards - sh0 == int(ModePlain.SHARDS.hall)
	md.next.dwarf = 0.01; var w0: int = md.waves.dwarf; step.call(0.5); var no_more: bool = md.waves.dwarf == w0
	step.call(3.0); var sunk: bool = not (P.halls.dwarf.node as Node3D).visible and (P.halls.dwarf.ruin as Node3D).visible
	var stage3 := md.music_stage() == 3 and md.music_set() == "rp"
	final_check("a landmark broken: its boxes go and its ruin's come, it sinks into its dust and its ruin is left; it summons no more, what it had summoned comes for you, you have 250 shards for it, and the music climbs a step",
		fell and hunting and paid and no_more and sunk and stage3, [fell, hunting, paid, no_more, sunk, md.music_stage()])
	# ---- the fallen summoned leave the field ----
	var foe: Realm.Fighter = md.of("elf")[0]; var n0 := rm.all.size(); var sh1 := me.shards
	rm.slay(foe, me); var stays := rm.all.size() == n0 and rm.all.has(foe)
	step.call(ModePlain.GONE + 0.2); var gone_later: bool = rm.all.size() == n0 - 1 and not rm.all.has(foe) and foe.body.is_empty()
	final_check("one of the summoned fallen is taken off the field (his body too) once he has gone to dust, two and a half seconds after; and you have 50 shards for him",
		stays and gone_later and me.shards - sh1 == int(ModePlain.SHARDS.kill), [stays, gone_later, me.shards - sh1])
	# ---- the screens ----
	var H := md.hud()
	var hud_ok: bool = (H.halls as Array).size() == 4 and not bool(H.roster) and (H.halls as Array).filter(func(q): return bool(q.mine)).size() == 1 and str(H.title).begins_with("네 깃발 평원")
	final_check("6-2's screen: the four landmarks at the top (yours marked, a broken one crossed out) with no rosters; the map's four marks (yours blue), the view's marks on theirs still standing; the battle's own music",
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
	final_check("falling while your landmark stands, you are back before it in 8 s; once it is down you fight on, but a fall is the end: the battle lost, nothing cleared",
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
	final_check("the plain is taken when every landmark of theirs is broken and every one of theirs has fallen: the stage cleared (6-A opens next) and the record kept for the people you took it with; a first win with each people pays 100,000 (again with the same people, nothing), and the menu knows which peoples have taken it",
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
	final_check("the stage board counts the peoples that have taken 6-2 (클리어 · 종족 2/4); its briefing has your people and your bomb to pick, no modes, and says which people you go out as",
		status == ["done", "클리어 · 종족 2/4"] and Races.ORDER.all(func(r): return picks.has(r)) and Races.BOMBS.all(func(b): return picks.has(b)) and not picks.has("sanctum") and not picks.has("solo")
		and title == "네 깃발 평원 · 드워프로 출전" and gear.contains("우리 건물 곁"), [status, picks, title])
	var snd_ok := true
	for nm: String in ["rm_summon_elf", "rm_summon_dwarf", "rm_summon_orc", "rm_summon_demon", "rm_hall_hit", "rm_hall_fall", "rm_hall_alarm"]:
		if not ResourceLoader.exists("res://sounds/%s.wav" % nm): snd_ok = false
	final_check("6-2's own sounds are there: each landmark's summoning (a harp's run, the anvil, the war horn, the rift's roar), a landmark struck, falling, and yours under attack", snd_ok)
	gm.begin(1)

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
	final_check("6-B's briefing opens the sanctum, the siege and the building summon battle on the caldera; a team battle there is five a side with 6-1's rules and no demons at their posts, the inquisitor none",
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
	final_check("each side's base is a terrace of obsidian behind its soul foundry (west yours, east theirs), floored at the middle ring's height, the foundry's narrow way the only way out of it (its outer door open through the ring's wall, the wall shut beside the foundry)",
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
	final_check("the others find their way about all three tiers: every waypoint reached from either base (the sanctum and its bridges, the ring's arcs, the foundries, the spires' stairs up to their lookouts, the gallery, the trench's stones), a way from the west base to each place; the chains climbed and slid, the gates stepped into",
		rw[0] == rw[1] and re[0] == re[1] and rw[1] > 300 and not ends.values().has(false) and int(kinds.get("climb", 0)) == 4 and int(kinds.get("slide", 0)) == 4 and int(kinds.get("port", 0)) == 2, [rw, re, ends, kinds])
	# ---- the sanctum ----
	park.call(); md.set_phase("fight"); md.gauge = {"us": 0.0, "them": 0.0}
	var dm: Realm.Fighter = rm.team_of("us")[1]; dm.pos = Vector3(1.0, Caldera.MID_Y, 0.5)
	step.call(2.0)
	final_check("the sanctum is the blood-moon dais in the middle, inside its horned pillars (not on a bridge, not in the trench under it): one of ours alone on it and our gauge fills, 1.25% a second",
		md.in_zone(Vector3(0, 7, 0)) and md.in_zone(Vector3(6.0, 7.0, 6.0)) and not md.in_zone(Vector3(0, 7, 10.5)) and not md.in_zone(Vector3(0, 1.2, 0)) and absf(float(md.gauge.us) - 2.5) < 0.1 and float(md.gauge.them) == 0.0, md.gauge)
	md.gauge.us = 49.95; step.call(0.2)
	var risen: bool = A.tide_on and absf(A.tide_time - ModeSanctumCaldera.TIDE_T) < 0.01; var behind: String = rm.resonant
	var back_us := md.back_time(dm); var back_them := md.back_time(foe.call("elf"))
	step.call(ModeSanctumCaldera.TIDE_T + 0.5)
	var no_stones := not ai.nodes.has("st_0") and ai.nodes.has("fl_45_0") and CalderaField.state_of(A) == 2
	final_check("at 50% the sanctum's mana resounds and the caldera answers: the magma tide (over twelve seconds; the trench's stones gone from the others' ways, the four floating slabs in them), and the side behind comes back in 5 s for 7",
		md.resonated and risen and behind == "them" and back_them == ModeSanctumCaldera.BACK_UP and back_us == ModeSanctum.BACK and no_stones and A.lava_y > Caldera.LOW_Y, [risen, behind, back_us, back_them, no_stones])
	md._won_round("us"); md._next(); step.call(0.1)
	final_check("a new round: the lava back down, the slabs sunk, the trench's stones in the others' ways again, the rune chains calm",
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
	final_check("whoever falls into the lava is gone (the paper's falls); a blood-pact gate takes 35 of one's health and sets him on the gallery over it; the foundry's quench trough puts out what burns on him",
		lava_down and carried and quenched, [lava_down, elf.pos, elf.hp, quenched])
	park.call(); md.set_phase("fight")
	var br: Dictionary = A.briars[0]; var mid_b: Vector3 = ((br.a as Vector3) + (br.b as Vector3)) * 0.5
	var dwarf2: Realm.Fighter = foe.call("dwarf"); dwarf2.pos = Vector3(mid_b.x, Caldera.MID_Y, mid_b.z); var hp0 := dwarf2.hp
	var dmn: Realm.Fighter = foe.call("demon"); dmn.pos = Vector3(mid_b.x, Caldera.MID_Y, mid_b.z + signf(mid_b.z) * 2.6); dmn.hp = 100.0   # (out of the briars' reach, within their six metres)
	step.call(1.0)
	final_check("the sanguine briars slow and cut whoever brushes them, and mend the demons by them",
		dwarf2.slows.has("briar") and dwarf2.hp < hp0 - 3.0 and dmn.hp > 102.0, [dwarf2.slows.keys(), hp0 - dwarf2.hp, dmn.hp])
	park.call(); md.set_phase("fight")
	var cac: Dictionary = {}
	for c: Dictionary in A.cacti:
		if (c.at as Vector3).y < 3.0 and float(c.t) <= 0.0: cac = c; break
	var shoved: Realm.Fighter = foe.call("orc"); var cat: Vector3 = cac.at; shoved.pos = Vector3(cat.x + 0.3, cat.y, cat.z); shoved.hp = 200.0
	var dwarf_me: Realm.Fighter = rm.team_of("us")[2]; shoved.hits[dwarf_me.id] = rm.clock; shoved.push = Vector3(-5.0, 0, 0)
	step.call(0.05)
	final_check("a glass-cactus a fighter is shoved into shatters on him: 40 to him, the one who sent him there the doer",
		float(cac.t) > 100.0 and absf(shoved.hp - 160.0) < 1.0 and rm.log.any(func(q): return q[0] == "hurt" and int(q[1]) == shoved.id and str(q[5]) == "cactus"), [cac.t, shoved.hp])
	park.call(); md.set_phase("fight")
	var ring: Dictionary = A.amps[0]; var n: Vector3 = ring.n
	var s := {"kind": "arrow", "vel": n * 100.0, "team": "us", "elem": "arcane"}
	rm.kit._through(s, (ring.at as Vector3) - n * 1.0, n * 2.0)
	var dmo: Realm.Fighter = rm.team_of("us")[3]; rm.become(dmo, "demon")
	var cools := []
	for at: Vector3 in [Vector3(0.0, Caldera.MID_Y, 0.0), Vector3(0.0, Caldera.MID_Y, 7.5)]:
		dmo.pos = at; dmo.heat = 60.0; dmo.idle_t = 9.0; dmo.seal_t = 0.0; rm.kit._staff(dmo, {}, 0.5); cools.push_back(60.0 - dmo.heat)
	final_check("a missile through one of the gallery's hellfire rings flies on as fire, a fifth faster; on the sanctum's cooling circle a demon's staff cools half as fast again",
		bool(s.get("hell", false)) and s.elem == "fire" and absf((s.vel as Vector3).length() - 120.0) < 0.1 and float(cools[1]) > 0.0 and absf(float(cools[0]) / float(cools[1]) - Caldera.COOL_K) < 0.01, [s, cools])
	park.call(); md.set_phase("fight")
	var cap: Dictionary = A.caps[0]; A.burst(cap); var cl: Dictionary = A.clouds[A.clouds.size() - 1]
	var hid: Realm.Fighter = foe.call("elf"); hid.pos = (cl.at as Vector3) - Vector3(0, 1.2, 0); hid.alive = true
	var far_seer: Realm.Fighter = rm.team_of("us")[1]; far_seer.pos = hid.pos + Vector3(9.0, 0, 0)
	var near_seer: Realm.Fighter = rm.team_of("us")[2]; near_seer.pos = hid.pos + Vector3(2.5, 0, 0)
	final_check("an ash-spore cap's cloud hides whoever stands in it from anyone four metres off or more (the elves' arcane sight blinded in it as in smoke); close by he is seen",
		not rm.kit.sees(far_seer, hid, 60.0) and rm.kit.in_smoke(hid.feet_mid()) and (rm.kit.sees(near_seer, hid, 60.0) or not Phys.line_of_sight(near_seer.eye_at(), hid.feet_mid())), [cl])
	park.call(); md.set_phase("fight")
	var bz: Dictionary = {}
	for b: Dictionary in A.braziers:
		if not bool(b.down): bz = b; break
	var by_ = rm.team_of("us")[0]; A.hit_at((bz.at as Vector3) + Vector3(0, 0.6, 0), by_)
	var fire_laid := rm.kit.fields.any(func(fd): return fd.kind == "fire" and fd.team == "us" and (fd.pos as Vector3).distance_to(bz.at) < 1.0)
	final_check("a brazier a missile strikes goes over, its fire out on the ground for five seconds: a fire field laid by whoever knocked it over (it burns his foes, and feeds a demon's kinship with fire)", bool(bz.down) and fire_laid, [bz.down, rm.kit.fields.size()])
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
	final_check("one of the others at a stone's edge with his next waypoint across the lava leaps it, as hard as sets him down on the far stone (the trench's stones are jumped between, not walked round)",
		leapt and not lp.leaping and Vector2(lp.pos.x - to.x, lp.pos.z - to.z).length() < float(st1.r) * 0.92 and absf(lp.pos.y - to.y) < 0.05, [leapt, lp.pos, to])
	park.call(); md.set_phase("fight")
	var cl1: Realm.Fighter = foe.call("orc"); var ch: Dictionary = A.chains[0]; var foot := Caldera.at_deg(float(ch.deg), Caldera.RING_R0 - 1.4, Caldera.LOW_Y)
	cl1.pos = Vector3(foot.x, Phys.ground_at(foot.x, 2.0, foot.z, 0.3), foot.z); cl1.grounded = true; cl1.brain = {"path": [ch.top], "pi": 0}
	var t3 := 0.0; var started := CalderaField.carry(A, rm, cl1, 1.0 / 60.0)
	while t3 < 3.0 and cl1.brain.has("chain"): CalderaField.carry(A, rm, cl1, 1.0 / 60.0); t3 += 1.0 / 60.0
	var up_ok := started and absf(cl1.pos.y - Caldera.MID_Y) < 0.1 and Vector2(cl1.pos.x - (ch.top as Vector3).x, cl1.pos.z - (ch.top as Vector3).z).length() < 0.2 and t3 > 1.0
	cl1.brain = {"path": [foot], "pi": 0}; cl1.grounded = true; var down_started := CalderaField.carry(A, rm, cl1, 1.0 / 60.0); var t4 := 0.0
	while t4 < 3.0 and cl1.brain.has("chain"): CalderaField.carry(A, rm, cl1, 1.0 / 60.0); t4 += 1.0 / 60.0
	final_check("one of the others climbs a soul chain from its foot to the ring's edge (as you would: about a second and a half) and slides down it the other way",
		up_ok and down_started and absf(cl1.pos.y - foot.y) < 0.4 and Vector2(cl1.pos.x - foot.x, cl1.pos.z - foot.z).length() < 0.3, [up_ok, t3, cl1.pos, foot])
	A.rise(12.0, true); A.tide = 0.3
	var trapped: Realm.Fighter = foe.call("elf"); trapped.pos = Vector3((st0.at as Vector3).x, float(st0.top), (st0.at as Vector3).z)
	var esc := CalderaField.escape(A, trapped); A.ebb()
	final_check("a step over the lava is a step the others do not take (save on their way to the stone they leap for; a bridge is no lava); while the tide rises those in the trench make for the nearest way up out of it",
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
	final_check("the siege on the caldera: you storm from the west terrace, they hold from the east; the ward altars stand on the gallery's eastern halves (A on the north, B on the south), the nucleus over the sanctum's cooling circle, its four bridges sealed while both wards stand (the others' ways round it)",
		rm.mode is ModeSiegeCaldera and sg.base_of("us") == tw and sg.base_of("them") == te and absf((sg.sites.a as Vector3).y - Caldera.GAL_Y) < 0.01 and (sg.sites.a as Vector3).z < -40.0 and (sg.sites.b as Vector3).z > 40.0 and (sg.sites.a as Vector3).x > 0.0
		and sg.nuc == Vector3(0, Caldera.MID_Y, 0) and sealed_now and not crosses and sg.record_key() == "t16si" and sg.bonus() == 40000 * Store.PAY, [sealed_now, crosses, sg.sites])
	sg.set_phase("fight"); sg._ward_down("a"); step.call(0.1)
	var path_in: Array = ai.route(Vector3(-ModeSiegeCaldera.STRIP, 7.0, 0.0), Vector3(0.0, 7.0, 0.0), false)
	var spawn2: Vector3 = sg.spawn_at(me)
	final_check("the first ward down: the seals gone (a way over the bridges again), the caldera's tide rising, the second part's circles out on the arcs' inner edges by the bridges' heads",
		sg.stage == 2 and not A.sealed and Phys.collide_at(seal_at.x, seal_at.y + 0.2, seal_at.z, 0.3, 1.6) == null and A.tide_on and path_in.size() >= 2
		and absf(spawn2.x + ModeSiegeCaldera.STRIP) < 0.2 and absf(spawn2.y - Caldera.MID_Y) < 0.1, [sg.stage, A.sealed, A.tide_on, spawn2])
	var works_def: Array = sg.works(sg.defenders())
	var rings_def := works_def.any(func(p): return (p as Vector3).distance_to(A.amps[0].at) < 0.01)
	sg._ward_down("b")
	final_check("the four hellfire rings are the siege's amplifying circle: the holders' while a ward stands, the stormers' once both are down; the holders' traps send whoever steps in one back to the west arc's inner edge",
		rings_def and sg.amp_owner() == sg.attackers and sg.works(sg.attackers).any(func(p): return (p as Vector3).distance_to(A.amps[0].at) < 0.01) and absf(sg.gate.x + ModeSiegeCaldera.STRIP) < 0.01 and sg.trap_line().find("서쪽") >= 0, [rings_def, sg.amp_owner()])
	# how you fell on the caldera (1.43.2): shoved into the lava by a foe, it is his doing, and worth what you had left
	var dk_cor: Realm.Fighter = rm.all.filter(func(f): return f.team == "them" and f.race == "orc")[0]
	me.inv = 0.0; var dk_hp0 := me.hp; var dk_amp := rm.hurt(me, 20.0, "fire", dk_cor, {"aoe": true, "src": "amp"}); CalderaField._lava(A, rm, me); var dkL: Dictionary = me.recap
	final_check("on the caldera too, struck down you are told how: shoved into the lava by a foe (his hit just before), the lava is his doing and worth all you had left; the hellfire rings' splash named as the place calls them",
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
	final_check("6-B's briefing: the four battles, all open, and for a team battle your people and your bomb; the round map's legend shows the two sides and the match's marks",
		picks.get("solo", false) and picks.get("sanctum", false) and picks.get("siege", false) and picks.get("plain", false) and picks.get("demon", false) and picks.get("oil", false)
		and texts.has("우리 편") and texts.has("적") and texts.has("우리 본진") and texts.has("비전 핵"), [picks, texts])   # (both wards down by now: the nucleus is what is left to show)
	var wood_sa := ModeSanctum.new(); var wood_si := ModeSiege.new()
	final_check("6-1's own sanctum and siege keep the Silverwood's places (the Moonwell's pavilion, the court's wards, the tower's nucleus)",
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
	final_check("6-B's summon battle cuts four niches into the caldera's wall, open to the sky, walled at their sides and backs: the orcs' war totem behind the west terrace and the dwarves' rune forge behind the east one (the middle tier), the demons' rift gate off the north gallery and the elves' moon spire off the south one (the top tier), each landmark turned to the middle and its boxes carrying it; the caldera of the other battles keeps its wall whole",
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
	final_check("it begins as 6-2 does: you alone before your own people's landmark (the dwarves' forge, on the east terrace), ten seconds to get ready at its altar; then each landmark summons one of its people on its own floor before its niche",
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
	final_check("the others find their way from your landmark to each of theirs over the caldera's tiers; each landmark has its places before its niche, seen from: an orc strikes the demons' gate from its own floor up on the gallery, an elf from farther back where she sees it; their raider makes for yours, their guard keeps watch on his own floor before his niche",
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
	final_check("a blow on a landmark is as on the plain: yours in full, one of the summoned's a fifth; a bolt from the west terrace that meets the war totem's boxes strikes it",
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
	final_check("a landmark broken, as on the plain (its boxes go, its ruin's come on its own floor, what it had summoned comes for you, 250 shards); and the first one down stirs the caldera: the magma tide rises over twelve seconds (the trench's stones out of the others' ways, the floating slabs in them) and stays up when another falls",
		fell and hunting and me.shards - sh0 >= int(ModePlain.SHARDS.hall) and tide0 and risen and A.tide_on and not md.standing("elf"), [fell, hunting, tide0, risen, A.tide_on])
	# ---- falling and coming back ----
	var foe: Realm.Fighter = md.of("demon")[0]
	me.inv = 0.0; rm.slay(me, foe); var will_back := me.back_t > ModePlain.BACK - 0.1
	step.call(ModePlain.BACK + 0.3); var came_back: bool = me.alive and near_hall.call(me.pos, "dwarf", 9.0)
	var lava_at := Vector3(0.0, A.lava_y - 0.4, -26.0); me.pos = lava_at; pl.pos = lava_at; me.inv = 0.0; step.call(0.05)
	var lava_down := not me.alive and rm.log.any(func(q): return q[0] == "lava" and int(q[1]) == me.id)
	step.call(ModePlain.BACK + 0.3); var back2: bool = me.alive and near_hall.call(me.pos, "dwarf", 9.0)
	final_check("falling while your landmark stands, you are back before it on the east terrace in 8 s; the lava takes you as it takes anyone, and you are back there all the same",
		will_back and came_back and lava_down and back2, [will_back, came_back, lava_down, back2])
	# ---- the screens ----
	var Hd := md.hud()
	var tac_ok: bool = md.tac().size() == 4 and md.tac().all(func(q): return Vector2(float(q.x), float(q.z)).length() > 55.0) and str(md.tac()[1].c) == "5f9cff"
	final_check("its screen: the four landmarks at the top under 건물 소환전 (yours marked); the map's four marks in the niches (yours blue) and the map wide enough for them; the caldera's battles' music; its own name on the map and the pause",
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
	final_check("the battle is won when every landmark of theirs is broken and every one of theirs has fallen: the record kept for the people you won it with (6-B itself is cleared alone with your guns), a first win with each people paying 100,000 and again with the same people nothing",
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
	final_check("6-B's briefing for it: the four battles open (it picked), your people and your bomb; it says which people you go out as and what a first win with them pays; its lines tell of the niches and the tide",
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
	final_check("the art paper's arcane repeater in your hands (white marble and gold, the violet core in its open chamber): four gold crescents round its sight close on the middle as it charges and turn violet, the teal string is drawn back; the core turns faster the fuller the magazine; on the reload the gold lever is thrown and the spent core rises to be filled",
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
	final_check("the art paper's rune blunderbuss: the needle on its boiler's gauge stands lower as the shells run out (and shivers), the glass under the barrel fills as the grenade comes back, its runes and bore glow amber after a shot and cool; the reload breaks it open on its hinge and five brass shells go in",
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
	final_check("the art paper's blood-rune greatsword and chain axe: crimson fills the blade's fuller as far as the bloodlust has stacked (none at none, all of it at three); a heavy chain hangs from its pommel to the axe reversed in your left hand; thrown, the axe goes out of your hand",
		f0 < 0.05 and f3 > 0.95 and hangs and thrown and (O.axe_mesh as Node3D).visible, [f0, f3, hangs, thrown])
	# the hellfire staff: its core bigger and its horns wider as it heats; sealed, the horns shut and the rune lock shows
	rm = mk.call("demon"); step.call(0.1); lk = rm.look; me = rm.me
	var S: Dictionary = lk.rigs.demon
	me.heat = 10.0; step.call(0.5); var c10: float = (S.core as Node3D).scale.x; var o10: float = ((S.horns as Array)[0] as Node3D).rotation.x
	me.heat = 90.0; step.call(0.5); var c90: float = (S.core as Node3D).scale.x; var o90: float = ((S.horns as Array)[0] as Node3D).rotation.x
	me.heat = 100.0; me.seal_t = float(Races.STAFF.seal); step.call(0.5); var shut: float = ((S.horns as Array)[0] as Node3D).rotation.x
	final_check("the art paper's hellfire staff: the ember core in its obsidian crown grows and its three horns open wider as the heat rises (white-hot past 80%); at 100% the horns close on the core and the red rune lock hangs about it",
		c90 > c10 + 0.3 and o90 > o10 + 0.15 and shut < 0.0 and (S.lock as Node3D).visible, [c10, c90, o10, o90, shut])
	# the rune dagger's parry: the rune hexagon before you
	me.seal_t = 0.0; me.heat = 0.0; step.call(0.1); me.parry_cd = 0.0; rm.press["parry"] = true; step.call(0.05)
	var dg: Dictionary = lk.daggers.demon
	final_check("the rune dagger's parry: the dagger turned in your left hand, its flat before you, a hexagon of runes flashing out",
		(dg.root as Node3D).visible and (dg.shield as Node3D).visible, [me.parry_t])
	# the bombs, flying as what they are
	me.bomb_kinds = ["oil", "gravity", "smoke"]; me.bombs = 3; var kinds := {}
	for i in 3: rm.press["bomb"] = true; step.call(1.0 / 60.0)
	for s: Dictionary in rm.kit.shots:
		if s.kind == "flask" and s.has("bomb_rig"): kinds[str(s.bomb)] = (s.bomb_rig as Dictionary)
	var flask_ok: bool = kinds.has("oil") and (kinds.oil as Dictionary).has("oil") and kinds.has("gravity") and ((kinds.gravity as Dictionary).spin as Array).size() == 3 and kinds.has("smoke")
	final_check("the three alchemy bombs fly as the paper draws them: the oil flask with its black oil and lit wick, the gravity sphere's three bronze rings round its black hole, the crystal smoke capsule",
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
	final_check("the bodies, as the paper's three views: each people at its own size (no longer one figure stretched), its side's colour on a cloak, sash or loincloth, the demon's bat wings and tail",
		sized and teams and wings, [sized, teams, wings])
	rm.look.clear(); Store.settings.realmMode = "solo"; Store.settings.realmRace = "elf"; gm.begin(1)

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
	final_check("6-A's road: from the camp in the wood to the sky altar, each way on shut by a seal of red light (the ruined gate's east way, the tower's door, its top floor's east door); the waypoints lead all the way; the stair round the tower's inside climbs to its top floor (24 m) with nothing overhead in the way and nobody walking off it into the well",
		seals_up and gate_shut and door_shut and top_shut and way.size() > 40 and int(sw.fell) == 0 and int(sw.stuck) == 0 and float(sw.top) > DemonRoad.T_TOP - 0.2 and Phys.PIT.y == DemonRoad.LAVA,
		[seals_up, gate_shut, door_shut, top_shut, way.size(), sw])
	# ---- the party ----
	var races: Array = party.map(func(f): return f.race)
	var party_ok: bool = races == Races.ORDER and DW.me and rm.me == DW and party.all(func(f): return f.alive and f.name == str(Races.R[f.race].name) and f.pos.distance_to(DemonRoad.CHECK[0]) < 4.0)
	var asleep: bool = md.demons().all(func(f): return not f.brain.get("awake", false))
	final_check("the party: one of each people in the peoples' order (the keys 1 to 4), you the one picked on the briefing (here the dwarf), all at the camp; the demons at their posts and asleep: 15 guards (12 at the gate, 3 on the bridge's landing), 4 snipers on their pillars, the lava beast, 6 tower defenders, Karnok on the balcony, Baal on the altar; ten comebacks for the party",
		party_ok and kinds == {"guard": 15, "sniper": 4, "beast": 1, "defender": 6, "karnok": 1, "baal": 1} and asleep and md.cp == 0 and md.revives == 10 and rm.all.size() == 32, [races, kinds, asleep])
	# ---- into another's shoes ----
	rm.press["switch"] = true; step.call(1.0 / 60.0)
	var sw1: bool = rm.me == OR and OR.me and not DW.me and not DW.body.is_empty() and OR.body.is_empty() and is_equal_approx(pl.max_hp, OR.max_hp) and pl.pos.distance_to(OR.pos) < 0.05 and is_equal_approx(pl.eye, OR.eye)
	rm.press["switch_0"] = true; step.call(1.0 / 60.0); var held_back := rm.me == OR   # (not again so soon)
	step.call(ModeRaid.SWITCH_CD); rm.press["switch_0"] = true; step.call(1.0 / 60.0)
	var sw2: bool = rm.me == EL and pl.air_max == 1 and is_equal_approx(pl.hp, EL.hp)
	DW.inv = 0.0; rm.slay(DW, null); step.call(ModeRaid.SWITCH_CD + 0.05); rm.press["switch"] = true; step.call(1.0 / 60.0)
	var sw3: bool = rm.me == OR   # (the dwarf down: passed over)
	final_check("Tab (or 1 to 4) puts you into another of the party's shoes: you see from where he stands, with his health, his height and his people's own jumps, and the one you were goes on by himself, seen again; not twice in half a second; one who is down is passed over",
		sw1 and held_back and sw2 and sw3, [sw1, held_back, sw2, sw3])
	# ---- falling and coming back ----
	var back0: bool = DW.back_t > ModeRaid.BACK - 1.0 and md.revives == 9 and md.deaths == 1
	step.call(ModeRaid.BACK + 0.2)
	var back1: bool = DW.alive and DW.pos.distance_to(DemonRoad.CHECK[0]) < 4.0 and md.revives == 9
	md.revives = 0; OR.inv = 0.0; rm.slay(OR, null)
	var none_left: bool = OR.back_t < 0.0 and rm.me == OR
	step.call(ModeRaid.AUTO_SWITCH + 0.1)
	var moved_on: bool = rm.me != OR and rm.me.alive and rm.me.me and md.outcome == ""
	final_check("the party's ten comebacks are shared: a fallen one is back at the last checkpoint 8 s later, one comeback the fewer; with none left he stays down, and if he was you, you are in the shoes of another still standing a moment later",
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
	final_check("the camp: its blessing circle (whoever steps in it does 15% more for a minute and a half), its supply crates (the weapon loaded and the bombs back), its rune altar (open beside it, not out on the road)",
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
	final_check("the ruined gate: its twelve guards wake as the party comes in; once they are down its seal lifts (the checkpoint moves on with the party) and whoever of the party stands is whole again, the fire on him out",
		woke == 12 and md.cleared.has(1) and gate_open and md.cp == 1 and is_equal_approx(EL.hp, EL.max_hp) and EL.burn_t <= 0.0, [woke, md.cleared, gate_open, md.cp, EL.hp])
	# ---- the lava ----
	var rev0 := md.revives
	put.call(DM, Vector3(0.0, DemonRoad.LAVA + 0.2, 20.0)); DM.inv = 2.0; step.call(0.1)
	final_check("whoever falls into the lava is done for, a comeback or not (not even the moments after coming back keep him)", not DM.alive and logged.call("down", "lava") >= 1 and md.revives == rev0 - 1, [DM.alive, md.revives])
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
	final_check("Karnok: the section's seal at the tower's door lifted with the bridge cleared; he wakes as the party comes into the tower (his bar up at the screen's top), and his two obsidian crystals in the well mend his shield 200 a second; only arcane and physical blows break them (fire does nothing to them); once both are broken his shield mends no more",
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
	final_check("…his chain javelin, met by the rune dagger held up (F), goes back into him: 450 whatever his armour, and a thousand off his shield (the rank counts these)",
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
	final_check("…at half his health he roars and comes down onto the stair's middle; his hook hauls one of the party to his feet and holds him, and 2.2 s later the axe falls on him (an end, whoever it is); 700 into him meanwhile (his chest's red core), or an alchemical bomb bursting on him, stops it and he reels",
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
	final_check("Karnok down: the top floor's east door opens and he leaves the corrupted core there: whoever takes it fills every one of the party's ultimates and gives each 400 shards, and the rune altar beside it wakes",
		md.cleared.has(3) and top_open and cored and altar_b, [md.cleared, top_open, cored, altar_b, shards0, shards1])
	# ---- Baal ----
	var B: Realm.Fighter = md.baal; var BB := B.brain
	for f: Realm.Fighter in party:
		if not f.alive: rm.back(f)
		put.call(f, DemonRoad.altar_point(150.0 + party.find(f) * 55.0, 14.0))
	step.call(0.3)
	var b_awake: bool = BB.get("awake", false) and md.boss_up == B and md.cp == 4
	final_check("6-A's lords show their names big as they wake (Game.boss_card): Karnok as the party comes into the tower, Baal as it comes up on to his altar, each once, each in his own colour",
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
	final_check("Baal: he wakes as the party comes up onto the altar; his fire barrier mends (80 a second) once he is left alone four seconds; his binding chains tie two of the party to the stakes at the edge: one broken in time sets its man free, the other drags his over into the lava",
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
	final_check("…his sulfur rifts crack four tenths of the floor (%d circles), none on the cooling circles; one of the others standing in one steps out to bare floor" % rifts.size(),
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
	final_check("…at 65% he spreads his wings and rises 15 m, three of the six pillars broken; the abyssal sun charges with four imps called and two violet cores on his wings: broken both, he crashes onto the floor and takes half as much again for five seconds; the altar's gravity circles throw you up at him meanwhile",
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
	final_check("…under his sun the orc of the others makes for the nearer gravity circle; thrown up, it carries him across at the nearer wing core, and that is what he strikes as he passes it (%.1f m from it at the nearest)" % nearest,
		to_pad and flung and struck_core and nearest < 6.0, [to_pad, orc_g, flung, struck_core, nearest])
	# the third phase: down, the rim falls, no cover; his furnace halves what mends
	B.hp = B.max_hp * 0.29; step.call(2.6)
	var phase3: bool = int(BB.phase) == 3 and R.rim_down and R.pillars.all(func(q): return not q.up)
	var near_f: Realm.Fighter = null
	for f: Realm.Fighter in party:
		if f.alive: near_f = f; break
	put.call(near_f, B.pos + Vector3(3.0, 0.0, 0.0)); near_f.hp = 50.0; near_f.burn_t = 0.0
	var healed := rm.heal(near_f, 40.0)
	final_check("…at 30% he comes down with a slam: the altar's rim falls into the lava (the floor 30% smaller) and the last pillars with it; about him the furnace burns, and what mends there mends half as much",
		phase3 and absf(healed - 20.0) < 0.01 and md.furnace(near_f), [phase3, R.rim_down, healed])
	# the eclipse of doom: at 10%, twelve seconds to bring him down; every blow twice; a bomb on him puts it off 2.5 s
	B.hp = B.max_hp * 0.09; step.call(1.0 / 60.0)
	var ecl: bool = str(BB.state) == "eclipse" and absf(float(BB.cast) - float(Fiends.BAAL.eclipse_t)) < 0.1 and is_equal_approx(fd.dmg_mul(you, B), 2.0)
	var c0 := float(BB.cast); kit.flask_burst({"bomb": "smoke", "by": you, "team": "us"}, B.pos + Vector3(1.0, 0.5, 0.0)); var delayed := float(BB.cast) - c0
	final_check("…at 10% the eclipse of doom: he kneels, twelve seconds to his end of you all; every blow on him counts twice, and an alchemical bomb bursting on him puts it off 2.5 s",
		ecl and absf(delayed - float(Fiends.BAAL.eclipse_bomb)) < 0.01, [ecl, BB.get("cast"), delayed])
	# the end: Baal down, the raid won; its rank; the stage cleared, the first win's bonus, the rank kept
	var m0 := int(Store.save.money)
	B.inv = 0.0; rm.slay(B, you); step.call(0.1)
	var won: bool = md.outcome == "won" and md.rank in ["S", "A", "B", "C"] and md.eclipse_kill >= 0.0
	step.call(ModeRaid.OVER + 0.2)
	final_check("Baal down: the raid is won and ranked (S to C); what he called goes with him; the stage is cleared (6-B opens next), the best time and the best rank kept, and a first win pays 300,000",
		won and gm.ended and gm.result == "clear" and Store.save.cleared.has(13) and Store.save.best.has("t13") and int(Store.save.best.get("r13", 0)) == int(ModeRaid.RANK_N[md.rank]) and Store.stage_open(16)
		and int(Store.save.money) - m0 == 150000 * Store.PAY and md.demons().filter(func(f): return f.alive).is_empty(), [won, md.rank, gm.result, Store.save.best, int(Store.save.money) - m0])
	# ---- the rank, by the paper's Normal ----
	var rk := func(clock: float, deaths: int, parries: int, cores: bool, ecl_t: float) -> String:
		md.clock = clock; md.deaths = deaths; md.parries = parries; md.cores_first = cores; md.eclipse_t0 = 1.0; md.eclipse_kill = ecl_t
		return md.rank_now()
	var ranks := [rk.call(700.0, 2, 2, true, 9.0), rk.call(700.0, 2, 1, true, 7.0), rk.call(950.0, 5, 0, false, 8.0), rk.call(950.0, 5, 0, false, 8.5), rk.call(1190.0, 9, 0, false, 11.0), rk.call(1210.0, 0, 3, true, 1.0), rk.call(900.0, 10, 3, true, 1.0)]
	final_check("the rank (the paper's Normal): S within 12 minutes and 2 falls with two javelins turned back and the first sun's cores broken; A within 16 minutes and 5 falls with the eclipse stopped in 8 s; B within 20 minutes and 9 falls; C otherwise",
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
	final_check("the eclipse completed: the tower's top is gone and the party with it, no comebacks left: the raid is lost",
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
	final_check("6-A's screen: the party's four at the top (no five-a-side roster), the comebacks and the clock, the section's name and what it asks of you; fallen, it says when and where you are back and that Tab puts you into another; on a touch screen a 교대 button beside the others, clear of them (not in the other battles)",
		hud_ok and line.contains("다시 일어납니다") and line.contains("Tab") and tb.has("switch") and str(tb.switch[2]) == "교대" and apart.call(tb) and tb_short.has("switch") and apart.call(tb_short) and not plain_tb.has("switch"), [hud_ok, line, tb.keys()])
	var tm := TacMap.new(); tm.game = gm; tm.cam = cam; tm.f_mono = SystemFont.new(); tm.f_bold = SystemFont.new(); tm.setup(13)
	var rc := MapRec.new(); tm.draw(rc, Vector2(600, 600)); var lg: Array = tm.legend(true).map(func(it): return str(it[1]))
	var a_w := TacMap.road_at(Vector2.ZERO, 600.0 / (TacMap.ROAD_W + 2.0 * TacMap.PAD), -100.0, 0.0); var a_e := TacMap.road_at(Vector2.ZERO, 600.0 / (TacMap.ROAD_W + 2.0 * TacMap.PAD), 100.0, 0.0)
	final_check("its map: the road folded once as 6-1's (the west half the upper band), the five parts of the way named, the checkpoints and the lords marked, the party and the demons; the legend says what the camp's things, the seals and the altar's circles are",
		a_w.y < a_e.y and ["숲속 캠프", "무너진 외성문", "용암 사슬 다리", "마탑", "심연의 제단", "N ↑", "20m", "카르녹", "바알"].all(func(t): return rc.texts.has(t)) and rc.circles.size() > 30
		and ["파티 (나머지 셋)", "악마", "거점 · 쓰러지면 여기서", "보급 상자", "붉은 선 · 아직 닫힌 봉인", "냉각진 · 화상 해제", "중력진 · 위로 솟구침"].all(func(t): return lg.has(t)), [rc.texts.size(), lg])
	var snd_bad := []; var snd_used := {}; var re := RegEx.new(); re.compile("\"(rd_[a-z_]*[a-z])\"")
	for path: String in ["res://scripts/fiends.gd", "res://scripts/mode_raid.gd", "res://scripts/realmkit.gd"]:
		for ln: String in FileAccess.get_file_as_string(path).split("\n"):
			if ln.find("Snd.") < 0: continue
			for m9: RegExMatch in re.search_all(ln):
				snd_used[m9.get_string(1)] = true
				if not ResourceLoader.exists("res://sounds/%s.wav" % m9.get_string(1)): snd_bad.push_back(m9.get_string(1))
	final_check("every sound 6-A plays is there (made by tools/make_sounds.py): the switch, the checkpoint, the camp, the lava, the seals, the lords coming and going, their javelins, chains, hooks and axes, the waves of fire, the rifts, the meteors, the sun and the eclipse", snd_bad.is_empty() and snd_used.size() >= 45, [snd_bad, snd_used.size()])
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
	final_check("6-A's briefing: the one of the party you start as and your bomb to pick, no modes; it says the others are played for you and that Tab switches, the road's five parts, the shared comebacks, the lords' tricks and the ranks, and the first win's bonus",
		Races.ORDER.all(func(r): return picks.has(r)) and Races.BOMBS.all(func(b): return picks.has(b)) and not picks.has("solo") and title == "타락한 마탑의 진격로 · 타락한 마탑 토벌전"
		and gear.contains("악마로 시작") and gear.contains("Tab") and note.contains("공유 부활 10회") and note.contains("등급 S") and note.contains("첫 승리 보너스"), [picks, title, gear])
	gm.begin(1)
