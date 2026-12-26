class_name GiantTiny
extends RefCounted
## His wife no bigger than a fingernail is broad ((다음 버전), the owner's: "작아지는 약을 먹어서 사람귀에 들어갈 만큼 작아져서 귀속에서 명령을 내리는데"):
## what is seen of the 주인공 from as near as that. Their gloved hand laid to the edge of her cage; the same hand before their
## face; and their ear, one cup of the headset pushed back off it, with her in its hollow. All of it is a hundred times
## life-size (a centimetre is a metre here), so that she, her light and her shadow go on as they do everywhere else. What is far
## behind is out of the lens's focus: the storage's bottles are discs of light on a dome. The hand and the ear are made by
## tools/wife/near.py from MakeHuman's free body.

const K := 100.0                              # how many times life-size
const TIP := Vector3(0.28, 4.67, 13.55)       # over the pad of the longest finger, near its end (the hand's own space: +z along the fingers, +x toward the thumb, the palm up)
const PALM := Vector3(-0.35, 2.10, 0.75)      # the middle of the palm
const SEAT := Vector3(0.60, -0.80, 0.80)      # the crest of the little hill at the ear's hollow, over the lobe (the ear's: +x out of the head, -z the way they look)
const EDGE := 13.2                            # how far out from the bars the band they stand on is flat
const GAP := TAU * GiantCage.R / GiantCage.BARS * K   # from one bar to the next

