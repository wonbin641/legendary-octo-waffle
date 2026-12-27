class_name LivingFoes
extends RefCounted
## Stage 5-3's living room's nine kinds of toys (1.90.0, the owner's guide §6): a tumbler, a jack-in-the-box, a battle top,
## paper cranes in flocks, nutcrackers in squads, a marionette, a music box's ballerina, a bubble frog and the matryoshka.
## None of the old four ever comes here and none of these goes anywhere else. ToyFoes and ToyBreak hand each of them over
## at the top of their functions (one line each: the guide's guards); this only dispatches to each kind's own file
## (scripts/living/ks_*.gd: its model, its mind, its poses, how a hit lands on it and how it breaks) and keeps what they
## share: the waltz's strike times, the warnings, their skins (a hit's flash, wet, sticky, scorched), the far meshes and
## the finer and coarser meshes, the squads and the flocks, the bubble that holds you, and the seeded draws (R7)

const KINDS := ["tumbler", "jackbox", "spintop", "origami", "nutcracker", "marionette", "ballerina", "bubblefrog", "matryoshka"]
const FAR := 20.0; const FAR_PHONE := 18.0   # past this a toy is one mesh (28 as the other rooms' toys at first: 20, the guide's 10.3 third step)
const NEAR := 8.0                 # nearer than this it is drawn at its finest (a computer); out to FAR a little coarser
const SEE_NEAR := 6.0             # nearer than this it knows you are there, seen or not
const CALL_R := 14.0              # one that wakes wakes the toys this near it
const FLASH_T := 0.06             # a hit: its paint 1.25 times as bright this long (6.1.6: toys have no orange flash)
const AURA_R := 14.0              # a ballerina's music: the toys this near her are quicker... (KsBallerina, 6.9)
const AURA := 1.25                # ...by this, and rest a fifth less between their moves
const BLIND_GAP := 3.0            # never two of her mirror's glares within this long (the skill: never 3 flashes a second)
const WAKE_KILLS := 50            # the matryoshka wakes when this many of the room's toys are broken (6.11)
const START := Vector3(0.0, 0.0, 58.0)   # where you come down (ToyLiving.SPAWN): the placing keeps 18 m from it
const GAP := 2.4                  # no two toys nearer than this at the start (6.12)
const KB_UP := 3.2                # a knockback lifts you this much (m/s) off the floor

static var rng := RandomNumberGenerator.new()      # gameplay choices only: seeded 7170 in populate (R7)
static var fx_rng := RandomNumberGenerator.new()   # looks only (wobble phases, sparks, idle fidgets): seeded 7171
static var tf: ToyFoes = null
static var kills := 0             # the room's toys broken in this fight (the matryoshka wakes at WAKE_KILLS)
static var blind := 0.0           # the ballerina's mirror's glare on your eyes: seconds left (Hud draws it)...
static var blind0 := 1.2          # ...of how long
static var blind_at := -99.0      # (the play time the last one began)
static var squads: Array = []     # the nutcrackers' three squads (KsNutcracker): {"men": [Foe], "drum": Foe or null, ...}
static var flocks: Array = []     # the paper cranes' four flocks (KsOrigami): {"birds": [Foe], ...}
static var trap := {}             # the bubble that holds you (KsBubblefrog), or {}
static var _ids := 0
static var _ks := {}

static func owns(type: String) -> bool: return type in KINDS

## the first time you meet each kind (1.90.0, the guide's 9.3): its name and the one thing to know, under the crosshair, once
## per player (seen "foe_" + its type: Main.first_met_line). Apart from Main.FIRST_MET, the men's nine (a final check keeps
## that table at nine); in the game's own 합니다 tone, at most 40 characters each
const FIRST_MET := {
	"tumbler": "오뚝이 · 몸통은 거의 안 아픕니다 · 기울어 드러난 밑동을 쏘세요",
	"jackbox": "깜짝 상자 · 다섯 음을 다 연주하면 튀어나옵니다",
	"spintop": "배틀 팽이 · 빨리 돌면 총알이 튕깁니다 · 위에서 쏘세요",
	"origami": "종이학 · 금빛 선을 따라 내리꽂습니다 · 옆으로 비키세요",
	"nutcracker": "호두까기 인형 · 북 치는 병사부터 쓰러뜨리세요",
	"marionette": "꼭두각시 곡예사 · 줄 다섯을 끊으면 무너집니다",
	"ballerina": "오르골 발레리나 · 오르골 소리를 따라가세요 · 태엽 열쇠가 약점",
	"bubblefrog": "비눗방울 개구리 · 목이 부풀 때 울음주머니를 쏘세요",
	"matryoshka": "마트료시카 대모 · 껍데기 다섯 · 진짜는 자장가를 흥얼거립니다",
}

