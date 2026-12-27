class_name GunPosts
extends RefCounted
## Stage 2-N's guns that stay where they are put (1.107.0, the owner's: "영내에 기관총 진지같은 것도 만들어서 엎드려서
## 쏠수있게해. 고정형 기관총 포대같은거 여러개 설치해놔"): nine of them, modelled by MgArt.
## - five heavy guns on the wall: on the firing step behind the gaps left in its wire, and in the two nests hung on its face
##   (which look along it, at the sides of the heaps)
## - a twin one in the yard, on a ring in the old mortar pit: all round, and up at the step
## - three nests of sandbags in the yard, each before one of the gates (Gates), with a belt-fed gun you lie down behind
## Near one, E (the pad's up, the pill on a touch screen) takes hold of it: you stand at it or lie behind it, look within its
## arc and shoot it with the ordinary trigger, along its sights with the ordinary aim. The same again, or a jump, lets go;
## one of the dead that gets to you throws you off it. Each has rounds and heat of its own (st, in the shape of Guns.wstate's), cools
## whether you are at it or not, and is filled up between two waves (Endless).

const H := 1.28                   # a heavy gun's pin over the step
const H_TWIN := 1.15
const DAIS := 0.12                # the boards a nest's gun stands on
const LIE_R := 1.62               # how far behind its pin your middle is as you lie there
const STAND_R := 1.0              # ...your feet, standing
const TAKE := 0.36; const LIE := 0.62   # (s: the way there, and down behind it)
const NEAR := 1.95
const PIT := Vector3(10.0, 0.0, 13.6)

class Post:
	var i := 0; var kind := "heavy"; var id := "hmg"; var pin := Vector3.ZERO; var yaw0 := 0.0; var arc := 1.31; var lo := -0.70; var hi := 0.44; var where := ""
	var rig: MgArt.Rig = null; var yaw := 0.0; var pitch := 0.0; var n := 0   # (which way it points, over the ground; how many it has fired in all)
	var by := -1; var since := 9.0; var seen := 0   # (협동, 1.112.0: whose of the others it is just now; how long since he last fired, and how many he had by then: friends)
	var st := {"mag": 100, "reserve": 300, "heat": 0.0, "hot": false, "hot_t": 0.0, "cool_t": 0.0, "smoke_t": 0.0}
	func prone() -> bool: return kind == "light"
	## how far down it points at a yaw off its own: less to the side, over the bags on the wall and round the nests in the yard, and
	## past the floor of a nest hung on it
	func low(off: float) -> float:
		var k := absf(off)
		if id == "gpmg": return lerpf(lo, 0.08, smoothstep(0.70, 0.90, k))
		if id == "hmg": return lerpf(lo, -0.30, smoothstep(0.45, 0.80, k)) if pin.z > 0.0 else lerpf(lo, -0.62, smoothstep(0.95, 1.20, k))
		return lo
	func aim_of(y: float, p: float) -> Transform3D: return Transform3D(Basis.from_euler(Vector3(p, y, 0)), pin)
	func level() -> float: return pin.y - rig.H
	## where you are at it: your feet, or as you lie your middle
	func spot(y: float) -> Vector3: var r := LIE_R if prone() else STAND_R; return Vector3(pin.x + sin(y) * r, 0.0 if prone() else level(), pin.z + cos(y) * r)
	func ready() -> bool: return int(st.mag) + int(st.reserve) > 0
	func load_up() -> void: var W: Dictionary = Weapons.EXTRA[id]; st.mag = W.mag; st.reserve = W.reserve

var wall: Rampart; var list: Array[Post] = []
var on: Post = null               # the one you are at
var t := 0.0                      # how long you have been
var off_t := 9.0                  # ...and how long since you let go
var _v0 := Transform3D(); var _y0 := 0.0; var _p0 := 0.0; var _off0 := 0.0; var _gy := 0.0; var _fresh := false
var taken := 0                    # (how many times you have, for the tests and the first hint)