## what is round about, far out of focus: his shelves' bottles, amber on the one side and blue on the other
const ABOUT := """
uniform float lit = 1.0; uniform float turn_ = 0.0;
float h1(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
vec3 discs(vec3 d, vec2 cell, float seed, float big, float soft) {
	float az = atan(d.x, -d.z) + turn_; float el = asin(clamp(d.y, -1.0, 1.0)); vec2 i0 = floor(vec2(az, el) / cell); vec3 s = vec3(0.0);
	for (int a = -1; a <= 1; a++) for (int b = -1; b <= 1; b++) {
		vec2 i = i0 + vec2(float(a), float(b)); float k = h1(i + seed); if (k < 0.30) continue;
		vec2 o = (i + 0.5 + (vec2(h1(i + seed + 5.7), h1(i + seed + 9.2)) - 0.5) * 0.7) * cell; float r = big * mix(0.62, 1.0, h1(i + seed + 3.1)); float l = length(vec2((az - o.x) * cos(el), el - o.y)); float side = smoothstep(-0.30, 0.30, sin(o.x - turn_) + (h1(i + seed + 1.3) - 0.5) * 0.35);
		vec3 c = mix(mix(vec3(1.0, 0.50, 0.12), vec3(1.0, 0.72, 0.36), h1(i + seed + 2.2)), mix(vec3(0.16, 0.22, 1.0), vec3(0.34, 0.46, 1.0), h1(i + seed + 4.4)), side); s += c * pow(k, 2.5) * smoothstep(r, r - soft, l) * (0.72 + 0.28 * smoothstep(r - soft * 4.0, r - soft, l)) * smoothstep(-0.42, -0.16, o.y) * smoothstep(1.05, 0.62, o.y);
	}
	return s;
}
vec3 dim(vec3 d) { float w = smoothstep(-0.9, 0.9, d.x); vec3 c = mix(vec3(0.150, 0.078, 0.030), vec3(0.040, 0.042, 0.140), w) * (0.30 + 0.70 * exp(-pow((d.y - 0.18) / 0.42, 2.0))); return c * smoothstep(-0.85, 0.15, d.y) + vec3(0.010, 0.009, 0.015); }
"""
const BACK := """
shader_type spatial;
render_mode unshaded, cull_front, depth_draw_never, fog_disabled, shadows_disabled;
varying vec3 way;
//ALBEDO
""" + ABOUT + """
void vertex() { way = VERTEX; }
void fragment() { vec3 d = normalize(way); ALBEDO = albedo_of((dim(d) + discs(d, vec2(0.150, 0.165), 3.0, 0.062, 0.012) * 0.62 + discs(d, vec2(0.235, 0.260), 41.0, 0.092, 0.016) * 0.40) * lit); }
"""
const FROM_SIDES := """
varying vec3 still; varying vec3 lies; varying vec3 at_;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform vec4 on_it = vec4(0.0);   // where she stands or sits on it, and how much of the light she keeps from it
void vertex() { still = VERTEX; lies = NORMAL; at_ = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
// a tile laid on from the three sides: how it leans (as a shift of the way out, in the thing's own space), and its third number
vec4 laid(sampler2D t, vec3 p, vec3 w, float k) {
	vec3 a = texture(t, p.zy * k).rgb; vec3 b = texture(t, p.xz * k + 0.31).rgb; vec3 c = texture(t, p.xy * k + 0.67).rgb; vec2 u = a.rg - 0.5; vec2 v = b.rg - 0.5; vec2 q = c.rg - 0.5; return vec4(vec3(0.0, u.y, u.x) * w.x + vec3(v.x, 0.0, v.y) * w.y + vec3(q.x, q.y, 0.0) * w.z, a.b * w.x + b.b * w.y + c.b * w.z);
}
vec3 thirds(vec3 n) { vec3 w = pow(abs(n), vec3(5.0)); return w / (w.x + w.y + w.z); }
float under_her(vec3 p) { vec3 d = p - on_it.xyz; return 1.0 - on_it.w * exp(-dot(d, d * vec3(1.0, 0.6, 1.0)) / 0.075); }
// a height told across the screen, as a lean of the surface
vec3 raised(vec3 n, vec3 v, float h) { vec3 x = dFdx(v); vec3 y = dFdy(v); vec3 a = cross(y, n); vec3 b = cross(n, x); float d = dot(x, a); vec3 g = sign(d) * (dFdx(h) * a + dFdy(h) * b); return abs(d) > 1e-9 ? normalize(abs(d) * n - g) : n; }
"""
## a glove: leather with a second leather on the palm, a strap round the wrist, the sleeve it goes into (which of them: COLOR.b)
const GLOVE := """
shader_type spatial;
render_mode cull_back, specular_schlick_ggx, fog_disabled;
uniform sampler2D grain_tex : filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D wool_tex : filter_linear_mipmap_anisotropic, repeat_enable;
//ALBEDO
""" + FROM_SIDES + ABOUT + """
void fragment() {
	vec3 w = thirds(lies); float ao = COLOR.r; float fold = COLOR.g; float what = COLOR.b; float rub = COLOR.a; float cloth = smoothstep(0.80, 0.90, what); float strap = smoothstep(0.45, 0.56, what) * (1.0 - cloth); float px = length(fwidth(still)); float near = clamp(1.3 - px * 9.0, 0.0, 1.0);
	float big = texture(noise_tex, still.xz * 0.045).b * 0.6 + texture(noise_tex, still.zy * 0.11 + 0.4).b * 0.4; vec4 g = laid(grain_tex, still, w, 0.62); vec4 g2 = laid(grain_tex, still.zxy, w.zxy, 1.9); vec4 k = laid(wool_tex, still, w, 0.52); g2.xyz = g2.yzx;
	float pin = UV.x; float patch_ = smoothstep(-0.02, 0.03, pin); vec3 base = mix(vec3(0.0165, 0.0180, 0.0215), vec3(0.0265, 0.0245, 0.0240), patch_); base *= (0.62 + 0.62 * g.w) * (0.80 + 0.40 * big); base = mix(base, base * 2.1 + 0.004, smoothstep(0.52, 0.92, rub * 0.75 + g.w * 0.30) * 0.55); base *= 1.0 - 0.55 * fold;
	vec3 lean = g.xyz * 1.05 + g2.xyz * 0.42 * near; float rough = mix(0.60, 0.44, smoothstep(0.35, 0.9, rub)) + 0.10 * (1.0 - g.w); float spec = 0.42;
	base = mix(base, vec3(0.0150, 0.0165, 0.0195) * (0.5 + 0.9 * k.w), strap); base = mix(base, vec3(0.022, 0.032, 0.054) * (0.55 + 0.9 * k.w), cloth); lean = mix(lean, k.xyz * 1.3, max(strap, cloth)); rough = mix(rough, 0.86, max(strap, cloth)); spec = mix(spec, 0.2, max(strap, cloth));
	vec3 n = normalize(NORMAL); float edge = 0.045 * smoothstep(-0.015, 0.035, pin) - 0.03 * exp(-pow((pin - 0.265) / 0.05, 2.0)) + 0.03 * smoothstep(-0.02, 0.03, UV.y); n = raised(n, VERTEX, edge * near); base *= 1.0 - 0.6 * exp(-pow((pin + 0.012) / 0.020, 2.0)) * near;
	n = normalize(n + (VIEW_MATRIX * MODEL_MATRIX * vec4(lean, 0.0)).xyz); NORMAL = n; float sh = under_her(at_); base *= sh; float nv = clamp(dot(n, VIEW), 0.0, 1.0); vec3 r = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, n), 0.0)).xyz;
	ALBEDO = albedo_of(base); ROUGHNESS = rough; SPECULAR = spec; AO = ao * sh; AO_LIGHT_AFFECT = 0.35; EMISSION = albedo_of(dim(r) * (0.055 + 0.75 * pow(1.0 - nv, 4.0)) * (0.6 + 0.8 * g.w) * ao * sh * (1.0 - 0.6 * max(strap, cloth)) * lit);
}
"""
const THREAD := """
shader_type spatial;
render_mode cull_back, fog_disabled;
//ALBEDO
""" + FROM_SIDES + """
void fragment() { float t = texture(noise_tex, still.xz * 1.9).b; ALBEDO = albedo_of(vec3(0.300, 0.176, 0.052) * (0.45 + 0.9 * t) * under_her(at_)); ROUGHNESS = 0.7; SPECULAR = 0.3; AO = 0.8; AO_LIGHT_AFFECT = 0.4; }
"""
## skin from a hand's breadth off: its pores, its down, the red the light goes through where it is thin (COLOR: how open, how thin,
## beard or hair, how red)
const SKIN := """
shader_type spatial;
render_mode cull_back, fog_disabled;
uniform sampler2D pore_tex : filter_linear_mipmap_anisotropic, repeat_enable; uniform vec3 tone = vec3(0.527, 0.266, 0.144); uniform vec3 hair = vec3(0.013, 0.010, 0.008); uniform vec3 behind = vec3(0.0, 0.0, 1.0); uniform vec3 behind_ = vec3(1.0, 0.8, 0.6); uniform float beard = 1.0;
varying vec4 wet_; varying float hollow_;
//ALBEDO
""" + FROM_SIDES + ABOUT + """
// the hairs of a beard some days old, one to a square, each with its own root, length and way (downwards for the most part), thinner to its end: how much of one lies here
float shaven(vec2 q, float px, float s) {
	float o = 0.0; vec2 b = floor(q);
	for (int k = 0; k < 9; k++) {
		vec2 i = b + vec2(float(k % 3) - 1.0, float(k / 3) - 1.0); float r = h1(i + s + 3.0); if (r < 0.34) continue;
		vec2 d = q - i - vec2(h1(i + s), h1(i + s + 7.0)); float a = -1.85 + 1.1 * (h1(i + s + 13.0) - 0.5); vec2 g = vec2(cos(a), sin(a)); float l = mix(0.14, 0.62, h1(i + s + 19.0)); float t = clamp(dot(d, g), 0.0, l); float w = mix(0.068, 0.030, t / l);
		o = max(o, smoothstep(w + px * 0.6, w - px * 0.6, length(d - g * t)) * mix(0.45, 1.0, (r - 0.34) / 0.66));
	}
	return o;
}
void fragment() {
	vec3 w = thirds(lies); float ao = COLOR.r; float thin = COLOR.g; float px = length(fwidth(still)); float near = clamp(1.4 - px * 14.0, 0.0, 1.0); float scalp = smoothstep(0.55, 0.95, COLOR.b); float jaw = smoothstep(0.05, 0.42, COLOR.b) * (1.0 - scalp) * beard;
	vec4 p = laid(pore_tex, still, w, 0.72); vec4 p2 = laid(pore_tex, still.yzx, w.yzx, 2.3); p2.xyz = p2.zxy; float mott = texture(noise_tex, still.zy * 0.16).b * 0.55 + texture(noise_tex, still.zy * 0.43 + 0.3).b * 0.45;
	vec3 base = tone * mix(vec3(1.0), vec3(1.10, 0.84, 0.80), COLOR.a * 0.75) * mix(vec3(0.94, 0.88, 0.86), vec3(1.05, 1.08, 1.08), mott); base *= mix(vec3(1.0), vec3(0.86, 0.78, 0.75) + vec3(0.25, 0.37, 0.41) * p.w, 0.40 * near + 0.20); base = mix(base, base * vec3(0.90, 0.62, 0.52), (1.0 - ao) * 0.65);
	float dot_ = jaw > 0.01 ? max(shaven(still.zy * 8.0, px * 8.0, 0.0), shaven(still.zy * 6.3 + 11.7, px * 6.3, 43.0)) : 0.0; base = mix(base, base * vec3(0.74, 0.76, 0.80), jaw * (0.40 + 0.30 * mott)); base = mix(base, hair * 1.5, smoothstep(0.0, 0.7, jaw + 0.35 * dot_ - 0.2) * dot_ * 0.80 * near); base = mix(base, mix(base * 0.30, hair, 0.62), scalp * 0.94);
	vec3 n = normalize(NORMAL + (VIEW_MATRIX * MODEL_MATRIX * vec4(p.xyz * 0.27 + p2.xyz * 0.20 * near, 0.0)).xyz * (1.0 - 0.5 * scalp)); vec3 plain = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz; NORMAL = n; float nv = clamp(dot(n, VIEW), 0.0, 1.0); vec3 r = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, n), 0.0)).xyz; float sh = under_her(at_); base *= mix(vec3(1.0), vec3(sh, sh * sh, sh * sh), 0.9);
	wet_ = vec4(0.30, 0.15, 0.11, 0.028); hollow_ = smoothstep(0.20, 0.80, ao); ROUGHNESS = mix(0.50, 0.40, COLOR.a) + 0.10 * (1.0 - p.w) + 0.2 * scalp; SPECULAR = 0.42; AO = mix(0.25, 1.0, ao) * sh; AO_LIGHT_AFFECT = 0.40;
	vec3 through = vec3(0.95, 0.150, 0.040) * thin * thin * behind_ * (0.25 + 0.75 * smoothstep(-0.2, 0.8, dot(-plain, behind)));
	ALBEDO = albedo_of(base); EMISSION = albedo_of((dim(r) * (0.028 + 0.5 * pow(1.0 - nv, 5.0)) * hollow_ + through * 0.55 + base * vec3(0.075, 0.026, 0.014) * ao) * lit);
}
""" + GiantArt.LIGHT
## one hair: a thin tube along x, bent over by the shader (INSTANCE_CUSTOM: how long, how it lies, its shade)
const HAIR := """
shader_type spatial;
render_mode cull_back, fog_disabled;
uniform vec3 hair = vec3(0.013, 0.010, 0.008); uniform float lit = 1.0; varying vec3 along_; varying float up_; varying float shade_;
//ALBEDO
void vertex() {
	float t = VERTEX.x; float l = INSTANCE_CUSTOM.x; float e = mix(0.30, 0.62, INSTANCE_CUSTOM.y); vec2 c = vec2(cos(e) * t + 0.16 * t * t, sin(e) * t - 0.40 * sin(e) * t * t) * l; vec2 g = normalize(vec2(cos(e) + 0.32 * t, sin(e) - 0.80 * sin(e) * t)); float r = 0.0105 * (1.0 - 0.75 * t * t) * mix(0.8, 1.2, INSTANCE_CUSTOM.z);
	vec3 n = vec3(-g.y, g.x, 0.0) * VERTEX.y + vec3(0.0, 0.0, 1.0) * VERTEX.z; VERTEX = vec3(c, sin(INSTANCE_CUSTOM.z * 40.0) * 0.10 * l * t * t) + n * r; NORMAL = n; along_ = (MODELVIEW_MATRIX * vec4(g, 0.0, 0.0)).xyz; up_ = t; shade_ = INSTANCE_CUSTOM.z;
}
void fragment() { ALBEDO = albedo_of(hair * mix(0.8, 1.7, shade_) * mix(0.35, 1.15, up_)); ROUGHNESS = 0.5; AO = mix(0.25, 1.0, up_); AO_LIGHT_AFFECT = 0.5; }
void light() {
	vec3 t = normalize(along_); float tl = dot(t, LIGHT); float th = dot(t, normalize(LIGHT + VIEW)); float d = sqrt(max(1.0 - tl * tl, 0.0)); float s = sqrt(max(1.0 - th * th, 0.0)); float at = mix(ATTENUATION, 1.0, 0.12); DIFFUSE_LIGHT += LIGHT_COLOR * d * at * 0.30; SPECULAR_LIGHT += LIGHT_COLOR * (vec3(0.055) * pow(s, 90.0) + vec3(0.05, 0.034, 0.024) * pow(s, 18.0)) * at * (0.35 + 0.65 * up_);
}
"""
## old brass from as near as that: worn bright on its edges, brown in its hollows, scratched
const BRASS := """
shader_type spatial;
render_mode cull_back, specular_schlick_ggx, fog_disabled;
//ALBEDO
""" + FROM_SIDES + ABOUT + """
void fragment() {
	vec3 w = thirds(lies); vec3 p = still * 0.034; float a = texture(noise_tex, p.zy).b * w.x + texture(noise_tex, p.xz).b * w.y + texture(noise_tex, p.xy).b * w.z; vec3 q = still * 0.21; float b = texture(noise_tex, q.zy).b * w.x + texture(noise_tex, q.xz).b * w.y + texture(noise_tex, q.xy).b * w.z;
	vec2 u = w.y > 0.5 ? still.xz : vec2(still.x + still.z, still.y); float sc = 0.0; for (int i = 0; i < 3; i++) { float t = 0.5 + float(i) * 1.1; vec2 v = vec2(u.x * cos(t) - u.y * sin(t), u.x * sin(t) + u.y * cos(t)); float n = texture(noise_tex, vec2(v.x * 0.009, v.y * 0.52) + float(i) * 0.31).b; sc += smoothstep(0.70, 0.82, n); }
	float dull = smoothstep(0.34, 0.72, a * 0.7 + b * 0.3) * (1.0 - 0.7 * COLOR.a); float ao = COLOR.r; vec3 tint = mix(vec3(0.94, 0.62, 0.24), vec3(0.36, 0.19, 0.075), dull); float rough = mix(0.20, 0.52, dull) + 0.10 * b; vec3 n = normalize(NORMAL + (VIEW_MATRIX * MODEL_MATRIX * vec4((vec3(texture(noise_tex, q.xz * 1.7).r, texture(noise_tex, q.xy * 1.3).g, texture(noise_tex, q.zy * 1.9).b) - 0.5) * 0.10, 0.0)).xyz);
	float sh = under_her(at_); NORMAL = n; float nv = clamp(dot(n, VIEW), 0.0, 1.0); vec3 r = (INV_VIEW_MATRIX * vec4(reflect(-VIEW, n), 0.0)).xyz; vec3 see = dim(r) * 2.3 + discs(r, vec2(0.300, 0.330), 7.0, 0.150, 0.13) * 0.55 * (1.0 - dull * 0.7); see += vec3(1.0, 0.62, 0.28) * 0.9 * pow(max(dot(r, normalize(vec3(-0.55, 0.30, -0.75))), 0.0), mix(40.0, 9.0, dull));
	ALBEDO = albedo_of(tint * mix(0.06, 0.13, dull) * sh); ROUGHNESS = rough; SPECULAR = 0.8; AO = ao * sh; AO_LIGHT_AFFECT = 0.4; EMISSION = albedo_of(see * tint * (0.55 + 0.45 * pow(1.0 - nv, 4.0)) * mix(0.25, 1.0, ao) * sh * (1.0 + 0.35 * min(sc, 1.0) * (1.0 - dull)) * lit);
}
"""
## what a lens out of focus makes of the face behind her, where the renderer has no such lens: what is on the screen there, each dot
## the mean of a disc round it
const VEIL := """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled;
uniform sampler2D scr : hint_screen_texture, repeat_disable, filter_linear; uniform float exposure = 1.0; uniform float wide = 0.026;
//ALBEDO
const mat3 RRT_INV = mat3(vec3(0.980411651, -0.375432043, -0.0494240521), vec3(-0.08168214, 0.644584173, -0.0073464776), vec3(-0.0201871278, -0.090242465, 0.665985148));
const mat3 ODT_INV = mat3(vec3(0.643038249, 0.311186752, 0.0457754574), vec3(0.0592686904, 0.931436487, 0.00929491568), vec3(0.00596190125, 0.0639290157, 0.930118384));
vec3 back(vec3 t) { t = clamp(t * ODT_INV, 0.0, 1.0); vec3 a = 0.983729 * t - 1.0; vec3 b = 0.432951 * t - 0.0245786; vec3 c = 0.238081 * t + 0.000090537; return max(((-b - sqrt(max(b * b - 4.0 * a * c, vec3(0.0)))) / (2.0 * a)) * RRT_INV, vec3(0.0)) / exposure; }
void fragment() {
	vec3 s = vec3(0.0); float aspect = VIEWPORT_SIZE.y / VIEWPORT_SIZE.x; float turn = fract(52.9829189 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711056, 0.00583715)))) * 6.2831853;
	for (int i = 0; i < 28; i++) { float a = float(i) * 2.3999632 + turn; float r = sqrt((float(i) + 0.5) / 28.0) * wide; vec3 c = textureLod(scr, SCREEN_UV + vec2(cos(a) * aspect, sin(a)) * r, 0.0).rgb; s += pow(max(c, vec3(0.0)), vec3(2.2)); }
	s /= 28.0;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	ALBEDO = albedo_of(back(s));
#else
	ALBEDO = pow(s, vec3(1.0 / 2.2));
#endif
}
"""
static func shader(nm: String, code: String) -> Shader: return GiantFx.shader("tiny_" + nm, code)

