class_name RoomKit
extends RefCounted
## Stage 5's room as RoomArt models it (1.67.0): shapes gathered into one mesh per material, each corner with its colour (a
## screen colour), its normal and its place on the material's picture counted in metres (the material repeats its picture so
## many times a metre: a board's grain runs along it, the gingham's checks keep their size on a pillow and on a mattress).
## Shapes go where the current transform (xf: RoomArt sets it) puts them. Faces are turned to be seen from the side their
## normals point to, as MeshKit's are.

var vs := PackedVector3Array(); var ns := PackedVector3Array(); var cs := PackedColorArray(); var uv := PackedVector2Array(); var idx := PackedInt32Array()
var xf := Transform3D.IDENTITY; var nb := Basis.IDENTITY   # where shapes go, and how their normals turn (the inverse transpose)
var ident := true                                             # (no transform: corners go as given)
var cap := 0.0   # (1.87.0) no corner's colour brighter than this (its luminance, as a screen colour): 5-1's kitchen's paint and plastic (KitchenArt.WHITE_CAP); 0, none

func corners() -> int: return vs.size()
func tris() -> int: return idx.size() / 3
func is_empty() -> bool: return vs.is_empty()
func set_xf(t: Transform3D) -> void: xf = t; nb = t.basis.inverse().transposed(); ident = t == Transform3D.IDENTITY

func _v(p: Vector3, n: Vector3, c: Color, t: Vector2) -> int:
	if ident: vs.push_back(p); ns.push_back(n.normalized())
	else: vs.push_back(xf * p); ns.push_back((nb * n).normalized())
	if cap > 0.0:
		var l := 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b
		if l > cap: c = Color(c.r * cap / l, c.g * cap / l, c.b * cap / l, c.a)
	cs.push_back(c); uv.push_back(t); return vs.size() - 1
## three corners as a face, turned so that it is seen from the side their normals point to (Godot shows the side from which
## the corners run clockwise)
func _tri(a: int, b: int, c: int) -> void:
	if (vs[c] - vs[a]).cross(vs[b] - vs[a]).dot(ns[a] + ns[b] + ns[c]) >= 0.0: idx.push_back(a); idx.push_back(b); idx.push_back(c)
	else: idx.push_back(a); idx.push_back(c); idx.push_back(b)

## four corners round a face, one normal, each its own place on the picture
func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, col: Color, ta := Vector2.ZERO, tb := Vector2.ZERO, tc := Vector2.ZERO, td := Vector2.ZERO) -> void:
	var o := _v(a, n, col, ta); _v(b, n, col, tb); _v(c, n, col, tc); _v(d, n, col, td)
	_tri(o, o + 1, o + 2); _tri(o, o + 2, o + 3)
func tri(a: Vector3, b: Vector3, c: Vector3, n: Vector3, col: Color, ta := Vector2.ZERO, tb := Vector2.ZERO, tc := Vector2.ZERO) -> void:
	var o := _v(a, n, col, ta); _v(b, n, col, tb); _v(c, n, col, tc); _tri(o, o + 1, o + 2)

## a face of a box: the picture's u along 'gu' (an axis), v along 'gv'
static func _pt(p: Vector3, gu: int, gv: int, off: Vector2) -> Vector2: return Vector2(p[gu], p[gv]) + off
## a point with three axes' values given by axis number
static func _put(a: int, va: float, b: int, vb: float, c: int, vc: float) -> Vector3:
	var p := Vector3.ZERO; p[a] = va; p[b] = vb; p[c] = vc; return p
static func _axes(n_ax: int, grain: int) -> Vector2i:
	var o := [1, 2] if n_ax == 0 else ([0, 2] if n_ax == 1 else [0, 1])
	if grain == o[1]: return Vector2i(o[1], o[0])
	return Vector2i(o[0], o[1])

