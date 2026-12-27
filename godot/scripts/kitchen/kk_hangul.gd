class_name KkHangul
extends KkBase
## The kitchen's Hangul magnets (1.101.0): eight letters on the freezer's door. Come near and they peel off it and fly about you,
## and three of them put themselves together before you into a word, and the word happens: 불 throws fire, 물 a jet of water
## that pushes you back, 쿵 comes down and shakes the floor all round (jump over it), 펑 comes at you and blows up. One word
## at a time. A letter shot hard while they are gathering throws the whole word apart. Broken letters stay out of every word
## after: without ㅜ only 펑 is left to them, and a letter no word needs any more comes at you by itself

const PARTS := [{"id": "letter", "o": Vector3(0.0, 0.7, 0.0), "r": 0.74, "mult": 1.0}]
## each word: its letters, where each goes about the word's middle and how it is drawn out (x, y, wide, high), how long it
## holds before it happens
const WORDS := {
	"불": {"who": ["ㅂ", "ㅜ", "ㄹ"], "at": [[0.0, 1.12, 1.1, 0.8], [0.0, 0.08, 1.3, 0.78], [0.0, -1.0, 1.1, 0.8]], "hold": 0.75, "col": Color(1.0, 0.45, 0.1)},
	"물": {"who": ["ㅁ", "ㅜ", "ㄹ"], "at": [[0.0, 1.12, 1.1, 0.8], [0.0, 0.08, 1.3, 0.78], [0.0, -1.0, 1.1, 0.8]], "hold": 0.85, "col": Color(0.25, 0.6, 1.0)},
	"쿵": {"who": ["ㅋ", "ㅜ", "ㅇ"], "at": [[0.0, 1.12, 1.1, 0.8], [0.0, 0.08, 1.3, 0.78], [0.0, -1.0, 1.0, 0.8]], "hold": 0.6, "col": Color(1.0, 0.85, 0.35)},
	"펑": {"who": ["ㅍ", "ㅓ", "ㅇ"], "at": [[-0.52, 0.62, 0.92, 0.95], [0.72, 0.62, 0.85, 1.12], [0.1, -0.86, 1.0, 0.84]], "hold": 0.7, "col": Color(1.0, 0.35, 0.6)}}
const BIG := 1.4                 # a word's letters are this much bigger than they are loose
const AWAKE := 60.0; const LEASH := 130.0   # how near you wake them; past this from the door they go home to it
const NIGH := 24.0                # a letter is in a word only once it has come this near you
const GATHER := 3.2               # as long as they may take to come together
const BREAK := 60.0               # hurt this much while they gather or hold, the word is thrown apart
const APART := 2.0                # ...and its letters reel this long
const REST := Vector2(1.8, 3.0)
const FIRE := {"n": 3, "gap": 0.38, "speed": 17.0}
const JET := {"t": 1.35, "gap": 0.09, "far": 30.0, "half": 0.45, "turn": 0.42, "dmg": 10.0, "push": 3.2}
const SLAM := {"up": 2.6, "r": 11.0, "speed": 13.0, "dmg": 38.0}
const POP := {"r": 4.2, "wind": 1.25, "dmg": 50.0, "kb": 9.0}
const BUMP := {"wind": 0.55, "speed": 14.0, "dmg": 22.0, "alone": Vector2(2.6, 4.6), "idle": Vector2(6.0, 11.0)}   # (how long from one to the next: a letter no word needs any more, one that is only waiting for its word)

static var by := {}               # the letters still whole: letter -> its Foe
static var word := {}             # the word being made: {w, who, phase (gather, hold, act, back), t, p (its middle), yaw, hurt, ...}
static var last := ""
static var next := 0.0            # when the next word may begin
static var said := {}             # (for the checks: how often each word has happened)
static var waves: Array = []      # 쿵's rings going out: {p, r, hit, n}

static func variants() -> Array: return HangulArt.LETTERS.map(func(c: String) -> Dictionary: return {"ch": c})
static func far_key(_e: Enemies.Foe) -> String: return ""
static func reset() -> void:
	by.clear(); word = {}; last = ""; next = 0.0; said = {}
	for w: Dictionary in waves:
		if is_instance_valid(w.n): (w.n as Node).queue_free()
	waves.clear()