var root: Node3D; var hand: MeshInstance3D; var ear: MeshInstance3D; var hairs: MultiMeshInstance3D; var cup: MeshInstance3D; var rail: MeshInstance3D; var dome: MeshInstance3D; var veil: MeshInstance3D; var mats := {}
func _mat(nm: String, code: String) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = shader(nm, code); m.set_shader_parameter("noise_tex", RaceArt.noise_tex()); mats[nm] = m; return m
func _put(nm: String, mesh: Mesh, m: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); mi.name = nm; mi.mesh = mesh; mi.material_override = m; mi.visible = false; root.add_child(mi); return mi
func make(parent: Node3D, kind := "man", phone := false) -> void:
	root = Node3D.new(); root.name = "GiantTiny"; parent.add_child(root); var low := "" if GiantArt.fine() else "_low"; var L: Dictionary = HeroArt.LOOKS[kind]; var hc: Color = (L.hair as Color).srgb_to_linear(); var sc := (L.skin as Color).srgb_to_linear() if L.has("skin") else Color(0.527, 0.266, 0.144)
	var g := _mat("glove", GLOVE); g.set_shader_parameter("grain_tex", Gfx.pic("res://art/wife/near_grain.webp")); g.set_shader_parameter("wool_tex", Gfx.pic("res://art/wife/wife_wool.webp")); hand = _put("Hand", load("res://art/wife/near_hand%s.res" % low), null); hand.set_surface_override_material(0, g); hand.set_surface_override_material(1, _mat("thread", THREAD))
	var s := _mat("skin", SKIN); s.set_shader_parameter("pore_tex", Gfx.pic("res://art/giant/giant_pore.webp")); s.set_shader_parameter("tone", Vector3(sc.r, sc.g, sc.b)); s.set_shader_parameter("hair", Vector3(hc.r, hc.g, hc.b)); s.set_shader_parameter("beard", float(L.stubble)); s.set_shader_parameter("soft_", 0.12 if Gfx.fplus else 0.34)
	var em: ArrayMesh = load("res://art/wife/near_ear%s.res" % low); ear = _put("Ear", em, null); ear.set_surface_override_material(0, s); var h := _mat("hair", HAIR); h.set_shader_parameter("hair", Vector3(hc.r, hc.g, hc.b)); hairs = MultiMeshInstance3D.new(); hairs.name = "Hairs"; hairs.multimesh = _hairs(em, 1300 if phone else 2800 if low != "" else 5600); hairs.material_override = h; hairs.visible = false; root.add_child(hairs); hairs.custom_aabb = AABB(Vector3(-7, -11, -10), Vector3(11, 22, 20))
	var c := _mat("cup", GLOVE); c.set_shader_parameter("grain_tex", Gfx.pic("res://art/wife/near_grain.webp")); c.set_shader_parameter("wool_tex", Gfx.pic("res://art/wife/wife_wool.webp")); cup = _put("Cup", _cup(phone), c); rail = _put("Rail", _rail(phone), _mat("brass", BRASS))
	var v := QuadMesh.new(); v.size = Vector2(90, 60); veil = _put("Veil", v, _mat("veil", VEIL)); veil.transform = Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-14.0, 6.0, 0.0)); veil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var b := SphereMesh.new(); b.radius = 380.0; b.height = 760.0; b.radial_segments = 32; b.rings = 16; dome = _put("About", b, _mat("back", BACK)); dome.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func free_() -> void: root.queue_free()
