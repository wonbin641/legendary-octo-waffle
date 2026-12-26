class_name GiantMan
extends GiantBones
## The giant as the man he was: the husband of the woman who made the potions (WifeArt), before he drank the growing one to its last
## drop (GiantSecret's past). The same man to be known again: the giant's own body and face (GiantArt), posed by the same words
## (GiantPose, GiantMoves), but slimmer (ManBones.THIN), warmer of skin, with short brown hair and a short beard, in a linen shirt
## with its sleeves rolled up, braces, wool trousers and a belt. What the clothes cover of him is not drawn. He is as big as the
## giant is: the past is filmed at the giant's own scale, his wife made as big beside him.
## The clothes were sewn on his body and hung by a cloth's own reckoning (tools/wife/man.py); the hair is MakeHuman's (CC0).

const HEAD_K := 1.08   # (the giant's head is small on him; a man's is not)
static var _sh := {}; static var _mesh: Array = []; static var _fine := false

const VERTEX := """
uniform vec4 bones[231];       // each bone's move from where it lies at rest, three rows of a matrix each
varying vec3 still;            // where the point lies at rest
void vertex() {
	float bw = dot(cross(NORMAL, TANGENT), BINORMAL) < 0.0 ? -1.0 : 1.0; vec4 v = vec4(VERTEX, 1.0); still = VERTEX; ivec4 b = ivec4(CUSTOM0 + 0.5) * 3; vec4 w = CUSTOM1;
	vec4 r0 = bones[b.x] * w.x; vec4 r1 = bones[b.x + 1] * w.x; vec4 r2 = bones[b.x + 2] * w.x;
	if (w.y > 0.0) { r0 += bones[b.y] * w.y; r1 += bones[b.y + 1] * w.y; r2 += bones[b.y + 2] * w.y; }
	if (w.z > 0.0) { r0 += bones[b.z] * w.z; r1 += bones[b.z + 1] * w.z; r2 += bones[b.z + 2] * w.z; }
	if (w.w > 0.0) { r0 += bones[b.w] * w.w; r1 += bones[b.w + 1] * w.w; r2 += bones[b.w + 2] * w.w; }
	VERTEX = vec3(dot(r0, v), dot(r1, v), dot(r2, v)); NORMAL = normalize(vec3(dot(r0.xyz, NORMAL), dot(r1.xyz, NORMAL), dot(r2.xyz, NORMAL))); TANGENT = normalize(vec3(dot(r0.xyz, TANGENT), dot(r1.xyz, TANGENT), dot(r2.xyz, TANGENT))); BINORMAL = cross(NORMAL, TANGENT) * bw;
}
"""
## his shirt (off-white linen), his trousers (dark brown wool), his braces, his buttons of horn; belt and brass are as hers
const KINDS := """	else if (kind == 12) { vec3 w = woven(linen_tex, at * 21.0, dx * 21.0, dy * 21.0, near); s = (w.rg - 0.5) * 0.9; base = vec3(0.600, 0.545, 0.440) * (0.82 + 0.36 * w.b) * (0.88 + 0.24 * big); rough = 0.82; fuzz_ = vec4(vec3(0.24, 0.22, 0.18) * 0.6, 0.42); }
	else if (kind == 13) { vec3 w = woven(wool_tex, at * 19.0, dx * 19.0, dy * 19.0, near); s = (w.rg - 0.5) * 1.3; base = vec3(0.046, 0.030, 0.021) * (0.66 + 0.68 * w.b) * (0.80 + 0.40 * big); rough = 0.90; fuzz_ = vec4(vec3(0.075, 0.055, 0.042) * 1.4, 0.32); }
	else if (kind == 14) { vec3 g = texture(grain_tex, at * 34.0).rgb; vec3 g2 = texture(grain_tex, at * 9.0 + 0.2).rgb; near = clamp(1.25 - length(fwidth(at * 34.0)) * 2.0, 0.0, 1.0); s = (g.rg - 0.5) * 0.6 * near + (g2.rg - 0.5) * 0.35; base = vec3(0.108, 0.036, 0.015) * (0.55 + 0.9 * g2.b); rough = 0.46 + 0.2 * g2.b; shine_ = vec3(0.045); }
	else if (kind == 15) { base = vec3(0.060, 0.034, 0.018); rough = 0.30; shine_ = vec3(0.05); }
"""
## what of him shows: his head and his throat down to the collar, his arms from the rolled sleeves on, his feet; and on these the hair cropped
## close on his jaw and at the edge of the hair above, and warmer blood than the giant has
const SHOWN := """
	vec3 mq = still / 23.80; float mt = abs(atan(mq.x, mq.z - 0.045)) * 57.29578; float line_ = 1.508 + 0.084 * smoothstep(10.0, 92.0, mt) - 0.030 * smoothstep(100.0, 170.0, mt); vec3 am = vec3(abs(mq.x), mq.yz) - vec3(0.3211, 1.1728, -0.0129); vec3 fd = vec3(0.1168, -0.9443, 0.3083); float fa = dot(am, fd); vec3 ud = vec3(0.4042, -0.8965, -0.1812); float ua = dot(am, ud);
	bool shown = (mq.y > line_ - 0.030 && (mq.y > 1.600 || (mq.y > 1.545 && mq.z > 0.06) || length(mq.xz - vec2(0.0, 0.045)) < 0.15)) || (fa > 0.0 && length(am - fd * fa) < 0.16) || (ua > -0.072 && ua < 0.06 && length(am - ud * ua) < 0.10) || mq.y < 0.13; if (!shown) discard;
"""
## and behind his collar, under his shirt and in his rolled sleeves he is drawn in by eight millimetres, so that no arm he lifts or bends brings his skin through the linen
const TUCKED := """	{ vec3 mq = still / 23.80; float mt = abs(atan(mq.x, mq.z - 0.045)) * 57.29578; float line_ = 1.508 + 0.084 * smoothstep(10.0, 92.0, mt) - 0.030 * smoothstep(100.0, 170.0, mt); v.xyz -= n * 0.20 * smoothstep(0.070, 0.030, mq.y - line_) * step(1.45, mq.y); vec3 am = vec3(abs(mq.x), mq.yz) - vec3(0.3211, 1.1728, -0.0129); vec3 ud = vec3(0.4042, -0.8965, -0.1812); float ua = dot(am, ud); v.xyz -= n * 0.20 * smoothstep(-0.038, -0.056, ua) * step(-0.12, ua) * step(length(am - ud * ua), 0.10); }
	ivec4 b = ivec4(CUSTOM0 + 0.5);"""
