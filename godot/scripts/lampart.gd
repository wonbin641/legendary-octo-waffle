class_name LampArt
extends RefCounted
## Stage 5's desk lamp (1.73.0, after the owner's three pictures of a terracotta architect lamp: "100% graphics, modelled at
## the highest quality"). A heavy round base, its top edge rounded, a push switch on it, its cord out of its side across the
## desk into a grommet; a swivel drum on it and a yoke from the drum to the lower arm's root; the lower arm two square bars
## side by side with a web between them, lying over from the desk to the bookcase and resting on its top front edge (the way
## up to the bookshelf, as the old neck was: you walk up it); its elbow over the bookcase, two plates; the upper arm a
## parallelogram, a bar and its link each side, back up over the desk to the head's plates; the shade a bell, slots round
## its neck, a ring of holes in its top round a brass nipple, its rim rolled, hung by a brass collar between the head's
## plates; in it a glass bulb, its filament lit, the shade's enamel lit round it; brass bolts at its joints, wing nuts on the
## east side; the black cord along the arms in clips, looped round the elbow and up into the shade's top.
## The lamp's frame: the world's axes, its origin AT (the middle of the base's foot). Its arms lie in its plane x = 0.
## Drawn as three meshes made once (mesh): what throws a shadow ("main"), the small things that fade out past 64 m as the
## room's do ("det": bolts, nuts, clips), and what is lit ("glow": the enamel, the bulb, its filament). In your way: boxes().

const AT := Vector3(-34.0, 9.0, -22.0)
const TERRA := Color("bd7356")        # the powder coat (the owner's pictures: c47a4f to cb8b5b in the light, 8b492d to 9f5738 in shade)
const BRASS := Color("d2a24e")
const STEEL := Color("c4c8cd")
const CORD := Color("1e1c1b")
const RUBBER := Color("2a2422")
const BASE_R := 3.6                   # the base: its radius, its height (its collider as 1.66.0's: 0.9 of its radius square)
const BASE_H := 1.0
const DRUM := Vector3(0.0, 1.0, -1.8) # the swivel drum's foot, on the base toward the arm (world z -23.8)
const DRUM_R := 1.45
const DRUM_H := 0.45                  # (a step up from the base; the arm's first tread a step up from it)
const P0 := Vector3(0.0, 1.35, -3.85) # the lower arm's root pivot, held by the yoke past the base's rounded edge
const BAR := Vector2(0.2, 1.2)        # the lower arm's two bars: their inner and outer x (each side)
const BAR_H := 0.5                    # ...half their height (they are square)
const WEB_H := 0.15                   # the web between them: half its height (a groove 0.35 deep over and under it)
const REST := Vector3(0.0, 11.0, -33.81)   # where the lower arm's underside rests: the bookcase's top front edge, where its
										   # top meets its bevel (world (-34, 20, -55.81))
const DIR := Vector3(0.0, 0.3216666, -0.9468530)   # the lower arm's way from its root: 18.76 degrees up, its underside on REST
const LOW_L := 33.5                   # ...its length to the elbow (over the bookcase's top)
const UP_DIR := Vector3(0.0, 0.3420201, 0.9396926) # the upper arm's from the elbow: 20 degrees up, back south over the desk
const UP_L := 28.0
const UP_X := Vector2(1.45, 2.15)     # its bars' inner and outer x (each side: you walk up between them at the elbow)
const UP_H := 0.35                    # ...half their height
const LINK := Vector3(0.0, 1.6914467, -0.6156363)  # the parallelogram's link bars: 1.8 m off the bars, up from them
const PLATE_X := Vector2(2.15, 2.35)  # the elbow's and the head's plates: inner and outer x
const HANG := Vector3(0.0, -0.6, 1.7) # the shade's collar (its pivot) from the head's joint
const TILT := 0.4363323               # the shade's axis from straight up (25 degrees), its mouth turned to the desk (south)
const K := 1.1                        # the shade's size: its outline as measured off the pictures (in units of its rim), times this
const COLLAR := 5.0                   # ...its collar's height up it (before K)
const SLOT := Vector2(5.45, 6.75)     # ...the slots round its neck: from, to (before K)
const SLOTS := 10
const TREADS := 26                    # what you walk on up the lower arm: from the drum's north face to the arm's end
const TREAD_Z := Vector2(-3.25, -36.0)
const CLIPS := [3.5, 9.0, 14.5, 20.0, 25.5]   # the cord's clips: along the lower arm from its root, and the upper from the elbow
const UP_CLIPS := [5.0, 10.5, 16.0, 21.5]
# (1.73.1, the owner's: coming down off the bookshelf, walk on and you go down the lower arm, jump and you go up onto the
# lamp's upper part) the upper arm walked up
const DECK := Vector2(3.6, 27.0)      # the web between its bars, at their top: from, to (metres along it from the elbow). It starts
									  # where you walk on under it down the lower arm (its underside 2 m over the lower arm's top there)
const DECK_T := 0.2                   # ...its thickness, up and down
const DECK_RUN := 1.2                 # ...each tread's length (a step of 0.43 m, as the lower arm's)
const FORK := 2.4                     # where a jump goes higher: on the lower arm's top from its end to this far past the elbow
const SPRING := 1.3                   # ...this much higher (the mattress's is 1.18): from there you land on the web

# ---------------- where things are ----------------
static func elbow() -> Vector3: return P0 + DIR * LOW_L
static func elbow_low() -> Vector3: return elbow() - DIR * 1.6
static func head() -> Vector3: return elbow() + UP_DIR * UP_L
static func collar() -> Vector3: return head() + HANG
## the shade's frame: x the world's, y its axis (from its mouth up to its top), z toward the desk
static func shade_basis() -> Basis:
	var a := Vector3(0.0, cos(TILT), -sin(TILT)); return Basis(Vector3.RIGHT, a, Vector3.RIGHT.cross(a))
static func mouth() -> Vector3: return collar() - shade_basis().y * COLLAR * K
static func shade_xf() -> Transform3D: return Transform3D(shade_basis(), mouth())
## the lower arm's top at z (the lamp's frame): its bars' top edge
static func top_at(z: float) -> float: return P0.y + (P0.z - z) * (DIR.y / -DIR.z) + BAR_H / -DIR.z
## where the light falls: its axis down from the mouth to the desk's top (the lamp's frame)
static func pool() -> Vector3:
	var m := mouth(); var d := -shade_basis().y; return m + d * (-m.y / d.y)

