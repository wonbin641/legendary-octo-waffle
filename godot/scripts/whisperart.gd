class_name WhisperArt
extends Node3D
## What 악마의 속삭임 looks like (1.107.0, Whisper): 關係逆轉 its first two ways, 時間停止 its third. In the demons' violet:
## - the ball (way 1): a thin film all round you, faint threads of light flowing over it, bright only at its rim, so from inside
##   you see the fight through it; where a shot is turned a ripple runs out from the place; the four letters 關係逆轉 go round it at
##   your waist, over and over (from inside they read from inside), against the way the threads flow. It closes round you from the
##   floor up, and in its last seconds it thins and beats;
## - the wave (way 2): a shell of the same light that leaves you and passes through the whole map; faint when it is said again at once;
## - what has been turned (either way): a violet streak behind each, and a glow about it, all of them one mesh (streaks);
## - what hangs while time stands still (way 3): round each a dial's thin ring, as much of it bright as there is time left, and the
##   streak of the flight it was stopped in behind it (hang).
## Nothing is worked out here: Whisper says where everything is.

const COL := Color("b04dff"); const PALE := Color("e2bdff")
const LETTERS := "關係逆轉"; const STILL := "時間停止"
const RIPPLES := 8          # how many can be seen at once (the oldest goes)
const RIPPLE_T := 0.55      # how long one takes
const AT_WAIST := 0.02      # the letters' height over the ball's middle (a share of its radius)
const ROUNDS := 3           # how many times the four stand round it
const WAVE_T := 0.7; const WAVE_R := 150.0
const STREAKS := 480        # as many at most as are drawn

var ball := MeshInstance3D.new(); var ball_m := ShaderMaterial.new(); var ring := Node3D.new(); var signs: Array[Label3D] = []
var wave := MeshInstance3D.new(); var wave_m := ShaderMaterial.new(); var wave_t := -1.0; var wave_k := 1.0
var trails := MultiMeshInstance3D.new(); var rip := PackedVector4Array(); var rip_i := 0
var dials := MultiMeshInstance3D.new(); var dial_m := ShaderMaterial.new()
var turn := 0.0; var clock := 0.0; var inside := true

func _init() -> void:
	name = "WhisperArt"; rip.resize(RIPPLES)
	for i in RIPPLES: rip[i] = Vector4(0, 1, 0, 9.0)
	var s := SphereMesh.new(); s.radius = 1.0; s.height = 2.0; s.radial_segments = 48; s.rings = 24
	ball_m.shader = _shader("ball", BALL); ball.mesh = s; ball.material_override = ball_m
	wave_m.shader = _shader("wave", WAVE); wave.mesh = s; wave.material_override = wave_m
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = _ribbon(); mm.instance_count = STREAKS; mm.visible_instance_count = 0
	trails.multimesh = mm; var tm := ShaderMaterial.new(); tm.shader = _shader("trail", TRAIL, true); trails.material_override = tm; trails.custom_aabb = AABB(Vector3(-400, -100, -400), Vector3(800, 400, 800))
	var md := MultiMesh.new(); md.transform_format = MultiMesh.TRANSFORM_3D; md.use_custom_data = true; md.mesh = _card(); md.instance_count = STREAKS; md.visible_instance_count = 0
	dials.multimesh = md; dial_m.shader = _shader("dial", DIAL, true); dials.material_override = dial_m; dials.custom_aabb = trails.custom_aabb
	for n: GeometryInstance3D in [ball, wave, trails, dials]: n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.visible = false; add_child(n)
	add_child(ring); ring.visible = false
	for i in LETTERS.length() * ROUNDS:
		var l := Label3D.new(); l.text = LETTERS[i % LETTERS.length()]; l.font = brush(); l.font_size = 96; l.pixel_size = 0.0036; l.outline_size = 22; l.outline_modulate = Color(0.3, 0.04, 0.62); l.outline_render_priority = 1; l.shaded = false; l.double_sided = false; l.modulate = PALE; l.fixed_size = false
		l.alpha_cut = Label3D.ALPHA_CUT_DISABLED; l.no_depth_test = false; l.render_priority = 2; l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; ring.add_child(l); signs.push_back(l)

# ---------------- the letters' fonts ----------------
static var _brush: Font = null; static var _lent: Array = []   # (_lent: the body's two, kept: let go of they would be loaded again without what is put to them here)
## the four letters as a brush writes them, for where they stand large
static func brush() -> Font:
	if _brush == null: _brush = load("res://fonts/yarrhanja_brush.ttf")
	return _brush
