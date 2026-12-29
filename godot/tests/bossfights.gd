extends RefCounted
## Each boss's fight with nobody fighting it (1.111.0, C-ㅂ-16): you stand where you are put and cannot die, the rest of the stage is sent away, and
## what he does, how often, from how far and what it costs you is held against what his page in the enemy book says of it (BossPages). Most of a
## page is the fight's own constants; what is held here is what came of playing it: how often a blow really comes, whether the way out written there
## is one, and the few numbers the fight has no name for. run.gd's _bossfacts asks `of` for each: {n: how many things were held, bad: [[what, the
## page's, the fight's]]}. 2-2's giant is held to his page by _bossbook
const DT := 1.0 / 60.0
const WALK := 5.4; const RUN := 8.2   # (yours: Player's; `_helmet` holds his page to them)
var main; var en; var pl; var b; var rm; var md
var P := {}; var n := 0; var bad := []; var luck := 0   # (luck: another run of the dice, to see whether what is held here holds whatever comes)
var t := 0.0; var was := ""; var began := {}; var blows := []   # when each thing he does was begun; each loss of yours: [when, how much, what he was at, how far off he was]

func of(k: String) -> Dictionary:
	P = BossPages.page(k); n = 0; bad = []; call("_" + k); return {"n": n, "bad": bad}

# ---- what the page says, and the holding of it ----
static func nums(s: String) -> Array:
	var rx := RegEx.create_from_string("[0-9]+(?:[.,][0-9]+)*"); return rx.search_all(s).map(func(m: RegExMatch) -> float: return float(m.get_string().replace(",", "")))
func row(what: String) -> Array:
	for q: Array in P.blows: if q.size() > 2 and q[0] == what: return q
	bad.push_back(["no such blow on the page", what, ""]); return [what, "", "0", "0", "0", "0", ""]
func note(what: String) -> String:
	for q: Array in P.notes: if q[0] == what: return q[1]
	bad.push_back(["no such note on the page", what, ""]); return ""
func turn(what: String, i: int) -> String:
	for q: Array in P.turns: if q[0] == what: return str(q[2][i][0]) + " " + str(q[2][i][1])
	bad.push_back(["nothing of the kind changes on the page", what, ""]); return ""
func same(what: String, says: float, got: float, by := 0.06) -> void:
	n += 1; if absf(says - got) > by: bad.push_back([what, says, snappedf(got, 0.01)])
func yes(what: String, ok: bool, got = "") -> void:
	n += 1; if not ok: bad.push_back([what, "", got])
## every one of them within what the page says (its two numbers, or its one)
func within(what: String, says: Array, got: Array, by := 0.06) -> void:
	n += 1; if got.is_empty() or got.min() < float(says.min()) - by or got.max() > float(says.max()) + by: bad.push_back([what, says, got.map(func(x: float) -> float: return snappedf(x, 0.01))])
## the shortest of them, by itself (something else he does may hold the next one up; none: none)
static func least(a: Array) -> Array: return [] if a.is_empty() else [a.min()]
static func gaps(a: Array) -> Array: return range(1, a.size()).map(func(i: int) -> float: return float(a[i]) - float(a[i - 1]))
## each of them that many times over (two of them may have you in the one step)
func times(what: String, says: float, got: Array) -> void: n += 1; if got.is_empty() or not got.all(func(x: float) -> bool: return absf(x / says - roundf(x / says)) < 0.02 and x > says * 0.5): bad.push_back([what, says, got])
## what each of those losses was, each kind once
func costs(of_ := "") -> Array:
	var q := []; for x: Array in blows: if (of_ == "" or str(x[2]).begins_with(of_)) and not q.has(snappedf(x[1], 0.1)): q.push_back(snappedf(x[1], 0.1))
	q.sort(); return q

# ---- the stage, and you in it ----
func go(st: int, alone := true) -> void:
	seed(4000 + st + luck); Store.save.items.helmet = 0; Store.save.items.vest = 0; Store.settings.realmMode = "solo"; Store.settings.altarMode = "solo"; Store.settings.realmRace = "elf"
	main.command("start %d" % st); main.game.flow_budget = -1; en = main.enemies; pl = main.player; rm = main.game.rm; t = 0.0; b = null
	for i in 400:
		if main.state == "cutscene": main.cut.skip()
		if main.state == "playing": break
		main.tick(DT)
	for e in en.list: if e.boss or bool(e.T.get("mid", false)): b = e
	if alone: lone()
func lone() -> void:
	for e in en.list.duplicate():
		if e == b: continue
		en.list.erase(e); e.g.queue_free()
		if e.bar != null: e.bar.queue_free()
static func flat(a: Vector3, c: Vector3) -> float: return Vector2(a.x - c.x, a.z - c.z).length()
## a place d metres from him, on the floor, that he can see (low: on your own floor, for one who flies)
func spot(d: float, up := 1.2, low := false) -> Vector3:
	var y0: float = pl.pos.y if low else b.pos.y
	for i in 64:
		var a := TAU * i / 64.0; var p := Vector3(b.pos.x + sin(a) * d, y0, b.pos.z + cos(a) * d); p.y = Phys.ground_at(p.x, y0 + 1.0, p.z, 0.3)
		if absf(p.x) > Phys.HALF - 1.0 or absf(p.z) > Phys.HALF - 1.0 or absf(p.y - y0) > 1.5 or Phys.collide_at(p.x, p.y + 0.1, p.z, Player.R, Player.HEIGHT) != null: continue
		if Phys.line_of_sight(b.pos + Vector3(0, 0.0 if low else up, 0), p + Vector3(0, 1.2, 0)): return p
	return Vector3.INF
func away(p: Vector3, sp: float) -> Vector3: var o := Vector3(p.x - b.pos.x, 0.0, p.z - b.pos.z); return o.normalized() * sp
func aside(p: Vector3, sp: float) -> Vector3: return away(p, sp).rotated(Vector3.UP, PI * 0.5)
## a step of yours from p, going v
func step(p: Vector3, v: Vector3) -> Vector3: var q: Vector3 = Phys.move_xz(p, v.x * DT, v.z * DT, Player.R, Player.HEIGHT, 0.4)[0]; q.y = Phys.ground_at(q.x, q.y + 0.4, q.z, 0.3); return q
func run(secs: float, where: Callable, doing := Callable()) -> void:
	was = ""; began = {}; blows = []; var me = rm.me if rm != null else null
	for i in int(secs / DT):
		if main.state == "cutscene": main.cut.skip()
		if main.state != "playing" or main.game.ended: break
		pl.max_hp = 1e6; pl.hp = 1e6; pl.invuln = 0.0; pl.stun_t = 0.0
		if me != null: me.max_hp = 1e6; me.hp = 1e6; me.inv = 0.0
		var p: Vector3 = where.call()
		if p.is_finite():
			pl.pos = p; pl.vel = Vector3.ZERO; pl.grounded = true; pl.launched = false
			if me != null: me.pos = p; me.vel = Vector3.ZERO
		main.tick(DT); t += DT; var now := str(doing.call()) if doing.is_valid() else ""
		if now != was: began[now] = began.get(now, []) + [t]; was = now
		var left: float = minf(pl.hp, me.hp) if me != null else pl.hp
		if left < 1e6: blows.push_back([t, 1e6 - left, now, flat(pl.pos, b.pos)])
## he begins it n times, you `far` from him each time and, for as long as `when`, going `how` says (a speed, from your place, asked once as it begins; asked
## again every step where `steer`): how many of them had you. leap: when a jump of yours is to begin (you are in the air 0.7 s, 1.15 m at the top)
func tries(times: int, far: float, begins: Callable, when: Callable, how: Callable, before := Callable(), low := false, leap := Callable(), steer := false) -> int:
	var p := spot(far, 1.2, low); var v := Vector3.ZERO; var tried := 0; var had := 0; var on := false; var secs := 0.0; var y := 0.0; var vy := 0.0; var me = rm.me if rm != null else null
	while tried < times and secs < 40.0:
		if not p.is_finite(): return -1
		secs += DT; pl.max_hp = 1e6; pl.hp = 1e6; pl.invuln = 0.0; pl.stun_t = 0.0
		if me != null: me.max_hp = 1e6; me.hp = 1e6; me.inv = 0.0
		if before.is_valid(): before.call()
		var now: bool = when.call()
		if now:
			if not on or steer: v = how.call(p)
			on = true; p = step(p, v)
		if leap.is_valid() and y <= 0.0 and leap.call(p): vy = 6.6
		y = maxf(0.0, y + vy * DT); vy = vy - 19.0 * DT if y > 0.0 else 0.0
		pl.pos = p + Vector3(0, y, 0); pl.vel = Vector3(v.x, vy, v.z) if now else Vector3(0, vy, 0); pl.grounded = y <= 0.0; pl.launched = false
		if me != null: me.pos = pl.pos; me.vel = pl.vel
		main.tick(DT); t += DT; var hit: bool = pl.hp < 1e6 or pl.stun_t > 0.0 or (me != null and me.hp < 1e6)
		if on and (hit or not when.call()): had += int(hit); tried += 1; on = false; v = Vector3.ZERO; y = 0.0; vy = 0.0; begins.call(); p = spot(far, 1.2, low)
	return had if tried == times else -2

## what one blow of his cost you, each of so many goes of so many seconds: `begins` starts it (told your place), `from` is that place (told which go it
## is), `how` how you go (told your place, and the seconds since). held: what is to stay so all the while; leap: whether you jump now; air: your
## place is yours to say, whatever is under it (`clear` finds one with nothing between you and him all the way)
func goes(many: int, secs: float, from: Callable, begins: Callable, how: Callable, held := Callable(), leap := Callable(), air := false) -> Array:
	var out := []; var me = rm.me if rm != null else null
	for g in many:
		var p: Vector3 = from.call(g); var y := 0.0; var vy := 0.0; var cost := 0.0
		if not p.is_finite(): bad.push_back(["no place to try it from", g, ""]); continue
		begins.call(p)
		for i in int(secs / DT):
			if held.is_valid(): held.call()
			var v: Vector3 = how.call(p, i * DT); p = p + v * DT if air else step(p, v)
			if leap.is_valid() and y <= 0.0 and leap.call(p): vy = 6.6
			y = maxf(0.0, y + vy * DT); vy = vy - 19.0 * DT if y > 0.0 else 0.0
			pl.max_hp = 1e6; pl.hp = 1e6; pl.invuln = 0.0; pl.stun_t = 0.0; pl.pos = p + Vector3(0, y, 0); pl.vel = Vector3(v.x, vy, v.z); pl.grounded = y <= 0.0; pl.launched = false
			if me != null: me.max_hp = 1e6; me.hp = 1e6; me.inv = 0.0; me.pos = pl.pos; me.vel = pl.vel
			main.tick(DT); t += DT; cost += maxf(1e6 - pl.hp, (1e6 - me.hp) if me != null else 0.0)
		out.push_back(snappedf(cost, 0.1))
	return out
static func sum(a: Array) -> float: return a.reduce(func(x: float, y: float) -> float: return x + y, 0.0)
static func stay(_p: Vector3, _t: float) -> Vector3: return Vector3.ZERO
## the g-th place d metres from him at his own height from which you may go so far to your left with nothing between you and `mz` all the way
func clear(d: float, far: float, mz: Vector3, g := 0) -> Vector3:
	var seen := 0
	for i in 32:
		var a := TAU * i / 32.0 + 0.05; var p := Vector3(b.pos.x + sin(a) * d, b.pos.y, b.pos.z + cos(a) * d); var side := aside(p, 1.0); var ok := true
		for j in 10:
			var q := p + side * far * (j - 1) / 8.0
			if not Phys.line_of_sight(mz, q + Vector3(0, 1.2, 0)) or Phys.collide_at(q.x, q.y + 0.1, q.z, Player.R, Player.HEIGHT) != null: ok = false; break
		if ok: seen += 1
		if ok and seen > g: return p
	return Vector3.INF

