class_name Throws
extends RefCounted
## Stage 5's three things to throw (1.61.0, the owner's): G the 콩알탄 (a snap), T the 탄산음료 캔 폭탄 (a soda can bomb), Z the
## 분필 가루 지우개 (a chalk board eraser), as ThrowArt draws them. You have so many of each (MAX), and one more comes every so
## often while you have fewer (EVERY). Each is thrown from your right hand (ThrowArt's swing: the can shaken first) and flies
## in an arc from where your hand lets it go toward what you aim at, a little upward, your own speed with it:
## - the snap goes off the moment it meets anything (no fuse): a flash and a crack, gold sparks, a puff of white smoke, bits
##   of its paper; it hurts what is near it (SNAP_R, SNAP_DMG)
## - the can's lever springs off as it leaves your hand and its wick burns; it sprays soda as it spins, bounces, rolls and
##   lies, and FUSE seconds after you let it go its lid flies off: a crown of brown soda and cream foam, sparks, a flash; it
##   hurts what is near it (SODA_R, SODA_DMG) and leaves a puddle of sticky syrup (PUDDLE_R, PUDDLE_T) that slows the enemies
##   in it (SLOW: Enemies and ToyMatch ask slow_at) and sticks to them (ToyBreak.goo)
## - the eraser trails chalk as it tumbles; where it first meets anything (an enemy it strikes takes ER_DMG) a cloud of chalk
##   dust blooms (CLOUD), which nobody sees through while it is thick: not the enemies (Enemies, ToyMatch and the modes ask
##   smoked), not you (it is drawn, and inside it the glass goes white: veil)
## Your own things never hurt you. Not at bedtime (the freeze mode: G throws its own soda cans there)

const SNAP := ThrowArt.SNAP; const SODA := ThrowArt.SODA; const CHALK := ThrowArt.CHALK
const KINDS := [SNAP, SODA, CHALK]
const MAX := {SNAP: 4, SODA: 2, CHALK: 2}          # how many you can have
const EVERY := {SNAP: 6.0, SODA: 15.0, CHALK: 20.0}   # one more this often (seconds) while you have fewer
const KEY := {SNAP: "G", SODA: "T", CHALK: "Z"}
const NAME := {SNAP: "콩알탄", SODA: "캔폭탄", CHALK: "지우개"}
const SPEED := {SNAP: 21.0, SODA: 15.0, CHALK: 17.0}  # how fast it leaves your hand (m/s), toward what you aim at...
const LIFT := {SNAP: 3.0, SODA: 4.0, CHALK: 3.5}      # ...and upward
const REACH := 30.0   # what you aim at: the first thing under the crosshair, no further than this
const G := 9.8
const AFTER := 0.22   # once thrown, your toy comes back up into your hands in this long
const SIZE := {SNAP: 2.0, SODA: 2.6, CHALK: 2.2}   # drawn so many times its own size where it lies (to be seen in the room)...
const FAR := {SNAP: 4.5, SODA: 3.4, CHALK: 3.2}    # ...and on its way, bigger the further it is from your eye, up to this (as Darts)
const FAR_AT := 8.0                                # (metres past your hand where it is that big)
const STEP := 0.15                                 # its way is followed in steps no longer than this (metres)
# the snap
const SNAP_R := 3.0; const SNAP_DMG := 95.0
# the can
const FUSE := 2.5      # its lid flies off this long after it leaves your hand
const SODA_R := 4.5; const SODA_DMG := 150.0
const PUDDLE_R := 4.0; const PUDDLE_T := 8.0
const SLOW := 0.45     # an enemy in the syrup walks this fast (of its own pace)
# the eraser
const ER_DMG := 20.0
const CLOUD := Vector3(5.5, 3.0, 5.5)   # the chalk cloud: half its width, height and depth, its middle CLOUD_UP over the floor
const CLOUD_UP := 1.2
const GROW := 0.8; const HOLD := 12.0; const FADE := 3.0   # it blooms, hangs, thins away (seconds)
const SEE := 0.8       # nobody sees through this much of it (of its size) while it is thick
const PUFFS := 45; const PUFFS_PHONE := 28
# lying about
const LIE_T := {SODA: 10.0, CHALK: 20.0, "body": 10.0, "lid": 8.0, "lever": 8.0}
const LIE_MAX := 12
# each thing's own: how far its outside is from its middle (for what it meets: m, at its own size), how much of its speed
# into what it meets it keeps (a bounce), how high its middle lies over the floor (on its side, the can)
const RAD := {SNAP: 0.008, SODA: 0.04, CHALK: 0.03, "body": 0.04, "lid": 0.012, "lever": 0.01}
const BOUNCE := {SODA: 0.35, CHALK: 0.25, "body": 0.35, "lid": 0.35, "lever": 0.3}
const REST_H := {SODA: ThrowArt.CAN_R, CHALK: ThrowArt.FELT_H + 0.0003, "body": ThrowArt.CAN_R, "lid": 0.0012, "lever": ThrowArt.LEVER_W * 0.5}
const LEVER_C := Vector3(0.0345, 0.013, 0.0)   # the lever's middle in the can's frame (it flies about that)

var root: Node3D          # what the things in the room hang from (Fx's node: Guns sets it)
var eye := Vector3.INF    # where you see them from (Guns sets it each frame)
var cam: Camera3D
var player: Player
var enemies: Enemies
var proj: Proj
var fx: Fx
var tm = null             # stage 5's team modes (their robots and fortresses take a blast too)
var hitmark: Callable = Callable()
var on := false           # this stage has them (stage 5, not at bedtime: Game sets it)
var x_scale := 1.0        # the toys' squeeze on a narrow screen (main's hip_scale: where your hand is)
var phone := false        # (fewer puffs to a cloud)
var left := {}            # how many of each you have
var refill := {}          # ...and how long since the last one came
var kind := ""            # the one in your hand, being thrown ("": none)
var t := 0.0              # ...how far into its throw (seconds)
var back := 0.0           # your toy coming back up after a throw (seconds left)
var _gone := false        # (it has left your hand)
var items: Array = []     # the things in the room: {kind, n (its node), p, v, b (its turn), w (its spin), s (its size), state ("fly", "roll", "lie"), age, fuse, hit, t, tap}
var puddles: Array = []   # {c (its middle, on the floor), t, mi, mat, fl}
var clouds: Array = []    # {c (its middle), gy (the floor under it), t, puffs, mi}
var veil_now := 0.0       # how white the glass is (your eye inside a cloud)
var clock := 0.0
var rng := RandomNumberGenerator.new()   # (its own: nothing is drawn from the game's random numbers)
static var live: Throws = null   # the one in play (what smoked and slow_at ask)

func _init() -> void:
	rng.seed = 6161
	for k in KINDS: left[k] = MAX[k]; refill[k] = 0.0

# ---------------- in your hand ----------------
## whether you could throw one now (you have one, your hand is free)
func ready_to(k: String) -> bool: return on and kind == "" and back <= 0.0 and int(left.get(k, 0)) > 0

## your hand busy with a throw (and your toy coming back up after it): your toy is not fired, jabbed or aimed with
func busy() -> bool: return kind != "" or back > 0.0

## start throwing one (Guns.throw_start, which knows whether your hands are free)
func start(k: String) -> void:
	kind = k; t = 0.0; _gone = false; left[k] = int(left[k]) - 1; live = self
	if k == SODA: Snd.mine("toy_can_shake")

