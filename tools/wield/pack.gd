extends SceneTree
## Makes what the yard's sculpted men carry and wear (1.107.0): godot --headless --path godot -s ../tools/wield/pack.gd [-- name ...]
## writes res://art/wield/<name>.res, one mesh each with its own plainer levels in it (the engine picks one by how big it is on the screen).
## rifle, sniper, lmg, deagle: the player's own guns (M4Art, SniperArt, LmgArt, PistolArt), all their pieces in one, their own space
## (-z the muzzle, +y up). bat, knife, grenade: in the space of the hand that holds them (y the way out of the thumb's side of the fist,
## 0 its middle, z the way the palm faces). lance: as the guns. vest, tanks, pouch: as they lie on the light-saber man as he is made
## (SaberBones.REST: +z his front, +x his left), measured on his own coat. helmet: round the middle of the head, +z its front.
var k: ArtKit; var body_v := PackedVector3Array()
func _init() -> void:
	var want := OS.get_cmdline_user_args(); DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://art/wield"))
	var all := {"rifle": func(): gun(M4Art.pieces()), "sniper": func(): gun(SniperArt.pieces()), "lmg": func(): gun(LmgArt.pieces()), "deagle": func(): gun(PistolArt.pieces()),
		"bat": bat, "knife": knife, "grenade": grenade, "lance": lance, "vest": vest, "tanks": tanks, "pouch": pouch, "helmet": helmet}
	for n: String in all:
		if not want.is_empty() and n not in want: continue
		k = ArtKit.new(); all[n].call(); save(n)
	quit()

func save(n: String) -> void:
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = k.vs; arr[Mesh.ARRAY_NORMAL] = k.ns; arr[Mesh.ARRAY_COLOR] = k.cs; arr[Mesh.ARRAY_TEX_UV] = k.u1; arr[Mesh.ARRAY_TEX_UV2] = k.u2; arr[Mesh.ARRAY_INDEX] = k.idx
	var im := ImporterMesh.new(); im.add_surface(Mesh.PRIMITIVE_TRIANGLES, arr); im.generate_lods(60.0, 25.0, [])
	var lv := []
	for i in im.get_surface_lod_count(0): lv.push_back("%d at %.4f" % [im.get_surface_lod_indices(0, i).size() / 3, im.get_surface_lod_size(0, i)])
	var m := im.get_mesh(); var p := "res://art/wield/%s.res" % n
	print("%-8s %s: %d triangles, %d points, box %s | plainer: %s | %s, %d KB" % [n, p, k.idx.size() / 3, k.vs.size(), m.get_aabb(), ", ".join(lv), error_string(ResourceSaver.save(m, p, ResourceSaver.FLAG_COMPRESS)), FileAccess.get_file_as_bytes(p).size() / 1024])

func gun(pieces: Array) -> void:
	for q: Array in pieces:
		if q[1] == "optic": continue
		var n := k.idx.size(); (q[2] as Callable).call(k)
		if q[0] == "drum":
			var T := Transform3D(Basis.from_euler(LmgArt.DRUM_TURN), LmgArt.DRUM_C).affine_inverse(); var h: float = LmgArt.DRUM_T * 0.5; var R: float = LmgArt.DRUM_R
			face_out(n, T, -h - 0.0001, -h + 0.0001, 0.0, R - 0.027, -1.0); face_out(n, T, h - 0.0001, h + 0.0013, R - 0.0145, R - 0.0100, 1.0)
## two rings of the machine gun's drum look inward (LmgArt.drum, noted in BUGS.md): its whole front, and a narrow one round its back just inside the
## rim, where you see through it. What lies between those heights and distances from its middle (in the drum's own space, T) is turned to look out (way)
func face_out(from: int, T: Transform3D, z0: float, z1: float, r0: float, r1: float, way: float) -> void:
	var turned := 0
	for i in range(from, k.idx.size(), 3):
		var q := [T * k.vs[k.idx[i]], T * k.vs[k.idx[i + 1]], T * k.vs[k.idx[i + 2]]]; var n: Vector3 = (q[2] - q[0]).cross(q[1] - q[0]).normalized()
		if n.z * way > -0.5 or q.any(func(v: Vector3) -> bool: return v.z < z0 or v.z > z1 or Vector2(v.x, v.y).length() < r0 - 0.0001 or Vector2(v.x, v.y).length() > r1): continue
		var t := k.idx[i + 1]; k.idx[i + 1] = k.idx[i + 2]; k.idx[i + 2] = t; turned += 1
		for j in 3: k.ns[k.idx[i + j]] = -(T.basis.inverse() * n)
	print("the drum: %d faces turned to look out" % turned)

const ALU := M4Art.ALU; const STEEL := M4Art.STEEL; const RUBBER := M4Art.RUBBER; const POLY := M4Art.POLY
func outline(p: Array) -> PackedVector2Array: return PackedVector2Array(p.map(func(q: Array) -> Vector2: return Vector2(q[0], q[1])))
func ribs(y0: float, y1: float, r: float, n: int, d: float) -> Array:   # (n rounded turns of tape)
	var o := []; var p := (y1 - y0) / n
	for i in n: var a := y0 + i * p; o.append_array([[r - d, a], [r, a + p * 0.25], [r, a + p * 0.75]])
	return o + [[r - d, y1]]

