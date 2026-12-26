class_name Hero
extends Node3D
## The hero's body, moved (1.95.0, the owner's: "3인칭으로도 바꿀수있게"): HeroArt's man or woman where the player stands,
## walking, aiming, falling. All by sums, no recorded animation: the feet are put down on the ground and stay where they
## are put while the body goes over them, the legs and arms are worked out from where the feet and the hands have to be,
## and the hands go wherever the weapon's own hands are (the first person's, which play every reload), so each gun's
## loading, pumping and swinging is seen here too without anything made twice.
## Only for the eye: nothing in the fight asks it anything. View3 drives it in a fight, Ui's 주인공 screen shows it standing.

# ---- what its driver says each frame, before step() ----
var at := Vector3.ZERO         # where it stands (the player's feet), in the world
var yaw := 0.0                 # the way the weapon points, and how far up
var pitch := 0.0
var vel := Vector3.ZERO
var ground := true
var how := "feet"              # feet; ride: on an animal; float: no weight, or the jetpack; chute; held: in the big hand; down: fallen
var sprint := 0.0
var ads := 0.0
var blade := 0.0               # how far the chest is turned to the right of the weapon's way (a stock at the right shoulder)
var cheek := 0.0               # the head down on the stock (0..1)
var dip := 0.0                 # a landing's give (metres)
var stun := 0.0
var jolt := Vector3.ZERO       # a blow's push on the chest: nod (x), lean (z)
var guard := 1.0               # an arm with nothing to hold: 1 held ready before the chest, 0 hanging
var grips: Array = [null, null]   # left, right: [the palm's place, the way the knuckles point, the way the palm faces], in the world, what it is that is held (a word: from one to another the hand goes over in a moment), and where the elbow goes if not down (the body's space); null: nothing to hold
var saddle := Vector3.ZERO     # riding: where the hips are, how wide the animal is there, and which way it goes (yaw)
var saddle_w := 0.35
var saddle_yaw := 0.0
var _seat := Vector3.ZERO; var _seat_t := -1.0   # where the saddle was a frame ago, and when that was
var irons: Array[Vector3] = []  # ...and its stirrups, where it has them (left, right: under the ball of each foot; the zebra's, 1.99.0)
var floor_at := Callable()     # (x, y, z) -> how high the ground is there
var nap_at := Callable()       # (x, z) -> how high a rug's pile is drawn over that (its feet sink into it; what lies under them does not)
var on_land := Callable()      # a running foot comes down: (0 left / 1 right, where, its yaw)
var size := 1.0                # how big it is (작아지는 약: Potion, (다음 버전))
var stoop := 0.0               # bent forward at the hips, to put something on the ground (radians)
var chin := 0.0                # the head back (up: +), drinking (radians)

var kind := ""
var L: Dictionary = {}
var R: Array = []              # where each bone is at rest
var mi: MeshInstance3D; var stand: MeshInstance3D   # (stand: what casts its shadow, a plain body: ZombieArt)
var under: MultiMeshInstance3D # the dark where it stands: under each foot and under the body between them (else it floats wherever neither the moon nor the sun reaches)
var under_k := 1.0             # how dark
var mat: ShaderMaterial; var cast: ShaderMaterial
var P := PackedVector3Array()  # where each bone is now, in the body's own space (its feet at 0, the weapon's way -z)
var G: Array[Basis] = []       # and how it is turned from rest
var rows := PackedVector4Array()

class Foot:
	var sx := 1.0
	var on := true             # on the ground, held where it is
	var p := Vector3.ZERO      # where its sole is under the ankle, in the world
	var y := 0.0               # the way it points (the world's yaw)
	var tilt := 0.0            # its heel up (radians; below 0 the toes)
	var u := 1.0               # how far through a step of its own it is (standing: turning, settling); 1: none
	var t := 0.2; var lift := 0.06
	var a := Vector3.ZERO; var ay := 0.0; var at_ := 0.0   # where the step or the swing began
	func _init(s: float) -> void: sx = s

var ft: Array[Foot] = [Foot.new(-1.0), Foot.new(1.0)]
var clock := 0.0
var phase := 0.0               # the stride: the left foot comes down at 0, the right at 0.5
var moving := false; var back := false
var run_k := 0.0               # how much of the run's bend and swing is in the body (0 standing .. 1)
var hip_y := 0.0               # the hips' turn from the weapon's way
var stood := 0.0               # the way it stood last (the world's yaw)
var base_y := 0.0; var low := 0.0; var air_t := 0.0
var lean := Vector2.ZERO       # (x right, y ahead), radians
var _v0 := Vector3.ZERO; var _new := true
var _off := [Vector3.ZERO, Vector3.ZERO]; var _had := [false, false]; var _pt := [Vector3.ZERO, Vector3.ZERO]; var _hq := [Quaternion.IDENTITY, Quaternion.IDENTITY]
var _blink_t := 2.0; var _blink := 0.0
var _q := [Vector3.ZERO, Vector3.ZERO]; var _qv := [Vector3.ZERO, Vector3.ZERO]   # the ponytail's middle and tip, in the world
var fall := 0.0                # fallen: 0 on its feet .. 1 on the ground
var prone := 0.0               # (2-N, 1.107.0) lying behind a gun: 0 on its feet .. 1 flat on its front, up on its elbows
var bed := 0.0                 # ...and how high what its elbows are on is over the ground
var braced := 0.0              # standing at a gun on its post: squared up to it, a foot back, the knees given (0 to 1)
var squat := 0.0               # ...and how much lower than it stands, under one that points up (m)
var fade := 1.0
var _axes: Array = []          # each hand's own axes at rest (its knuckles' way, its palm's, its thumb's)
var _fr := {}                  # each limb bone's frame at rest

const NB := HeroArt.NB
const HIPS := HeroArt.HIPS; const SPINE := HeroArt.SPINE; const CHEST := HeroArt.CHEST; const NECK := HeroArt.NECK; const HEAD := HeroArt.HEAD
const TAIL1 := HeroArt.TAIL1; const TAIL2 := HeroArt.TAIL2

func _init(kind_ := "man") -> void:
	name = "Hero"; rows.resize(NB * 3); P.resize(NB); G.resize(NB)
	mi = MeshInstance3D.new(); mi.name = "HeroBody"; add_child(mi)
	stand = MeshInstance3D.new(); stand.name = "HeroShade"; add_child(stand)
	mi.custom_aabb = AABB(Vector3(-1.6, -1.2, -1.6), Vector3(3.2, 3.8, 3.2)); stand.custom_aabb = mi.custom_aabb
	under = MultiMeshInstance3D.new(); under.name = "HeroUnder"; under.top_level = true; under.multimesh = MultiMesh.new(); under.multimesh.transform_format = MultiMesh.TRANSFORM_3D; under.multimesh.use_colors = true
	var pm := PlaneMesh.new(); pm.size = Vector2.ONE; under.multimesh.mesh = pm; under.multimesh.instance_count = 3; under.material_override = _under_mat(); under.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	under.custom_aabb = AABB(Vector3(-2, -4, -2), Vector3(4, 6, 4)); add_child(under)
	set_kind(kind_)

## the man or the woman
func set_kind(k: String) -> void:
	if not HeroArt.LOOKS.has(k): k = "man"
	if k == kind: return
	kind = k; L = HeroArt.LOOKS[k]; R = HeroArt.rest(k); fade = 1.0; _room = false; _blink = 0.0
	mat = HeroArt.material(k); cast = HeroArt.material(k); mi.visible = true
	mi.mesh = HeroArt.mesh(k); mi.material_override = cloak if cloak != null else mat; stand.mesh = HeroArt.mesh(k, true); stand.material_override = cast
	_axes = []
	for sx: float in [-1.0, 1.0]:
		var ha := HeroArt.HA_L if sx < 0.0 else HeroArt.HA_R; var D := ((R[ha] as Vector3) - (R[ha - 1] as Vector3)).normalized()
		var Pn := Vector3(-sx, 0, 0); Pn = (Pn - D * Pn.dot(D)).normalized(); _axes.push_back(Basis(D, Pn, D.cross(Pn)))
	for b: int in [HeroArt.UA_L, HeroArt.FA_L, HeroArt.UA_R, HeroArt.FA_R]: _fr[b] = _frame((R[b + 1] as Vector3) - (R[b] as Vector3), Vector3(0, 0, 1)).transposed()
	for b: int in [HeroArt.TH_L, HeroArt.SH_L, HeroArt.TH_R, HeroArt.SH_R]: _fr[b] = _frame((R[b + 1] as Vector3) - (R[b] as Vector3), Vector3(0, 0, -1)).transposed()
	_new = true
	for b in NB: P[b] = R[b]; G[b] = Basis.IDENTITY

