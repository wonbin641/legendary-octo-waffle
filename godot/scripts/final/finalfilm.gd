class_name FinalFilm
extends Node3D
## 최종장1's opening (1.110.0, the owner's: "강릉 공군 기지에서 적 항공기들이 관찰되고 대규모 폭격 후 드론공습이 시작되는것이 한
## 30초간나오고"): half a minute of the first morning of the war, and then you are in the seat. The base at peace; the Singung's
## mate has something over the sea in his binoculars; the bombers come in over the beach; their bombs walk down the runway to the
## lens, take the hangars and the jets, and come on at the gun's hill; the last one throws you down. Your gunner does not get up:
## you take his seat, and the sky is full of drones. Then the fight, from the very same eye. It is played in the stage itself
## (Airbase.strike burns what BOMBS hits, as far as the film has got; skipped, all of it), with the aircraft, the bombs and the far swarm of
## its own, gone after it. It borrows the camera and gives it back as it was. Drawn from no random numbers of the game's.

const CUTS := [0.0, 4.2, 8.2, 12.0, 15.0, 18.0, 21.0, 25.2, 30.0]      # its music is laid on these (tools/airbase/music.py's CUTS: the tests compare the two)
const RAIN := [12.0, 21.0]             # the bombing, first to last (Airbase.BOMBS' 0 .. 1)
const HIT := 21.0                      # the one that throws you down
const SUB := "남북전쟁의 첫 아침 · 07시 05분"
static func length() -> float: return CUTS[-1]
## what is said (the bar under the picture; {} is the hero): when, who, what
const SAID := [[4.5, "감시병", "동해 상공에 미식별 항적 다수! 전부 이쪽으로 옵니다!"], [8.5, "기지 방송", "공습경보! 실제 상황이다! 전 장병은 대피하라!"], [22.5, "소대장", "사수가 쓰러졌다! {} 일병!"], [24.8, "소대장", "네가 발칸을 잡아!"], [27.0, "감시병", "드론 떼가 온다!"]]

