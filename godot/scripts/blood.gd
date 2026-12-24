class_name Blood
extends Node3D
## (1.99.0) what an animal bleeds when it is hit: the owner's "동물들이 맞으면 피 튀기는것도 만들어" (C-9). Every beast of 3, 3-1
## and 3-2, whatever hits it: your shots and blows, another beast's teeth, a blast, a landing on its back.
##   In the air: a burst of it torn out where the shot went in (seen end on a ring of fingers flung out all round, from the
## side a fan), drops thrown back the way the shot came and, off a body it goes through, out behind it, a red mist. Each
## drop falls as a thing thrown falls and comes down where it should: on the ground, a crate, a wall behind it.
##   Where they come down: splashes, the longer the flatter the drop came in; wet and bright at first, then dark and dull as
## they dry (quicker on the savanna's dust than on the laboratory's tiles), then gone. One that was hit goes on dripping
## for a while, a trail behind it; under one that has died a pool spreads.
##   On the hide: a wound where the shot went in and blood running down from it. The sculpted ones (ZebraArt, RhinoArt, LionArt)
## carry theirs in their own shader (WOUND_GLSL, Wounds); on the others a patch is cut from the body's own triangles round
## the hole, so it lies on it however the leg or the head it is on moves.
##   A shot is written down as it lands and all of it let go in update(), after the frame's fight is done: nothing here is
## read by the fight, draws on its random numbers or asks anything of Phys while someone else is asking. What flies and
## what lies is a row of numbers in a picture (as FxLayer has them): the shader works out where each drop is by the clock,
## so nothing is moved from here, however much is in the air: two draws in all.

const G := 9.8
const K := 0.55                    # how the air slows a drop (a second)
const FLY := [256, 96]             # drops and bursts in the air at once: on a computer, on a phone (the oldest gives way)
const POOLS := [12, 6]             # marks on the ground: pools under the dead,
const SPLATS := [156, 58]          # what the hits threw,
const DRIPS := [80, 28]            # and what the wounded let fall
const POOL_T := 36.0; const SPLAT_T := 26.0; const DRIP_T := 18.0   # how long each lies there
const FRAME := 72                  # drops let go in one frame at most (a shotgun's pellets, a blast among a herd)
const TRAIL_T := 12.0              # how long one that was hit goes on dripping
const PATCHES := [5, 3]            # wounds on a body that is not a sculpted one, at once
const PATCH_R := 34.0              # none further off than this
const WOUNDS := 6                  # (a sculpted one's)

var en = null                      # (Enemies)
var fx = null
var rng := RandomNumberGenerator.new()   # its own
var now := 0.0
var air: Sheet = null; var ground: Sheet = null
var wet := AABB()                  # (3-1's waterhole: nothing lies on the water)
var hide_mat: ShaderMaterial = null
var due: Array = []                # this frame's hits: [foe, where from its feet, which way, the head, how hard, how thick it is there]
var hurt := {}                     # foe -> [drips until, next drip, where the last one fell]
var fallen: Array = []             # [foe, when it died]
var skin := {}                     # foe -> [[its patches], when the next may come, how many it has had]
var let_go := 0                    # drops let go this frame
var flat := true                   # (the laboratory: all that stands there is as square as Phys has it. Not the savanna's rocks, mounds and trees)
var high := {}                     # marks on top of something -> where (a crate can be broken from under them)
var _look := 0.0
var _air_i := 0; var _pool_i := 0; var _splat_i := 0; var _drip_i := 0
var _side := 0                     # (0: a computer's numbers, 1: a phone's)
var _wall := Vector3.ZERO; var _wall_n := Vector3.ZERO   # a wall close behind what was hit

## whether it is one that bleeds
static func of(e) -> bool: return e.animal and not e.robot and not e.toy

func _init(enemies, fx_) -> void:
	name = "Blood"; en = enemies; fx = fx_; rng.seed = 19990

func ready_made() -> void:
	if air != null: return
	_side = 1 if en != null and en.phone else 0
	air = Sheet.new(FLY[_side], AIR, self); ground = Sheet.new(int(POOLS[_side]) + int(SPLATS[_side]) + int(DRIPS[_side]), GROUND, self)
	hide_mat = ShaderMaterial.new(); hide_mat.shader = _sh(HIDE); hide_mat.set_shader_parameter("noise_tex", RaceArt.noise_tex())

## as a stage begins: what is under foot (clean tiles, or dust that drinks it), its water
func stage(lab: bool, water = null) -> void:
	ready_made(); flat = lab; ground.mat.set_shader_parameter("soak", 0.15 if lab else 1.0)
	wet = AABB() if water == null else AABB(Vector3(float(water.x) - float(water.r), -1.0, float(water.z) - float(water.r)), Vector3(float(water.r) * 2.0, 2.0, float(water.r) * 2.0))

## its shaders made ready before the first shot: both sheets drawn, empty, for a few frames, and a speck of a patch
func warm() -> Array:
	ready_made(); air.until = maxf(air.until, now + 0.12); ground.until = maxf(ground.until, now + 0.12)   # (shown a few frames with nothing in them)
	for q: Sheet in [air, ground]: q.mi.custom_aabb = AABB(Vector3.ONE * -2000.0, Vector3.ONE * 4000.0)
	var m := MeshInstance3D.new(); m.material_override = hide_mat; m.mesh = _patch_mesh(PackedVector3Array([Vector3.ZERO, Vector3.RIGHT, Vector3.UP]), PackedVector3Array([Vector3.BACK, Vector3.BACK, Vector3.BACK]), PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]), PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]), PackedColorArray([Color.WHITE, Color.WHITE, Color.WHITE]))
	var l := RhinoArt.tiny([[m.mesh, m, 1]]); m.free(); return l

func clear() -> void:
	due.clear(); hurt.clear(); fallen.clear(); skin.clear(); high.clear(); let_go = 0
	if air != null: air.clear(); ground.clear()

## drops and bursts in the air, marks on the ground
func live() -> Vector2i: return Vector2i(air.alive(now), ground.alive(now)) if air != null else Vector2i.ZERO

# ---------------- told by the fight ----------------
## one is hit (Enemies.damage): where, which way it came, whether in the head, how hard
func hit(e, at: Vector3, dir: Vector3, weak: bool, dmg: float) -> void:
	if due.size() >= 48: return
	var part: Dictionary = e.hit_part if e.hit_at == Engine.get_process_frames() else {}
	due.push_back([e, at - e.pos, dir, weak, dmg, float(part.r) * 1.7 * e.scale if part.has("r") else e.R * 1.2])