static func rig(_t: ToyFoes, e: Enemies.Foe, opts: Dictionary) -> void:
	var k := e.k; var ch := str(opts.get("ch", "ㅇ")); k.ch = ch
	k.root = KeepsakeArt.joint(e.g, Vector3(0.0, 0.7, 0.0)); k.bod = KeepsakeArt.joint(k.root, Vector3.ZERO)
	KeepsakeArt.part(e, k.bod, HangulArt.key(ch), HangulArt.make(ch))
	k.halo = RaceArt.sprite(Color(1, 1, 1, 0.5), 2.6, k.root); (k.halo as Node3D).visible = false; (k.halo as Node3D).position.z = -0.2; k.halo_m = (k.halo as MeshInstance3D).material_override
	k.st = "door"; k.roll = float(opts.get("roll", 0.0)); k.r_now = k.roll; k.sx = 1.0; k.sy = 1.0; k.sq = 0.0; k.fv = Vector3.ZERO; k.orbit = fmod(float(int(k.id)) * 2.399, TAU); k.solo = 0.0; k.glow = 0.0
	e.fly = true; e.parts = PARTS.duplicate(true); e.eye_h = 0.7; e.muzzle = Vector3(0.0, 0.7, 0.4)
	if not k.has("warm"): by[ch] = e
static func place(_t: ToyFoes, put: Callable, _at: Callable) -> void:
	var F: Array = ToyKitchen.FRIDGE; var rolls := [0.12, -0.2, 0.08, -0.1, 0.22, -0.07, 0.16, -0.16]
	var order := ["ㅂ", "ㅓ", "ㄹ", "ㅋ", "ㅇ", "ㅁ", "ㅜ", "ㅍ"]
	for i in 8:
		var p := {"x": float(F[2]) + 0.17, "z": -31.6 + 4.1 * (i % 4) + (0.8 if i > 3 else 0.0), "y": 19.35 if i < 4 else 17.1}
		put.call("hangul", p, {"ch": order[i], "roll": rolls[i], "yaw": PI / 2.0})

