class_name GunModels
extends RefCounted
## The eight guns as you hold them, and the parts that go on them: built from boxes and cylinders exactly as in src/06a_guns.js
## (buildGuns) and src/06d_custom.js (buildParts, applyLook). Sizes and places are the browser game's, in metres, in the gun's own space
## (-z is forward).

const HIP := {"pistol": [0.16, -0.165, -0.4, -0.3], "shotgun": [0.19, -0.17, -0.47, -0.34], "rifle": [0.19, -0.18, -0.46, -0.27], "smg": [0.17, -0.17, -0.42, -0.27],
	"sniper": [0.19, -0.18, -0.48, -0.26], "gl": [0.19, -0.17, -0.45, -0.3], "lmg": [0.2, -0.19, -0.5, -0.3], "rocket": [0.22, -0.16, -0.22, -0.14]}   # x, y, z at the hip; z when aiming
## (the launcher, as its first picture holds it: close, on your shoulder, its back past your cheek and out of sight, its front
## turned in a little at the hip so you see its left side; the pistol and the machine gun, as their first pictures hold them,
## turned in too: the machine gun's drum and its receiver's side toward you)
const HIP_YAW := {"rocket": 0.22, "pistol": 0.35, "lmg": 0.42}
## how much of each shot's kick a gun's view takes (back, nose up): all of it but the machine gun's, which as the moving
## picture of it firing is pushed back 2 to 3 cm and lifts its nose a degree or so, shaking as it goes (its own jolts: lmg)
const KICK := {"lmg": Vector2(0.5, 0.3)}
## how a gun is turned through a reload, k from 0 to 1: (dip, roll, drop, turn in) in radians, radians, metres, radians. Most
## tip down and roll over (a sine's arch); the launcher turns its front in further and is held so while your left hand works at
## its mouth (load_rocket), so you see the next rocket go in
static func reload_tip(id: String, k: float) -> Vector4:
	if id == "rocket": return Vector4(0.06, 0.0, 0.0, 0.42) * (smoothstep(0.0, 0.2, k) * (1.0 - smoothstep(0.84, 1.0, k)))
	if id == "gl": return Vector4(-0.16, -0.22, -0.01, 0.3) * (smoothstep(0.0, 0.14, k) * (1.0 - smoothstep(0.86, 1.0, k)))   # (tipped up and turned in, the open cylinder toward you)
	if id == "pistol": return Vector4(-0.3, -0.12, -0.05, 0.3) * (smoothstep(0.0, 0.14, k) * (1.0 - smoothstep(0.86, 1.0, k)))   # (raised, its nose up and turned in further, its left side toward you, as your left hand works under it and over it)
	if id == "lmg":   # (rolled a little onto its right, raised and turned in further as your left hand changes the drum under it, so you see its side; then rolled the other way, its top toward you, as it reaches over to the charging handle. Its nose comes up and it is brought toward you and then forward as the moving picture's: lmg)
		var tip := Vector4(0.0, -0.24, 0.0, 0.2).lerp(Vector4(0.0, 0.24, 0.0, 0.08), smoothstep(0.6, 0.68, k))
		return tip * (smoothstep(0.0, 0.08, k) * (1.0 - smoothstep(0.86, 1.0, k)))
	return Vector4(0.5, 0.6, 0.06, 0.0) * sin(k * PI)
# where the muzzle is (z, y) and how high the line of sight sits over the gun's middle
const MUZZLE := {"pistol": [-0.16, 0.012, 0.05], "shotgun": [-0.62, 0.012, 0.044], "rifle": [-0.56, 0.004, 0.074], "smg": [-0.26, 0.006, 0.068], "sniper": [-0.7, 0.006, 0.065],
	"gl": [-0.4, 0.03, 0.112], "lmg": [-0.62, 0.01, 0.092], "rocket": [-0.72, 0.02, 0.112]}
# where parts go on each gun, in the gun's own space: the rail top for a sight, the barrel's thickness for the muzzle, the spot under the barrel
const MOUNT_GEO := {
	"pistol": {"sight": {"y": 0.0204, "z": -0.1003}, "muzzle": {"r": 0.0063, "len": 0.08}, "under": {"y": -0.0226, "z": -0.0973, "laserOnly": true}},   # (PistolArt's own places since 1.25.0: its barrel's rail, its .50 bore, the laser's short rail under the dust cover)
	"shotgun": {"sight": {"y": 0.0392, "z": -0.0537}, "muzzle": {"r": 0.012, "len": 0.10}, "under": {"y": -0.0547, "z": -0.34}},   # (ShotgunArt's: its rail, its can, the rail under its pump)
	"rifle": {"sight": {"y": 0.0458, "z": -0.032}, "muzzle": {"r": 0.012, "len": 0.06}, "under": {"y": -0.032, "z": -0.2}},   # (its parts are M4Art's own: these say where they go)
	"smg": {"sight": {"y": 0.0464, "z": 0.0042}, "muzzle": {"r": 0.0071, "len": 0.11}, "under": {"y": -0.0172, "z": -0.135}},   # (SmgArt's: its claw rail, its can, the handguard's bottom rail)
	"sniper": {"sight": null, "muzzle": {"r": 0.0099, "len": 0.15}, "under": {"y": -0.0468, "z": -0.196}},   # (SniperArt's: no sight slot, its scope its own; its can, the short rail under its fore-end)
	"gl": {"sight": {"y": 0.0725, "z": 0.04}, "muzzle": null, "under": {"y": -0.045, "z": -0.1, "laserOnly": true}},   # (GlArt's own places since 1.24.0: its strap's rail, the laser under its barrel)
	"lmg": {"sight": {"y": 0.0642, "z": 0.0106}, "muzzle": {"r": 0.0096, "len": 0.10}, "under": {"y": -0.0218, "z": -0.1536}},   # (LmgArt's since 1.26.0: its dust cover's rail, its barrel, the rail under its handguard)
	"rocket": {"sight": null, "muzzle": null, "under": null},
}

var models := {}   # id -> {g, mats, body, hot, iron, hands, parts, tip, flash_z}
var lift := {}     # id -> how much lower than its sight line the gun is held, aimed (see clear_lift)
## aimed, nothing of the gun comes within this of the middle of the screen, where the red dot is: a tangent, about 6 % of the
## screen's height at the hip's 74 degrees (the gun is drawn at that angle of view however the world zooms: main._gun_lens)
const CLEAR := 0.09

static func hip(id: String) -> Vector3: return Vector3(HIP[id][0], HIP[id][1], HIP[id][2])
## aimed: in the middle, and low enough that nothing of it hides what you aim at (the browser game holds it with the sight line
## on the eye, which puts the top of most guns right under the aim; an optic is raised by as much, so you still look through it)
func ads(id: String) -> Vector3: return Vector3(0, -MUZZLE[id][2] - float(lift.get(id, 0.0)), HIP[id][3])

## how far a gun (or a toy) held at `at` (its root's place, -z forward) must go down so that nothing of it, seen from the eye,
## lies within `clear` of the middle of the screen (see clear_offset)
static func clear_lift(root: Node3D, at: Vector3, clear: float) -> float:
	return -clear_offset(root, at, clear).y

## the smallest move of a gun (or toy) held at `at`, straight down or down and out to the right (each of `turns`, radians
## from straight down), after which nothing of it lies within `clear` of the middle of the screen: every drawn part's box,
## at its far end (where the perspective brings it nearest the middle), either `clear` times its distance below the line
## of sight or as far off to the side. (right, up) in metres. Parts marked "no_clear" (a faint laser beam) do not count
static func clear_offset(root: Node3D, at: Vector3, clear: float, turns: Array = [0.0]) -> Vector2:
	var boxes := []
	for n in root.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null or mi.has_meta("no_clear"): continue
		var t := mi.transform; var p := mi.get_parent()
		while p != null and p != root: t = (p as Node3D).transform * t; p = p.get_parent()
		boxes.push_back(t * mi.mesh.get_aabb())
	var best := Vector2.ZERO; var best_k := INF
	for a: float in turns:
		var d := Vector2(sin(a), -cos(a)); var cand := [0.0]
		for bb: AABB in boxes: cand.push_back(_clear_from(bb, at, clear, d))
		cand.sort()
		for k: float in cand:   # (a box off to the left can come into the way as the gun goes right: each step is tried whole)
			if k >= best_k: break
			if boxes.all(func(bb: AABB) -> bool: return _clear_at(bb, at, clear, d, k)): best_k = k; best = d * k; break
	return best

static func _clear_at(bb: AABB, at: Vector3, clear: float, d: Vector2, k: float) -> bool:
	var far := -(bb.position.z + at.z)
	if far <= 0.0: return true
	var band := clear * far
	return bb.position.x + d.x * k >= band or bb.end.x + d.x * k <= -band or bb.end.y + at.y + d.y * k <= -band

## how far along d a box is out of the way for good (to the right of the middle, or under it)
static func _clear_from(bb: AABB, at: Vector3, clear: float, d: Vector2) -> float:
	var far := -(bb.position.z + at.z)
	if far <= 0.0: return 0.0
	var band := clear * far; var k := INF
	if d.x > 1e-6: k = minf(k, (band - bb.position.x) / d.x)
	if d.y < -1e-6: k = minf(k, (bb.end.y + at.y + band) / -d.y)
	return maxf(0.0, k) + 1e-6

func _mat(color: String, rough: float, metal := 0.0, emit := "") -> StandardMaterial3D:
	var m := Gfx.std(World.lin(color), rough, metal)
	if emit != "": m.emission_enabled = true; m.emission = World.lin(emit)
	m.set_meta("color", m.albedo_color); m.set_meta("metal", metal); m.set_meta("rough", rough); MoonShadow.hand(m)
	return m

func _add(g: Node3D, mesh: Mesh, m: Material, at: Vector3, rot := Vector3.ZERO) -> MeshInstance3D:
	var o := MeshInstance3D.new(); o.mesh = mesh; o.material_override = m; o.position = at; o.rotation = rot; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; g.add_child(o); return o

func _box(g: Node3D, w: float, h: float, d: float, m: Material, x: float, y: float, z: float, rx := 0.0) -> MeshInstance3D:
	var b := BoxMesh.new(); b.size = Vector3(w, h, d); return _add(g, b, m, Vector3(x, y, z), Vector3(rx, 0, 0))

## a cylinder lying along the barrel
func _cyl(g: Node3D, r: float, l: float, m: Material, x: float, y: float, z: float, open := false) -> MeshInstance3D:
	var c := CylinderMesh.new(); c.top_radius = r; c.bottom_radius = r; c.height = l; c.radial_segments = 14; c.rings = 1; c.cap_top = not open; c.cap_bottom = not open
	return _add(g, c, m, Vector3(x, y, z), Vector3(PI / 2, 0, 0))