## a box from lo to hi, its edges cut off at 'bev' (0: sharp). Its picture runs along 'grain' (0 x, 1 y, 2 z) on the faces
## along it; 'off' slides the picture, so two boards are not alike. 'skip' leaves faces out (bits: +x, -x, +y, -y, +z, -z),
## those against something or never seen
func box(lo: Vector3, hi: Vector3, col: Color, grain := 0, bev := 0.0, off := Vector2.ZERO, skip := 0) -> void:
	var e := minf(bev, minf(hi.x - lo.x, minf(hi.y - lo.y, hi.z - lo.z)) * 0.45)
	for ax in 3:
		for s in [1, -1]:
			var bit := 1 << (ax * 2 + (0 if s > 0 else 1))
			if skip & bit: continue
			var n := Vector3.ZERO; n[ax] = s; var a2 := _axes(ax, grain)
			var u: int = a2.x; var w: int = a2.y
			var pl: float = hi[ax] if s > 0 else lo[ax]
			var lu: float = lo[u] + e; var hu: float = hi[u] - e; var lw: float = lo[w] + e; var hw: float = hi[w] - e
			var c0 := _put(ax, pl, u, lu, w, lw); var c1 := _put(ax, pl, u, hu, w, lw); var c2 := _put(ax, pl, u, hu, w, hw); var c3 := _put(ax, pl, u, lu, w, hw)
			quad(c0, c1, c2, c3, n, col, _pt(c0, u, w, off), _pt(c1, u, w, off), _pt(c2, u, w, off), _pt(c3, u, w, off))
	if e <= 0.0: return
	# the cut edges: between each two faces that meet, a strip at 45 degrees
	for a in 3:
		for b in range(a + 1, 3):
			var c3 := 3 - a - b
			for sa in [1, -1]:
				for sb in [1, -1]:
					var n := Vector3.ZERO; n[a] = sa; n[b] = sb; n = n.normalized()
					var pa: float = hi[a] if sa > 0 else lo[a]; var pb: float = (hi[b] - e) if sb > 0 else (lo[b] + e)
					var qa: float = (hi[a] - e) if sa > 0 else (lo[a] + e); var qb: float = hi[b] if sb > 0 else lo[b]
					var p0 := _put(a, pa, b, pb, c3, lo[c3] + e); var p1 := _put(a, pa, b, pb, c3, hi[c3] - e)
					var q0 := _put(a, qa, b, qb, c3, lo[c3] + e); var q1 := _put(a, qa, b, qb, c3, hi[c3] - e)
					var a2 := _axes(a, grain); var u: int = a2.x; var w: int = a2.y
					quad(p0, p1, q1, q0, n, col, _pt(p0, u, w, off), _pt(p1, u, w, off), _pt(q1, u, w, off), _pt(q0, u, w, off))
	# and the corners, three-sided
	for sx in [1, -1]:
		for sy in [1, -1]:
			for sz in [1, -1]:
				var X: float = hi.x if sx > 0 else lo.x; var Y: float = hi.y if sy > 0 else lo.y; var Z: float = hi.z if sz > 0 else lo.z
				var ix: float = X - sx * e; var iy: float = Y - sy * e; var iz: float = Z - sz * e
				var a := Vector3(X, iy, iz); var b := Vector3(ix, Y, iz); var c := Vector3(ix, iy, Z)
				tri(a, b, c, Vector3(sx, sy, sz).normalized(), col, Vector2(a.x, a.z) + off, Vector2(b.x, b.z) + off, Vector2(c.x, c.z) + off)

## an upright round thing on (c.x, c.z) from c.y up h: radius r0 at its foot, r1 at its top, n sides; its ends closed if
## asked. Its picture: u round it (metres), v up it
func cyl(c: Vector3, r0: float, r1: float, h: float, col: Color, n := 12, top := true, foot := false, smooth := true, a0 := 0.0, a1 := TAU) -> void:
	var prof := PackedVector2Array([Vector2(r0, 0.0), Vector2(r1, h)])
	lathe(c, prof, col, n, smooth, a0, a1)
	if top and r1 > 0.0: disc(c + Vector3(0, h, 0), r1, col, n, 0.0, true, a0, a1)
	if foot and r0 > 0.0: disc(c, r0, col, n, 0.0, false, a0, a1)

## a flat round (a ring if r_in > 0) on (c.x, c.z) at c.y, facing up (or down)
func disc(c: Vector3, r: float, col: Color, n := 12, r_in := 0.0, up := true, a0 := 0.0, a1 := TAU) -> void:
	var nrm := Vector3.UP if up else Vector3.DOWN
	for i in n:
		var t0 := a0 + (a1 - a0) * i / n; var t1 := a0 + (a1 - a0) * (i + 1) / n
		var d0 := Vector3(cos(t0), 0, sin(t0)); var d1 := Vector3(cos(t1), 0, sin(t1))
		if r_in > 0.0:
			var p0 := c + d0 * r_in; var p1 := c + d1 * r_in; var p2 := c + d1 * r; var p3 := c + d0 * r
			quad(p0, p1, p2, p3, nrm, col, Vector2(p0.x, p0.z), Vector2(p1.x, p1.z), Vector2(p2.x, p2.z), Vector2(p3.x, p3.z))
		else:
			var p1 := c + d0 * r; var p2 := c + d1 * r
			tri(c, p1, p2, nrm, col, Vector2(c.x, c.z), Vector2(p1.x, p1.z), Vector2(p2.x, p2.z))