## how far into its throw (of the whole throw: ThrowArt.T)
func u() -> float: return t / float(ThrowArt.T[kind]) if kind != "" else 1.0

func update(dt: float) -> void:
	clock += dt; var qt := dt * (player.haste if player != null else 1.0)   # (전쟁의 포효, 1.107.0: your arm is quicker, what it throws is not)
	for k in KINDS:   # one more comes every so often while you have fewer
		if int(left[k]) >= int(MAX[k]): refill[k] = 0.0; continue
		refill[k] = float(refill[k]) + dt
		if float(refill[k]) >= float(EVERY[k]): refill[k] = 0.0; left[k] = int(left[k]) + 1
	if kind != "":
		var T: float = ThrowArt.T[kind]; var was := t / T; t += qt; var now := t / T
		if was < float(ThrowArt.SWING[kind]) and now >= float(ThrowArt.SWING[kind]): Snd.mine("toy_throw")
		if not _gone and now >= float(ThrowArt.REL[kind]): _gone = true; _release(kind)
		if now >= 1.0: kind = ""; back = AFTER
	elif back > 0.0: back = maxf(0.0, back - qt)
	if root == null: return
	_items(dt); _drops_update(dt); _puddles(dt); _clouds(dt)
	veil_now = veil(eye) if eye.is_finite() else 0.0

## it leaves your hand where ThrowArt's swing has it, along the way to what you aim at
func _release(k: String) -> void:
	if cam == null or root == null: return
	var rx := ThrowArt.release_xf(k); rx.origin.x *= x_scale
	var xf := cam.global_transform * rx; var e := cam.global_position; var f := -cam.global_basis.z
	var reach := REACH
	if Phys.raycast_static(e, f, REACH): reach = Phys.rh_t
	if enemies != null:
		var h = enemies.raycast(e, f, reach)
		if h != null: reach = float(h.t)
	var to := (e + f * maxf(reach, 1.0) - xf.origin).normalized()
	var v := to * float(SPEED[k]) + Vector3.UP * float(LIFT[k])
	if player != null: v += Vector3(player.vel.x, 0.0, player.vel.z) * 0.5
	var side := to.cross(Vector3.UP); side = side.normalized() if side.length_squared() > 1e-6 else Vector3.RIGHT
	var w: Vector3
	match k:
		SNAP: w = Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-1, 1)).normalized() * rng.randf_range(12.0, 18.0)
		SODA: w = side * rng.randf_range(7.0, 10.0) + xf.basis.y * rng.randf_range(3.0, 5.0)   # end over end, and about its own length
		_: w = side * rng.randf_range(9.0, 13.0) + to * rng.randf_range(-2.0, 2.0)
	var a := _add(k, xf.origin, v, xf.basis.orthonormalized(), w)
	if k == SODA:
		a.fuse = FUSE; Snd.play("toy_can_lever", 1.0, xf.origin); Snd.play("toy_can_hiss", 0.9, xf.origin)
		# the lever springs off its side as your hand lets go of it
		var lb: Basis = a.b
		_add("lever", xf * (LEVER_C), v * 0.45 + lb.x * rng.randf_range(2.0, 3.0) + Vector3.UP * rng.randf_range(1.2, 2.2), lb,
			Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-1, 1)).normalized() * rng.randf_range(14.0, 22.0))

# ---------------- the things in the room ----------------
## a thing in the room: its node (ThrowArt's meshes in the room's material; a can its own, for its wick), on its way
func _add(k: String, p: Vector3, v: Vector3, b: Basis, w: Vector3) -> Dictionary:
	var n := Node3D.new(); root.add_child(n); var m := ThrowArt.mat(false)
	match k:
		SNAP: BottleArt._mi(n, "th_snap", ThrowArt.snap, m, "snap")
		SODA, "body":
			var cm := ThrowArt.can_mat(); n.set_meta("mat", cm)
			BottleArt._mi(n, "th_can_body", ThrowArt.can_body, cm, "body"); BottleArt._mi(n, "th_can_lid", ThrowArt.can_lid, cm, "lid")
		"lid": BottleArt._mi(n, "th_can_lid", ThrowArt.can_lid, ThrowArt.can_mat(), "lid").position = Vector3(0.0, -ThrowArt.LID_Y, 0.0)   # (its middle at the node's)
		"lever": BottleArt._mi(n, "th_can_lever", ThrowArt.lever, m, "lever").position = -LEVER_C
		_: BottleArt._mi(n, "th_eraser", ThrowArt.eraser, m, "eraser")
	var a := {"kind": k, "n": n, "p": p, "v": v, "b": b, "w": w, "s": 1.0, "state": "fly", "age": 0.0, "fuse": -1.0, "hit": false, "t": 0.0, "tap": 0.0}
	items.push_back(a); live = self
	var lying := items.filter(func(q: Dictionary) -> bool: return q.state == "lie")
	if lying.size() > LIE_MAX: _drop(lying[0])
	_place(a)
	return a

func _drop(a: Dictionary) -> void:
	if is_instance_valid(a.n): (a.n as Node3D).queue_free()
	items.erase(a)

## how big it is drawn on its way at p: its own size by your hand, bigger further off (up to FAR times, FAR_AT past your hand);
## lying (or rolling), never smaller than SIZE. (The can's body, lid and lever as the can)
func size_at(k: String, p: Vector3, lying := false) -> float:
	var kk := k if k in KINDS else SODA
	var far: float = FAR[kk]
	var s := far if not eye.is_finite() else clampf(1.0 + (eye.distance_to(p) - 0.5) * (far - 1.0) / FAR_AT, 1.0, far)
	return maxf(s, float(SIZE[kk])) if lying else s

func _place(a: Dictionary) -> void:
	(a.n as Node3D).transform = Transform3D((a.b as Basis).scaled(Vector3.ONE * float(a.s)), a.p)

func _items(dt: float) -> void:
	for i in range(items.size() - 1, -1, -1):
		if i >= items.size(): continue
		var a: Dictionary = items[i]; a.age = float(a.age) + dt
		match str(a.state):
			"fly": _fly(a, dt)
			"roll": _roll(a, dt)
			_:
				a.t = float(a.t) + dt; var life: float = LIE_T.get(str(a.kind), 8.0)
				if float(a.t) > life: _drop(a); continue
				var want: float = size_at(str(a.kind), a.p, true) * clampf((life - float(a.t)) / 0.4, 0.0, 1.0)   # (its size lying about; taken away, it shrinks into the floor)
				a.s = lerpf(float(a.s), want, 1.0 - exp(-dt * 6.0)); _ground(a)
		if not items.has(a): continue
		if str(a.kind) == SODA:
			_fizz(a, dt)
			a.fuse = float(a.fuse) - dt
			if float(a.fuse) <= 0.0: _burst(a)
		elif str(a.kind) == CHALK and str(a.state) == "fly" and not bool(a.hit) and fx != null:   # chalk off it as it tumbles
			for j in _count(45.0, dt): fx._bit(a.p, Color(0.96, 0.96, 0.93, 0.32), rng.randf_range(0.5, 0.9), -(a.v as Vector3) * 0.04 + _rv(0.25), 0.03, rng.randf_range(0.1, 0.2), -0.1, false, 2.0)
		if items.has(a): _place(a)