func build(parent: Node3D) -> void:
	for id in Weapons.ORDER:
		# every gun has its own copies of the materials, so one can be painted (or glow with heat) without the others
		var metal := _mat("3b4048", 0.45, 0.35); var dark := _mat("23262b", 0.5, 0.4); var poly := _mat("24272c", 0.8); var olive := _mat("4a5236", 0.85)
		var wood := _mat("6b4528", 0.7); var glove := _mat("26292e", 0.9); var sleeve := _mat("222a37", 0.95)
		var lens := _mat("1b3550", 0.1, 0.6, "06121e"); var sight := Gfx.unlit(Color("ff5a3a"), false); MoonShadow.hand(sight)
		var g := Node3D.new(); g.visible = false; parent.add_child(g)
		var M := {"g": g, "body": [metal, poly, olive, wood], "hot": [metal, dark], "iron": [], "hands": [], "parts": {"sight": {}, "muzzle": {}, "under": {}}, "tip": null, "flash_z": MUZZLE[id][0]}
		var hands := func(gx: float, gy: float, gz: float, fx: float, fy: float, fz: float) -> void:
			M.hands.push_back(_box(g, 0.05, 0.075, 0.06, glove, gx, gy, gz)); M.hands.push_back(_box(g, 0.075, 0.075, 0.32, sleeve, gx + 0.04, gy - 0.07, gz + 0.2, 0.35))
			M.hands.push_back(_box(g, 0.055, 0.04, 0.09, glove, fx, fy, fz)); var b := _box(g, 0.07, 0.07, 0.34, sleeve, fx - 0.07, fy - 0.08, fz + 0.18, 0.3); b.rotation.y = -0.45; M.hands.push_back(b)
		var iron := func(o: MeshInstance3D) -> void: M.iron.push_back(o)   # the front sight posts: hidden when an optic goes on
		match id:
			"pistol":   # P9: the Desert Eagle-style pistol of the reference pictures, in M4Art's make (PistolArt)
				_art_body(M, "ps_", PistolArt.pieces())
				hands.call(0.0, PistolArt.GRIP.y, PistolArt.GRIP.z, 0.0, PistolArt.SUPPORT.y, PistolArt.SUPPORT.z)   # (both on its grip, your left hand under your right)
				for i in 4: (M.hands[i] as Node3D).set_meta("p0", (M.hands[i] as Node3D).position)
				var hm := _add(g, M4Art.built("ps_mag", PistolArt.mag), M.art, Vector3.ZERO); hm.visible = false; hm.set_meta("no_clear", true); M.hand_mag = hm   # (the next magazine, in your left hand as you reload: pistol)
			"shotgun":   # S-12: the pump gun of the reference pictures, in M4Art's make (ShotgunArt)
				_art_body(M, "sg_", ShotgunArt.pieces())
				hands.call(0.0, -0.08, 0.12, 0.0, -0.06, -0.3)
			"rifle":   # AR-7: the M4 of the reference pictures, in its own make (M4Art)
				_art_body(M, "m4_", M4Art.pieces())
				hands.call(0.0, -0.085, 0.105, 0.0, -0.05, M4Art.UNDER_Z)
			"smg":   # V-9: the MP5-style gun of the reference pictures, in M4Art's make (SmgArt)
				_art_body(M, "smg_", SmgArt.pieces())
				hands.call(0.0, -0.08, 0.08, 0.0, -0.1, -0.05)
			"sniper":   # L-308: the bolt-action rifle of the reference pictures, in M4Art's make (SniperArt)
				_art_body(M, "sn_", SniperArt.pieces())
				hands.call(0.0, -0.085, 0.11, 0.0, -0.06, -0.24)
			"gl":   # G-40: the six-shot revolving launcher of the reference pictures, in M4Art's make (GlArt)
				_art_body(M, "gl_", GlArt.pieces())
				hands.call(0.0, GlArt.GRIP.y, GlArt.GRIP.z, 0.0, GlArt.FORE.y, GlArt.FORE.z)   # (on its pistol grip and its fore grip)
				for i in 4: (M.hands[i] as Node3D).set_meta("p0", (M.hands[i] as Node3D).position)
				M.hand_rounds = []   # the two rounds in your right hand as you load (revolver)
				for i in 2:
					var r := _add(g, M4Art.built("gl_hround", GlArt.hand_round), M.art, Vector3.ZERO); r.visible = false; r.set_meta("no_clear", true); M.hand_rounds.push_back(r)
				M.cyl_turn = 0; M.cyl_mag = int(Weapons.LIST.gl.mag); M.cyl_from = 0.0   # (the cylinder's chambers turned so far, the rounds it had, where it turned from)
			"lmg":   # M-200: the RPK-16-style drum machine gun of the reference pictures, in M4Art's make (LmgArt)
				_art_body(M, "lm_", LmgArt.pieces())
				hands.call(0.0, LmgArt.GRIP.y, LmgArt.GRIP.z, 0.0, LmgArt.SUPPORT.y, LmgArt.SUPPORT.z)   # (on its pistol grip, and under the handguard behind the bipod)
				for i in 4: (M.hands[i] as Node3D).set_meta("p0", (M.hands[i] as Node3D).position)
				var hd := _add(g, M4Art.built("lm_drum", LmgArt.drum), M.art, Vector3.ZERO); hd.visible = false; hd.set_meta("no_clear", true); M.hand_drum = hd   # (the next drum, in your left hand as you reload: lmg)
				M.cases = []; M.case_shot = []   # the empty cases in flight, one out of the port with each shot (lmg)
				for i in LMG_CASES:
					var cs := _add(g, M4Art.built("lm_case", LmgArt.casing), M.art, Vector3.ZERO); cs.visible = false; cs.set_meta("no_clear", true); M.cases.push_back(cs); M.case_shot.push_back(-1)
				M.flash_art = MuzzleFlash.new(); g.add_child(M.flash_art)   # its own flash, shaped by what is on its muzzle (MuzzleFlash)
			_:   # R-12 guided rocket launcher: the Javelin-style launcher of the reference pictures, in M4Art's make (RocketArt), carried on the shoulder
				_art_body(M, "rk_", RocketArt.pieces())
				var tip := _add(g, M4Art.built("rk_tip", RocketArt.tip), M.art, Vector3.ZERO); tip.name = "rk_tip"; M.tip = tip   # the loaded rocket in the tube's mouth (load_rocket)
				hands.call(0.0, RocketArt.GRIP.y, RocketArt.GRIP.z, 0.0, RocketArt.FORE.y, RocketArt.FORE.z)   # (on its pistol grip and its fore grip)
				for i in 4: (M.hands[i] as Node3D).set_meta("p0", (M.hands[i] as Node3D).position)
		models[id] = M
		_parts(id, M)
		ArmArt.dress(id, M)   # (after the lifts are worked out: they are the boxes')

## the parts' materials: the same on every gun (nothing paints them or heats them), so made once for all eight
var _pm := {}
func _part_mats() -> Dictionary:
	if _pm.is_empty():
		var dk := Gfx.std(World.lin("1c1f24"), 0.45, 0.55); var dk2 := Gfx.std(World.lin("2a2e35"), 0.6, 0.35)
		var tube_m: StandardMaterial3D = dk.duplicate(); tube_m.cull_mode = BaseMaterial3D.CULL_DISABLED
		var gl := Gfx.unlit(Color(0.62, 0.85, 1.0, 0.16), false); gl.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; gl.cull_mode = BaseMaterial3D.CULL_DISABLED
		var bm := Gfx.unlit(Color(1.0, 0.16, 0.1, 0.45), false); bm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; bm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		var red := Gfx.unlit(Color("ff2a1a"), false)
		for m: StandardMaterial3D in [dk, dk2, tube_m, red]: MoonShadow.hand(m)
		_pm = {"dk": dk, "dk2": dk2, "tube": tube_m, "glass": Gfx.see_through(gl), "red": red, "beam": Gfx.see_through(bm)}
	return _pm

## an art gun's body, in M4Art's make (the rifle's own pieces; the shotgun's, ShotgunArt's; the SMG's, SmgArt's; the sniper rifle's, SniperArt's; the rocket launcher's, RocketArt's): each piece its own mesh (an
## aimed gun's lift is worked out from each piece's box: one mesh for the lot would be one box over all of it), on the one
## material of its own (its paint is its own)
func _art_body(M: Dictionary, pre: String, list: Array) -> void:
	var g: Node3D = M.g; var art := M4Art.mat()
	M.art = art; M.body = []; M.hot = []; M.iron_off = []; M.muzzle_base = []; M.pump = []; M.bolt = []; M.bolt_slide = []; M.cyl = []; M.crane = []; M.rounds = []; M.mag = []; M.legs = []
	for pc: Array in list:
		var mi := _add(g, M4Art.built(pre + str(pc[0]), pc[2]), art, Vector3.ZERO); mi.name = pre + str(pc[0])
		match str(pc[1]):
			"iron": M.iron.push_back(mi)
			"optic": M.iron_off.push_back(mi); mi.visible = false
			"muzzle": M.muzzle_base.push_back(mi)
			"pump": M.pump.push_back(mi)
			"bolt": M.bolt.push_back(mi)
			"slide": M.bolt_slide.push_back(mi)
			"cyl": M.cyl.push_back(mi)
			"crane": M.crane.push_back(mi)
			"round": M.rounds.push_back(mi)
			"mag": M.mag.push_back(mi)
			"legs": M.legs.push_back(mi)

## (an art gun) the aimed lift with some pieces out of the reckoning: those not shown with that sight
func _clear_without(root: Node3D, at: Vector3, skip: Array) -> float:
	for n: Node in skip: n.set_meta("no_clear", true)
	var l := clear_lift(root, at, CLEAR)
	for n: Node in skip: n.remove_meta("no_clear")
	return l

