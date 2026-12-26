class_name TrooperArt
extends RefCounted
## The soldiers of the final chapter ((다음 버전), the owner's: "군인 고용할수 있게해", "그래 최종장2 그렇게 만들고"): the airmen who sit at
## the guns you bought, carry the belts and hold the base beside you, and the paratroopers who come down on it. Two bodies (tools/troops
## makes them in art/troops, on MakeHuman's free bodies; the faces are nobody's), and what a man wears is switched on in the one mesh, piece by
## piece (WEAR): so one body is a rifleman, a machine gunner, a sapper, a sniper, a commander.
## One skinned mesh a man, 38 bones posed here and given to the shader in a uniform (no Skeleton3D), as ElderArt's. The mesh lies in the pose
## he stands ready in, both hands on his rifle, and every bone's turn is told from there: whatever he does, his hands stay on it.
## He stands and looks about, jogs, puts the butt to his shoulder and fires, goes down on a knee, changes a magazine, lays a charge, hangs under
## his parachute, sits at the Vulcan, climbs in and out, carries a box; struck, he starts; killed, he goes down as he was hit and his rifle
## falls beside him. All of it only shows: where he is, what he aims at and what strikes him are others' (Enemies, Gunner, Loaders, Mates).
## His own space: +z where he faces, +x his left, y up, the ground at 0.

const DIR := "res://art/troops/"
const NB := 38
enum { HIPS, SPINE, CHEST, NECK, HEAD, CLAVL, SHOL, UAL, FAL, FATL, HANDL, F1L, F2L, THUMBL, TRIGL, CLAVR, SHOR, UAR, FAR, FATR, HANDR, F1R, F2R, THUMBR, TRIGR, HIPL, THL, KNEEL, SHL, FTL, TOEL, HIPR, THR, KNEER, SHR, FTR, TOER, GUN }
const LIMBS := [[UAL, FAL, HANDL], [UAR, FAR, HANDR], [THL, SHL, FTL], [THR, SHR, FTR]]
## what each of them wears and carries (the mesh's own parts by name)
const WEAR := {"airman": ["helmet", "carbine"], "crew": ["helmet"], "loader": ["helmet", "can"],
	"rifle": ["helmet", "goggles", "mags", "pack", "rifle"], "rifle2": ["helmet", "mask", "mags", "rifle"], "rifle3": ["helmet", "mags", "pack", "rifle"], "machine": ["helmet", "mask", "boxes", "machine"],
	"sapper": ["helmet", "goggles", "mags", "satchel", "rifle"], "sniper": ["helmet", "veil", "mags", "sniper"], "chief": ["cap", "rank", "mags", "machine"]}
const GUNS := ["carbine", "rifle", "machine", "sniper"]
## (what SoldierArt's table has not, and what is another colour on a paratrooper)
const MATS := {"rig": [[0.115, 0.086, 0.050], 0.84, 0.0, 1.0, 0.45, SoldierArt.CLOTH], "scarf": [[0.088, 0.082, 0.056], 0.92, 0.0, 1.0, 0.6, SoldierArt.CLOTH], "cap": [[0.078, 0.082, 0.050], 0.88, 0.0, 0.9, 0.5, SoldierArt.CLOTH],
	"gold": [[0.62, 0.42, 0.13], 0.32, 0.9, 0.1, 0.0, SoldierArt.HARD], "veil": [[0.130, 0.118, 0.066], 0.95, 0.0, 0.6, 0.5, SoldierArt.CLOTH], "wood": [[0.165, 0.074, 0.028], 0.40, 0.0, 1.0, 0.0, SoldierArt.HARD],
	"boxgreen": [[0.046, 0.056, 0.028], 0.55, 0.0, 0.6, 0.0, SoldierArt.HARD]}
const PARA := {"strap": [[0.098, 0.074, 0.040], 0.82, 0.0, 0.8, 0.4, SoldierArt.CLOTH], "leather": [[0.050, 0.026, 0.013], 0.42, 0.0, 1.0, 0.0, SoldierArt.LEATHER], "lens": [[0.055, 0.030, 0.012], 0.06, 0.0, 0.0, 0.0, SoldierArt.HARD]}
static var bare := false                       # (some pictures: nothing drawn in anybody's hands)
const NEAR_R := 14.0; const MID_R := 34.0      # (metres: posed every frame; every other; further off, every third)

static var _men := {}; static var _shaders := {}; static var _made := 0

## what is told of a man beside his mesh: where each bone turns, how his hands lie on what he holds, how his feet stand
class Man:
	var who := ""; var mesh: ArrayMesh; var shade: ArrayMesh; var J: PackedVector3Array; var off := PackedVector3Array(); var up: PackedInt32Array; var part: PackedStringArray
	var fr: Array[Basis] = []; var ln := PackedFloat32Array(); var pole := PackedVector3Array()      # each limb's two bones' frames at rest (undone), how long they are, the way its middle joint goes out
	var g0 := Vector3.ZERO; var R0 := Basis.IDENTITY; var hold := Vector3.ZERO; var can := 0.248; var points := {}      # the rifle: its grip, its axes (left, up, muzzle), where the left hand has it (in those axes)
	var bar: Array[Vector3] = []; var bar_i: Array[Basis] = []; var free_i: Array[Basis] = []; var close: Array[Vector3] = []      # each hand, the left first: the middle of what it closes on; the frames of the bar in it and of the open hand (undone); what its fingers close about
	var toe := PackedFloat32Array(); var ankle := 0.096; var ball := 0.136; var eye := Vector3.ZERO; var tall := 1.75; var reach := 0.86

	func _init(w: String) -> void:
		who = w; mesh = Gfx.shape(DIR + w + ".res"); shade = load(DIR + w + "_shade.res"); J = mesh.get_meta("joint"); up = mesh.get_meta("up"); part = mesh.get_meta("part"); var m: Dictionary = mesh.get_meta("man")
		for b in NB: off.push_back(J[b] if up[b] < 0 else J[b] - J[up[b]])
		for i in 4:
			var a := J[LIMBS[i][0]]; var c := J[LIMBS[i][1]]; var e := J[LIMBS[i][2]]; var u := (e - a).normalized(); var p := c - (a + u * (c - a).dot(u)) if i < 2 else (m["kneecap" + "LR"[i - 2]][0] as Vector3)
			fr.push_back(ElderArt.frame(c - a, p).transposed()); fr.push_back(ElderArt.frame(e - c, p).transposed()); ln.push_back(a.distance_to(c)); ln.push_back(c.distance_to(e)); pole.push_back(p.normalized())
		var g: PackedVector3Array = m.gun; g0 = g[0]; R0 = Basis(g[1], g[2], g[3]); hold = m.hold[0]; can = m.can; eye = m.eye[0]; tall = m.height; toe = PackedFloat32Array([m.toeL, m.toeR])
		for k: String in GUNS: if m.has(k): points[k] = m[k]
		for i in 2:
			var h: PackedVector3Array = m["hand" + "LR"[i]]; bar.push_back(g0 + R0 * (hold if i == 0 else Vector3.ZERO)); bar_i.push_back(TrooperArt.axes2(R0 * (Vector3.BACK if i == 0 else m.haft[0]), h[3]).transposed()); free_i.push_back(TrooperArt.axes2(h[3], h[2]).transposed()); close.push_back(h[3].cross(h[2]).normalized())
		ankle = J[FTL].y; ball = Vector2(J[TOEL].x - J[FTL].x, J[TOEL].z - J[FTL].z).length(); reach = (ln[4] + ln[5]) * 0.988

static func forget() -> void: _men.clear()
static func man(who: String) -> Man:
	if not _men.has(who): _men[who] = Man.new(who)
	return _men[who]
static func axes2(f: Vector3, p: Vector3) -> Basis: var x := f.normalized(); var y := (p - x * p.dot(x)).normalized(); return Basis(x, y, x.cross(y))
## a rifle's axes: its muzzle along d, its top as near u as goes with that
static func bore(d: Vector3, u: Vector3) -> Basis: var z := d.normalized(); var y := (u - z * u.dot(z)).normalized(); return Basis(y.cross(z), y, z)

static func _shader(what: String) -> Shader:
	if not _shaders.has(what):
		var s := Shader.new(); var c: String
		if what == "body":
			c = SoldierArt.BODY % [MoonShadow.HAND if Gfx.fplus else MoonShadow.UNSHADOWED, Gfx.ALBEDO_GLSL, SoldierArt.BONES_GLSL + WEIGHTS_GLSL]
			c = c.replace("mt = code >> 6;", "mt = (code >> 6) & 31;").replace("posed(VERTEX, NORMAL, b, CUSTOM1);", "posed(VERTEX, NORMAL, b, weights(CUSTOM1.x)); if (((parts >> (code >> 11)) & 1) == 0) VERTEX = vec3(0.0, 0.9, 0.0);")      # (what he has not on: gone to a point inside him)
			c = c.replace("vec3 base = A.rgb;", "vec3 base = A.rgb; if (kind < 2) base *= dye;").replace("uniform float flash = 0.0;", "uniform float flash = 0.0; uniform int parts = 65535; uniform vec3 dye = vec3(1.0);")
		else: c = SHADE % (SoldierArt.BONES_GLSL + WEIGHTS_GLSL)
		s.code = c; _shaders[what] = s
	return _shaders[what]
