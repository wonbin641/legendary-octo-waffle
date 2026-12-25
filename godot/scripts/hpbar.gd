class_name HpBar
extends Node3D
## The health bar over someone's head, in every stage: the enemies, the animals, the robots, the toys and the fighters, ours
## and theirs. Made so that how much is left reads at a glance from anywhere:
## - turned to face you every frame as a whole (face_all), so its colour always runs from its left edge. (The old bars were
##   turned only by their materials, each piece on its own, and their colour was moved along the world's east-west: looked
##   at from the east or the west it hid behind the bar's own dark, from the south it ran from the right.)
## - big enough to read: from CLOSE to FAR metres off the same size on the screen (as its own size NEAR metres off), farther
##   than that shrinking only half as fast as what it is over;
## - a light frame round its whole length, dark inside, so the empty part shows against a dark night or a bright day;
## - no marks along it (1.26.5: the owner wanted the quarter marks gone): one plain run of colour;
## - the part just lost shown pale for a moment (HOLD) before it drains away, so a hit's worth can be seen;
## - and over the bar of whoever you last hurt (mark), for a few seconds, what is left of its health as a number: over
##   everyone's, over the boss-class' only, or over nobody's, as the settings' 상세 옵션 has it (shows_number); the bars
##   themselves show all the same.
## It is one quad drawn by one shader (bar_shader): one draw for a bar, its edges smooth at any size.

const W := 1.0; const H := 0.16          # the frame, at its own scale (m): the bar's bottom edge sits where it is placed
const BX := 0.04; const BY := 0.032      # the frame's border: at the ends, above and below
const EH := 0.045; const EGAP := 0.028   # the thin bar over it (a fighter's shield): its height and the gap under it
const NEAR := 6.0        # its own size is how big it looks this far off...
const CLOSE := 2.5       # ...and it looks that big from this near...
const FAR := 30.0        # ...out to this far; beyond, it shrinks half as fast as what it is over
const PULL := 2.5        # drawn this much nearer you (at most) than whom it is over, so a wall just beside them does not cut it
const TOUCH := 1.7       # on a phone all of it is drawn this much bigger (its screen is so much smaller in the hand)
const HOLD := 0.35; const DRAIN := 0.9   # the part just lost: held this long (s), then drained this much a second
const SHOW_NUM := 3.0                    # how long the number stays over the bar last hurt (s)
const FRAME := Color(0.86, 0.88, 0.92); const TRACK := Color(0.07, 0.08, 0.11); const LOST := Color(1.0, 0.9, 0.5)
const OURS := Color("5f9cff")            # our side's colour (stage 5's and stage 6's team fights)

var frac := 1.0      # how much is left, 0 to 1
var ghost := 1.0     # where it was a moment ago (the pale part shows from frac to here)
var hold := 0.0
var base := 1.0      # its own scale (a boss's, an elite's bigger)
var boss := false    # whoever it is over is boss-class (a stage's boss, the 4-2 queen, 6-A's elite): 보스급만 shows its number
var color: Color     # its colour (each kind's own)
var with_extra := false
var extra_frac := 0.0   # the thin bar over it, 0 to 1 (hidden at 0)
var pivot: Node3D       # turned to face you; the quad on it
var quad: MeshInstance3D
var mat: ShaderMaterial

static var screen_k := 1.0   # TOUCH on a phone (Main.apply_settings), else 1
static var _shader: Shader
static var _mesh: QuadMesh
static func bar_shader() -> Shader:
	if _shader == null:
		_shader = Shader.new(); _shader.code = SHADER % MoonShadow.UNSHADOWED
	return _shader

## a bar coloured `c` (each kind's own: the enemies' red, the zombies' green, the animals' amber, ours blue...), with a thin
## second bar over it when `extra` (a fighter's shield)
func _init(c := Color("ff5260"), extra := false) -> void:
	visible = false; add_to_group("hp_bar"); with_extra = extra; color = c
	pivot = Node3D.new(); add_child(pivot)
	if _mesh == null: _mesh = QuadMesh.new(); _mesh.size = Vector2(1, 1)
	var qh := height()
	quad = MeshInstance3D.new(); quad.mesh = _mesh; quad.scale = Vector3(W, qh, 1); quad.position = Vector3(0, qh * 0.5, 0)
	quad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; pivot.add_child(quad)
	mat = ShaderMaterial.new(); mat.shader = bar_shader(); quad.material_override = mat
	mat.set_shader_parameter("box", Vector4(W, H, BX, BY)); mat.set_shader_parameter("top", Vector3(EH, EGAP, qh))
	mat.set_shader_parameter("frame_col", FRAME); mat.set_shader_parameter("track_col", TRACK); mat.set_shader_parameter("lost_col", LOST)
	set_color(c); _lay(); set_extra(0.0)

