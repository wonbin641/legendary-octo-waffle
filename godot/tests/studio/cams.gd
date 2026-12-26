extends RefCounted
## 촬영소's cameras (1.111.0): where the lens of a shot is and where it looks, frame by frame. studio.gd asks (shoot).
## kinds: eye and third are the game's own cameras (studio.gd). Here:
##   follow  behind or beside the hero, softly: back, side, up; turn (degrees it goes round him meanwhile)
##   hero    round the hero from the front: from (degrees from his front), turn, dist, up
##   orbit   round one of them: on, from (degrees from its front; without it the clearest way round is found), turn, dist, up
##   rail    along points: points, at ("hero" or whom: the points are from there, x to its right, z behind it; else the stage's own)
##   still   stood somewhere: pos and at as rail's (without pos a clear place is found), dist, up
##   path    the way flown by hand in the live mode: keys, each [frame of the fight, x, y, z, yaw, pitch, fov]
## whom (on, look): "hero", "enemy" (whom the bot shoots at), "new" (the nearest sculpted one), "boss", a type ("rhino"), or a place [x, y, z].
## rail may look at a list of places too. All: fov (a number, or [first, last]), slow, dof, shake (1), hud, ease (false: no slow start and stop),
## raise (metres above its middle that is looked at).
const STEP := 1.0 / 60.0
var studio; var main; var lens: Camera3D
var who = null; var point := Vector3.ZERO; var glide := Vector3.ZERO; var origin := Transform3D.IDENTITY; var ang := 0.0; var yaw := 0.0
var aside := Vector2.ZERO; var aside_to := Vector2.ZERO; var pull := 1.0; var aim := Vector3.FORWARD; var clock := 0.0; var curve: Curve3D; var looks: Curve3D; var dist := 4.0; var noise := FastNoiseLite.new()

static func v(a) -> Vector3: return Vector3(a[0], a[1], a[2])
## a way for the camera through these points, without corners (a point given to Curve3D without its two handles is one)
static func rail(p: Array) -> Curve3D:
	var c := Curve3D.new()
	for i in p.size(): var h: Vector3 = (p[mini(i + 1, p.size() - 1)] - p[maxi(i - 1, 0)]) / 6.0; c.add_point(p[i], -h, h)
	return c

static func sculpted(e) -> bool: return e.el != null or e.art != null or e.zb != null or e.big != null or e.toy
func me() -> Vector3: return main.game.rm.me.pos if main.game.rm != null and main.game.rm.me != null else main.player.pos

func rival():   # stage 6: the nearest living one of theirs
	var best = null; var bd := INF
	for f in main.game.rm.all:
		if f.team != "us" and f.alive and f.pos.distance_to(me()) < bd: bd = f.pos.distance_to(me()); best = f
	return best

func find(what: String):
	if what == "hero": return null
	if what == "enemy" or main.game.rm != null and what in ["new", "boss"]: return studio.cur if studio.cur != null else nearest(func(_e): return true)
	if what == "new": return nearest(sculpted)
	if what == "boss":
		var b = nearest(func(e): return e.boss)
		return b if b != null else main.game.mid
	if main.game.rm != null:
		for f in main.game.rm.all:
			if f.race == what and f.alive and not f.me: return f
		return studio.cur
	return nearest(func(e): return e.type == what or e.look == what)

func nearest(ok: Callable):
	var best = null; var bd := INF
	for e in main.enemies.list:
		var d: float = e.pos.distance_to(me())
		if e.alive and not e.sealed and not e.caged and d < bd and ok.call(e): bd = d; best = e
	return best

func middle(e) -> Vector3:
	if e == null: return me() + Vector3(0, 1.25, 0)
	if e is Realm.Fighter: return e.feet_mid()
	if e.fly: return Vector3(e.pos)
	if e.downed or not e.alive: return Vector3(e.pos.x, e.pos.y + minf(e.H * 0.6, 0.7), e.pos.z)
	return Vector3(e.pos.x, e.pos.y + e.H * 0.6, e.pos.z)