# ---------------- its mind ----------------
static func sees(t: ToyFoes, e: Enemies.Foe, dist: float) -> bool: return (e.los and dist < AWAKE) or e.pos.distance_to(t.player.pos) < 9.0
static func act(t: ToyFoes, e: Enemies.Foe, dt: float, dist: float, to: Vector2, face_yaw: float) -> void:
	var k := e.k; k.fell = false
	if KitchenFoes.up(e): _tumble(e, dt); return
	if not e.alert: return   # (on the door)
	if str(k.st) == "door":
		k.st = "off"; k.off = 0.0; k.fv = Vector3(5.0, 2.0, 0.0) + Vector3(0.0, 0.0, KitchenFoes.rng.randf_range(-2.0, 2.0)); k.sq_v = 8.0; LivingFx.sfx_near("toy_k_magnet_off", e.pos, 0.8, 0.02, KitchenFoes.fx_rng.randf_range(0.9, 1.15))
		if next < KitchenFoes.now() + 1.6: next = KitchenFoes.now() + 1.6
		_wake_all(t); return
	if str(k.st) == "off":   # (straight out from the door it lay against: half in it, Phys would put it out on the fridge's far side)
		k.off = float(k.off) + dt; e.pos += (k.fv as Vector3) * dt
		if float(k.off) > 0.3: k.st = "loose"
		return
	if str(k.st) == "word": _to_slot(e, dt); return
	if str(k.st) == "home": _home(e, dt, dist); return
	if (k.home as Vector3).distance_to(t.player.pos) > LEASH and str(k.verb) == "": k.st = "home"; return
	KitchenFoes.turn(e, face_yaw, 5.0, dt); k.r_now = lerpf(float(k.r_now), 0.12 * sin(float(k.t) * 1.7 + float(k.ph)), 1.0 - exp(-dt * 4.0)); k.sx = lerpf(float(k.sx), 1.0, 1.0 - exp(-dt * 6.0)); k.sy = lerpf(float(k.sy), 1.0, 1.0 - exp(-dt * 6.0))
	if KitchenFoes.doing(e, "bump"):
		if KitchenFoes.due(e): k.verb = "dash"; k.tel = -1; k.erase("past"); k.dash = (KitchenFoes.you() - e.pos - Vector3(0.0, 0.7, 0.0)).normalized(); k.dash_t = 0.0; LivingFx.sfx_near("toy_k_whoosh", e.pos, 0.6)
		else: KitchenFoes.glide(e, e.pos - Vector3(to.x, 0.0, to.y) / maxf(dist, 0.1) * 0.6, 3.0, dt)
		return
	if KitchenFoes.doing(e, "dash"):
		k.dash_t = float(k.dash_t) + dt; KitchenFoes.glide(e, e.pos + (k.dash as Vector3) * 10.0, BUMP.speed, dt, 9.0)
		if not k.has("past") and KitchenFoes.reaches(e.pos, 1.0, 1.7):
			if KitchenFoes.hit_you(e, BUMP.dmg, e.pos, 3.0): LivingFx.sfx_near("toy_k_bonk", e.pos, 0.8); KitchenFoes.note("letter bump"); KitchenFoes.done(e, 3.0); k.fv = -(k.dash as Vector3) * 7.0 + Vector3(0.0, 3.0, 0.0)
			else: k.past = true   # (slipped: on past you to the end of its dash)
		elif float(k.dash_t) > 0.9: KitchenFoes.done(e, 2.4)
		return
	# loose: about you, each on its own round, over your head's height
	var a := float(k.orbit) + float(k.t) * 0.22 * (1.0 if int(k.id) % 2 == 0 else -1.0); var p := t.player.pos; var away := atan2(e.pos.x - p.x, e.pos.z - p.z)
	var ang := KitchenFoes.open_side(e, away + 0.8 * sin(a), 11.5, 4.0); var want := p + Vector3(sin(ang) * 11.5, 3.4 + 0.9 * sin(float(k.t) * 1.3 + float(k.ph)), cos(ang) * 11.5)
	KitchenFoes.glide(e, want + _shy(t, e), e.speed * (2.4 if dist > 22.0 else 1.0), dt)
	if KitchenFoes.able(e) and dist < 24.0 and e.los and KitchenFoes.now() > float(k.solo):
		var alone := _lone(str(k.ch)); var every: Vector2 = BUMP.alone if alone else BUMP.idle; var first := float(k.solo) == 0.0; k.solo = KitchenFoes.now() + KitchenFoes.rng.randf_range(every.x, every.y)
		if first and not alone: return   # (not all eight of them as they come)
		KitchenFoes.start(e, "bump", BUMP.wind, "glint", e.pos + Vector3(0.0, 0.7, 0.0), 1.0); k.sq_v = -4.0
## away from the others, not to hang through one another
static func _shy(_t: ToyFoes, e: Enemies.Foe) -> Vector3:
	var out := Vector3.ZERO
	for ch: String in by:
		var o: Enemies.Foe = by[ch]
		if o == e or not o.alive: continue
		var d := e.pos - o.pos; var l := d.length()
		if l < 2.2: out += (d / l if l > 0.05 else Vector3.UP) * (2.2 - l) * 1.6
	if not word.is_empty():   # (and out of the word's place, not to be read with it)
		var d := e.pos - (word.p as Vector3); var l := d.length()
		if l < 6.0: out += (d / l if l > 0.05 else Vector3.UP) * (6.0 - l) * 1.8
	return out
static func _wake_all(t: ToyFoes) -> void:
	for ch: String in by: if (by[ch] as Enemies.Foe).alive: t.en.alarm(by[ch])
static func _home(e: Enemies.Foe, dt: float, dist: float) -> void:
	var k := e.k; var h: Vector3 = k.home
	if dist < AWAKE and h.distance_to(KitchenFoes.tf.player.pos) < AWAKE + 4.0: k.st = "loose"; return
	if KitchenFoes.glide(e, h, e.speed * 1.6, dt) < 0.35:
		e.pos = h; k.fv = Vector3.ZERO; k.r_now = lerpf(float(k.r_now), k.roll, 1.0 - exp(-dt * 8.0)); KitchenFoes.turn(e, PI / 2.0, 8.0, dt)
		if dist < AWAKE and e.los: k.st = "door"
	else: KitchenFoes.turn(e, PI / 2.0, 3.0, dt)
