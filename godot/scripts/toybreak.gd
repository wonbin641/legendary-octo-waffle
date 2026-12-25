class_name ToyBreak
extends RefCounted
## Stage 5 (Godot only): toys do not bleed, they break. What a hit does to each kind (a plastic soldier's skin whitens
## where it was struck and its helmet or pack is knocked off; a brick figure chips where it is struck, and its body cracks
## as it is worn down; a wind-up robot's clear cover jumps open over its gears and board, its face winces, and it sparks),
## what a water gun, a soda can and the toy flamethrower leave on a toy (wet and squeaking, sticky and fizzing, scorched and
## smoking), how each kind falls (a soldier topples stiff on its base, or spins off through the air from a blast; an action
## figure bursts apart, its helmet popping up out of it and its plates, arms and legs flying, black bits and smoke (the
## owner's film); a wind-up robot unwinds, whirls three times on its treads, puffs black out of its exhaust and tips over
## onto its side, losing a wheel; a brick figure is shot through its chest: its body shatters into shards, its head pops
## up and rolls, its arms, hands and legs come off, and what is left of its body stands on its hips, charred black inside
## and smoking (the owner's film)), the pieces left lying about (they rattle when someone treads on them) until the claw or
## the broom's shadow clears them away, and the package a toy comes back out of.
## It only shows and sounds: who is hurt, where anyone stands and what they do next are as they were. Nothing here is
## drawn from the game's own random numbers (it has a generator of its own, and its sounds play at pitches it picks),
## so a fight goes as it would have gone without it.

const GRAV := 18.0
const CAP := 84              # pieces lying about at once (a phone: CAP_PHONE); past it the oldest goes
const CAP_PHONE := 44
const LIFE := 36.0           # a piece nobody clears away is gone after this long
const CELL := 2.0            # the squares the lying pieces are sorted into, for whoever treads on them
const SWEEP_EVERY := 15.0    # with enough lying about, the claw (or the broom) comes this often
const SWEEP_MIN := 8
const SWEEP_R := 5.0
const WET_T := 7.0           # how long a soaking shows
const GOO_T := 7.0           # ...and a soda can's syrup
const CHAR_T := 3.2          # seconds alight to be scorched black
const SMOKE_AFTER := 2.5     # it smokes on this long after the fire is out
const MARKS := 5             # stress marks kept on one part of a soldier
const HEAR := 42.0           # beyond this a breakage makes no sound at all
const BURST := 40            # pieces made in one frame before the rest who fall in it simply burst into specks (a blast among many)

# a piece's state
enum { FLY, SETTLE, REST, GOING, HELD }

class Piece:
	var n: Node3D                    # it turns about this node's origin: the middle of the part
	var v := Vector3.ZERO
	var w := Vector3.ZERO            # how it tumbles: an axis times radians a second
	var half := Vector3.ONE * 0.1    # half its size, along its own axes
	var low := 0.1                   # how high its middle rides while it tumbles
	var state := FLY
	var age := 0.0; var life := 36.0
	var kind := "plastic"            # what it sounds like: plastic, brick, metal, card
	var roll := 0.0                  # a round thing's radius (a head, a wheel): it rolls on
	var heavy := false               # a whole body: it is not kicked about
	var small := false               # too small to tread on
	var bounce := 0.34
	var hits := 0
	var t := 0.0                     # the time left of settling flat, or of going
	var q0 := Quaternion.IDENTITY; var q1 := Quaternion.IDENTITY; var y1 := 0.0
	var cell := Vector2i.ZERO; var filed := false
	var calm := 0.0                  # no rattle again until this has run out
	var off := Vector3.ZERO          # held by the claw: where it hangs under it
	var fuse := false                # once it lies still its meshes are made one

var tf: ToyFoes
var rng := RandomNumberGenerator.new()
var root: Node3D = null
var pieces: Array[Piece] = []
var cells := {}
var active: Array = []       # toys with something showing that runs out or moves: wet, sticky, smoking, a cover on its spring
var packs: Array = []        # packages being torn open
var smokes: Array = []       # what is left of a burst brick figure, smoking a while: {p, t, e}
var claw: Dictionary = {}    # the claw on its way (empty: none)
var broom: Dictionary = {}   # ...or the broom's shadow
var sweep_t := SWEEP_EVERY
var clock := 0.0
var on_splash: Callable = Callable()   # (the HUD: water on the glass)
var stats := {"marks": 0, "pieces": 0, "sweeps": 0, "packs": 0, "bursts": 0}   # (for the checks)
var _snd_at := {}
var _mats := {}
var _tread_t := 0.0
var _made := 0               # pieces made since the last frame
var _cast_on := true         # what lies about casts the sun's shadow (where the toys do: not at the lowest quality level, not on a phone)

func _init() -> void:
	rng.seed = 0x70795f62

func en() -> Enemies: return tf.en
func cap() -> int: return CAP_PHONE if tf.en.phone else CAP
func on() -> bool: return tf.world != null and tf.world.toy != null and tf.en != null and tf.en.is_inside_tree()

func _root() -> Node3D:
	if root == null or not is_instance_valid(root): root = Node3D.new(); root.name = "Breaks"; root.set_meta("shadow", _cast_on); tf.en.add_child(root)
	return root

func clear() -> void:
	if root != null and is_instance_valid(root): root.queue_free()
	root = null; pieces.clear(); cells.clear(); active.clear(); packs.clear(); smokes.clear(); claw = {}; broom = {}; sweep_t = SWEEP_EVERY; _snd_at.clear(); clock = 0.0
	if _warm != null and is_instance_valid(_warm): _warm.queue_free()
	_warm = null; _warm_n = 0

## as the toy room starts: the pictures, shapes and skins made once now (a stress mark's picture alone is a sixtieth of a
## second's work), and each new kind of material drawn for a few frames, a speck far under a pixel before the lens, so the
## renderer has it ready before the first hit of the fight needs it
func prepare() -> void:
	if not on(): return
	var mats: Array = [_mark_mat(), _clear_mat(), _shadow_mat(), plastic(Color.WHITE)]
	for fl: String in GOO_COL: mats.push_back(_goo_mat(fl))
	var rim := Gfx.std(Color.WHITE, 0.07); rim.rim_enabled = true; mats.push_back(rim)   # (a soldier's own plastic, wet)
	_strand_mesh(); half_mesh(-1.0); half_mesh(1.0)
	var cam := tf.en.cam
	if cam == null or not cam.is_inside_tree(): return
	if _warm != null and is_instance_valid(_warm): _warm.queue_free()
	_warm = Node3D.new(); cam.add_child(_warm); _warm_n = 12
	for i in mats.size():
		var mi := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(0.003, 0.003); mi.mesh = q; mi.material_override = mats[i]; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.scale = Vector3.ONE * 0.001; mi.position = Vector3(-0.2 + i * 0.006, -0.22, -0.6); _warm.add_child(mi)   # (1.102.0: at its full size it was two pixels wide, and seven dots stood there all through the giant's film)
var _warm: Node3D = null
var _warm_n := 0
## what is drawn only as a toy is hit, wet, stuck, broken, back in the game or swept up (and a brick man's wall), each on a mesh
## like its own, to be made ready behind the briefing (Rehearsal, 1.105.0: a computer's renderer makes one for each way a mesh
## keeps its corners, so prepare()'s specks are not enough there)
func first() -> Array:
	var wet := Gfx.std(Color.WHITE, 0.07); wet.rim_enabled = true
	# (a soldier's plastic as he blinks out and in, dry and wet: solid as he came into the room, see-through since. ToyFoes._fade)
	var on := MeshInstance3D.new(); var thin: Array = []
	for m: StandardMaterial3D in [Gfx.std(Color.WHITE, 0.45), wet.duplicate()]:
		on.material_override = m; Gfx.three_like(on); MoonShadow.no_receive(on); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; thin.push_back([ToyArt.part("grenade", 1), m])
	on.free()
	return [[Gfx.merge_boxes([[0.1, 0.1, 0.1, 0, 0, 0, "ffffff"]]), tf.en._mat], [ToyArt.part("grenade", 1), plastic(Color.WHITE)], [ToyArt.part("grenade", 1), wet], [_strand_mesh(), _goo_mat(GOO_COL.keys()[0])],
		[half_mesh(1.0), _clear_mat()], [PlaneMesh.new(), _shadow_mat()], [Rehearsal.tri(Rehearsal.FLAT | Mesh.ARRAY_FORMAT_NORMAL), _mark_mat()]] + thin

# ---------------- little helpers ----------------
func rnd(a: float, b: float) -> float: return rng.randf_range(a, b)
func _rv(h: float, up0: float, up1: float) -> Vector3: return Vector3(rnd(-h, h), rnd(up0, up1), rnd(-h, h))

## a sound of the breakages: not farther than HEAR from the listener, and the same one not again within gap seconds
func snd(name: String, at: Vector3, gain := 1.0, gap := 0.05, pitch := 0.0) -> bool:
	if at.distance_to(Snd.listener) > HEAR: return false
	if clock - float(_snd_at.get(name, -9.0)) < gap: return false
	_snd_at[name] = clock; Snd.toy(name, gain, at, pitch if pitch > 0.0 else rnd(0.94, 1.06)); return true

## a speck of the toy room's own (as Fx._bit: its size a radius), with nothing drawn from the game's numbers
func bit(at: Vector3, col: Color, life: float, vel: Vector3, s0: float, s1: float, grav := 0.0, add := false, drag := 0.0) -> void:
	if tf.fx != null: tf.fx._bit(at, col, life, vel, s0, s1, grav, add, drag)

func _mat(key: String, make: Callable) -> Material:
	if not _mats.has(key): _mats[key] = make.call()
	return _mats[key]

## solid plastic of one colour (a soldier's helmet once it is off him: his own skin fades with him)
func plastic(col: Color) -> Material:
	return _mat("p" + col.to_html(false), func() -> Material: return Gfx.std(Color(col, 1.0), 0.45))

# ---------------- the pieces ----------------
## the box round a node's meshes (its own and those under it), in its frame
static func bounds(n: Node3D) -> AABB:
	var out := AABB(); var any := false; var all: Array = n.find_children("*", "MeshInstance3D", true, false)
	if n is MeshInstance3D: all.push_back(n)
	for c in all:
		var mi := c as MeshInstance3D
		if mi.mesh == null: continue
		var t := Transform3D.IDENTITY; var a: Node = mi
		while a != n: t = (a as Node3D).transform * t; a = a.get_parent()
		var bb: AABB = t * mi.mesh.get_aabb()
		out = out.merge(bb) if any else bb; any = true
	return out if any else AABB(Vector3(-0.1, -0.1, -0.1), Vector3(0.2, 0.2, 0.2))

## a node that is somewhere in the scene becomes a piece: from now on it tumbles about its own middle. It stays where
## it is and as it is turned; the oldest piece makes room for it when there are too many
func take(n: Node3D, v: Vector3, w: Vector3, kind := "plastic", life := LIFE) -> Piece:
	var bb := bounds(n); var gt := n.global_transform; var sc := gt.basis.get_scale()
	var h := Node3D.new(); _root().add_child(h)
	h.global_transform = Transform3D(Basis(gt.basis.get_rotation_quaternion()), gt * bb.get_center())
	n.reparent(h, true)
	var p := Piece.new(); p.n = h; p.v = v; p.w = w; p.kind = kind; p.life = life
	p.half = Vector3(maxf(0.01, bb.size.x * sc.x * 0.5), maxf(0.01, bb.size.y * sc.y * 0.5), maxf(0.01, bb.size.z * sc.z * 0.5))
	p.low = (p.half.x + p.half.y + p.half.z) / 3.0
	_room(); pieces.push_back(p); stats.pieces = int(stats.pieces) + 1; _made += 1
	return p

## a new piece made of boxes (a mesh of that name, made once), at a place and a turn
func make(key: String, parts: Array, at: Transform3D, v: Vector3, w: Vector3, kind := "plastic", mat: Material = null) -> Piece:
	var n := Node3D.new(); _root().add_child(n); n.global_transform = at
	var mi := MeshInstance3D.new(); mi.mesh = tf.en._box_mesh(key, parts); mi.material_override = mat if mat != null else tf.en._mat; n.add_child(mi)
	return take(n, v, w, kind)