## the shots: from a to b; the camera's eye, what it looks at and its lens, keyed in the film's seconds (GiantMoves.weigh). in: whose
## measure they are in: "base" (u, height, v of the base: AirbaseArt.A), "crew" (the Singung's own), "you" (the world's). hand: how
## much it is held by hand; fleet: the aircraft in it: [their leader at a (u, height, v), how fast (the same), how many Vs of bombers, how many fighters]
const SHOTS := [
	{"a": 0.0, "b": 4.2, "in": "base", "dip": 1.2, "hand": 0.10, "eye": [[0.0, Vector3(-196, 2.5, -126)], [4.2, Vector3(-172, 3.3, -127)]], "to": [[0.0, Vector3(-40, 11, -70)], [4.2, Vector3(-20, 13, -66)]], "fov": [[0.0, 40.0], [4.2, 37.0]]},
	{"a": 4.2, "b": 6.2, "in": "crew", "hand": 0.35, "eye": [[4.2, Vector3(2.25, 1.60, 1.05)], [6.2, Vector3(2.02, 1.62, 0.92)]], "to": [[4.2, Vector3(0.60, 1.60, -0.62)], [6.2, Vector3(0.60, 1.62, -0.62)]], "fov": [[4.2, 34.0], [6.2, 31.0]]},
	{"a": 6.2, "b": 8.2, "in": "base", "glass": true, "hand": 0.16, "eye": [[6.2, Vector3(-9, 15.4, -12)]], "to": [[6.2, Vector3(-880, 150, -2180)], [6.9, Vector3(-905, 178, -2160)], [8.2, Vector3(-890, 172, -2160)]], "fov": [[6.2, 8.2], [7.0, 7.4], [8.2, 5.6]], "fleet": [Vector3(-950, 150, -2280), Vector3(78, -2, 180), 5, 7]},
	{"a": 8.2, "b": 10.0, "in": "base", "hand": 0.12, "eye": [[8.2, Vector3(-150, 4.6, -352)], [10.0, Vector3(-150, 4.4, -352)]], "to": [[8.2, Vector3(-622, 74, -1352)], [9.1, Vector3(-521, 74, -1160)], [10.0, Vector3(-420, 74, -967)]], "fov": [[8.2, 12.0], [10.0, 16.5]], "fleet": [Vector3(-590, 92, -1290), Vector3(112, -6, 214), 5, 8]},
	{"a": 10.0, "b": 12.0, "in": "base", "hand": 0.6, "track": 0.86, "eye": [[10.0, Vector3(-262, 2.0, -238)]], "to": [[10.0, Vector3(-330, 60, -420)]], "fov": [[10.0, 60.0], [11.1, 72.0], [12.0, 62.0]], "fleet": [Vector3(-478, 104, -468), Vector3(205, -3, 150), 5, 6]},
	{"a": 12.0, "b": 15.0, "in": "base", "hand": 0.25, "eye": [[12.0, Vector3(-58, 1.7, -238)], [15.0, Vector3(-55, 1.8, -239)]], "to": [[12.0, Vector3(-430, 20, -214)], [14.0, Vector3(-300, 18, -210)], [15.0, Vector3(-150, 16, -206)]], "fov": [[12.0, 40.0], [15.0, 56.0]], "fleet": [Vector3(-560, 240, -250), Vector3(196, 0, 14), 4, 4]},
	{"a": 15.0, "b": 18.0, "in": "base", "hand": 0.30, "eye": [[15.0, Vector3(30, 2.6, -84)], [18.0, Vector3(38, 2.8, -82)]], "to": [[15.0, Vector3(110, 14, -190)], [16.3, Vector3(196, 13, -116)], [17.1, Vector3(206, 13, -58)], [18.0, Vector3(180, 12, -84)]], "fov": [[15.0, 58.0], [18.0, 54.0]], "fleet": [Vector3(-60, 270, -330), Vector3(200, 4, 30), 3, 4]},
	{"a": 18.0, "b": 21.0, "in": "base", "hand": 0.22, "eye": [[18.0, Vector3(47, 27, 86)], [21.0, Vector3(36, 23.6, 68)]], "to": [[18.0, Vector3(-4, 17, -130)], [21.0, Vector3(0, 16, -110)]], "fov": [[18.0, 45.0], [21.0, 42.0]], "fleet": [Vector3(-470, 118, -500), Vector3(190, 0, 46), 5, 6]},
	{"a": 21.0, "b": 25.2, "in": "you", "hand": 0.15, "eye": [[21.0, Vector3(-1.05, 17.1, 3.15)], [21.35, Vector3(-1.45, 15.95, 3.45), 2], [23.3, Vector3(-1.45, 15.93, 3.45)], [24.4, Vector3(-1.30, 16.45, 3.30)], [25.2, Vector3(-1.05, 16.98, 2.95)]],
		"to": [[21.0, Vector3(2.0, 17.2, -20)], [21.35, Vector3(5.0, 25.0, -9.0), 2], [22.4, Vector3(4.0, 21.0, -9.0)], [23.5, Vector3(0.4, 16.4, -2.0)], [25.2, Vector3(0.1, 17.0, -4.0)]], "roll": [[21.0, 0.0], [21.35, 58.0, 2], [22.6, 52.0], [24.2, 20.0], [25.2, 0.0]], "fov": [[21.0, -1.0]]},
	{"a": 25.2, "b": 30.0, "in": "you", "hand": 0.06, "eye": [[25.2, Vector3(-1.05, 16.98, 2.95)], [26.5, Vector3(0.0, 17.35, 0.92), 1], [30.0, Vector3(0.0, 17.35, 0.92)]], "to": [[25.2, Vector3(0.1, 17.0, -4.0)], [26.5, Vector3(-3.0, 18.2, -30.0)], [27.4, Vector3(3.5, 20.4, -30.0)], [29.0, Vector3(6.5, 20.8, -30.0)], [29.6, Vector3(0.0, 17.35, -30.0), 1], [30.0, Vector3(0.0, 17.35, -30.0)]], "fov": [[25.2, -1.0], [27.1, -1.0], [28.2, 34.0], [29.0, 32.0], [29.65, -1.0]]},
]
## explosions beside the ones that leave their mark (Airbase.BOMBS): off where nobody goes: [when (s), u, v, how big]
const MORE := [[12.25, -277.0, -237.0, 1.06], [12.45, -618.0, -311.0, 1.39], [12.68, -597.0, -138.0, 1.36], [12.84, 226.0, -279.0, 1.45], [12.97, -188.0, -129.0, 1.15], [13.14, 242.0, -134.0, 1.3], [13.33, -233.0, -154.0, 1.48], [13.54, -482.0, -298.0, 1.44], [13.74, 370.0, -129.0, 1.18], [14.0, -587.0, -314.0, 1.18],
	[14.22, -462.0, -164.0, 1.45], [14.37, 69.0, -322.0, 1.28], [14.63, -452.0, -252.0, 1.21], [14.8, -433.0, -181.0, 1.24], [14.92, -284.0, -258.0, 1.25], [15.05, 223.0, -301.0, 1.37], [15.2, 557.0, -269.0, 1.46], [15.33, -274.0, -134.0, 1.05], [15.59, 62.0, -262.0, 1.36], [15.77, 157.0, -306.0, 1.28],
	[16.0, 484.0, -242.0, 1.38], [16.24, -318.0, -314.0, 1.15], [16.37, -364.0, -235.0, 1.39], [16.5, -214.0, -322.0, 1.38], [16.7, 248.0, -246.0, 1.09], [16.88, -443.0, -184.0, 1.05], [17.08, -506.0, -298.0, 1.44], [17.21, 460.0, -303.0, 1.19], [17.42, -94.0, -239.0, 1.27], [17.59, -139.0, -258.0, 1.0],
	[17.73, 162.0, -273.0, 1.42], [17.88, -141.0, -248.0, 1.18], [18.14, 536.0, -255.0, 1.14], [18.37, -1.0, -291.0, 1.22], [18.58, -558.0, -158.0, 1.09], [18.75, 529.0, -235.0, 1.15], [19.01, -140.0, -164.0, 1.33], [19.27, 98.0, -127.0, 1.36], [19.42, 25.0, -255.0, 1.35], [19.56, 500.0, -157.0, 1.16],
	[19.78, 31.0, -143.0, 1.36], [19.97, -8.0, -322.0, 1.16], [20.21, -221.0, -173.0, 1.24], [20.34, 66.0, -291.0, 1.36], [20.54, -212.0, -237.0, 1.45], [20.7, 70.0, -250.0, 1.16], [20.9, -49.0, -163.0, 1.25]]
