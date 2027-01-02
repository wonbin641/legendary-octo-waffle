class_name SaberHand
extends RefCounted
## Your own light-saber, in one hand (1.107.0, the owner's: "1-1에서얻은 광선검을 한손에 들고 싸운다"): the red one 1-1's boss held, in
## your right glove, as stage 1-3's duel has you hold it (Duel says what you do, this only shows it). In first person as you see
## it; from behind the hero's hand is where this one is (View3.grips), so the same few numbers move both.
##
## Each thing it does is a track of keys: when, where the fist is and which way the blade points, as you see them (m; x to the
## right, y up, z back toward you). The fist is turned as an arm from your elbow would turn it. From one track to the next it
## goes on the way it was moving and settles into the new one (OVER), so no cut begins with a jump.

const REST := [Vector3(0.275, -0.275, -0.50), Vector3(-0.05, 0.87, -0.49)]
const REST3 := [Vector3(0.36, -0.44, -0.30), Vector3(0.52, -0.56, -0.64)]       # (from behind: low at your side, its point toward the ground before you, so that it does not stand up before him you fight)
const ELBOW := Vector3(0.42, -0.53, 0.03)         # where your elbow is while your fist is at REST
const CUTS := [
	# from over your right shoulder down to the left
	[[0.0, Vector3(0.286, -0.143, -0.449), Vector3(0.05, 0.97, -0.23)], [0.03, Vector3(0.29, -0.114, -0.44), Vector3(0.1, 0.98, -0.17)], [0.06, Vector3(0.29, -0.046, -0.428), Vector3(0.18, 0.98, -0.11)], [0.09, Vector3(0.262, 0.017, -0.442), Vector3(0.22, 0.94, -0.24)], [0.12, Vector3(0.202, 0.025, -0.485), Vector3(0.13, 0.81, -0.57)], [0.145, Vector3(0.126, -0.007, -0.529), Vector3(-0.06, 0.54, -0.84)], [0.17, Vector3(0.037, -0.062, -0.558), Vector3(-0.28, 0.23, -0.93)], [0.195, Vector3(-0.054, -0.125, -0.556), Vector3(-0.5, -0.01, -0.87)], [0.225, Vector3(-0.149, -0.192, -0.522), Vector3(-0.73, -0.22, -0.65)], [0.265, Vector3(-0.244, -0.256, -0.457), Vector3(-0.91, -0.34, -0.25)], [0.32, Vector3(-0.282, -0.288, -0.41), Vector3(-0.96, -0.26, 0.01)], [0.4, Vector3(-0.166, -0.302, -0.426), Vector3(-0.98, 0.15, -0.16)], [0.47, Vector3(0.09, -0.294, -0.472), Vector3(-0.55, 0.7, -0.46)], [0.54, REST[0], REST[1]]],
	# back from the left, flat across to the right
	[[0.0, Vector3(-0.233, -0.242, -0.413), Vector3(-0.99, -0.11, 0.12)], [0.03, Vector3(-0.24, -0.226, -0.417), Vector3(-0.99, -0.08, 0.11)], [0.06, Vector3(-0.243, -0.186, -0.435), Vector3(-1.0, -0.01, -0.01)], [0.09, Vector3(-0.204, -0.138, -0.482), Vector3(-0.92, 0.08, -0.38)], [0.115, Vector3(-0.132, -0.11, -0.526), Vector3(-0.66, 0.13, -0.74)], [0.14, Vector3(-0.033, -0.09, -0.56), Vector3(-0.26, 0.14, -0.95)], [0.16, Vector3(0.04, -0.08, -0.568), Vector3(-0.01, 0.14, -0.99)], [0.185, Vector3(0.146, -0.069, -0.554), Vector3(0.34, 0.15, -0.93)], [0.215, Vector3(0.26, -0.056, -0.501), Vector3(0.71, 0.18, -0.68)], [0.255, Vector3(0.341, -0.049, -0.435), Vector3(0.93, 0.21, -0.32)], [0.31, Vector3(0.38, -0.058, -0.383), Vector3(0.96, 0.28, -0.03)], [0.39, Vector3(0.358, -0.132, -0.409), Vector3(0.75, 0.64, -0.14)], [0.47, Vector3(0.307, -0.229, -0.47), Vector3(0.24, 0.88, -0.4)], [0.54, REST[0], REST[1]]],
	# from over your head straight down, the hardest
	[[0.0, Vector3(0.292, -0.054, -0.423), Vector3(0.36, 0.93, -0.12)], [0.04, Vector3(0.258, 0.013, -0.398), Vector3(0.32, 0.94, 0.09)], [0.08, Vector3(0.195, 0.13, -0.361), Vector3(0.21, 0.89, 0.41)], [0.12, Vector3(0.131, 0.209, -0.362), Vector3(0.12, 0.89, 0.45)], [0.155, Vector3(0.092, 0.194, -0.417), Vector3(0.08, 0.99, 0.14)], [0.19, Vector3(0.058, 0.1, -0.514), Vector3(0.04, 0.82, -0.57)], [0.23, Vector3(0.031, -0.036, -0.587), Vector3(0.0, 0.3, -0.95)], [0.26, Vector3(0.016, -0.139, -0.591), Vector3(-0.02, -0.05, -1.0)], [0.3, Vector3(0.006, -0.249, -0.54), Vector3(-0.05, -0.46, -0.89)], [0.35, Vector3(0.005, -0.315, -0.472), Vector3(-0.07, -0.72, -0.69)], [0.42, Vector3(0.025, -0.327, -0.445), Vector3(-0.12, -0.7, -0.7)], [0.52, Vector3(0.115, -0.308, -0.469), Vector3(-0.23, -0.05, -0.97)], [0.61, Vector3(0.212, -0.289, -0.49), Vector3(-0.18, 0.58, -0.8)], [0.7, REST[0], REST[1]]],
]
const GUARD := [Vector3(0.265, -0.075, -0.50), Vector3(-0.90, 0.40, -0.17)]      # (over the crosshair, which stays free)
const PARRY := [[0.0, GUARD[0], GUARD[1]], [0.05, Vector3(0.12, -0.02, -0.61), Vector3(-0.63, 0.73, -0.27)], [0.12, Vector3(0.24, 0.04, -0.58), Vector3(0.03, 0.95, -0.31)], [0.22, Vector3(0.36, 0.01, -0.49), Vector3(0.55, 0.82, -0.12)], [0.46, REST[0], REST[1]]]
const BROKEN := [[0.0, GUARD[0], GUARD[1]], [0.10, Vector3(0.38, 0.0, -0.41), Vector3(0.58, 0.78, 0.22)], [0.36, Vector3(0.40, -0.34, -0.45), Vector3(0.52, -0.28, -0.81)], [0.66, Vector3(0.39, -0.35, -0.45), Vector3(0.46, -0.20, -0.86)], [0.9, REST[0], REST[1]]]
# thrown back from his crossed blades (튕김, 1.121.0, C-ㅁ-14): each cut the way it came, as it was when they met; flung wide, held there by
# its own weight, and only then gathered in again
const OFF := [
	[[0.0, Vector3(0.037, -0.062, -0.558), Vector3(-0.28, 0.23, -0.93)], [0.045, Vector3(0.125, -0.005, -0.535), Vector3(0.0, 0.58, -0.81)], [0.10, Vector3(0.255, 0.05, -0.465), Vector3(0.38, 0.88, -0.28)], [0.17, Vector3(0.36, 0.055, -0.39), Vector3(0.64, 0.75, 0.18)], [0.27, Vector3(0.402, 0.005, -0.365), Vector3(0.74, 0.60, 0.30)], [0.40, Vector3(0.392, -0.105, -0.392), Vector3(0.66, 0.72, 0.20)], [0.55, Vector3(0.34, -0.215, -0.45), Vector3(0.32, 0.92, -0.18)], [0.70, REST[0], REST[1]]],
	[[0.0, Vector3(0.04, -0.08, -0.568), Vector3(-0.01, 0.14, -0.99)], [0.045, Vector3(-0.035, -0.06, -0.555), Vector3(-0.33, 0.28, -0.90)], [0.10, Vector3(-0.14, -0.042, -0.50), Vector3(-0.75, 0.42, -0.50)], [0.17, Vector3(-0.22, -0.055, -0.44), Vector3(-0.93, 0.37, -0.02)], [0.27, Vector3(-0.24, -0.11, -0.41), Vector3(-0.95, 0.28, 0.12)], [0.40, Vector3(-0.16, -0.20, -0.435), Vector3(-0.87, 0.47, -0.10)], [0.55, Vector3(0.06, -0.27, -0.48), Vector3(-0.48, 0.77, -0.42)], [0.70, REST[0], REST[1]]],
	[[0.0, Vector3(0.031, -0.036, -0.587), Vector3(0.0, 0.30, -0.95)], [0.045, Vector3(0.05, 0.05, -0.56), Vector3(0.05, 0.70, -0.71)], [0.10, Vector3(0.09, 0.145, -0.475), Vector3(0.13, 0.98, -0.12)], [0.17, Vector3(0.15, 0.185, -0.395), Vector3(0.23, 0.89, 0.38)], [0.27, Vector3(0.20, 0.145, -0.365), Vector3(0.30, 0.85, 0.43)], [0.40, Vector3(0.25, -0.005, -0.40), Vector3(0.28, 0.94, 0.18)], [0.55, Vector3(0.283, -0.18, -0.46), Vector3(0.10, 0.97, -0.22)], [0.70, REST[0], REST[1]]],
]
const RUN := [Vector3(0.31, -0.29, -0.43), Vector3(0.22, 0.86, 0.46)]            # (running: the blade back over your shoulder)
const OVER := {"cut": 24.0, "guard": 22.0, "parry": 40.0, "broken": 30.0, "off": 55.0, "rest": 13.0}      # how fast the last thing's movement dies away into the next (1/s)
const SEEN_FROM := ["smoothstep(0.10, 0.42, s)", "smoothstep(0.05, 0.20, s)", "smoothstep(0.12, 0.5, v_far)", "smoothstep(0.14, 0.42, v_far)"]   # (its light fades out before the eye: nearer than an enemy's blade does, for this one is at arm's length)