## each art gun's own: its pieces' names, where M4Art's optics and grips go on it (the rifle's rail top, optic's middle,
## bottom rail and grips' place, moved to its own), its muzzle parts (each from its own barrel), what else goes on with
## the grips (the shotgun's short rail under its pump), its own red dot (the SMG's, as its pictures': the maker, the lens)
func _art_spec(id: String) -> Dictionary:
	match id:
		"shotgun":
			return {"pre": "sg_", "rail": ShotgunArt.RAIL_TOP, "sight_z": ShotgunArt.SIGHT_Z, "under": Vector2(ShotgunArt.UNDER_TEETH, ShotgunArt.UNDER_Z), "urail": ShotgunArt.under_rail,
				"muz": [["sup", ShotgunArt.sup, ShotgunArt.sup_rings], ["comp", ShotgunArt.comp, ShotgunArt.comp_ports], ["hider", ShotgunArt.hider3, null]]}
		"sniper":   # (no optics of the customisation's: its scope is its own)
			return {"pre": "sn_", "rail": SniperArt.RAIL_TOP, "sight_z": 0.0, "under": Vector2(SniperArt.UNDER_TEETH, SniperArt.UNDER_Z), "urail": SniperArt.under_rail, "optics": false,
				"muz": [["sup", SniperArt.sup, SniperArt.sup_rings], ["comp", SniperArt.comp, SniperArt.comp_ports], ["hider", SniperArt.hider3, null]], "case": SniperArt.casing}
		"gl":   # (the optics on the top strap's rail over the cylinder; under the barrel's front only the laser, on a short rail it brings)
			return {"pre": "gl_", "rail": GlArt.RAIL_TOP, "sight_z": GlArt.SIGHT_Z, "under": Vector2(GlArt.UNDER_TEETH, GlArt.UNDER_Z), "urail": GlArt.under_rail,
				"laser_only": true, "muz": []}
		"pistol":   # (the optics on the barrel's rail; under the dust cover only the laser, on a short rail it brings; the slide's empty case)
			return {"pre": "ps_", "rail": PistolArt.RAIL_TOP, "sight_z": PistolArt.SIGHT_Z, "under": Vector2(PistolArt.UNDER_TEETH, PistolArt.UNDER_Z), "urail": PistolArt.under_rail,
				"laser_only": true, "muz": [["sup", PistolArt.sup, PistolArt.sup_rings], ["comp", PistolArt.comp, PistolArt.comp_ports], ["hider", PistolArt.hider3, null]], "case": PistolArt.casing,
				"optic_scale": PistolArt.OPTIC_SCALE}
		"lmg":   # (the optics on the dust cover's rail; the grips and the laser on the rail under the handguard, behind the bipod)
			return {"pre": "lm_", "rail": LmgArt.RAIL_TOP, "sight_z": LmgArt.SIGHT_Z, "under": Vector2(LmgArt.UNDER_TEETH, LmgArt.UNDER_Z),
				"muz": [["sup", LmgArt.sup, LmgArt.sup_rings], ["comp", LmgArt.comp, LmgArt.comp_ports], ["hider", LmgArt.hider3, null]]}
		"rocket":   # (nothing of the customisation's goes on it: no muzzle parts, grips or optics; its day sight its own)
			return {"pre": "rk_", "rail": 0.0, "sight_z": 0.0, "under": null, "muz": [], "optics": false}
		"smg":
			return {"pre": "smg_", "rail": SmgArt.RAIL_TOP, "sight_z": SmgArt.SIGHT_Z, "under": Vector2(SmgArt.UNDER_TEETH, SmgArt.UNDER_Z),
				"muz": [["sup", SmgArt.sup, SmgArt.sup_rings], ["comp", SmgArt.comp, SmgArt.comp_ports], ["hider", SmgArt.hider3, null]],
				"dot": [SmgArt.dot, SmgArt.DOT_LENS_Z, SmgArt.DOT_HOLE - 0.0003]}
	return {"pre": "m4_", "rail": M4Art.RAIL_TOP, "sight_z": M4Art.SIGHT_Z, "under": Vector2(M4Art.rail_under(), M4Art.UNDER_Z),
		"muz": [["sup", M4Art.sup, M4Art.sup_rings], ["comp", M4Art.comp, M4Art.comp_ports], ["hider", M4Art.hider3, null]]}

## an art gun's parts, made to go with it: the muzzle parts in the barrel's place (each gun's own), the grips and the laser
## on the rail under the handguard (the rifle, the SMG) or on a short rail under the pump (the shotgun: they go back with
## the pump), the optics on the rail (M4Art's, where each gun's rail is; the SMG's red dot its own). Aimed with the iron
## sights up, the gun goes down past its front sight; with an optic on, its sights fold out of the way (the rifle's and the
## SMG's laser box goes to the left rail), so the gun goes down only as far as its barrel, rails and parts need, and the
## optic stands only that much higher; or as much higher as it must to stand on its rail (the holographic sight's window
## is high over its base: on the SMG's low rail the gun goes down further for it, M.lift_sight)
func _art_parts(id: String, M: Dictionary) -> void:
	var g: Node3D = M.g; var PM := _part_mats(); var pm := M4Art.parts_mat()
	var glass: Material = PM.glass; var red: StandardMaterial3D = PM.red
	var spec := _art_spec(id); var pre: String = spec.pre; var sg := id == "shotgun"
	var so := Vector3(0, float(spec.rail) - M4Art.RAIL_TOP, float(spec.sight_z) - M4Art.SIGHT_Z)   # (M4Art's optics and grips, moved to this gun's rails)
	var uo := Vector3.ZERO if spec.under == null else Vector3(0, (spec.under as Vector2).x - M4Art.rail_under(), (spec.under as Vector2).y - M4Art.UNDER_Z)
	var add := func(slot: String, pid: String) -> Node3D:
		var p := Node3D.new(); p.visible = false; g.add_child(p); M.parts[slot][pid] = p; return p
	var put := func(p: Node3D, key: String, make: Callable, m: Material) -> MeshInstance3D: return _add(p, M4Art.built(key, make), m, Vector3.ZERO)
	var moved := func(off: Vector3, make: Callable) -> Callable: return func(k: ArtKit) -> void: k.at(off); make.call(k); k.pop()
	var dot := func(p: Node3D, r: float, at: Vector3) -> void:
		var sm := SphereMesh.new(); sm.radius = r; sm.height = r * 2; sm.radial_segments = 8; sm.rings = 4; _add(p, sm, red, at)
	var disc := func(p: Node3D, r: float, at: Vector3) -> void:
		var c := CylinderMesh.new(); c.top_radius = r; c.bottom_radius = r; c.height = 0.0004; c.radial_segments = 24; _add(p, c, glass, at, Vector3(PI / 2, 0, 0))
	# the muzzle: the can first (the parts' one dark metal), the brake, the three-prong hider
	for mz: Array in spec.muz:
		var q: Node3D = add.call("muzzle", str(mz[0])); put.call(q, pre + "mz_" + str(mz[0]), mz[1], PM.dk)   # ("mz_": not the gun's own hider's mesh)
		if mz[2] != null: put.call(q, pre + "mz_" + str(mz[0]) + "_2", mz[2], PM.dk2)
	# under the handguard or the pump: the two grips, the laser with its dot and faint beam
	if spec.under != null:
		for un: Array in [["vgrip", M4Art.vgrip], ["agrip", M4Art.agrip], ["laser", M4Art.laser]]:
			if spec.get("laser_only", false) and str(un[0]) != "laser": continue
			var u: Node3D = add.call("under", str(un[0])); put.call(u, pre + str(un[0]), moved.call(uo, un[1]), pm)
			if spec.has("urail"): put.call(u, pre + "urail", spec.urail, pm)
		var l: Node3D = M.parts.under.laser; var le := M4Art.laser_eye() + uo; dot.call(l, 0.0028, le)
		_box(l, 0.0016, 0.0016, 0.9, PM.beam, 0, le.y, le.z - 0.45).set_meta("no_clear", true)
	var at := Vector3(0, -float(MUZZLE[id][2]), float(HIP[id][3]))
	var li := _clear_without(g, at, M.iron_off); var lo := _clear_without(g, at, M.iron)
	M.lift_iron = li; M.lift_optic = lo; lift[id] = li
	M.lift_sight = {}
	if spec.has("case"):   # the bolt gun's empty case, thrown out when the bolt comes back (bolt); your right hand's place on the grip
		var cs := _add(g, M4Art.built(pre + "case", spec.case), M.art, Vector3.ZERO); cs.visible = false; cs.set_meta("no_clear", true); M.case = cs
		for i in 2: (M.hands[i] as Node3D).set_meta("p0", (M.hands[i] as Node3D).position)
	if CASES.has(id):   # the rifle's, the SMG's and the shotgun's empty cases in flight (cases, 1.74.0): the rifle's as the machine gun's, the SMG's a pistol round's, the shotgun's its red shell
		var mk: Array = [["lm_case", LmgArt.casing], ["ps_case", PistolArt.casing], ["sg_shell", ShotgunArt.shell]][["rifle", "smg", "shotgun"].find(id)]
		M.cs = {"nodes": [], "age": [], "r": [], "next": 0, "shots": -1}
		for i in int(CASES[id][0]):
			var cs := _add(g, M4Art.built(str(mk[0]), mk[1]), M.art, Vector3.ZERO); cs.visible = false; cs.set_meta("no_clear", true)
			(M.cs.nodes as Array).push_back(cs); (M.cs.age as Array).push_back(9.0); (M.cs.r as Array).push_back(0.0)
	if not spec.get("optics", true): return
	var base: float = float(MUZZLE[id][2]) + lo
	var osc: float = float(spec.get("optic_scale", 1.0))   # (a handgun's optics smaller: drawn as big, then shrunk about their foot on its rail, their windows still on the eye line)
	var ys_of := {"holo": maxf(base, float(spec.rail) + M4Art.WIN_UP * osc), "dot": base, "x2": base}   # (each optic's eye line: the holographic sight's no lower than its rail lets it)
	for pid: String in ys_of: M.lift_sight[pid] = float(ys_of[pid]) - float(MUZZLE[id][2])
	var key := func(ys: float) -> String: return "_%d" % roundi(ys * 10000.0)
	var z := M4Art.SIGHT_Z + so.z
	var drawn := func(ys: float) -> float: return float(spec.rail) + (ys - float(spec.rail)) / osc   # (the eye line it is drawn for, before it is shrunk)
	var shrink := func(p: Node3D) -> void:
		if osc == 1.0: return
		var piv := Vector3(0, float(spec.rail), z); var T := Transform3D(Basis().scaled(Vector3.ONE * osc), piv - piv * osc)
		for c in p.get_children(): (c as Node3D).transform = T * (c as Node3D).transform
	# the holographic sight: its two windows, the red ring and dot in the front one, on the eye line
	var ys: float = drawn.call(ys_of.holo)
	var p: Node3D = add.call("sight", "holo"); put.call(p, pre + "holo" + key.call(ys), moved.call(so, func(k: ArtKit) -> void: M4Art.holo(k, ys - so.y)), pm)
	var win := QuadMesh.new(); win.size = M4Art.HOLO_WIN; _add(p, win, glass, Vector3(0, ys, M4Art.HOLO_FRONT + so.z)); _add(p, win, glass, Vector3(0, ys, M4Art.HOLO_BACK + so.z))
	var ring := TorusMesh.new(); ring.inner_radius = 0.0037; ring.outer_radius = 0.0047; ring.rings = 24; ring.ring_segments = 6; _add(p, ring, red, Vector3(0, ys, M4Art.HOLO_FRONT + so.z - 0.0002), Vector3(PI / 2, 0, 0))
	dot.call(p, 0.0008, Vector3(0, ys, M4Art.HOLO_FRONT + so.z - 0.0002)); shrink.call(p)
	# the red dot: a faint lens at the tube's front, the dot in it (the gun's own red dot where it has one)
	ys = drawn.call(ys_of.dot); p = add.call("sight", "dot")
	if spec.has("dot"):
		var own: Array = spec.dot; var ys_d := ys
		put.call(p, pre + "dot" + key.call(ys), func(k: ArtKit) -> void: (own[0] as Callable).call(k, ys_d), pm)
		disc.call(p, float(own[2]), Vector3(0, ys, float(own[1]))); dot.call(p, 0.0011, Vector3(0, ys, float(own[1]) + 0.001))
	else:
		var ys_m := ys
		put.call(p, pre + "dot" + key.call(ys), moved.call(so, func(k: ArtKit) -> void: M4Art.dot(k, ys_m - so.y)), pm)
		disc.call(p, 0.0146, Vector3(0, ys, z + 0.006 - 0.032)); dot.call(p, 0.0011, Vector3(0, ys, z + 0.006 - 0.031))
	shrink.call(p)
	# the 2x: its wide front lens with a fine dark cross on it
	ys = drawn.call(ys_of.x2); var ys_x := ys
	p = add.call("sight", "x2"); put.call(p, pre + "x2" + key.call(ys), moved.call(so, func(k: ArtKit) -> void: M4Art.x2(k, ys_x - so.y)), pm)
	var fz := z + 0.008 - 0.0575; disc.call(p, 0.0186, Vector3(0, ys, fz))
	_box(p, 0.034, 0.0006, 0.0006, PM.dk, 0, ys, fz + 0.0006); _box(p, 0.0006, 0.034, 0.0006, PM.dk, 0, ys, fz + 0.0006); dot.call(p, 0.0007, Vector3(0, ys, fz + 0.0009)); shrink.call(p)
	if sg:   # what goes back with the pump: the pump itself, what hangs under it, your left hand on it
		for u in (M.parts.under as Dictionary).values(): M.pump.push_back(u)
		M.pump.push_back(M.hands[2]); M.pump.push_back(M.hands[3])
		for n: Node3D in M.pump: n.set_meta("z0", n.position.z)

