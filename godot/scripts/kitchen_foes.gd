class_name KitchenFoes
extends RefCounted
## Stage 5-1's kitchen's ten kinds of toys (1.101.0, the owner's "스테이지5-1 주방의 적들을 다 다르게할거야"): the kitchen is the
## room you fight with fire and water, and what anyone knows of a kitchen is how each is beaten. Velcro fruit that come
## apart when shot and stick together again, candy dispensers with animals' heads, Hangul fridge magnets that spell a word
## and the word happens, a plate and a mug flown by a pea, egg knights behind a frying pan, jelly bears that keep your shots
## and spit them back, pepper pots, ice penguins, dipping birds and the pressure cooker. None of the old four (ToyFoes') comes
## here any more, and none of these goes anywhere else. ToyFoes and ToyBreak hand each of them over at the top of their
## functions (one line each, beside LivingFoes'); this dispatches to each kind's own file (scripts/kitchen/kk_*.gd: its model,
## its mind, its poses, how a hit lands on it and how it breaks) and keeps what they share: a move's wind-up and its
## warning, walking without going over an edge, being carried off by a saucer and dropped, their skins, their far meshes,
## the seeded draws, the hundred's places. Their shots are KitchenShots', their steam, pepper and ice KitchenHaze's

const KINDS := ["fruit", "candybox", "hangul", "mugsaucer", "panegg", "gummy", "pepper", "icepenguin", "dipbird", "cooker"]
const COUNTS := {"fruit": 28, "candybox": 16, "hangul": 8, "mugsaucer": 10, "panegg": 8, "gummy": 8, "pepper": 8, "icepenguin": 10, "dipbird": 3, "cooker": 1}
const FAR := 22.0; const FAR_PHONE := 18.0   # past this a toy is one mesh, or its parts at their coarsest
const NEAR := 8.0                 # nearer than this it is drawn at its finest (a computer)
const SEE_NEAR := 7.0             # nearer than this it knows you are there, seen or not
const CALL_R := 12.0              # one that wakes wakes the toys this near it
## the kinds that come for you from right across the room, and how far off they make you out (the kitchen as hard as with the old four, the owner's yes:
## the old four shot from wherever they stood). Past 60 m of you an enemy sleeps (Enemies.update), so these are looked at here
const LOOK := {"mugsaucer": 95.0, "icepenguin": 74.0, "hangul": 62.0, "candybox": 62.0}
const FLASH_T := 0.06             # a hit: its paint 1.25 times as bright this long (as 5-3's)
const DROP_G := 24.0              # one let go of by a saucer falls at this
const DROP := {"r": 1.7, "dmg": 34.0, "stun": 1.3}   # ...and what it does where it comes down

static var rng := RandomNumberGenerator.new()      # gameplay choices only: seeded in populate
static var fx_rng := RandomNumberGenerator.new()   # looks only (wobble phases, sparks, idle fidgets)
static var tf: ToyFoes = null
static var kills := 0             # the room's toys broken in this fight
static var stats := {}            # (for the checks: what has happened, by name)
static var _ids := 0
static var _next := 0             # whose turn it is to look for you (LOOK)
## a noisy kitchen (as hard as with the old four, the owner's yes: they came on and on till the last of them): once the fight is on,
## whenever fewer than `n` of the kinds that get about are up and within r of you, the nearest one that is still at home wakes,
## and those by it, and comes; one lot every `gap` s at the soonest, the first of them `first` s after you are down
const PRESS := {"n": 14, "r": 34.0, "gap": 2.5, "first": 6.0}
const ROAM := ["fruit", "hangul", "mugsaucer", "panegg", "gummy", "pepper", "icepenguin"]
static var _press_t := -1.0       # when the next lot may be called (-1: the fight has not begun)

static func owns(type: String) -> bool: return type in KINDS
static func now() -> float: return LivingFx.play_t()   # the fight's play time (paused time does not count)
static func note(what: String, n := 1) -> void: stats[what] = int(stats.get(what, 0)) + n

## the first time you meet each kind: its name and the one thing to know, under the crosshair, once per player (seen "foe_" +
## its type: Main.first_met_line, as 5-3's); in the game's own 합니다 tone, at most 40 characters each
const FIRST_MET := {
	"fruit": "찍찍이 과일 · 갈라진 두 쪽을 다 부수세요 · 안 그러면 다시 붙습니다",
	"candybox": "사탕통 병정 · 사탕을 채울 때가 기회 · 불에는 사탕이 녹습니다",
	"hangul": "한글 자석 · 글자가 모이면 낱말이 일어납니다 · 'ㅜ'부터 쏘세요",
	"mugsaucer": "설거지 비행접시 · 물총을 맞으면 미끄러져 떨어집니다",
	"panegg": "달걀 기사 · 앞은 프라이팬이 막습니다 · 뒤나 불을 노리세요",
	"gummy": "젤리 곰 · 총알이 열 발 박히면 되돌려 뱉습니다 · 불에 녹습니다",
	"pepper": "후추통 · 후추 구름에 불이 닿으면 터집니다",
	"icepenguin": "얼음 펭귄 · 불에는 녹고 물에는 얼어 커집니다",
	"dipbird": "물 먹는 새 · 빨간 물이 머리까지 차면 찍습니다 · 컵을 깨세요",
	"cooker": "압력밥솥 대왕 · 김이 차오르면 물로 식혀 뚜껑을 여세요",
}