func size(e) -> float: return 1.8 if e == null else maxf(e.H, e.R * 2.0)
func front(e) -> float: return main.player.yaw + PI if e == null else float(e.yaw)   # (theirs is the way they face, +z; yours the way you look, -z)
func room(e) -> float: return 1.2 if e == null else maxf(1.2, maxf(e.R + 0.6, e.H * 0.55))

## whether something stands between: a wall, one of them, or one of them right before the glass
func hidden(from: Vector3) -> bool: return blocked(from, point)
func blocked(from: Vector3, to: Vector3) -> bool:
	var d := from.distance_to(to)
	if d < 0.3: return true
	if who != null and main.v3.on and _within(from, me(), 0.75, 2.0): return true   # (the hero himself)
	if who != null and not (who is Realm.Fighter) and not who.fly and _within(from, who.pos, who.R + 0.25, who.H): return true
	var dir := (to - from) / d; var stop := room(who)
	if not Phys.line_of_sight(from, to - dir * minf(stop * 0.5, d * 0.5)): return true
	if main.game.rm == null:
		if main.enemies.sight(from, dir, d) < d - stop: return true
		for e in main.enemies.list:
			if e != who and e.alive and not e.ridden and absf(e.pos.y + e.H * 0.5 - from.y) < e.H * 0.5 + 0.4 and Vector2(e.pos.x - from.x, e.pos.z - from.z).length() < e.R + 0.55: return true
	else:
		for f in main.game.rm.all:
			if not f.alive or f == who or (f.me and who == null): continue
			if _within(from, f.pos, 0.95, f.H + 0.3): return true
			var m: Vector3 = f.feet_mid(); var t := clampf((m - from).dot(dir), 0.0, d - 0.6); var q := from + dir * t - m
			if Vector2(q.x, q.z).length() < 0.4 and absf(q.y) < f.H * 0.55: return true
	return false

static func _within(p: Vector3, foot: Vector3, r: float, h: float) -> bool: return Vector2(p.x - foot.x, p.z - foot.z).length() < r and p.y > foot.y - 0.1 and p.y < foot.y + h

func around(c: Vector3, a: float, d: float, up: float) -> Vector3: return c + Vector3(sin(a) * d, up, cos(a) * d)

## between the points flown through, each at its own frame, without corners: [x, y, z, yaw, pitch, fov]
static func along(keys: Array, f: float) -> Array:
	var i := 0
	while i < keys.size() - 2 and f >= float(keys[i + 1][0]): i += 1
	var a: Array = keys[i]; var b: Array = keys[mini(i + 1, keys.size() - 1)]; var p: Array = keys[maxi(i - 1, 0)]; var q: Array = keys[mini(i + 2, keys.size() - 1)]
	var span := maxf(float(b[0]) - float(a[0]), 1.0); var w := clampf((f - float(a[0])) / span, 0.0, 1.0); var out: Array = []
	for j in range(1, 7):
		var m0 := 0.0 if i == 0 else (float(b[j]) - float(p[j])) / maxf(float(b[0]) - float(p[0]), 1.0) * span; var m1 := 0.0 if i + 2 >= keys.size() else (float(q[j]) - float(a[j])) / maxf(float(q[0]) - float(a[0]), 1.0) * span
		var w2 := w * w; var w3 := w2 * w; out.push_back((2.0 * w3 - 3.0 * w2 + 1.0) * float(a[j]) + (w3 - 2.0 * w2 + w) * m0 + (3.0 * w2 - 2.0 * w3) * float(b[j]) + (w3 - w2) * m1)
	return out
func fly(keys: Array, f: float) -> void:
	var q := along(keys, f); lens.position = v(q); lens.rotation = Vector3(q[4], q[3], 0.0); lens.fov = q[5]; lens.attributes = null