## an outline (radius, height) turned round the upright axis through (c.x, c.z), from c.y; n sides between angles a0 and a1.
## smooth: one normal per corner round it (a turned leg), else flat faces (a hexagonal pencil)
func lathe(c: Vector3, prof: PackedVector2Array, col: Color, n := 16, smooth := true, a0 := 0.0, a1 := TAU) -> void:
	var m := prof.size(); var len_ := PackedFloat32Array([0.0])
	for j in range(1, m): len_.push_back(len_[j - 1] + prof[j].distance_to(prof[j - 1]))
	# each outline segment's outward normal in (r, y)
	var seg_n: Array[Vector2] = []
	for j in m - 1:
		var d := prof[j + 1] - prof[j]; seg_n.push_back(Vector2(d.y, -d.x).normalized())
	if smooth:
		var base := vs.size(); var cols := n + 1
		for i in n + 1:
			var t := a0 + (a1 - a0) * i / n; var ca := cos(t); var sa := sin(t)
			for j in m:
				var sn: Vector2
				if j == 0: sn = seg_n[0]
				elif j == m - 1: sn = seg_n[m - 2]
				else: sn = (seg_n[j - 1] + seg_n[j]).normalized()
				var p := c + Vector3(prof[j].x * ca, prof[j].y, prof[j].x * sa)
				_v(p, Vector3(sn.x * ca, sn.y, sn.x * sa), col, Vector2(t * maxf(prof[j].x, 0.05), len_[j]))
		for i in n:
			for j in m - 1:
				var p00 := base + i * m + j; var p01 := p00 + 1; var p10 := base + (i + 1) * m + j; var p11 := p10 + 1
				_tri(p00, p10, p11); _tri(p00, p11, p01)
	else:
		for i in n:
			var t0 := a0 + (a1 - a0) * i / n; var t1 := a0 + (a1 - a0) * (i + 1) / n; var tm := (t0 + t1) * 0.5
			for j in m - 1:
				var sn := seg_n[j]; var nn := Vector3(sn.x * cos(tm), sn.y, sn.x * sin(tm))
				var q0 := c + Vector3(prof[j].x * cos(t0), prof[j].y, prof[j].x * sin(t0)); var q1 := c + Vector3(prof[j].x * cos(t1), prof[j].y, prof[j].x * sin(t1))
				var q2 := c + Vector3(prof[j + 1].x * cos(t1), prof[j + 1].y, prof[j + 1].x * sin(t1)); var q3 := c + Vector3(prof[j + 1].x * cos(t0), prof[j + 1].y, prof[j + 1].x * sin(t0))
				var w := prof[j].x * (t1 - t0)
				quad(q0, q1, q2, q3, nn, col, Vector2(0, len_[j]), Vector2(w, len_[j]), Vector2(w, len_[j + 1]), Vector2(0, len_[j + 1]))

## an egg of radii r about c: n round, 'rings' from pole to pole. unit: the picture once over it (a globe's map), else metres
func ball(c: Vector3, r: Vector3, col: Color, n := 12, rings := 8, unit := false) -> void:
	var base := vs.size()
	for j in rings + 1:
		var v := float(j) / rings; var ph := PI * v; var sp := sin(ph); var cp := cos(ph)
		for i in n + 1:
			var u := float(i) / n; var t := TAU * u
			var d := Vector3(-cos(t) * sp, cp, sin(t) * sp)
			var p := c + d * r
			var nn := Vector3(d.x / r.x, d.y / r.y, d.z / r.z).normalized()
			_v(p, nn, col, Vector2(u, v) if unit else Vector2(u * TAU * maxf(r.x, r.z), v * PI * r.y))
	for j in rings:
		for i in n:
			var a := base + j * (n + 1) + i; var b := a + 1; var cc := a + n + 1; var d := cc + 1
			if j != 0: _tri(a, cc, b)
			if j != rings - 1: _tri(b, cc, d)

