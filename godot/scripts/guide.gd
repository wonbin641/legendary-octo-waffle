class_name Guide
extends Node
## 거인의 부인 in your ear ((다음 버전), the owner's: a guide for those who find it hard, and one who may be turned down): the giant's
## wife, found in his medicine store at the end of 5-2 (GiantSecret) and grown as small as your ear with her own 작아지는 약, tells you
## from in there what to do as the fight goes: which way to step out of a blow, when to jump, what to shoot and when, where the health
## lies. You are asked once whether you want her, as that film ends (Main.ask_guide); the settings' switch turns her on or off at any
## time, in the middle of a fight too.
## - She only looks. Nothing in the fight is other than it is without her, and she draws none of the game's numbers.
## - Her rules lie in scripts/guide/, a file a stage and GuideCommon for all of them. They put orders forward with order(), and the
##   best of those that are due is said: an urgent one (a blow on its way) cuts in on a calm one, a calm one waits its turn.
## - What she has told you often she tells you ever more seldom; hurt by it all the same, you hear it again the next time. And she
##   leaves you air: between two urgent ones BEAT, and quiet between the calm ones. Only what matters most (HEAVY: a boss's blow on
##   its way to where you stand, a jump) she tells you every time. A calm one that an urgent one cut off before you can have read it
##   is as if not said yet: it comes again as soon as there is quiet (AGAIN times at most).
## - The game's own words go first (its hints, which it says but once): a calm line waits till they are gone.
## - Any other stage has her too: Guide.rule(stage, func(G: Guide) -> void: G.order("key", "line", 2.0, {…})), looked at five times a
##   second, or Guide.tell("line") from anywhere. What she would choose for you goes into main.ask_choice's "advice" and "why" (Choice).

const LEAST := 2.6; const LETTER := 0.09        # how long a line stays: a second and so much for each of its letters, LEAST at least (s)
const GAP := 2.4; const AFTER := 0.9            # quiet between two calm lines; and after an urgent one, before a calm one
const AGAIN := 2                                # a calm one cut off before half its time comes again, so often
const HOLD := 0.9                               # an urgent one is not cut short by another urgent one for so long; by one that matters more, 0.55 of that
const BEAT := 4.6                               # ...and from one's beginning to the next one's so long, unless it matters more than that one did
const HEAVY := 8.6                              # one that matters so much (its prio: a boss's blow, a jump) is told every time: it waits for no other, and never tires
const SLOW := 0.2                               # how often the calm rules look
const EVERY := 16.0; const URGENT := 4.6        # a line (its key) comes again after so long at the soonest, a calm one, an urgent one ("every")
const TIRED := 0.6; const MOST := 6.0           # ...so much more of that each time it has been said, up to so many times as long
const SORE := 1.2                               # hurt so soon after a danger she knows of: that danger's line is as if said but once
const PRAISE := 45.0                            # a danger she has told you of gone by, and you unhurt: a word of praise, so often at most
const TOLD := 99.0                              # how much a line of its own matters (tell): before every order
const LONGEST := 28; const SHORT := 16          # how many letters a line has at most, an urgent one (the checks)
const WELL := ["잘하셨어요!", "바로 그거예요!", "훌륭해요!"]

## what you are asked, once (Main.ask_guide)
const ASK := {"title": "거인의 부인의 안내를 받을까요?", "text": "귓속에서 피할 곳과 쏠 곳, 뛸 때를 알려 줍니다 · 설정에서 언제든 바꿀 수 있습니다", "of": ["안내를 받습니다", "혼자 가겠습니다"]}

static var me: Guide = null
static var _more := {}                          # other stages' rules (rule())

var game: Game; var you: Player
var rules: Array[GuideRules] = []
var clock := 0.0
var now := {}                                   # what she is saying: {key, text, urgent, prio, t, dur, at, foe}
var told: Array = []                            # everything she has said in this fight: [when, key, line] (the checks)
var _rec := {}; var _seen := {}; var _best := {}; var _hp := 0.0; var _quiet := 9.0; var _slow := 0.0; var _praised := -20.0; var _danger := ""; var _danger_t := -99.0; var _hurt_t := -99.0; var _hot_t := -99.0; var _hot_p := 0.0; var _was := false; var _cut := {}