# ---------------- stage 1 ----------------
func _thug() -> void: _gunman(1, "권총 연사")
func _armed() -> void: _gunman(5, "기관총 연사")
func _gunman(st: int, what: String) -> void:
	go(st); en.alarm(b); var home: Vector3 = b.pos; var r := row(what); var far: float = nums(r[2])[0]; var s := spot(15.0); var firing := func() -> String: return "burst" if b.burst > 0 else "-"
	run(8.0, func() -> Vector3: b.pos = home; return s, firing)
	within("a shot of his costs", nums(r[4]), costs()); yes("he fires, and again", began.get("burst", []).size() > 3, began)
	if st == 1: within("a burst every so many seconds", nums(r[1]).slice(0, 2), gaps(began.get("burst", [])))
	for d: float in [far - 0.5, far + 0.6]:
		var q := spot(d); b.state = "move"; b.no_los = 0.0; b.burst = 0; run(3.5, func() -> Vector3: b.pos = home; return q, firing)
		yes("he fires at you from %.1f m" % d if d < far else "from %.1f m he does not" % d, q.is_finite() and began.has("burst") == (d < far), began)
	if st == 1:   # (round him at a run, to and fro as the ground lets you, against standing there)
		var cost := []; var side := [1.0]
		for sp: float in [0.0, RUN]: cost.push_back(sum(goes(1, 12.0, func(_g: int) -> Vector3: return spot(15.0), func(_p: Vector3) -> void: b.state = "move", func(p: Vector3, _t: float) -> Vector3:
			var v := aside(p, sp) * float(side[0]); var q := step(p, v)
			if sp > 0.0 and (q.distance_to(p) < sp * DT * 0.5 or not Phys.line_of_sight(b.pos + Vector3(0, 1.3, 0), q + Vector3(0, 1.2, 0))): side[0] = -float(side[0]); return Vector3.ZERO
			return v, func() -> void: b.pos = home)))
		yes("run round him, less than three quarters of what standing costs", cost[1] < cost[0] * 0.75, cost)
func _helmet() -> void:
	go(6); en.alarm(b); var home: Vector3 = b.pos; var r := row("광선검 베기"); var s := spot(12.0)
	run(8.0, func() -> Vector3: return s, func() -> String: return "swing" if b.swing_t > 0.0 else "-")
	within("a cut costs", nums(r[4]), costs()); within("one every", nums(r[1]), gaps(blows.map(func(q: Array) -> float: return q[0])))
	yes("from as near as that", not blows.is_empty() and blows.all(func(q: Array) -> bool: return q[3] <= nums(r[2])[0] + 0.05), blows.map(func(q: Array) -> float: return q[3]))
	var at := [Vector3.INF, 0.0]
	run(5.0, func() -> Vector3:   # (from six metres, twice)
		at[1] -= DT
		if at[1] <= 0.0: b.pos = home; at[0] = spot(6.0); at[1] = 2.5
		at[0] = step(at[0], away(at[0], WALK)); return at[0])
	yes("walked back from, he never cuts you", blows.is_empty(), blows)
	var fast := []   # (you, on foot over open ground: walking, then running)
	for hurry: bool in [false, true]:
		pl.reset(0.0, 0.0, 0.0); pl.in_f = 1.0; pl.in_run = hurry; var top := 0.0
		for i in 60: pl.update(DT, null, 0.0); top = maxf(top, Vector2(pl.vel.x, pl.vel.z).length())
		fast.push_back(snappedf(top, 0.1))
	pl.in_f = 0.0; pl.in_run = false; var says := nums(note("거리 지키기")); same("how fast you walk", says[0], fast[0], 0.001); same("how fast you run", says[1], fast[1], 0.001); yes("...and what is held elsewhere here goes by", is_equal_approx(fast[0], WALK) and is_equal_approx(fast[1], RUN), fast)

func _duelist() -> void:
	Store.save.mode = "hard"; Store.save.top = "hard"; go(24); var D: Duel = main.game.duel; var g = main.guns
	for i in 900:   # (he speaks to you first)
		if D.live: break
		main.tick(DT)
	var u := func() -> void: g.auto_fire = false; g.ads_held = false; g.trigger = false; main.joy = Vector2.ZERO
	# he and you put so far apart in the middle of the ring, he with nothing on his mind; then one blow of his, and what you do about it: what it cost you
	var put := func(gap: float) -> void:
		u.call(); D._calm(99.0); D.el.leave(); D.v = Vector2.ZERO; D.vel = Vector2.ZERO; D.push = Vector2.ZERO; D.meter = 100.0; D.broken = 0.0; D.bounced = 0.0; D.cut = -1; D.blocks = 0; D.guard_t = 0.0; D.step_t = 9.0; D.down_t = 9.0; D.stop = 0.0
		b.pos = Vector3(0, 0, -gap * 0.5); b.yaw = 0.0; pl.pos = Vector3(0, 0, gap * 0.5); pl.yaw = 0.0; pl.pitch = 0.0; pl.vel = Vector3.ZERO; pl.dash_t = 0.0; main.tick(DT)
	var blow := func(what: String, gap: float, how := Callable()) -> Array:
		put.call(gap); D._begin(what); var had := []; var begun := D.begun
		for i in int(5.0 / DT):
			if D.begun != begun or D.mode in ["stalk", "talk"]: break
			b.hp = b.max_hp * (0.4 if D.angry else 0.9); pl.max_hp = 1e6; pl.hp = 1e6; pl.stun_t = 0.0; pl.invuln = 0.0
			if how.is_valid(): how.call()
			main.tick(DT); if pl.hp < 1e6: had.push_back(snappedf(1e6 - pl.hp, 0.1))
		u.call(); return had
	var left := func() -> float: return float(D.mark.get("left", 9.0))
	var at := {"twin": row("번갈아 베기"), "cross": row("함께 내려 베기"), "rush": row("스쳐 가는 돌진"), "whirl": row("회전 베기")}
	for half in 2:
		if half == 1:   # (at half his health he leaps back and speaks; quicker from then on)
			put.call(3.0); b.hp = b.max_hp * 0.5; D._to_rest(0.1, false); var spoke := false; var d0 := D.gap; var d1 := 0.0
			for i in int(3.0 / DT): pl.hp = 1e6; main.tick(DT); spoke = spoke or D.mode == "talk"; d1 = maxf(d1, D.gap)
			yes("at half his health he leaps back and speaks", spoke and D.angry and d1 > d0 + 1.0, [spoke, D.angry, d0, d1])
		var many: int = {"두": 2, "세": 3}[turn("번갈아 베기", half).left(1)]; var one: float = nums(at.twin[4])[0]; var cuts: Array = blow.call("twin", 2.6)
		yes("his cuts one after another, stood still for, part %d" % (half + 1), cuts == range(many).map(func(_i: int) -> float: return one), cuts)
		# how long till the next, near enough to him; how fast he comes from further off, walking and running
		var waits := []; put.call(3.2); D._calm(0.5); D.begun = 2; var k := -1.0
		for i in int(24.0 / DT):
			b.hp = b.max_hp * (0.4 if half == 1 else 0.9); pl.max_hp = 1e6; pl.hp = 1e6; pl.stun_t = 0.0; pl.vel = Vector3.ZERO
			if D.mode == "stalk": b.pos = Vector3(0, 0, -1.6); pl.pos = Vector3(0, 0, 1.6)
			main.tick(DT)
			if D.mode == "stalk" and k < 0.0: k = i * DT
			elif D.mode == "move" and k >= 0.0: waits.push_back(i * DT - k); k = -1.0
		within("from one to the next, part %d" % (half + 1), nums(turn("다음 공격까지", half)).slice(0, 2), waits.slice(1), 0.09); yes("...as long as that says", waits.size() > 5 and waits.max() - waits.min() > 0.3, waits)
		for far: float in [6.0, 12.0]:
			put.call(far); var g0 := 0.0
			for i in 60:
				main.tick(DT); if i == 29: g0 = D.gap
			same("he comes from %.0f m, part %d" % [far, half + 1], nums(turn("걷기", half))[0] if far < 6.2 else nums(P.turns[2][1])[1], (g0 - D.gap) * 2.0, 0.25)
	# (he is in his second part now) his red blows: stood still for; guarded; and the way out of each
	for what: String in ["cross", "rush", "whirl"]:
		var one: float = nums(at[what][4]).back(); var gap: float = {"cross": 3.6, "rush": 5.0, "whirl": 2.8}[what]; var still: Array = blow.call(what, gap); var held: Array = blow.call(what, gap, func() -> void: g.ads_held = true)
		yes("his %s, stood still for" % what, still == ([one, one] if what == "whirl" else [one]), still); yes("...and it goes through your guard", held.has(one), held)
	var jumps := func(secs: float) -> Callable: return func() -> void:
		main.joy = Vector2(1, 0)
		if left.call() < secs: pl.jump_buf = 0.15
	var out := [blow.call("cross", 3.6, jumps.call(0.12)), blow.call("rush", 5.0, jumps.call(0.05)), blow.call("whirl", 2.8, func() -> void: main.joy = Vector2(0, 1))]
	yes("the ways out of the three: a step as his blades come down, a step aside as he darts, walking back while he winds up", out == [[], [], []], out)
	# a yellow one on your guard; and with it brought up just before the blow lands
	var guarded: Array = blow.call("twin", 2.6, func() -> void: g.ads_held = true); yes("a yellow blow on your guard", not guarded.is_empty() and guarded.all(func(x: float) -> bool: return absf(x - nums(at.twin[4])[0] * nums(note("막기"))[0] / 100.0) < 0.2), guarded)
	var parried: int = D.tally.parry; var thrown: Array = blow.call("twin", 2.6, func() -> void: g.ads_held = left.call() < 0.15); yes("...and thrown back", thrown == [] and D.tally.parry > parried, [thrown, D.tally.parry])
	# your own cuts (다음 버전): what each of the three takes as he gets his breath after a yellow one and after a red one, and into his crossed blades as he
	# walks: nothing, and for how long nothing you press does a thing, in both modes; what is open after each of his
	var cut := func(k: int, how: String) -> Array:
		put.call(2.2); if how != "walks": D._to_rest(3.0, how == "red")
		D.combo = k; D.idle = 0.0; b.hp = b.max_hp * 0.4; var h0: float = b.hp; var off := 0.0; var did := 0; g.trigger_edge = true
		for i in int(1.4 / DT):
			main.tick(DT); pl.hp = 1e6; g.ads_held = false
			if D.bounced > 0.0:
				off += DT; did += 1 if D.guard or D.cut >= 0 or D.step_t < 0.2 else 0
				if D.bounced > 0.3: g.trigger_edge = true; g.ads_held = true; pl.jump_buf = 0.15
		u.call(); return [snappedf(h0 - b.hp, 0.1), off, did]
	var each := nums(note("내 베기")).slice(1); var deep: float = nums(note("빈틈")).back(); var stuck := nums(note("막힌 베기"))
	for k in 3:
		var yellow: Array = cut.call(k, "yellow"); var red_: Array = cut.call(k, "red"); var held: Array = cut.call(k, "walks")
		same("your cut %d, after a yellow blow" % (k + 1), each[k], yellow[0], 0.1); same("...after a red one", each[k] * deep, red_[0], 0.1); same("...into his crossed blades", stuck[0], held[0], 0.0); same("...and how long you do nothing", stuck[1], held[1], 0.09); same("...whatever you press", 0, held[2], 0.0)
	Store.save.mode = "easy"; Store.save.top = "easy"; var soft: Array = cut.call(0, "walks"); Store.save.mode = "hard"; Store.save.top = "hard"; same("in 이지모드: into his blades", stuck[0], soft[0], 0.0); same("...how long you do nothing", stuck[2], soft[1], 0.09)
	# ...and from how far off a cut brought in to him at a run is not caught (다음 버전, C-ㅁ-16)
	var from := func(gap: float) -> float:
		put.call(gap); D.combo = 0; D.idle = 9.0; b.hp = b.max_hp * 0.4; var h0: float = b.hp; g.trigger_edge = true
		for i in int(0.4 / DT):
			if D.cut >= 0 and not D.landed: pl.vel.z = -14.0
			main.tick(DT); pl.hp = 1e6
		u.call(); return snappedf(h0 - b.hp, 0.1)
	var ends := []
	for i in 14:   # (3.3 m to 3.95 m: the first that goes in)
		var gap := 3.3 + i * 0.05
		if from.call(gap) > 0.0: ends.push_back(gap)
	same("from how far off a cut brought in at a run goes in", stuck[3], ends.min() if not ends.is_empty() else -1.0, 0.051); yes("...and from any further too, whole", ends.size() >= 5 and is_equal_approx(ends.max() - ends.min(), (ends.size() - 1) * 0.05) and from.call(4.2) == each[0], [ends, from.call(4.2)])
	var gaps_ := []
	for what: String in ["twin", "cross", "rush", "whirl"]:
		put.call({"twin": 2.6, "cross": 3.6, "rush": 5.0, "whirl": 2.8}[what]); D.angry = what == "whirl"; D._begin(what); var opens := 0.0
		for i in int(5.0 / DT):
			b.hp = b.max_hp * 0.9; pl.max_hp = 1e6; pl.hp = 1e6; main.tick(DT); opens += DT if D.mode == "rest" else 0.0
			if D.mode in ["stalk", "talk"]: break
		gaps_.push_back(opens / (Duel.TEMPER.quick[1] if what == "whirl" else 1.0))
	D.angry = true
	for i in 4: same("how long he can catch nothing after his " + ["cuts", "leap", "rush", "whirl"][i], nums(note("빈틈"))[i], gaps_[i], 0.05)
	# what he picks: the first two, and never one of them three times running
	go(24); D = main.game.duel; var seq := []; var seen := 0
	for i in int(70.0 / DT):
		b.hp = b.max_hp * (0.4 if i > 1200 else 0.9); pl.max_hp = 1e6; pl.hp = 1e6; pl.stun_t = 0.0; main.tick(DT)
		if D.begun > seen: seen = D.begun; seq.push_back(D.move)
	yes("the first two are always his cuts, and nothing three times running", seq.size() > 12 and seq.slice(0, 2) == ["twin", "twin"] and range(2, seq.size()).all(func(i: int) -> bool: return seq[i] != seq[i - 1] or seq[i] != seq[i - 2]), seq)