func build(w: Rampart) -> void:
	wall = w
	for i in 3: _add("heavy", "hmg", Vector3(Rampart.GAPS[i], Rampart.DECK + H, 0.75), 0.0, 1.31, -0.70, 0.44, ["서쪽 벽", "중앙 벽", "동쪽 벽"][i])
	for i in 2: _add("heavy", "hmg", Vector3(Rampart.NESTS[i], Rampart.DECK + H, Rampart.NEST_Z + 0.52), 0.0, 1.74, -0.80, 0.44, ["서쪽 초소", "동쪽 초소"][i])
	_add("twin", "hmg2", PIT + Vector3(0, H_TWIN, 0), 0.0, INF, -0.16, 0.90, "마당 포대")
	for q: Array in [[-23.5, 14.2, -38.5, 1.0, "서쪽 진지"], [0.0, 20.0, 0.0, 0.0, "중앙 진지"], [23.5, 14.2, 38.5, 1.0, "동쪽 진지"]]:
		_add("light", "gpmg", Vector3(q[0], DAIS + MgArt.P_FOOT, q[1]), atan2(float(q[0]) - float(q[2]), float(q[1]) - float(q[3])), 0.96, -0.03, 0.27, q[4])
	for p in list:
		match p.kind:
			"heavy": _stand(p)
			"twin": _pit(p)
			"light": _nest(p)

func _add(kind: String, id: String, pin: Vector3, yaw: float, arc: float, lo: float, hi: float, where: String) -> void:
	var p := Post.new(); p.i = list.size(); p.kind = kind; p.id = id; p.pin = pin; p.yaw0 = yaw; p.yaw = yaw; p.arc = arc; p.lo = lo; p.hi = hi; p.where = where; p.pitch = -0.06 if kind != "light" else 0.0; p.load_up(); list.push_back(p)
	p.rig = MgArt.rig(kind, H if kind == "heavy" else (H_TWIN if kind == "twin" else MgArt.P_FOOT)); wall.G.add_child(p.rig.root); p.rig.root.position = pin; p.rig.root.rotation.y = yaw; _turn(p); MgArt.pose(p.rig, {})

## by: turned this much more (yaw, pitch), as it is seen from behind you (View3.par_s: to what is under that camera's crosshair)
func _turn(p: Post, by := Vector2.ZERO) -> void:
	var y := p.yaw - p.yaw0 + by.x; var v := p.pitch
	if by != Vector2.ZERO: v = clampf(v + by.y, minf(v, p.low(y)), maxf(v, p.hi))
	p.rig.fork.rotation.y = y; p.rig.tip.set_meta("rot", Vector3(v, 0, 0)); p.rig.tip.rotation = Vector3(v, 0, 0)

# ---------------- what stands round them ----------------
func _stand(p: Post) -> void:
	var D := Rampart.DECK; var x := p.pin.x; var z := p.pin.z; wall.bars(x - 0.3, D, z - 0.3, x + 0.3, D + 1.4, z + 0.3); var out := z < 0.0
	var k := wall.kit(("nest" + ("w" if x < 0.0 else "e")) if out else "deck" + str(int(floorf((x + 200.0) / 20.0))))
	if not out:   # bags on the wall's top either side of the way it shoots
		for s: float in [-1.0, 1.0]: wall.bags(k, Vector3(x + s * 0.70, Rampart.TOP, 0.18), Vector3(x + s * 1.24, Rampart.TOP, 0.18), 2, 0.32)
	for i in 3: wall.ammo(k, Vector3(x + (0.98 if x <= 1.5 else -0.98) * (1.0 if not out else 1.18), D + 0.19 * (i % 2), z + (0.55 if not out else 0.70) + 0.26 * (i / 2)), 0.1 * i - 0.1)
	_brass(k, Vector3(x, D, z + 0.20), 46, 0.42)

func _pit(p: Post) -> void:
	var k := wall.kit("yard"); var c := p.pin; wall.bars(c.x - 0.42, 0, c.z - 0.42, c.x + 0.42, 1.35, c.z + 0.42)
	for i in 5: var a := -0.5 + i * 0.36; wall.ammo(k, Vector3(c.x - sin(a) * 1.55, 0.0, c.z - cos(a) * 1.55), a + 0.05)
	_brass(k, Vector3(c.x, 0, c.z), 80, 0.95)