## ...and for lines of text: none of the game's fonts has them, so the body's two fall back to a small one that does (the others fall
## back to the body's: Main, ToyKit.hand)
static func lettered() -> void:
	if not _lent.is_empty(): return
	var small: Font = load("res://fonts/yarrhanja_text.ttf")
	for q: String in ["Regular", "SemiBold"]: var f: FontFile = load("res://fonts/ibmplexsanskr_IBMPlexSansKR-%s.ttf" % q); f.fallbacks = [small]; _lent.push_back(f)

# ---------------- the ball ----------------
## where it is: c its middle, r how wide, up how far it has closed over you (0 .. 1), k how strongly it is seen, eye: the camera
func place(c: Vector3, r: float, up: float, k: float, eye: Vector3, dt: float) -> void:
	clock += dt; turn -= dt * 0.7; var on := k > 0.01; ball.visible = on; ring.visible = on
	for i in RIPPLES: var q := rip[i]; q.w += dt / RIPPLE_T; rip[i] = q
	if not on: return
	ball.position = c; ball.scale = Vector3.ONE * r; inside = eye.distance_to(c) < r * 1.02
	ball_m.set_shader_parameter("k", k); ball_m.set_shader_parameter("up", up); ball_m.set_shader_parameter("clock", clock); ball_m.set_shader_parameter("rip", rip); ball_m.set_shader_parameter("inside", 1.0 if inside else 0.0)
	ring.position = c + Vector3(0.0, r * AT_WAIST, 0.0); var n := signs.size(); var rr := r * (0.985 if inside else 1.02); var shown := smoothstep(0.45, 0.8, up) * k
	for i in n:   # (each upright, its face to you: outward when seen from without, inward from within, so that they read 關係逆轉 from left to right either way)
		var a := turn + (TAU * i / n) * (-1.0 if inside else 1.0); var out := Vector3(sin(a), 0.0, cos(a)); var l := signs[i]
		l.transform = Transform3D(Basis(Vector3.UP, a + (PI if inside else 0.0)), out * rr); l.modulate.a = 0.95 * shown; l.outline_modulate.a = 0.75 * shown
## a shot turned at p: a ripple runs out over the ball from there
func ripple(c: Vector3, p: Vector3) -> void:
	var d := p - c; d = d.normalized() if d.length() > 0.01 else Vector3.FORWARD
	rip[rip_i] = Vector4(d.x, d.y, d.z, 0.0); rip_i = (rip_i + 1) % RIPPLES

# ---------------- the wave ----------------
## (k: how bright. One that goes out before the last has faded takes over its light, so that pressed again and again it does not flicker)
func wave_from(c: Vector3, k := 1.0) -> void: wave_k = maxf(k, wave_k * (1.0 - wave_t / WAVE_T) if wave_t >= 0.0 else 0.0); wave_t = 0.0; wave.position = c; wave.visible = true
func step(dt: float, soft: bool) -> void:
	if wave_t < 0.0: return
	wave_t += dt; var u := wave_t / WAVE_T
	if u >= 1.0: wave_t = -1.0; wave.visible = false; return
	wave.scale = Vector3.ONE * lerpf(0.6, WAVE_R, u * u * (3.0 - 2.0 * u) * 0.35 + 0.65 * u); wave_m.set_shader_parameter("k", (1.0 - u) * wave_k * (0.45 if soft else 1.0))

# ---------------- what has been turned ----------------
## a streak for each: [from (its tail), to (its head), how wide, how bright]
func streaks(list: Array) -> void:
	var mm := trails.multimesh; var n := mini(list.size(), STREAKS); trails.visible = n > 0; mm.visible_instance_count = n
	for i in n:
		var q: Array = list[i]; var a: Vector3 = q[0]; var b: Vector3 = q[1]
		mm.set_instance_transform(i, Transform3D(Basis(b - a, Vector3(float(q[2]), 0, 0), Vector3(0, 0, 1)), a)); mm.set_instance_custom_data(i, Color(float(q[2]), float(q[3]), 0.0, 0.0))

# ---------------- what hangs in the air ----------------
const DIAL_R := 0.2         # a dial's half width (m; far off it is drawn wider, as the streaks)
## how strongly each is drawn when there are n (hundreds of stars at once: fainter, or they are one white cloud)
static func many(n: int) -> float: return clampf(sqrt(40.0 / maxf(n, 1.0)), 0.3, 1.0)
## a dial round each of list ([where, ...]); rest: how much of the time is left (1 .. 0)
func hang(list: Array, rest: float) -> void:
	var mm := dials.multimesh; var n := mini(list.size(), STREAKS); dials.visible = n > 0; mm.visible_instance_count = n
	if n == 0: return
	dial_m.set_shader_parameter("rest", clampf(rest, 0.0, 1.0)); var k := Color(DIAL_R, many(n), 0.0, 0.0)
	for i in n: mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, list[i][0])); mm.set_instance_custom_data(i, k)