# ---- small ((다음 버전), Potion) ----
## All its sums go on at its full size, in a space of its own (at: where it stands there) through which its legs carry it: so
## many times as far as you go as you are smaller, but no faster than PACE, or its steps would be a blur. What it asks the
## world and what it tells it goes through _out; what it holds comes in through _in. At its full size that space is the world
const PACE := 13.0
var _feet := Vector3.ZERO      # where it stands in the world
var _own := Vector3.ZERO       # ...and in its own space
var _apart := false            # the two are not one
func _out(p: Vector3) -> Vector3: return p if size == 1.0 else _feet + (p - at) * size
func _in(p: Vector3) -> Vector3: return p if size == 1.0 else at + (p - _feet) / size

## a step's beginning: from where you are in the world to where that is in its own space
func _into(dt: float) -> void:
	var w := at; var was := _apart; _apart = size != 1.0
	if not was and not _apart: _feet = w; _own = w; return
	if _new: _feet = w; _own = w
	var go := Vector3(vel.x, 0.0, vel.z); go = (go / size).limit_length(maxf(PACE, go.length()))
	if not _new:
		var dy := w.y - _feet.y; _own += Vector3(go.x * dt, clampf(dy / size, -0.5, 0.5) if ground and how == "feet" else dy, go.z * dt)
	vel = Vector3(go.x, vel.y, go.z); _feet = w
	if not _apart:   # its full size again: what it keeps of where its feet and its hair are, out into the world
		var o := w - _own; _own = w; base_y += o.y
		for f in ft:
			f.p += o
			if f.u < 1.0: f.a += o
		for i in 2: _q[i] = (_q[i] as Vector3) + o
	at = _own
	if _apart:
		for i in 2:
			if grips[i] != null: var g: Array = (grips[i] as Array).duplicate(); g[0] = _in(g[0]); grips[i] = g

## how high the ground is there (nap: with a rug's pile over it)
func _ground(x: float, y: float, z: float, nap := false) -> float:
	var w := _out(Vector3(x, y, z)); var g: float = floor_at.call(w.x, w.y, w.z)
	if nap and nap_at.is_valid() and g < 0.05: g += nap_at.call(w.x, w.z) as float
	return g if size == 1.0 else at.y + (g - _feet.y) / size

## stood afresh (a stage begun, moved somewhere else at once): nothing of the way it was before is left in it
func reset() -> void: _new = true; fall = 0.0; prone = 0.0; braced = 0.0; squat = 0.0; low = 0.0; lean = Vector2.ZERO; run_k = 0.0; moving = false; air_t = 0.0; open = 1.0 if how == "chute" else 0.0

## how the body is drawn and what casts its shadow. room: stage 5, whose sun casts everything's own shadow (the body itself
## then); else the moon's, cast by the plain body alone: on its own layers, as the zombies' (ZombieArt)
func shadow(on: bool, room: bool) -> void:
	if room != _room: _room = room; mat.set_shader_parameter("lift", 1.0 if room else 0.0)
	if mi.get_layer_mask_value(MoonShadow.CASTER): mi.set_layer_mask_value(MoonShadow.CASTER, false)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stand.visible = on
	if room: stand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY; stand.layers = 1; return
	stand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if Gfx.fplus else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stand.layers = 1 << ((MoonShadow.CASTER if Gfx.fplus else Gfx.STAND_IN) - 1)

var _room := false

## the parachute it comes down into stage 5's rooms under: the toy figures' own (FigureArt), in the armband's orange; out of
## the pack in half a second, and gone down behind it once it stands
const CHUTE_TINT := "64654c_ee9432"
var canopy: MeshInstance3D = null
func make_canopy() -> void:
	if canopy != null: return
	canopy = MeshInstance3D.new(); canopy.name = "HeroChute"; canopy.mesh = FigureArt.part("chute", 0, CHUTE_TINT); canopy.material_override = ToyBot.mat(); canopy.visible = false; add_child(canopy)

## 악마의 날개 on its back (1.107.0, Wings, WingArt), or none: how far they are spread, how many beats they have made, how still they
## are held, and how far round the crosshair is to be kept clear of them (WingArt.look), as its driver says each frame
var wings: WingArt = null
var wing_open := 0.0; var wing_beat := 0.0; var wing_calm := 0.0; var wing_hole := 0.0
func wear_wings(on_: bool) -> void:
	if on_ and wings == null: wings = WingArt.new(); add_child(wings)
	elif not on_ and wings != null: wings.queue_free(); wings = null
func _wing(dt: float) -> void:
	if wings == null: return
	wings.visible = fade > 0.02; wings.look(fade, wing_hole, _room)
	wings.pose(Transform3D(G[CHEST], P[CHEST]), wing_open, wing_beat, clampf(vel.y / 5.0, -1.0, 2.0), Vector2(vel.x, vel.z).length(), dt, wing_calm)

## a speck before the eye with every part of it drawn: the first frame it is seen in finds its shaders ready (View3.pick)
func speck(eye: Transform3D) -> void:
	visible = true; fade = 1.0; mat.set_shader_parameter("fade", 1.0); mi.visible = true; global_transform = Transform3D(Basis.from_scale(Vector3.ONE * 0.001), eye * Vector3(0, 0, -0.6))
	under.visible = true; under.global_transform = global_transform
	for i in 3: under.multimesh.set_instance_transform(i, Transform3D.IDENTITY); under.multimesh.set_instance_color(i, Color(0, 0, 0, 0.02))
	if canopy != null: canopy.visible = true; canopy.transform = Transform3D.IDENTITY
	if wings != null: wings.visible = true; wings.look(1.0, 0.0, _room)

var open := 0.0; var _sway := 0.0
func _glide(dt: float) -> void:
	var want := 1.0 if how == "chute" else 0.0
	if want <= 0.0 and open <= 0.0:
		if canopy != null and canopy.visible: canopy.visible = false
		return
	open = move_toward(open, want, dt / (0.45 if want > open else 0.55)); _sway += dt
	make_canopy()
	canopy.visible = open > 0.02 and fade > 0.5
	var o := smoothstep(0.0, 1.0, open); var w := (0.12 + 0.88 * o * (1.0 + 0.12 * sin(o * PI))) * 1.55; var sw := sin(_sway * 1.9) * 0.05 * o; var B := Basis(Vector3.UP, yaw).transposed(); var lv := B * vel
	var up := Basis.from_euler(Vector3(sw * 0.5 - clampf(lv.z * 0.03, -0.2, 0.2) + (1.0 - o) * 1.1 * (1.0 - want), 0.0, sw - clampf(lv.x * 0.03, -0.2, 0.2)))   # (it leans the way it goes; folding, it falls back behind)
	canopy.transform = Transform3D(up * Basis.from_scale(Vector3(w, (0.2 + 0.8 * o) * 1.75, w)), P[CHEST] + G[CHEST] * Vector3(0, 0.17, 0.12))

## the dark under it: a soft round, over what it stands on
static var _um: Material = null
static func _under_mat() -> Material:
	if _um == null:
		var im := Image.create(64, 64, false, Image.FORMAT_RGBA8)
		for y in 64:
			for x in 64:
				var d := Vector2(x - 31.5, y - 31.5).length() / 31.5; var a := clampf(1.0 - d, 0.0, 1.0); im.set_pixel(x, y, Color(1, 1, 1, a * a * (3.0 - 2.0 * a)))
		var m := Gfx.unlit(Color(0, 0, 0, 1), false); m.albedo_texture = ImageTexture.create_from_image(im); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.vertex_color_use_as_albedo = true
		m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED; m.render_priority = Gfx.PRIO_PRINTS; _um = Gfx.see_through(m)
	return _um