## the pump gun's stroke: k from 0 (home) to 1 (all the way back, ShotgunArt.PUMP_STROKE): its pump, what hangs under it
## and your left hand go back with it
func pump(id: String, k: float) -> void:
	var dz := k * ShotgunArt.PUMP_STROKE
	for n: Node3D in models[id].get("pump", []): n.position.z = float(n.get_meta("z0")) + dz

## the bolt gun's cycle, s seconds after a shot (SniperArt.cycle), as its first picture shows it: your right hand off the
## grip onto the bolt's ball, the handle up, the bolt back (the empty case thrown out of the port, tumbling away), forward,
## the handle down as the bolt's sound plays, your hand back on the grip
func bolt(id: String, s: float) -> void:
	var M: Dictionary = models[id]; var c := SniperArt.cycle(s)
	var b := Basis(Vector3.BACK, -c.y * SniperArt.BOLT_LIFT); var pivot := Vector3(0, SniperArt.BORE, 0)
	var xf := Transform3D(b, pivot - b * pivot + Vector3(0, 0, c.z * SniperArt.BOLT_BACK))
	for n: Node3D in M.bolt: n.transform = xf
	for n: Node3D in M.bolt_slide: n.position = Vector3(0, 0, c.z * SniperArt.BOLT_BACK)
	var reach: Vector3 = (xf * SniperArt.KNOB - ((M.hands[0] as Node3D).get_meta("p0") as Vector3)) * c.x
	for i in 2: (M.hands[i] as Node3D).position = ((M.hands[i] as Node3D).get_meta("p0") as Vector3) + reach
	ArmArt.follow(M, true)
	var cs: Node3D = M.case; var te := s - SniperArt.EJECT_T
	cs.visible = te >= 0.0 and te < 0.7
	if cs.visible:
		cs.position = SniperArt.PORT + Vector3(-1.25, 0.95, 0.3) * te + Vector3(0, -4.2, 0) * te * te
		cs.rotation = Vector3(te * 11.0, te * 17.0, te * 4.0)

## the launcher's reload as its first picture shows it, k from 0 (begun) to 1 (done; below 0 when not reloading: the rocket in
## its tube while one is loaded, your left hand on the fore grip): your left hand off the grip and down out of the way (to
## 0.2), back with the next rocket, up beside the tube's mouth on your side (to 0.44), in line ahead of it (to 0.54), pushed in
## by its nose (to 0.8), then your hand on the grip again
func load_rocket(id: String, k: float, loaded: bool) -> void:
	var M: Dictionary = models[id]; var tip: Node3D = M.tip; var hand: Node3D = M.hands[2]; var arm: Node3D = M.hands[3]
	var p0: Vector3 = hand.get_meta("p0"); var a0: Vector3 = arm.get_meta("p0")
	if k < 0.0:
		tip.visible = loaded; tip.position = Vector3.ZERO; hand.position = p0; arm.position = a0; ArmArt.follow(M, false); return
	var away := p0 + Vector3(-0.18, -0.22, 0.05)   # (down to the left, where the next rocket comes from)
	var ahead := Vector3(0, 0, -RocketArt.LOAD_SLIDE); var side := ahead + Vector3(-0.15, 0, 0)
	var r := (away - RocketArt.HOLD).lerp(side, smoothstep(0.22, 0.44, k))
	if k >= 0.44: r = side.lerp(ahead, smoothstep(0.44, 0.54, k)).lerp(Vector3.ZERO, smoothstep(0.54, 0.8, k))
	tip.visible = k >= 0.22; tip.position = r if k >= 0.22 else Vector3.ZERO
	var grip := RocketArt.HOLD.lerp(RocketArt.PALM, smoothstep(0.48, 0.58, k))   # (carried under its body, then pushed by its nose)
	var h := p0.lerp(away, smoothstep(0.0, 0.2, k)) if k < 0.22 else (r + grip if k < 0.82 else RocketArt.PALM.lerp(p0, smoothstep(0.82, 1.0, k)))
	hand.position = h; arm.position = a0 + (h - p0); ArmArt.follow(M, false)

## the pistol, every frame it is in your hands, as its first picture shows it: after each shot the slide comes back and home
## (PistolArt.blowback) and the empty case flies out of the port on its right, up and back; as you reload (k from 0 to 1;
## below 0 when not reloading) the magazine drops out of the grip (from 0.04), your left hand leaves the grip (to 0.14),
## brings the next one up under it (0.2 to 0.42) and pushes it in (to 0.52), reaches over the slide's back (to 0.62), pulls
## it back (to 0.7) and lets it go home, and goes back to the grip (0.74 to 0.92)
func pistol(id: String, since_shot: float, k: float) -> void:
	var M: Dictionary = models[id]; var hand: Node3D = M.hands[2]; var arm: Node3D = M.hands[3]; var mag: Node3D = M.mag[0]; var hm: Node3D = M.hand_mag
	var p0: Vector3 = hand.get_meta("p0"); var a0: Vector3 = arm.get_meta("p0")
	var slide := PistolArt.blowback(since_shot); var h := p0
	mag.position = Vector3.ZERO; mag.visible = true; hm.visible = false
	if k >= 0.0:
		var away := p0 + Vector3(-0.1, -0.2, 0.05)   # (down to the left, where the next magazine comes from)
		var f := maxf(0.0, k - 0.04); var d := f * 0.6 + f * f * 3.0   # (the old one: let go, out of the grip and falling)
		mag.position = PistolArt.MAG_AXIS * d; mag.visible = d < 0.3
		var under := PistolArt.MAG_HOLD + PistolArt.MAG_AXIS * 0.08   # (the next one under the grip, in line with it)
		if k < 0.2: h = p0.lerp(away, smoothstep(0.0, 0.14, k))
		elif k < 0.42: h = away.lerp(under, smoothstep(0.2, 0.42, k))
		elif k < 0.52: h = PistolArt.MAG_HOLD + PistolArt.MAG_AXIS * (0.08 * (1.0 - smoothstep(0.42, 0.52, k)))
		elif k < 0.74:
			var back := smoothstep(0.62, 0.7, k)   # (pulled back by your hand, then let go: home at once)
			slide = maxf(slide, back * (1.0 - smoothstep(0.7, 0.725, k)))
			h = PistolArt.MAG_HOLD.lerp(PistolArt.RACK, smoothstep(0.52, 0.62, k)) + Vector3(0, 0, PistolArt.SLIDE_BACK * back)
		else: h = (PistolArt.RACK + Vector3(0, 0, PistolArt.SLIDE_BACK)).lerp(p0, smoothstep(0.74, 0.92, k))
		if k >= 0.14 and k < 0.52: hm.visible = true; hm.position = h - PistolArt.MAG_HOLD
		if k >= 0.52: mag.position = Vector3.ZERO; mag.visible = true
	for n: Node3D in M.bolt_slide: n.position = Vector3(0, 0, slide * PistolArt.SLIDE_BACK)
	hand.position = h; arm.position = a0 + (h - p0); ArmArt.follow(M, false)
	var cs: Node3D = M.case; var te := since_shot - 0.02   # (the case: out of the port as the slide comes back)
	cs.visible = k < 0.0 and te >= 0.0 and te < 0.6
	if cs.visible:
		cs.position = PistolArt.PORT + Vector3(0, 0, 0.016) + Vector3(0.9, 1.25, 0.35) * te + Vector3(0, -4.0, 0) * te * te
		cs.rotation = Vector3(te * 9.0, te * 15.0, te * 4.0)

