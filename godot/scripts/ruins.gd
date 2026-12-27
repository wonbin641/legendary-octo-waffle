class_name Ruins
extends RefCounted
## Stage 2-2, the ruined city (1.102.0, the owner's: "이 거대 좀비 보스가 스테이지2-2의 보스이고 굉장히 세", with seven pictures of him, one
## of them over this city, and a video of him eating the dead in its street): an avenue under a storm and a street across it, the
## blocks about them trodden flat, the shells of towers round these, an elevated highway along the west that he has broken
## through, a ring of road outside them all, tanks that did not stop him, burnt cars, fires; and round it all the wall the army
## shut the city in with, eleven metres of it, its four gates barred. x east, z south; you come from the south, he from the north.
## What stands within his reach he can break: the walls you hide behind (covers), the cars he treads flat (wrecks).
## All of it that you see you can go to (1.107.0, the owner's: "보이는 맵은 넓은데 갈 수 있는곳은 보이는곳보다 작다. 보이는곳 다 갈 수 있게
## 만들어. 맵의 경계를 분명히 해야해"): nothing in it is stopped by air; what stops you is a wall you see. Till then it was two thirds
## as far across, shut in by walls that were not to be seen, with the streets running on behind them into the haze.

const HALF := 92.0                                  # to the foot of the wall round it, each way
const DECK := 7.2                                   # the highway's road...
const DX0 := -54.5; const DX1 := -47.0; const HW := 3.75   # ...how far across it goes, its parapets within (HW: half of it)
## ...and along: two pieces of it stand, with the street between them, where he came through; each has a span leaning down from
## its far end, the way up onto it: [its own ends, where that span comes down to the street]
const PARTS := [[-56.0, -21.0, -77.0], [5.0, 22.0, 43.0]]
const RAMP0 := 22.0; const RAMP1 := 43.0
const GAPS := [[-46.0, -42.6, -1.0], [-34.4, -31.0, 1.0], [9.0, 12.4, -1.0], [14.6, 18.0, 1.0]]   # (where its parapets are gone: from z to z, on which side: a jump down)
const ROAM := Rect2(-87.5, -87.5, 175.0, 175.0)     # where he walks: everywhere you do, or near enough to reach you there
const PIERS := [-54.0, -39.0, -24.5, 8.5, 20.0]
## where the dead come in from, wherever you do not see it: [x, z]
const GATES := [[0.0, -66.0], [60.0, -8.0], [-58.5, -8.0], [60.0, 33.0], [-41.0, 46.0], [62.0, -33.0], [-41.0, -46.5], [-59.0, 14.0], [41.0, 64.0], [41.0, -73.6], [0.0, -86.0], [0.0, 85.0],
	[85.0, -8.0], [-85.0, -8.0], [-79.0, -80.0], [78.6, -83.6], [80.0, 79.0], [-79.0, 79.0], [-86.0, 34.0], [86.0, 36.0], [-28.0, 66.0], [-60.0, -66.0]]
const START := Vector3(0.0, 0.0, 46.0)
const RING := 70.0; const RING_W := 6.5              # the ring road: its middle this far out, half as wide
const STREETS := [[-11.0, -HALF, 11.0, HALF], [-HALF, -17.0, HALF, 1.0], [-RING - RING_W, -RING - RING_W, -RING + RING_W, RING + RING_W], [RING - RING_W, -RING - RING_W, RING + RING_W, RING + RING_W],
	[-RING - RING_W, -RING - RING_W, RING + RING_W, -RING + RING_W], [-RING - RING_W, RING - RING_W, RING + RING_W, RING + RING_W]]   # (the avenue, the street across it, the ring, as RuinsArt.ground paints them: for the map)

## something that can be broken: its node, its boxes, where it is and how far across; hp counts his blows and yours
class Thing:
	var node: MeshInstance3D; var boxes: Array = []; var at := Vector3.ZERO; var r := 2.0; var h := 1.4; var yaw := 0.0
	var kind := ""; var gone := false; var fire := -1; var flat: ArrayMesh = null

var world: World; var G: Node3D
var player: Player = null; var game = null; var enemies: Enemies = null; var fx: Fx = null
var kits := {}
var R := RandomNumberGenerator.new()
var covers: Array[Thing] = []; var wrecks: Array[Thing] = []
var fires: Array = []                # [x, y, z, power]
var plan: Array = []                 # (the map's: [x0, z0, x1, z1, what])
var posts: Array = []                # what he goes round besides, too small for the map: [x, z, r]
var ground_mat: ShaderMaterial
var bolt: MeshInstance3D; var _bolt_t := 0.0
var _fl := PackedVector4Array()
var _t := 0.0; var _storm := 6.0; var _flash := 0.0; var _fdir := Vector3(-0.4, 0.4, -0.8); var _thunder := -1.0; var _close := false; var _rain: MeshInstance3D; var _moon0 := 0.0
var giant := Vector4.ZERO            # (x, z, how wide, how tall: his dark in the wet road)
var body: ColossusArt.Body = null    # him, for the fires to light

func kit(n: String) -> ArtKit:
	if not kits.has(n): kits[n] = ArtKit.new()
	return kits[n]
func rf(a: float, b: float) -> float: return R.randf_range(a, b)
func box(x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, kind := "concrete") -> Phys.Box: return Phys.add_collider(minf(x0, x1), y0, minf(z0, z1), maxf(x0, x1), y1, maxf(z0, z1), kind)
## a long thing turned by yaw in the way: squares along it, each as wide as it is (`l` along its own z, `w` across)
func turned(x: float, z: float, l: float, w: float, h: float, yaw: float, kind := "metal", y := 0.0) -> Array:
	var out: Array = []; var d := Vector2(sin(yaw), cos(yaw)); var s := absf(d.x); var c := absf(d.y)
	if s < 0.06 or c < 0.06:
		var hx := (l if s > 0.5 else w) * 0.5; var hz := (w if s > 0.5 else l) * 0.5; return [box(x - hx, y, z - hz, x + hx, y + h, z + hz, kind)]
	var n := maxi(1, int(ceilf(l / w * 1.25))); var q := w * (s + c) * 0.5 * 0.86
	for i in n: var t := ((i + 0.5) / n - 0.5) * (l - w * 0.25); out.push_back(box(x + d.x * t - q, y, z + d.y * t - q, x + d.x * t + q, y + h, z + d.y * t + q, kind))
	return out

func build(w: World, group: Node3D, S: Dictionary) -> void:
	world = w; G = group; R.seed = int(S.seed); Phys.set_world_size(HALF); Phys.set_nav(190, 1.0); Snd.hum_ready()
	RuinsArt.weather(S); ground_mat = RuinsArt.ground()
	var gm := PlaneMesh.new(); gm.size = Vector2(620, 620); gm.subdivide_width = 7; gm.subdivide_depth = 7
	var ground := MeshInstance3D.new(); ground.mesh = gm; ground.material_override = ground_mat; ground.name = "Street"; G.add_child(ground)
	_highway(); _shells(); _blocks(); _street(); _roadblock(); _poles(); _ends(); _outskirts(); _wall(); _litter(); _far(); _burn(S)
	for n: String in kits:
		if (kits[n] as ArtKit).is_empty(): continue
		var mi: MeshInstance3D = (kits[n] as ArtKit).node(RuinsArt.mat(), G, "Ruins_" + n)
		if n in ["line", "poles", "lamps"]: mi.mesh = RuinsArt.afar(mi.mesh)   # (fine things, and mostly far from you)
		if not n.begins_with("far"): MoonShadow.caster(mi)
	kits.clear(); _crates()
	Phys.index_colliders(); Phys.nav_mask = walkable; Phys.build_nav(); _paths(); _breakage()
	w.start = {"x": START.x, "z": START.z, "yaw": 0.0}; w.spawns.clear(); _moon0 = float(S.moon[1])

## where the dead may walk (what stands in the way apart): not off the edge of the map; and while you are up on a piece of the
## highway, in under it from nowhere but the foot of its fallen span, so that they come up after you rather than stand under it
var up_there := -1                   # (which piece of the highway you are up on: PARTS)
func walkable(x: float, z: float) -> bool:
	if absf(x) > HALF - 1.0 or absf(z) > HALF - 1.0: return false
	if up_there >= 0:
		var q: Array = PARTS[up_there]; var z0: float = minf(q[0], q[2] + 1.0); var z1: float = maxf(q[1], q[2] - 1.0)
		if z > z0 - 0.6 and z < z1 + 0.6 and x > DX0 - 0.6 and x < DX1 + 0.6 and (x < DX0 + 0.6 or x > DX1 - 0.6 or absf(z - (float(q[1]) if up_there == 0 else float(q[0]))) < 0.6): return false
	return true
static func on_deck(p: Vector3) -> bool: return p.y > 5.0 and p.x < DX1 + 0.5 and p.x > DX0 - 0.5
static func _piece(p: Vector3) -> int: return (0 if p.z < -10.0 else 1) if on_deck(p) else -1

# ---------------- the highway ----------------
const PROFILE := [[-HW, 0.9], [-HW + 0.34, 0.9], [-HW + 0.45, 0.0], [HW - 0.45, 0.0], [HW - 0.34, 0.9], [HW, 0.9], [HW, -0.42], [HW - 1.0, -0.62], [HW - 1.35, -1.25], [-HW + 1.35, -1.25], [-HW + 1.0, -0.62], [-HW, -0.42]]
## (bare: the side its parapet is gone on, -1 west, 1 east)
func _span(k: ArtKit, a: Vector3, b: Vector3, ragged := 0, bare := 0.0) -> void:
	var d := b - a; k.paint(Color("77797a"), 0.0, 0.9, RuinsArt.CONC); k.toward((a + b) * 0.5, -d.normalized())
	var L := d.length() * 0.5; var rows: Array = []
	for z: float in [-L, -L * 0.5, 0.0, L * 0.5, L]:
		var row := PackedVector3Array()
		for q: Array in PROFILE: row.push_back(Vector3(q[0], 0.03 + R.randf() * 0.09 if bare != 0.0 and float(q[0]) * bare * (b.z - a.z) > 0.0 and float(q[1]) > 0.5 else float(q[1]), z + (rf(-0.5, 0.5) if (z == -L and ragged & 1) or (z == L and ragged & 2) else 0.0)))
		rows.push_back(row)
	k.grid(rows, true, false)
	for e: Array in [[rows[0], 1.0], [rows[4], -1.0]]:
		var f := PackedVector2Array()
		for q: Array in PROFILE: f.push_back(Vector2(q[0], q[1]))
		k.cap(e[0], Vector3(0, 0, float(e[1]) * 0.0), f)
	k.paint(Color("33363a"), 0.0, 0.5, RuinsArt.ROAD); k.quad(Vector3(-HW + 0.45, 0.012, -L), Vector3(HW - 0.45, 0.012, -L), Vector3(HW - 0.45, 0.012, L), Vector3(-HW + 0.45, 0.012, L), Vector3.UP)
	k.paint(Color("8c8a78"), 0.0, 0.7)
	for i in int(L * 2.0 / 6.0): var z := -L + 1.5 + i * 6.0; k.quad(Vector3(-0.07, 0.02, z), Vector3(0.07, 0.02, z), Vector3(0.07, 0.02, z + 2.4), Vector3(-0.07, 0.02, z + 2.4), Vector3.UP)
	for x: float in [-HW + 0.8, HW - 0.8]: k.quad(Vector3(x - 0.06, 0.02, -L), Vector3(x + 0.06, 0.02, -L), Vector3(x + 0.06, 0.02, L), Vector3(x - 0.06, 0.02, L), Vector3.UP)
	k.paint(Color("6d7376"), 0.6, 0.45, RuinsArt.STEEL)
	for x: float in [-HW + 0.17, HW - 0.17]:
		if bare != 0.0 and x * bare * (b.z - a.z) > 0.0: continue
		for h: float in [1.02, 1.2]: k.tube(PackedVector3Array([Vector3(x, h, -L + 0.1), Vector3(x, h, L - 0.1)]), 0.035, 5, false)
		for i in int(L) + 1: var z := -L + 0.15 + i * (2.0 * L - 0.3) / int(L); RuinsArt.bar(k, Vector3(x, 0.88, z), Vector3(x, 1.22, z), 0.05)
	for bits: Array in [[1, -L, -1.0], [2, L, 1.0]]:
		if not (ragged & int(bits[0])): continue
		k.paint(Color("4a3427"), 0.4, 0.8, RuinsArt.STEEL)
		for i in 20: var p := Vector3(rf(-HW + 0.3, HW - 0.3), rf(-1.1, 0.0), float(bits[1]) - float(bits[2]) * 0.6); var o := Vector3(rf(-0.2, 0.2), rf(-0.5, 0.1), float(bits[2]) * rf(0.9, 2.1)); k.tube(PackedVector3Array([p, p + o * 0.6, p + o + Vector3(0, -0.25, 0)]), 0.018, 4, false)
	k.pop()