## what a hit on one of a kind's parts is multiplied by (its PARTS row's "mult"; the marionette's body and head are
## PARTS_BODY), for the book's cards (Codex.foes): a card never types a multiplier the kind already has. The matryoshka's
## parts are made with her (KsMatryoshka.rig): her body and head take a hit as it comes on every shell
static func part_mult(type: String, id: String) -> float:
	var rows: Array = []
	if type == "marionette": rows = KsMarionette.PARTS_BODY
	elif type != "matryoshka" and owns(type): rows = ks(type).PARTS
	for p: Dictionary in rows:
		if str(p.id) == id: return float(p.mult)
	return 1.0

## the kind's own file: its class (KsTumbler and the rest), each a set of static functions
static func ks(type: String):
	match type:
		"tumbler": return KsTumbler
		"jackbox": return KsJackbox
		"spintop": return KsSpintop
		"origami": return KsOrigami
		"nutcracker": return KsNutcracker
		"marionette": return KsMarionette
		"ballerina": return KsBallerina
		"bubblefrog": return KsBubblefrog
		"matryoshka": return KsMatryoshka
	return null

## a new fight (ToyFoes.clear): no shots in the air, no squads, no flocks, nobody held in a bubble
static func clear() -> void:
	LivingShots.clear(); KsMarionette.reset(); KsBallerina.reset(); KsBubblefrog.reset(); KsMatryoshka.reset(); squads.clear(); flocks.clear(); trap = {}; kills = 0; blind = 0.0; blind_at = -99.0; _ids = 0; LivingFx.hush()
	rng.seed = 7170; fx_rng.seed = 7171

# ---------------- made ----------------
## a toy of the room: its kind's model under a node of its own (turned YXZ, as the others'), its far mesh, its bar
static func build(t: ToyFoes, e: Enemies.Foe, type: String, opts: Dictionary) -> void:
	tf = t; _ids += 1
	e.toy = true; e.g = Node3D.new(); e.g.rotation_order = EULER_ORDER_YXZ; t.en.add_child(e.g)
	var K = ks(type)
	e.k = {"lv": true, "ks": K, "id": _ids, "verb": "", "strike": -1.0, "tel": -1, "rest": 0.0, "t": 0.0, "quiet": 9.0, "reveal": 0.0,
		"flash": 0.0, "lskin": "", "lod": 0, "lparts": [], "buff": 1.0, "buff_t": 0.0, "opts": opts, "home": Vector3.ZERO, "bar": -1, "beat": -1}
	K.rig(t, e, opts)
	KeepsakeArt.far_of(e, K.far_key(e))
	t.en.add_bar(e, Enemies.BAR_RED)

## every kind's meshes at every fineness, their far meshes, materials and shaders: made once behind the loading card
static func warm(t: ToyFoes) -> void:
	tf = t
	if t.world == null or not (t.world.toy is ToyLiving): return
	var root := Node3D.new(); t.en.add_child(root)
	for type: String in KINDS:
		var K = ks(type)
		for opts: Dictionary in K.variants():
			var e := Enemies.Foe.new(); e.type = type; e.T = ToyFoes.TOYS[type]
			e.k = {"lv": true, "ks": K, "id": -1, "lod": 0, "lparts": [], "opts": opts, "warm": true}
			e.g = Node3D.new(); root.add_child(e.g)
			K.rig(t, e, opts); KeepsakeArt.far_of(e, K.far_key(e))
			var pl := KeepsakeArt.plan(e)
			for it: Array in e.k.lparts:
				for l in 3: KeepsakeArt.mesh(str(it[1]), it[2], l)
				KeepsakeArt.pick(str(it[1]), it[2], 1, int(pl.get(str(it[1]), 0))); KeepsakeArt.pick(str(it[1]), it[2], 2)
		K.extras()
	root.queue_free()
	KeepsakeArt.warm(); LivingShots.warm(); LivingFx.warm_tel()