## so many a second, this frame (the fraction left over drawn at random)
func _count(rate: float, dt: float) -> int:
	var n := rate * dt; var k := int(n)
	return k + (1 if rng.randf() < n - k else 0)
func _rv(r: float) -> Vector3: return Vector3(rng.randf_range(-r, r), rng.randf_range(-r, r), rng.randf_range(-r, r))

## on its way: falling, turning; what it meets (a wall, the floor, a box, an enemy) it goes off on (the snap), clouds on
## (the eraser, the first time) or bounces off; down on a floor slowly enough, it rolls (the can) or lies
func _fly(a: Dictionary, dt: float) -> void:
	var k := str(a.kind); var v: Vector3 = a.v; v.y -= G * dt
	var w: Vector3 = a.w
	if w.length_squared() > 1e-8: a.b = (a.b as Basis).rotated(w.normalized(), w.length() * dt).orthonormalized()
	a.s = size_at(k, a.p) if k in KINDS else lerpf(float(a.s), size_at(k, a.p, true), 1.0 - exp(-dt * 5.0))
	var r: float = float(RAD[k]) * float(a.s)
	var step := v * dt; var len := step.length(); var n := maxi(1, ceili(len / STEP)); var p: Vector3 = a.p
	for j in n:
		var d := step / float(n); var l := d.length()
		if l < 1e-7: break
		var dir := d / l
		var hit := Phys.raycast_static(p, dir, l + r); var hn := Phys.rh_n; var ht := Phys.rh_t
		var foe = null
		if not hit and enemies != null and k in KINDS: foe = _foe_at(p + d, r)
		if not hit and foe == null: p += d; continue
		var at := (p + dir * maxf(0.0, ht - r)) if hit else p + d
		if foe != null:   # off an enemy's body: as off a post, outward from its middle
			hn = Vector3(at.x - foe.pos.x, 0.0, at.z - foe.pos.z); hn = hn.normalized() if hn.length_squared() > 1e-6 else -dir
		if k == SNAP: a.p = at; _pop(at, hn, foe); _drop(a); return
		if k == CHALK and not bool(a.hit): _chalk(a, at, hn, foe)
		var vn := v.dot(hn)
		if vn < 0.0:   # a bounce: most of its speed into what it met lost, some along it
			var tang := v - hn * vn; v = tang * 0.75 - hn * vn * float(BOUNCE.get(k, 0.3))
			a.w = (a.w as Vector3) * 0.6 + _rv(4.0)
			if -vn > 1.5 and float(a.tap) <= 0.0: _tap(k, at, -vn); a.tap = 0.08
		p = at + hn * 0.003
		if hn.y > 0.6 and absf(vn) < 2.2 and v.length() < 3.5: a.p = p; a.v = v; _settle(a); return
		break
	a.p = p; a.v = v; a.tap = maxf(0.0, float(a.tap) - dt)
	if p.y < -20.0: _drop(a)

func _tap(k: String, at: Vector3, speed: float) -> void:
	var g := clampf(speed / 6.0, 0.25, 1.0)
	match k:
		SODA, "body": Snd.play("toy_can_bounce", g, at)
		"lid", "lever": Snd.play("toy_can_bounce", g * 0.5, at)
		_: Snd.play("toy_eraser_hit", g * 0.6, at)

## down on a floor: the can (or what is left of it) on its side, rolling on the way it was going; the rest lying flat
func _settle(a: Dictionary) -> void:
	var k := str(a.kind); var v: Vector3 = a.v; var hv := Vector3(v.x, 0.0, v.z)
	var b: Basis = a.b
	if k == SODA or k == "body":   # on its side (its length level), turned about it as it was; it rolls across its length
		var ax := Vector3(b.y.x, 0.0, b.y.z)
		if ax.length_squared() < 1e-4: ax = hv.cross(Vector3.UP) if hv.length_squared() > 1e-4 else Vector3.RIGHT
		ax = ax.normalized(); var x := b.x - ax * b.x.dot(ax)
		x = x.normalized() if x.length_squared() > 1e-4 else Vector3.UP
		a.b = Basis(x, ax, x.cross(ax)).orthonormalized()
		a.v = hv - ax * hv.dot(ax); a.state = "roll"
	else:   # flat: the eraser felt down (now and then its wood), the lid and the lever as they fell
		var y := Vector3.UP
		if k == CHALK and rng.randf() < 0.25: y = Vector3.DOWN
		elif k == "lid": y = Vector3.UP if b.y.y >= 0.0 else Vector3.DOWN
		var fwd := Vector3(b.x.x, 0.0, b.x.z)
		if fwd.length_squared() < 1e-4: fwd = Vector3.RIGHT
		fwd = fwd.normalized()
		if k == "lever":   # (its flat side, z, down or up)
			var zz := Vector3.UP if b.z.y >= 0.0 else Vector3.DOWN; a.b = Basis(fwd, zz.cross(fwd), zz).orthonormalized()
		else: a.b = Basis(fwd, y, fwd.cross(y)).orthonormalized()
		a.v = Vector3.ZERO; a.state = "lie"; a.t = 0.0
	a.w = Vector3.ZERO
	_ground(a)

## its middle as high over the floor under it as it lies
func _ground(a: Dictionary) -> void:
	var p: Vector3 = a.p; var g := Phys.ground_at(p.x, p.y + 0.1, p.z, 0.02)
	if g < 0.05: g += ToyRoom.rug(p.x, p.z)
	var h: float = REST_H.get(str(a.kind), 0.01)
	p.y = g + h * float(a.s); a.p = p

## the can on its side: rolling the way it was going, slowing, off what it meets; off an edge it falls again
func _roll(a: Dictionary, dt: float) -> void:
	a.s = lerpf(float(a.s), size_at(str(a.kind), a.p, true), 1.0 - exp(-dt * 5.0))
	var v: Vector3 = a.v; v *= exp(-dt * 1.6); var b: Basis = a.b; var ax: Vector3 = b.y
	var sp := v.length(); var r: float = ThrowArt.CAN_R * float(a.s)
	if sp > 0.01:
		var dir := v / sp; var p: Vector3 = a.p
		if Phys.raycast_static(p, dir, sp * dt + r) and Phys.rh_n.y < 0.5:   # a wall: back off it
			var n := Phys.rh_n; v = v - n * 2.0 * v.dot(n); v *= 0.4; v = v - ax * v.dot(ax); sp = v.length()
			if sp > 1.0: _tap("body", p, sp)
		else:
			p += v * dt; a.p = p
			var g := Phys.ground_at(p.x, p.y + 0.1, p.z, 0.02)
			if p.y - r - g > 0.12: a.state = "fly"; a.v = v; a.w = Vector3.UP.cross(dir) * (sp / r); return   # (off an edge)
		var turn := Vector3.UP.cross(v / maxf(sp, 1e-6))   # (rolling: about its length, as far as it went over its round)
		if sp > 0.01 and turn.length_squared() > 1e-6: a.b = b.rotated(turn.normalized(), sp / r * dt).orthonormalized()
	a.v = v
	_ground(a)
	if v.length() < 0.05 and str(a.kind) == "body": a.state = "lie"; a.t = 0.0

