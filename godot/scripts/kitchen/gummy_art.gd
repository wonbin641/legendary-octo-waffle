class_name GummyArt
extends RefCounted
## The kitchen's jelly bears (1.101.0): eight colours of see-through jelly in the shape a sweet's mould gives a bear, small
## ears, short thick arms on its belly, soles to the front. What is shot into one is seen inside it. Its paint is a jelly
## of its own: light goes in at its thin edges and comes out there, its middle is deeper, and it shines wet

const N := 8
const LOOKS := [{"id": "straw", "name": "딸기", "c": "f0283c"}, {"id": "orange", "name": "오렌지", "c": "ff7a12"}, {"id": "lemon", "name": "레몬", "c": "ffd21e"}, {"id": "apple", "name": "풋사과", "c": "5cc42a"},
	{"id": "soda", "name": "소다", "c": "22a4f0"}, {"id": "grape", "name": "포도", "c": "8a3fd8"}, {"id": "peach", "name": "복숭아", "c": "ff7fa8"}, {"id": "pine", "name": "파인애플", "c": "f4ecc8"}]
const HOLDS := 10                 # as many shots as it takes in

const DEEP := "const float DEEP = 2.0;\n"   # how deep its colour is (1.35 a milky pastel, 2.2 the colour as written, 3 like stained glass, where the shots caught in it are lost)
const JELLY := """
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, unshaded, fog_disabled;
uniform vec4 col = vec4(1.0, 0.2, 0.2, 0.62);   // (as written: given as a Vector4, for a Color is turned into light on its way here on the computer's renderer and not on the web's)
uniform float bright = 1.0; uniform float hot = 0.0;
%s
varying vec3 wn;
void vertex() { wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); }
void fragment() {
	float nv = clamp(dot(NORMAL, VIEW), 0.0, 1.0); float up = wn.y * 0.5 + 0.5; float edge = pow(1.0 - nv, 1.7);
	vec3 full = pow(col.rgb, vec3(DEEP)); vec3 deep = full * mix(0.42, 0.95, up); vec3 thin = mix(full, vec3(1.0), 0.05) * mix(0.8, 1.15, up);
	vec3 c = mix(deep, thin, edge);
	c += mix(full, col.rgb, 0.5) * 0.35 * pow(clamp(dot(wn, normalize(vec3(-0.35, -0.75, -0.3))), 0.0, 1.0), 2.0);   // (the light that went in at the top comes out below)
	vec3 r = reflect(-VIEW, NORMAL); float hi = smoothstep(0.90, 0.965, dot(r, normalize(vec3(0.45, 0.75, 0.3)))) + 0.35 * smoothstep(0.93, 0.98, dot(r, normalize(vec3(-0.6, 0.35, 0.5))));
	c += vec3(1.0) * hi * 0.95 + vec3(0.65, 0.72, 0.85) * (0.05 + 0.5 * pow(1.0 - nv, 5.0)) * up;
	c = mix(c, vec3(1.0, 0.42, 0.08) * 1.3, hot * 0.45);
	ALBEDO = albedo_of(c * bright); ALPHA = clamp(mix(col.a, 0.93, edge) + hi * 0.5, 0.0, 1.0);
}
"""
## the far wall of it, seen through it: deep and solid, so that what shows through a bear is its own colour and what is caught
## in it, not the room behind
const WALL := """
shader_type spatial;
render_mode cull_front, unshaded, fog_disabled;
uniform vec4 col = vec4(1.0, 0.2, 0.2, 1.0);
uniform float bright = 1.0; uniform float hot = 0.0;
%s
varying vec3 wn;
void vertex() { wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); }
void fragment() {
	float low = clamp(0.5 - wn.y * 0.5, 0.0, 1.0); vec3 full = pow(col.rgb, vec3(DEEP)); vec3 c = full * mix(0.36, 0.9, low * low) + full * full * 0.2;
	ALBEDO = albedo_of(mix(c, vec3(1.0, 0.36, 0.05), hot * 0.4) * bright);
}
"""
static var _sh: Shader = null
static var _wall: Shader = null
static func mat(i: int) -> ShaderMaterial:
	if _sh == null: _sh = Shader.new(); _sh.code = JELLY % (DEEP + Gfx.ALBEDO_GLSL); _wall = Shader.new(); _wall.code = WALL % (DEEP + Gfx.ALBEDO_GLSL)
	var m := ShaderMaterial.new(); m.shader = _sh; var c := Color(str(LOOKS[i].c)); m.set_shader_parameter("col", Vector4(c.r, c.g, c.b, 0.52)); var w := ShaderMaterial.new(); w.shader = _wall; w.set_shader_parameter("col", Vector4(c.r, c.g, c.b, 1.0)); m.next_pass = w; return m
## how it is now: hot (melting), as bright as a hit makes it
static func set_on(m: ShaderMaterial, key: String, v: float) -> void: m.set_shader_parameter(key, v); (m.next_pass as ShaderMaterial).set_shader_parameter(key, v)
static var _mats := {}
static func shared(i: int) -> ShaderMaterial:
	if not _mats.has(i): _mats[i] = mat(i)
	return _mats[i]

