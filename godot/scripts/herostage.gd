class_name HeroStage
extends Control
## The 주인공 screen's picture (1.95.0, the owner's: "주인공 … 3d 모델도 남자,여자 2개"): the man and the woman
## (Hero, the very bodies the fight shows from behind) standing side by side in a little world of their own. The one chosen
## has walked a step forward onto a ring that is lit and salutes as it is picked; the other waits behind, in less light.
## Drawn over sideways (a mouse or a finger) they turn round; a press on one picks it. Made the first time the screen
## opens and drawn only while it is open.

signal picked(kind: String)

const FOV := 23.0
const X := 0.62                 # how far each stands from the middle
const FRONT := 0.5; const BACK := -0.45   # how far forward the chosen one stands, and the other
const TALL := 2.12              # metres of the picture's height at the chosen one
const DRAG := 0.011             # radians a point drawn sideways
const TAP := 8.0                # a press that moves less than this picks

var kind := "man"
var vp: SubViewport; var cam: Camera3D
var men := {}                   # kind -> Hero
var rings := {}                 # kind -> [the ring's material, how lit it is]
var spots := {}                 # kind -> the light over it
var turn := 0.0; var spin := 0.0   # how far they are turned round; how fast, let go
var calm := false               # 움직임 줄이기: at once to their places, no walk
var _hold := false; var _moved := 0.0; var _at := Vector2.ZERO
var _salute := {}               # kind -> how long ago it was picked
var _t := 0.0

func _init() -> void:
	name = "HeroStage"; mouse_filter = Control.MOUSE_FILTER_STOP; focus_mode = Control.FOCUS_NONE; clip_contents = true
	resized.connect(_fit)

## the little world: made once (each of the two about a twentieth of a second: the one not chosen a frame later)
func _make() -> void:
	vp = SubViewport.new(); vp.own_world_3d = true; vp.transparent_bg = true; vp.msaa_3d = Viewport.MSAA_4X; vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; add_child(vp)
	var env := Environment.new(); env.background_mode = Environment.BG_CLEAR_COLOR; env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color(0.6, 0.65, 0.78); env.ambient_light_energy = 0.5
	var we := WorldEnvironment.new(); we.environment = env; vp.add_child(we)
	var key := DirectionalLight3D.new(); key.rotation = Vector3(-0.62, 0.55, 0.0); key.light_energy = 1.5; key.light_color = Color(1.0, 0.95, 0.88); vp.add_child(key)
	var rim := DirectionalLight3D.new(); rim.rotation = Vector3(-0.3, PI - 0.5, 0.0); rim.light_energy = 1.5; rim.light_color = Color(0.72, 0.84, 1.0); vp.add_child(rim)
	cam = Camera3D.new(); cam.fov = FOV; vp.add_child(cam); cam.current = true
	for kd: String in HeroArt.KINDS:
		var x := side(kd) * X
		var st := MeshInstance3D.new(); var cy := CylinderMesh.new(); cy.top_radius = 0.47; cy.bottom_radius = 0.5; cy.height = 0.06; cy.radial_segments = 48; cy.rings = 1; st.mesh = cy
		var sm := StandardMaterial3D.new(); sm.albedo_color = Color("1b2333"); sm.roughness = 0.75; st.material_override = sm; st.position = Vector3(x, -0.031, 0.0); vp.add_child(st)
		var rg := MeshInstance3D.new(); var to := TorusMesh.new(); to.inner_radius = 0.468; to.outer_radius = 0.49; to.rings = 64; to.ring_segments = 6; rg.mesh = to; rg.position = Vector3(x, 0.0, 0.0); vp.add_child(rg)
		var rm := StandardMaterial3D.new(); rm.albedo_color = Color("1c2434"); rm.emission_enabled = true; rm.emission = Ui.SODIUM; rm.emission_energy_multiplier = 0.0; rg.material_override = rm; rings[kd] = [rm, st, rg]
		var sp := SpotLight3D.new(); sp.position = Vector3(x * 1.4, 3.4, 2.2); sp.look_at_from_position(sp.position, Vector3(x, 0.8, 0.3)); sp.spot_angle = 19.0; sp.spot_range = 7.0; sp.light_color = Color(1.0, 0.9, 0.74); sp.light_energy = 0.0; vp.add_child(sp); spots[kd] = sp

static func side(kd: String) -> float: return -1.0 if kd == "man" else 1.0

## shown: the one chosen (kd) on its ring already
func open(kd: String) -> void:
	if vp == null: _make()
	kind = kd; turn = 0.0; spin = 0.0; _hold = false; _salute.clear()
	for k: String in men: (men[k] as Hero).wear_wings(Law.has_passive("wings"))   # (the demon's run may have been won, or another people tried, since they stood here)
	_stand(kd); _put(); set_process(true); vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; _fit()

func close() -> void:
	set_process(false)
	if vp != null: vp.render_target_update_mode = SubViewport.UPDATE_DISABLED

func _stand(kd: String) -> void:
	if men.has(kd): return
	var h := Hero.new(kd); h.guard = 0.0; h.under_k = 0.8; vp.add_child(h); men[kd] = h; h.wear_wings(Law.has_passive("wings")); _place(kd, true)

func _put() -> void:
	for kd: String in men: _place(kd, true)

## where one stands: the chosen one forward
func _place(kd: String, now: bool) -> void:
	var h: Hero = men[kd]; var to := Vector3(side(kd) * X, 0.0, FRONT if kd == kind else BACK)
	if now: h.at = to; h.vel = Vector3.ZERO; h.reset(); h.yaw = _face(kd)

func _face(kd: String) -> float: return PI + turn + side(kd) * 0.2

## one picked: it comes forward, the other goes back
func choose(kd: String) -> void:
	if kd == kind: return
	kind = kd; _salute[kd] = 0.0
	if calm: _put()

