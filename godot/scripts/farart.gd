class_name FarArt
extends RefCounted
## 천리안 조준경 to look at ((다음 버전), FarScope): the elves' work, as their things of stage 6 are. A silver tube that swells in
## its middle, bound there in green enamel, and opens like a flower round its front glass; two vines wind along it with their
## leaves; emeralds, lit from within, on its top and its side, and its glass at both ends the same green; crossing stems hold it
## on the gun. Made for the gun it is set on, where that gun's own optic would be (GunModels._far: on the machine gun's rail as
## in the place of the launcher's sight; on_laser: the laser rifle, whose scope is one piece with it, has that scope dressed
## as this one), in ArtKit's make and M4Art's materials. No customisation paint takes on it

const SILVER := Color("d3dddf"); const BRIGHT := Color("f2fafa"); const ENAMEL := Color("0b4635"); const LEATHER := Color("16302a"); const STONE := Color("12936a")
## its outline: [how far along it from the eye's end, how round, of the tube]
const LINE := [[0.0, 1.3], [0.06, 1.34], [0.16, 1.15], [0.26, 1.0], [0.38, 1.02], [0.5, 1.15], [0.62, 1.02], [0.72, 1.0], [0.84, 1.2], [0.94, 1.46], [1.0, 1.6]]
static func round_at(t: float) -> float:
	var i := 0
	while i < LINE.size() - 2 and t > float(LINE[i + 1][0]): i += 1
	var a: Array = LINE[i]; var b: Array = LINE[i + 1]; var p: Array = LINE[maxi(i - 1, 0)]; var q: Array = LINE[mini(i + 2, LINE.size() - 1)]; var d := float(b[0]) - float(a[0])
	return cubic_interpolate_in_time(float(a[1]), float(b[1]), float(p[1]), float(q[1]), clampf((t - float(a[0])) / d, 0.0, 1.0), d, float(p[0]) - float(a[0]), float(q[0]) - float(a[0]))

