class_name DuelMarks
extends Node3D
## What stage 1-3's duel shows on the ground ((다음 버전), Duel): where his next blow falls, as he winds up for it. A fan before him
## for his cuts, a lane for his rush, a ring round him for his whirl; filled from his feet outward in just the time that is
## left. In the game's own warning colours (Tele): yellow for what your blade can hold off, red for what it can not, and that
## one is striped as well, so that it is never told by colour alone. A dark edge and a shade under it all keep it plain on the
## ring's yellow paint too. And the light of two blades meeting.

const SHADER := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;
uniform int shape = 0;           // 0 a fan, 1 a lane, 2 a ring
uniform float ext = 3.0;         // how far the sheet goes from its middle (m)
uniform float m_r = 3.0;           // how far the blow reaches (m)
uniform float m_w = 1.0;           // half as wide: the fan's angle (rad), the lane (m)
uniform float m_u = 0.0;           // how much of its time is gone, 0..1
uniform float beat = 1.0; uniform float show = 1.0; uniform float stripes = 0.0;
uniform vec3 hue = vec3(1.0);
varying vec2 v_p;
%s
void vertex() { VERTEX.xz *= ext; v_p = VERTEX.xz; }
void fragment() {
	float r = m_r; float w = m_w; float u = m_u;
	vec2 p = v_p; float l = length(p); float d; float q;
	if (shape == 0) { float a = abs(atan(p.x, p.y)); float s = a < w ? 0.0 : (a - w < 1.57 ? l * sin(a - w) : l); d = max(l - r, a < w ? -l * sin(min(w - a, 1.57)) : s); q = l / r; }
	else if (shape == 1) { d = max(abs(p.x) - w, max(-p.y - 0.35, p.y - r)); q = max(p.y, 0.0) / r; }
	else { d = l - r; q = l / r; }
	float px = max(fwidth(l), 0.004); float in_ = 1.0 - smoothstep(-px, px, d); float edge = 1.0 - smoothstep(0.03, 0.09 + px, d); if (edge <= 0.0) discard;
	float rim = 1.0 - smoothstep(0.045, 0.045 + px * 1.5, -d); float done = 1.0 - smoothstep(u - px / r, u + px / r, q); float front = (1.0 - smoothstep(0.02, 0.05 + px, abs(q - u) * r)) * step(0.02, u) * step(u, 0.995);
	float st = mix(1.0, 0.35 + 0.65 * smoothstep(0.42, 0.5, abs(fract((p.x + p.y) * 1.35) - 0.5) * 2.0), stripes);
	float a = max(max(rim * mix(0.6, 1.0, beat), front * 0.8), mix(0.09, 0.34, done) * st) * in_ * show;
	vec3 c = mix(hue, vec3(1.0), 0.25 * rim * beat + 0.3 * front);
	float under = max(0.62 * edge * smoothstep(-0.16, -0.05, d), 0.34 * in_) * show; float sum = a + under * (1.0 - a); c *= a / max(sum, 0.001); a = sum;   // (over a shade of its own)
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
	vec4 sh_ = shown(c, a, SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX); ALBEDO = sh_.rgb; ALPHA = sh_.a;
#else
	ALBEDO = albedo_of(unshow(c)); ALPHA = a;
#endif
}
"""
static var _sh: Shader = null
var sheet: MeshInstance3D; var mat: ShaderMaterial; var light: OmniLight3D
var on := 0.0; var clock := 0.0; var lit := 0.0

func _init() -> void:
	name = "DuelMarks"
	if _sh == null: _sh = Shader.new(); _sh.code = SHADER % (Gfx.ALBEDO_GLSL + "uniform float exposure = 1.0;\n" + Gfx.UNSHOW_GLSL + Gfx.SHOWN_GLSL)
	mat = ShaderMaterial.new(); mat.shader = _sh; mat.render_priority = 1; mat.set_shader_parameter("exposure", Gfx.exposure(Fx.exposure))
	var pm := PlaneMesh.new(); pm.size = Vector2(2, 2); sheet = MeshInstance3D.new(); sheet.name = "Sheet"; sheet.mesh = pm; sheet.material_override = mat; sheet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; sheet.custom_aabb = AABB(Vector3(-11, -0.2, -11), Vector3(22, 0.4, 22)); sheet.visible = false; add_child(sheet)
	light = OmniLight3D.new(); light.omni_range = 7.0; light.shadow_enabled = false; light.light_energy = 0.0; light.visible = false; add_child(light)

## each frame: what he is about to do (Duel.mark), as long as he is about to
func step(dt: float, d: Duel) -> void:
	clock += dt; var m := d.mark; var want := 0.0 if m.is_empty() else 1.0; on = move_toward(on, want, dt / (0.05 if want > on else 0.12))
	if not m.is_empty():
		var red: bool = m.red; var c := Tele.DANGER if red else Tele.NOTICE; var r: float = m.r; var u: float = m.u
		sheet.position = (m.at as Vector3) + Vector3(0.0, 0.034, 0.0); sheet.rotation.y = m.yaw
		mat.set_shader_parameter("shape", ["fan", "lane", "ring"].find(m.shape)); mat.set_shader_parameter("ext", r + 0.4); mat.set_shader_parameter("m_r", r); mat.set_shader_parameter("m_w", m.w); mat.set_shader_parameter("m_u", u); mat.set_shader_parameter("beat", Tele.beat(u, clock)); mat.set_shader_parameter("stripes", 1.0 if red else 0.0); mat.set_shader_parameter("hue", Vector3(c.r, c.g, c.b))
	mat.set_shader_parameter("show", on); sheet.visible = on > 0.01
	lit = maxf(0.0, lit - dt / 0.16); light.light_energy = lit * lit * 1.3; light.visible = lit > 0.0

## two blades met there: a flash of light on both of you
func flash(at: Vector3, k: float, blue := false) -> void:
	light.position = at; light.light_color = Color(0.45, 0.62, 1.0) if blue else Color(1.0, 0.93, 0.88); lit = clampf(0.6 + 0.4 * k, 0.0, 1.4)

## ... its sheet made ready as the stage begins, too small to see (Fx.unseen)
func warm() -> Array: return RhinoArt.tiny([[sheet.mesh, sheet, sheet.layers]])