## the machine gun, every frame it is in your hands (shots: how many it has fired, its count going on; k: the reload from
## 0 to 1, below 0 when not reloading), as the moving picture of it firing and reloading: after each shot the bolt carrier
## and the charging handle come back and home (LmgArt.cycle), the empty case flies out of the port on its right, up and back
## over the gun tumbling, the folded bipod's legs shake on their pivot and settle, and the gun jolts, each shot a little
## turned and rolled its own way, and as you hold the trigger its nose climbs a little while it sinks back into your shoulder.
## Your left hand is off it as it fires (down out of sight: it is held at the hip by its grip), on the fore grip when one is
## fitted. As you reload your left hand comes up to the drum and takes hold of it (to 0.07), rocks it forward out of the well
## about its front lug (to 0.14) and pulls it down and away out of sight (to 0.26), comes back up with the next one (0.36 to
## 0.47), hooks its front into the well (to 0.53) and rocks it home (to 0.58), goes up the gun's side and over its top to the
## charging handle (0.6 to 0.69), pulls it back (to 0.75) and lets it go, comes forward over the top (0.79 to 0.86), down the
## side under the handguard (to 0.95) and away (to 1); and the gun is brought up and in as the drums are changed, its nose
## up as the next one goes in, then forward as the handle is worked. Returns the view's own move: [position, rotation]
const LMG_CASES := 12
## the rifle's, the SMG's and the shotgun's empty cases (1.74.0, the skill's "effects come from the art": until then only the
## pistol, the bolt gun and the machine gun threw theirs): [how many in the air at most, when after its shot one comes out
## (the shotgun's as its pump is all the way back, Main.pump_k), its throw: right, up, back (m/s), how fast it tumbles]
const CASES := {"rifle": [6, 0.012, Vector3(1.15, 0.95, 0.35), 1.0], "smg": [8, 0.01, Vector3(1.0, 0.75, 0.12), 1.15], "shotgun": [2, 0.15, Vector3(0.8, 0.7, 0.28), 0.6]}
## where in the gun's own frame its case comes out: the port on its right (the rifle's under its dust cover, the SMG's in
## the receiver's side over the magazine, the shotgun's over the loading port)
static func case_port(id: String) -> Vector3:
	match id:
		"rifle": return Vector3(0.0176, M4Art.yp(530.0), M4Art.zp(1133.0))
		"smg": return Vector3(SmgArt.RECV_W + 0.0012, SmgArt.yp(722.0), SmgArt.zp(1440.0))
	return Vector3(ShotgunArt.RECV_W + 0.0012, ShotgunArt.yp(457.0), ShotgunArt.zp(1137.0))

## the shots fired so far taken as seen without this gun's having fired them (another gun's: its count went on meanwhile),
## so that brought up again it throws no cases, jolts not and shakes not its legs for them (1.74.0: the machine gun did)
func seen_shots(id: String, shots: int) -> void:
	var M: Dictionary = models.get(id, {})
	if M.has("lm"): M.lm.shots = shots; M.lm.smoke_shots = shots
	if M.has("cs"): M.cs.shots = shots

## the rifle's, the SMG's or the shotgun's cases (CASES), every frame it is in your hands (shots: the count going on): one
## more out of the port for each shot since the last frame, each up, to the right and back, falling and tumbling its own way
## (its own random from the shot's number: a replay throws them alike, and the game's own is not touched), gone in 0.5 s
func cases(id: String, shots: int, dt: float) -> void:
	var M: Dictionary = models.get(id, {})
	if not M.has("cs"): return
	var C: Dictionary = M.cs; var nodes: Array = C.nodes; var ages: Array = C.age; var rs: Array = C.r; var spec: Array = CASES[id]; var n := 0
	if int(C.shots) < 0 or shots < int(C.shots): C.shots = shots   # (its first frame, or a new stage: the count begun again)
	else: n = mini(shots - int(C.shots), nodes.size()); C.shots = shots
	var r := RandomNumberGenerator.new()
	for j in n:
		var ci := int(C.next); C.next = (ci + 1) % nodes.size(); r.seed = hash((shots - n + 1 + j) * 7919 + 17)
		ages[ci] = -float(spec[1]) - 0.045 * j; rs[ci] = r.randf()   # (two in one frame: the first out first, the next 45 ms after it)
	var port := case_port(id); var v: Vector3 = spec[2]; var spin: float = spec[3]
	for i in nodes.size():
		var cs: Node3D = nodes[i]; var age: float = float(ages[i]) + dt; ages[i] = age
		cs.visible = age >= 0.0 and age < 0.5
		if cs.visible:
			var cr: float = rs[i]; var c2 := fposmod(cr * 7.31, 1.0)
			cs.position = port + Vector3(v.x * (0.85 + 0.3 * c2), v.y * (0.85 + 0.3 * cr), v.z * (0.7 + 0.6 * c2)) * age + Vector3(0, -4.9, 0) * age * age
			cs.rotation = Vector3(age * 11.0 * spin + cr * 0.6, age * 16.0 * spin + cr * 0.8, age * 5.0 * spin)   # (out along the bore, its mouth forward, then end over end)
const LMG_GRAB := Vector3(-0.072, -0.03, 0.03)   # (your left hand's place on a drum it holds, from the drum's middle: on its side toward you, at its back face)
const LMG_AWAY := Vector3(-0.12, -0.34, 0.16)    # (your left hand's place off the gun as it fires, from its place under the handguard: down out of sight)
const LMG_OUT := Vector3(-0.2, -0.42, 0.07)      # (the old drum pulled down and away out of sight, the next one brought up from there)
const LMG_OVER := 2.3   # (your left hand turned over, palm down, as it works the charging handle from above: 1.106.0)
const LMG_ELBOW := Vector3(-0.55, -0.3, 0.0)     # (your left elbow as your hand works about the gun: down to the left of it, so your forearm comes in from the lower left)
func lmg(id: String, since_shot: float, shots: int, k: float, dt: float, aim: float) -> Array:
	var M: Dictionary = models[id]
	if not M.has("lm"): M.lm = {"shots": shots, "burst": 0, "first": false, "jolt_r": Vector3.ZERO, "jolt_p": Vector3.ZERO, "climb": 0.0, "leg": Vector4.ZERO,
		"case_next": 0, "case_age": [], "case_r": [], "wisp": 0.0, "wisp_t": 0.0, "cloud": 0, "fired": 0, "smoke_shots": shots, "hot_t": 0.0, "wisp_e": 0.0, "port_e": 0.0, "haze_e": 0.0}
	var L: Dictionary = M.lm
	if (L.case_age as Array).is_empty():
		for i in LMG_CASES: (L.case_age as Array).push_back(9.0); (L.case_r as Array).push_back(0.0)
	var n := 0
	if shots < int(L.shots): L.shots = shots; L.smoke_shots = shots   # (a new stage: the count begun again)
	else: n = mini(shots - int(L.shots), 6); L.shots = shots
	var r := RandomNumberGenerator.new()
	var dec := exp(-dt * 24.0); L.jolt_r = (L.jolt_r as Vector3) * dec; L.jolt_p = (L.jolt_p as Vector3) * dec   # (the last jolts dying away, before this frame's shots add theirs)
	if n > 0:
		if int(L.burst) == 0: L.first = true
		L.burst = int(L.burst) + n
	for j in n:
		var sn := shots - n + 1 + j; r.seed = hash(sn * 104729 + 3)
		L.jolt_r = (L.jolt_r as Vector3) + Vector3(r.randf_range(0.0035, 0.0075), r.randf_range(-0.006, 0.006), r.randf_range(-0.014, 0.014))
		L.jolt_p = (L.jolt_p as Vector3) + Vector3(r.randf_range(-0.003, 0.003), r.randf_range(-0.0015, 0.0025), r.randf_range(0.003, 0.006))
		var lg: Vector4 = L.leg; lg.y += r.randf_range(0.9, 1.5); lg.w += r.randf_range(-0.7, 0.7); L.leg = lg   # (the legs: their swing about the pivot and side to side)
		var ci := int(L.case_next); L.case_next = (ci + 1) % LMG_CASES; (L.case_age as Array)[ci] = -0.05 * (n - 1 - j); (L.case_r as Array)[ci] = r.randf()
		if M.has("flash_art"): (M.flash_art as MuzzleFlash).fire(sn, bool(L.first) and j == 0)
		if j == 0: L.first = false
	var firing := since_shot < 0.12
	if not firing and int(L.burst) > 0:   # (the burst over: its smoke to come, the more the longer it was)
		L.wisp = minf(1.0, float(L.burst) / 40.0); L.wisp_t = minf(2.2, 0.4 + float(L.burst) * 0.03) if int(L.burst) >= 4 else 0.0
		L.cloud = (3 if int(L.burst) >= 10 else 1) if int(L.burst) >= 4 else 0; L.burst = 0
	L.climb = move_toward(float(L.climb), minf(0.02, float(L.burst) * 0.0009), dt * 0.05) if firing else float(L.climb) * exp(-dt * 3.0)
	# the bipod's legs: a spring each way (their swing about the pivot, 13 a second, and side to side, 9), in small steps
	var lg2: Vector4 = L.leg; var steps := clampi(ceili(dt / 0.004), 1, 40); var h := dt / steps
	for st in steps:
		var w1 := TAU * 13.0; var w2 := TAU * 9.0
		lg2.y += (-w1 * w1 * lg2.x - 2.0 * 0.16 * w1 * lg2.y) * h; lg2.x += lg2.y * h
		lg2.w += (-w2 * w2 * lg2.z - 2.0 * 0.2 * w2 * lg2.w) * h; lg2.z += lg2.w * h
	L.leg = lg2
	var lb := Basis(Vector3.RIGHT, lg2.x) * Basis(Vector3.UP, lg2.z)
	for nd: Node3D in M.legs: nd.transform = Transform3D(lb, LmgArt.PIVOT - lb * LmgArt.PIVOT)
	# the cases in flight: out of the port up and back over the gun, as the moving picture's, a little to the right
	for i in LMG_CASES:
		var cs: Node3D = M.cases[i]; var age: float = (L.case_age as Array)[i] + dt; (L.case_age as Array)[i] = age
		cs.visible = age >= 0.0 and age < 0.6
		if cs.visible:
			var cr: float = (L.case_r as Array)[i]; var c2 := fposmod(cr * 7.31, 1.0)
			cs.position = LmgArt.PORT + Vector3(0.22 + 0.18 * c2, 1.55 + 0.25 * cr, 0.75 + 0.3 * c2) * age + Vector3(0, -4.9, 0) * age * age
			cs.rotation = Vector3(age * 13.0 + cr * 3.0, age * 18.0 + cr * 5.0, age * 6.0)
	# the carrier, the drum, your left hand
	var hand: Node3D = M.hands[2]; var arm: Node3D = M.hands[3]; var drum: Node3D = M.mag[0]; var hd: Node3D = M.hand_drum
	var p0: Vector3 = hand.get_meta("p0"); var a0: Vector3 = arm.get_meta("p0")
	var off_gun := p0 if bool(M.get("fore", false)) or bool(M.get("third", false)) else p0 + LMG_AWAY   # (as it fires: on the fore grip, or down out of sight; seen from behind, 1.95.0, on the gun)
	var slide := LmgArt.cycle(since_shot); var hp := off_gun; var mv_p := Vector3.ZERO; var mv_r := Vector3.ZERO
	drum.transform = Transform3D.IDENTITY; drum.visible = true; hd.visible = false
	if k >= 0.0:
		slide = 0.0
		var grab := LmgArt.DRUM_C + LMG_GRAB
		var rack := LmgArt.HANDLE + Vector3(0.008, 0.002, 0.0); var back := rack + Vector3(0, 0, LmgArt.CARRIER_BACK); var open := back + Vector3(0, 0.012, 0.004)
		var side := Vector3(-0.07, 0.012, LmgArt.HANDLE.z - 0.03)                       # (up the gun's side toward you, ahead of the drum)
		var over := Vector3(-0.005, LmgArt.RAIL_TOP + 0.05, LmgArt.HANDLE.z + 0.005)    # (over its top, to the handle on the far side)
		var front := Vector3(-0.035, LmgArt.RAIL_TOP + 0.03, -0.13)                     # (forward over the top, at the dust cover's front)
		var down := Vector3(-0.075, -0.015, -0.17)                                     # (down its side ahead of the drum)
		var under := LmgArt.SUPPORT + Vector3(-0.02, -0.015, 0.0)                       # (under the handguard)
		# the old drum: taken hold of, rocked forward about its front lug, pulled down and away out of sight
		var a := 0.36 * smoothstep(0.08, 0.14, k) + 0.18 * smoothstep(0.14, 0.26, k)
		var xo := LmgArt.drum_xf(a, LMG_OUT * smoothstep(0.14, 0.26, k))
		drum.transform = xo; drum.visible = k < 0.26
		# the next one: brought up from out of sight tilted forward, its front hooked into the well, rocked home
		var ai := 0.54 - 0.12 * smoothstep(0.36, 0.47, k); var oi := LMG_OUT.lerp(Vector3(0, -0.03, -0.004), smoothstep(0.36, 0.47, k))
		if k >= 0.47: ai = 0.42; oi = Vector3(0, -0.03, -0.004).lerp(Vector3.ZERO, smoothstep(0.47, 0.53, k))
		if k >= 0.53: ai = 0.42 * (1.0 - smoothstep(0.53, 0.58, k)); oi = Vector3.ZERO
		var xi := LmgArt.drum_xf(ai, oi)
		if k >= 0.36 and k < 0.58: hd.visible = true; hd.transform = xi
		if k >= 0.58: drum.transform = Transform3D.IDENTITY; drum.visible = true
		# your left hand
		if k < 0.07: hp = _via(off_gun, grab + Vector3(-0.06, -0.12, 0.06), grab, smoothstep(0.0, 0.07, k))   # (up from below to the drum)
		elif k < 0.26: hp = xo * grab
		elif k < 0.36: hp = LmgArt.drum_xf(0.54, LMG_OUT) * grab   # (out of sight, the next drum taken up)
		elif k < 0.58: hp = xi * grab
		elif k < 0.6: hp = grab + Vector3(0, 0.006, -0.002) * sin(PI * smoothstep(0.58, 0.6, k))   # (a last push up on it)
		elif k < 0.69: hp = _thru([grab, side, over, rack], smoothstep(0.6, 0.69, k))
		elif k < 0.79:
			slide = smoothstep(0.69, 0.75, k) * (1.0 - smoothstep(0.75, 0.765, k))   # (pulled back, then let go: home at once)
			hp = rack.lerp(back, smoothstep(0.69, 0.75, k)).lerp(open, smoothstep(0.765, 0.79, k))   # (its fingers open off it)
		elif k < 0.86: hp = _via(open, over + Vector3(-0.02, 0.0, 0.0), front, smoothstep(0.79, 0.86, k))
		elif k < 0.95: hp = _via(front, down, under, smoothstep(0.86, 0.95, k))
		else: hp = under.lerp(off_gun, smoothstep(0.95, 1.0, k))
		# the gun brought up, in toward the middle and toward you as the drums are changed (so you see them, as the picture shows
		# them), its nose up as the next one goes in; forward, still a little up, as the handle is worked
		var drums := smoothstep(0.02, 0.12, k) * (1.0 - smoothstep(0.58, 0.7, k))
		var ahead := smoothstep(0.58, 0.7, k) * (1.0 - smoothstep(0.86, 1.0, k))
		var nose := smoothstep(0.3, 0.42, k) * (1.0 - smoothstep(0.8, 0.95, k))
		mv_p = Vector3(-0.05 * drums - 0.02 * ahead, 0.09 * drums + 0.05 * ahead, 0.02 * drums - 0.03 * ahead); mv_r = Vector3(0.055 * nose, 0, 0)
	for nd: Node3D in M.bolt_slide: nd.position = Vector3(0, 0, slide * LmgArt.CARRIER_BACK)
	# your forearm: as it always sits behind your hand, or as you reload turned to reach from your elbow (as the picture's arm)
	if not arm.has_meta("b0"): arm.set_meta("b0", arm.basis)
	var sits := Transform3D(arm.get_meta("b0") as Basis, a0 + (hp - p0)); var reach := 0.0
	if k >= 0.0: reach = smoothstep(0.0, 0.05, k) * (1.0 - smoothstep(0.95, 1.0, k))
	hand.position = hp
	if reach > 0.0:
		var along := (LMG_ELBOW - hp).normalized(); var turned := Transform3D(Basis.looking_at(along, Vector3.UP), hp + along * 0.2)
		arm.transform = sits.interpolate_with(turned, reach)
	else: arm.transform = sits
	ArmArt.follow(M, false, LMG_ELBOW, reach, LMG_OVER * smoothstep(0.6, 0.68, k) * (1.0 - smoothstep(0.88, 0.96, k)))
	var ak := 1.0 - aim * 0.6
	var c: float = L.climb
	return [((L.jolt_p as Vector3) + Vector3(0, -c * 0.6, c)) * ak + mv_p, ((L.jolt_r as Vector3) + Vector3(c, 0, 0)) * ak + mv_r]