const FALL := 1.5                      # how long before it strikes a bomb is seen falling (s)

const LENS := """
shader_type canvas_item;
// over the picture: the two rounds of a pair of binoculars, a dazed man's double sight, and his eyelids
uniform sampler2D screen : hint_screen_texture, filter_linear; uniform float glass; uniform float lids; uniform float daze; uniform float wide = 1.78;
void fragment() {
	vec2 uv = SCREEN_UV; vec2 p = (uv - 0.5) * vec2(wide, 1.0); vec3 c = vec3(0.0); float a = 0.0; float m = 0.0;
	if (daze > 0.002) {
		vec2 o = vec2(0.011, 0.0045) * daze; c = (texture(screen, uv + o).rgb + texture(screen, uv - o).rgb) * 0.34 + (texture(screen, uv + o * 2.3).rgb + texture(screen, uv - o * 2.3).rgb) * 0.16;
		c = mix(c, vec3(dot(c, vec3(0.3, 0.55, 0.15))), 0.6 * daze) * (1.0 - 0.6 * daze * smoothstep(0.2, 0.95, length(p))); a = min(1.0, daze * 4.0);
	}
	if (glass > 0.002) {
		float d = min(length(p - vec2(-0.235, 0.0)), length(p - vec2(0.235, 0.0))); m = max(m, max(smoothstep(0.372, 0.386, d), 0.60 * smoothstep(0.26, 0.386, d)) * glass);
		float x = abs(p.x); float near = abs(fract(p.x / 0.055 + 0.5) - 0.5) * 0.055; float tick = step(near, 0.0009) * step(x, 0.23) * step(abs(p.y - 0.10), mod(floor(x / 0.055 + 0.5), 2.0) > 0.5 ? 0.007 : 0.013); m = max(m, 0.62 * tick * glass);
	}
	if (lids > 0.002) { float h = 0.60 * (1.0 - lids) * (1.0 - 0.30 * p.x * p.x / (wide * wide * 0.25)); m = max(m, max(smoothstep(h - 0.10 * lids - 0.02, h + 0.015, abs(p.y + 0.02 * lids)), lids > 0.985 ? 1.0 : 0.0)); }
	COLOR = vec4(c * (1.0 - m), max(a, m));
}
"""

var ab: Airbase; var cam: Camera3D; var player: Player
var lens: ColorRect; var lmat: ShaderMaterial         # over the picture, under the bars (Cut puts it there)
var t := 0.0; var shot := -1; var over := false; var _made := 0
var line := ""; var black := 1.0; var white := 0.0; var flash_k := 1.0; var shake_k := 1.0; var phone := false; var fov0 := 75.0
var gun: VulcanArt.Rig = null; var beside := 0.0      # the gun you wake beside and sit down at, and how far along the ridge it stands (협동: each at his own)
var _saved: Array = []; var _shake := 0.0; var _clock := 0.0; var _view := Transform3D.IDENTITY; var _base := 0.0; var R := RandomNumberGenerator.new()
var _big: MultiMesh; var _small: MultiMesh; var _bombs: MultiMesh; var _swarm: Array = []; var _sw: Array = []; var _helmet: MeshInstance3D; var _voice: JetVoice; var _rain: Array = []; var _ring: AudioStreamPlayer
const NONE := Transform3D(Basis(Vector3.ZERO, Vector3.ZERO, Vector3.ZERO), Vector3.ZERO)

## (another place's film has shots and cuts of its own: NightFilm)
func shots() -> Array: return SHOTS
func cuts() -> Array: return CUTS
## the camera borrowed, the glass before it made
func borrow(a: Airbase, c: Camera3D, p: Player) -> void:
	name = "FinalFilm"; ab = a; gun = a.raid.seat.gun.rig; beside = a.raid.seat.gun.at.x; cam = c; player = p; fov0 = c.fov; R.seed = 2310
	for k: String in ["fov", "near", "far", "global_transform"]: _saved.push_back([k, c.get(k)])
	lens = ColorRect.new(); lens.name = "Lens"; lens.mouse_filter = Control.MOUSE_FILTER_IGNORE; lens.set_anchors_preset(Control.PRESET_FULL_RECT); var sh := Shader.new(); sh.code = LENS; lmat = ShaderMaterial.new(); lmat.shader = sh; lens.material = lmat; lens.visible = false
