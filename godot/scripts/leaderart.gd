class_name LeaderArt
## The North's leader ((다음 버전), the owner's: "가장 최근사진 10장을 참고하여 김정은도 만들어"): the shape measured from the ten
## pictures and what he looks like laid on from them (tools/leader makes the three meshes, the two pictures and the two
## statues in art/leader). He has the hero's 23 bones, so he walks, aims and falls as they do (Hero, Trooper).
## The statues: his own and his grandfather's, the same sculpture in bronze, as high as the palace's court asks (Palace).

const _R := [Vector3(0, 0.9, 0), Vector3(0, 1.02, 0), Vector3(0, 1.2, 0.02), Vector3(0, 1.43, 0.03), Vector3(0, 1.505, 0.02), Vector3(0, 1.6, 0.06), Vector3(0, 1.5, 0.08),
	Vector3(-0.03, 1.4, 0.03), Vector3(-0.19, 1.385, 0.062), Vector3(-0.272, 1.088, 0.045), Vector3(-0.298, 0.84, -0.016), Vector3(0.03, 1.4, 0.03), Vector3(0.19, 1.385, 0.062), Vector3(0.272, 1.088, 0.045), Vector3(0.298, 0.84, -0.016),
	Vector3(-0.11, 0.87, 0), Vector3(-0.118, 0.47, 0.02), Vector3(-0.143, 0.085, 0.048), Vector3(-0.147, 0.034, -0.09), Vector3(0.11, 0.87, 0), Vector3(0.118, 0.47, 0.02), Vector3(0.143, 0.085, 0.048), Vector3(0.147, 0.034, -0.09)]   # (sculpt.py's rest)
const LOOK := {"k": 1.0, "hand": 1.06, "foot": 1.0, "limb": 1.0, "slack": 0.12, "rest": _R}

static var _m := {}; static var _sh: Shader = null; static var _bronze: ShaderMaterial = null
static func mesh(i: int) -> Mesh:
	if not _m.has(i): _m[i] = load("res://art/leader/leader_%d.res" % i)
	return _m[i]
static func statue(who: String) -> Mesh: return load("res://art/leader/statue_%s.res" % who)

const BODY := """
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx, fog_disabled%s;
stencil_mode write, compare_always, 2;
#define SKINNED %d
uniform vec4 bones[69];
uniform sampler2D skin_tex : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D bump_tex : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform float flash = 0.0;
varying vec3 rp; varying vec3 wn;
%s
vec3 lin(vec3 s) { return mix(s / 12.92, pow((s + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), s)); }
void vertex() {
	rp = VERTEX;
#if SKINNED
	vec4 v = vec4(VERTEX, 1.0); ivec4 b = ivec4(CUSTOM0 + 0.5) * 3; vec4 w = CUSTOM1;
	vec4 r0 = bones[b.x] * w.x + bones[b.y] * w.y + bones[b.z] * w.z + bones[b.w] * w.w;
	vec4 r1 = bones[b.x + 1] * w.x + bones[b.y + 1] * w.y + bones[b.z + 1] * w.z + bones[b.w + 1] * w.w;
	vec4 r2 = bones[b.x + 2] * w.x + bones[b.y + 2] * w.y + bones[b.z + 2] * w.z + bones[b.w + 2] * w.w;
	VERTEX = vec3(dot(r0, v), dot(r1, v), dot(r2, v)); vec3 n = NORMAL; vec3 t = TANGENT;
	NORMAL = normalize(vec3(dot(r0.xyz, n), dot(r1.xyz, n), dot(r2.xyz, n))); TANGENT = normalize(vec3(dot(r0.xyz, t), dot(r1.xyz, t), dot(r2.xyz, t))); BINORMAL = cross(NORMAL, TANGENT);
#endif
	wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}
void fragment() {
	vec3 k = texture(bump_tex, UV).rgb; vec2 s = k.rg * 2.0 - 1.0; float kind = COLOR.g;
#if SKINNED
	NORMAL = normalize(NORMAL + (TANGENT * s.x + BINORMAL * s.y) * 0.45);
	vec3 base = lin(texture(skin_tex, UV).rgb); float rough = 0.9; float spec = 0.25;
	if (kind < 0.1) base = pow(base, vec3(0.86)) * 1.15;                       // the suit: the pictures' own dark charcoal, a little opened up
	else if (kind < 0.3) { rough = 0.28; spec = 0.5; }                         // the shoes
	else if (kind < 0.6) { float dark = 1.0 - smoothstep(0.03, 0.09, dot(base, vec3(0.33))); rough = mix(0.5, 0.42, dark); spec = 0.4; BACKLIGHT = vec3(0.05, 0.014, 0.008) * (1.0 - dark); }   // skin and hair
	ALBEDO = albedo_of(base); ROUGHNESS = rough; SPECULAR = spec; AO = 1.0; EMISSION = albedo_of(vec3(0.6, 0.35, 0.2) * flash);
#else
	NORMAL = normalize(NORMAL + (TANGENT * s.x + BINORMAL * s.y) * (kind > 0.3 && kind < 0.6 ? 0.5 : 0.35));
	vec4 a = texture(noise_tex, rp.xy * 0.9 + rp.z); vec4 c = texture(noise_tex, vec2(rp.x + rp.z, rp.y * 0.25) * 2.0);   // bronze: rubbed bright where it stands out, dark and green down in its folds
	float lum = dot(texture(skin_tex, UV).rgb, vec3(0.33)); float up = smoothstep(-0.4, 0.8, wn.y); float deep = clamp((0.86 - k.b) * 2.6, 0.0, 1.0);
	vec3 base = mix(lin(vec3(0.62, 0.42, 0.20)), lin(vec3(0.80, 0.58, 0.29)), up * 0.6 + a.b * 0.4); base *= kind > 0.3 && kind < 0.6 ? mix(0.42, 1.0, smoothstep(0.06, 0.42, lum)) : 0.92;
	base = mix(base, lin(vec3(0.20, 0.13, 0.07)), deep * 0.75); base = mix(base, lin(vec3(0.33, 0.42, 0.34)), smoothstep(0.6, 0.85, c.b) * 0.18);
	ALBEDO = albedo_of(base); METALLIC = 0.55; ROUGHNESS = 0.36 + 0.2 * a.b + deep * 0.2; SPECULAR = 0.55; AO = 1.0;
#endif
}
"""
static func _made(skinned: bool) -> ShaderMaterial:
	var sh := Shader.new(); sh.code = BODY % [", shadows_disabled" if Gfx.fplus and skinned else "", 1 if skinned else 0, Gfx.ALBEDO_GLSL]; var m := ShaderMaterial.new(); m.shader = sh
	m.set_shader_parameter("skin_tex", load("res://art/leader/leader_skin.webp")); m.set_shader_parameter("bump_tex", load("res://art/leader/leader_bump.webp")); m.set_shader_parameter("noise_tex", RaceArt.noise_tex()); return m
static func skin() -> ShaderMaterial:
	if _sh == null: _sh = _made(true).shader
	var m := ShaderMaterial.new(); m.shader = _sh; m.set_shader_parameter("skin_tex", load("res://art/leader/leader_skin.webp")); m.set_shader_parameter("bump_tex", load("res://art/leader/leader_bump.webp")); return m
static func bronze() -> ShaderMaterial:
	if _bronze == null: _bronze = _made(false)
	return _bronze