# ---------------- each frame ----------------
## its turn, awake (Enemies.update: near enough, or it has seen you): it notices you, does what its kind does, and is posed
static func update(t: ToyFoes, e: Enemies.Foe, dt: float, dist: float, to: Vector2, face_yaw: float) -> void:
	var k := e.k; var K = k.ks
	k.t = float(k.t) + dt; k.quiet = float(k.quiet) + dt; k.reveal = maxf(0.0, float(k.reveal) - dt)
	_skin(e, dt)
	if not e.alert and K.sees(t, e, dist): wake(t, e)
	K.act(t, e, dt, dist, to, face_yaw)
	if e.alive and (not e.is_far or e.far == null): K.pose(t, e, dt)

## it has seen you: the "!" over it for its reaction time (Hud), the toys near it called, its kind taught once (Main)
static func wake(t: ToyFoes, e: Enemies.Foe) -> void:
	if e.alert or not e.alive: return
	t.en.alarm(e); t._call(e, CALL_R)
	e.seen_t = e.react; e.seen0 = e.react
	if t.en.first_met.is_valid(): t.en.first_met.call(e)

## whether it sees you: in its sight and nothing between, or near
static func sees(e: Enemies.Foe, dist: float) -> bool: return (e.los and dist < float(e.T.sight)) or dist < SEE_NEAR

## (ToyFoes._walk: the old kinds' legs. Nothing calls it for these: each kind poses itself in pose)
static func walk(_t: ToyFoes, _e: Enemies.Foe, _sp: float, _dt: float, _aim: bool, _at = null) -> void:
	pass

## looked at a few times a second: far off one mesh, near its parts at its finest or a little coarser; the sun's shadow near
static func lod(t: ToyFoes, e: Enemies.Foe, phone: bool, esh: float) -> void:
	var far := e.far != null and e.alive and not e.k.has("dead") and e.dist * Gfx.seem_far > (FAR_PHONE if phone else FAR)
	if far != e.is_far: e.is_far = far; t.show(e)
	var near := NEAR if e.H < 6.0 else e.H * 2.5   # (the matryoshka's big dolls: finest out to 2.5 times their height)
	var coarse := e.far == null and e.dist * Gfx.seem_far > maxf(FAR_PHONE if phone else FAR, near * 2.0)   # (one with no far mesh, the marionette and the matryoshka: its coarsest parts out there)
	if not far and e.alive: KeepsakeArt.set_lod(e, 2 if coarse else (1 if (phone or e.dist * Gfx.seem > near) else 0))
	var sh := not phone and e.dist < esh
	if e.casts != (1 if sh else 0): t.cast(e, sh)

## (ToyFoes.rebake: nothing comes off these but what their kinds take off themselves, and their far meshes are their rest poses)
static func rebake(_t: ToyFoes, _e: Enemies.Foe) -> void:
	pass

## hurt and not broken (Enemies.damage, after the hit has landed): it is seen for a while; its kind's own flinch
static func on_hurt(t: ToyFoes, e: Enemies.Foe) -> void:
	e.k.quiet = 0.0; e.k.reveal = 1.5
	e.k.ks.hurt(t, e)

## a hit about to land (Enemies.damage, before the health comes off): where it struck (the part, or {} for a splash) and what
## with (en.cause) decide what it does. Returns the damage to take, or below 0: taken up whole (a parry, a cut string), its
## own sound and sparks made. The guide's part multipliers stand: a weak spot's hit comes in at the gun's head multiplier
## (Guns), so it is put back to the part's own
static func took(en: Enemies, e: Enemies.Foe, dmg: float, at: Vector3, dir: Vector3, weak: bool, part: Dictionary) -> float:
	var k := e.k; k.flash = FLASH_T; k.reveal = 1.5; k.hit = part   # (LivingBreak.struck: what the chips are made of)
	if weak and part.has("mult"): dmg *= float(part.mult) / head_of(en.cause)
	return float(k.ks.took(tf, e, dmg, at, dir, weak, part, en.cause))