## (the machine gun's smoke: as lmg sees it) into the smoke about your gun, let out in its lens (xf: the gun's place in it):
## off the barrel while it is overheated and a while after (the browser game's: a puff every 0.06 s, twenty at most at once,
## rising slowly as they grow); with each shot a puff out of the muzzle, carried ahead and slowed, growing to a third of a
## metre and more and lasting a second and more, so that as the gun fires on they gather into a grey cloud before it, as the moving
## picture's (the burst's first the biggest); a burst over, that cloud hanging there and slowly rising, and wisps curling up
## from the muzzle and out of the port for a while, the more the longer it was; and when it runs hot, a haze off the barrel
func lmg_smoke(id: String, sm: GunSmoke, xf: Transform3D, overheat: bool, heat: float, dt: float, aim: float) -> void:
	var M: Dictionary = models[id]
	if not M.has("lm"): return
	var L: Dictionary = M.lm; var r := RandomNumberGenerator.new(); L.sr = int(L.get("sr", 0)) + 1; r.seed = hash(int(L.sr) * 7907 + 11)
	var muz := xf * Vector3(0, MUZZLE[id][1], float(M.flash_z)); var see := 1.0 - aim * 0.75
	if overheat:
		L.hot_t = float(L.hot_t) - dt
		if float(L.hot_t) <= 0.0 and sm.count("hot") < 20:
			L.hot_t = 0.06
			sm.emit(xf * Vector3(r.randf_range(-0.012, 0.012), 0.03, r.randf_range(-0.56, -0.3)), Vector3(r.randf_range(-0.025, 0.025), r.randf_range(0.05, 0.1), 0), r.randf_range(0.8, 1.2), 0.03, 0.115, 0.55, "hot")
	var fired := int(L.shots) - int(L.smoke_shots); L.smoke_shots = L.shots
	if fired > 0 and (sm.count("shot") < 14 or int(L.shots) % 2 == 0):   # (in a long burst a puff each other shot: the cloud as thick, half the puffs to draw)
		var big := 1.3 if float(L.climb) < 0.002 else 1.0
		sm.emit(muz + xf.basis * Vector3(0, 0, -0.03), xf.basis * Vector3(r.randf_range(-0.14, 0.14), r.randf_range(0.08, 0.22), r.randf_range(-0.6, -0.25)), r.randf_range(1.1, 1.6),
			0.08 * big, r.randf_range(0.36, 0.5) * big, 0.36 * big * see, "shot", 0.35)
	if int(L.get("cloud", 0)) > 0:
		for i in int(L.cloud):
			sm.emit(muz + xf.basis * Vector3(r.randf_range(-0.04, 0.04), r.randf_range(-0.01, 0.03), r.randf_range(-0.16, -0.03)), xf.basis * Vector3(r.randf_range(-0.02, 0.02), r.randf_range(0.03, 0.07), r.randf_range(-0.06, -0.01)),
				r.randf_range(2.5, 3.4), 0.2, r.randf_range(0.55, 0.7), 0.32 * maxf(0.5, float(L.wisp)) * see, "cloud", 0.08)
		L.cloud = 0
	if float(L.wisp_t) > 0.0:
		L.wisp_t = float(L.wisp_t) - dt; L.wisp_e = float(L.wisp_e) - dt; L.port_e = float(L.port_e) - dt
		var fade := clampf(float(L.wisp_t) / 0.8, 0.0, 1.0)
		if float(L.wisp_e) <= 0.0:
			L.wisp_e = 0.045
			sm.emit(muz + Vector3(0, 0.004, 0), Vector3(r.randf_range(-0.015, 0.015), r.randf_range(0.05, 0.1), r.randf_range(-0.03, 0.01)), r.randf_range(1.6, 2.4), 0.03, 0.22, 0.6 * maxf(0.35, float(L.wisp)) * fade * see, "wisp", 0.06)
		if float(L.port_e) <= 0.0:
			L.port_e = 0.11
			sm.emit(xf * (LmgArt.PORT + Vector3(0.006, 0.006, 0)), Vector3(r.randf_range(0.01, 0.04), r.randf_range(0.04, 0.08), 0), r.randf_range(0.9, 1.3), 0.014, 0.06, 0.3 * maxf(0.35, float(L.wisp)) * fade, "port", 0.05)
	if heat > 0.5 and not overheat:
		L.haze_e = float(L.haze_e) - dt
		if float(L.haze_e) <= 0.0:
			L.haze_e = 0.14
			sm.emit(xf * Vector3(r.randf_range(-0.008, 0.008), 0.024, r.randf_range(-0.52, -0.38)), Vector3(r.randf_range(-0.01, 0.01), r.randf_range(0.04, 0.07), 0), r.randf_range(0.7, 1.0), 0.02, 0.07, 0.1 * (heat - 0.5) / 0.5, "haze")

