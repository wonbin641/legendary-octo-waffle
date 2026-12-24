class_name FarStage
extends Control
## 천리안 조준경 turning on the sheet that gives it (1.101.0, LawUi's boon): the very one that goes on the gun (FarArt), in a
## little world of its own as the oath's peoples are (RaceStage), rays of the elves' green light wheeling behind it and motes
## of it rising past. Drawn over sideways (a mouse or a finger) it turns round. Drawn only while the sheet is open.
## Or (1.102.0) the dwarves' giant turret (TurretArt) in its amber light, building itself up as the sheet comes, or ((다음 버전))
## an orc (RaceArt) in embers, roaring, or a demon on its wings in the ball of 악마의 속삭임 (WhisperArt), what flies at it going
## back where it came from (what)

const FOV := 18.0
## each: the metres of it that have to be in the picture, up and across; its light, the dark behind it, how it leans to you
const OF := {"farscope": {"tall": 0.102, "wide": 0.215, "light": Color("5fd9b4"), "ground": Color("08110f"), "lean": 0.2, "way": PI * 0.5},
	"tower": {"tall": 6.1, "wide": 5.0, "light": Color("f0b050"), "ground": Color("120c07"), "lean": 0.1, "way": 0.0},
	"cry": {"tall": 2.95, "wide": 3.3, "light": Color("ff7a3a"), "ground": Color("140906"), "lean": 0.06, "way": 0.0},
	"whisper": {"tall": 3.15, "wide": 3.6, "light": Color("a45cff"), "ground": Color("0d0716"), "lean": 0.05, "way": 0.0}}
const DRAG := 0.011
const RAYS := 11; const MOTES := 16

var calm := false               # 움직임 줄이기: it alone turns, slowly; the light stands still
var what := "farscope"           # which of them
var vp: SubViewport; var cam: Camera3D; var it: Node3D; var rig: TurretArt.Rig = null; var man := {}   # (man: the orc or the demon, its parts)
var ball: WhisperArt = null; var _shots: Array = []
var turn := 0.0; var spin := 0.0
var _hold := false; var _t := 0.0; var _glow: GradientTexture2D; var _rim: DirectionalLight3D

func _init() -> void:
	name = "FarStage"; mouse_filter = Control.MOUSE_FILTER_STOP; focus_mode = Control.FOCUS_NONE; clip_contents = true
	resized.connect(_fit)

func _make() -> void:
	vp = SubViewport.new(); vp.own_world_3d = true; vp.transparent_bg = true; vp.msaa_3d = Viewport.MSAA_4X; vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; add_child(vp)
	var env := Environment.new(); env.background_mode = Environment.BG_CLEAR_COLOR; env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color(0.55, 0.68, 0.72); env.ambient_light_energy = 0.7
	var we := WorldEnvironment.new(); we.environment = env; vp.add_child(we)
	for q: Array in [[Vector3(-0.85, 0.5, 0.0), 1.5, Color(1.0, 0.97, 0.9)], [Vector3(-0.2, PI - 0.6, 0.0), 1.5, Color("8ff0d0")], [Vector3(0.8, -0.3, 0.0), 0.35, Color("9fb6ff")]]:
		var l := DirectionalLight3D.new(); l.rotation = q[0]; l.light_energy = q[1]; l.light_color = q[2]; vp.add_child(l)
		if q[0].y > 2.0: _rim = l
	cam = Camera3D.new(); cam.fov = FOV; vp.add_child(cam); cam.current = true
	it = Node3D.new(); vp.add_child(it); _put()
	var gr := Gradient.new(); gr.set_color(0, Color.WHITE); gr.set_color(1, Color(1, 1, 1, 0)); gr.add_point(0.45, Color(1, 1, 1, 0.36))
	_glow = GradientTexture2D.new(); _glow.gradient = gr; _glow.fill = GradientTexture2D.FILL_RADIAL; _glow.fill_from = Vector2(0.5, 0.5); _glow.fill_to = Vector2(1.0, 0.5); _glow.width = 128; _glow.height = 128