## one has died (Enemies.kill)
func fell(e) -> void: fallen.push_back([e, now])

# ---------------- each frame ----------------
func update(dt: float) -> void:
	now += dt; let_go = 0
	if air == null: return
	for q: Array in due: _spurt(q)
	due.clear()
	if not hurt.is_empty(): _trails()
	for i in range(fallen.size() - 1, -1, -1):
		var f: Array = fallen[i]
		if now - float(f[1]) > 1.05: _pool(f[0]); fallen.remove_at(i)
	if not high.is_empty() and now > _look:
		_look = now + 0.3
		for j: int in high.keys():
			var p: Vector3 = high[j]
			if ground.gone[j] < now: high.erase(j)
			elif absf(_under(p.x, p.z, p.y) - p.y) > 0.05: ground.drop(j); high.erase(j)
	air.show(now); ground.show(now)
	if not skin.is_empty(): hide_mat.set_shader_parameter("now", now)

## a hit's blood
func _spurt(q: Array) -> void:
	var e = q[0]; var d: Vector3 = q[2]; var weak: bool = q[3]; var dmg: float = q[4]; var thick: float = q[5]
	if e.g == null or not is_instance_valid(e.g): return
	d = d.normalized() if d.length_squared() > 0.01 else Vector3.DOWN
	var at: Vector3 = e.pos + (q[1] as Vector3); var cam: Camera3D = en.seer(); var far := 9.0; var lens := 1.0
	if cam != null and cam.is_inside_tree(): far = cam.global_position.distance_to(at); lens = tan(deg_to_rad(cam.fov * 0.5)) / 0.7673
	if e.art == null and e.g.visible: at = _on_hide(e, at, d, dmg, far)
	hurt[e] = [now + TRAIL_T, now + rng.randf_range(0.15, 0.4), Vector3(1e9, 0, 0)]
	if let_go >= FRAME: return
	var big := clampf(sqrt(dmg / 40.0), 0.6, 1.8) * (1.3 if weak else 1.0)          # how much of it
	var wide := clampf(far * lens / 6.0, 1.0, 2.4)                                   # (further off all of it a little bigger, or it would not be seen)
	var go: Vector3 = e.go; var phone := _side == 1
	# through it and out behind, unless it is too big a beast for that
	var out := at + d * thick; var through := thick < 1.25
	_wall_n = Vector3.ZERO
	if through and far < 45.0:
		var keep := [Phys.rh_t, Phys.rh_n, Phys.rh_box]
		if flat and Phys.raycast_static(out, d, 3.4) and absf(Phys.rh_n.y) < 0.5 and Phys.rh_box.kind == "concrete": _wall = out + d * Phys.rh_t; _wall_n = Phys.rh_n   # (the laboratory's own walls: not a cage's glass, which falls open, nor a round tank)
		Phys.rh_t = keep[0]; Phys.rh_n = keep[1]; Phys.rh_box = keep[2]
	_burst(at - d * 0.02, -d, 0.31 * big * wide, rng.randf_range(0.26, 0.34), go)
	if through and far < 60.0: _burst(out, d, 0.36 * big * wide, rng.randf_range(0.28, 0.38), go)
	var n := mini(int(round((9.0 if phone else 19.0) * big * (0.6 if far > 40.0 else 1.0))), FRAME - let_go); let_go += n
	for i in n:
		var back := not through or i % 5 < 2   # two in five the way the shot came from
		var u := -d if back else d; var s := 0.8 if back else 0.45
		var v := (u + Vector3(rng.randfn(0.0, s), rng.randfn(0.12, s * 0.8), rng.randfn(0.0, s))).normalized() * rng.randf_range(0.8, 3.4 if back else 6.6) * (0.75 + 0.3 * big)
		v.y += rng.randf_range(0.1, 1.5)
		_drop(at - d * 0.03 if back else out, v + go, rng.randf_range(0.008, 0.022) * (0.8 + 0.2 * wide), i % 2 == 0)
	# and out of the wound for a moment more: a string of drops, each let go a little later and slower than the one before
	var jets := mini(5 if phone else 10, FRAME - let_go) if far < 40.0 else 0; let_go += jets
	var jd := (-d * 0.8 + Vector3(rng.randfn(0.0, 0.35), rng.randf_range(0.3, 0.95), rng.randfn(0.0, 0.35))).normalized() * (0.8 + 0.3 * big)
	for i in jets:
		var f := float(i) / jets; var late := 0.02 + 0.26 * f
		_drop(at - d * 0.03 + go * late, jd * (3.5 - 2.4 * f) + Vector3(rng.randfn(0.0, 0.13), rng.randfn(0.0, 0.13), rng.randfn(0.0, 0.13)) + go, rng.randf_range(0.009, 0.019) * (0.8 + 0.2 * wide), i % 3 == 0, false, late)
	if fx != null:   # the mist
		for i in (1 if phone else 2):
			var side := -d if i == 0 or not through else d; var from := at if i == 0 or not through else out
			fx.dust(from + side * 0.05, side * rng.randf_range(0.5, 1.1) + go + Vector3(0, 0.15, 0), rng.randf_range(0.3, 0.45), 0.1 * wide, 0.34 * big * wide, Color(0.34, 0.018, 0.012, 0.42), rng.randf() * TAU, 0.5, 3.2)

## those that were hit drip as they go: one drop every so far, or every so long standing
func _trails() -> void:
	for e in hurt.keys():
		var h: Array = hurt[e]
		if now > float(h[0]) or not e.alive or not is_instance_valid(e.g): hurt.erase(e); continue
		if now < float(h[1]): continue
		var p: Vector3 = e.pos
		if p.distance_to(h[2]) < 0.75 and now < float(h[1]) + 0.55: continue
		h[2] = p; h[1] = now + 0.11
		if not e.g.visible or e.dist > 55.0: continue
		var c := cos(e.yaw); var s := sin(e.yaw); var x: float = rng.randf_range(-0.6, 0.6) * e.R; var z: float = rng.randf_range(-0.7, 0.9) * e.R
		_drop(p + Vector3(x * c + z * s, e.H * rng.randf_range(0.35, 0.6), -x * s + z * c), e.go * 0.8 + Vector3(rng.randf_range(-0.2, 0.2), 0.0, rng.randf_range(-0.2, 0.2)), rng.randf_range(0.007, 0.012), true, true)