## a gun at rest, as the customisation screen shows it: whatever it was doing when the fight ended (a reload half done, the
## pistol's slide back, the cylinder swung out, the machine gun's cases in the air, its flash, its bipod's legs still shaking)
## put back as it sits in your hands between shots
func rest(id: String) -> void:
	var M: Dictionary = models[id]
	if not (M.get("pump", []) as Array).is_empty(): pump(id, 0.0)
	if not (M.get("bolt", []) as Array).is_empty(): bolt(id, 9.0)
	if M.get("tip") != null: load_rocket(id, -1.0, true)
	if M.has("hand_mag"): pistol(id, 9.0, -1.0)
	if not (M.get("cyl", []) as Array).is_empty(): revolver(id, 9.0, int(M.cyl_mag), 0, -1.0)
	if M.has("hand_drum"):
		if M.has("lm"):
			var L: Dictionary = M.lm
			for i in LMG_CASES: (L.case_age as Array)[i] = 9.0
			L.leg = Vector4.ZERO; L.jolt_r = Vector3.ZERO; L.jolt_p = Vector3.ZERO; L.climb = 0.0; L.burst = 0; L.wisp_t = 0.0; L.cloud = 0
		lmg(id, 9.0, int(M.lm.shots) if M.has("lm") else 0, -1.0, 0.0, 0.0)
		(M.flash_art as Node3D).visible = false

## a point along a curve from a through near w to b (t from 0 to 1)
static func _via(a: Vector3, w: Vector3, b: Vector3, t: float) -> Vector3:
	return a.lerp(w, t).lerp(w.lerp(b, t), t)
## a point along a smooth curve through all the points pts (t from 0 at the first to 1 at the last)
static func _thru(pts: Array, t: float) -> Vector3:
	var n := pts.size() - 1; var f := clampf(t, 0.0, 1.0) * n; var i := mini(int(f), n - 1); var u := f - i
	var a: Vector3 = pts[maxi(i - 1, 0)]; var b: Vector3 = pts[i]; var c: Vector3 = pts[i + 1]; var d: Vector3 = pts[mini(i + 2, n)]
	return b.cubic_interpolate(c, a, d, u)

## the revolving launcher, every frame it is in your hands: its cylinder turns a chamber on after each shot (as the
## shot's smoke clears: 0.05 to 0.2 s after it), and as you reload (k from 0 to 1; below 0 when not reloading) it does as its
## first picture shows: the cylinder swings out to your side on its crane (to 0.12), your right hand leaves the grip (0.1 to 0.2), brings
## two rounds at a time and pushes them into the empty chambers from behind (one pair each 0.17 from 0.3, as many as go in),
## the cylinder swings home (0.8 to 0.9) and your hand goes back to the grip. The brass of a loaded round shows in its chamber
func revolver(id: String, since_shot: float, mag: int, reserve: int, k: float) -> void:
	var M: Dictionary = models[id]
	if mag < int(M.cyl_mag): M.cyl_from = float(M.cyl_turn); M.cyl_turn = int(M.cyl_turn) + int(M.cyl_mag) - mag   # (a shot: the cylinder turns on)
	M.cyl_mag = mag
	var turn := lerpf(float(M.cyl_from), float(M.cyl_turn), smoothstep(0.05, 0.2, since_shot)) if k < 0.0 else float(M.cyl_turn)
	var swing := 0.0; var loaded := mag; var p0: Vector3 = (M.hands[0] as Node3D).get_meta("p0"); var hand_at := p0
	var held: Array = []; var push := 0.0
	if k >= 0.0:
		swing = smoothstep(0.0, 0.12, k) * (1.0 - smoothstep(0.8, 0.9, k))
		var away := p0 + Vector3(0.12, -0.16, 0.06)   # (down to the right, where the rounds come from)
		var take := mini(6 - mag, reserve); var pairs := ceili(take / 2.0)
		hand_at = p0.lerp(away, smoothstep(0.1, 0.2, k))
		for p in pairs:
			var k0 := 0.3 + p * 0.17; var n := mini(2, take - p * 2)
			if k >= k0 + 0.03: loaded = mag + mini(take, p * 2 + n)
			if k < k0 - 0.1 or k >= k0 + 0.07: continue
			var cs: Array = []; var mid := Vector3.ZERO   # (up from below to behind the two chambers, in, back down for the next)
			for q in n: var c := _chamber_at(M, mag + p * 2 + q, swing, turn); cs.push_back(c); mid += c / float(n)
			push = smoothstep(k0 - 0.02, k0 + 0.03, k)
			hand_at = away.lerp(mid + Vector3(0, 0, ROUND_BACK * (1.0 - push) + 0.035), smoothstep(k0 - 0.1, k0 - 0.03, k)).lerp(away, smoothstep(k0 + 0.03, k0 + 0.07, k))
			if k < k0 + 0.03: held = cs
		if k >= 0.86: hand_at = away.lerp(p0, smoothstep(0.86, 1.0, k))
	var xf := GlArt.cyl_xf(turn, swing)
	for n: Node3D in M.cyl: n.transform = xf
	for n: Node3D in M.crane: n.transform = GlArt.crane_xf(swing)
	for j in 6:   # (chamber j's round: loaded if it comes under the hammer within the rounds there are)
		var rd: Node3D = M.rounds[j]; rd.transform = xf; rd.visible = posmod(j - int(M.cyl_turn), 6) < loaded
	(M.hands[0] as Node3D).position = hand_at
	(M.hands[1] as Node3D).position = ((M.hands[1] as Node3D).get_meta("p0") as Vector3) + (hand_at - p0); ArmArt.follow(M, true)
	for i in 2:   # the rounds in your hand: their noses at the chambers' mouths, then pushed in
		var r: Node3D = M.hand_rounds[i]; r.visible = i < held.size()
		if r.visible: r.position = (held[i] as Vector3) + Vector3(0, 0, ROUND_BACK * (1.0 - push))
const ROUND_BACK := 0.093   # (a round held ready: its base this far behind its chamber's mouth)
## where the n-th round to fire next sits on the cylinder's back face (its chamber's middle), the cylinder turned and swung
func _chamber_at(M: Dictionary, n: int, swing: float, turn: float) -> Vector3:
	var j := posmod(n + int(M.cyl_turn), 6); var c := GlArt.chamber(j)
	return GlArt.cyl_xf(turn, swing) * Vector3(c.x, c.y, GlArt.CYL_Z1)

## the parts, built once for every gun and shown or hidden as chosen
func _parts(id: String, M: Dictionary) -> void:
	if M.has("art"): _art_parts(id, M); return
	var g: Node3D = M.g; var MT: Dictionary = MOUNT_GEO[id]; var ys: float = MUZZLE[id][2]; var mzy: float = MUZZLE[id][1]; var mzz: float = MUZZLE[id][0]
	var PM := _part_mats(); var dk: StandardMaterial3D = PM.dk; var dk2: StandardMaterial3D = PM.dk2; var tube_m: StandardMaterial3D = PM.tube
	var glass: Material = PM.glass; var red: StandardMaterial3D = PM.red; var beam: Material = PM.beam
	var add := func(slot: String, pid: String) -> Node3D:
		var p := Node3D.new(); p.visible = false; g.add_child(p); M.parts[slot][pid] = p; return p
	var dot := func(p: Node3D, r: float, at: Vector3) -> void:
		var s := SphereMesh.new(); s.radius = r; s.height = r * 2; s.radial_segments = 8; s.rings = 4; _add(p, s, red, at)
	var disc := func(p: Node3D, r: float, at: Vector3) -> void:   # a lens, facing along the barrel
		var c := CylinderMesh.new(); c.top_radius = r; c.bottom_radius = r; c.height = 0.0004; c.radial_segments = 18; _add(p, c, glass, at, Vector3(PI / 2, 0, 0))
	if MT.muzzle != null:
		var r: float = MT.muzzle.r; var L: float = MT.muzzle.len
		var q: Node3D = add.call("muzzle", "sup"); _cyl(q, r * 1.5, L, dk, 0, mzy, mzz - L / 2); _cyl(q, r * 1.55, 0.006, dk2, 0, mzy, mzz - L + 0.004)
		q = add.call("muzzle", "comp"); _cyl(q, r * 1.35, 0.04, dk, 0, mzy, mzz - 0.02)
		for dz2: float in [-0.012, -0.026]: _box(q, r * 1.6, 0.004, 0.006, dk2, 0, mzy + r * 1.3, mzz + dz2)
		q = add.call("muzzle", "hider"); _cyl(q, r * 1.2, 0.02, dk, 0, mzy, mzz - 0.01)
		for i in 3: var a := (i / 3.0) * TAU + 0.5; var pr := _box(q, 0.004, 0.004, 0.034, dk, cos(a) * r * 1.05, mzy + sin(a) * r * 1.05, mzz - 0.035); pr.rotation.z = a
	if MT.under != null:
		var uy: float = MT.under.y; var uz: float = MT.under.z
		if not MT.under.get("laserOnly", false):
			var u: Node3D = add.call("under", "vgrip"); _box(u, 0.024, 0.085, 0.028, dk2, 0, uy - 0.044, uz); _box(u, 0.028, 0.008, 0.032, dk, 0, uy - 0.003, uz); _box(u, 0.028, 0.006, 0.032, dk, 0, uy - 0.087, uz)
			u = add.call("under", "agrip"); _box(u, 0.026, 0.008, 0.06, dk, 0, uy - 0.003, uz); _box(u, 0.024, 0.032, 0.07, dk2, 0, uy - 0.022, uz + 0.004, -0.55)
		var l: Node3D = add.call("under", "laser"); _box(l, 0.02, 0.018, 0.05, dk, 0, uy - 0.012, uz); dot.call(l, 0.0028, Vector3(0, uy - 0.012, uz - 0.026))
		_box(l, 0.0016, 0.0016, 0.9, beam, 0, uy - 0.012, uz - 0.026 - 0.45).set_meta("no_clear", true)   # a faint beam out ahead of the gun
	# aimed, the gun goes down far enough to leave what you aim at in sight (with the biggest muzzle and under-barrel parts on);
	# an optic stands taller on its riser by as much, so its window is still on the eye
	lift[id] = clear_lift(g, Vector3(0, -ys, HIP[id][3]), CLEAR); var ys0 := ys; ys += lift[id]; var up: float = lift[id]
	var post := func(p: Node3D, w: float, from_y: float, z: float) -> void:   # the riser's thin post from the old sight line up to the new
		if up > 0.0005: _box(p, w, up, w, dk, 0, from_y + up / 2.0, z)
	if MT.sight != null:
		var y0: float = MT.sight.y; var z0: float = MT.sight.z
		# red dot: a short open tube on a riser, a faint lens at the front and the dot itself on the eye line
		var p: Node3D = add.call("sight", "dot"); _box(p, 0.022, maxf(0.004, ys0 - y0 - 0.012), 0.03, dk, 0, (y0 + ys0 - 0.012) / 2, z0); post.call(p, 0.008, ys0 - 0.012, z0)
		_cyl(p, 0.0135, 0.04, tube_m, 0, ys, z0, true); disc.call(p, 0.0128, Vector3(0, ys, z0 - 0.02)); dot.call(p, 0.0011, Vector3(0, ys, z0 - 0.019))
		# holographic: a square window in a frame, a red ring and dot floating in it
		p = add.call("sight", "holo"); _box(p, 0.03, maxf(0.004, ys0 - y0 - 0.017), 0.045, dk, 0, (y0 + ys0 - 0.017) / 2, z0); post.call(p, 0.008, ys0 - 0.017, z0)
		_box(p, 0.042, 0.005, 0.016, dk, 0, ys + 0.017, z0 - 0.012)
		for sx: float in [-1.0, 1.0]: _box(p, 0.005, 0.036, 0.016, dk, sx * 0.0205, ys, z0 - 0.012)
		var win := QuadMesh.new(); win.size = Vector2(0.036, 0.03); _add(p, win, glass, Vector3(0, ys, z0 - 0.014))
		var ring := TorusMesh.new(); ring.inner_radius = 0.0037; ring.outer_radius = 0.0047; ring.rings = 24; ring.ring_segments = 6; _add(p, ring, red, Vector3(0, ys, z0 - 0.0145), Vector3(PI / 2, 0, 0))
		dot.call(p, 0.0008, Vector3(0, ys, z0 - 0.0145))
		# 2x: a longer tube with flared ends on two rings, a dark crosshair on the front lens
		p = add.call("sight", "x2")
		for dz: float in [0.02, -0.02]: _box(p, 0.012, maxf(0.004, ys0 - y0 - 0.014), 0.012, dk, 0, (y0 + ys0 - 0.014) / 2, z0 + dz); post.call(p, 0.006, ys0 - 0.014, z0 + dz)
		_cyl(p, 0.0155, 0.075, tube_m, 0, ys, z0, true); _cyl(p, 0.0185, 0.014, tube_m, 0, ys, z0 + 0.04, true); _cyl(p, 0.0185, 0.014, tube_m, 0, ys, z0 - 0.04, true)
		disc.call(p, 0.015, Vector3(0, ys, z0 - 0.0375)); _box(p, 0.028, 0.0006, 0.0006, dk, 0, ys, z0 - 0.037); _box(p, 0.0006, 0.028, 0.0006, dk, 0, ys, z0 - 0.037); dot.call(p, 0.0007, Vector3(0, ys, z0 - 0.0368))