# ---------------- what stands in your way ----------------
## in the world: the base (as 1.66.0's), the drum, and the lower arm's treads, each as wide as its two bars, its top the
## arm's top line at its middle, as deep as the arm (each 0.43 m above the one before: the arm climbs 18.76 degrees). The
## yoke, the elbow, the upper arm and the shade stand in nobody's way, as the old lamp's head and shade did
static func boxes() -> Array:
	var out := []
	out.push_back(AABB(AT + Vector3(-BASE_R * 0.9, 0.0, -BASE_R * 0.9), Vector3(BASE_R * 1.8, BASE_H, BASE_R * 1.8)))
	out.push_back(AABB(AT + Vector3(-1.3, BASE_H, TREAD_Z.x), Vector3(2.6, DRUM_H, DRUM.z + DRUM_R * 0.9 - TREAD_Z.x)))
	var run := (TREAD_Z.x - TREAD_Z.y) / TREADS; var th := 2.0 * BAR_H / -DIR.z
	for i in TREADS:
		var z1 := TREAD_Z.x - (i + 1) * run; var top := top_at(TREAD_Z.x - (i + 0.5) * run)
		out.push_back(AABB(AT + Vector3(-BAR.y, top - th, z1), Vector3(2.0 * BAR.y, th, run)))
	return out

## (1.73.1) the upper arm's top at z (the lamp's frame): its bars' top edge, the web's top
static func up_top_at(z: float) -> float: var E := elbow(); return E.y + (z - E.z) * (UP_DIR.y / UP_DIR.z) + UP_H / UP_DIR.z
## (1.73.1) the way up the upper arm, in the world: jump onto it where the arms fork (at_fork) and walk up between its links to
## the shade. Its treads, each as wide as its two bars and the web between them, its top their top line at its middle (from
## DECK.x along it: a walker going on down the lower arm passes under its first tread, a jump from the fork lands on it); the
## link bar over each side (1.17 m over the bars: nobody stands under it), a wall each tread's length, its middle's height; and
## the shade's top at its end (its lid, its nipple and the neck under them), in the way up to the nipple's height
static func deck() -> Array:
	var out := []; var E := elbow()
	var z0 := E.z + UP_DIR.z * DECK.x; var z1 := E.z + UP_DIR.z * DECK.y
	var n := maxi(1, roundi((z1 - z0) / DECK_RUN)); var run := (z1 - z0) / n
	var dl := LINK.y - LINK.z * UP_DIR.y / UP_DIR.z; var hb := UP_H / UP_DIR.z   # (the link's middle line over the bar's; half a bar up and down)
	var top := 0.0
	for i in n:
		var za := z0 + i * run; top = up_top_at(za + run * 0.5)
		out.push_back(AABB(AT + Vector3(-UP_X.y, top - DECK_T, za), Vector3(2.0 * UP_X.y, DECK_T, run)))
		for s: float in [-1.0, 1.0]:
			out.push_back(AABB(AT + Vector3(minf(s * UP_X.x, s * UP_X.y), top + dl - 2.0 * hb, za), Vector3(UP_X.y - UP_X.x, 2.0 * hb, run)))
	var lid := shade_xf() * Vector3(0.0, 7.38 * K, 1.12 * K)   # (the lid's south edge: the shade's top tilts up toward the desk)
	out.push_back(AABB(AT + Vector3(-UP_X.x, top - DECK_T, z1), Vector3(2.0 * UP_X.x, _nipple().y + 0.12 - (top - DECK_T), lid.z - z1)))
	return out
## (1.73.1) on the lower arm's top where the arms fork (world): from its end to FORK past the elbow, on its treads
static func at_fork(p: Vector3) -> bool:
	var l := p - AT
	return absf(l.x) < BAR.y + 0.3 and l.z > TREAD_Z.y - 0.3 and l.z < elbow().z + FORK and absf(l.y - top_at(l.z)) < 0.35

## the books stacked at the arm's end on the bookshelf (its end 1.6 m over the shelf): steps down from the arm to the shelf
## and back up onto it, each 0.45 m, the last 0.24 m up to the arm. [lo, hi, its cover, its spine's way] each, in the world
static func landing() -> Array:
	var e := AT.z + TREAD_Z.y - 0.05; var y := ToyRoom.SHELF_Y; var out := []
	var w := [1.9, 1.75, 1.55]; var cov := [Color("2f5fa3"), Color("c8372d"), Color("e2b63a")]; var sp := [Vector3.LEFT, Vector3.FORWARD, Vector3.RIGHT]
	for i in 3: out.push_back([Vector3(AT.x - w[i], y + 0.45 * i, e - 1.45 * (3 - i)), Vector3(AT.x + w[i], y + 0.45 * (i + 1), e), cov[i], sp[i]])
	return out

# ---------------- its meshes, made once ----------------
static var _meshes := {}
## "main" (each surface a material: it throws a shadow), "det" (the small things), "glow" (what is lit)
static func mesh(name: String) -> ArrayMesh:
	if _meshes.is_empty(): _build()
	return _meshes[name]
## the lamp under G, where it stands (its three meshes, as the room's: the small things fade out past 64 m and throw no shadow,
## nor does what is lit)
static func place(G: Node3D) -> Array:
	var out := []
	for nm: String in ["main", "det", "glow"]:
		var mi := MeshInstance3D.new(); mi.name = "Lamp" + nm.capitalize(); mi.mesh = mesh(nm); mi.position = AT
		if nm != "main": mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if nm == "det": mi.visibility_range_end = 64.0; mi.visibility_range_end_margin = 8.0; mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		G.add_child(mi); out.push_back(mi)
	return out
static func triangles() -> int:
	var n := 0
	for nm: String in ["main", "det", "glow"]:
		var m := mesh(nm)
		for s in m.get_surface_count(): n += m.surface_get_array_index_len(s) / 3
	return n