## knocked out of the air: it tumbles down, lies a moment, and takes off again
static func _tumble(e: Enemies.Foe, dt: float) -> void:
	e.k.r_now = float(e.k.r_now) + dt * 7.0
	if KitchenFoes.flight(e, dt, 20.0, 0.4): LivingFx.sfx_near("toy_k_hit_magnet", e.pos, 0.5); e.k.sq_v = -6.0
static func stunned(_t: ToyFoes, e: Enemies.Foe, dt: float) -> void:
	if KitchenFoes.up(e): _tumble(e, dt)
	elif e.pos.y - KitchenFoes.under(e.pos) > 0.3: KitchenFoes.leap(e, Vector3.ZERO)
static func landed(_t: ToyFoes, e: Enemies.Foe) -> void: e.k.st = "loose"

# ---------------- the words ----------------
static func _whole(ch: String) -> bool: return by.has(ch) and is_instance_valid((by[ch] as Enemies.Foe).g) and (by[ch] as Enemies.Foe).alive
## the words the letters left can make
static func can() -> Array: return WORDS.keys().filter(func(w: String) -> bool: return (WORDS[w].who as Array).all(_whole))
static func _lone(ch: String) -> bool:
	for w: String in can(): if ch in WORDS[w].who: return false
	return true
static func _free(ch: String) -> bool:
	var e: Enemies.Foe = by[ch]; return e.alert and str(e.k.st) == "loose" and float(e.k.stun) <= 0.0 and not e.k.has("held") and not KitchenFoes.up(e) and e.react <= 0.0 and str(e.k.verb) == "" and e.pos.distance_to(KitchenFoes.tf.player.pos) < NIGH

static func room(t: ToyFoes, dt: float) -> void:
	_rings(t, dt)
	if t.en.crew == null: _words(t, dt); return
	t.en.crew.lead(by.values()); _words(t, dt); t.en.crew.back()   # (협동: they go for one of us together, CrewKitchen)
static func _words(t: ToyFoes, dt: float) -> void:
	var p := t.player
	if word.is_empty():
		if t.en.crew != null and not t.en.crew.own.mine(): return
		if by.is_empty() or p.hp <= 0.0 or KitchenFoes.now() < next: return
		var ws: Array = can().filter(func(w: String) -> bool: return (WORDS[w].who as Array).all(_free))
		if ws.size() > 1: ws.erase(last)
		if ws.is_empty(): return
		var w: String = ws[KitchenFoes.rng.randi() % ws.size()]; var at = _where(t, w)
		if at == null: next = KitchenFoes.now() + 0.6; return
		_begin(w, at, atan2(p.pos.x - (at as Vector3).x, p.pos.z - (at as Vector3).z)); return
	word.t = float(word.t) + dt
	for e: Enemies.Foe in word.who:
		if not e.alive or float(e.k.stun) > 0.0 or e.k.has("held"): _scatter(t); return
	match str(word.phase):
		"gather":
			word.yaw = lerp_angle(float(word.yaw), atan2(p.pos.x - (word.p as Vector3).x, p.pos.z - (word.p as Vector3).z), 1.0 - exp(-dt * 5.0))
			if (word.who as Array).all(func(e: Enemies.Foe) -> bool: return bool(e.k.there)): _hold(t)
			elif float(word.t) > GATHER: _disband(0.6)
		"hold":
			for e: Enemies.Foe in word.who: e.k.glow = minf(1.0, float(e.k.glow) + dt * 3.0)
			if str(word.w) in ["불", "물"]: word.yaw = lerp_angle(float(word.yaw), atan2(p.pos.x - (word.p as Vector3).x, p.pos.z - (word.p as Vector3).z), 1.0 - exp(-dt * 5.0))
			if str(word.w) == "불" and KitchenFoes.fx_rng.randf() < dt * 40.0: _flames()
			if float(word.t) >= float(WORDS[word.w].hold): word.phase = "act"; word.t = 0.0; word.next = 0.0; said[word.w] = int(said.get(word.w, 0)) + 1; KitchenFoes.note("word " + str(word.w))
		"act": _happen(t, dt)