## under one that has died: a pool, from where it lies
func _pool(e) -> void:
	if e.g == null or not is_instance_valid(e.g) or e.vanish: return
	var c := cos(e.yaw); var s := sin(e.yaw); var x := 0.0; var z := 0.0; var big: float = clampf(e.R * 1.15, 0.5, 2.4)
	if e.art != null: x = -e.art.side * 0.3 * e.scale; z = 0.1
	else: z = e.fall_dir * e.H * 0.45
	var at := Vector3(e.pos.x + x * c + z * s, 0.0, e.pos.z - x * s + z * c); at.y = _under(at.x, at.z, e.pos.y + 0.3)
	if at.y == INF: at.y = Phys.floor_y(at.x, at.z)
	var i := _pool_i; _pool_i = (_pool_i + 1) % int(POOLS[_side])
	_mark(i, at, 0, now, rng.randf() * TAU, big, 1.0 + rng.randf() * 0.25, 2.0, 5.5, POOL_T)

# ---------------- in the air ----------------
## where a drop let go at o with velocity v is t seconds on (as AIR has it)
static func along(o: Vector3, v: Vector3, t: float) -> Vector3:
	var f := (1.0 - exp(-K * t)) / K; return Vector3(o.x + v.x * f, o.y + (v.y + G / K) * f - G / K * t, o.z + v.z * f)
## when it has come down to height y
static func down_to(o: Vector3, v: Vector3, y: float) -> float:
	var t := (v.y + sqrt(maxf(0.0, v.y * v.y + 2.0 * G * (o.y - y)))) / G
	for i in 3:
		var ek := exp(-K * t); var vy := (v.y + G / K) * ek - G / K
		if absf(vy) < 0.05: break
		t = maxf(0.0, t - (o.y + (v.y + G / K) * (1.0 - ek) / K - G / K * t - y) / vy)
	return t

## what lies under a place: how high (INF: something round, as a rock or a tree: nothing lies on that where Phys has its top)
func _under(x: float, z: float, y: float) -> float:
	var h: float = Phys.floor_y(x, z); var ok := true
	for b in Phys.query_near(x, z, x, z):
		if x <= b.minx or x >= b.maxx or z <= b.minz or z >= b.maxz or b.maxy > y + 0.06 or b.maxy <= h or b.grate: continue
		h = b.maxy; ok = flat or b.ref != null   # (a crate)
	return h if ok else INF

## one drop, let go so much later, and (mark) the splash where it comes down
func _drop(o: Vector3, v: Vector3, r: float, mark: bool, drip := false, late := 0.0) -> void:
	var y: float = Phys.floor_y(o.x, o.z); var t := down_to(o, v, y); var p := along(o, v, t)
	var y2 := _under(p.x, p.z, o.y)
	if y2 == INF: mark = false; y2 = y
	elif absf(y2 - y) > 0.01:
		t = down_to(o, v, y2); p = along(o, v, t)
		if _under(p.x, p.z, o.y) != y2: mark = false   # (past its edge: it runs down the side)
	p.y = y2; var n := 0
	if _wall_n != Vector3.ZERO and not drip:   # (a wall in its way)
		var on := v.dot(_wall_n)
		if on < -0.2:
			var f := (o - _wall).dot(_wall_n) / -on
			if f >= 0.0 and f * K < 0.98:
				var tw := -log(1.0 - f * K) / K
				if tw < t: t = tw; p = along(o, v, t); n = (1 if _wall_n.x > 0.5 else 2) if absf(_wall_n.x) > 0.5 else (3 if _wall_n.z > 0.5 else 4)
	if t > 3.0: return
	var i := _air_i; _air_i = (_air_i + 1) % air.cap
	air.put(i, Color(o.x, o.y, o.z, now + late), Color(v.x, v.y, v.z, t), Color(r, 0.0, rng.randf(), 0.0), Color(0, 0, 0, 0), now + late + t, o, 6.0)
	if not mark: return
	var ek := exp(-K * t); var vy := absf((v.y + G / K) * ek - G / K); var vh := Vector2(v.x, v.z).length() * ek
	var long := clampf(1.0 + 0.4 * vh / maxf(vy, 0.6), 1.0, 2.4) if n == 0 else rng.randf_range(1.0, 1.5); var turn := atan2(v.x, v.z) if n == 0 else PI + rng.randf_range(-0.4, 0.4)
	var j: int
	if drip: j = int(POOLS[_side]) + int(SPLATS[_side]) + _drip_i; _drip_i = (_drip_i + 1) % int(DRIPS[_side])
	else: j = int(POOLS[_side]) + _splat_i; _splat_i = (_splat_i + 1) % int(SPLATS[_side])
	_mark(j, p, n, now + late + t, turn, r * (5.0 if drip else rng.randf_range(7.0, 11.5)), long, 1.0 if drip else 0.0, 0.0, (DRIP_T if drip else SPLAT_T) * rng.randf_range(0.85, 1.1))

## the burst where it is torn out, flung the way d
func _burst(at: Vector3, d: Vector3, r: float, life: float, go: Vector3) -> void:
	var i := _air_i; _air_i = (_air_i + 1) % air.cap
	air.put(i, Color(at.x, at.y, at.z, now), Color(d.x, d.y, d.z, life), Color(r, 1.0, rng.randf(), 0.0), Color(go.x, go.y, go.z, 0.0), now + life, at, 2.0)

# ---------------- on the ground ----------------
## a mark: which face it lies on (0 the ground; 1..4 a wall facing +x, -x, +z, -z), from when, turned how, how wide and how
## long for that, what (0 a splash, 1 a drip, 2 a pool), spreading for how long, there for how long
func _mark(j: int, p: Vector3, face: int, from: float, turn: float, r: float, long: float, kind: float, spread: float, life: float) -> void:
	if face == 0 and wet.size.x > 0.0 and Vector2(p.x - wet.get_center().x, p.z - wet.get_center().z).length() < wet.size.x * 0.5: return
	if face == 0 and p.y > 0.05: high[j] = p
	else: high.erase(j)
	ground.put(j, Color(p.x, p.y, p.z, from), Color(face, turn, r, life), Color(long, kind, rng.randf(), spread), Color(0, 0, 0, 0), from + life, p, r * long + 0.2)