func _highway() -> void:
	var cx := (DX0 + DX1) * 0.5; var y := DECK
	for q: Array in [[-56.0, -46.0, "w0", 0, 0.0], [-46.0, -42.6, "w0", 0, -1.0], [-42.6, -34.4, "w0", 0, 0.0], [-34.4, -31.0, "w1", 0, 1.0], [-31.0, -21.0, "w1", 2, 0.0], [5.0, 9.0, "w2", 1, 0.0], [9.0, 12.4, "w2", 0, -1.0], [12.4, 14.6, "w2", 0, 0.0], [14.6, 18.0, "w2", 0, 1.0], [18.0, 22.0, "w2", 0, 0.0]]:
		_span(kit(q[2]), Vector3(cx, y, q[0]), Vector3(cx, y, q[1]), q[3], q[4])
	for q: Array in PARTS:   # the fallen spans: down from the end of each piece to the street
		var up_: float = q[0] if float(q[2]) < float(q[0]) else q[1]; var s := signf(float(q[2]) - up_); _span(kit("w3" if s > 0.0 else "w4"), Vector3(cx, y - 0.12, up_ + s * 0.7), Vector3(cx, -0.02, q[2]), 3)
	for z: float in PIERS:   # the piers, a hammer's head on each
		var k := kit("w0" if z < -38.0 else ("w1" if z < 0.0 else "w2")); k.paint(Color("74767a").darkened(0.05), 0.0, 0.9, RuinsArt.CONC)
		k.at(Vector3(cx, 0, z)); k.extrude(PackedVector2Array([Vector2(-1.15, 0.0), Vector2(1.15, 0.0), Vector2(1.15, 4.3), Vector2(HW - 0.7, 5.3), Vector2(HW - 0.7, 5.95), Vector2(-HW + 0.7, 5.95), Vector2(-HW + 0.7, 5.3), Vector2(-1.15, 4.3)]), 1.5, 0.06, 1); k.pop()
		box(cx - 1.15, 0, z - 0.75, cx + 1.15, 5.95, z + 0.75); box(cx - HW + 0.7, 4.9, z - 0.75, cx + HW - 0.7, 5.95, z + 0.75); plan.push_back([cx - 1.15, z - 0.75, cx + 1.15, z + 0.75, "pier"])
	for q: Array in PARTS:
		var d := box(DX0, DECK - 1.25, q[0], DX1, DECK, q[1]); d.step = true; plan.push_back([DX0, q[0], DX1, q[1], "deck"])
		for s: Array in [[DX0, DX0 + 0.42, -1.0], [DX1 - 0.42, DX1, 1.0]]:   # its parapets, but where they are gone
			var z: float = q[0]
			for g: Array in GAPS + [[q[1], q[1], s[2]]]:
				if g[2] != s[2] or g[0] < z or g[0] > q[1]: continue
				if g[0] > z: box(s[0], DECK, z, s[1], DECK + 1.2, g[0]).step = true
				z = g[1]
		# the fallen span as steps to walk up: each a stride deep
		var up_: float = q[0] if float(q[2]) < float(q[0]) else q[1]; var n := 42; var dz := (float(q[2]) - up_) / n; var s_ := signf(dz)
		for i in n:
			var h := DECK * (1.0 - (i + 0.5) / n); var z0 := up_ + i * dz; var st := box(DX0 + 0.4, maxf(0.0, h - 1.4), z0, DX1 - 0.4, h, z0 + dz); st.step = true
			for s: Array in [[DX0, DX0 + 0.42], [DX1 - 0.42, DX1]]: box(s[0], maxf(0.0, h - 1.4), z0, s[1], h + 1.1, z0 + dz)
		var w := kit("w3" if s_ > 0.0 else "w4"); box(DX0 + 0.4, 0, up_ + s_ * 1.0, DX1 - 0.4, 3.4, up_ + s_ * 10.0)   # (under its high end: closed by what fell)
		RuinsArt.heap(w, cx, up_ + s_ * 5.0, 4.6, 3.6, R, 34, 0.0, 0.9); RuinsArt.heap(w, cx + 0.6, float(q[2]) + s_ * 1.0, 2.8, 0.5, R, 22); plan.push_back([DX0, minf(up_, q[2]), DX1, maxf(up_, q[2]), "ramp"])
	# on it: two lorries, wrecks, its lamps, the signs over it
	for q: Array in [[cx + 1.75, -27.0, 0.05, "w1"], [cx - 1.6, -51.0, 0.06, "w0"]]: var k2 := kit(q[3]); k2.at(Vector3(q[0], DECK, q[1]), Vector3(0, q[2], 0)); RuinsArt.lorry(k2, R); k2.pop(); turned(q[0], q[1], 7.8, 2.4, 3.3, 0.0, "metal", DECK)
	for q: Array in [[cx - 1.8, 13.0, 0.18, "w2"], [cx + 1.8, 7.6, 3.3, "w2"], [cx - 1.7, -36.5, 0.1, "w1"], [cx + 1.5, -40.4, 2.8, "w0"]]:
		var kk := kit(q[3]); kk.at(Vector3(q[0], DECK, q[1]), Vector3(0, q[2], 0)); RuinsArt.car(kk, R, R.randi() % 2); kk.pop(); turned(q[0], q[1], 4.5, 1.8, 1.42, q[2], "metal", DECK)
	fires.push_back([cx - 1.8, DECK + 0.5, 13.2, 1.5])
	for z: float in [-54.0, -38.6, -22.6, 20.0]: RuinsArt.lamp(kit("w0" if z < -38.0 else ("w1" if z < 0.0 else "w2")), Vector3(cx, DECK, z), 7.6, [1.0, -1.0], rf(-0.05, 0.05))
	var g := kit("w1"); g.paint(Color("4a5054"), 0.55, 0.5, RuinsArt.STEEL); var gz := -33.0   # the gantry with the road's signs
	for x: float in [DX0 + 0.3, DX1 - 0.3]: RuinsArt.bar(g, Vector3(x, DECK, gz), Vector3(x, DECK + 6.4, gz), 0.26)
	for h: float in [5.6, 6.4]: RuinsArt.bar(g, Vector3(DX0 + 0.3, DECK + h, gz), Vector3(DX1 - 0.3, DECK + h, gz), 0.14)
	for i in 6: RuinsArt.bar(g, Vector3(DX0 + 0.3 + i * 1.15, DECK + 5.6 + 0.8 * (i % 2), gz), Vector3(DX0 + 1.45 + i * 1.15, DECK + 5.6 + 0.8 * ((i + 1) % 2), gz), 0.08)
	g.paint(Color("2f5a4a"), 0.3, 0.6, RuinsArt.STEEL); g.at(Vector3(cx - 1.4, DECK + 5.7, gz + 0.2), Vector3(0, 0, -0.03)); g.slab(-1.8, -0.8, 0, 1.8, 0.8, 0.06, true); g.pop(); g.at(Vector3(cx + 2.0, DECK + 5.3, gz + 0.2), Vector3(0, 0, 0.16)); g.slab(-1.3, -0.65, 0, 1.3, 0.65, 0.06, true); g.pop()