## the whole height drawn (the frame, and the thin bar over it if it has one), at its own scale
func height() -> float: return H + (EGAP + EH if with_extra else 0.0)

## its colour (a zombie's turns amber while it lies counting down to getting up)
func set_color(c: Color) -> void:
	color = c; mat.set_shader_parameter("fill_col", c)

## how much is left (0 to 1): a drop leaves the part lost pale for a moment
func set_frac(f: float) -> void:
	f = clampf(f, 0.0, 1.0)
	if is_equal_approx(f, frac): return
	if f < frac: hold = HOLD
	frac = f
	if ghost < frac: ghost = frac
	_lay()

## the thin bar over it (a fighter's shield), 0 to 1
func set_extra(f: float) -> void:
	if not with_extra: return
	f = clampf(f, 0.0, 1.0)
	if is_equal_approx(f, extra_frac) and f > 0.0: return
	extra_frac = f; mat.set_shader_parameter("extra", f)

## full (or `f`) with nothing pale (a body brought back, a toy out of its box, a countdown)
func reset(f := 1.0) -> void:
	frac = clampf(f, 0.0, 1.0); ghost = frac; hold = 0.0; _lay()

func _lay() -> void:
	mat.set_shader_parameter("frac", frac); mat.set_shader_parameter("ghost", ghost)

func _age(dt: float) -> void:
	if ghost <= frac: return
	if hold > 0.0: hold -= dt
	else: ghost = maxf(frac, ghost - DRAIN * dt); _lay()

## how much bigger than its own size a bar is drawn `d` metres from you (the same on the screen from CLOSE to FAR)
static func scale_at(d: float) -> float:
	var dd := maxf(d, CLOSE)
	if dd > FAR: dd = FAR + (dd - FAR) * 0.5
	return dd / NEAR

## where (along the way from you, `cp`, to it, `at`) and how big a bar is drawn: nearer you by up to PULL, sized for there
static func placed(cp: Vector3, at: Vector3, base_k: float) -> Array:
	var v := at - cp; var d := v.length()
	var pull := minf(PULL, d * 0.35); var p := at - (v / maxf(d, 0.001)) * pull
	return [p, base_k * screen_k * scale_at(d) * (d - pull) / maxf(d, 0.001)]

## a number over a bar, as it looks
static func number() -> Label3D:
	var l := Label3D.new(); l.billboard = BaseMaterial3D.BILLBOARD_ENABLED; l.fixed_size = true; l.render_priority = 10
	l.font_size = 30; l.outline_size = 10; l.modulate = Color(1, 1, 1); l.outline_modulate = Color(0, 0, 0, 0.9)
	l.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM; l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	l.font = load("res://fonts/ibmplexmono_IBMPlexMono-SemiBold.ttf")
	return l

# ---- the bar you last hurt, and its number ----
static var _focus: HpBar = null
static var _focus_t := 0.0
static var _focus_max := 0.0
static var _num: Label3D = null

## nobody's number shown (a new fight)
static func clear() -> void:
	_focus = null; _focus_t = 0.0; _focus_max = 0.0
	if _num != null and is_instance_valid(_num): _num.visible = false

## no number over this bar any more (a zombie knocked down: its bar counts the seconds till it gets up, not its health)
static func forget(bar: HpBar) -> void:
	if _focus == bar: clear()

## you hurt whoever has this bar (max: its full health): its number shows over it for a few seconds. One whose number the
## 상세 옵션 does not show leaves the number where it was (보스급만: a hit on the boss's escort leaves the boss's number up)
static func mark(bar: HpBar, max_hp: float) -> void:
	if bar == null or not is_instance_valid(bar) or not shows_number(bar): return
	_focus = bar; _focus_t = SHOW_NUM; _focus_max = max_hp

## whether the number shows over this bar, as the settings' 상세 옵션 (hpNum) has it: 켜기 ("all", as it always was) over
## everyone's, 보스급만 ("boss") over the boss-class' only, 끄기 ("off") over nobody's
static func shows_number(bar: HpBar) -> bool:
	match str(Store.settings.get("hpNum", "all")):
		"off": return false
		"boss": return bar.boss
	return true