## each round where its foot (or the hips) is over the ground: fainter and wider the higher that is
func _shade_under() -> void:
	under.visible = under_k > 0.0 and fade > 0.4 and how != "ride" and how != "chute"
	if not under.visible: return
	under.global_transform = Transform3D(Basis.IDENTITY, at) if size == 1.0 else Transform3D(Basis.from_scale(Vector3.ONE * size), _feet); var mm := under.multimesh; var hp := at + Basis(Vector3.UP, yaw) * P[HIPS]; var lie := smoothstep(0.4, 1.0, maxf(fall, prone))
	for i in 3:
		var p := hp if i == 2 else ft[i].p; var g := _ground_under(p); var h := clampf(p.y - g - (float((R[HIPS] as Vector3).y) if i == 2 and lie <= 0.0 else 0.0), 0.0, 3.0)
		var y := yaw + hip_y if i == 2 else ft[i].y; var sz := Vector3(0.24, 1.0, 0.42) if i < 2 else Vector3(0.95, 1.0, 0.8).lerp(Vector3(1.0, 1.0, 1.9), lie); var a := (0.62 if i < 2 else 0.4) * exp(-h * (9.0 if i < 2 else 2.2)) * under_k * fade
		var o := Basis(Vector3.UP, y) * (Vector3(0, 0, -0.05) if i < 2 else Vector3.ZERO)
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, y) * Basis.from_scale(sz * (1.0 + h * 0.8)), Vector3(p.x, g + 0.014 + 0.004 * i, p.z) - at + o)); mm.set_instance_color(i, Color(0, 0, 0, a))

func _ground_under(p: Vector3) -> float:
	return _ground(p.x, maxf(p.y, at.y) + 0.12, p.z, true) if floor_at.is_valid() else at.y

func set_fade(f: float) -> void:
	if absf(f - fade) < 0.004 and not (f == 1.0 and fade != 1.0) and not (f == 0.0 and fade != 0.0): return
	fade = f; mat.set_shader_parameter("fade", f); mi.visible = f > 0.0
	if cloak != null: cloak.set_shader_parameter("there", f)

## 바람걸음's glass over it (1.107.0, Cloak), its own look given back with null
var cloak: ShaderMaterial = null
func wrap(m: ShaderMaterial) -> void:
	cloak = m; mi.material_override = m if m != null else mat
	if m != null: m.set_shader_parameter("bones", rows); m.set_shader_parameter("there", fade)

# =====================================================================================================================
# sums
# =====================================================================================================================
static func _frame(d: Vector3, pole: Vector3) -> Basis:
	var x := d.normalized(); var z := pole - x * pole.dot(x)
	if z.length_squared() < 1e-6: z = Vector3.RIGHT - x * x.x
	if z.length_squared() < 1e-6: z = Vector3.BACK - x * x.z
	z = z.normalized(); return Basis(x, z.cross(x), z)

## where a limb of two lengths bends to reach from s to w, the bend toward `pole`: [the joint between, the end (no farther than it reaches)]
static func bend(s: Vector3, w: Vector3, l1: float, l2: float, pole: Vector3) -> Array:
	var to := w - s; var d := clampf(to.length(), absf(l1 - l2) + 0.01, l1 + l2 - 0.0015); var u := to.normalized() if to.length_squared() > 1e-8 else Vector3.DOWN
	var a := (l1 * l1 - l2 * l2 + d * d) / (2.0 * d); var h := sqrt(maxf(0.0, l1 * l1 - a * a))
	var pp := pole - u * pole.dot(u); pp = pp.normalized() if pp.length_squared() > 1e-8 else Vector3.BACK
	return [s + u * a + pp * h, s + u * d]

## the joint between two others (el, from s to w) turned round the line between those as little as brings it `y0` off the
## floor: a knee or an elbow of a body lying down
static func off_floor(s: Vector3, el: Vector3, w: Vector3, y0: float) -> Vector3:
	if el.y >= y0: return el
	var u := (w - s).normalized(); var mid := s + u * (el - s).dot(u); var b := el - mid; var h := b.length(); var U := Vector3.UP - u * u.y; var uy := U.length()
	if h < 0.004 or uy < 0.05: return el
	U /= uy; var pp := b / h; var k := clampf((y0 - mid.y) / (h * uy), -1.0, 1.0); var side := pp - U * pp.dot(U)
	side = side.normalized() if side.length_squared() > 1e-6 else u.cross(U)
	return mid + (U * k + side * sqrt(maxf(0.0, 1.0 - k * k))) * h

## a value through keys at times ts (rising), smoothly
static func keys(ts: Array, vs: Array, u: float) -> float:
	var n := ts.size()
	if u <= float(ts[0]): return vs[0]
	if u >= float(ts[n - 1]): return vs[n - 1]
	var i := 0
	while i < n - 2 and u >= float(ts[i + 1]): i += 1
	var a := maxi(0, i - 1); var b := mini(n - 1, i + 2); var t0: float = ts[i]; var dt_: float = float(ts[i + 1]) - t0
	return cubic_interpolate_in_time(vs[i], vs[i + 1], vs[a], vs[b], (u - t0) / dt_, dt_, (float(ts[a]) - t0) if a != i else -dt_, (float(ts[b]) - t0) if b != i + 1 else dt_ * 2.0)

## the run: how long a stride of two steps is at this speed (each step the game's own 2.1 m walking and 2.6 m sprinting,
## shorter as you go slower), and how much of it each foot is down
static func stride(s: float) -> float: return 2.0 * clampf(0.5 + 0.3 * s, 0.55, 2.6)
static func duty(s: float) -> float: return keys([0.5, 2.0, 3.3, 5.4, 8.2], [0.62, 0.5, 0.37, 0.27, 0.205], s)

# =====================================================================================================================
# a frame
# =====================================================================================================================
func step(dt: float) -> void:
	clock += dt; dt = minf(dt, 0.1)
	_into(dt)
	if _new: _start()
	global_transform = Transform3D(Basis(Vector3.UP, yaw), at) if size == 1.0 else Transform3D(Basis(Vector3.UP, yaw) * Basis.from_scale(Vector3.ONE * size), _feet)
	var B := Basis(Vector3.UP, yaw); var lv := B.transposed() * Vector3(vel.x, 0.0, vel.z); var s := lv.length()
	base_y = lerpf(base_y, at.y, 1.0 - exp(-dt * 16.0)) if ground and how == "feet" else at.y
	base_y = clampf(base_y, at.y - 0.45, at.y + 0.45)
	var acc := B.transposed() * ((vel - _v0) / maxf(dt, 0.001)); _v0 = vel
	var want := Vector2(lv.x, -lv.z) * 0.021 + Vector2(acc.x, -acc.z).limit_length(30.0) * 0.004
	if how != "feet" or not ground: want *= 0.5
	want.y += 0.05 * sprint; lean = lean.lerp(want.limit_length(0.34), 1.0 - exp(-dt * 7.0))
	match how:
		"ride": _ride(dt)
		"float", "chute", "held": _hang(dt)
		"down": _lie(dt)
		"prone": _prone(dt)
		_:
			if fall > 0.0: fall = maxf(0.0, fall - dt / 0.45)
			if prone > 0.0: prone = maxf(0.0, prone - dt / 0.5)
			if ground: _walk(dt, s, lv)
			else: _air(dt)
			_hips(dt, s)
			if fall > 0.0: var u := smoothstep(0.0, 1.0, fall); var l := _lain(); P[HIPS] = P[HIPS].lerp(l.origin, u); G[HIPS] = Basis(G[HIPS].get_rotation_quaternion().slerp(l.basis.get_rotation_quaternion(), u))   # (up off the ground, the way it went down)
			if prone > 0.0: var u := smoothstep(0.0, 1.0, prone); var l := _flat(); P[HIPS] = P[HIPS].lerp(l.origin, u); G[HIPS] = Basis(G[HIPS].get_rotation_quaternion().slerp(l.basis.get_rotation_quaternion(), u))
	_trunk(dt)
	_arms(dt)
	_legs()
	if kind == "woman": _tail(dt)
	_face(dt)
	_skin()
	_shade_under()
	_glide(dt); _wing(dt)