# ---------------- the shells round the edge ----------------
## one: its bays (bay m each way) and floors, the look of its walls; in: how much of it still stands toward each corner
func _shell(name: String, x0: float, z0: float, nx: int, nz: int, floors: int, bay: float, col: Color, pat: int, sides: String, stand: Callable) -> void:
	var k := kit(name); var fl := 3.4; var x1 := x0 + nx * bay; var z1 := z0 + nz * bay; var dark := col.darkened(0.12)
	var there := func(i: int, j: int, f: int) -> bool: return i >= 0 and j >= 0 and i < nx and j < nz and float(f) < float(stand.call((i + 0.5) / nx, (j + 0.5) / nz)) * floors
	k.paint(dark, 0.0, 0.92, RuinsArt.CONC)
	for f in range(1, floors + 1):   # the floors, each bay a slab, those at the edge of what is gone hanging
		for i in nx:
			for j in nz:
				if not there.call(i, j, f - 1): continue
				if R.randf() < 0.1 and f > 1: continue
				var a := x0 + i * bay; var b := z0 + j * bay; var y := f * fl; k.paint(dark.darkened(R.randf() * 0.15), 0.0, 0.92, RuinsArt.CONC, 0, 0.3 if R.randf() < 0.25 else 0.0); k.slab(a, y - 0.3, b, a + bay, y, b + bay, true)
				if not there.call(i + 1, j, f - 1) and R.randf() < 0.6 and i + 1 < nx: k.paint(Color("4a3427"), 0.4, 0.8, RuinsArt.STEEL); k.tube(PackedVector3Array([Vector3(a + bay - 0.2, y - 0.15, b + bay * 0.5), Vector3(a + bay + 0.7, y - 0.2, b + bay * 0.5 + rf(-0.3, 0.3)), Vector3(a + bay + 1.1, y - 0.8, b + bay * 0.5)]), 0.02, 4, false)
	for i in nx + 1:   # its columns
		for j in nz + 1:
			var top := 0
			for q: Array in [[i, j], [i - 1, j], [i, j - 1], [i - 1, j - 1]]:
				var f := 0
				while there.call(q[0], q[1], f): f += 1
				top = maxi(top, f)
			if top == 0: continue
			var x := clampf(x0 + i * bay, x0 + 0.3, x1 - 0.3); var z := clampf(z0 + j * bay, z0 + 0.3, z1 - 0.3); k.paint(dark, 0.0, 0.92, RuinsArt.CONC); k.slab(x - 0.28, 0, z - 0.28, x + 0.28, top * fl - 0.3 + (rf(0.3, 1.8) if top < floors else 0.0), z + 0.28)
			box(x - 0.28, 0, z - 0.28, x + 0.28, 3.4, z + 0.28)
	for s: String in sides.split(""):   # the walls that still hang on it, on these sides
		var p := Vector3.ZERO; var u := Vector3.RIGHT; var out := Vector3.BACK; var n := nx
		match s:
			"s": p = Vector3(x0, 0, z1 + 0.12); u = Vector3.RIGHT; out = Vector3.BACK
			"n": p = Vector3(x0, 0, z0 - 0.12); u = Vector3.RIGHT; out = Vector3.FORWARD
			"w": p = Vector3(x0 - 0.12, 0, z0); u = Vector3.BACK; out = Vector3.LEFT; n = nz
			"e": p = Vector3(x1 + 0.12, 0, z0); u = Vector3.BACK; out = Vector3.RIGHT; n = nz
		var miss := {}
		for i in n:
			for f in floors:
				var c: bool = there.call(i, nz - 1, f) if s == "s" else (there.call(i, 0, f) if s == "n" else (there.call(0, i, f) if s == "w" else there.call(nx - 1, i, f)))
				miss[Vector2i(i, f)] = not c or R.randf() < 0.16 + 0.3 * float(f) / floors or (f == 0 and i % 2 == 1)
		RuinsArt.facade(k, p, u, out, n, floors, bay, fl, 0.34, func(i: int, f: int) -> bool: return bool(miss.get(Vector2i(i, f), true)), R, col, pat)
		for i in n:
			if miss[Vector2i(i, 0)]: continue
			for q: Array in [[0.0, 0.2, 3.4], [0.8, 1.0, 3.4]]:
				var a := p + u * (i + float(q[0])) * bay - out * 0.34; var b := p + u * (i + float(q[1])) * bay; box(a.x, 0, a.z, b.x, q[2], b.z)
	for i in nx:   # over that, each bay as high as it still stands: what he throws comes down against it, and nobody gets in up there
		for j in nz:
			var up := 0
			while there.call(i, j, up): up += 1
			if up > 1: box(x0 + i * bay, fl, z0 + j * bay, x0 + (i + 1) * bay, up * fl - 0.3, z0 + (j + 1) * bay)
	box(x0, fl - 0.3, z0, x1, fl, z1); plan.push_back([x0, z0, x1, z1, "open"]); roofs.push_back(Vector4(x0, z0, x1, z1))
	k.paint(dark.darkened(0.2), 0.0, 0.95, RuinsArt.RUBBLE); k.quad(Vector3(x0, 0.02, z0), Vector3(x1, 0.02, z0), Vector3(x1, 0.02, z1), Vector3(x0, 0.02, z1), Vector3.UP)   # (dry in there: its floor under dust)

## seven of them, a street's width between each two (he goes through there); what you see of their ground floors you can walk in,
## from any side. No refuge from him: none is so deep that his fists do not come down in the middle of it, through what is over you
func _shells() -> void:
	var grey := Color("7d7e7c"); var pale := Color("8b8578"); var red := Color("8a7566")
	_shell("ne", 45.5, -60.5, 3, 5, 10, 4.8, grey, RuinsArt.CONC, "wsen", func(u: float, v: float) -> float: return 0.55 + 0.45 * v - 0.25 * absf(u - 0.3) + 0.08 * sin(v * 13.0))       # the high one, open to the wind (the picture's left)
	_shell("e", 41.5, 6.0, 3, 5, 3, 4.6, pale, RuinsArt.BRICK, "wsen", func(u: float, v: float) -> float: return 1.0 if v > 0.3 and u < 0.8 else (0.7 if v < 0.7 else 0.35))          # the low one (the picture's right)
	_shell("se", 45.0, 38.0, 3, 5, 6, 4.3, red, RuinsArt.BRICK, "wnse", func(u: float, v: float) -> float: return 0.35 + 0.65 * v + 0.12 * sin(u * 9.0))
	_shell("nw", -35.4, -61.0, 4, 3, 7, 4.6, red, RuinsArt.BRICK, "senw", func(u: float, _v: float) -> float: return 1.0 - 0.6 * absf(u - 0.35) - 0.1 * sin(u * 17.0))
	_shell("n", 16.5, -61.0, 4, 3, 9, 4.8, grey, RuinsArt.CONC, "swne", func(u: float, v: float) -> float: return 0.45 + 0.55 * u - 0.15 * v)
	_shell("sw", -34.2, 51.5, 4, 2, 5, 4.7, pale, RuinsArt.CONC, "nesw", func(u: float, _v: float) -> float: return 0.9 - 0.5 * u + 0.1 * sin(u * 14.0))
	_shell("s", 16.5, 51.5, 4, 2, 7, 4.8, grey, RuinsArt.CONC, "nwse", func(u: float, _v: float) -> float: return 0.6 + 0.4 * sin(u * 3.0))
	fires.append_array([[48.0, 3.5, 18.0, 2.3], [50.0, 24.0, -44.0, 2.4]])
	# where they came down: heaps against them, and in them
	for q: Array in [[47.6, -34.4, 3.8, 2.2, "ne"], [55.2, -52.0, 2.2, 1.3, "ne"], [39.4, 25.6, 3.4, 1.6, "e"], [50.6, 12.6, 2.3, 1.2, "e"], [53.2, 24.6, 2.0, 1.1, "e"], [52.0, 45.0, 2.2, 1.2, "se"], [-17.0, -45.0, 3.8, 2.0, "nw"], [-34.0, -45.0, 3.0, 1.6, "nw"], [-27.0, -55.0, 2.0, 1.1, "nw"], [18.0, -44.8, 4.0, 2.2, "n"], [31.0, -44.8, 3.4, 1.7, "n"], [27.0, -54.6, 2.0, 1.1, "n"], [-20.0, 49.5, 3.8, 1.9, "sw"], [31.0, 49.6, 3.2, 1.6, "s"]]: _heap(q[4], q[0], q[1], q[2], q[3])
var roofs: Array[Vector4] = []       # (what keeps the rain off: the shells' first floors)
## whether that is under one of them, on its ground floor
func indoors(p: Vector3) -> bool:
	if p.y > 3.0: return false
	for q in roofs:
		if p.x > q.x - 0.4 and p.x < q.z + 0.4 and p.z > q.y - 0.4 and p.z < q.w + 0.4: return true
	return false

func _heap(name: String, x: float, z: float, r: float, h: float) -> void:
	RuinsArt.heap(kit(name), x, z, r, h, R, int(18 + r * 9.0)); plan.push_back([x - r * 0.7, z - r * 0.7, x + r * 0.7, z + r * 0.7, "heap"])
	for q: Array in [[0.74, 0.3], [0.5, 0.62], [0.26, 0.88]]: box(x - r * q[0], 0, z - r * q[0] * 0.9, x + r * q[0], h * q[1], z + r * q[0] * 0.9, "dirt")

# ---------------- the flattened blocks: what is left to hide behind ----------------
func _thing(m: ArrayMesh, x: float, z: float, yaw: float, kind: String, name: String) -> Thing:
	var t := Thing.new(); t.at = Vector3(x, 0, z); t.yaw = yaw; t.kind = kind
	t.node = MeshInstance3D.new(); t.node.mesh = m; t.node.material_override = RuinsArt.mat(true); t.node.name = name; G.add_child(t.node); t.node.position = t.at; t.node.rotation.y = yaw; MoonShadow.caster(t.node); return t
## so many shapes of each kind of wreck, and after them the same again, turned some other way: [as it stands, as he treads it flat]
const SHAPES := {"car": 6, "van": 3, "bus": 2, "lorry": 2, "box": 3, "boxes": 1}
var _shapes := {}
func _shape(kind: String) -> Array:
	if not _shapes.has(kind): _shapes[kind] = []
	var l: Array = _shapes[kind]
	if l.size() >= int(SHAPES[kind]): return l[R.randi() % l.size()]
	var seed0 := R.randi(); var out := []
	for flat: bool in [false, true]:
		var k := ArtKit.new(); var r2 := RandomNumberGenerator.new(); r2.seed = seed0
		match kind:
			"bus": RuinsArt.bus(k, r2)
			"lorry": RuinsArt.lorry(k, r2)
			"box", "boxes": RuinsArt.container(k, r2, kind == "boxes")
			_: RuinsArt.car(k, r2, 1 if kind == "van" else 0, flat)
		if flat and kind.begins_with("box"): RuinsArt.warp(k, 0, func(v: Vector3) -> Vector3: var q := sin(v.z * 2.6 + v.x * 1.4) * 0.5 + 0.5; return Vector3(v.x * (1.16 + 0.06 * q), 0.015 + v.y * (0.17 + 0.09 * q) * (0.62 if kind == "boxes" else 1.0), v.z * 1.02))
		if flat and kind in ["bus", "lorry"]: RuinsArt.warp(k, 0, func(v: Vector3) -> Vector3: var q := sin(v.z * 1.9 + v.x) * 0.5 + 0.5; return Vector3(v.x * (1.12 + 0.05 * q), 0.015 + maxf(0.0, v.y - 0.38) * (0.26 + 0.17 * q), v.z))
		out.push_back(k.mesh() if flat else RuinsArt.afar(k.mesh()))
	l.push_back(out); return out

## a corner of a house still standing: two walls with their window holes (it comes down when he strikes it)
func _corner(x: float, z: float, yaw: float, col: Color, pat: int, n := 2, m := 1) -> void:
	var k := ArtKit.new(); var w := 2.3; var fl := 2.7; var h2 := R.randi() % maxi(1, n)
	RuinsArt.facade(k, Vector3(-n * w * 0.5, 0, 0.2), Vector3.RIGHT, Vector3.BACK, n, 2, w, fl, 0.4, func(i: int, f: int) -> bool: return f == 1 and i != h2, R, col, pat)
	if m > 0: RuinsArt.facade(k, Vector3(-n * w * 0.5 - 0.2 + 0.2, 0, 0.2), Vector3.FORWARD, Vector3.LEFT, m, 2, w, fl, 0.4, func(_i: int, f: int) -> bool: return f == 1 and h2 != 0, R, col, pat)
	RuinsArt.heap(k, 0.3, -0.9, 1.9, 0.6, R, 16, 0.0, 0.6); RuinsArt.heap(k, 0.6, 1.0, 1.6, 0.4, R, 12, 0.0, 0.6)
	var t := _thing(k.mesh(), x, z, yaw, "wall", "Cover%d" % covers.size()); t.r = n * w * 0.5 + 0.4; t.h = fl * 1.7
	var b := Basis(Vector3.UP, yaw)
	for i in n:   # (in the way as it stands: its piers whole, its windows open to a shot above the sill)
		for q: Array in [[0.0, 0.2, 0.0, fl * (1.8 if i == h2 else 0.95)], [0.8, 1.0, 0.0, fl * (1.8 if i == h2 else 0.95)], [0.2, 0.8, fl * 0.84, fl * (1.27 if i == h2 else 0.92)]] + ([[0.2, 0.8, fl * 1.84, fl * 1.95]] if i == h2 else []):
			_wall_box(t, x, z, b, -n * w * 0.5 + (i + float(q[0])) * w, -n * w * 0.5 + (i + float(q[1])) * w, -0.2, 0.2, q[2], q[3])
	for i in m: _wall_box(t, x, z, b, -n * w * 0.5 - 0.2, -n * w * 0.5 + 0.2, -(i + 1) * w + 0.2, 0.2, 0.0, fl * 0.95)
	covers.push_back(t)
