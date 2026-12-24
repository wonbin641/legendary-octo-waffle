class_name TameLine
extends Node
## The green line round the animals you have tamed (1.104.0, the owner's: "길들여진 동물은 초록색 테두리로 알아볼수있게
## 표시해줘."): stages 3, 3-1 and 3-2, where a zebra, a giraffe or an elephant you have once been on is yours for good. It is
## drawn round the animal as it is seen, as wide close by as further off (a little thinner there), as bright in the shade and
## in the haze as in the sun. It does not show through what stands before the animal: what hides the animal hides its line.
##
## How: the tamed animals are drawn once more, alone, into a small picture of their own (`vp`: they are on a render layer of
## their own, LAYER, which its camera alone sees), and there each point beside one of them works out which point of it is the
## nearest and how far off that is (FIND). A quad over the finished picture draws the line from that (DRAW), after everything
## see-through and past the occlusion's darkening. Only the part of the picture round them is worked on, and nothing at all is
## drawn while no tamed animal is in view.
##
## The one you are riding has none: you know it is yours, and the line would stand round your sight. It flashes once as you
## first get on (FLASH), which is the moment it becomes yours, and is there as you get off.

const LAYER := 14                       # the tamed animals' render layer, besides their own: seen by this picture's camera alone
const COL := Vector3(0.27, 0.785, 0.2)   # as the screen shows it: about as bright as a full green gets through the tone mapping (brighter ones turn to lime)
const FLASH_COL := Vector3(0.74, 0.95, 0.58)
const WIDTH := 2.7                      # how wide it is close by, in dots of a picture ROWS high (four of a 1080-row window's)
const ROWS := 720                       # the small picture is at most so high (a bigger window's line is worked out at this size and drawn at its own)
const FLASH := 1.1                      # (s) how long it shows as you first get on...
const IN := 0.25; const OUT := 0.3      # (s) coming and going
const BEFORE := -0.25   # (m before the eye: nothing nearer is looked for)
const SPOTS := 4                        # so many can be coming or going at once

var en: Enemies = null                  # Main's
var vp: SubViewport; var cam: Camera3D
var _find: ShaderMaterial; var _draw: ShaderMaterial
var _over: MeshInstance3D               # the quad over the finished picture
var _ones := {}                         # each tamed animal (Enemies.Foe) -> its One
var _here := false                      # a stage whose animals can be ridden
var _warm := 0                          # drawn, with nothing to see, for so many frames more: its shaders made ready as the stage begins
var drawn := 0                          # how many have their line in the picture now (the tests')

class One:
	var k := 0.0; var hot := 0.0        # how much of its line shows (0 to 1); what is left of the flash (s)
	var marked := false; var body: MeshInstance3D = null

## the nearest point of a tamed animal, for each point on one or beside it: how far from the eye it is (red and green: of
## FAR), and where it lies from here, in dots (blue; 0: none near). A point on one is beside another that stands AHEAD of it
## (else the nearer had no line where the further is behind it, though that be hidden by a rock)
const FIND := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, depth_test_disabled, cull_disabled, fog_disabled, shadows_disabled;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform vec4 box = vec4(-99.0, -99.0, 99.0, 99.0);   // the part of the picture they are in: from and to, a metre before the eye
uniform float reach = 640.0;
const float AHEAD = 2.0;   // (m: hardly any animal hides a part of itself that far behind)
const vec2 TAP[28] = {vec2(1.0, 0.0), vec2(-1.0, 0.0), vec2(0.0, 1.0), vec2(0.0, -1.0), vec2(1.0, 1.0), vec2(-1.0, 1.0), vec2(1.0, -1.0), vec2(-1.0, -1.0),
	vec2(2.0, 0.0), vec2(-2.0, 0.0), vec2(0.0, 2.0), vec2(0.0, -2.0), vec2(1.0, 2.0), vec2(-1.0, 2.0), vec2(1.0, -2.0), vec2(-1.0, -2.0), vec2(2.0, 1.0), vec2(-2.0, 1.0), vec2(2.0, -1.0), vec2(-2.0, -1.0),
	vec2(2.0, 2.0), vec2(-2.0, 2.0), vec2(2.0, -2.0), vec2(-2.0, -2.0), vec2(3.0, 0.0), vec2(-3.0, 0.0), vec2(0.0, 3.0), vec2(0.0, -3.0)};   // (nearest first)