# ---------------- on the hide of those not sculpted ----------------
## where the shot's line meets the body as it is drawn, and a wound there
func _on_hide(e, at: Vector3, d: Vector3, dmg: float, far: float) -> Vector3:
	var best := INF; var on: MeshInstance3D = null; var hp := Vector3.ZERO; var hn := Vector3.ZERO; var o := at - d * 1.6
	for m in ([e.far] if e.is_far and e.far != null else en.body_of(e)):
		if not is_instance_valid(m) or (m == e.far and not e.is_far) or not (m.mesh is ArrayMesh): continue
		var x: Transform3D = m.global_transform; var inv := x.affine_inverse(); var h: Dictionary = _solid(m.mesh).intersect_ray(inv * o, (inv.basis * d).normalized())
		if h.is_empty(): continue
		var t := (x * (h.position as Vector3) - o).dot(d)
		if t > 0.0 and t < best and t < 1.6 + e.R * 2.0 + 1.0: best = t; on = m; hp = h.position; hn = h.normal
	if on == null: return at
	if not e.is_far and far < PATCH_R: _patch(e, on, hp, hn, d, dmg)
	return o + d * best
static func _solid(m: Mesh) -> TriangleMesh:
	if not m.has_meta("solid"): m.set_meta("solid", m.generate_triangle_mesh())
	return m.get_meta("solid")

func _patch(e, on: MeshInstance3D, p: Vector3, n: Vector3, d: Vector3, dmg: float) -> void:
	if not skin.has(e): skin[e] = [[], 0.0, 0]
	var S: Array = skin[e]; var L: Array = S[0]
	if now < float(S[1]): return
	S[1] = now + (0.0 if L.size() < int(PATCHES[_side]) else 0.4); S[2] = int(S[2]) + 1
	var inv := on.global_transform.basis.inverse(); var up := (inv * Vector3.UP).normalized(); var k := 1.0 / maxf(0.01, on.global_transform.basis.get_scale().x)
	if n.dot(inv * d) > 0.0: n = -n
	var mesh := cut(on.mesh, p, n, up, clampf(0.026 + 0.0005 * dmg, 0.03, 0.06) * k * clampf(sqrt(e.scale) * (0.75 + 0.35 * e.R), 0.8, 2.2), now, rng.randf())
	if mesh == null: return
	var mi: MeshInstance3D = null
	if L.size() >= int(PATCHES[_side]):
		mi = L.pop_front()
		if not is_instance_valid(mi): mi = null
		elif mi.get_parent() != on: mi.get_parent().remove_child(mi); on.add_child(mi)
	if mi == null: mi = MeshInstance3D.new(); mi.name = "Wound"; mi.material_override = hide_mat; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; on.add_child(mi)
	mi.mesh = mesh; mi.layers = on.layers; L.push_back(mi)
	if skin.size() > 24:   # (those long gone let go of)
		for q in skin.keys():
			if not q.alive: skin.erase(q)

## the body's own triangles round a wound at p (its face's normal n, up), as a mesh: how far across and down from the hole
## each corner is (UV, m), when it was made and its own number (UV2), how wide (COLOR.r x 0.25)
static func cut(m: Mesh, p: Vector3, n: Vector3, up: Vector3, r: float, at: float, own: float) -> ArrayMesh:
	var side := up.cross(n)
	side = side.normalized() if side.length_squared() > 1e-4 else n.cross(Vector3.RIGHT).normalized()
	var dn := n.cross(side).normalized()
	if dn.dot(up) > 0.0: dn = -dn; side = -side
	var F := _solid(m).get_faces(); var run := r * 9.0; var c := p + dn * run * 0.42; var R := maxf(run * 0.6, r * 2.4)
	var vx := PackedVector3Array(); var ns := PackedVector3Array(); var uv := PackedVector2Array(); var uv2 := PackedVector2Array(); var col := PackedColorArray()
	var x0 := c.x - R; var x1 := c.x + R; var y0 := c.y - R; var y1 := c.y + R; var z0 := c.z - R; var z1 := c.z + R
	for i in range(0, F.size(), 3):
		var a := F[i]
		var b := F[i + 1]; var q := F[i + 2]
		if (a.x < x0 and b.x < x0 and q.x < x0) or (a.x > x1 and b.x > x1 and q.x > x1) or (a.y < y0 and b.y < y0 and q.y < y0) or (a.y > y1 and b.y > y1 and q.y > y1) or (a.z < z0 and b.z < z0 and q.z < z0) or (a.z > z1 and b.z > z1 and q.z > z1): continue
		var fn := (q - a).cross(b - a).normalized()
		if fn.dot(n) < 0.12: continue   # (not what faces away: the far side of a leg)
		for w: Vector3 in [a, b, q]: vx.push_back(w); ns.push_back(fn); uv.push_back(Vector2((w - p).dot(side), (w - p).dot(dn))); uv2.push_back(Vector2(at, own)); col.push_back(Color(r * 4.0, 0, 0))
	return null if vx.is_empty() else _patch_mesh(vx, ns, uv, uv2, col)
static func _patch_mesh(vx: PackedVector3Array, ns: PackedVector3Array, uv: PackedVector2Array, uv2: PackedVector2Array, col: PackedColorArray) -> ArrayMesh:
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = vx; arr[Mesh.ARRAY_NORMAL] = ns; arr[Mesh.ARRAY_TEX_UV] = uv; arr[Mesh.ARRAY_TEX_UV2] = uv2; arr[Mesh.ARRAY_COLOR] = col
	var out := ArrayMesh.new(); out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); return out

