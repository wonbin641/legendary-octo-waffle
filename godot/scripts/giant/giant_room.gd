class_name GiantRoom
extends ToyRoom
## Stage 5's toy room as the film of the giant has it (GiantFilm): the room he made, played in and breaks to pieces. The
## furniture is ToyRoom's own, drawn by its own calls where they put it, so the film's room is the room you played in,
## whatever becomes of that; only nothing here stands in anyone's way (the stage about to begin has its colliders laid
## already), and what he breaks is drawn as pieces of its own (Art): the wall he comes through, the upper bunk with its
## tower, telescope and stairs, the bridge of bricks, the bookcase's books.

const CUT := 41.0                      # where the upper bunk breaks (x)
const HOLE := [Vector2(51.4, 0.0), Vector2(50.4, 5.2), Vector2(51.9, 11.0), Vector2(49.9, 18.6), Vector2(51.6, 24.0), Vector2(50.8, 30.2), Vector2(53.6, 35.4), Vector2(56.4, 40.2), Vector2(60.2, 42.0), Vector2(63.8, 40.0), Vector2(66.0, 36.0), Vector2(68.4, 31.0), Vector2(67.2, 24.6), Vector2(68.8, 17.4), Vector2(67.0, 9.6), Vector2(68.2, 4.0), Vector2(67.4, 0.0)]   # the hole he makes in the north wall (x, y)
const HOLE_X := [47.0, 70.0]           # the part of the wall it is in
const GONE := ["block_-18_50", "block_-8_58", "block_8_40", "block_14_52", "block_24_44", "block_-24_40", "tacks_mid", "tacks_east"]   # (what of the rug's things his own play takes)

var fx: GiantFx; var root: Node3D
var bits := {}                         # what flies in numbers (GiantFx.Bits)
var piece := {}                        # what flies whole: name -> Piece
var R := RandomNumberGenerator.new()

# ---------------- the drawing, taken apart ----------------
class Art extends RoomArt:
	var books: Array = []                # the books on the shelves he strikes: [x0, x1, y0, y1, front, depth, colour]
	var treads: Array = []; var bricks: Array = []; var planks: Array = []   # [lo, hi, colour]
	func _in(n: String) -> String: var r := region; region = n; return r
	func headboard(x0: float, x1: float, z0: float, z1: float, top: float) -> void: var r := _in("headboard"); super.headboard(x0, x1, z0, z1, top); region = r
	func frame(x0: float, x1: float, z0: float, z1: float, y0: float, y1: float, u: float) -> void:
		if y0 < 20.0: super.frame(x0, x1, z0, z1, y0, y1, u); return
		var r := _in("bunkW"); super.frame(x0, CUT + 2.4, z0, z1, y0, y1, u); region = "bunkE"; super.frame(CUT - 2.4, x1, z0, z1, y0, y1, u); region = r
	func mattress(lo: Vector3, hi: Vector3) -> void:
		if lo.y < 20.0: super.mattress(lo, hi); return
		var r := _in("bunkW"); super.mattress(lo, Vector3(CUT, hi.y, hi.z)); region = "bunkE"; super.mattress(Vector3(CUT, lo.y, lo.z), hi); region = r
	func bunk_rail(lo: Vector3, hi: Vector3, gap := Vector2.ZERO) -> void:
		var r := _in("bunkW")
		if lo.x < CUT: super.bunk_rail(lo, Vector3(minf(hi.x, CUT), hi.y, hi.z), gap)
		if hi.x > CUT: region = "bunkE"; super.bunk_rail(Vector3(maxf(lo.x, CUT), lo.y, lo.z), hi, gap)
		region = r
	func lights(hooks: Array, sag := 0.55, every := 0.85) -> void:
		var r := _in("bunkW"); var w := hooks.filter(func(h: Vector3) -> bool: return h.x < CUT); var e := hooks.filter(func(h: Vector3) -> bool: return h.x >= CUT)
		super.lights(w, sag, every)
		if not e.is_empty(): region = "bunkE"; super.lights([w[w.size() - 1]] + e, sag, every)
		region = r
	func post(px: float, pz: float, top: float) -> void:   # (the west posts break off where their collar of bricks is)
		if px > 20.0: super.post(px, pz, top); return
		wood(Vector3(px, 0, pz), Vector3(px + 2.4, 13.0, pz + 2.4), HONEY, 1, 0.14)
		var r := _in("postS" if pz > 0.0 else "postN"); wood(Vector3(px, 13.0, pz), Vector3(px + 2.4, top - 3.0, pz + 2.4), HONEY, 1, 0.14); _cap(Vector3(px + 1.2, top - 3.0, pz + 1.2)); _collar(Vector3(px + 1.2, 14.0, pz + 1.2)); region = r
	func roll(lo: Vector3, hi: Vector3, c: Color) -> void: var r := _in("bunkW" if lo.y > 20.0 else region); super.roll(lo, hi, c); region = r
	func tower(lo: Vector3, hi: Vector3) -> void: var r := _in("tower"); super.tower(lo, hi); region = r
	func telescope(foot: Vector3, h: float, dir: Vector3) -> void: var r := _in("telescope"); super.telescope(foot, h, dir); region = r
	func tape_case(lo: Vector3, hi: Vector3) -> void: var r := _in("tape_case"); super.tape_case(lo, hi); region = r
	func tape(a: Vector3, b: Vector3) -> void: var r := _in("tape"); super.tape(a, b); region = r
	func lace(a: Vector3, b: Vector3, c: Color) -> void: var r := _in("lace"); super.lace(a, b, c); region = r
	func slide() -> void: var r := _in("slide"); super.slide(); region = r
	func tread(lo: Vector3, hi: Vector3, i: int) -> void: treads.push_back([lo, hi, HONEY.darkened(0.07 * (i % 2))]); var r := _in("stairs"); super.tread(lo, hi, i); region = r
	func handrail(p0: Vector3, p1: Vector3, posts: int) -> void: var r := _in("stairs"); super.handrail(p0, p1, posts); region = r
	func beam(p0: Vector3, p1: Vector3, w: float, h: float, c: Color, m := "wood") -> void: var r := _in("stairs" if region == "bed" else region); super.beam(p0, p1, w, h, c, m); region = r
	func wood(lo: Vector3, hi: Vector3, c: Color, grain := 0, bev := 0.12, skip := 0) -> void: var r := _in("stairs" if region == "bed" and lo.y > 20.0 else region); super.wood(lo, hi, c, grain, bev, skip); region = r
	func plank(lo: Vector3, hi: Vector3, i: int) -> void: planks.push_back([lo, hi, Color("e9c48e").darkened(0.06 * (i % 3))]); var r := _in("bridge"); super.plank(lo, hi, i); region = r
	func brick(lo: Vector3, hi: Vector3, c: Color, pitch := 0.8, studs := true) -> void:
		if region == "bridge": bricks.push_back([lo, hi, c])
		super.brick(lo, hi, c, pitch, studs)
	func spine_book(x0: float, x1: float, y0: float, y1: float, front: float, depth: float, c: Color, gilt: bool) -> void:
		var hit := x0 > -46.0 and x1 < -12.0; var r := _in("books" if hit else region); super.spine_book(x0, x1, y0, y1, front, depth, c, gilt); region = r
		if hit: books.push_back([x0, x1, y0, y1, front, depth, c])
	# the north wall in two parts, the skirting and the crown with it
	func _face(a: Vector3, b: Vector3, y0: float, y1: float) -> void:
		if a.z > -69.0 or b.z > -69.0: super._face(a, b, y0, y1); return
		super._face(a, Vector3(HOLE_X[0], 0, a.z), y0, y1); var r := _in("wall"); super._face(Vector3(HOLE_X[0], 0, a.z), b, y0, y1); region = r
	func _trim(shape: Array, sides: Array) -> void:
		super._trim(shape, sides.filter(func(i: int) -> bool: return i != 0 or shape == CROWN))
		if not (0 in sides) or shape == CROWN: return
		for s: Array in [[-HALF, 50.0, "walls"], [50.0, 68.6, "wall"], [68.6, HALF, "walls"]]:
			var r := _in(s[2]); var ra := PackedVector3Array(); var rb := PackedVector3Array()
			for q: Vector2 in shape: ra.push_back(Vector3(maxf(s[0], -HALF + q.x), q.y, -HALF + q.x)); rb.push_back(Vector3(minf(s[1], HALF - q.x), q.y, -HALF + q.x))
			k("paint").grid([ra, rb], TRIM); region = r

