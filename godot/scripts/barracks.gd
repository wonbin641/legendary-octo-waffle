class_name Barracks
extends RefCounted
## Stage 8-2, the 내무반 (1.117.0, the owner's: "내무반엔 주인공과 다른 군인들이 사는곳임"): one long room of a barracks. A row of
## boards to sleep on down either side, a locker over each place, the rifles in their rack, a television, a stove; nineteen of
## stage 8's soldiers (Soldiers) sit, sleep, read and polish their boots, and one place is the 주인공's own. Nobody fights here:
## come near someone and he says something (E, or a tap on 말 걸기: the next of what he has to say). What they say is in
## data/barracks.json, drawn in the body font (it has every letter).
## The world: x across the room, z along it, the way in from the yard in the south (z 16), the television in the north.

const W := 7.5; const D := 16.0; const TALL := 3.3
const BED_IN := 3.0; const BED_OUT := 6.9; const BED_H := 0.45; const PLACE := 3.2      # the boards: from here to there, so high; one man's length of them
const MINE := Vector2(-6.0, -0.8)                                                         # the 주인공's place
const NEAR := 2.3; const HEAR := 6.5; const SAY_T := 4.2

class Man:
	var who: Dictionary; var lines: Array; var h: Hero; var do := "sit"; var at := Vector3.ZERO; var yaw := 0.0; var tag: Label3D; var said := 0; var talk := 0.0; var rest := 0.0; var clock := 0.0; var look := 0.0; var thing: Node3D = null; var meshes := []; var bed := Transform3D.IDENTITY; var tick := 0

var world: World; var G: Node3D; var R := RandomNumberGenerator.new()
var player: Player = null; var game = null; var enemies: Enemies = null
var men: Array[Man] = []; var kits := {}; var t := 0.0; var near: Man = null; var _hinted := false; var tv: ShaderMaterial; var fans: Array = []; var hand: Node3D
static var _people: Array = []

func kit(n: String) -> ArtKit:
	if not kits.has(n): kits[n] = ArtKit.new()
	return kits[n]
func block(x0: float, y0: float, z0: float, x1: float, y1: float, z1: float, stands := false, kind := "wood") -> void: var b := Phys.add_collider(x0, y0, z0, x1, y1, z1, kind); b.step = stands
## (협동, 1.118.0: between any two stages, where nobody has heard of stage 8's war yet)
const OF_WAR := ["평양", "주석궁", "옥좌"]
static func lines_of(p: Dictionary) -> Array:
	return p.lines if not Coop.on() else (p.lines as Array).filter(func(l: String) -> bool: return not OF_WAR.any(func(w: String) -> bool: return l.contains(w)))
static func people() -> Array:
	if _people.is_empty(): _people = JSON.parse_string(FileAccess.get_file_as_string("res://data/barracks.json"))
	return _people

const TV := """
shader_type spatial;
render_mode unshaded;
%s
void fragment() {
	float t = TIME; float s = floor(t / 5.0); vec2 p = UV; vec3 c = mix(vec3(0.02, 0.10, 0.28), vec3(0.10, 0.32, 0.62), p.y);
	float m = mod(s, 3.0);
	if (m < 1.0) { float g = step(0.55, p.y); c = mix(c, vec3(0.06, 0.30, 0.09), g); for (int i = 0; i < 7; i++) { vec2 q = vec2(fract(float(i) * 0.37 + sin(t * 0.7 + float(i)) * 0.12), 0.62 + 0.05 * float(i)); c = mix(c, i %% 2 == 0 ? vec3(0.8, 0.05, 0.05) : vec3(0.9), 1.0 - smoothstep(0.012, 0.02, length((p - q) * vec2(1.7, 0.7)))); } }
	else if (m < 2.0) { float d = length((p - vec2(0.32, 0.5)) * vec2(1.7, 1.0)); c = mix(c, vec3(0.75, 0.52, 0.38), 1.0 - smoothstep(0.17, 0.18, d)); c = mix(c, vec3(0.05), step(0.62, p.y) * step(abs(p.x - 0.32), 0.2)); c = mix(c, vec3(0.6, 0.05, 0.05), step(0.82, p.y)); }
	else { float b = step(fract(p.x * 9.0), 0.7) * step(1.0 - (0.2 + 0.6 * fract(sin(floor(p.x * 9.0) * 12.9 + floor(t * 3.0)) * 43758.5)), p.y); c = mix(c * 0.4, vec3(1.0, 0.42, 0.06), b); }
	c *= 0.9 + 0.1 * sin(p.y * 380.0); ALBEDO = albedo_of(c * 1.3);
}
"""

func build(w: World, group: Node3D, S: Dictionary) -> void:
	world = w; G = group; R.seed = int(S.seed); Phys.set_world_size(20.0); Phys.set_nav(40, 1.0)
	_outside(); _shell(); _beds(); _things()
	var into := PalaceArt.mat(true); into.set_shader_parameter("pscale", 1.6); into.set_shader_parameter("tint", Vector3(1.0, 0.96, 0.88)); into.set_shader_parameter("amb_k", 0.52); into.set_shader_parameter("env_k", 0.4)
	var out := PalaceArt.mat(false); out.set_shader_parameter("pscale", 1.0)
	for n: String in kits: if not (kits[n] as ArtKit).is_empty(): (kits[n] as ArtKit).node(out if n.begins_with("out") else into, G, "Barracks_" + n)
	kits.clear(); Phys.index_colliders(); Phys.build_nav()
	w.start = {"x": 0.0, "z": 14.2, "yaw": 0.0}; w.spawns.clear()
	for z: float in [-12.0, -4.0, 4.0, 12.0]: w.lamps.push_back({"x": 0.0, "y": 2.9, "z": z})