# ---------------- stage 2 ----------------
func _zombie() -> void:
	go(2); en.alarm(b); var g = main.game; var home: Vector3 = b.pos; var s := spot(12.0); var r := row("돌진"); var top := [0.0]
	var calm := func() -> void: g.infected = false; g.poison_t = 0.0; g.antidotes = 5; b.hp = b.max_hp * 0.4; if b.state in ["move", "windup"]: b.pos = home
	run(14.0, func() -> Vector3: calm.call(); return s, func() -> String: top[0] = maxf(top[0], pl.stun_t); return str(b.state))
	within("one dash after another", nums(turn("돌진", 1)).slice(0, 2), gaps(began.get("windup", [])), 1.2); same("stunned for", nums(r[4])[0], top[0], 0.04); same("...and so it says again", nums(r[4])[0], nums(note("기절했을 때"))[1], 0.0)
	var up: float = (began.get("charge", [0.0]) as Array)[0] - (began.get("windup", [0.0]) as Array)[0]; same("he rears up for", nums(r[6])[0], up)
	same("stepped aside from as he rears up, he has you", 0, tries(2, 12.0, func() -> void: b.state = "move"; b.charge_cd = 0.3; b.pos = home, func() -> bool: return b.state in ["windup", "charge"], func(p: Vector3) -> Vector3: return aside(p, WALK), calm))
	var real: Callable = en.on_bite; var had := [0]; en.on_bite = func(_e) -> void: had[0] += 1
	for back: float in [0.0, WALK]:
		had[0] = 0; b.dash_used = true; b.hp = b.max_hp
		goes(3, 0.9, func(_g: int) -> Vector3: b.state = "move"; b.pos = home; b.attack_cd = 0.0; return spot(en.stop_dist(b) + 0.15), func(_p: Vector3) -> void: pass, func(p: Vector3, _t: float) -> Vector3: return away(p, back) if b.state == "lunge" else Vector3.ZERO, func() -> void: b.charge_cd = 99.0)
		same("his bites that have you, %s" % ("stepped back from as he reaches" if back > 0.0 else "stood for"), 0 if back > 0.0 else 3, had[0], 0.0)
	en.on_bite = real; g.infected = false; g.bitten(b); var bit := [g.infect_t]; g.bitten(b); bit.push_back(g.infect_t)
	same("bitten: the seconds you have", nums(row("물기")[5])[0], bit[0], 0.001); same("bitten again: taken off them", nums(note("물린 채로 또 물리면"))[0], bit[0] - bit[1], 0.001)

# ---------------- stage 3 ----------------
func _gorilla() -> void:
	go(3, false); b.caged = false; b.glassed = false; b.release_t = 0.0; b.fury = true; b.angry = true; b.alert = true; b.lod = 0.0; en.alarm(b); lone(); b.pos = Vector3.ZERO; main.tick(DT); var k: Dictionary = b.k; var K: Dictionary = Animals.KONG.boss
	var calm := func() -> void: b.hp = b.max_hp; k.jumpCd = 99.0; k.summonCd = 99.0; k.engaged = 0.0; k.summons = 0
	var mode := func() -> String: return str(k.mode)
	# his fists: you stand four metres off
	k.mode = "chase"; k.t = 0.0; b.pos = Vector3.ZERO; var r := row("번갈아 훅"); var s := spot(4.0); var many := []; var run_ := [0]
	run(45.0, func() -> Vector3:
		calm.call(); k.chargeCd = 99.0; b.pos = Vector3.ZERO
		if k.mode == "punch": run_[0] = maxi(run_[0], int(k.combo))
		elif run_[0] > 0: many.push_back(run_[0]); run_[0] = 0
		return s, mode)
	within("a fist costs", nums(r[4]), costs()); yes("so many of them, one after another", many.size() > 14 and [float(many.min()), float(many.max())] == nums(r[1]).slice(0, 2), many); same("a fist every", nums(r[1])[2], (least(gaps(blows.map(func(q: Array) -> float: return q[0]))) + [-1.0])[0], 0.05)
	# his charge: run aside from it as he winds up, from near and from as far as the page says
	r = row("돌진"); var enough: float = nums(r[6])[0]; var again := func() -> void: k.mode = "chase"; k.t = 0.0; k.chargeCd = 0.3; b.pos = Vector3.ZERO
	var home := func() -> void: calm.call(); if k.mode in ["chase", "windup"]: b.pos = Vector3.ZERO; k.chargeCd = minf(float(k.chargeCd), 0.3)
	var on := func() -> bool: return k.mode in ["windup", "charge"]
	same("run aside from %.0f m off, his charge has you" % (enough - 5.0), 3, tries(3, enough - 5.0, again, on, func(p: Vector3) -> Vector3: return aside(p, RUN), home)); again.call()
	same("run aside from %.0f m off, it has you" % (enough + 1.0), 0, tries(3, enough + 1.0, again, on, func(p: Vector3) -> Vector3: return aside(p, RUN), home)); again.call()
	s = spot(12.0); var long := [0.0]; run(3.0, func() -> Vector3: home.call(); return s, func() -> String: long[0] = maxf(long[0], pl.stun_t); return str(k.mode)); within("his charge costs", nums(r[4]), costs()); same("stuns you for", nums(r[5])[0], long[0], 0.04)
	# his leap: how long after the ring, how far from its middle
	r = row("뛰어 내려찍기"); var far := nums(r[5])
	for d: float in [far[0] + 0.3, far[1] - 0.3, far[1] + 0.3]:
		k.mode = "chase"; k.t = 0.0; k.chargeCd = 99.0; k.jumpCd = 0.0; b.pos = Vector3.ZERO; s = spot(16.0); var secs := 0.0; var got := ""
		for i in int(5.0 / DT):
			pl.max_hp = 1e6; pl.hp = 1e6; pl.invuln = 0.0; pl.vel = Vector3.ZERO; pl.grounded = true; pl.pos = s
			if k.mode in ["crouch", "air"]: secs += DT; pl.pos = Vector3(float(k.tgx), 0.0, float(k.tgz)) + s.normalized() * d; pl.pos.y = Phys.ground_at(pl.pos.x, 1.0, pl.pos.z, 0.3)
			main.tick(DT)
			if main.state != "playing": got = "dead"; break
			if k.mode == "land": got = "thrown" if pl.vel.length() > 5.0 else "nothing"; break
		yes("his slam %.1f m from the ring's middle" % d, got == ("thrown" if d < far[1] else "nothing"), got); same("so long after the ring", nums(r[6])[0], secs, 0.05)
	# the ones he calls; a wall in the way of his charge
	k.mode = "chase"; k.t = 0.0; k.jumpCd = 99.0; k.chargeCd = 99.0; k.summons = 0; k.summonCd = 0.0; k.engaged = 0.0; b.hp = b.max_hp * 0.8; s = spot(20.0); b.pos = Vector3.ZERO
	run(3.0, func() -> Vector3: k.chargeCd = 99.0; return s, mode); var few: Array = en.list.filter(func(e) -> bool: return e != b and e.alive); r = row("가슴 치기")
	same("so many he calls", nums(r[4])[0], few.size(), 0.0); yes("each of them has", not few.is_empty() and few.all(func(e) -> bool: return is_equal_approx(e.max_hp, nums(note("졸개"))[0])), few.map(func(e) -> float: return e.max_hp)); lone()
	calm.call(); b.pos = Vector3(Phys.HALF - 6.0, 0.0, 0.0); s = Vector3(0, 0, 0); k.chargeCd = 99.0; k.mode = "charge"; k.t = 0.0; k.hit = false; k.cx = 1.0; k.cz = 0.0; b.yaw = PI * 0.5
	run(2.0, func() -> Vector3: k.chargeCd = 99.0; return s, mode); var reel: Array = began.get("stagger", []); var up: Array = began.get("chase", []).filter(func(x: float) -> bool: return not reel.is_empty() and x > reel[0]); yes("he runs into the wall", not reel.is_empty() and not up.is_empty(), began)
	if not reel.is_empty() and not up.is_empty(): same("and reels for", nums(note("돌진이 벽에 막히면"))[0], up[0] - reel[0], 0.04)