## ...or of one mesh made already (a soldier's helmet, his canteen: as he wore them)
func make_mesh(mesh: Mesh, at: Transform3D, v: Vector3, w: Vector3, kind := "plastic", mat: Material = null) -> Piece:
	var n := Node3D.new(); _root().add_child(n); n.global_transform = at
	var mi := MeshInstance3D.new(); mi.mesh = mesh; mi.material_override = mat if mat != null else tf.en._mat; n.add_child(mi)
	return take(n, v, w, kind)

func _room() -> void:
	var live := 0; var oldest: Piece = null
	for p in pieces:
		if p.state == GOING or p.state == HELD: continue
		live += 1
		if oldest == null or p.age > oldest.age: oldest = p
	if live >= cap() and oldest != null: _go(oldest, 0.15)

func _go(p: Piece, t := 0.25) -> void:
	if p.state == GOING: return
	_unfile(p); p.state = GOING; p.t = t; p.life = t; p.v = Vector3.ZERO

func _file(p: Piece) -> void:
	var c := Vector2i(floori(p.n.position.x / CELL), floori(p.n.position.z / CELL)); p.cell = c; p.filed = true
	if not cells.has(c): cells[c] = []
	(cells[c] as Array).push_back(p)

func _unfile(p: Piece) -> void:
	if not p.filed: return
	p.filed = false
	if cells.has(p.cell):
		(cells[p.cell] as Array).erase(p)
		if (cells[p.cell] as Array).is_empty(): cells.erase(p.cell)

## how many lie still (what the claw comes for)
func lying() -> int:
	var n := 0
	for p in pieces:
		if p.state == REST: n += 1
	return n

## what a piece comes down on at a place: the highest thing under it, and on the bare floor the rug's top where the rug lies
static func floor_at(x: float, y: float, z: float, r := 0.08) -> float:
	var gy := Phys.ground_at(x, y, z, r)
	return gy + ToyRoom.rug(x, z) if gy < 0.01 else gy

## the piece has stopped: it tips onto a flat side (the one nearest down, or its broadest when it stands on end) and lies
func _rest(p: Piece, gy: float) -> void:
	var q := p.n.quaternion; var b := Basis(q); var h := [p.half.x, p.half.y, p.half.z]
	var best := 0; var best_d := -1.0
	for i in 3:
		var d := absf((b[i] as Vector3).y)
		if d > best_d: best_d = d; best = i
	var least := 0
	for i in 3:
		if float(h[i]) < float(h[least]): least = i
	if float(h[best]) > float(h[least]) * 1.6: best = least   # standing on an end or an edge: over onto its broad side
	var ax: Vector3 = b[best]; var sgn := 1.0 if ax.y >= 0.0 else -1.0; var to := Vector3.UP * sgn
	var turn := Quaternion.IDENTITY
	if ax.distance_to(to) > 0.001:
		var cr := ax.cross(to)
		turn = Quaternion(cr.normalized(), ax.angle_to(to)) if cr.length() > 0.0001 else Quaternion(Vector3.RIGHT, PI)
	p.q0 = q; p.q1 = (turn * q).normalized(); p.y1 = gy + float(h[best]); p.state = SETTLE; p.t = 0.16; p.v = Vector3.ZERO; p.w = Vector3.ZERO

func _tap(p: Piece, hard: float) -> void:
	if p.small: return
	var at := p.n.position
	if p.kind == "brick": snd("toy_rattle", at, clampf(hard * 0.16, 0.25, 0.9), 0.06, rnd(0.9, 1.25))
	elif p.kind == "metal": snd("toy_stud", at, clampf(hard * 0.2, 0.3, 0.9), 0.06, rnd(0.6, 0.8))
	elif p.kind == "card": pass
	elif p.heavy: snd("toy_clatter", at, clampf(hard * 0.14, 0.35, 1.0), 0.12)
	else: snd("toy_rattle", at, clampf(hard * 0.12, 0.2, 0.7), 0.07, rnd(0.62, 0.82))

## one piece's turn in the air or along the floor
func _fly(p: Piece, dt: float) -> void:
	var n := p.n; var pos := n.position; var low := p.roll if p.roll > 0.0 else p.low
	p.v.y -= GRAV * dt
	var hx := p.v.x * dt; var hz := p.v.z * dt
	if absf(hx) + absf(hz) > 0.0004:   # sideways: off the walls (an upright stub stands in for it)
		var res := Phys.move_xz(Vector3(pos.x, pos.y - low + 0.07, pos.z), hx, hz, 0.1, maxf(0.14, low), 0.0); var q: Vector3 = res[0]
		if res[1]:
			var sp := Vector2(p.v.x, p.v.z).length()
			if absf(q.x - (pos.x + hx)) > 0.0004: p.v.x *= -p.bounce
			if absf(q.z - (pos.z + hz)) > 0.0004: p.v.z *= -p.bounce
			if sp > 1.2: _tap(p, sp)
			if p.roll > 0.0: p.v.x *= 0.3; p.v.z *= 0.3   # a rolling thing stops against a wall
			p.hits += 1
		pos.x = q.x; pos.z = q.z; var lim := Phys.HALF - 0.15   # (the room's edge stops it as a wall does)
		if absf(pos.x) > lim: pos.x = clampf(pos.x, -lim, lim); p.v.x *= -p.bounce * (0.3 if p.roll > 0.0 else 1.0)
		if absf(pos.z) > lim: pos.z = clampf(pos.z, -lim, lim); p.v.z *= -p.bounce * (0.3 if p.roll > 0.0 else 1.0)
	var ny := pos.y + p.v.y * dt; var down := false
	if p.v.y <= 0.0:
		var gy := floor_at(pos.x, pos.y - low + 0.02, pos.z)
		if ny - low <= gy:
			ny = gy + low; down = true; var vy := -p.v.y
			if vy > 2.2:   # a bounce
				p.v.y = vy * p.bounce; p.v.x *= 0.72; p.v.z *= 0.72; p.hits += 1; _tap(p, vy)
				p.w = p.w * 0.55 + Vector3(rnd(-2, 2), rnd(-2, 2), rnd(-2, 2))
			else:
				p.v.y = 0.0
				var slow := exp(-dt * (0.85 if p.roll > 0.0 else 7.0)); p.v.x *= slow; p.v.z *= slow; p.w *= exp(-dt * 6.0)
				if Vector2(p.v.x, p.v.z).length() < (0.3 if p.roll > 0.0 else 0.45) or p.age > 7.0: pos.y = ny; n.position = pos; _rest(p, gy); return
	pos.y = ny; n.position = pos
	if p.roll > 0.0 and down:   # rolling: it turns as fast as it goes
		var hv := Vector3(p.v.x, 0.0, p.v.z); var s := hv.length()
		if s > 0.05: n.quaternion = (Quaternion(Vector3.UP.cross(hv / s), s / p.roll * dt) * n.quaternion).normalized()
	else:
		var wl := p.w.length()
		if wl > 0.01: n.quaternion = (Quaternion(p.w / wl, wl * dt) * n.quaternion).normalized()

## every piece's turn: flying, tipping flat, lying (until its time is up), shrinking away
func _pieces(dt: float) -> void:
	for i in range(pieces.size() - 1, -1, -1):
		var p := pieces[i]; p.age += dt; p.calm -= dt
		match p.state:
			FLY: _fly(p, dt)
			SETTLE:
				p.t -= dt; var u := clampf(1.0 - p.t / 0.16, 0.0, 1.0); u = u * u * (3.0 - 2.0 * u)
				p.n.quaternion = p.q0.slerp(p.q1, u); p.n.position.y = lerpf(p.n.position.y, p.y1, u)
				if p.t <= 0.0:
					p.state = REST; _file(p)
					if p.fuse: p.fuse = false; fuse(p)
			REST:
				if p.age > p.life: _go(p)
			GOING:
				p.t -= dt; p.n.scale = Vector3.ONE * maxf(0.001, p.t / maxf(p.life, 0.001)); p.n.position += p.v * dt   # (swept: carried along as it goes)
				if p.t <= 0.0: p.n.queue_free(); pieces.remove_at(i)

## a piece that lies still is drawn as one mesh for each material on it from here on (a toppled soldier is six meshes
## and his marks; a robot its paint and its clear cover). What its meshes carry goes with them (a robot's art reads its
## second UVs)
func fuse(p: Piece) -> void:
	var groups := {}; var n := 0
	for c in p.n.find_children("*", "MeshInstance3D", true, false):
		var mi := c as MeshInstance3D
		if mi.mesh == null or not (mi.mesh is ArrayMesh) or mi.mesh.get_surface_count() == 0 or not mi.is_visible_in_tree() or mi.material_override == null: continue
		var t := Transform3D.IDENTITY; var a: Node = mi
		while a != p.n: t = (a as Node3D).transform * t; a = a.get_parent()
		if not groups.has(mi.material_override): groups[mi.material_override] = []
		(groups[mi.material_override] as Array).push_back([mi, t]); n += 1
	if n < 2: return
	var made: Array = []
	for mat: Material in groups:
		var vs := PackedVector3Array(); var ns := PackedVector3Array(); var cs := PackedColorArray(); var uv := PackedVector2Array(); var uv2 := PackedVector2Array(); var idx := PackedInt32Array(); var has2 := false
		for it: Array in groups[mat]:
			var arr: Array = RaceArt.arrays((it[0] as MeshInstance3D).mesh as ArrayMesh); var t: Transform3D = it[1]; var nb := t.basis.inverse().transposed(); var o := vs.size()   # (its pieces' read once: RaceArt.arrays)
			var v0: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			vs.append_array(t * v0)   # (each corner moved as t * v would: at once)
			for nv: Vector3 in arr[Mesh.ARRAY_NORMAL]: ns.push_back((nb * nv).normalized())
			if arr[Mesh.ARRAY_COLOR] != null: cs.append_array(arr[Mesh.ARRAY_COLOR])
			else:
				for k in v0.size(): cs.push_back(Color.WHITE)
			if arr[Mesh.ARRAY_TEX_UV] != null: uv.append_array(arr[Mesh.ARRAY_TEX_UV])
			else: uv.resize(vs.size())
			if arr[Mesh.ARRAY_TEX_UV2] != null: uv2.resize(o); uv2.append_array(arr[Mesh.ARRAY_TEX_UV2]); has2 = true
			for k: int in arr[Mesh.ARRAY_INDEX]: idx.push_back(k + o)
		var out := []; out.resize(Mesh.ARRAY_MAX); out[Mesh.ARRAY_VERTEX] = vs; out[Mesh.ARRAY_NORMAL] = ns; out[Mesh.ARRAY_COLOR] = cs; out[Mesh.ARRAY_TEX_UV] = uv; out[Mesh.ARRAY_INDEX] = idx
		if has2: uv2.resize(vs.size()); out[Mesh.ARRAY_TEX_UV2] = uv2
		var am := ArrayMesh.new(); am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, out)
		var one := MeshInstance3D.new(); one.mesh = am; one.material_override = mat; made.push_back(one)
	for c in p.n.get_children(): c.queue_free()
	for one: MeshInstance3D in made: p.n.add_child(one)

## someone walks over the pieces: they rattle and are kicked along (a whole body only knocks)
func tread(at: Vector3, vel: Vector3, r: float) -> int:
	if cells.is_empty(): return 0
	var n := 0; var x0 := floori((at.x - r - 0.3) / CELL); var x1 := floori((at.x + r + 0.3) / CELL); var z0 := floori((at.z - r - 0.3) / CELL); var z1 := floori((at.z + r + 0.3) / CELL)
	for cx in range(x0, x1 + 1):
		for cz in range(z0, z1 + 1):
			var c := Vector2i(cx, cz)
			if not cells.has(c): continue
			for p: Piece in (cells[c] as Array).duplicate():
				if p.state != REST or p.small or p.calm > 0.0: continue
				var q := p.n.position
				if absf(q.y - at.y) > 0.7 or Vector2(q.x - at.x, q.z - at.z).length() > r + maxf(p.half.x, p.half.z) * 0.6: continue
				n += 1; p.calm = 0.9
				if p.heavy: snd("toy_clatter", q, 0.45, 0.25, rnd(1.1, 1.3)); continue
				snd("toy_rattle", q, 0.8, 0.07, rnd(0.9, 1.2) if p.kind == "brick" else rnd(0.65, 0.85))
				var d := Vector3(vel.x, 0.0, vel.z); d = d.normalized() if d.length() > 0.2 else Vector3(rnd(-1, 1), 0.0, rnd(-1, 1)).normalized()
				_unfile(p); p.state = FLY; p.hits = 0; p.age = minf(p.age, p.life - 3.0)
				p.v = d * rnd(1.4, 2.8) + Vector3(rnd(-0.6, 0.6), rnd(1.2, 2.4), rnd(-0.6, 0.6)); p.w = Vector3(rnd(-7, 7), rnd(-7, 7), rnd(-7, 7))
	return n