%s
float away(float d, mat4 ipm) { if (d <= 0.000001) return 1e7; vec4 v = ipm * vec4(0.0, 0.0, ndc_z(d), 1.0); return -v.z / v.w; }
void vertex() { vec4 p = PROJECTION_MATRIX * vec4(mix(box.xy, box.zw, VERTEX.xy * 0.5 + 0.5), -1.0, 1.0); POSITION = vec4(p.xy / p.w, 0.0, 1.0); }
void fragment() {
	vec3 o = vec3(0.0); vec2 to = vec2(0.0); vec2 px = 1.0 / VIEWPORT_SIZE; float d = texture(depth_tex, SCREEN_UV).r;   // (depth is reversed: 0 is nothing drawn)
	float before = d <= 0.000001 ? 1e6 : away(d, INV_PROJECTION_MATRIX) - AHEAD; float near = 0.0;   // (most of the picture is not beside one: the four next to it and eight round its reach tell)
	for (int i = 0; i < 4; i++) near = max(near, max(texture(depth_tex, SCREEN_UV + TAP[i] * px).r, max(texture(depth_tex, SCREEN_UV + TAP[i + 20] * px).r, texture(depth_tex, SCREEN_UV + TAP[i + 24] * px).r)));
	if (away(near, INV_PROJECTION_MATRIX) < before) for (int i = 0; i < 28; i++) {
		float e = texture(depth_tex, SCREEN_UV + TAP[i] * px).r;
		if (away(e, INV_PROJECTION_MATRIX) < before) { to = TAP[i]; d = e; break; }
	}
	if (d > 0.000001) {
		float k = floor(clamp(away(d, INV_PROJECTION_MATRIX) / reach, 0.0, 1.0) * 65535.0 + 0.5); float hi = floor(k / 256.0);
		o = vec3(hi, k - hi * 256.0, (to.x + 8.0) * 16.0 + to.y + 8.0) / 255.0;
	}
	// (sent so that the bytes come back as these)
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	ALBEDO = albedo_of(pow((o + 0.055) / 1.055, vec3(2.4)));
#else
	ALBEDO = mix(o / 12.92, pow((o + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), o));
#endif
	ALPHA = 1.0;
}
"""

## the line itself, over the finished picture: how far this point is from the animal's nearest, smoothed over the dot it ends
## in. Not where something stands before that point of the animal, or before the line. (The ground a hoof stands on comes nearer
## with every row below it, the more the further off: `give`)
const DRAW := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, depth_test_disabled, cull_disabled, fog_disabled, shadows_disabled;
stencil_mode write, compare_always, %d;   // (the occlusion's layer, after this, leaves it be: AoView)
uniform sampler2D line_tex : filter_nearest, repeat_disable;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform vec4 box = vec4(-99.0, -99.0, 99.0, 99.0);
uniform float reach = 640.0; uniform float wide = 2.6; uniform float rows = 1080.0; uniform float exposure = 1.0; uniform float gain = 1.0;
uniform vec3 col; uniform vec3 flash_col;
uniform vec4 spot[%d]; uniform vec2 spot_k[%d];   // those whose line is coming or going: where (its middle, how far round it), how much of it shows and how much of the flash
%s
%s
%s
float away(vec2 uv, mat4 ipm) {
	float d = texture(depth_tex, uv).r; if (d <= 0.000001) return 1e6;
	vec4 v = ipm * vec4(uv * 2.0 - 1.0, ndc_z(d), 1.0); return -v.z / v.w;
}
void vertex() { vec4 p = PROJECTION_MATRIX * vec4(mix(box.xy, box.zw, VERTEX.xy * 0.5 + 0.5), -1.0, 1.0); POSITION = vec4(p.xy / p.w, 0.0, 1.0); }
void fragment() {
	vec3 t = floor(texture(line_tex, SCREEN_UV).rgb * 255.0 + 0.5);
	if (t.b < 1.0) discard;
	vec2 size = vec2(textureSize(line_tex, 0)); vec2 at = SCREEN_UV * size;
	vec2 to = floor(at) + 0.5 + vec2(floor(t.b / 16.0), mod(t.b, 16.0)) - 8.0;   // (the animal's nearest point, in the small picture's dots)
	float z = (t.r * 256.0 + t.g) / 65535.0 * reach; float zoom = abs(PROJECTION_MATRIX[1][1]) / 1.303;   // (1: the plain view, 75 degrees; the compatibility renderer draws upside down, by a height below 0)
	float w = max(1.8, wide * size.y / rows) * clamp(sqrt(16.0 * zoom / max(z, 0.1)), 0.7, 1.0);
	bool on = to == floor(at) + 0.5;   // (a dot of the small picture that is the animal's: the finished one may be finer, and show what is behind it here)
	float a = clamp(w + 0.5 - length(to - at), 0.0, 1.0) * gain;
	if (a <= 0.0 && gain > 0.0) discard;
	vec2 uv = to / size;
	if (away(uv, INV_PROJECTION_MATRIX) < z - 0.05 - 0.045 * sqrt(z)) discard;   // (a round body falls away fast at its edge, the more so the wider a dot is there)
	float give = 0.35 + 0.0026 * z * z / zoom; float here = away(SCREEN_UV, INV_PROJECTION_MATRIX);
	if (here < (on ? z + 0.6 + 0.02 * z : z - give)) discard;
	vec4 q = INV_PROJECTION_MATRIX * vec4(uv * 2.0 - 1.0, ndc_z(0.5), 1.0); vec3 v = q.xyz / q.w; vec3 p = (INV_VIEW_MATRIX * vec4(v * (z / -v.z), 1.0)).xyz;
	float hot = 0.0;
	for (int i = 0; i < %d; i++) if (distance(p, spot[i].xyz) < spot[i].w) { a *= spot_k[i].x; hot = max(hot, spot_k[i].y); }
	vec3 c = mix(col, flash_col, hot);
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	ALBEDO = albedo_of(unshow(c)); ALPHA = a;
#else
	vec4 s = shown(c, a, SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX); ALBEDO = s.rgb; ALPHA = s.a;
#endif
}
"""