# ---------------- nothing here stands in the way ----------------
func solid(_x0: float, _y0: float, _z0: float, _x1: float, _y1: float, _z1: float, _kind := "concrete") -> Phys.Box: return null
func _cyl_solid(_at: Vector3, _r: float, _h: float) -> void: pass
func _ball_solid(_at: Vector3, _r: float) -> void: pass
func _steps(_x: float, _y: float, _z: float, _dir: String, _n: int, _rise: float, _run: float, _width: float) -> void: pass
func _spring(x: float, z: float, y: float, _vy: float) -> void: art.spring(x, z, y)
func _zip(_a: Vector3, _b: Vector3) -> void: pass
func _catapult(x: float, z: float, vel: Vector3) -> void: var B := Transform3D(Basis(Vector3.UP, atan2(vel.x, vel.z)), Vector3(x, 0, z)); CatArt.frame(art, B); CatArt.rig(G, B)
func _skip(what: String) -> bool: return what in GONE

# ---------------- a thing that flies whole ----------------
## how high it is t seconds after it was thrown up at vy from h over where it will lie, how long it has gone on, how much of
## its tumbling is done (GiantFx.FALL, here for the few that are nodes)
static func fall(t: float, h: float, vy: float, g: float) -> Vector3:
	var u1 := sqrt(maxf(vy * vy + 2.0 * g * h, 0.0001)); var t1 := (vy + u1) / g; var u2 := u1 * 0.30; var t2 := t1 + 2.0 * u2 / g; var u3 := u2 * 0.30; var t3 := t2 + 2.0 * u3 / g
	if t < t1: return Vector3(h + vy * t - 0.5 * g * t * t, t, 0.86 * t / t1)
	var s := minf(t, t3) - t1; var T := t3 - t1 + 0.02; var y := 0.0
	if t < t2: y = u2 * s - 0.5 * g * s * s
	elif t < t3: y = u3 * (t - t2) - 0.5 * g * (t - t2) * (t - t2)
	return Vector3(maxf(y, 0.0), t1 + 0.4 * (s - 0.5 * s * s / T), 0.86 + 0.14 * (1.0 - (1.0 - s / T) * (1.0 - s / T)))
class Piece:
	var n: Node3D; var home := Transform3D.IDENTITY; var box := AABB(); var t := -1.0; var v := Vector3.ZERO; var g := 38.0; var ax := Vector3.RIGHT; var turn := 0.0; var ground := 0.0; var from := Transform3D.IDENTITY; var low := 1.0; var spin := Vector3.ZERO; var landed := false; var weight := 1.0
	## thrown at v, tumbling 'turns' quarters about ax; it comes to rest on 'ground', its middle 'low' over it
	func fling(vel: Vector3, axis: Vector3, quarters: float, low_: float, ground_ := 0.0, g_ := 38.0) -> void: v = vel; ax = axis.normalized(); turn = quarters * PI / 2.0; low = low_; ground = ground_; g = g_; t = 0.0; from = n.transform; landed = false
	func step(dt: float) -> bool:   # (true: it struck the ground just now)
		if t < 0.0: return false
		t += dt; var f := GiantRoom.fall(t, maxf(from.origin.y - ground - low, 0.0), v.y, g); n.transform = Transform3D(Basis(ax, turn * f.z) * from.basis, Vector3(from.origin.x + v.x * f.y, ground + low + f.x, from.origin.z + v.z * f.y))
		if not landed and f.z >= 0.86: landed = true; return true
		return false
	func put(x: Transform3D) -> void: n.transform = x; t = -1.0