## the tube with all that is on it but the stones: its axis at height y, from z0 (your eye's end) forward to z1, r its round
static func tube(k: ArtKit, y: float, z0: float, z1: float, r: float, seats := true) -> void:
	var L := z0 - z1; var u := r / 0.0145   # (its small parts as big as its round asks)
	var band := func(t: float, w: float, h: float) -> void:   # a ring round it at t, w long, standing h out of it
		var R := round_at(t) * r + h; M4Art.bore(k, z0 - t * L + w * 0.5, [[R - h - 0.0004, 0.0], [R - 0.0005 * u, 0.0002], [R, 0.0007 * u], [R, w - 0.0007 * u], [R - 0.0005 * u, w - 0.0002], [R - h - 0.0004, w]], 32, y, 0.0, 0.0, TAU, false)
	k.paint(SILVER, 0.88, 0.24, M4Art.PLAIN)
	var line: Array = []
	for i in 45: var t := i / 44.0; line.push_back([round_at(t) * r, t * L])
	M4Art.bore(k, z0, line, 32, y, 0.0, 0.0, TAU, false)
	var lip := round_at(1.0) * r; M4Art.bore(k, z1 + 0.0016 * u, [[lip - 0.0002, 0.0], [lip + 0.0007 * u, 0.0007 * u], [lip + 0.0004 * u, 0.0018 * u], [lip - 0.0012 * u, 0.0018 * u]], 32, y, 0.0, 0.0, TAU, false)   # the front's rolled lip
	k.paint(ENAMEL, 0.35, 0.16, M4Art.PLAIN)   # the enamel round its middle, dark green down the flower's throat
	var mid: Array = []
	for i in 13: var t := lerpf(0.425, 0.575, i / 12.0); mid.push_back([round_at(t) * r + 0.0005 * u, (t - 0.425) * L])
	M4Art.bore(k, z0 - 0.425 * L, mid, 32, y, 0.0, 0.0, TAU, false)
	M4Art.bore(k, z0, [[lip - 0.0012 * u, L], [round_at(0.93) * r - 0.0014 * u, 0.93 * L]], 32, y, 0.0, 0.0, TAU, false)
	k.paint(LEATHER, 0.0, 0.7, M4Art.RUBBER); band.call(0.012, 0.0056 * u, 0.0016 * u)   # a leather cup for the eye
	k.paint(BRIGHT, 0.92, 0.16, M4Art.PLAIN)
	for q: Array in [[0.075, 0.0026, 0.0012], [0.13, 0.0044, 0.0018], [0.175, 0.0018, 0.001], [0.415, 0.0022, 0.0011], [0.585, 0.0022, 0.0011], [0.79, 0.002, 0.0009]]: band.call(q[0], q[1] * u, q[2] * u)
	k.paint(LEATHER, 0.2, 0.5, M4Art.PLAIN)   # the ring that is turned to bring things near: its grooves
	for i in 28: var a := TAU * i / 28.0; var R := round_at(0.13) * r + 0.0018 * u; k.rbox(Vector3(0.0007, 0.0007, 0.003) * u, Vector3(cos(a) * R, y + sin(a) * R, z0 - 0.13 * L), 0.0002, 1)
	# the vines, two winding round each other either side of the middle, a leaf at every third of a turn
	k.paint(BRIGHT, 0.9, 0.2, M4Art.PLAIN)
	for span: Array in [[0.2, 0.4, 0.85], [0.6, 0.8, 0.85]]:
		for s: float in [1.0, -1.0]:
			var path := PackedVector3Array(); var rr := PackedFloat32Array()
			for i in 31:
				var f := i / 30.0; var t := lerpf(span[0], span[1], f); var a: float = PI * 0.5 + s * TAU * float(span[2]) * (f - 0.5); var R := round_at(t) * r + 0.0004 * u
				path.push_back(Vector3(cos(a) * R, y + sin(a) * R, z0 - t * L)); rr.push_back(0.00075 * u)
			k.tube(path, rr, 6)
			for j in 5:
				var f := (j + 0.5) / 5.0; var t := lerpf(span[0], span[1], f); var a: float = PI * 0.5 + s * TAU * float(span[2]) * (f - 0.5); var R := round_at(t) * r + 0.0007 * u
				_leaf(k, Vector3(cos(a) * R, y + sin(a) * R, z0 - t * L), Vector3(cos(a), sin(a), 0), Vector3(-sin(a) * s * (0.8 if j % 2 == 0 else -0.8), cos(a) * s * (0.8 if j % 2 == 0 else -0.8), -1.0), 0.0078 * u, 0.0021 * u)
	# the flower: seven petals from the tube's front, past the glass, their tips turned out (no longer on a long scope)
	k.paint(SILVER.lerp(BRIGHT, 0.5), 0.88, 0.2, M4Art.PLAIN); var pl := minf(L, r * 9.2)
	for i in 7:
		var a := PI * 0.5 + TAU * i / 7.0; var out := Vector3(cos(a), sin(a), 0); var path := PackedVector3Array(); var sc := PackedVector2Array()
		for q: Array in [[0.76, 0.0004, 0.1], [0.82, 0.0009, 0.34], [0.88, 0.0012, 0.54], [0.94, 0.0014, 0.62], [0.99, 0.0018, 0.55], [1.04, 0.003, 0.36], [1.085, 0.0054, 0.12], [1.1, 0.0066, 0.02]]:
			var t := 1.0 - (1.0 - float(q[0])) * pl / L
			path.push_back(Vector3(0, y, z0 - t * L) + out * (round_at(minf(t, 1.0)) * r + float(q[1]) * u)); sc.push_back(Vector2(float(q[2]) * r, 0.0007 * u))
		k.sweep(path, ArtKit.circle(8), sc, out)
	if not seats: return
	# the seats of its stones: a cup with claws on top, a knob either side
	k.paint(BRIGHT, 0.9, 0.18, M4Art.PLAIN); var top := y + round_at(0.5) * r
	k.at(Vector3(0, top - 0.001 * u, z0 - 0.5 * L)); k.lathe(_by(u, [[0.0082, 0.0], [0.0074, 0.0016], [0.005, 0.003], [0.0052, 0.0044], [0.0066, 0.0056], [0.0064, 0.0062], [0.0, 0.0056]]), 24); k.pop()
	for i in 6: var a := TAU * i / 6.0; var d := Vector3(cos(a), 0, sin(a)); k.tube(PackedVector3Array([Vector3(0, top + 0.0036 * u, z0 - 0.5 * L) + d * 0.0062 * u, Vector3(0, top + 0.0064 * u, z0 - 0.5 * L) + d * 0.0067 * u, Vector3(0, top + 0.0082 * u, z0 - 0.5 * L) + d * 0.0052 * u]), 0.0007 * u, 5)
	for sx: float in [1.0, -1.0]:
		k.at(Vector3(sx * (round_at(0.5) * r - 0.0006), y, z0 - 0.5 * L), Vector3(0, 0, -PI / 2.0 * sx)); k.lathe(_by(u, [[0.0066, 0.0], [0.0062, 0.0022], [0.005, 0.003], [0.0052, 0.0042], [0.0, 0.0042]]), 20); k.pop()