static var _sh := {}
var m; var root: Node3D; var rig := {}; var air: Node3D; var hilt: MeshInstance3D; var blade: MeshInstance3D; var fan: MeshInstance3D; var light: OmniLight3D
var hmat: ShaderMaterial; var bmat: ShaderMaterial; var fmat: ShaderMaterial
var clock := 0.0; var turn := 0.0; var rock := 0.0     # (turn: how far the hero's chest goes round with it, from behind; rock: how far it is thrown back with a blade that is: View3.body)
var at := Transform3D(Basis.IDENTITY, REST[0])         # where the fist is now, the blade along its y, as the weapon's own lens has it
var _p := REST[0] as Vector3; var _d := REST[1] as Vector3; var _pv := Vector3.ZERO; var _dv := Vector3.ZERO   # where it was the frame before, and how fast it went
var _id := ""; var _t := 0.0; var _op := Vector3.ZERO; var _od := Vector3.ZERO; var _vp := Vector3.ZERO; var _vd := Vector3.ZERO; var _k := 13.0   # what is left of the last thing's movement
var hw := PackedFloat32Array(); var hm := PackedVector3Array(); var ht := PackedVector3Array(); var hs := PackedFloat32Array(); var _tip := Vector3.ZERO
var fa := PackedVector4Array(); var fb := PackedVector4Array(); var seg := PackedVector4Array([Vector4.ZERO, Vector4.ZERO, Vector4.ZERO, Vector4.ZERO])
var _up := 0.0                                          # how far the hand has come up into sight