## what a hit on one of a kind's parts is multiplied by (its PARTS row's "mult"), for the book's cards (Codex.foes)
static func part_mult(type: String, id: String) -> float:
	if owns(type):
		for p: Dictionary in ks(type).PARTS:
			if str(p.id) == id: return float(p.mult)
	return 1.0

## the kind's own file: its class, each a set of static functions
static func ks(type: String):
	match type:
		"fruit": return KkFruit
		"candybox": return KkCandybox
		"hangul": return KkHangul
		"mugsaucer": return KkMugsaucer
		"panegg": return KkPanegg
		"gummy": return KkGummy
		"pepper": return KkPepper
		"icepenguin": return KkIcepenguin
		"dipbird": return KkDipbird
		"cooker": return KkCooker
	return null

## a new fight (ToyFoes.clear): no shots in the air, no clouds, no ice, no words, nobody carried off
static func clear() -> void:
	KitchenShots.clear(); KitchenHaze.clear(); kills = 0; _ids = 0; _next = 0; _press_t = -1.0; stats = {}
	for type: String in KINDS:
		var K = ks(type)
		if K != null: K.reset()
	rng.seed = 5117; fx_rng.seed = 5118
	if tf != null and tf.player != null: tf.player.grip = 1.0

# ---------------- made ----------------
## a toy of the room: its kind's model under a node of its own (turned YXZ, as the others'), its far mesh, its bar
static func build(t: ToyFoes, e: Enemies.Foe, type: String, opts: Dictionary) -> void:
	tf = t; LivingFoes.tf = t; _ids += 1
	e.toy = true; e.g = Node3D.new(); e.g.rotation_order = EULER_ORDER_YXZ; t.en.add_child(e.g)
	var K = ks(type)
	e.k = {"kk": true, "ks": K, "id": _ids, "verb": "", "strike": -1.0, "from": 0.0, "tel": -1, "rest": 0.0, "t": 0.0, "quiet": 9.0, "reveal": 0.0,
		"flash": 0.0, "lskin": "", "lod": 0, "lparts": [], "opts": opts, "stun": 0.0, "ph": fx_rng.randf_range(0.0, TAU)}
	K.rig(t, e, opts)
	for p: Dictionary in e.parts:   # (every part says whether it is a weak spot: Enemies.raycast reads it)
		if not p.has("weak"): p.weak = false
	KeepsakeArt.far_of(e, K.far_key(e))
	t.en.add_bar(e, Enemies.BAR_RED)

## every kind's meshes at every fineness, their far meshes, materials and shaders: made once behind the loading card
static func warm(t: ToyFoes) -> void:
	tf = t
	if t.world == null or not (t.world.toy is ToyKitchen): return
	LivingFoes.tf = t
	var root := Node3D.new(); t.en.add_child(root)
	for type: String in KINDS:
		var K = ks(type)
		if K == null: continue
		for opts: Dictionary in K.variants():
			var e := Enemies.Foe.new(); e.type = type; e.T = ToyFoes.TOYS[type]
			e.k = {"kk": true, "ks": K, "id": -1, "lod": 0, "lparts": [], "opts": opts, "warm": true, "ph": 0.0}
			e.g = Node3D.new(); root.add_child(e.g)
			K.rig(t, e, opts); KeepsakeArt.far_of(e, K.far_key(e))
			var pl := KeepsakeArt.plan(e)
			for it: Array in e.k.lparts:
				for l in 3: KeepsakeArt.mesh(str(it[1]), it[2], l)
				KeepsakeArt.pick(str(it[1]), it[2], 1, int(pl.get(str(it[1]), 0))); KeepsakeArt.pick(str(it[1]), it[2], 2)
		K.extras()
	root.queue_free()
	KeepsakeArt.warm(); KitchenShots.warm(); KitchenHaze.warm(); LivingFx.warm_tel()

# ---------------- each frame ----------------
## its turn, awake (Enemies.update: near enough, or it has seen you): it notices you, does what its kind does, and is posed
static func update(t: ToyFoes, e: Enemies.Foe, dt: float, dist: float, to: Vector2, face_yaw: float) -> void:
	var k := e.k; var K = k.ks
	if not k.has("home"): k.home = e.pos
	k.t = float(k.t) + dt; k.quiet = float(k.quiet) + dt; k.reveal = maxf(0.0, float(k.reveal) - dt)
	_skin(e, dt)
	if k.has("held"): pass   # (in a saucer's light: the saucer moves it)
	elif k.has("fall"): _falling(e, dt)
	elif float(k.stun) > 0.0: k.stun = float(k.stun) - dt; K.stunned(t, e, dt)
	else:
		if not e.alert and K.sees(t, e, dist): wake(t, e)
		if e.alert: e.react = maxf(0.0, e.react - dt)
		K.act(t, e, dt, dist, to, face_yaw)
	if e.alive and (not e.is_far or e.far == null): K.pose(t, e, dt); _stars(e)