# ---------------- stage 4 ----------------
func _queen() -> void:
	go(14, false); var by := [0, 0]
	for e in en.list: by[0] += int(e.type == "droneA" and bool(e.from_bee)); by[1] += int(e.type == "mbee" and bool(e.from_bee))
	var with := nums(note("호위")); yes("so many about her, and so many at her door", float(by[0]) == with[0] and float(by[1]) == with[1], by); lone()
	b.sealed = false; en.alarm(b); var k: Dictionary = b.k; var R0: Array = Ship.ROOMS[0]; var hm := Vector3((float(R0[0]) + float(R0[2])) * 0.5, b.pos.y, (float(R0[1]) + float(R0[3])) * 0.5); b.pos = hm; var r := row("창 돌진")
	var high := [99.0, 0.0]; var most := [0]; var s := spot(13.0, 0.0, true); var mode := func() -> String: return str(k.mode)
	run(26.0, func() -> Vector3:
		b.hp = b.max_hp; most[0] = maxi(most[0], en.list.size() - 1)
		if k.mode == "move": lone()
		if k.mode == "move" and not began.is_empty() and began.size() > 1 and float(k.t) > 4.0: high[0] = minf(high[0], b.pos.y - pl.pos.y); high[1] = maxf(high[1], b.pos.y - pl.pos.y)
		return s, mode)
	within("her lance costs", nums(r[4]), costs()); same("so many she calls", nums(row("벌집 열기")[4])[0], most[0], 0.0); yes("the one, then the other", began.has("wind") and began.has("call"), began.keys())
	var says := nums(note("공격 사이")); within("so high over your floor", [says[8] - 1.0, says[8] + 1.0], [high[0], high[1]])
	var acts: Array = began.get("wind", []) + began.get("call", []); var rest := func(after: String) -> Array:   # (from the end of one to the beginning of the next)
		var q := []
		for x: float in began.get(after, []):
			var idle: Array = began.get("move", []).filter(func(y: float) -> bool: return y > x); var next: Array = acts.filter(func(y: float) -> bool: return y > x)
			if not idle.is_empty() and not next.is_empty(): q.push_back(next.min() - idle[0])
		return q
	within("after her hive, her next", says.slice(0, 2), rest.call("call")); within("after her lance", says.slice(2, 4), rest.call("wind")); lone()
	# her lance's turn with you nearer than she does it from; then as far as that, stepped aside from
	var only := func() -> void:
		b.hp = b.max_hp; k.last = "call"
		if k.mode in ["move", "wind"]: b.pos.x = hm.x; b.pos.z = hm.z
		if k.mode == "move": k.skillT = minf(float(k.get("skillT", 1.0)), 0.5)
	b.pos = hm; k.mode = "move"; k.t = 0.0; k.skillT = 0.5; var from: float = nums(r[2])[0]
	for d: float in [from - 0.6, from + 0.8]:
		k.mode = "move"; k.t = 0.0; run(3.0, func() -> Vector3: only.call(); return Vector3(hm.x + d, s.y, hm.z), mode); yes("her lance from %.1f m" % d, began.has("wind") == (d > from), began.keys()); k.mode = "move"; k.t = 0.0
	var back := func() -> void: k.mode = "move"; k.t = 0.0; k.skillT = 0.5; b.pos = hm
	back.call(); same("stepped aside from as she shakes, it has you", 0, tries(2, 9.0, back, func() -> bool: return (k.mode == "wind" and float(k.t) >= 0.0) or k.mode == "go", func(p: Vector3) -> Vector3: return aside(p, WALK), only, true))
	# her honey
	back.call(); b.hp = b.max_hp * 0.4; k.honey_cd = 0.0; var low := [0.0]; run(12.0, func() -> Vector3: low[0] = b.hp / b.max_hp; return s, mode); same("her honey gives her back", nums(row("꿀 마시기")[4])[0], (float(low[0]) - 0.4) * 100.0, 0.5)
	acts.assign(began.get("wind", []) + began.get("call", [])); within("after her honey", says.slice(4, 6), rest.call("honey"))

## a place on the floor of the main hall d metres from the robot, that it can see
func _hall(d: float) -> Vector3:
	var H: Array = Ship.ROOMS[2]; var o: Vector3 = b.pos - Vector3(Ship.REACTOR.x, 0.0, Ship.REACTOR.z); o.y = 0.0; o = o.normalized()
	for i in 48:
		var p := Vector3(b.pos.x, 0, b.pos.z) + o.rotated(Vector3.UP, TAU * i / 48.0) * d
		if p.x < H[0] + 2.0 or p.x > H[2] - 2.0 or p.z < H[1] + 2.0 or p.z > H[3] - 2.0: continue
		p.y = Phys.ground_at(p.x, 1.0, p.z, 0.3)
		if p.y < 0.6 and Phys.line_of_sight(b.pos + Vector3(0, 5.0, 0), p + Vector3(0, 1.4, 0)): return p
	return Vector3.INF
func _mite() -> void:
	go(15); b.sealed = false; en.alarm(b)
	for i in 30: main.tick(DT)
	var M: Mite = en.robots._mite(); var k: Dictionary = b.k; var s := _hall(16.0); var r := row("다리 내려찍기"); var mode := func() -> String: return str(k.mode)
	# its stamping: stood through, then each shock jumped just before it is under you
	for jump: bool in [false, true]:
		k.mode = "walk"; M.rings.clear(); M._start_stomp(b); var v := 0.0; var y := 0.0; var got := []; var at := []; var seen := 0
		for i in int(5.5 / DT):
			k.cd = 9.0; pl.max_hp = 1e6; pl.hp = 1e6; pl.invuln = 0.0
			for g: Dictionary in M.rings:
				if jump and not g.has("jumped") and flat(s, g.c) - float(g.r) <= 0.2 * float(Mite.STOMP.speed) and y <= 0.0: g.jumped = true; v = 6.6
			if y > 0.0 or v > 0.0: y += v * DT; v -= 19.0 * DT
			if y <= 0.0: y = 0.0; v = 0.0
			pl.pos = Vector3(s.x, s.y + y, s.z); pl.vel = Vector3(0, v, 0); pl.grounded = y <= 0.0; main.tick(DT); lone()
			if M.rings.size() > seen: at.push_back(i * DT)
			seen = M.rings.size(); if pl.hp < 1e6: got.push_back(snappedf(1e6 - pl.hp, 0.1))
		yes("its three shocks" + (", jumped" if jump else ""), got == ([] if jump else nums(r[4])), got)
		for i in 0 if jump else 3: same("shock %d of them" % (i + 1), nums(r[1])[i], at[i] if at.size() > i else -1.0)
	# its spikes: one going off on you, and as far from you as it can; and further
	r = row("등 가시 미사일"); M.rings.clear(); var far: float = nums(r[5])[0]
	for d: float in [0.5, far - 0.02, far + 0.1]:
		pl.pos = s; pl.hp = 1e6; pl.max_hp = 1e6; pl.invuln = 0.0; M._spike_burst(s + Vector3(0, 0.9, 0) + (b.pos - s).slide(Vector3.UP).normalized() * d); same("a spike's blast %.1f m off" % d, nums(r[4])[0] if d < 1.0 else nums(r[5])[1] if d < far else 0.0, 1e6 - pl.hp, 0.5)
	k.mode = "walk"; k.cd = 0.2; run(22.0, func() -> Vector3:
		b.hp = b.max_hp
		if k.mode == "walk": lone()
		return s, mode)
	var acts := []; for q: String in began: if q != "walk": acts.append_array(began[q])
	within("on its legs, from one to the next", nums(P.blows[0][1]).slice(2, 4), began.get("walk", []).map(func(x: float) -> float: var next := acts.filter(func(y: float) -> bool: return y > x); return next.min() - x if not next.is_empty() else -1.0).filter(func(x: float) -> bool: return x > 0.0).slice(1))
	# the reactor broken, and it up in its saucer: how long nothing gets through to it
	b.hp = b.max_hp * 0.299; var no := [-1.0, -1.0]
	for i in int(12.0 / DT):
		pl.max_hp = 1e6; pl.hp = 1e6; main.tick(DT); var hp: float = b.hp; en.damage(b, 100.0, b.pos, Vector3.FORWARD, false)
		if b.hp >= hp and no[0] < 0.0 and k.mode in ["smash", "blowup", "rise"]: no[0] = i * DT
		if b.hp < hp and no[0] >= 0.0: no[1] = i * DT; break
	same("nothing gets through for", nums(P.notes[0][1])[0], no[1] - no[0], 0.1); yes("and it is a saucer now", str(k.form) == "saucer", k.form)
	# its four ways in it, one after another
	s = Vector3(Ship.REACTOR.x + 14.0, -1.0, Ship.REACTOR.z + 22.0); var ways := ["laser", "dash", "stars", "spiral", "dash", "stars", "stars", "laser"]; var each := {}; var tell := []
	for i in ways.size():
		var w: String = ways[i]; if i > 4 and not (each.get(w, []) as Array).is_empty(): continue   # (a wave of its stars may all go by: again, till one has had you)
		k.mode = "fly"; k.next = w; k.last = ""; k.cd = 0.4; b.los = true; run(6.0, func() -> Vector3: b.hp = b.max_hp * 0.29; k.cd = minf(float(k.cd), 0.4) if not began.has("windup" if w == "dash" else w) else 9.0; return s, mode); each[w] = each.get(w, []) + costs()
		if w == "dash" and began.has("dash") and began.has("windup"): tell.push_back(began.dash[0] - began.windup[0])
	times("its rifle's bolt", nums(row("레이저 라이플")[4])[0], each.laser); times("a star of its big spiral", nums(row("큰 나선 별 탄막")[4])[0], each.stars)
	var near: float = nums(row("도는 별 소용돌이")[6])[0]; var air: Vector3 = b.pos
	for d: float in [near - 2.0, near + 1.0]:
		var had := goes(1, 5.0, func(_g: int) -> Vector3: b.pos = air; return clear(d, 1.0, air), func(_p: Vector3) -> void: M.stars.clear(); k.mode = "fly"; k.next = "spiral"; k.last = ""; k.cd = 0.05, stay, func() -> void: b.hp = b.max_hp * 0.29; b.los = true; b.pos = air; k.v = Vector3.ZERO; if k.mode == "fly" and k.last == "spiral": k.cd = 9.0, Callable(), true)
		if d > near: same("its spray from %.0f m off, stood still for" % d, 0, sum(had))
		else: times("a star of its spray, %.0f m off" % d, nums(row("도는 별 소용돌이")[4])[0], had)
	within("its dash", nums(row("돌진")[4]), each.dash); within("told so long before", nums(row("돌진")[1]), tell)
	# and flown aside from, one way, from its tell on, as fast as your jetpack goes: from as near as it keeps to you and as far
	var gone := []; var one := [Vector3.ZERO]; air = Vector3(Ship.REACTOR.x + 16.0, 3.0, Ship.REACTOR.z + 8.0)
	for how: Array in [[Mite.FLY.near, 0.0], [Mite.FLY.near, Player.JET_ZG.top], [Mite.FLY.far, Player.JET_ZG.top]]:
		gone.push_back(sum(goes(2, 3.0, func(g: int) -> Vector3: b.pos = air; var a := 1.0 + g * 0.5; return air + Vector3(sin(a) * float(how[0]), -1.0, cos(a) * float(how[0])), func(p: Vector3) -> void: one[0] = aside(p, float(how[1])); M.stars.clear(); k.mode = "windup"; k.t = 0.0; k.last = "dash"; k.v = Vector3.ZERO, func(_p: Vector3, _t: float) -> Vector3: return one[0], func() -> void: b.hp = b.max_hp * 0.29; k.cd = 9.0; if k.mode == "windup": b.pos = air; k.v = Vector3.ZERO, Callable(), true)))
	yes("its dash has you stood still, and not flown aside from", gone[0] == 2.0 * nums(row("돌진")[4])[0] and gone[1] == 0.0 and gone[2] == 0.0, gone)

