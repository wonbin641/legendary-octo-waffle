class_name Cut
extends Node3D
## The cutscenes (src/08d_cutscene.js). A helicopter brings you in: you sit in its open door over the drop point, slide down a rope and
## watch it pull away; after a clear it comes back, a rope ladder drops and you climb in. The lab has no helicopter: a look over the
## cages, the monkey slams his red button, every cage starts counting; leaving, the sealed door rolls up and you walk out. The ship:
## in the airlock the inner door rolls up and you step out (it shuts behind you); 4-1 cleared, the control room's door at the end of
## its corridor slides open and the queen bee comes out to the doorway (1.27.0); 4-2 cleared, the door in the control room's left
## wall slides open on the passage to the main hall (1.37.0); 4-3 leaves by the airlock, which shuts behind you. At the ship's two
## sealed doors, a second and a half inside before the door locks behind you. Stage 6: 6-A and 6-B (alone) open with a look
## over the place, and their lords show their names as they wake. 5-2 opens with the film of the giant of lightning (1.102.0,
## GiantFilm). Space, Esc, Enter, E, a click or a tap skips; skipped or not, it ends in the same state.

const OLIVE := "4a5236"; const DARK := "2a2d31"; const GLASS := "1d3448"; const STRIPE := "d6a12e"; const FLOOR := "3a3d38"

var cam: Camera3D; var player: Player; var game: Game; var world: World; var enemies: Enemies; var fx: Fx
var touch := false
var C := {}
var clock := 0.0   # its own time, for the hover's bob
var heli: Node3D; var rotor: Node3D; var tail: Node3D; var beam: MeshInstance3D; var pool: MeshInstance3D; var pool_mat: Material; var rope: Node3D
var fig: Node3D; var arm_l: Node3D; var arm_r: Node3D
# the screen: black bars top and bottom, the caption, the skip line, a boss's name, and a black fade
var overlay: Control; var cap: VBoxContainer; var cap_title: Label; var cap_sub: Label; var skip_lbl: Label; var card: Label; var fade: ColorRect
var fade_to := 0.0
var cap_t := 0.0; var card_t := 0.0
# the film (5-2's): itself while it is on; over its picture, under the bars, its own black and its flashes; and what is said, in the lower bar
var film: GiantFilm; var veil: ColorRect; var say: Label
var final_film: FinalFilm = null   # 최종장1's (1.110.0)
var field_film: FieldFilm = null   # 최종장2's two
var say_t := 0.0

func active() -> bool: return not C.is_empty()
## how far 최종장's film has got, for its music (FinalMusic); under 0 when it is not on
func final_at() -> float: return final_film.t if kind() == "final" and final_film != null and final_film.shot >= 0 else (field_film.t if kind() == "field" and field_film != null and field_film.shot >= 0 else -1.0)
func kind() -> String: return str(C.get("kind", ""))

static func ease_(t: float) -> float: return t * t * (3.0 - 2.0 * t)

## boxes (and a few balls) in one coloured mesh: [w, h, d, x, y, z, colour, rotation?, ball?]
static func merge(parts: Array) -> ArrayMesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for p in parts:
		var ball: bool = p.size() > 8 and p[8]
		var src: PrimitiveMesh
		if ball: var sp := SphereMesh.new(); sp.radius = 0.5; sp.height = 1.0; sp.radial_segments = 10; sp.rings = 7; src = sp
		else: var bx := BoxMesh.new(); src = bx
		var bas := Basis.from_scale(Vector3(p[0], p[1], p[2]))
		if p.size() > 7 and p[7] is Array: var e: Array = p[7]; bas = Basis(Vector3.BACK, e[2]) * Basis(Vector3.UP, e[1]) * Basis(Vector3.RIGHT, e[0]) * bas   # three.js: x, then y, then z
		var a := src.get_mesh_arrays(); var col := Color(str(p[6])); var xf := Transform3D(bas, Vector3(p[3], p[4], p[5]))
		var vs: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var ns: PackedVector3Array = a[Mesh.ARRAY_NORMAL]; var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
		for i in ix: st.set_color(col); st.set_normal((bas.inverse().transposed() * ns[i]).normalized()); st.add_vertex(xf * vs[i])
	return st.commit()