# ---------------- the room made ----------------
var whole := {}      # region -> its meshes
var castle: Array = []; var last_block: Piece; var cracks: Array = []; var holed: Node3D; var sagW: Node3D; var sagE: Node3D; var _sag := -1.0; var cars: Array = []

func make(parent: Node3D, fx_: GiantFx) -> void:
	fx = fx_; root = Node3D.new(); root.name = "GiantRoom"; parent.add_child(root); G = root; R.seed = 90; var was := RoomArt.map; RoomArt.use("giant"); art = Art.new(); var a := art as Art
	art.shell(true); _bed(); _desk(); _bridge(); _south(); _train(); _north(); art.flush(root); _apron()
	for key: String in art.drawn: var reg := key.trim_prefix("v:").get_slice("|", 0).trim_suffix("~"); if not whole.has(reg): whole[reg] = []
	for key: String in art.drawn: (whole[key.trim_prefix("v:").get_slice("|", 0).trim_suffix("~")] as Array).push_back(art.drawn[key])
	for nm: String in ["tower", "telescope", "tape_case", "postN", "postS", "pillow2"]: piece[nm] = _piece(nm)
	piece["lamp"] = _lamp()
	sagW = _hinge("bunkW", Vector3(11.0, 27.0, 0.0)); sagE = _hinge("bunkE", Vector3(61.0, 27.0, 0.0)); cars = train.cars; run_train(0.0)
	_make_bits(); _make_hole(); _make_castle(); RoomArt.use(was)
## the room goes on past its south wall, for a camera that stands back: the same boards, walls and ceiling
const BACK := 150.0
func _apron() -> void:
	var kf := RoomKit.new(); var x := -HALF
	while x < HALF - 0.1:
		var z := HALF - R.randf_range(0.0, 20.0)
		while z < BACK: var l := R.randf_range(26.0, 44.0); kf.box(Vector3(x + 0.05, -0.3, maxf(z, HALF) + 0.05), Vector3(x + 3.95, 0.0, z + l - 0.05), RoomArt.FLOOR_C.lerp(Color("85482a") if R.randf() < 0.5 else Color("b8774a"), R.randf_range(0.0, 0.55)), 2, 0.07, Vector2(R.randf() * 14.0, R.randf() * 3.0), 8); z += l
		x += 4.0
	var kw := RoomKit.new(); var kc := RoomKit.new()
	for s in [-1.0, 1.0]: kw.quad(Vector3(s * HALF, 0, HALF), Vector3(s * HALF, 0, BACK), Vector3(s * HALF, 46, BACK), Vector3(s * HALF, 46, HALF), Vector3(-s, 0, 0), RoomArt.WALL); kw.box(Vector3(s * HALF - 0.3, 0, HALF), Vector3(s * HALF + 0.3, 2.0, BACK), Color("f1ead9"), 2); kw.box(Vector3(s * HALF - 0.9, 44.2, HALF), Vector3(s * HALF + 0.9, 46, BACK), Color("f1ead9"), 2)
	kc.quad(Vector3(-HALF, 46, HALF), Vector3(HALF, 46, HALF), Vector3(HALF, 46, BACK), Vector3(-HALF, 46, BACK), Vector3.DOWN, RoomArt.CEIL.darkened(0.08))
	for q: Array in [[kf, "floor"], [kw, "paint"], [kc, "ceil"]]: var mi := MeshInstance3D.new(); mi.name = "Apron_" + q[1]; mi.mesh = (q[0] as RoomKit).mesh(); mi.material_override = RoomArt.mat(q[1]); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; root.add_child(mi)
## the meshes of a region under one node, whose place is the middle of them (or 'at')
func _gather(nm: String, at := Vector3.INF) -> Node3D:
	var n := Node3D.new(); n.name = nm.capitalize(); var b := AABB(); var first := true
	for mi: MeshInstance3D in whole.get(nm, []): b = mi.mesh.get_aabb() if first else b.merge(mi.mesh.get_aabb()); first = false
	n.position = b.get_center() if at == Vector3.INF else at; root.add_child(n)
	for mi: MeshInstance3D in whole.get(nm, []): mi.reparent(n, false); mi.position = -n.position
	n.set_meta("box", b); return n
func _piece(nm: String) -> Piece: var p := Piece.new(); p.n = _gather(nm); p.home = p.n.transform; p.box = p.n.get_meta("box"); return p
## the desk's lamp, in one
func _lamp() -> Piece:
	var p := Piece.new(); var n := Node3D.new(); n.name = "Lamp"; var own: Array = []; var b := AABB()
	for nm: String in ["LampMain", "LampDet", "LampGlow"]: var mi := root.get_node(nm) as MeshInstance3D; var q := AABB(mi.position + mi.mesh.get_aabb().position, mi.mesh.get_aabb().size); b = q if own.is_empty() else b.merge(q); own.push_back(mi)
	n.position = b.get_center(); root.add_child(n)
	for mi: MeshInstance3D in own: mi.reparent(n, false); mi.position -= n.position
	p.n = n; p.home = n.transform; p.box = b; return p
func _hinge(nm: String, at: Vector3) -> Node3D: return _gather(nm, at)
func show_(nm: String, on: bool) -> void:
	for mi: MeshInstance3D in whole.get(nm, []): mi.visible = on

# the shapes that fly in numbers
static func _mesh(kit: RoomKit, pages := PackedInt32Array()) -> ArrayMesh:
	var uv := PackedVector2Array(); uv.resize(kit.vs.size())
	for i in pages: uv[i] = Vector2(1, 0)
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = kit.vs; A[Mesh.ARRAY_NORMAL] = kit.ns; A[Mesh.ARRAY_COLOR] = kit.cs; A[Mesh.ARRAY_TEX_UV] = uv; A[Mesh.ARRAY_INDEX] = kit.idx; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A); return m
static func box_mesh(h: Vector3, bev: float) -> ArrayMesh: var k := RoomKit.new(); k.box(-h, h, Color.WHITE, 0, bev); return _mesh(k)
static func brick_mesh() -> ArrayMesh:   # (four studs by two)
	var k := RoomKit.new(); k.box(Vector3(-1.6, -0.5, -0.8), Vector3(1.6, 0.4, 0.8), Color.WHITE, 0, 0.05)
	for i in 4:
		for j in 2: k.cyl(Vector3(-1.2 + i * 0.8, 0.4, -0.4 + j * 0.8), 0.25, 0.25, 0.17, Color.WHITE, 8)
	return _mesh(k)