# ---------------- stage 5: the toys ----------------
func _cooker() -> void:
	go(17); en.alarm(b); KkCooker._wake(en.toys, b); var k: Dictionary = b.k; var y: float = ToyKitchen.COUNTER_Y; var verb := func() -> String: return str(k.verb)
	run(2.4, func() -> Vector3: return Vector3(12.0, y, 7.0)); var got := []
	for d: float in [3.6, 13.0]: run(15.0, func() -> Vector3: b.pos.x = -4.0; b.pos.z = 7.0; b.hp = b.max_hp; k.p = minf(float(k.p), 0.3); return Vector3(-4.0 + d, y, 7.0), verb); got.push_back([costs("smack"), costs("breath"), costs()])
	within("his paddle", nums(row("주걱 휘두르기")[4]), got[0][0]); var rice := row("주먹밥 던지기"); yes("his rice ball", got[1][2].has(nums(rice[4])[0]) and got[1][2].all(func(x: float) -> bool: return x in [nums(rice[4])[0], nums(rice[5])[1], nums(rice[4])[0] - nums(rice[5])[1], nums(row("뛰어 찍기")[4])[0]]), got[1][2])
	# one way of his, again and again, and you getting out of it
	var next := func(kind: String) -> Callable: return func() -> void:
		b.hp = b.max_hp; k.p = 0.1; k.was = "stomp" if kind != "crouch" else "breath"
		if str(k.verb) == "": b.pos.x = 0.0; b.pos.z = 7.0
		if str(k.verb) not in ["", kind, "jump"]: KitchenFoes.done(b, 0.05)
	var off := func(p: Vector3) -> Vector3: var o: Vector3 = p - (k.get("land", b.pos) as Vector3); o.y = 0.0; return (o.normalized() if o.length() > 0.2 else Vector3(0, 0, -1)) * RUN
	var home := func() -> void: b.pos.x = 0.0; b.pos.z = 7.0
	same("his paddle, run back from", 0, tries(3, 2.0, home, func() -> bool: return str(k.verb) == "smack", func(p: Vector3) -> Vector3: return away(p, RUN), next.call("smack")))
	same("his breath, walked back from", 0, tries(2, 7.5, home, func() -> bool: return str(k.verb) == "breath", func(p: Vector3) -> Vector3: return away(p, RUN), next.call("breath")))
	same("his leap, run out of its ring", 0, tries(2, 6.0, home, func() -> bool: return str(k.verb) in ["crouch", "jump"], off, next.call("crouch")))
	var cost := []; var side := [1.0]   # (his rice, stood for and run from along the table)
	for sp: float in [0.0, RUN]:
		cost.push_back(sum(goes(3, 3.6, func(g: int) -> Vector3: side[0] = 1.0 if g % 2 == 0 else -1.0; return Vector3(-9.0 * float(side[0]), y, 4.0),
			func(_p: Vector3) -> void: KitchenFoes.done(b, 0.05); k.left = KkCooker.RICE.n; k.next = 0.0; k.thrown = 0; KitchenFoes.start(b, "rice", KkCooker.RICE.wind, "glint", KkCooker._paddle(b), 1.8),
			func(p: Vector3, _t: float) -> Vector3: return Vector3(sp * float(side[0]), 0.0, 0.0) if absf(p.x + float(side[0])) < 17.0 else Vector3.ZERO,
			func() -> void: b.hp = b.max_hp; k.p = 0.1; b.pos.x = 0.0; b.pos.z = -10.0; if str(k.verb) not in ["", "rice"]: KitchenFoes.done(b, 0.05))))
	yes("run along the table from, his rice costs less than half of what standing does", cost[1] < cost[0] * 0.5, cost)
	run(9.0, func() -> Vector3: next.call("breath").call(); return Vector3(7.0, y, 7.0), verb); within("his breath", nums(row("뜨거운 입김")[4]).slice(1), costs("breath")); within("again every", nums(row("뜨거운 입김")[4]).slice(0, 1), least(gaps(blows.map(func(q: Array) -> float: return q[0]))), 0.03)
	# the gauge: full, the steam; what fire puts in it, and what gets through with the lid shut and open
	KitchenFoes.done(b, 0.05); k.p = 0.99; b.pos.x = 0.0; b.pos.z = 7.0; run(4.5, func() -> Vector3: b.pos.x = 0.0; b.pos.z = 7.0; return Vector3(-9.0, y, 7.0), verb); yes("his steam", costs().has(nums(row("김 폭발")[4])[0]), costs()); var word := nums(note("압력")); same("and back to", word[1], float(k.p) * 100.0, 4.0)
	KitchenFoes.done(b, 5.0); b.burn_t = 0.0; k.p = 0.1; var shut: float = KkCooker.took(en.toys, b, 100.0, b.pos, Vector3.FORWARD, false, {}, "rifle"); var cold: float = float(k.p) - 0.1; k.p = 0.1; KkCooker.took(en.toys, b, 100.0, b.pos, Vector3.FORWARD, false, {}, "flame")
	same("with its lid shut", nums(P.lead)[0], shut, 0.01); same("fire fills it so much faster", word[0], (float(k.p) - 0.1) / cold, 0.01); same("its heart, open", nums(note("뚜껑이 열리면"))[1], KkCooker.PARTS[3].mult, 0.001)

func _matryoshka() -> void:
	go(20); KsMatryoshka.wake_up(b, "test"); var k: Dictionary = b.k; same("a bar of her waltz", nums(P.lead)[0], WaltzClock.BAR, 0.005); var mv := func() -> String: return str(k.mv)
	for s in 5:
		for i in int(12.0 / DT):
			pl.max_hp = 1e6; pl.hp = 1e6; main.tick(DT); if str(k.get("st", "")) == "fight" and int(k.s) == s and not b.sealed: break
		yes("the doll that comes out", int(k.s) == s, k.s); var at := spot([6.0, 11.0, 3.0, 2.6, 9.0][s], 1.6)
		run([9.0, 13.0, 8.0, 7.5, 5.0][s], func() -> Vector3: b.hp = maxf(b.hp, float(KsMatryoshka.FLOOR[s]) + 100.0); return at, mv)
		match s:
			0: within("her slam", nums(row("내려찍기")[4]), costs()); within("one every", nums(row("내려찍기")[1]), gaps(began.get("air", [])), 0.1); _shocks(k); _rolls(k)
			1: times("a flower", nums(row("꽃 부메랑")[4])[0], costs()); within("three of them every", nums(row("꽃 부메랑")[1]), gaps(began.get("throw", [])).slice(1), 0.12)
			2:
				var r := row("회전"); within("her spin", nums(r[4]), costs()); within("again every", nums(r[5]), least(gaps(blows.map(func(q: Array) -> float: return q[0]))), 0.05)
				if began.has("spin") and began.has("dizzy"): same("she spins for", nums(r[1])[0], began.dizzy[0] - began.spin[0], 0.1)
			3: within("bumped by them", nums(row("야바위")[4]), costs()); yes("they stand still for", began.has("still"), began.keys())
			4: yes("the baby does nothing to you", blows.is_empty(), blows)
		if s < 4:
			en.damage(b, 99999.0, b.pos + Vector3(0, 2, 0), Vector3.FORWARD, false)
			if int(k.s) == s and b.hp > float(KsMatryoshka.FLOOR[s]): b.hp = float(KsMatryoshka.FLOOR[s]) + 1.0; en.damage(b, 99.0, b.pos + Vector3(0, 2, 0), Vector3.FORWARD, false)
## her slams, the ring they send out jumped each time
func _shocks(k: Dictionary) -> void:
	var room: Vector3 = b.pos; k.mv = ""
	same("her shocks, jumped", 0, sum(goes(2, 3.4, func(_g: int) -> Vector3: b.pos = room; return spot(6.0, 1.6), func(_p: Vector3) -> void: KsMatryoshka._shocks.clear(), stay, func() -> void:
		b.hp = b.max_hp
		if str(k.mv) == "": b.pos = room
		if str(k.mv) in ["lean", "roll"]: k.mv = "", func(p: Vector3) -> bool: return KsMatryoshka._shocks.any(func(s: Dictionary) -> bool: var o := flat(p, s.at) - float(s.r); return o > 1.6 and o < 3.4)))); b.pos = room; k.mv = ""; k.rest = 0.0
## her roll: as far as the page says it comes, and gone by beside you. (What it costs is held by the final check of it, which steps her alone: in
## the game it stops at you and pushes, BUGS.md)
func _rolls(k: Dictionary) -> void:
	var room: Vector3 = b.pos; b.pos = Vector3(0, 0.25, 0); var you := Vector3(0, 0.25, 14.0); k.mv = ""; k.rest = 0.0; b.yaw = 0.0; KsMatryoshka._begin_roll(b, you); you.x = 9.0; var from: Vector3 = b.pos
	run(5.0, func() -> Vector3: b.hp = b.max_hp; return you, func() -> String: return str(k.mv))
	same("so far she rolls", nums(row("구르기")[6])[0], flat(from, b.pos), 1.0); yes("and past you, nine metres aside", blows.is_empty(), blows); b.pos = room; k.mv = ""; k.rest = 0.0

# ---------------- stage 6: on your own ----------------
## a run, and what each of his ways has cost you in it (Folk.dealt): {its name: [[when, how much], ...]}
func felt(secs: float, where: Callable, doing := Callable()) -> Dictionary:
	var fk = en.folk; var d0: Dictionary = fk.dealt.duplicate(); var out := {}
	run(secs, where, func() -> String:
		for q: String in fk.dealt:
			var d := float(fk.dealt[q]) - float(d0.get(q, 0.0)); d0[q] = fk.dealt[q]
			if d > 0.0001: out[q] = out.get(q, []) + [[t, d]]
		return str(doing.call()) if doing.is_valid() else "")
	return out
static func lost(q: Array) -> Array: return q.map(func(x: Array) -> float: return x[1])
static func when(q: Array) -> Array: return q.map(func(x: Array) -> float: return x[0])
func _archmage() -> void:
	go(10); en.alarm(b); var stand: Vector3 = b.pos; var c := Vector3(ElfWood.TC.x, ElfWood.T_F3, ElfWood.TC.y); var at := c
	for q in 16:
		at = c + Vector3(7.0, 0.0, 0.0).rotated(Vector3.UP, 0.4 * q); if Phys.collide_at(at.x, at.y + 0.1, at.z, Player.R, Player.HEIGHT) == null: break
	var all := {}; var called := []
	for part in 3:
		b.hp = b.max_hp * [1.0, 0.6, 0.3][part]; var hp: float = b.hp; var last := [b.pos, []]; var n0: int = en.list.size()
		var got := felt([12.0, 14.0, 12.0][part], func() -> Vector3:
			b.hp = hp; if flat(b.pos, last[0]) > 1.0: last[1].push_back(t)
			last[0] = b.pos; return at)
		for q: String in got: all[q] = all.get(q, []) + lost(got[q])
		within("in part %d he is elsewhere every" % (part + 1), nums(turn("순간 이동", part)).slice(0, 1), gaps(last[1]), 0.12); called.push_back(en.list.size() - n0)
	# his bolts: gone aside from they have you all the same, behind something they do not; the circle walked out of; the sphere's beam jumped
	b.hp = b.max_hp; var k: Dictionary = b.k; var fk = en.folk; var hush := func() -> void: b.hp = b.max_hp; b.pos = stand; k.port = 9.0; k.act = 9.0; k.phase = 1
	b.pos = stand; for i in 20: hush.call(); main.tick(DT)
	lone(); var mz: Vector3 = en.muzzle_of(b) + Vector3(0, 0.5, 0); var cost := []; var two := func(_p: Vector3) -> void: k.burst = Folk.MAGE.fans; k.burst_t = 0.2
	for sp: float in [0.0, 6.2]: cost.push_back(sum(goes(2, 1.3, func(g: int) -> Vector3: return clear(8.0, 8.1, mz, g), two, func(p: Vector3, _t: float) -> Vector3: return aside(p, sp), hush, Callable(), true)))
	yes("gone aside from, his bolts cost as much and more", cost[1] >= cost[0] and cost[0] > 0.0, cost)
	same("behind something, none has you", 0, sum(goes(1, 1.3, func(_g: int) -> Vector3:
		for i in 192:   # (one of the columns round the floor between you)
			var p := c + Vector3(8.6 + 0.4 * (i % 4), 0, 0).rotated(Vector3.UP, i * TAU / 192.0)
			if flat(p, stand) > 7.0 and Phys.collide_at(p.x, p.y + 0.1, p.z, Player.R, Player.HEIGHT) == null and [-0.2, 0.0, 0.2].all(func(o: float) -> bool: return not Phys.line_of_sight(mz, p + aside(p, o) + Vector3(0, 1.2, 0))): return p
		return Vector3.INF, two, stay, hush)))
	var out := [Vector3.ZERO]; same("his circle, walked out of", 0, sum(goes(1, 1.7, func(_g: int) -> Vector3: return at, func(p: Vector3) -> void: fk._rune(p, Folk.MAGE.rune_r, Folk.MAGE.fuse[0], Folk.MAGE.rune), func(p: Vector3, s: float) -> Vector3: return (p - c).slide(Vector3.UP).normalized() * -WALK if s < 0.75 else Vector3.ZERO, func() -> void: hush.call(); k.burst = 0, Callable(), true)))
	var turn_ := float(Folk.BEAM.turn); same("the beam, jumped each time it comes", 0, sum(goes(1, float(Folk.BEAM["for"]), func(_g: int) -> Vector3: return at, func(p: Vector3) -> void: fk.beam_on = true; fk.beam_t = Folk.BEAM["for"]; fk.beam_arms = 2; fk.beam_a = atan2(p.z - c.z, p.x - c.x) + PI * 0.5, stay, func() -> void: hush.call(); k.burst = 0, func(p: Vector3) -> bool:
		return range(2).any(func(i: int) -> bool: var o := wrapf(atan2(p.z - c.z, p.x - c.x) - (float(fk.beam_a) + i * PI), 0.0, TAU); return o > turn_ * 0.2 and o < turn_ * 0.3))))
	times("a bolt of his", nums(row("비전 볼트")[4])[0], all.get("fan", [])); times("a rune", nums(row("룬")[4])[0], all.get("rune", [])); times("the sphere's beam", nums(row("혼천의의 광선")[4])[1], all.get("beam", [])); yes("two called, in his second part alone", called == [0, 2, 0], called)
