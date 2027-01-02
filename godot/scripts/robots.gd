class_name Robots
extends RefCounted
## The ship's crew (stage 4): CCTV turrets on the ceiling, fighting patrol robots, little quad drones, spider mines hidden in the
## floor, the queen bee drone and her archer drone bees on the bridge (Bees, 1.29.0), and in the main hall 응애 and its young (Mite,
## 1.39.0: until then a three-shell boss drone); homing rockets, the mines' blasts. Ported from src/07e_robots.js and src/07h_shipbots.js.

# shot: [min burst, max burst, seconds between bolts, damage, min pause, max pause]
const ROBOTS := {
	"cctv": {"name": "CCTV 포탑", "hp": 45, "speed": 0.0, "r": 0.3, "h": 0.45, "money": 500, "mode": "cctv", "sight": 30.0, "range": 32.0, "shot": [1, 1, 0.1, 4.0, 1.0, 1.6]},
	"patrol": {"name": "격투 순찰 로봇", "hp": 160, "speed": 1.6, "r": 0.4, "h": 1.95, "money": 1000, "mode": "patrol", "sight": 26.0, "punch": 15.0, "front": 70.0, "side": 105.0, "fly": 45.0},
	"droneA": {"name": "드론", "hp": 1, "speed": 5.5, "r": 0.45, "h": 0.35, "money": 800, "mode": "droneA", "sight": 36.0, "range": 40.0, "shot": [2, 3, 0.16, 5.0, 1.1, 1.9]},
	"mine": {"name": "스파이더 마인", "hp": 1, "speed": 8.5, "r": 0.35, "h": 0.32, "money": 500, "mode": "mine", "sight": 7.5, "dmg": 100.0},
	"gdrone": {"name": "여왕벌드론", "hp": 5000, "speed": 4.2, "r": 1.3, "h": 1.6, "money": 1500, "mode": "gdrone", "sight": 34.0, "range": 42.0, "mid": true},
	"mbee": {"name": "수컷벌 드론", "hp": 300, "speed": 4.6, "r": 0.8, "h": 1.2, "money": 1200, "mode": "mbee", "sight": 36.0, "range": 40.0},
	"mite": {"name": "응애", "hp": 27000, "speed": 3.6, "r": 5.0, "h": 8.6, "money": 2000, "mode": "mite", "sight": 90.0, "range": 90.0},
	"babymite": {"name": "새끼 응애", "hp": 45, "speed": 6.6, "r": 0.5, "h": 0.6, "money": 0, "mode": "babymite", "sight": 60.0, "dmg": 18.0},
}
# the outline of each from above at scale 1 (x0, x1, z0, z1), measured in the browser game
const FEET := {"mite": [-5.2, 5.2, -4.4, 5.2], "babymite": [-0.6, 0.6, -0.5, 0.6], "gdrone": [-1.1, 1.1, -0.7, 0.45], "mbee": [-0.75, 0.75, -1.1, 0.75], "cctv": [-0.18, 0.18, -0.21, 0.52], "patrol": [-0.42, 0.42, -0.45, 0.52],
	"droneA": [-0.56, 0.56, -0.56, 0.56], "mine": [-0.553432, 0.553432, -0.610434, 0.610434]}
const MAX_ROCKETS := 220

var en: Enemies
var player: Player
var game = null
var world: World
var fx: Fx = null
var proj: Proj
var rockets: Array = []    # {p, v, dmg, life, see_t, sees}
var blasts: Array = []     # mines going off: {at, t}
var rocket_mm: MultiMeshInstance3D = null
var _rocket_mesh: CylinderMesh = null
var _rockets_drawn := 0
var _mats := {}
var bees: Bees = null   # the queen bee and her drone bees (4-2)
var mite: Mite = null   # 응애, 4-3's boss, and its young (1.39.0)

func rnd(a: float, b: float) -> float: return randf_range(a, b)
## 협동 (1.113.0): whether what this one does next is another copy's to say (whomever it goes for keeps it: Crew), and a word
## about it to the others (CrewShip)
func led(e: Enemies.Foe) -> bool: return en.crew != null and en.crew.live and e.whom != en.crew.me
func tell(e: Enemies.Foe, what: String, l := []) -> void: if en.crew != null and en.crew.own != null: en.crew.own.say([what, e.nid] + l)

## what they let fly and leave behind, for Rehearsal (1.105.0): [a mesh, how it looks, (many at once: what each brings, Rehearsal.many_of)]
func first(who: Array) -> Array:
	var l: Array = []; var box := BoxMesh.new()
	if who.any(func(e: Enemies.Foe) -> bool: return e.robot): l.push_back([box, _rocket_mat(), 1])
	if bees != null: l.push_back([BeeArt.arrow_mesh(), BeeArt.art(), 1])
	if mite != null: l.append_array([[Rehearsal.tri(Rehearsal.STREAK), Mite.ring_mat()], [Rehearsal.tri(Rehearsal.ART), MiteArt.robot_mat(), 1], [box, MiteArt.star_mat(), 3]])
	return l
static func _rocket_mat() -> StandardMaterial3D:   # (the browser game's: steel, a faint warm glow)
	var m := Gfx.std(World.lin("c8ced8"), 0.35, 0.6); m.emission_enabled = true; m.emission = World.lin("331000"); return m

func _bees() -> Bees:
	if bees == null: bees = Bees.new(); bees.R = self
	return bees
func _mite() -> Mite:
	if mite == null: mite = Mite.new(self)
	return mite

## where the drones' bursts are drawn (DroneBoom, 1.100.0), made when the first is needed
var _boom: DroneBoom = null
var near := 1.0   # (how much nearer than it is a drone looks through the sight you hold: under 1 zoomed in)
func boom() -> DroneBoom:
	if _boom == null or not is_instance_valid(_boom): _boom = DroneBoom.new(); _boom.lights = 1 if en.phone else DroneBoom.LIGHTS; en.add_child(_boom)
	return _boom
## what shows round the fighting robots' kicks (PatrolFx, 1.107.0), made when the first is needed
var _kicks: PatrolFx = null
func kicks() -> PatrolFx:
	if _kicks == null or not is_instance_valid(_kicks): _kicks = PatrolFx.new(); _kicks.level(en.gfx, en.phone); en.add_child(_kicks)
	return _kicks

## what is heard of the drones (1.100.0): the Snd.HUM loudest where you stand, each on a voice of its own for as long as it is one
## of them (who they are, ten times a second), the ones coming down before the rest
const HUM_R := 34.0   # how far off one is heard
var _hum_of: Array = []; var _hum_d := PackedFloat32Array(); var _hum_c := PackedFloat32Array(); var _hum_t := 0.0   # (which drone each voice is, how far off it was last, how clear the way to it)
static func hum_level(d: float) -> float:   # how loud one is, d metres from your ears
	return 0.0 if d >= HUM_R else (1.0 - (d / HUM_R) * (d / HUM_R)) / sqrt(1.0 + d * d / 36.0)