func _outside() -> void:
	var k := kit("out"); k.paint(Color("b39a74"), 0.0, 0.95, ArtKit.CLOTH); k.quad(Vector3(-260, -0.5, 260), Vector3(260, -0.5, 260), Vector3(260, -0.5, -260), Vector3(-260, -0.5, -260), Vector3.UP)
	for i in 34:   # the hills, green, with pines along them
		var a := TAU * i / 34.0; k.paint(Color("5d7a4a").lerp(Color("7b8f62"), R.randf()), 0.0, 1.0, ArtKit.CLOTH); k.at(Vector3(cos(a) * 225, -14, sin(a) * 225)); k.ball(Vector3.ZERO, Vector3(R.randf_range(38, 60), R.randf_range(28, 58), R.randf_range(38, 55)), 12, 7); k.pop()
	for i in 70: var a := R.randf() * TAU; var r := R.randf_range(48, 130); k.at(Vector3(cos(a) * r, -0.5, sin(a) * r)); PalaceArt.pine(k, R.randf_range(5, 10)); k.pop()
	for s: float in [-1.0, 1.0]:   # the yard's goals, a wall, the next barracks
		k.paint(Color("f2f2ee"), 0.2, 0.5)
		for z: float in [-9.0, 9.0]:
			for q: float in [-3.0, 3.0]: k.slab(s * 26.0 - 0.06, -0.5, z + q - 0.06, s * 26.0 + 0.06, 1.9, z + q + 0.06)
			k.slab(s * 26.0 - 0.06, 1.8, z - 3.0, s * 26.0 + 0.06, 1.92, z + 3.0, true)
		k.paint(Color("b9b39c"), 0.0, 0.9); k.slab(s * 42 - 3, -0.5, -22, s * 42 + 3, 5.6, 22); k.paint(Color("4d6a50"), 0.0, 0.7); k.slab(s * 42 - 3.6, 5.6, -22.6, s * 42 + 3.6, 6.1, 22.6, true)
		for i in 9: k.paint(Color("26333c"), 0.1, 0.15); k.slab(s * 39 - 0.05, 1.0 if i % 2 else 3.4, -20.0 + i * 4.6, s * 39 + 0.05, 2.4 if i % 2 else 4.8, -17.6 + i * 4.6, true)
	k.paint(Color("dfe3e6"), 0.6, 0.3); k.at(Vector3(-20, -0.5, -4)); k.cyl(0.09, 0.05, 12, 8); k.pop()
	var f := PalaceArt.flag(G, Vector3(-18.4, 10.4, -4), 3.0); (f.mesh as PlaneMesh).size = Vector2(3, 2); f.material_override = KoreaArt.south_flag()

const WINDOWS := [-11.2, -4.8, 1.6, 8.0]     # their middles along the room (2.6 m wide, from 1.95 m up)
func _shell() -> void:
	var k := kit("shell"); k.paint(Color("a98f6a"), 0.0, 0.28, PalaceArt.PLANK)
	for i in 15: k.paint(Color("a88c64").darkened(0.05 * (i % 3)), 0.0, 0.26, PalaceArt.PLANK); k.quad(Vector3(-W + i, 0, D), Vector3(-W + i + 0.985, 0, D), Vector3(-W + i + 0.985, 0, -D), Vector3(-W + i, 0, -D), Vector3.UP)
	k.paint(Color("4a3d2c"), 0.0, 0.8); k.quad(Vector3(-W, -0.01, D), Vector3(W, -0.01, D), Vector3(W, -0.01, -D), Vector3(-W, -0.01, -D), Vector3.UP)
	k.paint(Color("e9e6da"), 0.0, 0.9); k.quad(Vector3(-W, TALL, -D), Vector3(W, TALL, -D), Vector3(W, TALL, D), Vector3(-W, TALL, D), Vector3.DOWN); block(-W, TALL, -D, W, TALL + 0.3, D)
	k.paint(Color("c9c5b6"), 0.0, 0.9)
	for i in 12: k.slab(-W, TALL - 0.015, -D + i * 2.7 + 1.0, W, TALL + 0.01, -D + i * 2.7 + 1.03, true)
	# the side walls: green below, cream above, the windows between
	for s: float in [-1.0, 1.0]:
		var x0 := s * W; var x1 := s * (W + 0.25); var a := minf(x0, x1); var b := maxf(x0, x1); block(a, 0, -D, b, TALL, D, false, "concrete"); k.paint(Color("7f9275"), 0.0, 0.7); k.slab(a, 0, -D, b, 1.2, D); k.paint(Color("ece6d2"), 0.0, 0.85); k.slab(a, 1.2, -D, b, 1.95, D); k.slab(a, 3.0, -D, b, TALL, D, true)
		var z := -D
		for c: float in WINDOWS + [D + 1.3]: k.paint(Color("ece6d2"), 0.0, 0.85); k.slab(a, 1.95, z, b, 3.0, c - 1.3, true); z = c + 1.3
		for c: float in WINDOWS:
			k.paint(Color("e8e8e4"), 0.2, 0.4); var m := s * (W + 0.12)
			for q in 3: k.slab(m - 0.03, 1.95, c - 1.3 + q * 1.27, m + 0.03, 3.0, c - 1.24 + q * 1.27)
			for y: float in [1.95, 2.94]: k.slab(m - 0.03, y, c - 1.3, m + 0.03, y + 0.06, c + 1.3, true)
			var g := MeshInstance3D.new(); var qm := QuadMesh.new(); qm.size = Vector2(2.6, 1.05); g.mesh = qm; g.material_override = RaceArt.glass(Color(0.82, 0.92, 1.0, 0.07)); g.position = Vector3(m, 2.475, c); g.rotation.y = -s * PI * 0.5; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; G.add_child(g)
			k.paint(Color("d8cfa8"), 0.0, 0.9, ArtKit.CLOTH)   # curtains, tied back
			for q: float in [-1.0, 1.0]:
				for j in 4: k.at(Vector3(s * (W - 0.06), 0, c + q * (1.36 - j * 0.09))); k.tube(PackedVector3Array([Vector3(0, 3.05, 0), Vector3(0, 2.5, 0), Vector3(0, 1.9, q * 0.03)]), [0.05, 0.045, 0.06], 6); k.pop()
	# the end walls; a door in each
	for s: float in [-1.0, 1.0]:
		var a := minf(s * D, s * (D + 0.25)); var b := maxf(s * D, s * (D + 0.25)); block(-W, 0, a, W, TALL, b, false, "concrete")
		var c := 0.0 if s > 0.0 else 5.2; k.paint(Color("7f9275"), 0.0, 0.7); k.slab(-W, 0, a, c - 0.9, 1.2, b); k.slab(c + 0.9, 0, a, W, 1.2, b); k.paint(Color("ece6d2"), 0.0, 0.85); k.slab(-W, 1.2, a, c - 0.9, TALL, b); k.slab(c + 0.9, 1.2, a, W, TALL, b); k.slab(c - 0.9, 2.3, a, c + 0.9, TALL, b, true)
		k.paint(Color("6e8f86"), 0.0, 0.5); k.slab(c - 0.88, 0, s * (D + 0.05) - 0.03, c + 0.88, 2.28, s * (D + 0.05) + 0.03); k.paint(Color("3b4a47"), 0.0, 0.5)
		for q: float in [-0.44, 0.44]: k.slab(c + q - 0.3, 1.3, s * (D + 0.01) - 0.03, c + q + 0.3, 2.05, s * (D + 0.01) + 0.03, true); k.paint(Color("c8d6dc"), 0.0, 0.1); k.slab(c + q - 0.26, 1.34, s * (D - 0.005) - 0.03, c + q + 0.26, 2.01, s * (D - 0.005) + 0.03, true); k.paint(Color("3b4a47"), 0.0, 0.5)
		k.paint(Color("d8b24a"), 0.8, 0.3); for q: float in [-0.1, 0.1]: k.slab(c + q - 0.015, 0.95, s * (D - 0.06) - 0.02, c + q + 0.015, 1.2, s * (D - 0.06) + 0.02)
	for i in 4:   # strip lights and fans
		var z := -12.0 + i * 8.0
		for x: float in [-3.4, 3.4]: k.paint(Color("f4f4f0"), 0.0, 0.5); k.slab(x - 0.7, TALL - 0.08, z - 0.12, x + 0.7, TALL, z + 0.12, true); k.paint(Color("fffdf2"), 0.0, 0.4, ArtKit.PLAIN, 0, 0.45); for q: float in [-0.06, 0.06]: k.slab(x - 0.64, TALL - 0.12, z + q - 0.02, x + 0.64, TALL - 0.08, z + q + 0.02, true)
		if i % 2 == 0: continue
		var fk := ArtKit.new(); fk.paint(Color("d9d6cb"), 0.2, 0.5); fk.cyl(0.02, 0.02, 0.4, 6); fk.at(Vector3(0, -0.1, 0)); fk.cyl(0.12, 0.1, 0.12, 12); fk.pop()
		for j in 4: fk.push(Transform3D(Basis(Vector3.UP, j * PI * 0.5) * Basis(Vector3.RIGHT, 0.2), Vector3(0, -0.04, 0))); fk.rbox(Vector3(0.6, 0.012, 0.13), Vector3(0.44, 0, 0), 0.004, 1); fk.pop()
		var fm := fk.node(PalaceArt.mat(true), G, "Fan"); fm.position = Vector3(0, TALL - 0.4, z - 4.0); fans.push_back(fm)