## his bones' weights, four in one number (tools/troops/trooppack.gd): of four bytes the light renderer would hand on only the first
const WEIGHTS_GLSL := """
vec4 weights(float f) { int q = int(f + 0.25); vec3 w = vec3(float(q & 255), float((q >> 8) & 255), float(q >> 16)) / 255.0; return vec4(1.0 - w.x - w.y - w.z, w); }
"""
const SHADE := """
shader_type spatial;
render_mode cull_disabled, unshaded;
uniform int parts = 65535;
%s
void vertex() {
	int code = int(CUSTOM0.x + 0.5); ivec4 b = ivec4(CUSTOM0 + 0.5) * 3; b.x = (code & 63) * 3; vec3 n = vec3(0.0, 1.0, 0.0); posed(VERTEX, n, b, weights(CUSTOM1.x)); if (((parts >> (code >> 11)) & 1) == 0) VERTEX = vec3(0.0, 0.9, 0.0);
}
void fragment() { ALBEDO = vec3(0.0); }
"""

## one of them under parent, dressed as `kind` (WEAR); e: whose looks he is (Enemies.Foe), or null
static func make(parent: Node3D, kind: String, fx = null, e = null) -> Rig:
	if fx != null: fx.dust_ready()
	var who := "airman" if kind in ["airman", "crew", "loader"] else "para"; var r := Rig.new(); var M := man(who); r.man = M; r.kind = kind; r.fx = fx; r.e = e; _made += 1; r.rng.seed = 24002 + _made * 7919; r.shift = _made; r.root = parent
	var box := AABB(Vector3(-1.7, -0.5, -2.1), Vector3(3.4, 3.4, 4.2)); r.mi = MeshInstance3D.new(); r.mi.name = who.capitalize(); r.mi.mesh = M.mesh; r.mi.custom_aabb = box; r.mi.set_meta("body", true); r.mat = ShaderMaterial.new(); r.mat.shader = _shader("body")
	var a := PackedVector4Array(); var b := PackedVector4Array()
	for n: String in M.mesh.get_meta("mats"): var q: Array = PARA[n] if who == "para" and PARA.has(n) else MATS[n] if MATS.has(n) else SoldierArt.MATS[n]; var c: Array = q[0]; a.push_back(Vector4(c[0], c[1], c[2], q[1])); b.push_back(Vector4(q[2], q[3], q[4], q[5]))
	while a.size() < 32: a.push_back(Vector4.ZERO); b.push_back(Vector4.ZERO)
	r.mat.set_shader_parameter("mat_a", a); r.mat.set_shader_parameter("mat_b", b); var t: PackedFloat32Array = M.mesh.get_meta("tile"); r.mat.set_shader_parameter("tile", Vector2(t[0], t[1]))
	for k: String in ["mask", "skin"]: r.mat.set_shader_parameter(k + "_tex", Gfx.pic(DIR + "%s_%s.webp" % [who, k]))
	r.mat.set_shader_parameter("camo_tex", load(DIR + "para_camo.webp") if who == "para" else load(SoldierArt.DIR + "camo.webp")); r.mat.set_shader_parameter("cloth_tex", load(SoldierArt.DIR + "cloth.webp")); r.mat.set_shader_parameter("grain_tex", load(VulcanArt.DIR + "vulcan_grain.webp"))
	if not Gfx.fplus: r.mat.set_shader_parameter("eased", 0.45)
	var w := r.rng.randf_range(0.88, 1.10); r.mat.set_shader_parameter("dye", Vector3(w * r.rng.randf_range(0.97, 1.04), w, w * r.rng.randf_range(0.94, 1.03))); r.mat.set_shader_parameter("tint", Vector3.ONE * r.rng.randf_range(0.80, 1.08)); r.mat.set_shader_parameter("dust", r.rng.randf_range(0.45, 0.85))
	r.mi.material_override = r.mat; parent.add_child(r.mi)
	r.stand = MeshInstance3D.new(); r.stand.name = who.capitalize() + "Shade"; r.stand.mesh = M.shade; r.stand.custom_aabb = box; r.smat = ShaderMaterial.new(); r.smat.shader = _shader("shade"); r.stand.material_override = r.smat; parent.add_child(r.stand)
	if Gfx.fplus: r.mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; r.stand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	else: r.stand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	r.setup(); r.wear(WEAR[kind]); r.mi.tree_exiting.connect(r.gone); return r

## as a stage begins: his mesh and his shadow's drawn once, too small to see (as RhinoArt.warm)
static func warm(r: Rig) -> Array: return RhinoArt.tiny([[r.man.mesh, r.mi, r.mi.layers], [r.man.shade, r.stand, 1 << ((MoonShadow.CASTER if Gfx.fplus else Gfx.STAND_IN) - 1)]])

static func stride(s: float) -> float: return clampf(0.62 + 0.46 * s, 0.8, 3.4)
static func duty(s: float) -> float: return lerpf(0.64, 0.34, smoothstep(0.5, 5.0, s))

# springs: how stiff each is, how soon it comes to rest
const S_BACK := 0; const S_TURN := 1; const S_ROLL := 2; const S_NOD := 3; const S_HTURN := 4; const S_KICK := 5; const S_PUSH := 6; const S_BOB := 7
const SK := [150.0, 130.0, 130.0, 210.0, 190.0, 260.0, 420.0, 160.0]; const SD := [13.0, 12.0, 12.0, 15.0, 14.0, 19.0, 28.0, 12.0]
const RAISE_T := 0.34; const LOWER_T := 0.55; const KNEE_T := 0.42      # s: the butt to his shoulder; down again; down on a knee
const MAG_T := 1.7                                                     # s: a magazine changed
const TOSS_T := 1.15; const TOSS_AT := 0.50                              # s: something thrown, his arm back and over; when it leaves his hand
## the Vulcan's seat, as its frame has it (tools/vulcan/turret.py: pit, the two grips): where his hips are, his hands, his feet
const SEAT := Vector3(-0.080, 0.985, -0.655); const GRIPS := [Vector3(0.088, 0.990, -0.422), Vector3(-0.128, 0.990, -0.422)]; const RESTS := [Vector3(0.140, 0.420, -0.130), Vector3(-0.205, 0.420, -0.130)]

