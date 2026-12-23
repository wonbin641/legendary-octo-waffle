class_name RaceStage
extends Control
## The picture on stage 6's oath ((다음 버전), LawUi): the four peoples side by side in a little world of their own, the very
## bodies the battles show (RaceArt.body) at their own sizes, each standing over its own button. The one looked at has come
## a step forward onto a ring that is lit, its people's colour rising behind it, and shows what it carries as it is picked; the
## others wait behind in less light. Drawn over sideways (a mouse or a finger) they turn round; a press on one picks it. Made
## the first time the screen opens and drawn only while it is open, as the 주인공's picture is (HeroStage)

signal picked(race: String)

const FOV := 15.0               # a long lens: each stands over its button right across the picture
const FRONT := 0.45; const BACK := -0.35
const TALL := 2.72              # metres of the picture's height where they stand (an orc is 2.1 m, its sword more)
const NEAR := 0.98; const FAR := 1.7   # metres from one to the next: no nearer (the orc's shoulders), no farther
const EDGE := 0.3               # ...and past the outer two (the demon's wing)
const DRAG := 0.011; const TAP := 8.0
const SHOW := 1.5               # seconds of the one picked showing what it carries

var race := "elf"
var over := {}                  # people -> the word over its head ("완료", ...)
var calm := false               # 움직임 줄이기: at once to their places, no show
var font: Font
var vp: SubViewport; var cam: Camera3D
var men := {}                   # people -> {its parts, z, x, ph, show}
var rings := {}; var spots := {}
var turn := 0.0; var spin := 0.0
var gap := 1.2; var ppm := 100.0   # metres from one to the next as laid out; points to a metre where they stand
var _hold := false; var _moved := 0.0
var _t := 0.0; var _glow_x := 0.0; var _glow_c := Color.WHITE
var _glow: GradientTexture2D

func _init() -> void:
	name = "RaceStage"; mouse_filter = Control.MOUSE_FILTER_STOP; focus_mode = Control.FOCUS_NONE; clip_contents = true
	resized.connect(_fit)

func _make() -> void:
	vp = SubViewport.new(); vp.own_world_3d = true; vp.transparent_bg = true; vp.msaa_3d = Viewport.MSAA_4X; vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; add_child(vp)
	var env := Environment.new(); env.background_mode = Environment.BG_CLEAR_COLOR; env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color(0.6, 0.65, 0.78); env.ambient_light_energy = 0.45
	var we := WorldEnvironment.new(); we.environment = env; vp.add_child(we)
	var key := DirectionalLight3D.new(); key.rotation = Vector3(-0.6, 0.5, 0.0); key.light_energy = 1.25; key.light_color = Color(1.0, 0.95, 0.88); vp.add_child(key)
	var rim := DirectionalLight3D.new(); rim.rotation = Vector3(-0.3, PI - 0.5, 0.0); rim.light_energy = 1.6; rim.light_color = Color(0.72, 0.84, 1.0); vp.add_child(rim)
	cam = Camera3D.new(); cam.fov = FOV; vp.add_child(cam); cam.current = true
	for r: String in Races.ORDER:
		var st := MeshInstance3D.new(); var cy := CylinderMesh.new(); cy.top_radius = 0.44; cy.bottom_radius = 0.47; cy.height = 0.06; cy.radial_segments = 48; cy.rings = 1; st.mesh = cy
		var sm := StandardMaterial3D.new(); sm.albedo_color = Color("1b2333"); sm.roughness = 0.75; st.material_override = sm; vp.add_child(st)
		var rg := MeshInstance3D.new(); var to := TorusMesh.new(); to.inner_radius = 0.438; to.outer_radius = 0.462; to.rings = 64; to.ring_segments = 6; rg.mesh = to; vp.add_child(rg)
		var rm := StandardMaterial3D.new(); rm.albedo_color = Color("1c2434"); rm.emission_enabled = true; rm.emission = Ui.SODIUM; rm.emission_energy_multiplier = 0.0; rg.material_override = rm; rings[r] = [rm, st, rg]
		var sp := SpotLight3D.new(); sp.spot_angle = 17.0; sp.spot_range = 7.5; sp.light_color = Color(1.0, 0.92, 0.8); sp.light_energy = 0.0; vp.add_child(sp); spots[r] = sp
	var gr := Gradient.new(); gr.set_color(0, Color.WHITE); gr.set_color(1, Color(1, 1, 1, 0)); gr.add_point(0.45, Color(1, 1, 1, 0.38))
	_glow = GradientTexture2D.new(); _glow.gradient = gr; _glow.fill = GradientTexture2D.FILL_RADIAL; _glow.fill_from = Vector2(0.5, 0.5); _glow.fill_to = Vector2(1.0, 0.5); _glow.width = 128; _glow.height = 128

## shown, the one looked at on its ring already
func open(r: String) -> void:
	if vp == null: _make()
	race = r; turn = 0.0; spin = 0.0; _hold = false
	_stand(r); _put(); _glow_x = _x(r); _glow_c = Color(str(Races.R[r].col)); set_process(true); vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; _fit()
