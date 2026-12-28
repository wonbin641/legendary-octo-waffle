class_name Crew
extends RefCounted
## The fight in 협동 (made as a stage begins, gone with its result; 1.112.0). Every copy of the game plays all of it; this is what
## keeps them alike. Enemies, Game, Proj, World and Main ask it wherever `crew != null` stands in them; alone there is none and
## nothing is asked, nothing drawn from the random numbers.
##
## Who does what:
##   whom   whom each of them goes for: the host says (_choose), a few times a second: whoever of us is nearest, sooner who hurt it
##          last, and it does not change its mind for a step
##   keeper the copy of whoever it goes for. There its mind runs as it does alone, so that what is seen to strike you is what
##          strikes you; it says where it is (_places). On the other copies the mind runs as well, for a Friend's stand in place of
##          the player (turn, back), and the body is drawn over to where the keeper has it (pull); far off, only that (puppet)
##   hits   done at once where they are dealt, and told; there the same blow is dealt again (Enemies.damage -> hit, _hit), and
##          the health put to what it cost. So nothing need be known here of helmets, strings, shells or guards. Whoever is dead
##          on one copy is dead on all
##   fate   what harms them by itself (a vest's blast, a mine, lava: Enemies.fate): on the host's copy alone, told as any hit
##   ids    nid: in the order they were put there, the same everywhere; the twins of the crowd after them (crowd); one who comes
##          later has his from the copy that brought him (born: the host's, or the keeper's of the one who called him)
##   you    each copy decides what strikes its own player; the others see it (Friend). Fallen, ten seconds for a coin while the
##          fight goes on, then you look on from behind a friend. Everybody fallen for good: lost
##   won    when the host's copy says so (over)

enum { WHOM = 32, HIT, KILL, ALARM, BORN, ROLL, CRATE, THROW, BOOM, FALL, RISE, QUIT, CHEST, PUSH, ASK, SAID, ROSTER, OWN, CRY, TOWER }

const PLAYED := [1, 6, 5, 2, 21, 22, 23, 3, 7, 8, 4, 14, 15, 9, 17, 19, 20, 10, 11, 13, 16, 25, 30]
const WHOM_T := 0.25             # s between two looks at whom each goes for
const PLACE_T := 1.0 / 12.0      # ...between two words on where they are
const ROLL_T := 2.0              # ...between two counts of who is left
const FAR := 40.0                # farther than this from you, and not yours to keep: moved as told and nothing more
const PER := 12                  # bytes a foe in a packet of places
const PACK := 90                 # as many in one packet
const STILL := 1.0               # one who has not moved: said again so often

var m = null; var en: Enemies; var game: Game; var you: Player; var fx: Fx
var me := 0; var host := false; var n := 1; var more := 1.0; var seed_ := 1
var pals := {}                   # seat -> Friend
var by := {}                     # nid -> Foe
var live := false; var clock := 0.0; var beat := 0
var fell := false; var gone := false; var why := ""   # you: fallen and counting; fallen for good
var watch := -1                  # ...whom you look on at
var lay := Vector3.ZERO          # ...where you fell: there you are again when it is over
var turned := false; var eye := Vector3.ZERO; var now: Enemies.Foe = null; var struck := false
var applying := false; var lives := false; var there := 0.0; var hitting := 0; var who := -1   # a word of theirs being done here (a blow a toy lived through there, and what it lost by it there); a blow of yours; whose deed it is
var used := {}                   # seat -> [name, coins] of everybody who was in it
var towers := {}                 # seat -> HeroTower: a friend's giant turret as it stands here (1.114.0)
var own: CrewPart = null         # what this stage has of its own to agree about (none: most have not)
var ratio := 1.0                 # how many times as many ordinary ones there are, in truth
var part := {}                   # kind -> what each of it pays of what it pays alone: so much that all of them together pay what one would have had for them (the kinds do not all grow alike)
var acc := 0.0                   # pay not yet paid out
var ended := false
var stats := {"hits": 0, "told": 0, "pulls": 0, "snaps": 0, "fixed": 0, "vanished": 0}
var _whom_t := 0.0; var _place_t := 0.0; var _roll_t := 0.0; var _state_t := 0.0; var _all_t := 0.0
var _woke := PackedInt32Array(); var _born: Array = []; var _count := 0
var _in := {}                    # who has got to the start (host)
var _wait_t := 0.0; var _throw_n := 0

static func plays(st: int) -> bool: return PLAYED.has(st)

func setup(m_, d: Dictionary) -> void:
	m = m_; en = m.enemies; game = m.game; you = m.player; fx = m.fx; me = Coop.me; host = Coop.host; seed_ = int(d.seed)
	var S: Array = d.seats; n = S.size(); more = float(Coop.MORE[clampi(n, 1, Coop.MOST)])
	for s: int in S:
		used[s] = [Coop.who(s), 0]
		if s == me: continue
		var f := Friend.new(); f.seat = s; f.name = Coop.who(s); f.kind = str(Coop.seats[s].hero) if Coop.seats[s] != null else "man"; f.stand.crew = self; pals[s] = f
	en.crew = self

## over, one way or another: nothing of it is left in the game
func end() -> void:
	back(); live = false; ended = true
	for f: Friend in pals.values(): f.clear()
	pals.clear(); by.clear()
	if own != null: own.end(); own = null
	for t: HeroTower in towers.values():
		if is_instance_valid(t): t.leave(); t.queue_free()
	towers.clear()
	if en != null and en.crew == self: en.crew = null
	if you != null: you.out = false
	now = null; m = null

func toy() -> bool: return Store.is_toy(game.stage)
func name_of(s: int) -> String: return str(used[s][0]) if used.has(s) else ""
func say(t: String) -> void: game.say_feed(t)
func tells() -> bool: return live and not applying and hitting == 0
func post(l: Array, to := 255) -> void: Coop.post(l, to); stats.told += 1