func _put() -> void:
	for n in it.get_children(): n.queue_free()
	rig = null; man = {}; _rim.light_color = Color({"cry": "ffb07a", "whisper": "c08cff"}.get(what, "8ff0d0"))   # (the elves' green from behind; the embers' for the orc, the ball's for the demon)
	if ball != null: ball.queue_free(); ball = null
	if what in ["cry", "whisper"]:
		if what == "cry": _orc()
		else: _demon()
		cam.near = 0.3; cam.far = 30.0
	elif what == "tower": rig = TurretArt.make("us"); it.add_child(rig.root); rig.root.position.y = -TurretArt.H * 0.5; cam.near = 0.5; cam.far = 60.0
	else: it.add_child(FarArt.build("show", 0.006, 0.07, -0.062, 0.0145, -0.023, [[0.0, 0.021]])); cam.near = 0.02; cam.far = 4.0

## an orc of the battles', his own parts to move (as RaceStage stands one), on a slab of black stone with embers in its edge: he
## roars every few seconds, his great blade thrown up and his chest out
const ROAR := 4.2
func _orc() -> void:
	var B: Dictionary = RaceArt.body("orc", "us"); var m := RaceArt.body_mat(); var g := Node3D.new(); g.position.y = -1.33; it.add_child(g)
	_slab(g, Color("0b0706"), Color("ff4a10")); _body(g, B, m)
func _slab(g: Node3D, stone: Color, edge: Color) -> void:
	for q: Array in [[0.98, 0.1, -0.07, stone, 0.0], [1.02, 0.018, -0.006, edge, 0.85]]:
		var s := MeshInstance3D.new(); var cy := CylinderMesh.new(); cy.top_radius = q[0]; cy.bottom_radius = float(q[0]) * (1.06 if q[4] == 0.0 else 1.0); cy.height = q[1]; cy.radial_segments = 40; s.mesh = cy; s.position.y = q[2]; g.add_child(s)
		var sm := StandardMaterial3D.new(); sm.albedo_color = q[3]; sm.roughness = 0.85; s.material_override = sm
		if q[4] > 0.0: sm.emission_enabled = true; sm.emission = q[3]; sm.emission_energy_multiplier = q[4]; cy.top_radius = 1.03; s.position.y = -0.035
func _body(g: Node3D, B: Dictionary, m: Material) -> void:
	var hip: float = B.hip; var sho: Vector2 = B.sho; man = {"g": g}
	for q: Array in [["leg_l", Vector3(-float(B.leg_x), hip, 0), B.leg], ["leg_r", Vector3(float(B.leg_x), hip, 0), B.leg], ["upper", Vector3(0, hip, 0), B.up]]: man[q[0]] = RaceStage._part(g, q[1], q[2], m)
	for q: Array in [["arm_l", Vector3(-sho.x, sho.y, 0), B.al], ["arm_r", Vector3(sho.x, sho.y, 0), B.ar]]: man[q[0]] = RaceStage._part(man.upper, q[1], q[2], m)
func _roar() -> void:
	var u := fposmod(_t, ROAR); var k := 1.0 if calm else smoothstep(0.0, 0.35, u) * (1.0 - smoothstep(2.3, 3.0, u)); var sh := 0.0 if calm else k * 0.018 * sin(_t * 47.0)   # (움직임 줄이기: held in it)
	(man.upper as Node3D).rotation = Vector3(-0.3 * k + 0.05 + sh, 0.0, sh); (man.arm_l as Node3D).rotation = Vector3(-0.35 + 0.15 * k, 0.0, -0.85 * k - 0.1); (man.arm_r as Node3D).rotation = Vector3(-0.55 + 0.4 * k, 0.0, 2.08 * k + 0.08)
	(man.leg_l as Node3D).rotation = Vector3(0.1 * k, 0.0, -0.2); (man.leg_r as Node3D).rotation = Vector3(-0.12 * k, 0.0, 0.2)

## a demon of the battles' ((다음 버전)) over a slab of its own, off the ground on its beating wings, the ball of 악마의 속삭임 closed about it
## with its letters going round: what flies at it from out of the dark goes back there
const BALL_R := 1.42; const SHOTS := 6; const SHOT_T := 1.5
func _demon() -> void:
	var B: Dictionary = RaceArt.body("demon", "us"); var m := RaceArt.body_mat(); var g := Node3D.new(); it.add_child(g); _slab(g, Color("0a0610"), Color("8a3cff")); g.position.y = -1.42
	var up := Node3D.new(); g.add_child(up); _body(up, B, m); man.g = up; var wa: Vector3 = B.wing_at
	man.wing_r = RaceStage._part(man.upper, wa, B.wing, m); man.wing_l = RaceStage._part(man.upper, Vector3(-wa.x, wa.y, wa.z), B.wing_l, m); man.tail = RaceStage._part(man.upper, B.tail_at, B.tail, m)
	ball = WhisperArt.new(); vp.add_child(ball); _shots.clear()
	for i in SHOTS: _shots.push_back({"t": -0.5 - i * SHOT_T / SHOTS, "a": i * 2.4, "in": true})