## the head multiplier a weak spot's hit came in at: the gun's (Weapons.LIST), the ruler's 2 (Guns.melee)
static func head_of(cause: String) -> float:
	if cause == "ruler": return 2.0
	if Weapons.LIST.has(cause): return maxf(float(Weapons.LIST[cause].get("head", 1.0)), 0.01)
	return 1.0

# ---------------- the waltz: every attack lands on a beat ----------------
## a move begun: it strikes on beat `beat` of a bar (0 the downbeat) at least `wind` bars from now (never under 0.75 bar: the
## warning's least), and its warning shows from now till then (LivingFx.telegraph: kind ring, line, cone or glint, at `at`,
## reaching r, toward `to`). The strike's play time is kept (WaltzClock.strike_at), never the music's
static func start(e: Enemies.Foe, verb: String, beat: int, wind: float, tel := "", at := Vector3.ZERO, r := 0.0, to := Vector3.ZERO, half := 0.87) -> void:
	var k := e.k; cancel(e)
	k.verb = verb; k.strike = WaltzClock.strike_at(beat, maxf(0.75, wind) * WaltzClock.BAR); k.vt = 0.0
	if tel != "": k.tel = LivingFx.telegraph(at, r, float(k.strike) - WaltzClock.game_t, tel, to, half)
	if tf.en.crew != null and tf.en.crew.own != null: tf.en.crew.own.began(e, verb, tel, at, r, to, half)   # (협동: told to the others, CrewToys)
## what the living room has of its own to tell the others in 협동 (CrewLiving): null alone
static func shared(): return tf.en.crew.own if tf.en.crew != null else null
## whether its move's beat has come
static func due(e: Enemies.Foe) -> bool: return str(e.k.verb) != "" and WaltzClock.game_t >= float(e.k.strike)
## seconds to its move's strike (below 0: past it)
static func left(e: Enemies.Foe) -> float: return float(e.k.strike) - WaltzClock.game_t
## its move over: it rests `bars` bars before the next (a fifth less in a ballerina's music)
static func done(e: Enemies.Foe, bars: float) -> void:
	var k := e.k; k.verb = ""; k.tel = -1; k.strike = -1.0
	k.rest = WaltzClock.game_t + bars * WaltzClock.BAR * (0.8 if float(k.buff) > 1.0 else 1.0)
## whether it is resting after a move
static func resting(e: Enemies.Foe) -> bool: return WaltzClock.game_t < float(e.k.rest)
## its move called off (it was broken, jammed, shut, knocked over): the warning goes with it
static func cancel(e: Enemies.Foe) -> void:
	var k := e.k
	if int(k.get("tel", -1)) >= 0: LivingFx.cancel(int(k.tel))
	k.verb = ""; k.tel = -1; k.strike = -1.0
## the bar and the beat now (whole numbers since the start), for a kind that does something once a bar or once a beat
static func bar_n() -> int: return floori(WaltzClock.now() / WaltzClock.BAR)
static func beat_n() -> int: return floori(WaltzClock.now() / WaltzClock.BEAT)
## true once each new bar (its own count: e.k.bar), and once each new beat (e.k.beat)
static func new_bar(e: Enemies.Foe) -> bool:
	var b := bar_n()
	if b == int(e.k.bar): return false
	e.k.bar = b; return true
static func new_beat(e: Enemies.Foe) -> bool:
	var b := beat_n()
	if b == int(e.k.beat): return false
	e.k.beat = b; return true