## World built (before the picture, so that this one is drawn before it each frame, as the occlusion's is)
func setup(world: Node3D) -> void:
	name = "TameLine"
	vp = SubViewport.new(); vp.name = "Tamed"; vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; vp.msaa_3d = Viewport.MSAA_DISABLED; vp.debug_draw = Viewport.DEBUG_DRAW_UNSHADED
	vp.transparent_bg = false; vp.positional_shadow_atlas_size = 0; vp.size = Vector2i(2, 2)
	var env := Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color.BLACK; env.tonemap_mode = Environment.TONE_MAPPER_LINEAR; env.tonemap_exposure = 1.0
	cam = Camera3D.new(); cam.cull_mask = 1 << (LAYER - 1); cam.environment = env; vp.add_child(cam); cam.current = true
	_find = ShaderMaterial.new(); var fs := Shader.new(); fs.code = FIND % Gfx.ALBEDO_GLSL; _find.shader = fs; _find.set_shader_parameter("reach", World.FAR)
	var q := _quad(_find); q.layers = 1 << (LAYER - 1); cam.add_child(q); q.position = Vector3(0, 0, -1)
	add_child(vp)
	_draw = ShaderMaterial.new(); var ds := Shader.new(); ds.code = DRAW % [MoonShadow.HAND, SPOTS, SPOTS, Gfx.ALBEDO_GLSL, Gfx.UNSHOW_GLSL, Gfx.SHOWN_GLSL, SPOTS]; _draw.shader = ds; _draw.render_priority = Gfx.PRIO_LINE
	_draw.set_shader_parameter("line_tex", vp.get_texture()); _draw.set_shader_parameter("reach", World.FAR); _draw.set_shader_parameter("wide", WIDTH); _draw.set_shader_parameter("rows", float(ROWS))
	_draw.set_shader_parameter("col", COL); _draw.set_shader_parameter("flash_col", FLASH_COL)
	_over = _quad(_draw); _over.name = "TameLineOver"; _over.layers = 1 << (Gfx.MAIN_ONLY - 1); _over.visible = false; world.add_child(_over)

