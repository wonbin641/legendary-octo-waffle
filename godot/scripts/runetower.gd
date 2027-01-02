class_name RuneTower
## Where the dwarves' giant turret (TurretArt) can stand, and its body there (1.102.0, C-ㄷ-4). The dwarf's ultimate in
## stage 6 (RealmKit) and the 주인공's own turret (HeroTower) are set down by the same rules:
## - three people tall where there is room for it; under a low roof or in a narrow place a smaller one (SIZES), never none;
## - ahead of whoever sets it, on ground as level as its base needs, with nothing in the way of its base or its launchers,
##   and with a way left to walk past it (a corridor is not shut by it);
## - nobody walks through it (its box). Shots and sight go through the box (a grate): what a shot meets is its pillar
##   (TurretArt.R across, H tall), which whoever flies the shot asks about, so its own side's never stop at it.
## And whom both of them shoot at, and how their missiles get there (Eye, way, bend; 1.121.0, C-ㄷ-15); the dwarves' in stage
## 6 the other side's landmarks too (wall, 1.121.0, C-ㄷ-16).

const SIZES := [1.0, 0.85, 0.7, 0.55, 0.42]       # how big, of TurretArt.H: the first there is room for
const AHEAD := 0.7                                # from whoever sets it to its side, metres
const TURNS := [0.0, 0.35, -0.35, 0.7, -0.7, 1.1, -1.1]   # off the way they look (radians), when there is no room straight ahead
const FURTHER := [0.0, 0.8, 1.8]                  # ...and farther off
const LANE := 0.42                                # half the width of the way left beside it
const LEVEL := 0.32; const STEP := 0.9            # how uneven its ground may be; how far over or under whoever sets it

## where a turret set by someone at `from` (r across his middle) looking along `dir` goes: {at (its foot), k (its size, of
## TurretArt.H), yaw (the way it faces), solid (whether its box can be set there)}. bad: a place it may not stand over (lava)
static func spot(from: Vector3, r: float, dir: Vector3, bad := Callable()) -> Dictionary:
	var f := Vector3(dir.x, 0, dir.z); f = f.normalized() if f.length() > 0.01 else Vector3.FORWARD
	var yaw := atan2(f.x, f.z); var eye := from + Vector3(0, 1.3, 0)
	for lane: bool in [true, false]:   # (no way left past it at any size: then without one)
		for k: float in SIZES:
			for more: float in FURTHER:
				for turn: float in TURNS:
					var d := f.rotated(Vector3.UP, turn); var far := (TurretArt.HALF * k + r + AHEAD) / maxf(absf(d.x), absf(d.z)) + more
					var at := from + d * far; at.y = ground(at, k, from.y, bad)
					if is_nan(at.y) or not roomy(at, k) or not Phys.line_of_sight(eye, at + Vector3(0, 1.3, 0)) or (lane and not _lane(at, k, d)): continue
					return {"at": at, "k": k, "yaw": yaw, "solid": true}
	var near := from + f * 1.4; near.y = Phys.ground_at(near.x, from.y + 0.6, near.z, 0.3)   # (nowhere at all: small, right before them, and in nobody's way)
	return {"at": near, "k": float(SIZES[SIZES.size() - 1]), "yaw": yaw, "solid": false}

## the ground a turret of that size would stand on there, seen from someone's own ground y0; NAN: not level, not there, or bad
static func ground(at: Vector3, k: float, y0: float, bad := Callable()) -> float:
	var lo := INF; var hi := -INF; var h := TurretArt.HALF * k * 0.94
	for q: Vector2 in [Vector2.ZERO, Vector2(1, 1), Vector2(1, -1), Vector2(-1, 1), Vector2(-1, -1)]:
		var x := at.x + q.x * h; var z := at.z + q.y * h
		if absf(x) > Phys.HALF - 0.1 or absf(z) > Phys.HALF - 0.1: return NAN
		var g := Phys.ground_at(x, y0 + STEP - 0.1, z, 0.12); lo = minf(lo, g); hi = maxf(hi, g)
		if absf(g - y0) > STEP or hi - lo > LEVEL or (bad.is_valid() and bool(bad.call(Vector3(x, g, z)))): return NAN
	return hi

## nothing in the way of its base, nor of its launchers as they turn
static func roomy(at: Vector3, k: float) -> bool:
	return Phys.collide_at(at.x, at.y + LEVEL, at.z, TurretArt.HALF * k, 2.0 * k - LEVEL) == null and Phys.collide_at(at.x, at.y + 2.0 * k, at.z, 1.62 * k, 3.3 * k) == null