static func book_mesh() -> ArrayMesh:   # (a unit: x how thick, y how tall, z how deep, its spine to +z)
	var k := RoomKit.new(); k.box(Vector3(-0.42, -0.485, -0.485), Vector3(0.42, 0.485, 0.44), Color.WHITE, 1); var n := k.vs.size(); var pages := PackedInt32Array(range(n))
	k.box(Vector3(-0.5, -0.5, -0.5), Vector3(-0.40, 0.5, 0.5), Color.WHITE, 1); k.box(Vector3(0.40, -0.5, -0.5), Vector3(0.5, 0.5, 0.5), Color.WHITE, 1); k.box(Vector3(-0.42, -0.5, 0.42), Vector3(0.42, 0.5, 0.5), Color(0.92, 0.92, 0.92), 1); return _mesh(k, pages)
static func sheet_mesh() -> ArrayMesh:
	var k := RoomKit.new(); var rows := []
	for i in 5: rows.push_back(PackedVector3Array([Vector3(-0.5 + i * 0.25, sin(i * 0.9) * 0.05, -0.5), Vector3(-0.5 + i * 0.25, sin(i * 0.9 + 0.5) * 0.05, 0.0), Vector3(-0.5 + i * 0.25, sin(i * 0.9 + 1.0) * 0.06, 0.5)]))
	k.grid(rows, Color.WHITE); return _mesh(k)
## a lump of plaster or stone, or a splinter: a few flat faces, no two alike by its seed
static func lump_mesh(sd: int, s := Vector3.ONE, rough := 0.3) -> ArrayMesh:
	var r := RandomNumberGenerator.new(); r.seed = sd; var k := RoomKit.new(); var pts := PackedVector3Array(); var T := (1.0 + sqrt(5.0)) / 2.0
	for q: Vector3 in [Vector3(-1, T, 0), Vector3(1, T, 0), Vector3(-1, -T, 0), Vector3(1, -T, 0), Vector3(0, -1, T), Vector3(0, 1, T), Vector3(0, -1, -T), Vector3(0, 1, -T), Vector3(T, 0, -1), Vector3(T, 0, 1), Vector3(-T, 0, -1), Vector3(-T, 0, 1)]: pts.push_back(q.normalized() * 0.5 * r.randf_range(1.0 - rough, 1.0 + rough * 0.6) * s)
	for f: Array in [[0, 11, 5], [0, 5, 1], [0, 1, 7], [0, 7, 10], [0, 10, 11], [1, 5, 9], [5, 11, 4], [11, 10, 2], [10, 7, 6], [7, 1, 8], [3, 9, 4], [3, 4, 2], [3, 2, 6], [3, 6, 8], [3, 8, 9], [4, 9, 5], [2, 4, 11], [6, 2, 10], [8, 6, 7], [9, 8, 1]]:
		var a := pts[f[0]]; var b := pts[f[1]]; var c := pts[f[2]]; var n := (b - a).cross(c - a).normalized(); if n.dot(a + b + c) < 0.0: n = -n
		var sh := r.randf_range(0.82, 1.0); k.tri(a, b, c, n, Color(sh, sh, sh))
	return _mesh(k)
## a piece of masonry: a block with its corners knocked about, each face broken over its middle
static func chunk_mesh(sd: int, s := Vector3.ONE, rough := 0.16) -> ArrayMesh:
	var r := RandomNumberGenerator.new(); r.seed = sd; var k := RoomKit.new(); var P: Array = []
	for i in 8: P.push_back((Vector3(0.5 if i & 1 else -0.5, 0.5 if i & 2 else -0.5, 0.5 if i & 4 else -0.5) + Vector3(r.randf_range(-rough, rough), r.randf_range(-rough, rough), r.randf_range(-rough, rough))) * s)
	for f: Array in [[1, 3, 7, 5], [0, 4, 6, 2], [2, 6, 7, 3], [0, 1, 5, 4], [4, 5, 7, 6], [0, 2, 3, 1]]:
		var m := Vector3.ZERO
		for i: int in f: m += P[i] * 0.25
		m += m.normalized() * r.randf_range(-0.10, 0.09) + Vector3(r.randf_range(-0.12, 0.12), r.randf_range(-0.12, 0.12), r.randf_range(-0.12, 0.12)) * s
		for i in 4:
			var a: Vector3 = P[f[i]]; var b: Vector3 = P[f[(i + 1) % 4]]; var n := (b - a).cross(m - a).normalized(); if n.dot(m) < 0.0: n = -n
			var sh := r.randf_range(0.84, 1.0); k.tri(a, b, m, n, Color(sh, sh, sh))
	return _mesh(k)
func _make_bits() -> void:
	var W := {"wall": 69.0}
	bits.brick = GiantFx.Bits.new(fx, "Bricks", brick_mesh(), 420, 0.34, W); bits.plank = GiantFx.Bits.new(fx, "Planks", box_mesh(Vector3.ONE * 0.5, 0.03), 90, 0.6, W); bits.shard = GiantFx.Bits.new(fx, "Splinters", lump_mesh(5, Vector3(0.34, 0.3, 2.6), 0.45), 90, 0.7, W)
	bits.book = GiantFx.Bits.new(fx, "Books", book_mesh(), 130, 0.6, W); bits.sheet = GiantFx.Bits.new(fx, "Sheets", sheet_mesh(), 80, 0.85, {"wall": 69.0, "paper": true, "two": true}); bits.lump = GiantFx.Bits.new(fx, "Plaster", chunk_mesh(11, Vector3(1.0, 0.8, 0.5), 0.2), 230, 0.92, {"wall": 69.0, "grain": 0.5})
	bits.dart = GiantFx.Bits.new(fx, "Darts", dart_mesh(), 90, 0.75, {"wall": 69.0, "leaf": Color("e8742a")})