func _wall_box(t: Thing, x: float, z: float, b: Basis, x0: float, x1: float, z0: float, z1: float, y0: float, y1: float) -> void:
	var p := b * Vector3(x0, 0, z0); var q := b * Vector3(x1, 0, z1); t.boxes.push_back(box(x + minf(p.x, q.x), y0, z + minf(p.z, q.z), x + maxf(p.x, q.x), y1, z + maxf(p.z, q.z)))

func _blocks() -> void:
	var grey := Color("85847f"); var red := Color("907a6c"); var pale := Color("948e80"); var q90 := PI / 2.0
	for q: Array in [[-20.0, 13.5, 0.0, red, RuinsArt.BRICK, 3], [-33.0, 27.5, q90, grey, RuinsArt.CONC, 2], [21.0, 15.0, q90, pale, RuinsArt.BRICK, 3], [29.0, 34.0, 0.0, grey, RuinsArt.CONC, 3], [-23.0, -25.0, PI, red, RuinsArt.BRICK, 3], [24.0, -27.0, -q90, grey, RuinsArt.CONC, 2],
		[-19.5, 34.5, -q90, pale, RuinsArt.BRICK, 2], [33.5, 3.5, PI, red, RuinsArt.BRICK, 2], [-37.5, -21.5, 0.0, grey, RuinsArt.CONC, 2], [36.0, -21.5, 0.0, pale, RuinsArt.BRICK, 2]]: _corner(q[0], q[1], q[2], q[3], q[4], q[5])
	for q: Array in [[-30.0, 16.5, 3.4, 1.5], [-27.0, 40.5, 3.0, 1.3], [30.0, 23.5, 3.6, 1.7], [21.0, 42.5, 2.8, 1.2], [-32.0, -33.0, 4.4, 2.0], [30.5, -35.0, 3.8, 1.6], [-39.5, 7.0, 2.6, 1.1], [18.5, -37.5, 2.6, 1.0]]: _heap("blk" + ("w" if q[0] < 0.0 else "e"), q[0], q[1], q[2], q[3])
	fires.append_array([[30.6, 1.3, 23.0, 1.6], [-31.6, 1.7, -32.4, 1.7], [-27.6, 1.0, 40.0, 1.1], [19.0, 0.8, -37.4, 1.5]])

## and at the ends of the streets, where there was nothing within a second and a half's run to get behind when he draws his
## breath to roar (made after all else, so that nothing else moves)
func _ends() -> void:
	var grey := Color("85847f"); var red := Color("907a6c"); var pale := Color("948e80"); var q90 := PI / 2.0
	for q: Array in [[-7.4, -54.6, PI, red, RuinsArt.BRICK, 2], [8.0, -56.6, q90, pale, RuinsArt.BRICK, 2], [-28.0, -42.6, 0.0, pale, RuinsArt.BRICK, 2], [35.6, -39.6, q90, red, RuinsArt.BRICK, 2], [50.4, -24.0, -q90, pale, RuinsArt.BRICK, 2],
		[52.6, -13.4, q90, red, RuinsArt.BRICK, 2], [50.6, -1.4, PI, grey, RuinsArt.CONC, 2], [-31.0, 46.4, PI, red, RuinsArt.BRICK, 2], [-8.4, 56.6, 0.0, pale, RuinsArt.BRICK, 2], [40.6, 47.4, -q90, grey, RuinsArt.CONC, 1]]: _corner(q[0], q[1], q[2], q[3], q[4], q[5])

# ---------------- the avenue ----------------
func _car(x: float, z: float, yaw: float, kind := 0, burning := 0.0) -> void:
	var m := _shape("van" if kind == 1 else "car"); var t := _thing(m[0], x, z, yaw, "car", "Wreck%d" % wrecks.size()); t.r = 1.9; t.h = 1.45 if kind == 0 else 1.95; t.boxes = turned(x, z, 4.5, 1.8, t.h - 0.02, yaw); t.flat = m[1]; wrecks.push_back(t)
	if burning > 0.0: t.fire = fires.size(); fires.push_back([x, 0.55, z, burning])

func _street() -> void:
	for q: Array in [[-7.6, 27.0, 0.22, 0, 1.9], [8.4, 31.5, 2.9, 0, 0.0], [7.8, 9.0, 0.5, 0, 1.9], [-5.6, 6.0, 1.9, 1, 0.0], [-8.6, -4.5, 2.5, 0, 0.0], [5.0, -13.0, 1.2, 0, 1.6], [-7.0, -26.0, 0.1, 0, 0.0], [7.6, -29.0, 3.3, 1, 0.0], [-6.4, -41.5, 0.7, 0, 1.9], [6.0, -44.0, 2.2, 0, 0.0],
		[-26.0, -3.0, 1.45, 0, 1.5], [-37.0, -11.5, 1.75, 0, 0.0], [25.0, -12.5, 1.5, 1, 0.0], [35.0, -5.5, 1.8, 0, 1.6], [13.6, 21.0, 0.05, 0, 0.0], [-13.9, -35.0, 3.2, 0, 0.0]]: _car(q[0], q[1], q[2], q[3], q[4])
	_hulk(10.4, 20.5, 1.12); _hulk(-19.5, -13.0, 1.62)   # two buses, the one across the avenue as if to stop him
	fires.push_back([12.4, 0.9, 21.4, 1.5])
	for q: Array in [[-5.2, 37.0, PI - 0.06, 0.1, false], [6.4, -3.5, 2.7, -0.7, true], [-24.0, 7.5, 2.2, 0.5, true]]: _tank(q[0], q[1], q[2], q[3], q[4])
## a bus or a lorry burnt out: something to hide behind till he treads it flat
func _hulk(x: float, z: float, yaw: float, lorry := false) -> void:
	var m := _shape("lorry" if lorry else "bus"); var t := _thing(m[0], x, z, yaw, "bus", "bus%d" % covers.size()); t.r = 2.9 if lorry else 3.6; t.h = 3.3 if lorry else 3.0; t.boxes = turned(x, z, 7.8 if lorry else 10.6, 2.5, t.h, yaw); t.flat = m[1]; covers.push_back(t)
## a container of the army's stores (or one on another): the same, a car's length and as high as a lorry
func _store(x: float, z: float, yaw: float, high := false) -> void:
	var m := _shape("boxes" if high else "box"); var t := _thing(m[0], x, z, yaw, "bus", "box%d" % covers.size()); t.r = 2.4; t.h = 5.2 if high else 2.6; t.boxes = turned(x, z, 6.06, 2.44, t.h, yaw); t.flat = m[1]; covers.push_back(t)
## a tank: it stays where it is (each its own node, so that those far off are drawn plainer and those behind you not at all; the same few over again)
var _tanks := {}
func _tank(x: float, z: float, yaw: float, turn: float, dead: bool) -> void:
	var k := [turn, dead]
	if not _tanks.has(k): var a := ArtKit.new(); RuinsArt.tank(a, turn, dead); _tanks[k] = RuinsArt.afar(a.mesh())
	var mi := MeshInstance3D.new(); mi.mesh = _tanks[k]; mi.material_override = RuinsArt.mat(true); mi.name = "Tank%d" % plan.size(); G.add_child(mi); mi.position = Vector3(x, 0, z); mi.rotation.y = yaw; MoonShadow.caster(mi)
	turned(x, z, 7.8, 3.7, 2.36, yaw); plan.push_back([x - 1.8, z - 1.8, x + 1.8, z + 1.8, "tank"])

## where you start: what was left of the army's line across the avenue
func _roadblock() -> void:
	var k := kit("line")
	for q: Array in [[-10.0, 41.0, 1.5], [1.4, 41.6, 1.62], [4.7, 41.4, 1.5], [9.6, 40.4, 1.2], [13.8, 40.6, 1.7], [-13.6, 41.4, 1.4], [-3.4, 55.5, 1.57], [3.2, 56.0, 1.5]]: _jersey(k, q[0], q[1], q[2])
	for q: Array in [[-1.6, 35.5], [8.6, 36.0], [2.6, 34.0], [-10.6, 33.0]]: _hedgehog(k, q[0], q[1])
	for q: Array in [[-3.6, 44.6, 0.2], [3.4, 44.8, -0.25]]:   # two bends of sandbags
		for j in 5:
			for i in 9 - (j % 2):
				var a := -0.95 + (i + 0.5 * (j % 2)) * 0.24 + float(q[2]); var p := Vector3(float(q[0]) + sin(a) * 2.0, 0.09 + j * 0.17, float(q[1]) + 1.2 - cos(a) * 2.0); k.paint(Color("8f7f5e").lerp(Color("6f654c"), R.randf()), 0.0, 0.95, RuinsArt.SACK); k.at(p, Vector3(rf(-0.06, 0.06), -a + rf(-0.1, 0.1), rf(-0.05, 0.05))); k.rbox(Vector3(0.52, 0.19, 0.3), Vector3.ZERO, 0.075, 2); k.pop()
		for i in 5: var a := -0.8 + i * 0.4 + float(q[2]); var x := float(q[0]) + sin(a) * 2.0; var z := float(q[1]) + 1.2 - cos(a) * 2.0; box(x - 0.3, 0, z - 0.3, x + 0.3, 0.84, z + 0.3, "dirt")
	k.paint(Color("4c5240"), 0.2, 0.7, RuinsArt.ARMOR)   # the boxes they left
	for q: Array in [[-1.2, 48.4, 0.3], [-0.4, 48.9, 1.1], [6.8, 46.5, 0.1]]: k.at(Vector3(q[0], 0.2, q[1]), Vector3(0, q[2], 0)); k.rbox(Vector3(0.86, 0.38, 0.42), Vector3.ZERO, 0.02, 1); k.slab(-0.44, 0.12, -0.22, 0.44, 0.15, 0.22, true); k.pop(); box(q[0] - 0.4, 0, q[1] - 0.35, q[0] + 0.4, 0.4, q[1] + 0.35, "metal").step = true