func begin(a: Airbase, c: Camera3D, p: Player) -> void:   # (phone, flash_k and shake_k set before it)
	borrow(a, c, p)
	for b: Array in Airbase.BOMBS: _rain.push_back([lerpf(RAIN[0], RAIN[1], b[0]), b[1], b[2], b[3], true])
	for i in MORE.size():
		if not phone or i % 2 == 0: _rain.push_back(MORE[i] + [false])
	_rain.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0]); if ab.men != null: ab.men.show(false)      # (the ridge's other men come after it)

## the camera given back as it was
func give_back() -> void:
	for s: Array in _saved:
		if is_instance_valid(cam): cam.set(s[0], s[1])
	_saved.clear(); over = true; Snd.sfx_lowpass(20000.0)
	if is_instance_valid(_ring): _ring.stop()
## everything as it was before it, but for the base: bombed, as the fight has it
func end() -> void:
	give_back()
	if ab != null:
		ab.strike(1.0, maxf(0.0, 16.0 - maxf(0.0, t - RAIN[0]))); gun.turn = 0.0; gun.elev = 0.0; gun.spin = 0.0; gun.pose(); ab.crew.glasses = false; ab.crew.aiming = true; ab.crew.spot = Vector3.INF
		if t < CUTS[-1]: ab.boom.quiet()      # (left in the middle: no bomb of its goes on going off)
		ab.raid.voice.hush(); ab.raid.voice.begin(); if ab.men != null: ab.men.show(true)
	for fam: String in ["f1_", "s4_"]:
		if t < CUTS[-1]: Snd.hush(fam)
	Snd.loop("f1_amb", 0.0)
	if is_instance_valid(lens): lens.queue_free()
	ab = null; gun = null; player = null; queue_free()

# ---------------- what is its own ----------------
func _many(mesh: Mesh, n: int, m: Material) -> MultiMesh:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = mesh; mm.instance_count = n
	for i in n: mm.set_instance_transform(i, NONE)
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = m; mi.custom_aabb = AABB(Vector3(-3500, -200, -3500), Vector3(7000, 3000, 7000)); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi); return mm
## made in a few frames under the black, all of it drawn once there, so that nothing has to be made ready while it plays
func _prepare() -> void:
	match _made:
		1: ab.strike(0.0); ab.boom.clear(); _big = _many(JetArt.bomber(), 25, AirbaseArt.solid(true)); _small = _many(JetArt.delta(), 8, AirbaseArt.solid(true)); _bombs = _many(JetArt.bomb(), 24, AirbaseArt.solid(true))
		2:
			for q: Array in [[RaidArt.dart(), 50 if phone else 110], [RaidArt.cross(), 22 if phone else 48], [RaidArt.hexa(), 10 if phone else 22]]: _swarm.push_back(RaidArt.Crowd.new(self, q[0], RaidArt.skin(), q[1]))
			for c: RaidArt.Crowd in _swarm:
				for i in c.cap: _sw.push_back([c, 0.18 + 0.62 * R.randfn(0.0, 0.62), R.randf_range(760.0, 1500.0), clampf(0.42 + 0.27 * R.randfn(), 0.02, 1.2), R.randf() * TAU, R.randf_range(0.8, 1.25)])
			_helmet = MeshInstance3D.new(); _helmet.mesh = helmet(); _helmet.material_override = AirbaseArt.solid(true); _helmet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(_helmet)
		3:   # (before the lens at once)
			cam.near = 0.12; cam.far = 3000.0; cam.fov = 70.0; cam.look_at_from_position(Vector3(0, 60, 0), Vector3(0, 60, -100)); lens.visible = true; lmat.set_shader_parameter("glass", 0.003); lmat.set_shader_parameter("daze", 0.003); lmat.set_shader_parameter("lids", 0.003)
			for i in 3: _big.set_instance_transform(i, Transform3D(Basis(Vector3.UP, 1.0 + i), Vector3(-30 + 30 * i, 60, -90))); _small.set_instance_transform(i, Transform3D(Basis(Vector3.UP, 1.0 + i), Vector3(-30 + 30 * i, 72, -90))); _bombs.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(-4 + 4 * i, 56, -20)))
			for i in 3: var c: RaidArt.Crowd = _swarm[i]; c.begin(); c.put(Transform3D(Basis.IDENTITY, Vector3(-3 + 3 * i, 62, -12)), Color(0, 0, 0, 1)); c.end()
			_helmet.position = Vector3(0, 59, -4); ab.boom.bomb(Vector3(0, 50, -80), 1.0); ab.boom.splash(Vector3(8, 55, -60), 1.0)
		4:   # (what is to be heard, read in as well: on the web each sound is made the browser's own the first time it is heard)
			for nm: String in heard():
				for st: AudioStream in Snd.takes(nm):
					if OS.has_feature("web") and not AudioServer.is_stream_registered_as_sample(st): AudioServer.register_stream_as_sample(st)
			Snd.hum_ready(); _ring = AudioStreamPlayer.new(); _ring.bus = "Music"; _ring.stream = Snd.takes("f1_deaf")[0] if not Snd.takes("f1_deaf").is_empty() else null; add_child(_ring)      # (on the music's bus: the sounds' own is shut while his ears ring)
		6:
			ab.boom.clear(); lens.visible = false
			for q: String in ["glass", "daze", "lids"]: lmat.set_shader_parameter(q, 0.0)
			for mm: MultiMesh in [_big, _small, _bombs]:
				for i in mm.instance_count: mm.set_instance_transform(i, NONE)
			for c: RaidArt.Crowd in _swarm: c.begin(); c.end()
			_helmet.visible = false