func _start() -> void:
	_new = false; base_y = at.y; stood = yaw; hip_y = 0.0; _v0 = vel; low = 0.0; phase = 0.2; moving = false; _had = [false, false]; _off = [Vector3.ZERO, Vector3.ZERO]
	for f in ft: var T := _stance(f); f.p = T[0]; f.y = T[1]; f.on = true; f.u = 1.0; f.tilt = 0.0
	var B := Basis(Vector3.UP, yaw)
	_q[0] = at + B * (R[TAIL2] as Vector3); _q[1] = _q[0] + Vector3(0, -0.18, 0); _qv = [Vector3.ZERO, Vector3.ZERO]

func _floor(p: Vector3) -> float:
	if not floor_at.is_valid(): return at.y
	var y := _ground(p.x, at.y + 0.4, p.z)
	return y if absf(y - at.y) < 0.5 else at.y

## where a foot stands when the hero does: [its place, its yaw], the left foot ahead and the right one back and turned out
## as far as the chest is turned for the weapon
func _stance(f: Foot) -> Array:
	var bl := maxf(clampf(blade / 0.5, 0.0, 1.0), 0.75 * braced); var w := 0.125 * lerpf(1.0, float(L.k), 0.8) * (1.0 + 0.35 * braced + 0.5 * squat)
	var o := Vector3(-w, 0.0, -0.015 - 0.14 * bl) if f.sx < 0.0 else Vector3(w + 0.015 * bl, 0.0, 0.02 + 0.13 * bl)
	var p := at + Basis(Vector3.UP, stood) * o; p.y = _floor(p)
	return [p, stood + (0.14 - 0.12 * bl if f.sx < 0.0 else -0.16 - 0.42 * bl)]

## a swinging foot's way: [how far ahead of the hips along the way it goes, how high, its heel's tilt] at u (0 left the
## ground .. 1 comes down); c: how far it goes on the ground
static func _swing(u: float, c: float, k: float, bk: bool) -> Vector3:
	if bk: return Vector3(keys([0.0, 0.25, 0.6, 1.0], [-0.5 * c, -0.45 * c - 0.02, 0.28 * c, 0.5 * c], u), keys([0.0, 0.3, 0.65, 1.0], [0.0, 0.15 * k, 0.12 * k, 0.0], u), keys([0.0, 0.4, 0.8, 1.0], [0.15, 0.5, 0.45, 0.3], u))
	return Vector3(keys([0.0, 0.18, 0.5, 0.8, 1.0], [-0.6 * c, -0.6 * c - 0.09 * k, 0.03, 0.4 * c + 0.1 * k, 0.4 * c], u),
		keys([0.0, 0.2, 0.42, 0.72, 1.0], [0.0, 0.2 * k, 0.3 * k, 0.15 * k, 0.0], u), keys([0.0, 0.2, 0.5, 0.82, 1.0], [0.8, 1.2 * lerpf(0.6, 1.0, k), 0.62 * k, -0.2, -0.08], u))

## on the ground: running (each foot down where it lands until the body has gone over it), or standing (the feet stay as
## the weapon turns, and step round one after the other once it has turned too far for them)
func _walk(dt: float, s: float, lv: Vector3) -> void:
	air_t = 0.0
	var was := moving; moving = s > (0.35 if moving else 0.6); var B := Basis(Vector3.UP, yaw)
	run_k = lerpf(run_k, clampf(s / 4.6, 0.0, 1.0) if moving else 0.0, 1.0 - exp(-dt * 9.0))
	if moving:
		var dir := lv / s; var mv := atan2(-dir.x, -dir.z)   # (the way it goes, from the weapon's: + to the left)
		back = absf(mv) > (1.35 if back else 1.95)
		var w := wrapf(mv + PI, -PI, PI) if back else mv
		hip_y = lerpf(hip_y, clampf(w, -1.05, 0.85), 1.0 - exp(-dt * 9.0)); stood = yaw
		var st := stride(s); var du := duty(s); var c := du * st; var wd := B * dir; var hy := yaw + hip_y; var side := Basis(Vector3.UP, hy) * Vector3.RIGHT
		if not was: phase = du + 0.02 if (ft[0].p - ft[1].p).dot(wd) < 0.0 else du + 0.52   # (off with the foot that is behind)
		phase = fposmod(phase + s * dt / st, 1.0)
		var k := clampf((s - 1.2) / 5.0, 0.15, 1.2); var wide := lerpf(0.1, 0.055, clampf(s / 5.4, 0.0, 1.0)) * lerpf(1.0, float(L.k), 0.8)
		var along := clampf(cos(w), 0.0, 1.0); var sh := 0.0 if back else 0.1 * c * (1.0 - along)   # (sideways the heel hardly comes up: the foot no farther behind the hips than ahead of them, or the leg does not reach it)
		for i in 2:
			var f := ft[i]; var q := fposmod(phase + 0.5 * i, 1.0); f.u = 1.0
			if q < du:
				if not f.on:
					f.on = true; f.p = at + wd * ((0.5 if back else 0.4) * c + sh - q * st) + side * (f.sx * wide); f.p.y = _floor(f.p); f.y = hy - f.sx * 0.08
					if on_land.is_valid(): on_land.call(i, _out(f.p), f.y)
				var g := q / du
				f.tilt = lerpf(f.tilt, (maxf(0.0, 0.3 * (1.0 - g / 0.3)) + 0.15 * smoothstep(0.6, 1.0, g) if back else 0.8 * smoothstep(0.42, 1.0, g) * along), 1.0 - exp(-dt * 40.0))
			else:
				var u := (q - du) / (1.0 - du); var n := _swing(u, c, k, back); n.x += sh; var n0 := (-0.5 if back else -0.6) * c + sh
				if f.on: f.on = false; f.a = f.p - (at + wd * n0 + side * (f.sx * wide)); f.at_ = f.tilt; f.ay = f.y
				var e := smoothstep(0.0, 0.7, u); var p := at + wd * n.x + side * (f.sx * wide) + f.a * (1.0 - e)
				var land := at + wd * ((0.5 if back else 0.4) * c + sh + (1.0 - u) * (1.0 - du) * st)
				p.y = lerpf(at.y + f.a.y * (1.0 - e), _floor(land), smoothstep(0.3, 0.9, u)) + n.y
				f.p = p; f.y = lerp_angle(f.ay, hy - f.sx * 0.08, smoothstep(0.0, 0.6, u)); f.tilt = lerpf(f.at_, n.z * lerpf(0.4, 1.0, along), smoothstep(0.0, 0.2, u))
		return
	# standing
	var off := wrapf(yaw - stood, -PI, PI)
	if absf(off) > 0.72: stood = yaw - signf(off) * 0.08
	hip_y = lerpf(hip_y, clampf(wrapf(stood - yaw, -PI, PI), -0.8, 0.8) - blade * 0.62, 1.0 - exp(-dt * 8.0))
	var busy := ft[0].u < 1.0 or ft[1].u < 1.0; var best := -1; var bn := 1.0
	for i in 2:
		var f := ft[i]
		if not f.on and f.u >= 1.0: _own_step(f, 0.18, 0.02)   # (caught in the air as it stopped: down to where it stands)
		elif f.on and not busy:
			var T := _stance(f); var n := Vector2(f.p.x - T[0].x, f.p.z - T[0].z).length() / 0.13 + absf(wrapf(f.y - float(T[1]), -PI, PI)) / 0.7
			if n > bn: bn = n; best = i
	if best >= 0 and ft[0].u >= 1.0 and ft[1].u >= 1.0: _own_step(ft[best], 0.2, 0.055)
	for f in ft:
		if f.u < 1.0:
			var T := _stance(f); f.u = minf(1.0, f.u + dt / f.t); var e := smoothstep(0.0, 1.0, f.u)
			f.p = f.a.lerp(T[0], e) + Vector3(0, sin(PI * f.u) * f.lift, 0); f.y = lerp_angle(f.ay, T[1], e); f.tilt = f.at_ * (1.0 - e) + 0.3 * sin(PI * f.u)
			if f.u >= 1.0: f.on = true; f.tilt = 0.0
		else:
			f.tilt = lerpf(f.tilt, 0.0, 1.0 - exp(-dt * 16.0)); f.p.y = lerpf(f.p.y, _floor(f.p), 1.0 - exp(-dt * 20.0))