func shoot(s: Dictionary, k: float, cut: bool) -> void:
	if s.kind == "path": fly(s.keys, float(studio.gf - 1)); return
	var kind: String = s.kind; var target = s.get("on", s.get("look", "hero" if kind in ["hero", "follow"] else "enemy")); var w := k if s.get("ease", true) == false else smoothstep(0.0, 1.0, k)
	if cut: _begin(s, kind, target)
	clock += STEP
	if not (target is Array):
		if kind in ["rail", "still"] and target == "enemy" and studio.cur != null and studio.cur.alive: who = studio.cur   # (it goes from one to the next with the fight; the others stay with whom they began with)
		glide = glide.lerp(middle(who) + Vector3(0, float(s.get("raise", 0.0)), 0), 1.0 - exp(-STEP * (9.0 if kind in ["follow", "hero"] else 5.0) * maxf(Engine.time_scale, 0.3))); point = glide
	elif looks != null: point = looks.sample_baked(w * looks.get_baked_length(), true)
	var turn := deg_to_rad(float(s.get("turn", {"hero": 80.0, "orbit": 100.0}.get(kind, 0.0)))); var at := lens.position; var up := float(s.get("up", 0.0)); var ahead := point
	match kind:
		"hero", "orbit": at = around(point, ang + turn * w, dist, up)
		"follow":
			yaw = lerp_angle(yaw, main.player.yaw, 1.0 - exp(-STEP * 2.6 * Engine.time_scale)); var a := yaw + turn * w
			var f := Vector3(-sin(a), 0, -cos(a)); var r := Vector3(-f.z, 0, f.x)
			at = point - f * float(s.get("back", 3.2)) + r * float(s.get("side", 0.8)) + Vector3(0, float(s.get("up", 1.7)) - 1.25, 0); ahead = point + f * float(s.get("ahead", 5.0)) + Vector3(0, 0.2, 0)
		"rail": at = curve.sample_baked(w * curve.get_baked_length(), true)
		"still": at = origin.origin
		_: push_error("SCRIPT ERROR no such camera: " + kind)
	if kind != "rail" and s.get("dodge", true): at = _clear(at, cut)
	if _tight(at):
		var a := at
		for i in 14:
			a = a.lerp(point, 0.12)
			if not _tight(a): at = a; break
	lens.position = at if cut or kind != "still" else lens.position.lerp(at, 0.12)
	# the head: never quite still, and never snatched round
	var go := (ahead - lens.position).normalized(); aim = go if cut else _toward(aim, go, deg_to_rad(1.7))
	var hand := float(s.get("shake", 1.0)); var t := clock * 60.0; var j := Vector2(noise.get_noise_2d(t, 0.0), noise.get_noise_2d(t, 90.0)) * deg_to_rad(0.55) * hand
	var b := Basis.looking_at(aim, Vector3.UP if absf(aim.y) < 0.99 else Vector3.BACK); lens.basis = b * Basis.from_euler(Vector3(j.x, j.y, noise.get_noise_2d(t, 200.0) * 0.006 * hand))
	var fv = s.get("fov", {"follow": 55.0, "rail": 50.0}.get(kind, 42.0)); lens.fov = lerpf(float(fv[0]), float(fv[1]), w) if fv is Array else float(fv)
	if s.get("dof", false):   # (Picture hands the camera's own attributes on to the one that draws)
		if lens.attributes == null: lens.attributes = CameraAttributesPractical.new()
		var c := lens.attributes as CameraAttributesPractical; c.dof_blur_far_enabled = true; c.dof_blur_far_distance = lens.position.distance_to(point) + maxf(1.5, size(who)); c.dof_blur_far_transition = 6.0; c.dof_blur_amount = 0.1
	else: lens.attributes = null

static func _toward(a: Vector3, b: Vector3, most: float) -> Vector3:
	var g := a.angle_to(b)
	if g < 0.00001: return b
	return a.slerp(b, minf(1.0, minf(0.35, most / g))).normalized()

func _tight(p: Vector3) -> bool:   # (a wall within a hand of the glass, or the ground)
	var c := lens.position; lens.position = p; var r: bool = studio._cam_in_wall(lens); lens.position = c
	return r or Phys.collide_at(p.x, p.y - 0.15, p.z, 0.15, 0.3) != null