static func heard() -> Array: return ["f1_radio", "f1_siren", "f1_fall", "f1_boom", "f1_far", "f1_deaf", "f1_ready", "f1_clank", "f1_buzz", "f1_spin", "f1_amb", "s4_whine", "s4_roar", "s4_far"]

## a soldier's helmet, by itself (his gunner's)
static func helmet() -> ArrayMesh:
	var k := ArtKit.new(); var out := PackedVector2Array(); var skin := PackedVector2Array()
	for i in 9: var a := PI * 0.5 * i / 8.0; out.push_back(Vector2(0.142 * cos(a) + 0.004, 0.155 * sin(a))); skin.push_back(Vector2(0.128 * cos(a), 0.140 * sin(a)))
	k.paint("5b5f45", 0.0, 0.9, AirbaseArt.CANVAS); k.at(Vector3.ZERO, Vector3.ZERO, Vector3(0.92, 1.0, 1.12)); k.lathe(out, 28); k.pop()
	k.paint("1c1d18", 0.0, 0.95, AirbaseArt.PLAIN); k.at(Vector3.ZERO, Vector3.ZERO, Vector3(0.92, 1.0, 1.12)); skin.reverse(); k.lathe(skin, 28); k.torus(0.140, 0.007, 28, 5); k.pop()
	for s: float in [-1.0, 1.0]: k.at(Vector3(s * 0.12, -0.05, 0.02), Vector3(0, 0, s * 0.35)); k.rbox(Vector3(0.010, 0.13, 0.024), Vector3.ZERO, 0.003, 1); k.pop()
	for q: Array in [[0.05, 0.10, 0.09, "474b35"], [-0.06, 0.06, 0.11, "7a7655"], [0.09, 0.05, -0.05, "3a3d2c"], [-0.04, 0.12, -0.03, "474b35"], [0.0, 0.05, -0.135, "7a7655"]]:      # its cover's pattern, a few blots
		var n := Vector3(q[0] / 0.92, q[1], q[2] / 1.12).normalized(); JetArt.disc(k, Vector3(n.x * 0.146 * 0.92, n.y * 0.156, n.z * 0.146 * 1.12), 0.036, n, Color(q[3]))
	return k.mesh()

# ---------------- the running of it ----------------
## a frame of it; true once it is over
func step(dt: float) -> bool:
	if over: return true
	if _made < 7: _made += 1; _prepare(); return false
	var was := t; t += dt; _clock += dt
	if shot < 0: _cut_to(0)
	while shot + 1 < shots().size() and t >= float(shots()[shot + 1].a): _cut_to(shot + 1)
	if t >= float(cuts()[-1]): black = 1.0; over = true; return true
	_go(shots()[shot], was, dt); return false
## what goes on in it from `was` to now
func _go(S: Dictionary, was: float, dt: float) -> void:
	ab.boom.step(dt); ab.raid.voice.come(dt); ab.t += dt
	if t > RAIN[0]: ab.strike((t - RAIN[0]) / (RAIN[1] - RAIN[0]))
	_events(was, t); _camera(S, dt); _fleet(S, dt); _falling(); _screen(S)
	if shot >= SHOTS.size() - 1: _drones(dt)
	ab.crew.tick(dt)
## straight to a moment of it, everything before it done (for a picture)
func seek(at: float, dt := 1.0 / 30.0) -> void:
	while (t < at or _made < 7) and not over: step(dt)