func _quad(m: ShaderMaterial) -> MeshInstance3D:
	var s := QuadMesh.new(); s.size = Vector2(2, 2)
	var q := MeshInstance3D.new(); q.mesh = s; q.material_override = m; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; q.extra_cull_margin = 16384.0
	return q

## a stage is built: are its animals to be ridden, and how bright its picture is
func stage(ride: bool, exposure: float) -> void:
	clear(); _here = ride; _draw.set_shader_parameter("exposure", exposure)

func clear() -> void:
	for e in _ones: _mark(e, _ones[e], false)
	_ones.clear(); _warm = 0; _show(false)

func _show(on: bool) -> void:
	var mode := SubViewport.UPDATE_ALWAYS if on else SubViewport.UPDATE_DISABLED
	if vp.render_target_update_mode != mode: vp.render_target_update_mode = mode
	if _over.visible != on: _over.visible = on
	if not on: drawn = 0

## as the stage begins: what is drawn here and nowhere else, too small to see, for the first frames (Fx.unseen): each
## kind's body as this picture's camera draws it, and both quads. Not at the moment you get on
func warm() -> Array:
	if not _here or en == null: return []
	_warm = 6; var what: Array = []; var kinds := {}
	for e in en.list:
		if not Animals.SEAT.has(e.type) or kinds.has(e.type): continue
		kinds[e.type] = true
		for n: MeshInstance3D in _body(e): what.push_back([n.mesh, n, 1 << (LAYER - 1)])
	return RhinoArt.tiny(what)

## each frame, after everything has moved (a child of World's, after Main): whose line shows, and where in the picture they are
func _process(dt: float) -> void:
	if not _here or en == null: return
	for e in en.list:
		if e.tamed and not _ones.has(e): var o := One.new(); o.hot = FLASH if e.ridden else 0.0; _ones[e] = o
	if _ones.is_empty() and _warm <= 0: _show(false); return
	var eye := get_viewport().get_camera_3d() if is_inside_tree() else null
	if eye == null: _show(false); return
	var spots := PackedVector4Array(); var ks := PackedVector2Array(); var box := Rect2(); var n := 0
	var at := eye.global_transform.affine_inverse(); var P := eye.get_camera_projection()
	for e: Enemies.Foe in _ones.keys():
		var o: One = _ones[e]
		if not is_instance_valid(e.g): _ones.erase(e); continue
		o.hot = maxf(0.0, o.hot - dt)
		var want := 1.0 if e.alive and (not e.ridden or o.hot > OUT) else 0.0
		o.k = move_toward(o.k, want, dt / (IN if want > o.k else OUT))
		if o.k <= 0.0:
			_mark(e, o, false)
			if not e.alive: _ones.erase(e)
			continue
		var r := box_of(e, at, P); var see: bool = e.g.visible and r.size.x > 0.0 and (not o.marked or o.body == null or not is_instance_valid(o.body) or o.body.get_layer_mask_value(1))
		_mark(e, o, see)
		if not see or not o.marked: continue
		box = r if n == 0 else box.merge(r); n += 1
		if (o.k < 1.0 or o.hot > 0.0) and spots.size() < SPOTS:
			spots.push_back(Vector4(e.pos.x, e.pos.y + e.H * 0.5, e.pos.z, e.H * 0.8 + e.foot_r)); ks.push_back(Vector2(o.k * o.k * (3.0 - 2.0 * o.k), clampf((o.hot - OUT) / (FLASH - OUT), 0.0, 1.0)))
	if n == 0 and _warm <= 0: _show(false); return
	if _warm > 0: _warm -= 1; box = Rect2(-99, -99, 198, 198)
	while spots.size() < SPOTS: spots.push_back(Vector4.ZERO); ks.push_back(Vector2(1.0, 0.0))
	var b := Vector4(box.position.x, box.position.y, box.end.x, box.end.y)
	_find.set_shader_parameter("box", b); _draw.set_shader_parameter("box", b); _draw.set_shader_parameter("spot", spots); _draw.set_shader_parameter("spot_k", ks); _draw.set_shader_parameter("gain", 1.0 if n > 0 else 0.0)
	_follow(eye); _show(true); drawn = n