static func _vmat(rough: float, metal := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true; m.vertex_color_is_srgb = true; m.roughness = rough; m.metallic = metal; return m

func _ready() -> void:
	# a utility helicopter, its door open on one side, built from panels so the cabin reads from inside too
	heli = Node3D.new(); heli.rotation_order = EULER_ORDER_YXZ; add_child(heli)
	var body := MeshInstance3D.new(); body.material_override = _vmat(0.65, 0.25); heli.add_child(body)
	body.mesh = merge([[2.3, 0.12, 4.2, 0, 0.75, 0, FLOOR], [2.3, 0.12, 4.2, 0, 2.75, 0, OLIVE], [0.1, 2.0, 4.2, -1.12, 1.75, 0, OLIVE],
		[2.3, 2.0, 0.1, 0, 1.75, -2.1, OLIVE], [0.1, 0.5, 4.2, 1.12, 0.95, 0, OLIVE], [0.1, 0.45, 4.2, 1.12, 2.55, 0, OLIVE],
		[2.2, 1.9, 1.9, 0, 1.75, 2.9, OLIVE, null, true], [1.9, 1.1, 1.2, 0, 2.15, 3.35, GLASS, null, true],
		[0.62, 0.62, 5.8, 0, 2.25, -4.9, OLIVE], [0.16, 1.7, 1.1, 0, 3.0, -7.6, OLIVE], [2.2, 0.1, 0.65, 0, 2.3, -7.0, OLIVE],
		[0.2, 0.62, 0.9, 0, 2.25, -6.3, STRIPE], [1.4, 0.7, 2.6, 0, 3.15, -0.3, DARK], [0.18, 0.6, 0.18, 0, 3.75, 0, DARK],
		[0.12, 0.12, 4.6, -1.25, 0.08, 0.2, DARK], [0.12, 0.12, 4.6, 1.25, 0.08, 0.2, DARK],
		[0.1, 0.7, 0.1, -1.2, 0.4, 1.4, DARK], [0.1, 0.7, 0.1, 1.2, 0.4, 1.4, DARK], [0.1, 0.7, 0.1, -1.2, 0.4, -1.2, DARK], [0.1, 0.7, 0.1, 1.2, 0.4, -1.2, DARK],
		[0.55, 0.5, 0.5, -0.5, 1.05, -1.6, "24262a"], [0.55, 0.5, 0.5, 0.5, 1.05, -1.6, "24262a"], [1.6, 0.7, 0.12, 0, 1.45, -1.95, "24262a"],
		[0.3, 0.2, 0.4, 0.75, 0.35, 3.4, "cfcfcf"]])
	var blade := StandardMaterial3D.new(); blade.albedo_color = Color("1c1e21"); blade.roughness = 0.6
	rotor = Node3D.new(); rotor.position = Vector3(0, 4.08, 0); heli.add_child(rotor)
	for i in 4:
		var arm := Node3D.new(); arm.rotation.y = i * PI / 2.0; rotor.add_child(arm)
		var b := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(0.32, 0.05, 7.2); b.mesh = bm; b.material_override = blade; b.position.z = 3.6; arm.add_child(b)
	var disc := MeshInstance3D.new(); var dm := CylinderMesh.new(); dm.top_radius = 7.2; dm.bottom_radius = 7.2; dm.height = 0.001; dm.radial_segments = 32; disc.mesh = dm
	var dmat := StandardMaterial3D.new(); dmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; dmat.albedo_color = Color(Color("9aa4b4"), 0.1); dmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dmat.cull_mode = BaseMaterial3D.CULL_DISABLED; dmat.no_depth_test = false; disc.material_override = Gfx.see_through(dmat); disc.position.y = 4.08; disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; heli.add_child(disc)
	tail = Node3D.new(); tail.position = Vector3(0.2, 3.0, -7.6); heli.add_child(tail)
	for i in 2:
		var b := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(0.04, 1.5, 0.16); b.mesh = bm; b.material_override = blade; b.rotation.x = i * PI / 2.0; tail.add_child(b)
	# the searchlight's cone under it and the pool of light on the ground (at night)
	beam = MeshInstance3D.new(); var cm := CylinderMesh.new(); cm.top_radius = 0.0; cm.bottom_radius = 5.0; cm.height = 18.0; cm.radial_segments = 20; cm.cap_top = false; cm.cap_bottom = false; beam.mesh = cm
	var bg := Gradient.new(); bg.set_color(0, Color(1, 1, 1, 1)); bg.set_color(1, Color(1, 1, 1, 0)); var bt := GradientTexture2D.new(); bt.gradient = bg; bt.fill_from = Vector2(0, 0); bt.fill_to = Vector2(0, 1)
	var bmat := StandardMaterial3D.new(); bmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; bmat.albedo_color = Color(Color("fff2d0"), 0.12); bmat.albedo_texture = bt
	bmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; bmat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; bmat.cull_mode = BaseMaterial3D.CULL_DISABLED; bmat.disable_fog = true; beam.material_override = Gfx.see_through(bmat)
	beam.position = Vector3(0, -8, 3.5); beam.rotation.x = 0.35; beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; heli.add_child(beam)
	pool = MeshInstance3D.new(); var pq := PlaneMesh.new(); pq.size = Vector2(14, 14); pool.mesh = pq
	var pg := Gradient.new(); pg.set_color(0, Color(1, 1, 1, 1)); pg.set_color(1, Color(1, 1, 1, 0)); var pt := GradientTexture2D.new(); pt.gradient = pg; pt.fill = GradientTexture2D.FILL_RADIAL; pt.fill_from = Vector2(0.5, 0.5); pt.fill_to = Vector2(1.0, 0.5)
	var pm := StandardMaterial3D.new(); pm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; pm.albedo_color = Color("fff2d0"); pm.albedo_texture = pt
	pm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; pm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; pool_mat = Gfx.see_through(pm); pool.material_override = pool_mat; pool.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pool.visible = false; add_child(pool)
	rope = Node3D.new(); var rm := MeshInstance3D.new(); var rc := CylinderMesh.new(); rc.top_radius = 0.035; rc.bottom_radius = 0.035; rc.height = 1.0; rc.radial_segments = 6; rm.mesh = rc
	var rmat := StandardMaterial3D.new(); rmat.albedo_color = Color("6b5a3a"); rmat.roughness = 0.9; rm.material_override = rmat; rm.position.y = -0.5; rope.add_child(rm); rope.visible = false; add_child(rope)
	# you, seen from outside: dark kit, a helmet, a rifle across the back
	fig = Node3D.new(); fig.rotation_order = EULER_ORDER_YXZ; add_child(fig)
	var fm := _vmat(0.85); var fb := MeshInstance3D.new(); fb.material_override = fm; fig.add_child(fb)
	fb.mesh = merge([[0.46, 0.64, 0.28, 0, 1.28, 0, "2f3a2a"], [0.36, 0.3, 0.12, 0, 1.3, 0.16, "3d4a33"], [0.23, 0.25, 0.24, 0, 1.72, 0.01, "c99a7a"],
		[0.28, 0.16, 0.3, 0, 1.86, 0, "3a4430", null, true], [0.08, 0.08, 0.9, 0.12, 1.3, -0.2, "1d2024", [0.9, 0, 0]],
		[0.16, 0.9, 0.18, -0.11, 0.47, 0, "2a3326"], [0.16, 0.9, 0.18, 0.11, 0.47, 0, "2a3326"], [0.17, 0.1, 0.28, -0.11, 0.04, 0.05, "161616"], [0.17, 0.1, 0.28, 0.11, 0.04, 0.05, "161616"]])
	for sx in [-1.0, 1.0]:
		var a := Node3D.new(); a.position = Vector3(0.3 * sx, 1.52, 0); fig.add_child(a)
		var am := MeshInstance3D.new(); am.material_override = fm; am.mesh = merge([[0.12, 0.6, 0.13, 0, -0.28, 0, "2f3a2a"], [0.1, 0.1, 0.1, 0, -0.6, 0, "2a2a2a"]]); a.add_child(am)
		if sx < 0: arm_l = a
		else: arm_r = a
	heli.visible = false; fig.visible = false

## the black bars, the caption and the rest, in the HUD's layer (under the menus: the result sheet comes up over the fade)
func build_overlay(parent: Control, f_title: Font, f_mono: Font) -> void:
	overlay = Control.new(); overlay.set_anchors_preset(Control.PRESET_FULL_RECT); overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE; overlay.visible = false; parent.add_child(overlay)
	veil = ColorRect.new(); veil.color = Color(0, 0, 0, 0); veil.mouse_filter = Control.MOUSE_FILTER_IGNORE; veil.set_anchors_preset(Control.PRESET_FULL_RECT); veil.visible = false; overlay.add_child(veil)
	for top in [true, false]:
		var r := ColorRect.new(); r.color = Color.BLACK; r.mouse_filter = Control.MOUSE_FILTER_IGNORE; overlay.add_child(r)
		r.anchor_left = 0; r.anchor_right = 1; r.anchor_top = 0.0 if top else 0.89; r.anchor_bottom = 0.11 if top else 1.0
	cap = VBoxContainer.new(); cap.add_theme_constant_override("separation", 4); cap.mouse_filter = Control.MOUSE_FILTER_IGNORE; overlay.add_child(cap)
	cap_title = Label.new(); cap_title.add_theme_font_override("font", f_title); cap_title.add_theme_color_override("font_color", Color("ece6d8"))
	cap_title.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.75)); cap_title.add_theme_constant_override("shadow_offset_y", 2); cap_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; cap.add_child(cap_title)
	cap_sub = Label.new(); cap_sub.add_theme_font_override("font", f_mono); cap_sub.add_theme_font_size_override("font_size", 13); cap_sub.add_theme_color_override("font_color", Color("f2a33a"))
	cap_sub.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9)); cap_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; cap.add_child(cap_sub)
	skip_lbl = Label.new(); skip_lbl.add_theme_font_override("font", f_mono); skip_lbl.add_theme_font_size_override("font_size", 11); skip_lbl.add_theme_color_override("font_color", Color(0.925, 0.902, 0.847, 0.65)); overlay.add_child(skip_lbl)
	card = Label.new(); card.add_theme_font_override("font", f_title); card.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; card.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	card.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7)); card.add_theme_constant_override("shadow_offset_y", 4); card.add_theme_constant_override("shadow_outline_size", 10); card.visible = false; overlay.add_child(card)
	say = Label.new(); say.add_theme_font_override("font", load("res://fonts/ibmplexsanskr_IBMPlexSansKR-SemiBold.ttf")); say.add_theme_color_override("font_color", Color("efe9dc")); say.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9)); say.add_theme_constant_override("outline_size", 4)
	say.visible = false; overlay.add_child(say)
	fade = ColorRect.new(); fade.color = Color(0, 0, 0, 0); fade.mouse_filter = Control.MOUSE_FILTER_IGNORE; fade.set_anchors_preset(Control.PRESET_FULL_RECT); parent.add_child(fade)

## the caption bottom left over the lower bar, the skip line bottom right, the boss's name big at the right; sized from the screen
func _layout() -> void:
	if overlay == null: return
	var s := overlay.size; var bar := s.y * 0.11
	cap_title.add_theme_font_size_override("font_size", int(clampf(s.x * 0.05, 26, 46)))
	cap.position = Vector2(24, 0); cap.size = Vector2(s.x * 0.82, 0); cap.reset_size(); cap.size.x = s.x * 0.82; cap.position.y = s.y - bar - 22 - cap.size.y
	skip_lbl.reset_size(); skip_lbl.position = Vector2(s.x - 16 - skip_lbl.size.x, s.y - s.y * 0.032 - skip_lbl.size.y)
	card.add_theme_font_size_override("font_size", int(clampf(s.x * 0.074, 40, 104)))
	card.size = Vector2(s.x * 0.88, 0); card.reset_size(); card.size.x = s.x * 0.88; card.position = Vector2(s.x - 28 - card.size.x + 46.0 * (1.0 - clampf(card_t / 0.35, 0, 1)), s.y - bar - 20 - card.size.y)
	if say.visible:   # (in the middle of the lower bar; on a small phone moved off the skip line)
		say.add_theme_font_size_override("font_size", int(clampf(minf(s.y * 0.036, s.x * 0.021), 14, 44))); say.reset_size()
		say.position = Vector2(minf((s.x - say.size.x) * 0.5, skip_lbl.position.x - 12.0 - say.size.x), s.y - bar + (bar - say.size.y) * 0.5)

func _show(title: String, sub: String) -> void:
	cap_t = 0.0
	if overlay == null: return
	overlay.visible = true; cap_title.text = title; cap_sub.text = sub; cap_title.visible = title != ""; cap_sub.visible = sub != ""
	skip_lbl.text = "화면을 누르면 건너뜁니다" if touch else "클릭 · Space 키로 건너뛰기"; card.visible = false

func _sub(text: String) -> void:
	if cap_sub != null: cap_sub.text = text; cap_sub.visible = text != ""

## black at once, then it clears (or the other way); the browser game's fade takes 0.7 s
func set_fade(now: float, to: float) -> void:
	fade_to = to
	if fade != null: fade.color.a = now

# ---------------- the helicopter ----------------
func _hover_height(x: float, z: float) -> float:
	# thin things (lamp posts, crane legs) do not count; the rotor clears container stacks, rocks and trees
	var top := 0.0
	for b in Phys.query_near(x - 9, z - 9, x + 9, z + 9):
		if b.maxy < 30.0 and (b.maxx - b.minx) * (b.maxz - b.minz) > 3.0: top = maxf(top, b.maxy)
	return maxf(7.0, top + 4.5)