func _init(main) -> void:
	m = main; SaberArt._ready_made(); SaberArt.meshes(); var H := SaberArt.HIST; root = Node3D.new(); root.name = "LightSaber"; m.view.add_child(root)
	hilt = MeshInstance3D.new(); hilt.name = "hilt"; hilt.mesh = SaberArt._hilts[0][0]; hmat = SaberArt._mat("hilt", 0); hmat.set_shader_parameter("mouth", SaberArt.MOUTH[0] + 0.012); hilt.material_override = hmat; hilt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; root.add_child(hilt)
	var G := {"glove": CapArt.C_GLOVE, "glove2": CapArt.C_GLOVE.lightened(0.08)}; var gm := RaceArt.mat(true)
	RaceArt.piece(root, "sh_hand_r", func(k: ArtKit) -> void: RaceArt.hand(k, G, GRIP, 1.0, "glove", Vector3.ZERO), gm, Vector3.ZERO, "hand")
	rig = {"root": root, "arm": RaceArt.piece(root, "hm_arm_r", func(k: ArtKit) -> void: RulerArt.forearm(k), WaterArt.mat(), RaceArt.wrist(GRIP, "glove"), "arm"), "elbow": ELBOW}
	air = Node3D.new(); air.name = "SaberLight"; m.view.add_child(air); var box := AABB(Vector3(-2.5, -2.5, -2.5), Vector3(5, 5, 5))
	bmat = _own("blade"); blade = SaberArt._put(air, "Blade", SaberArt._blade, bmat); blade.custom_aabb = box
	fmat = _own("fan"); fan = SaberArt._put(air, "Fan", SaberArt._fan, fmat); fan.custom_aabb = box
	light = OmniLight3D.new(); light.light_color = Color(1.0, 0.16, 0.13); light.omni_range = 4.2; light.omni_attenuation = 1.3; light.shadow_enabled = false; air.add_child(light)
	hw.resize(H); hm.resize(H); ht.resize(H); hs.resize(H); fa.resize(H * 2); fb.resize(H * 2)
	for i in H: fa[H + i] = Vector4(0, 0, 0, 9.0)
	hide()