static func _by(u: float, pts: Array) -> PackedVector2Array: return PackedVector2Array(pts.map(func(q): return Vector2(q[0], q[1]) * u))

## a leaf lying on the tube at p (n: straight out of it), its tip toward `way`
static func _leaf(k: ArtKit, p: Vector3, n: Vector3, way: Vector3, l: float, w: float) -> void:
	var o := PackedVector2Array()
	for i in 6: var f := i / 5.0; o.push_back(Vector2(w * sin(PI * pow(f, 0.75)), l * f))
	for i in range(4, 0, -1): var f := i / 5.0; o.push_back(Vector2(-w * sin(PI * pow(f, 0.75)), l * f))
	k.toward(p, -n, way); k.extrude(o, l * 0.12, l * 0.04, 1); k.pop()

## what holds it on the gun: a clamp on the rail (its top at height rail), from it on either side two stems crossing like a
## vine's up to two rings round the tube; z the middle, half how far before and behind it the stems stand
static func stems(k: ArtKit, y: float, rail: float, z: float, r: float, half := 0.021, clamp := true) -> void:
	var u := r / 0.0145; var w := 0.0128; var under := y - r * 0.92
	k.paint(SILVER, 0.88, 0.24, M4Art.PLAIN)
	if clamp:
		k.rbox(Vector3(0.027, 0.0052, half * 2.0 + 0.012), Vector3(0, rail + 0.0018, z), 0.0014, 2)
		for sx: float in [-1.0, 1.0]: k.rbox(Vector3(0.0034, 0.0084, half * 2.0 + 0.008), Vector3(sx * 0.0136, rail - 0.0014, z), 0.001, 1)   # its jaws round the rail
	for zr: float in [-0.5, 0.5]: M4Art.bore(k, z + zr * half * 1.15 + 0.0027, [[r * 0.99, 0.0], [r * 1.12, 0.0005], [r * 1.17, 0.0014], [r * 1.17, 0.004], [r * 1.12, 0.0049], [r * 0.99, 0.0054]], 32, y, 0.0, 0.0, TAU, false)   # the rings
	if under > rail + 0.004: k.rbox(Vector3(0.0062, under - rail, half * 1.5), Vector3(0, (under + rail) * 0.5 + 0.001, z), 0.0016, 2)   # a web behind the stems
	k.paint(BRIGHT, 0.9, 0.18, M4Art.PLAIN)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var a := Vector3(sx * w * 0.86, rail + 0.003, z + sz * half); var b := Vector3(sx * r * 0.8, y - r * 0.66, z - sz * half * 0.52); var path := PackedVector3Array(); var rr := PackedFloat32Array()
			for i in 13: var f := i / 12.0; path.push_back(a.bezier_interpolate(a + Vector3(sx * 0.0016, (b.y - a.y) * 0.65, -sz * half * 0.05), b + Vector3(sx * 0.0022, -(b.y - a.y) * 0.45, sz * half * 0.25), b, f)); rr.push_back(lerpf(0.0021, 0.0013, f) * minf(u, 1.2))
			k.tube(path, rr, 8)
	k.paint(ENAMEL, 0.35, 0.16, M4Art.PLAIN)
	if clamp:
		for sx: float in [-1.0, 1.0]: k.rbox(Vector3(0.0006, 0.0022, half * 1.7), Vector3(sx * 0.0136, rail + 0.0018, z), 0.0002, 1)   # a line of enamel along it

## the emeralds: the one on its top cut to points, a round one either side
static func stones(k: ArtKit, y: float, z0: float, z1: float, r: float) -> void:
	var u := r / 0.0145; var zm := z0 - 0.5 * (z0 - z1); var R := round_at(0.5) * r; k.paint(STONE, 0.1, 0.06, M4Art.PLAIN)
	k.at(Vector3(0, y + R + 0.0056 * u, zm)); k.gem(0.0056 * u, 0.0052 * u, 0.003 * u, 8, PI / 8.0); k.pop()
	for sx: float in [1.0, -1.0]: k.dome(Vector3(sx * (R - 0.0006 + 0.004 * u), y, zm), Vector3(sx, 0, 0), 0.0041 * u, 0.0026 * u, 14)

# ---------------- its materials ----------------
static var _stone: StandardMaterial3D; static var _glass: StandardMaterial3D
static func stone_mat() -> StandardMaterial3D:
	if _stone == null:
		_stone = Gfx.std(World.lin("17a578"), 0.08, 0.1); _stone.emission_enabled = true; _stone.emission = World.lin("0f8a60"); _stone.emission_energy_multiplier = 0.85; MoonShadow.hand(_stone)
	return _stone