static func _build() -> void:
	var A := RoomArt.new(); A.keep = true; A.region = "main"
	_base(A); _yoke(A); _lower(A); _elbow(A); _upper(A); _head(A); _shade(A); _bulb(A); _cords(A)
	A.xf = Transform3D.IDENTITY
	for nm: String in ["main", "det", "glow"]:
		var want: String = {"main": "main", "det": "main~", "glow": "glow"}[nm]
		var m := ArrayMesh.new()
		for key: String in A.kits:
			var kit: RoomKit = A.kits[key]
			if kit.is_empty() or key.get_slice("|", 0) != want: continue
			var arr := []; arr.resize(Mesh.ARRAY_MAX)
			arr[Mesh.ARRAY_VERTEX] = kit.vs; arr[Mesh.ARRAY_NORMAL] = kit.ns; arr[Mesh.ARRAY_COLOR] = kit.cs; arr[Mesh.ARRAY_TEX_UV] = kit.uv; arr[Mesh.ARRAY_INDEX] = kit.idx
			m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); m.surface_set_material(m.get_surface_count() - 1, RoomArt.mat(key.get_slice("|", 1)))
		_meshes[nm] = m

# ---------------- shapes ----------------
## an outline (radius, height) turned round the y of the kit's frame, n steps from a0 to a1, each point its own colour (or
## one for all): smooth round it, and along it where two faces meet at less than 53 degrees (else a crisp edge)
static func _spin(kit: RoomKit, prof: PackedVector2Array, col, n: int, a0 := 0.0, a1 := TAU, c := Vector3.ZERO) -> void:
	var m := prof.size(); var sn: Array[Vector2] = []
	for j in m - 1:
		var d := prof[j + 1] - prof[j]
		sn.push_back(Vector2(d.y, -d.x).normalized() if d.length_squared() > 1e-12 else Vector2.RIGHT)
	for j in m - 1:
		var n0 := sn[j]; var n1 := sn[j]
		if j > 0 and sn[j - 1].dot(sn[j]) > 0.6: n0 = (sn[j - 1] + sn[j]).normalized()
		if j < m - 2 and sn[j + 1].dot(sn[j]) > 0.6: n1 = (sn[j + 1] + sn[j]).normalized()
		var base := kit.vs.size()
		for i in n + 1:
			var t := a0 + (a1 - a0) * i / n; var ca := cos(t); var sa := sin(t)
			for e in 2:
				var q: Vector2 = prof[j + e]; var nn: Vector2 = n0 if e == 0 else n1
				var cc: Color = col if col is Color else (col as PackedColorArray)[j + e]
				kit._v(c + Vector3(q.x * ca, q.y, q.x * sa), Vector3(nn.x * ca, nn.y, nn.x * sa), cc, Vector2(t * q.x, q.y))
		for i in n:
			var p00 := base + i * 2; var p10 := p00 + 2
			kit._tri(p00, p10, p10 + 1); kit._tri(p00, p10 + 1, p00 + 1)
## the same turned round 'dir' at 'at' (in A's frame 'B'), into A's kit m
static func _pin(A: RoomArt, B: Transform3D, m: String, at: Vector3, dir: Vector3, prof: PackedVector2Array, col: Color, n := 16, det := false) -> void:
	A.xf = B * RoomArt.toward(dir, at); _spin(A.k(m, det), prof, col, n); A.xf = B

## a flat piece of the arms: an outline in their plane (z, y: pts, each with its outward normal), from x0 to x1 across, its
## two faces flat, its edges rounded off by e (a quarter round), smooth round its outline
static func _ext(kit: RoomKit, o: Array, x0: float, x1: float, col: Color, e: float) -> void:
	var pts: PackedVector2Array = o[0]; var nrm: PackedVector2Array = o[1]; var m := pts.size(); var cen := Vector2.ZERO
	for p in pts: cen += p
	cen /= m
	var rings: Array = []   # [x, how far in, the normal's x part, its outward part]
	for i in 4: var th := PI * 0.5 * i / 3.0; rings.push_back([x0 + e * (1.0 - cos(th)), e * (1.0 - sin(th)), -cos(th), sin(th)])
	for i in 4: var th := PI * 0.5 * (3 - i) / 3.0; rings.push_back([x1 - e * (1.0 - cos(th)), e * (1.0 - sin(th)), cos(th), sin(th)])
	var base := kit.vs.size()
	for r: Array in rings:
		for i in m + 1:
			var k := i % m; var p := pts[k] - nrm[k] * float(r[1])
			kit._v(Vector3(float(r[0]), p.y, p.x), Vector3(float(r[2]), nrm[k].y * float(r[3]), nrm[k].x * float(r[3])), col, Vector2(p.x, p.y))
	for j in rings.size() - 1:
		for i in m:
			var a := base + j * (m + 1) + i; var c := a + m + 1
			kit._tri(a, c, c + 1); kit._tri(a, c + 1, a + 1)
	for side in 2:   # its two faces: fans from its middle
		var x := x0 if side == 0 else x1; var nx := Vector3(-1.0 if side == 0 else 1.0, 0.0, 0.0)
		var f := kit._v(Vector3(x, cen.y, cen.x), nx, col, cen)
		for i in m: var p := pts[i] - nrm[i] * e; kit._v(Vector3(x, p.y, p.x), nx, col, p)
		for i in m: kit._tri(f, f + 1 + i, f + 1 + (i + 1) % m)
## the outline round two circles of radius r at a and b (z, y): [points, their outward normals]
static func _stadium(a: Vector3, b: Vector3, r: float, n := 12) -> Array:
	var A2 := Vector2(a.z, a.y); var B2 := Vector2(b.z, b.y); var ang := (B2 - A2).angle()
	var pts := PackedVector2Array(); var nrm := PackedVector2Array()
	for i in n + 1: var u := Vector2.from_angle(ang - PI / 2.0 + PI * i / n); pts.push_back(B2 + u * r); nrm.push_back(u)
	for i in n + 1: var u := Vector2.from_angle(ang + PI / 2.0 + PI * i / n); pts.push_back(A2 + u * r); nrm.push_back(u)
	return [pts, nrm]
## the outline round circles ([middle (a point of the frame: its z and y), radius] each): their hull, its normals theirs
static func _hull(circles: Array, n := 40) -> Array:
	var pts := PackedVector2Array(); var nrm := {}
	for c: Array in circles:
		var at: Vector3 = c[0]
		for i in n: var u := Vector2.from_angle(TAU * i / n); var p := Vector2(at.z, at.y) + u * float(c[1]); pts.push_back(p); nrm[p] = u
	var h := Geometry2D.convex_hull(pts); h.resize(h.size() - 1)   # (its first point again at its end)
	var hn := PackedVector2Array()
	for p in h: hn.push_back(nrm[p])
	return [h, hn]