const GRIP := 0.0165                                    # (the hilt's middle in a fist, as the hammer's haft)

## the blade's and its fan's light as an enemy's (SaberArt), but seen as near as your own hand is
static func _own(k: String) -> ShaderMaterial:
	var mt := SaberArt._mat(k, 0)
	if not _sh.has(k): var s := Shader.new(); s.code = mt.shader.code.replace(SEEN_FROM[0], SEEN_FROM[1]).replace(SEEN_FROM[2], SEEN_FROM[3]); _sh[k] = s
	mt.shader = _sh[k]; return mt

## the thing by itself, lit, lying along a gun's length with its middle in the middle, about as long as a gun is there: 1-1's card (Reward).
## Its light is made of shells of its own: that picture has nothing behind it for the blade's own light (SaberArt) to be added to
const HALO := "shader_type spatial;\nrender_mode unshaded, blend_mix, depth_draw_never, shadows_disabled, fog_disabled;\nuniform vec4 col : source_color = vec4(1.0);\nuniform float hard = 2.0;\nvoid fragment() { ALBEDO = col.rgb; ALPHA = col.a * pow(clamp(dot(NORMAL, VIEW), 0.0, 1.0), hard); }\n"
static func shown() -> Node3D:
	SaberArt._ready_made(); SaberArt.meshes(); var g := Node3D.new(); g.name = "Saber"; var o: float = SaberArt.MOUTH[0]; var all: float = o + SaberArt.LONG; var k := 2.1 / (all + 0.16); g.transform = Transform3D(Basis.from_euler(Vector3(-PI / 2 + 0.17, 0.0, 0.0)).scaled(Vector3.ONE * k), Vector3(0.0, 0.0, 0.0)); g.position = -(g.transform.basis * Vector3(0.0, (all - 0.16) * 0.5, 0.0))
	var h := MeshInstance3D.new(); h.mesh = SaberArt._hilts[0][0]; var hm_ := SaberArt._mat("hilt", 0); hm_.set_shader_parameter("mouth", o + 0.012); hm_.set_shader_parameter("lit", 1.0); h.material_override = hm_; g.add_child(h)
	var sh := Shader.new(); sh.code = HALO
	for q: Array in [[0.075, Color(1.0, 0.05, 0.04, 0.42), 2.6, 1], [0.034, Color(1.0, 0.10, 0.08, 0.95), 1.1, 2], [0.0155, Color(1.0, 0.90, 0.87, 1.0), 0.25, 3]]:   # (its glow, its light, its core)
		var c := CapsuleMesh.new(); c.radius = q[0]; c.height = SaberArt.LONG + float(q[0]) * 1.2; c.radial_segments = 24; c.rings = 8; var mt := ShaderMaterial.new(); mt.shader = sh; mt.set_shader_parameter("col", q[1]); mt.set_shader_parameter("hard", q[2]); mt.render_priority = q[3]
		var n := MeshInstance3D.new(); n.mesh = c; n.material_override = mt; n.position.y = o + SaberArt.LONG * 0.5; g.add_child(n)
	return g

func hide() -> void: root.visible = false; air.visible = false; light.light_energy = 0.0
func gone() -> void:
	if is_instance_valid(root): root.queue_free()
	if is_instance_valid(air): air.queue_free()

## a track at s, between its keys along a curve through them
static func track(K: Array, s: float) -> Array:
	var i := 0
	while i < K.size() - 2 and s > float(K[i + 1][0]): i += 1
	var a: Array = K[i]; var b: Array = K[i + 1]; var p: Array = K[maxi(i - 1, 0)]; var q: Array = K[mini(i + 2, K.size() - 1)]
	var w := clampf((s - float(a[0])) / (float(b[0]) - float(a[0])), 0.0, 1.0); var ta: float = b[0] - a[0]; var tp: float = p[0] - a[0] if i > 0 else -ta; var tq: float = q[0] - a[0] if i + 2 < K.size() else ta * 2.0
	return [(a[1] as Vector3).cubic_interpolate_in_time(b[1], p[1], q[1], w, ta, tp, tq), (a[2] as Vector3).cubic_interpolate_in_time(b[2], p[2], q[2], w, ta, tp, tq)]