static var _sq: ArrayMesh = null
static func _card() -> ArrayMesh:
	if _sq == null:
		var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(-1, -1, 0), Vector3(1, -1, 0), Vector3(-1, 1, 0), Vector3(1, 1, 0)]); arr[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 1, 3, 2])
		_sq = ArrayMesh.new(); _sq.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return _sq

## a strip of two sides: x along the streak (0 the tail .. 1 the head, a little over for its glow), y across
static var _rib: ArrayMesh = null
static func _ribbon() -> ArrayMesh:
	if _rib == null:
		var v := PackedVector3Array(); var ix := PackedInt32Array()
		for i in 7: var x := i / 6.0; v.push_back(Vector3(x, -1, 0)); v.push_back(Vector3(x, 1, 0))
		for i in 6: var o := i * 2; ix.append_array([o, o + 1, o + 2, o + 1, o + 3, o + 2])
		var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = v; arr[Mesh.ARRAY_INDEX] = ix; _rib = ArrayMesh.new(); _rib.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return _rib

# ---------------- the shaders ----------------
static var _shaders := {}
## each mixed into the picture as it is shown, on either renderer (Gfx.SHOWN_GLSL): not added, which over snow and the toy rooms' bright floors was only white.
## (No uniform of theirs may have the name of a thing of that part's own, t or s or c: on Forward+ it is read there too, and nothing is drawn)
## own: it puts its corners where they go itself. Never by POSITION: Rehearsal takes such a one for a sheet over the whole screen, leaves it
## out, and the game stopped a moment as the first shot was turned (1.105.0)
static func _shader(key: String, body: String, own := false) -> Shader:
	if not _shaders.has(key): var sh := Shader.new(); sh.code = (HEAD if not own else HEAD.replace("unshaded,", "unshaded, skip_vertex_transform,")) + Gfx.SHOWN_GLSL + body.replace("$OUT", OUT); _shaders[key] = sh
	return _shaders[key]