func _own_step(f: Foot, t: float, lift: float) -> void: f.u = 0.0; f.t = t; f.lift = lift; f.a = f.p; f.ay = f.y; f.at_ = f.tilt; f.on = false

## off the ground: the legs gathered under it going up, let down to meet the ground coming down
func _air(dt: float) -> void:
	air_t += dt; run_k = lerpf(run_k, 0.55, 1.0 - exp(-dt * 6.0)); moving = false; stood = yaw
	hip_y = lerpf(hip_y, clampf(hip_y, -0.35, 0.35), 1.0 - exp(-dt * 5.0))
	var k := clampf(vel.y / 6.0 * 0.5 + 0.5, 0.0, 1.0); var H := Basis(Vector3.UP, yaw + hip_y)
	_hang_feet(dt, H, Vector3(-0.1, lerpf(0.1, 0.36, k), lerpf(-0.12, -0.2, k)), Vector3(0.11, lerpf(0.05, 0.2, k), lerpf(0.13, 0.24, k)), 0.25, lerpf(0.35, 0.8, k), 13.0)

func _hang_feet(dt: float, H: Basis, l: Vector3, r: Vector3, tl: float, tr: float, rate: float) -> void:
	var e := 1.0 - exp(-dt * rate)
	for i in 2:
		var f := ft[i]; var to := at + H * ((l if i == 0 else r) * Vector3(1.0, float(L.k), 1.0)); f.on = false; f.u = 1.0
		f.p += Vector3(vel.x, vel.y, vel.z) * dt; f.p = f.p.lerp(to, e); f.y = lerp_angle(f.y, yaw + hip_y, e); f.tilt = lerpf(f.tilt, tl if i == 0 else tr, e)

## where the hips are over the feet: lower running than standing, up and down with each step, down as far as a planted leg asks
func _hips(dt: float, s: float) -> void:
	var bl := clampf(blade / 0.5, 0.0, 1.0); var du := duty(maxf(s, 0.5))
	var drop := lerpf(0.035 + 0.03 * bl, 0.07, run_k) + 0.02 * sprint + dip * 1.5 + stun * 0.07 + 0.035 * braced + squat
	var amp := lerpf(-0.014, lerpf(0.026, 0.036, sprint), smoothstep(1.8, 3.6, s)) * (run_k if moving else 0.0)   # (walking, the hips are highest over the foot; running, lowest)
	var bounce := -amp * cos(TAU * 2.0 * (phase - du * 0.5))
	var idle := 0.004 * sin(clock * 1.7) * (1.0 - run_k)
	var mid := Vector3.ZERO
	if not moving and ground:   # (standing: over the middle of the feet)
		var B := Basis(Vector3.UP, yaw).transposed(); mid = (B * (ft[0].p - at) + B * (ft[1].p - at)) * 0.5; mid.y = 0.0; mid = mid.limit_length(0.14)
	_mid = _mid.lerp(mid, 1.0 - exp(-dt * 9.0))
	var sw := cos(TAU * phase) * (run_k if moving else 0.0)
	G[HIPS] = _tilt(0.35) * Basis(Vector3.UP, hip_y - 0.11 * sw) * Basis(Vector3.BACK, 0.03 * sin(TAU * phase) * (run_k if moving else 0.0))
	var p := Vector3(_mid.x, (R[HIPS] as Vector3).y - drop + bounce + idle + (base_y - at.y), _mid.z)
	if stoop != 0.0: G[HIPS] = Basis(Vector3.RIGHT, -0.42 * stoop) * G[HIPS]; p.z += 0.15 * maxf(stoop, 0.0)   # (the hips back over the heels)
	var need := 0.0
	for i in 2:
		var f := ft[i]
		if not f.on: continue
		var th := HeroArt.TH_L if i == 0 else HeroArt.TH_R; var J := p + G[HIPS] * ((R[th] as Vector3) - (R[HIPS] as Vector3)); var an := _ankle(f)
		var ln := (R[th] as Vector3).distance_to(R[th + 1]) + (R[th + 1] as Vector3).distance_to(R[th + 2]) - 0.006
		var h := Vector2(J.x - an.x, J.z - an.z).length(); var vy := J.y - an.y
		if vy > 0.0 and h * h + vy * vy > ln * ln: need = maxf(need, vy - sqrt(maxf(0.0, ln * ln - h * h)))
	need = minf(need, 0.17); low = need if need > low else lerpf(low, need, 1.0 - exp(-dt * 9.0))
	P[HIPS] = p - Vector3(0, low, 0)
var _mid := Vector3.ZERO

## the body's lean the way it goes, a part of it
func _tilt(k: float) -> Basis:
	var a := lean.length()
	return Basis(Vector3.UP.cross(Vector3(lean.x, 0.0, -lean.y) / a), a * k) if a > 0.001 else Basis.IDENTITY

## riding: the hips on the animal's back, turned as far toward the weapon as they go, the legs down its sides
func _ride(dt: float) -> void:
	run_k = lerpf(run_k, 0.0, 1.0 - exp(-dt * 6.0)); moving = false; stood = yaw; low = 0.0
	var e := 1.0 - exp(-dt * 12.0); var to := wrapf(saddle_yaw - yaw, -PI, PI); hip_y = lerpf(hip_y, clampf(to, -1.25, 1.25), 1.0 - exp(-dt * 8.0))
	var B := Basis(Vector3.UP, yaw).transposed(); P[HIPS] = P[HIPS].lerp(B * (saddle - at), 1.0 - exp(-dt * 20.0)); G[HIPS] = Basis(Vector3.UP, hip_y) * Basis(Vector3.RIGHT, 0.12)
	var H := Basis(Vector3.UP, yaw + to); var by := saddle - _seat if clock - _seat_t < 0.2 else Vector3.ZERO; _seat = saddle; _seat_t = clock
	if by.length_squared() > 4.0: by = Vector3.ZERO
	for f in ft:
		f.p += by   # (carried along with the saddle: at a run they trailed a hand's breadth and more behind it, 1.99.0)
		f.on = false; f.u = 1.0; var g := saddle + H * Vector3(f.sx * (saddle_w + 0.12), -0.66 * float(L.k), -0.02 + 0.03 * sin(clock * 3.0 + f.sx)); var out := 0.3
		if not irons.is_empty(): out = 0.16; g = irons[0 if f.sx < 0.0 else 1] + Basis(Vector3.UP, yaw + to - f.sx * out) * Vector3(0, -0.01, 0.12 * float(L.foot))   # (the ball of the foot on it, the heel a little lower)
		f.p = f.p.lerp(g, 1.0 - exp(-dt * (20.0 if irons.is_empty() else 34.0))); f.y = lerp_angle(f.y, yaw + to - f.sx * out, e); f.tilt = lerpf(f.tilt, -0.2, e)

## off its feet for long: floating, under a parachute, in the big hand: the legs hanging loose behind the way it goes
func _hang(dt: float) -> void:
	run_k = lerpf(run_k, 0.3, 1.0 - exp(-dt * 5.0)); moving = false; stood = yaw; low = 0.0; _mid = _mid.lerp(Vector3.ZERO, 1.0 - exp(-dt * 6.0))
	hip_y = lerpf(hip_y, 0.0, 1.0 - exp(-dt * 5.0)); var H := Basis(Vector3.UP, yaw + hip_y); var lv := Basis(Vector3.UP, yaw).transposed() * vel
	var t := clock * 1.3; var d := Vector3(-clampf(lv.x * 0.03, -0.2, 0.2), 0.0, clampf(-lv.z * 0.035, -0.2, 0.25))
	if how == "float": _hang_feet(dt, H, Vector3(-0.12, 0.2 + 0.03 * sin(t), 0.1 + 0.05 * sin(t * 0.8)) + d, Vector3(0.12, 0.1 + 0.03 * sin(t + 1.7), 0.22 + 0.05 * sin(t * 0.9 + 1.0)) + d, 0.6, 0.85, 5.0)
	elif how == "chute": _hang_feet(dt, H, Vector3(-0.08, 0.1 + 0.02 * sin(t * 1.6), -0.1) + d * 0.5, Vector3(0.09, 0.07 + 0.02 * sin(t * 1.6 + 0.8), 0.02) + d * 0.5, 0.5, 0.6, 7.0)
	else: _hang_feet(dt, H, Vector3(-0.09, 0.03 + 0.03 * sin(t * 2.3), 0.05 * sin(t * 2.9)), Vector3(0.09, 0.02 + 0.03 * sin(t * 2.6 + 1.0), 0.06 * sin(t * 3.1 + 2.0)), 0.7, 0.75, 6.0)
	G[HIPS] = _tilt(0.6) * Basis(Vector3.UP, hip_y) * Basis(Vector3.RIGHT, 0.06 * sin(t * 0.7))
	P[HIPS] = P[HIPS].lerp((R[HIPS] as Vector3) + Vector3(0, -0.02 + 0.012 * sin(t), 0), 1.0 - exp(-dt * 9.0))