## an aluminium baseball bat, 84 cm: black tape on its handle, a painted band, a dark cap on its end
func bat() -> void:
	k.paint("1c1d20", 0.0, 0.7, RUBBER); k.lathe(outline([[0.0, -0.160], [0.016, -0.160], [0.0238, -0.1555], [0.0255, -0.149], [0.0238, -0.1425], [0.0175, -0.137], [0.0138, -0.131]]), 24)
	k.lathe(outline(ribs(-0.131, 0.128, 0.0146, 20, 0.0011)), 20)
	k.paint("c4c9d1", 0.55, 0.30); k.lathe(outline([[0.0122, 0.126], [0.0126, 0.16], [0.0142, 0.215], [0.0172, 0.27], [0.0216, 0.325], [0.0262, 0.38], [0.0302, 0.435], [0.0324, 0.480], [0.0331, 0.512]]), 32)
	for q: Array in [["a01c22", 0.512, 0.524], ["c4c9d1", 0.524, 0.530], ["17181b", 0.530, 0.566], ["c4c9d1", 0.566, 0.572], ["a01c22", 0.572, 0.584]]: k.paint(q[0], 0.55 if q[0] == "c4c9d1" else 0.25, 0.32); k.lathe(outline([[0.0332, q[1]], [0.0334, q[2]]]), 32)
	k.paint("c4c9d1", 0.55, 0.30); k.lathe(outline([[0.0334, 0.584], [0.0334, 0.645], [0.0328, 0.660]]), 32)
	k.paint("2a2c31", 0.1, 0.5, POLY); k.lathe(outline([[0.0331, 0.659], [0.0322, 0.6665], [0.0290, 0.6735], [0.0235, 0.6785], [0.0130, 0.6810], [0.0, 0.6815]]), 32)

## a combat knife (its handle of leather rings, a steel guard and pommel, a clip-pointed blade 18 cm long); its edge the way the knuckles go (-x)
func knife() -> void:
	var rings: Array = []; var n := 22
	for i in n * 3 + 1:
		var t := float(i) / (n * 3); var y := lerpf(-0.056, 0.058, t); var w := 1.0 + 0.05 * cos(t * TAU * 1.0 + PI) - (0.045 if i % 3 == 0 else 0.0); rings.push_back(oval(0.0158 * w, 0.0118 * w, y, 18))
	k.paint("3a261a", 0.0, 0.62, RUBBER); k.grid(rings)
	k.paint("9a9fa8", 0.6, 0.34, STEEL); plate(0.0150, 0.0112, -0.0665, -0.056); plate(0.0322, 0.0085, 0.058, 0.0645)
	# the blade: a spine, a flat, a bevel to its edge, and a fuller along it
	var st := [[0.0645, -0.0185, 0.0135, 0.0], [0.090, -0.0195, 0.0135, 0.0], [0.150, -0.0200, 0.0135, 0.0], [0.182, -0.0192, 0.0130, 0.0], [0.200, -0.0172, 0.0098, 0.0], [0.218, -0.0135, 0.0062, 0.0], [0.233, -0.0085, 0.0028, 0.0], [0.2445, -0.0022, -0.0012, 0.0]]
	k.paint("c9ced6", 0.7, 0.26, STEEL)
	for side: float in [-1.0, 1.0]:
		for i in st.size() - 1:
			var a: Array = st[i]; var b: Array = st[i + 1]; var h := 0.0024 * side; var ha := h * clampf((a[2] - a[1]) / 0.030, 0.12, 1.0); var hb := h * clampf((b[2] - b[1]) / 0.030, 0.12, 1.0); var ma := lerpf(a[1], a[2], 0.42); var mb := lerpf(b[1], b[2], 0.42)
			k.quad(Vector3(ma, a[0], ha), Vector3(a[2], a[0], ha), Vector3(b[2], b[0], hb), Vector3(mb, b[0], hb), Vector3(0, 0, side))
			k.quad(Vector3(a[1], a[0], 0.0), Vector3(ma, a[0], ha), Vector3(mb, b[0], hb), Vector3(b[1], b[0], 0.0), Vector3(-0.16, 0, side).normalized())
	for i in st.size() - 1: var a: Array = st[i]; var b: Array = st[i + 1]; var ha := 0.0024 * clampf((a[2] - a[1]) / 0.030, 0.12, 1.0); var hb := 0.0024 * clampf((b[2] - b[1]) / 0.030, 0.12, 1.0); var d := Vector3(b[0] - a[0], a[2] - b[2], 0.0).normalized(); k.quad(Vector3(a[2], a[0], -ha), Vector3(a[2], a[0], ha), Vector3(b[2], b[0], hb), Vector3(b[2], b[0], -hb), d)
	k.paint("6a6e76", 0.6, 0.42, STEEL)
	for side: float in [-1.0, 1.0]: k.at(Vector3(0.0072, 0.118, 0.00235 * side)); k.extrude(ArtKit.rrect(0.0052, 0.088, 0.0025), 0.0004); k.pop()