## rows of corners (each row as long as the others) as one smooth sheet: a pillow's top, a draped blanket, a curtain. Its
## picture: u along a row, v across the rows, in metres as the sheet lies (or 'uvs', rows of places, if given)
func grid(rows: Array, col, uvs: Array = [], two := false, close_u := false) -> void:
	var R := rows.size(); var C: int = (rows[0] as PackedVector3Array).size(); var base := vs.size()
	var pts: Array[PackedVector3Array] = []
	for r in R: pts.push_back(rows[r])
	# texture places: arc lengths along the rows and across them
	for r in R:
		var row := pts[r]; var acc := 0.0
		for c in C:
			if c > 0: acc += row[c].distance_to(row[c - 1])
			var vv := 0.0
			if r > 0: vv = _cross_len(pts, r, c)
			var nrm := _grid_n(pts, r, c, R, C, close_u)
			var cc: Color = col if col is Color else (col as Callable).call(r, c)
			var t: Vector2 = (uvs[r] as PackedVector2Array)[c] if not uvs.is_empty() else Vector2(acc, vv)
			_v(row[c], nrm, cc, t)
	for r in R - 1:
		for c in C - 1:
			var a := base + r * C + c; var b := a + 1; var d := a + C; var e := d + 1
			_tri(a, d, e); _tri(a, e, b)
		if close_u:
			var a2 := base + r * C + C - 1; var b2 := base + r * C; var d2 := a2 + C; var e2 := b2 + C
			_tri(a2, d2, e2); _tri(a2, e2, b2)
	if two:   # the back of it too (a curtain seen from behind, a flag)
		var o := vs.size(); var n0 := o - base
		for i in n0: vs.push_back(vs[base + i]); ns.push_back(-ns[base + i]); cs.push_back(cs[base + i]); uv.push_back(uv[base + i])
		var cnt := idx.size()
		var start := cnt - ((R - 1) * (C - 1) + (R - 1 if close_u else 0)) * 6
		for k in range(start, cnt, 3): idx.push_back(idx[k] + n0); idx.push_back(idx[k + 2] + n0); idx.push_back(idx[k + 1] + n0)
static func _cross_len(pts: Array[PackedVector3Array], r: int, c: int) -> float:
	var acc := 0.0
	for k in range(1, r + 1): acc += pts[k][c].distance_to(pts[k - 1][c])
	return acc
static func _grid_n(pts: Array[PackedVector3Array], r: int, c: int, R: int, C: int, close_u: bool) -> Vector3:
	var row := pts[r]
	var cl := c - 1 if c > 0 else (C - 1 if close_u else c); var cr := c + 1 if c < C - 1 else (0 if close_u else c)
	var du := row[cr] - row[cl]
	var dv := pts[mini(r + 1, R - 1)][c] - pts[maxi(r - 1, 0)][c]
	var n := dv.cross(du)
	return n.normalized() if n.length_squared() > 1e-12 else Vector3.UP

## a round tube along a path, radius r (or one radius a point), n round; its picture along it
func tube(path: PackedVector3Array, r, col: Color, n := 8, caps := false, up := Vector3.UP) -> void:
	var circle := PackedVector2Array()
	for i in n + 1: var t := TAU * i / n; circle.push_back(Vector2(cos(t), sin(t)))
	var fr := frames(path, up); var rows := []
	var m := path.size()
	for k in m:
		var rr: float = (r as PackedFloat32Array)[k] if r is PackedFloat32Array else float(r)
		var row := PackedVector3Array(); var F: Array = fr[k]
		for q in circle: row.push_back(path[k] + (F[1] as Vector3) * q.x * rr + (F[2] as Vector3) * q.y * rr)
		rows.push_back(row)
	# rows run round; the sheet's rows are along the path, so swap: grid rows = path steps
	grid(rows, col)
	if caps:
		for k in [0, m - 1]:
			var F: Array = fr[k]; var t: Vector3 = F[0] * (-1.0 if k == 0 else 1.0); var rr: float = (r as PackedFloat32Array)[k] if r is PackedFloat32Array else float(r)
			for i in n:
				var p1 := path[k] + (F[1] as Vector3) * circle[i].x * rr + (F[2] as Vector3) * circle[i].y * rr
				var p2 := path[k] + (F[1] as Vector3) * circle[i + 1].x * rr + (F[2] as Vector3) * circle[i + 1].y * rr
				tri(path[k], p1, p2, t, col)

## each point's frame along a path: [its way along, its side, its up], the up kept as near 'up' as the way allows
static func frames(path: PackedVector3Array, up := Vector3.UP) -> Array:
	var out := []; var m := path.size()
	for k in m:
		var t := (path[mini(k + 1, m - 1)] - path[maxi(k - 1, 0)]).normalized()
		var s := t.cross(up)
		if s.length_squared() < 1e-6: s = t.cross(Vector3.RIGHT)
		s = s.normalized(); var u := s.cross(t).normalized()
		out.push_back([t, s, u])
	return out