# ---------------- whether she is with you ----------------
static func has() -> bool: return Potion.has()
static func asked() -> bool: return Store.settings.get("seen") is Dictionary and (Store.settings.seen as Dictionary).get("guide", false) == true
## yours to be asked, and not asked yet
static func due() -> bool: return has() and not asked()
static func on() -> bool: return has() and bool(Store.settings.get("guide", false))
static func answer(yes: bool) -> void:
	if not (Store.settings.get("seen") is Dictionary): Store.settings.seen = {}
	Store.settings.guide = yes; Store.settings.seen["guide"] = true; Store.persist_settings()
static func covers(stage: int) -> bool: return Store.is_toy(stage) or _more.has(stage)
static func rule(stage: int, look: Callable) -> void: _more[stage] = look
static func joins(g: Game) -> bool: return g.rm == null and g.tm == null and has() and covers(g.stage)
static func make(g: Game) -> Guide:
	me = Guide.new(); me.name = "Guide"; me.game = g; me.you = g.player; me._hp = g.player.hp; g.enemies.add_child(me)
	match g.stage:
		Store.ST_TOY: me.rules.push_back(GuideToys.new())
		Store.ST_TOY_KITCHEN: me.rules.push_back(GuideKitchen.new())
		Store.ST_TOY_BATH: me.rules.push_back(GuideGiant.new())
		Store.ST_TOY_LIVING: me.rules.push_back(GuideLiving.new())
	me.rules.push_back(GuideCommon.new())
	for r in me.rules: r.G = me; r.g = g; r.you = g.player; r.began()
	return me
## the settings' row for her, once she is there to be asked (Ui._settings_rows)
static func row(ui: Ui, into: VBoxContainer) -> void:
	if not has(): return
	var r := ui._two_row(into, "부인의 안내", [[true, "켜기"], [false, "끄기"]], on(), func(v) -> void: answer(bool(v))); r.remove_meta("two"); r.set_meta("guide", true)   # (chosen here it is an answer as well: she does not ask again; "two": 시점 and 주인공)
	into.add_child(ui.lbl("귓속에 앉은 거인의 부인이 피할 곳과 쏠 곳, 뛸 때를 그때그때 말해 줍니다 (지금은 스테이지 5의 방들). 싸우는 중에도 켜고 끌 수 있습니다.", ui.f_body, 12, Ui.STEEL, true))
func leave() -> void:
	if me == self: me = null
	rules.clear(); queue_free()

# ---------------- what is put forward, and what is said ----------------
## has this one been said too lately (or too often) to be said now?
func waits(key: String, every := EVERY, tires := true) -> bool:
	var r: Dictionary = _rec.get(key, {}); return not r.is_empty() and clock < float(r.at) + every * (minf(1.0 + TIRED * (int(r.n) - 1), MOST) if tires else 1.0)
## would an urgent one that matters so much be said now, or is it too soon after the last? (asked before the way out of a danger is searched)
func may(prio: float) -> bool: return prio >= HEAVY or prio > _hot_p or clock - _hot_t >= BEAT
## an order: the line, and how much it matters beside the others of its kind (prio). o: "urgent" (cuts in on a calm one), "every" (s),
## "at" (a place) or "foe" (an enemy) to mark on the screen, "for" (s, how long it stays), "danger" (hurt after it: said anew)
func order(key: String, text: String, prio := 1.0, o := {}) -> void:
	var u: bool = o.get("urgent", false)
	if o.get("danger", u): _seen[key] = clock
	if waits(key, float(o.get("every", URGENT if u else EVERY)), prio < HEAVY) or (u and not may(prio)): return
	if _best.is_empty() or (u and not _best.urgent) or (u == _best.urgent and prio > float(_best.prio)): _best = {"key": key, "text": text, "prio": prio, "urgent": u, "at": o.get("at", Vector3.INF), "foe": o.get("foe"), "for": float(o.get("for", 0.0)), "danger": o.get("danger", u)}
