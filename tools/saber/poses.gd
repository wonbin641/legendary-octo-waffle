extends Node
## Every bone of a light-saber man of 1-2 in the game, in each stance and cut his coat is to be learnt in (learn.py), his sleeves
## come to rest: godot --headless --path godot ../tools/saber/poses.tscn -- <folder> saber|saber2  ->  <folder>/pose_<which>.json
const DT := 1.0 / 60.0
var e; var el; var rows_ := []; var force := ""; var ids := [0, 0]; var near := 9.0; var home := Vector3.ZERO
func _ready() -> void:
	var A := OS.get_cmdline_user_args(); Store.ephemeral = true; Cloud.mute(); var main = load("res://main.tscn").instantiate(); add_child(main)
	for i in 3: await get_tree().process_frame
	Store.save = Store.save0(); Store.settings.god = true; Store.settings.dev = true; main.command("start 5")
	for i in 6: await get_tree().process_frame
	main.state = "posing"
	for q in main.enemies.list:
		if q.el != null and q.kit == A[1]: e = q; break
	if e == null: e = main.enemies.spawn("thug", 0.0, 0.0, {"kit": A[1]}); e.awake = true   # (1.107.0: nobody in 1-2 has one blade alone any more)
	el = e.el; home = e.pos; el._afresh(); el.last = e.pos; stand(false); go(1.5); say("idle"); stand(true); e.swing_cd = 9.0; go(1.5); say("guard"); go(1.5, 4.3)
	for i in 4: go(SaberArt.stride(4.3) / 4.3 / 4.0, 4.3); say("run%d" % i)
	if A[1] == "saber":
		for k in ["kesa", "gyaku", "chop", "flatR", "flatL"]:
			force = k; stand(true); go(1.0); e.swing_t = 0.0; e.swing_cd = 0.36; near = 1.35; var j := 0; var t := 0.0
			while not (el.cut[0].on and el.cut[0].c < -0.1) and t < 3.0: step(0.0, true); t += DT
			for c in [-0.25, -0.08, 0.0, 0.10, 0.25, 0.32]:
				while el.cut[0].c < c - 0.004 and t < 3.0: step(0.0, true); t += DT
				say("%s%d" % [k, j]); j += 1
			e.swing_cd = 9.0; near = 9.0; go(1.2)
	var f := FileAccess.open("%s/pose_%s.json" % [A[0], A[1]], FileAccess.WRITE); f.store_string(JSON.stringify(rows_)); f.close(); print("saved ", rows_.map(func(q): return q.name)); get_tree().quit()
func stand(aims: bool) -> void: e.alert = aims; e.state = "engage" if aims else "move"
func go(t: float, v := 0.0) -> void:
	for i in int(round(t / DT)): step(v, false)
## one step of him as Enemies has him go and swing, his cuts all of one kind
func step(v: float, fights: bool) -> void:
	for k in 2:
		var q = el.cut[k]
		if force != "" and q.id != ids[k]: ids[k] = q.id; var l: float = -q.c; var m: Array = SaberArt._t[force]; q.kind = force; q.o = m[0]; q.n = m[1]; q.t0 = m[2]; q.t1 = q.t0 + (q.n - 1) / 60.0; q.c = maxf(q.t0, -l)
	(e.g.get_parent() as Enemies).player.pos = e.pos + Vector3(sin(e.yaw), 0, cos(e.yaw)) * (near if fights else 6.0)   # (you, before him)
	if fights:
		e.swing_cd -= DT
		if e.swing_t > 0.0: e.swing_t -= DT
		elif e.swing_cd <= 0.0: e.swing_t = 0.28; e.swing_cd = 1.25
	e.pos += Vector3(sin(e.yaw), 0, cos(e.yaw)) * v * DT; e.g.position = e.pos; el.sync(DT, Transform3D(Basis.IDENTITY, e.pos + Vector3(sin(e.yaw) * 6.0, 1.65, cos(e.yaw) * 6.0)).looking_at(e.pos + Vector3(0, 1.4, 0)))
func say(nm: String) -> void:
	for i in 90: el._arms(DT); el._sleeves(DT)
	var row := {"name": nm, "P": [], "G": []}
	for b in SaberArt.NB: var p: Vector3 = el.P[b]; var g: Basis = el.G[b]; row.P.append([p.x, p.y, p.z]); row.G.append([g.x.x, g.y.x, g.z.x, g.x.y, g.y.y, g.z.y, g.x.z, g.y.z, g.z.z])
	rows_.append(row)