func _place(px: float, py: float, pz: float, yaw: float, pitch := 0.0, roll := 0.0) -> void:
	heli.position = Vector3(px, py, pz); heli.rotation = Vector3(pitch, yaw, roll)

func _door_world(down := 0.0, reach := 1.05) -> Vector3:   # the open door is on the right side (local -x), just behind the cockpit
	var s := sin(heli.rotation.y); var c := cos(heli.rotation.y)
	return Vector3(heli.position.x - c * reach, heli.position.y + 1.6 - down, heli.position.z + s * reach)

func _approach(t: float, t0: float, t1: float) -> float:
	# in nose-down, a flare, and it settles into the hover between t0 and t1
	var k := ease_(clampf((t - t0) / (t1 - t0), 0, 1)); var lift := 3.5 if world.style.get("indoor", false) else 28.0
	_place(lerpf(C.sx, C.hx, k), lerpf(C.hy + lift, C.hy, k) + sin(clock * 2.1) * 0.15, lerpf(C.sz, C.hz, k), C.yaw, lerpf(0.18, -0.06, k) + ((1.0 - k) * 0.4 if k > 0.85 else 0.0), sin(clock * 1.3) * 0.02)
	return k

func _depart(t: float, t0: float) -> void:
	var k := clampf((t - t0) / 3.0, 0, 1); var kk := k * k; var indoor: bool = world.style.get("indoor", false)
	_place(C.hx + C.fx * kk * 70.0, C.hy + kk * (2.0 if indoor else 26.0) + k * (0.5 if indoor else 3.0), C.hz + C.fz * kk * 70.0, C.yaw, 0.22 * minf(1.0, k * 3.0), 0.0)

func _title(stage: int) -> String: return "스테이지 %s · %s" % [Store.STAGE_TAG[stage], Game.STAGES[stage].name]

func start_intro(stage: int, on_done: Callable) -> void:
	if world.lab != null: _start_lab_intro(stage, on_done); return
	if world.ship != null: _start_ship_intro(stage, on_done); return
	var st: Dictionary = world.start; var hy := _hover_height(st.x, st.z); var yaw: float = st.yaw + PI   # the helicopter faces the way you will face
	var fxv := -sin(float(st.yaw)); var fzv := -cos(float(st.yaw))
	var rx := -cos(yaw); var rz := sin(yaw); var hx: float = st.x - rx * 1.05; var hz: float = st.z - rz * 1.05   # hover so that the door hangs over the start
	C = {"kind": "in", "t": 0.0, "dur": 7.2, "done": on_done, "hx": hx, "hy": hy, "hz": hz, "yaw": yaw, "fx": fxv, "fz": fzv, "sx": hx - fxv * 95.0, "sz": hz - fzv * 95.0, "landed": false}
	heli.visible = true; rope.visible = false; fig.visible = false; beam.visible = not world.style.get("day", false); pool.visible = beam.visible
	_show(_title(stage), Game.STAGES[stage].intro); set_fade(1.0, 0.0)

func start_outro(on_done: Callable) -> void:
	if world.lab != null: _start_lab_outro(on_done); return
	if world.ship != null: _start_ship_outro(on_done); return
	var p := player.pos; var hy := _hover_height(p.x, p.z); var yaw := player.yaw + PI
	var rx := -cos(yaw); var rz := sin(yaw); var hx := p.x - rx * 1.05; var hz := p.z - rz * 1.05
	var fxv := -sin(player.yaw); var fzv := -cos(player.yaw)
	if world.style.get("indoor", false): var dx := -p.x; var dz := 75.0 - p.z; var dl := maxf(0.001, Vector2(dx, dz).length()); fxv = dx / dl; fzv = dz / dl
	# a camera behind you, a little to the side, looking up at the pick-up; kept out of containers and rocks
	var c0 := Vector3(p.x - fxv * 15.0 + fzv * 6.0, p.y + 4.0 + hy * 0.35, p.z - fzv * 15.0 - fxv * 6.0); var up := Vector3(p.x, p.y + 4.0 + hy * 0.35, p.z)
	for k in 10:
		if Phys.collide_at(c0.x, c0.y - 1.5, c0.z, 0.4, 2.0) != null or not Phys.line_of_sight(c0, Vector3(p.x, p.y + 1.2, p.z)): c0 = c0.lerp(up, 0.25)
		else: break
	C = {"kind": "out", "t": 0.0, "dur": 8.6, "done": on_done, "hx": hx, "hy": hy, "hz": hz, "yaw": yaw, "fx": fxv, "fz": fzv, "sx": hx - fxv * 95.0, "sz": hz - fzv * 95.0,
		"px": p.x, "py": p.y, "pz": p.z, "cam": c0, "faded": false}
	heli.visible = true; fig.visible = true; fig.position = p; fig.rotation = Vector3(0, player.yaw + PI, 0); arm_l.rotation = Vector3.ZERO; arm_r.rotation = Vector3.ZERO
	beam.visible = not world.style.get("day", false); pool.visible = beam.visible
	_show("탈출", "스테이지 %s 클리어 · 헬기가 데리러 왔습니다" % Store.STAGE_TAG[game.stage])

# ---------------- the lab ----------------
func _start_lab_intro(stage: int, on_done: Callable) -> void:
	C = {"kind": "lab", "t": 0.0, "dur": 10.6, "done": on_done, "beat": 0}
	heli.visible = false; rope.visible = false; fig.visible = false; pool.visible = false
	_show(_title(stage), Game.STAGES[stage].intro); set_fade(1.0, 0.0)

func _lab_intro(dt: float, t: float) -> void:
	var L: Lab = world.lab; var st: Dictionary = world.start; var H := Lab.HALF; var W: Dictionary = Lab.WIN; var desk := Vector3(0, W.y0 + 1.5, -H - 3.0)
	if t < 2.6:
		var k := ease_(t / 2.6)
		_look_from(Vector3(lerpf(-46.5, -18, k), lerpf(12.5, 10.5, k), lerpf(49.5, 45, k)), Vector3(lerpf(-9, 6, k), 2, -15))
	elif t < 6.4:
		if C.beat == 0: C.beat = 1; L.monkey_press(1.5); Snd.play("cackle", 1.0, desk); _sub("미친 원숭이 박사가 버튼을 누릅니다")
		# right up to his window in the north wall, looking in at him and his console
		var k := ease_((t - 2.6) / 3.8)
		_look_from(Vector3(lerpf(-1.7, -0.9, k), lerpf(W.y0 + 2.6, W.y0 + 2.2, k), lerpf(-H + 4.6, -H + 2.0, k)), Vector3(0.25, W.y0 + 1.3, -H - 3.2))
		if C.beat == 1 and t > 4.1: C.beat = 2; L.press(); Snd.play("press"); Snd.play("siren"); Snd.buzz(80)
		if C.beat == 2 and t > 4.6:
			C.beat = 3; Snd.play("cackle", 1.0, desk)
			_sub("첫 우리가 5초 뒤 열립니다 · 다음 우리는 앞 우리의 동물을 다 잡아야 원숭이 박사가 엽니다" if L.seq else "우리 10개에 카운트다운이 시작됐습니다 · 10초 뒤 첫 우리가 열립니다")
	elif t < 8.9:
		# along the west cages: their boards now count down
		if C.beat == 3: C.beat = 4; Snd.play("alarm"); L.monkey_mode = "cackle"; L.monkey_t = 0.0
		var k := ease_((t - 6.4) / 2.5)
		_look_from(Vector3(-19.5, lerpf(8, 6, k), lerpf(-21, 18, k)), Vector3(-37.5, 4.2, lerpf(-30, 24, k)))
		if randf() < dt * 1.5 and not enemies.list.is_empty():
			var a: Enemies.Foe = enemies.list[randi() % enemies.list.size()]
			if a.animal: Animals.cry(a)
	else:
		var k := ease_(clampf((t - 8.9) / 1.5, 0, 1))
		_look_from(Vector3(st.x, lerpf(6, Player.EYE, k), lerpf(st.z - 8, st.z, k)), Vector3(st.x, lerpf(2, Player.EYE, k), st.z - 30))
		if t >= C.dur: finish()

func _start_lab_outro(on_done: Callable) -> void:
	var H := Lab.HALF
	C = {"kind": "labout", "t": 0.0, "dur": 7.4, "done": on_done, "cam": Vector3(5.5, 2.6, H - 9.5), "rumble": false, "faded": false}
	world.lab.alarm = false; heli.visible = false; fig.visible = true; fig.position = Vector3(0, 0, H - 10.5); fig.rotation = Vector3.ZERO
	_show("탈출", "스테이지 %s 클리어 · 비상 출입문이 열립니다" % Store.STAGE_TAG[game.stage]); Snd.play("siren")