## whether someone can walk by on one side of it at least (d: the way it was set from whoever set it)
static func _lane(at: Vector3, k: float, d: Vector3) -> bool:
	var s := Vector3(-d.z, 0, d.x); var out := (TurretArt.HALF * k + LANE + 0.05) / maxf(absf(s.x), absf(s.z))
	for sg: float in [1.0, -1.0]:
		var p := at + s * sg * out; var g := Phys.ground_at(p.x, at.y + 0.6, p.z, 0.3)
		if absf(g - at.y) < 0.7 and Phys.collide_at(p.x, g + 0.1, p.z, LANE, 1.8) == null: return true
	return false

## its body in the world, for whoever walks; ref: whose it is (proj.gd's rounds ask it: {"struck": ...})
static func stand(at: Vector3, k: float, ref = null) -> Phys.Box:
	var h := TurretArt.HALF * k; var b := Phys.add_collider(at.x - h, at.y - 0.2, at.z - h, at.x + h, at.y + TurretArt.H * k, at.z + h, "metal", ref)
	b.grate = true; Phys.nav_patch_boxes([b]); return b
## whether a box in the way is a giant turret's (the maps leave it out: it stands for 12 s)
static func is_it(b: Phys.Box) -> bool: return b.ref is Dictionary and (b.ref as Dictionary).has("tower")
static func gone(b: Phys.Box) -> void:
	if b != null: Phys.remove_collider(b); Phys.nav_patch_boxes([b])

## someone at p (r, h: their body) out from under it as it goes up: to its nearest side where there is room for them
static func out_of(p: Vector3, r: float, h: float, b: Phys.Box) -> Vector3:
	if b == null or p.x + r <= b.minx or p.x - r >= b.maxx or p.z + r <= b.minz or p.z - r >= b.maxz or p.y >= b.maxy or p.y + h <= b.miny: return p
	var ways := [[p.x + r - b.minx, Vector3(b.minx - r - 0.02, p.y, p.z)], [b.maxx - p.x + r, Vector3(b.maxx + r + 0.02, p.y, p.z)], [p.z + r - b.minz, Vector3(p.x, p.y, b.minz - r - 0.02)], [b.maxz - p.z + r, Vector3(p.x, p.y, b.maxz + r + 0.02)]]
	ways.sort_custom(func(u, v): return float(u[0]) < float(v[0]))
	for w: Array in ways:
		var at: Vector3 = w[1]; var y := maxf(p.y, Phys.ground_at(at.x, p.y + 0.6, at.z, r * 0.8))
		if y - p.y < 1.2 and Phys.collide_at(at.x, y + 0.03, at.z, r, h) == null: return Vector3(at.x, y, at.z)
	return ways[0][1]

## the way to walk (want, one long) round a turret's box in the way within `far` metres, m clear of it: straight on when it
## is not, else for the corner of it that is the shortest way about
static func about(p: Vector3, want: Vector2, b: Phys.Box, m: float, far := 3.2) -> Vector2:
	var x0 := b.minx - m; var x1 := b.maxx + m; var z0 := b.minz - m; var z1 := b.maxz + m; var o := Vector2(p.x, p.z)
	if p.y > b.maxy - 0.1 or not _crosses(o, o + want * far, x0, z0, x1, z1): return want
	var goal := o + want * (far + 6.0); var best := want; var bd := INF; var e := 0.12
	for c: Vector2 in [Vector2(x0 - e, z0 - e), Vector2(x1 + e, z0 - e), Vector2(x1 + e, z1 + e), Vector2(x0 - e, z1 + e)]:
		var to := c - o; var l := to.length()
		if l < 0.3 or _crosses(o, c, x0 + 0.02, z0 + 0.02, x1 - 0.02, z1 - 0.02): continue
		var d := l + c.distance_to(goal)
		if d < bd: bd = d; best = to / l
	return best

## whether the line from a to b crosses the rectangle
static func _crosses(a: Vector2, b: Vector2, x0: float, z0: float, x1: float, z1: float) -> bool:
	var t0 := 0.0; var t1 := 1.0; var d := b - a
	for i in 2:
		var lo := x0 if i == 0 else z0; var hi := x1 if i == 0 else z1
		if absf(d[i]) < 1e-6:
			if a[i] < lo or a[i] > hi: return false
			continue
		var u := (lo - a[i]) / d[i]; var v := (hi - a[i]) / d[i]
		t0 = maxf(t0, minf(u, v)); t1 = minf(t1, maxf(u, v))
		if t0 > t1: return false
	return true