static func dart_mesh() -> ArrayMesh:   # (a foam dart lying along x: its tip keeps its orange)
	var k := RoomKit.new(); k.set_xf(Transform3D(Basis(Vector3.BACK, -PI / 2.0), Vector3(-0.62, 0, 0))); k.cyl(Vector3.ZERO, 0.17, 0.17, 0.95, Color.WHITE, 10, true, true); var n := k.vs.size(); k.lathe(Vector3(0, 0.95, 0), PackedVector2Array([Vector2(0.18, 0.0), Vector2(0.18, 0.18), Vector2(0.12, 0.28), Vector2(0.0, 0.31)]), Color.WHITE, 10); return _mesh(k, PackedInt32Array(range(n, k.vs.size())))

## the wall as it is once he has come through it: the same wall with a hole in it, its broken edge, cracks running from it,
## and the bright passage behind
func _make_hole() -> void:
	holed = Node3D.new(); holed.name = "Holed"; root.add_child(holed); holed.visible = false; var Z := -HALF; var out := PackedVector2Array([Vector2(HOLE_X[0], 0), Vector2(HOLE_X[0], 46), Vector2(HALF, 46), Vector2(HALF, 0)]); var hole := PackedVector2Array(HOLE); hole.reverse(); out.append_array(hole)
	var k := RoomKit.new(); var tri := Geometry2D.triangulate_polygon(out); var col := func(p: Vector2) -> Color: return RoomArt.WALL.darkened(0.1 * (1.0 - smoothstep(0.0, 18.0, p.y)))
	for i in tri.size() / 3:
		var q: Array = [out[tri[i * 3]], out[tri[i * 3 + 1]], out[tri[i * 3 + 2]]]; var o := k._v(Vector3(q[0].x, q[0].y, Z), Vector3.BACK, col.call(q[0]), q[0]); k._v(Vector3(q[1].x, q[1].y, Z), Vector3.BACK, col.call(q[1]), q[1]); k._v(Vector3(q[2].x, q[2].y, Z), Vector3.BACK, col.call(q[2]), q[2]); k._tri(o, o + 1, o + 2)
	var mid := Vector2(59.4, 20.0); var H := PackedVector2Array()   # (its edge, broken finer)
	for i in HOLE.size() - 1:
		for j in 4: var p := (HOLE[i] as Vector2).lerp(HOLE[i + 1], j / 4.0); H.push_back(p)
	H.push_back(HOLE[HOLE.size() - 1])
	for i in H.size() - 1:
		var a := H[i]; var b := H[i + 1]; var n2 := (mid - (a + b) * 0.5).normalized(); var n := Vector3(n2.x, n2.y, 0.35).normalized(); var ja := R.randf_range(0.3, 1.5); var jb := R.randf_range(0.3, 1.5); var c := Color("d9cdb6").darkened(R.randf_range(0.0, 0.18))
		var ai := a + (mid - a).normalized() * ja; var bi := b + (mid - b).normalized() * jb; k.quad(Vector3(a.x, a.y, Z + 0.02), Vector3(b.x, b.y, Z + 0.02), Vector3(bi.x, bi.y, Z - 0.9), Vector3(ai.x, ai.y, Z - 0.9), n, c); var br := Color("a5573a").darkened(R.randf_range(0.0, 0.35)); k.quad(Vector3(ai.x, ai.y, Z - 0.9), Vector3(bi.x, bi.y, Z - 0.9), Vector3(b.x, b.y, Z - 3.4), Vector3(a.x, a.y, Z - 3.4), n, br)
	var mi := MeshInstance3D.new(); mi.name = "Wall"; mi.mesh = k.mesh(); mi.material_override = RoomArt.mat("paint"); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED; holed.add_child(mi)
	var back := MeshInstance3D.new(); back.name = "Beyond"; var q := QuadMesh.new(); q.size = Vector2(44, 60); back.mesh = q; back.position = Vector3(59.4, 22.0, Z - 14.0); var bm := Gfx.unlit(Color.WHITE, false); var gr := Gradient.new(); gr.offsets = PackedFloat32Array([0.0, 0.45, 1.0]); gr.colors = PackedColorArray([Color("fffaf0"), Color("f7e4bd"), Color("b98d5a")]); var gt := GradientTexture2D.new(); gt.gradient = gr; gt.fill = GradientTexture2D.FILL_RADIAL; gt.fill_from = Vector2(0.5, 0.42); gt.fill_to = Vector2(0.5, 1.0); bm.albedo_texture = gt; back.material_override = bm; back.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; holed.add_child(back)
	# the cracks, in three goes: a few before he comes, more with each blow, all of them at the last
	for g in 3:
		var kc := RoomKit.new()
		for i in [7, 9, 17][g]:
			var a := R.randf() * TAU if g > 0 else R.randf_range(0.2, 2.9); var p := mid + Vector2(cos(a) * 3.0, sin(a) * 3.0) if g < 2 else (HOLE[R.randi_range(3, HOLE.size() - 4)] as Vector2); var d := Vector2(cos(a), sin(a)) if g < 2 else (p - mid).normalized(); var w := [0.17, 0.22, 0.20][g] as float; var n := [7, 9, 8][g] as int
			for j in n:
				var e := p + d.rotated(R.randf_range(-0.55, 0.55)) * R.randf_range(1.3, 2.7); e = e.clamp(Vector2(-60.0, 2.6), Vector2(69.0, 42.0)); var s := (e - p).orthogonal().normalized() * w * (1.0 - float(j) / n); var s1 := (e - p).orthogonal().normalized() * w * (1.0 - float(j + 1) / n)
				kc.quad(Vector3(p.x - s.x, p.y - s.y, Z + 0.05), Vector3(p.x + s.x, p.y + s.y, Z + 0.05), Vector3(e.x + s1.x, e.y + s1.y, Z + 0.05), Vector3(e.x - s1.x, e.y - s1.y, Z + 0.05), Vector3.BACK, Color("5a4a3a")); p = e
				if R.randf() < 0.3: d = d.rotated(R.randf_range(-0.5, 0.5))
		var cm := MeshInstance3D.new(); cm.name = "Cracks%d" % g; cm.mesh = kc.mesh(); cm.material_override = RoomArt.mat("paint"); cm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; cm.visible = false; root.add_child(cm); cracks.push_back(cm)