## a round head on a bolt through the arms (along x), at p, facing out along s (+1 east, -1 west): a washer, a domed head
static func _bolt(A: RoomArt, p: Vector3, s: float, r := 0.26, det := true) -> void:
	_pin(A, Transform3D.IDENTITY, "brass", p, Vector3(s, 0, 0), PackedVector2Array([Vector2(r * 1.45, 0.0), Vector2(r * 1.45, 0.035), Vector2(r * 1.05, 0.045),
		Vector2(r, 0.06), Vector2(r, 0.1), Vector2(r * 0.82, 0.16), Vector2(r * 0.45, 0.2), Vector2(0.0, 0.21)]), BRASS, 18, det)
	A.xf = Transform3D.IDENTITY
## a wing nut on a bolt along x at p, facing out along s: its round boss, a washer under it, its two wings up and down
static func _wing(A: RoomArt, p: Vector3, s: float, sz := 1.0) -> void:
	var B := Transform3D(Basis.IDENTITY, p)
	_pin(A, B, "brass", Vector3.ZERO, Vector3(s, 0, 0), PackedVector2Array([Vector2(0.4, 0.0), Vector2(0.4, 0.04), Vector2(0.3, 0.05), Vector2(0.29, 0.07),
		Vector2(0.26 * sz, 0.1), Vector2(0.24 * sz, 0.38 * sz), Vector2(0.2 * sz, 0.43 * sz), Vector2(0.1, 0.45 * sz), Vector2(0.0, 0.45 * sz)]), BRASS, 18, true)
	# the wings: flat lobes either side of the boss, in the plane of x and the arm's up (their faces across z)
	A.xf = Transform3D(Basis(Vector3(0, 0, -1), Vector3(0, 1, 0), Vector3(1, 0, 0)), p)   # (a piece's outline in its z and y: here x and y; it is thin along z)
	for w: float in [1.0, -1.0]:
		var o := _hull([[Vector3(0.0, w * 0.22 * sz, s * 0.12), 0.07 * sz], [Vector3(0.0, w * 0.62 * sz, s * 0.36 * sz), 0.17 * sz], [Vector3(0.0, w * 0.24 * sz, s * 0.4 * sz), 0.07 * sz]], 16)
		_ext(A.k("brass", true), o, -0.045 * sz, 0.045 * sz, BRASS, 0.02 * sz)
	A.xf = Transform3D.IDENTITY

# ---------------- the parts ----------------
## the base, its rubber foot, its switch, the cord's grommet in its side; the drum on it
static func _base(A: RoomArt) -> void:
	A.xf = Transform3D.IDENTITY
	var prof := PackedVector2Array([Vector2(3.42, 0.06), Vector2(3.54, 0.12), Vector2(3.6, 0.22), Vector2(3.6, 0.65)])
	for i in range(1, 8): var t := PI * 0.5 * i / 7.0; prof.push_back(Vector2(3.25 + 0.35 * cos(t), 0.65 + 0.35 * sin(t)))
	prof.append_array(PackedVector2Array([Vector2(2.4, 1.0), Vector2(1.2, 1.0), Vector2(0.0, 1.0)]))
	_spin(A.k("powder"), prof, TERRA, 72)
	_spin(A.k("paint"), PackedVector2Array([Vector2(3.2, 0.0), Vector2(3.44, 0.0), Vector2(3.47, 0.03), Vector2(3.43, 0.07)]), RUBBER, 72)
	# the switch: a round push button in a ring, on the top toward the desk's front, to the right
	var sw := Vector3(1.8, BASE_H, 1.7)
	_spin(A.k("powder"), PackedVector2Array([Vector2(0.66, 0.0), Vector2(0.66, 0.03), Vector2(0.6, 0.07), Vector2(0.5, 0.07), Vector2(0.47, 0.04)]), TERRA.darkened(0.22), 28, 0.0, TAU, sw)
	_spin(A.k("powder"), PackedVector2Array([Vector2(0.44, 0.0), Vector2(0.44, 0.14), Vector2(0.4, 0.2), Vector2(0.28, 0.235), Vector2(0.0, 0.245)]), TERRA.lightened(0.06), 28, 0.0, TAU, sw)
	# the cord's grommet: a black rubber ring in the base's side, toward the desk's grommet
	var d := _cord_way(); var g := Vector3(d.x * BASE_R, 0.42, d.z * BASE_R)
	_pin(A, Transform3D.IDENTITY, "paint", g, d, PackedVector2Array([Vector2(0.36, -0.06), Vector2(0.38, 0.0), Vector2(0.35, 0.07), Vector2(0.26, 0.1), Vector2(0.21, 0.05)]), RUBBER, 18)
	# the drum: a steel ring at its foot (as the owner's third picture's post), its top's edge rounded
	A.xf = Transform3D.IDENTITY
	_spin(A.k("steel"), PackedVector2Array([Vector2(1.53, 0.0), Vector2(1.55, 0.02), Vector2(1.55, 0.1), Vector2(1.52, 0.13), Vector2(1.45, 0.13)]), STEEL, 48, 0.0, TAU, DRUM)
	_spin(A.k("powder"), PackedVector2Array([Vector2(1.45, 0.13), Vector2(1.45, 0.36), Vector2(1.43, 0.41), Vector2(1.38, 0.44), Vector2(1.3, DRUM_H), Vector2(0.0, DRUM_H)]), TERRA, 48, 0.0, TAU, DRUM)
	_pin(A, Transform3D.IDENTITY, "paint", DRUM + Vector3(-DRUM_R + 0.02, 0.24, 0.0), Vector3.LEFT, PackedVector2Array([Vector2(0.3, -0.02), Vector2(0.31, 0.03), Vector2(0.28, 0.08), Vector2(0.21, 0.09), Vector2(0.19, 0.05)]), RUBBER, 16)
	A.xf = Transform3D.IDENTITY