## knocked silly: three little stars go round over its head (made the first time it needs them)
static func _stars(e: Enemies.Foe) -> void:
	var k := e.k; var on := float(k.stun) > 0.2 and not k.has("held")
	if not k.has("stars"):
		if not on: return
		var n := Node3D.new(); e.g.add_child(n); k.stars = n
		for i in 3: var m := MeshInstance3D.new(); m.mesh = KeepsakeArt.mesh("kk_star", star, 1); m.material_override = KeepsakeArt.mat(); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var a := TAU * i / 3.0; m.position = Vector3(cos(a) * 0.42, 0.05 * i, sin(a) * 0.42); m.rotation.y = -a; n.add_child(m)
	var s: Node3D = k.stars; s.visible = on
	if on: s.position = Vector3(0.0, e.H + 0.22, 0.0); s.rotation.y = float(k.t) * 5.0; s.rotation.x = 0.16 * sin(float(k.t) * 3.0)
static func star(k: ArtKit) -> void: k.at(Vector3.ZERO, Vector3(0.0, PI / 2.0, 0.0)); k.paint("ffd42a", 0.0, 0.3, ArtKit.PLAIN).extrude(SaucerArt.star(0.15, 0.065), 0.05, 0.012, 1); k.pop()

## it has seen you: the "!" over it for its reaction time (Hud), the toys near it called, its kind taught once (Main)
static func wake(t: ToyFoes, e: Enemies.Foe) -> void:
	if e.alert or not e.alive: return
	t.en.alarm(e); t._call(e, CALL_R)
	e.seen_t = e.react; e.seen0 = e.react
	if t.en.first_met.is_valid(): t.en.first_met.call(e)

## whether it sees you: in its sight and nothing between, or near on its own level
static func sees(e: Enemies.Foe, dist: float) -> bool:
	return (e.los and dist < float(e.T.sight)) or (dist < SEE_NEAR and absf(tf.player.pos.y - e.pos.y) < 5.0)

## looked at a few times a second: far off one mesh (or its parts at their coarsest), near its parts at their finest or a
## little coarser; the sun's shadow near
static func lod(t: ToyFoes, e: Enemies.Foe, phone: bool, esh: float) -> void:
	var out := FAR_PHONE if phone else FAR
	var far := e.far != null and e.alive and not e.k.has("dead") and e.dist * Gfx.seem_far > out
	if far != e.is_far: e.is_far = far; t.show(e)
	var near := NEAR if e.H < 3.6 else e.H * 2.5
	var coarse := e.far == null and e.dist * Gfx.seem_far > maxf(out, near * 1.6)
	if not far and e.alive: KeepsakeArt.set_lod(e, 2 if coarse else (1 if (phone or e.dist * Gfx.seem > near) else 0))
	var sh := not phone and e.dist < esh
	if e.casts != (1 if sh else 0): t.cast(e, sh)

## hurt and not broken (Enemies.damage, after the hit has landed): it is seen for a while; its kind's own flinch
static func on_hurt(t: ToyFoes, e: Enemies.Foe) -> void:
	e.k.quiet = 0.0; e.k.reveal = 1.5; e.k.ks.hurt(t, e)

## a hit about to land (Enemies.damage, before the health comes off): where it struck (the part, or {} for a splash, a burn, a
## shot whose dart took its time) and what with (en.cause: "flame" the toy flamethrower, "shotgun" the water gun, "ruler" ...)
## decide what it does. Returns the damage to take, or below 0: taken up whole, its own sound and sparks made
static func took(en: Enemies, e: Enemies.Foe, dmg: float, at: Vector3, dir: Vector3, weak: bool, part: Dictionary) -> float:
	var k := e.k
	k.flash = FLASH_T; k.reveal = 1.5; k.hit = part
	if weak and part.has("mult"): dmg *= float(part.mult) / LivingFoes.head_of(en.cause)
	return float(k.ks.took(tf, e, dmg, at, dir, weak, part, en.cause))

## whether what is hurting it now is fire: the flamethrower's own, or the burn it left (Enemies._burns: no cause, no blast)
static func fire(e: Enemies.Foe, cause: String) -> bool: return cause == "flame" or (cause == "" and e.burn_t > 0.0 and not tf.en.blast)

# ---------------- a move: its wind-up, its warning, its strike ----------------
## a move begun: it strikes `wind` s from now, and its warning shows from now till then (LivingFx.telegraph: kind ring, line,
## cone or glint, at `at`, reaching r, toward `to`)
static func start(e: Enemies.Foe, verb: String, wind: float, tel := "", at := Vector3.ZERO, r := 0.0, to := Vector3.ZERO, half := 0.87) -> void:
	var k := e.k; cancel(e)
	k.verb = verb; k.from = now(); k.strike = now() + wind
	if tel != "": k.tel = LivingFx.telegraph(at, r, wind, tel, to, half)
	if tf.en.crew != null and tf.en.crew.own != null: tf.en.crew.own.began(e, verb, tel, at, r, to, half)   # (협동: told to the others, CrewToys)