## what he builds on his rug: a castle of big blocks, the last of them in his hand
const CASTLE := [[-20.0, 0.0, "e63946"], [-15.6, 0.0, "3d7dca"], [-11.2, 0.0, "f4d35e"], [-6.8, 0.0, "5fbf8f"], [-17.8, 1.0, "f4d35e"], [-13.4, 1.0, "5fbf8f"], [-9.0, 1.0, "e63946"], [-15.6, 2.0, "3d7dca"], [-11.2, 2.0, "f77f00"], [-13.4, 3.0, "e63946"]]
const BLOCK := Vector3(4.2, 2.7, 4.2); const CASTLE_Z := 57.0
func _make_castle() -> void:
	for i in CASTLE.size():
		var c: Array = CASTLE[i]; var k := RoomArt.new(); k.keep = true; k.region = "castle"; k.brick(-BLOCK * 0.5, Vector3(BLOCK.x, BLOCK.y - 0.36, BLOCK.z) * 0.5, Color(c[2]), 1.4, true); var p := Piece.new(); p.n = Node3D.new(); p.n.name = "Block%d" % i; root.add_child(p.n)
		for key: String in k.kits: var mi := MeshInstance3D.new(); mi.mesh = (k.kits[key] as RoomKit).mesh(); mi.material_override = RoomArt.mat(key.get_slice("|", 1)); p.n.add_child(mi)
		p.home = Transform3D(Basis(Vector3.UP, R.randf_range(-0.06, 0.06)), Vector3(c[0], 0.1 + BLOCK.y * (0.5 + float(c[1])), CASTLE_Z)); p.put(p.home); p.box = AABB(-BLOCK * 0.5, BLOCK); castle.push_back(p)
	last_block = castle.pop_back()
func free_() -> void:
	RoomArt._other.erase("giant")
	if root != null: root.queue_free(); root = null

# ---------------- what happens to it ----------------
func run_train(dt: float) -> void:
	train.t += dt * train.speed
	for c: Dictionary in cars: var at: Array = _loop_at(train.t - c.off); (c.n as Node3D).position = at[0]; (c.n as Node3D).rotation = Vector3(0, at[1], 0)
func step(dt: float) -> Array:   # (what struck the ground just now)
	var hit := []
	for nm: String in piece: if (piece[nm] as Piece).step(dt): hit.push_back(piece[nm])
	for p: Piece in castle: if p.step(dt): hit.push_back(p)
	if last_block.step(dt): hit.push_back(last_block)
	if _sag >= 0.0:
		_sag += dt; var k := minf(_sag / 0.62, 1.0); k = k * k; var o := maxf(_sag - 0.62, 0.0); var b := absf(sin(o * 15.0)) * exp(-o * 6.0) * (1.0 if _sag > 0.62 else 0.0); k -= b * 0.10
		sagW.transform = Transform3D(Basis(Vector3.BACK, -0.235 * k), Vector3(11.0 - 0.6 * k, 27.0 - 11.6 * k, 0.0)); sagE.transform = Transform3D(Basis(Vector3.BACK, 0.30 * minf(k * 1.3, 1.0)), Vector3(61.0, 27.0, 0.0))
	return hit
func crack(n: int) -> void: for i in 3: (cracks[i] as MeshInstance3D).visible = i < n

## the mess you left when you went: his castle knocked over, the train off its track, bricks, darts and paper all about
func mess() -> void:
	var L := [[-24.0, 1.35, 60.5, 0.4, 0.0], [-19.0, 1.35, 55.5, 0.1, 0.0], [-11.0, 1.35, 62.0, 1.1, 0.0], [-7.4, 1.35, 57.0, 0.0, 0.0], [-18.2, 4.05, 56.0, 0.5, 0.0], [-2.0, 2.1, 61.5, 0.7, 1.0], [12.5, 1.35, 47.5, 0.3, 2.0], [-28.0, 2.1, 53.0, 1.0, 1.0], [-14.5, 2.4, 51.0, 0.6, 0.62]]
	for i in castle.size(): var q: Array = L[i]; (castle[i] as Piece).put(Transform3D(Basis(Vector3.UP, q[3]) * Basis(Vector3.BACK, float(q[4]) * PI / 2.0), Vector3(q[0], q[1], q[2])))
	last_block.put(Transform3D(Basis(Vector3.UP, 0.9) * Basis(Vector3.RIGHT, PI / 2.0), Vector3(7.5, 2.1, 60.5)))
	for i in cars.size(): var n: Node3D = cars[i].n; n.position = [Vector3(-3.0, 1.3, 47.5), Vector3(-10.5, 0.2, 43.0), Vector3(-17.0, 1.4, 39.5)][i]; n.rotation = [Vector3(0.0, 0.7, 1.57), Vector3(0.0, 1.2, 0.0), Vector3(0.0, 1.9, -1.57)][i]
	var cols := [RoomArt.RED, RoomArt.BLUE, RoomArt.YELLOW, RoomArt.GREEN]
	for i in 85: var a := R.randf() * TAU; var r := sqrt(R.randf()) * 30.0; _lie("brick", Vector3(-6.0 + cos(a) * r * 1.5, 0.6, 52.0 + sin(a) * r * 0.55), Vector3.ONE * (0.8 if i % 3 else 1.15), cols[i % 4], i % 5 == 0)
	for i in 70: _lie("dart", Vector3(R.randf_range(-46, 34), 0.28, R.randf_range(36, 67)), Vector3.ONE * 1.5, [Color("2d7dd2"), Color("2d7dd2"), Color("f4f1ea")][i % 3], false)
	for i in 14: _lie("sheet", Vector3(R.randf_range(-40, 30), 0.25, R.randf_range(36, 66)), Vector3(4.4, 3.0, 5.8), Color("efe8d6").darkened(0.03 * (i % 4)), false)