func _beds() -> void:
	var k := kit("beds"); var shoes := kit("shoes"); var names := {}
	for p: Dictionary in people(): var q: Array = p.at; if absf(q[0]) > 3.0: names["%d,%d" % [signf(q[0]), roundi((float(q[1]) + 13.6) / PLACE)]] = Soldiers.of(0)[int(p.n)]
	for s: float in [-1.0, 1.0]:
		var a := minf(s * BED_IN, s * W); var b := maxf(s * BED_IN, s * W); block(a, 0, -D + 0.3, b, BED_H, D - 1.6, true)
		k.paint(Color("8a6a44"), 0.0, 0.4, PalaceArt.PLANK); k.slab(a, BED_H - 0.06, -D + 0.3, b, BED_H - 0.005, D - 1.6, true); k.slab(s * (BED_IN + 0.12) - 0.02, 0, -D + 0.3, s * (BED_IN + 0.12) + 0.02, BED_H - 0.05, D - 1.6); k.slab(a, 0, D - 1.64, b, BED_H - 0.05, D - 1.6)
		k.paint(Color("b9945f"), 0.0, 0.32, PalaceArt.PLANK)
		for i in 9: k.slab(minf(s * (BED_IN + i * 0.5), s * (BED_IN + i * 0.5 + 0.49)), BED_H - 0.01, -D + 0.3, maxf(s * (BED_IN + i * 0.5), s * (BED_IN + i * 0.5 + 0.49)), BED_H, D - 1.6)
		for i in 9:
			var z := -13.6 + i * PLACE; var mine := s < 0.0 and i == 4; var who: Dictionary = names.get("%d,%d" % [s, i], {}); var used := mine or not who.is_empty()
			_locker(k, s, z, used, mine); block(minf(s * 6.95, s * W), 0, z - 1.3, maxf(s * 6.95, s * W), 1.92, z + 1.3)
			if used:
				var l := Label3D.new(); l.text = "07  주인공" if mine else "%s  %s" % [who.rank, who.name]; l.font = load("res://fonts/ibmplexsanskr_IBMPlexSansKR-Bold.ttf"); l.font_size = 40; l.pixel_size = 0.0022; l.outline_size = 0; l.modulate = Color("ffcf5a") if mine else Color("f2efe4"); l.position = Vector3(s * 6.925, 1.79, z); l.rotation.y = -s * PI * 0.5; G.add_child(l)
			# his bedding folded at the wall, or (one asleep: _put_man) laid out; his boots and slippers under the edge
			var asleep := false
			for p: Dictionary in people(): if p.do == "sleep" and signf(p.at[0]) == s and absf(float(p.at[1]) - z) < 0.5: asleep = true
			if used and not asleep:
				var c := Vector3(s * 6.42, BED_H, z + 0.72)
				k.paint(Color("5c6748"), 0.0, 0.95, ArtKit.CLOTH); k.rbox(Vector3(0.72, 0.16, 0.62), c + Vector3(0, 0.08, 0), 0.05); k.paint(Color("6e7a55"), 0.0, 0.95, ArtKit.CLOTH); k.rbox(Vector3(0.70, 0.13, 0.60), c + Vector3(0, 0.225, 0), 0.05); k.rbox(Vector3(0.69, 0.12, 0.59), c + Vector3(0, 0.35, 0), 0.05); k.paint(Color("e4e0d2"), 0.0, 0.95, ArtKit.CLOTH); k.rbox(Vector3(0.5, 0.12, 0.34), c + Vector3(0, 0.47, 0), 0.055)
			if used: _boots(shoes, Vector3(s * (BED_IN - 0.02), 0, z - 0.95), s)
			if mine: _mine(k, z)