func _lab_outro(_dt: float, t: float) -> void:
	var L: Lab = world.lab; var H := Lab.HALF
	L.door_open = ease_(clampf((t - 0.4) / 2.4, 0, 1))
	if t > 0.4 and not C.rumble: C.rumble = true; Snd.play("quake", 1.0, Vector3(0, 3, H - 1))
	var k := clampf((t - 1.8) / 4.6, 0, 1); var walk := t > 1.8 and k < 1.0
	fig.position = Vector3(0, absf(sin(t * 8.0)) * 0.05 if walk else 0.0, lerpf(H - 10.5, H + 5.0, k)); fig.rotation = Vector3.ZERO
	arm_l.rotation.x = sin(t * 8.0) * 0.5 if walk else 0.0; arm_r.rotation.x = -sin(t * 8.0) * 0.5 if walk else 0.0
	_look_from(C.cam, Vector3(0, 2.2, lerpf(H - 6.0, H + 2.0, ease_(clampf(t / 6.0, 0, 1)))))
	if t > C.dur - 1.1 and not C.faded: C.faded = true; fade_to = 1.0
	if t >= C.dur: finish()

# ---------------- the ship ----------------
func _start_ship_intro(stage: int, on_done: Callable) -> void:
	if world.ship.part != "corr": _start_door_intro(stage, on_done); return
	C = {"kind": "ship", "t": 0.0, "dur": 6.4, "done": on_done, "beat": 0}
	heli.visible = false; rope.visible = false; fig.visible = false; pool.visible = false
	world.ship.door_open = 0.0; world.ship.closing = false
	_show(_title(stage), "도킹 완료 · 에어록 압력을 맞추는 중"); set_fade(1.0, 0.0)

func _ship_intro(_dt: float, t: float) -> void:
	var st: Dictionary = world.start; var S: Ship = world.ship; var dz := Ship.DOOR_Z
	if t < 2.2:
		_look_from(Vector3(st.x + 1.1, 1.72 + sin(t * 1.3) * 0.02, 28.7), Vector3(st.x, 2.1, dz))
		if C.beat == 0 and t > 0.9: C.beat = 1; Snd.play("press"); _sub(Game.STAGES[game.stage].intro)
	elif t < 3.7:
		if C.beat == 1: C.beat = 2; Snd.play("clank", 1.0, Vector3(st.x, 2, dz)); Snd.play("swoosh", 1.0, Vector3(st.x, 2, dz))
		S.door_open = ease_((t - 2.2) / 1.5)
		_look_from(Vector3(st.x + 1.1 - (t - 2.2) * 0.4, 1.72, 28.7 - (t - 2.2) * 0.3), Vector3(st.x, 2.1 + S.door_open, dz - 4.0))
	else:
		var k := ease_(clampf((t - 3.7) / 2.4, 0, 1))
		_look_from(Vector3(lerpf(st.x + 0.5, st.x, k), lerpf(1.72, Player.EYE, k), lerpf(28.2, st.z, k)), Vector3(st.x, lerpf(2.1, Player.EYE, k), st.z - 20.0))
		if t >= C.dur: finish()

## 4-2 and 4-3: you start a few steps from the door of your part (4-2 in the corridor, 4-3 in the passage from the control room):
## the view comes down to you from behind and settles at your eyes, the door ahead with its sign
func _start_door_intro(stage: int, on_done: Callable) -> void:
	C = {"kind": "shipdoor", "t": 0.0, "dur": 3.8, "done": on_done, "beat": 0}
	heli.visible = false; rope.visible = false; fig.visible = false; pool.visible = false
	_show(_title(stage), Game.STAGES[stage].intro); set_fade(1.0, 0.0)

func _door_intro(_dt: float, t: float) -> void:
	var st: Dictionary = world.start; var fx := -sin(float(st.yaw)); var fz := -cos(float(st.yaw)); var k := ease_(clampf(t / C.dur, 0, 1))
	var back := lerpf(16.0, 0.0, k)
	_look_from(Vector3(st.x - fx * back, lerpf(4.4, Player.EYE, k), st.z - fz * back), Vector3(st.x + fx * 20.0, lerpf(2.6, Player.EYE, k), st.z + fz * 20.0))
	if C.beat == 0 and t > 1.4: C.beat = 1; Snd.play("press")
	if t >= C.dur: finish()

func _start_ship_outro(on_done: Callable) -> void:
	if world.ship.part == "corr": _start_bee_door(on_done); return
	if world.ship.part == "bridge": _start_left_door(on_done); return
	var st: Dictionary = Ship.START   # (4-3: out through the airlock)
	C = {"kind": "shipout", "t": 0.0, "dur": 7.0, "done": on_done, "cam": Vector3(st.x + 1.5, 2.6, 15.2), "hiss": false, "faded": false}
	heli.visible = false; fig.visible = true; fig.position = Vector3(st.x, 0, 18.5); fig.rotation = Vector3.ZERO
	_show("탈출", "스테이지 %s 클리어 · 에어록으로 빠져나갑니다" % Store.STAGE_TAG[game.stage]); Snd.play("press")

func _ship_outro(_dt: float, t: float) -> void:
	var st: Dictionary = Ship.START; var S: Ship = world.ship
	S.door_open = ease_(clampf((t - 0.3) / 1.6, 0, 1)) if t < 5.2 else ease_(clampf(1.0 - (t - 5.2) / 1.2, 0, 1))
	if t > 0.3 and not C.hiss: C.hiss = true; Snd.play("swoosh", 1.0, Vector3(st.x, 2, Ship.DOOR_Z))
	var k := clampf((t - 1.2) / 3.8, 0, 1); var walk := t > 1.2 and k < 1.0
	fig.position = Vector3(st.x, absf(sin(t * 8.0)) * 0.05 if walk else 0.0, lerpf(18.5, 28.0, k)); fig.rotation = Vector3.ZERO
	arm_l.rotation.x = sin(t * 8.0) * 0.5 if walk else 0.0; arm_r.rotation.x = -sin(t * 8.0) * 0.5 if walk else 0.0
	if k >= 1.0: fig.visible = false
	_look_from(C.cam, Vector3(st.x, 1.8, lerpf(21, 26, ease_(clampf(t / 6.0, 0, 1)))))
	if t > C.dur - 1.1 and not C.faded: C.faded = true; fade_to = 1.0
	if t >= C.dur: finish()

## a second and a half just inside a sealed door: the drone hangs in the middle doing what it does, turns to look at you at the end,
## and its name stands big in the bottom right (yellow for the bee, green for the boss); the camera drifts a little way in. 4-3's
## 응애 (1.39.0): longer, looking down into the pit at its giant robot as it turns to the door and rears up
func start_boss_intro(D: Dictionary, e: Enemies.Foe, on_done: Callable) -> void:
	var dm := Ship.door_mid(D) + Ship.door_in(D) * 2.0; var cam0 := Vector3(dm.x, 2.6, dm.y); var at := e.pos
	var mite := e.type == "mite"   # (4-3's 응애: its giant robot down in the pit rears up, its eyes flaring, for longer)
	if mite: at = e.pos + Vector3(0, MiteArt.BODY_Y + 1.0, 0)
	C = {"kind": "boss", "t": 0.0, "dur": 2.6 if mite else 1.5, "done": on_done, "D": D, "e": e, "cam0": cam0, "cam1": cam0.lerp(at, minf(0.4, 9.0 / maxf(1.0, cam0.distance_to(at)))), "base": at, "yaw0": e.yaw,
		"bar": e.bar.visible}   # (its health bar is out of the picture while it is shown, and back as it was after, watched or skipped)
	if mite: C.cam1 = cam0.lerp(at, 0.18) + Vector3(0, 1.5, 0); Snd.play("mite_roar")
	heli.visible = false; rope.visible = false; fig.visible = false; pool.visible = false
	e.g.visible = true; e.bar.visible = false
	if e.is_far: enemies.set_far(e, false)   # (it may still be drawn baked as far away)
	_show("", "")
	if card != null:
		card.text = str(D.title); card.add_theme_color_override("font_color", Color("ffd23a") if D.tone == "bee" else Color("36ff7a")); card.visible = true
	card_t = 0.0; Snd.play("alarm")