# =====================================================================================================================
# a sculpted one's wounds
# =====================================================================================================================
## where a shot's line first meets its flesh as it stands now: [the bone, the point, how far along]. flesh: capsules, each a
## bone's, at rest [bone, from, to, how thick], the left's only (from bone two on the right's are right further on)
static func meet(flesh: Array, two: int, right: int, rest: Array, g: Array[Transform3D], o: Vector3, d: Vector3) -> Array:
	var best := []; var bs := INF; var near_ := []; var ns := INF
	for q: Array in flesh:
		for j in (1 if int(q[0]) < two else 2):
			var b: int = int(q[0]) + right * j; var mx := Vector3(1, 1, 1) if j == 0 else Vector3(-1, 1, 1); var t: Transform3D = g[b]; var r0: Vector3 = rest[b]
			var p0 := t * ((q[1] as Vector3) * mx - r0); var p1 := t * ((q[2] as Vector3) * mx - r0); var u := p1 - p0; var w := p0 - o; var uu := u.dot(u); var ud := u.dot(d); var den := uu - ud * ud
			var s := clampf((ud * w.dot(d) - w.dot(u)) / den, 0.0, 1.0) if den > 1e-6 else 0.5
			var c := p0 + u * s; var al := (c - o).dot(d); var off := (o + d * al).distance_to(c); var r: float = q[3]
			if off < r:
				var at := al - sqrt(r * r - off * off)
				if at < bs: bs = at; best = [b, o + d * at, at]
			elif off - r < ns: ns = off - r; near_ = [b, o + d * al, al]
	return best if not best.is_empty() else near_

## its wounds as its shader has them: where each went in and which way, in its own frame at rest, so they go with the hide
class Wounds:
	var at := PackedVector4Array(); var way := PackedVector4Array(); var n := 0; var aging := false
	func _init() -> void: at.resize(WOUNDS); way.resize(WOUNDS)
	func add(mat: ShaderMaterial, p: Vector3, d: Vector3, wide: float) -> void:
		var i := n % WOUNDS; at[i] = Vector4(p.x, p.y, p.z, wide); way[i] = Vector4(d.x, d.y, d.z, 0.0); n += 1; aging = true
		mat.set_shader_parameter("wpos", at); mat.set_shader_parameter("wdir", way); mat.set_shader_parameter("hurt", mini(n, WOUNDS))
	func age(mat: ShaderMaterial, dt: float) -> void:   # (the blood runs down for four seconds)
		if not aging: return
		var any := false
		for i in mini(n, WOUNDS):
			var v := way[i]
			if v.w < 4.0: v.w += dt; way[i] = v; any = true
		mat.set_shader_parameter("wdir", way); aging = any

## in a body's shader: p0, n0 the point and its normal at rest; hair -1..1 (a hide without: 0); nz the noise there
const WOUND_GLSL := """
uniform int hurt = 0;              // its wounds: how many
uniform vec4 wpos[6];              // ...where each went in (at rest), and how wide the blood is about it
uniform vec4 wdir[6];              // ...the way the shot went (at rest), and how long ago
void wounds(vec3 p0, vec3 n0, float hair, vec4 nz, inout vec3 base, inout float rough, inout float spec) {
	for (int i = 0; i < hurt; i++) {   // a small dark hole, the hide round it soaked, blood run down from it
		vec4 wp = wpos[i]; vec4 wv = wdir[i]; vec3 q = p0 - wp.xyz; float al = dot(q, wv.xyz); vec3 off = q - wv.xyz * al; float r = length(off);
		if (r > 0.42 || abs(al) > 0.2 || dot(n0, wv.xyz) > 0.15) continue;
		float jag = (nz.r - 0.5) * 0.03 + hair * 0.0022; float age = min(wv.w, 4.0) / 4.0; float R = wp.w * (0.7 + 0.5 * age);
		float hole = 1.0 - smoothstep(0.006, 0.0095, r); float soak = 1.0 - smoothstep(R * 0.45, R, r + jag);
		vec3 side = cross(vec3(0.0, 1.0, 0.0), wv.xyz); side = length(side) > 0.05 ? normalize(side) : vec3(1.0, 0.0, 0.0);
		float dn = -q.y; float run = (0.05 + 0.3 * age) * (wp.w / 0.034); float x = dot(q, side) + sin(dn * 34.0 + wp.x * 90.0) * 0.004 + (nz.g - 0.5) * 0.012;
		float drip = 0.0;
		for (int j = 0; j < 3; j++) {   // (three runs of it, each its own way down)
			float jf = float(j) - 1.0; float ln = run * (1.0 - 0.33 * abs(jf + 0.25 * sin(wp.z * 40.0)));
			drip = max(drip, (1.0 - smoothstep(0.0035, 0.0085, abs(x - jf * wp.w * 0.42) * (1.0 + 0.5 * dn / ln))) * smoothstep(-0.004, 0.01, dn) * (1.0 - smoothstep(ln * 0.82, ln, dn)));
		}
		float all = max(soak * 0.94, drip * 0.92);
		base = mix(base, vec3(0.105, 0.0042, 0.003) * (0.75 + 0.5 * soak) * (1.0 + 0.2 * hair), all); base = mix(base, vec3(0.012, 0.0008, 0.0006), hole);
		rough = mix(rough, 0.42, all); spec = mix(spec, 0.26, all);   // (wet, but never so bright a glint that it shows white)
	}
}
"""

# =====================================================================================================================
# a picture of numbers, a row a thing, and the quads that show it (as FxLayer's)
# =====================================================================================================================
class Sheet:
	var cap: int; var img: Image; var tex: ImageTexture; var mi := MeshInstance3D.new(); var mat := ShaderMaterial.new()
	var gone := PackedFloat64Array(); var until := -1.0; var dirty := false; var box := AABB()

	func _init(n: int, code: String, parent: Node3D) -> void:
		cap = n; img = Image.create(4, n, false, Image.FORMAT_RGBAF); img.fill(Color(0, 0, 0, 0)); tex = ImageTexture.create_from_image(img); gone.resize(n); gone.fill(-1.0)
		var vx := PackedVector3Array(); vx.resize(n * 4); var ix := PackedInt32Array(); ix.resize(n * 6)
		for i in n:   # (each corner says only whose it is and which)
			var o := i * 4; var b := i * 6
			vx[o] = Vector3(i, -1, -1); vx[o + 1] = Vector3(i, 1, -1); vx[o + 2] = Vector3(i, 1, 1); vx[o + 3] = Vector3(i, -1, 1)
			ix[b] = o; ix[b + 1] = o + 1; ix[b + 2] = o + 2; ix[b + 3] = o; ix[b + 4] = o + 2; ix[b + 5] = o + 3
		var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = vx; arr[Mesh.ARRAY_INDEX] = ix
		var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		mat.shader = Blood._sh(code); mat.set_shader_parameter("data", tex); mat.set_shader_parameter("noise_tex", RaceArt.noise_tex())
		mi.mesh = m; mi.material_override = mat; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.visible = false; parent.add_child(mi)

	## (at, reach: where it can be: the lamps near that light it)
	func put(i: int, a: Color, b: Color, c: Color, d: Color, end: float, at: Vector3, reach: float) -> void:
		img.set_pixel(0, i, a); img.set_pixel(1, i, b); img.set_pixel(2, i, c); img.set_pixel(3, i, d); gone[i] = end; dirty = true
		var here := AABB(at - Vector3.ONE * reach, Vector3.ONE * reach * 2.0)
		box = here if not box.has_volume() else box.merge(here)
		until = maxf(until, end)

	func drop(i: int) -> void:
		img.set_pixel(1, i, Color(0, 0, 0, 0)); gone[i] = -1.0; dirty = true

	func show(now: float) -> void:
		if dirty: tex.update(img); dirty = false; mi.custom_aabb = box
		mi.visible = until > now
		if mi.visible: mat.set_shader_parameter("now", now)
		elif box.has_volume(): box = AABB()

	func alive(now: float) -> int:
		var n := 0
		for t in gone:
			if t > now: n += 1
		return n

	func clear() -> void:
		img.fill(Color(0, 0, 0, 0)); tex.update(img); gone.fill(-1.0); until = -1.0; dirty = false; box = AABB(); mi.visible = false