## what the number over the bar last hurt reads, "" when there is none (for the checks too)
static func number_text() -> String:
	if _focus == null or not is_instance_valid(_focus) or _focus_t <= 0.0 or not _focus.is_visible_in_tree() or _focus_max <= 0.0: return ""
	if not shows_number(_focus): return ""
	var left := ceili(_focus.frac * _focus_max - 0.001)
	return "%s / %s" % [Store.won(left).trim_suffix("원"), Store.won(roundi(_focus_max)).trim_suffix("원")]

## each frame, every bar shown: turned to face the camera, sized and placed (face_all's own rules above), its pale part
## drained; and the number over the bar last hurt
static func face_all(tree: SceneTree, cam: Camera3D, dt: float) -> void:
	if cam == null or tree == null: return
	var cb := cam.global_transform.basis.orthonormalized(); var cp := cam.global_position
	for n in tree.get_nodes_in_group("hp_bar"):
		var b := n as HpBar
		if b == null or not b.is_visible_in_tree(): continue
		b._age(dt)
		var pk := placed(cp, b.global_position, b.base)
		var k: float = pk[1]
		b.pivot.global_transform = Transform3D(Basis(cb.x * k, cb.y * k, cb.z * k), pk[0])
	_focus_t = maxf(0.0, _focus_t - dt)
	var txt := number_text()
	if txt == "":
		if _num != null and is_instance_valid(_num): _num.visible = false
		return
	if _num == null or not is_instance_valid(_num): _num = number()
	_num.pixel_size = 0.0012 * screen_k   # (fixed size: as if 1 m off, some 17 px tall on a 720 px screen)
	if _num.get_parent() != _focus.get_parent():
		if _num.get_parent() != null: _num.get_parent().remove_child(_num)
		_focus.get_parent().add_child(_num)
	var fk := placed(cp, _focus.global_position, _focus.base)
	_num.global_position = (fk[0] as Vector3) + cb.y * (_focus.height() * float(fk[1]) + 0.012 * screen_k * (fk[0] as Vector3).distance_to(cp))
	_num.text = txt; _num.visible = true

## the bar itself: the frame, the dark inside, the colour to `frac`, the pale part from there to `ghost`, and the thin bar
## over it (`extra`, under 0: none). Its pixels are marked as the moon's shadow passes by (as
## Gfx.unlit's), and every edge inside it is smoothed over the pixel it falls in
const SHADER := """
shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled;
stencil_mode write, compare_always, %d;
uniform vec4 fill_col : source_color = vec4(1.0, 0.32, 0.38, 1.0);
uniform vec4 frame_col : source_color = vec4(0.86, 0.88, 0.92, 1.0);
uniform vec4 track_col : source_color = vec4(0.07, 0.08, 0.11, 1.0);
uniform vec4 lost_col : source_color = vec4(1.0, 0.9, 0.5, 1.0);
uniform vec4 extra_col : source_color = vec4(0.91, 0.96, 1.0, 1.0);
uniform float frac = 1.0;
uniform float ghost = 1.0;
uniform float extra = 0.0;
uniform vec4 box = vec4(1.0, 0.16, 0.04, 0.032);   // the frame's width and height, its border at the ends and above and below (m)
uniform vec3 top = vec3(0.045, 0.028, 0.16);       // the thin bar's height, the gap under it, and the quad's whole height (m)

// how much of a pixel lies on the near side of an edge: `d` how far past it (in pixels, below 0 short of it)
float cov(float d) { return clamp(0.5 - d, 0.0, 1.0); }

void fragment() {
	vec2 p = vec2(UV.x * box.x, (1.0 - UV.y) * top.z);   // metres from the bottom left
	vec2 px = max(fwidth(p), vec2(1e-6));               // a pixel's size there
	float lo = box.z, hi = box.x - box.z, iw = hi - lo;
	float t = (p.x - lo) / iw;                          // along the inside, 0 to 1
	if (p.y > box.y) {   // the thin bar over it
		float y0 = box.y + top.y;
		if (extra <= 0.0 || p.y < y0 || p.y > y0 + top.x || p.x < lo || p.x > hi) discard;
		ALBEDO = mix(track_col.rgb, extra_col.rgb, cov((t - extra) * iw / px.x));
	} else {
		float inside = cov(max(max(lo - p.x, p.x - hi) / px.x, max(box.w - p.y, p.y - (box.y - box.w)) / px.y));
		float a_f = cov((t - frac) * iw / px.x);
		float a_g = cov((t - ghost) * iw / px.x);
		vec3 lit = mix(lost_col.rgb, fill_col.rgb, a_f);
		vec3 c = mix(track_col.rgb, lit, max(a_f, a_g));
		ALBEDO = mix(frame_col.rgb, c, inside);
	}
}
"""