## a 관물대: open shelves over a cupboard; folded uniforms, a helmet, a wash kit; the doors under it
func _locker(k: ArtKit, s: float, z: float, used: bool, mine: bool) -> void:
	var x := func(d: float) -> float: return s * (W - d)
	var bx := func(d0: float, y0: float, z0: float, d1: float, y1: float, z1: float) -> void: k.slab(minf(x.call(d0), x.call(d1)), y0, z0, maxf(x.call(d0), x.call(d1)), y1, z1, true)
	k.paint(Color("c9b48c") if not mine else Color("d8b878"), 0.0, 0.45, PalaceArt.PLANK); bx.call(0.02, BED_H, z - 1.3, 0.05, 1.9, z + 1.3)
	for q: float in [-1.3, -0.02, 1.26]: bx.call(0.05, BED_H, z + q, 0.55, 1.9, z + q + 0.04)
	for y: float in [BED_H, 1.0, 1.42, 1.88]: bx.call(0.05, y, z - 1.3, 0.55, y + 0.03, z + 1.3)
	k.paint(Color("6b7a5c"), 0.0, 0.5); bx.call(0.55, 1.71, z - 0.45, 0.57, 1.87, z + 0.45)
	if not used: return
	for j in 5:   # uniforms and towels, folded square
		k.paint([Color("667050"), Color("5a6446"), Color("e6e2d6"), Color("56604a"), Color("a9b3ba")][j], 0.0, 0.95, ArtKit.CLOTH); var c := Vector3(x.call(0.3), 1.06 + j * 0.065, z - 0.75); k.rbox(Vector3(0.36, 0.06, 0.5), c, 0.022, 1)
	k.paint(Color("4e5840"), 0.0, 0.8, ArtKit.CLOTH); k.at(Vector3(x.call(0.3), 1.45, z - 0.7)); k.lathe(PackedVector2Array([Vector2(0.17, 0), Vector2(0.165, 0.07), Vector2(0.14, 0.15), Vector2(0.08, 0.2), Vector2(0.0, 0.215)]), 16); k.pop()
	for j in 3: k.paint([Color("7a1f24"), Color("2b4c7a"), Color("d8d0b8")][j], 0.0, 0.7); bx.call(0.2, 1.45, z + 0.12 + j * 0.055, 0.42, 1.66 + 0.02 * j, z + 0.165 + j * 0.055)
	k.paint(Color("4aa3c8"), 0.0, 0.3); k.at(Vector3(x.call(0.32), 1.03, z + 0.3)); k.cyl(0.05, 0.055, 0.11, 12); k.paint(Color("f0f0f0"), 0.0, 0.4); k.tube(PackedVector3Array([Vector3(0.01, 0.05, 0), Vector3(0.03, 0.2, 0.02)]), 0.008, 5); k.pop()
	k.paint(Color("8d8f86"), 0.3, 0.5); k.at(Vector3(x.call(0.3), 1.03, z + 0.75)); k.cyl(0.1, 0.1, 0.16, 14); k.pop(); k.paint(Color("667050"), 0.0, 0.95, ArtKit.CLOTH)
	for j in 3: k.rbox(Vector3(0.05, 0.42, 0.34), Vector3(x.call(0.3), 0.74, z + 0.25 + j * 0.3), 0.02, 1)
	k.paint(Color("50452f"), 0.0, 0.9, ArtKit.CLOTH); k.rbox(Vector3(0.36, 0.42, 0.6), Vector3(x.call(0.32), 0.71, z - 0.7), 0.1)

func _boots(k: ArtKit, p: Vector3, s: float) -> void:
	for q: float in [-0.09, 0.09]:
		k.at(p + Vector3(0, 0, q), Vector3(0, s * PI * 0.5, 0)); k.paint(Color("1d1a18"), 0.0, 0.3, ArtKit.LEATHER); k.rbox(Vector3(0.095, 0.09, 0.28), Vector3(0, 0.05, -0.05), 0.035); k.at(Vector3(0, 0.08, 0.05)); k.cyl(0.05, 0.056, 0.2, 10); k.pop(); k.paint(Color("0e0d0c"), 0.0, 0.8); k.rbox(Vector3(0.1, 0.025, 0.29), Vector3(0, 0.012, -0.05), 0.008, 1); k.pop()
	for q: float in [0.26, 0.38]: k.at(p + Vector3(0, 0.02, q), Vector3(0, s * PI * 0.5, 0)); k.paint(Color("3f6f9a"), 0.0, 0.7); k.rbox(Vector3(0.09, 0.03, 0.25), Vector3.ZERO, 0.014); k.rbox(Vector3(0.1, 0.05, 0.08), Vector3(0, 0.03, -0.04), 0.02); k.pop()