func oval(rx: float, rz: float, y: float, n: int) -> PackedVector3Array:
	var o := PackedVector3Array()
	for i in n: var a := TAU * i / n; o.push_back(Vector3(cos(a) * rx, y, sin(a) * rz))
	return o
func plate(rx: float, rz: float, y0: float, y1: float) -> void:   # (an oval plate across the handle, its edges eased)
	var b := 0.0015; k.grid([oval(rx - b, rz - b, y0, 22), oval(rx, rz, y0 + b, 22), oval(rx, rz, y1 - b, 22), oval(rx - b, rz - b, y1, 22)]); k.cap(oval(rx - b, rz - b, y0, 22), Vector3(0, y1, 0)); k.cap(oval(rx - b, rz - b, y1, 22), Vector3(0, y0, 0))

## a pineapple grenade: its segments, the fuse on it, the lever down its side, the pin's ring
func grenade() -> void:
	var rings: Array = []; var H := 0.074; var R := 0.0285; var rows := 25; var cols := 48
	for j in rows:
		var t := float(j) / (rows - 1); var y := (t - 0.5) * H; var e := (t - 0.5) * 2.0; var r := R * pow(maxf(1.0 - pow(absf(e), 2.6), 0.0), 0.42) + 0.004; var ring := PackedVector3Array(); var gy := 1.0 if j % 5 == 2 and j > 0 and j < rows - 1 else 0.0
		for i in cols: var a := TAU * i / cols; var g := maxf(gy, 1.0 if i % 6 == 0 else 0.0); ring.push_back(Vector3(cos(a) * (r - 0.0022 * g), y, sin(a) * (r - 0.0022 * g)))
		rings.push_back(ring)
	k.paint("4a5238", 0.1, 0.62, STEEL); k.grid(rings); k.cap(rings[0], Vector3.ZERO); k.cap(rings[rows - 1], Vector3.ZERO)
	k.paint("7d8478", 0.45, 0.45, STEEL); k.at(Vector3(0, H * 0.5 - 0.001, 0)); k.lathe(outline([[0.0135, 0.0], [0.0135, 0.004], [0.0095, 0.006], [0.0095, 0.017], [0.0075, 0.0195], [0.0, 0.020]]), 18); k.pop()
	var path := PackedVector3Array([Vector3(0.004, 0.0575, 0), Vector3(-0.012, 0.0585, 0), Vector3(-0.022, 0.053, 0), Vector3(-0.0295, 0.040, 0), Vector3(-0.0335, 0.022, 0), Vector3(-0.0345, 0.002, 0), Vector3(-0.0335, -0.016, 0)])
	k.sweep(ArtKit.spline(Array(path), 3), ArtKit.rrect(0.012, 0.0016, 0.0006, 1), Vector2.ONE, Vector3.BACK)
	k.paint("b9bdc4", 0.7, 0.3, STEEL); k.at(Vector3(0.013, 0.0545, 0.012), Vector3(0.5, 0.0, 0.9)); k.torus(0.0115, 0.0011, 22, 6); k.pop()

