class_name GiantArt
extends GiantBones
## The giant of lightning, "전격의 거인" (the boss of stage 5-2, the owner's: "전격전 할 때 그 전격", the lightning of a
## Blitzkrieg; with four pictures of him, from below, from above, from behind and from his right, and two films). A bare
## giant of a man, 43 m tall in the toy-sized world, bald, gaunt, all muscle, in plain charcoal briefs, white steam rising
## off his shoulders. His shape and his skin are taken from the owner's pictures (tools/giant: the body begun from
## MakeHuman's free one, fitted to the pictures, their fine relief carved in, their colours painted on with the light taken
## out), three meshes of him by distance, two pictures for the body and two for the head.
## One skinned mesh posed here and given to the shader in a uniform (no Skeleton3D, as ElderArt): 57 bones of his own and 20
## between them; which of them each point follows, and how the flesh of shoulders, hips, elbows and knees shifts besides, was
## worked out by moving a body filled with soft matter through twenty-five poses (tools/giant/flex.py), so that his arms go right
## up over his head and his legs under him as a man's do. Those shifts and his looks (rage, roar, smile...) are kept point by point in a
## small picture and mixed in the shader. How he is posed: GiantPose.

const STUB := [0.9, 0.9, 1.5, 1.5]; const WHOLE := [11.6, 11.6, 11.8, 11.8]; const BULGE := [0.75, 0.75, 1.0, 1.0]   # (a limb that is gone: what is left past the elbow or the knee, all there was of it, how round its end is)
const NEAR_R := 150.0; const MID_R := 320.0   # (metres from the camera to his middle: the finest mesh, the middle one)
static var _mesh: Array = []; static var _fine := false; static var _sh := {}

## his finest mesh, the whole table of his looks and the big pictures are for a computer with a card for them: at the lowest quality,
## in the web version and in the app (which do not hold them: exclude_filter in export_presets.cfg) the middle mesh stands for the
## finest, the table's first part for all of it (tools/giant/round.gd), a picture half as wide for a big one (Gfx.pic). His wife, he
## as a man and what is seen from near by go by the same
static func fine() -> bool: return not Gfx.light_pics and ResourceLoader.exists("res://art/giant/giant_0.res")
## no finer than this one of the three: as `Rig.least`
static func least(phone: bool) -> int: return 1 if phone or Gfx.light_pics else 0
static func meshes() -> Array:
	if _mesh.is_empty() or _fine != fine():
		_fine = fine(); _mesh = []
		for i in 3: _mesh.push_back(load("res://art/giant/giant_%d.res" % (i if _fine or i > 0 else 1)))
	return _mesh