## one of the three sets up (none: ""), with the light it stands in (as GiantSecret.LIGHT has it)
func show(nm: String, L := {}) -> void:
	root.visible = nm != ""; hand.visible = nm in ["out", "face", "palm"]; ear.visible = nm == "ear"; hairs.visible = nm == "ear"; cup.visible = nm == "ear"; rail.visible = nm == "out"; dome.visible = nm != ""; veil.visible = nm == "face" and not Gfx.fplus
	if nm == "": return
	if nm == "ear": var o: Array = L.sun[3]; var k := Color(L.sun[0]); mats.skin.set_shader_parameter("behind", Vector3(o[0], o[1], o[2]).normalized()); mats.skin.set_shader_parameter("behind_", Vector3(k.r, k.g, k.b))
	mats.veil.set_shader_parameter("exposure", Gfx.exposure(L.get("exposure", 1.0)))
	for m: ShaderMaterial in mats.values(): m.set_shader_parameter("lit", L.get("about", 1.0)); m.set_shader_parameter("turn_", L.get("turn", 0.0)); m.set_shader_parameter("on_it", Vector4.ZERO)
	hand.transform = Transform3D.IDENTITY if nm != "out" else laid_out()
func on(at: Vector3, k := 0.55) -> void: for m: ShaderMaterial in mats.values(): m.set_shader_parameter("on_it", Vector4(at.x, at.y, at.z, k))
## the hand at the edge of the band, its fingers in toward her: the longest one's end lies level, and as high as what she walks on
static func laid_out() -> Transform3D: var b := Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, 0.60); return Transform3D(b, Vector3(0.0, -0.02, EDGE + 2.45) - b * TIP)

