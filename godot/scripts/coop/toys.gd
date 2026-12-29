class_name CrewToys
extends CrewPart
## The toys of stage 5 in 협동 (1.113.0): the four kinds of 5 and 5-2 (soldier, figure, RC car, brick), and what those of 5-1's
## kitchen (CrewKitchen) and 5-3's living room (CrewLiving) have in common with them. Where each is, and whom it goes for, is Crew's own;
## here is what else there is to agree about:
##   a move          whatever a toy winds up for (KitchenFoes.start, LivingFoes.start) is begun by the copy that keeps it, and by the others
##                   as that word comes ("go"), with its warning on the same place and as long still to go. Of themselves they begin nothing
##                   there (minds): what follows of a move once begun they do as it is done here
##   what each is at a state that lasts (fix), as the ship's robots
##   the train       (the vacuum, the duck, the airship) carries and pushes, so it is to be at the same place: by the host's clock
##   brick figures   the wall one builds, the bricks that fall off it and go on again; which of these lie about, by the host's word (1.120.0)

var tf: ToyFoes
var rm = null                    # the room (ToyRoom, ToyKitchen, ToyBathroom, ToyLiving)
var _go := {}                    # moves begun here in this frame, to be told at its end: id -> [verb, tel, at, r, to, half]
var _train_t := 0.0; var _lag := 0.0
var begun := 0; var known := 0   # (for the checks: moves begun by the keeper's word, and those that had begun here by then)

const TRAIN_T := 4.0             # how often the host's copy says where the train is (s)
const CATCH := 1.2               # how much faster or slower it goes to be there (m/s), and what is too far for that (m)
const TOO_FAR := 3.0

func _init(crew: Crew) -> void: super(crew); tf = c.en.toys; rm = c.game.world.toy
func end() -> void: tf = null; rm = null; _go.clear(); super()

# ---------------- a move ----------------
## what else of a toy goes with its move, by its kind: names in e.k, a time (of its own clock) with an @
const WITH := {
	"candybox": ["left", "@next", "lead", "mag"], "mugsaucer": ["left", "@next"], "dipbird": ["spot", "hitdone", "sip", "th_hit", "len_hit"], "icepenguin": ["land"], "gummy": ["land"],
	"panegg": ["land", "hitdone"], "pepper": ["land", "aim", "hitdone"], "cooker": ["land", "puffs", "@next", "left", "thrown", "did", "p", "hot", "cool", "opened"],
	"tumbler": ["hit_done", "band"], "jackbox": ["note", "crank_hits", "aim"], "spintop": ["rdir", "run", "hit_done"], "nutcracker": ["ld", "lt", "lhit"],
	"marionette": ["mst", "land", "shake", "jn", "jt", "@spin_until"], "bubblefrog": ["swelled"], "matryoshka": ["mv", "q", "span", "roll_yaw", "rhit", "lean_thud", "thrown", "@at0"]}
## what is heard as it is begun
const HEARD := {
	"fruit ram": ["toy_k_squeak", 0.6], "candybox fire": ["toy_k_candy_cock", 0.8], "cooker blow": ["toy_k_whistle", 1.0], "cooker smack": ["toy_k_swell", 0.7], "cooker breath": ["toy_k_suck", 1.0],
	"cooker rice": ["toy_k_scoop", 0.9], "gummy spit": ["toy_k_swell", 1.0], "dipbird peck": ["toy_k_gurgle", 1.0], "icepenguin flop": ["toy_k_squawk", 0.7], "icepenguin coast": ["toy_k_slide", 0.5],
	"pepper itch": ["toy_k_sniff", 0.9], "pepper shake": ["toy_k_uncap", 0.7], "ballerina glint": ["toy_bal_shimmer", 0.85], "marionette juggle": ["toy_mar_juggle", 0.4], "marionette drop": ["toy_mar_clack", 0.5]}

## its own clock on this copy (each copy's runs from its own start)
static func clock(e: Enemies.Foe) -> float: return KitchenFoes.now() if e.k.has("kk") else WaltzClock.game_t
## a friend's: it is resting there for as long as it is his
const HOLD := 0.3
func minds(e: Enemies.Foe) -> void: if e.k.has("ks"): e.k.rest = maxf(float(e.k.get("rest", 0.0)), clock(e) + HOLD)
## one of ours has begun a move (KitchenFoes.start, LivingFoes.start)
func began(e: Enemies.Foe, verb: String, tel: String, at: Vector3, r: float, to: Vector3, half: float) -> void:
	if c.live and e.nid > 0 and c.keeps(e): _go[e.nid] = [verb, tel, at, r, to, half]