## the 주인공's: his bed made, his helmet and cap pistol by it, photographs, and a little robot like 응애
func _mine(k: ArtKit, z: float) -> void:
	k.paint(Color("5c6748"), 0.0, 0.95, ArtKit.CLOTH); k.rbox(Vector3(2.3, 0.09, 0.95), Vector3(-5.1, BED_H + 0.05, z - 0.4), 0.04); k.paint(Color("8c2f2a"), 0.0, 0.95, ArtKit.CLOTH); k.rbox(Vector3(1.0, 0.05, 0.97), Vector3(-4.5, BED_H + 0.115, z - 0.4), 0.02); k.paint(Color("f0ece0"), 0.0, 0.95, ArtKit.CLOTH); k.rbox(Vector3(0.42, 0.13, 0.66), Vector3(-6.0, BED_H + 0.15, z - 0.4), 0.06, 3)
	for i in 5:   # photographs pinned to his locker
		k.at(Vector3(-W + 0.075, 1.24 + 0.13 * (i % 2), z + 0.16 + i * 0.2), Vector3(0, PI * 0.5, 0.06 * (i % 3 - 1))); k.paint(Color("f6f4ee"), 0.0, 0.5); k.slab(-0.08, -0.06, 0, 0.08, 0.06, 0.004, true); k.paint([Color("3f7fb0"), Color("d27a3a"), Color("5b9a55"), Color("a34a78"), Color("e0b040")][i], 0.0, 0.5); k.slab(-0.068, -0.035, 0.003, 0.068, 0.05, 0.007, true); k.pop()
	k.at(Vector3(-6.2, BED_H + 0.02, z + 0.3), Vector3(0, 1.9, 0)); k.paint(Color("e6e8ea"), 0.1, 0.35); k.rbox(Vector3(0.2, 0.19, 0.15), Vector3(0, 0.15, 0), 0.05, 3); k.ball(Vector3(0, 0.36, 0), Vector3(0.13, 0.115, 0.12), 14, 10); k.paint(Color("14181c"), 0.0, 0.1); k.ball(Vector3(0, 0.36, 0.06), Vector3(0.1, 0.07, 0.07), 12, 8); k.paint(Color("55d8ff"), 0.0, 0.3, ArtKit.PLAIN, 0, 0.7)
	for q: float in [-0.04, 0.04]: k.ball(Vector3(q, 0.365, 0.122), Vector3(0.014, 0.022, 0.01), 8, 6)
	k.paint(Color("f08a2a"), 0.1, 0.35); for q: float in [-1.0, 1.0]: k.ball(Vector3(q * 0.13, 0.15, 0.02), Vector3(0.035, 0.07, 0.035), 8, 6); k.ball(Vector3(q * 0.055, 0.03, 0.03), Vector3(0.045, 0.035, 0.06), 8, 6)
	k.pop()