## a weapon's name as a number, and back; what you ride, by its number
const GUNS := ["", "pistol", "shotgun", "rifle", "smg", "sniper", "gl", "lmg", "rocket", "laser", "flame", "hmg", "hmg2", "gpmg"]
func gun_no(id: String) -> int: return maxi(0, GUNS.find(id))
func gun_name(i: int) -> String: return GUNS[i] if i > 0 and i < GUNS.size() else "pistol"
const AT_POST := 61000           # (past everybody's id: 2-N's fixed gun you are at)
const AT_GUN := 61100            # (...and 최종장1's Vulcan)
func mount_no() -> int:
	if you.seat != null: return AT_GUN + int(you.seat.gun.i)
	if you.post != null: return AT_POST + int(you.post.on.i)
	var a = _mount if turned else en.animals.m; return int(a.nid) if a != null else 0

# ---------------- the crowd ----------------
## as many more of them as there are more of us (the owner's 8): each a twin of one who stands there, a step or two away on the
## same floor. A boss is one, whatever we are. Called as the stage is peopled (Game.populate's end); drawn from its own numbers
func crowd() -> void:
	if own != null: own.end()      # (a stage peopled anew)
	by.clear(); part.clear(); _count = 0; own = CrewTower.new(self) if game.rm != null and game.rm.mode is ModeRaid else CrewPlain.new(self) if game.rm != null and game.rm.mode is ModePlain else CrewRealm.new(self) if game.rm != null and game.rm.mode is ModeLone else CrewHeap.new(self) if game.world.rampart != null else CrewGiant.new(self) if en.colossus != null else CrewBeasts.new(self) if game.world.style.get("ride", false) else CrewShip.new(self) if game.world.ship != null else CrewKitchen.new(self) if game.world.toy is ToyKitchen else CrewLiving.new(self) if game.world.toy is ToyLiving else CrewToys.new(self) if game.world.toy != null else CrewNight.new(self) if game.world.airbase != null and game.world.airbase.raid is NightRaid else CrewRaid.new(self) if game.world.airbase != null else null
	if own != null and own.crowds():
		ratio = own.ratio()
		for k in en.list.size(): _enroll(en.list[k], k + 1)
		return
	var R := World.Rng.new(seed_); var each: Array = en.list.filter(_grows); var had := each.size(); var due := roundi(en.list.size() * more) - en.list.size(); var i := 0; var tries := 0   # (a hundred with their boss: 150, 200, 250 with him)
	if had > 0:
		while due > 0 and tries < had * 12:
			var e: Enemies.Foe = each[i % had]; i += 1; tries += 1   # (each of them once, then each of them again)
			if more < 2.0 and tries <= had and R.next() > more - 1.0: continue
			var p := _room(e, R) if own == null else own.room(e, R)
			if not p.is_finite(): continue
			_twin(e, p, R); due -= 1; _count += 1
	ratio = float(had + _count) / had if had > 0 else 1.0; var all := {}
	for e: Enemies.Foe in each: part[e.type] = part.get(e.type, 0.0) + 1.0; all[e.type] = all.get(e.type, 0) + 1
	for e in en.list: if e.twin: all[e.type] += 1
	for k: String in part: part[k] /= all[k]
	if game.goal > 0: game.goal += _count
	for k in en.list.size(): _enroll(en.list[k], k + 1)
func _grows(e: Enemies.Foe) -> bool: return not e.boss and not bool(e.T.get("mid", false)) and e.big == null and e.duel == null and not e.extra
func _enroll(e: Enemies.Foe, id: int) -> void: e.nid = id; e.whom = 0; e.heard = -1.0; by[id] = e
## a free place near e: INF, none
func _room(e: Enemies.Foe, R: World.Rng) -> Vector3:
	for k in 14:
		var a := R.next() * TAU; var r := 1.1 + 0.16 * k + R.next() * 0.8; var x := e.pos.x + cos(a) * r; var z := e.pos.z + sin(a) * r
		if absf(x) > Phys.HALF - 2.0 or absf(z) > Phys.HALF - 2.0: continue
		var y := e.pos.y if e.fly else Phys.ground_at(x, e.pos.y + 0.5, z, 0.3)
		if absf(y - e.pos.y) > 0.4 or Phys.collide_at(x, y + 0.05, z, maxf(0.35, e.R), minf(e.H, 1.8)) != null: continue
		if not Phys.line_of_sight(e.pos + Vector3(0, 0.9, 0), Vector3(x, y + 0.9, z)): continue
		var near := false
		for o in en.list:
			if absf(o.pos.x - x) < 0.8 and absf(o.pos.z - z) < 0.8 and absf(o.pos.y - y) < 1.5: near = true; break
		if not near: return Vector3(x, y, z)
	return Vector3.INF
func _twin(e: Enemies.Foe, p: Vector3, R: World.Rng) -> void:
	var o: Dictionary = e.opts.duplicate(); o.y = p.y; o.yaw = R.next() * TAU
	var t := en.spawn(e.type, p.x, p.z, o); t.twin = true; t.sid = e.sid
	for k: String in ["wild", "fury", "bs", "bt", "extra"]: t.set(k, e.get(k))
	if own != null: own.twinned(e, t)

## the health of one just made (the owner's 8; Enemies.spawn)
func tough(e: Enemies.Foe) -> void: e.hp = roundf(e.hp * more); e.max_hp = e.hp

# ---------------- the start, together ----------------
## the four of us side by side where one starts alone: the host in the middle, the others at his sides, on the same floor and
## with nothing between
const SIDES := [[0.0, 0.0], [1.3, 0.2], [-1.3, 0.2], [0.0, 1.5]]
func beside() -> void:
	if me == 0 or you.seat != null: return
	var o := you.pos; var B := Basis(Vector3.UP, you.yaw); var at: Vector3 = B * Vector3(SIDES[me][0], 0.0, SIDES[me][1]); var a0 := atan2(at.x, at.z)
	for k in 24:
		var a := a0 + (1 if k % 2 == 1 else -1) * ceili(k * 0.5) * 0.45; var r := at.length() + 0.5 * floorf(k / 8.0); var x := o.x + sin(a) * r; var z := o.z + cos(a) * r
		var y := Phys.ground_at(x, o.y + 0.5, z, 0.3)
		if absf(y - o.y) > 0.45 or Phys.collide_at(x, y + 0.05, z, 0.45, 1.8) != null or not Phys.line_of_sight(o + Vector3(0, 1.0, 0), Vector3(x, y + 1.0, z)): continue
		you.pos = Vector3(x, y, z); return