# ---- how he is drawn ----
const VERTEX := """
uniform vec4 bones[231];       // each bone's move from where it lies at rest, three rows of a matrix each
uniform float looks[50];       // how much of each shift: six looks of the face, then eight for each shoulder and each hip, three for each elbow and each knee
uniform sampler2D looks_tex : filter_nearest, repeat_disable;   // each shift of each point that has any (and how much more open it lies then: a fold shuts), and the change of its lean under it
uniform float grown = 1.0;     // (drawn tiny in the first frames, to have the shader ready)
uniform vec4 cut[4];           // a limb that is gone (left and right arm, left and right leg): is it (0, 1), how much of it is still there past the elbow or the knee (metres), how hot its end is, how high that end bulges
uniform vec4 burnt;            // a limb with nothing left in it (left and right arm, left and right leg), burnt black: 0 to 1
uniform float burn_all = 0.0;  // all of him so, as he dies
varying vec3 still;            // where the point lies at rest
varying vec2 gone_;            // (whether the point lies in such an end, 0 to 1; how hot it is there)
const vec3 JOINT[4] = { vec3(7.49926, 27.9119, -0.11744), vec3(-7.49926, 27.9119, -0.11744), vec3(3.41387, 12.94848, 1.27504), vec3(-3.41387, 12.94848, 1.27504) };   // the elbows and the knees at rest, and the way on from there
const vec3 ON[4] = { vec3(0.14800, -0.95910, 0.24130), vec3(-0.14800, -0.95910, 0.24130), vec3(0.01883, -0.99826, 0.05583), vec3(-0.01883, -0.99826, 0.05583) };
const int HELD[4] = { 8, 32, 27, 51 };   // (the bone each end hangs from)
int limb(int b) { return (b >= 8 && b <= 25) || b == 60 || b == 61 ? 0 : (b >= 32 && b <= 49) || b == 70 || b == 71 ? 1 : (b >= 27 && b <= 29) || b == 65 || b == 66 ? 2 : (b >= 51 && b <= 53) || b == 75 || b == 76 ? 3 : -1; }
float black(int b) { return (b >= 7 && b <= 25) || (b >= 57 && b <= 61) ? burnt.x : (b >= 31 && b <= 49) || (b >= 67 && b <= 71) ? burnt.y : (b >= 26 && b <= 29) || (b >= 62 && b <= 66) ? burnt.z : (b >= 50 && b <= 53) || (b >= 72 && b <= 76) ? burnt.w : 0.0; }
void vertex() {
	float bw = dot(cross(NORMAL, TANGENT), BINORMAL) < 0.0 ? -1.0 : 1.0;
	vec3 n = NORMAL; vec3 t = TANGENT; vec4 v = vec4(VERTEX, 1.0); still = VERTEX;
	if (UV2.x > -0.5) {   // (what of him shifts: UV2 is the point's row in the table, and whose it is: 0 the face's, 1 to 4 a shoulder's or a hip's, 5 to 8 an elbow's or a knee's; ten times the second's more, whose row is the next)
		int k = int(UV2.x + 0.5); int two = int(UV2.y + 0.5);
		for (int j = 0; j < (two > 9 ? 2 : 1); j++) {
			int g = j == 0 ? two % 10 : two / 10; int of = g == 0 ? 0 : g < 5 ? g * 8 - 2 : g * 3 + 23; int m = g == 0 ? 6 : g < 5 ? 8 : 3; ivec2 at = ivec2((k + j) % 1024, ((k + j) / 1024) * 16);
			for (int i = 0; i < m; i++) { float w = looks[of + i]; if (abs(w) > 0.001) { v += texelFetch(looks_tex, at + ivec2(0, i * 2), 0) * w; n += texelFetch(looks_tex, at + ivec2(0, i * 2 + 1), 0).xyz * w; } }
		}
		COLOR.r = clamp(COLOR.r + v.w - 1.0, 0.0, 1.0); v.w = 1.0; n = normalize(n); t = normalize(t - n * dot(n, t));
	}
	ivec4 b = ivec4(CUSTOM0 + 0.5); vec4 w = CUSTOM1; gone_ = vec2(0.0); int q = limb(b.x); float held = 0.0;
	if (q >= 0 && cut[q].x > 0.5) {   // (a limb cut short: what lies past the cut is drawn together into a round end, ragged as burnt wood is)
		vec3 c = v.xyz - JOINT[q]; float a = dot(c, ON[q]); vec3 side = c - ON[q] * a; float r = max(length(side), 0.01); float turn = atan(side.z, side.x);
		float left = cut[q].y + (sin(turn * 3.0 + 1.0) * 0.11 + sin(turn * 7.0 + float(q)) * 0.06) * min(r, 1.6); float over = a - left; gone_ = vec2(smoothstep(-1.3, 0.1, over), cut[q].z);
		if (over > 0.0) {
			float th = min(over / 1.4, 1.0) * 1.5708; float h = cut[q].w * (1.0 + 0.10 * sin(turn * 5.0) * cos(th)); v.xyz = JOINT[q] + ON[q] * (left + h * sin(th)) + side * cos(th);
			n = normalize(side / r * cos(th) * h + ON[q] * sin(th) * r); t -= n * dot(n, t); t = dot(t, t) > 0.0001 ? normalize(t) : normalize(cross(n, vec3(0.31, 0.2, 0.93)));
			held = smoothstep(0.0, 1.0, over / 1.4);
		}
	}
	if (burn_all + burnt.x + burnt.y + burnt.z + burnt.w > 0.0) { float k = min(burn_all + black(b.x) * w.x + black(b.y) * w.y + black(b.z) * w.z + black(b.w) * w.w, 1.0); gone_ = vec2(max(gone_.x, k * 0.92), max(gone_.y, max(k * 0.20, burn_all * 0.8))); }
	b *= 3;
	vec4 r0 = bones[b.x] * w.x; vec4 r1 = bones[b.x + 1] * w.x; vec4 r2 = bones[b.x + 2] * w.x;
	if (w.y > 0.0) { r0 += bones[b.y] * w.y; r1 += bones[b.y + 1] * w.y; r2 += bones[b.y + 2] * w.y; }
	if (w.z > 0.0) { r0 += bones[b.z] * w.z; r1 += bones[b.z + 1] * w.z; r2 += bones[b.z + 2] * w.z; }
	if (w.w > 0.0) { r0 += bones[b.w] * w.w; r1 += bones[b.w + 1] * w.w; r2 += bones[b.w + 2] * w.w; }
	if (held > 0.0) { int h = HELD[q] * 3; r0 = mix(r0, bones[h], held); r1 = mix(r1, bones[h + 1], held); r2 = mix(r2, bones[h + 2], held); }
	VERTEX = vec3(dot(r0, v), dot(r1, v), dot(r2, v)) * grown;
	NORMAL = normalize(vec3(dot(r0.xyz, n), dot(r1.xyz, n), dot(r2.xyz, n)));
	TANGENT = normalize(vec3(dot(r0.xyz, t), dot(r1.xyz, t), dot(r2.xyz, t)));
	BINORMAL = cross(NORMAL, TANGENT) * bw;
}
vec3 lin(vec3 s) { return mix(s / 12.92, pow((s + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), s)); }
"""
## light on skin: where it falls aslant the red of it goes the farthest (nothing past the edge itself, where his own shadow
## begins: a step would show there, and the web's renderer adds the sun on the finished picture); the gleam in two parts, one
## broad, one tight
const LIGHT := """
uniform float soft_ = 0.12;        // how gently the light begins (the web's: more so)
void light() {
	float nl = dot(NORMAL, LIGHT); float l = clamp(nl, 0.0, 1.0); float at = ATTENUATION; vec3 d = pow(vec3(l), vec3(1.0) - wet_.xyz) * smoothstep(0.0, soft_, l);
	DIFFUSE_LIGHT += d * at * LIGHT_COLOR / PI;
	vec3 h = normalize(VIEW + LIGHT); float nh = max(dot(NORMAL, h), 0.0); float vh = max(dot(VIEW, h), 0.0); float nv = max(dot(NORMAL, VIEW), 0.06);
	float a = ROUGHNESS * ROUGHNESS; float a2 = a * a; float q1 = nh * nh * (a2 - 1.0) + 1.0; float g1 = a2 / (PI * q1 * q1); float b = min(a * 2.6, 1.0); float b2 = b * b; float q2 = nh * nh * (b2 - 1.0) + 1.0; float g2 = b2 / (PI * q2 * q2);
	float u = clamp(1.0 - vh, 0.0, 1.0);   // (never a hair under nought: a power of that is no number, and he came out speckled black)
	float f = wet_.w + (1.0 - wet_.w) * u * u * u * u * u; float k = (a + 1.0) * 0.5; k = k * k * 0.5; float vis = 0.25 / ((nv * (1.0 - k) + k) * (l * (1.0 - k) + k));
	SPECULAR_LIGHT += min((g1 * 0.55 + g2 * 0.45) * vis * f * l * at * mix(hollow_, 1.0, smoothstep(0.10, 0.50, nv)) * LIGHT_COLOR * SPECULAR_AMOUNT, vec3(40.0));   // (the glint in an eye went past what the picture can hold, and a lens out of focus made a black patch of it)
}
"""
const SKIN := """
shader_type spatial;
render_mode cull_back, fog_disabled;
%s
uniform sampler2D skin_tex : filter_linear_mipmap_anisotropic, repeat_disable;   // his colours
uniform sampler2D bump_tex : filter_linear_mipmap_anisotropic, repeat_disable;   // how the surface leans (r, g), and how much it gleams (b)
uniform sampler2D pore_tex : filter_linear_mipmap_anisotropic, repeat_enable;    // the pores: their lean (r, g), and a little colour (b)
uniform float lumps = 1.0;         // (how much of the coarser of the two: from right before him it is too coarse)
uniform float pores = 57.0;        // how many times their tile goes across the picture
uniform vec3 tone = vec3(0.585, 0.73, 0.90);   // (the rooms are lit warm and bright, the pictures were not: his skin is to look as it does in the owner's films)
uniform float pale = 0.50;
uniform vec3 rim = vec3(0.10, 0.12, 0.15);   // the light from behind that edges him in the pictures
uniform float flash = 0.0;         // lit up by his own lightning (or a hit)
uniform vec3 flash_col = vec3(1.0, 0.80, 0.42);
uniform vec4 air = vec4(0.0);      // what lies between him and the eye (light; how thick a metre of it), in the open
varying vec4 wet_; varying float hollow_;   // (hollow_: how much of what grazes him gets to the point at all)
%s
void fragment() {
//ASH
	vec3 k = texture(bump_tex, UV).rgb; vec2 s = k.rg * 2.0 - 1.0; vec3 base = lin(texture(skin_tex, UV).rgb); float inside = COLOR.g;
	float cloth = (1.0 - smoothstep(0.10, 0.26, (base.r - base.b) / max(base.r, 0.004))) * (1.0 - inside);   // (his briefs are grey, he is not)
	base = mix(mix(base, vec3(dot(base, vec3(0.30, 0.59, 0.11))), pale) * tone, base * vec3(1.13, 1.12, 1.42), cloth);
	vec3 p = texture(pore_tex, UV * pores).rgb; vec3 p2 = texture(pore_tex, UV * pores * 0.23 + 0.37).rgb; float skin = (1.0 - cloth) * (1.0 - inside);
	float near = clamp(1.25 - length(fwidth(UV * pores)) * 2.2, 0.0, 1.0);   // (from far off no pores, only their mean)
	vec2 f = ((p.rg - 0.5) * 0.62 * near + (p2.rg - 0.5) * 0.34 * lumps) * skin; base *= mix(vec3(1.0), vec3(0.80, 0.70, 0.66) + vec3(0.40, 0.60, 0.68) * mix(0.5, p.b, near), 0.55 * skin); base *= 1.0 + (p2.b - 0.5) * 0.10 * skin;
	if (cloth > 0.02) {   // the knit of the cloth, laid round him
		float a = atan(still.x, still.z + 0.6) * 3.7; vec2 q = vec2(a, still.y) * 26.0; float fade = clamp(1.6 - fwidth(q.y) * 1.3, 0.0, 1.0); vec2 w = vec2(cos(q.x * 3.1416) * sign(sin(q.y * 1.5708)), cos(q.y * 3.1416)) * 0.16; f += w * cloth * fade; base *= 1.0 + 0.16 * cloth * fade * (sin(q.x * 3.1416) * sin(q.y * 3.1416));
	}
	float far_ = clamp(dot(NORMAL, VIEW), 0.0, 1.0); vec3 wn_ = (INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz;   // (his plain shape's lean, for the light that edges him)
	float z = sqrt(max(1.0 - dot(s, s), 0.02)); vec3 n = normalize(TANGENT * (s.x + f.x) + BINORMAL * (s.y + f.y) + NORMAL * z); NORMAL = n;
	float ao = COLOR.r; float nv = clamp(dot(n, VIEW), 0.0, 1.0);
	base *= mix(vec3(1.0), vec3(0.86, 0.72, 0.66), (1.0 - ao) * 0.6 * skin); base = mix(base, base * vec3(0.55, 0.30, 0.28), inside);
	vec3 ember = vec3(0.0);
	if (gone_.x > 0.0) {   // (the end of a limb that is gone: burnt black, what glows showing in its cracks)
		float c1 = texture(pore_tex, still.xy * 0.13 + still.z * 0.11).b; float c2 = texture(pore_tex, still.zy * 0.31 + still.x * 0.17).b; float crack = smoothstep(0.50, 0.80, c1 * 0.55 + c2 * 0.45); float in_ = gone_.x * gone_.x;
		base = mix(base, vec3(0.030, 0.022, 0.019) * (0.5 + c1), min(gone_.x * 1.25, 1.0) * 0.97); ember = mix(vec3(1.0, 0.16, 0.02), vec3(1.0, 0.62, 0.20), clamp(gone_.y * gone_.y * 0.8 + crack * 0.35, 0.0, 1.0)) * in_ * gone_.y * (0.10 + 1.5 * crack + 0.9 * max(gone_.y - 0.6, 0.0));
	}
	ROUGHNESS = mix(mix(mix(0.60, 0.36, k.b), 0.20, inside), 0.86, cloth); AO = ao * mix(1.0, 0.45, inside); AO_LIGHT_AFFECT = 0.30; SPECULAR = 0.42;
	hollow_ = smoothstep(0.62, 0.95, COLOR.a); wet_ = vec4(mix(vec3(0.25, 0.13, 0.10), vec3(0.04), cloth), mix(0.030, 0.045, cloth)); BACKLIGHT = vec3(0.42, 0.085, 0.040) * COLOR.b * skin * base * 2.0;
//EMBER
	float edge = pow(1.0 - far_, 3.0) * (0.55 + 0.45 * wn_.y) * smoothstep(0.25, 0.95, ao) * smoothstep(0.74, 0.98, COLOR.a); float hz = air.w > 0.0 ? 1.0 - exp(-max(length(VERTEX) - 14.0, 0.0) * air.w) : 0.0;
	ALBEDO = albedo_of(base * (1.0 - hz)); BACKLIGHT *= 1.0 - hz; wet_.w *= 1.0 - hz; EMISSION = albedo_of((rim * edge * mix(1.0, 0.35, cloth) + flash_col * flash * (0.10 * base + 0.9 * base * pow(1.0 - nv, 1.6)) + ember) * (1.0 - hz) + air.rgb * hz);
}
""" + LIGHT
const PARTS := """
shader_type spatial;
render_mode cull_back, fog_disabled;
%s
uniform float glow = 0.0;          // his eyes lit from within
uniform vec4 air = vec4(0.0);
varying vec4 wet_; varying float hollow_;   // (hollow_: how much of what grazes him gets to the point at all)
%s
void fragment() {
//ASH
	vec3 base = COLOR.rgb; float kind = COLOR.a; hollow_ = 1.0; wet_ = vec4(vec3(0.22, 0.09, 0.06), 0.04); ROUGHNESS = 0.24; SPECULAR = 0.5; vec3 em = vec3(0.0);
	if (kind > 0.75) {   // an eye: how far from the middle of the pupil
		float a = UV.x * 3.14159; float w = UV.y * 6.28318; float ir = 1.0 - smoothstep(0.43, 0.46, a); float pu = 1.0 - smoothstep(0.15, 0.175, a);
		float ray = 0.6 + 0.4 * sin(w * 23.0 + sin(w * 7.0) * 2.0) * sin(w * 41.0 + a * 30.0); vec3 iris = mix(vec3(0.050, 0.044, 0.040), vec3(0.17, 0.15, 0.13), ray * smoothstep(0.42, 0.20, a)); iris *= 1.0 - 0.7 * smoothstep(0.36, 0.45, a);
		vec3 white = mix(vec3(0.58, 0.54, 0.49), vec3(0.46, 0.22, 0.17), smoothstep(0.55, 1.25, a) * (0.6 + 0.4 * sin(w * 31.0 + sin(a * 26.0 + w * 9.0) * 1.7))); base = mix(white, mix(iris, vec3(0.003), pu), ir); ROUGHNESS = 0.08; wet_ = vec4(0.08, 0.04, 0.03, 0.05);
		em = vec3(1.0, 0.72, 0.26) * glow * (ir * (0.35 + 1.4 * smoothstep(0.42, 0.10, a)) + 0.12);
	} else if (gone_.x > 0.0) { base = mix(base, vec3(0.02), gone_.x); em = vec3(1.0, 0.45, 0.12) * gone_.x * gone_.y;
	} else if (kind > 0.25) { base *= vec3(0.72, 0.79, 0.97); wet_ = vec4(vec3(0.16, 0.12, 0.08), 0.045); ROUGHNESS = 0.20; }
	float hz = air.w > 0.0 ? 1.0 - exp(-max(length(VERTEX) - 14.0, 0.0) * air.w) : 0.0; ALBEDO = albedo_of(base * (1.0 - hz)); EMISSION = albedo_of(em * (1.0 - hz) + air.rgb * hz); AO = 0.75; AO_LIGHT_AFFECT = 0.25;
}
""" + LIGHT
## his end: he goes to ash, his hands and feet first, his heart the last, each edge of him glowing as it goes (a shader of its own:
## one that leaves points out costs more, and he is not to pay for it while he lives)
const ASH := """
	float ash_n = texture(ASH_TEX, still.xy * 0.060 + still.z * 0.047).b * 0.6 + texture(ASH_TEX, still.zy * 0.21 + still.x * 0.13).b * 0.4; float ash_d = clamp(length((still - vec3(0.0, 30.0, 0.0)) * vec3(1.6, 1.0, 1.0)) / 31.0, 0.0, 1.0) * 0.66 + smoothstep(0.25, 0.75, ash_n) * 0.34; float ash_e = ash_d - (1.02 - ash * 1.06);
	if (ash_e > 0.0) discard;
"""
static func shader(which: String) -> Shader:
	if not _sh.has(which):
		var s := Shader.new(); var skin := which.begins_with("skin"); var c := (SKIN if skin else PARTS) % [VERTEX, Gfx.ALBEDO_GLSL]
		if which.ends_with("_ash"):
			c = c.replace("//ASH\n", ASH.replace("ASH_TEX", "pore_tex" if skin else "ash_tex")).replace("//EMBER\n", "	ember += mix(vec3(1.0, 0.20, 0.03), vec3(1.0, 0.72, 0.30), smoothstep(-0.05, 0.0, ash_e)) * smoothstep(-0.10, 0.0, ash_e) * 2.2;\n").replace("void vertex() {", "uniform float ash = 0.0;" + ("" if skin else " uniform sampler2D ash_tex : filter_linear_mipmap, repeat_enable;") + "\nvoid vertex() {")
		s.code = c.replace("SPECULAR_AMOUNT", "1.6"); _sh[which] = s
	return _sh[which]