## fallen (the fight lost, or the ten seconds of a coin): the knees go, then it topples forward onto its side, and lies there
func _lie(dt: float) -> void:
	if prone > 0.0: fall = maxf(fall, 0.75 * prone); prone = maxf(0.0, prone - dt / 0.3)   # (it lay already)
	fall = minf(1.0, fall + dt / 0.85); moving = false; low = 0.0; run_k = lerpf(run_k, 0.0, 1.0 - exp(-dt * 6.0))
	var a := smoothstep(0.0, 0.45, fall); var b := smoothstep(0.3, 0.95, fall); b *= b
	var l := _lain(); P[HIPS] = l.origin; G[HIPS] = l.basis
	var H := Basis(Vector3.UP, yaw)
	for f in ft:   # (the knees down where the feet were, then the legs straight out behind)
		var g := at + H * (Vector3(f.sx * 0.12, 0.0, 0.16 + 0.1 * f.sx) if b <= 0.0 else Vector3(f.sx * 0.12, 0.0, 0.16 + 0.1 * f.sx).lerp(Vector3(f.sx * 0.13 - 0.03, 0.05, 0.56 + 0.1 * f.sx), b)); g.y = _floor(g) + 0.05 * b
		f.on = false; f.u = 1.0; f.p = f.p.lerp(g, 1.0 - exp(-dt * 9.0)); f.y = lerp_angle(f.y, yaw - f.sx * 0.35, 1.0 - exp(-dt * 6.0)); f.tilt = lerpf(f.tilt, 0.5 * a + 0.95 * b, 1.0 - exp(-dt * 9.0))

## where the hips are, fallen as far as `fall`
func _lain() -> Transform3D:
	var a := smoothstep(0.0, 0.45, fall); var b := smoothstep(0.3, 0.95, fall); b *= b; var k: float = L.k
	var y0: float = (R[HIPS] as Vector3).y - 0.05; var y := lerpf(lerpf(y0, 0.47 * k, a), 0.135, b)
	return Transform3D(Basis(Vector3.UP, hip_y * (1.0 - b) + 0.25 * b) * Basis(Vector3.RIGHT, -0.18 * a * (1.0 - b) - 1.36 * b) * Basis(Vector3.UP, 0.55 * b), Vector3(-0.05 * b, y, lerpf(0.04 * a, -0.2, b)))

## down behind a gun that stands on the ground (2-N): onto a knee, then flat on its front, up on its elbows, the legs out behind,
## which come after as it is swung round
var _trail := 0.0
func _prone(dt: float) -> void:
	if fall > 0.0: fall = maxf(0.0, fall - dt / 0.45)
	moving = false; low = 0.0; run_k = lerpf(run_k, 0.0, 1.0 - exp(-dt * 6.0)); stood = yaw; _mid = _mid.lerp(Vector3.ZERO, 1.0 - exp(-dt * 6.0))
	if prone < 0.3: _trail = yaw
	_trail = yaw + clampf(wrapf(lerp_angle(_trail, yaw, 1.0 - exp(-dt * 3.2)) - yaw, -PI, PI), -0.34, 0.34); hip_y = lerpf(hip_y, wrapf(_trail - yaw, -PI, PI), 1.0 - exp(-dt * 10.0))
	var l := _flat(); P[HIPS] = l.origin; G[HIPS] = l.basis; var a := smoothstep(0.0, 0.5, prone); var b := smoothstep(0.35, 1.0, prone); var H := Basis(Vector3.UP, yaw + hip_y); var k: float = L.k
	for f in ft:   # (the left leg straight out behind, the right one a little drawn up beside it)
		var knee := Vector3(f.sx * 0.14, 0.0, 0.12 + 0.16 * f.sx); var out := Vector3(-0.17, 0.0, 1.0 * k) if f.sx < 0.0 else Vector3(0.33, 0.0, 0.90 * k); var g := at + H * knee.lerp(out, b); g.y = _floor(g) + 0.03 * b
		f.on = false; f.u = 1.0; f.p = f.p.lerp(g, 1.0 - exp(-dt * 14.0)) if prone < 1.0 else f.p.lerp(g, 1.0 - exp(-dt * 7.0)); f.y = lerp_angle(f.y, yaw + hip_y - f.sx * 0.42 * b, 1.0 - exp(-dt * 8.0)); f.tilt = lerpf(f.tilt, 0.6 * a + 0.72 * b, 1.0 - exp(-dt * 11.0))

## where the hips are, lying behind a gun as far as `prone`
func _flat() -> Transform3D:
	var a := smoothstep(0.0, 0.5, prone); var b := smoothstep(0.35, 1.0, prone); var k: float = L.k
	return Transform3D(Basis(Vector3.UP, hip_y) * Basis(Vector3.RIGHT, -0.34 * a * (1.0 - b) - 1.44 * b), Vector3(0.0, lerpf(lerpf((R[HIPS] as Vector3).y - 0.05, 0.50 * k, a), 0.148, b), 0.10 * a * (1.0 - b)))

# ---------------- the trunk ----------------
func _trunk(dt: float) -> void:
	var sw := cos(TAU * phase) * (run_k if moving else 0.0); var br := sin(clock * 1.7) * (1.0 - run_k)
	var down := smoothstep(0.0, 1.0, fall) if how == "down" or fall > 0.0 else 0.0
	var left := clampf((hip_y + blade) - 1.0, 0.0, 0.5)   # (the hips turned far left of the chest: the chest gives a little)
	var cy := -blade + left + 0.07 * sw * (1.0 - 0.7 * ads); var cp := clampf(pitch * 0.5, -0.62, 0.42)
	var hp := clampf(pitch * 0.92, -1.05, 0.95); var hr := -0.17 * cheek; var hy := 0.05 * cheek
	if how == "ride": cy = clampf(cy, hip_y - 1.0, hip_y + 1.0)
	if stun > 0.0: cp -= 0.16 * stun; hp -= (0.35 + 0.1 * sin(clock * 3.1)) * stun; hr += 0.22 * sin(clock * 2.3) * stun; cy += 0.12 * sin(clock * 1.7) * stun
	cp *= 1.0 - 0.55 * braced; cp += 0.012 * br - 0.05 * sprint - jolt.x * 3.0 - (0.13 + 0.10 * ads) * braced; var cr := -jolt.z * 4.0
	if stoop != 0.0 or chin != 0.0: cp += 0.22 * chin - stoop; hp += chin - 0.62 * stoop
	var chest := _tilt(1.0) * Basis(Vector3.UP, cy) * Basis(Vector3.RIGHT, cp) * Basis(Vector3.BACK, cr)
	var head := _tilt(0.2) * Basis(Vector3.UP, hy) * Basis(Vector3.RIGHT, hp - 0.07 * cheek + jolt.x * 2.0) * Basis(Vector3.BACK, hr + cr * 0.6)
	if down > 0.0:   # (limp: along with the hips, the head turned to one side)
		chest = Basis(chest.get_rotation_quaternion().slerp((G[HIPS] * Basis(Vector3.RIGHT, -0.28 * (1.0 - down)) * Basis(Vector3.UP, 0.12)).get_rotation_quaternion(), minf(1.0, down * 1.6)))
		head = Basis(head.get_rotation_quaternion().slerp((chest * Basis(Vector3.UP, 0.75) * Basis(Vector3.RIGHT, 0.12)).get_rotation_quaternion(), minf(1.0, down * 1.6)))
	if prone > 0.0:   # (up on its elbows behind the gun, its head up along it)
		var u := smoothstep(0.12, 1.0, prone); var up := Basis(Vector3.UP, hip_y * 0.35) * Basis(Vector3.RIGHT, -0.88 + pitch * 0.45 - jolt.x * 2.0 + 0.008 * br) * Basis(Vector3.BACK, -0.05 * ads); var to := Basis(Vector3.UP, 0.05 * ads) * Basis(Vector3.RIGHT, hp - 0.06 + jolt.x) * Basis(Vector3.BACK, -0.15 * ads)
		chest = Basis(chest.get_rotation_quaternion().slerp(up.get_rotation_quaternion(), u)); head = Basis(head.get_rotation_quaternion().slerp(to.get_rotation_quaternion(), u))
	G[CHEST] = chest; G[HEAD] = head
	G[SPINE] = Basis(G[HIPS].get_rotation_quaternion().slerp(chest.get_rotation_quaternion(), 0.5)); G[NECK] = Basis(chest.get_rotation_quaternion().slerp(head.get_rotation_quaternion(), 0.45))
	for b: int in [SPINE, CHEST, NECK, HEAD]: _on(b)
	G[TAIL1] = head; G[TAIL2] = head; _on(TAIL1); _on(TAIL2)