## everybody's stage is up and its opening seen (Main._go_play): the fight begins once the last of us is there
func here() -> void:
	for f: Friend in pals.values(): f.make(self)
	if host: loaded(0, _print())
	else: Coop.post([Coop.LOADED, _print()], 0)
## the walls and the people as one number: the same on every copy, or not
func _print() -> int:
	var a: Array = []
	for e in en.list: a.push_back([e.type, e.kit, e.pos.snappedf(0.05), e.boss])
	return hash(a)
var _mine := 0
func loaded(s: int, p: int) -> void:
	if s == 0: _mine = p
	_in[s] = p; _see_in()
func _see_in() -> void:
	if live or not host or not _in.has(0): return
	for s: int in pals:
		if pals[s].here and not _in.has(s) and _wait_t < 45.0: return
	for s: int in _in:
		if s != 0 and int(_in[s]) != _mine: Coop.post([ROSTER, en.list.map(func(e: Enemies.Foe) -> Array: return [e.nid, e.type, e.pos, e.yaw])], s)   # (put there otherwise than here: as they are here)
	Coop.post([Coop.GO]); go()
func go() -> void:
	if live: return
	live = true; m.co.go()
## who are still on their way, for the line that says so
func waits() -> String:
	var l: Array = pals.values().filter(func(f: Friend) -> bool: return f.here and not (f.heard and f.flags & Friend.SET)).map(func(f: Friend) -> String: return f.name)
	return "곧 시작합니다" if l.is_empty() else "%s 기다리는 중" % Races.josa(", ".join(l), "을를")

# ---------------- whom each goes for ----------------
func _choose(dt: float) -> void:
	_whom_t -= dt
	if _whom_t > 0.0: return
	_whom_t = WHOM_T; var up: Array = []
	if not fell and not gone and not you.out: up.push_back([me, you.pos, en.unseen()])
	for f: Friend in pals.values():
		if f.up(): up.push_back([f.seat, f.pos, f.flags & Friend.UNSEEN != 0])
	if up.is_empty(): return
	var out := PackedInt32Array()
	for e in en.list:
		if e.nid == 0 or e.mob != null or e.ridden: continue
		if own != null and own.whom(e) >= 0:
			if e.whom != own.whom(e): _goes(e, own.whom(e)); out.push_back(e.nid); out.push_back(e.whom)
			continue
		var best := -1; var bd := INF; var keeps := false
		for u: Array in up:
			var d: float = (u[1] as Vector3).distance_to(e.pos) + (60.0 if u[2] else 0.0)
			if e.hurt_by == u[0] and clock - e.hurt_at < 4.0: d *= 0.6
			if u[0] == e.whom: d = d * 0.8 - 1.0; keeps = true
			if d < bd: bd = d; best = u[0]
		if best == e.whom or (keeps and (WindWalk._blow(e) or (e.big != null and e.big.rig.act != "") or (own != null and own.busy(e)))): continue   # (in the middle of a blow he carries on with it)
		_goes(e, best); out.push_back(e.nid); out.push_back(best)
	if not out.is_empty(): post([WHOM, out])
## it goes for the one at that seat from now on; for you: what was last heard of it from another is of no use any more (left standing, it went back there for a moment when it turned away again: the smallest doll, 9 m)
func _goes(e: Enemies.Foe, s: int) -> void:
	e.whom = s
	if s == me: e.heard = -1.0
	elif pals.has(s) and hid(s): e.gone_at = pals[s].known; e.gone_t = 0.5
	if own != null: own.turned_to(e)
func keeps(e: Enemies.Foe) -> bool: return e.whom == me or not live
## moved as the host's copy tells it, whomever it goes for (its stage's own part: CrewHeap, CrewGiant)
static func _led(e: Enemies.Foe) -> bool: return e.mob != null or e.big != null or (e.herd != null and e.herd.st != Colossus.HUNT)
## the player at a seat: you, or who stands in for a friend; and whether any of us is so near to a place
func one(s: int) -> Player:
	var f: Friend = pals.get(s); return f.stand if f != null and f.heard and f.here else you
## whether the one at a seat cannot be seen (바람걸음); and where one of theirs takes the one it goes for to be, then the next place it tries. For the minds the host's
## copy has for all of us (2-2's giant and the dead about him, 1.116.1: till then they knew where a friend really was); one who goes for one of us alone is that one's own copy's to think for, and WindWalk has it there
func hid(s: int) -> bool: var f: Friend = pals.get(s); return f.flags & Friend.UNSEEN != 0 if f != null else en.unseen()
func sought(e: Enemies.Foe) -> Vector3:
	var p := one(e.whom)
	if p == you: return en.sought(e)
	return p.pos if not hid(e.whom) else e.gone_at if WindWalk._after(e) else e.pos + Vector3(0.0, 0.0, WindWalk.FAR)
func tries(e: Enemies.Foe, dt: float) -> void:
	var f: Friend = pals.get(e.whom)
	if f == null: en.wind.tries(e, dt); return
	e.gone_t -= dt
	if e.gone_t <= 0.0: e.gone_t = randf_range(WindWalk.STAY.x, WindWalk.STAY.y); e.gone_at = en.wind.guess(f.known, f.since) if en.wind != null else f.known
func close_to(p: Vector3, r: float, high: float) -> bool:
	var l: Array = [] if fell or gone or en.unseen() else [you.pos]
	for f: Friend in pals.values():
		if f.up() and f.flags & Friend.UNSEEN == 0: l.push_back(f.pos)
	return l.any(func(q: Vector3) -> bool: return Vector2(q.x - p.x, q.z - p.z).length() < r and absf(q.y - p.y) < high)

## its turn: for as long as it lasts the player is the friend it goes for (his stand). false: it is you
func turn(e: Enemies.Foe) -> bool:
	if e.whom == me: return false
	var f: Friend = pals.get(e.whom)
	if f == null or not f.heard or not f.here: return false
	_as(f, e)
	if own != null: own.minds(e)
	return true
var _mount = null   # what you ride, not there to be gone for while it is a friend they go for
var _was: Player = null   # ...and whom they took for you till then: you, or where they take you to be while you cannot be seen (바람걸음: WindWalk.mask, 1.116.1)
func _as(f: Friend, e: Enemies.Foe) -> void:
	if not turned: _mount = en.animals.m; _was = en.player
	now = e; struck = false; turned = true; eye = f.eye(); f.stand.max_hp = you.max_hp; f.stand.no_hp = you.no_hp; en.as_you(f.stand); en.animals.m = null; Phys.flow_off = true
	if own != null: own.swap(f.seat)