## the enemy whose body is at p (as a rocket finds one: its height and girth; a flier round its middle), never one you ride
func _foe_at(p: Vector3, r: float):
	for e in enemies.list:
		if not e.alive or e.ridden: continue
		if e.big != null:
			if float(e.big.near(p)[0]) < r: return e
			continue
		if e.toy and GiantBoss.owns(e.type):   # ((다음 버전))
			if GiantBoss.gap(e, p) < r: return e
			continue
		if e.fly:
			if (e.pos as Vector3).distance_to(p) < e.R + r + 0.1: return e
			continue
		if p.y >= e.pos.y - 0.05 and p.y <= e.pos.y + e.H and Vector2(e.pos.x - p.x, e.pos.z - p.z).length() < e.R * 0.9 + r: return e
	return null

## a blast of yours: the enemies near it (by how near; not through a wall), boxes, the rush's robots and fortresses
func _hurt(c: Vector3, radius: float, dmg: float) -> void:
	if enemies != null: enemies.yours = true; enemies.splash(c, radius, dmg); enemies.yours = false
	if proj != null: proj._crates_near(c, radius)
	if tm != null and tm.mode.blast(c, radius, dmg, dmg, "you") and hitmark.is_valid(): hitmark.call(false, false)
	if player != null: player.shake = maxf(player.shake, clampf(radius * 0.08 - c.distance_to(player.pos) * 0.03, 0.0, 0.45))

## a light that flashes up and dies away (Fx's)
func _light(at: Vector3, col: Color, energy: float, reach: float, life: float) -> void:
	if fx == null: return
	var l := OmniLight3D.new(); l.light_color = col; l.light_energy = energy; l.omni_range = reach; l.position = at; l.shadow_enabled = false; fx.add_child(l)
	fx._lights.push_back([l, life, energy, life])

# ---------------- the snap ----------------
## it goes off where it meets something (n: the way out of it): a flash, gold sparks, white smoke, its paper in bits
func _pop(c: Vector3, n: Vector3, foe) -> void:
	var o := c + n * 0.08
	Snd.play("toy_snap", 1.0, o)
	if fx != null:   # (as big as what it hurts: seen across the room)
		fx.glow(o, Vector3.ZERO, 0.07, 0.8, 2.6, Color(1.0, 0.97, 0.88, 1.0))   # the flash, white...
		fx.glow(o, Vector3.ZERO, 0.16, 0.6, 1.6, Color(1.0, 0.72, 0.32, 0.9))   # ...going gold
		for i in 44:   # gold sparks, flung off fast
			var d := (n * 0.6 + Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.3, 1.0), rng.randf_range(-1, 1))).normalized()
			fx.glow(o, d * rng.randf_range(3.0, 11.0), rng.randf_range(0.14, 0.45), rng.randf_range(0.06, 0.12), 0.01, Color(1.0, rng.randf_range(0.7, 0.9), 0.35, 1.0), 9.0, 2.5)
		for i in 12:   # its smoke, white going grey
			var d := (n * 0.5 + _rv(1.0)).normalized()
			fx._bit(o + _rv(0.1), Color(0.88, 0.88, 0.86, 0.6), rng.randf_range(1.0, 2.0), d * rng.randf_range(0.8, 2.2) + Vector3(0, 0.4, 0), 0.15, rng.randf_range(0.45, 0.8), -0.2, false, 2.5)
		for i in 16:   # its paper in bits: they flutter down and lie a while
			var d := (n * 0.5 + _rv(1.0)).normalized()
			fx._bit(o, Color(0.97, 0.96, 0.92, 1.0), rng.randf_range(4.5, 7.0), d * rng.randf_range(2.0, 5.0) + Vector3(0, 1.5, 0), rng.randf_range(0.02, 0.035), rng.randf_range(0.018, 0.03), 9.8, false, 1.4)
		fx.decal(c, n)
	_light(o + n * 0.3, Color(1.0, 0.85, 0.6), 4.0, 8.0, 0.16)
	if enemies != null: enemies.noise(o, 30.0)
	_hurt(o, SNAP_R, SNAP_DMG)

# ---------------- the can ----------------
const WICK_N := 10
## its wick burning (sparks where it burns, down toward the lid) and its soda spraying out round it (it was shaken)
func _fizz(a: Dictionary, dt: float) -> void:
	if fx == null or not is_instance_valid(a.n): return
	var burnt := clampf(float(a.age) / FUSE, 0.0, 1.0) * 0.85
	var mat: ShaderMaterial = (a.n as Node3D).get_meta("mat"); mat.set_shader_parameter("soot", burnt)
	var path := _wick(); var at := path[clampi(roundi((1.0 - burnt) * (path.size() - 1)), 0, path.size() - 1)]
	var xf := (a.n as Node3D).transform; var tip := xf * at
	var s: float = a.s
	fx.glow(tip, Vector3.ZERO, 0.05, 0.07 * s, 0.05 * s, Color(1.0, 0.72, 0.32, 1.0))   # (where it burns, glowing)
	for j in _count(50.0, dt): fx._bit(tip, Color(1.0, rng.randf_range(0.6, 0.85), 0.3, 1.0), rng.randf_range(0.15, 0.4), _rv(2.0) + Vector3(0, 0.7, 0), 0.008 * s, 0.002 * s, 4.0)
	if rng.randf() < dt * 8.0: fx._bit(tip, Color(0.85, 0.85, 0.85, 0.3), 0.6, Vector3(0, 0.5, 0) + _rv(0.15), 0.02, 0.07, -0.2, false, 1.0)
	var hole := xf * ThrowArt.HOLE; var b: Basis = a.b; var flying := str(a.state) == "fly"
	var n := _count(38.0 if flying else 10.0, dt)
	if n == 0: return
	var fl := _floor(a.p)
	for j in n:   # soda out of its hole: sprayed round as it spins, dribbled as it lies
		var off := hole - (a.p as Vector3); var out := b.y * rng.randf_range(1.0, 2.6) + (a.w as Vector3).cross(off) * 0.6 + _rv(0.5)
		_soda_drop(hole, (a.v as Vector3) * (0.4 if flying else 0.0) + out * (1.0 if flying else 0.4), rng.randf_range(0.45, 0.85), rng.randf_range(0.004, 0.008) * s, rng.randf() < 0.25, fl)

# ---------------- the soda in drops ----------------
## the soda flung about, as glossy drops: little spheres (one MultiMesh), drawn long along their way, gone where they come down
## (brown, a few of them foam). Not as Fx's specks: dark specks over one another, or over a flash, come out black or off-colour
## on the computer's renderer (Gfx.see_through mixes each over the picture as it was before any of them)
const DROP_MAX := 260
const DROP_COL := [Color(0.30, 0.14, 0.04), Color(0.40, 0.20, 0.07), Color(0.23, 0.10, 0.03)]   # (as shown: brown...)
const FOAM_COL := Color(0.94, 0.87, 0.72)                                                         # (...and its foam)
var drops: Array = []     # [where, its velocity, life left, radius, colour (linear; alpha: its roughness), the floor under it]
var _drop_mm: MultiMeshInstance3D = null
static var _dsh: Shader = null
static func _drop_shader() -> Shader:
	if _dsh == null: _dsh = Shader.new(); _dsh.code = DROP_SHADER % Gfx.ALBEDO_GLSL
	return _dsh
