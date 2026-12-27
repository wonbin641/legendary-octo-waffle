class_name Mates
extends RefCounted
## The two airmen you bring out of the headquarters in 최종장2 (1.110.0): the medic, who comes to you when you are badly hurt, and the
## signaller, who calls out where theirs are and starts the radar again. They are men as Skirmish knows them (Skirmish.Man), on your
## side: they keep by you, take cover and shoot; what they hit is thrown for with dice, so that the fight stays yours to win. They
## cannot die: struck too often, one kneels out of the fight for a while.

const NAMES := ["의무병", "통신병"]
const NEAR := 13.0; const FAR := 22.0    # m: farther from you than this, they come after you; and while they have somebody to shoot at
const AID := 260.0; const AID_AT := 0.42; const AID_CD := [26.0, 40.0]     # the medic: what he gives back; below how much of your health; s between (easy, hard)
const HIT := [0.30, 0.17]                # how often one of their rounds strikes: near, at fifty metres
const TELL := 2.6                        # s one of theirs stays marked after they have seen him

var as_: Assault; var sk: Skirmish; var men: Array[Pal] = []; var sq: Skirmish.Squad; var state := "wait"; var root: Node3D; var aid_cd := 6.0; var marked := {}; var tell_t := 0.0
var spots: Array = [Vector2(-80.4, 130.85), Vector2(-77.8, 130.95)]          # where they wait, in the situation room: down behind the desks
const BOX := Vector2(143.6, 32.72)       # before the switch box on the radar's front wall (tools/field/works.py, radar)

func setup(a: Assault) -> void:
	as_ = a; sk = a.sk; root = Node3D.new(); root.name = "Mates"; a.fd.G.add_child(root); sq = Skirmish.Squad.new(); sq.w = sk; sq.ours = true; sq.mode = "fight"; sq.name = "ours"; sq.r = NEAR + 5.0; sk.ours = sq
	for i in 2:
		var e := Enemies.Foe.new(); e.type = "airman"; e.T = Skirmish.OURS; e.g = Node3D.new(); e.g.rotation_order = EULER_ORDER_YXZ; root.add_child(e.g); e.pos = Vector3(spots[i].x, 0.3, spots[i].y); e.R = 0.34; e.H = 1.8; e.scale = 1.0; e.hp = Skirmish.OURS.hp; e.max_hp = e.hp; e.speed = Skirmish.OURS.speed; e.alive = true; e.awake = true; e.alert = true; e.yaw = PI; e.para = true
		e.el = TrooperArt.make(e.g, "airman", sk.en.fx, e); var m := Pal.new(); m.ms = self; m.role = i; m.us = true; m.setup(sk, e, Skirmish.OURS); m.sq = sq; m.no = i; sq.men.push_back(m); men.push_back(m)
func clear() -> void:
	for m in men: m.over()
	men.clear(); marked.clear(); if root != null: root.queue_free(); root = null
	if sq != null: sq.men.clear(); sq.w = null; sq = null
	sk = null; as_ = null
func with_you() -> bool: return state == "with"
func wait() -> void:
	state = "wait"
	for m in men: m.go("wait")
## at your side from the start (a run begun from a later goal)
func join(p: Vector3) -> void:
	state = "with"
	for i in men.size(): var q := sk.ways.open_at(Vector2(p.x + (3.0 if i == 0 else -3.0), p.z + 2.0)); men[i].e.pos = Vector3(q.x, Covers.foot(q), q.y); men[i].go("open")
func start_radar() -> void: men[1].job = BOX
## it runs: he takes up his rifle and comes after you
func end_radar() -> void:
	men[1].job = Vector2.INF; if men[1].st == "work_": men[1].go("open")
## the two among the chips by your health (Hud._items): whether the medic can help again, who is down and for how long
func chips() -> Array:
	if state != "with" or men.size() < 2: return []
	var out := []
	for m in men:
		if m.st == "down": out.push_back(["%s 쓰러짐 %d초" % [NAMES[m.role], ceili(maxf(0.0, Pal.DOWN_T - m.t))], "low"])
		elif m.role == 0: out.push_back(["의무병 준비" if aid_cd <= 0.0 else "의무병 %d초" % ceili(aid_cd), "jet" if aid_cd <= 0.0 else ""])
		else: out.push_back(["통신병" + (" 작업 중" if m.st == "work_" else ""), ""])
	return out