static func doing(e: Enemies.Foe, verb: String) -> bool: return str(e.k.verb) == verb
static func due(e: Enemies.Foe) -> bool: return str(e.k.verb) != "" and now() >= float(e.k.strike)
## how far through its wind-up it is (0 at its start, 1 as it strikes)
static func wound(e: Enemies.Foe) -> float:
	var a := float(e.k.from); var b := float(e.k.strike)
	return clampf((now() - a) / maxf(b - a, 0.001), 0.0, 1.0)
## its move over: it rests this long before the next
static func done(e: Enemies.Foe, secs: float) -> void:
	var k := e.k; k.verb = ""; k.tel = -1; k.strike = -1.0; k.rest = now() + secs
static func resting(e: Enemies.Foe) -> bool: return now() < float(e.k.rest)
## whether it may begin something: over its first surprise, nothing on, rested
static func able(e: Enemies.Foe) -> bool: return e.alert and e.react <= 0.0 and str(e.k.verb) == "" and not resting(e)
## its move called off (broken, jammed, knocked over, carried away): the warning goes with it
static func cancel(e: Enemies.Foe) -> void:
	var k := e.k
	if int(k.get("tel", -1)) >= 0: LivingFx.cancel(int(k.tel))
	k.verb = ""; k.tel = -1; k.strike = -1.0
## knocked silly for a while: its move is called off
static func stun(e: Enemies.Foe, secs: float) -> void: cancel(e); e.k.stun = maxf(float(e.k.stun), secs)

# ---------------- what it does to you (LivingFoes': the damage, the knock back, reaching, facing) ----------------
## false: you slipped it (바람걸음): what goes with a blow landing (its knock, his laugh, ice under your feet) goes with that too
static func hit_you(e: Enemies.Foe, dmg: float, from: Vector3, kb := 0.0, zone := "body", sure := false) -> bool: return LivingFoes.hit_you(e, dmg, from, kb, zone, sure)
static func reaches(at: Vector3, r: float, h := 3.0) -> bool: return LivingFoes.reaches(at, r, h)
static func strikes(e: Enemies.Foe, dist: float, to: Vector2, reach: float, half := PI, high := INF) -> bool: return LivingFoes.strikes(e, dist, to, reach, half, high)
static func faces(e: Enemies.Foe, to: Vector2, half: float) -> bool: return LivingFoes.faces(e, to, half)
static func world_of(e: Enemies.Foe, o: Vector3) -> Vector3: return LivingFoes.world_of(e, o)
static func local_of(e: Enemies.Foe, p: Vector3) -> Vector3: return LivingFoes.local_of(e, p)
static func you() -> Vector3: return tf.player.pos + Vector3(0.0, 1.2, 0.0)
static func turn(e: Enemies.Foe, yaw: float, rate: float, dt: float) -> void: tf.en._turn_toward(e, yaw, rate, dt)
static func ground(e: Enemies.Foe, vx: float, vz: float, dt: float) -> bool:
	e.pos = out_of(e.pos, e.R, e.H)   # (the robot vacuum running into it pushes it along, as it does you, and does not throw it over to its far side)
	return LivingFoes.ground(e, vx, vz, dt)
static func under(p: Vector3, r := 0.1) -> float: return Phys.ground_at(p.x, p.y + 0.3, p.z, r)

# ---------------- getting about ----------------
## whether going `d` (a unit way on the floor plan) from where it stands keeps it on its level: nothing more than `drop` m down
## just ahead of its feet
static func safe(e: Enemies.Foe, d: Vector2, drop := 0.8, ahead := 0.5) -> bool:
	var a := e.R + ahead
	return Phys.ground_at(e.pos.x + d.x * a, e.pos.y + 0.35, e.pos.z + d.y * a, 0.1) > e.pos.y - drop
const TRY := [0.0, 0.55, -0.55, 1.15, -1.15, 1.75, -1.75]
## it walks toward d at sp m/s without going over an edge: where the way ahead drops, along the edge instead; true if it could
## not go straight (a wall, an edge)
static func walk(e: Enemies.Foe, d: Vector2, sp: float, dt: float, drop := 0.8) -> bool:
	if d.length_squared() < 0.0001 or sp <= 0.0: ground(e, 0.0, 0.0, dt); return false
	var u := d.normalized(); var s := 1.0 if int(e.k.id) % 2 == 0 else -1.0
	for a: float in TRY:
		var q := u.rotated(a * s)
		if not safe(e, q, drop): continue
		return ground(e, q.x * sp, q.y * sp, dt) or a != 0.0
	ground(e, 0.0, 0.0, dt); return true