func _things() -> void:
	var k := kit("things")
	# north: the television on its shelf, the flag, a clock, the week's board
	k.paint(Color("5b4a34"), 0.0, 0.45, PalaceArt.PLANK); k.slab(-1.9, 0, -D + 0.02, 1.9, 0.62, -D + 0.5); block(-1.9, 0, -D, 1.9, 0.62, -D + 0.5); k.paint(Color("121416"), 0.2, 0.25); k.slab(-1.05, 0.72, -D + 0.1, 1.05, 1.96, -D + 0.18, true); k.slab(-0.3, 0.62, -D + 0.08, 0.3, 0.74, -D + 0.3)
	var sh := Shader.new(); sh.code = TV % Gfx.ALBEDO_GLSL; tv = ShaderMaterial.new(); tv.shader = sh; var q := QuadMesh.new(); q.size = Vector2(2.02, 1.16); var mi := MeshInstance3D.new(); mi.mesh = q; mi.material_override = tv; mi.position = Vector3(0, 1.34, -D + 0.19); G.add_child(mi)
	k.paint(Color("3a2e20"), 0.0, 0.4, PalaceArt.PLANK); k.slab(-0.62, 2.28, -D + 0.02, 0.62, 3.1, -D + 0.06, true); var f := PalaceArt.flag(G, Vector3(0, 2.69, -D + 0.10), 1.12); (f.mesh as PlaneMesh).size = Vector2(1.12, 0.747); f.material_override = _still_flag()
	k.at(Vector3(-1.7, 2.6, -D + 0.04), Vector3(PI * 0.5, 0, 0)); k.paint(Color("2f3a34"), 0.1, 0.4); k.cyl(0.25, 0.25, 0.05, 28); k.paint(Color("f7f5ec"), 0.0, 0.5); k.cyl(0.22, 0.22, 0.056, 28); k.pop(); k.paint(Color("15181a"), 0.0, 0.5)
	k.at(Vector3(-1.7, 2.6, -D + 0.105), Vector3(0, 0, -1.0)); k.slab(-0.01, 0, 0, 0.01, 0.12, 0.006, true); k.pop(); k.at(Vector3(-1.7, 2.6, -D + 0.112), Vector3(0, 0, 1.9)); k.slab(-0.007, 0, 0, 0.007, 0.18, 0.006, true); k.pop()
	k.paint(Color("2f5a44"), 0.0, 0.8); k.slab(-4.6, 1.3, -D + 0.02, -2.5, 2.7, -D + 0.05, true); k.paint(Color("b08a50"), 0.0, 0.5, PalaceArt.PLANK); for y: float in [1.26, 2.7]: k.slab(-4.65, y, -D + 0.02, -2.45, y + 0.05, -D + 0.08, true)
	_words("오늘의 일과\n06:30  기상 · 점호\n09:00  정비\n14:00  체력 단련\n18:00  식사 · 자유 시간\n21:00  점호", Vector3(-3.55, 2.0, -D + 0.07), 34, Color("eef4e6"), 0.0)
	_words("전우는 가족이다", Vector3(3.0, 2.72, -D + 0.05), 74, Color("2d4a34"), 0.0); _words("나가는 곳", Vector3(0, 2.5, D - 0.04), 40, Color("2f8a4a"), PI)
	# south: the rifles in their rack, chained; mops and a bin; the stove in the middle of the room, a low table with a board game
	k.paint(Color("4c5648"), 0.4, 0.5); k.slab(-6.6, 0, D - 0.62, -1.6, 0.35, D - 0.05); k.slab(-6.6, 0.95, D - 0.3, -1.6, 1.02, D - 0.05, true); block(-6.6, 0, D - 0.62, -1.6, 1.4, D)
	for x: float in [-6.6, -4.12, -1.64]: k.slab(x, 0, D - 0.62, x + 0.05, 1.5, D - 0.05)
	k.slab(-6.6, 1.45, D - 0.62, -1.6, 1.5, D - 0.05, true)
	var xf := []
	for i in 20: xf.push_back(Transform3D(Basis(Vector3.RIGHT, PI * 0.5 - 0.10), Vector3(-6.4 + i * 0.245, 0.72, D - 0.36)))
	var guns := Gfx.multimesh(TroopArt.gun("k2"), xf); guns.material_override = TroopArt.gun_mat(); guns.name = "Rack"; G.add_child(guns)
	k.paint(Color("8a8f94"), 0.7, 0.35); k.tube(PackedVector3Array([Vector3(-6.55, 0.98, D - 0.42), Vector3(-4.1, 0.95, D - 0.44), Vector3(-1.62, 0.98, D - 0.42)]), 0.012, 5); _words("총기함", Vector3(-4.1, 1.72, D - 0.05), 44, Color("2d4a34"), PI)
	for i in 3: var x := 3.0 + i * 0.35; k.paint(Color("b08a50"), 0.0, 0.6, PalaceArt.PLANK); k.at(Vector3(x, 0, D - 0.1), Vector3(0.06, 0, 0)); k.cyl(0.014, 0.014, 1.4, 6); k.paint(Color("d8d4c6"), 0.0, 0.95, ArtKit.CLOTH); k.cyl(0.12, 0.05, 0.16, 8); k.pop()
	k.at(Vector3(4.6, 0, D - 0.45)); k.paint(Color("3f6f9a"), 0.0, 0.5); k.cyl(0.2, 0.24, 0.55, 16); k.pop(); block(4.35, 0, D - 0.7, 4.85, 0.55, D - 0.2)
	k.at(Vector3(0.0, 0, 5.2)); k.paint(Color("2a2c2e"), 0.5, 0.5); k.lathe(PackedVector2Array([Vector2(0.4, 0), Vector2(0.42, 0.06), Vector2(0.3, 0.1), Vector2(0.28, 0.75), Vector2(0.33, 0.8), Vector2(0.33, 0.84), Vector2(0.0, 0.86)]), 24); k.paint(Color("ff8a3a"), 0.0, 0.5, ArtKit.PLAIN, 0, 0.5); k.lathe(PackedVector2Array([Vector2(0.296, 0.32), Vector2(0.30, 0.45), Vector2(0.294, 0.58)]), 24)
	k.paint(Color("c7b13a"), 0.6, 0.35); k.at(Vector3(0, 0.86, 0)); k.lathe(PackedVector2Array([Vector2(0.15, 0), Vector2(0.17, 0.05), Vector2(0.13, 0.17), Vector2(0.05, 0.2), Vector2(0.02, 0.23), Vector2(0.0, 0.24)]), 18); k.tube(PackedVector3Array([Vector3(0.14, 0.06, 0), Vector3(0.23, 0.12, 0), Vector3(0.26, 0.19, 0)]), 0.018, 6); k.pop(); k.pop(); block(-0.36, 0, 4.84, 0.36, 1.05, 5.56, false, "metal")
	k.paint(Color("9a7648"), 0.0, 0.35, PalaceArt.PLANK); k.rbox(Vector3(1.0, 0.06, 1.3), Vector3(0, 0.4, -5.2), 0.02); for x: float in [-0.42, 0.42]: for z: float in [-5.75, -4.65]: k.slab(x - 0.03, 0, z - 0.03, x + 0.03, 0.38, z + 0.03)
	block(-0.5, 0, -5.85, 0.5, 0.43, -4.55); k.paint(Color("d8b06a"), 0.0, 0.4, PalaceArt.PLANK); k.rbox(Vector3(0.5, 0.05, 0.55), Vector3(0, 0.455, -5.2), 0.01); k.paint(Color("3a2c18"), 0.0, 0.6)
	for i in 9: k.slab(-0.22 + i * 0.055, 0.48, -5.44, -0.218 + i * 0.055, 0.482, -4.96, true)
	for i in 10: k.slab(-0.22, 0.48, -5.44 + i * 0.053, 0.22, 0.482, -5.438 + i * 0.053, true)
	for i in 16: k.paint(Color("e9dcb8"), 0.0, 0.5); k.at(Vector3(-0.22 + (i * 5 % 9) * 0.055, 0.482, -5.44 + (i * 3 % 10) * 0.053)); k.cyl(0.021, 0.021, 0.014, 8); k.paint(Color("b0241e") if i % 2 else Color("1f6a3a"), 0.0, 0.5); k.at(Vector3(0, 0.014, 0)); k.cyl(0.013, 0.013, 0.002, 8); k.pop(); k.pop()
	for i in 4: k.paint([Color("7a3a1c"), Color("c8362a"), Color("e8c84a"), Color("2f6fb0")][i], 0.0, 0.4); k.at(Vector3(-0.36 + (i % 2) * 0.7, 0.43, -5.62 + (i / 2) * 0.8)); k.cyl(0.045, 0.045, 0.12, 12); k.pop()

func _words(text: String, p: Vector3, size: int, c: Color, yaw: float) -> Label3D:
	var l := Label3D.new(); l.text = text; l.font = load("res://fonts/ibmplexsanskr_IBMPlexSansKR-Bold.ttf"); l.font_size = size; l.pixel_size = 0.0045; l.outline_size = 0; l.modulate = c; l.position = p; l.rotation.y = yaw; G.add_child(l); return l
func _still_flag() -> ShaderMaterial:   # (behind glass: it does not wave)
	var sh := Shader.new(); sh.code = (KoreaArt.FLAG % Gfx.ALBEDO_GLSL).replace("sin(k * 7.0 - TIME * 4.2 + w.x) * 0.1 * k", "0.0").replace("VERTEX.y -= 0.05 * k * k;", ""); var m := ShaderMaterial.new(); m.shader = sh; return m