## the flamethrower's gun: the grip and the valve at its back, a hand grip ahead, the long tube, the shroud with its holes round the nozzle
func lance() -> void:
	k.paint("35373a", 0.4, 0.42, STEEL); M4Art.bore(k, 0.17, [[0.0, 0.0], [0.013, 0.0], [0.0165, 0.004], [0.0165, 0.055], [0.0135, 0.060], [0.0135, 0.62]], 20, 0.0)
	k.paint("2b2d30", 0.35, 0.5, STEEL); M4Art.bore(k, 0.115, [[0.0205, 0.0], [0.0225, 0.003], [0.0225, 0.105], [0.0205, 0.108]], 22, 0.0); k.rbox(Vector3(0.030, 0.040, 0.085), Vector3(0, -0.018, 0.062), 0.005)
	for g: Array in [[0.080, -0.30], [-0.215, 0.10]]:   # (the two grips, each on its own bracket)
		k.paint("2b2d30", 0.35, 0.5, STEEL); k.rbox(Vector3(0.026, 0.022, 0.044), Vector3(0, -0.024 if g[0] > 0.0 else -0.014, g[0] - 0.004), 0.004)
		k.paint("3a2a1e", 0.0, 0.6, RUBBER); k.at(Vector3(0, -0.030, g[0]), Vector3(PI + g[1], 0, 0)); k.lathe(outline([[0.0165, 0.0], [0.0180, 0.012], [0.0172, 0.030], [0.0182, 0.048], [0.0172, 0.066], [0.0186, 0.086], [0.0190, 0.098], [0.0150, 0.104], [0.0, 0.106]]), 16); k.pop()
	k.paint("b03020", 0.2, 0.45); k.at(Vector3(0.026, 0.006, 0.075), Vector3(0, 0, -PI / 2)); k.lathe(outline([[0.004, -0.008], [0.004, 0.006], [0.017, 0.007], [0.019, 0.010], [0.017, 0.013], [0.0, 0.014]]), 18); k.pop()   # (the valve's little wheel)
	k.paint("5a5d62", 0.55, 0.38, STEEL); M4Art.bore(k, -0.300, [[0.0145, 0.0], [0.0235, 0.004], [0.0245, 0.007], [0.0245, 0.018], [0.0225, 0.020]], 24, 0.0)
	var holes := 6   # (the shroud: bars between its holes, a ring at each end and in the middle)
	for z: float in [-0.320, -0.368, -0.416]: M4Art.bore(k, z, [[0.0205, 0.0], [0.0232, 0.0008], [0.0232, 0.0138], [0.0205, 0.0146]], 24, 0.0)
	for i in holes: k.paint("8a5a2a", 0.45, 0.48, STEEL); M4Art.bore(k, -0.330, [[0.0230, 0.0], [0.0230, 0.092]], 3, 0.0, 0.0, TAU * i / holes, TAU * (i + 0.55) / holes, false); M4Art.bore(k, -0.330, [[0.0212, 0.0], [0.0212, 0.092]], 3, 0.0, 0.0, TAU * i / holes, TAU * (i + 0.55) / holes, false)
	k.paint("17181a", 0.3, 0.6, STEEL); M4Art.bore(k, -0.425, [[0.0135, 0.0], [0.0165, 0.012], [0.0205, 0.030], [0.0195, 0.031], [0.0110, 0.012], [0.0, 0.010]], 22, 0.0)
	k.paint("6a6d72", 0.5, 0.4, STEEL); k.tube(ArtKit.spline([Vector3(0, 0.026, 0.05), Vector3(0, 0.031, -0.02), Vector3(0, 0.029, -0.24), Vector3(0, 0.032, -0.36), Vector3(0, 0.026, -0.452)], 5), 0.0042, 8)   # (the pilot light's gas)
	k.paint("2b2d30", 0.35, 0.5, STEEL); k.rbox(Vector3(0.016, 0.016, 0.012), Vector3(0, 0.026, -0.250), 0.003); k.rbox(Vector3(0.016, 0.016, 0.012), Vector3(0, 0.026, -0.03), 0.003)

# ---- on his body: measured on the coat he is made in ----
## the points of his coat's body (not of its sleeves, nor of his arms)
func coat() -> PackedVector3Array:
	if body_v.is_empty():
		var a := (load("res://art/saber/saber_0.res") as Mesh).surface_get_arrays(0); var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var J: PackedFloat32Array = a[Mesh.ARRAY_CUSTOM0]; var W: PackedFloat32Array = a[Mesh.ARRAY_CUSTOM1]
		var ok := [SaberBones.B_HIPS, SaberBones.B_SPINE, SaberBones.B_CHEST, SaberBones.B_CLAVL, SaberBones.B_CLAVR, SaberBones.B_NECK, SaberBones.B_SKFL, SaberBones.B_SKFR, SaberBones.B_SKSL, SaberBones.B_SKSR, SaberBones.B_SKBL, SaberBones.B_SKBR]
		for i in V.size():
			var w := 0.0
			for c in 4:
				if int(J[i * 4 + c] + 0.5) in ok: w += W[i * 4 + c]
			if w > 0.6: body_v.push_back(V[i])
	return body_v
## how far out from the upright line through (0, zc) his coat is at the height y, the way a (radians from his front, + to his left)
func girth(y: float, a: float, zc := 0.0) -> float:
	var best := 0.0; var d := Vector2(sin(a), cos(a))
	for v in coat():
		if absf(v.y - y) > 0.012: continue
		var q := Vector2(v.x, v.z - zc); var al := q.dot(d)
		if al > 0.0 and absf(q.x * d.y - q.y * d.x) < 0.014: best = maxf(best, al)
	return best
## ... and round him up over the shoulder at x: from (x, 1.28, 0) the way a (0 ahead, PI/2 up, PI behind)
func over(x: float, a: float) -> float:
	var best := 0.0; var d := Vector2(cos(a), sin(a))
	for v in coat():
		if absf(v.x - x) > 0.014: continue
		var q := Vector2(v.z, v.y - 1.28); var al := q.dot(d)
		if al > 0.0 and absf(q.x * d.y - q.y * d.x) < 0.014 and al < 0.36: best = maxf(best, al)
	return best
static func eased(r: PackedFloat32Array, times := 2) -> PackedFloat32Array:   # (what is missing filled from its neighbours, and all a little smoothed)
	for t in times:
		var o := r.duplicate()
		for i in r.size():
			var a := r[maxi(i - 1, 0)]; var b := r[mini(i + 1, r.size() - 1)]; o[i] = maxf(r[i], (a + b) * 0.5) if r[i] > 0.0 else maxf(a, b)
		r = o
	return r
