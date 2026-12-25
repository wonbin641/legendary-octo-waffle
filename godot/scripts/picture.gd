class_name Picture
extends CanvasLayer
## The 3D picture. The browser game draws its world into a picture of its own (a four times multisampled render target
## on a computer), works its finishing pass from that picture, and only then shows it on the page. So here the world is
## drawn into this SubViewport (sharing the window's world, by a camera that follows the main one right before each
## frame is drawn), at the size the quality ladder asks (its pixel ratio of the page), and shown under everything on the
## window, smoothly enlarged as a browser enlarges its canvas. The finishing pass (Grade) reads the same picture.
## The window itself draws no 3D: the occlusion and the moon's shadow pictures, made before this one, feed it.

var scene_vp: SubViewport
var scene_cam: Camera3D
var follow: Camera3D           # the main camera
var share := 1.0               # the picture's size as a share of the window's (pixel ratio over the screen's)
var most := 0.0                # the most pixels it may have (the computer's lower levels, 1.105.0; 0: as many as asked)
const MAX_W := 3840.0          # a picture drawn finer than the window (the computer's top levels) is at most this wide
var show: TextureRect

func _ready() -> void:
	layer = -2   # under the finishing pass (-1) and every screen
	scene_vp = SubViewport.new(); scene_vp.name = "Scene"; scene_vp.own_world_3d = false; scene_vp.transparent_bg = false
	scene_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; scene_vp.size = Vector2i(2, 2)
	scene_vp.world_3d = get_viewport().find_world_3d()
	scene_cam = Camera3D.new(); scene_cam.name = "Camera"; scene_vp.add_child(scene_cam); add_child(scene_vp)
	scene_cam.current = true
	show = TextureRect.new(); show.set_anchors_preset(Control.PRESET_FULL_RECT); show.mouse_filter = Control.MOUSE_FILTER_IGNORE
	show.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; show.stretch_mode = TextureRect.STRETCH_SCALE; show.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	show.texture = scene_vp.get_texture(); add_child(show)
	RenderingServer.frame_pre_draw.connect(_sync)

func _exit_tree() -> void:   # (the server's signal outlives this node: let go of it)
	if RenderingServer.frame_pre_draw.is_connected(_sync): RenderingServer.frame_pre_draw.disconnect(_sync)

## multisampling: four times on a computer, none on a phone (the browser game's antialias: !isTouch)
func set_msaa(m: Viewport.MSAA) -> void:
	scene_vp.msaa_3d = m
	RenderingServer.global_shader_parameter_set("yard_edges", 0.0 if m == Viewport.MSAA_DISABLED else 1.0)   # (1.105.0: Gfx.SHOWN_GLSL, sh_fog_m)