# ---------------- who lives there ----------------
func populate() -> void:
	men.clear()
	for p: Dictionary in people():
		var m := Man.new(); m.who = Soldiers.of(0)[int(p.n)]; m.lines = lines_of(p); m.do = p.do; var x: float = p.at[0]; var z: float = p.at[1]; var s := signf(x); m.clock = R.randf() * 9.0
		m.h = Hero.new(str(p.kind)); m.meshes = [HeroArt.mesh(str(p.kind)), HeroArt.mesh(str(p.kind), true)]; m.h.top_level = true; m.h.guard = 0.0; m.h.floor_at = func(_a: float, _b: float, _c: float) -> float: return 0.0
		G.add_child(m.h); m.h.ground = true; m.h.clock = m.clock
		m.tag = Label3D.new(); m.tag.font = load("res://fonts/ibmplexsanskr_IBMPlexSansKR-SemiBold.ttf"); m.tag.font_size = 44; m.tag.pixel_size = 0.0026; m.tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED; m.tag.no_depth_test = true; m.tag.outline_size = 12; m.tag.outline_modulate = Color(0.05, 0.06, 0.05, 0.9); m.tag.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; m.tag.width = 620.0; m.tag.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM; m.tag.visible = false; G.add_child(m.tag)
		match m.do:
			"stand": m.at = Vector3(x, 0, z); m.yaw = deg_to_rad(float(p.yaw)); block(x - 0.25, 0, z - 0.25, x + 0.25, 1.8, z + 0.25)
			"sleep": m.at = Vector3(x, BED_H, z); m.yaw = 0.0
			_:
				m.at = Vector3(s * (BED_IN + 0.16), 0, z); m.yaw = -s * -PI * 0.5 if s < 0.0 else PI * 0.5; m.h.how = "ride"; m.h.saddle_yaw = m.yaw; m.h.saddle = Vector3(m.at.x, BED_H + 0.17, z); m.h.saddle_w = 0.2; var f := -s; var irons: Array[Vector3] = []
				for q: float in [-1.0, 1.0]: irons.push_back(Vector3(s * (BED_IN - 0.30), 0.05, z + q * 0.16 * f))
				m.h.irons = irons
		m.h.at = m.at; m.h.yaw = m.yaw; m.h.vel = Vector3.ZERO
		if m.do in ["boots", "read"]: _hand(m)
		for i in 40: _pose(m, 0.05)
		if m.do == "sleep": _asleep(m, s, z)
		men.push_back(m)
	Phys.index_colliders(); Phys.build_nav()

## what he holds: a boot and a brush, or a book
func _hand(m: Man) -> void:
	var k := ArtKit.new()
	if m.do == "read": for s: float in [-1.0, 1.0]: k.at(Vector3(s * 0.07, 0, 0), Vector3(0, 0, s * 0.25)); k.paint(Color("8a2f2a") if m.clock > 4.5 else Color("2f4f7a"), 0.0, 0.6); k.rbox(Vector3(0.145, 0.012, 0.2), Vector3.ZERO, 0.003, 1); k.paint(Color("f4efe0"), 0.0, 0.9); k.rbox(Vector3(0.135, 0.012, 0.19), Vector3(0, 0.01, 0), 0.003, 1); k.pop()
	else: _boots(k, Vector3(0, 0, 0.09), 0.0)
	m.thing = Node3D.new(); m.thing.top_level = true; G.add_child(m.thing)
	if m.do == "boots": k.clear(); k.paint(Color("1d1a18"), 0.0, 0.24, ArtKit.LEATHER); k.rbox(Vector3(0.095, 0.09, 0.28), Vector3(0, 0.05, -0.05), 0.035); k.at(Vector3(0, 0.08, 0.05)); k.cyl(0.05, 0.056, 0.2, 10); k.pop(); k.paint(Color("0e0d0c"), 0.0, 0.8); k.rbox(Vector3(0.1, 0.025, 0.29), Vector3(0, 0.012, -0.05), 0.008, 1)
	k.node(PalaceArt.mat(true), m.thing, "Thing")
	if m.do == "boots": var b := ArtKit.new(); b.paint(Color("9a6b38"), 0.0, 0.5, PalaceArt.PLANK); b.rbox(Vector3(0.05, 0.03, 0.15), Vector3(0, 0.02, 0), 0.012); b.paint(Color("2a211a"), 0.0, 1.0); b.rbox(Vector3(0.045, 0.03, 0.14), Vector3(0, -0.008, 0), 0.005, 1); var n := b.node(PalaceArt.mat(true), m.thing, "Brush"); n.top_level = true

func _pose(m: Man, dt: float) -> void:
	m.clock += dt; var h := m.h; h.at = m.at; h.ground = true; h.vel = Vector3.ZERO; var turn := 0.0
	if m.do == "stand":
		if m.talk > 0.0 and player != null: turn = wrapf(atan2(-(player.pos.x - m.at.x), -(player.pos.z - m.at.z)) - m.yaw, -PI, PI)
		m.look = lerp_angle(m.look, turn, 1.0 - exp(-dt * 4.0)); h.yaw = m.yaw + m.look; h.grips = [null, null]
	elif m.do != "sleep":
		if m.talk > 0.0 and player != null: turn = clampf(wrapf(atan2(-(player.pos.x - m.at.x), -(player.pos.z - m.at.z)) - m.yaw, -PI, PI), -0.8, 0.8)
		m.look = lerpf(m.look, turn, 1.0 - exp(-dt * 4.0)); h.yaw = m.yaw + m.look * 0.5; h.pitch = -0.1 if m.talk > 0.0 else (-0.45 if m.do != "sit" else -0.08 + 0.05 * sin(m.clock * 0.4))
		var B := Basis(Vector3.UP, m.yaw); var o := h.saddle; var down := Vector3.DOWN
		if m.do == "sit": h.grips = [[o + B * Vector3(-0.17, 0.11, -0.36), B * Vector3(0.15, -0.25, -1.0), down, "k"], [o + B * Vector3(0.17, 0.11, -0.36), B * Vector3(-0.15, -0.25, -1.0), down, "k"]]
		elif m.do == "read":
			var c := o + B * Vector3(0, 0.33, -0.36); m.thing.global_transform = Transform3D(B * Basis(Vector3.RIGHT, 0.75), c); var Q := m.thing.global_transform
			h.grips = [[Q * Vector3(-0.13, -0.025, 0.03), Q.basis * Vector3(0.3, 0, -1), Q.basis * Vector3(0.2, 1, 0), "g"], [Q * Vector3(0.13, -0.025, 0.03), Q.basis * Vector3(-0.3, 0, -1), Q.basis * Vector3(-0.2, 1, 0), "g"]]
		else:
			var rub := sin(m.clock * 7.0) * (0.0 if m.talk > 0.0 else 0.06); var c := o + B * Vector3(-0.05, 0.2, -0.36); m.thing.global_transform = Transform3D(B * Basis(Vector3.UP, 0.9), c); var Q := m.thing.global_transform
			var br := Q * Vector3(0, 0.115, -0.09 + rub); (m.thing.get_child(1) as Node3D).global_transform = Transform3D(Q.basis, br + Vector3(0, 0.01, 0))
			h.grips = [[Q * Vector3(-0.07, 0.17, 0.05), Q.basis * Vector3(0.1, -0.3, -1), Q.basis * Vector3(1, 0, 0), "g"], [br + Vector3(0, 0.055, 0), Q.basis * Vector3(-0.8, 0, -0.6), down, "g"]]
	else: h.grips = [null, null]
	h.step(dt)