static func _of(sh: Shader) -> ShaderMaterial: var m := ShaderMaterial.new(); m.shader = sh; return m
## what comes of a throw, for Rehearsal (1.105.0): the soda's drops and its puddle, the chalk's cloud
func first() -> Array:
	var R := Rehearsal; return [[R.tri(R.ART), ThrowArt.mat(false)], [BoxMesh.new(), _of(_drop_shader()), 3], [R.tri(R.PATCH), _of(_puddle_shader())], [R.tri(R.PUFF), _of(_cloud_shader())]]

func _soda_drop(p: Vector3, v: Vector3, life: float, r: float, foam: bool, fl: float) -> void:
	if drops.size() >= DROP_MAX: drops.pop_front()
	var c: Color = (FOAM_COL if foam else DROP_COL[rng.randi() % 3]).srgb_to_linear(); c.a = 0.55 if foam else 0.08
	drops.push_back([p, v, life, r, c, fl])

## the floor under p (the rug's top on the floor)
func _floor(p: Vector3) -> float:
	var g := Phys.ground_at(p.x, p.y + 0.2, p.z, 0.1)
	return g + ToyRoom.rug(p.x, p.z) if g < 0.05 else g

func _drops_update(dt: float) -> void:
	for i in range(drops.size() - 1, -1, -1):
		var d: Array = drops[i]; d[2] = float(d[2]) - dt
		var v: Vector3 = d[1]; v.y -= G * dt; v *= exp(-0.5 * dt); d[1] = v
		var p: Vector3 = (d[0] as Vector3) + v * dt; d[0] = p
		if float(d[2]) <= 0.0 or p.y < float(d[5]) + float(d[3]) * 0.5: drops.remove_at(i)
	if _drop_mm == null:
		if drops.is_empty() or root == null: return
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true
		var sm := SphereMesh.new(); sm.radius = 1.0; sm.height = 2.0; sm.radial_segments = 8; sm.rings = 4; mm.mesh = sm
		mm.instance_count = DROP_MAX; mm.visible_instance_count = 0
		_drop_mm = MultiMeshInstance3D.new(); _drop_mm.multimesh = mm; _drop_mm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_drop_mm.custom_aabb = AABB(Vector3(-2000, -2000, -2000), Vector3(4000, 4000, 4000))   # (never culled: the drops are anywhere)
		_drop_mm.material_override = _of(_drop_shader())
		root.add_child(_drop_mm)
	var m := _drop_mm.multimesh; m.visible_instance_count = drops.size()
	for i in drops.size():
		var d: Array = drops[i]; var v: Vector3 = d[1]; var r: float = d[3]; var sp := v.length()
		var st := clampf(1.0 + sp * 0.03, 1.0, 2.0)   # (long along its way, as fast as it goes)
		var y := v / sp if sp > 0.01 else Vector3.UP
		var x := y.cross(Vector3.RIGHT if absf(y.x) < 0.9 else Vector3.BACK).normalized(); var z := x.cross(y)
		m.set_instance_transform(i, Transform3D(Basis(x * r / sqrt(st), y * r * st, z * r / sqrt(st)), d[0])); m.set_instance_color(i, d[4])

## glossy: the room's light caught at a glance (as the puddle: no reflections in the room's own light); foam rough
const DROP_SHADER := """
shader_type spatial;
render_mode cull_back, diffuse_lambert, specular_schlick_ggx, shadows_disabled;
%s
void fragment() {
	float rough = COLOR.a;
	ALBEDO = albedo_of(COLOR.rgb); ROUGHNESS = rough; METALLIC = 0.0; SPECULAR = 0.6;
	vec3 v = VIEW; vec3 n = NORMAL; float nv = clamp(dot(n, v), 0.0, 1.0);
	vec3 d = (INV_VIEW_MATRIX * vec4(reflect(-v, n), 0.0)).xyz;
	vec3 room = mix(vec3(0.10, 0.09, 0.08), vec3(0.62, 0.6, 0.56), smoothstep(-0.1, 0.9, d.y));
	float F = 0.04 + 0.96 * pow(1.0 - nv, 5.0);
	EMISSION = albedo_of(room * F * 0.8 * (1.0 - rough));
}
"""

static var _wick_pts := PackedVector3Array()
static func _wick() -> PackedVector3Array:
	if _wick_pts.is_empty(): _wick_pts = ThrowArt.wick_path()
	return _wick_pts

## its lid flies off: a crown of brown soda and cream foam, sparks, a flash; what is near it hurt, and its syrup on the floor
func _burst(a: Dictionary) -> void:
	var c: Vector3 = a.p; var b: Basis = a.b; var s: float = a.s
	Snd.play("toy_can_pop", 1.0, c); Music.blast(c)
	var lid_at := c + b.y * ThrowArt.LID_Y * s
	var lid: Node = (a.n as Node3D).get_node_or_null("lid")
	if lid != null: lid.queue_free()
	_add("lid", lid_at, (a.v as Vector3) * 0.3 + b.y * rng.randf_range(4.0, 6.0) + Vector3(rng.randf_range(-1.5, 1.5), rng.randf_range(4.0, 6.0), rng.randf_range(-1.5, 1.5)), b,
		Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-1, 1)).normalized() * rng.randf_range(18.0, 28.0)).s = s
	a.kind = "body"; a.fuse = -1.0; a.state = "fly"; a.t = 0.0
	a.v = (a.v as Vector3) * 0.3 - b.y * rng.randf_range(1.0, 2.0) + Vector3(rng.randf_range(-1.5, 1.5), rng.randf_range(2.5, 4.0), rng.randf_range(-1.5, 1.5))   # (it kicks back, away from its lid)
	a.w = _rv(1.0).normalized() * rng.randf_range(6.0, 12.0)
	(a.n.get_meta("mat") as ShaderMaterial).set_shader_parameter("soot", 1.0)
	if fx != null:
		var o := c + Vector3(0, 0.1, 0); var few := 0.6 if phone else 1.0   # (as big as what it hurts: seen across the room)
		fx.glow(o, Vector3.ZERO, 0.1, 1.2, 3.4, Color(1.0, 0.92, 0.75, 1.0))   # the flash, white...
		fx.glow(o, Vector3.ZERO, 0.22, 0.8, 2.2, Color(1.0, 0.7, 0.35, 0.8))   # ...going gold
		var fl := _floor(c)
		for i in int(80 * few):   # a crown of drops flung up and out
			var ang := rng.randf() * TAU; var el := rng.randf_range(0.35, 1.4); var sp := rng.randf_range(3.0, 9.5)
			var dir := Vector3(cos(ang) * cos(el), sin(el), sin(ang) * cos(el))
			_soda_drop(o + dir * rng.randf_range(0.05, 0.3), dir * sp, rng.randf_range(0.8, 1.5), rng.randf_range(0.03, 0.07), i % 9 == 0, fl)
		for i in int(30 * few):   # and a fine spray, faster
			var ang := rng.randf() * TAU; var el := rng.randf_range(0.2, 1.5); var sp := rng.randf_range(6.0, 13.0)
			var dir := Vector3(cos(ang) * cos(el), sin(el), sin(ang) * cos(el))
			_soda_drop(o + dir * rng.randf_range(0.1, 0.3), dir * sp, rng.randf_range(0.5, 1.0), rng.randf_range(0.012, 0.025), false, fl)
		for i in int(18 * few):   # cream foam, swelling as it rises
			fx._bit(o + _rv(0.3), Color(0.95, 0.88, 0.74, 0.88), rng.randf_range(1.2, 2.0), Vector3(rng.randf_range(-1.5, 1.5), rng.randf_range(0.8, 2.6), rng.randf_range(-1.5, 1.5)), 0.2, rng.randf_range(0.5, 0.85), -0.2, false, 2.2)
		for i in 8:    # and steam
			fx._bit(o + _rv(0.4), Color(0.92, 0.92, 0.92, 0.32), rng.randf_range(1.8, 2.8), Vector3(rng.randf_range(-0.5, 0.5), rng.randf_range(0.8, 1.6), rng.randf_range(-0.5, 0.5)), 0.3, rng.randf_range(0.9, 1.4), -0.3, false, 1.5)
		fx.sparks(o, 30, [1.0, 0.78, 0.4], 7.0)
	_light(c + Vector3(0, 0.6, 0), Color(1.0, 0.82, 0.6), 4.5, 10.0, 0.24)
	if enemies != null: enemies.noise(c, 45.0)
	_hurt(c, SODA_R, SODA_DMG)
	_puddle(c)