## a strap `wide` across laid along points, its broad side on him (`out`: away from him at each point)
func strap(P: PackedVector3Array, out: PackedVector3Array, wide: float, thick: float) -> void:
	var rings: Array = []
	for i in P.size():
		var t := (P[mini(i + 1, P.size() - 1)] - P[maxi(i - 1, 0)]).normalized(); var n := (out[i] - t * out[i].dot(t)).normalized(); var s := t.cross(n); var h := wide * 0.5
		rings.push_back(PackedVector3Array([P[i] - s * h, P[i] - s * h + n * thick, P[i] - s * h * 0.8 + n * thick * 1.25, P[i] + s * h * 0.8 + n * thick * 1.25, P[i] + s * h + n * thick, P[i] + s * h]))
	k.grid(rings)
## a band round him at the height y, from the way a0 to a1
func band(y: float, a0: float, a1: float, wide: float, off := 0.004, n := 40) -> void:
	var r := PackedFloat32Array(); var P := PackedVector3Array(); var O := PackedVector3Array()
	for i in n + 1: r.push_back(maxf(girth(y - wide * 0.4, lerpf(a0, a1, float(i) / n)), girth(y + wide * 0.4, lerpf(a0, a1, float(i) / n))))
	r = eased(r, 3)
	for i in n + 1: var a := lerpf(a0, a1, float(i) / n); var d := Vector3(sin(a), 0, cos(a)); P.push_back(d * (r[i] + off) + Vector3(0, y, 0)); O.push_back(d)
	strap(P, O, wide, 0.004)
## a strap over the shoulder at x, from y0 in front to y1 behind; -> its two ends
func brace(x: float, y0: float, y1: float, wide: float, off := 0.004) -> void:
	var n := 40; var r := PackedFloat32Array(); var a0 := atan2(y0 - 1.28, 0.15); var a1 := PI - atan2(y1 - 1.28, 0.15); var P := PackedVector3Array(); var O := PackedVector3Array()
	for i in n + 1: r.push_back(maxf(over(x - wide * 0.4, lerpf(a0, a1, float(i) / n)), over(x + wide * 0.4, lerpf(a0, a1, float(i) / n))))
	r = eased(r, 3)
	for i in n + 1: var a := lerpf(a0, a1, float(i) / n); var d := Vector3(0, sin(a), cos(a)); P.push_back(Vector3(x, 1.28, 0) + d * (r[i] + off)); O.push_back(d)
	strap(P, O, wide, 0.004)