# ---------------- what it does to you ----------------
## it hits you: the damage (its own multiplier: a harder level's), and thrown back from `from` at kb m/s (and up). false: you
## slipped it (바람걸음, Player.slip), and what came at you goes on past you. sure: it has you already, and is not to be slipped
static func hit_you(e: Enemies.Foe, dmg: float, from: Vector3, kb := 0.0, zone := "body", sure := false) -> bool:
	var p := tf.player
	if p == null or p.hp <= 0.0: return true
	if not sure and p.slip(from): return false
	p.hurt(dmg * e.dmg_mul, from, zone, true)
	if kb > 0.0 and not p.held and p.invuln <= 0.0 and not p.firm:   # (전쟁의 포효: hurt, and not moved)
		var d := Vector3(p.pos.x - from.x, 0.0, p.pos.z - from.z)
		d = d.normalized() if d.length() > 0.05 else Vector3(sin(e.yaw), 0.0, cos(e.yaw))
		p.launch(d * kb + Vector3(0.0, KB_UP, 0.0))
	return true
## whether you are within r of `at` on the floor plan, your height and h's overlapping (h: how tall the reach is)
## Unseen (바람걸음) your body is where it is all the same: in reach, it is you yourself it has to do with (Enemies.here)
static func reaches(at: Vector3, r: float, h := 3.0) -> bool:
	if (tf.en.unseen() or tf.en.crew != null) and _on(tf.en.body(), at, r, h): tf.en.here()   # (in 협동 too, whomever of us it goes for)
	return near(at, r, h)
## ...and by where it takes you to be, for one making up its mind
static func near(at: Vector3, r: float, h := 3.0) -> bool: return _on(tf.player, at, r, h)
static func _on(p: Player, at: Vector3, r: float, h: float) -> bool:
	var d := Vector2(p.pos.x - at.x, p.pos.z - at.z).length()
	return d < r + Player.R and p.pos.y < at.y + h and p.pos.y + Player.HEIGHT > at.y - 0.3
## ...for a blow measured by its own turn's way to you and distance (to, dist): whether it strikes, you within `reach` before it and
## less than `high` above or below its feet. Unseen, it is measured to your real body, and in it, you are whom it has to do with
static func strikes(e: Enemies.Foe, dist: float, to: Vector2, reach: float, half := PI, high := INF) -> bool:
	var p := tf.en.body(); var gone := p != tf.player
	if gone: to = Vector2(p.pos.x - e.pos.x, p.pos.z - e.pos.z); dist = to.length()
	if dist >= reach or (half < PI and not faces(e, to, half)) or absf(p.pos.y - e.pos.y) >= high: return false
	if gone: tf.en.here()
	return true
## whether you are within `half` radians of where it faces (to: from it to you on the floor plan)
static func faces(e: Enemies.Foe, to: Vector2, half: float) -> bool:
	if to.length() < 0.01: return true
	var f := Vector2(sin(e.yaw), cos(e.yaw)); return f.dot(to.normalized()) >= cos(half)
## the shooter's side of it: whether `dir` (a shot's way) comes from in front of it within `half` radians
static func from_front(e: Enemies.Foe, dir: Vector3, half: float) -> bool:
	var f := Vector2(sin(e.yaw), cos(e.yaw)); var d := Vector2(-dir.x, -dir.z)
	if d.length() < 0.01: return false
	return f.dot(d.normalized()) >= cos(half)
## its own frame: a point of it (x right, y up, z forward, in its measure) in the room
static func world_of(e: Enemies.Foe, o: Vector3) -> Vector3:
	var cy := cos(e.yaw); var sy := sin(e.yaw)
	return Vector3(e.pos.x + (o.x * cy + o.z * sy) * e.scale, e.pos.y + o.y * e.scale, e.pos.z + (-o.x * sy + o.z * cy) * e.scale)
## ...and back: a point of the room in its frame
static func local_of(e: Enemies.Foe, p: Vector3) -> Vector3:
	var cy := cos(e.yaw); var sy := sin(e.yaw); var d := (p - e.pos) / maxf(e.scale, 0.01)
	return Vector3(d.x * cy - d.z * sy, d.y, d.x * sy + d.z * cy)
## a heavy blow on the floor near you: the view shakes (Player.shake: trauma, the biggest wins), less the farther off
static func thud(at: Vector3, k: float, r := 14.0) -> void:
	if tf == null or tf.player == null: return
	var p := tf.player if tf.en.crew == null else tf.en.crew.you; var d := p.pos.distance_to(at)
	if d < r: p.shake = maxf(p.shake, k * (1.0 - d / r))