func _boss_intro(dt: float, t: float) -> void:
	var e: Enemies.Foe = C.e; var k := ease_(clampf(t / C.dur, 0, 1)); var b: Vector3 = C.base
	if e.type == "mite":   # the robot turning to the door and rearing up, its six eyes flaring
		enemies.robots._mite().intro(e, dt, t, cam.global_position); e.g.position = e.pos; e.g.rotation.y = e.yaw
		var cpm: Vector3 = (C.cam0 as Vector3).lerp(C.cam1, k); _look_from(cpm, b + Vector3(0, sin(t * 1.4) * 0.3, 0))
		if t >= C.dur: finish()
		return
	e.pos = Vector3(b.x + sin(t * 2.2) * 0.5, b.y + sin(t * 3.4) * 0.3, b.z + cos(t * 1.7) * 0.4)
	var face := atan2(cam.global_position.x - e.pos.x, cam.global_position.z - e.pos.z); var dy: float = face - C.yaw0; dy = atan2(sin(dy), cos(dy))
	e.yaw = C.yaw0 + dy * ease_(clampf((t - 0.5) / 0.8, 0, 1)); e.g.position = e.pos; e.g.rotation.y = e.yaw
	if e.k.has("shells"): e.g.rotation.z = sin(t * 2.0) * 0.05
	if e.type == "gdrone": _bee_beat(e, dt, k)   # the queen beating her wings, proud as she turns to you
	var cp: Vector3 = (C.cam0 as Vector3).lerp(C.cam1, k); cp.y += sin(t * 9.0) * 0.01
	_look_from(cp, e.pos)
	if t >= C.dur: finish()

## the queen bee's wings beating; her look from calm to proud, her eyes on you and lighting up, as she turns to you (k past 0.6)
func _bee_beat(e: Enemies.Foe, dt: float, k: float) -> void:
	e.k.spin = float(e.k.get("spin", 0.0)) + dt
	if e.art is QueenArt.Rig: e.art.mood = k; e.art.sync(dt, cam.global_transform); e.art.mood = -1.0   # (her own rig since 1.102.0)

## 4-1 cleared (the owner's wish, 1.27.0): from down the corridor, the control room's door at its end slides open, and the gold
## bee comes up out of it to the doorway, wings beating, turns its eyes on you as they light up; its name stands big in the bottom
## right (as at the sealed doors), the line under it says where you meet it; then black. It is only shown: put on board for the
## look, it neither moves of itself nor counts. Skipped, it ends the same: the door open, the bee in the doorway, black
const BEE_DOOR_T := 7.6
func _start_bee_door(on_done: Callable) -> void:
	var D: Dictionary = world.ship.doors[0]; var zc: float = (D.z0 + D.z1) / 2.0; var into: float = D.inward; var b0: Vector3 = Ship.BEE_41
	var e := enemies.spawn("gdrone", b0.x, b0.z, {"y": b0.y, "scale": 1.25, "yaw": -PI / 2.0 * into})
	e.no_pay = true; e.sealed = true; e.bar.visible = false
	C = {"kind": "beedoor", "t": 0.0, "dur": BEE_DOOR_T, "done": on_done, "D": D, "e": e, "zc": zc, "beat": 0, "faded": false,
		"cam0": Vector3(D.x - into * 14.0, 1.9, zc - 1.0), "cam1": Vector3(D.x - into * 9.0, 2.2, zc - 0.3), "b0": b0, "b1": Vector3(D.x + into * 2.8, 3.2, zc)}
	heli.visible = false; rope.visible = false; fig.visible = false; pool.visible = false
	_show("스테이지 %s 클리어" % Store.STAGE_TAG[game.stage], "복도 끝 운전실 문이 열립니다"); Snd.play("press")

func _bee_door(dt: float, t: float) -> void:
	var D: Dictionary = C.D; var e: Enemies.Foe = C.e; var zc: float = C.zc
	if C.beat == 0 and t > 0.4: C.beat = 1; Snd.play("clank", 1.0, Vector3(D.x, 2, zc)); Snd.play("swoosh", 1.0, Vector3(D.x, 2, zc))
	_bee_at(C, t, ease_(clampf((t - 0.6) / 1.8, 0, 1)), ease_(clampf((t - 1.5) / 2.8, 0, 1)), dt)
	if C.beat == 1 and t > 3.4:   # in the doorway, looking at you: its name
		C.beat = 2; Snd.play("alarm"); _show("", "")
		if card != null: card.text = str(D.title); card.add_theme_color_override("font_color", Color("ffd23a")); card.visible = true
		card_t = 0.0
	var cp: Vector3 = (C.cam0 as Vector3).lerp(C.cam1, ease_(clampf(t / 6.2, 0, 1))); cp.y += sin(t * 9.0) * 0.008
	_look_from(cp, Vector3(D.x, 3.0, zc).lerp(e.pos, ease_(clampf((t - 1.2) / 1.6, 0, 1))))
	if t > C.dur - 1.2 and not C.faded: C.faded = true; fade_to = 1.0
	if t >= C.dur: finish()

## the door open by d (0 shut, 1 all the way), the bee come out by k from where it hung to the doorway, bobbing, turned to the camera
func _bee_at(S: Dictionary, t: float, d: float, k: float, dt: float) -> void:
	var D: Dictionary = S.D; var e: Enemies.Foe = S.e
	D.open = d; world.ship._slide(D)
	var b: Vector3 = (S.b0 as Vector3).lerp(S.b1, k); e.pos = Vector3(b.x, b.y + sin(t * 3.4) * 0.22, b.z + sin(t * 1.9) * 0.35)
	var look := atan2(cam.global_position.x - e.pos.x, cam.global_position.z - e.pos.z); var out := -PI / 2.0 * float(D.inward); var dy := look - out; dy = atan2(sin(dy), cos(dy))
	e.yaw = out + dy * ease_(clampf((k - 0.55) / 0.45, 0, 1)); e.g.position = e.pos; e.g.rotation.y = e.yaw; e.g.rotation.z = sin(t * 2.6) * 0.06
	_bee_beat(e, dt, ease_(clampf((t - 2.2) / 2.0, 0, 1)))

## 4-2 cleared (the owner's wish, 1.37.0): from the control room, the door in its left wall under its left stair (1.57.0; until then
## by the one you came in at) slides open on the passage north, lit, the main hall's door at its end under its sign; the view draws up
## to the doorway; then black. Skipped, it ends the same: the door open (and so it stays: 4-3 starts beyond it)
const LEFT_DOOR_T := 7.0
func _start_left_door(on_done: Callable) -> void:
	var D: Dictionary = {}
	for d: Dictionary in world.ship.doors:
		if d.get("left", false): D = d
	var m := Ship.door_mid(D); var out := -Ship.door_in(D)
	C = {"kind": "leftdoor", "t": 0.0, "dur": LEFT_DOOR_T, "done": on_done, "D": D, "beat": 0, "faded": false, "far": Vector3(m.x, 2.4, m.y - 16.0),
		"cam0": Vector3(m.x + 1.6, 2.5, m.y + out.y * 13.0), "cam1": Vector3(m.x + 0.3, 2.0, m.y + out.y * 5.5), "door": Vector3(m.x, minf(3.0, float(D.h) * 0.6), m.y)}
	heli.visible = false; rope.visible = false; fig.visible = false; pool.visible = false
	_show("스테이지 %s 클리어" % Store.STAGE_TAG[game.stage], "운전실 왼쪽 계단 아래 문이 열립니다"); Snd.play("press")

func _left_door(_dt: float, t: float) -> void:
	var D: Dictionary = C.D
	if C.beat == 0 and t > 0.6: C.beat = 1; Snd.play("clank", 1.0, C.door); Snd.play("swoosh", 1.0, C.door)
	if C.beat == 1 and t > 3.0: C.beat = 2; _sub("메인홀로 가는 길이 열렸습니다 · 통로 끝 메인홀은 스테이지 4-3")
	D.open = ease_(clampf((t - 0.7) / 1.9, 0, 1)); world.ship._slide(D)
	var cp: Vector3 = (C.cam0 as Vector3).lerp(C.cam1, ease_(clampf((t - 1.4) / 4.4, 0, 1))); cp.y += sin(t * 9.0) * 0.008
	_look_from(cp, (C.door as Vector3).lerp(C.far, ease_(clampf((t - 1.6) / 2.4, 0, 1))))
	if t > C.dur - 1.2 and not C.faded: C.faded = true; fade_to = 1.0
	if t >= C.dur: finish()

# ---------------- stage 6's way in (6-A, and 6-B alone) and its lords waking ----------------
## a few shots over the place before the fight, each its own slow drift (from0 to from1, looking from at0 to at1), a cut between
## two a dip into black; the last comes down to your eyes where you stand. The stage's name over all of it, each shot's line under
func start_tour(stage: int, shots: Array, on_done: Callable) -> void:
	var d := 0.0
	for s: Dictionary in shots: d += float(s.dur)
	C = {"kind": "tour", "t": 0.0, "dur": d, "done": on_done, "shots": shots, "i": -1}
	heli.visible = false; rope.visible = false; fig.visible = false; pool.visible = false
	_show(_title(stage), str(shots[0].get("sub", ""))); set_fade(1.0, 0.0)