## (the cord's way out of the base, level: toward the grommet in the desk)
static func _cord_way() -> Vector3: return Vector3(-7.5, 0.0, -4.2).normalized()
const DESK_HOLE := Vector3(-7.5, 0.0, -4.2)

## the yoke: a plate each side of the arm's root, from the drum's side out over the base's edge, its bolt through the root
static func _yoke(A: RoomArt) -> void:
	A.xf = Transform3D.IDENTITY
	var o := _hull([[Vector3(0, 1.1, -2.4), 0.1], [Vector3(0, 1.1, -2.88), 0.1], [Vector3(0, 1.82, -2.36), 0.14], [P0, 0.62]])
	for s: float in [-1.0, 1.0]:
		_ext(A.k("powder"), o, minf(s * 1.25, s * 1.45), maxf(s * 1.25, s * 1.45), TERRA, 0.05)
		for q: Vector3 in [Vector3(s * 1.45, 1.32, -2.6), Vector3(s * 1.45, 1.62, -2.5)]: _bolt(A, q, s, 0.09)
		_pin(A, Transform3D.IDENTITY, "steel", Vector3(s * 1.2, P0.y, P0.z), Vector3(s, 0, 0), PackedVector2Array([Vector2(0.46, 0.0), Vector2(0.46, 0.05), Vector2(0.0, 0.05)]), STEEL, 24, true)
	_bolt(A, Vector3(-1.45, P0.y, P0.z), -1.0, 0.3)
	_wing(A, Vector3(1.45, P0.y, P0.z), 1.0)

## the lower arm: its two bars and the web between them, brass rivets along their outsides
static func _lower(A: RoomArt) -> void:
	A.xf = Transform3D.IDENTITY
	var E := elbow()
	for s: float in [-1.0, 1.0]: _ext(A.k("powder"), _stadium(P0, E, BAR_H), minf(s * BAR.x, s * BAR.y), maxf(s * BAR.x, s * BAR.y), TERRA, 0.09)
	_ext(A.k("powder"), _stadium(P0, E, WEB_H), -BAR.x, BAR.x, TERRA.darkened(0.18), 0.02)
	for i in range(1, 6):
		var p := P0 + DIR * (5.5 * i)
		for s: float in [-1.0, 1.0]: _bolt(A, Vector3(s * BAR.y, p.y, p.z), s, 0.15)

## the elbow: a plate each side holding the lower arm (at the elbow and a little below it) and the upper arm's bar and link
static func _elbow(A: RoomArt) -> void:
	A.xf = Transform3D.IDENTITY
	var E := elbow(); var El := E + LINK; var Ed := elbow_low()
	var o := _hull([[E, 0.55], [El, 0.45], [Ed, 0.45]])
	for s: float in [-1.0, 1.0]:
		_ext(A.k("powder"), o, minf(s * PLATE_X.x, s * PLATE_X.y), maxf(s * PLATE_X.x, s * PLATE_X.y), TERRA, 0.05)
		_pin(A, Transform3D.IDENTITY, "powder", Vector3(s * BAR.y, Ed.y, Ed.z), Vector3(s, 0, 0), PackedVector2Array([Vector2(0.3, 0.0), Vector2(0.3, PLATE_X.x - BAR.y)]), TERRA.darkened(0.08), 20)   # (a spacer out to the plate)
		_pin(A, Transform3D.IDENTITY, "steel", Vector3(s * BAR.y, E.y, E.z), Vector3(s, 0, 0), PackedVector2Array([Vector2(0.44, 0.0), Vector2(0.44, UP_X.x - BAR.y), Vector2(0.0, UP_X.x - BAR.y)]), STEEL, 24, true)
		for q: Vector3 in [El, Ed]: _bolt(A, Vector3(s * PLATE_X.y, q.y, q.z), s, 0.24)
	_bolt(A, Vector3(-PLATE_X.y, E.y, E.z), -1.0, 0.3)
	_wing(A, Vector3(PLATE_X.y, E.y, E.z), 1.0)

## the upper arm: a bar and its link each side (a parallelogram), a brass rivet halfway along each
static func _upper(A: RoomArt) -> void:
	A.xf = Transform3D.IDENTITY
	var E := elbow(); var H := head()
	for s: float in [-1.0, 1.0]:
		var x0 := minf(s * UP_X.x, s * UP_X.y); var x1 := maxf(s * UP_X.x, s * UP_X.y)
		_ext(A.k("powder"), _stadium(E, H, UP_H), x0, x1, TERRA, 0.07)
		_ext(A.k("powder"), _stadium(E + LINK, H + LINK, UP_H), x0, x1, TERRA, 0.07)
		for q: Vector3 in [E.lerp(H, 0.5), (E + LINK).lerp(H + LINK, 0.5)]: _bolt(A, Vector3(s * UP_X.y, q.y, q.z), s, 0.13)
	# (1.73.1) the web between its bars, at their top, where its treads are (DECK): as the lower arm's web, darker than the bars;
	# along each edge a row of brass rivets into the bars
	var up := Vector3(0.0, UP_DIR.z, -UP_DIR.y); var t := DECK_T * UP_DIR.z
	A.xf = Transform3D(Basis(Vector3.RIGHT, up, UP_DIR), E)
	A.k("powder").box(Vector3(-UP_X.x, UP_H - t, DECK.x), Vector3(UP_X.x, UP_H, DECK.y), TERRA.darkened(0.18), 2, 0.03, Vector2.ZERO, 3)
	A.xf = Transform3D.IDENTITY
	var nr := roundi((DECK.y - DECK.x) / 2.2)
	for i in nr + 1:
		var q := E + UP_DIR * lerpf(DECK.x + 0.5, DECK.y - 0.5, float(i) / nr) + up * UP_H
		for s: float in [-1.0, 1.0]:
			_pin(A, Transform3D.IDENTITY, "brass", q + Vector3(s * (UP_X.x - 0.22), 0, 0), up, PackedVector2Array([Vector2(0.13, 0.0), Vector2(0.13, 0.012), Vector2(0.1, 0.035), Vector2(0.05, 0.05), Vector2(0.0, 0.054)]), BRASS.darkened(0.1), 12, true)
	A.xf = Transform3D.IDENTITY

