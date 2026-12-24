class_name FarStage
extends Control
## 천리안 조준경 turning on the sheet that gives it (1.101.0, LawUi's boon): the very one that goes on the gun (FarArt), in a
## little world of its own as the oath's peoples are (RaceStage), rays of the elves' green light wheeling behind it and motes
## of it rising past. Drawn over sideways (a mouse or a finger) it turns round. Drawn only while the sheet is open.
## Or (1.102.0) the dwarves' giant turret (TurretArt) in its amber light, building itself up as the sheet comes (what)

const FOV := 18.0
## each: the metres of it that have to be in the picture, up and across; its light, the dark behind it, how it leans to you
const OF := {"farscope": {"tall": 0.102, "wide": 0.215, "light": Color("5fd9b4"), "ground": Color("08110f"), "lean": 0.2, "way": PI * 0.5},
	"tower": {"tall": 6.1, "wide": 5.0, "light": Color("f0b050"), "ground": Color("120c07"), "lean": 0.1, "way": 0.0}}
const DRAG := 0.011
const RAYS := 11; const MOTES := 16

var calm := false               # 움직임 줄이기: it alone turns, slowly; the light stands still
var what := "farscope"           # which of them
var vp: SubViewport; var cam: Camera3D; var it: Node3D; var rig: TurretArt.Rig = null
var turn := 0.0; var spin := 0.0
var _hold := false; var _t := 0.0; var _glow: GradientTexture2D

func _init() -> void:
	name = "FarStage"; mouse_filter = Control.MOUSE_FILTER_STOP; focus_mode = Control.FOCUS_NONE; clip_contents = true
	resized.connect(_fit)

func _make() -> void:
	vp = SubViewport.new(); vp.own_world_3d = true; vp.transparent_bg = true; vp.msaa_3d = Viewport.MSAA_4X; vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; add_child(vp)
	var env := Environment.new(); env.background_mode = Environment.BG_CLEAR_COLOR; env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color(0.55, 0.68, 0.72); env.ambient_light_energy = 0.7
	var we := WorldEnvironment.new(); we.environment = env; vp.add_child(we)
	for q: Array in [[Vector3(-0.85, 0.5, 0.0), 1.5, Color(1.0, 0.97, 0.9)], [Vector3(-0.2, PI - 0.6, 0.0), 1.5, Color("8ff0d0")], [Vector3(0.8, -0.3, 0.0), 0.35, Color("9fb6ff")]]:
		var l := DirectionalLight3D.new(); l.rotation = q[0]; l.light_energy = q[1]; l.light_color = q[2]; vp.add_child(l)
	cam = Camera3D.new(); cam.fov = FOV; vp.add_child(cam); cam.current = true
	it = Node3D.new(); vp.add_child(it); _put()
	var gr := Gradient.new(); gr.set_color(0, Color.WHITE); gr.set_color(1, Color(1, 1, 1, 0)); gr.add_point(0.45, Color(1, 1, 1, 0.36))
	_glow = GradientTexture2D.new(); _glow.gradient = gr; _glow.fill = GradientTexture2D.FILL_RADIAL; _glow.fill_from = Vector2(0.5, 0.5); _glow.fill_to = Vector2(1.0, 0.5); _glow.width = 128; _glow.height = 128

func _put() -> void:
	for n in it.get_children(): n.queue_free()
	rig = null
	if what == "tower": rig = TurretArt.make("us"); it.add_child(rig.root); rig.root.position.y = -TurretArt.H * 0.5; cam.near = 0.5; cam.far = 60.0
	else: it.add_child(FarArt.build("show", 0.006, 0.07, -0.062, 0.0145, -0.023, [[0.0, 0.021]])); cam.near = 0.02; cam.far = 4.0

func open(of := "farscope") -> void:
	var other := of != what; what = of
	if vp == null: _make()
	elif other or what == "tower": _put()   # (the turret builds itself up anew each time)
	turn = -0.6; spin = 0.0; _hold = false; set_process(true); vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; _fit(); _pose()
func close() -> void:
	set_process(false)
	if vp != null: vp.render_target_update_mode = SubViewport.UPDATE_DISABLED

func _fit() -> void:
	if vp == null or size.x < 8.0 or size.y < 8.0: return
	var k := clampf(get_global_transform_with_canvas().get_scale().x * float(get_window().content_scale_factor if get_window() != null else 1.0), 1.0, 2.0)
	var w := minf(size.x * k, 1400.0); vp.size = Vector2i(roundi(w), roundi(w * size.y / size.x))
	cam.position = Vector3(0, 0, maxf(float(OF[what].tall), float(OF[what].wide) * size.y / size.x) * 0.5 / tan(deg_to_rad(FOV * 0.5)) + 0.05); queue_redraw()

func _process(dt: float) -> void:
	if not is_visible_in_tree(): return
	dt = minf(dt, 0.05); _t += dt
	if not _hold: turn += (spin + (0.25 if calm else 0.55)) * dt; spin *= exp(-dt * 2.5)
	if rig != null: rig.update(dt)
	_pose(); queue_redraw()
func _pose() -> void: it.rotation = Vector3(float(OF[what].lean), turn + float(OF[what].way), 0.0)

func _draw() -> void:
	var s := size; var c := s * 0.5; var tm := 0.0 if calm else _t; var LIGHT: Color = OF[what].light; var mote := LIGHT.lerp(Color.WHITE, 0.45); draw_rect(Rect2(Vector2.ZERO, s), OF[what].ground as Color)
	var far := s.length() * 0.6
	for i in RAYS:   # the rays, broad and narrow by turns
		var a := tm * 0.12 + TAU * i / RAYS; var h := (0.14 if i % 2 == 0 else 0.07) + 0.02 * sin(tm * 0.7 + i * 1.9)
		draw_polygon(PackedVector2Array([c, c + Vector2.from_angle(a - h) * far, c + Vector2.from_angle(a + h) * far]), PackedColorArray([Color(LIGHT, 0.2), Color(LIGHT, 0.0), Color(LIGHT, 0.0)]))
	if _glow != null: var w := minf(s.y * 1.9, s.x); draw_texture_rect(_glow, Rect2(c.x - w * 0.5, c.y - s.y * 0.62, w, s.y * 1.24), false, Color(LIGHT, 0.3))
	for i in MOTES:   # the motes, each at its own pace and place
		var f := fposmod(tm * (0.05 + 0.013 * (i % 5)) + i * 0.618, 1.0); var x := fposmod(i * 0.377 + 0.02 * sin(tm * 0.8 + i), 1.0) * s.x
		draw_circle(Vector2(x, s.y * (1.05 - 1.1 * f)), 1.0 + (i % 3) * 0.5, Color(mote, 0.55 * sin(PI * f)))
	if vp != null: draw_texture_rect(vp.get_texture(), Rect2(Vector2.ZERO, s), false)

func _gui_input(e: InputEvent) -> void:
	if e.device == InputEvent.DEVICE_ID_EMULATION: return   # (the mouse's copy of a finger)
	var by := 0.0
	if e is InputEventMouseButton and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT: _hold = e.pressed
	elif e is InputEventScreenTouch and (e as InputEventScreenTouch).index == 0: _hold = e.pressed
	elif e is InputEventMouseMotion and _hold: by = e.relative.x
	elif e is InputEventScreenDrag and _hold: by = e.relative.x
	else: return
	accept_event(); turn += by * DRAG
	if by != 0.0: spin = lerpf(spin, by * DRAG * 60.0, 0.3)
