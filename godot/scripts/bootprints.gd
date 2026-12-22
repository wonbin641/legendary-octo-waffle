## (1.85.0) boot prints in stage 1's snow: the owner's "스테이지1은 걸어갔을때 발자국 남게해" (B-73). Where you walk on the
## snowy night of stage 1 (YardUltra.snowy: not on 1-1's and 1-2's plain night, which has no snow, nor anywhere else) each
## foot leaves a print, one foot and then the other: one with each step's sound and one halfway between (Player.on_print,
## 1.05 m apart walking and 1.3 m sprinting, half the sound's 2.1 m and 2.6 m), 11 cm either side of your way, its toe the
## way you face. A print is the pressed snow of a boot's sole: its rim and lugs darkest, the grooves between them and its
## middle channel lighter, the shank between ball and heel faint, a ring of snow pushed aside round it (sole(), a picture
## made once). It shows what is under it mixed toward a cold dark (TINT), over the lamps' pools of light as the owner's
## file would lay a mark over them: drawn after them (Gfx.PRIO_POOL, then Gfx.PRIO_PRINTS; before them a pool's light
## washed them out) and before everything else see-through (the snow falling in front of them is not darkened). On the web
## the picture under it is the colour shown and a plain mix does it (as a bullet hole's, Fx.decal). On a computer
## (Forward+) the light is linear, and where a pool's colour takes the snow to white its light is far past white, so no mix
## toward the dark shows there (the first try: the trail vanished under every lamp): PRINT_SHADER works out the light
## under it (the picture of the solid world, and what each pool added: lamps(), the pools' own material and places) and
## mixes in what brings it to the shown mix, the fog and the occlusion as the pools have them. 120 are kept, the oldest reused first; each stays
## whole for 40 s and the falling snow fills it over the next 20. None where there is a roof over you (no snow under it), none
## overhanging an edge (the ground under its toe and heel as under its middle), none on top of the last one of the same
## foot (pushing against a wall). Drawn as one mesh made again when a print is added (and every half second while some
## fade), as the bullet holes are: a mesh made afresh always reaches the screen on the web, where one changed in place
## does not always (Fx). No random numbers drawn: a print's small turn, size and depth come from its count, so the
## fights' random numbers are as they were
class_name BootPrints extends MeshInstance3D

const MAX := 120                 # prints kept
const WHOLE := 40.0              # seconds a print stays as it was made
const FILL := 20.0               # then the snow fills it over these
const SIDE := 0.11               # each foot this far from the middle of the way (m)
const QUAD := Vector2(0.14, 0.33)   # the picture's size on the ground (m): the sole 11.2 cm across and 31 cm long, a margin round it
const TOE_OUT := 0.10            # each foot turned out this much (rad, about 6°)
const TINT := Color(0.10, 0.13, 0.20, 0.6)   # the cold dark it mixes toward (as a colour, its light 0.010, 0.016, 0.033), and how far at most
const ROOF := 6.0                # anything over you lower than this (m) is a roof: no snow under it

var on := false        # stage 1's snowy night is up (World.build_stage)
var marks: Array = []  # [Vector3 where, Vector3 forward, bool left, float made (clock), float depth]
var made := 0          # prints made since the stage was built (what each one's small differences come from)
var clock := 0.0
var _left := false     # the foot the next print is of
var _due := 0.0        # (the fading ones made again every half second)
var _arr: ArrayMesh

func _init() -> void:
	name = "BootPrints"; _arr = ArrayMesh.new(); mesh = _arr
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	material_override = material()

## the material: the sole's picture (white, its alpha the print) toward the cold dark, its alpha by each print's vertex
## colour. On a computer PRINT_SHADER, on the web a plain mix
static func material() -> Material:
	if Gfx.fplus:
		if _sh == null: _sh = Shader.new(); _sh.code = PRINT_SHADER % Gfx.SHOWN_GLSL
		var sm := ShaderMaterial.new(); sm.shader = _sh; sm.render_priority = Gfx.PRIO_PRINTS
		sm.set_shader_parameter("tex", sole()); sm.set_shader_parameter("tint", TINT)
		return YardUltra.ao_aware(sm)   # (it reads the occlusion's m as the pools do)
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.vertex_color_use_as_albedo = true
	m.albedo_texture = sole(); m.albedo_color = TINT; m.render_priority = Gfx.PRIO_PRINTS
	return m
