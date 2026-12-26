class_name GuideToys
extends GuideRules
## The giant's wife on stage 5's toy room (Guide): the soldiers' grenades and the robots' missiles, a robot coming at you, and who to
## shoot first: the wind-up robots, whose battery makes the toys about them shoot faster, and their key, at their back.

const LINES := {
	"start": "제가 귓속에 있어요. 같이 가요", "missile": "미사일이에요! 달리세요!", "ram": "옆으로 비키세요!",
	"key": "로봇은 등의 태엽이 약해요", "robot": "로봇부터 쏘세요. 다른 장난감이 빨라져요", "sniper": "높은 데 저격병이 있어요. 먼저 쏘세요",
	"hidden": "투명한 군인이에요. 보일 때 쏘세요", "wall": "벽 뒤에 숨었어요. 옆으로 돌아가세요", "brick": "블록 인형은 쉬면 나아요. 몰아치세요",
}

func hello() -> void: G.order("start", LINES.start, 3.0, {"every": INF})
func quick(_dt: float) -> void:
	if g.proj == null: return
	var B: Array = []; var on := false; var soon := false; var left := INF
	for p: Dictionary in g.proj.list:
		if str(p.get("team", "them")) == "us": continue
		if p.kind == "egren" and p.has("ring") and float(p.fuse) < 1.9:
			var at: Vector3 = p.pos; var r := float(p.get("radius", 5.5)); B.push_back([at, r]); if flat(at, you.pos) < r + 0.3 and absf(at.y - you.pos.y) < 3.0: on = true; left = minf(left, float(p.fuse))
		elif p.kind == "pod" and p.chase is Player and float(p.age) > float(p.T) * 0.35 and flat(p.target, you.pos) < float(p.radius) + 1.0: soon = true
	if on:
		if G.waits("dodge", Guide.URGENT) or not G.may(8.0): G._seen["dodge"] = G.clock
		else: G.order("dodge", aside(func(q: Vector3) -> bool: return B.any(func(b: Array) -> bool: return flat(b[0], q) < float(b[1]) + 0.4), 6.6, left), 8.0, {"urgent": true})
	elif soon: G.order("missile", LINES.missile, 7.0, {"urgent": true, "every": 6.0})
	for e in g.enemies.list:   # (a robot at speed, right at you)
		if e.type != "rc" or not e.alive or e.dist > 11.0 or absf(float(e.k.get("v", 0.0))) < 6.0: continue
		var d := Vector2(you.pos.x - e.pos.x, you.pos.z - e.pos.z).normalized(); if Vector2(sin(e.yaw), cos(e.yaw)).dot(d) > 0.93: G.order("ram", LINES.ram, 7.5, {"urgent": true, "every": 6.0, "foe": e}); break

func slow(_dt: float) -> void:
	var T := g.enemies.toys
	var r := of("rc", 30.0)
	if r != null and r.los:
		var back := Vector2(sin(r.yaw), cos(r.yaw)).dot(Vector2(you.pos.x - r.pos.x, you.pos.z - r.pos.z).normalized()) < -0.3
		G.order("key" if back else "robot", LINES.key if back else LINES.robot, 2.6 if back else 2.4, {"foe": r, "every": 28.0})
	var s := near(func(e: Enemies.Foe) -> bool: return e.type == "soldier" and str(e.k.get("role", "")) == "sniper" and e.alert and e.los, 60.0)
	if s != null and s.dist > 18.0 and you.since_hurt < 4.0: G.order("sniper", LINES.sniper, 3.0, {"foe": s, "every": 24.0})
	var c := near(func(e: Enemies.Foe) -> bool: return e.type == "soldier" and T.camo(e) and e.alert, 24.0)
	if c != null: G.order("hidden", LINES.hidden, 2.2, {"foe": c, "every": 30.0})
	var b := of("brick", 20.0)
	if b != null and b.alert:
		if b.hp < b.max_hp * 0.6 and b.los: G.order("brick", LINES.brick, 1.8, {"foe": b, "every": 40.0})
		elif not b.los and float(b.k.get("wall_cd", 0.0)) > 0.0 and Phys.line_of_sight(you.pos + Vector3(0, 3.2, 0), b.pos + Vector3(0, 3.2, 0)) and absf(b.pos.y - you.pos.y) < 1.5: G.order("wall", LINES.wall, 2.0, {"foe": b, "every": 30.0})