func _begin(s: Dictionary, kind: String, target) -> void:
	who = null if target is Array else find(str(target)); looks = null; pull = 1.0; aside = Vector2.ZERO; aside_to = Vector2.ZERO; yaw = main.player.yaw; noise.seed = 7 + studio.now; noise.frequency = 0.012; noise.fractal_octaves = 2
	if target is Array:
		var p: Array = target if target[0] is Array else [target, target]
		looks = rail(p.map(func(q): return v(q))) if target[0] is Array else null; point = v(p[0]); glide = point
	else: glide = middle(who) + Vector3(0, float(s.get("raise", 0.0)), 0); point = glide
	dist = float(s.get("dist", 3.0 if kind == "hero" else maxf(size(who) * 2.1, 3.0)))
	var base := Transform3D.IDENTITY
	if s.has("at"): var a = find(str(s.at)); base = Transform3D(Basis(Vector3.UP, front(a) + PI), a.pos if a != null else me())
	if s.has("points"): curve = rail((s.points as Array).map(func(q): return base * v(q)))
	elif kind == "rail": curve = rail([Vector3(-40, 14, 46), Vector3(-18, 9, 30), Vector3(6, 5, 22), Vector3(24, 3, 6)])   # (stage 1's)
	var turn := deg_to_rad(float(s.get("turn", 80.0 if kind == "hero" else 100.0 if kind == "orbit" else 0.0))); var up := float(s.get("up", 0.15 if kind == "hero" else 0.0))
	if s.has("pos"): origin.origin = base * v(s.pos)
	elif s.has("from") or kind == "hero": ang = front(who) + deg_to_rad(float(s.get("from", -50.0))); origin.origin = around(point, ang, dist, up)
	else:   # the clearest of the ways round, from before it rather than from behind
		var best := -INF
		for i in 24:
			var a := front(who) + TAU * i / 24.0; var good := -0.6 * absf(wrapf(a + turn * 0.5 - front(who), -PI, PI))
			for j in 6:
				var p := around(point, a + turn * j / 5.0, dist, up); good -= (4.0 if blocked(p, point) else 0.0) + (4.0 if _tight(p) else 0.0)
				if turn == 0.0: good *= 6.0; break
			if good > best: best = good; ang = a
		origin.origin = around(point, ang, dist, up)

## from there as it is, or round a little, or from higher up, till nothing is between; nearer when a wall is there
func _clear(at: Vector3, cut: bool) -> Vector3:
	var arm := at - point; var put := func(o: Vector2) -> Vector3: return point + (arm.rotated(Vector3.UP, o.x) + Vector3(0, o.y * arm.length(), 0)).normalized() * arm.length()
	var bad := func(o: Vector2) -> bool: var p: Vector3 = put.call(o); return blocked(p, point) or _tight(p)
	if bad.call(aside_to) or (aside_to != Vector2.ZERO and Engine.get_process_frames() % 20 == 0):
		var best := Vector2.INF
		for y: float in [0.0, 0.25, 0.55, 1.0]:
			for x: float in [0.0, 0.3, -0.3, 0.6, -0.6, 1.0, -1.0, 1.6, -1.6]:
				var o := Vector2(x, y)
				if (not best.is_finite() or o.distance_to(aside) < best.distance_to(aside)) and not bad.call(o): best = o
		if best.is_finite(): aside_to = best
	aside = aside_to if cut else aside.lerp(aside_to, 1.0 - exp(-STEP * 4.0))
	var p: Vector3 = put.call(aside); var free := 1.0; var stop := minf(0.35, (0.5 if who == null else 0.8) / arm.length())
	for i in range(1, 25):   # (as far out as it is open)
		var f := i / 24.0
		if f > stop and (not Phys.line_of_sight(point, point.lerp(p, f)) or _tight(point.lerp(p, f))): free = maxf(stop, (i - 1.5) / 24.0); break
	if who != null and not (who is Realm.Fighter): free = maxf(free, minf(1.0, (who.R + 0.6) / arm.length()))
	pull = free if cut or free < pull else lerpf(pull, free, 1.0 - exp(-STEP * 1.6))
	return point.lerp(p, pull)