# ---------------- a hit ----------------
## a toy was hit (by you, by a blast, by a toy of the other side): what shows of it. Called for every hit, the last too
func struck(e: Enemies.Foe, at: Vector3, dir: Vector3, weak: bool, dmg: float) -> void:
	if LivingFoes.owns(e.type): LivingBreak.struck(self, e, at, dir, weak, dmg); return   # (1.90.0: the living room's nine)
	if KitchenFoes.owns(e.type): KitchenBreak.struck(self, e, at, dir, weak, dmg); return   # (1.101.0: the kitchen's ten)
	if GiantBoss.owns(e.type): GiantBoss.struck(self, e, at, dir, weak, dmg); return   # ((다음 버전): the giant of lightning)
	if not on() or e.g == null or not e.g.visible or _made >= BURST: return   # (nor in a moment when too much is breaking already)
	match e.type:
		"soldier": _hit_soldier(e, at, dir, weak, dmg)
		"brick": _hit_brick(e, at, dir, weak)
		"rc": _hit_rc(e, at)
		_: _hit_figure(e, at, dir)
	if tf.en.cause == "shotgun": wet(e)   # the pump water gun

# ---- plastic soldiers: the skin whitens where it was struck; a shot to the head knocks the helmet off, a hard one the canteen
func _hit_soldier(e: Enemies.Foe, at: Vector3, dir: Vector3, weak: bool, dmg: float) -> void:
	var k := e.k
	_mark(e, at)
	if weak and bool(k.get("helmet", false)): _shed_soldier(e, "helmet", dir)
	elif bool(k.get("canteen", false)) and (dmg >= e.max_hp * 0.3 or e.hp <= e.max_hp * 0.5): _shed_soldier(e, "canteen", dir)

## his helmet or his canteen off him (ToyArt.shed): it flies off as the piece it was on him, in his colour
func _shed_soldier(e: Enemies.Foe, what: String, dir: Vector3) -> void:
	var k := e.k; k[what] = false; var R: Dictionary = k.rig
	ToyArt.shed(R, what); tf.rebake(e)
	var m: StandardMaterial3D = k.mat; var col: Color = k.get("col0", Color(m.albedo_color, 1.0)); var lod := int(R.get("lod", 0))
	var d := Vector3(dir.x, 0.0, dir.z); d = d.normalized() if d.length() > 0.01 else Vector3(0, 0, 1)
	if what == "helmet":
		var p := make_mesh(ToyArt.part("helmet", lod), (R.head as Node3D).global_transform, d * rnd(1.8, 3.2) + _rv(1.0, 4.2, 5.6), _rv(9.0, -9.0, 9.0), "plastic", plastic(col))
		p.bounce = 0.4
	else:
		var at: Transform3D = (R.upper as Node3D).global_transform * Transform3D(Basis.from_euler(Vector3(0, ToyArt.CANTEEN_YAW, 0)), ToyArt.CANTEEN_AT)
		make_mesh(ToyArt.part("canteen", lod), at, d * rnd(1.5, 2.6) + _rv(1.0, 3.0, 4.2), _rv(7.0, -7.0, 7.0), "plastic", plastic(col))
	snd("toy_stud", e.pos + Vector3(0, 1.5, 0), 0.8, 0.05, rnd(0.6, 0.75))

## the pieces of him a stress mark can lie on: [name, the piece, its rows, how square its rings, made mirrored (his right)]
static func mark_pieces(R: Dictionary) -> Array:
	return [["up", R.torso, ToyArt.TORSO, ToyArt.SQ_TORSO, false], ["hp", R.hips, ToyArt.HIPS, ToyArt.SQ_TORSO, false], ["hd", R.face, ToyArt.HEAD, ToyArt.SQ_HEAD, false],
		["ll", R.thigh_l, ToyArt.THIGH, 2.1, false], ["lr", R.thigh_r, ToyArt.THIGH, 2.1, true], ["sl", R.shin_l, ToyArt.SHIN, 2.1, false], ["sr", R.shin_r, ToyArt.SHIN, 2.1, true],
		["al", R.uarm_l, ToyArt.UARM, 2.1, false], ["ar", R.uarm_r, ToyArt.UARM, 2.1, true], ["fl", R.farm_l, ToyArt.FARM, 2.1, false], ["fr", R.farm_r, ToyArt.FARM, 2.1, true]]

## the pale mark of bent plastic where the shot struck: on the piece of him nearest it, a little patch lying on its curved
## skin (five by five points), turned any way
const MARK_GRID := 5
func _mark(e: Enemies.Foe, at: Vector3) -> void:
	var R: Dictionary = e.k.rig; var best: Array = []; var bd := INF
	for pc: Array in mark_pieces(R):
		var mi: MeshInstance3D = pc[1]
		if not mi.is_inside_tree(): continue
		var p: Vector3 = mi.global_transform.affine_inverse() * at
		if bool(pc[4]): p.x = -p.x
		var near := ToyArt.skin_near(pc[2], pc[3], p)
		if float(near[3]) < bd: bd = float(near[3]); best = [pc, near]
	if best.is_empty() or bd > 0.3: return
	var pc: Array = best[0]; var rows: Array = pc[2]; var sq: float = pc[3]; var a0: float = best[1][0]; var y0: float = best[1][1]
	var y_lo := minf(float(rows[0][0]), float(rows[rows.size() - 1][0])) + 0.004; var y_hi := maxf(float(rows[0][0]), float(rows[rows.size() - 1][0])) - 0.004
	# how big: smaller on a thin limb; how far round its skin that is from here
	var row := ToyArt._row_at(rows, y0); var thick := (float(row[0]) + (float(row[1]) + float(row[2])) * 0.5) * 0.5
	var s := rnd(0.055, 0.08) * clampf(thick / 0.11, 0.55, 1.0)
	var round_by := maxf((ToyArt.skin(rows, sq, a0 + 0.01, y0) - ToyArt.skin(rows, sq, a0 - 0.01, y0)).length() / 0.02, 0.01)
	var spin := rnd(0.0, TAU); var cs := cos(spin); var sn := sin(spin)
	var vs := PackedVector3Array(); var ns := PackedVector3Array(); var uv := PackedVector2Array(); var mir := -1.0 if bool(pc[4]) else 1.0
	for j in MARK_GRID:
		for i in MARK_GRID:
			var u := (float(i) / (MARK_GRID - 1) - 0.5) * 2.0; var v := (float(j) / (MARK_GRID - 1) - 0.5) * 2.0
			var ru := u * cs - v * sn; var rv := u * sn + v * cs
			var a := a0 + clampf(ru * s / round_by, -1.3, 1.3); var y := clampf(y0 + rv * s, y_lo, y_hi)
			var n := ToyArt.skin_normal(rows, sq, a, y); var q := ToyArt.skin(rows, sq, a, y) + n * 0.0045
			vs.push_back(Vector3(q.x * mir, q.y, q.z)); ns.push_back(Vector3(n.x * mir, n.y, n.z)); uv.push_back(Vector2(float(i) / (MARK_GRID - 1), 1.0 - float(j) / (MARK_GRID - 1)))
	if not e.k.has("marks"): e.k.marks = {}
	var marks: Dictionary = e.k.marks; var name: String = pc[0]
	if not marks.has(name):
		var mm := MeshInstance3D.new(); mm.name = "Marks"; mm.mesh = ArrayMesh.new(); mm.material_override = _mark_mat(); mm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mm.set_meta("no_cast", true); (pc[1] as Node3D).add_child(mm)
		mm.transparency = clampf(1.0 - float(e.k.get("alpha", 1.0)), 0.0, 1.0)   # (as see-through as the plastic it is on is now: fade tells it of changes)
		marks[name] = {"mi": mm, "list": []}
	var L: Array = marks[name].list
	L.push_back([vs, ns, uv])
	if L.size() > MARKS: L.pop_front()
	_patch_mesh(marks[name].mi, L); stats.marks = int(stats.marks) + 1

## the marks on one piece as one mesh: each its patch of points, four by four little squares
func _patch_mesh(mi: MeshInstance3D, L: Array) -> void:
	var vs := PackedVector3Array(); var ns := PackedVector3Array(); var uv := PackedVector2Array(); var idx := PackedInt32Array(); var G := MARK_GRID
	for it: Array in L:
		var o := vs.size(); vs.append_array(it[0]); ns.append_array(it[1]); uv.append_array(it[2])
		for j in G - 1:
			for i in G - 1:
				var q := o + j * G + i; idx.append_array([q, q + 1, q + G + 1, q, q + G + 1, q + G])
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = vs; arr[Mesh.ARRAY_NORMAL] = ns; arr[Mesh.ARRAY_TEX_UV] = uv; arr[Mesh.ARRAY_INDEX] = idx
	var am := mi.mesh as ArrayMesh; am.clear_surfaces(); am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)

## the picture of a stress mark: a pale blotch with a ragged edge, whiter at its heart, and streaks running out of it
static func mark_image() -> Image:
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8); var r := RandomNumberGenerator.new(); r.seed = 77; var streaks := []; var lobes := []
	for i in 6: streaks.push_back([r.randf() * TAU, r.randf_range(0.55, 1.0)])
	for i in 7: lobes.push_back([r.randf() * TAU, r.randf_range(0.5, 1.0)])
	for y in 64:
		for x in 64:
			var p := Vector2((x + 0.5) / 64.0 - 0.5, (y + 0.5) / 64.0 - 0.5) * 2.0; var d := p.length(); var ang := p.angle(); var edge := 0.5
			for l: Array in lobes: edge += 0.06 * float(l[1]) * cos((ang - float(l[0])) * (2.0 + float(l[1]) * 3.0))   # the ragged edge
			var a := smoothstep(edge, edge * 0.45, d) * 0.9
			for s: Array in streaks:
				var dir := Vector2(cos(s[0]), sin(s[0])); var along := p.dot(dir); var off := absf(p.x * dir.y - p.y * dir.x); var reach := float(s[1]) * 0.95
				if along > 0.0 and along < reach: a = maxf(a, clampf(1.0 - off / 0.06, 0.0, 1.0) * clampf(1.0 - along / reach, 0.0, 1.0))
			img.set_pixel(x, y, Color(1, 1, 1, clampf(a, 0.0, 1.0)))
	img.generate_mipmaps(); return img

func _mark_mat() -> Material:
	if not _mats.has("mark"):
		var m := StandardMaterial3D.new(); m.albedo_color = Color(0.97, 0.98, 0.95, 0.95); m.albedo_texture = ImageTexture.create_from_image(mark_image())
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.roughness = 0.95; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.texture_repeat = false
		if Gfx.fplus: m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.disable_fog = true   # (the computer's renderer mixes see-through things in its own way: Gfx.see_through; there the mark is its own pale colour)
		_mats["mark"] = Gfx.see_through(m)
	return _mats["mark"]

## a soldier's marks fade with him when he goes see-through
func fade(e: Enemies.Foe, alpha: float) -> void:
	if not e.k.has("marks"): return
	for name in e.k.marks: (e.k.marks[name].mi as MeshInstance3D).transparency = clampf(1.0 - alpha, 0.0, 1.0)

# ---- brick figures (BrickArt: 1.64.0): chips of the part a shot strikes (yellow off its head, its body's colour off its
# body and arms, its legs' off its hips and legs) and a tick; a shot at its head knocks it back on its neck (ToyFoes'
# pose); its body cracks as it is worn down
func _hit_brick(e: Enemies.Foe, at: Vector3, dir: Vector3, weak: bool) -> void:
	var k := e.k; var y := (at.y - e.pos.y) / maxf(e.scale, 0.01)
	var col := Color(BrickArt.YELLOW) if (weak or y > BrickArt.NECK) else Color(str(k.get("acc", BrickArt.BLUE)) if y < BrickArt.WAIST else str(k.get("tint", BrickArt.RED)))
	for i in 3: bit(at, Color(col, 1.0), rnd(0.35, 0.6), -dir * rnd(0.5, 2.0) + _rv(2.2, 1.0, 3.6), 0.03, 0.025, 15.0)
	snd("toy_stud", at, 0.6, 0.06, rnd(0.95, 1.3))
	if weak: k.kick = 1.0
	dress(e)

