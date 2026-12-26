class_name AoView
extends SubViewport
## The browser game's ambient occlusion on a computer at its two top quality levels (src/03b_gfx.js occlusion; here from
## the ladder's 높음 +3 up, since 1.71.1 split the step to 매우 높음): a
## half-size depth picture of the solid world, twelve taps round each point in a spiral turned by a per-pixel noise,
## then blurred along depth and multiplied into the finished picture before the gun is drawn. Here the half-size
## picture is this viewport's, seen by a camera that follows the main one, and the occlusion it works out (with its
## depth, packed beside it) is blurred and multiplied in by World's AO layer. Phones go without, as there.

const LAYER := 17       # the quad that works the occlusion out, seen by this viewport's camera only (render layers run 1 to 20)
const SOLID := (1 << 0) | (1 << (Gfx.LAMPLESS - 1)) | (1 << (Gfx.BAKED - 1)) | (1 << (MoonShadow.CASTER - 1))   # what it sees besides: the world (not the gun in hand)

var cam: Camera3D
var mat: ShaderMaterial
var _quad: MeshInstance3D

const SHADER := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, depth_test_disabled, cull_disabled, fog_disabled, shadows_disabled;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform float radius = 0.85; uniform float intensity = 1.3; uniform float bias = 0.012;
uniform float max_dist = 42.0; uniform float max_px = 48.0;
uniform int taps = 12; uniform float soft = 0.0;   // (1.106.0: more of them at 최고, and there it darkens toward black without ever reaching it)
%s
// (1.105.0: the point in the middle of the texel that was read. Until then the point looked at, with the depth of the texel
// it fell in: that lies off its own surface, and a surface seen slantwise shaded itself, in stripes across the ground and
// blotches on the crane's beams)
vec3 vpos(vec2 at, vec2 vsize, mat4 ipm) { vec2 uv = (floor(at * vsize) + 0.5) / vsize; float d = texture(depth_tex, uv).r; vec4 c = ipm * vec4(uv * 2.0 - 1.0, ndc_z(d), 1.0); return c.xyz / c.w; }
// the occlusion and the distance, as the browser game's aoMat (depth is reversed here: 0 is nothing drawn)
vec2 occl(vec2 suv, vec2 vsize, vec2 fc, mat4 ipm, mat4 pm) {
	if (texture(depth_tex, suv).r <= 0.000001) return vec2(1.0, 499.0);
	vec3 P = vpos(suv, vsize, ipm); float dist = -P.z;
	if (dist > max_dist) return vec2(1.0, dist);
	vec2 tx = 1.0 / vsize;
	vec3 pr = vpos(suv + vec2(tx.x, 0.0), vsize, ipm) - P, pl = P - vpos(suv - vec2(tx.x, 0.0), vsize, ipm);
	vec3 pu = vpos(suv + vec2(0.0, tx.y), vsize, ipm) - P, pd = P - vpos(suv - vec2(0.0, tx.y), vsize, ipm);
	vec3 N = normalize(cross(abs(pr.z) < abs(pl.z) ? pr : pl, abs(pu.z) < abs(pd.z) ? pu : pd));
	if (dot(N, -P) < 0.0) N = -N;
	float rpx = min(max_px, radius * pm[1][1] * 0.5 * vsize.y / dist), r2 = radius * radius, sum = 0.0;
	float phi = 6.2831853 * fract(52.9829189 * fract(dot(fc, vec2(0.06711056, 0.00583715))));
	for (int i = 0; i < taps; i++) {
		float a = (float(i) + 0.5) / float(taps), ang = a * 6.2831853 * 7.0 + phi;
		vec2 uv = suv + vec2(cos(ang), sin(ang)) * (a * rpx) * tx;
		if (texture(depth_tex, uv).r <= 0.000001) continue;
		vec3 v = vpos(uv, vsize, ipm) - P; float vv = dot(v, v), vn = dot(v, N);
		float f = max(r2 - vv, 0.0);
		sum += f * f * f * max((vn - bias) / (0.01 + vv), 0.0);
	}
	float dark = sum * intensity / pow(radius, 6.0) * (5.0 / float(taps)); float A = mix(max(0.0, 1.0 - dark), exp(-dark), soft);
	return vec2(mix(1.0, A, smoothstep(max_dist, max_dist * 0.6, dist)), dist);
}
void vertex() { POSITION = vec4(VERTEX.xy, 0.0, 1.0); }
void fragment() {
	vec2 o = occl(SCREEN_UV, VIEWPORT_SIZE, FRAGCOORD.xy, INV_PROJECTION_MATRIX, PROJECTION_MATRIX);
	// the occlusion in red, the distance (to 500 m) in green and blue; sent so that the bytes come back as these
	float d = clamp(o.y / 500.0, 0.0, 0.99998); float hi = floor(d * 255.0) / 255.0;
	vec3 enc = vec3(o.x, hi, (d - hi) * 255.0);
	ALBEDO = albedo_of(pow((clamp(enc, 0.0, 1.0) + 0.055) / 1.055, vec3(2.4))); ALPHA = 1.0;
}
"""

func setup() -> void:
	render_target_update_mode = SubViewport.UPDATE_ALWAYS; msaa_3d = Viewport.MSAA_DISABLED; debug_draw = Viewport.DEBUG_DRAW_UNSHADED
	transparent_bg = false; positional_shadow_atlas_size = 0
	var env := Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color.WHITE
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR; env.tonemap_exposure = 1.0
	cam = Camera3D.new(); cam.cull_mask = SOLID | (1 << (LAYER - 1)); cam.environment = env; add_child(cam); cam.current = true
	mat = ShaderMaterial.new(); var sh := Shader.new(); sh.code = SHADER % Gfx.ALBEDO_GLSL; mat.shader = sh
	mat.render_priority = 127   # (last of what this camera sees: stage 2's fires and smoke, drawn after it, lay over what it had worked out. 1.105.0)
	var q := QuadMesh.new(); q.size = Vector2(2, 2)
	_quad = MeshInstance3D.new(); _quad.mesh = q; _quad.material_override = mat; _quad.layers = 1 << (LAYER - 1)
	_quad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _quad.extra_cull_margin = 16384.0; cam.add_child(_quad); _quad.position = Vector3(0, 0, -1)

## the browser game's aoBlur: seven taps along a line, weighed by distance from the middle and by how near in depth each
## is; run across (into blur_h) and then down (into blur_v), each a half-size picture of its own drawn after this one
const BLUR_SHADER := """
shader_type canvas_item;
render_mode unshaded;
uniform sampler2D src : filter_nearest, repeat_disable;
uniform vec2 dir;
float dist_of(vec3 e) { return (e.g + e.b / 255.0) * 500.0; }
void fragment() {
	vec3 c0 = texture(src, UV).rgb; float zc = dist_of(c0); float sum = 0.0; float ws = 0.0;
	for (int i = -3; i <= 3; i++) {
		vec3 c = texture(src, UV + dir * float(i)).rgb; float z = dist_of(c);
		float w = exp(-float(i * i) / 8.0) * max(0.0, 1.0 - abs(z - zc) / (0.04 * zc + 0.08));
		sum += c.r * w; ws += w;
	}
	COLOR = vec4(ws > 0.0 ? sum / ws : 1.0, c0.g, c0.b, 1.0);   // (the depth goes on beside it for the next pass)
}
"""
var blur_h: SubViewport; var blur_v: SubViewport
var _bh: ShaderMaterial; var _bv: ShaderMaterial
## the two blur pictures, put beside this one (after it, so they are drawn after it each frame)
func make_blur(parent: Node) -> void:
	var sh := Shader.new(); sh.code = BLUR_SHADER
	for k in 2:
		var vp := SubViewport.new(); vp.transparent_bg = false; vp.disable_3d = true; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; vp.size = Vector2i(2, 2)
		var m := ShaderMaterial.new(); m.shader = sh; m.set_shader_parameter("src", get_texture() if k == 0 else blur_h.get_texture())
		var r := ColorRect.new(); r.set_anchors_preset(Control.PRESET_FULL_RECT); r.material = m; vp.add_child(r); parent.add_child(vp)
		if k == 0: blur_h = vp; _bh = m
		else: blur_v = vp; _bv = m
func blur_on(on: bool) -> void:
	var mode := SubViewport.UPDATE_ALWAYS if on else SubViewport.UPDATE_DISABLED
	render_target_update_mode = mode
	if blur_h: blur_h.render_target_update_mode = mode; blur_v.render_target_update_mode = mode

## (1.106.0) 최고's: as large as the window, 40 taps for 12 (no stripes where a thing meets the ground), and softer in the
## corners, but on stage 1, whose occlusion is the owner's own file's
var fine := false; var _px := 48.0; var _own := false
func set_fine(on: bool) -> void:
	fine = on; mat.set_shader_parameter("taps", 40 if on else 12); mat.set_shader_parameter("max_px", _px * (2.0 if on else 1.0)); mat.set_shader_parameter("soft", 1.0 if on and not _own else 0.0)

## follow the main camera, at half the window's size, as the browser game's half-size depth pass
func follow(main_cam: Camera3D, window: Vector2i) -> void:
	var s := window if fine else Vector2i(maxi(1, window.x / 2), maxi(1, window.y / 2))
	if size != s:
		size = s
		if blur_h:
			blur_h.size = s; blur_v.size = s; _bh.set_shader_parameter("dir", Vector2(1.0 / s.x, 0.0)); _bv.set_shader_parameter("dir", Vector2(0.0, 1.0 / s.y))
	cam.global_transform = main_cam.global_transform; cam.keep_aspect = main_cam.keep_aspect; FarScope.copy(main_cam, cam)

## the browser game's Post.tune for the occlusion: daylight and the white lab reach a little further and press less
## (1.82.0) stage 1 as the owner's file draws it brings that file's own (its style's "ao": radius, intensity, how far off it
## still reaches, how far across the screen, how strongly it is multiplied in)
func tune(style: Dictionary) -> float:
	var day: bool = style.get("day", false) or style.get("lab", false)
	var a: Array = style.get("ao", [])
	_own = not a.is_empty(); _px = float(a[3]) if _own else 48.0
	if not a.is_empty():
		mat.set_shader_parameter("radius", a[0]); mat.set_shader_parameter("intensity", a[1]); mat.set_shader_parameter("max_dist", a[2]); mat.set_shader_parameter("max_px", a[3])
		return a[4]
	mat.set_shader_parameter("radius", 1.0 if day else 0.85); mat.set_shader_parameter("intensity", 1.2 if day else 1.3)
	mat.set_shader_parameter("max_dist", 42.0); mat.set_shader_parameter("max_px", 48.0)
	return 0.85 if day else 0.9   # how strongly it is multiplied in

## the layer that lays it over the main picture, as the browser game's aoMul: the blurred occlusion, enlarged smoothly from
## its half size, multiplied into the finished colours
const APPLY_SHADER := """
shader_type spatial;
render_mode unshaded, blend_mul, depth_draw_never, depth_test_disabled, cull_disabled, fog_disabled, shadows_disabled;
stencil_mode read, compare_greater, 3;   // (passes where 3 is greater than the mark: the savanna's grass blades, MoonShadow.GRASS, are left unshaded as there, and the gun in hand, MoonShadow.HAND)
uniform sampler2D ao_tex : filter_linear, repeat_disable;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;
uniform float strength = 0.9; uniform float flip = 0.0; uniform float exposure = 1.0;   // (screen to screen: the same way up)
uniform float ao_gamma = 2.2;
uniform float shown_mul = 0.0;   // (1.82.0) stage 1: m times what shows on the screen, as the owner's file multiplies it
%s
%s
%s
float apply(vec2 suv, mat4 ipm, mat4 iv) {
	float d0 = texture(depth_tex, suv).r;
	if (d0 <= 0.000001) return 1.0;   // nothing drawn, or the sky (Gfx.SKY_BACK)
	vec2 uv = vec2(suv.x, mix(suv.y, 1.0 - suv.y, flip));
	return mix(1.0, texture(ao_tex, uv).r, strength);
}
void vertex() { POSITION = vec4(VERTEX.xy, 0.0, 1.0); }
void fragment() {
	float m = apply(SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX);
	if (m >= 0.999) discard;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	ALBEDO = albedo_of(unshow(vec3(m))); ALPHA = 1.0;   // tone mapped on the way out, it comes to m itself: the multiplier
#else
	ALBEDO = vec3(pow(m, ao_gamma)); ALPHA = 1.0;   // (Forward+ multiplies the light before tone mapping: m on the screen is about m^gamma of the light)
	if (shown_mul > 0.5) {
		// stage 1 (1.82.0): three.js multiplied the finished picture, what shows, by m; m^gamma of the light darkens a dark
		// side more than that and the lit snow less (a ship's hull 10 shades darker than the owner's file at the quay).
		// What shows under this pixel when this layer comes is the solid world with the fog layer's fog over it (sh_under),
		// and the light there is the light that shows it (the fog layer wrote it so): the light that shows B * m is that
		// light times this, per channel
		// (the see-through things of stage 1's own wrote for this: Gfx.SHOWN_GLSL's shown)
		ALBEDO = sh_ao_r(sh_under(SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX), m);
	}
#endif
}
"""
