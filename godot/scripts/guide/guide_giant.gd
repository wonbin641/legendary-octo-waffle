class_name GuideGiant
extends GuideRules
## The giant's wife on the giant himself (5-2, Guide): he is her husband, and she knows him. When to jump over the shock his blows send
## along the floor (as it comes, not before), which way out of the marks on it, up on to a sponge as he lets the bath out, when his
## arms stop your shots and when they are thrown apart, and which arm or leg to finish (at half of it, it is gone).

const LINES := {
	"start": "제 남편이에요. 부디 멈춰 주세요", "jump": "지금 뛰세요!", "sponge": "스펀지 위로 올라가세요!", "stay": "물이 빠질 때까지 그대로 계세요", "rain": "멈추지 말고 달리세요!",
	"guard": "몸통은 막혀요. 팔을 쏘세요", "open": "지금이에요! 가슴을 쏘세요!", "out": "나가세요! 번개가 뚫어요!",
	"leg": "다리부터 쏘세요. 걸음이 느려져요", "next": "다음은 %s예요. 여기를 쏘세요", "almost": "%s가 거의 부서졌어요. 더 쏘세요", "bare": "이제 못 막아요. 가슴과 머리예요", "kneel": "무릎을 꿇었어요. 머리까지 닿아요",
	"far": "너무 가까워요. 밟히기 쉬워요", "flop": "몸을 던질 거예요. 옆으로 도세요",
	"half": "약의 힘이 빠지고 있어요. 조금만 더요", "fell": "고마워요. 드디어 멈췄어요",
}
const OUT_ := 3.4                 # so long under cover: his lightning comes through at GiantMind.HID
var _fell := false

func boss() -> GiantBoss: return GiantBoss.me
## where to aim for one of his arms or legs, as he moves
func limb(i: int) -> Callable: return func() -> Vector3: return boss()._edge(i, 0.45) if boss() != null else Vector3.INF
func chest() -> Callable: return func() -> Vector3: return GiantBoss.middle(boss().e) if boss() != null else Vector3.INF
## "%s가" with 이 after a name that ends in a consonant (왼팔이), and 이에요 for 예요
static func josa(line: String, i: int) -> String:
	var w: String = GiantBoss.NAMES[i]; return (line.replace("%s가", "%s이").replace("%s예요", "%s이에요") if i < 2 else line) % w

func quick(_dt: float) -> void:
	var b := boss(); if b == null or b.dead: return
	var p := you.pos; var S := b.storm
	if S.flooded() and S.water < S.dry_t + GiantStorm.LIVE - 0.4:   # the bath over the floor, and the current to come through it
		if GiantStorm.wet(p) or p.y < 0.6: G.order("sponge", LINES.sponge, 9.2, {"urgent": true, "every": 3.0, "at": _sponge()})
	var wet_ := not b.mind.rain.is_empty()   # (his lightning, one stroke after another, a third of them where you are: no one way out of it, but to run on)
	if wet_: G.order("rain", LINES.rain, 8.8, {"urgent": true, "every": 4.0})
	var M: Array = S.marks.filter(func(m: Dictionary) -> bool: return bool(m.on) and float(m.d) - float(m.t) < 2.4 and not (wet_ and int(m.k) == 0 and float(m.x) < 3.5))
	var on := M.any(func(m: Dictionary) -> bool: return GiantStorm.on_mark(m, p, 0.5)); var hop := _ring(b)
	if hop > 0.0: G.order("jump" if hop > 8.5 else "hop", LINES.jump, hop, {"urgent": true, "every": 1.6})
	if on:
		if G.waits("dodge", 2.0, false): G._seen["dodge"] = G.clock
		else:
			var left := INF; for m: Dictionary in M: if GiantStorm.on_mark(m, p, 0.5): left = minf(left, float(m.d) - float(m.t))
			G.order("dodge", aside(func(q: Vector3) -> bool: return M.any(func(m: Dictionary) -> bool: return GiantStorm.on_mark(m, q, 0.7) or _along(m, q)), 9.0, left), 8.7, {"urgent": true, "every": 2.0})
	if b.mind.hid_t > OUT_: G.order("out", LINES.out, 7.0, {"urgent": true, "every": 5.0})
	if b.bare_t > 1.0 and b.arms() > 0: G.order("open", LINES.open, 5.0, {"urgent": true, "every": 7.0, "at": chest(), "danger": false})