## the cracks in a brick figure's body go by its health: the first across its chest once a third of it is gone, more (round
## to its back) at two thirds, each with a crack of its plastic; mended, they are gone
func dress(e: Enemies.Foe) -> void:
	if e.type != "brick" or e.g == null or not e.k.has("blk"): return
	var k := e.k; var f := e.hp / maxf(e.max_hp, 1.0); var st := 0 if f > 0.667 else (1 if f > 0.334 else 2)
	if st == int(k.get("crack", 0)): return
	if st > int(k.get("crack", 0)) and on() and e.g.visible: snd("toy_bcrack", e.pos + Vector3(0, 1.0 * e.scale, 0), 0.8, 0.05)
	k.crack = st; BrickArt.set_cracks(k.blk, st)

# ---- wind-up robots: its clear cover jumps open on its hinge (along its foot, in front) over the gears and the board, its
# face winces, and it sparks; the worse off, the wider the cover gapes
func _hit_rc(e: Enemies.Foe, at: Vector3) -> void:
	var k := e.k
	if not k.has("bot"): return
	var R: Dictionary = k.bot
	if not k.has("panel"): k.panel = R.hinge; k.pan = 0.0
	k.pan_v = float(k.get("pan_v", 0.0)) + rnd(5.0, 8.0)
	R.face_hold = 0.45; ToyBot.set_face(R, "hurt")
	for i in 3: bit(at, Color(0.65, 0.88, 1.0, 1.0), rnd(0.1, 0.2), _rv(3.0, -0.5, 3.0), 0.035, 0.008, 3.0, true)
	bit(at, Color(1.0, 0.85, 0.35, 1.0), 0.3, _rv(1.5, 0.5, 2.0), 0.05, 0.01, 5.0, true)
	snd("toy_zap", at, 0.5, 0.12); _wake(e)

## how far the cover stands open when nothing shakes it
static func rc_gape(f: float) -> float: return 0.0 if f > 0.66 else (0.16 if f > 0.33 else 0.38)

# ---- action figures (the owner's film): where a shot strikes its plates, sparks, a chip of its plates and black bits, and a
# wisp of smoke
func _hit_figure(e: Enemies.Foe, at: Vector3, dir: Vector3) -> void:
	var col := Color(str(e.k.get("tint", "d62828")))
	for i in 5: bit(at, Color(1.0, rnd(0.62, 0.86), 0.32, 1.0), rnd(0.12, 0.26), -dir * rnd(1.2, 3.0) + _rv(2.4, 0.2, 2.6), 0.022, 0.005, 7.0, true)
	bit(at, Color(col, 1.0), rnd(0.3, 0.5), -dir * rnd(0.5, 1.4) + _rv(1.6, 0.6, 2.4), 0.03, 0.022, 14.0)
	for i in 2: bit(at, Color(0.07, 0.07, 0.075, 1.0), rnd(0.35, 0.6), -dir * rnd(0.6, 1.8) + _rv(1.8, 0.8, 2.8), 0.02, 0.016, 15.0, false)
	bit(at, Color(0.62, 0.63, 0.65, 0.34), rnd(0.9, 1.3), Vector3(rnd(-0.12, 0.12), rnd(0.35, 0.6), rnd(-0.12, 0.12)), 0.04, rnd(0.16, 0.22), -0.15, false, 0.7)

# ---------------- what a weapon leaves on a toy ----------------
const GOO_COL := {"cola": Color(0.5, 0.25, 0.08), "grape": Color(0.5, 0.2, 0.7)}
func _wake(e: Enemies.Foe) -> void:
	if not active.has(e): active.push_back(e)

## soaked by the water gun: a wet shine, drips, and its feet squeak as it walks
func wet(e: Enemies.Foe) -> void:
	e.k.wet = WET_T; _skin(e); _wake(e)

## in a burst soda can's syrup: brown or purple and sticky, strings from its feet to the floor, bubbles rising
func goo(e: Enemies.Foe, flavour: String) -> void:
	var fresh: bool = float(e.k.get("goo_t", 0.0)) <= 0.0 or str(e.k.get("goo", "")) != flavour
	e.k.goo = flavour; e.k.goo_t = GOO_T
	if fresh: _skin(e); _wake(e); snd("toy_fizz", e.pos, 0.6, 0.6)

## which soda a can is: it goes by where it bursts (the same every time)
static func flavour(at: Vector3) -> String: return "grape" if (int(floor(absf(at.x) * 3.0)) + int(floor(absf(at.z) * 3.0))) % 2 == 0 else "cola"

## a can bursts: everyone in its puddle from the start
func soda(at: Vector3, r: float, units: Array) -> void:
	if not on(): return
	var fl := flavour(at); var c: Color = GOO_COL[fl]
	for i in 14: bit(at + Vector3(rnd(-0.4, 0.4), 0.2, rnd(-0.4, 0.4)), Color(c.lightened(0.15), 0.85), rnd(0.5, 0.9), _rv(3.2, 2.0, 5.5), 0.06, 0.03, 13.0)
	snd("toy_fizz", at, 1.0, 0.3)
	for u in units:
		if u.alive and Vector2(u.pos.x - at.x, u.pos.z - at.z).length() < r and absf(u.pos.y - at.y) < 1.2: goo(u, fl)

## you stand in the syrup: bubbles about your feet, and it fizzes
func goo_feet(at: Vector3, fl: String, dt: float) -> void:
	if not on(): return
	if rng.randf() < dt * 14.0: bit(at + Vector3(rnd(-0.5, 0.5), 0.05, rnd(-0.5, 0.5)), Color(1.0, 0.95, 0.85, 0.7), rnd(0.5, 0.9), Vector3(rnd(-0.1, 0.1), rnd(0.5, 1.1), rnd(-0.1, 0.1)), 0.02, 0.035, -0.6)
	if rng.randf() < dt * 5.0: bit(at + Vector3(rnd(-0.4, 0.4), 0.3, rnd(-0.4, 0.4)), Color(GOO_COL[fl], 0.8), 0.4, Vector3(0, -0.6, 0), 0.03, 0.02, 10.0)
	snd("toy_fizz", at, 0.7, 1.1)

## the toy flamethrower's fire is on it (called each frame it burns): its plastic scorches black, and smoke stands over it
func burning(e: Enemies.Foe, dt: float) -> void:
	if not on() or e.g == null: return
	e.k.char = minf(1.0, float(e.k.get("char", 0.0)) + dt / CHAR_T); e.k.smoke = SMOKE_AFTER; _skin(e); _wake(e)

static func skin_col(base: Color, wet_on: bool, goo_on: String, ch: int) -> Color:
	var c := base
	if wet_on: c = Color(c.r * 0.8, c.g * 0.84, c.b * 0.9)
	if goo_on != "": c = c.lerp(GOO_COL[goo_on], 0.6)
	if ch > 0: c = c.lerp(Color(0.035, 0.03, 0.03), [0.0, 0.4, 0.66, 0.85][ch])
	return Color(c.r, c.g, c.b, 1.0)
static func skin_rough(base: float, wet_on: bool, goo_on: String, ch: int) -> float:
	if ch >= 2: return 0.97
	if goo_on != "": return 0.16
	return 0.07 if wet_on else base

## a toy drawn in the art's material (ToyBot.mat: a robot, an action figure, a brick figure), its skins the art's own
static func art(e: Enemies.Foe) -> bool: return e.k.has("bot") or e.k.has("fig") or e.k.has("blk")

## the meshes of a toy that wear the shared skin (found once; what is added to it later is added here). A robot's: those
## in its paint (not its clear cover), its far meshes too
func _body(e: Enemies.Foe) -> Array:
	if not e.k.has("body"):
		var out := []; var base: Material = ToyBot.mat() if art(e) else tf.en._mat
		for n in e.g.find_children("*", "MeshInstance3D", true, false):
			if (n as MeshInstance3D).material_override == base: out.push_back(n)
		e.k.body = out
	return e.k.body

## the skin a toy wears now (for a part made new for it)
func _skin_of(e: Enemies.Foe) -> Material:
	if e.type == "soldier": return e.k.mat
	var key := str(e.k.get("skin", "s00"))
	if art(e): return ToyBot._skins.get(key, ToyBot.mat()) if key != "s00" else ToyBot.mat()
	return _mats[key] if (key != "s00" and _mats.has(key)) else tf.en._mat

## a toy's skin for what is on it now: dry or wet, clean or sticky, how badly scorched (a soldier has plastic of his own
## to change; the others share theirs, one skin for each state)
func _skin(e: Enemies.Foe) -> void:
	var k := e.k; var wet_on := float(k.get("wet", 0.0)) > 0.0; var goo_on := str(k.get("goo", "")) if float(k.get("goo_t", 0.0)) > 0.0 else ""
	var ch := int(floor(clampf(float(k.get("char", 0.0)), 0.0, 1.0) * 3.0 + 0.001))
	var key := "s%d%s%d" % [1 if wet_on else 0, goo_on, ch]
	if key == str(k.get("skin", "s00")): return
	k.skin = key
	if e.type == "soldier":
		var m: StandardMaterial3D = k.mat
		if not k.has("col0"): k.col0 = Color(m.albedo_color, 1.0); k.rough0 = m.roughness
		var c := skin_col(k.col0, wet_on, goo_on, ch); m.albedo_color = Color(c.r, c.g, c.b, m.albedo_color.a); m.roughness = skin_rough(float(k.rough0), wet_on, goo_on, ch)
		m.rim_enabled = (wet_on or goo_on != "") and ch < 2; m.rim = 0.9; m.rim_tint = 0.25
		return
	var mat: Material
	if art(e): mat = ToyBot.skin_mat(key, wet_on, goo_on != "", GOO_COL.get(goo_on, Color.WHITE), ch)   # (a robot, an action figure, a brick figure: their art's own skins)
	else: return   # (every toy of the room is drawn in its art's material or, a soldier, in plastic of its own: 1.64.0's brick figure was the last in the shared box material)
	for mi: MeshInstance3D in _body(e):
		if is_instance_valid(mi): mi.material_override = mat

## the strings of syrup between a walking toy's feet and the floor
func _strands(e: Enemies.Foe, show: bool) -> void:
	var k := e.k
	if not show or e.leg_l == null:
		if k.has("strands"):
			for n in k.strands: (n as Node3D).queue_free()
			k.erase("strands")
		return
	if not k.has("strands"):
		var made := []
		for i in 2:
			var mi := MeshInstance3D.new(); mi.mesh = _strand_mesh(); mi.material_override = _goo_mat(str(k.goo)); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.set_meta("no_cast", true); e.g.add_child(mi); made.push_back(mi)
		k.strands = made
	var legs := [e.leg_l, e.leg_r]; var lift := (floor_at(e.pos.x, e.pos.y, e.pos.z, e.R) - e.pos.y) / maxf(e.g.scale.y, 0.01)   # (the floor the blob lies on, in his own measure)
	if k.has("blk"):   # a brick figure: from the middle of each foot's sole (its legs swing stiff on their hinges, its body riding up on them)
		var by := (k.blk.body as Node3D).position.y
		for i in 2:
			var leg: Node3D = legs[i]; var mi: MeshInstance3D = k.strands[i]; var q := BrickArt.sole(leg.rotation.x)
			mi.visible = leg.is_visible_in_tree(); mi.position = Vector3(leg.position.x, lift, q.y); mi.scale = Vector3(1.0, maxf(by + q.x - lift, 0.02), 1.0)
		return
	if k.has("rig") or k.has("fig"):   # a plastic soldier, an action figure: from under each boot's sole
		var R: Dictionary = k.rig if k.has("rig") else k.fig; var ankle: float = ToyArt.S_ANKLE if k.has("rig") else FigureArt.ANKLE
		for i in 2:
			var ft: Node3D = R["foot_l" if i == 0 else "foot_r"]; var mi: MeshInstance3D = k.strands[i]; var sole := ft.position.y - ankle
			mi.visible = ft.is_visible_in_tree(); mi.position = Vector3(ft.position.x, lift, ft.position.z); mi.scale = Vector3(1.0, maxf(sole - lift, 0.02), 1.0)
		return
	for i in 2:
		var leg: Node3D = legs[i]; var mi: MeshInstance3D = k.strands[i]; var hip := leg.position.y; var s := leg.rotation.x
		var sole := hip - (hip - 0.02) * cos(s)
		mi.visible = leg.is_visible_in_tree(); mi.position = Vector3(leg.position.x, lift, -(hip - 0.02) * sin(s) * 0.85); mi.scale = Vector3(1.0, maxf(sole - lift, 0.02), 1.0)