const INQ_N: int = Hellfolk.INQ.lances
func _inquisitor() -> void:
	go(16); en.alarm(b); b.hp = b.max_hp - 1.0; var s := spot(12.0, 1.6); var all := {}
	for part in 2:
		var hp: float = b.max_hp * [0.99, 0.55][part]; b.hp = hp; var last := [b.pos, []]; var most := [0]
		var got := felt([12.0, 20.0][part], func() -> Vector3:
			b.hp = hp; most[0] = maxi(most[0], en.list.size() - 1); if flat(b.pos, last[0]) > 2.0: last[1].push_back(t)
			last[0] = b.pos; return s)
		for q: String in got: all[q] = all.get(q, []) + lost(got[q])
		if part == 1: within("in his second part he is elsewhere every", nums(turn("자리 옮기기", 1)).slice(0, 1), gaps(last[1]).slice(1), 0.12); yes("so many imps at the most", most[0] <= nums(P.turns[2][1])[0], most[0])
	for i in 4:   # (he does what he likes: on, till he has done both)
		if all.has("judge") and all.has("rune"): break
		b.hp = b.max_hp * 0.55; var got := felt(8.0, func() -> Vector3: b.hp = b.max_hp * 0.55; return s)
		for q: String in got: all[q] = all.get(q, []) + lost(got[q])
	times("his lance", nums(row("심판의 창")[4])[0], all.get("judge", [])); times("his brand", nums(row("낙인")[4])[0], all.get("rune", [])); times("a second's burning", nums(note("화상"))[0], all.get("fire", []))
	# his lances: stepped aside from as each red line shows; his fan: gone aside from at the slowest people's run, from nearer than the page says and further
	var k: Dictionary = b.k; var stand: Vector3 = b.pos; var hush := func() -> void: b.hp = b.max_hp * 0.55; b.pos = stand; k.act = 9.0; k.port = 9.0; k.call = 99.0
	for i in 120: hush.call(); pl.hp = 1e6; main.tick(DT)   # (till what is on its way has gone by)
	lone(); var mz: Vector3 = en.muzzle_of(b); var slow: float = Races.R.values().map(func(q: Dictionary) -> float: return q.speed).min(); var step_ := [0, -9.0, -1.0]
	same("his lances, stepped aside from at the red line", 0, sum(goes(2, 3.6, func(g: int) -> Vector3: return clear(11.0, 3.0, mz, g), func(_p: Vector3) -> void: main.game.burn_t = 0.0; step_.assign([INQ_N, -9.0, -1.0]); k.run = "lance"; k.burst = INQ_N; k.burst_t = 0.2, func(p: Vector3, s: float) -> Vector3:
		if int(k.burst) < int(step_[0]): step_.assign([int(k.burst), s, -float(step_[2])])
		return aside(p, slow) * float(step_[2]) if s - float(step_[1]) < 0.5 else Vector3.ZERO, hush, Callable(), true)))
	var enough: float = nums(row("화염 부채")[6])[0]; var cost := []
	for go_: Array in [[enough + 0.5, slow], [enough - 5.0, slow], [enough - 3.0, 0.0]]: cost.push_back(sum(goes(2, 2.0, func(g: int) -> Vector3: return clear(go_[0], slow * 2.0, mz, g), func(_p: Vector3) -> void: k.run = "fan"; k.burst = Hellfolk.INQ.fan_waves; k.burst_t = 0.2, func(p: Vector3, _t: float) -> Vector3: return aside(p, go_[1]), hush, Callable(), true)))
	yes("gone aside from, his fan has you from nearer and not from further", cost[0] == 0.0 and cost[1] > 0.0, cost); times("his fan", nums(row("화염 부채")[4])[0], [cost[2]])
	# down on the altar: his chain, from nearer than it reaches and from further
	lone(); b.hp = b.max_hp * 0.28; run(7.0, func() -> Vector3: return Vector3.INF); var r := row("사슬 휘두르기"); var far: float = nums(r[2])[0]
	for d: float in [far - 0.5, far + 1.0]:
		var got := felt(7.0, func() -> Vector3: b.hp = b.max_hp * 0.28; return spot(d, 1.6)); var q: Array = got.get("sweep", [])
		if d < far: times("his chain", nums(r[4])[0], lost(q)); within("again every", nums(turn("사슬 휘두르기", 2)).slice(0, 1), gaps(when(q)), 0.05)
		else: yes("his chain does not reach %.1f m" % d, q.is_empty(), q)

# ---------------- stage 6-A: the raid ----------------
func _raid(who: String) -> void:
	Store.settings.realmRace = "elf"; Store.save.top = "hard"; seed(4100 + luck); main.command("start 13"); en = main.enemies; pl = main.player; rm = main.game.rm; md = rm.mode; rm.log_on = true; rm.ai_off = true; b = md.karnok if who == "karnok" else md.baal; t = 0.0
	for f in md.demons():   # (the others are not there; but with Baal down the raid is won)
		if f != b and f != md.baal: f.inv = 0.0; rm.slay(f, rm.me)
	for i in 20: main.tick(DT)
func put(f, at: Vector3) -> void:
	f.pos = at; f.vel = Vector3.ZERO; if f.me: pl.pos = at; pl.vel = Vector3.ZERO; pl.grounded = true
## a run, and what each of his ways has cost you in it: {its name: [[when, how much], ...]}; under its name and a + what it cost the rest of your party
func raided(secs: float, hold: Callable, doing := Callable()) -> Dictionary:
	var out := {}; var seen: int = rm.log.size(); var me = rm.me; was = ""; began = {}
	for i in int(secs / DT):
		if main.state == "cutscene": main.cut.skip()
		if main.game.ended: break
		for f in rm.all: if f.team == me.team: f.hp = f.max_hp; f.inv = 0.0
		hold.call(); main.tick(DT); t += DT; var now := str(doing.call()) if doing.is_valid() else ""
		if now != was: began[now] = began.get(now, []) + [t]; was = now
		for q: Array in rm.log.slice(seen): 
			if q[0] == "hurt": var w := str(q[5]) + ("" if int(q[1]) == int(me.id) else "+"); out[w] = out.get(w, []) + [[t, float(q[3])]]
		seen = rm.log.size()
	return out
## the most that one of them has cost any of your party (the others have armour against some of it, you none)
static func worst(got: Dictionary, w: String) -> Array: var q: Array = lost(got.get(w, []) + got.get(w + "+", [])); return [] if q.is_empty() else [q.max()]
func _karnok() -> void:
	_raid("karnok"); var me = rm.me; var a := atan2(b.pos.z - DemonRoad.TC.y, b.pos.x - DemonRoad.TC.x) + 0.45; var at := Vector3(DemonRoad.TC.x + cos(a) * 12.0, DemonRoad.T_TOP, DemonRoad.TC.y + sin(a) * 12.0); var state := func() -> String: return str(b.brain.get("state", ""))
	for f in md.party(): put(f, at)
	var got := raided(10.0, func() -> void: put(me, at), state); var r := row("유황 사슬 투창"); within("his javelin", nums(r[4]), worst(got, "jav")); within("one every", nums(r[1]), least(gaps(began.get("throw", []))), 0.12)
	at = DemonRoad.stair_point(DemonRoad.SPIRAL * 0.5, 13.0); got = raided(28.0, func() -> void: put(me, at), state); r = row("나선 화염 파동"); var w: Array = got.get("wave", []); within("his wave", nums(r[4]), lost(w)); within("one every", nums(r[1]), gaps(began.get("slam", [])), 0.12)
	var burnt: float = lost(got.get("burn", [])).reduce(func(x: float, y: float) -> float: return x + y, 0.0); within("the burning of one", [nums(r[5])[1] * nums(r[5])[2]], [burnt / maxf(w.size(), 1.0)], 3.0)
	# his javelin gone aside from along the stair, his wave jumped; nobody else there
	var q: Dictionary = b.brain; var off := func() -> void:
		var i := 0
		for f in md.party():
			if f != me: f.hp = f.max_hp; f.pos = Vector3(-60.0 - i, 2.0, 60.0); i += 1
	var hush := func() -> void: off.call(); b.hp = b.max_hp; b.shield = 2000.0
	var along := func(p: Vector3, sp: float) -> Vector3: var st := DemonRoad.on_stair(p); return (DemonRoad.stair_point(float(st[0]) + 3.0, 13.0) - p).slide(Vector3.UP).normalized() * sp if not st.is_empty() else Vector3.ZERO
	var half := func(_g: int) -> Vector3: return DemonRoad.stair_point(DemonRoad.SPIRAL * 0.5, 13.0)
	for i in 700:   # (till what is on its way has gone by, and nothing burns on you)
		hush.call(); q.wave_t = 99.0; q.jav_t = 99.0; put(me, at); me.max_hp = 1e6; me.hp = 1e6; main.tick(DT)
		if md.fiends.waves.is_empty() and i > 200: break
	same("his javelin, gone aside from", 0, sum(goes(3, 1.6, half, func(_p: Vector3) -> void: q.state = "idle"; q.jav_t = 0.2; q.wave_t = 99.0, func(p: Vector3, _t: float) -> Vector3: return along.call(p, 5.3), hush)))
	same("his wave, jumped", 0, sum(goes(1, 7.0, half, func(_p: Vector3) -> void: q.state = "idle"; q.jav_t = 99.0; q.wave_t = 0.1, stay, func() -> void: hush.call(); q.jav_t = 99.0, func(p: Vector3) -> bool: return md.fiends.waves.any(func(w_: Dictionary) -> bool: var o := float(w_.u) - float(DemonRoad.on_stair(p)[0]); return o > 13.0 and o < 26.0))))
	# down on the stair, after you
	at = DemonRoad.stair_point(DemonRoad.SPIRAL * 0.5 - 9.0, 13.0)
	for f in md.party(): put(f, at + Vector3(0, 0, 0.3 * md.party().find(f)))
	for i in 20: main.tick(DT)
	b.shield = 0.0; b.hp = b.max_hp * 0.49; var gone := [0.0]; got = raided(33.0, func() -> void:
		put(me, at)
		if b.inv > 0.0: gone[0] += DT, state)
	yes("nothing gets through while he roars and leaps", gone[0] >= nums(P.notes[2][1])[0] and gone[0] < nums(P.notes[2][1])[0] + 1.0, gone[0]); times("his axe", nums(row("처형 도끼")[4])[0], lost(got.get("axe", []))); times("his whirl", nums(row("사슬 회오리")[4])[1], lost(got.get("spin", [])))
	within("the whirl every", nums(row("사슬 회오리")[1]), gaps(began.get("spin", [])), 0.12); within("the hook every", nums(row("갈고리 납치")[1]), gaps(began.get("hook_warn", [])), 0.5); within("what it ends in", nums(row("갈고리 납치")[4]), worst(got, "execute"))
	# his axe and his whirl, run from at an elf's run; and his axe gone round him from
	var stand: Vector3 = b.pos; var cost := {}; var low := func() -> void: off.call(); b.hp = b.max_hp * 0.45; q.stagger = 0.0; q.hook_t = 99.0
	var by := func(_g: int) -> Vector3:
		b.pos = stand; b.vel = Vector3.ZERO; var u := float(DemonRoad.on_stair(stand)[0]); var way := 1.0 if u < DemonRoad.SPIRAL * 0.5 else -1.0
		for i in range(1, 60):
			var p := DemonRoad.stair_point(u + i * 0.5 * way, 13.0)
			if flat(p, stand) >= 2.6: return p
		return Vector3.INF
	var flee := func(p: Vector3, _t: float) -> Vector3:
		var u := float(DemonRoad.on_stair(p)[0]); var way := signf(u - float(DemonRoad.on_stair(b.pos)[0])); return (DemonRoad.stair_point(clampf(u + 3.0 * way, 1.0, DemonRoad.SPIRAL - 1.0), 13.0) - p).slide(Vector3.UP).normalized() * 6.2
	var round_ := func(p: Vector3, _t: float) -> Vector3: return aside(p, 6.2) if flat(p, b.pos) < 3.0 else aside(p, 6.2) - away(p, 1.5)
	for what: Array in [["axe", stay], ["axe away", flee], ["axe round", round_], ["spin", stay], ["spin away", flee]]:
		var turns: bool = str(what[0]).begins_with("spin"); cost[what[0]] = sum(goes(1, 4.2, by, func(_p: Vector3) -> void: q.state = "spin" if turns else "idle"; q.st = 0.0; q.tick = 0.3; q.cd = 0.3; q.spin_t = 99.0, what[1], low))
	yes("his axe: run from, it never has you; gone round him from, it does", cost.axe > 0.0 and cost["axe away"] == 0.0 and cost["axe round"] > 0.0, cost)
	yes("his whirl: run from as it begins, it costs about half", cost["spin away"] > cost.spin * 0.2 and cost["spin away"] < cost.spin * 0.8, cost)