func _tell() -> void:
	for id: int in _go:
		var e: Enemies.Foe = c.by.get(id); var g: Array = _go[id]
		if e == null or not e.alive or str(e.k.verb) != g[0]: continue
		var now := clock(e); var more := {}
		for n: String in WITH.get(e.type, []):
			var k := n.trim_prefix("@")
			if not e.k.has(k): continue
			if n != k and float(e.k[k]) > 0.0: more[n] = float(e.k[k]) - now
			else: more[k] = e.k[k]   # (a time of nought is none yet)
		say(["go", id, g[0], snappedf(float(e.k.strike) - now, 0.001), g[1], g[2], g[3], g[4], g[5], more])
	_go.clear()
func _told(e: Enemies.Foe, l: Array) -> void:
	var verb := str(l[0]); var left := float(l[1]); var k := e.k; var now := clock(e)
	if str(k.verb) == verb: known += 1
	else:
		begun += 1
		if not enter(e, verb):
			LivingFoes.cancel(e); k.verb = verb; k.from = now; k.vt = 0.0
			if str(l[2]) != "": k.tel = LivingFx.telegraph(l[3], float(l[4]), maxf(left, 0.05), str(l[2]), l[5], float(l[6]))
		var s: Array = HEARD.get(e.type + " " + verb, [])
		if not s.is_empty(): LivingFx.sfx_near(s[0], e.pos, s[1])
	k.strike = now + left
	for n: String in l[7]: k[n.trim_prefix("@")] = now + float(l[7][n]) if n.begins_with("@") else l[7][n]
	follow(e, verb)
## a kind that goes into a move by a door of its own (true: it has); and what is still to be put right once it is on
func enter(_e: Enemies.Foe, _verb: String) -> bool: return false
func follow(_e: Enemies.Foe, _verb: String) -> void: pass

# ---------------- whom several of them go for together ----------------
## whether the one of us at a seat is up; and which of us is nearest to a place (the one they go for now is let go only for one clearly nearer)
func stands(s: int) -> bool:
	var f: Friend = c.pals.get(s); return f.up() if f != null else s == c.me and not c.fell and not c.gone
func near(p: Vector3, now: int) -> int:
	var best := now; var bd := INF
	for s: int in c.used:
		if not stands(s): continue
		var f: Friend = c.pals.get(s); var off := f.flags & Friend.UNSEEN != 0 if f != null else c.en.unseen()
		var d := (f.pos if f != null else c.you.pos).distance_to(p) * (0.75 if s == now else 1.0) + (60.0 if off else 0.0)
		if d < bd: bd = d; best = s
	return best

# ---------------- what each is at ----------------
## the state it is in as a word (never "": that is one not heard of yet), and that word heard of one it is not in
func at(_e: Enemies.Foe) -> String: return ""
func fix(_e: Enemies.Foe, _w: String) -> void: pass
func placed(e: Enemies.Foe) -> void:
	if e.to_bs == "": return
	var now := at(e)
	if e.to_bs == e.to_was and (now == e.to_bs or c.clock - e.odd_t < 0.45):
		if now == e.to_bs: e.odd_t = c.clock
		return
	e.to_was = e.to_bs; e.odd_t = c.clock
	if now != e.to_bs: fix(e, e.to_bs)

# ---------------- each frame, and the letters ----------------
func step(dt: float) -> void:
	if not _go.is_empty(): _tell()
	if c.host: _lying(dt)
	if rm == null or (rm.train as Dictionary).is_empty(): return
	if c.host:
		_train_t -= dt
		if _train_t <= 0.0: _train_t = TRAIN_T; say(["train", snappedf(rm.train.t, 0.01)])
	elif _lag != 0.0: var d := clampf(_lag, -CATCH * dt, CATCH * dt); rm.train.t += d; _lag -= d