class Rig:
	var man: Man; var kind := ""; var e = null; var fx = null; var root: Node3D; var mi: MeshInstance3D; var mat: ShaderMaterial; var stand: MeshInstance3D; var smat: ShaderMaterial; var has := []; var gun := ""; var can := false      # (gun: which of GUNS he carries; can: the box)
	var rng := RandomNumberGenerator.new()      # his own: how he looks never draws on the fights' numbers
	var J: PackedVector3Array; var off: PackedVector3Array; var up_of: PackedInt32Array
	var tick := 0; var shift := 0; var acc := 0.0; var clock := 0.0; var fresh := true; var seen := true; var far := 0.0; var flash_on := false
	var P := PackedVector3Array(); var G: Array[Basis] = []; var rows := PackedVector4Array(); var sx := PackedFloat32Array(); var sv := PackedFloat32Array()
	# ---- what he is told: where he is, which way he faces, and what he is about ----
	var pos := Vector3.ZERO; var yaw := 0.0; var size := 1.0; var live := true; var ground := Callable()      # (ground: how high it is at x, z, where it is not level: his feet find it)
	var aims := false; var mark := Vector3.INF      # his rifle at his shoulder; what he looks at (the world's)
	var knee := false                               # down on a knee
	var limp := false                               # (shot, and still hanging under his parachute: his head on his chest)
	var sal := 0.0                                  # (how far his right hand is up at his brow: act "salute")
	var act := ""                                   # "" on his feet; "work" both hands at something before him; "lay" a charge on the ground; "hang" under a parachute; "carry" the box; "bare" his hands empty; "salute"
	var seat := 0.0; var seat_pitch := 0.0; var seat_rest := false; var spot := Vector3.ZERO; var spot_yaw := 0.0      # at the Vulcan (0 beside it .. 1 in its seat; pos and yaw are then the gun's); how far up it points; nothing to do; and where on the ground he climbs in from, or down to
	var shake := 0.0                                # (the gun he sits at is firing)
	var led := false; var phone := false            # (led: of a foe, somebody else says what he aims at and is about: Skirmish)
	var laid := Vector3(0.44, 0.122, 0.16)          # where his box stands when it is not in his hands (his own space)
	# how he goes
	var last := Vector3.ZERO; var vel := Vector3.ZERO; var was_vel := Vector3.ZERO; var moving := false; var back := false; var trod := 0; var ph := 0.0; var run_k := 0.0; var hip_y := 0.0; var stood := 0.0; var drop := 0.0
	var at: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]; var turned := PackedFloat32Array([0, 0]); var tilt := PackedFloat32Array([0, 0]); var lift := PackedFloat32Array([0, 0]); var on := [true, true]
	var put := false; var from: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]; var fturn := PackedFloat32Array([0, 0]); var ftilt := PackedFloat32Array([0, 0]); var own := PackedFloat32Array([1, 1])
	# what he does with his rifle
	var up := 0.0; var low := 0.0; var pitch := 0.0; var side := 0.0; var look := 0.0; var nod := 0.0; var gaze := Vector2.ZERO; var gaze_t := 0.0; var mag_t := -1.0; var thr := -1.0; var shots := 0; var flame := 0.0; var busy := 0.0; var bare := 0.0; var box := 0.0; var hung := 0.0
	# falling
	var fell := -1.0; var way := -1.0; var over := 0.0; var struck := Vector3.ZERO; var thud := false; var p0 := PackedVector3Array(); var g0: Array[Quaternion] = []; var gun_at := Vector3.ZERO; var gun_v := Vector3.ZERO; var gun_q := Quaternion.IDENTITY; var gun_w := Vector3.ZERO; var loose := false; var gun_down := false; var _t := 0.0

	func setup() -> void:
		J = man.J; off = man.off; up_of = man.up; P.resize(NB); rows.resize(129); sx.resize(SK.size()); sv.resize(SK.size())
		for b in NB: G.push_back(Basis.IDENTITY); P[b] = J[b]
		for i in 129: rows[i] = Vector4(1 if i % 3 == 0 else 0, 1 if i % 3 == 1 else 0, 1 if i % 3 == 2 else 0, 0)
		clock = rng.randf() * 20.0; ph = rng.randf(); gaze_t = rng.randf_range(0.5, 4.0)
		if e != null: pos = e.pos; yaw = e.yaw; size = e.scale
		last = pos; stood = yaw; _afresh(); _skin()
	func gone() -> void: e = null; fx = null
	## what he has on and in his hands (the mesh's parts by name)
	func wear(what: Array) -> void:
		has = what; gun = ""; can = what.has("can"); var m := 1
		for n: String in what:
			if n in GUNS: gun = n
			if not (TrooperArt.bare and n in GUNS): m |= 1 << man.part.find(n)
		mat.set_shader_parameter("parts", m); smat.set_shader_parameter("parts", m)
	func around(horizon: Color, zenith: Color, ground: Color) -> void: mat.set_shader_parameter("horizon", Vector3(horizon.r, horizon.g, horizon.b)); mat.set_shader_parameter("zenith", Vector3(zenith.r, zenith.g, zenith.b)); mat.set_shader_parameter("ground", Vector3(ground.r, ground.g, ground.b))
	func band() -> int: var d := far * Gfx.seem; return 0 if d < NEAR_R else (1 if d < MID_R else 2)
	func shade() -> void:
		var cast: bool = seen and tick > 1 and (e.casts == 1 if e != null else far < 90.0); var want := Gfx.stand_layers(cast)
		if stand.layers != want: stand.layers = want
		if stand.visible != cast: stand.visible = cast
	func glow(kind_: String) -> void:
		var f := kind_ == "flash"
		if f != flash_on: flash_on = f; mat.set_shader_parameter("flash", 0.6 if f else 0.0)

	## a foe's, each frame he is drawn (Enemies.update); shown: whether any of him can be in the picture (Enemies.in_picture)
	func sync(dt: float, cam: Transform3D, shown := true) -> void:
		pos = e.pos; yaw = e.yaw; size = e.scale; live = e.alive
		if not led: aims = e.alive and e.state == "engage" and e.alert and float(e.hold_t) <= 0.0; if e.alert: mark = cam.origin
		go(dt, cam, e.dist * e.lens, shown)
	## and any other's: by what he was told
	func go(dt: float, cam: Transform3D, d: float, shown := true) -> void:
		tick += 1; acc += dt; clock += dt; far = d; shade(); var clear := fell >= 0.0 or act == "hang" or not within(cam.origin); if mi.visible != clear: mi.visible = clear
		if (tick + shift) % (band() + 1) != 0: return
		if (not shown or (pos - cam.origin).dot(-cam.basis.z) < -5.0) and not fresh: return      # (behind you, or outside the picture: he waits)
		var real := acc; acc = 0.0; var st := minf(real, 0.1); fresh = false; _feet(st, real); _hands(st); _springs(st); _pose(st); _skin()

	## whether an eye is inside him: he is not drawn to it then (it would see him from within), only the shade he throws
	func within(o: Vector3) -> bool: return absf(o.x - pos.x) < 0.42 * size and absf(o.z - pos.z) < 0.42 * size and o.y > pos.y - 0.2 and o.y < pos.y + 2.0 * size

	func _springs(dt: float) -> void:
		var n := int(ceil(dt / 0.02)); var h := dt / maxf(1.0, n)
		for k in n: for i in sx.size(): sv[i] += (-SK[i] * sx[i] - SD[i] * sv[i]) * h; sx[i] += sv[i] * h
	func _own(p: Vector3) -> Vector3: var c := cos(yaw); var s := sin(yaw); var d := (p - pos) / size; return Vector3(d.x * c - d.z * s, d.y, d.x * s + d.z * c)
	func _world(p: Vector3) -> Vector3: var c := cos(yaw); var s := sin(yaw); return pos + Vector3(p.x * c + p.z * s, p.y, -p.x * s + p.z * c) * size

	# ---- his feet: they stand where they stand, each print kept in the world till that foot lifts ----
	## where a foot stands when he does (his own space), and which way it points: ready; aiming, the left one ahead; on a knee, the right one behind on its toes
	func _stance(i: int) -> Vector3:
		var k := smoothstep(0.0, 1.0, up); var q := smoothstep(0.0, 1.0, low); var j := J[LIMBS[i + 2][2]]; var a := Vector3(j.x, 0.0, j.z).lerp(Vector3(0.150, 0, 0.235) if i == 0 else Vector3(-0.150, 0, -0.205), k); return a.lerp(Vector3(0.150, 0, 0.300) if i == 0 else Vector3(-0.135, 0, -0.420), q)
	func _toe(i: int) -> float: return lerpf(lerpf(man.toe[i], 0.06 if i == 0 else -0.72, up), 0.05 if i == 0 else -0.16, low)
	func _afresh() -> void:
		stood = yaw; moving = false; vel = Vector3.ZERO; was_vel = Vector3.ZERO
		for i in 2: at[i] = _world(_stance(i)); at[i].y = _gy(at[i]); turned[i] = yaw + _toe(i); tilt[i] = 0.0; lift[i] = 0.0; on[i] = true; own[i] = 1.0
	func _gy(p: Vector3) -> float: return ground.call(p.x, p.z) if ground.is_valid() else pos.y
	func _feet(dt: float, real: float) -> void:
		var d := pos - last; last = pos
		if seat > 0.0: moving = false; run_k = 0.0; hip_y = 0.0; vel = Vector3.ZERO; was_vel = vel; put = false; return
		if not put or d.length_squared() > 2.25 or real > 0.5: put = true; _afresh(); return
		was_vel = vel; vel = vel.lerp(Vector3(d.x, 0.0, d.z) / maxf(real, 0.001), 1.0 - exp(-dt * 13.0)); var s := vel.length() / size
		moving = s > (0.28 if moving else 0.5); run_k = lerpf(run_k, clampf((s - 0.4) / 2.6, 0.0, 1.0) if moving else 0.0, 1.0 - exp(-dt * 8.0))
		if moving:
			var wd := vel.normalized(); var w := wrapf(atan2(wd.x, wd.z) - yaw, -PI, PI); back = absf(w) > (1.5 if back else 1.85); var t := wrapf(w + PI, -PI, PI) if back else w
			hip_y = lerpf(hip_y, clampf(t * 0.72, -0.85, 0.85), 1.0 - exp(-dt * 8.0)); stood = yaw; var st := TrooperArt.stride(s); var du := TrooperArt.duty(s); var c := du * st; var hy := yaw + hip_y; var left := Basis(Vector3.UP, hy).x; var fw := 0.0 if back else clampf(cos(t), 0.0, 1.0)
			ph = fposmod(ph + s * dt / st, 1.0); var wide := lerpf(0.115, 0.075, run_k); var a0 := -0.54 * c; var a1 := 0.46 * c; var away := (1.0 - du) * st
			for i in 2:
				var q := fposmod(ph + 0.5 * i, 1.0); var sg := 1.0 if i == 0 else -1.0; var sd := left * (wide * sg * size); own[i] = 1.0; var ty := hy + 0.10 * sg
				if q < du:
					var g := q / du
					if not on[i]: on[i] = true; trod += 1; at[i] = pos + wd * ((a1 - q * st) * size) + sd; turned[i] = ty
					lift[i] = 0.0; at[i].y = _gy(at[i]); tilt[i] = lerpf(tilt[i], (0.62 * smoothstep(0.52, 1.0, g) * lerpf(0.55, 1.0, run_k) - 0.17 * (1.0 - smoothstep(0.0, 0.22, g))) * fw + (0.3 * (1.0 - smoothstep(0.0, 0.35, g)) if back else 0.0), 1.0 - exp(-dt * 30.0))
				else:
					var u := (q - du) / (1.0 - du)
					if on[i]: on[i] = false; from[i] = at[i] - (pos + wd * (a0 * size) + sd); ftilt[i] = tilt[i]; fturn[i] = turned[i]
					var u2 := u * u; var u3 := u2 * u; var along := lerpf(a0, a1, 3.0 * u2 - 2.0 * u3) - away * ((u3 - 2.0 * u2 + u) * 0.5 + (u3 - u2) * 0.55)
					at[i] = pos + wd * (along * size) + sd + from[i] * (1.0 - smoothstep(0.0, 0.7, u)); at[i].y = lerpf(at[i].y, _gy(at[i]), 1.0 - exp(-dt * 22.0)) if ground.is_valid() else pos.y; lift[i] = (0.035 + 0.036 * s) * pow(sin(PI * pow(u, 0.8)), 1.2); turned[i] = lerp_angle(fturn[i], ty, smoothstep(0.0, 0.7, u))
					tilt[i] = lerpf(lerpf(ftilt[i], (0.35 + 0.17 * s) * fw, smoothstep(0.0, 0.3, u)), -0.17 * fw, smoothstep(0.35, 0.95, u))
			return
		if absf(wrapf(yaw - stood, -PI, PI)) > 0.55: stood = yaw      # (standing: they stay as he turns, and step round one after the other once he has turned too far for them)
		hip_y = lerpf(hip_y, clampf(wrapf(stood - yaw, -PI, PI), -0.6, 0.6) - 0.26 * up * (1.0 - low) - 0.10 * low, 1.0 - exp(-dt * 7.0)); var c2 := cos(stood); var s2 := sin(stood); var worst := -1; var most := 1.0
		for i in 2:
			var q := _stance(i); var to := pos + Vector3(q.x * c2 + q.z * s2, 0.0, -q.x * s2 + q.z * c2) * size; to.y = _gy(to); var ty := stood + _toe(i); var heel := 1.12 * low if i == 1 else 0.0
			if own[i] < 1.0:
				own[i] = minf(1.0, own[i] + dt / 0.22); var k := smoothstep(0.0, 1.0, own[i]); at[i] = from[i].lerp(to, k); turned[i] = lerp_angle(fturn[i], ty, k); lift[i] = 0.05 * sin(PI * own[i]) + (1.0 - k) * lift[i] * 0.5; tilt[i] = lerpf(ftilt[i], heel, k) + 0.28 * sin(PI * own[i]); on[i] = own[i] >= 1.0
			else:
				tilt[i] = lerpf(tilt[i], heel, 1.0 - exp(-dt * 14.0)); lift[i] = lerpf(lift[i], 0.0, 1.0 - exp(-dt * 14.0)); at[i].y = _gy(at[i])
				var off_ := Vector2(at[i].x - to.x, at[i].z - to.z).length() / (0.075 * size) + absf(wrapf(turned[i] - ty, -PI, PI)) / 0.5 + (2.0 if not on[i] else 0.0)
				if off_ > most: most = off_; worst = i
		if worst >= 0 and own[1 - worst] >= 1.0: own[worst] = 0.0; from[worst] = at[worst]; fturn[worst] = turned[worst]; ftilt[worst] = tilt[worst]; on[worst] = false

	# ---- the rifle up and down, a knee to the ground, a magazine, his hands to other things ----
	func _hands(dt: float) -> void:
		var a := aims and live and mag_t < 0.0 and thr < 0.0; up = move_toward(up, 1.0 if a else 0.0, dt / (RAISE_T if a else LOWER_T)); low = move_toward(low, (0.42 if moving else 1.0) if knee or act == "lay" else 0.0, dt / KNEE_T); flame = maxf(0.0, flame - dt / 0.09)
		if mag_t >= 0.0: mag_t += dt; if mag_t > MAG_T: mag_t = -1.0
		if thr >= 0.0: thr += dt; if thr > TOSS_T: thr = -1.0
		busy = move_toward(busy, 1.0 if act in ["work", "lay"] else 0.0, dt / 0.35); hung = 1.0 if act == "hang" else move_toward(hung, 0.0, dt / 0.35); box = move_toward(box, 1.0 if act == "carry" else 0.0, dt / 0.55); sal = move_toward(sal, 1.0 if act == "salute" else 0.0, dt / 0.45); bare = move_toward(bare, 1.0 if act in ["bare", "work", "salute"] or gun == "" and act != "carry" else 0.0, dt / (0.55 if can else 0.35))
		var ac := (vel - was_vel) / maxf(dt, 0.001); sv[S_BOB] -= clampf(ac.x * sin(yaw) + ac.z * cos(yaw), -20.0, 20.0) * dt * 0.7
	func reload() -> void: if mag_t < 0.0: mag_t = 0.0
	## something thrown overarm: it leaves his right hand (palm) TOSS_AT s from now
	func toss() -> void: if thr < 0.0: thr = 0.0
	func palm() -> Vector3: return _world(P[HANDR] + G[HANDR] * (man.bar[1] - J[HANDR]))

	# ---- every bone, for this moment ----
	func _on(b: int, turn: Basis) -> void: var a := up_of[b]; P[b] = P[a] + G[a] * off[b]; G[b] = G[a] * turn
	## a limb (LIMBS) from where its top joint is to w, its middle joint out toward `pole`
	func _limb(i: int, w: Vector3, pole: Vector3, y0 := -9.0) -> void:
		var L: Array = LIMBS[i]; var s := P[L[0]]; var l1 := man.ln[i * 2]; var l2 := man.ln[i * 2 + 1]; var to := w - s; var d := clampf(to.length(), absf(l1 - l2) + 0.02, l1 + l2 - 0.0012); var u := to.normalized()
		var a := (l1 * l1 - l2 * l2 + d * d) / (2.0 * d); var h := sqrt(maxf(0.0, l1 * l1 - a * a)); var pp := pole - u * pole.dot(u); pp = pp.normalized() if pp.length_squared() > 1e-8 else Vector3.BACK
		var m := s + u * a + pp * h; var n := s + u * d
		if m.y < y0: m = Hero.off_floor(s, m, n, y0); pp = m - s - u * (m - s).dot(u); pp = pp if pp.length_squared() > 1e-6 else pole
		P[L[1]] = m; P[L[2]] = n; G[L[0]] = ElderArt.frame(m - s, pp) * man.fr[i * 2]; G[L[1]] = ElderArt.frame(n - m, pp) * man.fr[i * 2 + 1]
	## where the wrist of hand i is and how it is turned with a bar in its fist: the bar's middle, its way from the little finger to the first, and the way the knuckles go on from the wrist
	func _grab(i: int, at_: Vector3, along: Vector3, on_: Vector3) -> Transform3D: var q := TrooperArt.axes2(along, on_) * man.bar_i[i]; return Transform3D(q, at_ - q * (man.bar[i] - J[HANDL if i == 0 else HANDR]))
	## an open hand: its wrist, the way its fingers go, the way its palm looks
	func _open(i: int, w: Vector3, f: Vector3, palm: Vector3) -> Transform3D: return Transform3D(TrooperArt.axes2(f, palm) * man.free_i[i], w)
	static func mix(a: Transform3D, b: Transform3D, k: float) -> Transform3D: return a if k <= 0.0 else (b if k >= 1.0 else Transform3D(Basis(a.basis.get_rotation_quaternion().slerp(b.basis.get_rotation_quaternion(), k)), a.origin.lerp(b.origin, k)))

	func _pose(dt: float) -> void:
		var go := run_k; var sw := cos(TAU * ph) * go; var k := smoothstep(0.0, 1.0, up); var dn := smoothstep(0.0, 1.0, low); var br := sin(clock * 1.8) * 0.010 * (1.0 - 0.5 * k); var s1 := smoothstep(0.0, 1.0, seat); var tall := man.tall / 1.7679; var stoop := 4.0 * box * (1.0 - box) if can else 0.0
		# the hips: over his feet, down as far as a planted leg asks, up and down with each step
		var bob := -(0.010 + 0.020 * go) * cos(2.0 * TAU * (ph - 0.16)) * clampf(go * 3.0, 0.0, 1.0); var f0 := _own(at[0]); var f1 := _own(at[1]); var mid := (f0 + f1) * 0.5
		var hp := J[HIPS] + Vector3(0.0, bob - 0.035 * go - 0.022 * k - 0.26 * stoop, -0.10 * stoop)
		if moving: hp.x += 0.018 * go * sin(TAU * (ph + 0.08)) * (1.0 - 0.5 * go); hp.y -= 0.22 * dn; hp.z += 0.04 * go
		else: hp.x += mid.x + 0.014 * sin(clock * 0.43) * (1.0 - k); hp.z += mid.z - 0.0175; hp = hp.lerp(Vector3(mid.x * 0.6 - 0.015, 0.470 * tall, mid.z + 0.075), dn)
		var hb := Basis.from_euler(Vector3(0.02 + 0.07 * go + (0.10 if moving else 0.06) * dn, hip_y + 0.10 * sw, 0.03 * go * sin(TAU * (ph + 0.05)))); var ank: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]; var need := 0.0
		if hung > 0.0: hp = J[HIPS] + Vector3(0.0, 0.02 * sin(clock * 1.3), 0.0); hb = Basis.from_euler(Vector3(-0.10 + 0.05 * sin(clock * 1.1), 0.0, 0.04 * sin(clock * 0.9)))
		for i in 2:
			var sg := 1.0 if i == 0 else -1.0; var o := f0 if i == 0 else f1; var ty := wrapf(turned[i] - yaw, -PI, PI); var a := tilt[i]; var toe0 := man.toe[i]
			if hung > 0.0: o = Vector3(0.10 * sg, 0.0, 0.03 * sg + 0.05 * sin(clock * 1.7 + sg)); ty = 0.12 * sg; a = 0.55
			var B := man.ball; var H := man.ankle; var ca := cos(a); var sa := sin(a); var fd := Vector3(sin(ty), 0.0, cos(ty)); var ahead := B - B * ca + H * sa if a > 0.0 else -0.060 + 0.060 * ca + H * sa; var high := H * ca + (B * sa if a > 0.0 else -0.060 * sa)
			ank[i] = Vector3(o.x, o.y + lift[i] + high, o.z) + fd * ahead; var ax := Basis(Vector3(cos(toe0), 0.0, -sin(toe0)), a); var yw := Basis(Vector3.UP, ty - toe0); G[FTL if i == 0 else FTR] = yw * ax
			G[TOEL if i == 0 else TOER] = yw * Basis(Vector3(cos(toe0), 0.0, -sin(toe0)), minf(a, 0.0) + (a * 0.6 if not on[i] and a > 0.0 else 0.0))
			if hung > 0.0: ank[i].y += 0.05 + 0.04 * sg; continue
			var j := hp + hb * off[THL if i == 0 else THR]; var r2 := man.reach * man.reach - Vector2(j.x - ank[i].x, j.z - ank[i].z).length_squared(); if on[i]: need = maxf(need, j.y - ank[i].y - sqrt(maxf(r2, 0.04)))
		drop = move_toward(drop, maxf(need, lerpf(drop, need, 1.0 - exp(-dt * 12.0))), dt * 3.2) if s1 <= 0.0 else 0.0; hp.y -= minf(drop, 0.35)
		if s1 > 0.0: _climb(ank); hp = P[HIPS]; hb = G[HIPS]      # (into the seat, or out of it)
		P[HIPS] = hp; G[HIPS] = hb
		# where he looks, and what he aims at
		var want := gaze.x; var wp := gaze.y; var pt := 0.0; var sy := 0.0
		if mark.is_finite():
			var to := _own(mark); var fl := Vector2(to.x, to.z).length(); var eye := hp.y + (man.eye.y - J[HIPS].y) * lerpf(1.0, 0.94, dn)
			if fl > 0.3: want = clampf(atan2(to.x, to.z), -1.25, 1.25); wp = clampf(-atan2(to.y - eye, fl), -0.8, 0.6); pt = clampf(atan2(to.y - eye + 0.10, fl), -0.8, 0.9); sy = clampf(want, -0.45, 0.45)
		if not mark.is_finite() or s1 > 0.0:
			gaze_t -= dt; if gaze_t <= 0.0: gaze_t = rng.randf_range(1.2, 4.5); gaze = Vector2(rng.randf_range(-0.75, 0.75), rng.randf_range(-0.10, 0.06)) * (0.35 if busy > 0.5 else 1.0)
		if s1 > 0.5: want = gaze.x if seat_rest else 0.0; wp = 0.05 if seat_rest else -seat_pitch
		if busy > 0.5: want *= 0.4; wp = 0.50
		if limp: want = 0.3; wp = 0.75
		look = lerpf(look, want, 1.0 - exp(-dt * 6.0)); nod = lerpf(nod, wp, 1.0 - exp(-dt * 7.0)); pitch = lerpf(pitch, pt, 1.0 - exp(-dt * 10.0)); side = lerpf(side, sy, 1.0 - exp(-dt * 12.0))
		# the trunk: leaning into his run; half turned from what he aims at, the left shoulder to it
		var turn := (-0.46 * k + side * k) * (1.0 - s1); var ct := turn - hip_y * (1.0 - s1) - 0.20 * sw + sx[S_TURN]; var lean := 0.17 * go + 0.10 * k + 0.12 * dn * (1.0 - 0.5 * k) + (0.62 if act == "lay" else 0.24) * busy * (1.0 + 0.10 * sin(clock * 5.1)) + br * 0.6 - sx[S_BACK] - sx[S_BOB] * 0.12 - pitch * 0.35 * k - 0.10 * hung + 0.85 * stoop
		if thr >= 0.0: var u := thr / TOSS_T; var wind := smoothstep(0.0, 0.30, u) * (1.0 - smoothstep(0.32, 0.46, u)); var fling := smoothstep(0.32, 0.46, u) * (1.0 - smoothstep(0.60, 1.0, u)); ct += 0.50 * fling - 0.62 * wind; lean += 0.30 * fling - 0.18 * wind
		if s1 > 0.0: lean = lerpf(lean, 0.10 - 0.30 * maxf(0.0, seat_pitch) + (0.06 if seat_rest else 0.0) + shake * 0.012 * sin(clock * 97.0), s1); ct = lerpf(ct, 0.06 * sin(clock * 0.7), s1)
		_on(SPINE, Basis.from_euler(Vector3(lean * 0.45, ct * 0.45, sx[S_ROLL] * 0.5 - hb.x.y * 0.6))); _on(CHEST, Basis.from_euler(Vector3(lean * 0.55 + br, ct * 0.55, sx[S_ROLL] * 0.5 - hb.x.y * 0.4)))
		var hy := look - ct - hip_y * (1.0 - s1); var tip := lean + 0.02 + 0.07 * go; _on(NECK, Basis.from_euler(Vector3(0.20 * k - tip * 0.40 + nod * 0.35, hy * 0.42, 0.10 * k)))
		_on(HEAD, Basis.from_euler(Vector3(0.10 * k - tip * 0.55 + nod * 0.65 + sx[S_NOD] + 0.02 * go * sin(2.0 * TAU * ph), hy * 0.58 + sx[S_HTURN], 0.13 * k + sx[S_ROLL] * 0.5)))
		_on(CLAVL, Basis.from_euler(Vector3(0.0, -0.24 * k - 0.04 * sw, 0.05 * k + br))); _on(CLAVR, Basis.from_euler(Vector3(0.0, 0.16 * k - 0.04 * sw, -0.16 * k - br))); _on(UAL, Basis.IDENTITY); _on(UAR, Basis.IDENTITY)
		_arms(k, go, sw, dn, s1); _legs(ank, dn, s1)

	## what he holds, and both hands on it or at something else
	func _arms(k: float, go: float, sw: float, dn: float, s1: float) -> void:
		var C := G[CHEST]; var c0 := P[CHEST]; var R0 := man.R0; var tall := man.tall / 1.7679
		# across his chest: as he stands; jogging it swings a little with him; on a knee, or with a hand busy, lower
		var o := man.g0 - J[CHEST] + Vector3(0.012 * sw, -0.02 * go - 0.020 * absf(sw) + sx[S_BOB] * 0.02 - 0.05 * dn, 0.012 * sw - 0.03 * busy); var A := C * Basis.from_euler(Vector3(0.10 * go + 0.05 * sw + sx[S_BOB] * 0.10, 0.10 * sw, 0.05 * sw)) * R0; var g := c0 + C * o
		if k > 0.0:   # the butt in the hollow of his shoulder, the sights before his eye
			var a := pitch + sx[S_KICK]; var d := Vector3(sin(side) * cos(a), sin(a), cos(side) * cos(a)); var B := TrooperArt.bore(d, Vector3(-0.05, 1.0, 0.0)); var hollow := P[UAR] + C * (Vector3(0.108, 0.060, 0.055) * tall); var ag := hollow - B * Vector3(0.0, 0.030, -0.305 * tall) - d * sx[S_PUSH]
			g = g.lerp(ag, k); A = Basis(A.get_rotation_quaternion().slerp(B.get_rotation_quaternion(), k))
		if hung > 0.0: var ha := C * TrooperArt.bore(Vector3(-0.35, -0.90, 0.25), Vector3(0.2, 0.2, 1.0)); g = g.lerp(c0 + C * Vector3(-0.05, 0.06, 0.26), hung); A = Basis(A.get_rotation_quaternion().slerp(ha.get_rotation_quaternion(), hung))
		if mag_t >= 0.0: var m := smoothstep(0.0, 0.18, mag_t) * (1.0 - smoothstep(MAG_T - 0.25, MAG_T, mag_t)); A = A * Basis.from_euler(Vector3(-0.32 * m, 0.0, 0.42 * m)); g.y -= 0.03 * m
		var Rb := C.x; var fwd := (C.z * Vector3(1, 0, 1)).normalized(); var lt := Vector3.UP.cross(fwd)
		if can: g = laid * tall; A = Basis(Vector3(cos(0.5), 0, -sin(0.5)), Vector3.UP, Vector3(sin(0.5), 0, cos(0.5)))      # (beside him on the ground)
		if box > 0.0: g = g.lerp(c0 + fwd * (0.33 + 0.01 * sw) + Vector3(0, -0.36 - 0.014 * absf(sw) + 0.02 * go, 0), box); A = Basis(A.get_rotation_quaternion().slerp(Basis(lt, Vector3.UP, fwd).get_rotation_quaternion(), box))
		var T := A * R0.transposed(); G[GUN] = T; P[GUN] = g; var R := Transform3D(T, g + T * (J[HANDR] - man.g0)); var L := Transform3D(T, g + T * (J[HANDL] - man.g0)); var open_l := 0.0; var open_r := 0.0
		# his elbows: as he stands, out and down
		var pr := (C * man.pole[1]).lerp(Vector3(-0.75, -0.75, -0.35), k); var pl := (C * man.pole[0]).lerp(Vector3(0.30, -1.0, -0.05), k)
		if mag_t >= 0.0:   # the left hand to the magazine, down to his pouch, up with the next
			var u := mag_t / MAG_T; var mg := g + A * Vector3(0.0, -0.075, 0.125); var pouch := c0 + C * Vector3(0.10, -0.13, 0.19); var h := Transform3D(L.basis, Vector3.ZERO); var w1 := smoothstep(0.05, 0.18, u) * (1.0 - smoothstep(0.82, 0.97, u)); var w2 := smoothstep(0.26, 0.42, u) * (1.0 - smoothstep(0.50, 0.68, u))
			h = _grab(0, mg.lerp(pouch, w2), (A * Vector3(0.0, 0.95, -0.2)).lerp(C.y, w2), Vector3(-0.9, 0.1, 0.35)); L = mix(L, h, w1); pl = pl.lerp(Vector3(0.7, -0.8, -0.1), w1); open_l = 0.5 * w1 * (1.0 - absf(2.0 * w2 - 1.0))
		if box > 0.0 or can:   # the box by its two handles
			var bx := 1.0 if can else box; R = mix(R, _grab(1, g + A * Vector3(-man.can, 0.012, 0.0), A.z, Vector3(-0.10, -1.0, 0.10)), bx); L = mix(L, _grab(0, g + A * Vector3(man.can, 0.012, 0.0), A.z, Vector3(0.10, -1.0, 0.10)), bx); pr = pr.lerp(-lt * 0.6 - fwd, bx); pl = pl.lerp(lt * 0.6 - fwd, bx)
		if bare > 0.0:   # nothing in them: they hang, and swing as he goes; or both work at what is before him
			for i in 2:
				var sg := 1.0 if i == 0 else -1.0; var s := P[UAL if i == 0 else UAR]; var swing := -sg * sw; var w := s + lt * (sg * (0.075 + 0.02 * go)) + Vector3(0, -0.475 + 0.15 * go + 0.05 * absf(sw), 0) + fwd * (0.045 + 0.10 * go + 0.17 * swing); var f := Vector3(0, -1, 0) + fwd * (0.18 + 0.75 * go) - lt * (0.05 * sg); var h := _open(i, w, f, -lt * sg - fwd * 0.25); var open := 0.75
				if busy > 0.0: var q := clock * 2.3 + i * 1.9; var wk := c0 + fwd * (0.40 + 0.05 * sin(q)) + lt * (sg * (0.13 + 0.05 * sin(q * 0.7))) + Vector3(0, -0.20 + 0.09 * sin(q * 1.3), 0); h = mix(h, _open(i, wk, fwd + Vector3(0, -0.35 + 0.3 * sin(q * 1.1), 0) - lt * (0.35 * sg), -lt * (0.6 * sg) + Vector3(0, -0.7, 0)), busy); open = lerpf(0.75, 0.25, busy)
				var pol := -fwd + lt * (sg * 0.45) + Vector3(0, -0.2, 0)
				if i == 0: L = mix(L, h, bare); pl = pl.lerp(pol, bare); open_l = lerpf(open_l, open, bare)
				else: R = mix(R, h, bare); pr = pr.lerp(pol, bare); open_r = lerpf(open_r, open, bare)
			if sal > 0.0:   # (the right hand flat at the rim of his helmet, the elbow out level with the shoulder; the left one still)
				var H := G[HEAD]; var w2 := smoothstep(0.0, 1.0, sal); R = mix(R, _open(1, P[HEAD] + H * (Vector3(-0.232, 0.045, 0.070) * tall), H * Vector3(0.80, 0.44, 0.24), H * Vector3(0.30, -0.80, 0.50)), w2); pr = pr.lerp(C * Vector3(-1.0, 0.02, 0.12), w2); open_r = lerpf(open_r, 1.15, w2)
		elif busy > 0.0:   # (a charge laid with the left hand, the rifle kept in the right)
			var q := clock * 2.6; L = mix(L, _open(0, Vector3(0.10 + 0.05 * sin(q), 0.17 + 0.05 * sin(q * 1.4), P[HIPS].z + 0.52 + 0.04 * sin(q * 0.8)), Vector3(-0.35, -0.75, 0.6), Vector3(-0.3, -0.75, -0.6)), busy); pl = pl.lerp(Vector3(0.9, 0.0, -0.3), busy); open_l = maxf(open_l, 0.3 * busy)
		if thr >= 0.0:   # (the rifle left in his left hand: the right arm back, over his head and out before him)
			var u := thr / TOSS_T; var w1 := smoothstep(0.0, 0.16, u) * (1.0 - smoothstep(0.76, 0.98, u)); var a1 := smoothstep(0.26, 0.42, u); var a2 := smoothstep(0.38, 0.56, u); var wr := (c0 + C * Vector3(-0.44, 0.24, -0.34)).lerp(c0 + C * Vector3(-0.27, 0.60, 0.02), a1).lerp(c0 + C * Vector3(-0.08, 0.20, 0.56), a2)
			R = mix(R, _open(1, wr, (C * Vector3(-0.1, 0.8, -0.5)).lerp(C * Vector3(0.1, 0.1, 1.0), a2), (C * Vector3(0.1, 0.5, 0.9)).lerp(C * Vector3(0.0, -1.0, 0.25), a2)), w1); pr = pr.lerp(C * Vector3(-1.0, -0.15, -0.25), w1); open_r = lerpf(open_r, lerpf(0.15, 0.8, a2), w1)
		if hung > 0.0:
			for i in 2:
				var sg := 1.0 if i == 0 else -1.0; var h := _grab(i, c0 + C * Vector3(sg * 0.20, 0.78 + 0.02 * sin(clock * 1.9 + i), 0.10), Vector3(-0.35 * sg, 0.9, 0.0), Vector3(-0.8 * sg, 0.35, 0.3)); var po := Vector3(sg, -0.1, 0.1)
				if i == 0: L = mix(L, h, hung); pl = pl.lerp(po, hung)
				else: R = mix(R, h, hung); pr = pr.lerp(po, hung)
		if s1 > 0.0:   # the Vulcan's two grips; or, with nothing to fire, his hands on his knees
			for i in 2:
				var sg := 1.0 if i == 0 else -1.0; var h := _grab(i, GRIPS[i], Vector3(0.0, 1.0, 0.12), Vector3(-0.30 * sg, -0.05, 1.0)); var ww := smoothstep(0.55, 1.0, s1)
				if seat_rest: h = _open(i, Vector3(SEAT.x + 0.17 * sg, 1.115, SEAT.z + 0.31), Vector3(-0.2 * sg, -0.25, 0.95), Vector3(0, -1, -0.2))
				var po := Vector3(0.75 * sg, -0.75, -0.35)
				if i == 0: L = mix(L, h, ww); pl = pl.lerp(po, ww); open_l = lerpf(open_l, 0.7 if seat_rest else 0.0, ww)
				else: R = mix(R, h, ww); pr = pr.lerp(po, ww); open_r = lerpf(open_r, 0.7 if seat_rest else 0.0, ww)
		_limb(1, R.origin, pr); G[HANDR] = R.basis; _limb(0, L.origin, pl); G[HANDL] = L.basis
		for i in 2: var o_ := open_l if i == 0 else open_r; var h := HANDL if i == 0 else HANDR; var ax := man.close[i]; _on(h + 1, Basis(ax, -0.75 * o_)); _on(h + 2, Basis(ax, -0.85 * o_)); _on(h + 3, Basis(ax, -0.25 * o_)); _on(h + 4, Basis(ax, -0.70 * o_ + (0.10 * minf(flame * 2.0, 1.0) if i == 1 else 0.0)))
		_helpers()

	## what goes half way with its neighbours: the shoulders, the forearms' twist
	func _helpers() -> void:
		for i in 2:
			var c := CLAVL if i == 0 else CLAVR; var ua: int = LIMBS[i][0]; var fa: int = LIMBS[i][1]; var ha: int = LIMBS[i][2]; var so := SHOL if i == 0 else SHOR; var ft := FATL if i == 0 else FATR
			P[so] = P[ua]; G[so] = Basis(G[c].get_rotation_quaternion().slerp(G[ua].get_rotation_quaternion(), 0.5)); var x0 := (J[ha] - J[fa]).normalized(); var qr := (G[fa].transposed() * G[ha]).get_rotation_quaternion(); var tw := wrapf(2.0 * atan2(Vector3(qr.x, qr.y, qr.z).dot(x0), qr.w), -PI, PI)
			P[ft] = P[fa] + G[fa] * off[ft]; G[ft] = G[fa] * Basis(x0, tw * 0.5)

	func _legs(ank: Array[Vector3], dn: float, s1: float) -> void:
		for i in 2:
			var th: int = LIMBS[i + 2][0]; var sh: int = LIMBS[i + 2][1]; var ft: int = LIMBS[i + 2][2]; var hi := HIPL if i == 0 else HIPR; var kn := KNEEL if i == 0 else KNEER; var toe := TOEL if i == 0 else TOER; var sg := 1.0 if i == 0 else -1.0
			var tf := G[ft]; var tt := G[toe]; P[th] = P[HIPS] + G[HIPS] * off[th]; var t0 := man.toe[i]; var fz := tf * Vector3(sin(t0), 0.0, cos(t0)); var pole := (fz * Vector3(1, 0.25, 1)).normalized() * 0.75 + G[HIPS].z * 0.35 + G[HIPS].x * (0.05 * sg)
			if i == 1 and dn > 0.0 and not moving: pole = pole.lerp(Vector3(-0.10, -0.55, 1.0), dn)      # (the knee he goes down on)
			if s1 > 0.0: pole = pole.lerp(Vector3(0.35 * sg, 0.8, 0.8), s1)
			_limb(i + 2, ank[i], pole, 0.055 if dn > 0.3 else -9.0); G[ft] = tf; G[toe] = tt; P[toe] = P[ft] + tf * off[toe]
			P[hi] = P[th]; G[hi] = Basis(G[HIPS].get_rotation_quaternion().slerp(G[th].get_rotation_quaternion(), 0.5)); P[kn] = P[sh]; G[kn] = Basis(G[th].get_rotation_quaternion().slerp(G[sh].get_rotation_quaternion(), 0.5))

	## between the ground beside the Vulcan (spot, in the gun's own frame) and its seat: up and over, one leg after the other, and down on it
	func _climb(ank: Array[Vector3]) -> void:
		var s := seat; var y := Basis(Vector3.UP, spot_yaw); var h0 := spot + y * J[HIPS]; var u := smoothstep(0.08, 0.96, s); P[HIPS] = h0.lerp(SEAT, u) + Vector3(0, 0.34 * sin(PI * pow(u, 1.25)), 0); var turn := lerp_angle(spot_yaw, 0.0, smoothstep(0.15, 0.85, s)); G[HIPS] = Basis.from_euler(Vector3(0.35 * sin(PI * u) - 0.12 * u, turn, 0.0))
		for i in 2:
			var v := smoothstep(0.02, 0.60, s) if i == 0 else smoothstep(0.34, 0.97, s); var j := J[LIMBS[i + 2][2]]; var a := (spot + y * Vector3(j.x, 0.0, j.z)); a.y = spot.y + man.ankle; var fore := smoothstep(0.35, 1.0, v); ank[i] = Vector3(lerpf(a.x, RESTS[i].x, fore), lerpf(a.y, RESTS[i].y, v) + 0.62 * sin(PI * pow(v, 0.8)), lerpf(a.z, RESTS[i].z, fore)); var q := Basis.from_euler(Vector3(0.5 * sin(PI * v) - 0.45 * v, lerp_angle(spot_yaw, 0.0, v), 0.0)); G[LIMBS[i + 2][2]] = q; G[TOEL if i == 0 else TOER] = q

	func _skin() -> void:
		for b in NB:
			var bs := G[b]; var X := bs.x; var Y := bs.y; var Z := bs.z; var o := P[b] - bs * J[b]; var k := b * 3
			rows[k] = Vector4(X.x, Y.x, Z.x, o.x); rows[k + 1] = Vector4(X.y, Y.y, Z.y, o.y); rows[k + 2] = Vector4(X.z, Y.z, Z.z, o.z)
		mat.set_shader_parameter("bones", rows); smat.set_shader_parameter("bones", rows)

	# ---- his shot ----
	func _pt(n: int) -> Vector3: return P[GUN] + G[GUN] * (man.R0 * ((man.points[gun] as PackedVector3Array)[n] if gun != "" else Vector3(0, 0.08, 0.6)))
	func muzzle() -> Vector3: return _world(_pt(0))
	func way_() -> Vector3: return Basis(Vector3.UP, yaw) * (G[GUN] * man.R0.z)
	## a round has gone off: the butt into his shoulder, and near enough to see it a small bright flame, a breath of smoke, the case out to his right
	func shot() -> void:
		shots += 1; var heavy := gun == "sniper"; sv[S_KICK] += (1.9 if heavy else 0.55) * rng.randf_range(0.7, 1.2); sv[S_PUSH] += 1.6 if heavy else 0.75; sv[S_BACK] += 0.55 if heavy else 0.22; sv[S_NOD] -= 0.2; sv[S_TURN] += rng.randf_range(-0.12, 0.12); flame = 1.0
		if fx == null or not mi.is_visible_in_tree() or far > 70.0: return
		var m := muzzle(); var d := way_(); fx.glow(m + d * 0.10 * size, d * 1.2, 0.055, 0.16 * size, 0.30 * size, Color(1.0, 0.86, 0.52, 0.95))
		for j in (2 if far > 26.0 else 5): fx.glow(m + d * (0.06 + 0.08 * j) * size, d * rng.randf_range(2.0, 5.0) + Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.6, 1), rng.randf_range(-1, 1)) * 0.7, rng.randf_range(0.04, 0.08), rng.randf_range(0.08, 0.13) * size, 0.03, Color(1.0, rng.randf_range(0.55, 0.75), 0.25, 0.85), 0.0, 3.0)
		if far < 40.0 and shots % 2 == 0: fx.dust(m + d * 0.15, d * rng.randf_range(0.8, 1.6) + Vector3(0, 0.35, 0), rng.randf_range(0.35, 0.6), 0.08 * size, rng.randf_range(0.24, 0.4) * size, Color(0.72, 0.72, 0.70, 0.26), rng.randf() * TAU, -0.1, 2.6)
		if far < 13.0: fx.glow(_world(_pt(1)), Basis(Vector3.UP, yaw) * Vector3(rng.randf_range(-2.0, -1.0), rng.randf_range(1.2, 2.0), rng.randf_range(-0.4, 0.3)), 0.5, 0.020, 0.018, Color(0.80, 0.56, 0.24, 0.9), 9.8)

	## struck (Enemies.damage): he starts away from it, his head thrown back if it was that
	func hit(p: Vector3, dir: Vector3, weak: bool, dmg: float, _fx) -> void:
		var k := clampf(dmg / 45.0, 0.35, 1.3); var dl := dir.x * cos(yaw) - dir.z * sin(yaw); var df := dir.x * sin(yaw) + dir.z * cos(yaw); var o := _own(p); struck = Vector3(dl, 0.0, df)
		sv[S_BACK] -= df * 3.4 * k; sv[S_ROLL] -= dl * 2.2 * k; sv[S_TURN] += (dl * signf(o.z + 0.01) * 1.6 + df * -clampf(o.x / 0.2, -1.0, 1.0) * 2.6) * k; sv[S_KICK] += rng.randf_range(-1.2, 1.6) * k
		if weak: sv[S_NOD] += df * 5.5 * k; sv[S_HTURN] += dl * 5.0 * k
		else: sv[S_NOD] -= df * 1.6 * k

	# ---- his death: as ElderArt's old man goes down, his rifle beside him ----
	const FOOT := [Vector3(0, -0.096, -0.075), Vector3(0, -0.096, 0.185), Vector3(0, -0.050, 0.200), Vector3(0, 0.030, 0.05)]
	func fall(dt: float) -> void:
		clock += dt; tick += 1; if e != null: far = e.dist * e.lens; pos = e.pos; yaw = e.yaw
		shade()
		if fell < 0.0:
			fell = 0.0; way = e.fall_dir if e != null else way; p0 = P.duplicate(); g0.clear(); loose = false
			for b in NB: g0.push_back(G[b].get_rotation_quaternion())
			over = clampf(struck.x * 1.2, -1.0, 1.0) * 0.5 + rng.randf_range(-0.3, 0.3)
		if fell > 1.6: return
		fell += dt; _springs(minf(dt, 0.05)); _lie(fell); _skin()
	func _lie(t: float) -> void:
		var bk := way < 0.0; var T := 0.62 if bk else 0.74; var u := clampf(t / T, 0.0, 1.0); var dn := u * u * (1.6 - 0.6 * u); var end := clampf((t - T) / 0.3, 0.0, 1.0); var jar := 0.035 * sin(PI * end) * (1.0 - end)
		if u >= 1.0 and not thud:
			thud = true
			if fx != null and far < 45.0:
				for j in 7: fx.dust(_world(Vector3(rng.randf_range(-0.4, 0.4), 0.05, way * rng.randf_range(0.0, 1.1))), Vector3(rng.randf_range(-0.9, 0.9), rng.randf_range(0.15, 0.6), rng.randf_range(-0.9, 0.9)), rng.randf_range(0.5, 0.9), 0.15, rng.randf_range(0.4, 0.7), Color(0.62, 0.56, 0.48, 0.26), rng.randf() * TAU)
		var h0 := p0[HIPS]; var kn := smoothstep(0.0, 0.42, t); var hp: Vector3; var tip := 0.0
		if bk: hp = Vector3(h0.x + over * 0.10 * dn, lerpf(h0.y, 0.150, dn) + jar, h0.z - 0.50 * smoothstep(0.0, 1.0, u)); tip = -1.50 * smoothstep(0.10, 1.0, u)
		else: hp = h0.lerp(Vector3(h0.x, minf(h0.y, 0.47), h0.z + 0.10), kn * kn); var v := smoothstep(0.36, 1.0, u); v = v * v; hp = hp.lerp(Vector3(h0.x + over * 0.12, 0.175, h0.z + 0.50), v); hp.y += jar; tip = 0.22 * kn + 1.27 * v
		var fin := Quaternion(Basis.from_euler(Vector3(tip, over * 0.35 * dn, over * (0.30 if bk else 0.22) * dn), EULER_ORDER_YXZ)); P[HIPS] = hp; G[HIPS] = Basis(fin * g0[HIPS].slerp(Quaternion.IDENTITY, dn)); var loc := func(b: int) -> Quaternion: return g0[up_of[b]].inverse() * g0[b]
		var lp := smoothstep(0.0, 0.8, u); var arch := sin(PI * minf(u * 1.15, 1.0)); var hn := smoothstep(0.55, 1.0, u); var hr := signf(over + 0.001)
		_on(SPINE, Basis((loc.call(SPINE) as Quaternion).slerp(Quaternion(Basis.from_euler(Vector3((-0.10 if bk else 0.05) * arch - (0.0 if bk else 0.05), 0.10, over * 0.12))), lp)) * Basis(Vector3.RIGHT, -sx[S_BACK] * 0.6)); _on(CHEST, Basis((loc.call(CHEST) as Quaternion).slerp(Quaternion(Basis.from_euler(Vector3((0.20 if bk else -0.05) * arch - 0.02, over * 0.10 + 0.08, over * 0.12))), lp)))
		_on(NECK, Basis((loc.call(NECK) as Quaternion).slerp(Quaternion(Basis.from_euler(Vector3(0.45 * arch - 0.10 * hn, hr * 0.25 * hn, 0.0) if bk else Vector3(0.30 * arch - 0.22 * hn, hr * 0.45 * hn, 0.0))), lp))); _on(HEAD, Basis((loc.call(HEAD) as Quaternion).slerp(Quaternion(Basis.from_euler(Vector3(0.45 * arch - 0.10 * hn + jar * 2.0, hr * 0.42 * hn, 0.0) if bk else Vector3(0.25 * arch - 0.14 * hn, hr * 0.70 * hn, 0.0))), lp)) * Basis(Vector3.RIGHT, sx[S_NOD] * 0.6))
		for b: int in [CLAVL, CLAVR, UAL, UAR]: _on(b, Basis.IDENTITY)
		for i in 2:   # the legs: the feet slide out from under him; or stay behind, the toes laid back
			var ft: int = LIMBS[i + 2][2]; var toe := TOEL if i == 0 else TOER; var sg := 1.0 if i == 0 else -1.0; var bent := (i == 0) == (over > 0.0); var a := p0[ft]; var to: Vector3; var tq: Quaternion; var w := smoothstep(0.30, 1.0, u); var t0 := man.toe[i]
			if bk: to = Vector3(hp.x + sg * (0.20 if bent else 0.15), 0.096, h0.z - 0.50 + (0.50 if bent else 0.76)); tq = Quaternion(Basis.from_euler(Vector3(0.0 if bent else -0.75, sg * 0.45 - t0, 0.0), EULER_ORDER_YXZ))
			else: to = Vector3(hp.x + sg * (0.19 if bent else 0.13), 0.110, h0.z + 0.50 - (0.72 if bent else 0.81)); tq = Quaternion(Basis.from_euler(Vector3(2.45, sg * 0.35 - t0, 0.0), EULER_ORDER_YXZ)); w = smoothstep(0.05, 0.85, u)
			var an := a.lerp(to, w) + Vector3(0.0, 0.07 * sin(PI * w) * (1.0 if bk else 0.4), 0.0); var tf := Basis(g0[ft].slerp(tq, w)); an.y = maxf(an.y, -ElderArt.lowest(tf * Basis(Vector3.UP, t0), FOOT)); var th: int = LIMBS[i + 2][0]; P[th] = P[HIPS] + G[HIPS] * off[th]
			_limb(i + 2, an, (Vector3(sg * (0.35 if bent else 0.12), 1.0, 0.5) if bk else Vector3(sg * 0.4, -0.35, 1.0)).lerp(Vector3(sg * 0.1, 0.0, 1.0), 1.0 - u), 0.060 if u > 0.3 else -9.0); G[ft] = tf; G[toe] = tf; P[toe] = P[ft] + tf * off[toe]
			var hi := HIPL if i == 0 else HIPR; var kb := KNEEL if i == 0 else KNEER; var sh: int = LIMBS[i + 2][1]; P[hi] = P[th]; G[hi] = Basis(G[HIPS].get_rotation_quaternion().slerp(G[th].get_rotation_quaternion(), 0.5)); P[kb] = P[sh]; G[kb] = Basis(G[th].get_rotation_quaternion().slerp(G[sh].get_rotation_quaternion(), 0.5))
		var al := smoothstep(0.0, 1.0, u); var sp := P[CHEST]
		for i in 2:   # the arms: thrown up as he goes, then down where they fall
			var sg := 1.0 if i == 0 else -1.0; var ha: int = LIMBS[i][2]; var wide := (i == 0) == (over > 0.0); var sh := P[LIMBS[i][0]]; var to: Vector3; var f: Vector3; var p: Vector3
			if bk: to = Vector3(sh.x + sg * (0.44 if wide else 0.33), 0.060, sh.z + (-0.18 if wide else 0.34)); f = Vector3(sg * 0.8, 0.0, -0.5 if wide else 0.6); p = Vector3(0.1 * sg, 1.0, 0.1)
			else: to = Vector3(sh.x + sg * (0.20 if wide else 0.30), 0.080, sh.z + (0.42 if wide else -0.26)); f = Vector3(-0.25 * sg, 0.0, 0.95 if wide else -0.9); p = Vector3(0.1 * sg, -1.0, 0.1)
			var q1 := Quaternion(TrooperArt.axes2(f, p) * man.free_i[i]); var fly := sp + G[CHEST] * (g0[CHEST].inverse() * (p0[ha] - p0[CHEST])); fly = fly.lerp(sh + Vector3(sg * 0.32, 0.25, 0.25), 0.7 * arch); fly.y = maxf(fly.y, 0.05)
			_limb(i, fly.lerp(to, al * al), Vector3(sg * 0.6, -0.5, 0.0) if bk else Vector3(sg * 1.0, 0.3, -0.2), (0.112 if bk else 0.065) if u > 0.3 else -9.0); G[ha] = Basis((G[CHEST].get_rotation_quaternion() * g0[CHEST].inverse() * g0[ha]).slerp(q1, al)); var ax := man.close[i]; var o := 0.55 * al
			_on(ha + 1, Basis(ax, -0.75 * o)); _on(ha + 2, Basis(ax, -0.85 * o)); _on(ha + 3, Basis(ax, -0.25 * o)); _on(ha + 4, Basis(ax, -0.70 * o))
		_helpers(); _slip(t)
	## what he held falls beside him, on its side
	func _slip(t: float) -> void:
		var R0 := man.R0; var mid := R0 * Vector3(0.0, 0.03, 0.12)
		if not loose:
			loose = true; _t = t; gun_q = g0[GUN]; gun_at = p0[GUN] + Basis(gun_q) * mid; gun_v = Vector3(rng.randf_range(-0.9, 0.5), rng.randf_range(0.2, 1.0), (0.3 if way < 0.0 else 1.2) * rng.randf_range(0.6, 1.2)); gun_w = Vector3(rng.randf_range(-3, 3), rng.randf_range(-3, 3), rng.randf_range(-2, 2))
		var dt := t - _t; _t = t
		if not gun_down:
			gun_v.y -= 9.8 * dt; gun_at += gun_v * dt; gun_q = (Quaternion(gun_w.normalized(), gun_w.length() * dt) * gun_q).normalized(); if gun_at.y < 0.10: gun_down = true
		else:   # (flat: its bore level, its left or its right side down)
			var A := Basis(gun_q) * R0; var d := Vector3(A.z.x, 0.0, A.z.z); d = d.normalized() if d.length_squared() > 0.01 else Vector3.BACK; var sd := 1.0 if A.x.y >= 0.0 else -1.0; var X := Vector3.UP * sd; var q := Quaternion(Basis(X, d.cross(X), d) * R0.transposed())
			gun_q = gun_q.slerp(q, 1.0 - exp(-dt * 20.0)); gun_at += Vector3(gun_v.x, 0.0, gun_v.z) * dt * 0.35; gun_v *= exp(-dt * 7.0); gun_at.y = lerpf(gun_at.y, 0.032, 1.0 - exp(-dt * 24.0))
		G[GUN] = Basis(gun_q); P[GUN] = gun_at - G[GUN] * mid