## how much quicker those on foot are the farther you are off (they run to you from across the room: 1 within 12 m, as much as 1.9)
static func run(dist: float) -> float: return lerpf(1.0, 1.9, clampf((dist - 12.0) / 18.0, 0.0, 1.0))
## before it has seen you: it stands, turns about now and then, and strolls a little round where it was put
static func stroll(e: Enemies.Foe, dt: float, sp := 0.8, far := 4.0) -> void:
	var k := e.k
	if now() > float(k.get("st_t", 0.0)):
		k.st_t = now() + rng.randf_range(2.5, 6.0); k.st_go = rng.randf() < 0.45
		var back: Vector3 = (k.home as Vector3) - e.pos
		k.st_yaw = atan2(back.x, back.z) + rng.randf_range(-0.6, 0.6) if Vector2(back.x, back.z).length() > far else e.yaw + rng.randf_range(-1.8, 1.8)
	turn(e, float(k.get("st_yaw", e.yaw)), 1.6, dt)
	if bool(k.get("st_go", false)) and sp > 0.0: walk(e, Vector2(sin(e.yaw), cos(e.yaw)), sp, dt)
	else: ground(e, 0.0, 0.0, dt)
	k.pace = sp if bool(k.get("st_go", false)) else 0.0
## round you: nearer than `near` it backs off, past `far` it comes on, between it goes round you one way or the other
static func circle(e: Enemies.Foe, to: Vector2, dist: float, near: float, far: float, sp: float, dt: float, drop := 0.8) -> void:
	var k := e.k
	if not k.has("cir") or now() > float(k.cir_t): k.cir_t = now() + rng.randf_range(1.4, 3.4); k.cir = 1.0 if rng.randf() < 0.5 else -1.0
	var f := to / maxf(dist, 0.01); var fwd := 1.0 if dist > far else (-0.8 if dist < near else 0.0)
	var d := f * fwd + Vector2(-f.y, f.x) * float(k.cir) * (0.55 if fwd == 0.0 else 0.3); if fwd > 0.0: sp *= run(dist)
	if walk(e, d, sp * minf(1.0, d.length() + 0.35), dt, drop) and fwd == 0.0: k.cir = -float(k.cir)
	k.pace = sp * minf(1.0, d.length() + 0.35)

# ---------------- in the air ----------------
## p out of whatever it is half in, the shortest way: come down past an edge, let go of by a wall, off the fridge's door. Phys.move_xz
## puts one that is already in a box out at the end it was going from, and that may be the far end of the table: a fruit coming
## down along the table's edge was across it in a frame (and as wide in the air as on its feet: Enemies._separate shoves it by its
## full width). One deeper in than `most` is left to it
static func out_of(p: Vector3, r: float, h: float, most := 1.0) -> Vector3:
	for i in 3:
		var b := Phys.collide_at(p.x, p.y, p.z, r, h)
		if b == null: return p
		var w := b.minx - r - p.x; var o := b.maxx + r - p.x; var n := b.minz - r - p.z; var s := b.maxz + r - p.z
		var x := w if -w < o else o; var z := n if -n < s else s
		if minf(absf(x), absf(z)) > most: return p
		if absf(x) <= absf(z): p.x += x + signf(x) * 0.002
		else: p.z += z + signf(z) * 0.002
	return p
## off the ground at v (a hop, a lunge, thrown, let go of): flight() takes it on from here
static func leap(e: Enemies.Foe, v: Vector3) -> void: e.k.air = true; e.k.v = v; e.vy = 0.0; e.vel = Vector3.ZERO
static func up(e: Enemies.Foe) -> bool: return bool(e.k.get("air", false))
## a frame in the air, falling at g: a wall stops it (throws it back by `bounce`), a ceiling too. True as it comes down
static func flight(e: Enemies.Foe, dt: float, g := 26.0, bounce := 0.0, foot := 0.6) -> bool:
	var k := e.k; var v: Vector3 = k.v; var y0 := e.pos.y; var lim := Phys.HALF - e.R
	var was := out_of(e.pos, e.R, e.H); var res := Phys.move_xz(was, v.x * dt, v.z * dt, e.R, e.H, 0.0); k.bumped = bool(res[1])
	e.pos = LivingFoes.held(was, res[0], v.x * dt, v.z * dt, e.R, e.H)   # (never out at the far end of what it is in, 1.113.0)
	if res[1]: v.x *= -bounce; v.z *= -bounce
	v.y -= g * dt; e.pos.y += v.y * dt
	var c := Phys.ceil_at(e.pos.x, y0, e.pos.z, e.R * 0.7, e.H)
	if e.pos.y + e.H > c: e.pos.y = maxf(c - e.H, y0 - 0.5); v.y = minf(v.y, 0.0)
	e.pos.x = clampf(e.pos.x, -lim, lim); e.pos.z = clampf(e.pos.z, -lim, lim)
	var gy := Phys.ground_at(e.pos.x, maxf(y0, e.pos.y), e.pos.z, e.R * foot)
	if v.y <= 0.0 and e.pos.y <= gy: e.pos.y = gy; e.pos = out_of(e.pos, e.R, e.H); k.air = false; k.v = Vector3.ZERO; return true
	k.v = v; return false