# ---------------- the syrup ----------------
## its syrup on the floor under it: brown, glossy, foaming at its edge, uneven; it spreads, lies, dries away
func _puddle(at: Vector3) -> void:
	var gy := Phys.ground_at(at.x, at.y + 0.2, at.z, 0.1)
	var c := Vector3(at.x, gy, at.z)
	var mi := MeshInstance3D.new(); mi.mesh = _puddle_mesh(c); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := ShaderMaterial.new(); mat.shader = _puddle_shader(); mat.set_shader_parameter("noise_tex", RaceArt.noise_tex()); mat.set_shader_parameter("seed", rng.randf())
	mat.set_shader_parameter("spread", 0.0); mat.set_shader_parameter("fade", 1.0); mi.material_override = mat; mi.position = c; root.add_child(mi)
	puddles.push_back({"c": c, "t": 0.0, "mi": mi, "mat": mat}); live = self

## a grid over the floor round its middle, each corner as high as the floor under it (+ a hair; on the rug, its top); a
## corner over ground that is not the middle's (a step up or down, a table's edge) none of it
const PN := 16
static func _puddle_mesh(c: Vector3) -> ArrayMesh:
	var vs := PackedVector3Array(); var uv := PackedVector2Array(); var cs := PackedColorArray(); var idx := PackedInt32Array()
	for j in PN + 1:
		for i in PN + 1:
			var x := (float(i) / PN * 2.0 - 1.0) * PUDDLE_R; var z := (float(j) / PN * 2.0 - 1.0) * PUDDLE_R
			var g := Phys.ground_at(c.x + x, c.y + 0.3, c.z + z, 0.0)
			if g < 0.05: g += ToyRoom.rug(c.x + x, c.z + z)
			var same := absf(g - c.y) < 0.35
			vs.push_back(Vector3(x, (g - c.y if same else 0.0) + 0.014, z)); uv.push_back(Vector2(x, z) / PUDDLE_R); cs.push_back(Color(1, 1, 1, 1.0 if same else 0.0))
	for j in PN:
		for i in PN:
			var o := j * (PN + 1) + i
			idx.append_array([o, o + 1, o + PN + 2, o, o + PN + 2, o + PN + 1])
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = vs; arr[Mesh.ARRAY_TEX_UV] = uv; arr[Mesh.ARRAY_COLOR] = cs; arr[Mesh.ARRAY_INDEX] = idx
	var ns := PackedVector3Array(); ns.resize(vs.size()); ns.fill(Vector3.UP); arr[Mesh.ARRAY_NORMAL] = ns
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m

const PUDDLE_SHADER := """
shader_type spatial;
render_mode cull_back, diffuse_lambert, specular_schlick_ggx;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform float seed = 0.0;
uniform float spread = 1.0;   // how far it has spread (0..1)
uniform float fade = 1.0;     // 1, down to 0 as it dries
%s
vec3 lin(vec3 s) { return mix(s / 12.92, pow((s + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), s)); }
void fragment() {
	vec2 q = UV; float r = length(q); float ang = atan(q.y, q.x);
	vec2 o = vec2(seed * 7.31, seed * 3.17);
	// its edge: uneven round it (lobes and a ragged rim), splashes past it
	float lobes = texture(noise_tex, vec2(cos(ang), sin(ang)) * 0.11 + o).b;
	float rag = texture(noise_tex, q * 0.9 + o * 1.7).b;
	float edge = spread * (0.5 + 0.42 * lobes + 0.12 * (rag - 0.5)) * (0.35 + 0.65 * fade);   // (drying, it draws in)
	float body = smoothstep(edge + 0.012, edge - 0.012, r);
	float spl = (1.0 - smoothstep(0.03, 0.09, texture(noise_tex, q * 1.4 + o * 2.3).g)) * step(r, edge * 1.35) * step(edge, r) * spread;
	float a = max(body, spl) * COLOR.a * step(texture(noise_tex, q * 2.2 + o * 0.7).r, smoothstep(0.0, 0.4, fade) * 1.05);   // (and the last of it goes in bits)
	if (a < 0.5) discard;
	float thin = smoothstep(edge - 0.22, edge, r);   // (thin by its edge: lighter, amber)
	vec3 syrup = mix(lin(vec3(0.17, 0.07, 0.02)), lin(vec3(0.40, 0.19, 0.06)), thin);
	// foam: cream, in clumps (more of them toward its edge) and a broken rim along it, the walls of its fine bubbles lighter;
	// going as it settles
	float isl = smoothstep(0.72, 0.92, texture(noise_tex, q * 0.55 + o * 1.3).b + 0.12 * thin);
	float wall = 1.0 - smoothstep(0.0, 0.12, texture(noise_tex, q * 12.0 + o * 3.1).a);
	float rim = smoothstep(edge - 0.06, edge - 0.015, r) * (1.0 - smoothstep(edge - 0.015, edge + 0.01, r)) * smoothstep(0.3, 0.6, texture(noise_tex, vec2(cos(ang), sin(ang)) * 0.5 + o * 2.0).b);
	float foam = clamp(max(isl * (0.5 + 0.35 * wall), rim * 0.6) * (0.4 + 0.6 * fade), 0.0, 1.0) * body;
	vec3 base = mix(syrup, lin(vec3(0.93, 0.86, 0.72)) * (0.82 + 0.18 * wall), foam);
	ALBEDO = albedo_of(base); ROUGHNESS = mix(0.06, 0.65, foam); METALLIC = 0.0; SPECULAR = 0.6;
	// the room in it: brighter above, the light caught at a glance (no reflections in the room's own light)
	vec3 v = VIEW; vec3 n = NORMAL; float nv = clamp(dot(n, v), 0.0, 1.0);
	vec3 d = (INV_VIEW_MATRIX * vec4(reflect(-v, n), 0.0)).xyz;
	vec3 room = mix(vec3(0.10, 0.09, 0.08), vec3(0.62, 0.6, 0.56), smoothstep(-0.1, 0.9, d.y));
	float F = 0.04 + 0.96 * pow(1.0 - nv, 5.0);
	EMISSION = albedo_of(room * F * 0.7 * (1.0 - foam));
	ALPHA = a; ALPHA_SCISSOR_THRESHOLD = 0.5;   // (solid, cut out at its edge: so the see-through specks over it, Gfx.see_through, mix over it as shown)
}
"""
static var _psh: Shader = null
static func _puddle_shader() -> Shader:
	if _psh == null: _psh = Shader.new(); _psh.code = PUDDLE_SHADER % Gfx.ALBEDO_GLSL
	return _psh