## a bone where its parent has carried it
func _on(b: int) -> void:
	var pa: int = HeroArt.PARENT[b]; P[b] = P[pa] + G[pa] * ((R[b] as Vector3) - (R[pa] as Vector3))

# ---------------- the arms ----------------
## each arm to what it holds: the palm on it, turned as it is held, the elbow down and out; the collar bone gives a little
## where the arm alone would not reach. From one hold to another it goes over in a moment, not at once
func _arms(dt: float) -> void:
	var B := Basis(Vector3.UP, yaw).transposed(); var hs: float = L.hand; var ch := G[CHEST]
	for i in 2:
		var sx := -1.0 if i == 0 else 1.0; var cl := HeroArt.CL_L if i == 0 else HeroArt.CL_R; var ua := cl + 1; var ax: Basis = _axes[i]
		G[cl] = ch; _on(cl); var s0 := P[cl] + ch * ((R[ua] as Vector3) - (R[cl] as Vector3)); var g = grips[i]; var pt: Vector3; var hb: Basis; var pole: Vector3
		if g != null and how != "down":
			pt = B * ((g[0] as Vector3) - at); var d := (B * (g[1] as Vector3)).normalized(); var pn: Vector3 = B * (g[2] as Vector3)
			pn = (pn - d * pn.dot(d)).normalized(); hb = Basis(d, pn, d.cross(pn)) * ax.transposed()
			pole = g[4] if (g as Array).size() > 4 and (g[4] as Vector3) != Vector3.ZERO else Vector3(0.5 * sx, -1.0, 0.25)
		else:   # nothing to hold: ready before the chest, or hanging, swinging as it runs; fallen: thrown out ahead of it
			var sw := cos(TAU * phase) * run_k * (1.0 if moving else 0.0) * sx * -1.0
			var hang := ch * ((R[ua + 2] as Vector3) - (R[ua] as Vector3)) * 0.985 + ch * Vector3(0.0, 0.05 * absf(sw), -0.03 - 0.26 * sw)
			var ready := ch * Vector3(-0.045 * sx, -0.2 + 0.03 * sw, -0.3 - 0.05 * sw); var k := guard * (1.0 if how == "feet" or how == "ride" else 0.6)
			if how == "held": k = 0.15
			var w := s0 + hang.lerp(ready, k); hb = ch * Basis(Quaternion.IDENTITY.slerp((Basis(Vector3(0.3 * -sx, 0.25, -1.0).normalized(), Vector3(-sx, -0.25, 0.0).normalized(), Vector3.UP).orthonormalized() * ax.transposed()).get_rotation_quaternion(), k * 0.85))
			if how == "down" or fall > 0.0:
				var b := smoothstep(0.25, 0.9, fall); var out := s0 + ch * Vector3(0.24 * sx, 0.28 if i == 0 else 0.12, -0.12); out.y = lerpf(out.y, 0.07 + _floor(at) - at.y, b)
				w = w.lerp(out, b); hb = Basis(hb.get_rotation_quaternion().slerp(Basis(Vector3.UP, -0.3 * sx).get_rotation_quaternion() * Quaternion(Vector3.RIGHT, 1.45), b))
			pt = w + hb * (ax * Vector3(0.068, 0.031, 0.0)) * hs; pole = Vector3(0.35 * sx, -0.7, 0.75)
		# from one hold to the next in a moment: what is left of the way from the last fades out
		var held: bool = g != null and how != "down"
		var what: String = str(g[3]) if held and (g as Array).size() > 3 else ""
		if held != _had[i] or what != _what[i]: _off[i] = _pt[i] - pt; _hq[i] = Quaternion(_hand_now(i)).normalized(); _had[i] = held; _what[i] = what; _swap[i] = 1.0
		_swap[i] = maxf(0.0, float(_swap[i]) - dt / 0.16); var z := smoothstep(0.0, 1.0, float(_swap[i]))
		pt += (_off[i] as Vector3) * z
		if z > 0.0: hb = Basis(hb.get_rotation_quaternion().slerp(_hq[i], z))
		_pt[i] = pt
		var w2 := pt - hb * (ax * Vector3(0.068, 0.031, 0.0)) * hs
		var l1 := (R[ua] as Vector3).distance_to(R[ua + 1]); var l2 := (R[ua + 1] as Vector3).distance_to(R[ua + 2]); var to := w2 - s0; var over := to.length() - (l1 + l2) * 0.955
		if over > 0.0:   # (the shoulder goes with it: up to 6 cm)
			var arm := s0 - P[cl]; var mv := to.normalized() * minf(over, 0.062); mv -= arm.normalized() * mv.dot(arm.normalized())
			G[cl] = Basis(Quaternion(arm.normalized(), (arm + mv).normalized())) * ch; s0 = P[cl] + G[cl] * ((R[ua] as Vector3) - (R[cl] as Vector3))
		var e := bend(s0, w2, l1, l2, pole); var wr: Vector3 = e[1]; var el: Vector3 = e[0] if fall <= 0.0 and prone <= 0.0 else off_floor(s0, e[0], wr, 0.05 + _floor(at) - at.y + bed * smoothstep(0.5, 1.0, prone)); var d1 := (wr - s0).normalized(); var bulge := (el - s0) - d1 * (el - s0).dot(d1)
		if bulge.length_squared() < 1e-6: bulge = pole
		P[ua] = s0; G[ua] = _frame(el - s0, bulge) * (_fr[ua] as Basis); P[ua + 1] = el; var fa := _frame(wr - el, bulge) * (_fr[ua + 1] as Basis)
		# (the forearm rolls half as far as the hand does)
		var dd := (wr - el).normalized(); var th0: Vector3 = fa * ax.z; var th1: Vector3 = hb * ax.z; th0 -= dd * th0.dot(dd); th1 -= dd * th1.dot(dd)
		if th0.length_squared() > 1e-4 and th1.length_squared() > 1e-4: fa = Basis(dd, clampf(th0.signed_angle_to(th1, dd), -2.4, 2.4) * 0.5) * fa
		G[ua + 1] = fa; P[ua + 2] = wr; G[ua + 2] = hb
var _swap := [0.0, 0.0]; var _what := ["", ""]
func _hand_now(i: int) -> Basis: return G[HeroArt.HA_L if i == 0 else HeroArt.HA_R].orthonormalized()