## (1.105.0) how the finished picture is laid on the window at the computer's lower levels, in either renderer. quick: its
## edges smoothed by a look over it (FXAA), for a level without the smoothing above, at a small part of its price. And a
## picture smaller than the window is made crisper as it is enlarged, never past what stands beside (no pale rims). The same
## five looks do for both; only an edge takes four more
const LAID_SHADER := """shader_type canvas_item;
render_mode unshaded, blend_disabled;
uniform vec2 px = vec2(0.001);
uniform float aa = 0.0;
uniform float crisp = 0.0;
void fragment() {
	vec3 m = textureLod(TEXTURE, UV, 0.0).rgb; const vec3 K = vec3(0.299, 0.587, 0.114); vec2 h = px * 0.5;
	vec3 nw = textureLod(TEXTURE, UV - h, 0.0).rgb; vec3 ne = textureLod(TEXTURE, UV + vec2(h.x, -h.y), 0.0).rgb;
	vec3 sw = textureLod(TEXTURE, UV + vec2(-h.x, h.y), 0.0).rgb; vec3 se = textureLod(TEXTURE, UV + h, 0.0).rgb;
	vec4 l = vec4(dot(nw, K), dot(ne, K), dot(sw, K), dot(se, K)); float lm = dot(m, K);
	float lo = min(lm, min(min(l.x, l.y), min(l.z, l.w))); float hi = max(lm, max(max(l.x, l.y), max(l.z, l.w)));
	vec3 c;
	if (aa > 0.5 && hi - lo > max(0.0312, hi * 0.125)) {
		vec2 d = vec2((l.z + l.w) - (l.x + l.y), (l.x + l.z) - (l.y + l.w));
		d = clamp(d / (min(abs(d.x), abs(d.y)) + max(dot(l, vec4(0.03125)), 0.0078125)), vec2(-8.0), vec2(8.0)) * px;
		vec3 a = 0.5 * (textureLod(TEXTURE, UV - d / 6.0, 0.0).rgb + textureLod(TEXTURE, UV + d / 6.0, 0.0).rgb);
		vec3 b = 0.5 * a + 0.25 * (textureLod(TEXTURE, UV - d * 0.5, 0.0).rgb + textureLod(TEXTURE, UV + d * 0.5, 0.0).rgb);
		float lb = dot(b, K); c = (lb < lo || lb > hi) ? a : b;
	} else {
		vec3 bot = min(m, min(min(nw, ne), min(sw, se))); vec3 top = max(m, max(max(nw, ne), max(sw, se)));
		c = clamp(m + (m - 0.25 * (nw + ne + sw + se)) * crisp, bot, top);
	}
	COLOR = vec4(c, 1.0);
}
"""
const CRISP := 1.6   # (how much crisper, once the picture is as small as half the window; less nearer to its size)
var quick := false
var laid: ShaderMaterial = null
func set_quick(on: bool) -> void:
	quick = on
func _lay(want: Vector2i, win: Vector2) -> void:
	var k := clampf((1.0 - want.x / maxf(win.x, 1.0)) * 2.0, 0.0, 1.0)
	if web or not (quick or k > 0.02):
		if show.material != null: show.material = null
		return
	if laid == null: laid = ShaderMaterial.new(); laid.shader = Shader.new(); laid.shader.code = LAID_SHADER
	if show.material != laid: show.material = laid
	laid.set_shader_parameter("px", Vector2(1.0 / want.x, 1.0 / want.y)); laid.set_shader_parameter("aa", 1.0 if quick else 0.0); laid.set_shader_parameter("crisp", CRISP * sqrt(k))
var web := OS.has_feature("web")   # (the web's picture is laid as the browser game's is: smoothly enlarged, no more)
## a share kept to so many pixels (0: any) of a window of this size
static func held(s: float, win: Vector2, most_: float) -> float:
	var n := win.x * win.y * s * s
	return s * sqrt(most_ / n) if most_ > 0.0 and n > most_ else s

## a share above 1 (finer than the window) only as far as MAX_W pixels wide, and never below the window's own size for it
static func fine_share(s: float, width: float) -> float:
	return minf(s, maxf(1.0, MAX_W / maxf(width, 1.0))) if s > 1.0 else s
## the picture's size in pixels
func render_size() -> Vector2i:
	return scene_vp.size

## right before the frame is drawn: the camera where the main one is (after everything has moved it), the size the window
## and the ladder ask
func _sync() -> void:
	if follow == null or not is_instance_valid(follow): return
	var win := Vector2(get_viewport().size); var s := held(fine_share(share, win.x), win, most)
	var want := Vector2i(maxi(1, roundi(win.x * s)), maxi(1, roundi(win.y * s)))
	if scene_vp.size != want: scene_vp.size = want
	_lay(want, win)
	scene_cam.global_transform = follow.global_transform; scene_cam.keep_aspect = follow.keep_aspect; FarScope.copy(follow, scene_cam)
	scene_cam.cull_mask = follow.cull_mask
	scene_cam.h_offset = follow.h_offset; scene_cam.v_offset = follow.v_offset; scene_cam.environment = follow.environment; scene_cam.attributes = follow.attributes
