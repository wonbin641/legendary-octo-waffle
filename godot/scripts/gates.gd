class_name Gates
extends RefCounted
## Stage 2-N's three gates through the wall ((다음 버전)): under the firing step in the middle, and past each end of it. Two
## leaves of ribbed steel plate in a steel frame, a beam across them inside. Some of the dead make for a gate instead of a
## heap and beat on it (Endless): it shakes, bends in, and when it has had enough flies open, and they come on into the yard,
## where the guns behind the wall (GunPosts) have it before them. Between two waves it is hung again.

const HP := 2400.0
const LEAF := 1.46; const TALL := 3.02
const NAMES := ["서쪽 관문", "중앙 관문", "동쪽 관문"]
const SHORT := ["서문", "중문", "동문"]
const WIDE := 1.50                # how far round a leaf has swung once it is burst in (flat along the way in)

class Gate:
	var i := 0; var x := 0.0; var hp := HP; var open := false; var box: Phys.Box = null
	var hinge: Array[Node3D] = []; var beam: Node3D; var swing := 0.0; var to := 0.0; var v := 0.0; var jolt := 0.0; var jv := 0.0; var bend := 0.0
	var beam_v := Vector3.ZERO; var beam_t := -1.0; var bang := 0.0; var told := 0; var hurt := 0.0; var shut_t := -1.0   # (told: what has been said of it since it was last whole, Endless._beating; hurt: s left of its having just been struck)

var wall: Rampart; var list: Array[Gate] = []
var burst: Callable = Callable()   # (which: told as it goes)

func build(w: Rampart) -> void:
	wall = w; var P := RampartArt.STEEL
	for i in 3:
		var g := Gate.new(); g.i = i; g.x = Rampart.DOORS[i]; list.push_back(g); var x := g.x; var x0 := x - Rampart.DOOR_W; var x1 := x + Rampart.DOOR_W; var H := Rampart.DOOR_H
		var k := w.kit("wall" + str(int(floorf((x + 200.0) / 20.0))))
		# the wall over it, and the steel frame it hangs in
		k.paint(Color("8a8c86"), 0.0, 0.9, RampartArt.CONC); k.slab(x0 - 0.02, H, 0.0, x1 + 0.02, Rampart.TOP - 0.01, Rampart.THICK, true)
		k.paint(Color("55603f"), 0.45, 0.62, P)
		for s: float in [-1.0, 1.0]: RampartArt.ibeam(k, Vector3(x + s * (Rampart.DOOR_W + 0.02), 0, 0.10), Vector3(x + s * (Rampart.DOOR_W + 0.02), H + 0.12, 0.10), 0.26, 0.20, Vector3.RIGHT)
		RampartArt.ibeam(k, Vector3(x0 - 0.12, H + 0.06, 0.10), Vector3(x1 + 0.12, H + 0.06, 0.10), 0.22, 0.26)
		k.paint(Color("b89a2e"), 0.1, 0.7, P)   # (a yellow and black board over it, its number)
		k.slab(x - 0.95, H + 0.30, -0.035, x + 0.95, H + 0.66, 0.0, true); k.slab(x - 0.55, H + 0.30, Rampart.THICK, x + 0.55, H + 0.66, Rampart.THICK + 0.03, true)
		k.paint(Color("1d1c18"), 0.0, 0.8)
		for j in 6:
			var a := x - 0.90 + j * 0.31; k.quad(Vector3(a, H + 0.31, -0.037), Vector3(a + 0.14, H + 0.31, -0.037), Vector3(a + 0.26, H + 0.65, -0.037), Vector3(a + 0.12, H + 0.65, -0.037), Vector3.FORWARD)
		for j in i + 1: k.slab(x - (i * 0.5 - j) * 0.22 - 0.045, H + 0.36, Rampart.THICK + 0.03, x - (i * 0.5 - j) * 0.22 + 0.045, H + 0.60, Rampart.THICK + 0.034, true)   # (its number, in strokes)
		if i == 1: _tunnel(x)
		for s: float in [-1.0, 1.0]:
			var h := Node3D.new(); h.name = "Leaf%d%s" % [i, "w" if s < 0.0 else "e"]; h.position = Vector3(x + s * (Rampart.DOOR_W - 0.02), 0.03, 0.16); w.G.add_child(h); g.hinge.push_back(h)
			var kl := ArtKit.new(); leaf(kl, -s); var mi := kl.node(RampartArt.own_mat(), h, "Leaf"); MoonShadow.caster(mi)
		var kb := ArtKit.new(); kb.paint(Color("6a4d38"), 0.5, 0.7, P); RampartArt.ibeam(kb, Vector3(-1.36, 0, 0), Vector3(1.36, 0, 0), 0.15, 0.12); kb.paint(Color("7b7f78"), 0.5, 0.6, P)
		for q: float in [-0.7, 0.7]: kb.slab(q - 0.06, -0.10, -0.075, q + 0.06, 0.10, 0.075, true)
		g.beam = kb.node(RampartArt.own_mat(), w.G, "Beam%d" % i); g.beam.position = Vector3(x, 1.28, 0.31); MoonShadow.caster(g.beam)
		g.box = _door(g)
		w.bars(x0, 0, -0.05, x1, H, 0.0)   # (you do not go out there)