static func hum_clear(e: Enemies.Foe) -> float: return 1.0 if e.los or e.art.how != "" else 0.4   # (less through a wall or a door)
func _hum(dt: float) -> void:
	_hum_t -= dt
	if _hum_t <= 0.0:
		_hum_t = 0.1; var l := []
		for e: Enemies.Foe in en.list + en.dying:
			if (e.art is DroneArt.Rig or e.art is QueenArt.Rig) and not e.art.voice().is_empty(): l.push_back([hum_level(e.art.where().distance_to(Snd.listener)) * hum_clear(e) * (1.25 if _hum_of.has(e) else 1.0) + (1.0 if e.art.how != "" else 0.0), e])
		if l.is_empty() and _hum_of.is_empty(): _hum_t = 0.5; return
		l.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0]); var loud := l.slice(0, Snd.HUM).filter(func(q: Array) -> bool: return q[0] > 0.01).map(func(q: Array): return q[1])
		_hum_of.resize(Snd.HUM); _hum_d.resize(Snd.HUM); _hum_c.resize(Snd.HUM)
		for i in Snd.HUM:
			if _hum_of[i] != null and not loud.has(_hum_of[i]): _hum_of[i] = null
		for e in loud:
			if not _hum_of.has(e): var i := _hum_of.find(null); _hum_of[i] = e; _hum_d[i] = e.art.where().distance_to(Snd.listener); _hum_c[i] = hum_clear(e)
	for i in _hum_of.size():
		var e: Enemies.Foe = _hum_of[i]; var v: Array = e.art.voice() if e != null else []
		if v.is_empty(): _hum_of[i] = null; continue   # (it has burst: its voice is gone in a moment, under the bang)
		var at: Vector3 = e.art.where(); var d := at.distance_to(Snd.listener); var by := clampf((d - _hum_d[i]) / maxf(dt, 0.001), -14.0, 14.0); _hum_d[i] = d; _hum_c[i] = lerpf(_hum_c[i], hum_clear(e), 1.0 - exp(-dt * 7.0))
		Snd.hum(i, v[0], 0.62 * float(v[1]) * hum_level(d) * _hum_c[i], at, float(v[2]) * (1.0 - by * 0.0045))   # (higher as it comes at you, lower as it goes)

func clear() -> void:
	if _boom != null and is_instance_valid(_boom): _boom.clear()
	if _kicks != null and is_instance_valid(_kicks): _kicks.clear()
	_hum_of.clear(); leap_wait = 0.0
	rockets.clear(); blasts.clear()
	if bees != null: bees.clear()
	if mite != null: mite.clear()
	if rocket_mm != null and is_instance_valid(rocket_mm): rocket_mm.multimesh = null
	_rockets_drawn = 0

func _mat(key: String, color: Color, glow := false) -> StandardMaterial3D:
	if not _mats.has(key): _mats[key] = Gfx.unlit(color, false) if glow else Gfx.std(color, 0.42, 0.55)
	return _mats[key]

func _node(parent: Node3D, at: Vector3, parts: Array, key: String) -> Node3D:
	var n := Node3D.new(); n.position = at; parent.add_child(n)
	if not parts.is_empty(): var mi := MeshInstance3D.new(); mi.mesh = en._box_mesh(key, parts); mi.material_override = en._mat; n.add_child(mi)
	return n

func _part(o: Vector3, r: float, weak := false) -> Dictionary: return {"o": o, "r": r, "mult": 1.0, "weak": weak, "bomb": false}

# ---- the browser game's buildShipBot: the same parts, colours and materials ----
func _kit() -> StandardMaterial3D:   # the plating: vertex colours on a semi-metal (three.js roughness 0.42, metalness 0.55)
	if not _mats.has("kit"): var m := StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true; m.vertex_color_is_srgb = true; m.roughness = 0.42; m.metallic = 0.55; _mats.kit = m
	return _mats.kit
func _kit_up() -> StandardMaterial3D:   # the same plating two and a half times as light: a spider mine that is up and after you ((다음 버전): in the hall it was as dark as the floor it ran over; asleep in the floor it is as it was)
	if not _mats.has("kit_up"): var m := _kit().duplicate() as StandardMaterial3D; m.albedo_color = Color(1.5, 1.5, 1.5); _mats.kit_up = m
	return _mats.kit_up
func _basic(hex: String) -> StandardMaterial3D:   # a MeshBasicMaterial: lit by nothing, tone mapped
	if not _mats.has("b" + hex): _mats["b" + hex] = Gfx.unlit(World.lin(hex))
	return _mats["b" + hex]
func _kmesh(parent: Node3D, key: String, parts: Array, at := Vector3.ZERO) -> MeshInstance3D:   # merged plating parts; the hit flash shows on them
	if not en._meshes.has(key): en._meshes[key] = Gfx.kit_mesh(parts)
	var mi := MeshInstance3D.new(); mi.mesh = en._meshes[key]; mi.material_override = _kit(); mi.position = at; mi.set_meta("body", true); parent.add_child(mi); return mi
func _add(parent: Node3D, mesh: Mesh, mat: Material, at: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); mi.mesh = mesh; mi.material_override = mat; mi.position = at; parent.add_child(mi); return mi
func _grp(parent: Node3D, at := Vector3.ZERO) -> Node3D: var n := Node3D.new(); n.position = at; parent.add_child(n); return n
func _bx(sx: float, sy: float, sz: float) -> BoxMesh: var b := BoxMesh.new(); b.size = Vector3(sx, sy, sz); return b
func _see(hex: String, alpha: float, add := false, two_sided := false) -> Material:   # a see-through MeshBasicMaterial (no depth written)
	var m := Gfx.unlit(World.lin(hex)); m.albedo_color.a = alpha; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	if add: m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	if two_sided: m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return Gfx.see_through(m)
func _shine(key: String, hex: String, rough: float, metal: float, env_k: float, map: Texture2D = null, emis := Color(0, 0, 0), two_sided := false) -> ShaderMaterial:
	if not _mats.has(key): _mats[key] = BotLook.shine(hex, rough, metal, env_k, map, emis, two_sided)
	return _mats[key]