const CANVAS := "5b4a2c"; const WEB := "4a4230"
## the bomber's: a canvas panel on his chest with five red sticks taped to it, their wires to a timer, on straps
func vest() -> void:
	k.paint(WEB, 0.0, 0.9, RUBBER); brace(0.088, 1.36, 1.22, 0.042); brace(-0.088, 1.36, 1.22, 0.042); band(1.185, 0.0, TAU, 0.044)
	var rows: Array = []; var front: Array = []; var X := 17; var Y := 9   # (the panel: laid on his chest, a finger thick, never hollow)
	for j in Y:
		var row := PackedVector3Array()
		for i in X: var x := lerpf(-0.150, 0.150, float(i) / (X - 1)); var y := lerpf(1.172, 1.398, float(j) / (Y - 1)); row.push_back(Vector3(x, y, chest(x, y)))
		rows.push_back(row)
	for t in 3:   # (what dips between its neighbours is spanned)
		for j in Y:
			for i in range(1, X - 1): rows[j][i].z = maxf(rows[j][i].z, (rows[j][i - 1].z + rows[j][i + 1].z) * 0.5)
	for j in Y:
		var f := PackedVector3Array()
		for i in X: f.push_back(rows[j][i] + Vector3(0, 0, 0.014))
		front.push_back(f)
	k.paint(CANVAS, 0.0, 0.92, RUBBER); k.grid(front, false, true, [], PackedFloat32Array(), false, Vector3.BACK)
	for j in Y - 1:
		for i: int in [0, X - 1]: k.quad(front[j][i], front[j + 1][i], rows[j + 1][i] - Vector3(0, 0, 0.01), rows[j][i] - Vector3(0, 0, 0.01), Vector3.LEFT if i == 0 else Vector3.RIGHT)
	for i in X - 1:
		for j: int in [0, Y - 1]: k.quad(front[j][i], front[j][i + 1], rows[j][i + 1] - Vector3(0, 0, 0.01), rows[j][i] - Vector3(0, 0, 0.01), Vector3.DOWN if j == 0 else Vector3.UP)
	var sx := [-0.112, -0.056, 0.0, 0.056, 0.112]; var tops: Array = []
	for i in 5:   # (the sticks: red paper, its ends folded in, a cap and a wire)
		var x: float = sx[i]; var z := maxf(chest(x, 1.24), chest(x, 1.35)) + 0.030; var lean := atan2(chest(x, 1.35) - chest(x, 1.24), 0.11)
		k.at(Vector3(x, 1.200, z + 0.004), Vector3(lean * 0.6, 0, 0)); k.paint("9c2a1c", 0.0, 0.66, POLY); k.lathe(outline([[0.0, 0.003], [0.0135, 0.002], [0.0178, 0.0], [0.0184, 0.004], [0.0184, 0.166], [0.0178, 0.170], [0.0135, 0.168], [0.0, 0.167]]), 18)
		k.paint("c9a25e", 0.0, 0.8); k.lathe(outline([[0.0187, 0.074], [0.0187, 0.100]]), 18); k.paint("a8acb2", 0.6, 0.35, STEEL); k.at(Vector3(0, 0.166, 0)); k.cyl(0.0048, 0.0044, 0.016, 10); k.pop(); tops.push_back(k.xf * Vector3(0, 0.182, 0)); k.pop()
	k.paint("17181b", 0.0, 0.42, POLY)   # (the black tape round them)
	for y: float in [1.232, 1.336]:
		var P := PackedVector3Array(); var O := PackedVector3Array()
		for i in 45:
			var x := lerpf(-0.148, 0.148, i / 44.0); var near := 1.0
			for q: float in sx: near = minf(near, absf(x - q))
			var zz := chest(x, y) + 0.018 + (0.0335 if near < 0.0125 else (0.0315 if near < 0.02 else 0.026)) * (1.0 - smoothstep(0.128, 0.148, absf(x))); P.push_back(Vector3(x, y, zz)); O.push_back(Vector3.BACK)
		strap(P, O, 0.021, 0.0012)
	var bx := Vector3(0.050, 1.418, 0.0); bx.z = chest(0.05, 1.40) + 0.022; k.paint("26282c", 0.1, 0.5, POLY); k.rbox(Vector3(0.078, 0.046, 0.026), bx, 0.004)   # (the timer: its window, two knobs)
	k.paint("1c0605", 0.0, 0.25, 0, 0, 0.0); k.rbox(Vector3(0.040, 0.020, 0.003), bx + Vector3(-0.012, 0.004, 0.0135), 0.001, 1); k.paint("d8382a", 0.0, 0.5)
	for i in 4: M4Art._digit(k, 8, bx + Vector3(-0.0255 + i * 0.009, 0.004, 0.0152), Vector3.BACK, Vector3.RIGHT * 2.6, Vector3.UP * 2.6)
	k.paint("a8acb2", 0.6, 0.35, STEEL); k.at(bx + Vector3(0.026, -0.012, 0.013), Vector3(PI / 2, 0, 0)); k.cyl(0.0045, 0.0040, 0.006, 10); k.pop()
	var cols := ["d8c040", "d8c040", "c23a2a", "2f7a3a", "d8c040"]
	for i in 5:
		var a: Vector3 = tops[i]; var b := bx + Vector3(-0.030 + i * 0.013, 0.021, 0.004); k.paint(cols[i], 0.0, 0.5, POLY); var hi := maxf(a.y, b.y) + 0.018 + 0.006 * (i % 3)
		k.tube(ArtKit.spline([a, a + Vector3(0, 0.016, 0.004), Vector3(lerpf(a.x, b.x, 0.45), hi, maxf(a.z, b.z) + 0.010), b + Vector3(0, 0.014, 0.004), b], 5), 0.0019, 6)
	k.paint("d8c040", 0.0, 0.5, POLY)
	for i in 4: var a: Vector3 = Vector3(sx[i], 1.200, tops[i].z + 0.004); var b := Vector3(sx[i + 1], 1.200, tops[i + 1].z + 0.004); k.tube(ArtKit.spline([a, a.lerp(b, 0.25) + Vector3(0, -0.018, 0.006), a.lerp(b, 0.75) + Vector3(0, -0.018, 0.006), b], 4), 0.0017, 6)
	print("vest light: ", bx + Vector3(0.026, 0.010, 0.016))
## how far ahead his coat is at (x, y)
func chest(x: float, y: float) -> float:
	var best := -1.0
	for v in coat():
		if absf(v.x - x) < 0.016 and absf(v.y - y) < 0.016: best = maxf(best, v.z)
	return best
func spine(x: float, y: float) -> float:
	var best := 1.0
	for v in coat():
		if absf(v.x - x) < 0.02 and absf(v.y - y) < 0.02: best = minf(best, v.z)
	return best