func _door(g: Gate) -> Phys.Box: return Phys.add_collider(g.x - Rampart.DOOR_W, 0, 0.06, g.x + Rampart.DOOR_W, Rampart.DOOR_H, 0.28, "metal")

## the way in under the step: lined with planks between steel frames, a lamp in its roof, a coil of wire at its yard end you do not
## cross (they wade through it)
func _tunnel(x: float) -> void:
	var k := wall.kit("tunnel"); var W := Rampart.DOOR_W - 0.02; var H := Rampart.DOOR_H; var z0 := Rampart.THICK; var z1 := Rampart.DECK_Z
	for s: float in [-1.0, 1.0]:
		k.paint(Color("6f604c"), 0.0, 0.9, RampartArt.DECK, 2)
		for j in 11: k.slab(minf(x + s * W, x + s * (W + 0.05)), 0.02 + j * 0.28, z0, maxf(x + s * W, x + s * (W + 0.05)), 0.02 + j * 0.28 + 0.27, z1 - 0.12, true)
	k.paint(Color("5f5342"), 0.0, 0.9, RampartArt.DECK)
	for j in 12: k.slab(x - W - 0.03, H - 0.02, z0 + j * 0.3, x + W + 0.03, H + 0.05, z0 + j * 0.3 + 0.288, true)
	k.paint(Color("4f5a44"), 0.45, 0.62, RampartArt.STEEL)
	for z: float in [0.75, 2.25, 3.82]:
		for s: float in [-1.0, 1.0]: RampartArt.ibeam(k, Vector3(x + s * (W - 0.05), 0, z), Vector3(x + s * (W - 0.05), H - 0.02, z), 0.14, 0.12)
		RampartArt.ibeam(k, Vector3(x - W, H - 0.10, z), Vector3(x + W, H - 0.10, z), 0.16, 0.12)
	# the header at its mouth: timber, bags on it up to the boards
	k.paint(Color("66583f"), 0.0, 0.9, RampartArt.DECK); k.slab(x - W - 0.26, H - 0.02, z1 - 0.22, x + W + 0.26, H + 0.24, z1 + 0.04, true)
	for s: float in [-1.0, 1.0]: k.paint(Color("66583f"), 0.0, 0.9, RampartArt.DECK, 1); k.slab(minf(x + s * (W + 0.02), x + s * (W + 0.24)), 0, z1 - 0.20, maxf(x + s * (W + 0.02), x + s * (W + 0.24)), H, z1 + 0.03)
	wall.bags(k, Vector3(x - W - 0.10, H + 0.24, z1 - 0.10), Vector3(x + W + 0.10, H + 0.24, z1 - 0.10), 7, 0.30)
	k.paint(Color("d9d2b4"), 0.0, 0.2, RampartArt.GLASS); k.slab(x - 0.10, H - 0.16, 1.40, x + 0.10, H - 0.10, 1.62, true)
	wall.bars(x - W - 0.05, 0, z1 - 0.10, x + W + 0.05, H, z1)
	k.paint(Color("8d9395"), 0.7, 0.45, RampartArt.STEEL)   # the coil: two turns of wire, a stake at each end
	for c: float in [0.22, 0.50]:
		var pts := PackedVector3Array()
		for j in 85: var a := j / 84.0 * TAU * 7.0; pts.push_back(Vector3(x - W + 0.08 + j / 84.0 * (W * 2.0 - 0.16), c + 0.20 * sin(a), z1 - 0.30 + 0.20 * cos(a) + (0.12 if c > 0.4 else 0.0)))
		k.tube(pts, 0.0045, 4, false)