func build(e: Enemies.Foe, type: String) -> void:
	e.robot = true; e.g = Node3D.new(); e.g.rotation_order = EULER_ORDER_YXZ; en.add_child(e.g)
	e.k = {"spin": 0.0, "seed": randf() * 10.0}
	match type:
		"cctv":   # a white camera on a short arm from the ceiling, a red eye in the lens and a small gun under it; it turns to follow you
			_kmesh(e.g, "s_cctv_arm", [[0.26, 0.04, 0.26, 0, 0.44, 0, "2a2f3a"], [0.06, 0.36, 0.06, 0, 0.26, 0, "3a4150"]])
			e.head = _grp(e.g)
			_kmesh(e.head, "s_cctv_cam", [[0.2, 0.16, 0.34, 0, 0, 0.02, "d5d9e0"], [0.25, 0.03, 0.42, 0, 0.095, 0.05, "bfc4cc"], [0.13, 0.13, 0.04, 0, 0, 0.2, "1c2028"], [0.045, 0.045, 0.24, 0, -0.105, 0.17, "1c2028"]])
			_add(e.head, _bx(0.06, 0.06, 0.02), _basic("ff2a2a"), Vector3(0, 0, 0.225))
			e.muzzle = Vector3(0, -0.105, 0.3); e.eye_h = 0.0; e.fly = true; e.bar_y = -0.45
			e.parts = [_part(Vector3(0, 0, 0.04), 0.21), _part(Vector3(0, 0, 0.21), 0.075, true)]
		"patrol":   # a robot built like a man that boxes and kicks (1.107.0, the owner's pictures and film): its body, how it stands, strikes and falls are PatrolArt's
			e.eye_h = 1.82; e.no_far = true; e.parts = PatrolArt.parts(); e.k.merge({"mode": "", "t": 0.0, "n": 0, "rest": 0.0, "fly": 0.0, "v": 0.0, "look_t": 0.0, "went": Vector3.ZERO}); e.art = PatrolArt.make(e, e.g, self); e.art.phone = en.phone
		"droneA":   # a quadcopter with two propellers on each arm (1.100.0, the owner's pictures and film): its body, how it leans, its blades and how it
			# comes down are DroneArt's; the four pivots the old propellers hung on are kept, empty, and turned as ever
			e.k.rotors = []
			for q in DroneArt.HUB: e.k.rotors.push_back(_grp(e.g, q))
			e.muzzle = Vector3(0, -0.16, 0.28); e.eye_h = 0.0; e.fly = true; e.bar_y = 0.5; e.no_far = true   # (its bolts leave from the camera under its nose, as they always did; its own four meshes by distance)
			e.parts = DroneArt.parts(); e.art = DroneArt.make(e, e.g, self); e.art.phone = en.phone
		"mine":   # a squat dark disc with six folded legs and a dim red eye; it lies buried flush with the floor until something comes close
			e.body = _grp(e.g)
			_kmesh(e.body, "s_mine", [[0.56, 0.14, 0.56, 0, 0.1, 0, "24282f", null, false, true], [0.4, 0.08, 0.4, 0, 0.19, 0, "30353e", null, false, true], [0.62, 0.03, 0.62, 0, 0.06, 0, "1a1d22"]])
			var lm := Gfx.unlit(World.lin("401010")); _add(e.body, _bx(0.07, 0.03, 0.07), lm, Vector3(0, 0.235, 0.06)); e.k.light = lm
			e.k.cl = []
			for i in 6:
				var a := (i / 6.0) * TAU + 0.5; var lp := _grp(e.g, Vector3(cos(a) * 0.24, 0.1, sin(a) * 0.24)); lp.rotation_order = EULER_ORDER_YXZ; lp.rotation.y = -a
				_kmesh(lp, "s_mine_leg", [[0.3, 0.04, 0.05, 0.15, 0, 0, "3a4150"], [0.04, 0.22, 0.04, 0.3, -0.1, 0, "2a2f3a"]]); e.k.cl.push_back(lp)
			e.parts = [_part(Vector3(0, 0.12, 0), 0.3)]; e.eye_h = 0.3; e.bar_y = 0.7
		"gdrone": _bees().build_queen(e)   # the queen bee drone: crown, spear, hive (QueenArt's model, Bees' ways)
		"mbee": _bees().build_drone(e)   # her drone bees: helmeted archers
		"mite": _mite().build(e)   # 응애's giant robot (MiteArt's model, Mite's ways)
		"babymite": _mite().build_baby(e)
	en.add_bar(e, Color("8ec8ff"))   # (a machine's bar pale blue, as there)

# ---------------- shared ----------------
func _turn(e: Enemies.Foe, yaw: float, rate: float, dt: float) -> void: en._turn_toward(e, yaw, rate, dt)

func call_near(e: Enemies.Foe, r: float) -> void:
	for o in en.list:
		if o.robot and not o.alert and o != e and Vector2(o.pos.x - e.pos.x, o.pos.z - e.pos.z).length() < r: en.alarm(o)

## the way towards you on foot: straight when it sees you, along the walking grid when it does not
func _dir(e: Enemies.Foe, dist: float, to: Vector2, near: float) -> Vector2:
	if dist < near and e.los: return to / dist
	var fd := Phys.flow_dir(e.pos.x, e.pos.z)
	return fd if fd != Vector2.ZERO else to / dist

## bolts in bursts at you
func fire(e: Enemies.Foe, dt: float, dist: float) -> bool:
	var S: Array = e.T.shot; e.fire_t -= dt
	if e.burst > 0:
		e.burst_t -= dt
		if e.burst_t <= 0.0:
			e.burst -= 1; e.burst_t = S[2]; var mz := en.muzzle_of(e)
			var aim := Vector3(player.pos.x + player.vel.x * dist / 110.0, player.pos.y + 1.25, player.pos.z + player.vel.z * dist / 110.0)
			if e.at_pal and en.pal != null and en.pal.up: aim = en.pal.pos   # (at 응애 by you, this burst: MitePal.lure, 1.77.0)
			proj.bullet(mz, aim, 62.0, S[3] * e.dmg_mul, 0.3 + dist * 0.024 + player.speed_xz * 0.07 - (0.12 if e.boss else 0.0)); Snd.play("zap", 1.0, mz)
			if e.art != null: e.art.fired()   # (1.100.0: a drone rocks back, its lens blinks)
		return true
	if e.fire_t <= 0.0: e.burst = randi_range(S[0], S[1]); e.burst_t = 0.0; e.fire_t = rnd(S[4], S[5]); e.at_pal = en.pal != null and en.pal.lure(e)
	return false

func update(e: Enemies.Foe, dt: float, dist: float, to: Vector2, face_yaw: float) -> void:
	e.k.spin += dt
	match e.type:
		"cctv": _cctv(e, dt, dist, face_yaw)
		"patrol": _patrol(e, dt, dist, to, face_yaw)
		"droneA": _drone(e, dt, dist, to, face_yaw)
		"mine": _mine(e, dt, dist, to)
		"gdrone": _bees().queen(e, dt, dist, to, face_yaw)
		"mbee": _bees().drone(e, dt, dist, to, face_yaw)
		"mite": _mite().update(e, dt, dist, to, face_yaw)
		"babymite": _mite().baby(e, dt, dist, to)