## where you are, for a shot: your chest
static func you() -> Vector3: return tf.player.pos + Vector3(0.0, 1.25, 0.0)
## on the floor: its walk (and its knockback) with the room's steps and gravity, and the knockback fading
static func ground(e: Enemies.Foe, vx: float, vz: float, dt: float) -> bool:
	var blocked := tf.en._ground_move(e, vx + e.vel.x, vz + e.vel.z, dt); e.vel *= exp(-dt * 6.0)
	return blocked
## it has gone no farther along the floor than the step it took (1.110.0). Phys.move_xz puts one that is already a little inside something out
## at the end it was going from, and of a wall of this room that end is up to 140 m away. These toys can be: the frog is narrower in the air than
## on its feet, so it lands with its side in the wall. Its next step, or another toy at its elbow, had it at the far end of the room in a
## frame (ten times in seven minutes of one fight), and the second doll, come out over the console's edge, stood outside in the wall, where
## nobody finds her and the stage has no end. Now such a one is put out the shortest way, and stays in the room
static func kept(e: Enemies.Foe, was: Vector3, dx: float, dz: float) -> void: e.pos = held(was, e.pos, dx, dz, e.R, e.H)
## the same for one r wide and h tall that Phys.move_xz has taken from was to now
static func held(was: Vector3, now: Vector3, dx: float, dz: float, r: float, h: float) -> Vector3:
	var x := now.x - was.x; var z := now.z - was.z
	return now if x * x + z * z <= dx * dx + dz * dz + 0.01 else clear_near(was, r, h)
## the place nearest p, in the room, where one r wide and h tall has nothing in it but what it can step on: p itself where it is so, or where
## there is none within OUT_MOST
static func clear_near(p: Vector3, r: float, h: float) -> Vector3:
	var lim := Phys.HALF - r; var q := Vector3(clampf(p.x, -lim, lim), p.y, clampf(p.z, -lim, lim)); var tall := maxf(h - 0.5, 0.3)
	if Phys.collide_at(q.x, q.y + 0.46, q.z, r, tall) == null: return q
	for i in range(1, ceili(OUT_MOST / 0.25) + 1):
		for j: int in [0, 2, 4, 6, 1, 3, 5, 7]:
			var a := j * PI * 0.25; var x := q.x + sin(a) * 0.25 * i; var z := q.z + cos(a) * 0.25 * i
			if absf(x) <= lim and absf(z) <= lim and Phys.collide_at(x, q.y + 0.46, z, r, tall) == null: return Vector3(x, q.y, z)
	return q
const OUT_MOST := 5.0   # m
## turning toward a heading at `rate` radians a second
static func turn(e: Enemies.Foe, yaw: float, rate: float, dt: float) -> void: tf.en._turn_toward(e, yaw, rate, dt)
## its speed now (a ballerina's music)
static func quick(e: Enemies.Foe) -> float: return float(e.k.buff)

# ---------------- each frame, all of them ----------------
## the room's own turn (ToyFoes.tick): the shots in the air, the bubble that holds you, the squads' drums and volleys, the
## flocks, the tops (their clashes, their whine, those spun out), the ballerinas' music on the toys near them, the matryoshka
## asleep in her corner, the glare in your eyes
static func tick(t: ToyFoes, dt: float) -> void:
	tf = t
	LivingShots.tick(t, dt)
	blind = maxf(0.0, blind - dt)
	KsBubblefrog.trap_tick(t, dt)
	if t.en.unseen(): t.en.wind.mask(dt)   # (what they do together, they do about where they take you to be: WindWalk)
	KsNutcracker.squads_tick(t, dt)
	KsOrigami.flocks_tick(t, dt)
	KsSpintop.tops_tick(t, dt)
	KsMatryoshka.watch(t, dt)
	t.en.here()
	KsBallerina.music_tick(t, dt)
	for e in t.en.list:
		if not e.toy or not e.k.has("lv"): continue
		e.k.buff_t = float(e.k.buff_t) - dt
		if float(e.k.buff_t) <= 0.0: e.k.buff_t = 0.5; e.k.buff = AURA if (e.type != "ballerina" and KsBallerina.in_music(t, e.pos)) else 1.0