## its body: about its foot's middle. A bear out of a mould is one thick lump: a belly, a chest, legs with their soles up front
static func body(k: ArtKit) -> void:
	k.paint("ffffff", 0.0, 0.1); k.ball(Vector3(0.0, 0.78, 0.0), Vector3(0.63, 0.66, 0.5), 24, 16)
	for s: float in [-1.0, 1.0]: k.ball(Vector3(s * 0.36, 0.3, 0.3), Vector3(0.26, 0.28, 0.4), 16, 11); k.ball(Vector3(s * 0.37, 0.33, 0.62), Vector3(0.21, 0.24, 0.13), 14, 9)
	for j in 3: k.at(Vector3(0.0, 0.66 + 0.17 * j, 0.0), Vector3(0.0, 0.0, 0.0), Vector3(1.0, 1.0, 0.82)); k.torus([0.6, 0.6, 0.55][j], 0.028, 22, 5, 0.9, PI - 0.9); k.pop()   # (the mould's ridges over its belly)
static func arm(k: ArtKit, s: float) -> void: k.paint("ffffff", 0.0, 0.1); k.at(Vector3.ZERO, Vector3(-0.75, -s * 0.35, s * 0.3)); k.ball(Vector3(0.0, -0.2, 0.0), Vector3(0.17, 0.32, 0.18), 14, 10); k.pop()
static func head(k: ArtKit) -> void:   # (about its neck)
	k.paint("ffffff", 0.0, 0.1); k.ball(Vector3(0.0, 0.36, 0.03), Vector3(0.5, 0.45, 0.45), 22, 14); k.ball(Vector3(0.0, 0.25, 0.42), Vector3(0.23, 0.17, 0.17), 14, 9)
	for s: float in [-1.0, 1.0]: k.at(Vector3(s * 0.36, 0.74, 0.0)); k.ball(Vector3.ZERO, Vector3(0.17, 0.17, 0.12), 13, 9); k.pop()
## what of it is not see-through: its eyes, nose and mouth, pressed into it
static func face(k: ArtKit, i: int) -> void:
	var c := Color(str(LOOKS[i].c)); var d := c.darkened(0.62)
	for s: float in [-1.0, 1.0]: KkBase.toon_eye(k, Vector3(s * 0.185, 0.45, 0.435), Vector3(s * 0.34, 0.2, 1.0).normalized(), 0.088, Vector2(-s * 0.1, -0.1), 0.5, c.darkened(0.3), s)
	k.paint(d, 0.0, 0.2).ball(Vector3(0.0, 0.325, 0.578), Vector3(0.065, 0.045, 0.035), 10, 6)
	k.tube(PackedVector3Array([Vector3(-0.1, 0.19, 0.565), Vector3(-0.04, 0.165, 0.592), Vector3(0.0, 0.185, 0.6), Vector3(0.04, 0.165, 0.592), Vector3(0.1, 0.19, 0.565)]), 0.013, 5)
	for s: float in [-1.0, 1.0]: KkBase.mark(k, Vector3(s * 0.36, 0.745, 0.115), Vector3(0.0, 0.0, 1.0), 0.085, 0.085, c.darkened(0.22), 0.4, 0.012)
## a shot caught in it
static func dart(k: ArtKit) -> void:
	k.paint("ff8a2a", 0.0, 0.5).tube(PackedVector3Array([Vector3(0.0, 0.0, -0.15), Vector3(0.0, 0.0, 0.08)]), 0.042, 8); k.paint("2f6fd0", 0.0, 0.4).tube(PackedVector3Array([Vector3(0.0, 0.0, 0.08), Vector3(0.0, 0.0, 0.13)]), [0.044, 0.03], 8); k.ball(Vector3(0.0, 0.0, 0.15), Vector3(0.06, 0.06, 0.025), 9, 5)
## what is left of a melted one: a pool of it, an ear still showing
static func pool(k: ArtKit) -> void:
	var n := 26; var edge := PackedVector3Array(); var mid := PackedVector3Array(); var top := PackedVector3Array()
	for q in n: var a := TAU * q / n; var r := 0.95 + 0.13 * sin(a * 3.0) + 0.08 * sin(a * 5.0 + 1.0); edge.push_back(Vector3(cos(a) * r, 0.0, sin(a) * r)); mid.push_back(Vector3(cos(a) * r * 0.9, 0.08, sin(a) * r * 0.9)); top.push_back(Vector3(cos(a) * r * 0.45, 0.14, sin(a) * r * 0.45))
	k.paint("ffffff", 0.0, 0.1).grid([edge, mid, top], true, true); k.cap(top, Vector3.DOWN)
	k.ball(Vector3(0.2, 0.12, -0.1), Vector3(0.3, 0.17, 0.26), 13, 7); k.ball(Vector3(-0.15, 0.17, 0.18), Vector3(0.15, 0.14, 0.12), 11, 7)
## a little bear: what a burst one leaves
static func cub(k: ArtKit) -> void:
	k.paint("ffffff", 0.0, 0.1); k.ball(Vector3(0.0, 0.17, 0.0), Vector3(0.14, 0.15, 0.11), 11, 8); k.ball(Vector3(0.0, 0.37, 0.01), Vector3(0.115, 0.105, 0.1), 11, 8)
	for s: float in [-1.0, 1.0]: k.ball(Vector3(s * 0.085, 0.46, 0.0), Vector3(0.04, 0.04, 0.03), 7, 5); k.ball(Vector3(s * 0.085, 0.07, 0.07), Vector3(0.06, 0.065, 0.09), 8, 6); k.ball(Vector3(s * 0.12, 0.23, 0.06), Vector3(0.04, 0.07, 0.05), 7, 5)