# ---------------- CCTV: watches and sweeps; once it has you it follows you and shoots weak single bolts ----------------
func _cctv(e: Enemies.Foe, dt: float, dist: float, face_yaw: float) -> void:
	var seen: bool = e.los and dist < e.T.sight
	if not e.alert and seen: en.alarm(e); call_near(e, 22.0)
	if e.alert and seen:
		_turn(e, face_yaw, 3.0, dt)
		var dy := player.pos.y + 1.3 - e.pos.y; e.head.rotation.x = lerpf(e.head.rotation.x, clampf(-atan2(dy, dist), -0.3, 1.3), 1.0 - exp(-dt * 6.0))
		e.react -= dt
		if e.react <= 0.0: fire(e, dt, dist)
	else:
		e.yaw += sin(e.k.spin * 0.5 + e.k.seed) * dt * 0.6; e.head.rotation.x = lerpf(e.head.rotation.x, 0.45, 1.0 - exp(-dt))
		if e.alert: e.react = maxf(e.react, 0.4)

# ---------------- 격투 순찰 로봇: walks its beat; seen, it runs you down and fights ----------------
## (1.107.0, the owner's: "영상 마지막의 날라차기는 이 로봇이 주인공과 멀리 떨어져있으면 달려와서 하는 공격이고 다른 동작은 복싱의
## 원투원 에다가 앞차기 옆차기인데 이게 하나의 연계기이다. 가까이 있으면 쓰는 스킬로 … 데미지는 약하지만 발차기의 데미지는 세고
## 옆차기가 가장 데미지가 세다. 날라차기는 주인공이 약간 뒤로 밀려나지만 데미지는 중간수준이다.") Far from you: a run-up and a flying
## kick, which throws you back a little. Near you: one string of blows, one-two-one, a front kick, a side kick. Its poses in time
## are PatrolArt's COMBO and FLYING; here is where it goes meanwhile and whom it strikes when.
## the string's blows: when each lands (s), how near you have to be then (m), how far to a side of where it faces (radians), which of its T's damages
const BLOWS := [[0.17, 1.70, 0.65, "punch"], [0.48, 1.75, 0.65, "punch"], [0.84, 1.75, 0.65, "punch"], [1.60, 1.95, 0.55, "front"], [3.20, 2.05, 0.50, "side"]]
## how near you it wants to be from each moment of it on, how fast it goes to be there, and how fast it turns to you
const REACH := [[0.0, 1.20, 3.6, 6.0], [0.95, 1.38, 4.4, 5.0], [1.42, 1.38, 1.2, 3.0], [1.58, 1.38, 0.0, 0.6], [1.95, 1.5, 1.4, 3.0], [2.35, 1.45, 4.6, 6.0], [3.0, 1.45, 1.6, 3.0], [3.18, 1.45, 0.0, 0.5], [3.72, 1.7, 1.4, 4.0]]
const LINKS := [1.0, 2.45]     # where it breaks the string off if you are further off than LINK_R by then
const LINK_R := 3.4
const COMBO_T := 4.3
## what is heard of either, and when (tools/make_patrol_sounds.py, after the owner's film: a punch's own crack is 0.06 s into its sound)
const HEARD := {"combo": [[0.11, "patrol_jab"], [0.42, "patrol_jab"], [0.78, "patrol_jab"], [1.26, "patrol_wind"], [1.60, "patrol_kick"], [2.25, "patrol_stomp"], [2.77, "patrol_turn"], [3.20, "patrol_side"], [4.02, "patrol_stomp"]], "leap": [[0.0, "patrol_leap"], [0.72, "patrol_land"]]}
## the flying kick: from how far off, how fast it runs up, from how near it leaps, when in the leap it strikes, lands and is on its feet again
const FLY := {"from": 5.2, "to": 15.0, "run": 7.4, "leap": 3.9, "a": 0.24, "b": 0.46, "down": 0.72, "end": 1.9, "reach": 1.55, "push": 12.0, "air": 0.30}   # (air: when its foot cracks the air if it has not met you by then)
var leap_wait := 0.0   # (they do not all come flying at once: how long till the next one may)

func _patrol(e: Enemies.Foe, dt: float, dist: float, to: Vector2, face_yaw: float) -> void:
	var T := e.T; var k := e.k; e.flinch = maxf(0.0, e.flinch - dt * 5.0)
	if not e.alert and e.los and dist < T.sight:
		var a := face_yaw - e.yaw; a = atan2(sin(a), cos(a))
		if absf(a) < 1.3 or dist < 6.0: en.alarm(e); call_near(e, 16.0); Snd.play("patrol_ready", 1.0, e.pos + Vector3(0, 1.6, 0), true)
	if not e.alert:
		if k.has("wp"):
			var w: Vector2 = k.wp[k.wi]; var dx := w.x - e.pos.x; var dz := w.y - e.pos.z; var l := sqrt(dx * dx + dz * dz)
			if k.waitT > 0.0: k.waitT -= dt; _turn(e, e.yaw + sin(k.waitT * 2.2) * 0.6, 1.4, dt)
			elif l < 0.6: k.wi = 1 - int(k.wi); k.waitT = rnd(1.2, 2.4)
			else: _turn(e, atan2(dx, dz), 3.0, dt); en._ground_move(e, dx / l * T.speed, dz / l * T.speed, dt)
		return
	k.rest = maxf(0.0, float(k.rest) - dt); k.fly = maxf(0.0, float(k.fly) - dt); e.swing_t = 0.0 if k.mode == "" else 1.0   # (swing_t: it is at something: who goes for your turret instead is thought over only between, HeroTower.busy)
	match k.mode:
		"combo": _string(e, dt, dist, to, face_yaw)
		"dash": _run_up(e, dt, dist, to, face_yaw)
		"leap": _leap(e, dt, dist, to)
		_: _close_in(e, dt, dist, to, face_yaw)

## between its blows: after you, and round you with its fists up once it is near
func _close_in(e: Enemies.Foe, dt: float, dist: float, to: Vector2, face_yaw: float) -> void:
	var k := e.k; var level := absf(player.pos.y - e.pos.y) < 1.4
	if dist < 1.75 and level and e.los and float(k.rest) <= 0.0: _begin(e, "combo"); _string(e, dt, dist, to, face_yaw); return
	k.look_t = float(k.look_t) - dt
	if float(k.fly) <= 0.0 and leap_wait <= 0.0 and float(k.look_t) <= 0.0 and dist > FLY.from and dist < FLY.to and level and e.los:
		k.look_t = 0.2
		if _open_way(e, to, dist): _begin(e, "dash"); k.v = maxf(float(k.v), 3.0); leap_wait = 1.1; _run_up(e, dt, dist, to, face_yaw); return
	var d := _dir(e, dist, to, 22.0); var near_by := dist < 3.2 and level and e.los; var want := 1.9 if float(k.rest) > 0.0 else 1.2; var v := 5.8
	if near_by: v = clampf((dist - want) * 5.0, -1.6, 5.8)
	k.v = move_toward(float(k.v), v, 22.0 * dt); var go := d * float(k.v)
	if near_by:   # round you, one way a while and then the other
		e.strafe_t -= dt
		if e.strafe_t <= 0.0: e.strafe *= -1.0; e.strafe_t = rnd(1.1, 2.4)
		go += Vector2(-to.y, to.x) / dist * e.strafe * 0.75
	_turn(e, face_yaw if near_by or (dist < 10.0 and e.los) else atan2(d.x, d.y), 7.0, dt); _go(e, go, dt)