## the enemies in it walk slowly and it sticks to them; it spreads, bubbles and steams, and dries away
func _puddles(dt: float) -> void:
	for i in range(puddles.size() - 1, -1, -1):
		var q: Dictionary = puddles[i]; q.t = float(q.t) + dt; var tt: float = q.t; var c: Vector3 = q.c
		var mat: ShaderMaterial = q.mat
		mat.set_shader_parameter("spread", 1.0 - exp(-tt * 6.0)); mat.set_shader_parameter("fade", clampf((PUDDLE_T - tt) / 1.5, 0.0, 1.0))
		if tt >= PUDDLE_T: (q.mi as Node3D).queue_free(); puddles.remove_at(i); continue
		if fx != null:
			if rng.randf() < dt * 10.0:   # its bubbles
				fx._bit(c + Vector3(rng.randf_range(-2.4, 2.4), 0.04, rng.randf_range(-2.4, 2.4)), Color(0.97, 0.93, 0.82, 0.7), rng.randf_range(0.4, 0.8), Vector3(0, rng.randf_range(0.2, 0.5), 0), 0.015, 0.03, -0.2, false, 1.0)
			if tt < 3.5 and rng.randf() < dt * 5.0:   # its steam
				fx._bit(c + Vector3(rng.randf_range(-2.0, 2.0), 0.15, rng.randf_range(-2.0, 2.0)), Color(0.92, 0.92, 0.92, 0.18), rng.randf_range(1.4, 2.2), Vector3(rng.randf_range(-0.1, 0.1), rng.randf_range(0.35, 0.6), rng.randf_range(-0.1, 0.1)), 0.15, rng.randf_range(0.5, 0.8), -0.2, false, 1.2)
		if enemies != null and enemies.toys != null and tt < PUDDLE_T - 0.5:
			for e in enemies.list:
				if e.alive and e.toy and not e.fly and _in(q, e.pos): enemies.toys.brk.goo(e, "cola")

func _in(q: Dictionary, p: Vector3) -> bool:
	var c: Vector3 = q.c; var tt: float = q.t
	return tt < PUDDLE_T - 0.5 and absf(p.y - c.y) < 1.0 and Vector2(p.x - c.x, p.z - c.z).length() < PUDDLE_R * 0.85 * (1.0 - exp(-tt * 6.0))

## how fast one walks at p, of its own pace: SLOW in a can's syrup, else 1 (Enemies, ToyMatch)
static func slow_at(p: Vector3) -> float:
	if live == null or live.puddles.is_empty(): return 1.0
	for q: Dictionary in live.puddles:
		if live._in(q, p): return SLOW
	return 1.0

# ---------------- the chalk ----------------
## the eraser meets something: a puff of chalk flung out of it, the cloud blooming from the floor under it; an enemy it
## struck is hurt a little
func _chalk(a: Dictionary, at: Vector3, n: Vector3, foe) -> void:
	a.hit = true
	Snd.play("toy_eraser_hit", 1.0, at); Snd.play("toy_chalk_puff", 1.0, at)
	if foe != null and enemies != null and foe.alive:
		enemies.yours = true; var fell: bool = enemies.damage(foe, ER_DMG, at, (a.v as Vector3).normalized(), false); enemies.yours = false
		if hitmark.is_valid(): hitmark.call(fell, false)
	if fx != null:
		for i in 30:   # the first of it, flung out where it struck
			var d := (n * 0.8 + _rv(1.0)).normalized()
			fx._bit(at + n * 0.1, Color(0.96, 0.96, 0.94, 0.6), rng.randf_range(1.2, 2.2), d * rng.randf_range(1.5, 6.0), 0.08, rng.randf_range(0.5, 0.9), -0.1, false, 3.0)
	if enemies != null: enemies.noise(at, 15.0)
	var gy := Phys.ground_at(at.x, at.y + 0.2, at.z, 0.1)
	if gy < 0.05: gy += ToyRoom.rug(at.x, at.z)
	_cloud(Vector3(at.x, gy + CLOUD_UP, at.z), gy)

## the cloud: soft puffs of chalk dust filling CLOUD round its middle (more to its middle, none under the floor), each turning
## slowly and churning (CLOUD_SHADER)
func _cloud(c: Vector3, gy: float) -> void:
	var puffs: Array = []
	for i in (PUFFS_PHONE if phone else PUFFS):
		var o := _rv(1.0)
		while o.length() > 1.0 or o.length() < 0.01: o = _rv(1.0)
		o = o.normalized() * pow(rng.randf(), 0.55)   # (more of them to its middle than evenly through it)
		var sz := rng.randf_range(2.6, 3.8) * (1.2 - 0.35 * o.length())
		puffs.push_back({"o": o, "s": sz, "rot": rng.randf() * TAU, "w": rng.randf_range(-0.15, 0.15), "seed": rng.randf(), "a": rng.randf_range(0.72, 0.92), "shade": rng.randf_range(0.9, 1.0)})
	var mi := MeshInstance3D.new(); mi.mesh = ArrayMesh.new(); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.position = c
	mi.custom_aabb = AABB(-CLOUD * 1.6 - Vector3.ONE * 2.0, CLOUD * 3.2 + Vector3.ONE * 4.0)
	var mat := ShaderMaterial.new(); mat.shader = _cloud_shader(); mat.set_shader_parameter("noise_tex", RaceArt.noise_tex()); mat.set_shader_parameter("ground", gy); mi.material_override = mat
	root.add_child(mi)
	clouds.push_back({"c": c, "gy": gy, "t": 0.0, "puffs": puffs, "mi": mi}); live = self

## how thick a cloud is at time t (0..1): blooming, hanging, thinning
static func thick(tt: float) -> float:
	if tt < GROW: return 1.0 - pow(1.0 - tt / GROW, 2.0)
	if tt < GROW + HOLD: return 1.0
	return clampf(1.0 - (tt - GROW - HOLD) / FADE, 0.0, 1.0)
## how much of its size it fills at time t (it keeps spreading a little as it hangs)
static func spread(tt: float) -> float: return (1.0 - exp(-tt * 3.5)) * (1.0 + 0.012 * tt)
## how far it blinds (of its size) at time t: nothing at first, all of it once bloomed, gone half way through its thinning
static func blind(tt: float) -> float:
	if tt < GROW: return tt / GROW
	if tt < GROW + HOLD: return 1.0
	return clampf(1.0 - (tt - GROW - HOLD) / (FADE * 0.5), 0.0, 1.0)

func _clouds(dt: float) -> void:
	var cb := Basis.IDENTITY if cam == null else enemies.seer().global_basis if enemies != null else cam.global_basis
	for i in range(clouds.size() - 1, -1, -1):
		var q: Dictionary = clouds[i]; q.t = float(q.t) + dt
		if float(q.t) >= GROW + HOLD + FADE: (q.mi as Node3D).queue_free(); clouds.remove_at(i); continue
		_draw_cloud(q, cb)