## in the line of his charge past the end of it: he comes to stand there (out of that one it is to a side, never on ahead of him)
static func _along(m: Dictionary, q: Vector3) -> bool: var d := q - (m.at as Vector3); return int(m.k) == 1 and absf(d.x * cos(m.yaw) - d.z * sin(m.yaw)) < float(m.x) + 0.7
## a shock along the floor about to be under you: one that runs, or the one that sets out as his blow lands (over that one you are before you
## see it), or as he sets his foot down near you: how much it matters, 0 for none
func _ring(b: GiantBoss) -> float:
	var p := you.pos; var under := func(at: Vector3) -> bool: return p.y - at.y < GiantStorm.HOP and Phys.line_of_sight(at + Vector3(0, 0.6, 0), p + Vector3(0, 0.6, 0))
	var best := 0.0
	for w in b.storm.waves: if not w.hit and float(w.dmg) > 0.0 and ring(w.at, w.r, w.v, float(w.to) + GiantStorm.WAVE) and under.call(w.at): best = maxf(best, 9.0 if str(w.why) != "step" else 8.2)
	if not b.mind.act.is_empty():
		for ev: Array in b.mind.act.ev:
			var soon := float(ev[0]) - b.mv.t; if soon <= 0.0 or soon > JUMP: continue
			var q := b.mind.ring_of(ev); if q.is_empty(): continue
			if ring(q[0], q[1], q[3], float(q[2]) + GiantStorm.WAVE, soon, _halt(b, soon)) and under.call(q[0]): return 9.0
	if best == 0.0:
		for m: Dictionary in b.storm.marks:
			var soon := float(m.d) - float(m.t); if not m.has("step") or not m.on or soon <= 0.0 or soon > JUMP: continue
			if ring(m.at, GiantBoss.STEP[0], GiantBoss.STEP[2], float(GiantBoss.STEP[1]) + GiantStorm.WAVE, soon, _halt(b, soon)) and under.call(m.at): return 8.2
	return best
## running out of his marks you stop once you are well out of them: where that is, or how far you will have come in `soon` seconds; INF: you
## are in none of them, nor just out of one
func _halt(b: GiantBoss, soon: float) -> Vector3:
	var p := you.pos; var v := Vector3(you.vel.x, 0, you.vel.z); var t := 0.0
	var hit := func(q: Vector3, more: float) -> bool: return b.storm.marks.any(func(m: Dictionary) -> bool: return bool(m.on) and GiantStorm.on_mark(m, q, more))
	if not hit.call(p, 1.5): return Vector3.INF
	while t < soon and hit.call(p + v * t, 0.8): t += 0.05
	return p + v * minf(t, soon)

func slow(_dt: float) -> void:
	var b := boss(); if b == null: return
	if b.dead:
		if not _fell: _fell = true; Guide.tell(LINES.fell, {"key": "fell"})
		return
	if b.mind.stage < 2: return
	G.order("start", LINES.start, 9.0, {"every": INF})
	if b.storm.flooded() and not GiantStorm.wet(you.pos) and b.storm.water < b.storm.dry_t + GiantStorm.LIVE: G.order("stay", LINES.stay, 6.0, {"every": 20.0})
	if b.raised and b.stop_t < 1.2 and b.arms() > 0: var a := _arm(b); G.order("guard", LINES.guard, 5.0, {"every": 12.0, "at": limb(a)})
	var near_ := -1; var least := 0.17   # a limb with little to go
	for i in 4:
		if b.lost[i] or b.spent[i]: continue
		var k: float = b.hp[i] / b.full[i] - GiantBoss.HALF; if k < least and b.hp[i] < b.full[i]: least = k; near_ = i
	if near_ >= 0: G.order("almost%d" % near_, josa(LINES.almost, near_), 4.0, {"every": 14.0, "at": limb(near_)})
	if b.arms() == 0: G.order("bare", LINES.bare, 3.6, {"every": 30.0, "at": chest()})
	elif b.legs() == 3: G.order("kneel", LINES.kneel, 3.4, {"every": 30.0, "at": func() -> Vector3: return boss().rig.pose.P[GiantBones.B_HEAD] if boss() != null else Vector3.INF})
	elif not b.lost[2] and not b.lost[3] and not b.lost[0] and not b.lost[1]: G.order("leg", LINES.leg, 3.2, {"every": 26.0, "at": limb(2 if b.hp[2] <= b.hp[3] else 3)})
	else:
		var n := _next(b); if n >= 0: G.order("next%d" % n, josa(LINES.next, n), 3.2, {"every": 26.0, "at": limb(n)})
	if b.left() < 0.5: G.order("half", LINES.half, 3.0, {"every": INF})
	if b.fury() > 0 and b.mind.act.is_empty():   # (what comes too quickly later on to be told in time: said beforehand)
		if b.arms() == 0 and b.legs() > 0: G.order("flop", LINES.flop, 3.9, {"every": 26.0})
		elif b.legs() == 0 and flat(b.e.pos, you.pos) < 12.0: G.order("far", LINES.far, 3.9, {"every": 22.0})

func _arm(b: GiantBoss) -> int: return 1 if b.lost[0] or (not b.lost[1] and b.hp[1] < b.hp[0]) else 0
func _next(b: GiantBoss) -> int:
	for i: int in [2, 3, 0, 1]: if not b.lost[i] and not b.spent[i]: return i
	return -1
## the nearest sponge from you, a way ahead of one at your back
func _sponge() -> Vector3:
	var best := Vector3.INF; var least := INF
	for q in boss().dry.pos:
		var d := flat(q, you.pos) + (3.0 if absf(turned(q)) > 1.6 else 0.0); if d < least: least = d; best = q + Vector3(0, 2.0, 0)
	return best