func _cut_to(i: int) -> void:
	shot = i; var S: Dictionary = SHOTS[i]; _shake *= 0.3; _voice = JetVoice.new(0, "s4") if S.has("fleet") else null
	match i:
		0: Snd.play("f1_radio", 0.16, null, true)
		1: ab.crew.aiming = false; ab.crew.glasses = true; ab.crew.spot = AirbaseArt.A(-900, -2200, 170); ab.crew.helper.takes = 1.15
		7: ab.crew.glasses = false; ab.crew.spot = Vector3.INF
		8:   # the one that throws you down
			var p := Vector3(9.0, 0.0, -12.5); p.y = AirbaseArt.lay(p.x, p.z); ab.boom.bomb(p, 1.15); white = 0.9 * flash_k; _shake = 1.0; Snd.play("f1_boom", 1.5, RaidVoice.ear(p), true); Snd.sfx_lowpass(420.0)
			if is_instance_valid(_ring) and _ring.stream != null: _ring.volume_db = linear_to_db(maxf(0.0001, 0.62 * Snd.volume)); _ring.play()
			for j in 5: ab.boom.soft_at(Vector3(R.randf_range(-5, 7), 15.4, R.randf_range(-7, -2)), Vector3(R.randf_range(-2.6, 0.4), R.randf_range(0.5, 1.4), R.randf_range(0.6, 2.4)), R.randf_range(3.2, 5.0), R.randf_range(2.2, 3.4), 1.5, AirBoom.DUST, 0.12 * j)
			for j in 14: var a := R.randf() * TAU; ab.boom.clod_at(Vector3(cos(a) * R.randf_range(0.6, 4.0), 22.0 + R.randf() * 5.0, sin(a) * R.randf_range(0.6, 4.0)), Vector3(R.randf_range(-1.5, 0.5), R.randf_range(-3, 1), R.randf_range(0, 2)), 5.0, R.randf_range(0.03, 0.10), 15.53, 0, R.randf_range(0.3, 1.3))
			_helmet.visible = true; ab.crew.spot = Vector3(-1.4, 16.4, 3.4); ab.crew.helper.takes = 0.0

## everything that happens at its moment
func _once(at: float, was: float, now: float) -> bool: return was < at and now >= at
func _events(was: float, now: float) -> void:
	for q: Array in SAID:
		if _once(q[0], was, now): line = str(q[1]) + ": " + str(q[2]).replace("{}", Game.HERO)
	if _once(4.35, was, now): Snd.play("f1_radio", 0.55, null, true); ab.crew.say(3.6)
	if _once(7.1, was, now): Snd.play("f1_siren", 0.62, null, true)
	for q: Array in [[11.0, 0.6], [11.9, 0.8], [13.2, 0.55], [16.2, 0.7], [19.4, 0.8], [20.05, 1.3]]:
		if _once(q[0], was, now): Snd.play("f1_fall", float(q[1]) * 0.8, null, true)
	if _once(22.5, was, now): Snd.play("f1_radio", 0.40, null, true); ab.crew.say(3.5)
	if _once(26.35, was, now): Snd.play("f1_ready", 0.42, null, true)
	if _once(26.9, was, now): Snd.play("f1_radio", 0.55, null, true); ab.crew.say(2.5)
	for i in _rain.size():
		var b: Array = _rain[i]
		if not _once(b[0], was, now): continue
		var p := AirbaseArt.A(b[1], b[2]); p.y = AirbaseArt.lay(p.x, p.z); var d := p.distance_to(cam.global_position); var big: float = b[3]
		if b[4] or d < 160.0: ab.boom.bomb(p, big)
		else: ab.boom.far_bomb(p, big)
		_jolt(clampf(46.0 * big / maxf(d, 20.0), 0.0, 0.9))
		if b[4] or i % 2 == 0: ab.raid.voice.far("f1_boom", big * (0.48 if b[4] else 0.32), p)      # (thirty of them in nine seconds: any louder and they tear, all together)
	for i in 14:
		if _once(13.0 + i * 0.58, was, now): var q := AirbaseArt.A(lerpf(-420, 380, fposmod(i * 0.618, 1.0)), [-250.0, -190.0, -140.0][i % 3], 12.0); ab.boom.soft_at(q, Vector3(R.randf_range(-3, 3), 2.5, R.randf_range(-3, 3)), 15.0, R.randf_range(26, 38), 0.8, AirBoom.PALL)
	Snd.loop("f1_amb", 0.6 if now < RAIN[0] or now > 25.0 else 0.3)
	# his ears open again
	if now > HIT: Snd.sfx_lowpass(420.0 if now < 23.0 else minf(20000.0, 420.0 * pow(48.0, (now - 23.0) / 3.0)))
	# in the seat: the motors turned over
	if now > 26.4:
		var k := smoothstep(26.4, 27.0, now) * (1.0 - smoothstep(29.2, 29.8, now)); Snd.loop("f1_spin", 0.30 * k, 0.72)
func _jolt(k: float) -> void: _shake = maxf(_shake, k)
## (a lens of -1: the player's own, `mine`)
static func _mix(K: Array, at: float, mine := 0.0) -> Variant:
	var W := GiantMoves.weigh(K, at); var v := Vector3.ZERO; var s := 0.0; var three := typeof(W[0][1]) == TYPE_VECTOR3
	for q: Array in W:
		if three: v += (q[1] as Vector3) * float(q[0])
		else: s += (float(q[1]) if float(q[1]) >= 0.0 else mine) * float(q[0])
	return v if three else s