func word(from: int, what: String, l: Array) -> void:
	match what:
		"train":
			_lag = float(l[0]) - float(rm.train.t)
			if absf(_lag) > TOO_FAR: rm.train.t = float(l[0]); _lag = 0.0
		"wall": tf._put_wall((l[0] as Vector3).x, (l[0] as Vector3).y, (l[0] as Vector3).z, bool(l[1]))
		"brick": _off(l[0], 1.2)
		"lie": _lie(l[0])
		_:
			var e: Enemies.Foe = c.by.get(int(l[0]))
			if e == null or not e.alive: return
			match what:
				"go": if e.whom != c.me: _told(e, l.slice(1))
				"mend": _mend(e, float(l[1]), int(l[2]), bool(l[3]))
				_: told(from, e, what, l.slice(1))
func told(_from: int, _e: Enemies.Foe, _what: String, _l: Array) -> void: pass

# ---------------- brick figures ----------------
## where the next brick that falls off one comes to lie (ToyFoes.on_hurt): on every copy the same side of it
static func dice(e: Enemies.Foe) -> float: return fposmod((e.nid * 7 + int(e.k.shed)) * 2.399963, TAU)
## its wall is up (its keeper's doing: ToyFoes._build_wall); a brick has been trodden on; its bricks are on again
func walled(p: Vector3, along_x: bool) -> void: if c.live: say(["wall", p, along_x])
func trod(p: Vector3) -> void: if c.live: say(["brick", p])
func mended(e: Enemies.Foe, took: bool) -> void: if c.live: say(["mend", e.nid, e.hp, int(e.k.shed), took])
## (took: with a brick from the floor, not of itself in a quiet moment. Till 1.116.1 one that was whole again by it left that brick lying here)
func _mend(e: Enemies.Foe, hp: float, shed: int, took: bool) -> void:
	e.hp = minf(hp, e.max_hp); e.k.shed = shed; tf.brk.dress(e); Snd.play("toy_click", 1.0, e.pos)
	if e.hp >= e.max_hp: e.bar.visible = false; e.bar.reset()
	if took: _off(e.pos, 2.5)
## the brick lying nearest to p, within r of it, is gone
func _off(p: Vector3, r: float) -> void:
	var best := -1
	for i in tf.bricks.size():
		var d := (tf.bricks[i].pos as Vector3).distance_to(p)
		if d < r: r = d; best = i
	if best >= 0: _take(best)
func _take(i: int) -> void: (tf.bricks[i].n as Node3D).queue_free(); tf.bricks.remove_at(i)
## Shot by two of us at once, one can be down here before the other's shot at it is told, and not there: it sheds a brick more on one copy
## than on the other, and that one lay there alone till it was old (1.120.0). Which of them lie about is the host's to say, as often as
## this while any do and three times more; what a friend's copy has too many or too few twice running, with nothing changed between, is put right
const LIE_T := 0.4
var _lie_t := 0.0; var _lie_more := 0; var _lay := Vector2i.ZERO
func _lying(dt: float) -> void:
	_lie_t -= dt
	if _lie_t > 0.0: return
	_lie_t = LIE_T; _lie_more = 3 if not tf.bricks.is_empty() else _lie_more - 1
	if _lie_more >= 0: say(["lie", tf.bricks.map(func(b: Dictionary) -> Array: return [b.pos, (b.n as Node3D).rotation.y, b.tint, snappedf(b.t, 0.1)])])
func _lie(l: Array) -> void:
	var now := Vector2i(tf.bricks.size(), l.size()); var stays := now == _lay and now.x != now.y; _lay = now
	if not stays: return
	var here := func() -> Array: return tf.bricks.map(func(b: Dictionary) -> Vector3: return b.pos)
	var there := l.map(func(b: Array) -> Vector3: return b[0])
	while tf.bricks.size() > l.size(): _take(_lone(here.call(), there))
	while tf.bricks.size() < l.size(): var b: Array = l[_lone(there, here.call())]; tf.lay_brick(b[0], b[1], b[2], b[3])
## the one of these places that is farthest from any of those
static func _lone(these: Array, those: Array) -> int:
	var far := 0; var fd := -1.0
	for i in these.size():
		var d := INF
		for q: Vector3 in those: d = minf(d, q.distance_to(these[i]))
		if d > fd: fd = d; far = i
	return far