static var _shaders := {}
static func _sh(code: String) -> Shader:
	if not _shaders.has(code): var s := Shader.new(); s.code = code.replace("$ALBEDO", Gfx.ALBEDO_GLSL + LIQUID); _shaders[code] = s
	return _shaders[code]

## what the three shaders share: four numbers from a cell's place, and a surface N at P raised by h (m), whichever way up the
## picture is (both renderers)
const LIQUID := """
vec4 hash(vec2 p) { vec4 h = fract(vec4(p.xyx, p.y) * vec4(0.1031, 0.1030, 0.0973, 0.1099)); h += dot(h, h.wzxy + 33.33); return fract((h.xxyz + h.yzzw) * h.zywx); }
vec3 raised(vec3 N, vec3 P, float h) {
	vec3 a = dFdx(P); vec3 b = dFdy(P); vec3 r1 = cross(b, N); vec3 r2 = cross(N, a); float det = dot(a, r1);
	return normalize(abs(det) * N - (det < 0.0 ? -1.0 : 1.0) * (dFdx(h) * r1 + dFdy(h) * r2));
}
"""

## what is in the air. A row: where and when let go; how fast (a burst: which way), for how long; how wide, what (0 a drop, 1 a
## burst), its own number; what carries a burst along. A drop is drawn out along the way it goes across the screen, never
## thinner than a pixel
const AIR := """
shader_type spatial;
render_mode skip_vertex_transform, cull_disabled, diffuse_lambert, specular_schlick_ggx, fog_disabled;
uniform sampler2D data : filter_nearest, repeat_disable;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform float now = 0.0;
varying vec2 q;
varying flat vec4 how;     // what, how drawn out, how far on (0..1), its own number
varying flat vec2 ax;      // the way it goes across the screen
varying flat float how2;   // (m) how wide a burst is
$ALBEDO
void vertex() {
	int s = int(VERTEX.x + 0.5); vec2 c = VERTEX.yz; q = c; how = vec4(0.0); how2 = 0.0; ax = vec2(0.0, 1.0);
	vec4 a = texelFetch(data, ivec2(0, s), 0); vec4 b = texelFetch(data, ivec2(1, s), 0); vec4 d = texelFetch(data, ivec2(2, s), 0);
	float t = now - a.w; vec3 P = vec3(0.0, 0.0, -1.0);
	if (t >= 0.0 && t < b.w) {
		float u = t / b.w;
		if (d.y < 0.5) {
			const float K = 0.55; const float G = 9.8; float ek = exp(-K * t); vec3 sink = vec3(0.0, -G / K, 0.0);
			vec3 p = a.xyz + (b.xyz - sink) * ((1.0 - ek) / K) + sink * t; vec3 v = (b.xyz - sink) * ek + sink;
			P = (VIEW_MATRIX * vec4(p, 1.0)).xyz; vec3 V = (VIEW_MATRIX * vec4(v, 0.0)).xyz;
			vec2 w = V.xy - P.xy * (V.z / min(P.z, -0.05)); float sp = length(w); if (sp > 0.01) ax = w / sp;
			float px = -P.z * 2.0 / (abs(PROJECTION_MATRIX[1][1]) * max(VIEWPORT_SIZE.y, 1.0));
			float r = max(d.x * (1.0 - 0.3 * u), px * 0.8); float h = r + min(sp * 0.0075, 0.06);
			P.xy += ax * (c.y * h) + vec2(ax.y, -ax.x) * (c.x * r); how = vec4(0.0, h / r, u, d.z);
		} else {
			vec4 g = texelFetch(data, ivec2(3, s), 0); P = (VIEW_MATRIX * vec4(a.xyz + g.xyz * t, 1.0)).xyz; vec3 A = (VIEW_MATRIX * vec4(b.xyz, 0.0)).xyz;
			vec2 w = A.xy - P.xy * (A.z / min(P.z, -0.05)); float sl = min(length(w), 1.0); ax = sl > 0.03 ? w / length(w) : vec2(sin(d.z * 6.28), cos(d.z * 6.28));
			float R = d.x * (0.35 + 0.75 * (1.0 - exp(-5.0 * u)));
			P.xy += ax * ((c.y * (1.0 + 0.8 * sl) + 0.9 * sl) * R) + vec2(ax.y, -ax.x) * (c.x * (1.0 - 0.15 * sl) * R);
			P *= 1.0 - min(0.16 / max(-P.z, 0.3), 0.3);   // (a hand nearer the eye, clear of the hide)
			how = vec4(1.0, sl, u, d.z); how2 = R;
		}
	}
	VERTEX = P; NORMAL = vec3(0.0, 0.0, 1.0);
}
void fragment() {
	float u = how.z; vec3 n; float thick;
	if (how.x < 0.5) {   // a drop: round at its head, thinner at its tail
		float y = q.y * how.y; float b = how.y - 1.0; float yc = clamp(y, -b, b); float w = b > 0.05 ? mix(0.3, 1.0, smoothstep(-b, b, yc)) : 1.0;
		vec2 o = vec2(q.x, y - yc) / w; float r2 = dot(o, o); if (r2 > 1.0) discard;
		n = vec3(vec2(ax.y, -ax.x) * o.x + ax * o.y, sqrt(1.0 - r2) + 0.15); thick = n.z;
		n = normalize(n);
	} else {   // the burst: a clot flung out in strings and fingers, torn through as they fly, the middle first, specks of it ahead
		float sl = how.y; float sd = how.w; vec2 o = vec2(q.x * (1.0 - 0.15 * sl), q.y * (1.0 + 0.8 * sl) + 0.9 * sl); float r = length(o); float an = atan(o.x, o.y) / 6.2831853;
		float wa = textureLod(noise_tex, o * 0.21 + sd * vec2(5.0, 2.0), 1.5).b - 0.5; float aw = an + wa * 0.17 * min(r * 2.2, 1.0);   // (bent on their way)
		float p = pow(clamp((textureLod(noise_tex, vec2(aw + sd, sd * 3.7 + 0.05 * r), 1.6).b - 0.26) / 0.52, 0.0, 1.0), 1.45);
		float f2 = textureLod(noise_tex, vec2(aw * 3.0 + sd * 1.7, sd * 5.1 + r * 0.2 - u * 0.1), 1.0).b - 0.5;
		float m = (p * 1.02 + f2 * 0.42) * (1.0 - 0.7 * sl * abs(an)) - mix(-0.2, 1.0, pow(min(r, 1.2), 0.72)); m = max(m, (0.24 + 0.32 * wa - r) * 1.1);
		float tear = textureLod(noise_tex, o * (0.3 - 0.09 * u) + sd * vec2(7.0, 3.0), 0.7).b;
		m = min(min(m, (tear - mix(0.02, 0.62, pow(u, 0.75))) * 0.9), r - 0.95 * u * u + 0.16);
		float px = fwidth(q.x) + fwidth(q.y); m += min(px * 0.3, 0.05);   // (never thinner than can be seen)
		if (px < 0.1) {
			for (int i = 0; i < 2; i++) {
				float A = i == 0 ? 22.0 : 37.0; float B = i == 0 ? 4.2 : 7.5; float gx = (an + 0.5) * A; float gy = r * B - u * (i == 0 ? 2.6 : 3.4);
				vec2 id = floor(vec2(gx, gy)); vec4 h = hash(id + vec2(sd * 91.0 + float(i) * 17.0, sd * 37.0));
				vec2 e = vec2((gx - id.x - 0.5 - (h.x - 0.5) * 0.5) * 6.2831853 * r / A, (gy - id.y - 0.5 - (h.y - 0.5) * 0.4) / B * 0.45);
				if (h.w < clamp(0.75 - abs(r - 0.25 - 0.5 * u) * 1.3, 0.0, 1.0) * 0.75) m = max(m, mix(0.008, 0.03, h.z * h.z) * (1.0 - 0.4 * u) + px * 0.25 - length(e));
			}
		}
		n = raised(vec3(0.0, 0.0, 1.0), VERTEX, clamp(m, 0.0, 0.3) * how2 * 0.6); thick = smoothstep(0.0, 0.22, m);
		if (m < 0.0 || r > 1.05) discard;
	}
	NORMAL = n; vec3 c = mix(vec3(0.3, 0.0095, 0.0062), vec3(0.13, 0.004, 0.0028), clamp(thick, 0.0, 1.0));   // (thin of it lets the light through)
	ALBEDO = albedo_of(c); EMISSION = albedo_of(c * (how.x < 0.5 ? 0.3 : 0.14)); ROUGHNESS = 0.2; SPECULAR = 0.5;
}
"""