func back() -> void:
	if not turned: return
	turned = false; now = null; en.as_you(_was if en.unseen() else you); _was = null; en.animals.m = _mount; _mount = null; Phys.flow_off = false
	if own != null: own.swap(me)
## ...and for the minds several of them have together (a squad's, a flock's): the one most of them go for
func lead(them: Array) -> bool:
	var c := {}; var best := me; var most := 0
	for e in them:
		if e.alive: c[e.whom] = int(c.get(e.whom, 0)) + 1
	for s: int in c:
		if c[s] > most: most = c[s]; best = s
	var f: Friend = pals.get(best)
	if f == null or not f.heard or not f.here: return false
	_as(f, null); return true

## whether what comes from `from` at the friend takes in you too: a boss's only, you on its way to him or beside him within its sweep
func met(from: Vector3) -> bool:
	if now == null or now.toy or fell or gone or not (now.boss or now.big != null or now.giant or bool(now.T.get("mid", false))): return false
	var g: Vector3 = en.player.pos; var a := Vector2(g.x - from.x, g.z - from.z); var b := Vector2(you.pos.x - from.x, you.pos.z - from.z); var la := a.length(); var lb := b.length(); var ok := false
	var u := clampf(b.dot(a) / maxf(la * la, 0.01), 0.0, 1.0 + 0.6 / maxf(la, 0.6))
	if (b - a * u).length() < 0.8 and absf(you.pos.y - lerpf(minf(from.y, g.y + 1.2), g.y, minf(u, 1.0))) < 1.7: ok = true
	elif lb < minf(la, 6.0) + 0.5 and absf(you.pos.y - from.y) < 2.6 and (lb < 1.0 or b.dot(a) / maxf(la * lb, 0.01) > 0.7): ok = true
	struck = struck or ok; return ok
## a bite, a horn, a stun by the game's own rules (Game.bitten, Animals.toss ...): true, it goes for the friend and leaves you be. wide: one
## that takes in whoever is in its way (a charge, a leap): you too, if you are
func spares(e: Enemies.Foe, wide := false) -> bool:
	if not turned: return false
	if not wide or fell or gone or not _within(e): return true
	en.here(); return false
func _within(e: Enemies.Foe) -> bool:
	var d := Vector2(you.pos.x - e.pos.x, you.pos.z - e.pos.z); var l := d.length(); var r: float = maxf(e.R, float(e.foot.z1) if not e.foot.is_empty() else 0.0) + Player.R
	if l > r + 1.2 or you.pos.y > e.pos.y + e.H + 0.4 or you.pos.y + Player.HEIGHT < e.pos.y - 0.6: return false
	return l < r + 0.15 or (d.x * sin(e.yaw) + d.y * cos(e.yaw)) / l >= 0.6

## one that runs at a friend with you in its way: from here on it is you it has to do with
func runs_into(e: Enemies.Foe) -> bool:
	if not turned or fell or gone or not _within(e): return false
	en.here(); return true

## ...or one that strikes whatever it comes so near to (the queen's charge, 응애's saucer): you, if that is you
func meets(at: Vector3, r: float) -> bool:
	if not turned or fell or gone or Vector3(you.pos.x, clampf(at.y, you.pos.y + 0.3, you.pos.y + Player.HEIGHT - 0.2), you.pos.z).distance_to(at) > r: return false
	en.here(); return true

## how near the nearest of us is to it: who is awake goes by that (Enemies.update)
func nearest(p: Vector3) -> float:
	var d := INF
	for f: Friend in pals.values():
		if f.up(): d = minf(d, Vector2(f.pos.x - p.x, f.pos.z - p.z).length())
	return d

# ---------------- where they are ----------------
func _places(dt: float) -> void:
	_place_t -= dt; _all_t -= dt
	if _place_t > 0.0: return
	_place_t = PLACE_T; var b := PackedByteArray(); b.resize(PER * PACK); var i := 0
	for e in en.list:
		if e.whom != me or not e.awake or e.nid == 0 or e.downed or _led(e): continue
		var p := e.pos; var mark := Vector4(p.x, p.y, p.z, e.yaw); var w := word(own.at(e) if own != null else e.bs) | word(e.state) << 8
		if w != e.told_w: e.told_w = w; e.again = 2   # (what it is at now: said three times over, for one may be lost)
		elif e.again > 0: e.again -= 1
		elif mark.is_equal_approx(e.told) and clock - e.told_t < STILL: continue
		e.told = mark; e.told_t = clock; var k := i * PER; b.encode_u16(k, e.nid); Friend.put_at(b, k + 2, p); b.encode_u8(k + 8, roundi(fposmod(e.yaw, TAU) / TAU * 256.0) & 255)
		b.encode_u8(k + 9, (1 if e.alert else 0) | (2 if e.state == "engage" else 0) | (4 if e.fury else 0) | (8 if e.angry else 0)); b.encode_u8(k + 10, w & 255); b.encode_u8(k + 11, w >> 8); i += 1
		if i == PACK: Coop.toss(Coop.PLACES, b); i = 0
	if i > 0: b.resize(i * PER); Coop.toss(Coop.PLACES, b)
func places(from: int, b: PackedByteArray) -> void:
	if not live: return
	var i := 3
	while i + PER <= b.size():
		var e: Enemies.Foe = by.get(b.decode_u16(i))
		if e != null and e.alive and e.whom == from and not _led(e):
			var p := _clear(e, Friend.at(b, i + 2)); var dt := clock - e.heard
			if e.toy: p.y += 0.006   # (to the centimetre: never a hair inside what it stands on, whose edge it would be put out at, KitchenFoes.out_of)
			e.to_v = _way(e, p, ((p - e.to) / dt).limit_length(14.0)) if e.heard >= 0.0 and dt > 0.02 and dt < 0.6 else Vector3.ZERO
			e.to_g = Phys.ground_at(p.x, p.y + 0.06, p.z, e.R * 0.5) if e.to_v.y < -0.5 else -INF   # (coming down: no further than what is under it)
			e.to = p; e.to_yaw = b.decode_u8(i + 8) / 256.0 * TAU; e.heard = clock; e.to_f = b.decode_u8(i + 9); e.to_bs = _words[from].get(b.decode_u8(i + 10), "") if _words.has(from) else ""; e.to_st = _words[from].get(b.decode_u8(i + 11), "") if _words.has(from) else ""
			if e.to_f & 1 and not e.alert and not e.animal: applying = true; en.alarm(e); applying = false
			if own != null: own.placed(e)
		i += PER