## a line of its own, at once (another stage's, a story's): over whatever she is saying
static func tell(text: String, o := {}) -> void:
	if me == null or not on(): return
	me._say({"key": str(o.get("key", "told")), "text": text, "prio": TOLD, "urgent": bool(o.get("urgent", false)), "at": o.get("at", Vector3.INF), "foe": o.get("foe"), "for": float(o.get("for", 0.0)), "danger": false})
static func lasts(text: String) -> float: return maxf(LEAST, 1.0 + text.length() * LETTER)
func _say(b: Dictionary) -> void:
	var r: Dictionary = _rec.get(b.key, {"n": 0, "at": 0.0}); r.n += 1; r.at = clock; _rec[b.key] = r; told.push_back([clock, b.key, b.text]); if told.size() > 400: told.pop_front()
	now = {"key": b.key, "text": b.text, "urgent": b.urgent, "prio": float(b.prio), "t": 0.0, "dur": float(b.for) if float(b.for) > 0.0 else (1.7 if b.urgent and str(b.text).length() <= SHORT else lasts(b.text)), "at": b.at, "foe": b.foe}
	_was = b.urgent; if b.danger: _danger = b.key; _danger_t = clock
	if b.urgent: _hot_t = clock; _hot_p = float(b.prio)
	Snd.play("guide_now" if b.urgent else "guide_say", 0.62 if b.urgent else 0.5, null, true)
func hush() -> void: now = {}; _best = {}; _quiet = 0.0
## a calm line broken off before you could read it, the game having a word of its own to say just there (GuideUi): as if not said yet
func unsay() -> void:
	var r: Dictionary = _rec.get(now.get("key", ""), {})
	if not r.is_empty():
		r.n = int(r.n) - 1; r.at = clock - EVERY * MOST
		if int(r.n) <= 0: _rec.erase(now.key)
	now = {}; _quiet = 0.0
func _pick() -> void:
	if _best.is_empty(): return
	var b := _best; _best = {}
	if now.is_empty():
		if b.urgent or (_quiet >= (AFTER if _was else GAP) and not GuideUi.reads()): _say(b)
	elif b.urgent and not (now.urgent and (float(now.t) < HOLD * (0.55 if float(b.prio) > float(now.prio) else 1.0) or (now.key == b.key and now.text == b.text))):
		if not now.urgent and float(now.prio) < TOLD and float(now.t) < 0.5 * float(now.dur) and int(_cut.get(now.key, 0)) < AGAIN: _cut[now.key] = int(_cut.get(now.key, 0)) + 1; unsay()
		_say(b)

# ---------------- once a frame ----------------
func update(dt: float) -> void:
	if not on():
		if not now.is_empty(): hush()
		_hp = you.hp; return
	clock += dt
	if you.hp < _hp - 0.5: _hurt()
	_hp = you.hp
	if now.is_empty(): _quiet += dt
	else:
		now.t += dt
		if float(now.t) >= float(now.dur) or (now.foe != null and not (now.foe as Enemies.Foe).alive and float(now.t) > 1.0): now = {}; _quiet = 0.0
	if you.hp <= 0.0: return
	if you.chute:   # (on the way down, the room under you: how it goes there)
		if clock > 1.0: for r in rules: r.hello()
		_pick(); return
	for r in rules: r.quick(dt)
	_slow -= dt
	if _slow <= 0.0:
		_slow = SLOW
		for r in rules: r.hello(); r.slow(SLOW)
		if _more.has(game.stage): (_more[game.stage] as Callable).call(self)
		_well()
	_pick()
## what she knew was coming has struck you: you hear of it the next time, however often she has told you
func _hurt() -> void:
	_hurt_t = clock
	for k: String in _seen: if clock - float(_seen[k]) < SORE and _rec.has(k): _rec[k].n = 1
func _well() -> void:
	if _danger == "" or clock - float(_seen.get(_danger, -99.0)) < 0.6: return
	if _hurt_t >= _danger_t or clock - _danger_t > 5.0 or clock - _praised < PRAISE: _danger = ""; return
	if not now.is_empty() or _quiet < 0.3: return   # (as soon as she is done with what she was saying)
	_danger = ""; _praised = clock; _quiet = GAP; order("well", WELL[told.size() % WELL.size()], 9.0, {"every": 0.0})