## lying on his back, his head to the lockers, a blanket up to his chest that rises and falls
func _asleep(m: Man, s: float, z: float) -> void:
	var B := Basis(Vector3.UP, s * PI * 0.5) * Basis(Vector3.RIGHT, PI * 0.5); m.bed = Transform3D(B, Vector3(s * 4.62, BED_H + 0.20, z)); m.h.global_transform = m.bed; m.h.under.visible = false
	var k := ArtKit.new(); k.paint(Color("6e7a55"), 0.0, 0.95, ArtKit.CLOTH); k.rbox(Vector3(2.05, 0.08, 0.95), Vector3(s * 5.4, BED_H + 0.04, z), 0.03); k.paint(Color("ece8da"), 0.0, 0.95, ArtKit.CLOTH); k.rbox(Vector3(0.40, 0.12, 0.6), Vector3(s * 6.33, BED_H + 0.13, z), 0.055, 3); k.node(PalaceArt.mat(true), G, "Mat")
	var c := ArtKit.new(); c.paint(Color("5c6748"), 0.0, 0.95, ArtKit.CLOTH); var rows := []
	for i in 15:
		var u := i / 14.0; var row := PackedVector3Array()
		for j in 13: var v := j / 12.0 * 2.0 - 1.0; var up := pow(maxf(0.0, 1.0 - v * v * 1.15), 0.6); row.push_back(Vector3(s * lerpf(4.22, 5.78, u), 0.05 + up * (0.27 + 0.16 * (1.0 - smoothstep(0.12, 0.34, u)) + 0.05 * sin(u * 9.0 + v * 3.0) * u) * smoothstep(-0.02, 0.10, u), v * 0.62 + 0.02 * sin(u * 11.0)))
		rows.push_back(row)
	c.sheet(rows, Vector3.UP); m.thing = Node3D.new(); m.thing.position = Vector3(0, BED_H, z); G.add_child(m.thing); c.node(PalaceArt.mat(true), m.thing, "Blanket")

func who_near() -> Man:
	var best: Man = null; var bd := NEAR
	for m in men: var d := Vector2(m.h.at.x - player.pos.x, m.h.at.z - player.pos.z).length(); if d < bd: bd = d; best = m
	return best
## the next of what the one by you has to say (E, or 말 걸기 on a touch screen); false: nobody is near
func talk() -> bool:
	var m := who_near()
	if m == null: return false
	_say(m); return true
func _say(m: Man) -> void:
	for o in men: if o != m: o.talk = 0.0
	m.talk = SAY_T; m.rest = 14.0; m.tag.text = str(m.lines[m.said % m.lines.size()]) + "\n— %s %s" % [m.who.rank, m.who.name]; m.said += 1; Snd.play("click", 0.6, null)

var touch := false   # (on a touch screen: Main.enter_play)
func update(dt: float) -> void:
	t += dt
	if player == null: return
	for f: Node3D in fans: f.rotation.y += dt * 5.0
	near = who_near()
	if near != null and near.said == 0 and near.talk <= 0.0 and not men.any(func(o: Man) -> bool: return o.talk > 0.6): _say(near)   # (he speaks first, the first time you come by)
	if near != null and not _hinted and near.talk > 0.0 and near.talk < SAY_T - 1.0: _hinted = true; game.say_hint("말 걸기 버튼을 누르면 더 이야기합니다" if touch else "E 키 · 말 걸기", 3.0)
	if Vector2(player.pos.x - MINE.x, player.pos.z - MINE.y).length() < 2.9 and near == null and _mine_t <= 0.0: _mine_t = 40.0; game.say_banner("내 자리", "07번 관물대 · 사진과 작은 로봇이 그대로 있습니다", 3.0)
	_mine_t -= dt; var fw := Vector3(-sin(player.yaw), 0, -cos(player.yaw))
	for m in men:
		m.tick += 1; m.talk = maxf(0.0, m.talk - dt); var to := m.h.at - player.pos; to.y = 0.0; var d := to.length(); var head := Vector3(m.h.at.x, 1.98 if m.do == "stand" else (1.62 if m.do != "sleep" else 1.35), m.h.at.z)
		if m.do == "sleep": head.x = signf(head.x) * 6.0
		m.tag.position = head
		if m.talk > 0.0: m.tag.visible = true; m.tag.modulate = Color(1, 1, 1, clampf(m.talk * 3.0, 0.0, 1.0)); m.tag.outline_modulate.a = 0.9 * m.tag.modulate.a
		else:
			m.tag.visible = d < NEAR + 0.6 and near == m
			if m.tag.visible: m.tag.text = "%s %s" % [m.who.rank, m.who.name]; m.tag.modulate = Color("ffe2a0"); m.tag.outline_modulate.a = 0.9
		var plain: Mesh = m.meshes[1 if d > 13.0 else 0]; if m.h.mi.mesh != plain: m.h.mi.mesh = plain   # (far down the room: the plain body)
		if m.do == "sleep":
			m.h.global_transform = m.bed; m.thing.scale.y = 1.0 + 0.035 * sin(t * 1.5 + m.clock); continue
		if (d > 3.0 and to.dot(fw) < 0.0) or (d > 7.0 and m.tick % 2 == 0): continue   # (behind you, or far down the room: less often)
		_pose(m, minf(dt * (2.0 if d > 7.0 else 1.0), 0.1))
var _mine_t := 0.0

func close() -> void: men.clear(); game = null; enemies = null; player = null; world = null; near = null; fans.clear()