## where in the picture an animal can be, and its line round it: from and to, a metre before the eye (a Rect2 of no size: not in it)
static func box_of(e: Enemies.Foe, at: Transform3D, P: Projection) -> Rect2:
	var own := at * Transform3D(Basis(Vector3.UP, e.g.rotation.y), e.pos); var m := e.scale; var lo := Vector2(INF, INF); var hi := Vector2(-INF, -INF); var c := PackedVector3Array()
	for i in 8: c.push_back(own * Vector3(e.foot.x1 + 0.5 * m if i & 1 else e.foot.x0 - 0.5 * m, e.H + 0.8 * m if i & 2 else -0.25, e.foot.z1 + 0.45 * m if i & 4 else e.foot.z0 - 1.1 * m))   # (its footprint and its height, and room for its tail, its mane and its strides)
	for i in 8:
		if c[i].z <= BEFORE: var t := Vector2(c[i].x, c[i].y) / -c[i].z; lo = lo.min(t); hi = hi.max(t)
		for k: int in [1, 2, 4]:   # (an edge that goes past the eye: as far as just before it)
			var j := i ^ k
			if j > i and (c[i].z <= BEFORE) != (c[j].z <= BEFORE): var q := c[i].lerp(c[j], (BEFORE - c[i].z) / (c[j].z - c[i].z)); var t := Vector2(q.x, q.y) / -BEFORE; lo = lo.min(t); hi = hi.max(t)
	if lo.x > hi.x: return Rect2()
	var pad := Vector2(8.0 / 540.0 / P.x.x, 8.0 / 540.0 / P.y.y); lo -= pad; hi += pad   # (room for the line)
	if lo.x * P.x.x - P.z.x > 1.0 or hi.x * P.x.x - P.z.x < -1.0 or lo.y * P.y.y - P.z.y > 1.0 or hi.y * P.y.y - P.z.y < -1.0: return Rect2()
	return Rect2(lo, hi - lo)

## the small picture's camera where the eye is, and its size: the picture's own, as far as ROWS
func _follow(eye: Camera3D) -> void:
	var w := get_parent() as World; var rs: Vector2i = w.picture.render_size() if w != null and w.picture != null else Vector2i(get_viewport().size)
	var s := minf(1.0, float(ROWS) / maxf(1.0, rs.y)); var want := Vector2i(maxi(2, roundi(rs.x * s)), maxi(2, roundi(rs.y * s)))
	if vp.size != want: vp.size = want
	cam.global_transform = eye.global_transform; cam.keep_aspect = eye.keep_aspect; FarScope.copy(eye, cam)

## an animal's meshes as they are drawn: not what casts its shadow, nor the shade on the ground under it
func _body(e: Enemies.Foe) -> Array[MeshInstance3D]:
	var l: Array[MeshInstance3D] = []
	for n: MeshInstance3D in e.g.find_children("*", "MeshInstance3D", true, false):
		if n.get_layer_mask_value(1) and (n.has_meta("body") or n.name == &"ZebraTack"): l.push_back(n)
	return l
## on this picture's layer, or off it (every mesh of it then: a wound opened meanwhile took its layers from the hide)
func _mark(e: Enemies.Foe, o: One, on: bool) -> void:
	if o.marked == on or not is_instance_valid(e.g): return
	if on:
		var l := _body(e)
		if l.is_empty(): return   # (left out of the picture: it stands in the way of the third person's camera)
		o.body = l[0]
		for n in l: n.set_layer_mask_value(LAYER, true)
	else:
		for n: MeshInstance3D in e.g.find_children("*", "MeshInstance3D", true, false): n.set_layer_mask_value(LAYER, false)
	o.marked = on