const HEAD := "shader_type spatial;\nrender_mode unshaded, blend_mix, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;\n"
const OUT := """
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	ALBEDO = col; ALPHA = clamp(a, 0.0, 1.0);
#else
	vec4 s = shown(col, clamp(a, 0.0, 1.0), SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX); ALBEDO = s.rgb; ALPHA = s.a;
#endif
"""
const BALL := """
uniform float k = 0.0; uniform float up = 1.0; uniform float clock = 0.0; uniform float inside = 1.0;
uniform vec4 rip[8];
varying vec3 at;
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.99, 78.23))) * 437.58); }
float noise(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y); }
void vertex() { at = VERTEX; }
void fragment() {
	vec3 d = normalize(at); float nv = abs(dot(normalize(NORMAL), VIEW)); float rim = pow(1.0 - nv, 2.4);
	float lon = atan(d.x, d.z); float lat = asin(clamp(d.y, -1.0, 1.0)); float s1 = sin(lon); float c1 = cos(lon);
	float w = noise(vec2(s1, c1) * 2.2 + vec2(lat * 2.0, clock * 0.25)) + 0.5 * noise(vec2(c1, s1) * 4.6 + vec2(clock * 0.4, lat * 3.4));   // (threads: where a slow noise crosses a line)
	float thread = 1.0 - smoothstep(0.0, 0.055, abs(fract(w * 3.0 + clock * 0.12) - 0.5));
	float ring = 0.0;   // the ripples, out from where something was turned
	for (int i = 0; i < 8; i++) { float u = rip[i].w; if (u >= 1.0) continue; float g = acos(clamp(dot(d, rip[i].xyz), -1.0, 1.0)); float b = g - u * 1.9; ring += (1.0 - u) * exp(-b * b * 55.0) + (1.0 - u) * (1.0 - u) * exp(-g * g * 26.0); }
	float edge = up * 2.3 - 1.15; float there = 1.0 - smoothstep(edge - 0.02, edge + 0.02, d.y); float seam = exp(-pow((d.y - edge) * 9.0, 2.0)) * step(up, 0.999);
	vec2 q = (SCREEN_UV - 0.5) * vec2(VIEWPORT_SIZE.x / VIEWPORT_SIZE.y, 1.0); float clear = mix(1.0, smoothstep(0.04, 0.3, length(q)), inside);   // (from inside: nothing of it over what you aim at)
	ring = min(ring, 1.0);
	float film = mix(0.72 * rim + 0.16, 0.075, inside); float th = thread * mix(0.5, 0.3, inside) * (0.45 + 0.55 * mix(rim, 1.0, inside));
	float a = clamp((film + th) * there * clear + ring * mix(0.75, 0.42, inside) * there * mix(1.0, 0.35 + 0.65 * clear, inside) + seam * 0.85, 0.0, 0.92);
	vec3 col = mix(vec3(0.36, 0.06, 0.82), vec3(0.86, 0.62, 1.0), clamp(0.5 * rim * (1.0 - inside) + 1.4 * th + 0.75 * ring + 0.9 * seam, 0.0, 1.0)); a *= k;
	if (a < 0.003) discard;
$OUT
}
"""
const WAVE := """
uniform float k = 0.0;
varying vec3 at;
void vertex() { at = VERTEX; }
void fragment() {
	vec3 d = normalize(at); float bands = 0.55 + 0.45 * sin(d.y * 60.0 + 4.0 * sin(atan(d.x, d.z) * 3.0)); float a = k * (0.14 + 0.22 * bands) * smoothstep(-0.9, -0.2, d.y); vec3 col = mix(vec3(0.42, 0.08, 0.9), vec3(0.8, 0.5, 1.0), bands * bands);
	if (a < 0.003) discard;
$OUT
}
"""
const TRAIL := """
varying vec2 u; varying float bright;
void vertex() {
	// a strip turned to the eye: along the streak it lies in, as wide as it is told
	vec3 a = MODEL_MATRIX[3].xyz; vec3 l = MODEL_MATRIX[0].xyz; vec3 eye = INV_VIEW_MATRIX[3].xyz; float w = INSTANCE_CUSTOM.x * max(1.0, distance(a + l, eye) / 11.0); float len = max(length(l), 0.001); vec3 dir = l / len;   // (far off it is drawn wider: never under a few points of the picture)
	vec3 p = a - dir * w * 0.2 + dir * (len + w * 1.2) * VERTEX.x; vec3 side = cross(dir, eye - p); side = length(side) > 0.0001 ? normalize(side) : vec3(0.0, 1.0, 0.0);
	p += side * VERTEX.y * w; u = vec2(VERTEX.x * (len + w * 1.2) - len, VERTEX.y) ; u.x = VERTEX.x < 0.999 ? VERTEX.x : 1.0; bright = INSTANCE_CUSTOM.y;
	VERTEX = (VIEW_MATRIX * vec4(p, 1.0)).xyz;
}
void fragment() {
	float across = 1.0 - abs(u.y); float body = across * across; float along = pow(clamp(u.x, 0.0, 1.0), 1.6) * smoothstep(1.0, 0.9, u.x);
	float a = min(bright * along * (0.85 * body + 0.7 * pow(across, 4.0)), 0.96); vec3 col = mix(vec3(0.42, 0.05, 0.95), vec3(0.97, 0.9, 1.0), pow(across, 4.0) * u.x * u.x);
	if (a < 0.003) discard;
$OUT
}
"""
const DIAL := """
uniform float rest = 1.0;   // how much of the time is left
varying vec2 u; varying float bright;
void vertex() {
	vec3 p = MODEL_MATRIX[3].xyz; vec3 eye = INV_VIEW_MATRIX[3].xyz; float w = INSTANCE_CUSTOM.x * max(1.0, distance(p, eye) / 9.0);   // (its face to you)
	u = VERTEX.xy; bright = INSTANCE_CUSTOM.y; VERTEX = (VIEW_MATRIX * vec4(p + (INV_VIEW_MATRIX[0].xyz * VERTEX.x + INV_VIEW_MATRIX[1].xyz * VERTEX.y) * w, 1.0)).xyz;
}
void fragment() {
	float r = length(u); float soft = fwidth(u.x) * 1.4; float ring = 1.0 - smoothstep(0.045, 0.06 + soft, abs(r - 0.84));
	float turn = atan(u.x, u.y) / 6.2831853; turn += turn < 0.0 ? 1.0 : 0.0; float lit = turn < rest ? 1.0 : 0.22;   // (from the top, clockwise)
	vec2 way = vec2(sin(rest * 6.2831853), cos(rest * 6.2831853)); float along = dot(u, way); float off = abs(u.x * way.y - u.y * way.x);
	float hand = step(0.0, along) * (1.0 - smoothstep(0.03, 0.045 + soft, off)) * (1.0 - smoothstep(0.6, 0.66, along)); float glow = 0.2 * smoothstep(1.0, 0.5, r);
	float a = min(bright * (ring * lit * 0.95 + hand * 0.6 + glow), 0.95); vec3 col = mix(vec3(0.55, 0.2, 1.0), vec3(0.95, 0.86, 1.0), clamp(ring * lit + 0.6 * hand, 0.0, 1.0));
	if (a < 0.004) discard;
$OUT
}
"""