# ---------------- whom its missiles reach, and how ----------------
## Who stands higher than the turret is mostly hidden from its eye by the edge of the very floor he stands on: of the elves on
## 6-1's decks and hills within its 26 m it saw one in twelve, and shot at none of the others (the owner's, C-ㄷ-15: "드워프
## 포탑이 포탑보다 높은위치의 적은 안때리는데 때리게하고"). Since 1.121.0 its missiles climb to him: up over what hides him and down
## onto him, along a curve that is looked along before one is sent. Whoever stands on its own level or lower is shot at
## straight, as ever, and a wall between hides him.
const SPEED := 60.0       # how fast they fly
const LIFE := 1.6         # and how long at most: the farthest and highest of the ways below
const UP := 1.0           # feet this much higher than the turret's own: he stands up there
const LEGS := 7           # a curve is looked along in so many straight pieces
## where a curve is drawn toward (its middle point): how far along to him, how high over the higher of the two. The lowest that
## is free is flown; these five do all but one in a hundred of those whom any does (2,300 places measured, on the eight maps
## where somebody stands up high)
const OVER := [Vector2(0.5, 3.0), Vector2(0.1, 8.0), Vector2(1.0, 15.0), Vector2(0.1, 22.0), Vector2(0.5, 22.0)]

## how a missile gets from the turret's eye to someone whose middle is at `to`: {} not at all, {"over": null} straight, or
## {"over": the point its curve is drawn toward} for one who stands up there (high). own: the landmark it is sent at (wall): its
## own boxes are what is to be met, not what hides it
static func way(eye: Vector3, to: Vector3, high: bool, own = null) -> Dictionary:
	if _clear(eye, to, 0.05, own): return {"over": null}
	if high:
		var top := maxf(eye.y, to.y)
		for q: Vector2 in OVER:
			var over := Vector3(lerpf(eye.x, to.x, q.x), top + q.y, lerpf(eye.z, to.z, q.x))
			if _open(eye, over, to, own): return {"over": over}
	return {}
static func _clear(a: Vector3, b: Vector3, less: float, own) -> bool:
	var v := b - a; var l := v.length()
	return l < 0.01 or not Phys.raycast_static(a, v / l, l - less) or (own != null and Phys.rh_box != null and is_same(Phys.rh_box.ref, own))
## where a turret whose eye is at `from` aims at a landmark (RealmKit's thing: pos, r, h): its side toward the turret, as high as
## the eye is, but no higher than a third of the way up it
static func wall(th: Dictionary, from: Vector3) -> Vector3:
	var c: Vector3 = th.pos; var to := Vector2(from.x - c.x, from.z - c.z); var d := to.normalized() * minf(float(th.r), to.length())
	return Vector3(c.x + d.x, clampf(from.y, c.y + 1.2, c.y + maxf(1.2, float(th.h) / 3.0)), c.z + d.y)
static func _on(from: Vector3, over: Vector3, to: Vector3, u: float) -> Vector3: return from * ((1.0 - u) * (1.0 - u)) + over * (2.0 * u * (1.0 - u)) + to * (u * u)
static func _open(from: Vector3, over: Vector3, to: Vector3, own = null) -> bool:
	var p := from
	for i in range(1, LEGS + 1):
		var q := _on(from, over, to, float(i) / LEGS)
		if not _clear(p, q, 0.05 if i == LEGS else 0.0, own if i == LEGS else null): return false
		p = q
	return true
## which way a missile that is at p flies its next l metres of such a curve. s: its own {from, over, u (how much of the curve is
## behind it)}, over null once it has come to its end; to: where he is by now
static func bend(s: Dictionary, p: Vector3, to: Vector3, l: float) -> Vector3:
	var u := float(s.u); var slope := ((s.over as Vector3) - (s.from as Vector3)) * (1.0 - u) + (to - (s.over as Vector3)) * u
	u = minf(1.0, u + l / maxf(0.5, slope.length() * 2.0)); var d := _on(s.from, s.over, to, u) - p; s.u = u
	if u >= 1.0: s.over = null
	return d.normalized() if d.length() > 0.001 else Vector3.DOWN