func _goo_mat(fl: String) -> Material:
	if not _mats.has("goo" + fl):
		var m := Gfx.std(GOO_COL[fl], 0.14); m.cull_mode = BaseMaterial3D.CULL_DISABLED; _mats["goo" + fl] = m
	return _mats["goo" + fl]

## one string, a metre tall: two crossed strips, broad at the foot and at the floor and thin between, and a blob of
## syrup on the floor it rises from
var _strand: ArrayMesh = null
func _strand_mesh() -> ArrayMesh:
	if _strand != null: return _strand
	var vs := PackedVector3Array(); var ns := PackedVector3Array(); var idx := PackedInt32Array(); var rows := [[0.0, 0.085], [0.5, 0.022], [1.0, 0.07]]
	for ax in 2:
		var side := Vector3.RIGHT if ax == 0 else Vector3.BACK; var nrm := Vector3.BACK if ax == 0 else Vector3.RIGHT; var o := vs.size()
		for r: Array in rows: vs.append_array([Vector3(0, r[0], 0) - side * float(r[1]), Vector3(0, r[0], 0) + side * float(r[1])]); ns.append_array([nrm, nrm])
		for j in 2: idx.append_array([o + j * 2, o + j * 2 + 1, o + j * 2 + 3, o + j * 2, o + j * 2 + 3, o + j * 2 + 2])
	var c := vs.size(); vs.push_back(Vector3(0, 0.012, 0)); ns.push_back(Vector3.UP)   # the blob: eight sides, a little off round
	for i in 8: var a := TAU * i / 8.0; vs.push_back(Vector3(cos(a) * (0.2 if i % 2 == 0 else 0.15), 0.012, sin(a) * (0.17 if i % 3 == 0 else 0.21))); ns.push_back(Vector3.UP)
	for i in 8: idx.append_array([c, c + 1 + (i + 1) % 8, c + 1 + i])
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = vs; arr[Mesh.ARRAY_NORMAL] = ns; arr[Mesh.ARRAY_INDEX] = idx
	_strand = ArrayMesh.new(); _strand.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); return _strand

## each toy with something on it: the water dries, the syrup wears off, the smoke thins, a robot's cover settles on its spring
func _toys(dt: float) -> void:
	for i in range(active.size() - 1, -1, -1):
		var e: Enemies.Foe = active[i]
		if not e.alive or e.g == null or not is_instance_valid(e.g): active.remove_at(i); continue
		var k := e.k; var busy := false; var seen: bool = e.g.visible and not bool(k.get("gone", false)); var top := Vector3(e.pos.x, e.pos.y + e.H * 0.92, e.pos.z)
		var w := float(k.get("wet", 0.0))
		if w > 0.0:
			w -= dt; k.wet = w; busy = true
			if w <= 0.0: _skin(e)
			elif seen:
				k.drip = float(k.get("drip", 0.0)) - dt
				if float(k.drip) <= 0.0: k.drip = rnd(0.12, 0.3); bit(e.pos + Vector3(rnd(-e.R, e.R), rnd(0.3, 1.0) * e.H, rnd(-e.R, e.R)), Color(0.55, 0.78, 1.0, 0.75), 0.5, Vector3(0, -0.5, 0), 0.03, 0.02, 12.0)
				var ph := int(floor(e.walk / PI))   # a squeak at each step
				if ph != int(k.get("sq", ph)): snd("toy_squeak", e.pos, 0.55, 0.11)
				k.sq = ph
		var g := float(k.get("goo_t", 0.0))
		if g > 0.0:
			g -= dt; k.goo_t = g; busy = true
			if g <= 0.0: _skin(e); _strands(e, false)
			else:
				_strands(e, seen)
				k.fizz = float(k.get("fizz", 0.0)) - dt
				if seen and float(k.fizz) <= 0.0:
					k.fizz = rnd(0.07, 0.16)
					bit(e.pos + Vector3(rnd(-e.R, e.R), rnd(0.02, 0.5), rnd(-e.R, e.R)), Color(1.0, 0.95, 0.85, 0.7), rnd(0.5, 0.9), Vector3(rnd(-0.1, 0.1), rnd(0.5, 1.1), rnd(-0.1, 0.1)), 0.02, 0.035, -0.6)
		var sm := float(k.get("smoke", 0.0))
		if sm > 0.0:
			var alight := e.burn_t > 0.0
			if not alight: sm -= dt; k.smoke = sm
			busy = true; k.smoke_e = float(k.get("smoke_e", 0.0)) - dt
			if seen and float(k.smoke_e) <= 0.0:
				k.smoke_e = 0.07 if alight else 0.15
				bit(top + Vector3(rnd(-0.12, 0.12), 0.0, rnd(-0.12, 0.12)), Color(0.07, 0.07, 0.08, 0.5 if alight else 0.3), rnd(1.1, 1.6), Vector3(rnd(-0.15, 0.15), rnd(1.5, 2.3), rnd(-0.15, 0.15)), 0.09, rnd(0.3, 0.42), -0.25, false, 0.5)
		if k.has("panel"):
			var f := e.hp / maxf(e.max_hp, 1.0); var rest := rc_gape(f); var pan := float(k.pan); var pv := float(k.get("pan_v", 0.0))
			pv += ((rest - pan) * 90.0 - pv * 9.0) * dt; pan += pv * dt
			if pan < 0.0: pan = 0.0; pv = absf(pv) * 0.3
			k.pan = pan; k.pan_v = pv; (k.panel as Node3D).rotation.x = pan   # (it falls open forward)
			if absf(pan - rest) > 0.003 or absf(pv) > 0.03: busy = true
			if f < 0.5:   # half broken: it goes on sparking
				busy = true; k.zap = float(k.get("zap", 0.6)) - dt
				if seen and float(k.zap) <= 0.0:
					k.zap = rnd(0.5, 1.4); var at := e.g.global_transform * ToyBot.up_point(k.bot, Vector3(rnd(-0.15, 0.15), rnd(0.15, 0.45), 0.2))   # (out of its chest)
					for j in 2: bit(at, Color(0.65, 0.88, 1.0, 1.0), rnd(0.1, 0.2), _rv(2.4, 0.5, 3.0), 0.035, 0.008, 3.0, true)
					snd("toy_zap", at, 0.3, 0.4)
		if not busy: active.remove_at(i)

# ---------------- a fall ----------------
## a toy has fallen: its kind's own way of going (seen: it was in sight; out of sight it is simply gone)
func fell(e: Enemies.Foe, weak: bool, dir, seen := true) -> void:
	if LivingFoes.owns(e.type): LivingBreak.fell(self, e, weak, dir, seen); return
	if KitchenFoes.owns(e.type): KitchenBreak.fell(self, e, weak, dir, seen); return
	if GiantBoss.owns(e.type): GiantBoss.fell(e); return
	if not e.toy or e.g == null: return
	if not on(): return   # (nowhere but the toy room: it falls as anyone does)
	var k := e.k; active.erase(e); _strands(e, false); k.dead = "gone"
	if not seen or e.vanish: e.g.visible = false; return
	if _made >= BURST:   # too many falling in this one moment to break each apart: this one goes in a burst of its own colours
		var col: Color = (k.mat as StandardMaterial3D).albedo_color if e.type == "soldier" else Color(str(k.get("tint", "d62828")))
		for i in 10: bit(Vector3(e.pos.x, e.pos.y + e.H * rnd(0.2, 0.9), e.pos.z), Color(col, 1.0), rnd(0.4, 0.8), _rv(3.0, 1.0, 5.0), 0.06, 0.04, 15.0)
		e.g.visible = false; stats.bursts = int(stats.bursts) + 1; return
	tf.near(e)   # (its parts, not the one mesh it was far off: the parts are what breaks)
	var d := Vector3(dir.x, 0.0, dir.z) if dir != null else Vector3.ZERO
	d = d.normalized() if d.length() > 0.01 else Vector3(-sin(e.yaw), 0.0, -cos(e.yaw))
	var blast: bool = tf.en.blast or tf.en.cause in ["rocket", "gl"]
	var mid := Vector3(e.pos.x, e.pos.y + e.H * 0.5, e.pos.z)
	match e.type:
		"soldier": _fall_soldier(e, d, blast)
		"figure": _fall_figure(e, d, mid)
		"rc":
			k.dead = "haywire"; k.dt = 0.0; k.yaw0 = e.yaw; k.wy = e.yaw; k.side = 1.0 if rng.randf() < 0.5 else -1.0; k.step = 0; k.sc = e.g.scale
			k.lift = floor_at(e.pos.x, e.pos.y, e.pos.z, e.R) - e.pos.y; snd("toy_unwind", mid, 1.0, 0.1)
			if k.has("bot"): ToyBot.set_lod(k.bot, 1); (k.bot.bomb as Node3D).visible = false; ToyBot.set_face(k.bot, "wow"); k.bot.face_hold = 99.0; k.lie = _bot_lie(e, float(k.side))
		_: _fall_brick(e, d, mid)

## its turn while it falls (from Enemies.update_dying): true once nothing more of it is to be moved from there
func dying(e: Enemies.Foe, dt: float) -> bool:
	if LivingFoes.owns(e.type): return LivingBreak.dying(self, e, dt)
	if KitchenFoes.owns(e.type): return KitchenBreak.dying(self, e, dt)
	if GiantBoss.owns(e.type): return GiantBoss.dying(e, dt)
	match str(e.k.get("dead", "")):
		"topple": return _topple(e, dt)
		"haywire": return _haywire(e, dt)
	return true

# ---- a plastic soldier: one stiff piece. it tips over on the edge of its base, as it stood; a blast throws it up, turning
func _fall_soldier(e: Enemies.Foe, d: Vector3, blast: bool) -> void:
	var k := e.k; var m: StandardMaterial3D = k.mat
	m.albedo_color.a = 1.0; m.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED; fade(e, 1.0)   # (fallen while it was see-through: whole again)
	var R: Dictionary = k.rig
	for c in e.g.get_children(): (c as Node3D).visible = c != R.base or bool(R.on_base)   # (his base only if he stood on it)
	(R.nade as Node3D).visible = false
	ToyArt.set_lod(R, 1)   # (a little coarser from here on: he becomes one mesh where he comes to lie)
	var air := e.pos.y > Phys.ground_at(e.pos.x, e.pos.y, e.pos.z, e.R) + 0.25
	if blast or air:
		var v := d * (rnd(3.0, 5.5) if blast else rnd(1.8, 2.8)) + Vector3(0, rnd(9.5, 12.5) if blast else rnd(2.5, 4.0), 0)
		var p := take(e.g, v, Vector3.UP.cross(d).normalized() * (rnd(9.0, 13.0) if blast else rnd(4.0, 6.5)) + Vector3(0, rnd(-3.0, 3.0), 0), "plastic")
		p.heavy = true; p.fuse = true; p.bounce = 0.28; k.dead = "thrown"; k.g_taken = true; return
	k.dead = "topple"; k.dt = 0.0; k.fall = d; k.sc = e.g.scale; k.hit = false; k.lie = lie_angle(e, d); k.lift = floor_at(e.pos.x, e.pos.y, e.pos.z, e.R) - e.pos.y

const TOPPLE := 0.5          # seconds from upright to the floor
## how far over it goes before something of it meets the floor: it lies on the edge of its base and on whatever of it
## comes down first (its head, falling on its back; a shoulder, falling sideways; its gun, falling on its face)
func lie_angle(e: Enemies.Foe, d: Vector3) -> float:
	var pivot := _pivot(e, d); var best := PI / 2.0 + 0.35
	var R: Dictionary = e.k.get("rig", {})
	if not R.is_empty():   # (his rounded parts: their own corners, at their coarsest; a box round a slanting limb stands out far past it)
		for it: Array in R.parts:
			var mi: MeshInstance3D = it[0]
			if not mi.is_visible_in_tree(): continue
			var gt := mi.global_transform
			for p: Vector3 in gt * ToyArt.corners(str(it[1])):   # (his corners read once: ToyFoes.warm; each moved as gt * v would, at once)
				var h := p.y - pivot.y
				if h > 0.08: best = minf(best, PI / 2.0 + atan2((pivot - p).dot(d), h))
		return clampf(best, 0.9, PI / 2.0 + 0.35)
	for c in e.g.find_children("*", "MeshInstance3D", true, false):
		var mi := c as MeshInstance3D
		if mi.mesh == null or not mi.is_visible_in_tree(): continue
		var bb := mi.mesh.get_aabb(); var gt := mi.global_transform
		for i in 8:
			var p: Vector3 = gt * bb.get_endpoint(i); var h := p.y - pivot.y
			if h > 0.08: best = minf(best, PI / 2.0 + atan2((pivot - p).dot(d), h))
	return clampf(best, 0.9, PI / 2.0 + 0.35)