## its glass, at either end: deep green to its edge, a light far down in it, the sky's gleam across its top
static func glass_mat() -> StandardMaterial3D:
	if _glass == null:
		var n := 96; var im := Image.create(n, n, true, Image.FORMAT_RGBA8)
		for j in n:
			for i in n:
				var p := Vector2(i + 0.5, j + 0.5) / n * 2.0 - Vector2.ONE; var l := p.length()
				var c := Color("7dffd2").lerp(Color("1fae7e"), smoothstep(0.0, 0.34, (p - Vector2(0.06, 0.1)).length())).lerp(Color("063a2a"), smoothstep(0.24, 0.96, l))
				var gl := (1.0 - smoothstep(0.03, 0.16, absf((p - Vector2(0.0, 1.05)).length() - 1.52))) * smoothstep(0.15, -0.5, p.y) * (1.0 - smoothstep(0.7, 0.9, l))
				c = c.lerp(Color("d8fff2"), gl * 0.55); c.a = 1.0 if l < 0.985 else 0.0; im.set_pixel(i, j, c)
		im.generate_mipmaps()
		_glass = Gfx.unlit(Color.WHITE, false); _glass.albedo_texture = ImageTexture.create_from_image(im); _glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR; _glass.alpha_scissor_threshold = 0.5; MoonShadow.hand(_glass)
	return _glass

# ---------------- put together ----------------
## the whole of it under a node of its own (key: the name its meshes are kept by, for each gun and height one); feet: the
## places of its stems, [z, half their span]
static func build(key: String, y: float, z0: float, z1: float, r: float, rail: float, feet: Array, clamp := true) -> Node3D:
	var g := Node3D.new(); g.name = "farscope"
	_mi(g, M4Art.built(key + "_t", func(k: ArtKit) -> void:
		tube(k, y, z0, z1, r)
		for q: Array in feet: stems(k, y, rail, q[0], r, q[1], clamp)), M4Art.parts_mat())
	_mi(g, M4Art.built(key + "_s", func(k: ArtKit) -> void: stones(k, y, z0, z1, r)), stone_mat())
	_ends(g, y, z0 - 0.0012, z1 + (z0 - z1) * 0.05, round_at(0.0) * r * 0.9, round_at(0.95) * r * 0.97); return g
## the laser rifle, whose scope is one piece with it: its own scope sheathed in the elves' tube, its turrets and its two
## rings standing out of it as they did, an emerald set on the turret's top (on: this is the gun it was set on)
static func on_laser(g: Node3D, on: bool) -> void:
	var f := g.get_node_or_null("farscope") as Node3D
	if f == null and on:
		f = Node3D.new(); f.name = "farscope"; f.set_meta("no_clear", true); var y := LaserArt.SC_Y; var z0 := LaserArt.zp(1732.0); var z1 := LaserArt.zp(1086.0); var r := 0.0178
		_mi(f, M4Art.built("lr_far_t", func(k: ArtKit) -> void: tube(k, y, z0, z1, r, false)), M4Art.parts_mat())
		_mi(f, M4Art.built("lr_far_s", func(k: ArtKit) -> void:
			k.paint(STONE, 0.1, 0.06, M4Art.PLAIN); k.at(Vector3(0, LaserArt.yp(467.0) + 0.0016, LaserArt.zp(1379.0))); k.gem(0.0088, 0.0066, 0.002, 8, PI / 8.0); k.pop()), stone_mat())
		_ends(f, y, z0 - 0.001, z1 + 0.0026, round_at(0.0) * r * 0.9, round_at(1.0) * r * 0.95); g.add_child(f)   # (its front glass before that scope's own)
	if f != null: f.visible = on
## ...your hands on it or off it (off: the customise screen, where it turns by itself, at rest)
static func laser_hands(g: Node3D, on: bool) -> void:
	for nm: String in ["rhand", "rindex", "lhand"]: (g.get_node(nm) as Node3D).visible = on
	if not on: LaserArt.pose(g, -1.0, 1.0, 1.0, 9.0)
static func _mi(g: Node3D, mesh: Mesh, m: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); mi.mesh = mesh; mi.material_override = m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; g.add_child(mi); return mi
static func _ends(g: Node3D, y: float, zb: float, zf: float, rb: float, rf: float) -> void:
	for e: Array in [[zb, rb, 0.0], [zf, rf, PI]]:
		var q := QuadMesh.new(); q.size = Vector2.ONE * float(e[1]) * 2.0; var mi := _mi(g, q, glass_mat()); mi.position = Vector3(0, y, e[0]); mi.rotation.y = e[2]