func _jersey(k: ArtKit, x: float, z: float, yaw: float) -> void:   # (a length of concrete barrier)
	k.paint(Color("93938d"), 0.0, 0.92, RuinsArt.CONC); k.at(Vector3(x, 0, z), Vector3(0, yaw, 0)); k.extrude(PackedVector2Array([Vector2(-0.32, 0), Vector2(0.32, 0), Vector2(0.3, 0.08), Vector2(0.12, 0.3), Vector2(0.1, 0.82), Vector2(-0.1, 0.82), Vector2(-0.12, 0.3), Vector2(-0.3, 0.08)]), 2.9, 0.02, 1); k.pop()
	turned(x, z, 2.9, 0.62, 0.82, yaw, "concrete"); posts.push_back([x, z, 1.5])
func _hedgehog(k: ArtKit, x: float, z: float) -> void:   # (three beams crossed)
	k.paint(Color("5e4a3c"), 0.45, 0.75, RuinsArt.STEEL); var p := Vector3(x, 0.62, z); var a := R.randf() * 3.0
	for i in 3: var d := Vector3(cos(a + i * TAU / 3.0), 0.82, sin(a + i * TAU / 3.0)).normalized() * 0.95; RampartArt.ibeam(k, p - d, p + d, 0.16, 0.14)
	box(x - 0.55, 0, z - 0.55, x + 0.55, 1.15, z + 0.55, "metal"); posts.push_back([x, z, 0.7])

func _poles() -> void:
	var k := kit("poles"); var last: Array = []
	for q: Array in [[17.2, 45.5, 0.02, -0.06, 0.1], [17.6, 28.0, -0.1, 0.14, 0.0], [17.0, 2.8, 0.13, -0.2, 0.2], [17.4, -19.5, -0.05, 0.22, -0.1], [17.8, -40.0, 0.16, 0.05, 0.1]]:
		var e := RuinsArt.pole(k, Vector3(q[0], 0, q[1]), 9.4, Vector2(q[2], q[3]), float(q[4]) + PI / 2.0 * 0.0, R, 3); box(q[0] - 0.17, 0, q[1] - 0.17, q[0] + 0.17, 4.0, q[1] + 0.17, "wood"); posts.push_back([q[0], q[1], 0.3])
		if not last.is_empty():   # (two of the wires still hang from pole to pole)
			for i: int in [1, 6]: var a: Vector3 = last[i]; var b: Vector3 = e[i]; k.tube(ArtKit.bezier(a, a.lerp(b, 0.33) - Vector3(0, 2.6, 0), a.lerp(b, 0.66) - Vector3(0, 2.6, 0), b, 12), 0.013, 3, false)
		last = e
	for q: Array in [[-12.6, 43.0, 1.0, 0.02], [-12.4, 21.0, 1.0, 0.12], [-12.8, -20.5, 1.0, -0.2], [-12.5, -43.0, 1.0, 0.05]]: RuinsArt.lamp(k, Vector3(q[0], 0, q[1]), 8.2, [q[2]], q[3]); box(q[0] - 0.14, 0, q[1] - 0.14, q[0] + 0.14, 4.0, q[1] + 0.14, "metal"); posts.push_back([q[0], q[1], 0.3])

## outside the ring of shells: the road round the city, and the ground along the wall
func _outskirts() -> void:
	var grey := Color("85847f"); var red := Color("907a6c"); var pale := Color("948e80"); var q90 := PI / 2.0; var B := RuinsArt.BRICK; var C := RuinsArt.CONC
	for q: Array in [[-82.6, -56.0, q90, grey, C, 2], [-81.0, -31.0, -q90, red, B, 3], [-82.6, 15.0, q90, pale, B, 2], [-81.0, 41.0, -q90, grey, C, 3], [-83.0, 66.0, PI, red, B, 2], [-60.4, 30.0, 0.0, red, B, 2], [-60.6, -34.0, PI, pale, B, 2], [-60.0, 54.0, -q90, grey, C, 2],
		[-44.0, -82.0, 0.0, red, B, 3], [-19.0, -81.0, PI, pale, B, 2], [22.0, -82.4, 0.0, grey, C, 3], [47.0, -81.0, PI, red, B, 2], [-66.0, -81.4, q90, grey, C, 2], [66.0, -83.0, -q90, pale, B, 2],
		[82.6, -54.0, -q90, red, B, 3], [81.0, -28.0, q90, grey, C, 2], [82.6, 16.0, -q90, pale, B, 3], [81.0, 41.0, q90, red, B, 2], [82.0, 64.0, 0.0, grey, C, 2],
		[-44.0, 82.0, PI, pale, B, 3], [-20.0, 81.0, 0.0, grey, C, 2], [23.0, 82.4, PI, red, B, 3], [48.0, 81.0, 0.0, pale, B, 2], [62.0, 47.0, q90, grey, C, 1], [61.4, -46.0, -q90, red, B, 1]]: _corner(q[0], q[1], q[2], q[3], q[4], q[5])
	for q: Array in [[-84.0, -72.0, 4.2, 1.9], [-85.0, 28.0, 3.6, 1.7], [-59.6, 71.0, 3.4, 1.4], [-31.0, -84.0, 3.4, 1.6], [35.0, -84.6, 3.2, 1.5], [84.6, -40.0, 3.6, 1.8], [84.0, 29.0, 3.4, 1.5], [36.0, 84.4, 3.6, 1.7], [-32.0, 85.0, 3.4, 1.6], [-59.6, 3.0, 2.4, 1.0], [-4.6, -55.0, 2.4, 0.9], [52.4, -5.2, 2.3, 0.9]]: _heap("out" + ("w" if q[0] < -50.0 else ("e" if q[0] > 50.0 else ("n" if q[1] < 0.0 else "s"))), q[0], q[1], q[2], q[3])
	for q: Array in [[-72.4, -47.0, 0.3, 0, 1.8], [-67.6, -22.0, 2.9, 0, 0.0], [-71.0, 24.0, 0.1, 1, 0.0], [-68.0, 47.0, 3.4, 0, 1.6], [-44.0, -71.8, 1.4, 0, 0.0], [-17.4, -68.0, 1.9, 0, 0.0], [21.0, -72.0, 1.5, 1, 1.7], [49.0, -68.4, 4.6, 0, 0.0], [71.8, -47.0, 0.2, 0, 0.0], [68.0, -24.0, 2.8, 0, 1.8], [72.4, 17.0, 3.3, 0, 0.0], [68.2, 41.0, 0.3, 1, 0.0],
		[-48.0, 71.6, 1.7, 0, 0.0], [-24.0, 68.0, 1.3, 0, 1.6], [20.6, 71.6, 4.5, 0, 0.0], [47.6, 68.2, 1.6, 0, 0.0], [6.4, -72.0, 0.6, 0, 0.0], [-6.8, 70.0, 2.5, 0, 0.0], [-86.0, -4.0, 1.4, 0, 0.0], [85.0, 4.0, 1.9, 0, 0.0], [57.4, -12.6, 1.4, 0, 0.0], [-63.0, -12.4, 1.7, 1, 0.0]]: _car(q[0], q[1], q[2], q[3], q[4])
	for q: Array in [[69.0, -4.0, 0.16, false], [-71.6, 63.0, 0.08, false], [-33.0, -69.4, 1.52, true], [33.0, 70.8, 1.62, true], [70.6, 58.0, -0.1, true], [-69.0, -68.0, 0.7, true], [36.0, -66.4, 1.5, false]]: _hulk(q[0], q[1], q[2], q[3])
	for q: Array in [[6.0, -79.0, 0.2, -0.4, false], [79.0, -13.0, -1.4, 0.5, true], [-79.0, -3.0, 1.7, -0.4, false], [-6.4, 79.6, 3.3, -0.7, true]]: _tank(q[0], q[1], q[2], q[3], q[4])
	# (and where nothing stood within a second and a half's run to get behind when he draws his breath: the army's stores by the towers
	# in the four corners, what came down in the gap of the highway, a wall or two more)
	for q: Array in [[-82.6, -80.4, 0.16, true], [-87.2, -72.6, 0.04, false], [-75.4, -87.0, 1.5, false], [81.4, -79.4, -0.22, false], [87.0, -70.4, 0.05, true], [74.6, -86.8, 1.66, false], [88.0, -86.6, 0.1, false], [-82.0, 80.6, 0.34, false], [-73.4, 86.6, 1.52, true], [-65.0, 84.6, 1.74, false], [-88.0, 73.6, -0.06, false],
		[82.4, 80.6, -0.3, true], [72.6, 86.4, 1.62, false], [87.6, 72.2, 0.05, false], [64.6, 84.8, 1.4, false], [-49.4, -9.6, 1.02, false], [-57.6, 9.4, 0.12, false], [-56.6, 67.4, 0.9, false]]: _store(q[0], q[1], q[2], q[3])
	for q: Array in [[73.6, -71.4, 0.82, false], [-72.0, 74.6, 2.3, true], [71.4, 74.8, 0.7, false], [7.4, 66.6, 1.9, true], [-66.6, 8.6, 0.12, true], [-62.2, -50.6, 0.1, true]]: _hulk(q[0], q[1], q[2], q[3])
	for q: Array in [[-47.4, 58.6, 0.0, red, B, 2], [-85.6, 53.6, -q90, pale, B, 2], [9.0, 79.4, -q90, grey, C, 1], [-4.4, -73.6, PI, pale, B, 2], [-40.4, -3.2, q90, red, B, 2], [-36.6, 3.6, 0.0, grey, C, 2], [86.6, -35.6, -q90, red, B, 2], [-41.0, -33.2, PI, red, B, 2], [62.6, 24.6, q90, pale, B, 2], [0.6, -58.4, 0.0, red, B, 1]]: _corner(q[0], q[1], q[2], q[3], q[4], q[5])
	for i in 4:   # before each of its gates what the army left standing
		var yaw: float = [0.0, PI, -q90, q90][i]; var g: Vector3 = [Vector3(0, 0, -HALF), Vector3(0, 0, HALF), Vector3(HALF, 0, -8), Vector3(-HALF, 0, -8)][i]; var b := Basis(Vector3.UP, yaw); var k := kit(["outn", "outs", "oute", "outw"][i])
		for q: Array in [[-7.6, 6.0, 1.5], [-4.2, 6.3, 1.64], [4.4, 6.2, 1.5], [7.8, 5.9, 1.62]]: var p := g + b * Vector3(q[0], 0, q[1]); _jersey(k, p.x, p.z, yaw + float(q[2]))
		for q: Array in [[-1.2, 8.6], [2.4, 7.8], [-10.6, 8.4], [11.0, 8.0]]: var p := g + b * Vector3(q[0], 0, q[1]); _hedgehog(k, p.x, p.z)
	var kl := kit("lamps")   # the road's lamps, along its outer side
	for i in 4:
		var b := Basis(Vector3.UP, i * q90)
		for t: float in [-58.0, -31.0, 27.0, 54.0]: var p := b * Vector3(RING + RING_W + 0.9, 0, t); kl.at(p, Vector3(0, i * q90, 0)); RuinsArt.lamp(kl, Vector3.ZERO, 8.2, [-1.0], rf(-0.08, 0.08)); kl.pop(); box(p.x - 0.14, 0, p.z - 0.14, p.x + 0.14, 4.0, p.z + 0.14, "metal"); posts.push_back([p.x, p.z, 0.3])
	fires.append_array([[-84.0, 1.9, -72.0, 1.9], [84.4, 1.7, -40.0, 1.7], [36.0, 1.6, 84.4, 1.8], [-59.6, 1.4, 71.0, 1.4], [35.0, 1.4, -84.6, 1.5], [-85.0, 1.6, 28.0, 1.6]])