## let go of by a saucer (k.fall): where it comes down it hits what is under it (you), and lies stunned a moment
static func _falling(e: Enemies.Foe, dt: float) -> void:
	var k := e.k
	if not flight(e, dt, DROP_G): return
	k.erase("fall"); k.stun = DROP.stun
	if reaches(e.pos, DROP.r, e.H) and hit_you(e, DROP.dmg, e.pos + Vector3(0.0, 2.0, 0.0), 5.0, "head"): note("dropped on you")
	LivingFoes.thud(e.pos, 0.35); LivingFx.sfx_near("toy_k_drop", e.pos, 0.9); dust(e.pos, 8, 3.0)
	k.ks.landed(tf, e)
static func drop(e: Enemies.Foe, v: Vector3) -> void: e.k.erase("held"); e.k.fall = true; leap(e, v)
## a ring of dust off the floor
static func dust(at: Vector3, n := 6, sp := 2.0, size := 0.8) -> void:
	for i in n:
		var a := TAU * i / n + fx_rng.randf_range(-0.2, 0.2); KitchenHaze.puff(at + Vector3(cos(a) * 0.4, 0.12, sin(a) * 0.4), Vector3(cos(a) * sp, 0.4, sin(a) * sp), 0.5, 0.22 * size, 0.9 * size, Color(0.84, 0.8, 0.74, 0.32))

## a flyer on its way to `to` at up to sp m/s, slowing as it comes there (`ease`); over what stands in its way, or (with a shelf
## over it) round it. How far it still is
static func glide(e: Enemies.Foe, to: Vector3, sp: float, dt: float, ease := 3.0) -> float:
	var k := e.k; var d := to - e.pos; var l := d.length(); var lim := Phys.HALF - e.R
	if float(k.get("over", 0.0)) > 0.0:
		k.over = float(k.over) - dt; var rd := float(k.get("round", 0.0))
		if rd == 0.0: d.y = maxf(d.y, 4.0)   # (up over it)
		else: d = Vector3(-d.z * rd, minf(d.y, 0.0), d.x * rd).normalized() * 6.0; l = maxf(l, 3.0)
	var want := d.normalized() * minf(sp, l * ease); var v: Vector3 = k.get("fv", Vector3.ZERO); v = v.lerp(want, 1.0 - exp(-dt * 5.0)); k.fv = v
	var was := out_of(e.pos, e.R * 0.7, e.H); var res := Phys.move_xz(was, v.x * dt, v.z * dt, e.R * 0.7, e.H, 0.0); e.pos = LivingFoes.held(was, res[0], v.x * dt, v.z * dt, e.R * 0.7, e.H)
	e.pos.x = clampf(e.pos.x, -lim, lim); e.pos.z = clampf(e.pos.z, -lim, lim)
	var g := Phys.ground_at(e.pos.x, e.pos.y + 0.2, e.pos.z, e.R * 0.5); var c := Phys.ceil_at(e.pos.x, e.pos.y, e.pos.z, e.R * 0.5, e.H)
	if res[1]:
		var shut := c - e.H < e.pos.y + 0.6
		if shut: k.round = -float(k.get("round", 0.0)) if float(k.get("round", 0.0)) != 0.0 and float(k.get("over", 0.0)) > 0.0 else (1.0 if int(k.id) % 2 == 0 else -1.0)
		else: k.round = 0.0
		k.over = 1.2 if shut else 0.7
	e.pos.y = clampf(e.pos.y + v.y * dt, g + 0.05, maxf(c - e.H, g + 0.05)); return l

# ---------------- after you, from one level to another ----------------
const JUMP := {"far": 30.0, "wind": 0.6, "over": 2.2, "g": 26.0, "most": 19.0}   # how near you are before it leaps, how high over the higher of the two levels, how fast along
## up and over and down at `at`
static func vault(e: Enemies.Foe, at: Vector3, over: float, g: float, most := 19.0) -> void:
	var top := maxf(e.pos.y, at.y) + over; var vy := sqrt(2.0 * g * (top - e.pos.y)); var tt := vy / g + sqrt(2.0 * (top - at.y) / g)
	var v := (Vector2(at.x - e.pos.x, at.z - e.pos.z) / tt).limit_length(most); leap(e, Vector3(v.x, vy, v.y))
## where it is to come down: short of you on what you stand on, each of them a little to its own side, and under open air (not
## on the table's or the island's top over your head); or null
static func beside_you(e: Enemies.Foe, to: Vector2, dist: float):
	var p := tf.player.pos; var gy := under(p); var d := (to / maxf(dist, 0.01)).rotated(((int(e.k.id) % 5) - 2) * 0.3); var high := maxf(e.pos.y, gy) + 3.0
	for back: float in [4.0, 2.5, 1.2, 6.0, 9.0, 13.0, 18.0, 24.0]:
		var x := p.x - d.x * back; var z := p.z - d.y * back; var g := Phys.ground_at(x, gy + 0.4, z, 0.3)
		if absf(g - gy) < 0.6 and absf(x) < Phys.HALF - 1.0 and absf(z) < Phys.HALF - 1.0 and Phys.ceil_at(x, gy, z, 0.4, e.H) > high: return Vector3(x, g, z)
	return null