func _lie(k: String, at: Vector3, s: Vector3, c: Color, side: bool) -> void:
	var b := Basis(Vector3.UP, R.randf() * TAU) * Basis(Vector3.RIGHT, PI / 2.0 if side else 0.0); (bits[k] as GiantFx.Bits).lie(Transform3D(b * Basis.from_scale(s), at + Vector3(0, 0.3 if side else 0.0, 0)), c)
## things on the floor jump as he treads (a small hop for the castle's blocks)
func hop(v: float) -> void: for p: Piece in castle + [last_block]: p.fling(Vector3(0, v * R.randf_range(0.6, 1.1), 0), Vector3.RIGHT, 0.0, p.n.position.y, 0.0)

func _v(a: float, b: float) -> float: return R.randf_range(a, b)
## he comes through the wall
func burst() -> void:
	show_("wall", false); holed.visible = true; crack(3); cracks[0].visible = false; cracks[1].visible = false; var B: GiantFx.Bits = bits.lump; var hole := PackedVector2Array(HOLE)
	for i in 190:
		var p := Vector2(_v(50, 69), _v(0, 42)); if not Geometry2D.is_point_in_polygon(p, hole): p = Vector2(59.4 + _v(-7, 7), 20.0 + _v(-17, 17))
		var d := (p - Vector2(59.4, 24.0)) / 14.0; var s := (_v(0.8, 2.2) if i % 6 else _v(2.4, 4.4)); var c: Color = [RoomArt.WALL, Color("d9cdb6"), Color("cfc1a6"), Color("a5573a")][i % 4]; B.throw(Transform3D(Basis.from_euler(Vector3(_v(0, 6), _v(0, 6), _v(0, 6))) * Basis.from_scale(Vector3(s, s, s * _v(0.7, 1.2))), Vector3(p.x, p.y, -69.0)), Vector3(d.x * _v(10, 26) - _v(0, 16), d.y * _v(4, 16) + _v(2, 14), _v(16, 62)), c, 0.0)
	for i in 9: var a := TAU * i / 9.0; fx.dust(Vector3(59.4 + cos(a) * 11.0, 22.0 + sin(a) * 19.0, -67.0), 2, 15.0, 14.0, Color(0.93, 0.88, 0.80, 0.55), 2.2, 0.8, Vector3(cos(a) * 1.0 - 0.2, sin(a) * 0.7, 0.8))   # (off the hole's edges: he comes out of the middle of it)
	fx.dust(Vector3(59.4, 24.0, -66.0), 8, 16.0, 13.0, Color(0.93, 0.88, 0.80, 0.42), 0.8, 1.0, Vector3(-0.2, 0.1, 1.2)); fx.dust(Vector3(59.4, 2.0, -62.0), 12, 26.0, 15.0, Color(0.93, 0.88, 0.80, 0.55), 2.6, 0.3, Vector3(-0.2, 0.0, 0.7))

## both fists on the upper bunk: it breaks where they land, and what was on it goes up
func smash(at: Vector3) -> void:
	_sag = 0.0; show_("stairs", false); show_("tape", false); var a := art as Art
	(piece.tower as Piece).fling(Vector3(13.0, 31.0, 40.0), Vector3(0.8, 0.1, -0.7), 5.0, 3.6); (piece.telescope as Piece).fling(Vector3(-26.0, 30.0, 14.0), Vector3(0.5, 0.2, 1.0), 5.0, 1.2); (piece.tape_case as Piece).fling(Vector3(-20.0, 24.0, 34.0), Vector3(1, 0, 0.4), 4.0, 1.2); (piece.pillow2 as Piece).fling(Vector3(6.0, 22.0, 52.0), Vector3(1, 0.1, 0.2), 4.0, 1.3)
	(piece.postN as Piece).fling(Vector3(-15.0, 6.0, -5.0), Vector3(0, 0, 1), 1.0, 1.4); (piece.postS as Piece).fling(Vector3(-20.0, 9.0, 8.0), Vector3(1, 0, 0.3), 1.0, 1.4)
	for t: Array in a.treads: var lo: Vector3 = t[0]; var hi: Vector3 = t[1]; var c := (lo + hi) * 0.5; (bits.plank as GiantFx.Bits).throw(Transform3D(Basis.from_scale(hi - lo), c), Vector3(_v(-7, 7), _v(1, 15) * clampf(c.y / 24.0, 0.3, 1.0), _v(2, 17)), t[2], 0.0, _v(0.0, 0.18))
	var cols := [RoomArt.RED, RoomArt.YELLOW, RoomArt.BLUE]
	for i in 74: var p := Vector3(_v(14, 60), _v(28.6, 30), 30.0 if i % 3 else -30.0); var o := (p - at); o.y = 0.0; var f := clampf(1.3 - o.length() / 44.0, 0.35, 1.2); (bits.brick as GiantFx.Bits).throw(Transform3D(Basis(Vector3.UP, _v(0, 6)) * Basis.from_scale(Vector3.ONE * _v(0.75, 1.25)), p), (o.normalized() * _v(5, 26) + Vector3(0, _v(12, 36), _v(0, 12))) * f, cols[i % 3])
	for i in 46: var c := at + Vector3(_v(-11, 11), _v(-1, 1), _v(-7, 16)); var d := c - at; (bits.shard as GiantFx.Bits).throw(Transform3D(Basis.from_euler(Vector3(_v(0, 6), _v(0, 6), _v(0, 6))) * Basis.from_scale(Vector3(_v(1.0, 2.6), _v(1.0, 2.4), _v(0.8, 2.0))), c), Vector3(d.x * 2.2, _v(10, 40), d.z * 1.6 + _v(0, 16)), RoomArt.HONEY.darkened(_v(0.0, 0.35)), 0.0)
	fx.dust(at, 16, 24.0, 16.0, Color(0.95, 0.90, 0.82, 0.50), 2.0, 0.8); fx.dust(Vector3(26.0, 8.0, 18.0), 12, 20.0, 17.0, Color(0.93, 0.87, 0.78, 0.48), 2.8, 0.4, Vector3(0, 0, 0.7))