## an outline (side, up) swept along a path, its frames keeping up near 'up' (or as given: 'fr' from frames()); closed: the
## outline's last point back to its first
func sweep(path: PackedVector3Array, shape: PackedVector2Array, col, up := Vector3.UP, closed := false, fr: Array = []) -> void:
	if fr.is_empty(): fr = frames(path, up)
	var rows := []
	for k in path.size():
		var F: Array = fr[k]; var row := PackedVector3Array()
		for q in shape: row.push_back(path[k] + (F[1] as Vector3) * q.x + (F[2] as Vector3) * q.y)
		rows.push_back(row)
	grid(rows, col, [], false, closed)

## a flat outline (x, y) at z = 0 pushed out to z = depth (+z), its two faces and its sides
func extrude(poly: PackedVector2Array, depth: float, col: Color, front := true, back := true, sides := true) -> void:
	var tri_i := Geometry2D.triangulate_polygon(poly)
	if front:
		for k in range(0, tri_i.size(), 3):
			var a := poly[tri_i[k]]; var b := poly[tri_i[k + 1]]; var c := poly[tri_i[k + 2]]
			tri(Vector3(a.x, a.y, depth), Vector3(b.x, b.y, depth), Vector3(c.x, c.y, depth), Vector3.BACK, col, a, b, c)
	if back:
		for k in range(0, tri_i.size(), 3):
			var a := poly[tri_i[k]]; var b := poly[tri_i[k + 1]]; var c := poly[tri_i[k + 2]]
			tri(Vector3(a.x, a.y, 0), Vector3(b.x, b.y, 0), Vector3(c.x, c.y, 0), Vector3.FORWARD, col, a, b, c)
	if sides:
		var m := poly.size(); var area := 0.0
		for k in m: area += poly[k].x * poly[(k + 1) % m].y - poly[(k + 1) % m].x * poly[k].y
		var acc := 0.0
		for k in m:
			var a := poly[k]; var b := poly[(k + 1) % m]; var d := b - a; var l := d.length()
			if l < 1e-6: continue
			var nn := Vector3(d.y, -d.x, 0).normalized() * (1.0 if area > 0.0 else -1.0)   # (outward: the outline runs anticlockwise, y up, when its area is positive)
			quad(Vector3(a.x, a.y, 0), Vector3(b.x, b.y, 0), Vector3(b.x, b.y, depth), Vector3(a.x, a.y, depth), nn, col, Vector2(acc, 0), Vector2(acc + l, 0), Vector2(acc + l, depth), Vector2(acc, depth))
			acc += l

## a puffed cushion filling the box lo..hi (a superellipsoid): flat where it lies, its top and sides rounded, its corners
## pinched down (a pillow, a sandbag, a beanbag). 'edge': how square it is round its edge (smaller: squarer), 'top': how
## round over its top; n: how finely
func cushion(lo: Vector3, hi: Vector3, col: Color, edge := 0.3, top := 0.6, pinch := 0.25, n := 8, uv_off := Vector2.ZERO) -> void:
	var c := (lo + hi) * 0.5; var h := (hi - lo) * 0.5
	var rings := n; var segs := n * 4; var rows := []
	for j in rings + 1:
		var ph := PI * (1.0 - float(j) / rings); var sp := sin(ph) if j > 0 and j < rings else 0.0; var cp := cos(ph)   # (from its foot up: its faces look out; its two ends are points)
		var ry := signf(cp) * pow(absf(cp), top); var rr := pow(sp, top)
		var row := PackedVector3Array()
		for i in segs + 1:
			var t := TAU * (i % segs) / segs; var ct := cos(t); var st := sin(t)   # (the last point is the first one again: sin(TAU) is not quite nought, and raised to `edge` that was a gap of 0.035 down the fridge's front, 1.102.0)
			var ex := signf(ct) * pow(absf(ct), edge); var ez := signf(st) * pow(absf(st), edge)
			var x := ex * rr; var z := ez * rr
			var y := ry * (1.0 - pinch * x * x * z * z)
			var p := Vector3(c.x + x * h.x, maxf(c.y + y * h.y, lo.y), c.z + z * h.z)
			row.push_back(p)
		rows.push_back(row)
	var uvs := []
	for j in rings + 1:
		var ur := PackedVector2Array()
		for i in segs + 1: var p: Vector3 = (rows[j] as PackedVector3Array)[i]; ur.push_back(Vector2(p.x, p.z + (p.y - lo.y) * 0.6) + uv_off)
		uvs.push_back(ur)
	grid(rows, col, uvs)

func mesh() -> ArrayMesh:
	var arr := []; arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = vs; arr[Mesh.ARRAY_NORMAL] = ns; arr[Mesh.ARRAY_COLOR] = cs; arr[Mesh.ARRAY_TEX_UV] = uv; arr[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); return m