## the flamethrower's tanks on his back, their frame and straps
func tanks() -> void:
	k.paint(WEB, 0.0, 0.9, RUBBER); brace(0.092, 1.30, 1.20, 0.044); brace(-0.092, 1.30, 1.20, 0.044); band(1.195, -2.56, 2.56, 0.036)
	var z := 1.0
	for y: float in [1.12, 1.20, 1.28, 1.36, 1.42]: z = minf(z, minf(spine(0.07, y), spine(-0.07, y)))
	var R := 0.0665; var c := z - 0.026 - R
	k.paint("2b2d30", 0.35, 0.5, STEEL)   # (the frame: two uprights, three bars)
	for sx: float in [-1.0, 1.0]: k.tube(ArtKit.spline([Vector3(sx * 0.105, 1.00, z - 0.014), Vector3(sx * 0.105, 1.20, z - 0.014), Vector3(sx * 0.100, 1.42, z - 0.014), Vector3(sx * 0.075, 1.475, z - 0.018)], 4), 0.0075, 8)
	for y: float in [1.03, 1.22, 1.40]: k.tube(PackedVector3Array([Vector3(-0.108, y, z - 0.014), Vector3(0.108, y, z - 0.014)]), 0.0068, 8)
	for sx: float in [-1.0, 1.0]:
		k.at(Vector3(sx * 0.0715, 0.985, c)); k.paint("8a2a1e", 0.15, 0.52, STEEL)
		k.lathe(outline([[0.0, 0.0], [0.026, 0.002], [0.046, 0.010], [0.060, 0.024], [0.0655, 0.042], [R, 0.060], [R, 0.400], [0.0655, 0.418], [0.060, 0.436], [0.046, 0.450], [0.026, 0.458], [0.0, 0.460]]), 28)
		k.paint("3a3c40", 0.45, 0.45, STEEL)
		for y: float in [0.105, 0.340]: k.lathe(outline([[R, y], [R + 0.0025, y + 0.001], [R + 0.0025, y + 0.021], [R, y + 0.022]]), 28)
		k.lathe(outline([[0.017, 0.456], [0.017, 0.470], [0.0125, 0.473], [0.0125, 0.492], [0.0, 0.493]]), 16)
		k.paint("d8b23a", 0.0, 0.6); k.lathe(outline([[R + 0.0006, 0.250], [R + 0.0006, 0.292]]), 28); k.paint("17181a", 0.0, 0.6)   # (a warning band, its slanting bars)
		for i in 9: var a := TAU * i / 9.0; k.at(Vector3(sin(a) * (R + 0.0008), 0.271, cos(a) * (R + 0.0008)), Vector3(0, a, 0)); k.quad(Vector3(-0.012, -0.020, 0), Vector3(-0.002, -0.020, 0), Vector3(0.012, 0.020, 0), Vector3(0.002, 0.020, 0), Vector3.BACK); k.pop()
		k.pop()
	k.paint("6a6d72", 0.5, 0.4, STEEL); k.tube(ArtKit.spline([Vector3(-0.0715, 1.476, c), Vector3(-0.0715, 1.500, c), Vector3(-0.045, 1.515, c), Vector3(0.045, 1.515, c), Vector3(0.0715, 1.500, c), Vector3(0.0715, 1.476, c)], 4), 0.0068, 8)
	k.paint("b03020", 0.2, 0.45); k.at(Vector3(0, 1.518, c)); k.lathe(outline([[0.005, 0.0], [0.005, 0.014], [0.021, 0.015], [0.023, 0.019], [0.021, 0.023], [0.0, 0.024]]), 18); k.pop()
	k.paint("6a6d72", 0.5, 0.4, STEEL); k.tube(ArtKit.spline([Vector3(0.0715, 0.986, c), Vector3(0.060, 0.962, c), Vector3(0.0, 0.952, c), Vector3(-0.060, 0.952, c), Vector3(-0.120, 0.958, c + 0.01), Vector3(-0.150, 0.970, c + 0.03)], 5), 0.0085, 10)
	k.paint("2b2d30", 0.35, 0.5, STEEL); k.at(Vector3(-0.150, 0.970, c + 0.03), Vector3(PI / 2.0 - 0.3, 0, 0)); k.cyl(0.013, 0.013, 0.026, 12); k.pop(); print("the hose begins at ", Vector3(-0.150, 0.970, c + 0.03) + Basis.from_euler(Vector3(PI / 2.0 - 0.3, 0, 0)).y * 0.026, " going ", Basis.from_euler(Vector3(PI / 2.0 - 0.3, 0, 0)).y)

## four grenades hung on his sash
func pouch() -> void:
	var y := 0.985
	for a: float in [-0.42, -0.86, 0.95, 1.35]:
		var r := maxf(girth(y, a), maxf(girth(y - 0.03, a), girth(y + 0.03, a))); var d := Vector3(sin(a), 0, cos(a))
		k.paint(WEB, 0.0, 0.9, RUBBER); var up := PackedVector3Array(); var O := PackedVector3Array()
		for h: float in [0.045, 0.03, 0.0, -0.03, -0.05]: up.push_back(d * (maxf(girth(y + h, a), r - 0.01) + 0.003) + Vector3(0, y + h, 0)); O.push_back(d)
		strap(up, O, 0.030, 0.003)
		k.push(Transform3D(Basis(Vector3.UP, a - PI / 2.0) * Basis(Vector3.BACK, 0.06), d * (r + 0.036) + Vector3(0, y - 0.020, 0))); grenade(); k.pop()