## one leaf, its hinge at the origin, out along x (s: which way), its face the field's
static func leaf(k: ArtKit, s: float) -> void:
	var L := LEAF * s; var P := RampartArt.STEEL; k.paint(Color("5d6647"), 0.4, 0.62, P); k.slab(minf(0.03 * s, L), 0.02, -0.035, maxf(0.03 * s, L), TALL, 0.0, true)
	k.paint(Color("505a3d"), 0.45, 0.62, P)
	for i in 7: var x := s * (0.10 + i * 0.205); k.slab(minf(x, x + s * 0.085), 0.10, -0.062, maxf(x, x + s * 0.085), TALL - 0.08, -0.035, true)   # (its ribs, to the field)
	for y: float in [0.02, 1.02, 2.02, TALL - 0.12]: k.slab(minf(0.0, L), y, 0.0, maxf(0.0, L), y + 0.12, 0.075, true)   # (its frame, inside)
	for x: float in [0.0, L - s * 0.09]: k.slab(minf(x, x + s * 0.09), 0.02, 0.0, maxf(x, x + s * 0.09), TALL, 0.075, true)
	for y: float in [0.14, 1.14]: RampartArt.bar(k, Vector3(s * 0.09, y, 0.035), Vector3(L - s * 0.09, y + 0.88, 0.035), 0.045)
	k.paint(Color("3c3f3a"), 0.6, 0.5, P)
	for y: float in [0.42, 1.52, 2.62]: k.at(Vector3(0, y, 0.02)); k.cyl(0.036, 0.036, 0.20, 10); k.pop()
	k.slab(minf(L - s * 0.34, L - s * 0.10), 1.18, 0.075, maxf(L - s * 0.34, L - s * 0.10), 1.38, 0.13, true)   # (what the beam lies in)
	k.paint(Color("a63a22"), 0.1, 0.7, P); k.slab(minf(s * 0.45, s * 1.05), 1.72, -0.066, maxf(s * 0.45, s * 1.05), 1.98, -0.062, true)   # (a red plate)

# ---------------- in the fight ----------------
## beaten on, by so much: at (where on it)
func hit(i: int, dmg: float, at: Vector3) -> void:
	var g := list[i]
	if g.open: return
	g.hp -= dmg; g.jv += 3.2 + dmg * 0.02; g.hurt = 1.4
	if g.bang <= 0.0:
		g.bang = randf_range(0.16, 0.42); Snd.play("gate_bang", 1.0, Vector3(g.x, 1.4, 0.1), true)
		if wall.fx != null: wall.fx.puff(Vector3(at.x, randf_range(0.2, 2.6), 0.34), 1, 0.6, 0.35)
	if g.hp <= 0.0: fling(i)
## it flies open
func fling(i: int) -> void:
	var g := list[i]
	if g.open: return
	g.open = true; g.hp = 0.0; g.to = WIDE; g.v = 9.0; g.shut_t = -1.0
	if g.box != null: Phys.remove_collider(g.box); g.box = null
	g.beam_v = Vector3(randf_range(-0.8, 0.8), 2.4, 4.2); g.beam_t = 0.0; Snd.play("gate_burst", 1.6, Vector3(g.x, 1.4, 0.3), true)
	if burst.is_valid(): burst.call(i)
## hung again, whole
func mend() -> void:
	for g in list:
		if g.open: g.shut_t = 0.0
		g.hp = HP; g.told = 0; g.hurt = 0.0
func update(dt: float) -> void:
	for g in list:
		g.bang -= dt; g.hurt -= dt; g.jv += (-260.0 * g.jolt - 14.0 * g.jv) * dt; g.jolt += g.jv * dt * 0.02; g.bend = move_toward(g.bend, 0.0 if g.open else 0.16 * (1.0 - g.hp / HP), dt * 0.4)
		if g.shut_t >= 0.0:
			g.shut_t += dt; g.swing = WIDE * (1.0 - smoothstep(0.0, 1.5, g.shut_t))
			if g.shut_t >= 1.5:
				g.shut_t = -1.0; g.open = false; g.to = 0.0; g.v = 0.0; g.swing = 0.0; g.beam_t = -1.0; Snd.play("gate_shut", 1.0, Vector3(g.x, 1.4, 0.3), true)
				if g.box == null: g.box = _door(g)
		elif g.open and g.swing != g.to:
			g.swing += g.v * dt; g.v *= exp(-dt * 1.2)
			if g.swing > g.to: g.swing = g.to - (g.swing - g.to) * 0.4; g.v = -g.v * 0.22; g.v = g.v if absf(g.v) > 0.5 else 0.0
			if absf(g.v) < 0.5: g.swing = lerpf(g.swing, g.to, 1.0 - exp(-dt * 6.0))
		for j in 2: g.hinge[j].rotation.y = (g.swing + g.bend + g.jolt * 0.5) * (-1.0 if j == 0 else 1.0)
		if g.beam_t >= 0.0:   # (the beam, broken loose)
			g.beam_t += dt; var t := g.beam_t; var y := maxf(0.08, 1.28 + g.beam_v.y * t - 4.9 * t * t); var k := minf(t, 0.75)
			g.beam.position = Vector3(g.x + g.beam_v.x * k, y, 0.31 + g.beam_v.z * k); g.beam.rotation = Vector3(-k * 5.0, g.beam_v.x * k * 0.9, k * 0.3 * (1.0 if y > 0.1 else 0.0))
		else: g.beam.position = Vector3(g.x, 1.28, 0.31 + g.bend * 0.7 + g.jolt * 0.4); g.beam.rotation = Vector3.ZERO
func open_n() -> int:
	var n := 0
	for g in list: n += int(g.open)
	return n