## a nest you lie in: boards under the gun and your elbows, a sheet of canvas behind to lie on whichever way it is turned, bags
## before it low enough to shoot over, and high to either side
func _nest(p: Post) -> void:
	var k := wall.kit("nest%d" % p.i); var b := Basis(Vector3.UP, p.yaw0); var c := Vector3(p.pin.x, 0, p.pin.z)
	k.push(Transform3D(b, c)); k.paint(Color("8a7758"), 0.0, 0.9, RampartArt.DECK, 2 if absf(p.yaw0) > 0.6 else 0)
	for i in 13:   # (planks across, cut to a round)
		var z := -0.96 + i * 0.152; var hw := sqrt(maxf(0.05, 1.06 * 1.06 - z * z)); k.paint(Color("8a7758").lerp(Color("6f6048"), wall.R.randf()).darkened(wall.R.randf() * 0.12), 0.0, 0.9, RampartArt.DECK, 2 if absf(p.yaw0) > 0.6 else 0)
		k.slab(-hw, 0.0, z - 0.072, hw, DAIS - 0.008 * wall.R.randf(), z + 0.072)
	# the sheet you lie on: a tarpaulin pegged out behind the planks, up over their edge, a little creased, its hem not quite straight
	k.paint(Color("5d5d47"), 0.0, 0.92, RampartArt.CANVAS); var rings: Array = []; var N := 20; var M := 16
	for j in M + 1:
		var P := PackedVector3Array(); var v := j / float(M)
		for i in N + 1:
			var u := i / float(N) * 2.0 - 1.0; var hx := 1.02 + 0.30 * smoothstep(0.1, 0.42, v) + 0.035 * sin(v * 17.0 + u * 2.0); var x := u * hx; var z := lerpf(0.66, 3.05, v) + 0.05 * sin(u * 9.0 + 1.0) * v
			var on := 1.0 - smoothstep(1.13, 1.34, Vector2(x, z).length()); P.push_back(Vector3(x, 0.026 + 0.020 * (0.5 + 0.5 * sin(x * 7.0 + sin(z * 2.6) * 1.4)) * (0.35 + 0.65 * v) + DAIS * on, z))
		rings.push_back(P)
	k.grid(rings, false, true, [], PackedFloat32Array(), false, Vector3.UP)
	k.paint(Color("3b3e38"), 0.4, 0.7, RampartArt.STEEL)
	for q: Vector2 in [Vector2(-1.30, 2.98), Vector2(1.30, 2.98), Vector2(-1.33, 1.95), Vector2(1.33, 1.95)]: k.at(Vector3(q.x, 0.03, q.y), Vector3(0.25, 0, 0.2 * signf(q.x))); k.cyl(0.012, 0.012, 0.14, 6); k.pop()
	# the bags round it, laid in courses, each half a bag on from the one under it: two to shoot over, five to either side
	for j in COURSE.size():
		for q: Array in ([[-COURSE[j][1], COURSE[j][1]]] if float(COURSE[j][0]) <= 0.0 else [[-COURSE[j][1], -COURSE[j][0]], [COURSE[j][0], COURSE[j][1]]]): _arc(k, q[0], q[1], j)
	k.pop()
	for i in 13:
		var a := lerpf(-2.2, 2.2, i / 12.0); var d := b * Vector3(-sin(a), 0, -cos(a)); var m := c + d * NEST_R; var top := 0.0
		for q: Array in COURSE:
			if absf(a) >= float(q[0]) and absf(a) <= float(q[1]) + 0.12: top += 0.158
		if top > 0.0: Phys.add_collider(m.x - 0.25, 0, m.z - 0.25, m.x + 0.25, top + 0.02, m.z + 0.25, "dirt")
	# (belts beside the gun: ahead of its pin, where neither it nor whoever lies behind it comes, however far it is swung)
	for s: float in [-1.0, 1.0]: wall.ammo(k, c + b * Vector3(s * 0.87, DAIS, -0.36), p.yaw0 + PI * 0.5 + s * 0.12)
	wall.ammo(k, c + b * Vector3(-0.88, DAIS + 0.19, -0.34), p.yaw0 + 1.5); wall.ammo(k, c + b * Vector3(1.78, 0.0, 0.22), p.yaw0 + 1.3); _brass(k, c + b * Vector3(0.55, DAIS, -0.05), 60, 0.36)
	# its number, on a board stuck in the ground beside it
	var q := c + b * Vector3(1.90, 0, -0.34); k.push(Transform3D(b * Basis(Vector3.UP, 0.25), q)); k.paint(Color("77684c"), 0.0, 0.9, RampartArt.DECK, 1); k.slab(-0.03, 0, -0.02, 0.03, 0.86, 0.02, true); k.paint(Color("b9ad8a"), 0.0, 0.85); k.slab(-0.20, 0.52, 0.02, 0.20, 0.82, 0.04, true)
	k.paint(Color("2a2822"), 0.0, 0.85)
	for j in p.i - 5: var x := (j - (p.i - 6) * 0.5) * 0.085; k.slab(x - 0.016, 0.58, 0.040, x + 0.016, 0.76, 0.043, true)
	k.pop()