## a place is told to the centimetre: one that stands against a wall there comes out a hair inside it, and its next step here would be
## pushed out of the wall's far end (Phys.move_xz). Out of it, then, by that hair
func _clear(e: Enemies.Foe, p: Vector3) -> Vector3:
	for k in 2:
		var b := Phys.collide_at(p.x, p.y + 0.03, p.z, e.R, maxf(e.H - 0.06, 0.1))
		if b == null: break
		var l := p.x + e.R - b.minx; var r := b.maxx - p.x + e.R; var n := p.z + e.R - b.minz; var f := b.maxz - p.z + e.R; var m := minf(minf(l, r), minf(n, f))
		if m > 0.06: break   # (it is in it there too, as some may be)
		if m == l: p.x -= m + 0.002
		elif m == r: p.x += m + 0.002
		elif m == n: p.z -= m + 0.002
		else: p.z += m + 0.002
	return p
## the way it goes from there, as far as nothing stands in it: along a wall it has come to, or no further
const AHEAD := 0.25
func _way(e: Enemies.Foe, p: Vector3, v: Vector3) -> Vector3:
	for t: Vector3 in [v, Vector3(v.x, v.y, 0.0), Vector3(0.0, v.y, v.z)]:
		if absf(t.x) + absf(t.z) < 0.2 or Phys.collide_at(p.x + t.x * AHEAD, p.y + maxf(0.0, t.y * AHEAD) + 0.05, p.z + t.z * AHEAD, e.R, maxf(e.H - 0.1, 0.1)) == null: return t
	return Vector3.ZERO

## a word (the name of what one of them is at) as a number, told once by letter before it is first used
var _word := {}; var _words := {}   # mine: word -> number; theirs: seat -> number -> word
func word(s: String) -> int:
	if s == "": return 0
	if not _word.has(s):
		if _word.size() >= 250: return 0
		_word[s] = _word.size() + 1; post([SAID, _word[s], s])
	return _word[s]

## another's to keep, and heard of
func others(e: Enemies.Foe) -> bool: return e.whom != me and e.heard >= 0.0 and live and clock - e.heard <= 1.6

## where its keeper has it is where it is put (Enemies._place), whatever its own mind here has made of its steps, the way it goes there
## kept up between two words of it: the way it then faces
func pull(e: Enemies.Foe, yaw: float) -> float:
	if not others(e): return yaw
	var age := clock - e.heard; var g := e.to + e.to_v * minf(age, AHEAD); var was := e.yaw; stats.pulls += 1; g.y = maxf(g.y, e.to_g)
	if clock - e.put_t > 0.6: e.put = e.pos
	elif age < AHEAD: e.put += e.to_v * minf(clock - e.put_t, AHEAD)
	e.put_t = clock; var d := g - e.put
	if d.length_squared() > 9.0: e.put = g; e.yaw = e.to_yaw; stats.snaps += 1
	else: e.put += d * _k1; e.yaw = lerp_angle(e.yaw, e.to_yaw, _k2)
	e.put.y = maxf(e.put.y, e.to_g); e.pos = e.put
	return yaw + e.yaw - was
var _k1 := 0.15; var _k2 := 0.12

## far off and another's to keep: moved as told, and no more. true: done with
func puppet(e: Enemies.Foe, dt: float) -> bool:
	if e.dist < FAR or e.boss or not (e.type == "zombie" or e.type == "thug") or not others(e): return false
	var was := e.pos; e.los = false; var yaw := pull(e, e.yaw); var g := e.g
	if g.position != e.pos: g.position = e.pos
	if absf(g.rotation.y - yaw) > 0.00001: g.rotation.y = yaw
	if not e.g.visible: return true
	en._animate(e, Vector2(e.pos.x - was.x, e.pos.z - was.z).length() / maxf(dt, 0.001), dt, e.to_f & 2 != 0)
	if e.hp < e.max_hp: e.bar.visible = true; e.bar.position = Vector3(e.pos.x, e.pos.y + e.H + 0.4 * e.scale, e.pos.z); e.bar.set_frac(e.hp / e.max_hp)
	return true

# ---------------- blows ----------------
const WEAK := 1; const QUIET := 2; const BLAST := 4; const SURE := 8; const FATE := 16; const FREE := 32   # (FREE: it pays nobody)
## a blow dealt on this copy (Enemies.damage): done here at once, and told. The world's own only where the host is
func hit(e: Enemies.Foe, dmg: float, at: Vector3, dir: Vector3, weak: bool, quiet: bool) -> bool:
	if applying or hitting > 0 or not live or e.nid == 0:   # (within another blow: it comes about there as it does here; what lived through that one there says nothing of this)
		var was := lives; lives = false; var by_it := en._damage(e, dmg, at, dir, weak, quiet); lives = was; return by_it
	if en.fate and not host: return false
	if not _born.is_empty() and _born.has(e): _births()   # (hit in the very frame it came to be: it is told of first)
	var had := e.hp; var lay := e.downed; var alive := e.alive; var part = -1; var free := e.no_pay; var life := own.life(e) if own != null else -1
	if e.hit_at == Engine.get_process_frames() and not e.hit_part.is_empty(): part = e.parts.find(e.hit_part) if e.big == null else [str(e.hit_part.get("kind", "")), int(e.hit_part.get("i", 0)), int(e.hit_part.get("skull", -1))]
	hitting += 1; var r := en._damage(e, dmg, at, dir, weak, quiet); hitting -= 1
	if not alive: return r
	if not en.fate: e.hurt_by = me; e.hurt_at = clock
	if own != null: own.struck(e)
	stats.hits += 1
	var l := [HIT, e.nid, snappedf(dmg, 0.01), at, dir, (WEAK if weak else 0) | (QUIET if quiet else 0) | (BLAST if en.blast else 0) | (SURE if en.sure else 0) | (FATE if en.fate else 0) | (FREE if free else 0), part, 0.0 if lay else had - maxf(0.0, e.hp) if e.alive and not e.downed else had, 2 if not e.alive else 1 if e.downed else 0, en.cause]
	if life >= 0: l.push_back(life)
	post(l)
	if not _end.is_empty() and hitting == 0: var i := _end; _end = {}; finish(i)
	return r