static func _begin(w: String, at: Vector3, yaw: float) -> void:
	word = {"w": w, "phase": "gather", "t": 0.0, "p": at, "hurt": 0.0, "who": (WORDS[w].who as Array).map(func(c: String) -> Enemies.Foe: return by[c]), "n": 0, "next": 0.0, "tel": -1, "yaw": yaw}; last = w
	for i in 3: var e: Enemies.Foe = word.who[i]; e.k.st = "word"; e.k.slot = i; e.k.there = false
	LivingFx.sfx("toy_k_word_call", 0.7, at)
## where a word goes: before you, high enough to read, nothing between, and (쿵) over the floor you stand on; or null
static func _where(t: ToyFoes, w: String):
	var p := t.player; var c := Vector3.ZERO
	for ch: String in WORDS[w].who: c += (by[ch] as Enemies.Foe).pos / 3.0
	var base := atan2(c.x - p.pos.x, c.z - p.pos.z); var eye := p.pos + Vector3(0.0, Player.EYE, 0.0)
	for far: float in ([9.0, 7.0, 5.5] if w == "쿵" else [11.0, 8.5, 6.5]):
		for off: float in [0.0, 0.5, -0.5, 1.0, -1.0, 1.7, -1.7, 2.6]:
			var d := Vector3(sin(base + off), 0.0, cos(base + off)); var at := p.pos + d * far + Vector3(0.0, 4.6 if w != "쿵" else 5.0, 0.0)
			if absf(at.x) > Phys.HALF - 2.0 or absf(at.z) > Phys.HALF - 2.0 or Phys.raycast_static(eye, (at - eye).normalized(), eye.distance_to(at) + 1.6): continue
			var g := Phys.ground_at(at.x, at.y, at.z, 0.3)
			if w == "쿵" and absf(g - p.pos.y) > 0.6: continue
			if at.y - g < 2.7: continue
			return at
	return null
static func _slot(i: int) -> Vector3:
	var A: Array = WORDS[word.w].at[i]; var y := float(word.yaw); var r := Vector3(cos(y), 0.0, -sin(y)); var u := float(word.get("swell", 1.0))
	return (word.p as Vector3) + r * float(A[0]) * BIG * u + Vector3(0.0, float(A[1]) * BIG * u - 0.7, 0.0)
static func _to_slot(e: Enemies.Foe, dt: float) -> void:
	var k := e.k
	if word.is_empty(): k.st = "loose"; return
	var i := int(k.slot); var A: Array = WORDS[word.w].at[i]; var want := _slot(i); var l := e.pos.distance_to(want); var b := 1.0 - exp(-dt * 7.0); var u := float(word.get("swell", 1.0))
	k.r_now = lerp_angle(float(k.r_now), 0.0, b); k.sx = lerpf(float(k.sx), float(A[2]) * BIG * u, b); k.sy = lerpf(float(k.sy), float(A[3]) * BIG * u, b); KitchenFoes.turn(e, word.yaw, 9.0, dt)
	if str(word.phase) == "gather":
		if l > 0.3: KitchenFoes.glide(e, want, 13.0, dt, 6.0)
		else:
			e.pos = e.pos.lerp(want, 1.0 - exp(-dt * 14.0)); k.fv = Vector3.ZERO
			if not bool(k.there): k.there = true; k.sq_v = -5.0; LivingFx.sfx_near("toy_k_magnet_on", e.pos, 0.9, 0.0, [0.9, 1.0, 1.12][i])
	else: e.pos = want; k.fv = Vector3.ZERO
static func _hold(t: ToyFoes) -> void:
	word.phase = "hold"; word.t = 0.0; var w: String = word.w; var hold: float = WORDS[w].hold; LivingFx.sfx("toy_k_word", 0.9, word.p, {"불": 1.0, "물": 0.89, "쿵": 0.75, "펑": 1.19}[w])
	var p := t.player
	match w:
		"물": word.dir = (KitchenFoes.you() - (word.p as Vector3)).normalized(); word.tel = LivingFx.telegraph(word.p, 1.0, hold, "line", KitchenFoes.you() + (word.dir as Vector3) * 5.0)
		"쿵": word.floor = Phys.ground_at((word.p as Vector3).x, (word.p as Vector3).y, (word.p as Vector3).z, 0.3); word.tel = LivingFx.telegraph(Vector3((word.p as Vector3).x, word.floor, (word.p as Vector3).z), 3.0, hold + 0.55, "ring")
		"펑": pass
		"불": word.tel = LivingFx.telegraph(word.p, 2.6, hold, "glint")
	if p.hp <= 0.0: _disband(1.0)