const BEARD := """
	{ float ma = abs(atan(mq.x, mq.z - 0.075)) * 57.29578; float h1 = texture(pore_tex, vec2(ma * 0.055, mq.y * 9.0)).b; float h2 = texture(pore_tex, vec2(ma * 0.21 + mq.y * 3.0, mq.y * 23.0)).b; float hairs_ = h1 * 0.45 + h2 * 0.55;
	  float up_ = MOUTH + 0.019 - 0.016 * smoothstep(9.0, 26.0, ma) + 0.010 * smoothstep(40.0, 62.0, ma) + 0.050 * smoothstep(62.0, 84.0, ma); vec2 lp = vec2(mq.x / 0.027, (mq.y - MOUTH) / 0.0078); float lips_ = 1.0 - smoothstep(0.80, 1.20, length(lp));
	  float bd = smoothstep(0.009, -0.013, mq.y - up_ - (hairs_ - 0.5) * 0.016) * smoothstep(-0.012, 0.012, mq.y + (hairs_ - 0.5) * 0.02 - (MOUTH - 0.064 + max(0.165 - mq.z, 0.0) * 0.48)) * (1.0 - smoothstep(86.0, 97.0, ma)) * (1.0 - lips_) * step(0.02, mq.z) * (1.0 - inside);
	  base = mix(base, vec3(0.046, 0.0225, 0.0130) * (0.70 + 0.60 * hairs_), bd * (0.80 + 0.16 * smoothstep(0.35, 0.65, hairs_)));
	  k.b *= 1.0 - 0.9 * bd;
	  float sock = (1.0 - smoothstep(0.35, 1.25, length(vec2((abs(mq.x) - 0.035) / 0.034, (mq.y - BROW + 0.016) / 0.024)))) * step(0.08, mq.z) * (1.0 - inside); base = mix(base, vec3(0.50, 0.285, 0.205), sock * 0.50);   // (the giant's eyes lie in shadow, sleepless; his do not)
	  float cap = smoothstep(CROWN - 0.010, CROWN + 0.012, mq.y + (mq.z - 0.12) * 0.55 + (hairs_ - 0.5) * 0.010); base = mix(base, vec3(0.020, 0.0100, 0.0060), cap * 0.94); base = mix(base, base * vec3(0.92, 0.60, 0.55), lips_ * 0.55 * (1.0 - inside) * step(0.02, mq.z));
	  float brow_ = (1.0 - smoothstep(0.55, 1.05, length(vec2((abs(mq.x) - 0.036) / 0.026, (mq.y - BROW + (abs(mq.x) - 0.036) * 0.10) / 0.0075)))) * step(0.08, mq.z); base = mix(base, vec3(0.030, 0.0145, 0.0085) * (0.6 + 0.8 * h2), brow_ * 0.80 * (1.0 - inside)); }
"""
## the giant's skin is weathered in patches; his was a man's who lived indoors
const CALM := "vec3 base = lin(texture(skin_tex, UV).rgb); { vec3 calm_ = lin(textureLod(skin_tex, UV, 5.0).rgb); base = calm_ * pow(max(base, vec3(0.0005)) / max(calm_, vec3(0.002)), vec3(0.38)); s *= 0.82; }"
static func shader(which: String) -> Shader:
	if not _sh.has(which):
		var s := Shader.new(); var r := Gfx.ALBEDO_GLSL + WifeArt.ROOM
		match which:
			"skin": s.code = (GiantArt.SKIN % [GiantArt.VERTEX.replace("	ivec4 b = ivec4(CUSTOM0 + 0.5);", TUCKED), Gfx.ALBEDO_GLSL]).replace("//ASH\n", SHOWN).replace("vec3 base = lin(texture(skin_tex, UV).rgb);", CALM).replace("	vec3 ember = vec3(0.0);\n", BEARD.replace("MOUTH", "1.6365").replace("CROWN", "1.802").replace("BROW", "1.7365") + "	vec3 ember = vec3(0.0);\n")
			"cloth": var c := WifeArt.CLOTH; var k := c.find("	else { vec3 g = texture(grain_tex, at * 40.0)"); s.code = (c.substr(0, k) + KINDS + c.substr(k)) % ["cull_disabled", VERTEX, r]
			_: s.code = WifeArt._strands(which, "BLOWN", "", r).replace(" * mix(0.42, 1.0, smoothstep(0.0, 0.16, UV.y))", "").replace("vec3(0.036, 0.0145, 0.0070), vec3(0.128, 0.056, 0.0245)", "vec3(0.0135, 0.0066, 0.0038), vec3(0.066, 0.0315, 0.0165)").replace("(0.55 + 0.70 * s.r)", "(0.30 + 1.15 * s.r)").replace("s1 * vec3(0.10) + s2 * col_.rgb * 0.24", "s1 * vec3(0.022) + s2 * col_.rgb * 0.11").replace("about(r, 0.45) * gl * 0.045", "about(r, 0.45) * gl * 0.016")
		s.code = s.code.replace("SPECULAR_AMOUNT", "1.6"); _sh[which] = s
	return _sh[which]