## the wall the army shut the city in with: here the city ends, and there is no mistaking it. Its panels, a gate barred where each
## of the two streets comes to it, a tower at each corner, red lamps along its top. Over it is only air that nobody gets through
func _wall() -> void:
	var lamps: Array = []; var P := RuinsArt.PANEL; var gw := 8.0 + 2.3; var face := RuinsArt.FOOT - 0.12
	for i in 4:
		var yaw: float = [0.0, PI, -PI / 2.0, PI / 2.0][i]; var b := Basis(Vector3.UP, yaw); var o := b * Vector3(0, 0, -HALF); var at_: float = [0.0, 0.0, -8.0, 8.0][i]; var nm := "wall" + "nsew"[i]   # (along its own x; the gate that far along it)
		for side: float in [-1.0, 1.0]:
			var k := kit(nm + ("a" if side < 0.0 else "b")); var n := ceili((HALF + 1.0 - side * at_ - gw) / P)
			for j in n:
				var x := at_ + side * gw + (j * P if side > 0.0 else -(j + 1) * P); k.push(Transform3D(b, o + b * Vector3(x, 0, 0))); RuinsArt.wall(k, R, j % 2 == 0)
				if j % 7 == 3: k.paint(Color("d8d3c4"), 0.0, 0.9); RuinsArt.words(k, "봉쇄선", Vector3(P * 0.5, 7.0, -RuinsArt.FOOT + 0.067), 1.25); RuinsArt.words(k, "출입 금지", Vector3(P * 0.5, 4.7, -RuinsArt.FOOT + 0.095), 0.85)
				k.pop()
				if j % 4 == 2: lamps.push_back(o + b * Vector3(x, RuinsArt.WALL_H + 0.7, -RuinsArt.FOOT + 0.1))
			if side > 0.0: k.push(Transform3D(b, o + b * Vector3(at_, 0, 0))); RuinsArt.gate(k, 16.0, R, "봉쇄선 · 출입 금지"); k.pop()
			lamps.push_back(o + b * Vector3(at_ + side * 9.1, RuinsArt.WALL_H + 2.8, -RuinsArt.FOOT + 0.3))
		var c := b * Vector3(-HALF - RuinsArt.FOOT, 0, -HALF - RuinsArt.FOOT); var kt := kit(nm + "a"); kt.push(Transform3D(b, c)); RuinsArt.watch(kt); kt.pop(); lamps.push_back(c + Vector3(0, 17.4, 0))
		# in the way: its foot, its face, and the air over it (nothing to be seen: a shot goes through, a body does not)
		var W := HALF + 3.0
		for q: Array in [[0.0, 0.0, 0.62], [face, 0.0, RuinsArt.WALL_H], [face, RuinsArt.WALL_H, 40.0]]:
			var p0 := b * Vector3(-W, 0, -HALF - 2.4); var p1 := b * Vector3(W, 0, -HALF - float(q[0])); var c_ := box(p0.x, q[1], p0.z, p1.x, q[2], p1.z)
			if q[2] > 20.0: c_.grate = true; c_.air = true
	var mm := RuinsArt.lamps(lamps); mm.name = "WallLamps"; G.add_child(mm); beacons = lamps
var beacons: Array = []              # (where its red lamps are)

## paper, boards and scraps lying about in the wet (the video's street)
func _litter() -> void:
	var k := kit("litter")
	for i in 900:
		var x := rf(-88.0, 88.0); var z := rf(-88.0, 88.0)
		if i < 420: x = rf(-15.0, 15.0)
		var s := rf(0.05, 0.17) * (1.0 if i % 9 else 1.7); var c := Color("6f6d66").darkened(R.randf() * 0.6) if R.randf() < 0.6 else Color("3c352f").darkened(R.randf() * 0.4); k.paint(c, 0.0, 0.7); k.at(Vector3(x, 0.02 + R.randf() * 0.012, z), Vector3(rf(-0.06, 0.06), R.randf() * TAU, rf(-0.06, 0.06)))
		k.quad(Vector3(-s, rf(0.0, 0.04), -s * 0.7), Vector3(s, 0.0, -s * 0.7), Vector3(s, rf(0.0, 0.05), s * 0.7), Vector3(-s, 0.0, s * 0.7), Vector3.UP); k.pop()
	for i in 300:
		var x := rf(-88.0, 88.0); var z := rf(-88.0, 88.0); var s := rf(0.05, 0.2); k.paint(Color("77746d").darkened(R.randf() * 0.5), 0.0, 0.92, RuinsArt.RUBBLE); k.at(Vector3(x, s * 0.3, z), Vector3(rf(-0.4, 0.4), R.randf() * TAU, rf(-0.4, 0.4))); k.slab(-s, -s * 0.5, -s * 0.8, s, s * 0.5, s * 0.8); k.pop()

## the rest of the city, in the haze
func _far() -> void:
	const FL := 3.3
	for i in 60:   # (all of it outside the wall, and tall: over the wall you see their tops, nowhere the ground they stand on)
		var a := TAU * (i + rf(-0.3, 0.3)) / 60.0; var k := kit("far" + "ensw"[(0 if cos(a) > 0.0 else 3) if absf(cos(a)) > absf(sin(a)) else (2 if sin(a) > 0.0 else 1)]); var d := (rf(122.0, 178.0) if i % 3 else rf(112.0, 130.0)) / maxf(absf(cos(a)), absf(sin(a))); var x := cos(a) * d; var z := sin(a) * d
		var w := rf(8.0, 14.0); var dp := rf(7.0, 13.0); var h := rf(26.0, 62.0) * (1.25 if R.randf() < 0.25 else 1.0); var col := Color("6c7072").darkened(R.randf() * 0.35); var grp := R.randi() % 9
		# in bays, each as tall as what is left of it: a bite out of its top, or a corner gone right down
		var n := R.randi_range(5, 7); var bw := 2.0 * w / n; var bite := rf(-0.2, 1.2); var deep := rf(0.12, 0.6); var wide := rf(0.18, 0.42); var steep := rf(-0.12, 0.12)
		for j in n:
			var q := (j + 0.5) / n; var c := 1.0 - deep * maxf(0.0, 1.0 - absf(q - bite) / wide) - absf(steep) * (q if steep > 0.0 else 1.0 - q) - rf(0.0, 0.05); var x0 := x - w + bw * j
			for s: int in 2:   # (its front half and its back half, not broken off at one height)
				var top := snappedf(h * c * (1.0 - rf(0.0, 0.16) * s), FL); var z0 := z - dp if s == 0 else z; k.paint(col, 0.0, 0.95, RuinsArt.TOWER, grp); k.slab(x0, 0, z0, x0 + bw, top, z0 + dp)
				if R.randf() < 0.75:   # bare columns and a floor left standing over the break
					k.paint(col.darkened(0.25), 0.0, 0.95); var up := FL * R.randi_range(1, 2)
					for e: float in [0.0, bw - 0.5]:
						if R.randf() < 0.7: k.slab(x0 + e, top, z0 + (0.0 if s == 0 else dp - 0.5), x0 + e + 0.5, top + up * rf(0.5, 1.0), z0 + (0.5 if s == 0 else dp))
					if R.randf() < 0.4: k.slab(x0, top + FL - 0.3, z0, x0 + bw * rf(0.4, 1.0), top + FL, z0 + dp * rf(0.3, 0.8))
		if R.randf() < 0.25: k.paint(Color("4a4c4e"), 0.3, 0.8); RuinsArt.bar(k, Vector3(x + w * 0.5, h * 0.7, z), Vector3(x + w * 0.5 + 2.2, h + 8.0, z), 0.3)

# ---------------- fire, smoke, rain ----------------
func _burn(S: Dictionary) -> void:
	fires.append_array([[-4.4, 0.8, -55.0, 2.4], [52.4, 0.8, -5.4, 2.0]])
	var fl: Array = []; var sm: Array = []; var fr := RandomNumberGenerator.new(); fr.seed = 99; var ph: bool = not world.use_ao
	for f: Array in fires:
		var x: float = f[0]; var y: float = f[1]; var z: float = f[2]; var p: float = f[3]
		for i in int(3 + p * 2.6): var s := fr.randf_range(0.7, 1.25) * p; fl.push_back([x + fr.randf_range(-0.55, 0.55) * p, y - 0.15, z + fr.randf_range(-0.55, 0.55) * p, s * 1.05, s * 1.7, fr.randf()])
		if p < 1.4: continue
		var n := 5 if ph else 10
		for i in n: sm.push_back([x + fr.randf_range(-0.4, 0.4), y + p * 1.0, z + fr.randf_range(-0.4, 0.4), 1.7 * p, 1.7 * p, (i + fr.randf() * 0.5) / n])
		world.lamps.push_back({"x": x, "y": y + 0.9 + p * 0.4, "z": z})
	world.fire_mats = [RuinsArt.cards(G, sm, RuinsArt.SMOKE, {"rise": 24.0, "life": 11.0, "spread": 1.6, "wind": Vector2(11.0, 5.0), "grow": 3.4}, 2, S), RuinsArt.cards(G, fl, RuinsArt.FLAME, {}, 3, S)]
	_fl.resize(RuinsArt.FIRES)
	var roof := PackedVector4Array(); var ry := PackedFloat32Array()
	for q: Array in PARTS: roof.push_back(Vector4(DX0, q[0], DX1, q[1])); ry.push_back(DECK)
	for q in roofs: roof.push_back(q); ry.push_back(3.4)
	roof.resize(10); ry.resize(10)
	_rain = RuinsArt.air(500 if ph else 1500, {"roof": roof, "roof_y": ry}, false, 5); _rain.name = "Rain"; G.add_child(_rain)
	var sp := RuinsArt.air(60 if ph else 170, {"box": Vector3(38, 16, 38), "vel": Vector3(2.4, 0.7, 1.1), "wide": 0.022, "col": Color(1.0, 0.36, 0.08, 1.0), "swirl": 0.7}, true, 6); sp.name = "Sparks"; G.add_child(sp)