var _end := {}
func _hit(from: int, l: Array) -> void:
	var e: Enemies.Foe = by.get(int(l[1]))
	if e == null or not e.alive or (own != null and l.size() > 10 and int(l[10]) < own.life(e)): return   # (a life of its that is over here: CrewPart.life)
	var f := int(l[5]); var weak := f & WEAK != 0; var out := int(l[8]); var had := e.hp; var part = l[6]; var free := e.no_pay; var y := en.yours; var bl := en.blast; var su := en.sure; var ca := en.cause
	if f & FATE == 0: e.hurt_by = from; e.hurt_at = clock
	if e.downed and out == 0: en.stand_up(e); had = e.hp   # (there he was on his feet again by then)
	e.no_pay = free or f & FREE != 0; applying = true; who = from if f & FATE == 0 else -1; en.yours = false; en.blast = f & BLAST != 0; en.sure = f & SURE != 0; en.cause = str(l[9])
	if part is Array: e.hit_part = {"kind": part[0], "i": part[1], "skull": part[2]}; e.hit_at = Engine.get_process_frames()
	elif part >= 0 and part < e.parts.size(): e.hit_part = e.parts[part]; e.hit_at = Engine.get_process_frames()
	lives = e.toy and out == 0; there = float(l[7]); en._damage(e, float(l[2]), l[3], l[4], weak, f & QUIET != 0); lives = false   # (a toy that lived through it there does here, whichever way it is turned: Enemies._damage)
	if e.alive and e.big == null:
		if out == 2: _fell(e, weak, l[4]); stats.fixed += 1
		elif out == 1 and not e.downed: e.hp = 0.0; en._down(e, l[4]); stats.fixed += 1
		elif not e.downed:
			e.hp = minf(had - float(l[7]), e.max_hp)
			if own != null: own.settled(e)
			if e.boss_guard: e.hp = maxf(e.max_hp * Mite.SPLIT if str(e.k.get("form", "")) == "robot" else 1.0, e.hp)   # (응애: its two ends are its own doing, Mite.guard)
			elif e.hp <= 0.0:
				if e.type == "zombie" and not weak: en._down(e, l[4])
				else: _fell(e, weak, l[4])
	if e.alive: e.no_pay = free
	if e.alive and f & FATE == 0 and pals.has(from) and hid(from): pals[from].felt(e)
	applying = false; who = -1; en.yours = y; en.blast = bl; en.sure = su; en.cause = ca
func _fell(e: Enemies.Foe, weak: bool, dir) -> void:
	e.hp = 0.0
	if weak and e.zb != null: en._behead(e, dir if dir != null else Vector3.FORWARD)
	else: en.kill(e, weak, dir)
## one that died of something other than a blow (its own vest, the shot in it): Enemies.kill
func slain(e: Enemies.Foe, weak: bool, dir) -> void:
	if not _born.is_empty() and _born.has(e): _births(e)
	if tells() and e.nid > 0 and not e.k.get("poof", false): post([KILL, e.nid, weak, dir, e.self_det, e.vest_shot])   # (응애 goes in its puff on every copy by itself, once it is answered)
func _kill(from: int, l: Array) -> void:
	var e: Enemies.Foe = by.get(int(l[1]))
	if e == null or not e.alive: return
	applying = true; who = from; e.self_det = bool(l[4]); e.vest_shot = bool(l[5]); _fell(e, bool(l[2]), l[3]); applying = false; who = -1
## one has noticed us: so he has everywhere (Enemies.alarm)
func woke(e: Enemies.Foe) -> void:
	if tells() and e.nid > 0: _woke.push_back(e.nid)

# ---------------- one who comes later ----------------
## (e: just made on the copy whose it is to make him; told at the end of the step, as he then is)
func born(e: Enemies.Foe) -> void:
	if applying: return   # (one told of: _come gives it the number it came with)
	_count += 1; _enroll(e, 4096 * (me + 1) + _count); e.whom = me
	if live: _born.push_back(e)
const TOLD := ["boss", "minion", "extra", "from_bee", "no_pay", "alert", "angry", "fury", "wild", "bs", "bt", "hp", "max_hp", "twin", "state", "awake"]
func _births(even = null) -> void:
	for e: Enemies.Foe in _born:
		if not e.alive and e != even: continue
		var d := {}
		for k: String in TOLD: d[k] = e.get(k)
		post([BORN, e.nid, e.type, e.pos, e.yaw, e.opts, d, e.whom, own.about(e) if own != null else []])
	_born.clear()
func _come(l: Array) -> void:
	if by.has(int(l[1])): return
	applying = true; var o: Dictionary = l[5]; o.y = (l[3] as Vector3).y; o.yaw = float(l[4]); var e := en.spawn(str(l[2]), (l[3] as Vector3).x, (l[3] as Vector3).z, o)
	for k: String in l[6]: e.set(k, l[6][k])
	e.nid = int(l[1]); by[e.nid] = e; e.whom = int(l[7])
	if own != null: own.made(e, l[8])
	applying = false

# ---------------- who is left ----------------
func _roll(dt: float) -> void:
	_roll_t -= dt
	if _roll_t > 0.0 or (own != null and not own.rolls()): return
	_roll_t = ROLL_T; var ids := PackedInt32Array(); var hurt := PackedFloat32Array()
	for e in en.list:
		if e.nid > 0:
			ids.push_back(e.nid)
			if e.boss or bool(e.T.get("mid", false)): hurt.push_back(e.nid); hurt.push_back(e.hp)
	post([ROLL, ids, game.kills, game.calm, game.stats.time, hurt, own.tally() if own != null else 0])