func close() -> void:
	set_process(false)
	if vp != null: vp.render_target_update_mode = SubViewport.UPDATE_DISABLED

func _x(r: String) -> float: return (Races.ORDER.find(r) - 1.5) * gap

## one of them, put together as the battles do it (RealmLook.build)
func _stand(r: String) -> void:
	if men.has(r): return
	var B: Dictionary = RaceArt.body(r, "us"); var m := RaceArt.body_mat(); var g := Node3D.new(); g.rotation_order = EULER_ORDER_YXZ; vp.add_child(g)
	var hip: float = B.hip; var lx: float = B.leg_x; var sho: Vector2 = B.sho; var b := {"g": g, "z": BACK, "ph": Races.ORDER.find(r) * 1.7, "show": -1.0, "lit": 0.0}
	b.leg_l = _part(g, Vector3(-lx, hip, 0), B.leg, m); b.leg_r = _part(g, Vector3(lx, hip, 0), B.leg, m); b.upper = _part(g, Vector3(0, hip, 0), B.up, m)
	b.arm_l = _part(b.upper, Vector3(-sho.x, sho.y, 0), B.al, m); b.arm_r = _part(b.upper, Vector3(sho.x, sho.y, 0), B.ar, m)
	if B.has("wing"):
		var wa: Vector3 = B.wing_at
		b.wing_r = _part(b.upper, wa, B.wing, m); b.wing_l = _part(b.upper, Vector3(-wa.x, wa.y, wa.z), B.wing_l, m); b.tail = _part(b.upper, B.tail_at, B.tail, m)
	men[r] = b; _pose(r)
static func _part(parent: Node3D, at: Vector3, mesh: Mesh, m: Material) -> Node3D:
	var n := Node3D.new(); n.position = at; parent.add_child(n)
	var mi := MeshInstance3D.new(); mi.mesh = mesh; mi.material_override = m; n.add_child(mi); return n

func _put() -> void:
	for r: String in men: men[r].z = FRONT if r == race else BACK

func choose(r: String) -> void:
	if r == race: return
	race = r
	if calm: _put()
	elif men.has(r): men[r].show = 0.0

## as near as shows a whole orc, and all four across; each over its own quarter of the picture as far as that keeps them together
func _fit() -> void:
	if vp == null or size.x < 8.0 or size.y < 8.0: return
	var k := clampf(get_global_transform_with_canvas().get_scale().x * float(get_window().content_scale_factor if get_window() != null else 1.0), 1.0, 2.0)
	vp.size = Vector2i(roundi(minf(size.x * k, 1800.0)), roundi(minf(size.x * k, 1800.0) * size.y / size.x))
	var th := tan(deg_to_rad(FOV * 0.5)); var asp := size.x / size.y
	var wide := maxf(TALL * asp, NEAR * 4.0 + EDGE); gap = clampf((wide - EDGE) / 4.0, NEAR, FAR); ppm = size.x / wide
	var d := wide / asp * 0.5 / th
	cam.position = Vector3(0.0, 1.5, d); cam.look_at(Vector3(0.0, 1.13, 0.0)); _glow_x = _x(race); queue_redraw()

func _process(dt: float) -> void:
	if not is_visible_in_tree(): return
	dt = minf(dt, 0.05); _t += dt
	for r: String in Races.ORDER:   # (one more of them a frame: each a moment's work the first time)
		if not men.has(r): _stand(r); break
	if not _hold:
		turn += spin * dt; spin *= exp(-dt * 3.5)
		if absf(spin) < 0.25: turn = lerpf(turn, roundf(turn / TAU) * TAU, 1.0 - exp(-dt * 0.9))
	var e := 1.0 if calm else 1.0 - exp(-dt * 9.0)
	_glow_x = lerpf(_glow_x, _x(race), e); _glow_c = _glow_c.lerp(Color(str(Races.R[race].col)), e)
	for r: String in men:
		var b: Dictionary = men[r]; var on := r == race; var to := FRONT if on else BACK
		b.z = to if calm else move_toward(float(b.z), to, dt * 2.2)
		b.lit = move_toward(float(b.lit), 1.0 if on else 0.0, dt / 0.25)
		if float(b.show) >= 0.0:
			b.show = float(b.show) + dt
			if float(b.show) > SHOW: b.show = -1.0
		_pose(r)
		var x := _x(r); var sp: SpotLight3D = spots[r]; sp.light_energy = float(b.lit) * 6.0; sp.visible = sp.light_energy > 0.01
		sp.look_at_from_position(Vector3(x * 1.15, 3.6, 2.6), Vector3(x, 0.9, FRONT))
	for r: String in Races.ORDER:
		var R: Array = rings[r]; var z: float = men[r].z if men.has(r) else BACK
		(R[0] as StandardMaterial3D).emission_energy_multiplier = (float(men[r].lit) if men.has(r) else 0.0) * 0.95
		(R[1] as Node3D).position = Vector3(_x(r), -0.031, z); (R[2] as Node3D).position = Vector3(_x(r), 0.0, z)
	queue_redraw()