## the band her bars stand on, with four of them: outward is +z, up from what she walks on
static func _rail(phone: bool) -> ArrayMesh:
	var k := RoomKit.new(); var b := Color(1.0, 0, 0, 0.15); var R := GiantCage.R * K; var prof := [[-120.0, -5.0, 0.55], [-40.0, -5.0, 0.6], [-26.0, -5.0, 0.55], [-22.4, -4.7, 0.45], [-20.9, -3.4, 0.6], [-20.3, -1.2, 0.9], [-19.6, -0.30, 1.0], [-18.6, 0.0, 1.0], [-9.0, 0.0, 0.95], [-5.2, 0.0, 0.7], [5.2, 0.0, 0.7], [9.0, 0.0, 0.95], [EDGE - 1.0, 0.0, 1.0], [EDGE - 0.2, -0.07, 1.0], [EDGE + 0.5, -0.36, 1.0], [EDGE + 1.0, -0.95, 1.0], [EDGE + 1.3, -1.9, 0.95], [EDGE + 1.35, -4.2, 0.8], [15.6, -6.6, 0.6], [19.5, -8.2, 0.8], [25.5, -10.0, 0.85], [28.6, -12.9, 0.8], [30.0, -16.0, 0.7], [29.4, -20.0, 0.5], [27.0, -26.0, 0.4]]; var rows := []; var cols := []
	for q: Array in prof:
		var row := PackedVector3Array(); var col := PackedColorArray(); var n := 24 if phone else 48
		for i in n + 1: var a := (float(i) / n - 0.5) * 0.52; row.push_back(Vector3(sin(a) * (R + float(q[0])), q[1], cos(a) * (R + float(q[0])) - R)); col.push_back(Color(q[2], 0, 0, 0.55 if absf(float(q[0]) - EDGE) < 1.6 else 0.1))
		rows.push_back(row); cols.push_back(col)
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var w: int = rows[0].size()
	for j in rows.size(): for i in w: st.set_color(cols[j][i]); st.add_vertex(rows[j][i])
	for j in rows.size() - 1: for i in w - 1: var a := j * w + i; for q: int in [a, a + 1, a + w, a + 1, a + w + 1, a + w]: st.add_index(q)
	st.generate_normals()
	for i in 4:
		var a := (i - 1.5) * GAP / R; var o := Vector3(sin(a) * R, 0, cos(a) * R - R); var n := 20 if phone else 40; k.set_xf(Transform3D(Basis(Vector3.UP, a), o)); k.tube(PackedVector3Array([Vector3(0, -0.5, 0), Vector3(0, 14, 0), Vector3(0, 130, 0)]), GiantCage.THICK * K, b, n, false, Vector3.BACK)
		k.lathe(Vector3.ZERO, PackedVector2Array([Vector2(5.6, 0.0), Vector2(5.75, 0.35), Vector2(5.70, 0.95), Vector2(5.35, 1.30), Vector2(4.6, 1.42), Vector2(4.25, 1.75), Vector2(4.35, 2.3), Vector2(4.20, 2.75), Vector2(3.70, 2.95), Vector2(3.55, 3.1)]), Color(0.85, 0, 0, 0.5), n)
	k.set_xf(Transform3D.IDENTITY); var am := k.mesh(); var out_ := st.commit(); var sa := am.surface_get_arrays(0); out_.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, sa); return out_