func _begin(e: Enemies.Foe, what: String) -> void: e.k.mode = what; e.k.t = 0.0; e.k.n = 0; e.swing_t = 1.0
## it leaves off what it is at (thrown back by a coin's burst: Enemies.coin_push)
func leave_off(e: Enemies.Foe) -> void: e.k.mode = ""; e.k.rest = 0.4; e.k.v = 0.0; e.swing_t = 0.0
func _go(e: Enemies.Foe, v: Vector2, dt: float) -> bool: e.vel *= exp(-dt * 6.0); return en._ground_move(e, v.x + e.vel.x, v.y + e.vel.z, dt)
## whether nothing it would run into, or down, is between it and you
func _open_way(e: Enemies.Foe, to: Vector2, dist: float) -> bool:
	var u := to / dist; var side := Vector2(-u.y, u.x) * 0.38
	for s: float in [-1.0, 0.0, 1.0]:
		var o := e.pos + Vector3(side.x * s, 0.5, side.y * s)
		if Phys.raycast_static(o, Vector3(u.x, 0.0, u.y), dist - 0.6): return false
	for i in int(dist):
		if absf(Phys.ground_at(e.pos.x + u.x * i, e.pos.y + 0.5, e.pos.z + u.y * i, 0.2) - e.pos.y) > 0.5: return false
	return true
## it strikes: true if it struck you
func _blow(e: Enemies.Foe, dist: float, to: Vector2, reach: float, wide: float, dmg: float) -> bool:
	if dist > reach or not e.los or absf(player.pos.y - e.pos.y) > 1.8 or absf(angle_difference(e.yaw, atan2(to.x, to.y))) > wide or player.slip(e.pos): return false
	player.hurt(dmg * e.dmg_mul, e.pos, "body", true); return true

## what is heard between was and t of what it is at
func _heard(e: Enemies.Foe, was: float, t: float) -> void:
	for q: Array in HEARD.get(e.k.mode, []): if (was < q[0] or (was == 0.0 and q[0] == 0.0)) and t >= q[0]: Snd.play(q[1], 1.0, e.pos + Vector3(0, 1.0, 0), true)

## one string of blows, near you: one, two, one, the front kick, the side kick. It keeps after you through it, but not as fast as you
## run, and its feet are on the floor while its leg is out
func _string(e: Enemies.Foe, dt: float, dist: float, to: Vector2, face_yaw: float) -> void:
	var k := e.k; var was: float = k.t; k.t = was + dt; var t: float = k.t; var q: Array = REACH[0]
	for r: Array in REACH:
		if t >= r[0]: q = r
	_heard(e, was, t)
	k.v = move_toward(float(k.v), clampf((dist - float(q[1])) * 7.0, -1.5, float(q[2])) if float(q[2]) > 0.0 else 0.0, 26.0 * dt); _turn(e, face_yaw, q[3], dt); _go(e, to / dist * float(k.v), dt)
	while int(k.n) < BLOWS.size() and t >= float(BLOWS[int(k.n)][0]):
		var b: Array = BLOWS[int(k.n)]; k.n = int(k.n) + 1
		if _blow(e, dist, to, b[1], b[2], e.T[b[3]]): Snd.play("bat_hit", 0.4 if b[3] == "punch" else 0.45, player.pos, true); e.art.struck(b[3])
	for l: float in LINKS:
		if was < l and t >= l and (dist > LINK_R or not e.los) and not led(e): k.mode = ""; k.rest = 0.3; return
	if t >= COMBO_T: k.mode = ""; k.rest = rnd(0.7, 1.2)

## the run-up to its flying kick, and the leap
func _run_up(e: Enemies.Foe, dt: float, dist: float, to: Vector2, face_yaw: float) -> void:
	var k := e.k; k.t = float(k.t) + dt; k.v = move_toward(float(k.v), FLY.run, 13.0 * dt); _turn(e, face_yaw, 7.0, dt); var u := to / dist; var stuck := _go(e, u * float(k.v), dt)
	if float(k.t) > 2.8 or dist > float(FLY.to) + 2.5 or not e.los or (stuck and float(k.t) > 0.3) or absf(player.pos.y - e.pos.y) > 1.6: k.mode = ""; k.fly = 1.5; return
	var away := player.vel.x * u.x + player.vel.z * u.y; var meet := dist + away * 0.30
	if meet > float(FLY.leap): return
	var at := Vector2(to.x + player.vel.x * 0.15, to.y + player.vel.z * 0.15); var v := clampf((meet - 1.25) / 0.30, 4.0, 9.5); at = at.normalized() * v
	_begin(e, "leap"); k.went = Vector3(at.x, 0.0, at.y); e.yaw = atan2(at.x, at.y)
func _leap(e: Enemies.Foe, dt: float, dist: float, to: Vector2) -> void:
	var k := e.k; var was: float = k.t; k.t = was + dt; var t: float = k.t; var v: Vector3 = k.went
	if t > FLY.b: v *= exp(-dt * 7.0); k.went = v
	_go(e, Vector2(v.x, v.z), dt)
	if int(k.n) == 0 and en.crew != null and en.crew.runs_into(e): to = Vector2(player.pos.x - e.pos.x, player.pos.z - e.pos.z); dist = maxf(to.length(), 0.001)   # (협동: you in its way to a friend: you it strikes)
	if int(k.n) == 0 and t >= FLY.a and t <= FLY.b and _blow(e, dist, to, FLY.reach, 0.9, e.T.fly):
		k.n = 1; e.art.struck("fly"); Snd.play("bat_hit", 0.4, player.pos, true); Snd.play("patrol_fly" if was < FLY.air else "patrol_kick", 1.0, e.pos + Vector3(0, 1.0, 0), true)
		k.went = v * 0.2; var l := maxf(dist, 0.001); player.vel.x += to.x / l * float(FLY.push); player.vel.z += to.y / l * float(FLY.push)
	if int(k.n) == 0 and was < FLY.air and t >= FLY.air: Snd.play("patrol_fly", 0.75, e.pos + Vector3(0, 1.0, 0), true)
	_heard(e, was, t)
	if t >= FLY.end: k.mode = ""; k.v = 0.0; k.rest = rnd(0.15, 0.4); k.fly = rnd(6.0, 9.0)