## his foot through the bridge
func kick(at: Vector3, dir: Vector3) -> void:
	show_("bridge", false); var a := art as Art; var n := 0
	for b: Array in a.bricks:
		var lo: Vector3 = b[0]; var hi: Vector3 = b[1]; var c := (lo + hi) * 0.5; var s := hi - lo; var o := c - at; var f := clampf(1.5 - o.length() / 15.0, 0.12, 1.3); var m := (bits.brick as GiantFx.Bits); var parts := maxi(roundi(s.z / 1.5), 1)
		for j in parts: var q := c + Vector3(0, 0, (j - (parts - 1) * 0.5) * 1.5); n += 1; m.throw(Transform3D(Basis.from_scale(Vector3(s.x / 3.2, s.y / 0.97, s.z / parts / 1.6)), q), (dir * _v(22, 62) + o.normalized() * _v(4, 24) + Vector3(_v(-12, 12), _v(8, 44), 0)) * f, b[2])
	for i in 110: var q := at + Vector3(_v(-13, 13), _v(-6, 1), _v(-3.4, 3.4)); var o := q - at; var f := clampf(1.4 - o.length() / 18.0, 0.3, 1.2); (bits.brick as GiantFx.Bits).throw(Transform3D(Basis.from_euler(Vector3(0, _v(0, 6), 0)) * Basis.from_scale(Vector3.ONE * _v(0.7, 1.2)), q), (dir * _v(12, 66) + Vector3(o.x * 2.6 + _v(-12, 12), _v(10, 48), _v(-6, 6))) * f, RoomArt.BRICKS[i % 4])
	for t: Array in a.planks: var lo: Vector3 = t[0]; var hi: Vector3 = t[1]; var c := (lo + hi) * 0.5; var o := c - at; var f := clampf(1.4 - absf(o.x) / 17.0, 0.12, 1.2); (bits.plank as GiantFx.Bits).throw(Transform3D(Basis.from_scale(hi - lo), c), (dir * _v(8, 30) + Vector3(signf(o.x) * _v(0, 14), _v(8, 34), 0)) * f, t[2])
	fx.dust(at, 14, 24.0, 15.0, Color(0.95, 0.90, 0.82, 0.46), 1.9, 0.7, dir * 0.7)

## his arm against the desk's lamp: over it goes, and the lace that ran by it
func knock(at: Vector3) -> void:
	(piece.lamp as Piece).fling(Vector3(-17.0, 9.0, 31.0), Vector3(-0.12, 0.10, 1.0), 1.0, 4.2, 9.0); show_("lace", false)
	for i in 14: (bits.shard as GiantFx.Bits).throw(Transform3D(Basis.from_euler(Vector3(_v(0, 6), _v(0, 6), _v(0, 6))) * Basis.from_scale(Vector3.ONE * _v(0.4, 0.9)), at + Vector3(_v(-2, 2), _v(-2, 2), _v(-3, 3))), Vector3(_v(-34, -6), _v(4, 26), _v(-6, 30)), LampArt.TERRA.darkened(_v(0.0, 0.3)))
	fx.spark(at, 40, 34.0, 0.24, 0.7, Vector3(-0.6, 0.2, 0.5))

## his fist in the bookcase
func punch(at: Vector3) -> void:
	show_("books", false); var a := art as Art; var i := 0
	for b: Array in a.books:
		var s := Vector3(b[1] - b[0], b[3] - b[2], b[5]); var c := Vector3((b[0] + b[1]) * 0.5, (b[2] + b[3]) * 0.5, float(b[4]) - s.z * 0.5); var o := c - at; var f := clampf(1.35 - o.length() / 19.0, 0.0, 1.2); i += 1
		if f <= 0.02: (bits.book as GiantFx.Bits).lie(Transform3D(Basis.from_scale(s), c), b[6]); continue
		(bits.book as GiantFx.Bits).throw(Transform3D(Basis.from_scale(s), c + Vector3(0, 0, 0.6)), Vector3(o.x * 1.6 + _v(-10, 12), _v(10, 38) * f, _v(16, 46) * f + 4.0), b[6], 0.0, _v(0.0, 0.10) + (1.0 - f) * 0.22)
	for j in 58: (bits.sheet as GiantFx.Bits).throw(Transform3D(Basis.from_euler(Vector3(_v(0, 6), _v(0, 6), _v(0, 6))) * Basis.from_scale(Vector3(_v(2.6, 4.2), 3.0, _v(3.6, 5.6))), at + Vector3(_v(-12, 12), _v(-5, 7), _v(0, 3))), Vector3(_v(-24, 30), _v(14, 44), _v(10, 44)), Color("f0e8d4").darkened(_v(0.0, 0.1)), 0.0)
	for j in 26: (bits.shard as GiantFx.Bits).throw(Transform3D(Basis.from_euler(Vector3(_v(0, 6), _v(0, 6), _v(0, 6))) * Basis.from_scale(Vector3(_v(1, 2.4), _v(1, 2), _v(0.7, 1.8))), at + Vector3(_v(-6, 6), _v(-5, 5), 1)), Vector3(_v(-22, 26), _v(8, 30), _v(14, 40)), RoomArt.CASE_C.darkened(_v(0.0, 0.3)))
	fx.dust(at + Vector3(0, 0, 4), 12, 20.0, 13.0, Color(0.95, 0.90, 0.82, 0.42), 1.8, 0.8, Vector3(0.2, 0.1, 0.8))