func _hover(dt: float) -> void:
	var bob := 0.0 if calm else sin(_t * 2.2); var fl := 0.0 if calm else sin(_t * 4.4); (man.g as Node3D).position.y = 0.3 + 0.05 * bob
	(man.upper as Node3D).rotation = Vector3(0.05, 0.0, 0.0); (man.arm_l as Node3D).rotation = Vector3(-0.5 - 0.05 * bob, 0.0, -0.75); (man.arm_r as Node3D).rotation = Vector3(-0.65 + 0.05 * bob, 0.0, 0.7)   # (its arms open to them)
	(man.leg_l as Node3D).rotation = Vector3(0.32, 0.0, -0.08); (man.leg_r as Node3D).rotation = Vector3(0.12 + 0.05 * bob, 0.0, 0.08)
	(man.wing_r as Node3D).rotation = Vector3(0.0, 0.12 - 0.34 * fl, 0.22 + 0.18 * fl); (man.wing_l as Node3D).rotation = Vector3(0.0, -0.12 + 0.34 * fl, -0.22 - 0.18 * fl); (man.tail as Node3D).rotation = Vector3(0.25, 0.0 if calm else 0.3 * sin(_t * 1.3), 0.0)
	var c := Vector3(0.0, 0.02, 0.0); var L: Array = []
	for q: Dictionary in ([] if calm else _shots):
		q.t = float(q.t) + dt; var u := float(q.t) / SHOT_T
		if u >= 1.0: q.t = float(q.t) - SHOT_T * 1.4; q.a = float(q.a) + 1.7; q["in"] = true; continue
		if u < 0.0: continue
		var a := float(q.a); var out := Vector3(cos(a), 0.55 * sin(a * 1.7), 0.35 + 0.3 * sin(a)).normalized(); var away := (out + Vector3(0.0, 0.5 * cos(a * 2.3), 0.0)).normalized(); var rim := c + out * BALL_R; var h := u * 2.0   # (in for the first half of its time, out again for the other)
		if h >= 1.0 and bool(q["in"]): q["in"] = false; ball.ripple(c, rim)
		if h < 1.0: L.push_back([rim + out * (1.0 - h) * 4.2 + out * 0.35, rim + out * (1.0 - h) * 4.2, 0.03, 0.55])
		else: L.push_back([rim + away * maxf(0.0, h - 1.35) * 4.6, rim + away * (h - 1.0) * 4.6, 0.055, 1.0])
	ball.place(c, BALL_R, 1.0 if calm else clampf(_t / 0.5, 0.0, 1.0), 1.0, cam.global_position, 0.0 if calm else dt); ball.streaks(L)

func open(of := "farscope") -> void:
	var other := of != what; what = of
	if vp == null: _make()
	elif other or what == "tower": _put()   # (the turret builds itself up anew each time)
	turn = -0.6 if man.is_empty() else 0.0; spin = 0.0; _hold = false
	if not man.is_empty(): _t = 0.0; _moves(0.0)
	set_process(true); vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; _fit(); _pose()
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
	if not _hold: turn += (spin + (0.0 if not man.is_empty() else (0.25 if calm else 0.55))) * dt; spin *= exp(-dt * 2.5)   # (the orc and the demon face you, and only sway)
	if rig != null: rig.update(dt)
	if not man.is_empty(): _moves(dt)
	_pose(); queue_redraw()
func _moves(dt: float) -> void:
	if what == "cry": _roar()
	else: _hover(dt)
func _pose() -> void: it.rotation = Vector3(float(OF[what].lean), turn + float(OF[what].way) + (0.3 * sin(_t * 0.45) if not man.is_empty() and not calm else 0.0), 0.0)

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