var _gone_ := {}; var _here_ := {}
func _called(l: Array) -> void:
	var there := {}
	for id: int in l[1]: there[id] = true
	for id: int in by.keys():
		var e: Enemies.Foe = by[id]
		if e.alive == there.has(id): _gone_.erase(id); continue
		_gone_[id] = int(_gone_.get(id, 0)) + 1
		if _gone_[id] < 3: continue   # (a word still on its way)
		_gone_.erase(id); stats.vanished += 1
		if e.alive: applying = true; en.vanish(e); applying = false
		else: post([KILL, id, false, null, false, false], 0)
	var more_ := int(l[6]) if l.size() > 6 and own != null else 0
	if game.kills != int(l[2]) or game.calm != int(l[3]) or (l.size() > 6 and own != null and own.tally() != more_):
		if clock - _own_t > 0.8: _off += 1   # (else it is one of ours, whose word may not have got there when he counted. 1.115.0: two such in a row, and the count went back by them for some seconds)
		if _off >= 2:
			game.kills = int(l[2]); game.calm = int(l[3]); _off = 0
			if l.size() > 6 and own != null: own.counted(more_)
	else: _off = 0
	if absf(game.stats.time - float(l[4])) > 0.5: game.stats.time = float(l[4])
	var h: PackedFloat32Array = l[5]
	for i in range(0, h.size(), 2):
		var e: Enemies.Foe = by.get(int(h[i]))
		if e != null and e.alive and e.big == null and absf(e.hp - h[i + 1]) > e.max_hp * 0.02 and clock - e.hurt_at > 1.0: e.hp = h[i + 1]
var _off := 0
## how many are down here, as last looked at, and when this copy of itself last added to them
var _sum := 0; var _own_t := -9.0
func _downs() -> int: return game.kills * 1024 + game.calm + (own.tally() * 1048576 if own != null else 0)
func _tally() -> void:
	var s := _downs()
	if s != _sum: _sum = s; _own_t = clock

# ---------------- things thrown, broken, opened ----------------
## a rocket, a grenade, a flask of yours on its way: seen by the others (Proj)
func threw(p: Dictionary, vel: Vector3) -> void:
	if not live: return
	_throw_n += 1; p.no = me * 100000 + _throw_n; post([THROW, p.kind, p.no, p.pos, vel])
## ...and gone off: seen by the others; a rocket's harms them too (the owner's 7)
func went_off(p: Dictionary) -> void:
	if live and p.has("no"): post([BOOM, p.kind, p.no, p.pos, float(p.get("radius", 4.0)), float(p.get("splash_dmg", 0.0)) if p.kind == "rocket" else 0.0])
func crate(c: Dictionary) -> void:
	if tells(): post([CRATE, Vector3(c.x, c.y, c.z)])
func _crate(p: Vector3) -> void:
	for c: Dictionary in game.world.crates:
		if not c.dead and Vector3(c.x, c.y, c.z).distance_to(p) < 0.3: applying = true; game.world.damage_crate(c, 1e6, Vector3(c.x, c.y + 0.6, c.z)); applying = false; return

## something only the host's copy does, asked for by another's
func ask(what: String) -> void: post([ASK, what, ""], 0)
## the boss's chest: whoever opens it, it is the host's (Game.open_chest). false: not yours to look into yet
func opens(prize: String) -> bool:
	if applying or host: return true
	post([ASK, "chest", prize], 0); return false
func _open(prize: String) -> void:
	for c: Dictionary in game.loot.chests: c.open = true; c.t = 0.0
	game.open_chest(prize)
## what was in it (host -> all): the gun, or none
func chest(id: String) -> void:
	if host and live: post([CHEST, id])

# ---------------- pay (the owner's 11) ----------------
## of what one of them pays alone, what it pays here: the host is paid, and all of it comes to what it would have come to
func pay(v: int, e = null) -> int:
	if not host: return 0
	if e != null and not _grows(e): return v
	var s := own.pays(e) if own != null and e != null else -1.0; acc += v * (s if s >= 0.0 else 1.0 / more if e != null and e.minion else float(part.get(e.type, 1.0 / ratio)) if e != null else 1.0 / ratio); var q := int((acc + 0.001) / 100.0) * 100; acc -= q; return q
func rest() -> int: var q := roundi(acc) if host else 0; acc = 0.0; return q

# ---------------- fallen ----------------
func fall(reason: String) -> void:
	if en.animals.m != null: en.animals.ride_off(true)
	fell = true; why = reason; you.out = true; you.hp = 0.0; lay = you.pos; post([FALL, reason])
func rise() -> void:
	fell = false; you.out = false; post([RISE])
	if own != null: own.risen(me)
## nothing is left to be hurt by: up again where you fell, for the end of it
func stand() -> void:
	m.co.to_end(); fell = false; gone = false; m.player.hp = m.player.max_hp
	if own != null: own.risen(me)
func quit() -> void:
	fell = false; gone = true; you.out = true; post([QUIT]); watch = -1; look_on(1)
	if own != null: own.out()
## whom you look on at: the next of those on their feet
func look_on(step := 1) -> void:
	var s: Array = pals.keys().filter(func(x: int) -> bool: return pals[x].up()); s.sort()
	if s.is_empty(): watch = -1; return
	var i := s.find(watch); watch = s[posmod(i + step, s.size())]
func watched() -> Friend:
	var f: Friend = pals.get(watch)
	if f == null or not f.up(): look_on(1); f = pals.get(watch)
	return f
func cont_left() -> float: return m.cont_t if fell else own.wait() if own != null else 0.0
## one of us used a coin (the host's copy)
func coin(s: int) -> void:
	if used.has(s): used[s][1] += 1
	if s != me: game.conts += 1
func coins() -> Array:
	var a: Array = []; var k := used.keys(); k.sort()
	for s: int in k: a.push_back([used[s][0], used[s][1]])
	return a

## one of us is gone from the room for good
func lost(s: int) -> void:
	var f: Friend = pals.get(s)
	if f == null: return
	f.here = false; f.clear(); _in.erase(s)
	if own != null: own.gone(s)
	if towers.has(s): towers[s].told(["end", false])
	if host and live: post([WHOM, PackedInt32Array(), s])
	_see_in()

# ---------------- over ----------------
## a battle of stage 6 lost, by the host's own count of it (Game.lose_match)
func beaten() -> void:
	m.co.to_end()
	if host and not ended: ended = true; post([Coop.OVER, "lost", {"coins": coins()}]); Coop._flush()