## the ballerina's mirror in your eyes (KsBallerina): never two within BLIND_GAP s
static func dazzle(secs: float) -> bool:
	if WaltzClock.game_t - blind_at < BLIND_GAP: return false
	if tf != null and tf.player != null and tf.player.resists("눈부심"): blind_at = WaltzClock.game_t; return false   # (룬 갑주, 1.102.0)
	blind_at = WaltzClock.game_t; blind = secs; blind0 = secs; return true

## its paint for what is on it now: a hit's flash (1.25 times as bright for FLASH_T), wet from the water gun (ToyBreak.wet),
## sticky with soda (ToyBreak.goo), scorched (ToyBreak.burning): one shared material for each such state (KeepsakeArt.skin)
static func _skin(e: Enemies.Foe, dt: float) -> void:
	var k := e.k
	if float(k.flash) > 0.0: k.flash = maxf(0.0, float(k.flash) - dt)
	var fl := float(k.flash) > 0.0; var wet := float(k.get("wet", 0.0)) > 0.0
	var goo := str(k.get("goo", "")) if float(k.get("goo_t", 0.0)) > 0.0 else ""
	var ch := int(floor(clampf(float(k.get("char", 0.0)), 0.0, 1.0) * 3.0 + 0.001))
	var key := "%d%d%s%d" % [1 if fl else 0, 1 if wet else 0, goo, ch]
	if key == str(k.lskin): return
	k.lskin = key; KeepsakeArt.dress(e, fl, wet, goo, ch)

# ---------------- where they stand at the start (6.12) ----------------
const PLACE := [
	# --- south: you land here. Tumblers first, alone, where failing costs little (the skill's "introduce, test, twist")
	["tumbler", Vector3(-6, 0, 51)], ["tumbler", Vector3(22, 0, 50)], ["tumbler", Vector3(30, 0, 44)], ["tumbler", Vector3(-24, 0, 56)],
	["jackbox", Vector3(-40, 0, 62)], ["jackbox", Vector3(20, 0, 64)],
	["bubblefrog", Vector3(-30, 0, 64)], ["bubblefrog", Vector3(-18, 0, 66)],
	["ballerina", Vector3(34.5, 19.2, 67.5)],        # on the piano's top, at its back (clear of the airship going over its front)
	# --- west: windows, armchair, the vent
	["tumbler", Vector3(-58, 0, 6)],
	["jackbox", Vector3(-46, 0, -20)],
	["bubblefrog", Vector3(-62, 0, 26)], ["bubblefrog", Vector3(-68, 15.0, 12)], ["bubblefrog", Vector3(-68, 15.0, 24)],   # on the window seat
	["bubblefrog", Vector3(-46, 0, 30)],
	["ballerina", Vector3(-56, 12.8, 56.6)],         # on the gramophone's cabinet, beside the turning record (clear of it)
	["marionette", "rod_b", 0.3], ["marionette", "rod_b", 0.8],
	["origami_flock", "garland", "9fd3f0"], ["origami_flock", "garland", "f6b3c8"],   # 12 alive among the garland's paper cranes
	# --- middle: the rug, the coffee table, the sofa
	["spintop", "stadium", 6],                       # six in the bowl
	["spintop", Vector3(-10, 0.25, -2)], ["spintop", Vector3(8, 0.25, -30)], ["spintop", Vector3(-20, 0.25, -6)], ["spintop", Vector3(16, 0.25, -4)],
	["spintop", Vector3(-12, 7, -18)], ["spintop", Vector3(0, 7, -16)],     # on the coffee table
	["tumbler", Vector3(-4, 0.25, 8)], ["tumbler", Vector3(20, 0.25, -24)], ["tumbler", Vector3(-26, 0.25, -14)],
	["bubblefrog", Vector3(-20, 7, 18)], ["bubblefrog", Vector3(10, 7, 32)], ["bubblefrog", Vector3(-17, 7, 31)],   # (the last beside the blanket's folds)
	["ballerina", Vector3(-6, 7, -15)],              # on the coffee table, among the tea set
	["nutcracker_squad", "rug_mid"],
	["marionette", "chandelier", 0.0], ["marionette", "chandelier", 0.5],
	# --- north: the TV, the console, the basket
	["spintop", Vector3(-12, 8, -66)], ["spintop", Vector3(12, 8, -66)],     # on the console's top
	["jackbox", Vector3(-54, 7, -56)], ["jackbox", Vector3(-50, 0, -46)], ["jackbox", Vector3(-58, 0, -46)],   # in and by the toy basket
	["bubblefrog", Vector3(-48, 7, -58)], ["bubblefrog", Vector3(-59.5, 7, -52.5)],                               # on the basket's rim
	["ballerina", Vector3(0, 8, -65)],               # on the console, under the TV
	["nutcracker_squad", "console_floor"],
	["origami_flock", "tv", "e7c35a"],
	["marionette", "beam_w", 0.2], ["marionette", "beam_w", 0.7],
	# --- east: the clock, the shelves, the fireplace
	["tumbler", Vector3(44, 0, -30)], ["tumbler", Vector3(46, 0, 20)],
	["jackbox", Vector3(48, 0, -12)], ["jackbox", Vector3(50, 0, 30)],
	["bubblefrog", Vector3(40, 0, -4)],
	["ballerina", Vector3(64.95, 16.8, -40)],        # on shelf N's third board, on its walkway (books behind her)
	["nutcracker_squad", "mantel"],                  # a firing line at x 61.4 on the mantel (19.2), scale 0.85 (2.9 m)
	["origami_flock", "shelf_n", "f4f1e8"],
	["marionette", "beam_e", 0.3], ["marionette", "beam_e", 0.8],
	["matryoshka", Vector3(54, 0, -46)],
]
const COUNTS := {"tumbler": 10, "jackbox": 8, "spintop": 14, "origami": 24, "nutcracker": 18, "marionette": 8, "ballerina": 5, "bubblefrog": 12, "matryoshka": 1}