## a full-face motorcycle helmet, glossy black: the shell with its chin bar, the dark visor, its pivots, the vents
func helmet() -> void:
	var out := func(a: float, e: float) -> Vector3:   # (the shell, that way: a round from its front, e up)
		a = wrapf(a, -PI, PI); var d := Vector3(sin(a) * cos(e), sin(e), cos(a) * cos(e)); var r := 1.0 / sqrt(pow(d.x / 0.132, 2.0) + pow(d.y / 0.150, 2.0) + pow(d.z / (0.160 if d.z > 0.0 else 0.168), 2.0))
		r += 0.026 * exp(-pow(a / 0.62, 4.0)) * exp(-pow((e + 0.62) / 0.34, 2.0)) - 0.007 * exp(-pow(a / 0.95, 6.0)) * exp(-pow((e - 0.09) / 0.30, 6.0)); return d * r
	var rows: Array = []; var A := 56; var E := 30; var e0 := -0.98
	for j in E + 1:
		var row := PackedVector3Array()
		for i in A: row.push_back(out.call(TAU * i / A, lerpf(e0, PI / 2.0 - 0.02, float(j) / E)))
		rows.push_back(row)
	k.paint("0d0e10", 0.0, 0.10); k.grid(rows); k.cap(rows[E], Vector3.ZERO)
	var rim := PackedVector3Array()   # (the rubber round its foot, and the dark in it)
	for i in A: rim.push_back((rows[0][i] as Vector3) * Vector3(0.955, 1.0, 0.955))
	k.paint("17181a", 0.0, 0.8, RUBBER); k.sweep(rim, ArtKit.circle(8, 0.0085), Vector2.ONE, Vector3.UP, true, false, true, 0.0, PackedFloat32Array(), true)
	var neck: Array = []
	for q: Vector2 in [Vector2(0.94, 0.0), Vector2(0.80, 0.022), Vector2(0.62, 0.050)]:
		var ring := PackedVector3Array()
		for i in A: var p: Vector3 = rows[0][i]; ring.push_back(Vector3(p.x * q.x, p.y + q.y, p.z * q.x))
		neck.push_back(ring)
	k.paint("0a0a0b", 0.0, 0.95); k.grid(neck, true, true, [], PackedFloat32Array(), false); k.cap(neck[2], Vector3(0, 1, 0))
	var vis: Array = []; var us := [[-1.0, -0.005], [-0.99, 0.0042], [-0.965, 0.0062]]; var vs := us.duplicate()   # (the visor: a sheet proud of the shell, its rim turned in: [how far out, how high])
	for i in 25: us.push_back([lerpf(-0.93, 0.93, i / 24.0), 0.0068])
	for i in 9: vs.push_back([lerpf(-0.90, 0.90, i / 8.0), 0.0068])
	for l: Array in [us, vs]: l.append_array([[0.965, 0.0062], [0.99, 0.0042], [1.0, -0.005]])
	for q: Array in vs:
		var row := PackedVector3Array()
		for w: Array in us: var u: float = w[0]; var p: Vector3 = out.call(u * 1.20, 0.085 + float(q[0]) * (0.285 - 0.085 * u * u) - 0.03 * u * u); row.push_back(p + p.normalized() * minf(q[1], w[1]))
		vis.push_back(row)
	k.paint("16202b", 0.35, 0.06); k.grid(vis, false, true, [], PackedFloat32Array(), false, Vector3.BACK)
	k.paint("2a2c30", 0.35, 0.35, POLY)
	for sx: float in [-1.0, 1.0]:
		var p: Vector3 = out.call(1.33 * sx, 0.10); k.toward(p + p.normalized() * 0.002, -p.normalized()); k.at(Vector3.ZERO, Vector3(-PI / 2.0, 0, 0)); k.pop(); k.push(Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3.ZERO)); k.lathe(outline([[0.0205, -0.004], [0.0200, 0.004], [0.0160, 0.0065], [0.0060, 0.0070], [0.0, 0.0070]]), 20); k.pop(); k.pop()
	# the vents: three slots in the chin bar, two scoops on the brow, each with its mouth, a lip behind
	k.paint("08090a", 0.0, 0.7)
	for q: Array in [[-0.20, -0.50, 0.075, 0.026], [0.20, -0.50, 0.075, 0.026], [0.0, -0.66, 0.13, 0.020]]: patch(out, q[0], q[1], q[2], q[3], 0.0009)
	for sx: float in [-1.0, 1.0]:
		k.paint("0d0e10", 0.0, 0.14); patch(out, 0.42 * sx, 0.84, 0.15, 0.17, 0.0062); k.paint("08090a", 0.0, 0.7); patch(out, 0.42 * sx, 0.715, 0.095, 0.030, 0.0068)
	k.paint("0d0e10", 0.0, 0.14); patch(out, PI, 0.42, 0.52, 0.050, 0.0075); k.paint("08090a", 0.0, 0.7); patch(out, PI, 0.385, 0.42, 0.016, 0.0072)
func patch(out: Callable, a: float, e: float, da: float, de: float, lift: float) -> void:   # (a raised place on the shell, as it is bent: so far to each side and up and down, rounded)
	var rings: Array = []
	for q: Array in [[0.02, 1.0], [0.5, 1.0], [0.86, 0.96], [0.95, 0.7], [1.0, -0.4]]:
		var ring := PackedVector3Array()
		for i in 28:
			var t := TAU * i / 28; var c := cos(t); var sn := sin(t); var p: Vector3 = out.call(a + da * q[0] * signf(c) * pow(absf(c), 0.7), e + de * q[0] * signf(sn) * pow(absf(sn), 0.7)); ring.push_back(p + p.normalized() * (lift * q[1] - (0.003 if q[1] < 0.0 else 0.0)))
		rings.push_back(ring)
	k.grid(rings, true, true, [], PackedFloat32Array(), false, (out.call(a, e) as Vector3).normalized())