## the camera where the shot has it, held by hand, shaken: [its eye, what it looks at]
func _frame(S: Dictionary, dt: float) -> Array:
	var eye: Vector3 = _mix(S.eye, t); var to: Vector3 = _mix(S.to, t); var fov: float = _mix(S.fov, t, fov0); var roll: float = _mix(S.roll, t) if S.has("roll") else 0.0
	match str(S.in):
		"base": eye = AirbaseArt.A(eye.x, eye.z, eye.y); to = AirbaseArt.A(to.x, to.z, to.y)
		"crew": eye = ab.crew.root.global_transform * eye; to = ab.crew.root.global_transform * to
		"you": eye.x += beside; to.x += beside
	if S.has("track"):      # after the aircraft as they go over, a little behind them
		var F: Array = S.fleet; var c: Vector3 = F[0] + F[1] * (t - float(S.a)); var at := AirbaseArt.A(c.x, c.z, c.y); var d := (at - eye).normalized()
		if d.y > 0.88: d = Vector3(d.x, 0.0, d.z).normalized() * 0.475 + Vector3(0, 0.88, 0)
		var was := -_view.basis.z if t - float(S.a) > dt * 1.5 else d; to = eye + was.slerp(d, 1.0 - exp(-dt * 9.0 * float(S.track))) * 100.0
	cam.fov = fov
	_view = Transform3D(Basis.IDENTITY, eye).looking_at(to, Vector3.UP); var B := _view.basis * Basis(Vector3.BACK, deg_to_rad(roll))
	# held by hand; and shaken
	var h: float = float(S.get("hand", 0.2)) * lerpf(0.35, 1.0, shake_k) * deg_to_rad(1.0); var c := _clock; _shake = move_toward(_shake, 0.0, dt * 1.35); var s := _shake * _shake * shake_k
	B = B * Basis.from_euler(Vector3(h * (sin(c * 1.7) + 0.5 * sin(c * 4.1 + 1.0)) + s * 0.045 * sin(c * 47.0), h * (sin(c * 1.3 + 2.0) + 0.5 * sin(c * 3.3)) + s * 0.045 * sin(c * 41.0 + 1.0), s * 0.05 * sin(c * 37.0 + 2.0)))
	cam.global_transform = Transform3D(B, eye + Vector3(sin(c * 53.0), sin(c * 61.0 + 1.0), sin(c * 47.0 + 2.0)) * s * 0.10); return [eye, to]
func _camera(S: Dictionary, dt: float) -> void:
	var A := _frame(S, dt); var eye: Vector3 = A[0]; var to: Vector3 = A[1]
	if str(S.in) == "you" and shot == SHOTS.size() - 1:      # (the gun turns with his eye, as it will in the fight)
		var d := to - eye; gun.turn = lerpf(gun.turn, rad_to_deg(atan2(-d.x, -d.z)) * smoothstep(26.6, 27.2, t), 1.0 - exp(-dt * 7.0)); gun.elev = lerpf(gun.elev, rad_to_deg(asin(clampf(d.normalized().y, -0.1, 0.9))) * smoothstep(26.6, 27.2, t), 1.0 - exp(-dt * 7.0)); gun.pose()
	if _helmet.visible:
		var a := maxf(0.0, t - HIT); var k := exp(-a * 1.3); _helmet.transform = Transform3D(Basis(Vector3.UP, 0.8 + 0.5 * k) * Basis(Vector3.RIGHT, 2.35 + 0.42 * k * sin(a * 7.0)) * Basis(Vector3.BACK, 0.20 * k * sin(a * 5.3 + 1.0)), Vector3(-0.52 + beside, 15.53 + 0.125, 1.62))
		if t > 26.0: _helmet.visible = false

## the bombers in Vs of five, the fighters over them, along the shot's way
func _fleet(S: Dictionary, dt: float) -> void:
	var F: Array = S.get("fleet", []); var vs: int = F[2] if not F.is_empty() else 0; var fs: int = F[3] if not F.is_empty() else 0; var age := t - float(S.a)
	var way := AirbaseArt.A(F[1].x, F[1].z, 0.0).normalized() if vs > 0 else Vector3.BACK; var side := Vector3.UP.cross(way); var at := Vector3.ZERO
	if vs > 0: var c: Vector3 = F[0] + F[1] * age; at = AirbaseArt.A(c.x, c.z, c.y)
	for i in _big.instance_count:
		if i >= vs * 5: _big.set_instance_transform(i, NONE); continue
		var g := i / 5; var m := i % 5; var s := -1.0 if m % 2 == 1 else 1.0; var r := (m + 1) / 2; var o := Vector3([0.0, -92.0, 96.0, -185.0, 180.0][g], [0.0, 16.0, 9.0, 34.0, 26.0][g], [0.0, 66.0, 74.0, 140.0, 150.0][g])
		var bob := sin(_clock * 0.9 + i * 1.7); var p := at + side * (o.x + s * r * 25.0) + Vector3.UP * (o.y + r * 2.5 + bob * 0.8) - way * (o.z + r * 21.0); _big.set_instance_transform(i, Transform3D(Basis(way.cross(Vector3.UP).normalized() * -1.0, Vector3.UP, way) * Basis(Vector3.BACK, bob * 0.03), p))
	for i in _small.instance_count:
		if i >= fs: _small.set_instance_transform(i, NONE); continue
		var s := -1.0 if i % 2 == 1 else 1.0; var g := i / 2; var bob := sin(_clock * 1.3 + i * 2.3); var p := at + side * (s * (52.0 + g * 62.0)) + Vector3.UP * (42.0 + g * 13.0 + bob * 1.5) - way * (-34.0 + g * 48.0 + (11.0 if s > 0 else 0.0)); _small.set_instance_transform(i, Transform3D(Basis(way.cross(Vector3.UP).normalized() * -1.0, Vector3.UP, way) * Basis(Vector3.BACK, bob * 0.07 - s * 0.05), p))
	if _voice != null and vs > 0: _voice.fly(dt, Transform3D(Basis(side, Vector3.UP, way), at), 1.0, 1.25 if not S.has("glass") else 0.7)