static func make(parent: Node3D) -> Rig:
	var g := GiantArt.make(parent); var r := Rig.new(); r.root = g.root; r.root.name = "Husband"; r.mats = g.mats; r.mis = g.mis
	for i in 2: var m: ShaderMaterial = r.mats[i]; m.shader = shader("skin"); m.set_shader_parameter("tone", Vector3(0.78, 0.785, 0.83)); m.set_shader_parameter("pale", 0.16); m.set_shader_parameter("rim", Vector3(0.05, 0.04, 0.03))
	if _mesh.is_empty() or _fine != GiantArt.fine(): _fine = GiantArt.fine(); _mesh = ["0" if _fine else "1", "1", "hair"].map(func(nm: String) -> Mesh: return load("res://art/giant/man_%s.res" % nm))
	var c := ShaderMaterial.new(); c.shader = shader("cloth"); c.set_shader_parameter("soft_", 0.12 if Gfx.fplus else 0.34); c.set_shader_parameter("grain_tex", Gfx.pic("res://art/giant/giant_pore.webp"))
	for nm: String in ["wool", "linen", "knit"]: c.set_shader_parameter(nm + "_tex", Gfx.pic("res://art/wife/wife_%s.webp" % nm))
	r.cloth = c
	for i in 2:
		var mi := MeshInstance3D.new(); mi.name = ["Clothes", "ClothesFar"][i]; mi.mesh = _mesh[i]; mi.material_override = c; mi.custom_aabb = AABB(Vector3(-60, -30, -60), Vector3(120, 110, 120)); mi.visible = i == 0; r.root.add_child(mi); r.wear.push_back(mi)
	r.head = Node3D.new(); r.head.name = "Head"; r.root.add_child(r.head); var hs: Array[ShaderMaterial] = []
	for nm: String in ["hair", "hair_soft"]: var m := ShaderMaterial.new(); m.shader = shader(nm); m.set_shader_parameter("hair_tex", Gfx.pic("res://art/giant/man_hair.webp")); hs.push_back(m)
	hs[0].next_pass = hs[1]; hs[1].render_priority = 1; r.locks = hs; var h := MeshInstance3D.new(); h.name = "Hair"; h.mesh = _mesh[2]; h.material_override = hs[0]; r.head.add_child(h)
	r.setup(); return r