## Its eye: whom it shoots at. Time and again it goes through those it may shoot at, the nearest first, a few of them each
## frame (a look costs a ray, and for one up there as many as thirty-six), to the first it has a way to; till then it stays on whom it has
class Eye:
	const LOOK := 0.12    # how often it begins again (s)
	const EACH := 2       # how many it looks at in a frame
	var near = null       # whom it has in its sights (Enemies.Foe, Realm.Fighter; a landmark: RealmKit's thing, a Dictionary)
	var over = null       # how its missiles go to him: the point their curve is drawn toward (null: straight)
	var _who: Array = []; var _i := 0; var _t := 0.0

	## where: its eye; foot: how high it stands; ask: () -> [[how near he counts, he], ...], those it may shoot at; mid: (he) -> his middle
	func look(dt: float, where: Vector3, foot: float, ask: Callable, mid: Callable) -> void:
		_t -= dt
		if _i >= _who.size():
			if _t > 0.0: return
			_t = LOOK; _i = 0; _who = ask.call(); _who.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
		for n in EACH:
			if _i >= _who.size(): break
			var e = _who[_i][1]; _i += 1; var w := RuneTower.way(where, mid.call(e), float(e.pos.y) > foot + UP, e if e is Dictionary else null) if up(e) else {}
			if not w.is_empty(): near = e; over = w.over; _who = []; _i = 0; return
		if _i >= _who.size(): lose()
	func lose() -> void: near = null; over = null; _who = []; _i = 0
	## whether what it shoots at still stands
	static func up(e) -> bool: return float(e.hp) > 0.0 if e is Dictionary else bool(e.alive)
	## where the launchers point: along the way its next missile goes
	func at(mid: Vector3) -> Vector3: return over if over != null else mid
	## what one of its missiles knows of its way as it leaves
	func leaves(from: Vector3) -> Dictionary: return {} if over == null else {"from": from, "over": over, "u": 0.0}

## A turret of your side as your enemies meet it (Enemies.tower: the gunmen's, the beasts', the robots' and toys' of stages 1
## to 5, the elves' and demons' of 6-1 and 6-B on your own): where it stands, what of theirs strikes it, and which of them go
## for it rather than for you
class Body:
	const LURE := 0.4          # how often one with it in sight goes for it, when it is not much farther off than you
	var pos := Vector3.ZERO; var k := 1.0; var up := true
	var box: Phys.Box = null   # what walkers meet of it (none where there was no room for one)
	var strike := Callable()   # what a blow on it does: (how much, where on it, from where)

	func top() -> float: return TurretArt.H * k
	func mid() -> Vector3: return pos + Vector3(0, top() * 0.5, 0)
	## where someone at `from` aims at it: the middle of its base or of what turns on it, whichever is nearer his own height
	func aim_at(from: Vector3) -> Vector3: return pos + Vector3(0, clampf(from.y - pos.y, 1.1 * k, 3.6 * k), 0)
	## how far along a way (one long) from o its pillar is, no farther than far; -1: not in the way
	func ray(o: Vector3, d: Vector3, far: float, r := 0.0) -> float: return RealmKit.ray_cyl(o, d, far, pos, TurretArt.R * k + r, top())
	func takes(p: Vector3, r := 0.0) -> bool:
		return p.y >= pos.y - 0.1 and p.y <= pos.y + top() and Vector2(p.x - pos.x, p.z - pos.z).length() <= TurretArt.R * k + r
	## from a place to its side, on the flat (0: inside it)
	func gap(p: Vector3) -> float: return maxf(0.0, Vector2(p.x - pos.x, p.z - pos.z).length() - TurretArt.R * k)
	func hurt(dmg: float, at: Vector3, from: Vector3) -> void:
		if up and dmg > 0.0 and strike.is_valid(): strike.call(dmg, at, from)
	## a burst at c: all of dmg on it at its side, none r away (full: all of it out to there; keep: at least so much of it)
	func blast(c: Vector3, r: float, dmg: float, full := 0.0, keep := 0.0) -> void:
		if not up: return
		var p := pos + Vector3(0, clampf(c.y - pos.y, 0.0, top()), 0); var side := Vector2(c.x - pos.x, c.z - pos.z)
		var d := Vector2(maxf(0.0, side.length() - TurretArt.R * k), c.y - p.y).length()
		if d >= r: return
		var at := p + Vector3(side.x, 0, side.y).normalized() * TurretArt.R * k
		hurt(dmg * maxf(keep, 1.0 - clampf((d - full) / maxf(0.01, r - full), 0.0, 1.0)), at, c)
	## whether someone at `from`, as far from you as `yours`, goes for it now: near enough, in his sight, and by chance
	func lures(from: Vector3, yours: float, roll := -1.0) -> bool:
		if not up or (roll if roll >= 0.0 else randf()) >= LURE: return false
		var a := aim_at(from); var d := from.distance_to(a)
		return d < yours + 8.0 and d < 45.0 and Phys.line_of_sight(from, a)