## the bombs in the air: those that strike within FALL
func _falling() -> void:
	var i := 0
	for b: Array in _rain:
		var left := float(b[0]) - t
		if left <= 0.0 or left > FALL or i >= _bombs.instance_count: continue
		var p := AirbaseArt.A(b[1], b[2]); p.y = AirbaseArt.lay(p.x, p.z); var way := AirbaseArt.A(1.0, 0.10, 0.0); var down := 74.0 - 9.8 * left; var v := way * 105.0 + Vector3(0, -down, 0)
		var q := p - way * 105.0 * left + Vector3(0, 74.0 * left - 4.9 * left * left, 0); _bombs.set_instance_transform(i, Transform3D(Basis.looking_at(-v.normalized(), Vector3.UP).scaled(Vector3.ONE * 1.7), q)); i += 1
	while i < _bombs.instance_count: _bombs.set_instance_transform(i, NONE); i += 1
## the swarm, still far off, coming in over the sea
func _drones(dt: float) -> void:
	var a: float = t - float(CUTS[-2])
	for c: RaidArt.Crowd in _swarm: c.begin()
	for q: Array in _sw:
		var d: float = float(q[2]) - 62.0 * a + 24.0 * sin(_clock * 0.7 + q[4]); var th: float = q[1] + 0.012 * sin(_clock * 0.9 + q[4]); var dir := AirbaseArt.A(sin(th), -cos(th), 0.0); var p := dir * d + Vector3(0, 40.0 + 190.0 * float(q[3]) + 6.0 * sin(_clock * 1.6 + q[4]), 0)
		(q[0] as RaidArt.Crowd).put(Transform3D(AirRaid.facing(-dir + Vector3(0, -0.05, 0), 0.25 * sin(_clock * 1.1 + q[4])).scaled(Vector3.ONE * 4.2 * float(q[5])), p), Color(0, 0, 0, 1))
	for c: RaidArt.Crowd in _swarm: c.end()
	var k := smoothstep(26.2, 29.6, t)
	for i in 3: Snd.hum(i, "f1_buzz", 0.42 * k * [1.0, 0.8, 0.7][i], AirbaseArt.A([-40.0, 6.0, 46.0][i], -60.0, 24.0), [0.86, 1.0, 1.17][i] + 0.03 * sin(_clock * 0.8 + i))

## the screen over it: the black it opens from, the flash, the binoculars, the daze and the eyelids
func _screen(S: Dictionary) -> void:
	black = clampf(1.0 - (t - float(S.a)) / float(S.dip), 0.0, 1.0) if S.has("dip") else 0.0; white = maxf(0.0, white - get_process_delta_time() * 2.2) if t - HIT > 0.05 else white
	var a := t - HIT; var glass := 1.0 if S.has("glass") else 0.0; var daze := 0.0; var lids := 0.0
	if a >= 0.0: daze = (1.0 - smoothstep(1.8, 4.6, a)); lids = _mix([[0.0, 0.0], [0.28, 0.0], [0.42, 1.0, 1], [0.85, 1.0, 1], [1.25, 0.45], [1.5, 0.95, 1], [1.62, 0.95, 1], [2.1, 0.12], [2.9, 0.05], [3.02, 0.9, 1], [3.18, 0.0, 1]], a)
	if t > CUTS[-1] - 0.24: lids = smoothstep(CUTS[-1] - 0.24, CUTS[-1] - 0.03, t)
	var on := glass > 0.0 or daze > 0.002 or lids > 0.002
	if lens.visible != on: lens.visible = on
	if not on: return
	var sz := lens.get_viewport_rect().size; lmat.set_shader_parameter("wide", sz.x / maxf(1.0, sz.y)); lmat.set_shader_parameter("glass", glass); lmat.set_shader_parameter("daze", daze); lmat.set_shader_parameter("lids", lids)