## its puffs as quads facing you, the furthest first (each turned its own way; its top lighter: CLOUD_SHADER)
func _draw_cloud(q: Dictionary, cb: Basis) -> void:
	var tt: float = q.t; var c: Vector3 = q.c; var gy: float = q.gy; var sp := spread(tt); var th := thick(tt)
	var at: Array = []
	for pf: Dictionary in q.puffs:
		var o: Vector3 = pf.o; var sz: float = float(pf.s) * (0.35 + 0.65 * (1.0 - exp(-tt * 3.0))) * (1.0 + 0.015 * tt)
		var p := Vector3(o.x * CLOUD.x, o.y * CLOUD.y, o.z * CLOUD.z) * sp
		p.y = maxf(p.y, gy - c.y + sz * 0.3)   # (no puff sunk in the floor)
		var outer := o.length(); var a: float = float(pf.a) * clampf(tt / 0.15, 0.0, 1.0) * clampf(th * 1.6 - outer * 0.6, 0.0, 1.0)
		var dist := (c + p).distance_to(eye) if eye.is_finite() else 10.0
		a *= smoothstep(0.6, 2.4, dist)   # (one by your eye fades: inside it the glass goes white instead)
		if a > 0.003: at.push_back([dist, p, sz, float(pf.rot) + float(pf.w) * tt, float(pf.seed), a, float(pf.shade)])
	at.sort_custom(func(x: Array, y: Array) -> bool: return float(x[0]) > float(y[0]))
	var vs := PackedVector3Array(); var cs := PackedColorArray(); var uv := PackedVector2Array(); var uv2 := PackedVector2Array(); var idx := PackedInt32Array()
	for j in at.size():
		var e: Array = at[j]; var p: Vector3 = e[1]; var h: float = float(e[2]) * 0.5; var ro: float = e[3]
		var rx := (cb.x * cos(ro) + cb.y * sin(ro)) * h; var ry := (-cb.x * sin(ro) + cb.y * cos(ro)) * h
		vs.append_array([p - rx - ry, p + rx - ry, p + rx + ry, p - rx + ry]); uv.append_array([Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)])
		var col := Color(float(e[6]), float(e[6]), float(e[6]), float(e[5])); cs.append_array([col, col, col, col])
		var s2 := Vector2(float(e[4]), ro); uv2.append_array([s2, s2, s2, s2])
		var o := j * 4; idx.append_array([o, o + 2, o + 1, o, o + 3, o + 2])
	var m: ArrayMesh = (q.mi as MeshInstance3D).mesh; m.clear_surfaces()
	if vs.is_empty(): return
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = vs; arr[Mesh.ARRAY_COLOR] = cs; arr[Mesh.ARRAY_TEX_UV] = uv; arr[Mesh.ARRAY_TEX_UV2] = uv2; arr[Mesh.ARRAY_INDEX] = idx
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)

## a puff: a soft churning blot (two layers of the noise, drifting), lit by the room as a ball of it would be (its normal
## out of the round it would have, turned back from the quad's own turn), thinning to nothing where it meets the floor
const CLOUD_SHADER := """
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, diffuse_lambert_wrap, specular_disabled, shadows_disabled;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform float ground = 0.0;
varying vec3 wpos; varying vec2 sd;
%s
void vertex() { wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; sd = UV2; }
void fragment() {
	vec2 q = (UV - 0.5) * 2.0; float r = length(q); float seed = sd.x; float th = sd.y;
	float n1 = texture(noise_tex, UV * 0.42 + vec2(seed * 7.13, seed * 3.71) + vec2(TIME * 0.006, 0.0)).b;
	float n2 = texture(noise_tex, UV * 1.05 + vec2(seed * 2.9, seed * 5.3) - vec2(0.0, TIME * 0.01)).b;
	float dens = smoothstep(1.0, 0.3, r + (n1 - 0.5) * 0.9 + (n2 - 0.5) * 0.35);
	float a = dens * COLOR.a * smoothstep(ground - 0.05, ground + 0.6, wpos.y);
	if (a < 0.003) discard;
	vec2 qs = vec2(q.x * cos(th) - q.y * sin(th), q.x * sin(th) + q.y * cos(th));
	float rr = min(r, 1.0);
	NORMAL = normalize(vec3(qs * 0.9, sqrt(1.0 - rr * rr) + 0.35));
	vec3 chalk = vec3(0.9, 0.9, 0.88) * COLOR.rgb * (0.9 + 0.1 * n2);
	ALBEDO = albedo_of(chalk);
	EMISSION = albedo_of(chalk * 0.22);   // (chalk white whatever light it is in: not the room's warm tint)
	ALPHA = a;
}
"""
static var _csh: Shader = null
static func _cloud_shader() -> Shader:
	if _csh == null: _csh = Shader.new(); _csh.code = CLOUD_SHADER % Gfx.ALBEDO_GLSL
	return _csh

## whether a cloud stands between a and b (either inside one counts): nobody sees through it while it is thick (SEE of its
## size, once bloomed, until half way through its thinning)
static func smoked(a: Vector3, b: Vector3) -> bool:
	if live == null or live.clouds.is_empty(): return false
	for q: Dictionary in live.clouds:
		var k := blind(float(q.t)) * spread(float(q.t)) * SEE
		if k <= 0.01: continue
		var R := CLOUD * k; var c: Vector3 = q.c
		var p0 := (a - c) / R; var p1 := (b - c) / R; var d := p1 - p0; var l2 := d.length_squared()
		var u := clampf(-p0.dot(d) / l2, 0.0, 1.0) if l2 > 1e-9 else 0.0
		if (p0 + d * u).length_squared() < 1.0: return true
	return false

## how white the glass is with your eye at e: deep inside a cloud, nearly all
func veil(e: Vector3) -> float:
	var best := 0.0
	for q: Dictionary in clouds:
		var tt: float = q.t; var R := CLOUD * maxf(0.05, spread(tt)); var c: Vector3 = q.c
		var d := Vector3((e.x - c.x) / R.x, (e.y - c.y) / R.y, (e.z - c.z) / R.z).length()
		best = maxf(best, smoothstep(1.0, 0.55, d) * thick(tt) * 0.9)
	return best

## all of each in hand again, what is in flight and on the floor left as it is (a coin used: Game.revive, 1.80.0)
func fill() -> void:
	for k in KINDS: left[k] = MAX[k]; refill[k] = 0.0

## none in your hand, none in the room, all of each again (a stage begun again)
func clear() -> void:
	for a: Dictionary in items:
		if is_instance_valid(a.n): (a.n as Node3D).queue_free()
	for q: Dictionary in puddles:
		if is_instance_valid(q.mi): (q.mi as Node3D).queue_free()
	for q: Dictionary in clouds:
		if is_instance_valid(q.mi): (q.mi as Node3D).queue_free()
	if _drop_mm != null and is_instance_valid(_drop_mm): _drop_mm.queue_free()
	_drop_mm = null; drops.clear()
	items.clear(); puddles.clear(); clouds.clear(); kind = ""; t = 0.0; back = 0.0; _gone = false; veil_now = 0.0
	for k in KINDS: left[k] = MAX[k]; refill[k] = 0.0
	if live == self: live = null