## how one stands: at rest, breathing; the one picked shows what it carries for a moment
func _pose(r: String) -> void:
	var b: Dictionary = men[r]; var g: Node3D = b.g; var walk := clampf(absf((FRONT if r == race else BACK) - float(b.z)) * 6.0, 0.0, 1.0)
	g.position = Vector3(_x(r), 0.0, float(b.z)); g.rotation.y = turn + (0.0 if calm else 0.06 * sin(_t * 0.55 + float(b.ph))) - _x(r) * 0.06
	var br := 0.0 if calm else sin(_t * 1.7 + float(b.ph)); var sw := sin(_t * 9.0) * 0.45 * walk
	(b.leg_l as Node3D).rotation.x = sw; (b.leg_r as Node3D).rotation.x = -sw; (b.upper as Node3D).rotation = Vector3(0.012 * br, 0.0, 0.0)
	var ar := -1.0; var al := -0.55
	match r:
		"elf": ar = -1.02; al = -1.2
		"dwarf": ar = -0.95; al = -1.05
		"orc": ar = -0.75; al = -0.12
		"demon": ar = -0.95; al = -0.15
	ar += 0.02 * br; al += 0.03 * br
	var u := float(b.show) / SHOW; var k := 0.0 if u < 0.0 else sin(PI * clampf(u, 0.0, 1.0))   # (up and down again)
	if k > 0.0:
		match r:
			"elf": ar -= 0.45 * k; al -= 0.3 * k; (b.upper as Node3D).rotation.y = 0.35 * k
			"dwarf": ar -= 0.5 * k; al -= 0.45 * k; (b.upper as Node3D).rotation.x -= 0.1 * k
			"orc": ar -= 1.9 * k; al -= 0.9 * k; (b.upper as Node3D).rotation.x -= 0.08 * k
			"demon": ar -= 1.0 * k; al -= 1.1 * k; (b.upper as Node3D).rotation.x -= 0.06 * k
	(b.arm_r as Node3D).rotation.x = ar; (b.arm_l as Node3D).rotation.x = al
	if b.has("wing_r"):
		var fl := (0.0 if calm else sin(_t * 1.9) * 0.07) + 0.5 * k
		(b.wing_r as Node3D).rotation = Vector3(0.0, 0.5 - fl, 0.15 + fl * 0.4); (b.wing_l as Node3D).rotation = Vector3(0.0, -0.5 + fl, -0.15 - fl * 0.4)
		(b.tail as Node3D).rotation = Vector3(0.0, 0.0 if calm else 0.25 * sin(_t * 1.3), 0.0)

## where one stands across the picture, in its points
func column(r: String) -> float: return size.x * 0.5 + _x(r) * ppm

func _draw() -> void:
	var s := size; draw_rect(Rect2(Vector2.ZERO, s), Color("0a0f1b"))
	if _glow != null:
		var w := s.y * 1.15; draw_texture_rect(_glow, Rect2(size.x * 0.5 + _glow_x * ppm - w * 0.5, s.y * 0.5 - w * 0.62, w, w * 1.24), false, Color(_glow_c, 0.34))
	var n := 14; var foot := s.y * 0.2
	for i in n: draw_rect(Rect2(0.0, s.y - foot * (1.0 - float(i) / n), s.x, foot / n + 1.0), Color(0.09, 0.12, 0.19, float(i) / n * 0.8))
	if vp != null: draw_texture_rect(vp.get_texture(), Rect2(Vector2.ZERO, s), false)
	if font == null: return
	for r: String in over:   # the word over one (its run finished, or on)
		var t := str(over[r]); var fs := 12; var w := font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 14.0; var x := column(r) - w * 0.5
		draw_rect(Rect2(x, 6.0, w, 20.0), Color(Ui.NIGHT, 0.86)); draw_rect(Rect2(x, 6.0, w, 20.0), Color(Ui.VITAL, 0.8), false, 1.0)
		draw_string(font, Vector2(x + 7.0, 6.0 + 10.0 + (font.get_ascent(fs) - font.get_descent(fs)) * 0.5), t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Ui.VITAL)

func _gui_input(e: InputEvent) -> void:
	if e.device == InputEvent.DEVICE_ID_EMULATION: return   # (the mouse's copy of a finger)
	var p := Vector2.ZERO; var down := false; var up := false; var by := 0.0
	if e is InputEventMouseButton and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT: p = e.position; down = e.pressed; up = not e.pressed
	elif e is InputEventScreenTouch and (e as InputEventScreenTouch).index == 0: p = e.position; down = e.pressed; up = not e.pressed
	elif e is InputEventMouseMotion and _hold: p = e.position; by = e.relative.x
	elif e is InputEventScreenDrag and _hold: p = e.position; by = e.relative.x
	else: return
	accept_event()
	if down: _hold = true; _moved = 0.0; spin = 0.0
	elif up and _hold:
		_hold = false
		if _moved < TAP:
			var best := race; var bd := INF
			for r: String in Races.ORDER:
				if absf(column(r) - p.x) < bd: bd = absf(column(r) - p.x); best = r
			picked.emit(best)
	elif by != 0.0:
		_moved += absf(by); turn += by * DRAG; spin = lerpf(spin, by * DRAG * 60.0, 0.3)