## one course of a nest's bags, between two of its angles (0: straight ahead)
const NEST_R := 1.34
const COURSE := [[0.0, 1.93], [0.0, 1.84], [1.06, 1.90], [1.18, 1.80], [1.30, 1.68]]   # (from how far off ahead, to where: open behind as far as you swing round with the gun)
func _arc(k: ArtKit, a0: float, a1: float, j: int) -> void:
	var n := maxi(1, roundi((a1 - a0) * NEST_R / 0.50)); var R := wall.R
	for i in n:
		var a := lerpf(a0, a1, (i + 0.5) / n); k.paint(Color("a8946c").lerp(Color("8b7e5e"), R.randf()).darkened(R.randf() * 0.12), 0.0, 0.95, RampartArt.SACK)
		k.at(Vector3(-sin(a) * NEST_R, 0.085 + j * 0.158, -cos(a) * NEST_R) + Vector3(R.randf_range(-0.02, 0.02), 0, R.randf_range(-0.02, 0.02)), Vector3(R.randf_range(-0.05, 0.05), a + R.randf_range(-0.07, 0.07), R.randf_range(-0.05, 0.05)))
		k.rbox(Vector3((a1 - a0) * NEST_R / n * 1.05, 0.18, 0.34), Vector3.ZERO, 0.075, 2); k.pop()

## empty cases on the ground
func _brass(k: ArtKit, c: Vector3, n: int, r: float) -> void:
	for i in n:
		var a := wall.R.randf() * TAU; var d := sqrt(wall.R.randf()) * r; k.paint(Color("a8823c").darkened(wall.R.randf() * 0.35), 0.85, 0.38, RampartArt.PLAIN)
		k.at(c + Vector3(cos(a) * d, 0.007, sin(a) * d), Vector3(PI * 0.5, 0, wall.R.randf() * TAU)); k.cyl(0.0066, 0.0066, 0.05, 5); k.pop()

## (Rampart.walkable) whether a cell is a gun's own ground: no way for the dead
func in_way(x: float, z: float) -> bool:
	for p in list:
		var dx := x - p.pin.x; var dz := z - p.pin.z
		if p.prone():   # (the bags, and the gun: from behind it they come)
			var b := (dx * sin(p.yaw0) + dz * cos(p.yaw0)); if dx * dx + dz * dz < 1.4 * 1.4 and b < 0.55: return true
		elif dx * dx + dz * dz < 0.7 * 0.7: return true
	return false

# ---------------- taking hold and letting go ----------------
## the one you could take hold of from where you stand
func near() -> Post:
	var pl := wall.player
	if pl == null or on != null: return null
	var best: Post = null; var bd := NEAR
	for p in list:
		if p.by >= 0 or absf(pl.pos.y - p.level()) > 0.7: continue
		var s := p.spot(p.yaw0) if p.prone() else p.pin; var d := minf(Vector2(pl.pos.x - s.x, pl.pos.z - s.z).length(), Vector2(pl.pos.x - p.pin.x, pl.pos.z - p.pin.z).length())
		if d < bd: bd = d; best = p
	return best
func can_take() -> bool:
	var pl := wall.player; var g: Guns = wall.game.guns
	return not pl.out and pl.stun_t <= 0.0 and pl.grounded and not wall.game.ended and not wall.game.inject_on and g.busy <= 0.0 and not g.melee_on

## E, the pad's up, the pill: hold of the one near you, or off the one you are at. Whether there was anything to do
func press() -> bool:
	if on != null: leave(); return true
	var p := near()
	if p == null: return false
	if can_take(): take(p)
	return true