# ---------------- drone A: drifts about; once it has seen you it hangs over you, slides about and shoots small bolts ----------------
func _drone(e: Enemies.Foe, dt: float, dist: float, to: Vector2, face_yaw: float) -> void:
	var T := e.T; var k := e.k; var ceil := Ship.ceil_at(e.pos.x, e.pos.z) - 0.9
	for ro: Node3D in k.get("rotors", []): ro.rotation.y += dt * 42.0
	if e.sealed:   # (4-2's escort, shut in with its queen: holding its place round her, bobbing)
		if not k.has("baseY"): k.baseY = e.pos.y
		e.pos.y = float(k.baseY) + sin(k.spin * 1.7 + k.seed) * 0.12; e.g.rotation.x = 0.04; return
	if k.has("swarm") and game != null and game.mid != null and game.mid.alive:   # (4-2's escort: about its queen, whatever it knows of you)
		if not e.alert and ((e.los and dist < T.sight) or dist < 8.0): en.alarm(e)
		_swarm(e, dt, dist, face_yaw, 2.4 if Phys.PIT == null else Phys.ground_at(e.pos.x, e.pos.y + 0.3, e.pos.z, e.R) + 1.8, ceil); return
	if not e.alert:
		if (e.los and dist < T.sight) or dist < 8.0: en.alarm(e); call_near(e, 18.0)
		else:
			k.goalT = float(k.get("goalT", 0.0)) - dt
			if not k.has("goal") or k.goalT <= 0.0 or Vector2(k.goal.x - e.pos.x, k.goal.z - e.pos.z).length() < 1.5:
				var Rm := Ship.room_at(e.pos.x, e.pos.z)
				if Rm.is_empty(): Rm = Ship.home_room()
				k.goalT = rnd(3, 7); k.goal = Vector3(rnd(Rm[0] + 3, Rm[2] - 3), rnd(3.5, minf(10.0, Rm[4] - 1.5)), rnd(Rm[1] + 3, Rm[3] - 3))
			var dx: float = k.goal.x - e.pos.x; var dz: float = k.goal.z - e.pos.z; var l := maxf(sqrt(dx * dx + dz * dz), 0.001)
			var was := e.pos; var res := Phys.move_xz(was, dx / l * 2.2 * dt, dz / l * 2.2 * dt, e.R, e.H, 0.8); e.pos = LivingFoes.held(was, res[0], dx / l * 2.2 * dt, dz / l * 2.2 * dt, e.R, e.H)
			if res[1]: k.goalT = 0.0
			e.pos.y += (minf(k.goal.y, ceil) - e.pos.y) * (1.0 - exp(-dt)); _turn(e, atan2(dx, dz), 2.0, dt); e.g.rotation.x = 0.08
			return
	# no lower than 1.8 m over the floor under it (down in the hall's pit too), no higher than 22 m
	var lo := 2.4 if Phys.PIT == null else Phys.ground_at(e.pos.x, e.pos.y + 0.3, e.pos.z, e.R) + 1.8
	var ty := minf(clampf(player.pos.y + 4.0 + sin(k.spin * 1.3 + k.seed) * 1.2, lo, 22.0), ceil)
	e.pos.y += (ty - e.pos.y) * (1.0 - exp(-dt * 1.4))
	e.strafe_t -= dt
	if e.strafe_t <= 0.0: e.strafe *= -1.0; e.strafe_t = rnd(1.4, 3)
	var f := to / dist; var fd := Phys.flow_dir(e.pos.x, e.pos.z)
	if not e.los and fd != Vector2.ZERO: f = fd
	var fwd := 1.0 if (not e.los or dist > 15.0) else (-0.7 if dist < 8.0 else 0.0); var side := 0.8 if e.los else 0.0
	var mvx: float = (f.x * fwd - f.y * e.strafe * side) * T.speed; var mvz: float = (f.y * fwd + f.x * e.strafe * side) * T.speed
	e.vel *= exp(-dt * 3.0)
	# (held: one that has risen into the beam over a doorway, or been pushed into a wall, comes out of it the nearest way; it was put at
	# that wall's far end, sixty metres off: 1.113.0)
	var from := e.pos; var res2 := Phys.move_xz(from, (mvx + e.vel.x) * dt, (mvz + e.vel.z) * dt, e.R, e.H, 0.0 if Phys.PIT == null else 0.8); e.pos = LivingFoes.held(from, res2[0], (mvx + e.vel.x) * dt, (mvz + e.vel.z) * dt, e.R, e.H)
	if res2[1]: e.strafe *= -1.0
	_turn(e, face_yaw, 4.0, dt); e.g.rotation.x = clampf(fwd * 0.18, -0.2, 0.2); e.react -= dt
	if e.los and dist < T.range and e.react <= 0.0: fire(e, dt, dist)

## 4-2's escort (the owner's, 1.31.0): ten drones in a swarm about their queen, guarding her, never coming after you. Each keeps a
## place of its own in a shell round her (SWARM.r), going round her at its own pace and height, some one way and some the other;
## once they know of you the whole swarm leans to your side of her, between you and her. They keep clear of one another, never
## stray more than SWARM.far from her (racing after her when she charges), and shoot at you from beside her while you are within
## SWARM.reach of her, as often as a drone of their own (1.37.0, the owner's: until then their bursts came less than half as often)
const SWARM := {"r": [2.8, 4.4], "lean": 1.6, "bias": 0.7, "far": 7.0, "gap": 1.5, "speed": 8.0, "rush": 18.0, "reach": 30.0}
func _swarm(e: Enemies.Foe, dt: float, dist: float, face_yaw: float, lo: float, ceil: float) -> void:
	var k := e.k; var q: Enemies.Foe = game.mid; var S: Dictionary = k.swarm
	S.a = float(S.a) + float(S.w) * dt
	var to_you := Vector3(player.pos.x - q.pos.x, 0.0, player.pos.z - q.pos.z); var you_far := to_you.length()
	to_you = to_you / you_far if you_far > 0.01 else Vector3.ZERO
	var b: float = float(S.b) + sin(float(k.spin) * 0.7 + float(k.seed)) * 0.22
	var d := Vector3(cos(float(S.a)) * cos(b), sin(b), sin(float(S.a)) * cos(b))
	if e.alert: d = (d + to_you * float(SWARM.bias)).normalized()   # (knowing of you: to your side of her)
	var want: Vector3 = q.pos + (to_you * float(SWARM.lean) if e.alert else Vector3.ZERO) + d * float(S.r)
	for o in en.list:   # (clear of the others of the swarm)
		if o == e or not o.alive or not o.k.has("swarm"): continue
		var off: Vector3 = e.pos - o.pos; var ol := off.length()
		if ol < float(SWARM.gap) and ol > 0.001: want += off / ol * (float(SWARM.gap) - ol) * 1.5
	want.y = clampf(want.y, lo, ceil)
	var top: float = float(SWARM.rush) if Vector2(e.pos.x - q.pos.x, e.pos.z - q.pos.z).length() > float(SWARM.far) else float(SWARM.speed)
	var dv := want - e.pos; var dl := Vector2(dv.x, dv.z).length(); var sp := minf(top, dl * 3.0)
	if dl > 0.02: e.pos = LivingFoes.held(e.pos, Phys.move_xz(e.pos, dv.x / dl * sp * dt, dv.z / dl * sp * dt, e.R, e.H, 0.0)[0], dv.x / dl * sp * dt, dv.z / dl * sp * dt, e.R, e.H)
	e.pos.y += dv.y * (1.0 - exp(-dt * 3.0))
	_turn(e, face_yaw if e.alert else q.yaw, 4.0, dt); e.g.rotation.x = 0.1; e.react -= dt
	if e.alert and e.los and dist < e.T.range and you_far < float(SWARM.reach) and e.react <= 0.0: fire(e, dt, dist)