## won: the host's copy says when (Game.finish asks); what his result sheet says goes with it, for theirs
var _won := false
func may_finish(_why: String) -> bool: return host or _won
func won(why: String) -> void:
	var s: Dictionary = game.stats
	m.co.to_end()
	if own is CrewRealm: own.won()   # (whoever had no warrior left stands again for the end of it)
	if host: finish({"why": why, "time": s.time, "earned": s.earned, "kills": s.kills, "rank": s.get("rank", -1), "record": s.get("record", false), "used": game.conts, "rec": s.get("rec", "")})
func finish(info: Dictionary) -> void:
	if hitting > 0: _end = info; return   # (the blow that has won it is told first: hit)
	if host and not ended: ended = true; info.coins = coins(); post([Coop.OVER, "clear", info]); Coop._flush()
func over(kind: String, info) -> void:
	if ended: return
	ended = true; back()
	if info is Dictionary and info.has("coins"):
		for i in (info.coins as Array).size():
			if i < used.size(): used[used.keys()[i]] = info.coins[i]
	match kind:
		"clear":
			if own != null: own.won()
			_won = true; m.co.won(info)
		"halt": m.co.home("방장이 스테이지를 그만두었습니다")
		_: m.co.lost(info)
## the host gives the stage up for all of us
func halt() -> void:
	if ended: return
	ended = true; back(); post([Coop.OVER, "halt", {}]); Coop._flush(); m.co.home()
func _nobody() -> void:
	if not gone or ended: return
	for f: Friend in pals.values():
		if f.here and not f.out(): return
	ended = true; var info := {"coins": coins()}; post([Coop.OVER, "lost", info]); Coop._flush(); m.co.lost(info)

# ---------------- what stage 6 left us (the giant turret, stages 1 to 5) ----------------
func _tower(s: int) -> HeroTower:
	if not towers.has(s):
		var t := HeroTower.new(); t.name = "HeroTower%d" % s; t.of = s; t.game = game; t.en = en; t.you = you; t.fx = fx; t.stand.of = t; en.add_child(t); towers[s] = t
	return towers[s]
## you inside a friend's wall of steam, and what comes at you from outside it
func walled(from: Vector3) -> bool: return towers.values().any(func(t: HeroTower) -> bool: return t.hides(from))

# ---------------- letters ----------------
func heard(from: int, b: PackedByteArray) -> void:
	var f: Friend = pals.get(from)
	if f != null and f.here and not CoopCamp.at_home(b): f.take(b, 3, self)   # (one still in the 내무반: not where he will be)
func letter(from: int, l: Array) -> void:
	if ended or m == null: return
	_tally(); _heard(from, l); _sum = _downs()
func _heard(from: int, l: Array) -> void:
	match int(l[0]):
		WHOM:
			var a: PackedInt32Array = l[1]
			for i in range(0, a.size(), 2):
				var e: Enemies.Foe = by.get(a[i])
				if e != null: _goes(e, a[i + 1])
			if l.size() > 2: lost(int(l[2]))
		HIT: _hit(from, l)
		KILL: _kill(from, l)
		ALARM:
			applying = true
			for id: int in l[1]:
				var e: Enemies.Foe = by.get(id)
				if e != null and e.alive and not e.alert: en.alarm(e)
			applying = false
		BORN: _come(l)
		ROLL: _called(l)
		SAID:
			if not _words.has(from): _words[from] = {}
			_words[from][int(l[1])] = str(l[2])
		ROSTER:
			for r: Array in l[1]:
				var e: Enemies.Foe = by.get(int(r[0]))
				if e != null and e.type == str(r[1]): e.pos = r[2]; e.yaw = r[3]; e.g.position = e.pos; e.g.rotation.y = e.yaw
		CRATE: _crate(l[1])
		THROW: game.proj.ghost(str(l[1]), int(l[2]), l[3], l[4])
		BOOM: game.proj.gone_off(str(l[1]), int(l[2]), l[3], float(l[4]), float(l[5]))
		FALL:
			if pals.has(from): Snd.play("hurt", 0.5, pals[from].pos); say("%s 쓰러졌습니다 · 10초 안에 코인을 쓰면 일어납니다" % Races.josa(name_of(from), "이가"))
		RISE:
			if own != null: own.risen(from)
			if pals.has(from): Snd.play("coin_revive", 0.5, pals[from].pos); fx.revive_burst(pals[from].pos, 0.6); say("%s 코인으로 일어났습니다" % Races.josa(name_of(from), "이가"))
		QUIT:
			if pals.has(from): pals[from].flags |= Friend.OUT; say("%s 이번 스테이지에서 빠졌습니다" % Races.josa(name_of(from), "이가"))
		CHEST: applying = true; game.chest_told(str(l[1])); applying = false
		ASK:
			if host and str(l[1]) == "chest" and game.loot.pending() != null: _open(str(l[2]))
			elif host and own != null: own.asked(from, str(l[1]))
		OWN:
			if own != null: own.word(from, str(l[1]), l.slice(2))
		PUSH: applying = true; en.coin_push(l[1], float(l[2]), float(l[3]), float(l[4])); applying = false
		CRY:
			if en.cry != null and pals.has(from): en.cry.hear(pals[from].pos, name_of(from))
		TOWER:
			if pals.has(from) and HeroTower.joins(game): _tower(from).told(l.slice(1))

# ---------------- each frame (Main._process, whatever its state in the fight) ----------------
func step(dt: float) -> void:
	clock += dt; beat = (beat + 1) & 0x7fffffff; _k1 = 1.0 - exp(-10.0 * dt); _k2 = 1.0 - exp(-8.0 * dt)
	for f: Friend in pals.values(): f.follow(dt); f.draw(dt, self)
	_state_t -= dt
	if _state_t <= 0.0: _state_t = 1.0 / Friend.HZ; Coop.toss(Coop.STATE, Friend.pack(self))
	if not live:
		_wait_t += dt
		if host and _in.has(0): _see_in()
		return
	if ended: return
	_tally()
	if host: _choose(dt); _roll(dt); _nobody()
	_places(dt)
	for t: HeroTower in towers.values(): t.update(dt)
	if own != null: own.step(dt)
	if not _woke.is_empty(): post([ALARM, _woke]); _woke = PackedInt32Array()
	if not _born.is_empty(): _births()