static func _flames() -> void:
	for e: Enemies.Foe in word.who:
		var r := KitchenFoes.fx_rng; KitchenHaze.flame(e.pos + Vector3(r.randf_range(-0.7, 0.7), 0.7 + r.randf_range(-0.5, 0.5), r.randf_range(-0.7, 0.7)), Vector3(0.0, 1.6, 0.0), 0.8, 0.5)
static func _happen(t: ToyFoes, dt: float) -> void:
	var p := t.player; var c: Vector3 = word.p; var from: Enemies.Foe = word.who[0]; var tt := float(word.t); var fwd := Vector3(sin(float(word.yaw)), 0.0, cos(float(word.yaw)))
	match str(word.w):
		"불":
			if KitchenFoes.fx_rng.randf() < dt * 50.0: _flames()
			if tt >= float(word.next):
				word.next = tt + float(FIRE.gap); word.n = int(word.n) + 1; var at := c + fwd * 0.8; var d := (KitchenFoes.you() - at).normalized(); KitchenShots.fire("fireball", from, at, d * float(FIRE.speed) + Vector3(0.0, 0.5, 0.0)); LivingFx.sfx("toy_k_fireball", 0.9, at)
				for e: Enemies.Foe in word.who: e.k.sq_v = -3.5
				if int(word.n) >= int(FIRE.n): _disband(0.0)
		"물":
			var want := (KitchenFoes.you() - c).normalized(); var ax := (word.dir as Vector3).cross(want); var an := (word.dir as Vector3).angle_to(want)
			if ax.length() > 1e-4: word.dir = (word.dir as Vector3).rotated(ax.normalized(), minf(an, float(JET.turn) * dt))
			if t.en.crew != null: t.en.here()   # (협동: whoever of us stands in it)
			while tt >= float(word.next):
				word.next = float(word.next) + float(JET.gap); var d2: Vector3 = word.dir
				if KitchenShots.jet(t, c + fwd * 0.5, d2, JET.far, JET.half) and KitchenFoes.hit_you(from, JET.dmg, c):
					KitchenFoes.note("jet hit")
					p = t.player   # (you yourself, seen or not: WindWalk)
					if not p.held and p.invuln <= 0.0 and not p.firm: p.vel += Vector3(d2.x, 0.0, d2.z).normalized() * float(JET.push)
					KitchenHaze.wet(t)
			if int(word.n) == 0: word.n = 1; LivingFx.sfx("toy_k_jet", 1.0, c)
			if tt > float(JET.t): _disband(0.0)
		"쿵":
			var up := float(SLAM.up); var y0: float = float(word.floor) + 2.35 * BIG * 0.72
			if tt < 0.32: word.p = Vector3(c.x, float(word.get("y0", c.y)) + up * sin(tt / 0.32 * PI / 2.0), c.z); word.y0 = float(word.get("y0", c.y))
			else:
				var y := c.y - 46.0 * (tt - 0.32) * dt * 6.0; word.p = Vector3(c.x, maxf(y, y0), c.z)
				if y <= y0:
					var g := Vector3(c.x, word.floor, c.z); waves.push_back({"p": g, "r": 0.8, "hit": false, "n": _ring_node(), "from": from}); LivingFx.sfx("toy_k_slam", 1.0, g); LivingFoes.thud(g, 0.8, 26.0); KitchenFoes.dust(g, 14, 6.0, 1.6)
					for e: Enemies.Foe in word.who: e.k.sq_v = -9.0
					_disband(0.45)
		"펑":
			if int(word.n) == 0: word.n = 1; word.to = p.pos; word.tel = LivingFx.telegraph(p.pos, POP.r, POP.wind, "ring"); word.a = c; LivingFx.sfx("toy_k_swell", 1.0, c)
			var u := clampf(tt / float(POP.wind), 0.0, 1.0); var b: Vector3 = (word.to as Vector3) + Vector3(0.0, 2.6, 0.0); word.p = (word.a as Vector3).lerp(b, smoothstep(0.0, 1.0, u)) + Vector3(0.0, 1.6 * sin(u * PI), 0.0); word.swell = 1.0 + 0.45 * u * u + 0.04 * sin(tt * 40.0) * u
			if u >= 1.0:
				var at: Vector3 = word.p - Vector3(0.0, 1.4, 0.0); t.fx.explode(at, true, [1.0, 0.5, 0.75]); LivingFx.sfx("toy_k_pop", 1.0, at); LivingFoes.thud(at, 0.9, 20.0); KitchenHaze.spark(at, 3.0)
				if KitchenFoes.reaches(word.to, POP.r, 4.0) and KitchenFoes.hit_you(from, POP.dmg, word.to, POP.kb): KitchenFoes.note("pop hit")
				for e: Enemies.Foe in word.who: _throw(e, (e.pos - at).normalized() * 8.0, 1.3)
				word.tel = -1; _disband(0.0)