## the headset's cup, pushed back off the ear: its cushion, its shell, the end of the band that holds it
static func _cup(phone: bool) -> ArrayMesh:
	var k := RoomKit.new(); var b := Color(0.9, 0.05, 0.33, 0.45); var s := Color(0.95, 0, 0.66, 0.2); var n := 32 if phone else 64; var X := Transform3D(Basis(Vector3.UP, -0.42) * Basis(Vector3.BACK, -PI * 0.5) * Basis.from_scale(Vector3(1.12, 1.0, 0.92)), Vector3(1.05, 1.9, 6.75)); k.set_xf(X)   # (its hollow side toward the head)
	var ring := PackedVector2Array(); for i in 17: var a := TAU * i / 16.0; ring.push_back(Vector2(3.05 - cos(a) * 0.92, 0.30 + sin(a) * 0.80 * (0.86 if sin(a) > 0.0 else 1.0)))
	k.lathe(Vector3.ZERO, ring, b, n); k.lathe(Vector3(0, 0.9, 0), PackedVector2Array([Vector2(3.55, -0.35), Vector2(3.70, 0.0), Vector2(3.66, 0.45), Vector2(3.35, 1.05), Vector2(2.4, 1.42), Vector2(0.9, 1.55), Vector2(0.02, 1.56)]), s, n); return k.mesh()