## the head: a plate each side holding the upper arm's bar and link and the shade's collar (its pivot, the big wing nut)
static func _head(A: RoomArt) -> void:
	A.xf = Transform3D.IDENTITY
	var H := head(); var Hl := H + LINK; var S := collar()
	var o := _hull([[H, 0.5], [Hl, 0.45], [S, 0.58]])
	for s: float in [-1.0, 1.0]:
		_ext(A.k("powder"), o, minf(s * PLATE_X.x, s * PLATE_X.y), maxf(s * PLATE_X.x, s * PLATE_X.y), TERRA, 0.05)
		for q: Vector3 in [H, Hl]: _bolt(A, Vector3(s * PLATE_X.y, q.y, q.z), s, 0.24)
	_bolt(A, Vector3(-PLATE_X.y, S.y, S.z), -1.0, 0.3)
	_wing(A, Vector3(PLATE_X.y, S.y, S.z), 1.0, 1.25)

## the shade's outline (radius, height up its axis, before K): outside from the rim up to the slots (out_lo), and above them;
## inside, from its top down. As the owner's pictures: a dome, its shoulder round out of the neck at 40 degrees and its side
## bowing down to upright at the rim, a little lip flared out under it
const OUT_HI := [Vector2(1.44, 6.75), Vector2(1.42, 6.95), Vector2(1.38, 7.15), Vector2(1.28, 7.32), Vector2(1.12, 7.38), Vector2(0.0, 7.38)]
const IN_HI := [Vector2(0.0, 7.28), Vector2(1.02, 7.28), Vector2(1.2, 7.22), Vector2(1.3, 7.05), Vector2(1.34, 6.75)]
const RIM := Vector2(3.9, 0.085)      # the rolled rim's middle (its radius 0.095)
static func _bez(a: Vector2, b: Vector2, c: Vector2, d: Vector2, t: float) -> Vector2:
	var u := 1.0 - t; return a * u * u * u + b * 3.0 * u * u * t + c * 3.0 * u * t * t + d * t * t * t
## the outside, from the rim's lip up to the slots: the lip, the dome (a curve from upright at its foot to 40 degrees at its
## shoulder), the shoulder's round into the neck, the neck up to the slots
static func out_lo() -> PackedVector2Array:
	var out := PackedVector2Array([Vector2(3.96, 0.13), Vector2(3.9, 0.22), Vector2(3.83, 0.32), Vector2(3.78, 0.45)])
	var foot := Vector2(3.76, 0.6); var sh := Vector2(1.72, 4.3); var a := deg_to_rad(40.0)
	var c1 := foot + Vector2(-0.07, 1.75); var c2 := sh + Vector2(cos(a), -sin(a)) * 1.7
	for i in 15: out.push_back(_bez(foot, c1, c2, sh, i / 14.0))
	var cn := Vector2(1.5, sh.y + (sh.x - 1.5) * tan(a)); var nk := Vector2(1.5, 4.82)
	for i in range(1, 7): var t := i / 6.0; out.push_back(sh * (1.0 - t) * (1.0 - t) + cn * 2.0 * (1.0 - t) * t + nk * t * t)
	out.append_array(PackedVector2Array([Vector2(1.5, 5.2), Vector2(1.48, 5.45)]))
	return out
## the inside under the slots, from the slots down to the rim: the outside's line, 0.1 in (along its normals), reversed
static func in_lo() -> PackedVector2Array:
	var o := out_lo(); var out := PackedVector2Array(); var m := o.size()
	for j in m:
		var i := m - 1 - j; var d := o[mini(i + 1, m - 1)] - o[maxi(i - 1, 0)]
		var nrm := Vector2(d.y, -d.x).normalized()   # (outward: the outline runs up and in)
		out.push_back(o[i] - nrm * 0.1)
	out[0] = Vector2(1.38, 5.45)
	return out