func _baal() -> void:
	_raid("baal"); var me = rm.me; var i := 0; var floor_: Vector3 = DemonRoad.altar_point(150.0, 14.0); var q: Dictionary = b.brain
	for f in md.party(): put(f, DemonRoad.altar_point(150.0 + i * 55.0, 14.0)); i += 1
	for j in 20: main.tick(DT)
	var o := Vector3(floor_.x - b.pos.x, 0, floor_.z - b.pos.z).normalized(); var state := func() -> String: return str(q.get("state", ""))
	var safe := func() -> void:   # (the chains broken for you)
		for c: Dictionary in q.get("binds", []):
			if float(c.t) < 1.0: c.thing.hp = 0.0
	var got := raided(20.0, func() -> void: safe.call(); b.hp = b.max_hp; put(me, Vector3(b.pos.x, floor_.y, b.pos.z) + o * 5.0), state)
	within("his fan every", nums(row("지옥불 부채꼴")[1]), gaps(began.get("fan", [])), 0.35); within("his claw", nums(row("할퀴기")[4]), lost(got.get("claw", []))); within("again every", nums(row("할퀴기")[1]), least(gaps(when(got.get("claw", [])))), 0.05)
	# his fan, all four of you before him each in the way of one of its fires: over your heads from as near as the page says, at you from further off;
	# there gone aside from; and his claw stepped back from
	var home := Vector3(DemonRoad.AC.x, DemonRoad.A_Y, DemonRoad.AC.y); var over: float = nums(row("지옥불 부채꼴")[6])[0]; var fan := func() -> void: q.state = "fan"; q.st = 0.0; q.waves_left = 3; q.next = 0.3; q.fan_t = 99.0
	var hush := func() -> void: safe.call(); b.hp = b.max_hp; b.pos = home; q.bind_t = 99.0; q.rift_t = 99.0; q.claw_t = 99.0
	for d: float in [over, over * 2.0]:
		fan.call(); got = raided(2.4, func() -> void:
			hush.call(); var j := 0
			for f in md.party(): put(f, Vector3(home.x, floor_.y, home.z) + o.rotated(Vector3.UP, deg_to_rad(20.0 * (j - 1))) * d); j += 1)
		yes("his fan from %.0f m: %s" % [d, "over every head" if d == over else "at all of you"], got.has("hfire") == (d > over) and got.has("hfire+") == (d > over), got)
	var off := func() -> void:
		hush.call(); var j := 0
		for f in md.party():
			if f != me: f.pos = Vector3(-60.0 - j, 2.0, 60.0); j += 1
	var cost := []; var mz := home + Vector3(0, 3.0, 0)
	for sp: float in [0.0, 6.2]: cost.push_back(sum(goes(2, 2.4, func(g: int) -> Vector3: return clear(20.0, 15.0, mz, g), func(_p: Vector3) -> void: fan.call(), func(p: Vector3, _t: float) -> Vector3: return aside(p, sp), off, Callable(), true)))
	yes("run aside from, it costs less than half", cost[1] < cost[0] * 0.5, cost)
	same("his claw, stepped back from", 0, sum(goes(1, 0.9, func(_g: int) -> Vector3: return Vector3(home.x, floor_.y, home.z) + o * 3.5, func(_p: Vector3) -> void: q.state = "claw"; q.st = 0.0; q.claw_t = 99.0; q.fan_t = 99.0, func(p: Vector3, _t: float) -> Vector3: return away(p, 6.2), off)))
	i = 0
	for f in md.party(): put(f, DemonRoad.altar_point(150.0 + i * 55.0, 14.0)); i += 1
	q.fan_t = 1.0; q.claw_t = 1.0
	# up in the sky
	b.hp = b.max_hp * 0.64; var inv := [0.0]; var on := {"sun": [], "shower": [], "drain": []}; var now := {}; got = raided(41.0, func() -> void:
		b.hp = maxf(b.hp, b.max_hp * 0.5); put(me, floor_)
		if b.inv > 0.0: inv[0] += DT
		for w: String in on:   # (when each was begun)
			if q.has(w) and not now.get(w, false): on[w].push_back(t)
			now[w] = q.has(w), state)
	same("so high he hangs", nums(turn("자리", 1))[0], b.pos.y - floor_.y, 0.1); same("the change: nothing gets through for", nums(note("페이즈가 바뀔 때"))[0], inv[0], 0.4)
	within("his sun", nums(row("심연의 태양")[4]), lost(got.get("sun", []))); within("a meteor", nums(row("연옥의 유성우")[4]), worst(got, "meteor")); within("a shower every", nums(row("연옥의 유성우")[1]).slice(0, 1), gaps(on.shower), 0.12); within("his draining every", nums(row("영혼 흡수 광선")[1]), gaps(on.drain), 5.1)
	# the altar broken
	b.hp = b.max_hp * 0.29; got = raided(20.0, func() -> void: b.hp = maxf(b.hp, b.max_hp * 0.2); put(me, DemonRoad.altar_point(150.0, 9.0)), state)
	within("then his fan every", [nums(row("지옥불 부채꼴")[1])[0] / float(Fiends.BAAL.rage)], gaps(began.get("fan", [])), 0.12); within("his sword every", nums(row("3연격 마그마 검기")[1]), gaps(began.get("sword", [])), 0.12)
	# (the first two swings of it run back from, the ring jumped)
	var seen: int = rm.log.size(); goes(1, 4.0, func(_g: int) -> Vector3: return DemonRoad.altar_point(150.0, 5.0), func(_p: Vector3) -> void: b.pos = home; q.state = "sword"; q.st = 0.0; q.swings = 0; q.next = 0.5; q.sword_t = 99.0, func(p: Vector3, _t: float) -> Vector3: return away(p, 6.2) if flat(p, b.pos) < 9.5 else Vector3.ZERO, func() -> void: off.call(); b.hp = b.max_hp * 0.25; q.fan_t = 99.0,
		func(p: Vector3) -> bool: return md.fiends.waves.any(func(w_: Dictionary) -> bool: var far := flat(p, w_.at) - float(w_.r); return far > 2.0 and far < 14.0 * 0.32))
	var hurt: Array = rm.log.slice(seen).filter(func(x: Array) -> bool: return x[0] == "hurt" and int(x[1]) == int(me.id) and str(x[5]) == "magma"); yes("his sword: run back from twice and jumped once, it never has you", hurt.is_empty(), hurt)
	b.hp = b.max_hp * 0.09; got = raided(14.0, func() -> void: put(me, DemonRoad.altar_point(150.0, 9.0)), state); var e: Array = began.get("eclipse", []); yes("the eclipse", e.size() == 1 and not got.get("eclipse", []).is_empty(), [e, got.keys()])
	if not e.is_empty() and not got.get("eclipse", []).is_empty(): same("ends it after", nums(row("종말의 일식")[5])[0], when(got.eclipse)[0] - e[0], 0.12)

# ---------------- the last chapter ----------------
## 최종장2 begun where he is (its fifth goal), so hard; who stands about him: how many of each
func _to_chief(mode: String) -> Dictionary:
	Store.save.mode = mode; Store.save.top = mode; Store.save.asl = {"at": 4, "time": 0, "coins": 0}; Assault.from = 4; go(26, false); var f: Assault = main.world.field.fight; var all := {}
	for q: Skirmish.Man in f.squads.guard.men: all[q.e.type] = int(all.get(q.e.type, 0)) + 1
	return all
## (by himself: his men away, your own two waiting where they are, who would draw his fire)
func _chief_alone(f: Assault) -> void:
	for q: Skirmish.Man in f.sk.men.values():
		if q != f.chief: f.sk.men.erase(q.e); en.vanish(q.e); q.over()
	for s in f.sk.squads: s.men.clear()
	f.chief.sq.men.push_back(f.chief); f.sk.tokens.clear(); f.mates.wait()