## 천리안 조준경 on this gun (1.101.0, FarArt): made the first time it is asked for (one gun alone ever carries it), where the
## gun's optics go: low on its rail (the gun is not drawn while you look through it, so nothing has to be seen over); in the
## place of the sniper rifle's own scope, and of the launcher's day sight and its straps
func _far(id: String, M: Dictionary) -> void:
	var g: Node3D = M.g; var spec := _art_spec(id); var pre: String = spec.pre; var q: Node3D
	match id:
		"sniper":
			M.own_sight = [g.get_node("sn_scope"), g.get_node("sn_rings")]
			q = FarArt.build("sn_far", SniperArt.SCOPE_Y, SniperArt.zp(2040.0), SniperArt.zp(1290.0), 0.0138, SniperArt.RAIL_TOP, [[SniperArt.RING_Z[0], 0.02], [SniperArt.RING_Z[1], 0.02]])
		"rocket":
			M.own_sight = [g.get_node("rk_sight"), g.get_node("rk_straps")]
			q = FarArt.build("rk_far", RocketArt.SIGHT_Y, RocketArt.zp(1060.0), RocketArt.zp(470.0), 0.0165, RocketArt.yp(486.0), [[RocketArt.zp(690.0), 0.026], [RocketArt.zp(860.0), 0.026]])
		_:
			var k: float = spec.get("optic_scale", 1.0); var rail: float = spec.rail; var z: float = spec.sight_z
			var ys := rail + 0.029 * k; M.lift_sight["far"] = ys - float(MUZZLE[id][2])
			q = FarArt.build(pre + "far", ys, z + 0.064 * k, z - 0.064 * k, 0.0145 * k, rail, [[z, 0.021 * k]])
	q.visible = false; g.add_child(q); M.parts.sight["far"] = q

## the gun's look: which parts show, the iron sights under an optic, the muzzle flash at the end of whatever is on the muzzle, and the paint
## (the receiver takes the colour, the furniture a darker shade of it; silver and gold are shinier)
func apply_look(id: String, s: Dictionary) -> void:
	var M: Dictionary = models[id]
	if s.sight == "far" and not (M.parts.sight as Dictionary).has("far"): _far(id, M)
	for o: Node3D in M.get("own_sight", []): o.visible = s.sight != "far"
	for slot in ["sight", "muzzle", "under"]:
		for k in M.parts[slot]: (M.parts[slot][k] as Node3D).visible = s[slot] == k
	for o in M.iron: (o as Node3D).visible = s.sight == "iron"
	var mm = MOUNT_GEO[id].muzzle
	var ext: float = 0.0 if mm == null else (mm.len if s.muzzle == "sup" else (0.04 if s.muzzle == "comp" else (0.05 if s.muzzle == "hider" else 0.0)))
	M.flash_z = MUZZLE[id][0] - ext
	if M.has("flash_art"): (M.flash_art as MuzzleFlash).set_kind(str(s.muzzle)); (M.flash_art as Node3D).position = Vector3(0, MUZZLE[id][1], M.flash_z)
	if M.has("hand_drum"): M.fore = str(s.under) in ["vgrip", "agrip"]   # (the machine gun: your left hand on its fore grip as it fires, if it has one; else off it: lmg)
	var p: Dictionary = Custom.PAINTS[Custom.paint_index(s.paint)]
	for m: StandardMaterial3D in M.body:
		var metal0: float = m.get_meta("metal"); var rough0: float = m.get_meta("rough"); var recv := metal0 >= 0.3   # the receiver is the metallic one
		if not p.has("c"): m.albedo_color = m.get_meta("color"); m.metallic = metal0; m.roughness = rough0; m.set_meta("paint", m.albedo_color); continue
		var tint := World.lin(p.c)
		if not recv: tint = Color(tint.r * 0.68, tint.g * 0.68, tint.b * 0.68)
		m.albedo_color = tint; m.set_meta("paint", tint)
		m.metallic = (p.metal if recv else p.metal * 0.6) if p.has("metal") else metal0; m.roughness = (p.rough if recv else p.rough + 0.2) if p.has("rough") else rough0
	for m: StandardMaterial3D in M.hot:
		if not m.has_meta("paint"): m.set_meta("paint", m.get_meta("color"))
	if M.has("art"):   # an art gun: its own paint, the pieces that change with an optic, its own hider under a muzzle part, its lift (each optic's own)
		M4Art.set_paint(M.art, p)
		for o in M.iron_off: (o as Node3D).visible = s.sight != "iron"
		for o in M.muzzle_base: (o as Node3D).visible = s.muzzle == "none"
		lift[id] = float(M.lift_iron) if s.sight == "iron" else float((M.lift_sight as Dictionary).get(s.sight, M.lift_optic))

## (협동) one of these guns once more, for a friend's hands: at rest, without the hands that hold it here (they stay, unseen, for where his
## go: Friend._hold), and with his own parts and paint on it, whatever is on yours (a: Custom.told's; 1.119.0, each of us brings his own).
## beneath: what a mesh of yours is made of under the elf's wind, should that be over you just now (Cloak)
func twin(id: String, a: Array, beneath: Callable) -> Node3D:
	var M: Dictionary = models[id]; rest(id)
	if a[0] == "far" and not (M.parts.sight as Dictionary).has("far"): _far(id, M)
	var n: Node3D = (M.g as Node3D).duplicate(0); var of := {}; _pair(M.g, n, of)
	var art: ShaderMaterial = null
	if M.has("art"): art = (M.art as ShaderMaterial).duplicate(); M4Art.set_paint(art, Custom.PAINTS[Custom.paint_index(a[3])]); art.set_shader_parameter("heat", 0.0)
	for o: Node in of:
		if o is MeshInstance3D: var q: Material = beneath.call(o); (of[o] as MeshInstance3D).material_override = art if art != null and q == M.art else q
	for o: Node in M.hands: (of[o] as Node3D).visible = false; of[o].set_meta("hand", true)
	n.set_meta("hands", (M.hands as Array).map(func(o: Node) -> Node: return of[o]))
	for i in 3:
		var P: Dictionary = M.parts[["sight", "muzzle", "under"][i]]
		for k: String in P: (of[P[k]] as Node3D).visible = a[i] == k
	for q: Array in [[M.iron, a[0] == "iron"], [M.get("iron_off", []), a[0] != "iron"], [M.get("own_sight", []), a[0] != "far"], [M.get("muzzle_base", []), a[1] == "none"], [M.cs.nodes if M.has("cs") else [], false]]:
		for o: Node in q[0]: (of[o] as Node3D).visible = q[1]
	return n
static func _pair(a: Node, b: Node, into: Dictionary) -> void:
	into[a] = b
	for i in mini(a.get_child_count(), b.get_child_count()): _pair(a.get_child(i), b.get_child(i), into)

## the machine gun goes red as it heats: k from 0 (cold) to 1. As the browser game's: its paint mixed towards 0x8a0d06 by
## k x 0.85 and a glow of (0.42, 0.012, 0.004) x k, both in three.js r128's linear numbers (World.lin for Godot's colours)
const HOT_RED := Color(0x8a / 255.0, 0x0d / 255.0, 0x06 / 255.0)
func heat(id: String, k: float) -> void:
	if models[id].has("art"): (models[id].art as ShaderMaterial).set_shader_parameter("heat", k); return   # (an art gun: its metal in M4Art's shader)
	for m: StandardMaterial3D in models[id].hot:
		var paint := (m.get_meta("paint", m.get_meta("color")) as Color).srgb_to_linear()   # (kept as Godot's colour: back to linear numbers to mix)
		m.albedo_color = World.lin(paint.lerp(HOT_RED, k * 0.85))
		m.emission_enabled = k > 0.01; m.emission = World.lin(Color(0.42 * k, 0.012 * k, 0.004 * k))

func show_hands(id: String, on: bool) -> void:
	for o in models[id].hands: (o as Node3D).visible = on