## where the wooden crates stand: behind what is left to hide behind, up on the highway, in the low shell
const CRATES := [[-18.0, 11.5, 0], [-35.2, 25.6, 0], [23.4, 13.0, 0], [31.5, 31.6, 0], [-25.0, -27.2, 0], [27.4, -30.6, 0], [-17.4, 36.6, 0], [35.4, 1.2, 0], [-39.0, -23.8, 0], [37.6, -23.8, 0], [-48.4, 10.6, 1], [-53.2, -30.0, 1], [-48.4, -53.6, 1], [47.0, 9.2, 0], [53.2, 28.0, 0], [9.4, 49.0, 0], [-8.6, 49.4, 0], [-52.4, -41.6, 0], [12.8, -24.0, 0], [-14.6, 2.6, 0],
	[48.4, -43.4, 0], [55.4, 52.6, 0], [-20.0, -50.0, 0], [19.0, -53.6, 0], [-27.0, 56.4, 0], [28.0, 56.4, 0], [-80.0, -56.6, 0], [-78.8, 41.0, 0], [-44.6, -79.6, 0], [22.4, -80.0, 0], [79.8, -53.0, 0], [80.0, 17.0, 0], [-44.0, 79.4, 0], [23.6, 80.0, 0], [-60.6, 27.6, 0], [66.4, 66.0, 0], [-79.4, -17.0, 0], [79.6, 42.0, 0]]
func _crates() -> void:
	var list := CRATES.duplicate(); var i := [0]
	world._place_crates(G, list.size(), func() -> Array: var q: Array = list[i[0] % list.size()]; i[0] += 1; return [q[0], q[1], DECK if q[2] else 0.0], func(_x: float, _z: float, _y: float) -> bool: return i[0] <= list.size(), true)

## the giant at the crossing, a heap of the dead till you come (Colossus), and those of them that stand about him
func populate(put: Callable, B: Dictionary) -> void:
	var o := B.duplicate(); o.boss = true; o.yaw = 0.0; var e: Enemies.Foe = put.call(B.type, {"x": HEAP.x, "z": HEAP.y}, o)
	if e != null: e.big.join(self)
const HEAP := Vector2(0.0, 2.0)

# ---------------- what he breaks ----------------
var _rubble: Array = []; var _falling: Array = []; var _holes: Array = []; var _hole_mesh: Array = []; var _lump_mesh: Array = []   # (the shapes, made as the city is; what is coming down; the holes his fists have left)
var broken := 0
func _breakage() -> void:
	var r2 := RandomNumberGenerator.new(); r2.seed = 2230
	for i in 2: var k := ArtKit.new(); RuinsArt.heap(k, 0, 0, 2.7, 0.62, r2, 34, 0.0, 0.62); _rubble.push_back(k.mesh())
	for i in 3: var k := ArtKit.new(); RuinsArt.crater(k, r2, 1.7); _hole_mesh.push_back(k.mesh())
	for i in 2: var k := ArtKit.new(); RuinsArt.lump(k, r2); _lump_mesh.push_back(k.mesh())
func piece(m: ArrayMesh, at: Vector3, yaw := 0.0, sc := 1.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); mi.mesh = m; mi.material_override = RuinsArt.mat(true); mi.position = at; mi.rotation.y = yaw; mi.scale = Vector3.ONE * sc; G.add_child(mi); MoonShadow.caster(mi); return mi
func _open(t: Thing) -> void:
	var a := Vector2(INF, INF); var b := Vector2(-INF, -INF)
	for q: Phys.Box in t.boxes: Phys.remove_collider(q); a = a.min(Vector2(q.minx, q.minz)); b = b.max(Vector2(q.maxx, q.maxz))
	t.boxes = []
	if a.x < b.x: Phys.nav_patch(a.x, a.y, b.x, b.y); _paths_patch(a, b)
	if t.fire >= 0: (fires[t.fire] as Array)[3] = 0.0; _fire_out(t.fire)
var _out := PackedVector3Array()   # (the fires that have gone out with the car they burned in: x, z, how wide)
func _fire_out(i: int) -> void:
	_out.push_back(Vector3(fires[i][0], fires[i][2], 1.9)); var l := _out.duplicate(); l.resize(8)
	for m: ShaderMaterial in world.fire_mats: m.set_shader_parameter("spent", l)
## a wall left to hide behind (or a bus) struck by him, or trodden on: down it goes the way `dir` has it, and lies there
func smash(t: Thing, dir := Vector3.ZERO) -> bool:
	if t.gone: return false
	t.gone = true; broken += 1; _open(t); var d := Vector3(dir.x, 0, dir.z); _tell(covers.find(t), dir)
	if t.flat != null: _flatten(t); return true
	_falling.push_back([t.node, 0.0, (d.normalized() if d.length() > 0.1 else Basis(Vector3.UP, t.yaw).z), t.node.transform])
	var rb := piece(_rubble[broken % _rubble.size()], t.at + Vector3(0, -0.5, 0), t.yaw, t.r / 2.6); _falling.push_back([rb, 0.0, Vector3.ZERO, rb.transform]); _dust(t.at, t.r, 16); Snd.play("cl_debris", 1.0, t.at)
	if fx != null: fx.chunks(t.at + Vector3(0, 1.4, 0), 9, 0.34, "stone")
	return true
## a car trodden flat (or a bus)
func crush(t: Thing) -> bool:
	if t.gone: return false
	t.gone = true; broken += 1; _open(t); _flatten(t); _tell(1000 + wrecks.find(t), Vector3.ZERO); return true
func _flatten(t: Thing) -> void:
	t.node.mesh = t.flat; _dust(t.at, t.r * 0.7, 6); Snd.play("cl_car", 1.0, t.at)
	if fx != null: fx.sparks(t.at + Vector3(0, 0.7, 0), 14, [1.0, 0.7, 0.35], 5.0); fx.chunks(t.at + Vector3(0, 0.8, 0), 8, 0.2, "metal")
## (협동, CrewGiant) which it was, to the others; and as told
func _tell(i: int, dir: Vector3) -> void:
	if enemies != null and enemies.colossus != null: enemies.colossus._say(["broke", i, dir])
func broke(i: int, dir: Vector3) -> void:
	if i >= 1000 and i - 1000 < wrecks.size(): crush(wrecks[i - 1000])
	elif i >= 0 and i < covers.size(): smash(covers[i], dir)
## everything of his within r of a blow of his
func break_at(at: Vector3, r: float, dir := Vector3.ZERO) -> int:
	var k := 0
	if enemies != null and enemies.colossus != null and enemies.colossus.led: return 0   # (협동: what has gone on the host's copy goes here: broke)
	for t in covers:
		if not t.gone and Vector2(t.at.x - at.x, t.at.z - at.z).length() < r + t.r * 0.62 and smash(t, dir if dir != Vector3.ZERO else t.at - at): k += 1
	for t in wrecks:
		if not t.gone and at.y < 4.0 and Vector2(t.at.x - at.x, t.at.z - at.z).length() < r + 1.1 and crush(t): k += 1
	return k
## a car he takes up: out of the way, its node his to carry
func take(t: Thing) -> MeshInstance3D: t.gone = true; _open(t); return t.node
## the hole a blow of his leaves (the oldest goes when there are too many)
func hole(at: Vector3, r: float) -> void:
	if _hole_mesh.is_empty(): return
	_holes.push_back(piece(_hole_mesh[broken % 3], at, randf_like(at) * TAU, r / 1.7)); broken += 1
	if _holes.size() > 14: (_holes.pop_front() as Node).queue_free()
static func randf_like(p: Vector3) -> float: return fposmod(p.x * 12.9898 + p.z * 78.233, 1.0)
func lump() -> MeshInstance3D: return piece(_lump_mesh[broken % 2], Vector3(0, -20, 0))
func _dust(at: Vector3, r: float, n: int) -> void:
	if fx == null: return
	for i in n: var a := TAU * i / n; var o := Vector3(cos(a), 0.0, sin(a)); fx.dust(at + o * r * 0.6 + Vector3(0, 0.5, 0), o * (1.6 + r * 0.5) + Vector3(0, 1.1, 0), 2.2, 1.2, 3.6 + r * 0.4, Color(0.34, 0.335, 0.32, 0.42), a * 3.0)
func _come_down(dt: float) -> void:
	for i in range(_falling.size() - 1, -1, -1):
		var f: Array = _falling[i]; f[1] += dt; var nd: Node3D = f[0]; var t: float = f[1]; var x: Transform3D = f[3]
		if not is_instance_valid(nd): _falling.remove_at(i); continue
		if f[2] == Vector3.ZERO:   # (the heap it leaves comes up through the dust)
			nd.position.y = x.origin.y + 0.5 * smoothstep(0.1, 0.55, t)
			if t > 0.6: _falling.remove_at(i)
			continue
		var k := minf(1.0, t / 0.62); var ax := Vector3.UP.cross(f[2]).normalized(); nd.transform = Transform3D(Basis(ax, k * k * 1.35) * x.basis, x.origin + (f[2] as Vector3) * (k * 0.5) - Vector3(0, k * k * 0.35 + maxf(0.0, t - 0.62) * 2.2, 0))
		if t > 1.5: nd.visible = false; _falling.remove_at(i)

# ---------------- ways ----------------
var _his: AStarGrid2D = null; var _theirs: AStarGrid2D = null   # (his, 2 m a square, round only what he cannot break; the dead's, 1 m)
const HX := -92.0; const HZ := -92.0; const HNX := 92; const HNZ := 92
func _paths() -> void:
	_his = AStarGrid2D.new(); _his.region = Rect2i(0, 0, HNX, HNZ); _his.cell_size = Vector2(2, 2); _his.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES; _his.update()
	var stop := func(x0: float, z0: float, x1: float, z1: float, m: float) -> void:   # (m: how far his middle keeps from it)
		for i in range(maxi(0, ceili((x0 - m - HX - 1.0) * 0.5)), mini(HNX - 1, floori((x1 + m - HX - 1.0) * 0.5)) + 1):
			for j in range(maxi(0, ceili((z0 - m - HZ - 1.0) * 0.5)), mini(HNZ - 1, floori((z1 + m - HZ - 1.0) * 0.5)) + 1): _his.set_point_solid(Vector2i(i, j), true)
	for q: Array in plan:
		match str(q[4]):
			"deck", "ramp", "open": stop.call(q[0], q[1], q[2], q[3], 3.59)
			"tank", "heap": stop.call(q[0], q[1], q[2], q[3], 2.3)
			"pier": stop.call(q[0], q[1], q[2], q[3], 3.0)
	for q: Array in posts:   # (what is waist high he steps over: the army's line does not hold him)
		if q[2] < 0.5: stop.call(q[0] - q[2], q[1] - q[2], q[0] + q[2], q[1] + q[2], 2.1)
	for q: Array in [[HX, HZ, ROAM.position.x, -HZ], [ROAM.end.x, HZ, -HX, -HZ], [HX, HZ, -HX, ROAM.position.y], [HX, ROAM.end.y, -HX, -HZ]]: stop.call(q[0], q[1], q[2], q[3], 0.0)
	_theirs = AStarGrid2D.new(); _theirs.region = Rect2i(0, 0, Phys.nav_n, Phys.nav_n); _theirs.cell_size = Vector2(Phys.nav_cs, Phys.nav_cs); _theirs.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES; _theirs.update()
	for j in Phys.nav_n:
		for i in Phys.nav_n:
			if Phys.nav_blocked[j * Phys.nav_n + i]: _theirs.set_point_solid(Vector2i(i, j), true)