## what lies. A row: where, from when; which face, turned how, how wide, for how long; how much longer than wide, what (0 a splash,
## 1 a drip, 2 a pool), its own number, spreading for how long
const GROUND := """
shader_type spatial;
render_mode skip_vertex_transform, cull_disabled, diffuse_lambert, specular_schlick_ggx, fog_disabled;
uniform sampler2D data : filter_nearest, repeat_disable;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform float now = 0.0;
uniform float soak = 1.0;     // how readily the ground drinks it (the laboratory's tiles hardly)
varying vec2 q;
varying flat vec4 how;        // what, its own number, how long it has lain, how long it has left
varying flat vec2 size;       // how wide, how much longer than that
$ALBEDO
void vertex() {
	int s = int(VERTEX.x + 0.5); vec2 c = VERTEX.yz; q = c; how = vec4(0.0); size = vec2(1.0);
	vec4 a = texelFetch(data, ivec2(0, s), 0); vec4 b = texelFetch(data, ivec2(1, s), 0); vec4 d = texelFetch(data, ivec2(2, s), 0);
	float t = now - a.w; vec3 P = vec3(0.0, 0.0, -1.0); vec3 N = vec3(0.0, 1.0, 0.0);
	if (t >= 0.0 && t < b.w) {
		vec3 S = vec3(1.0, 0.0, 0.0); vec3 F = vec3(0.0, 0.0, 1.0);   // across and along, turned by none
		if (b.x > 0.5) { N = b.x < 1.5 ? vec3(1.0, 0.0, 0.0) : (b.x < 2.5 ? vec3(-1.0, 0.0, 0.0) : (b.x < 3.5 ? vec3(0.0, 0.0, 1.0) : vec3(0.0, 0.0, -1.0))); F = vec3(0.0, 1.0, 0.0); S = cross(F, N); }
		float R = b.z * (d.w > 0.0 ? 0.22 + 0.78 * (1.0 - exp(-3.0 * t / d.w)) : 1.0); vec2 e = vec2(c.x, c.y * d.x) * R; float cs = cos(b.y); float sn = sin(b.y);
		vec3 p = a.xyz + S * (e.x * cs + e.y * sn) + F * (e.y * cs - e.x * sn) + N * 0.02;
		P = (VIEW_MATRIX * vec4(p, 1.0)).xyz * 0.996;   // (a hair nearer the eye: never in and out of what it lies on)
		how = vec4(d.y, d.z, t, b.w - t); size = vec2(R, d.x);
	}
	VERTEX = P; NORMAL = normalize((VIEW_MATRIX * vec4(N, 0.0)).xyz);
}
void fragment() {
	float r = length(q); float sd = how.y; float going = 1.0 - smoothstep(0.0, 5.0, how.w); float m; float px = fwidth(q.x) + fwidth(q.y); bool pool = how.x > 1.5; float an = atan(q.y, q.x);
	float n = textureLod(noise_tex, q * 0.13 + sd * vec2(9.0, 4.0), 2.0).b - 0.5; float n2 = textureLod(noise_tex, q * 0.42 + sd * vec2(5.0, 8.0), 1.0).b - 0.5;
	if (pool) m = 0.76 + (textureLod(noise_tex, q / max(r, 1e-4) * 0.085 + sd * vec2(9.0, 4.0), 1.5).b - 0.5) * 0.6 + n * 0.3 + n2 * 0.09 - r;   // slow lobes
	else {   // a blot, strings of it flung out all round, specks among them
		float w = textureLod(noise_tex, q * 0.2 + sd * vec2(3.0, 6.0), 1.5).b - 0.5; float aw = an / 6.2831853 + w * 0.12; bool drip = how.x > 0.5; float soft = clamp(log2(max(px, 0.01) * 9.0), 0.0, 3.2);   // (from afar its strings run together, or they would crawl)
		float p = pow(clamp((textureLod(noise_tex, vec2(aw * 2.0 + sd * 11.0, sd * 3.0 + 0.05 * r), 1.2 + soft).b - 0.26) * 2.0, 0.0, 1.0), 1.6);
		m = drip ? 0.6 + (p - 0.35) * 0.3 + n * 0.3 - r : max(p + n2 * 0.25 - mix(-0.1, 1.0, pow(min(r, 1.2), 0.8)), 0.34 + n * 0.6 - r);
		if (px < 0.14) {
			for (int i = 0; i < 2; i++) {
				float A = i == 0 ? 13.0 : 23.0; float B = i == 0 ? 3.6 : 6.2; float gx = (an / 6.2831853 + 0.5) * A; float gy = r * B; vec2 id = floor(vec2(gx, gy)); vec4 h = hash(id + vec2(sd * 91.0 + float(i) * 17.0, sd * 37.0));
				vec2 e = vec2((gx - id.x - 0.5 - (h.x - 0.5) * 0.5) * 6.2831853 * r / A, (gy - id.y - 0.5 - (h.y - 0.5) * 0.4) / B * 0.6);
				if (h.w < clamp(1.15 - r, 0.0, 1.0) * (drip ? 0.4 : 0.62)) m = max(m, mix(0.012, 0.05, h.z * h.z) * (1.15 - r * 0.5) - length(e));
			}
		}
	}
	m -= going * (pool ? 0.5 : 0.36) * (0.8 + n2);   // (drying up from its edges in, the specks first)
	vec3 up = raised(NORMAL, VERTEX, clamp(m, 0.0, pool ? 0.03 : 0.09) * size.x * 0.32 * (1.0 - smoothstep(0.05, 0.2, px)));
	if (m < 0.0 || r > 1.0) discard;
	float dry = smoothstep(0.0, mix(34.0, 11.0, soak) * (pool ? 1.6 : 1.0), how.z); float rim = 1.0 - smoothstep(0.0, pool ? 0.05 : 0.06, m); NORMAL = normalize(mix(up, NORMAL, dry * 0.8));
	vec3 c = mix(pool ? vec3(0.115, 0.0042, 0.003) : vec3(0.165, 0.0062, 0.0043), vec3(0.054, 0.0105, 0.0068), dry); c *= mix(1.0, 0.6, rim * (0.25 + 0.6 * dry)) * (1.0 + 0.35 * n2) * mix(0.62, 1.0, soak);   // (deeper under the laboratory's lamps)
	ALBEDO = albedo_of(c); ROUGHNESS = mix(pool ? 0.3 : 0.44, 0.9, clamp(dry * 1.25 + rim * 0.2, 0.0, 1.0)); SPECULAR = mix(pool ? 0.4 : 0.25, 0.05, clamp(dry * 3.0, 0.0, 1.0));   // (never so bright a glint that it shows white; its shine gone first)
}
"""