## how much nearer along `back` (a unit vector of the world's) what a hand holds has to come for its arm to reach it, when it
## has come `had` already: 0 within reach (the arm all but straight, its shoulder a little forward with it: _arms)
func short(i: int, g: Array, back: Vector3, had: float) -> float:
	var cl := HeroArt.CL_L if i == 0 else HeroArt.CL_R; var hs: float = L.hand; var d: Vector3 = (g[1] as Vector3).normalized(); var pn: Vector3 = g[2]; pn = (pn - d * pn.dot(d)).normalized()
	var s0 := P[cl] + G[CHEST] * ((R[cl + 1] as Vector3) - (R[cl] as Vector3)); var at_: Vector3 = g[0]   # (where it faces now: what it holds has turned already, and the step that turns the body comes after this. 1.106.0)
	if size == 1.0: s0 = at + Basis(Vector3.UP, yaw) * s0
	else: var T := Transform3D(Basis(Vector3.UP, yaw) * Basis.from_scale(Vector3.ONE * size), at).affine_inverse(); at_ = T * at_; d = (T.basis * d).normalized(); pn = (T.basis * pn).normalized(); back = (T.basis * back).normalized()   # (small: in the body's own space, where its arms are as long as ever)
	var w := at_ - back * had - (d * 0.068 + pn * 0.031) * hs
	var l := ((R[cl + 1] as Vector3).distance_to(R[cl + 2]) + (R[cl + 2] as Vector3).distance_to(R[cl + 3])) * 0.955 + 0.045; var v := w - s0
	if v.length() <= l: return 0.0
	var b := v.dot(back); return maxf(0.0, -b - sqrt(maxf(0.0, b * b - v.length_squared() + l * l)))

## where its lips are (the body's space)
func lips() -> Vector3: return P[HEAD] + G[HEAD] * Vector3(0.0, 0.022 * float(L.k), -0.112)

## how far the chest is from where the man's is as he stands at rest (the body's space): what is held goes with it
func sway() -> Vector3: return P[CHEST] - (HeroArt.rest("man")[CHEST] as Vector3)

## where a palm is and how it is turned, in the world (the fallen hand's gun lies in it)
func palm(i: int) -> Transform3D:
	var ha := HeroArt.HA_L if i == 0 else HeroArt.HA_R; var ax: Basis = _axes[i]
	return global_transform * Transform3D(G[ha] * ax, P[ha] + G[ha] * (ax * Vector3(0.068, 0.031, 0.0)) * float(L.hand))

# ---------------- the legs ----------------
## a foot's ankle in the body's space: the foot turned up about the ball of it
func _ankle(f: Foot) -> Vector3:
	var B := Basis(Vector3.UP, yaw).transposed(); var F := Basis(Vector3.UP, f.y - yaw); var s := B * (f.p - at); var i := HeroArt.FT_L if f.sx < 0.0 else HeroArt.FT_R
	var ha: float = (R[i] as Vector3).y; var fl: float = (R[i] as Vector3).z - (R[i + 1] as Vector3).z
	return s + F * (Vector3(0, 0, -fl) + Basis(Vector3.RIGHT, -f.tilt) * Vector3(0, ha, fl)) if f.tilt > 0.0 else s + Vector3(0, ha, 0)

func _legs() -> void:
	for i in 2:
		var f := ft[i]; var th := HeroArt.TH_L if i == 0 else HeroArt.TH_R; _on(th); var j := P[th]; var an := _ankle(f); var fy := f.y - yaw
		var l1 := (R[th] as Vector3).distance_to(R[th + 1]); var l2 := (R[th + 1] as Vector3).distance_to(R[th + 2])
		var ky := lerp_angle(hip_y, fy, 0.55); var pole := Basis(Vector3.UP, ky) * Vector3(f.sx * (0.12 if how != "ride" else 0.9), 0.0, -1.0)
		if how == "down" or fall > 0.0: pole = pole.lerp(G[HIPS] * Vector3(f.sx * 0.35, 0.0, -1.0), smoothstep(0.3, 0.9, fall))
		if prone > 0.0: pole = pole.lerp(G[HIPS] * Vector3(0.35 * f.sx if f.sx < 0.0 else 1.1, 0.0, -1.0), smoothstep(0.4, 0.95, prone))
		var e := bend(j, an, l1, l2, pole); var ank: Vector3 = e[1]; var kn: Vector3 = e[0] if fall <= 0.0 and prone <= 0.0 else off_floor(j, e[0], ank, 0.075 + _floor(at) - at.y); var d1 := (ank - j).normalized(); var bulge := (kn - j) - d1 * (kn - j).dot(d1)
		if bulge.length_squared() < 1e-6: bulge = pole
		G[th] = _frame(kn - j, bulge) * (_fr[th] as Basis); P[th + 1] = kn; G[th + 1] = _frame(ank - kn, bulge) * (_fr[th + 1] as Basis); P[th + 2] = ank
		var F := Basis(Vector3.UP, fy); G[th + 2] = F * Basis(Vector3.RIGHT, -f.tilt); P[th + 3] = ank + G[th + 2] * ((R[th + 3] as Vector3) - (R[th + 2] as Vector3))
		G[th + 3] = F if f.on and f.tilt > 0.0 else F * Basis(Vector3.RIGHT, -f.tilt * 0.75)

# ---------------- the ponytail, the face ----------------
## two weights on a string: its middle and its tip lag behind the head, hang down, and keep off the back
func _tail(dt: float) -> void:
	var B := Basis(Vector3.UP, yaw); var a := at + B * P[TAIL1]; var H := B * G[HEAD]; var r1: Vector3 = (R[TAIL2] as Vector3) - (R[TAIL1] as Vector3); var r2 := Vector3(0, -0.17 * float(L.k), -0.008)
	var n := maxi(1, ceili(dt / 0.017)); var h := dt / n
	for k in n:
		for i in 2:
			var from: Vector3 = a if i == 0 else _q[0]; var want: Vector3 = from + (H * r1 if i == 0 else (H * r2).lerp(Vector3(0, -r2.length(), 0), 0.6)); var q: Vector3 = _q[i]; var v: Vector3 = _qv[i]; var ln := (r1 if i == 0 else r2).length()
			v += ((want - q) * (150.0 if i == 0 else 90.0) - (v - vel) * (11.0 if i == 0 else 8.0)) * h; q += v * h
			var to := q - from; q = from + (to / maxf(to.length(), 1e-4)) * ln; _qv[i] = v if (q - want).length() < 0.35 else vel; _q[i] = q
	var Bt := B.transposed(); var c := P[CHEST]
	for i in 2:   # (not into the back)
		var l: Vector3 = Bt * ((_q[i] as Vector3) - at); var bz := (G[CHEST].transposed() * (l - c)).z
		if l.y < P[NECK].y + 0.02 and bz < 0.15 and how != "down": _q[i] = at + B * (l + G[CHEST] * Vector3(0, 0, 0.15 - bz))
	var d1: Vector3 = Bt * ((_q[0] as Vector3) - a); var d2: Vector3 = Bt * ((_q[1] as Vector3) - (_q[0] as Vector3)); var Hb := G[HEAD]
	G[TAIL1] = Basis(Quaternion((Hb * r1).normalized(), d1.normalized())) * Hb; P[TAIL2] = P[TAIL1] + G[TAIL1] * r1
	G[TAIL2] = Basis(Quaternion((Hb * r2).normalized(), d2.normalized())) * Hb

func _face(dt: float) -> void:
	_blink_t -= dt
	if _blink_t < 0.0: _blink_t = 2.2 + 2.6 * absf(sin(clock * 12.9898))
	var b := 1.0 - clampf(absf(_blink_t - 0.08) / 0.07, 0.0, 1.0)
	if how == "down" or fall > 0.0: b = maxf(b, smoothstep(0.4, 0.8, fall))
	if stun > 0.0: b = maxf(b, 0.5 * stun)
	if absf(b - _blink) > 0.01: _blink = b; mat.set_shader_parameter("blink", b)

## the bones to the shader: each one's move from where it lies at rest
func _skin() -> void:
	for b in NB:
		var bs := G[b]; var o := P[b] - bs * (R[b] as Vector3); var k := b * 3
		rows[k] = Vector4(bs.x.x, bs.y.x, bs.z.x, o.x); rows[k + 1] = Vector4(bs.x.y, bs.y.y, bs.z.y, o.y); rows[k + 2] = Vector4(bs.x.z, bs.y.z, bs.z.z, o.z)
	mat.set_shader_parameter("bones", rows); cast.set_shader_parameter("bones", rows)
	if cloak != null: cloak.set_shader_parameter("bones", rows)