## the edge of what he stands on, on the side he falls to: his base's (its peanut outline, ToyArt.base_outline), or off
## it (kneeling, running) his knees' and feet's, a little way out from him
var _outline := PackedVector2Array()
func _pivot(e: Enemies.Foe, d: Vector3) -> Vector3:
	var R: Dictionary = e.k.get("rig", {}); var sc := e.g.scale.x if e.g != null else 1.0
	if not R.is_empty() and not bool(R.get("on_base", true)): return e.pos + d * 0.2 * sc
	if _outline.is_empty(): _outline = ToyArt.base_outline(48)
	var fwd := Vector3(sin(e.yaw), 0.0, cos(e.yaw)); var side := Vector3(fwd.z, 0.0, -fwd.x); var dl := Vector2(d.dot(side), d.dot(fwd)); var reach := 0.0
	for q: Vector2 in _outline: reach = maxf(reach, q.x * dl.x + (0.02 - q.y) * dl.y)
	return e.pos + d * reach * sc

func _topple(e: Enemies.Foe, dt: float) -> bool:
	var k := e.k; k.dt = float(k.dt) + dt; var t := float(k.dt); var lie := float(k.lie); var ang := lie
	if t < TOPPLE: ang = lie * pow(t / TOPPLE, 2.2)
	elif t < TOPPLE + 0.24: ang = lie - 0.13 * sin((t - TOPPLE) / 0.24 * PI)   # one small bounce
	if t >= TOPPLE and not bool(k.hit): k.hit = true; snd("toy_clatter", e.pos, 1.0, 0.1)
	topple_pose(e, ang)
	if t < TOPPLE + 0.3: return false
	var p := take(e.g, Vector3.ZERO, Vector3.ZERO, "plastic"); p.heavy = true; p.state = REST; _file(p); fuse(p); k.g_taken = true
	return true

## the soldier as he stood, tipped by an angle about the edge of his base on the side he falls to
func topple_pose(e: Enemies.Foe, ang: float) -> void:
	var k := e.k; var d: Vector3 = k.fall; var axis := Vector3.UP.cross(d).normalized(); var pivot := _pivot(e, d); var R := Basis(axis, ang)
	var up := Vector3(0, float(k.get("lift", 0.0)) * clampf(ang / 0.5, 0.0, 1.0), 0)   # (up out of the rug's pile as he goes over)
	e.g.transform = Transform3D(R * Basis(Vector3.UP, e.yaw) * Basis.from_scale(k.sc), pivot + R * (e.pos - pivot) + up)

# ---- an action figure (the owner's film): it bursts apart at its joints with a pop, black bits and smoke. Its helmet (and
# the head in it) pops up out of it highest of all, comes down again by what is left of it and rolls a little on the way
# the shot went; its chest plate flies up and forward, its pack back, its shoulder pads and thigh plates out to its sides;
# its arms and legs come off, its gun drops, and what is left of its body falls where it stood: thirteen pieces, and a few
# of its black bits that lie about with them
const FIG_CHIPS := 5         # black bits left lying (more as specks that are gone as they land)
func _fall_figure(e: Enemies.Foe, d: Vector3, mid: Vector3) -> void:
	var k := e.k; var R: Dictionary = k.fig
	snd("toy_pop", mid, 1.0, 0.08); snd("toy_burst", mid, 1.0, 0.08)
	FigureArt.set_lod(R, 1)   # (a little coarser from here on, as a soldier is)
	var ch: Node3D = R.chute; ch.get_parent().remove_child(ch); ch.free()   # (its parachute gone with it: nothing of it in what lies about)
	var fwd := Vector3(sin(e.yaw), 0.0, cos(e.yaw)); var side := Vector3(fwd.z, 0.0, -fwd.x)   # (its left)
	var up := func(lo: float, hi: float) -> Vector3: return Vector3(0.0, rnd(lo, hi), 0.0)
	var spin := func(r: float) -> Vector3: return _rv(r, -r, r)
	# its arms and legs, each one piece of what it was jointed of
	var limbs := {}
	for sd: String in ["l", "r"]:
		limbs["arm_" + sd] = _group(R.upper, [R["uarm_" + sd], R["farm_" + sd], R["hand_" + sd]], "Arm_" + sd)
		var plate := take(R["tplate_" + sd], Vector3.ZERO, Vector3.ZERO)   # (its thigh plate off it first: a piece of its own)
		var s := 1.0 if sd == "l" else -1.0
		plate.v = side * s * rnd(1.6, 2.8) + fwd * rnd(0.4, 1.4) + d * rnd(0.3, 0.9) + up.call(3.2, 4.6); plate.w = spin.call(11.0)
		limbs["leg_" + sd] = _group(e.g, [R["thigh_" + sd], R["shin_" + sd], R["foot_" + sd]], "Leg_" + sd)
	var helm := take(R.head, d * rnd(0.4, 0.9) + _rv(0.3, 0.0, 0.0) + up.call(6.6, 7.8), spin.call(6.0))   # up out of it, highest of all, and down again by the heap
	helm.roll = 0.12; helm.bounce = 0.42
	take(R.chest, fwd * rnd(1.4, 2.4) + d * rnd(0.6, 1.4) + up.call(4.6, 5.8), spin.call(9.0))
	take(R.pack, -fwd * rnd(1.4, 2.4) + d * rnd(0.4, 1.0) + up.call(4.0, 5.2), spin.call(9.0))
	for sd: String in ["l", "r"]:
		var s := 1.0 if sd == "l" else -1.0
		take(R["pad_" + sd], side * s * rnd(2.2, 3.4) + d * rnd(0.3, 0.9) + up.call(4.2, 5.4), spin.call(12.0))
		take(limbs["arm_" + sd], side * s * rnd(1.8, 2.8) + d * rnd(0.5, 1.2) + up.call(2.8, 4.0), spin.call(8.0))
		take(limbs["leg_" + sd], side * s * rnd(1.0, 1.8) + d * rnd(0.4, 1.0) + up.call(1.6, 2.6), spin.call(6.0))
	take(R.gun, d * rnd(1.0, 2.0) + fwd * rnd(0.3, 0.9) + up.call(2.4, 3.4), spin.call(8.0))
	var body := take(R.pelvis, d * rnd(0.4, 1.0) + up.call(0.8, 1.5), spin.call(3.0))   # what is left of it, where it stood
	body.heavy = true; body.fuse = true; body.bounce = 0.22
	# black bits: a few lie about with the pieces, the rest specks; sparks, and smoke going up off it for a while
	for i in FIG_CHIPS:
		var at := Transform3D(Basis.from_euler(_rv(PI, -PI, PI)), mid + _rv(0.2, -0.3, 0.3))
		var c := make("tf_chip", [[0.034, 0.022, 0.028, 0, 0, 0, "1c1d1f"], [0.018, 0.018, 0.04, 0.008, 0.012, 0.0, "1c1d1f"]], at, _rv(3.2, 2.0, 5.0) + d * rnd(0.5, 1.5), spin.call(14.0))
		c.small = true; c.bounce = 0.4
	for i in 14: bit(mid + _rv(0.25, -0.4, 0.5), Color(0.06, 0.06, 0.065, 1.0), rnd(0.5, 0.9), _rv(3.6, 1.5, 5.5) + d * rnd(0.3, 1.2), 0.022, 0.018, 16.0, false)
	for i in 8: bit(mid + _rv(0.2, -0.2, 0.4), Color(1.0, rnd(0.6, 0.85), 0.3, 1.0), rnd(0.15, 0.3), _rv(4.0, 0.5, 4.5), 0.03, 0.006, 6.0, true)
	for i in 7:
		var life := rnd(1.2, 2.6)
		bit(mid + _rv(0.25, -0.3, 0.3), Color(0.55, 0.56, 0.58, rnd(0.28, 0.42)), life, Vector3(rnd(-0.25, 0.25), rnd(0.5, 1.1), rnd(-0.25, 0.25)), rnd(0.12, 0.2), rnd(0.45, 0.7), -0.12, false, 0.5)
	k.dead = "apart"
## nodes of it (meshes, joints) as one node, as they are (a limb that comes off whole)
func _group(parent: Node3D, nodes: Array, nm: String) -> Node3D:
	var n := Node3D.new(); n.name = nm; parent.add_child(n); n.global_transform = (nodes[0] as Node3D).global_transform
	for c: Node3D in nodes: c.reparent(n, true)
	return n

# ---- a wind-up robot: its key runs wild, it whirls three times round on its treads (they run against each other), puffs
# black out of its exhaust as its face goes out, and tips over onto its side (as far as what stands out of it there lets
# it: a shoulder, an elbow, a claw), losing the front wheel of the side that comes up
const WHIRL := 1.15
const TIP := 0.42
const TIP_X := ToyBot.TREAD_X + ToyBot.TREAD_W * 0.5   # it goes over on its tread's outer edge
func _haywire(e: Enemies.Foe, dt: float) -> bool:
	var k := e.k; k.dt = float(k.dt) + dt; var t := float(k.dt); var side := float(k.side); var R: Dictionary = k.bot
	var top: Vector3 = e.g.global_transform * ToyBot.up_point(R, ToyBot.EXHAUST) if e.g.is_inside_tree() else e.pos + Vector3(0, 0.9, 0)
	if e.head != null: e.head.rotation.z -= dt * 70.0 * clampf(1.4 - t / WHIRL, 0.0, 1.0)   # the key, unwinding
	if t < WHIRL:
		var u := t / WHIRL; var yaw := float(k.yaw0) + TAU * 3.0 * (2.0 * u - u * u); var turn := yaw - float(k.wy); k.wy = yaw
		ToyBot.roll(R, -turn * ToyBot.TREAD_X, turn * ToyBot.TREAD_X); ToyBot.spin(R, dt, 14.0 * (1.0 - u))
		e.g.rotation = Vector3(0.0, yaw, sin(t * 31.0) * 0.07 * (1.0 - u))
		if rng.randf() < dt * 9.0: bit(top, Color(1.0, 0.85, 0.35, 1.0), 0.3, _rv(2.0, 0.5, 2.5), 0.05, 0.01, 5.0, true)
		return false
	if int(k.step) == 0:   # the puff of black smoke, and its face goes out
		k.step = 1; snd("toy_puff", top, 1.0, 0.1); ToyBot.set_face(R, "dead")
		for i in 9: bit(top + Vector3(rnd(-0.12, 0.12), 0.0, rnd(-0.12, 0.12)), Color(0.05, 0.05, 0.06, 0.62), rnd(0.9, 1.5), Vector3(rnd(-0.5, 0.5), rnd(0.9, 2.2), rnd(-0.5, 0.5)), 0.14, rnd(0.45, 0.7), -0.3, false, 1.2)
	var lie := float(k.lie); var u2 := clampf((t - WHIRL) / TIP, 0.0, 1.0); var ang := lie * (1.0 - (1.0 - u2) * (1.0 - u2))
	if u2 >= 1.0: ang -= 0.1 * sin(clampf((t - WHIRL - TIP) / 0.2, 0.0, 1.0) * PI)   # it rocks once
	tip_pose(e, ang)
	if int(k.step) == 1 and u2 >= 0.5:   # the front wheel off the side that comes up, rolling away
		k.step = 2; var w: MeshInstance3D = R["wheel_" + ("r" if side > 0.0 else "l") + "f"]
		var yb := Basis(Vector3.UP, float(k.yaw0)); var go: Vector3 = yb * Vector3(-side * 0.55, 0.0, 0.83).normalized(); var ax := Vector3.UP.cross(go).normalized()
		var n := MeshInstance3D.new(); n.mesh = w.mesh; n.material_override = w.material_override; _root().add_child(n)
		n.global_transform = Transform3D(Basis(ax, Vector3.UP, go) * Basis.from_scale(k.sc), w.global_position if w.is_inside_tree() else e.pos)   # (upright, its axle across the way it goes)
		w.visible = false
		var wp := take(n, go * rnd(4.5, 6.5) + Vector3(0, rnd(1.5, 2.5), 0), Vector3.ZERO, "metal"); wp.roll = (ToyBot.WHEEL_R + 0.02) * float((k.sc as Vector3).x); wp.bounce = 0.4
		snd("toy_clatter", e.pos, 0.9, 0.1)
	if t < WHIRL + TIP + 0.22: return false
	var p := take(e.g, Vector3.ZERO, Vector3.ZERO, "metal"); p.heavy = true; p.state = REST; _file(p); fuse(p); k.g_taken = true
	return true