## the way down off what it stands on, you being lower down and too far off to be leapt at: the nearest place past an edge, your
## side of it before the others, that lies lower and under open air, and how far that is; [] for none (looked for twice a second)
static func way_down(e: Enemies.Foe, d: Vector2) -> Array:
	var k := e.k
	if now() < float(k.get("down_t", 0.0)): return k.down
	k.down_t = now() + 0.5; k.down = []; var y := e.pos.y; var eye := e.pos + Vector3(0.0, e.eye_h, 0.0); var least := INF; var lim := Phys.HALF - 1.0
	for off: float in [0.0, 0.5, -0.5, 1.0, -1.0, 1.6, -1.6, 2.3, -2.3]:
		var v := d.rotated(off)
		for far: float in [3.5, 5.5, 8.0, 12.0, 17.0, 23.0]:
			var x := e.pos.x + v.x * far; var z := e.pos.z + v.y * far
			if far + 4.0 * absf(off) >= least or absf(x) > lim or absf(z) > lim: break
			var g := Phys.ground_at(x, y + 0.2, z, 0.5)
			if g > y - 1.6 or Phys.ceil_at(x, g, z, 0.5, e.H) < y + 3.0: continue
			if Phys.line_of_sight(eye, Vector3(x, eye.y, z)): least = far + 4.0 * absf(off); k.down = [Vector3(x, g, z), far]
			break
	return k.down
## one that leaps after you (the knights, the bears, the pepper pots): on another level than you it gets its legs under it and
## leaps, a ring where it will come down; too far off for that it leaps down off its counter first, and walks on your way. True
## while it sees to that
static func after(e: Enemies.Foe, to: Vector2, dist: float, sp: float, dt: float) -> bool:
	var k := e.k
	if doing(e, "crouch"):
		ground(e, 0.0, 0.0, dt)
		if due(e): k.verb = ""; k.tel = -1; k.rest = now() + 0.25; vault(e, k.land, JUMP.over, JUMP.g, JUMP.most); LivingFx.sfx_near("toy_k_whoosh", e.pos, 0.6, 0.06, 1.1); note(e.type + " leaps")
		return true
	var dy := tf.player.pos.y - e.pos.y
	if absf(dy) < 1.6 or str(k.verb) != "": return false
	if able(e) and dist < float(JUMP.far) and Phys.ceil_at(e.pos.x, e.pos.y, e.pos.z, 0.3, e.H) > maxf(e.pos.y, e.pos.y + dy) + 3.0:
		var at = beside_you(e, to, dist)
		if at != null: k.land = at; start(e, "crouch", JUMP.wind, "ring", (at as Vector3) + Vector3(0.0, 0.05, 0.0), 1.2); return true
	var d := to / maxf(dist, 0.01)
	if dy < 0.0:
		var w := way_down(e, d)
		if not w.is_empty():
			var at: Vector3 = w[0]
			if float(w[1]) < 7.0 and able(e): k.land = at; start(e, "crouch", JUMP.wind, "ring" if at.distance_to(tf.player.pos) < 40.0 else "", at + Vector3(0.0, 0.05, 0.0), 1.2); return true   # (far off nobody needs the ring)
			sp *= run(dist); walk(e, Vector2(at.x - e.pos.x, at.z - e.pos.z), sp, dt); k.pace = sp; return true
	if dist < 7.0 or (dy > 0.0 and dist < 20.0): d = (-d + Vector2(-e.pos.x, 18.0 - e.pos.z) * 0.02).normalized()   # (right under or over you: away from there, to where it can leap)
	walk(e, d, sp, dt); k.pace = sp; return true

## a flyer's side of you: the way off you nearest to `ang` that has nothing between you and it, `far` off and `high` over your
## feet (looked for twice a second)
static func open_side(e: Enemies.Foe, ang: float, far: float, high: float) -> float:
	var k := e.k
	if now() >= float(k.get("open_t", 0.0)):
		k.open_t = now() + 0.5; k.open = 0.0; var p := tf.player.pos; var s := 1.0 if int(k.id) % 2 == 0 else -1.0
		for off: float in [0.0, 0.6, -0.6, 1.2, -1.2, 1.9, -1.9, 2.6, -2.6]:
			var a := ang + off * s; var at := p + Vector3(sin(a) * far, high, cos(a) * far)
			if absf(at.x) < Phys.HALF - 1.5 and absf(at.z) < Phys.HALF - 1.5 and Phys.line_of_sight(p + Vector3(0.0, 1.6, 0.0), at): k.open = off * s; break
	return ang + float(k.open)

## the way to you: on the floor round what stands between (Phys' walking grid), anywhere else straight
static func way(e: Enemies.Foe, to: Vector2) -> Vector2:
	if not e.los and e.pos.y < 1.0 and tf.player.pos.y < 1.5:
		var f := Phys.flow_dir(e.pos.x, e.pos.z)
		if f != Vector2.ZERO: return f.normalized()
	return to / maxf(to.length(), 0.01)