## him, standing at the origin of `parent`
static func make(parent: Node3D) -> Rig:
	var r := Rig.new(); r.root = Node3D.new(); r.root.name = "Giant"; parent.add_child(r.root); var M := meshes(); var lt: Texture2D = load("res://art/giant/giant_looks%s.res" % ("" if _fine else "_s"))
	for nm: String in ["body", "head"]:
		var m := ShaderMaterial.new(); m.shader = shader("skin"); m.set_shader_parameter("skin_tex", Gfx.pic("res://art/giant/giant_%s_skin.webp" % nm)); m.set_shader_parameter("bump_tex", Gfx.pic("res://art/giant/giant_%s_bump.webp" % nm)); m.set_shader_parameter("pore_tex", Gfx.pic("res://art/giant/giant_pore.webp"))
		m.set_shader_parameter("soft_", 0.12 if Gfx.fplus else 0.34); m.set_shader_parameter("pores", 57.0 if nm == "body" else 18.5); m.set_shader_parameter("looks_tex", lt); r.mats.push_back(m)
	var e := ShaderMaterial.new(); e.shader = shader("parts"); e.set_shader_parameter("looks_tex", lt); r.mats.push_back(e)
	for i in 4:   # (the last: what casts his shadow, the plainest of the three)
		var mi := MeshInstance3D.new(); mi.name = ["Near", "Middle", "Far", "Shade"][i]; mi.mesh = M[mini(i, 2)]; mi.custom_aabb = AABB(Vector3(-60, -30, -60), Vector3(120, 110, 120)); mi.visible = i == 3
		for s in mi.mesh.get_surface_count(): mi.set_surface_override_material(s, r.mats[s])
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if i == 3 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; r.root.add_child(mi); r.mis.push_back(mi)
	r.setup(); return r