func _paths_patch(a: Vector2, b: Vector2) -> void:
	if _theirs == null: return
	for j in range(Phys.nav_i(a.y - 1.5), Phys.nav_i(b.y + 1.5) + 1):
		for i in range(Phys.nav_i(a.x - 1.5), Phys.nav_i(b.x + 1.5) + 1): _theirs.set_point_solid(Vector2i(i, j), Phys.nav_blocked[j * Phys.nav_n + i] != 0)
static func _cell(p: Vector3) -> Vector2i: return Vector2i(clampi(floori((p.x - HX) * 0.5), 0, HNX - 1), clampi(floori((p.z - HZ) * 0.5), 0, HNZ - 1))
## whether he can stand there; whether the straight way from there to there is free for him
func free_for_him(p: Vector3) -> bool: return p.x >= HX and p.z >= HZ and p.x < HX + HNX * 2.0 and p.z < HZ + HNZ * 2.0 and not _his.is_point_solid(_cell(p))   # (off the edge of his squares there is no going: he had charged on under the highway)
func straight(a: Vector3, b: Vector3) -> bool:
	var n := int(ceilf(Vector2(b.x - a.x, b.z - a.z).length()))
	for i in n + 1:
		if not free_for_him(a.lerp(b, float(i) / maxf(1.0, n))): return false
	return true
static func _mid(c: Vector2i) -> Vector3: return Vector3(HX + c.x * 2.0 + 1.0, 0.0, HZ + c.y * 2.0 + 1.0)
## the open square nearest to there (looked for in rings about it, a wider one only while it could hold a nearer)
func _near_open(c: Vector2i) -> Vector2i:
	if not _his.is_point_solid(c): return c
	var best := c; var bd := 1e9
	for r in range(1, HNX):
		if float(r * r) >= bd: break
		for k in range(-r, r + 1):
			for q: Vector2i in [Vector2i(k, -r), Vector2i(k, r), Vector2i(-r, k), Vector2i(r, k)]:
				var p := c + q; var d := float(q.length_squared())
				if d < bd and _his.is_in_boundsv(p) and not _his.is_point_solid(p): bd = d; best = p
	return best
## where he heads next on his way from a to b: b itself if nothing is in between, or as far along the way round as he sees
func way(a: Vector3, b: Vector3) -> Vector3:
	var ca := _cell(a); var cb := _near_open(_cell(b)); var end := b if cb == _cell(b) else _mid(cb)
	if _his.is_point_solid(ca): return _mid(_near_open(ca))
	if straight(a, end): return end
	var l: Array[Vector2i] = _his.get_id_path(ca, cb, true)
	if l.size() < 2: return a
	var out := _mid(l[1])
	for i in range(2, mini(l.size(), 12)):
		if not straight(a, _mid(l[i])): break
		out = _mid(l[i])
	return out
## the square of theirs there, or the open one nearest to it (a way to one in a wall had them look through the whole city for it); -1: none near
func _their_open(p: Vector3) -> Vector2i:
	var n := Phys.nav_n - 1; var c0 := Vector2i(clampi(Phys.nav_i(p.x), 0, n), clampi(Phys.nav_i(p.z), 0, n))
	if not _theirs.is_point_solid(c0): return c0
	var best := Vector2i(-1, -1); var bd := 1e9
	for r in range(1, 9):
		if float(r * r) >= bd: break
		for k in range(-r, r + 1):
			for q: Vector2i in [Vector2i(k, -r), Vector2i(k, r), Vector2i(-r, k), Vector2i(r, k)]:
				var c := c0 + q; var d := float(q.length_squared())
				if d < bd and _theirs.is_in_boundsv(c) and not _theirs.is_point_solid(c): bd = d; best = c
	return best
## the way for one of the dead from a to b, square by square (empty: none)
func trail(a: Vector3, b: Vector3) -> PackedVector2Array:
	var out := PackedVector2Array(); var ca := _their_open(a); var cb := _their_open(b)
	if ca.x < 0 or cb.x < 0: return out
	for c: Vector2i in _theirs.get_id_path(ca, cb, true): out.push_back(Vector2((c.x + 0.5) * Phys.nav_cs - Phys.nav_off, (c.y + 0.5) * Phys.nav_cs - Phys.nav_off))
	return out

# ---------------- as it goes ----------------
func update(dt: float) -> void:
	_t += dt; _come_down(dt); var d := _piece(player.pos) if player != null else -1
	if d != up_there:   # up onto the highway, or down off it: the way after you is another
		var was := up_there; up_there = d
		for i: int in [was, d]:
			if i >= 0: var q: Array = PARTS[i]; Phys.nav_patch(DX0 - 1.0, minf(q[0], q[2]) - 1.0, DX1 + 1.0, maxf(q[1], q[2]) + 1.0)
	show_weather(dt)

## while a cut scene looks on from xf (the way in, his name): the storm goes on, and he with what he is at. Where to look at him
func scene(dt: float, xf: Transform3D) -> Vector3:
	_t += dt; _come_down(dt); show_weather(dt)
	return enemies.colossus.scene(dt, xf) if enemies != null and enemies.colossus != null else Vector3(HEAP.x, 4.0, HEAP.y)

## the fires' light on what stands round, the lightning, his dark in the wet road (also while a cutscene plays)
func show_weather(dt: float) -> void:
	var p := player.pos if player != null else START; var order: Array = range(fires.size()); order.sort_custom(func(a: int, b: int) -> bool: return Vector2(fires[a][0] - p.x, fires[a][2] - p.z).length_squared() < Vector2(fires[b][0] - p.x, fires[b][2] - p.z).length_squared())
	var lit := {}
	for l: OmniLight3D in world.lights:
		if l.get_meta("on", false): lit[Vector2i(roundi(l.position.x), roundi(l.position.z))] = true
	for i in RuinsArt.FIRES:   # (the nearest fires' light is the game's own lamps'; the others' is worked out by the shaders)
		if i >= order.size(): _fl[i] = Vector4.ZERO; continue
		var f: Array = fires[order[i]]; var w := 0.0 if lit.has(Vector2i(roundi(f[0]), roundi(f[2]))) else 1.0
		_fl[i] = Vector4(f[0], float(f[1]) + 0.7, f[2], w * float(f[3]) * 0.55 * smoothstep(0.0, 0.2, w + 0.001))
	if body != null: _light_him()
	RuinsArt.fires(_fl, 0.86 + 0.09 * sin(_t * 12.0) + 0.05 * sin(_t * 31.0)); ground_mat.set_shader_parameter("giant", giant)
	Snd.hum(3, "cl_rain", 0.8, Snd.listener)   # (all round you: a voice that is gone by itself once this is not asked for: Snd.hum)
	_storm -= dt
	if _storm <= 0.0: _storm = randf_range(9.0, 19.0); strike(Vector3(randf_range(-1.0, 1.0), 0.32, randf_range(-1.0, 0.4)).normalized(), randf_range(0.5, 1.0))
	if _flash > 0.0:
		_flash = maxf(0.0, _flash - dt); var k := _flick(_flash); RuinsArt.lightning(_fdir, k * 0.75); world.moon.light_energy = _moon0 + k * 1.5
		if bolt != null and is_instance_valid(bolt): bolt.visible = k > 0.35 and _bolt_t > 0.0
		_bolt_t -= dt
	if _thunder > 0.0:
		_thunder -= dt
		if _thunder <= 0.0: Snd.play("cl_thunder2" if _close else "cl_thunder1", 0.65 if _close else randf_range(0.55, 1.0), null, true)
## the three fires nearest him, on him (the game's lamps leave him alone: he would be all orange)
func _light_him() -> void:
	var best: Array = []
	for q: Array in fires: var v := Vector4(q[0], float(q[1]) + 0.7, q[2], float(q[3]) * 0.55); if v.w > 0.0: best.push_back([Vector2(v.x - giant.x, v.z - giant.y).length_squared() / v.w, v])
	best.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0]); var out := PackedVector4Array(); var f := 0.86 + 0.09 * sin(_t * 12.0) + 0.05 * sin(_t * 31.0)
	for i in 3: var v: Vector4 = best[i][1] if i < best.size() else Vector4.ZERO; out.push_back(Vector4(v.x, v.y + 0.6, v.z, v.w * 1.5 * f))
	for k: String in body.mats: var m: ShaderMaterial = body.mats[k]; m.set_shader_parameter("blaze", out); m.set_shader_parameter("moon_way", world.moon.global_basis.z)
static func _flick(t: float) -> float: var q := 0.62 - t; return clampf((1.0 - q / 0.62) * (0.35 + 0.65 * absf(sin(q * 34.0))) * (1.0 if q > 0.06 else q / 0.06), 0.0, 1.0)
## lightning over the city there (near: right behind it, with its bolt), its thunder after it
func strike(dir: Vector3, k := 1.0, near := false) -> void:
	_fdir = dir; _close = near; _flash = 0.62 * clampf(k, 0.6, 1.0); _thunder = 0.12 if near else randf_range(0.7, 2.4); _bolt_t = 0.3
	if near or k > 0.8: _make_bolt(dir)
static var _bolt_m: Material = null
static func _bolt_mat() -> Material:
	if _bolt_m == null: _bolt_m = Gfx.backdrop(Gfx.unlit(Color(0.86, 0.93, 1.0), false))
	return _bolt_m
## what is drawn here only as it happens, to be made ready behind the briefing (Rehearsal): the bolt
func first() -> Array:
	var k := ArtKit.new(); k.paint(Color.WHITE); k.tube(PackedVector3Array([Vector3.ZERO, Vector3.DOWN, Vector3(0.5, -2, 0)]), 0.16, 3, false); return [[k.mesh(), _bolt_mat()]]
func _make_bolt(dir: Vector3) -> void:
	if bolt != null and is_instance_valid(bolt): bolt.queue_free()
	var k := ArtKit.new(); k.paint(Color.WHITE); var p := Vector3(dir.x, 0, dir.z).normalized() * 190.0 + Vector3(0, 130, 0); var path := PackedVector3Array([p])
	while p.y > 2.0 and path.size() < 40:
		p += Vector3(randf_range(-6, 6), randf_range(-9, -4), randf_range(-6, 6)); path.push_back(p)
		if randf() < 0.2:
			var b := p; var side := PackedVector3Array([b])
			for i in 5: b += Vector3(randf_range(-7, 7), randf_range(-7, -2), randf_range(-7, 7)); side.push_back(b)
			k.tube(side, 0.16, 3, false)
	k.tube(path, 0.42, 4, false); bolt = MeshInstance3D.new(); bolt.mesh = k.mesh(); bolt.material_override = _bolt_mat(); bolt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; bolt.visible = false; G.add_child(bolt)