# ---------------- each frame, all of them ----------------
## the room's own turn (ToyFoes.tick): the clock, the warnings, the shots in the air, the steam, the pepper and the ice, and
## what goes on beyond any one toy (the magnets' words, the fruit's halves finding each other)
static func tick(t: ToyFoes, dt: float) -> void:
	tf = t; LivingFoes.tf = t
	if LivingFx.cur != null: LivingFx.cur.tel_turn(dt)
	KitchenShots.tick(t, dt)
	KitchenHaze.tick(t, dt)
	var gone := t.en.unseen()   # (바람걸음: what they do together, about where they take you to be; nobody far off makes you out, WindWalk)
	if gone: t.en.wind.mask(dt)
	for type: String in KINDS:
		var K = ks(type)
		if K != null: K.room(t, dt)
	if gone: t.en.here()
	else: _look(t); _press(t)
## the next of them called (PRESS)
static func _press(t: ToyFoes) -> void:
	var p := t.player
	if p.hp <= 0.0 or p.chute or t.en.list.size() < 20: return   # (a check's few are left alone)
	if _press_t < 0.0: _press_t = now() + float(PRESS.first)
	if now() < _press_t: return
	_press_t = now() + 0.5; var n := 0; var best: Enemies.Foe = null; var bd := 250.0   # (from one corner of the room to the other is 200 m: whoever is farther has been sent out of it, as the checks of an empty room do)
	for e: Enemies.Foe in t.en.list:
		if not e.alive or not (e.type in ROAM): continue
		var d := e.pos.distance_to(p.pos)
		if e.alert: n += 1 if d < float(PRESS.r) else 0
		elif d < bd: bd = d; best = e
	if n >= int(PRESS.n) or best == null: return
	wake(t, best); note("called"); _press_t = now() + float(PRESS.gap)
## those far off (LOOK), three of the room's a frame: one that makes you out wakes, and comes
static func _look(t: ToyFoes) -> void:
	var L := t.en.list
	if L.is_empty() or t.player.hp <= 0.0: return
	for j in 3:
		_next = (_next + 1) % L.size(); var e: Enemies.Foe = L[_next]
		if e.alert or not e.alive or not LOOK.has(e.type) or not e.k.has("kk") or e.k.has("held") or e.k.has("fall"): continue
		if e.pos.distance_to(t.player.pos) < float(LOOK[e.type]) and Phys.line_of_sight(e.pos + Vector3(0.0, e.eye_h, 0.0), you() + Vector3(0.0, 0.3, 0.0)): wake(t, e)

## its paint for what is on it now: a hit's flash, wet from the water gun, sticky with soda, scorched: one shared material for
## each such state (KeepsakeArt.skin, as 5-3's); the parts in a material of their own by their kind (KkX.skinned)
static func _skin(e: Enemies.Foe, dt: float) -> void:
	var k := e.k
	if float(k.flash) > 0.0: k.flash = maxf(0.0, float(k.flash) - dt)
	var fl := float(k.flash) > 0.0; var wet := float(k.get("wet", 0.0)) > 0.0
	var goo := str(k.get("goo", "")) if float(k.get("goo_t", 0.0)) > 0.0 else ""
	var ch := int(floor(clampf(float(k.get("char", 0.0)), 0.0, 1.0) * 3.0 + 0.001))
	var key := "%d%d%s%d" % [1 if fl else 0, 1 if wet else 0, goo, ch]
	if key == str(k.lskin): return
	k.lskin = key; KeepsakeArt.dress(e, fl, wet, goo, ch); k.ks.skinned(e, fl, wet, ch)

# ---------------- the fire and the water in your hands ----------------
## whether the toy flamethrower in your hands is burning now, and from where, which way (its muzzle is your eye, near enough)
static func your_fire() -> Array: return _your("flame", 0.09)
## ...and the water gun: just now shot
static func your_water() -> Array: return _your("shotgun", 0.05)
static func _your(gun: String, within: float) -> Array:
	var g = tf.game.guns if tf.game != null else null
	if g == null or str(g.shot_by) != gun or float(g.since_shot) > within or g.cam == null or not g.cam.is_inside_tree(): return []
	return [g.cam.global_position, -g.cam.global_basis.z]

# ---------------- where they stand at the start ----------------
## a toy of `type` put somewhere in one of rects (each [x0, x1, z0, z1, y]), the first that has room; its opts. The Foe, or null
static func put_in(put: Callable, at: Callable, type: String, rects: Array, opts := {}, gap := 3.0, rad := 0.7):
	for r: Array in rects:
		var p = at.call(r[0], r[1], r[2], r[3], r[4], gap, rad)
		if p != null: return put.call(type, p, opts)
	for r: Array in rects:   # (crowded: closer together)
		var p = at.call(r[0], r[1], r[2], r[3], r[4], gap * 0.5, rad)
		if p != null: return put.call(type, p, opts)
	return null

## the hundred (put: game.gd's, which spawns and numbers them). The same room every time: the draws are the stage's own
static func populate(t: ToyFoes, put: Callable, SR: World.Rng) -> void:
	tf = t; clear()
	if t.world.toy != null and t.world.toy.G != null: LivingFx.tel_only(t.world.toy.G)
	var at := t._spots(SR, KkCooker.taken())
	for type: String in KINDS:
		var K = ks(type)
		if K != null: K.place(t, put, at)