func _chief() -> void:
	var all := _to_chief("hard"); var f: Assault = main.world.field.fight; var sk := f.sk; var ch := f.chief; yes("he is the boss there", ch != null and b == ch.e); if ch == null: return
	yes("so many about him", nums(note("호위")) == [float(all.para), float(all.para_mg)], all); _chief_alone(f); var home: Vector2 = ch.p2()
	var face := func(hp := 1.0) -> void: pl.yaw = atan2(-(b.pos.x - pl.pos.x), -(b.pos.z - pl.pos.z)); b.hp = b.max_hp * hp   # (whoever of theirs you do not look at does not shoot: godot/BUGS.md)
	# his bursts, you in the open twenty metres off: how many rounds, how many of them as he stands up, what one costs; and his grenades, one after another since you will not walk off
	var r := row("길게 쏘기"); var g := row("수류탄"); var S := {"left": 0, "n": [], "k": 0, "each": [], "st": ""}; var s := spot(20.0)
	run(58.0, func() -> Vector3: face.call(); return s, func() -> String:
		if ch.left > int(S.left): S.n.push_back(float(ch.left)); S.k += 1
		if ch.st != str(S.st):
			if S.st == "up" and S.k > 0: S.each.push_back(float(S.k))
			S.k = 0; S.st = ch.st
		S.left = ch.left; return ch.st)
	var thrown: Array = began.get("throw", []); var rounds: Array = nums(r[1])
	within("so many rounds in a burst of his", rounds.slice(0, 2), S.n, 0.0); yes("...and not always as many", S.n.size() > 12 and S.n.max() - S.n.min() >= 4.0, S.n)
	yes("no more bursts than that as he stands up", not S.each.is_empty() and S.each.max() <= rounds[3], S.each); times("a round of his costs", nums(r[4])[0], blows.filter(func(q: Array) -> bool: return q[1] < 30.0).map(func(q: Array) -> float: return q[1]))
	yes("the first grenade is no sooner than you have stood there so long", not thrown.is_empty() and thrown[0] > nums(g[1])[0], thrown)
	within("one every so many seconds, taken all together", nums(g[1]).slice(1, 3), [(float(thrown.back() if not thrown.is_empty() else 0.0) - float(thrown.front() if not thrown.is_empty() else 0.0)) / maxf(1.0, thrown.size() - 1.0)], 1.0)
	# one grenade of his, from where he stood at first: stood for; walked aside from once he has called out, where there is room to
	ch.order = ""; ch._leave(); ch.hold_at(home); var room_ := func(i: int) -> Vector3:
		for d: float in [18.0, 16.0, 20.0, 14.0, 22.0, 12.0]: var q := clear(d, 13.0, b.pos + Vector3(0, 1.4, 0), i % 2); if q.is_finite(): return q
		return Vector3.INF
	var lob := func(_p: Vector3) -> void: main.game.proj.clear(); ch.nades = 99; ch.order = ""; ch._go_as_told("nade")
	var held := func() -> void: face.call(); ch.shows = 0; ch.left = 0; ch.rest = 9.0; sk.nade_t = 99.0
	var stood := goes(4, 4.6, room_, lob, stay, held); yes("a grenade of his stood for", stood.min() > 20.0 and stood.max() <= nums(g[4])[0] and stood.max() > nums(g[4])[0] * 0.7, stood)
	same("...and walked aside from", 0.0, sum(goes(4, 4.6, room_, lob, func(p: Vector3, secs: float) -> Vector3: return aside(p, WALK) if secs > 0.6 else Vector3.ZERO, held)), 0.0)
	var reach: float = nums(g[5])[0]; var by_: Vector3 = room_.call(0)
	for k: float in [reach - 0.9, reach + 0.4]:   # (one let fall so far beside you)
		var o := {"d": INF}; var c0 := by_ + aside(by_, k); main.game.proj.clear(); main.game.proj.egrenade(c0 + Vector3(0, 0.3, 0), c0, "nade")
		run(3.2, func() -> Vector3:
			held.call()
			for q: Dictionary in main.game.proj.list: if q.kind == "egren": o.d = (q.pos as Vector3).distance_to(by_ + Vector3(0, 0.9, 0))
			return by_)
		var hurt := sum(blows.map(func(q: Array) -> float: return q[1])); yes("...and it reaches you from so far and no farther", absf(o.d - reach) < 1.3 and (hurt > 0.0) == (o.d < reach), [o.d, hurt])
	# he still there, you out of his sight in the middle of a burst: how long he goes on beginning others at where he saw you; and what they cost you
	main.game.proj.clear(); ch.order = ""; s = spot(22.0); var hid := Vector3.INF; var to_him: Vector3 = (b.pos - s).normalized(); var by := Vector3(-to_him.z, 0, to_him.x)
	for i in 160:   # (behind a wall for good: no line from about his muzzle to any part of you)
		if hid.is_finite(): break
		var q: Vector2 = sk.ways.open_at(Vector2(s.x, s.z) + Vector2.from_angle(TAU * i / 32.0) * (6.0 + 2.0 * int(i / 32.0))); var w := Vector3(q.x, Covers.foot(q, 0.5), q.y); var seen := false
		for a: Vector2 in [Vector2(0, 1.6), Vector2(-0.8, 1.45), Vector2(0.8, 1.45), Vector2(0, 1.0)]:
			for z: Vector2 in [Vector2(0, 1.6), Vector2(-0.6, 1.0), Vector2(0.6, 1.0), Vector2(-0.6, 0.3), Vector2(0.6, 0.3)]: if Phys.line_of_sight(b.pos + by * a.x + Vector3(0, a.y, 0), w + by * z.x + Vector3(0, z.y, 0)): seen = true
		if not seen: hid = w
	yes("somewhere he cannot see you", hid.is_finite()); var last := []; var found := 0.0
	for i in 3:
		var H := {"left": 0, "gone": -1.0, "last": 0.0}; ch.wait = 0.0; ch.go("open"); ch.mag = int(ch.K.mag)   # (stood up by hand: what he still had to wait behind his cover is over)
		run(16.0, func() -> Vector3:
			face.call(); sk.nade_t = 99.0; ch.order = ""; if H.gone < 0.0 and ch.left > 0 and ch.sees: H.gone = t
			return s if H.gone < 0.0 else hid, func() -> String:
			if ch.left > int(H.left) and H.gone >= 0.0: H.last = maxf(H.last, t - float(H.gone))
			H.left = ch.left; return "")
		if H.gone > 0.0: last.push_back(H.last)
		found += sum(blows.filter(func(q: Array) -> bool: return q[0] > float(H.gone) + 0.5).map(func(q: Array) -> float: return q[1]))
	var blind: float = nums(note("숨은 나를"))[0]; yes("out of his sight he goes on at where he saw you, so long and no longer", last.size() == 3 and last.max() > blind * 0.4 and last.max() <= blind + 0.35, [last, blind]); same("...and none of it finds you", 0.0, found, 0.0)
	# his parts: where each begins, how many come down to him, the smoke, and that he goes somewhere else
	f.planes.clear(); ch.fixed = Vector2.INF; ch.wait = 0.0; ch.go("open"); s = spot(24.0)
	for i in 2:
		var at: float = P.lines[i + 1]; b.hp = b.max_hp * (at + 0.01); main.tick(DT); var before := f.phase; var from: Vector2 = ch.p2(); b.hp = b.max_hp * (at - 0.01); main.tick(DT)
		yes("his part %d begins there" % (i + 2), before == i + 1 and f.phase == i + 2, [before, f.phase]); same("...so many come down to him", nums(turn("낙하산병", i + 1))[0], f.planes[-1].all if not f.planes.is_empty() else -1, 0.0)
		if i > 0: continue
		same("...the smoke he goes back through stays", nums(note("연막"))[1], sk.smokes[-1][1] if not sk.smokes.is_empty() else -1.0, 0.05)
		var far := [0.0]; run(9.0, func() -> Vector3: face.call(at - 0.01); far[0] = maxf(far[0], ch.p2().distance_to(from)); return s); yes("...and he goes back to somewhere else", far[0] > 5.0, far); f.planes.clear()
	same("a magazine of his", nums(note("장전"))[0], ch.K.mag, 0.0)
	# the easy mode: his health, what a round costs, how many come the second time
	_to_chief("easy"); f = main.world.field.fight; ch = f.chief; _chief_alone(f); same("his health on the easy mode", nums(note("이지모드"))[0], b.max_hp, 0.0)
	ch.hold_at(home); ch.wait = 0.0; ch.go("open"); s = spot(12.0); run(20.0, func() -> Vector3: face.call(); f.sk.nade_t = 99.0; return s); var one: float = nums(r[4])[0] * 0.5; var got: Array = blows.map(func(q: Array) -> float: return q[1]); yes("...and a round of his half as much there", got.size() > 5 and got.all(func(q: float) -> bool: return q == roundf(one)), got)
	b.hp = b.max_hp * (float(P.lines[1]) - 0.01); main.tick(DT); b.hp = b.max_hp * (float(P.lines[2]) - 0.01); main.tick(DT); same("...and so many come down to him the second time", nums(turn("낙하산병", 2))[1], f.planes[-1].all if not f.planes.is_empty() else -1, 0.0)
	Store.save.mode = "hard"; Store.save.top = "hard"

# ---------------- stage 8-1 (1.117.0) ----------------
func _kim() -> void:
	go(Store.ST_PALACE, false); var W: Palace = main.world.palace; yes("he is the boss there", b != null and b == W.boss); if b == null: return
	var men := func(up: bool) -> Array: return en.list.filter(func(e) -> bool: return e != b and e.alive and (e.pos.y > 500.0 if up else (e.pos.y > Palace.F2 - 0.1 and absf(e.pos.x) < 50.0 and e.pos.z < -74.0 and e.pos.z > -150.0))).map(func(e) -> float: return float(e.max_hp))
	var says := nums(turn("곁의 호위병", 0)); var there: Array = men.call(false); yes("so many of his guard in his hall, of so much health each", there.size() == int(says[0]) and there.all(func(h: float) -> bool: return h == says[1]), [there, says]); lone()
	# his shots, you fifteen metres off in the open; from how far; run round him against standing there
	en.alarm(b); var home := Vector3(0, Palace.F2, -112.0); b.pos = home; var r := row("황금 데저트 이글"); var far: float = nums(r[2])[0]; var s := spot(15.0); var firing := func() -> String: return "burst" if b.burst > 0 else "-"
	run(16.0, func() -> Vector3: b.pos = home; return s, firing)
	within("a shot of his costs", nums(r[4]), costs()); yes("he fires, and again", began.get("burst", []).size() > 8, began); within("one every so many seconds", nums(r[1]), gaps(began.get("burst", [])))
	for d: float in [far - 0.5, far + 0.6]:
		var q := spot(d); b.state = "move"; b.no_los = 0.0; b.burst = 0; run(3.5, func() -> Vector3: b.pos = home; return q, firing)
		yes("he fires at you from %.1f m" % d if d < far else "from %.1f m he does not" % d, q.is_finite() and began.has("burst") == (d < far), [q, began])
	var cost := []; var side := [1.0]
	for sp: float in [0.0, RUN]: cost.push_back(sum(goes(1, 24.0, func(_g: int) -> Vector3: return spot(15.0), func(_p: Vector3) -> void: b.state = "move", func(p: Vector3, _t: float) -> Vector3:
		var v := aside(p, sp) * float(side[0]); var q := step(p, v)
		if sp > 0.0 and (q.distance_to(p) < sp * DT * 0.5 or not Phys.line_of_sight(b.pos + Vector3(0, 1.3, 0), q + Vector3(0, 1.2, 0))): side[0] = -float(side[0]); return Vector3.ZERO
		return v, func() -> void: b.pos = home)))
	yes("run round him, less than three quarters of what standing costs", cost[1] < cost[0] * 0.75, cost)
	b.pos = Vector3(60.0, Palace.F2, -60.0); main.tick(DT); yes("he does not leave his hall", absf(b.pos.x) <= Palace.HALL.x + 0.2 and b.pos.z <= Palace.HALL.y + 0.2, b.pos)
	# where the second part begins, whatever the shot that began it took; who is up there with him
	var at: float = P.lines[1]; b.hp = b.max_hp * (at + 0.01); main.tick(DT); var before := W.phase; en.damage(b, b.max_hp * 0.2, b.pos, Vector3(0, 0, -1), false); main.tick(DT)
	yes("his second part begins there, up on the deck", before == "throne" and W.phase == "deck", [before, W.phase]); same("...so high", nums(turn("자리", 1))[0], b.pos.y, 0.2); same("...with so much health left", nums(note("달아날 때"))[1], b.hp, 0.5)
	says = nums(turn("곁의 호위병", 1)); there = men.call(true); yes("...so many of his guard about him, of so much health each", there.size() == int(says[0]) and there.all(func(h: float) -> bool: return h == says[1]), [there, says]); lone()
	# the lift: up in so many seconds, and down again when it is stepped on once more
	for up: bool in [true, false]:
		pl.pos = Vector3(Palace.LIFT.x + 6.0, Palace.F2 if up else Palace.F3, Palace.LIFT.y); main.tick(DT); pl.pos.x = Palace.LIFT.x; var secs := 0.0
		while secs < 20.0:
			pl.hp = pl.max_hp; main.tick(DT); secs += DT
			if not W.on_car: break
		same("the lift takes you %s in" % ("up" if up else "down again"), nums(turn("자리", 1))[1], secs, 0.1); same("...all the way", Palace.F3 if up else Palace.F2, pl.pos.y, 0.2)
	# up there, a pillar between the two of you: he comes round it
	var found := []; var c := Palace.LIFT
	for q: Vector2 in [Vector2(20, 7.5), Vector2(-7.5, 20), Vector2(-20, -7.5)]:
		var o := Vector2(signf(q.x), 0) if absf(q.x) > 10.0 else Vector2(0, signf(q.y)); var me := Vector3(c.x + q.x + o.x * 2.6, Palace.F3, c.y + q.y + o.y * 2.6); b.pos = Vector3(c.x + q.x - o.x * 4.2, Palace.F3, c.y + q.y - o.y * 4.2); b.alert = true; b.state = "move"; b.los = false; b.los_t = 0.0; b.no_los = 9.0
		var hid := not Phys.line_of_sight(b.pos + Vector3(0, 1.5, 0), me + Vector3(0, 1.6, 0)); var saw := [99.0]; var t0 := t; run(6.0, func() -> Vector3: saw[0] = minf(saw[0], t - t0) if b.los else saw[0]; return me); found.push_back([hid, snappedf(saw[0], 0.1)])
	yes("behind a pillar he comes round it to you", found.all(func(q: Array) -> bool: return q[0] and q[1] < 5.0), found)
	yes("no potion lies up there, and one does by the stair to his hall", not Palace.POTIONS.any(func(p: Vector3) -> bool: return p.y > 500.0) and Palace.POTIONS.any(func(p: Vector3) -> bool: return p.y == Palace.F2 and p.z > -74.0))
	en.damage(b, 1e6, b.pos, Vector3(0, 0, -1), false); yes("he falls, and it is won there and then, with no chest", main.game.ended and main.game.result == "clear" and W.phase == "over" and main.game.loot.pending() == null, [main.game.ended, main.game.result, W.phase])