func _fit() -> void:
	if vp == null or size.x < 8.0 or size.y < 8.0: return
	var k := clampf(get_global_transform_with_canvas().get_scale().x * float(get_window().content_scale_factor if get_window() != null else 1.0), 1.0, 2.0)
	vp.size = Vector2i(roundi(minf(size.x * k, 1800.0)), roundi(minf(size.x * k, 1800.0) * size.y / size.x))
	# as near as shows a whole body, and both of them across a narrow picture
	var th := tan(deg_to_rad(FOV * 0.5)); var d := maxf(TALL * 0.5 / th, (X + 0.52) / (th * size.x / size.y))
	cam.position = Vector3(0.0, 1.28, FRONT + d); cam.look_at(Vector3(0.0, 0.93, FRONT)); queue_redraw()

func _process(dt: float) -> void:
	if not is_visible_in_tree(): return
	dt = minf(dt, 0.05); _t += dt
	for kd: String in HeroArt.KINDS:
		if not men.has(kd): _stand(kd); break
	if not _hold:
		turn += spin * dt; spin *= exp(-dt * 3.5)
		if absf(spin) < 0.25: turn = lerpf(turn, roundf(turn / TAU) * TAU, 1.0 - exp(-dt * 0.9))   # (let go, they come round to face you again)
	for kd: String in men:
		var h: Hero = men[kd]; var on := kd == kind; var to := Vector3(side(kd) * X, 0.0, FRONT if on else BACK); var gap := to.z - h.at.z
		var v := signf(gap) * minf(1.5, absf(gap) * 4.0) if absf(gap) > 0.012 else 0.0
		h.vel = Vector3(0.0, 0.0, v); h.at.z += v * dt
		h.yaw = _face(kd) + (0.0 if calm else 0.05 * sin(_t * 0.5 + side(kd))); h.grips = [null, null]
		if _salute.has(kd):
			_salute[kd] = float(_salute[kd]) + dt; var u: float = _salute[kd]
			if u > 0.55 and u < 1.9: h.grips[1] = salute(h)
			if u > 2.6: _salute.erase(kd)
		if h.wings != null:   # (악마의 날개, once they are yours (1.107.0): folded on the back, spread as the one picked salutes)
			var out: bool = _salute.has(kd) and float(_salute[kd]) < 1.9; h.wing_open = (1.0 if out else 0.0) if calm else move_toward(h.wing_open, 1.0 if out else 0.0, dt / 0.35); h.wing_beat += 0.0 if calm else dt * 0.8 * h.wing_open
		h.step(dt)
		var l: float = move_toward(float((spots[kd] as SpotLight3D).light_energy) / 5.0, 1.0 if on else 0.0, dt / 0.3); (spots[kd] as SpotLight3D).light_energy = l * 5.0
		var r: Array = rings[kd]; (r[0] as StandardMaterial3D).emission_energy_multiplier = l * 0.92; (r[1] as Node3D).position.z = h.at.z; (r[2] as Node3D).position.z = h.at.z
	queue_redraw()

## a hand to the brow: where its palm is, the way its knuckles point and its palm faces, and where the elbow goes
static func salute(h: Hero) -> Array:
	var Y := Basis(Vector3.UP, h.yaw); var k: float = HeroArt.LOOKS[h.kind].k
	return [h.at + Y * Vector3(0.155, 1.69 * k, -0.115), Y * Vector3(-0.8, 0.5, -0.32), Y * Vector3(-0.15, -0.72, -0.68), "salute", Vector3(1.0, -0.12, -0.25)]

## behind them the console's dark, a big 07 painted on it, lighter where the chosen one stands
func _draw() -> void:
	var s := size; draw_rect(Rect2(Vector2.ZERO, s), Color("0a0f1b"))
	var n := 14; var foot := s.y * 0.2
	for i in n: draw_rect(Rect2(0.0, s.y - foot * (1.0 - float(i) / n), s.x, foot / n + 1.0), Color(0.09, 0.12, 0.19, float(i) / n))   # (the floor's light coming up)
	var f: Font = get_meta("font") if has_meta("font") else null
	if f != null:
		var fs := int(s.y * 0.86); var w := f.get_string_size("07", HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		draw_string(f, Vector2((s.x - w) * 0.5, s.y * 0.5 + (f.get_ascent(fs) - f.get_descent(fs)) * 0.5), "07", HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(Ui.INK, 0.045))
	if vp != null: draw_texture_rect(vp.get_texture(), Rect2(Vector2.ZERO, s), false)

## drawn sideways they turn; a press that stays where it is picks the one under it
func _gui_input(e: InputEvent) -> void:
	if e.device == InputEvent.DEVICE_ID_EMULATION: return   # (the mouse's copy of a finger: the finger's own comes too, and both would turn them twice as far)
	var p := Vector2.ZERO; var down := false; var up := false; var by := 0.0
	if e is InputEventMouseButton and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT: p = e.position; down = e.pressed; up = not e.pressed
	elif e is InputEventScreenTouch and (e as InputEventScreenTouch).index == 0: p = e.position; down = e.pressed; up = not e.pressed
	elif e is InputEventMouseMotion and _hold: p = e.position; by = e.relative.x
	elif e is InputEventScreenDrag and _hold: p = e.position; by = e.relative.x
	else: return
	accept_event()
	if down: _hold = true; _moved = 0.0; _at = p; spin = 0.0
	elif up and _hold:
		_hold = false
		if _moved < TAP: picked.emit("man" if p.x < size.x * 0.5 else "woman")
	elif by != 0.0:
		_moved += absf(by); turn += by * DRAG; spin = lerpf(spin, by * DRAG * 60.0, 0.3)