static func _k(a: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p: Vector2 in a: out.push_back(p * K)
	return out
static func _k2(a: PackedVector2Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in a: out.push_back(p * K)
	return out
## the enamel inside, as lit by the bulb: brightest round it, a little less toward the rim, least up in the neck (h before K)
static func _lit(h: float) -> Color:
	var stops := [[0.0, Color("f1d5ab")], [1.2, Color("fae6c4")], [2.4, Color("fff4e0")], [4.2, Color("fff1da")], [5.6, Color("efd7b2")], [7.3, Color("dcc199")]]
	for i in stops.size() - 1:
		if h <= float(stops[i + 1][0]): return (stops[i][1] as Color).lerp(stops[i + 1][1], clampf((h - float(stops[i][0])) / (float(stops[i + 1][0]) - float(stops[i][0])), 0.0, 1.0))
	return stops[stops.size() - 1][1]
static func _lits(prof: PackedVector2Array) -> PackedColorArray:
	var out := PackedColorArray()
	for p in prof: out.push_back(_lit(p.y / K))
	return out

## the shade: its bell and neck, the slots round the neck (through it: the lit inside shows), the holes in its top round the
## nipple, its rolled rim, its brass collar and the collar's pins into the head's plates
static func _shade(A: RoomArt) -> void:
	var B := shade_xf(); A.xf = B
	var kp := A.k("powder")
	_spin(kp, _k2(out_lo()), TERRA, 72); _spin(kp, _k(OUT_HI), TERRA, 72)
	var rim := PackedVector2Array()
	for i in 17: var t := PI + TAU * i / 16.0; rim.push_back(RIM * K + Vector2(cos(t), sin(t)) * 0.095 * K)
	_spin(kp, rim, TERRA.lightened(0.03), 72)
	A.region = "glow"; A.xf = B
	var kg := A.k("glow")
	_spin(kg, _k(IN_HI), _lits(_k(IN_HI)), 72); _spin(kg, _k2(in_lo()), _lits(_k2(in_lo())), 72)
	# the slots: the neck between them in bridges, outside and in, and each slot's four cut faces
	var gap := TAU / SLOTS * 0.36; var lo := SLOT.x * K; var hi := SLOT.y * K
	var ro0 := 1.48 * K; var ro1 := 1.44 * K; var ri0 := 1.38 * K; var ri1 := 1.34 * K
	for i in SLOTS:
		var a0 := TAU * i / SLOTS + gap * 0.5; var a1 := TAU * (i + 1) / SLOTS - gap * 0.5
		_spin(kp, PackedVector2Array([Vector2(ro0, lo), Vector2(ro1, hi)]), TERRA, 5, a0, a1)
		_spin(kg, PackedVector2Array([Vector2(ri1, hi), Vector2(ri0, lo)]), PackedColorArray([_lit(SLOT.y), _lit(SLOT.x)]), 5, a0, a1)
		var b0 := a1; var b1 := a1 + gap   # (the slot after this bridge)
		for side in 2:
			var b := b0 if side == 0 else b1; var dn := Vector3(-sin(b), 0, cos(b)) * (1.0 if side == 0 else -1.0)
			var u := Vector3(cos(b), 0, sin(b))
			kp.quad(u * ri0 + Vector3(0, lo, 0), u * ro0 + Vector3(0, lo, 0), u * ro1 + Vector3(0, hi, 0), u * ri1 + Vector3(0, hi, 0), dn, TERRA.darkened(0.1))
		for end in 2:
			var h := lo if end == 0 else hi; var ri := ri0 if end == 0 else ri1; var ro := ro0 if end == 0 else ro1
			for j in 3:
				var t0 := b0 + gap * j / 3.0; var t1 := b0 + gap * (j + 1) / 3.0
				var p0 := Vector3(cos(t0), 0, sin(t0)); var p1 := Vector3(cos(t1), 0, sin(t1)); var y := Vector3(0, h, 0)
				kp.quad(p0 * ri + y, p1 * ri + y, p1 * ro + y, p0 * ro + y, Vector3.UP if end == 0 else Vector3.DOWN, TERRA.darkened(0.1))
	# the top's ring of holes: dark, each in a lip
	var top := 7.38 * K
	for i in 8:
		var t := TAU * (i + 0.5) / 8.0; var c := Vector3(cos(t), 0, sin(t)) * 0.74 * K
		kg.disc(c + Vector3(0, top + 0.025, 0), 0.13 * K, Color("2b1f17"), 14)
		kp.disc(c + Vector3(0, top + 0.018, 0), 0.17 * K, TERRA.darkened(0.25), 14, 0.13 * K)
	A.region = "main"; A.xf = B
	# the nipple: a hex nut on the top, a threaded brass pipe up from it (the cord goes in)
	A.k("brass").lathe(Vector3(0, top, 0), PackedVector2Array([Vector2(0.36, 0.0), Vector2(0.36, 0.14), Vector2(0.22, 0.15)]), BRASS.darkened(0.05), 6, false)
	var th := PackedVector2Array([Vector2(0.2, top + 0.15)])
	for i in 9: th.push_back(Vector2(0.2 if i % 2 == 0 else 0.172, top + 0.17 + i * 0.055))
	th.append_array(PackedVector2Array([Vector2(0.16, top + 0.66), Vector2(0.0, top + 0.67)]))
	_spin(A.k("brass"), th, BRASS, 16)
	# the collar round the neck and its pins out to the head's plates (the shade turns on them)
	var ch := COLLAR * K; var cr := 1.5 * K
	_spin(A.k("brass"), PackedVector2Array([Vector2(cr - 0.02, ch - 0.24), Vector2(cr + 0.07, ch - 0.22), Vector2(cr + 0.1, ch - 0.17), Vector2(cr + 0.1, ch + 0.17), Vector2(cr + 0.07, ch + 0.22), Vector2(cr - 0.02, ch + 0.24)]), BRASS, 64)
	for s: float in [-1.0, 1.0]:
		_pin(A, B, "brass", Vector3(s * (cr + 0.06), ch, 0.0), Vector3(s, 0, 0), PackedVector2Array([Vector2(0.24, 0.0), Vector2(0.24, PLATE_X.x - cr - 0.06), Vector2(0.0, PLATE_X.x - cr - 0.06)]), BRASS, 18)
	A.xf = Transform3D.IDENTITY

## the bulb in the shade: its socket up in the neck, its brass screw, its glass, its filament lit (a cage of six coiled
## strands round a glass stem)
static func _bulb(A: RoomArt) -> void:
	var B := shade_xf(); A.xf = B
	_spin(A.k("brass"), PackedVector2Array([Vector2(0.52, 4.72), Vector2(0.64, 4.84), Vector2(0.64, 6.3), Vector2(0.56, 6.42), Vector2(0.0, 6.44)]), Color("6e5c3f"), 24)
	var sc := PackedVector2Array([Vector2(0.4, 4.16)])
	for i in 9: sc.push_back(Vector2(0.48 if i % 2 == 0 else 0.44, 4.2 + i * 0.065))
	_spin(A.k("brass"), sc, BRASS.lightened(0.05), 24)
	A.region = "glow"; A.xf = B
	_spin(A.k("bulb"), PackedVector2Array([Vector2(0.42, 4.18), Vector2(0.62, 3.98), Vector2(0.98, 3.52), Vector2(1.22, 2.94), Vector2(1.3, 2.36), Vector2(1.24, 1.78), Vector2(1.02, 1.28), Vector2(0.64, 0.98), Vector2(0.3, 0.9), Vector2(0.0, 0.88)]), Color(1.0, 0.92, 0.74, 0.3), 32)
	var kf := A.k("glow"); var hot := Color("fff0bc")
	kf.tube(PackedVector3Array([Vector3(0, 4.1, 0), Vector3(0, 1.72, 0)]), 0.05, Color("f7ead2"), 6)
	kf.ball(Vector3(0, 1.7, 0), Vector3(0.1, 0.08, 0.1), Color("f7ead2"), 8, 5)
	for s in 6:
		var t := TAU * s / 6.0; var u := Vector3(cos(t), 0, sin(t)); var v := Vector3(-sin(t), 0, cos(t)); var path := PackedVector3Array()
		for j in 25: var f := j / 24.0; path.push_back(u * 0.44 + Vector3(0, 1.86 + 1.24 * f, 0) + (u * cos(f * TAU * 5.0) + v * sin(f * TAU * 5.0)) * 0.035)
		kf.tube(path, 0.022, hot, 5)
		kf.tube(PackedVector3Array([Vector3(0, 3.2, 0), u * 0.44 + Vector3(0, 3.1, 0)]), 0.012, Color("f2e2c4"), 4)
		kf.tube(PackedVector3Array([Vector3(0, 1.74, 0), u * 0.44 + Vector3(0, 1.86, 0)]), 0.012, Color("f2e2c4"), 4)
	A.region = "main"; A.xf = Transform3D.IDENTITY

# ---------------- the cord ----------------
## a point along the lower arm (s from its root), x across, 'up' off its middle line (square to it)
static func _low(s: float, x: float, up := 0.0) -> Vector3: return P0 + DIR * s + Vector3(0.0, -DIR.z, DIR.y) * up + Vector3(x, 0, 0)
## ...along the upper arm's bar (s from the elbow)
static func _upp(s: float, x: float, up := 0.0) -> Vector3: return elbow() + UP_DIR * s + Vector3(0.0, UP_DIR.z, -UP_DIR.y) * up + Vector3(x, 0, 0)
## the nipple's top (where the cord goes in) and its way out
static func _nipple() -> Vector3: return shade_xf() * Vector3(0, 7.38 * K + 0.67, 0)
## a smooth path through points (Catmull-Rom), 'n' steps a span
static func _smooth(pts: Array, n := 6) -> PackedVector3Array:
	var out := PackedVector3Array(); var m := pts.size()
	for i in m - 1:
		var p0: Vector3 = pts[maxi(i - 1, 0)]; var p1: Vector3 = pts[i]; var p2: Vector3 = pts[i + 1]; var p3: Vector3 = pts[mini(i + 2, m - 1)]
		for j in n:
			var t := float(j) / n; var t2 := t * t; var t3 := t2 * t
			out.push_back(0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3))
	out.push_back(pts[m - 1]); return out
## the cord's way: out of the drum, past the yoke, along the lower arm's west bar in its clips (hanging a little between
## them), round the outside of the elbow in a loop, along under the upper arm's west bar in its clips, out past the head's
## plates, up behind them and over in an arch into the nipple (as the owner's first picture). And the other cord from the base across the desk into its grommet
static func cord_path() -> PackedVector3Array:
	var E := elbow(); var cx := -BAR.y - 0.21; var ux := -(UP_X.x + UP_X.y) * 0.5; var down := -(UP_H + 0.22)
	var pts: Array = [DRUM + Vector3(-DRUM_R + 0.05, 0.24, 0.0), DRUM + Vector3(-DRUM_R - 0.38, 0.32, -0.45), Vector3(-1.98, 1.72, -3.3), Vector3(-1.78, 2.02, -4.65)]
	for i in CLIPS.size():
		pts.push_back(_low(CLIPS[i], cx))
		if i < CLIPS.size() - 1: pts.push_back(_low((CLIPS[i] + CLIPS[i + 1]) * 0.5, cx, -0.14))
	pts.append_array([_low(28.6, cx - 0.04, -0.2), _low(30.6, -1.95, -0.7), E + Vector3(-2.78, -0.85, -0.55), E + Vector3(-2.98, 0.3, -1.2), E + Vector3(-2.75, 1.05, -0.35), E + Vector3(-2.7, 0.05, 1.5), _upp(2.6, -2.2, -0.62), _upp(3.6, ux, down)])
	for i in UP_CLIPS.size():
		pts.push_back(_upp(UP_CLIPS[i], ux, down))
		if i < UP_CLIPS.size() - 1: pts.push_back(_upp((UP_CLIPS[i] + UP_CLIPS[i + 1]) * 0.5, ux, down - 0.13))
	var Hl := head() + LINK; var N := _nipple(); var a := shade_basis().y
	pts.append_array([_upp(22.4, ux - 0.1, down - 0.08), _upp(23.6, -2.55, -0.45), _upp(24.4, -2.75, 0.4), Hl + Vector3(-2.8, 1.25, -1.9), N + Vector3(-2.0, 1.55, -2.2), N + Vector3(-0.8, 1.55, -1.15), N + a * 1.2 + Vector3(-0.15, 0, -0.1), N + a * 0.4, N - a * 0.12])
	return _smooth(pts)
static func base_cord_path() -> PackedVector3Array:
	var d := _cord_way(); var p := Vector3(-d.z, 0, d.x)
	return _smooth([d * (BASE_R - 0.15) + Vector3(0, 0.42, 0), d * (BASE_R + 0.2) + Vector3(0, 0.41, 0), d * (BASE_R + 0.65) + Vector3(0, 0.27, 0), d * 4.75 + p * 0.15 + Vector3(0, 0.2, 0),
		d * 5.9 - p * 0.22 + Vector3(0, 0.2, 0), DESK_HOLE - d * 0.62 + Vector3(0, 0.2, 0), DESK_HOLE + Vector3(0, 0.02, 0), DESK_HOLE + Vector3(0, -0.6, 0)], 5)
static func _cords(A: RoomArt) -> void:
	A.xf = Transform3D.IDENTITY
	var kc := A.k("plastic")
	var path := cord_path(); kc.tube(path, 0.2, CORD, 8)
	kc.tube(base_cord_path(), 0.19, CORD, 8)
	# its clips: a black band round it, against the bar
	var cx := -BAR.y - 0.21; var ux := -(UP_X.x + UP_X.y) * 0.5; var down := -(UP_H + 0.22)
	var clip := PackedVector2Array([Vector2(0.24, -0.14), Vector2(0.28, -0.12), Vector2(0.29, -0.08), Vector2(0.29, 0.08), Vector2(0.28, 0.12), Vector2(0.24, 0.14)])
	for s: float in CLIPS: _pin(A, Transform3D.IDENTITY, "plastic", _low(s, cx), DIR, clip, Color("262321"), 14, true)
	for s: float in UP_CLIPS: _pin(A, Transform3D.IDENTITY, "plastic", _upp(s, ux, down), UP_DIR, clip, Color("262321"), 14, true)
	# the desk's grommet the cord goes down through: a black ring round a dark hole
	A.xf = Transform3D.IDENTITY
	_spin(A.k("plastic"), PackedVector2Array([Vector2(0.42, 0.0), Vector2(0.44, 0.05), Vector2(0.52, 0.075), Vector2(0.66, 0.06), Vector2(0.7, 0.0)]), Color("232120"), 28, 0.0, TAU, DESK_HOLE)
	A.region = "glow"; A.k("glow").disc(DESK_HOLE + Vector3(0, 0.02, 0), 0.43, Color("0e0c0b"), 20); A.region = "main"