func _tour(_dt: float, t: float) -> void:
	var shots: Array = C.shots; var t0 := 0.0; var i := 0
	while i < shots.size() - 1 and t >= t0 + float(shots[i].dur): t0 += float(shots[i].dur); i += 1
	var s: Dictionary = shots[i]
	if i != int(C.i):
		if int(C.i) >= 0: set_fade(0.7, 0.0); _sub(str(s.get("sub", "")))
		C.i = i
	var k := ease_(clampf((t - t0) / float(s.dur), 0, 1))
	_look_from((s.from0 as Vector3).lerp(s.from1, k), (s.at0 as Vector3).lerp(s.at1, k))
	if world.rampart != null: world.rampart.horde.sway(_dt, cam.global_transform)   # (2-1: those who wait, seen from where the camera is)
	if world.ruins != null: world.ruins.scene(_dt, cam.global_transform)   # (2-2: the storm, the heap of them breathing)
	if t >= C.dur: finish()

## the last shot of a tour: from behind you and above, down to your eyes, looking the way you face. Where that would come
## through a wall or a roof (6-B's foundry is a tunnel), it comes lower and nearer: the first of those with nothing in the way
func _home(dur: float, back: float, up: float, sub: String) -> Dictionary:
	var eye := player.pos + Vector3(0, player.eye, 0); var fw := Vector3(-sin(player.yaw), 0, -cos(player.yaw)); var ahead := eye + fw * 20.0
	var from := eye; var lift := 0.0
	for q: Vector2 in [Vector2(back, up), Vector2(back, up * 0.3), Vector2(back * 0.6, up * 0.2), Vector2(back * 0.35, 0.5)]:
		var p := eye - fw * q.x + Vector3(0, q.y, 0)
		if Phys.line_of_sight(p, eye) and Phys.collide_at(p.x, p.y - 0.3, p.z, 0.3, 0.6) == null: from = p; lift = q.y; break
	return {"dur": dur, "from0": from, "from1": eye, "at0": ahead + Vector3(0, -lift * 0.5, 0), "at1": ahead, "sub": sub}

## 6-A: from the camp over the broken gate; along the chain bridge over the chasm to the tower; up past the tower's top to
## the sky altar; and back to the party at the camp
func road_shots() -> Array:
	var T := DemonRoad.TC; var A := DemonRoad.AC
	return [
		{"dur": 3.0, "from0": Vector3(-160.0, 9.0, 21.0), "from1": Vector3(-148.0, 10.0, 17.0), "at0": Vector3(-96.0, 3.0, 3.0), "at1": Vector3(-88.0, 3.0, 0.0), "sub": "숲속 캠프 너머 무너진 외성문 · 잔해 뒤에 악마 경비병이 기다립니다"},
		{"dur": 3.0, "from0": Vector3(DemonRoad.CLIFF, 11.0, -22.0), "from1": Vector3(DemonRoad.CLIFF + 20.0, 12.0, -19.0), "at0": Vector3(40.0, 4.0, 0.0), "at1": Vector3(T.x, 14.0, T.y), "sub": "용암 칼데라 위의 사슬 다리 · 기둥 위의 저격병과 다리 끝의 용암 거수"},
		{"dur": 3.2, "from0": Vector3(T.x - 24.0, 44.0, T.y - 17.0), "from1": Vector3(T.x + 12.0, 42.0, T.y - 15.0), "at0": Vector3(T.x, DemonRoad.T_TOP + 2.0, T.y), "at1": Vector3(A.x - 2.0, DemonRoad.A_Y + 1.0, A.y), "sub": "탑의 나선 계단에는 사슬 집행관 카르녹 · 꼭대기 너머 하늘 제단에는 심연의 대군주 바알"},
		_home(2.2, 7.0, 3.0, "네 종족의 파티가 함께 오릅니다")]

## 6-B alone: the caldera from high over its rim; the Inquisitor on the north gallery, looking down; down to the west foundry
## where you stand
func caldera_shots() -> Array:
	var b: Vector3 = game.boss.pos if game != null and game.boss != null else Caldera.at_deg(270.0, 50.5, Caldera.GAL_Y)
	return [
		{"dur": 3.2, "from0": Caldera.at_deg(50.0, 40.0, 25.0), "from1": Caldera.at_deg(95.0, 38.0, 23.0), "at0": Vector3(0.0, 5.0, 0.0), "at1": Vector3(0.0, 7.0, -8.0), "sub": "끓는 용암 위 세 층의 칼데라 · 가운데에 쇠사슬에 매달린 혈월의 심연 제단"},
		{"dur": 2.8, "from0": b + Vector3(-5.0, 3.2, 13.0), "from1": b + Vector3(-2.5, 2.4, 9.0), "at0": b + Vector3(0.0, 1.8, 0.0), "at1": b + Vector3(0.0, 1.6, 0.0), "sub": "북쪽 감시 회랑에서 심연의 고문관이 내려다봅니다"},
		_home(2.4, 8.0, 5.0, "악마를 모두 쓰러뜨리세요")]

## 2-1 (1.102.0): over the heads of those who wait across the field, to the wall; along the wall's foot, how high it is; and
## down to where you stand on it
func wall_shots() -> Array:
	return [
		{"dur": 3.4, "from0": Vector3(-15.0, 6.4, -119.0), "from1": Vector3(-8.0, 4.6, -113.5), "at0": Vector3(-6.0, 1.2, -96.0), "at1": Vector3(2.0, 3.6, -40.0), "sub": "들판 건너편에 좀비 %d마리" % Horde.COUNT},
		{"dur": 3.0, "from0": Vector3(-35.0, 1.5, -8.5), "from1": Vector3(-25.0, 1.9, -7.0), "at0": Vector3(-8.0, 3.4, -0.4), "at1": Vector3(4.0, 3.8, -0.2), "sub": "높이 5m 콘크리트 방벽 · 서로를 밟고 쌓아 올라옵니다"},
		_home(2.6, 9.0, 4.0, "벽 위에서 막으세요 · 물리면 5초 안에 해독약을 맞아야 합니다")]

## 2-N (1.107.0): the first wave out at dusk; the guns up on the wall; the yard behind it, its nests and its twin guns before
## the three gates; and down to you. how: what takes hold of a gun here ("E 키로")
func endless_shots(how: String) -> Array:
	return [
		{"dur": 3.0, "from0": Vector3(13.0, 6.0, -119.0), "from1": Vector3(7.0, 4.4, -113.5), "at0": Vector3(6.0, 1.2, -96.0), "at1": Vector3(0.0, 3.6, -40.0), "sub": "웨이브마다 더 많은 좀비가 끝없이 몰려옵니다"},
		{"dur": 3.0, "from0": Vector3(-23.6, 7.0, 4.4), "from1": Vector3(-21.6, 6.5, 2.7), "at0": Vector3(-17.0, 5.2, -3.4), "at1": Vector3(-14.0, 5.0, -4.6), "sub": "방벽 위와 양쪽 초소에 고정 기관총 다섯 자루 · 가까이에서 %s 잡습니다" % how},
		{"dur": 3.4, "from0": Vector3(-7.5, 3.4, 26.5), "from1": Vector3(-3.4, 2.5, 24.4), "at0": Vector3(2.0, 0.9, 13.0), "at1": Vector3(3.4, 1.3, 8.0), "sub": "마당에는 쌍열 포대와 엎드려 쏘는 진지 세 곳 · 관문이 부서지면 여기서 막습니다"},
		_home(2.6, 9.0, 4.0, "벽 안에 살아 있는 좀비가 %d마리가 되면 끝 · 몇 웨이브까지 버틸 수 있을까요?" % Endless.INSIDE)]

## 2-2 (1.102.0): over the dead city in its storm; low along the avenue to the hill that lies across it, which is them, and
## breathes; and back to you at the army's last line
## stage 8-1 (1.117.0): the palace from high over the square down to the gate, the two statues, his hall
func palace_shots() -> Array:
	return [
		{"dur": 4.2, "from0": Vector3(-250.0, 150.0, 330.0), "from1": Vector3(-150.0, 90.0, 335.0), "at0": Vector3(0.0, 330.0, -120.0), "at1": Vector3(0.0, 250.0, -100.0), "sub": "평양 주석궁 · 땅에서 붉은 별 끝까지 700 m"},
		{"dur": 3.8, "from0": Vector3(-6.0, 4.0, 178.0), "from1": Vector3(6.0, 7.0, 170.0), "at0": Vector3(-20.0, 21.0, 125.0), "at1": Vector3(20.0, 22.0, 125.0), "sub": "광장에는 김일성과 김정은의 동상이 서 있습니다"},
		{"dur": 4.2, "from0": Vector3(9.0, 15.0, -86.0), "from1": Vector3(2.0, 14.6, -128.0), "at0": Vector3(0.0, 22.0, -145.0), "at1": Vector3(0.0, 15.2, -142.0), "sub": "옥좌의 방 · 김정은이 쓰러지면 전쟁이 끝납니다"},
		_home(2.6, 7.0, 2.6, "호위병을 뚫고 옥좌의 방으로 가세요")]