## a wound on a body that is not a sculpted one: a patch of its own triangles (cut), the hole, the blood round it, three runs of it
const HIDE := """
shader_type spatial;
render_mode skip_vertex_transform, cull_back, diffuse_lambert, specular_schlick_ggx, fog_disabled;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform float now = 0.0;
varying vec2 q;               // (m) across, down from the hole
varying flat vec3 w;          // how wide, when, its own number
$ALBEDO
void vertex() { q = UV; w = vec3(COLOR.r * 0.25, UV2); VERTEX = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz * 0.9965; NORMAL = normalize(MODELVIEW_NORMAL_MATRIX * NORMAL); }
void fragment() {
	float R0 = w.x; float age = clamp((now - w.y) / 4.0, 0.0, 1.0); float R = R0 * (0.75 + 0.5 * age); float r = length(q); vec2 e = q / R0;
	vec4 nz = textureLod(noise_tex, e * 0.11 + w.z * 7.0, 1.0); float m = R * (0.72 + (nz.b - 0.5) * 1.5 + (nz.r - 0.5) * 0.3) - r;
	float run = R0 * (1.5 + 7.0 * age); float x = e.x + sin(e.y * 1.3 + w.z * 60.0) * 0.12 + (nz.g - 0.5) * 0.3;
	for (int j = 0; j < 3; j++) {
		float jf = float(j) - 1.0; float ln = run * (1.0 - 0.33 * abs(jf + 0.3 * sin(w.z * 40.0))); float wd = R0 * 0.2 * (1.0 - 0.45 * clamp(q.y / ln, 0.0, 1.0));
		m = max(m, min(min(wd - abs(x - jf * 0.45) * R0, q.y + R0 * 0.2), (ln - q.y) * 0.6));
	}
	if (m < 0.0) discard;
	float hole = 1.0 - smoothstep(R0 * 0.17, R0 * 0.27, r); vec3 c = vec3(0.21, 0.0074, 0.005) * (0.6 + 0.4 * smoothstep(0.0, R0 * 0.2, m)); c = mix(c, vec3(0.012, 0.0008, 0.0006), hole);
	ALBEDO = albedo_of(c); ROUGHNESS = mix(0.42, 0.6, hole); SPECULAR = 0.26;
}
"""