## the word is over: its letters loose again (after `stay` s more of standing together)
static func _disband(_stay: float) -> void:
	if int(word.get("tel", -1)) >= 0 and str(word.phase) != "act": LivingFx.cancel(int(word.tel))
	for e: Enemies.Foe in word.who:
		if e.alive and str(e.k.st) == "word": e.k.st = "loose"
	word = {}; next = KitchenFoes.now() + KitchenFoes.rng.randf_range(REST.x, REST.y) * (1.0 if can().size() > 1 else 0.8)
## the word thrown apart before it could happen
static func _scatter(_t: ToyFoes) -> void:
	var c: Vector3 = word.p; KitchenFoes.note("word broken"); LivingFx.sfx("toy_k_word_break", 0.9, c)
	if int(word.get("tel", -1)) >= 0: LivingFx.cancel(int(word.tel))
	for e: Enemies.Foe in word.who:
		if e.alive and not e.k.has("held"): _throw(e, ((e.pos + Vector3(0.0, 0.7, 0.0)) - c).normalized() * 5.0, APART)
	word.phase = "act"; _disband(0.0)
static func _throw(e: Enemies.Foe, v: Vector3, secs: float) -> void: e.k.st = "loose"; KitchenFoes.stun(e, secs); KitchenFoes.leap(e, v + Vector3(0.0, 3.0, 0.0))

# ---------------- 쿵's ring ----------------
static func _ring_mesh(k: ArtKit) -> void:
	k.paint(Color(1.0, 0.86, 0.45), 0.0, 0.5, ArtKit.PLAIN, 1, 0.8); k.at(Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 1.0, 1.0)); k.torus(1.0, 0.045, 64, 6); k.pop()
	k.paint(Color(1.0, 0.95, 0.8), 0.0, 0.5, ArtKit.PLAIN, 1, 0.4); k.torus(0.93, 0.025, 56, 5)
static var _ring_m: ShaderMaterial = null
static func _ring_node() -> MeshInstance3D:
	if _ring_m == null: _ring_m = RaceArt.mat(false, {1: [Color("ffcf5a"), 1.6]})
	var n := MeshInstance3D.new(); n.mesh = KeepsakeArt.mesh("kk_hangul_ring", _ring_mesh, 0); n.material_override = _ring_m; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; KitchenFoes.tf.en.add_child(n); return n
static func extras() -> void: _ring_node().queue_free()
static func _rings(t: ToyFoes, dt: float) -> void:
	for i in range(waves.size() - 1, -1, -1):
		var w: Dictionary = waves[i]; var r0 := float(w.r); var r := r0 + float(SLAM.speed) * dt; w.r = r; var at: Vector3 = w.p; var p := t.en.body()
		(w.n as Node3D).transform = Transform3D(Basis.from_scale(Vector3(r, 1.0 + 3.0 * (1.0 - r / float(SLAM.r)), r)), at + Vector3(0.0, 0.1, 0.0))
		for j in 3: var a := KitchenFoes.fx_rng.randf_range(0.0, TAU); KitchenHaze.puff(at + Vector3(cos(a) * r, 0.15, sin(a) * r), Vector3(cos(a) * 3.0, 1.2, sin(a) * 3.0), 0.5, 0.3, 1.1, Color(0.86, 0.8, 0.68, 0.3))
		var d := Vector2(p.pos.x - at.x, p.pos.z - at.z).length()
		if not bool(w.hit) and d >= r0 - Player.R and d <= r + Player.R and p.pos.y - at.y < 0.45 and p.pos.y > at.y - 0.6:
			w.hit = true; t.en.here()
			if KitchenFoes.hit_you(w.from, SLAM.dmg, at, 4.0): KitchenFoes.note("slam hit")
		if r > float(SLAM.r): (w.n as Node).queue_free(); waves.remove_at(i)