func ruins_shots() -> Array:
	return [
		{"dur": 3.2, "from0": Vector3(24.0, 25.0, 47.0), "from1": Vector3(15.0, 18.0, 41.0), "at0": Vector3(-8.0, 5.0, -10.0), "at1": Vector3(-3.0, 3.5, -3.0), "sub": "폭풍 속의 폐허 도시 · 큰길 한가운데에 언덕이 하나 솟아 있습니다"},
		{"dur": 3.6, "from0": Vector3(-6.4, 0.9, 20.5), "from1": Vector3(-3.4, 1.5, 11.4), "at0": Vector3(0.4, 3.0, 2.0), "at1": Vector3(0.2, 2.7, 3.0), "sub": "언덕이 아닙니다 · 좀비 수백 마리가 한 덩어리로 뭉쳐 숨을 쉽니다"},
		_home(2.6, 7.0, 2.6, "쏘거나 다가가면 깨어납니다 · 주변 좀비를 잡아먹으면 체력을 되찾습니다")]

## 8-1 won (1.117.0): the parade in Pyongyang, its way from low beside it, and the whole land from north to south
func conquest_shots() -> Array:
	return [
		{"dur": 4.4, "from0": Vector3(-84.0, 6.0, -131.0), "from1": Vector3(-88.0, 4.0, -135.0), "at0": Vector3(-95.4, 0.8, -147.0), "at1": Vector3(-95.4, 0.8, -146.0), "sub": "김정은이 죽고 북한이 항복했습니다"},
		{"dur": 4.2, "from0": Vector3(-89.6, 1.5, -137.6), "from1": Vector3(-89.4, 1.3, -141.0), "at0": Vector3(-91.4, 0.5, -146.0), "at1": Vector3(-91.4, 0.5, -149.0), "sub": "평양에 태극기가 올랐습니다"},
		{"dur": 5.6, "from0": Vector3(-60.0, 45.0, -70.0), "from1": Vector3(20.0, 175.0, 40.0), "at0": Vector3(-70.0, 0.0, -160.0), "at1": Vector3(-55.0, 0.0, -125.0), "sub": "북한의 모든 국토를 점령했습니다"}]

## a lord of stage 6 waking: a short look at him from between you and him, his name big at the bottom right; the fight holds
## still meanwhile, as at the ship's sealed doors
const CARD_T := 2.2
func start_card(title: String, col: Color, at: Vector3, from: Vector3, on_done: Callable) -> void:
	C = {"kind": "card", "t": 0.0, "dur": CARD_T, "done": on_done, "at": at, "from0": from, "from1": from.lerp(at, 0.14)}
	heli.visible = false; rope.visible = false; fig.visible = false; pool.visible = false
	_show("", "")
	if card != null: card.text = title; card.add_theme_color_override("font_color", col); card.visible = true
	card_t = 0.0

func _card(_dt: float, t: float) -> void:
	if world.ruins != null: C.at = world.ruins.scene(_dt, cam.global_transform)   # (2-2's giant goes on roaring under his name, and the street shakes)
	var cp: Vector3 = (C.from0 as Vector3).lerp(C.from1, ease_(clampf(t / C.dur, 0, 1))); cp.y += sin(t * 9.0) * 0.01
	if world.ruins != null: cp += Vector3(sin(t * 53.0), sin(t * 61.0 + 1.0), sin(t * 47.0 + 2.0)) * 0.035
	_look_from(cp, C.at)
	if t >= C.dur: finish()

func _look_from(from: Vector3, to: Vector3) -> void:
	cam.global_position = from
	if from.distance_to(to) > 0.001: cam.look_at(to, Vector3.UP)

# ---------------- the giant of lightning (5-2) ----------------
## (1.102.0, the owner's) stage 5-2 opens with a film (GiantFilm: a city broken, a room of toys left in a mess, and he in a rage): drawn
## where the stage is, the stage itself out of sight meanwhile. Its first frame builds it, under the black: a sortie skipped at once
## (the tests') builds nothing. What it says stands in the lower bar for as long as it takes to read; his name as he roars at you
const GIANT_NAME := "전격의 거인"; const GIANT_COL := Color("bfe4ff")
func start_giant(on_done: Callable) -> void:
	C = {"kind": "giant", "t": 0.0, "dur": GiantFilm.length(), "done": on_done, "hid": []}
	heli.visible = false; rope.visible = false; fig.visible = false; pool.visible = false
	_show("", ""); set_fade(0.0, 0.0); say_t = 99.0
	if veil != null: veil.color = Color.BLACK; veil.visible = true; say.text = ""; say.visible = true

func _giant(dt: float) -> void:
	if film == null:
		for n: Node3D in [world.group, world.dome, enemies, game.loot, game.proj]:
			if n != null and n.visible: n.visible = false; (C.hid as Array).push_back(n)
		film = GiantFilm.new(); film.phone = touch; film.flash_k = 0.4 if bool(Store.settings.get("flashLess", false)) else 1.0; film.shake_k = player.shake_k * player.calm_k
		get_parent().add_child(film); film.begin(cam, world.env, world.moon, world.fill)   # (beside this, not under it: what is under it casts the moon's shadow its own way, World._flush_fresh)
	var over := film.step(dt)
	_film_screen(dt, film.black, film.white, film.line)
	if veil != null and film.card and not card.visible: card.text = GIANT_NAME; card.add_theme_color_override("font_color", GIANT_COL); card.visible = true; card_t = 0.0
	if over: finish()
## what a film has over its picture: how black, how white, and what is said
func _film_screen(dt: float, black: float, white: float, line: String) -> void:
	if veil == null: return
	veil.color = Color(0, 0, 0, black) if black > 0.0 else Color(1.0, 0.97, 0.90, white)
	if line != str(C.get("line", "")):
		C.line = line; say_t = 0.0
		if line != "": say.text = line; C.long = say_long(line)
	say_t += dt; var on := clampf(say_t / 0.35, 0.0, 1.0) * clampf((float(C.get("long", 0.0)) - say_t) / 0.35, 0.0, 1.0)
	say.modulate.a = on if line != "" else maxf(say.modulate.a - dt / 0.15, 0.0)
## how long a line stands: long enough to be read twice over by most
static func say_long(line: String) -> float: return maxf(2.8, 1.2 + line.length() * 0.115)
## 1-3's boss saying his words before the duel (1.107.0, DuelOpen)
var duel: DuelOpen = null
func start_duel(on_done: Callable) -> void: C = {"kind": "duel", "t": 0.0, "dur": DuelOpen.LONG, "done": on_done}; duel = DuelOpen.new(self, game.duel)
## the film put away and the stage back in sight (over, skipped, or left for the menu)
func end_film() -> void:
	if veil != null: veil.visible = false; say.visible = false
	for n in C.get("hid", []): if is_instance_valid(n): (n as Node3D).visible = true
	if film != null: film.end(); film = null
	if final_film != null: final_film.end(); final_film = null
	if field_film != null: field_film.end(); field_film = null

# ---------------- the first morning of the war (최종장1) ----------------
## (1.110.0, the owner's) half a minute before the fight at the Vulcan (FinalFilm), in the stage itself. Its first frames make what is its
## own, under the black: a sortie skipped at once makes nothing. The stage's name stands over its first shot
func start_final(on_done: Callable) -> void:
	C = {"kind": "final", "t": 0.0, "dur": FinalFilm.length(), "done": on_done}
	heli.visible = false; rope.visible = false; fig.visible = false; pool.visible = false
	_show(_title(game.stage), FinalFilm.SUB); set_fade(0.0, 0.0); say_t = 99.0
	if veil != null: veil.color = Color.BLACK; veil.visible = true; say.text = ""; say.visible = true
func _final(dt: float) -> void:
	if final_film == null:
		final_film = FinalFilm.new(); final_film.phone = touch; final_film.flash_k = 0.4 if bool(Store.settings.get("flashLess", false)) else 1.0; final_film.shake_k = player.shake_k * player.calm_k
		get_parent().add_child(final_film); final_film.begin(world.airbase, cam, player)
		if veil != null: veil.add_child(final_film.lens)
	var over := final_film.step(dt); _film_screen(dt, final_film.black, final_film.white, final_film.line)
	if final_film.shot > 0 and cap_title != null and cap_title.visible: _show("", "")
	if over: finish()
## 최종장2's two (FieldFilm): how the paratroopers came down on the base and you left your seat; and, once it is won, the flag over it
func start_field(which: String, on_done: Callable) -> void:
	C = {"kind": "field", "t": 0.0, "dur": FieldFilm.length(which), "done": on_done, "which": which}
	heli.visible = false; rope.visible = false; fig.visible = false; pool.visible = false
	var T: Array = [_title(game.stage), FieldFilm.SUB] if which == "open" else FieldFilm.WON; _show(T[0], T[1]); set_fade(0.0, 0.0); say_t = 99.0
	if veil != null: veil.color = Color.BLACK; veil.visible = true; say.text = ""; say.visible = true