# ---------------- spider mine: buried in the floor; you come within reach and it springs up, scuttles at you and goes off (100).
# one bullet sets it off too ----------------
func _light(e: Enemies.Foe, hex: String) -> void: (e.k.light as StandardMaterial3D).albedo_color = World.lin(hex)   # (a MeshBasicMaterial's colour)
## its legs: folded flat while it lies buried, scuttling when it is up; the body bobs as it runs
func _mine_legs(e: Enemies.Foe, dt: float, sp: float) -> void:
	e.walk += dt * (4.0 + sp * 3.0); var up := not (e.bs == "hidden" or e.bs == "arm" or e.bs == "fall")
	var cl: Array = e.k.get("cl", [])
	for i in cl.size(): (cl[i] as Node3D).rotation.z = -0.15 + sin(e.walk + i * 1.7) * 0.35 * minf(1.0, sp / 4.0) if up else -0.75
	if e.body: e.body.position.y = absf(sin(e.walk * 2.0)) * 0.03 if up else 0.0
	if up != bool(e.k.get("up", false)):
		e.k.up = up
		for n: Node in [e.body] + cl:
			for c: Node in n.get_children(): if c.has_meta("body"): (c as MeshInstance3D).material_override = _kit_up() if up else _kit()

func _mine(e: Enemies.Foe, dt: float, dist: float, to: Vector2) -> void:
	var T := e.T; var k := e.k
	match e.bs:
		"fall":   # thrown out by the boss: arcing down to the floor (or dropping when the hall's floor goes)
			var F = k.get("fly")
			if F != null:   # a set arc from its belly to the free spot picked for it: nothing knocks it off that, so it never lands past a step's edge, inside the step
				F.t = float(F.t) + dt; var tt: float = F.t; var f := minf(1.0, tt / float(F.T)); var a: Vector3 = F.from; var b: Vector3 = F.to
				e.pos = Vector3(lerpf(a.x, b.x, f), (a.y + (float(F.vy) - 9.0 * tt) * tt) if f < 1.0 else b.y, lerpf(a.z, b.z, f)); e.vy = float(F.vy) - 18.0 * tt
				if f >= 1.0: k.erase("fly"); e.vel = Vector3.ZERO   # (there: if the floor it was aimed at has gone meanwhile, it drops on from here)
			else: e.vy -= 18.0 * dt; e.pos += Vector3(e.vel.x, e.vy, e.vel.z) * dt
			var gy := Phys.ground_at(e.pos.x, e.pos.y + 0.3, e.pos.z, 0.2)
			if e.pos.y <= gy and e.vy < 0.0: e.pos.y = gy; k.baseY = gy; k.erase("fly"); e.bs = "arm"; e.bt = 1.0; e.vel = Vector3.ZERO; Snd.play("metal", 1.0, e.pos); _puff(e.pos, 2, 0.3, 0.3)
			_mine_legs(e, dt, 0.0)
		"arm":   # landed: blinking while it arms itself
			e.bt -= dt; _light(e, "ff3020" if sin(e.bt * 30.0) > 0.0 else "401010")
			if e.bt <= 0.0:
				if dist < 9.0: e.bs = "wake"; e.bt = 0.3; Snd.play("chirp", 1.0, e.pos)
				else: e.bs = "hidden"; _light(e, "401010")
			_mine_legs(e, dt, 0.0)
		"hidden":
			e.pos.y = float(k.baseY) - 0.16
			if dist < T.sight and (e.los or dist < 3.5) and absf(player.pos.y - float(k.baseY)) < 2.5: e.bs = "wake"; e.bt = 0.3; Snd.play("chirp", 1.0, e.pos)
			_mine_legs(e, dt, 0.0)
		"wake":
			e.bt -= dt; e.pos.y = float(k.baseY) - 0.16 * maxf(0.0, e.bt / 0.3); _light(e, "ff2a1a")
			if e.bt <= 0.0: e.bs = "run"; e.bt = 7.0; e.alert = true
			_turn(e, atan2(to.x, to.y), 10.0, dt); _mine_legs(e, dt, 2.0)
		_:   # running at you
			e.bt -= dt; var d := _dir(e, dist, to, 12.0)
			en._ground_move(e, d.x * T.speed, d.y * T.speed, dt); _turn(e, atan2(d.x, d.y), 12.0, dt); _light(e, "ff2a1a" if fmod(e.bt * 8.0, 1.0) < 0.5 else "601010"); _mine_legs(e, dt, T.speed)
			if (dist < 1.25 and absf(player.pos.y - e.pos.y) < 1.6) or e.bt <= 0.0: en.detonate(e)

## a mine goes off: 100 to anyone close, crates break, other mines go with it
func mine_blast(at: Vector3, delay: float) -> void: blasts.push_back({"at": Vector3(at.x, at.y + 0.25, at.z), "t": delay})

func _blast(c: Vector3) -> void:
	if fx: fx.explode(c, false)
	Snd.play("boom_small", 1.0, c); en.noise(c, 30.0)
	var d := Vector3(c.x - player.pos.x, c.y - (player.pos.y + 0.9), c.z - player.pos.z).length()
	player.shake = maxf(player.shake, clampf(0.6 - d * 0.05, 0.0, 0.6))
	if d < 3.5 and Phys.line_of_sight(c, Vector3(player.pos.x, player.pos.y + 1.0, player.pos.z)): player.hurt(100.0 if d < 2.0 else roundf(100.0 * (1.0 - (d - 2.0) / 1.5)), c, "body")
	if en.pal != null: en.pal.blast(c, 3.5, 100.0, 2.0)   # (응애 by you as well, 1.77.0)
	if en.tower != null: en.tower.blast(c, 3.5, 100.0, 2.0)   # (and your giant turret, 1.102.0)
	for cr in world.crates.duplicate():
		if not cr.dead and Vector3(cr.x - c.x, cr.y + 0.6 - c.y, cr.z - c.z).length() < 2.6: world.damage_crate(cr, 100.0, Vector3(cr.x, cr.y + 0.6, cr.z))
	var was := en.fate; en.fate = true; en.splash(c, 3.0, 100.0); en.fate = was   # other mines go off in a chain