## (Forward+) what shows under it is B (the solid world as shown, with the fog layer's fog: Gfx.SHOWN_GLSL's sh_under), and
## over it the pools of lamplight as three.js adds them, Bp; it should show D, Bp mixed toward the dark (fogged as a
## see-through thing is) by its alpha, then multiplied by the occlusion's m as all of stage 1 is. The light there now (L):
## the solid world's (or what shows B where the fog lifts it), and what each pool wrote over it (Gfx.SHOWN_GLSL's shown()
## with SHOWN_ADD, as YardUltra.pool's material has it: its colour and picture, at the same place under the same lamp).
## It should be T, the light that shows D (as the pools write it for the occlusion's multiply). Mixed in: what is there
## times k, the least of T over L in the three channels, plus what T needs on top of L k. Off the pools L is what is
## there, nearly, and the mix nearly a multiply, so the moon's shadow, laid over the picture after B was copied, stays
## under the boot. Under a pool, where what shows is white (Bp 1 in a channel), the light is far past white and the guess of
## it a little off, and a multiply of it showed the error: yellow boots under the lamps (and blue ones where the guess
## erred the other way). There k goes to 0, and the boot is T itself
const PRINT_SHADER := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_disable;
uniform vec4 tint : source_color = vec4(0.1, 0.13, 0.2, 0.6);
uniform sampler2D pool_tex : source_color, filter_linear_mipmap, repeat_disable, hint_default_black;
uniform vec4 pool_col : source_color = vec4(0.0);
uniform vec2 pool_at[24];
uniform int pool_n = 0;
uniform float pool_half = 11.0;
%s
varying float dist; varying float depth; varying vec2 wxz;
void vertex() { vec3 vp = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz; dist = length(vp); depth = -vp.z; wxz = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz; }
void fragment() {
	float a = texture(tex, UV).a * COLOR.a * tint.a;
	if (a <= 0.002) discard;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	ALBEDO = tint.rgb; ALPHA = a;   // (unused: the web draws a plain mix, material())
#else
	vec3 B = sh_under(SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX);
	float m = sh_ao_m(SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX);
	vec3 r = m < 1.0 ? max(sh_ao_r(B, m), vec3(1e-4)) : vec3(1.0);
	vec3 lb = sh_unshow(B);
	vec3 L = max(texture(sh_screen, SCREEN_UV).rgb, lb);
	vec3 Bp = B;
	for (int i = 0; i < min(pool_n, 24); i++) {
		vec2 d = wxz - pool_at[i];
		if (abs(d.x) >= pool_half || abs(d.y) >= pool_half) continue;
		vec4 pc = pool_col * texture(pool_tex, d / (2.0 * pool_half) + 0.5);
		vec3 sc = sh_show_fog(pc.rgb, dist, depth); float pa = min(pc.a, 1.0);
		vec3 lit = min(B + sc * pa, vec3(1.0));
		L += (m < 1.0 ? sh_unshow(lit * m) / r : sh_unshow(lit)) - lb;
		Bp = min(Bp + sc * pa, vec3(1.0));
	}
	vec3 D = mix(Bp, sh_show_fog(tint.rgb, dist, depth), a);
	vec3 T = m < 1.0 ? sh_unshow(D * m) / r : sh_unshow(D);
	vec3 q = T / max(L, vec3(1e-5));
	float k = clamp(min(q.r, min(q.g, q.b)), 0.0, 1.0) * (1.0 - smoothstep(0.93, 0.995, max(Bp.r, max(Bp.g, Bp.b))));
	if (k > 0.985) discard;
	ALBEDO = max(T - L * k, vec3(0.0)) / (1.0 - k); ALPHA = 1.0 - k;
#endif
}
"""
## the stage's pools of lamplight, for PRINT_SHADER: their material (YardUltra.pool's: its colour and picture) and where
## they lie (their transforms, on 22 m squares)
func lamps(pool: Material, at: Array, size := 22.0) -> void:
	var sm := material_override as ShaderMaterial
	if sm == null: return
	var xz := PackedVector2Array()
	for t: Transform3D in at: xz.push_back(Vector2(t.origin.x, t.origin.z))
	var n := mini(xz.size(), 24); xz.resize(24)
	sm.set_shader_parameter("pool_at", xz); sm.set_shader_parameter("pool_n", n); sm.set_shader_parameter("pool_half", size * 0.5)
	if pool is ShaderMaterial:
		sm.set_shader_parameter("pool_col", (pool as ShaderMaterial).get_shader_parameter("albedo")); sm.set_shader_parameter("pool_tex", (pool as ShaderMaterial).get_shader_parameter("tex"))
static var _sh: Shader = null

## a new stage: none left, and on or off for it
func reset(snow: bool) -> void:
	on = snow; marks.clear(); made = 0; _left = false; clock = 0.0; _due = 0.0; _arr.clear_surfaces(); visible = snow
	if material_override is ShaderMaterial: (material_override as ShaderMaterial).set_shader_parameter("pool_n", 0)   # (the stage's pools: lamps())

## a foot comes down at `p` (where you stand, your feet's height) facing along `yaw`: its print, if the snow takes one there
func step(p: Vector3, yaw: float) -> bool:
	if not on: return false
	var fwd := Vector3(-sin(yaw), 0.0, -cos(yaw)); var right := Vector3(-fwd.z, 0.0, fwd.x)
	var left := _left; _left = not _left
	var turn := (-TOE_OUT if left else TOE_OUT) + (_hash(made, 1) - 0.5) * 0.12
	return _press(p + right * (-SIDE if left else SIDE), p.y, fwd.rotated(Vector3.UP, -turn), left)

## (1.95.0) a print just where a foot is seen to come down, the way it points: the hero's own, from behind (View3)
func press(at: Vector3, yaw: float, left: bool) -> bool:
	return on and _press(at, at.y, Vector3(-sin(yaw), 0.0, -cos(yaw)), left)

func _press(at: Vector3, py: float, f: Vector3, left: bool) -> bool:
	for i in range(marks.size() - 1, maxi(-1, marks.size() - 3), -1):   # the last print of this foot, if it is where this one would be
		var mk: Array = marks[i]
		if mk[2] == left and (mk[0] as Vector3).distance_to(at) < 0.35: return false
	if Phys.ceil_at(at.x, py, at.z, 0.0, 1.0) < py + ROOF: return false
	for k: float in [-0.13, 0.13]:   # its toe and heel on the same ground as its middle
		var q := at + f * k
		if absf(Phys.ground_at(q.x, py + 0.3, q.z, 0.0) - py) > 0.04: return false
	var mk2 := [Vector3(at.x, py + 0.015, at.z), f, left, clock, 0.85 + _hash(made, 2) * 0.15]
	if marks.size() >= MAX: marks.remove_at(0)
	marks.push_back(mk2); made += 1
	_build()
	return true

## how dark a print still is (1 as made, 0 filled)
func depth_of(mk: Array) -> float:
	var age := clock - float(mk[3])
	return float(mk[4]) * (1.0 - smoothstep(WHOLE, WHOLE + FILL, age))

func _process(dt: float) -> void:
	if not on or marks.is_empty(): return
	clock += dt; _due -= dt
	var n := 0
	while n < marks.size() and clock - float(marks[n][3]) >= WHOLE + FILL: n += 1
	if n > 0: marks = marks.slice(n); _build(); return
	if _due <= 0.0 and clock - float(marks[0][3]) > WHOLE: _due = 0.5; _build()

func _build() -> void:
	_arr.clear_surfaces()
	var n := marks.size()
	if n == 0: return
	var vx := PackedVector3Array(); vx.resize(n * 4); var uv := PackedVector2Array(); uv.resize(n * 4)
	var col := PackedColorArray(); col.resize(n * 4); var idx := PackedInt32Array(); idx.resize(n * 6)
	for i in n:
		var mk: Array = marks[i]; var o: Vector3 = mk[0]; var f: Vector3 = mk[1]; var r := Vector3(-f.z, 0.0, f.x)
		var s := 0.96 + _hash(i + made - n, 3) * 0.08
		var hl := f * (QUAD.y * 0.5 * s); var hw := r * (QUAD.x * 0.5 * s); var j := i * 4
		vx[j] = o + hl - hw; vx[j + 1] = o + hl + hw; vx[j + 2] = o - hl + hw; vx[j + 3] = o - hl - hw
		var u0 := 1.0 if mk[2] else 0.0; var u1 := 1.0 - u0   # (a left boot the right one turned over: its inner side the other way)
		uv[j] = Vector2(u0, 0); uv[j + 1] = Vector2(u1, 0); uv[j + 2] = Vector2(u1, 1); uv[j + 3] = Vector2(u0, 1)
		var c := Color(1, 1, 1, depth_of(mk)); col[j] = c; col[j + 1] = c; col[j + 2] = c; col[j + 3] = c
		var t := i * 6; idx[t] = j; idx[t + 1] = j + 1; idx[t + 2] = j + 2; idx[t + 3] = j; idx[t + 4] = j + 2; idx[t + 5] = j + 3
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = vx; a[Mesh.ARRAY_TEX_UV] = uv; a[Mesh.ARRAY_COLOR] = col; a[Mesh.ARRAY_INDEX] = idx
	_arr.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)

## a number in [0, 1) from a print's count (its small differences: no random numbers drawn)
static func _hash(i: int, k: int) -> float:
	var h := (i * 374761393 + k * 668265263) & 0x7fffffff
	h = ((h ^ (h >> 13)) * 1274126177) & 0x7fffffff
	return float(h & 0xffff) / 65536.0

## the sole's picture, made once: 72 by 170 texels over the 14 by 33 cm of QUAD (a right boot, its toe at the top, its inner
## side on the left; a left boot is it turned over). Alpha: the rim and the lugs 1, the grooves and the middle channel 0.55,
## the shank 0.32, the ring of pushed snow 0.12, with grain
static var _sole: ImageTexture = null
static func sole() -> ImageTexture:
	if _sole != null: return _sole
	const W := 72; const H := 170
	var img := Image.create(W, H, false, Image.FORMAT_RGBA8)
	for py in H:
		for px in W:
			var x := (px + 0.5) / W * 14.0 - 7.0; var y := (py + 0.5) / H * 33.0 - 1.0   # (cm: across, + outward; back from the toe's tip)
			var a := sole_alpha(x, y) * (0.9 + 0.1 * _hash(px * 977 + py, 7))
			img.set_pixel(px, py, Color(1, 1, 1, clampf(a, 0.0, 1.0)))
	img.generate_mipmaps()
	_sole = ImageTexture.create_from_image(img)
	return _sole
## the print's alpha at (x, y) cm on a right boot's sole
static func sole_alpha(x: float, y: float) -> float:
	var fore := _ell(x - 0.2, y - 9.6, 5.6, 9.8)   # the ball and the toe
	var heel := maxf(_ell(x - 0.35, y - 26.6, 4.4, 4.4), 22.6 - y)   # the heel, its front straight
	var shank := maxf(maxf(absf(y - 20.6) - 2.3, -1.9 - x), x - 4.0)   # between them, narrower on the inner side (the arch)
	var d := minf(fore, heel)
	var a := 0.0
	var inside := smoothstep(0.3, -0.3, d)
	if inside > 0.0:
		var lug: bool = (fposmod(y - 22.6, 2.0) < 1.15) if heel < fore else (fposmod(y - 1.2, 2.3) < 1.3)   # (the heel's lugs 2 cm apart, the ball's 2.3)
		var groove := absf(x - 0.25) < 0.45 and d < -0.9
		var rim := d > -0.85
		a = inside * (1.0 if rim or (lug and not groove) else 0.55)
	a = maxf(a, smoothstep(0.3, -0.3, shank) * 0.32)
	return maxf(a, smoothstep(1.2, 0.2, minf(d, shank)) * 0.12)
## an ellipse's distance, near enough (cm; below 0 inside)
static func _ell(dx: float, dy: float, rx: float, ry: float) -> float:
	return (Vector2(dx / rx, dy / ry).length() - 1.0) * minf(rx, ry)