## what you do now: [its name (another cut is another), the track or the one pose, how far along it]
func _now(d: Duel) -> Array:
	if d.broken > 0.0: return ["broken", BROKEN, float(Duel.GUARD.broken) - d.broken]
	if d.bounced > 0.0: return ["off%d" % d.tally.caught, OFF[d.off], d.bounce_for - d.bounced]   # (in 이지모드 it is over sooner: he goes on from wherever the arm is)
	if d.parry_t < 0.44: return ["parry", PARRY, d.parry_t]
	if d.cut >= 0: return ["cut%d" % d.tally.cuts, CUTS[d.cut], d.cut_t]
	if d.guard: return ["guard", GUARD, 0.0]
	return ["rest", REST, 0.0]

## each frame, after everything else has moved (Main._pose_gun): hip: how much a narrow screen draws it in
func step(dt: float, d: Duel, hip: float) -> void:
	var third: float = m.v3.k; var pl: Player = m.player; clock += dt; root.visible = true; air.visible = true
	var N := _now(d); var id: String = N[0]; var h := dt * d.slowed(); _t += h
	var g: Array = track(N[1], N[2]) if N[1][0] is Array else [N[1][0], N[1][1]]
	var P: Vector3 = g[0]; var D: Vector3 = (g[1] as Vector3).normalized()
	if id == "rest":   # (walking, running, breathing, a quick step)
		var r := pl.sprint_blend; P = P.lerp(REST3[0], third); D = D.lerp(REST3[1], third).normalized(); P = P.lerp(RUN[0], r); D = D.lerp(RUN[1], r).normalized(); var b := sin(clock * 1.7); P.y += b * 0.004; D.x += b * 0.012; D.y += cos(clock * 1.3) * 0.008
		if d.step_t < 0.45: var s := sin(clampf(d.step_t / 0.45, 0.0, 1.0) * PI); var w := Basis(Vector3.UP, -pl.yaw) * d.step_way; P += Vector3(-w.x * 0.07, -0.03, -w.z * 0.05) * s; D += Vector3(-w.x * 0.35, 0.0, -w.z * 0.25) * s
	if id != _id:   # (another thing: the way it was moving goes on and dies away into it)
		_id = id; _t = h; _k = float(OVER[id.rstrip("0123456789")]); _op = _p - P; _od = _d - D; _vp = _pv; _vd = _dv
	var f := exp(-_k * _t); var p := P + (_op + (_vp + _op * _k) * _t) * f; var dd := D + (_od + (_vd + _od * _k) * _t) * f
	if h > 0.0: _pv = (p - _p) / h; _dv = (dd - _d) / h; _pv = _pv.limit_length(5.0); _dv = _dv.limit_length(16.0)
	_p = p; _d = dd
	if dd.length_squared() < 0.02: dd = Vector3.UP
	# a blow caught on it; the walk's bob and the lag behind your look, as the guns have them
	var j := d.jolt; var shake := sin(clock * 74.0) * 0.010 * j; p += Vector3(0.03, -0.03 + shake, 0.075) * j; dd = dd.normalized() + Vector3(shake * 3.0, 0.10, 0.34) * j
	var fp := 1.0 - third; var bob := clampf(pl.speed_xz / 6.0, 0.0, 1.4) * (1.0 if pl.grounded else 0.2) * fp * (0.35 if d.cut >= 0 or d.guard else 1.0); var ph := pl.step_phase
	p.x *= lerpf(1.0, hip, fp); p.x += sin(ph) * 0.012 * bob; p.y += -absf(cos(ph)) * 0.012 * bob + pl.land_dip * 0.4 * fp
	var sw: Vector2 = m.sway * (0.0 if m.calm_ui else 1.0) * fp; p.x -= sw.x * 0.14; p.y += sw.y * 0.10
	_up = move_toward(_up, 1.0 if d.up else 0.0, dt / 0.34); var low := 1.0 - smoothstep(0.0, 1.0, _up); p += Vector3(0.03, -0.42, 0.10) * low
	var y := dd.normalized(); y = Basis.from_euler(Vector3(sw.y, sw.x, 0.0)) * y; var el := ELBOW + (p - (REST[0] as Vector3)) * Vector3(0.42, 0.40, 0.25); el.x *= lerpf(1.0, hip, fp)
	var z := el - p; z -= y * z.dot(y); z = z.normalized() if z.length_squared() > 1e-5 else Vector3.BACK
	at = Transform3D(Basis(y.cross(z).normalized(), y, z), p); m.view.transform = at; root.transform = Transform3D.IDENTITY; rig.elbow = el; RaceArt.hammer_arm({"arm": rig.arm, "elbow": el}, at)
	turn = _chest(d); var o := d.bounce_for - d.bounced; rock = 0.0 if d.bounced <= 0.0 else 0.075 * smoothstep(0.0, 0.06, o) * (1.0 - smoothstep(0.2, 0.72, o / d.bounce_for)); _light(dt, d)