func _field(dt: float) -> void:
	if field_film == null:
		field_film = FieldFilm.new(); field_film.phone = touch; field_film.flash_k = 0.4 if bool(Store.settings.get("flashLess", false)) else 1.0; field_film.shake_k = player.shake_k * player.calm_k
		get_parent().add_child(field_film); field_film.begin(str(C.which), game, cam)
	var over := field_film.step(dt); _film_screen(dt, field_film.black, field_film.white, field_film.line)
	if field_film.shot > 0 and cap_title != null and cap_title.visible: _show("", "")
	if over: finish()

## a press while a scene is on: it is skipped. (The film's first moments, black while it is built, take none: the press that sent you out,
## made twice, would skip it unseen)
func press() -> void:
	if kind() in ["giant", "duel", "final", "field"] and float(C.t) < 0.7: return
	skip()

# ---------------- every frame, and the end ----------------
func update(dt: float) -> void:
	if C.is_empty(): return
	clock += dt; C.t = float(C.t) + dt; var t: float = C.t
	_overlay(dt)
	match str(C.kind):
		"boss": _boss_intro(dt, t); return
		"lab": _lab_intro(dt, t); if not C.is_empty(): enemies.update(dt, clock)
		"labout": _lab_outro(dt, t)
		"ship": _ship_intro(dt, t)
		"shipdoor": _door_intro(dt, t)
		"shipout": _ship_outro(dt, t)
		"beedoor": _bee_door(dt, t)
		"leftdoor": _left_door(dt, t)
		"tour": _tour(dt, t)
		"card": _card(dt, t)
		"giant": _giant(dt)
		"duel": if duel.step(dt, t): finish()
		"final": _final(dt)
		"field": _field(dt)
		"in": _heli_in(dt, t)
		"out": _heli_out(dt, t)
	if not C.is_empty() and (C.kind == "in" or C.kind == "out"): _wash(dt)

func _heli_in(dt: float, t: float) -> void:
	rotor.rotation.y += dt * 26.0; tail.rotation.x += dt * 40.0
	var st: Dictionary = world.start
	if t < 3.6:
		_approach(t, 0, 3.4)
		# sitting in the open door with your legs out: the ground slides by below
		var p := _door_world(0.15, 1.4); p.y += sin(clock * 9.0) * 0.02
		var s := sin(heli.rotation.y); var c := cos(heli.rotation.y)
		_look_from(p, Vector3(p.x - c * 9.0 + C.fx * 14.0, 0, p.z + s * 9.0 + C.fz * 14.0))
	elif t < 5.4:
		_approach(4, 0, 3.4)
		# down the rope beside the helicopter
		var k := ease_((t - 3.6) / 1.8); var d := _door_world(0.1)
		rope.visible = true; rope.position = d; rope.scale = Vector3(1, maxf(0.01, d.y), 1)
		_look_from(Vector3(lerpf(d.x, st.x, k), lerpf(d.y, Player.EYE, k), lerpf(d.z, st.z, k)), Vector3(st.x + C.fx * 10.0, lerpf(0, Player.EYE, k), st.z + C.fz * 10.0))
		if k > 0.98 and not C.landed: C.landed = true; Snd.play("land")
	else:
		rope.visible = false; _depart(t, 5.4)
		# on the ground: watch it pull away, then settle into the playing view
		var k := ease_(clampf((t - 6.2) / 1.0, 0, 1))
		_look_from(Vector3(st.x, Player.EYE, st.z), heli.position.lerp(Vector3(st.x + C.fx * 20.0, Player.EYE, st.z + C.fz * 20.0), k))
		if t >= C.dur: finish()

func _heli_out(dt: float, t: float) -> void:
	rotor.rotation.y += dt * 26.0; tail.rotation.x += dt * 40.0
	if t < 3.6: _approach(t, 0, 3.4)
	elif t < 6.2:
		_approach(4, 0, 3.4)
		# the rope ladder drops and you climb up into the door
		var d := _door_world(0.0); rope.visible = true; rope.position = d; rope.scale = Vector3(1, maxf(0.1, d.y - C.py), 1)
		var k := ease_(clampf((t - 3.9) / 2.1, 0, 1))
		fig.position = Vector3(lerpf(C.px, d.x, k), lerpf(C.py, d.y - 1.7, k), lerpf(C.pz, d.z, k))
		var climb := sin(t * 9.0) * (1.0 if (k > 0.0 and k < 1.0) else 0.0)
		arm_l.rotation.x = -2.6 + climb * 0.5; arm_r.rotation.x = -2.6 - climb * 0.5
		if k >= 1.0: fig.visible = false
	else:
		rope.visible = false; fig.visible = false; _depart(t, 6.2)
		if t > C.dur - 1.1 and not C.faded: C.faded = true; fade_to = 1.0
		if t >= C.dur: finish(); return
	# frame you and the hovering helicopter together; follow it once you are aboard
	var want: Vector3 = (fig.position + Vector3(0, 1, 0)).lerp(heli.position, 0.38) if fig.visible else heli.position
	C.look = want if not C.has("look") else (C.look as Vector3).lerp(want, 1.0 - exp(-dt * 4.0))
	_look_from(C.cam, C.look)

## the downwash kicking up dust, the searchlight's pool on the ground, the rotor louder the nearer it is
func _wash(_dt: float) -> void:
	var agl := heli.position.y - Phys.ground_at(heli.position.x, 50.0, heli.position.z, 1.0)
	if agl < 16.0 and randf() < 0.8 and fx != null:
		var a := randf() * TAU; var rr := randf_range(2.0, 7.0)
		fx.puff(Vector3(heli.position.x + cos(a) * rr, 0.3, heli.position.z + sin(a) * rr), 1, 0.6 if world.style.get("day", false) else 0.4, 1.2)
	if pool.visible: pool.position = Vector3(heli.position.x + C.fx * 3.0, 0.04, heli.position.z + C.fz * 3.0); Gfx.set_alpha(pool_mat, clampf(1.0 - agl / 40.0, 0, 1))
	Snd.loop("rotor", clampf(1.0 - heli.position.distance_to(cam.global_position) / 140.0, 0.05, 1.0))   # (the rotor's own 0.55 is in its take)

func _overlay(dt: float) -> void:
	cap_t += dt; card_t += dt
	if overlay == null: return
	cap.modulate.a = clampf(cap_t / 0.9, 0, 1); card.modulate.a = clampf(card_t / 0.35, 0, 1)
	_layout()

## every frame, cutscene or not: the fade eases toward where it is going (0.7 s from one end to the other)
func tick_fade(dt: float) -> void:
	if fade == null: return
	fade.color.a = move_toward(fade.color.a, fade_to, dt / 0.7)

## leaving for the menu in the middle of one: everything put away, nothing more happens
func abort() -> void:
	if duel != null: duel.over(); duel = null
	end_film(); C = {}; heli.visible = false; rope.visible = false; fig.visible = false; pool.visible = false
	if overlay != null: overlay.visible = false; card.visible = false
	Snd.loop("rotor", 0.0); set_fade(0.0, 0.0)

func skip() -> void:
	if not C.is_empty(): finish()

func finish() -> void:
	var done: Callable = C.get("done", Callable()); var k := kind(); var keep := C
	if k == "boss":
		var be: Enemies.Foe = C.e
		if be != null and is_instance_valid(be.bar): be.bar.visible = bool(C.get("bar", false)) and be.alive
	if k == "giant" or k == "final": end_film(); set_fade(1.0, 0.0)   # (from black into the bathroom; into the seat)
	if duel != null: duel.over(); duel = null
	if k == "field":   # (seen to its end, the opening's last picture is the fight's first; cut short, or the ending: from black)
		var whole := field_film != null and field_film.over and str(C.which) == "open"; end_film(); set_fade(0.0 if whole else 1.0, 0.0)
	C = {}; heli.visible = false; rope.visible = false; fig.visible = false; pool.visible = false
	if overlay != null: overlay.visible = false; card.visible = false
	Snd.loop("rotor", 0.0)
	if k == "in" or k == "lab" or k == "ship" or k == "shipdoor" or k == "tour" or k == "duel": fade_to = 0.0
	if k == "ship": world.ship.door_open = maxf(world.ship.door_open, 1.0); world.ship.closing = true   # the airlock shuts behind you
	if k == "beedoor": _bee_at(keep, BEE_DOOR_T, 1.0, 1.0, 0.0); (keep.D as Dictionary).mode = "open"; fade_to = 1.0   # (skipped or not: the door open, the bee in it, black)
	if k == "leftdoor":   # (skipped or not: the left door open for good, black)
		var LD: Dictionary = keep.D; LD.open = 1.0; LD.mode = "open"; world.ship._slide(LD)
		if LD.col != null: Phys.remove_collider(LD.col); LD.col = null
		fade_to = 1.0
	if k == "lab":
		if not world.lab.pressed: world.lab.press(); Snd.play("siren")
		world.lab.monkey_mode = "idle"
	if done.is_valid(): done.call()