func update(dt: float) -> void:
	if sk == null: return
	aid_cd -= dt; var cam: Camera3D = sk.en.cam; var c := cam.global_transform if cam != null else Transform3D.IDENTITY
	if state == "wait":
		var p := sk.player.pos; if not as_.film and Vector2(p.x - spots[0].x, p.z - spots[0].y).length() < 6.5 and Phys.line_of_sight(sk.eye_of(sk.player), men[0].e.pos + Vector3(0, 1.0, 0)) and (sk.co == null or sk.co.frees()): set_free()
	var told: bool = sk.co != null and sk.co.c.live and not sk.co.leads and not sk.co.c.ended      # (협동: they think on the host's copy, and are shown here)
	for m in men:
		m.e.dist = m.e.pos.distance_to(sk.player.pos)
		if told: sk.co.show_mate(m, dt)
		else: m.step(dt)
		m.e.g.position = m.e.pos; m.e.g.rotation.y = m.e.yaw; m.rig.sync(dt, c)
	for k in marked.keys(): marked[k] -= dt; if marked[k] <= 0.0 or not k.alive: marked.erase(k)
## somebody has come for them: they are with you from now on
func set_free() -> void:
	state = "with"
	for m in men: m.go("open"); m.seek_t = 0.6 + 0.5 * m.role
	as_.game.say_feed("의무병과 통신병이 합류했습니다"); if sk.co == null or sk.co.leads: sk.bark(men[0], "살았다! 같이 싸우겠습니다!", 2.6, true)
## the medic has put a dressing on you
func dressed() -> void:
	var p := sk.player; if sk.co == null or not sk.co.off(): p.hp = minf(p.max_hp, p.hp + AID)
	Snd.play("pickup_hp"); as_.game.say_feed("의무병이 치료했습니다 · 체력 +%d" % int(AID))