class Rig:
	var root: Node3D; var mats: Array[ShaderMaterial] = []; var mis: Array[MeshInstance3D] = []; var lod := -1; var least := 0   # (least: no finer than this one, a phone's)
	var pose := GiantPose.new(); var looks := PackedFloat32Array([0, 0, 0, 0, 0, 0]); var mix_ := PackedFloat32Array(); var rows := PackedVector4Array()
	var glow := 0.0; var flash := 0.0; var still := false   # (still: no breathing, for a picture)
	var cuts := PackedVector4Array([Vector4.ZERO, Vector4.ZERO, Vector4.ZERO, Vector4.ZERO])   # (as the shader has them: `cut_limb`)
	var clock := 0.0; var breath := 1.0; var char_ := PackedFloat32Array([0, 0, 0, 0]); var burn_all := 0.0; var ash := 0.0; var _ashen := false   # (burnt out: a limb of his, all of him; and how much of him is ash)
	func setup() -> void: rows.resize(NB * 3); pose.solve(); show_lod(0); upload()
	func show_lod(i: int) -> void:
		if i == lod: return
		lod = i
		for k in 3: mis[k].visible = k == i
	## once a frame, when the pose is set: the mesh for the distance, and the bones to the shader
	func frame(dt: float, eye := Vector3.INF) -> void:
		clock += dt; pose.solve()
		if eye != Vector3.INF: var d := eye.distance_to(root.global_transform * pose.P[B_CHEST]); show_lod(maxi(least, 0 if d < NEAR_R else 1 if d < MID_R else 2))
		upload()
	func upload() -> void:
		var P := pose.P; var G := pose.G; mix_ = looks.duplicate(); mix_.append_array(pose.flex())
		for b in NB: var g := G[b]; var q: Vector3 = REST[b]; var t := P[b] - g * q; var i := b * 3; rows[i] = Vector4(g.x.x, g.y.x, g.z.x, t.x); rows[i + 1] = Vector4(g.x.y, g.y.y, g.z.y, t.y); rows[i + 2] = Vector4(g.x.z, g.y.z, g.z.z, t.z)
		for i in 3: mats[i].set_shader_parameter("bones", rows); mats[i].set_shader_parameter("looks", mix_); mats[i].set_shader_parameter("cut", cuts)
		if burn_all > 0.0 or char_[0] + char_[1] + char_[2] + char_[3] > 0.0: for i in 3: mats[i].set_shader_parameter("burnt", Vector4(char_[0], char_[1], char_[2], char_[3])); mats[i].set_shader_parameter("burn_all", burn_all)
		if ash > 0.0 and not _ashen: _ashen = true; mats[2].set_shader_parameter("ash_tex", Gfx.pic("res://art/giant/giant_pore.webp")); for i in 3: mats[i].shader = GiantArt.shader("skin_ash" if i < 2 else "parts_ash")
		if _ashen: for i in 3: mats[i].set_shader_parameter("ash", ash)
		mats[2].set_shader_parameter("glow", glow); mats[0].set_shader_parameter("flash", flash); mats[1].set_shader_parameter("flash", flash)
	## a limb cut short past the elbow or the knee (left and right arm, left and right leg): how much of what lies past it is still
	## there (0 to 1; under nought it is whole again), and how hot its end is
	func cut_limb(i: int, left: float, heat: float) -> void: pose.gone[i] = left == 0.0; cuts[i] = Vector4(1.0 if left >= 0.0 else 0.0, STUB[i] + maxf(left, 0.0) * WHOLE[i], heat, BULGE[i])
	## where a point of a bone (given as it lies at rest) is now, in the space of his root's parent
	func at(b: int, rest: Vector3) -> Vector3: return root.transform * (pose.P[b] + pose.G[b] * (rest - (REST[b] as Vector3)))
