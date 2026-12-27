extends "res://tests/studio/studio.gd"
## 촬영소 (1.111.0): when is there something to see? One stage and seed played without a picture for --span=60 seconds; each second
## it is written down who fell, how many sculpted ones are within 20 m and whether a boss is near, and each six seconds get
## points. The best of them, no two over one another: FIND stage=2 seed=3 from=34 kills=5 near=12 boss=0 score=41
const SPAN := 6
func _ready() -> void:
	Store.ephemeral = true; Cloud.mute(); _options()
	main = load("res://main.tscn").instantiate(); add_child(main); await get_tree().process_frame
	_begin(); var by: Array = []; var before := 0
	for sec in int(o.get("span", 60)):
		for i in 60: _before(STEP); main._process(STEP)
		if main.state != "playing" and main.state != "cutscene": break
		var near := 0; var close := 0; var box := 0; var boss := 0
		if main.game.rm != null: near = main.game.rm.all.filter(func(f): return f.alive and not f.me and f.pos.distance_to(rig.me()) < 16.0).size()
		else:
			for e in main.enemies.list:
				var d: float = e.pos.distance_to(main.player.pos)
				if not e.alive or d > 30.0: continue
				var art: bool = Cams.sculpted(e)
				if art and d < 20.0: near += 1
				if art and d < 9.0: close += 1
				if not art and d < 8.0: box += 1
				if e.boss or e == main.game.mid: boss = 1
		var fell: int = main.game.kills if main.game.rm == null else main.game.rm.all.reduce(func(a, f): return a + f.deaths, 0)
		by.push_back({"kills": fell - before, "near": near, "close": close, "box": box, "boss": boss}); before = fell
	var got: Array = []
	for at in by.size() - SPAN + 1:
		var q := {"from": at, "kills": 0, "near": 0, "close": 0, "box": 0, "boss": 0}
		for s in SPAN: q.kills += by[at + s].kills; for k in ["near", "close", "box", "boss"]: q[k] = maxi(q[k], by[at + s][k])
		q.score = q.kills * 5 + mini(q.near, 15) + mini(q.close, 8) * 2 + q.boss * 8 - q.box * 6; got.push_back(q)
	got.sort_custom(func(a, b): return a.score > b.score); var told_: Array = []
	for q: Dictionary in got:
		if told_.size() >= 5 or told_.any(func(p): return absi(p.from - q.from) < SPAN): continue
		told_.push_back(q); print("FIND stage=%s seed=%s from=%d kills=%d near=%d boss=%d score=%d" % [o.stage, o.seed, q.from, q.kills, q.near, q.boss, q.score])
	get_tree().quit()