class Pal extends Skirmish.Man:
	var ms: Mates; var role := 0; var job := Vector2.INF; var follow_t := 0.0; var aid_t := -1.0; var hp_t := 0.0; var laid := false
	func over() -> void: ms = null; super.over()
	func step(dt: float) -> void:
		if st == "wait": t += dt; rig.knee = true; rig.aims = false; _turn(atan2(w.player.pos.x - e.pos.x, w.player.pos.z - e.pos.z), 2.0, dt); return
		if shown: shown = false; mark_t = 0.0; seek_t = 0.0      # (협동: the end has come, and they are nobody's to tell of)
		follow_t -= dt; hp_t += dt; if hp_t > 5.0: e.hp = minf(e.max_hp, e.hp + dt * 40.0)
		if role == 0 and st != "down" and st != "aid": _aid()
		if st == "aid": _help(dt)
		elif st == "work_": _turn(PI, 7.0, dt)
		elif job.is_finite() and st in ["open", "low", "up"] and not asked and p2().distance_to(job) > 0.6: _leave(); _ask(job, "work")
		elif not job.is_finite() and st in ["open", "low", "up"] and not asked and follow_t <= 0.0 and p2().distance_to(_you()) > (FAR if sees else NEAR): follow_t = R.randf_range(0.5, 1.0); _after()
		elif st == "run" and then == "open" and sees and t > 0.6 and p2().distance_to(_you()) < NEAR + 4.0: way = PackedVector2Array(); go("open"); seek_t = R.randf_range(2.4, 3.6); shows = 2; left = 0; rest = 0.0; react = _ready() * 0.7      # (on his way after you, and one of theirs before him: down on a knee)
		if st == "open" and sees and shows > 0: seek_t = maxf(seek_t, 0.3)      # (first what he has come to shoot, then something to hide behind)
		if sees and foe is Skirmish.Man and (foe as Skirmish.Man).e != null: ms.marked[(foe as Skirmish.Man).e] = TELL
		super.step(dt); if role == 1 and st != "work_": _round(ms.men[0].e.pos, 0.8, dt)
	func _you() -> Vector2: var p := w.led().pos; return Vector2(p.x, p.z)
	## after you: to a place to hide by you if somebody is about, else a few steps behind you, each on his own side
	func _after() -> void:
		var y := w.led().yaw; var b := Vector2(sin(y), cos(y)); var q := _you() + b * 4.5 + b.orthogonal() * (3.2 if role == 0 else -3.2); var c := w.ways.near(q.x, q.y, 4); if c.x < 0: return
		if lost < 6.0 or idle > 1:      # (one he can see them from: behind the others he would be no use to you)
			var k := w.covers.best(self, w.led().pos, at, 9.0, clampf(off(), 8.0, 40.0), 5.0, 70.0, R, 0, sq.within)
			if not k.is_empty() and k[2] and k[0] != spot: idle = 0; to_spot = k[0]; to_how = k[1]; w.covers.take(to_spot, self); _ask(w.covers.at[to_spot], "low"); return
		_leave(); _ask(Vector2(FieldWays._m(c.x), FieldWays._m(c.y)), "open")
	## he has stood up twice and seen nobody: somewhere else by you, or down on a knee in the open
	func _shift() -> bool:
		if follow_t > 0.0 or w.men.is_empty(): return false
		follow_t = R.randf_range(1.0, 1.6); _after(); return asked
	func _there() -> void:
		var th := then; super._there(); if th == "work": go("work_")
	var care: Player = null      # whom he goes to: you (협동: whoever of us has least left)
	func _aid() -> void:
		if ms.aid_cd > 0.0: return
		var p := w.player if w.co == null else w.co.worst(self); if p == null or p.hp <= 0.0 or (w.co == null and (p.hp > p.max_hp * AID_AT or p2().distance_to(_you()) > 30.0)): return
		care = p; go("aid"); aid_t = -1.0; _leave(); w.bark(self, "의무병 갑니다!", 1.6, true); way = PackedVector2Array(); follow_t = 0.0
	## to your side, whatever is about, and a dressing on
	func _help(dt: float) -> void:
		var p := care; var d := p2().distance_to(Vector2(p.pos.x, p.pos.z)); if p.hp <= 0.0 or (p.hp / p.max_hp if w.co == null else w.co.part_of(p)) > 0.8 or t > 14.0: go("open"); return
		if d > 2.4 and aid_t < 0.0:
			if follow_t <= 0.0: follow_t = 0.45; way = w.ways.find(e.pos, p.pos); wi = 0
			if wi < way.size():
				var to := way[wi] - p2(); if to.length() < 0.5: wi += 1
				else: _walk(to.normalized() * 6.4, dt); _turn(atan2(to.x, to.y), 11.0, dt)
			return
		if aid_t < 0.0: aid_t = 0.0
		aid_t += dt; _turn(atan2(p.pos.x - e.pos.x, p.pos.z - e.pos.z), 8.0, dt); if d > 5.0: aid_t = -1.0
		if aid_t >= 1.5:
			ms.aid_cd = AID_CD[1 if w.hard else 0]; if w.co == null or not w.co.heals(p): ms.dressed()
			go("open"); seek_t = 0.0
	func tell() -> void:
		super.tell()
		if st == "aid": rig.aims = false; rig.knee = aid_t >= 0.0; rig.act = "work" if aid_t >= 0.0 else ""
		elif st == "work_": rig.aims = false; rig.knee = false; rig.act = "work"
	func _mine(from: Vector3, aim: Vector3, d: float) -> void:
		var m := foe as Skirmish.Man; var head := m != null and not Phys.line_of_sight(from, m.chest()); if head: aim = m.eye()      # (only his head shows: a smaller mark)
		var hit := m != null and sees and chance(lerpf(HIT[0], HIT[1], clampf((d - 8.0) / 42.0, 0.0, 1.0)) * (0.6 if head else 1.0)); var to := aim if hit else aim + Vector3(R.randf_range(-1.0, 1.0), R.randf_range(-0.5, 0.9), R.randf_range(-1.0, 1.0)) * (0.5 + d * 0.02)
		w.proj.bullet(from, to, 120.0, 0.0, 0.02, "us"); rig.shot(); Snd.play(Skirmish.OURS.snd, 0.8, e.pos)
		if hit and m.e.alive:
			w.en.fate = w.co != null      # (협동: the host's copy throws the dice, and tells what they came to)
			w.en.damage(m.e, Skirmish.OURS.dmg * (1.0 if w.hard else 1.4), m.chest(), (m.chest() - from).normalized(), false, true); w.en.fate = false
	func mate_hurt(dmg: float) -> void:
		if w.co != null and w.co.mate_struck(role, dmg): return
		hp_t = 0.0; e.hp -= dmg * 2.0; if e.hp <= 0.0 and st != "down": e.hp = 1.0; _leave(); way = PackedVector2Array(); go("down"); w.bark(self, "맞았다! 잠깐만!", 2.0, true)
	const DOWN_T := 9.0
	func _down_(_dt: float) -> void: if t > DOWN_T: e.hp = e.max_hp; go("open" if ms.with_you() else "wait"); seek_t = 0.0      # (1.114.0: struck before anybody came for them, he waits on where he was)