## the hero's chest from behind: his right shoulder to the front, round with each cut and back
func _chest(d: Duel) -> float:
	if d.broken > 0.0: return 0.45
	if d.bounced > 0.0:   # (flung back round the way the cut came from, and only then square again)
		var u := d.bounce_for - d.bounced; return lerpf(lerpf(-0.13, [0.62, -0.86, 0.22][d.off], smoothstep(0.0, 0.15, u)), -0.25, smoothstep(0.37, 0.97, u / d.bounce_for))
	if d.cut >= 0:
		var s := d.cut_t; var L: Array = [[0.45, -0.80], [-0.75, 0.30], [0.10, -0.45]][d.cut]; var hit: float = Duel.CUTS[d.cut].at
		return lerpf(lerpf(-0.25, L[0], smoothstep(0.0, hit * 0.6, s)), L[1], smoothstep(hit * 0.55, hit * 1.5, s)) if s < hit * 2.2 else lerpf(L[1], -0.25, smoothstep(hit * 2.2, float(Duel.CUTS[d.cut].end), s))
	return 0.10 if d.guard else -0.25

## the blade out of the hilt, its light on what is near, and the fan of where it has just been: all in the space the weapon is held in
func _light(dt: float, d: Duel) -> void:
	air.transform = at.affine_inverse(); var out := smoothstep(0.0, 1.0, d.draw); var on := 1.0 if out > 0.01 else 0.0; var beat := 1.0 + 0.9 * d.jolt + 0.8 * maxf(0.0, 1.0 - d.parry_t * 5.0)
	var mo := at * Vector3(0.0, SaberArt.MOUTH[0], 0.0); var ti := at * Vector3(0.0, SaberArt.MOUTH[0] + SaberArt.LONG * out, 0.0); var H := SaberArt.HIST
	seg[0] = Vector4(mo.x, mo.y, mo.z, on); seg[1] = Vector4(ti.x, ti.y, ti.z, 0.0); bmat.set_shader_parameter("seg", seg); bmat.set_shader_parameter("beat", beat); hmat.set_shader_parameter("lit", out); blade.visible = on > 0.0
	light.position = mo.lerp(ti, 0.42); light.light_energy = out * 1.15 * beat * (0.94 + 0.06 * sin(clock * 31.0)); light.visible = out > 0.02
	var sp := (ti - _tip).length() / maxf(dt, 0.001); _tip = ti; var fill := hw[1] < clock - 0.35; var s := 0.0 if fill else smoothstep(3.2, 8.5, sp) * out
	if clock - hw[1] >= 0.014 or fill:
		for i in range(H - 1, 0, -1): hm[i] = hm[i - 1]; ht[i] = ht[i - 1]; hs[i] = hs[i - 1]; hw[i] = hw[i - 1]
		if fill: hw[1] = clock - 0.001
	hm[0] = mo; ht[0] = ti; hs[0] = s; hw[0] = clock
	if fill:
		hm.fill(mo); ht.fill(ti); hs.fill(0.0)
		for i in H: hw[i] = clock - 0.02 * i
	var most := 0.0
	for i in H: most = maxf(most, hs[i])
	fan.visible = most > 0.02
	if not fan.visible: return
	for i in H: fa[i] = Vector4(hm[i].x, hm[i].y, hm[i].z, clock - hw[i]); fb[i] = Vector4(ht[i].x, ht[i].y, ht[i].z, hs[i])
	fmat.set_shader_parameter("ha", fa); fmat.set_shader_parameter("hb", fb)

## what is drawn of it, made ready as the stage begins (Fx.unseen)
func warm() -> Array: return RhinoArt.tiny([[hilt.mesh, hilt, hilt.layers], [blade.mesh, blade, blade.layers], [fan.mesh, fan, fan.layers], [(root.get_node("hand") as MeshInstance3D).mesh, root.get_node("hand"), hilt.layers]])