func take(p: Post) -> void:
	var pl := wall.player; on = p; t = 0.0; off_t = 9.0; taken += 1; _fresh = true; _gy = p.yaw; _off0 = absf(wrapf(pl.yaw - p.yaw0, -PI, PI)); _y0 = pl.yaw; _p0 = pl.pitch
	(wall.game.guns as Guns).mount(self); MgArt.man(p.rig, true); pl.post = self; Snd.play("mg_lie" if p.prone() else "mg_take")

## thrown: one of the dead got to you
func leave(thrown := false) -> void:
	if on == null: return
	var pl := wall.player; var p := on; on = null; off_t = 0.0; pl.post = null; pl.pos = p.spot(p.yaw); pl.vel = Vector3.ZERO; pl.speed_xz = 0.0; pl.view_off = pl.view_at - (pl.pos + Vector3(0, pl.eye, 0))
	(wall.game.guns as Guns).unmount(); MgArt.man(p.rig, false)
	var cr: Crew = wall.game.enemies.crew
	if cr != null and cr.own != null: cr.own.say(["post", p.i, int(p.st.mag), int(p.st.reserve), float(p.st.heat)])
	if not thrown: Snd.play("mg_off")

func length() -> float: return LIE if on != null and on.prone() else TAKE
## how far you are at it: 0 as you reach for it, 1 with it in your hands
func hold_k() -> float: return smoothstep(0.0, 1.0, clampf(t / length(), 0.0, 1.0)) if on != null else 0.0

## (Player.update, in place of your walk) it holds you where it is, and turns with your look within its arc
func hold(pl: Player, dt: float, cam: Camera3D, time: float) -> void:
	var p := on; var g: Guns = wall.game.guns
	if _fresh:
		_fresh = false
		if cam != null: _v0 = cam.global_transform
	t += dt; var k := hold_k()
	if pl.jump_buf > 0.0:   # (a jump lets go)
		pl.jump_buf = 0.0
		if t > length(): leave(); return
	if is_finite(p.arc):
		var lim := lerpf(maxf(_off0, p.arc), p.arc, k); pl.yaw = p.yaw0 + clampf(wrapf(pl.yaw - p.yaw0, -PI, PI), -lim, lim)
	var off := wrapf(pl.yaw - p.yaw0, -PI, PI); var lo := p.low(off); pl.pitch = clampf(pl.pitch, lerpf(minf(_p0, lo), lo, k), lerpf(maxf(_p0, p.hi), p.hi, k))
	pl.recoil_pitch *= exp(-dt * 9.0); p.yaw = lerp_angle(_gy, pl.yaw, k); p.pitch = lerpf(p.pitch, pl.pitch, k)
	pl.pos = p.spot(pl.yaw); pl.vel = Vector3.ZERO; pl.speed_xz = 0.0; pl.grounded = true; pl.sprinting = false; pl.jump_buf = 0.0; pl.sprint_blend = lerpf(pl.sprint_blend, 0.0, 1.0 - exp(-dt * 8.0)); pl.land_dip *= exp(-dt * 8.0); pl.invuln = maxf(0.0, pl.invuln - dt); pl.since_hurt += dt
	pl._ward_step(dt); var sh := pl.shake; pl.shake *= exp(-dt * 7.0); _turn(p)
	if cam == null: return
	pl.feel_v = pl.feel(dt, time, sh); pl._feel_due = true; var v := p.aim_of(p.yaw, p.pitch) * MgArt.eye(p.kind, g.ads * g.ads * (3.0 - 2.0 * g.ads))
	if p.prone(): v.y = maxf(v.y, DAIS + 0.15)
	cam.position = _v0.origin.lerp(v, k) + (Vector3(0, 0.10 * sin(PI * k), 0) if not p.prone() else Vector3.ZERO); pl.view_at = cam.position; pl._turn(cam, pl.pitch + pl.recoil_pitch * 0.5, pl.yaw, -0.05 * sin(PI * k) if p.prone() else 0.0)