class Rig extends GiantArt.Rig:
	var cloth: ShaderMaterial; var locks: Array[ShaderMaterial] = []; var wear: Array[MeshInstance3D] = []; var head: Node3D; var thin: Array[Basis] = []; var bare := PackedVector4Array()   # (bare: the bones for his skin, which is slimmer than the giant's)
	func setup() -> void:
		bare.resize(NB * 3)
		for b in NB: thin.push_back(Basis.IDENTITY)
		for b: int in ManBones.THIN: var t: Array = ManBones.THIN[b]; thin[b] = Basis(t[0], t[1], t[2])
		for q: Array in BETWEEN: thin[q[0]] = thin[q[2]]
		super.setup()
	func show_lod(i: int) -> void:
		super.show_lod(i)
		for k in wear.size(): wear[k].visible = k == mini(i, 1)
	func upload() -> void:
		super.upload(); cloth.set_shader_parameter("bones", rows); var P := pose.P; var G := pose.G; var hd: Vector3 = P[B_HEAD]
		for b in NB:
			var top := b == B_HEAD or b == B_JAW or b == B_JAW + 1 or b == B_JAW + 2; var g := (G[b] as Basis) * thin[b]; var p: Vector3 = P[b]
			if top: g = (G[b] as Basis) * Basis.from_scale(Vector3.ONE * HEAD_K); p = hd + (p - hd) * HEAD_K
			var t := p - g * (REST[b] as Vector3); var i := b * 3; bare[i] = Vector4(g.x.x, g.y.x, g.z.x, t.x); bare[i + 1] = Vector4(g.x.y, g.y.y, g.z.y, t.y); bare[i + 2] = Vector4(g.x.z, g.y.z, g.z.z, t.z)
		for m in mats: m.set_shader_parameter("bones", bare)
		head.transform = Transform3D((G[B_HEAD] as Basis) * Basis.from_scale(Vector3.ONE * HEAD_K), hd)
	func at(b: int, rest: Vector3) -> Vector3:
		if b < B_JAW and b != B_HEAD: return super.at(b, rest)
		var hd: Vector3 = pose.P[B_HEAD]; return root.transform * (hd + ((pose.P[b] as Vector3) - hd + (pose.G[b] as Basis) * (rest - (REST[b] as Vector3))) * HEAD_K)
	## what stands about him, for all of him that shines (WifeArt.Rig.room)
	func room(up: Vector3, side: Vector3, down: Vector3, lamp_at := Vector3.ZERO, lamp := Vector3.ZERO) -> void:
		for m: ShaderMaterial in [cloth] + locks:
			m.set_shader_parameter("up_", up); m.set_shader_parameter("side_", side); m.set_shader_parameter("down_", down)
			if lamp_at != Vector3.ZERO: m.set_shader_parameter("lamp_at", lamp_at); m.set_shader_parameter("lamp_", lamp)