## its hairs: short, lying down and back
func _hairs(em: ArrayMesh, most: int) -> MultiMesh:
	var a := em.surface_get_arrays(1); var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var N: PackedVector3Array = a[Mesh.ARRAY_NORMAL]; var U: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]; var n := mini(most, V.size()); var tv := PackedVector3Array(); var ti := PackedInt32Array(); var tn := PackedVector3Array()
	for i in 6: for j in 3: var w := TAU * j / 3.0; tv.push_back(Vector3(i / 5.0, cos(w), sin(w))); tn.push_back(Vector3(0, cos(w), sin(w)))
	for i in 5: for j in 3: var p := i * 3 + j; var q := i * 3 + (j + 1) % 3; ti.append_array([p, q, p + 3, q, q + 3, p + 3])
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = tv; A[Mesh.ARRAY_NORMAL] = tn; A[Mesh.ARRAY_INDEX] = ti; var am := ArrayMesh.new(); am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = am; mm.instance_count = n; var R := RandomNumberGenerator.new(); R.seed = 5
	for i in n:
		var p := V[i]; var y := N[i].normalized(); var front := smoothstep(-0.6, -1.6, p.z); var comb := Vector3(0, -1.0, 0.75).lerp(Vector3(0, -1.0, 0.12), front) if p.y > 1.5 or front > 0.5 else Vector3(0, -1.0, 0.42); comb = comb.rotated(y, R.randf_range(-0.32, 0.32)); var x := (comb - y * comb.dot(y)).normalized(); mm.set_instance_transform(i, Transform3D(Basis(x, y, x.cross(y)), p - y * 0.012)); mm.set_instance_custom_data(i, Color(U[i].x, R.randf(), R.randf(), 0))
	return mm