## how far its belt change is (0 to 1; below 0: none)
func change_k() -> float: var g: Guns = wall.game.guns; return (1.0 - g.reload_t / float(g.w().reload)) if on != null and g.reload_t > 0.0 else -1.0
## (each frame, Main._pose_gun) the gun you are at, as you have it. you: your own hands are seen on it (first person); by: _turn's
func pose(dt: float, you: bool, by := Vector2.ZERO) -> void:
	var p := on
	if p == null: return
	var g: Guns = wall.game.guns; _turn(p, by * hold_k())
	MgArt.pose(p.rig, {"since": g.since_shot if g.shot_by == p.id else 9.0, "shots": p.n, "k": change_k(), "mag": int(p.st.mag), "heat": glow(p), "aim": g.ads, "press": g.trigger or g.flash_t > 0.0, "dt": dt, "you": you and hold_k() > 0.55, "flash": g.flash_t / 0.045 if g.flash_t > 0.0 else 0.0})
static func glow(p: Post) -> float: return 0.95 if p.st.hot else pow(float(p.st.heat), 1.7) * 0.85
## where its next shot leaves it (world)
func muzzle() -> Vector3:
	var p := on; var side := (p.n + 1) % p.rig.g.size(); return p.rig.g[side].global_transform * MgArt.muzzle(p.kind)
func fired() -> void: on.n += 1

## (each frame) the ones you are not at cool down; and the way back up from one
func idle(dt: float) -> void:
	off_t += dt
	for p in list:
		if p == on or p.by >= 0: continue
		if float(p.st.heat) > 0.0 or p.st.hot: Guns.cool(p.st, Weapons.EXTRA[p.id], dt)
		if p.rig.heat > 0.0 or float(p.st.heat) > 0.02: MgArt.pose(p.rig, {"heat": glow(p), "dt": dt})
## (협동, CrewHeap: each frame) the others at theirs: each points and fires as he does who is at it, and is his till he lets go. Two at
## one at the same moment: it is the one's who sits further down the room's list
func friends(c: Crew, dt: float) -> void:
	var his := {}
	for f: Friend in c.pals.values():
		var i := f.mount - Crew.AT_POST
		if f.up() and f.flags & Friend.POST != 0 and i >= 0 and i < list.size(): his[i] = f
	for p in list:
		var f: Friend = his.get(p.i)
		if p == on:
			if f == null or f.seat < c.me: continue
			leave()
		if f == null:
			if p.by >= 0: p.by = -1; MgArt.man(p.rig, false)
			continue
		if p.by != f.seat: p.by = f.seat; p.since = 9.0; p.seen = f.fired; MgArt.man(p.rig, true)
		var k := clampi(f.fired - p.seen, 0, 12); p.seen = f.fired; p.n += k; p.since = 0.0 if k > 0 else p.since + dt
		p.yaw = f.yaw; p.pitch = clampf(f.pitch, p.low(wrapf(f.yaw - p.yaw0, -PI, PI)), p.hi); _turn(p)
		p.st.heat = clampf(float(p.st.heat) + k * float(Weapons.EXTRA[p.id].heat_shot) * 0.01 - dt * float(Weapons.EXTRA[p.id].cool) * 0.01 * float(p.since > 0.3), 0.0, 1.0)
		MgArt.pose(p.rig, {"since": p.since, "shots": p.n, "mag": int(p.st.mag), "heat": glow(p), "aim": f.ads, "press": p.since < 0.12, "dt": dt, "you": false, "flash": clampf(1.0 - p.since / 0.045, 0.0, 1.0)})
## ...let go of: so much is left in it
func left_at(i: int, l: Array) -> void:
	if i < 0 or i >= list.size() or list[i] == on: return
	list[i].st.mag = int(l[1]); list[i].st.reserve = int(l[2]); list[i].st.heat = float(l[3])
## where a friend's shot leaves the one he is at
func muzzle_of(p: Post) -> Vector3: return p.rig.g[p.n % p.rig.g.size()].global_transform * MgArt.muzzle(p.kind)

## all of them filled up (between two waves, or a coin used)
func fill() -> void:
	for p in list:
		var W: Dictionary = Weapons.EXTRA[p.id]; p.st.reserve = W.reserve
		if p != on: p.st.mag = W.mag
func cold() -> void:
	for p in list: p.st.heat = 0.0; p.st.hot = false; p.st.hot_t = 0.0; p.st.cool_t = 0.0