# ---------------- 응애 (Mite) ----------------
## closest distance between segment a-b and segment c-d
static func seg_dist(a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> float:
	var u := b - a; var v := d - c; var w := a - c; var A := u.dot(u); var B := u.dot(v); var C := v.dot(v); var D := u.dot(w); var E := v.dot(w)
	var den := A * C - B * B; var s := clampf((B * E - C * D) / den, 0.0, 1.0) if den > 1e-9 else 0.0; var t := (B * s + E) / C if C > 1e-9 else 0.0
	if t < 0.0: t = 0.0; s = clampf(-D / A, 0.0, 1.0) if A > 1e-9 else 0.0
	elif t > 1.0: t = 1.0; s = clampf((B - D) / A, 0.0, 1.0) if A > 1e-9 else 0.0
	return (w + u * s - v * t).length()

## what gets through to the boss (Enemies.damage): 응애's own rules (Mite.guard)
func guard(e: Enemies.Foe, dmg: float) -> float:
	if e.type == "mite": return _mite().guard(e, dmg)
	return dmg

# ---------------- homing rockets: each one turns towards you a little at a time while it can see you (behind a wall it loses you and
# flies straight on into the wall) and bursts on a wall, the floor, or you ----------------
func rocket(from: Vector3, dir: Vector3, dmg: float, speed: float) -> void:
	if rockets.size() >= MAX_ROCKETS: return
	rockets.push_back({"p": from, "v": dir.normalized() * speed, "dmg": dmg, "life": 8.0, "see_t": randf() * 0.15, "sees": true})

func _rocket_blast(c: Vector3, dmg: float, loud: bool) -> void:
	if fx: fx.explode(c, false)
	if loud: Snd.play("boom_small", 1.0, c)
	var d := Vector3(c.x - player.pos.x, c.y - (player.pos.y + 0.9), c.z - player.pos.z).length()
	player.shake = maxf(player.shake, clampf(0.4 - d * 0.03, 0.0, 0.4))
	if d < 3.0 and Phys.line_of_sight(c, Vector3(player.pos.x, player.pos.y + 1.2, player.pos.z)): player.hurt(dmg if d < 1.2 else dmg * (1.0 - (d - 1.2) / 1.8 * 0.7), c, "body")
	if en.pal != null: en.pal.blast(c, 3.0, dmg, 1.2, 0.3)   # (응애 by you as well, 1.77.0)
	if en.tower != null: en.tower.blast(c, 3.0, dmg, 1.2, 0.3)

func tick(dt: float) -> void:
	leap_wait = maxf(0.0, leap_wait - dt)
	if bees != null: bees.tick(dt)
	if mite != null: mite.tick(dt)
	if _boom != null and is_instance_valid(_boom): _boom.step(dt)
	if _kicks != null and is_instance_valid(_kicks): _kicks.level(en.gfx, en.phone); _kicks.step(dt)
	_hum(dt)
	near = tan(deg_to_rad(en.cam.fov) * 0.5) / tan(deg_to_rad(74.0) * 0.5) if en.cam != null else 1.0   # (74: the view from the hip, main.gd BASE_FOV)
	for i in range(blasts.size() - 1, -1, -1):
		var b: Dictionary = blasts[i]; b.t -= dt
		if b.t <= 0.0: blasts.remove_at(i); _blast(b.at)
	if rockets.is_empty() and _rockets_drawn == 0: return
	var target := Vector3(player.pos.x, player.pos.y + 1.0, player.pos.z); var loud := 0
	for i in range(rockets.size() - 1, -1, -1):
		var Rk: Dictionary = rockets[i]; Rk.life -= dt
		var p: Vector3 = Rk.p; var d := target - p; var dl := maxf(d.length(), 0.001); d /= dl
		Rk.see_t -= dt
		if Rk.see_t <= 0.0: Rk.see_t = 0.15; Rk.sees = not en.unseen() and Phys.line_of_sight(p, target)   # (바람걸음: nothing to follow, it flies straight on)
		var v: Vector3 = Rk.v; var sp := v.length(); var vn := v / sp
		if Rk.sees: vn = vn.lerp(d, minf(1.0, 1.5 * dt)).normalized()
		Rk.v = vn * sp; var step := sp * dt; var hit := Phys.raycast_static(p, vn, step); var go := Phys.rh_t if hit else step
		var tt := en.tower.ray(p, vn, go) if en.tower != null else -1.0
		if tt >= 0.0: hit = true; go = tt   # (your giant turret's pillar in its way, 1.102.0)
		p += vn * go; Rk.p = p
		if hit or dl < 1.0 or Rk.life <= 0.0 or p.y < Phys.floor_y(p.x, p.z) + 0.05: _rocket_blast(p, Rk.dmg, loud < 4); loud += 1; rockets.remove_at(i); continue
		Rk.trail = Rk.get("trail", 0.0) - dt
		if Rk.trail <= 0.0:
			Rk.trail = 0.1 if rockets.size() > 40 else 0.04
			if fx: fx.glow(p, Vector3.ZERO, 0.35, 0.28, 0.06, Color(1, 0.55, 0.25, 0.8))
	if rocket_mm == null or not is_instance_valid(rocket_mm):
		_rocket_mesh = CylinderMesh.new(); _rocket_mesh.top_radius = 0.07; _rocket_mesh.bottom_radius = 0.1; _rocket_mesh.height = 0.6
		rocket_mm = MultiMeshInstance3D.new(); rocket_mm.material_override = _rocket_mat(); MoonShadow.no_receive(rocket_mm); rocket_mm.custom_aabb = AABB(Vector3(-200, -20, -200), Vector3(400, 60, 400)); en.add_child(rocket_mm)
	# a new MultiMesh every frame: one changed in place does not always reach the screen on the web renderer
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = _rocket_mesh; mm.instance_count = rockets.size()
	for i in rockets.size():
		var Rk: Dictionary = rockets[i]; var dirv: Vector3 = (Rk.v as Vector3).normalized(); var up := Vector3.UP if absf(dirv.y) < 0.99 else Vector3.RIGHT
		mm.set_instance_transform(i, Transform3D(Basis.looking_at(dirv, up, true) * Basis(Vector3.RIGHT, PI / 2), Rk.p))   # (the thin end first, as three.js's lookAt turns it)
	rocket_mm.multimesh = mm; _rockets_drawn = rockets.size()

func _puff(p: Vector3, n: int, shade: float, size: float) -> void:
	if fx: fx.puff(p, n, shade, size)