# ---------------- hit, posed, broken ----------------
static func took(t: ToyFoes, e: Enemies.Foe, dmg: float, _at: Vector3, _dir: Vector3, _weak: bool, _part: Dictionary, _cause: String) -> float:
	if not word.is_empty() and e in word.who and str(word.phase) in ["gather", "hold"]:
		word.hurt = float(word.hurt) + dmg
		if float(word.hurt) >= BREAK and dmg < e.hp: _scatter(t)
	return dmg
static func stuff(e: Enemies.Foe, _part: Dictionary) -> Array: return ["magnet", Color(HangulArt.COLORS[e.k.ch])]
static func struck(_b: ToyBreak, e: Enemies.Foe, _at: Vector3, dir: Vector3, _weak: bool, _dmg: float) -> void:
	kick(e.k, "nod", 3.0); e.k.fv = (e.k.fv as Vector3) + dir * 2.0
static func pose(_t: ToyFoes, e: Enemies.Foe, dt: float) -> void:
	var k := e.k; var body: Node3D = k.bod; var sq := clampf(spring(k, "sq", 0.0, 24.0, 0.25, dt), -0.4, 0.4); var nod := clampf(spring(k, "nod", 0.0, 18.0, 0.2, dt), -0.5, 0.5); var v: Vector3 = k.fv
	if word.is_empty() or not (e in word.who): k.glow = maxf(0.0, float(k.glow) - dt * 3.0)
	body.scale = Vector3(float(k.sx) * (1.0 - sq * 0.5), float(k.sy) * (1.0 + sq), 1.0 + 0.5 * sq); body.rotation = Vector3(-nod, 0.0, float(k.r_now) + clampf(-v.dot(Vector3(cos(e.yaw), 0.0, -sin(e.yaw))) * 0.03, -0.35, 0.35))
	var h: MeshInstance3D = k.halo; var g := float(k.glow); h.visible = g > 0.01
	if g > 0.01: var c: Color = WORDS[word.w].col if not word.is_empty() else (Color(HangulArt.COLORS[k.ch]) as Color); Gfx.tint(k.halo_m, Color(c.r, c.g, c.b, 0.55 * g * (0.8 + 0.2 * sin(float(k.t) * 22.0))))   # (either renderer's kind of material: Gfx.see_through)
static func gone(_t: ToyFoes, e: Enemies.Foe) -> void: by.erase(e.k.ch); (e.k.halo as Node3D).visible = false
static func fell(b: ToyBreak, e: Enemies.Foe, _weak: bool, d: Vector3) -> void:
	var k := e.k; var at := e.pos + Vector3(0.0, 0.7, 0.0); (k.bod as Node3D).scale = Vector3.ONE
	KitchenBreak.burst(b, at, Color(HangulArt.COLORS[k.ch]), 16, 4.0, 0.08); KitchenBreak.piece(b, k.bod, KitchenBreak.fling(b, d, 4.0, 3.5, 1.5), KitchenBreak.spin(b, 8.0), "brick")
	for j in 2: KitchenBreak.piece_mesh(b, KeepsakeArt.mesh("kk_hangul_disc", func(a: ArtKit) -> void: a.paint("1d1c20", 0.3, 0.6).cyl(0.1, 0.1, 0.05, 12), 1), Transform3D(Basis(Vector3.RIGHT, 1.2), at), KitchenBreak.fling(b, d, 2.0, 4.0, 3.0), KitchenBreak.spin(b, 14.0), "metal")
	LivingFx.sfx_near("toy_k_magnet_break", at, 1.0)