## the hundred, as PLACE has them (put: game.gd's, which spawns and numbers them). The draws for what is left open (a top's
## place in the bowl, a crane's in its flock, which way each faces) come from rng, seeded here: the same room every time
static func populate(t: ToyFoes, put: Callable, _SR: World.Rng) -> void:
	tf = t; clear()
	for row: Array in PLACE:
		var kind: String = row[0]
		match kind:
			"origami_flock": KsOrigami.flock(t, put, str(row[1]), str(row[2]))
			"nutcracker_squad": KsNutcracker.squad(t, put, str(row[1]))
			"marionette": KsMarionette.hang(t, put, str(row[1]), float(row[2]))
			"spintop":
				if row[1] is String:
					for i in int(row[2]):
						var a := TAU * (i + rng.randf_range(-0.08, 0.08)) / float(row[2]); var r := rng.randf_range(2.9, 3.4)   # (no two nearer than GAP)
						var p := ToyLiving.STADIUM + Vector3(cos(a) * r, 0.0, sin(a) * r)
						put.call("spintop", spot(p, 0.8), {"yaw": rng.randf_range(0.0, TAU), "home": ToyLiving.STADIUM})
				else: put.call("spintop", spot(row[1], 0.8), {"yaw": rng.randf_range(0.0, TAU)})
			_:
				var p: Vector3 = row[1]
				put.call(kind, spot(p, float(ToyFoes.TOYS[kind].r)), {"yaw": _facing(kind, p)})

## a place for put: on the top of whatever is under it there (the rug, a table, a sill)
static func spot(p: Vector3, r: float) -> Dictionary:
	var gy := Phys.ground_at(p.x, p.y + 1.0, p.z, minf(r, 1.0))
	return {"x": p.x, "z": p.z, "y": maxf(gy, p.y) if absf(gy - p.y) < 1.5 else p.y}
## which way one faces at the start: toward the room's middle (where you will come from), a little off
static func _facing(kind: String, p: Vector3) -> float:
	if kind == "matryoshka": return atan2(-6.0 - p.x, 0.0 - p.z)   # (asleep in her corner, facing the room)
	return atan2(-p.x, 10.0 - p.z) + rng.randf_range(-0.6, 0.6)