## how far over it goes (radians) before something of it meets the floor, going over on its tread's outer edge on that side:
## its parts' own corners at their coarsest, as it stands now (in its own frame)
func _bot_lie(e: Enemies.Foe, side: float) -> float:
	var R: Dictionary = e.k.bot; var best := PI / 2.0
	for it: Array in R.parts:
		var mi: MeshInstance3D = it[0]
		if not mi.visible or not (mi.get_parent() as Node3D).visible: continue
		var t := Transform3D.IDENTITY; var a: Node = mi
		while a != e.g and a != null: t = (a as Node3D).transform * t; a = a.get_parent()
		for q: Vector3 in t * ToyBot.corners(str(it[1]), str(R.tint)):   # (its corners read once: ToyBot.warm; each moved as t * v would, at once)
			if q.y > 0.08: best = minf(best, atan2(q.y, q.x * side - TIP_X))
	return clampf(best, 1.0, PI / 2.0)

## the robot lying over by an angle on its tread's outer edge, on the side it tips to
func tip_pose(e: Enemies.Foe, ang: float) -> void:
	var k := e.k; var side := float(k.side); var sc: Vector3 = k.get("sc", Vector3.ONE); var yb := Basis(Vector3.UP, float(k.yaw0)); var roll := Basis(Vector3.BACK, -side * ang)
	var pivot := Vector3(side * TIP_X * sc.x, 0.0, 0.0)
	e.g.transform = Transform3D(yb * roll * Basis.from_scale(sc), e.pos + yb * (pivot - roll * pivot) + Vector3(0, float(k.get("lift", 0.0)) * clampf(ang / 0.5, 0.0, 1.0), 0))

# ---- a brick figure (BrickArt: 1.64.0, the owner's film): shot through its chest it bursts. A flash and sparks where the
# shot went in; its body shatters into shards of its plastic, black round the hole; its head pops up out of it, highest of
# all, and comes down rolling; its pistol, its hands, its arms and its legs come off and fly; what is left of its body
# stands on its hips where it stood, its broken top black inside, and smokes for a while (and its head a little); black
# bits about
const BRICK_CHIPS := 5       # black bits left lying (a phone: 3; more as specks that are gone as they land)
const BRICK_SHARDS_PHONE := [0, 1, 2, 5, 7, 9]   # a phone's shards of its ten (BrickArt.shards): the front's middle, two of its sides, its back's, its top
const SMOKE_T := 4.0         # how long what is left of it smokes
func _fall_brick(e: Enemies.Foe, d: Vector3, _mid: Vector3) -> void:
	var k := e.k
	if not k.has("blk"): e.g.visible = false; k.dead = "apart"; return
	var R: Dictionary = k.blk; var mat := _skin_of(e); var tint := str(R.tint); var phone: bool = tf.en.phone
	BrickArt.set_lod(R, 1); BrickArt.set_cracks(R, 0)   # (a little coarser from here on, as a soldier is; its cracks go with its body)
	var bt: Transform3D = (R.body as Node3D).global_transform; var hole: Vector3 = bt * BrickArt.BLAST; var core: Vector3 = bt * Vector3(0.0, (BrickArt.CUT + BrickArt.NECK) * 0.5, 0.0)
	snd("toy_shatter", hole, 1.0, 0.08)
	var fwd := Vector3(sin(e.yaw), 0.0, cos(e.yaw)); var side := Vector3(fwd.z, 0.0, -fwd.x)   # (its left)
	var up := func(lo: float, hi: float) -> Vector3: return Vector3(0.0, rnd(lo, hi), 0.0)
	var spin := func(r: float) -> Vector3: return _rv(r, -r, r)
	# where the shot went in: a flash, sparks
	bit(hole, Color(1.0, 0.93, 0.72, 1.0), 0.1, Vector3.ZERO, 0.24, 0.05, 0.0, true)
	for i in 10: bit(hole, Color(1.0, rnd(0.55, 0.85), 0.25, 1.0), rnd(0.15, 0.35), _rv(4.0, 0.3, 4.0) + fwd * rnd(0.5, 2.0), 0.03, 0.006, 6.0, true)
	# its body, in shards out from its middle
	var all: Array = BrickArt.shards()
	for i: int in (BRICK_SHARDS_PHONE if phone else range(BrickArt.SHARDS)):
		var at: Transform3D = bt * ((all[i] as Dictionary).xf as Transform3D); var out := at.origin - core; out.y *= 0.5
		out = out.normalized() if out.length() > 0.02 else fwd
		var v: Vector3 = out * rnd(2.0, 3.8) + d * rnd(0.6, 1.8) + up.call(2.4, 4.6); v.y = minf(v.y, 5.6)   # (none of it goes up as fast as its head: its top's shard would)
		make_mesh(BrickArt.part("shard%d" % i, 1, tint), at, v, spin.call(13.0), "brick", mat)
	# what is left of its body, on its hips: one heavy piece where it stood
	(R.torso as Node3D).visible = false; (R.hips as Node3D).visible = false
	var stump := make_mesh(BrickArt.part("stump", 1, tint), bt, d * rnd(0.2, 0.5) + up.call(0.6, 1.1), spin.call(1.2), "brick", mat)
	stump.heavy = true; stump.bounce = 0.2
	# its head pops up out of it, highest of all, and comes down rolling
	var head := take(R.head, d * rnd(0.4, 0.9) + _rv(0.4, 0.0, 0.0) + up.call(6.8, 8.0), spin.call(7.0), "brick")
	head.roll = BrickArt.HEAD_R * e.scale; head.bounce = 0.42
	# its pistol out of its hand, its hands off its wrists, its arms off its shoulders, its legs off its hips
	take(R.gun, d * rnd(1.0, 2.0) + fwd * rnd(0.5, 1.2) + up.call(2.6, 3.6), spin.call(9.0), "brick")
	for sd: String in ["l", "r"]:
		var s := 1.0 if sd == "l" else -1.0
		take(R["hand_" + sd], side * s * rnd(2.2, 3.4) + d * rnd(0.4, 1.2) + up.call(3.8, 5.2), spin.call(12.0), "brick")
		take(R["arm_" + sd], side * s * rnd(1.8, 2.8) + d * rnd(0.4, 1.0) + up.call(3.0, 4.2), spin.call(9.0), "brick")
		take(R["leg_" + sd], side * s * rnd(0.8, 1.6) + d * rnd(0.3, 0.9) + up.call(1.4, 2.4), spin.call(6.0), "brick")
	# black bits: a few lie about with the pieces, the rest specks; specks of its plastic; a puff of smoke
	for i in (3 if phone else BRICK_CHIPS):
		var at := Transform3D(Basis.from_euler(_rv(PI, -PI, PI)), hole + _rv(0.15, -0.2, 0.15))
		var c := make("tf_chip", [[0.034, 0.022, 0.028, 0, 0, 0, "1c1d1f"], [0.018, 0.018, 0.04, 0.008, 0.012, 0.0, "1c1d1f"]], at, _rv(3.0, 2.0, 5.0) + d * rnd(0.5, 1.5), spin.call(14.0))
		c.small = true; c.bounce = 0.4
	var col := Color(str(k.get("tint", BrickArt.RED)))
	for i in 12: bit(hole + _rv(0.2, -0.3, 0.3), Color(0.06, 0.06, 0.065, 1.0), rnd(0.5, 0.9), _rv(3.4, 1.5, 5.2) + d * rnd(0.3, 1.2), 0.022, 0.018, 16.0, false)
	for i in 8: bit(hole + _rv(0.2, -0.2, 0.2), Color(col, 1.0), rnd(0.4, 0.7), _rv(3.0, 1.5, 5.0), 0.03, 0.026, 15.0)
	for i in 6: bit(hole + _rv(0.2, -0.2, 0.2), Color(0.5, 0.5, 0.52, rnd(0.3, 0.42)), rnd(1.2, 2.2), Vector3(rnd(-0.25, 0.25), rnd(0.5, 1.0), rnd(-0.25, 0.25)), rnd(0.12, 0.2), rnd(0.45, 0.7), -0.12, false, 0.5)
	smokes.push_back({"p": stump, "t": SMOKE_T, "e": 0.3}); smokes.push_back({"p": head, "t": SMOKE_T * 0.5, "e": 0.6})
	e.g.visible = false; k.dead = "apart"

## what is left of a burst brick figure goes on smoking a while (and its head): a thin wisp now and then, rising off it,
## thinner toward the end
func _smokes(dt: float) -> void:
	for i in range(smokes.size() - 1, -1, -1):
		var sm: Dictionary = smokes[i]; var p: Piece = sm.p; sm.t = float(sm.t) - dt
		if float(sm.t) <= 0.0 or p.state == GOING or not is_instance_valid(p.n): smokes.remove_at(i); continue
		sm.e = float(sm.e) - dt
		if float(sm.e) > 0.0: continue
		sm.e = rnd(0.11, 0.2); var a := 0.34 * clampf(float(sm.t) / 1.5, 0.0, 1.0)
		var at := p.n.position + Vector3(rnd(-0.06, 0.06), p.half.y * 0.8, rnd(-0.06, 0.06))
		bit(at, Color(0.24, 0.24, 0.25, a), rnd(1.4, 2.2), Vector3(rnd(-0.1, 0.1), rnd(0.45, 0.8), rnd(-0.1, 0.1)), 0.05, rnd(0.24, 0.36), -0.12, false, 0.6)

# ---------------- coming back: out of a package ----------------
const PACK_SHUT := 0.22      # the package stands shut round him this long
const PACK_OPEN := 0.5       # ...then its clear front, torn down the middle, swings away in two halves
const PACK_END := 1.45
## someone is back at his base: the package he comes in stands round him (a card behind, clear plastic in front and at
## the sides), is torn open and falls away. Nobody is held or moved by it
func pack(at: Vector3, fwd: Vector3, team: String, mine := false) -> void:
	if not on(): return
	var n := Node3D.new(); _root().add_child(n); n.position = at; n.rotation.y = atan2(fwd.x, fwd.z)   # (its front along the way he faces)
	var col := "3d7dca" if team == "us" else "e63946"
	var card := tf._node(n, Vector3(0, 0, -0.5), [[1.6, 2.6, 0.05, 0, 1.3, 0, col], [1.6, 0.42, 0.06, 0, 2.3, 0, "f4d35e"], [0.3, 0.1, 0.07, 0, 2.42, 0, "2b2d42"], [1.3, 0.12, 0.06, 0, 0.18, 0, "ffffff"]], "pk_card" + col)
	var halves := []
	for s: float in [-1.0, 1.0]:
		var hn := Node3D.new(); n.add_child(hn); hn.position = Vector3(s * 0.75, 0, -0.47)
		var mi := MeshInstance3D.new(); mi.mesh = half_mesh(s); mi.material_override = _clear_mat(); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.set_meta("no_cast", true); hn.add_child(mi); halves.push_back(hn)
	packs.push_back({"n": n, "t": 0.0, "halves": halves, "card": card, "mine": mine})
	snd("toy_rip", at + Vector3(0, 1.2, 0), 0.9 if mine else 0.7, 0.12); stats.packs = int(stats.packs) + 1
	for i in 6: bit(at + Vector3(rnd(-0.5, 0.5), rnd(0.8, 2.2), rnd(-0.2, 0.5)), Color(Color(col).lightened(0.4), 0.9), rnd(0.5, 0.9), _rv(1.6, 0.5, 2.5), 0.03, 0.02, 6.0)

func _packs(dt: float) -> void:
	for i in range(packs.size() - 1, -1, -1):
		var q: Dictionary = packs[i]; q.t = float(q.t) + dt; var t := float(q.t)
		var u := clampf((t - PACK_SHUT) / PACK_OPEN, 0.0, 1.0); var open := 1.0 - (1.0 - u) * (1.0 - u)
		for j in 2:
			var hn: Node3D = q.halves[j]; hn.rotation.y = (-1.0 if j == 0 else 1.0) * open * 2.1
			(hn.get_child(0) as MeshInstance3D).transparency = clampf((t - PACK_SHUT - 0.2) / 0.45, 0.0, 1.0)
			hn.visible = t < PACK_SHUT + 0.66
		var c: Node3D = q.card; var back := clampf((t - 0.95) / (PACK_END - 0.95), 0.0, 1.0)   # the card falls back and is gone
		c.rotation.x = -back * back * 1.45; c.scale = Vector3.ONE * (1.0 - back * back * 0.6)
		if t >= PACK_END: (q.n as Node3D).queue_free(); packs.remove_at(i)

## one half of the clear front: its side wall, its lid and the front with a jagged inner edge (where it was torn). The
## hinge it swings on is its back outer edge
static var _halves := {}
static func half_mesh(s: float) -> ArrayMesh:
	if _halves.has(s): return _halves[s]
	var vs := PackedVector3Array(); var ns := PackedVector3Array(); var idx := PackedInt32Array(); var Z := 0.92; var y0 := 0.12; var y1 := 2.32; var rows := 9
	var quad := func(a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3) -> void:
		var o := vs.size(); vs.append_array([a, b, c, d]); ns.append_array([n, n, n, n]); idx.append_array([o, o + 1, o + 2, o, o + 2, o + 3])
	quad.call(Vector3(0, y0, 0), Vector3(0, y0, Z), Vector3(0, y1, Z), Vector3(0, y1, 0), Vector3(s, 0, 0))   # the side
	var edge := func(j: int) -> float: return -s * 0.75 + (0.07 if j % 2 == 0 else -0.07)
	for j in rows - 1:
		var ya := lerpf(y0, y1, float(j) / (rows - 1)); var yb := lerpf(y0, y1, float(j + 1) / (rows - 1))
		quad.call(Vector3(0, ya, Z), Vector3(edge.call(j), ya, Z), Vector3(edge.call(j + 1), yb, Z), Vector3(0, yb, Z), Vector3(0, 0, 1))
	quad.call(Vector3(0, y1, 0), Vector3(0, y1, Z), Vector3(edge.call(rows - 1), y1, Z), Vector3(edge.call(rows - 1), y1, 0), Vector3(0, 1, 0))   # the lid
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = vs; arr[Mesh.ARRAY_NORMAL] = ns; arr[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); _halves[s] = m; return m

func _clear_mat() -> Material:
	if not _mats.has("clear"):
		var m := StandardMaterial3D.new(); m.albedo_color = Color(0.86, 0.95, 1.0, 0.32); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.roughness = 0.04; m.cull_mode = BaseMaterial3D.CULL_DISABLED
		_mats["clear"] = m
	return _mats["clear"]

# ---------------- clearing up ----------------
const CLAW_DOWN := 0.8
const CLAW_GRAB := 0.4
const CLAW_UP := 1.0
const CLAW_HIGH := 20.0
const CLAW_SIZE := 2.4       # it is a child's toy, and the toys are small beside it
const BROOM_T := 1.5
const BROOM_RUN := 14.0
## with enough lying about, every so often the fullest corner is cleared: in the open by a toy claw on a cable coming
## down for it, under something low (the bed, the bridge) by the shadow of a broom sweeping through
func _sweep(dt: float) -> void:
	if not claw.is_empty(): _claw(dt); return
	if not broom.is_empty(): _broom(dt); return
	if lying() < SWEEP_MIN: return
	sweep_t -= dt
	if sweep_t > 0.0: return
	sweep_t = SWEEP_EVERY
	var c = pile()
	if c == null: return
	stats.sweeps = int(stats.sweeps) + 1
	if Phys.ceil_at(c.x, c.y + 0.2, c.z, 0.8, 1.0) - c.y > 9.0: _claw_start(c)
	else: _broom_start(c)

## the middle of the fullest corner: where the most pieces lie within a square and those next to it
func pile():
	var best := Vector2i.ZERO; var best_n := 0
	for c: Vector2i in cells:
		var n := 0
		for dx in [-1, 0, 1]:
			for dz in [-1, 0, 1]: n += (cells.get(c + Vector2i(dx, dz), []) as Array).size()
		if n > best_n: best_n = n; best = c
	if best_n == 0: return null
	var first: Vector3 = ((cells[best] as Array)[0] as Piece).n.position; var sum := Vector3.ZERO; var cnt := 0
	for p in _reach(first): sum += p.n.position; cnt += 1
	if cnt == 0: return null
	var mid := sum / cnt; mid.y = first.y - ((cells[best] as Array)[0] as Piece).half.y
	return mid

## the pieces lying within the sweep's reach of a place, on its level
func _reach(c: Vector3) -> Array:
	var out := []
	for p in pieces:
		var q := p.n.position
		if p.state == REST and absf(q.y - c.y) < 2.0 and Vector2(q.x - c.x, q.z - c.z).length() < SWEEP_R: out.push_back(p)
	return out

func _claw_start(c: Vector3) -> void:
	var n := Node3D.new(); _root().add_child(n); n.position = c + Vector3(0, CLAW_HIGH, 0); n.scale = Vector3.ONE * CLAW_SIZE
	tf._node(n, Vector3.ZERO, [[0.9, 0.4, 0.9, 0, 0.3, 0, "8d99ae"], [0.5, 0.3, 0.5, 0, 0.65, 0, "5a6270"], [0.1, 26.0, 0.1, 0, 13.8, 0, "3a3d42"], [0.34, 0.12, 0.34, 0, 0.06, 0, "e63946"]], "claw_hub")
	var fingers := []
	for i in 3:
		var a := TAU * i / 3.0; var f := tf._node(n, Vector3(sin(a) * 0.36, 0.2, cos(a) * 0.36), [[0.12, 0.95, 0.12, 0, -0.45, 0, "c9ced6"], [0.12, 0.12, 0.44, 0, -0.9, -0.17, "c9ced6"], [0.16, 0.16, 0.16, 0, 0.0, 0, "5a6270"]], "claw_finger")
		f.rotation_order = EULER_ORDER_YXZ; f.rotation = Vector3(-0.6, a, 0.0); fingers.push_back(f)   # (hanging outwards: open)
	claw = {"n": n, "at": c, "t": 0.0, "fingers": fingers, "held": [], "step": 0}
	snd("toy_crane", c + Vector3(0, 2.0, 0), 1.0, 0.2)

func _claw(dt: float) -> void:
	claw.t = float(claw.t) + dt; var t := float(claw.t); var n: Node3D = claw.n; var c: Vector3 = claw.at; var low := c.y + 0.95 * CLAW_SIZE; var grip := -0.6
	if t < CLAW_DOWN:
		var u := t / CLAW_DOWN; n.position.y = lerpf(c.y + CLAW_HIGH, low, 1.0 - (1.0 - u) * (1.0 - u))
	elif t < CLAW_DOWN + CLAW_GRAB:
		if int(claw.step) == 0:   # it closes on everything within reach
			claw.step = 1
			for p: Piece in _reach(c + Vector3(0, 0.3, 0)):
				_unfile(p); p.state = HELD; p.v = p.n.position; p.off = Vector3(rnd(-0.9, 0.9), rnd(-1.9, -0.7), rnd(-0.9, 0.9)); (claw.held as Array).push_back(p)
			snd("toy_rattle", c, 0.9, 0.05, 0.8)
		var u := (t - CLAW_DOWN) / CLAW_GRAB; var e := u * u * (3.0 - 2.0 * u); n.position.y = low; grip = lerpf(-0.6, 0.28, e)
		for p: Piece in claw.held: p.n.position = (p.v as Vector3).lerp(n.position + p.off, e); p.n.scale = Vector3.ONE * lerpf(1.0, 0.7, e)
	else:
		if int(claw.step) == 1: claw.step = 2; snd("toy_crane", c + Vector3(0, 2.0, 0), 0.8, 0.2, 1.25)
		var u := clampf((t - CLAW_DOWN - CLAW_GRAB) / CLAW_UP, 0.0, 1.0); n.position.y = lerpf(low, c.y + CLAW_HIGH + 2.0, u * u); grip = 0.28
		for p: Piece in claw.held: p.n.position = n.position + p.off
		if u >= 1.0:
			for p: Piece in claw.held: p.n.queue_free(); pieces.erase(p)
			n.queue_free(); claw = {}; return
	for f: Node3D in claw.fingers: f.rotation.x = grip

func _broom_start(c: Vector3) -> void:
	var dir := Vector3(1, 0, 0) if rng.randf() < 0.5 else Vector3(0, 0, 1)
	if rng.randf() < 0.5: dir = -dir
	var n := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(7.0, 5.0); n.mesh = pm; n.material_override = _shadow_mat(); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_root().add_child(n); n.position = c - dir * (BROOM_RUN * 0.5) + Vector3(0, 0.06, 0); n.rotation.y = atan2(dir.x, dir.z)   # (the picture's top leads)
	broom = {"n": n, "at": c, "dir": dir, "t": 0.0, "left": _reach(c + Vector3(0, 0.3, 0))}
	snd("toy_sweep", c, 1.0, 0.2)

func _broom(dt: float) -> void:
	broom.t = float(broom.t) + dt; var u := clampf(float(broom.t) / BROOM_T, 0.0, 1.0); var n: Node3D = broom.n; var c: Vector3 = broom.at; var dir: Vector3 = broom.dir
	var along := (u - 0.5) * BROOM_RUN; n.position = c + dir * along + Vector3(0, 0.06, 0)
	Gfx.set_alpha((n as MeshInstance3D).material_override, clampf(minf(u, 1.0 - u) * 6.0, 0.0, 1.0))
	var left: Array = broom.left
	for i in range(left.size() - 1, -1, -1):   # what the brush has reached goes with it
		var p: Piece = left[i]
		if p.state != REST: left.remove_at(i); continue
		if (p.n.position - c).dot(dir) < along + 1.6: _go(p, 0.32); p.v = dir * (BROOM_RUN / BROOM_T) + Vector3(0, 1.2, 0); left.remove_at(i)
	if u >= 1.0: n.queue_free(); broom = {}

## the broom's shadow: the head of the brush across the front, the handle running back from its middle
static func shadow_image() -> Image:
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for y in 64:
		for x in 64:
			var px := (x + 0.5) / 64.0; var py := (y + 0.5) / 64.0
			var head := smoothstep(0.02, 0.1, px) * smoothstep(0.98, 0.9, px) * smoothstep(0.03, 0.1, py) * smoothstep(0.42, 0.3, py)
			var handle := smoothstep(0.06, 0.02, absf(px - 0.5)) * smoothstep(0.24, 0.32, py) * smoothstep(1.0, 0.9, py)
			img.set_pixel(x, y, Color(0, 0, 0, maxf(head, handle * 0.9) * 0.5))
	img.generate_mipmaps(); return img

func _shadow_mat() -> Material:
	if not _mats.has("shadow"):
		var m := Gfx.unlit(Color(0, 0, 0, 1), false); m.albedo_texture = ImageTexture.create_from_image(shadow_image()); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED; _mats["shadow"] = Gfx.see_through(m)
	return _mats["shadow"]

# ---------------- each frame ----------------
func tick(dt: float) -> void:
	if not on():
		if root != null: clear()
		return
	clock += dt; _made = 0
	var cast_now: bool = not tf.en.phone and tf.en.esh > 0.0
	if cast_now != _cast_on:
		_cast_on = cast_now
		if root != null and is_instance_valid(root): root.set_meta("shadow", cast_now); ToyFoes.cast_all(root, cast_now)
	if _warm_n > 0:
		_warm_n -= 1
		if _warm_n == 0 and _warm != null and is_instance_valid(_warm): _warm.queue_free(); _warm = null
	if not active.is_empty(): _toys(dt)
	if not pieces.is_empty(): _pieces(dt)
	if not packs.is_empty(): _packs(dt)
	if not smokes.is_empty(): _smokes(dt)
	_sweep(dt)
	if cells.is_empty(): return
	# who treads on what lies about: you at every step, the toys five times a second
	var pl := tf.player
	if pl != null and pl.grounded and not pl.out and Vector2(pl.vel.x, pl.vel.z).length() > 0.6: tread(pl.pos, pl.vel, 0.42)
	_tread_t -= dt
	if _tread_t > 0.0: return
	_tread_t = 0.2
	for e in tf.en.list: _unit_tread(e)
	if tf.tm != null:
		for a in tf.tm.allies: _unit_tread(a)

func _unit_tread(e: Enemies.Foe) -> void:
	if not e.alive or e.fly: return
	var k := e.k; var mv := Vector3(e.pos.x - float(k.get("tx", e.pos.x)), 0.0, e.pos.z - float(k.get("tz", e.pos.z))); k.tx = e.pos.x; k.tz = e.pos.z
	if mv.length() > 0.1: tread(e.pos, mv / 0.2, e.R + 0.1)
