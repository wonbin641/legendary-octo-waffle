class_name GiantDoor
extends RefCounted
## The huge door in the bathroom's south wall, opened (GiantSecret, (다음 버전)): its leaf about its hinge and its lever (BathArt.door draws
## each by itself), and what falls into the room past it: the light of his storage, blue from the bottles on one side and gold from those
## on the other. It lies on what is drawn there already (SPILL: an overlay on the floor, the mat, the frame, the walls and the leaf, so
## nothing of theirs is changed), stands in the air (SHAFT) and shows the dust in it (DUST); the leaf's edge and the 주인공 keep it off what is
## behind them. No lamp of the engine's: one more would have every shader of the room made again. Put back as it was at the end.

const HINGE := Vector2(-8.95, 71.1); const WIDTH := 17.85; const LEVER := Vector3(7.9, 15.5, 0.0)   # (x and z; how wide the leaf is; what the lever turns about)
const LINED := ["floor|", "walls|", "door|", "lever|", "bathroom|towel", "bathroom|paint", "bathroom|marble", "bathroom|wall_tile", "bathroom|mosaic"]
## what comes to a place from either side of the storage: through the doorway (x -9 to 9, up to 32, at z 71), past the leaf, past
## the 주인공. Softer the further it has come
const BEAM := """
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
#define GAIN 1.0
#else
#define GAIN 2.1   // (Forward+ adds it to the light, not to the picture: on what is lit already less of it is seen)
#endif
uniform vec4 leaf = vec4(-8.95, 71.1, 8.9, 71.1); uniform vec4 who = vec4(0.0, 0.0, -99.0, 1.7); uniform float lit = 1.0; uniform float clock = 0.0;   // (leaf: its hinge and its free edge, x and z; who: feet, how tall)
const vec3 BLUE = vec3(0.150, 0.170, 1.00); const vec3 GOLD = vec3(1.00, 0.460, 0.100); const vec3 SB = vec3(11.5, 17.0, 100.0); const vec3 SG = vec3(-11.5, 17.0, 100.0);
float comes(vec3 p, vec3 s) {
	vec2 d = s.xz - p.xz; float l = max(length(d), 0.01); d /= l; float to = max(71.0 - p.z, 0.0); float soft = 0.06 + to * 0.040; float v = 1.0;
	if (to > 0.0) { vec3 c = mix(p, s, to / max(s.z - p.z, 0.01)); v = smoothstep(-9.0 - soft, -9.0 + soft, c.x) * (1.0 - smoothstep(9.0 - soft, 9.0 + soft, c.x)) * (1.0 - smoothstep(32.0 - soft, 32.0 + soft, c.y)); }
	vec2 e = leaf.zw - leaf.xy; vec2 h = leaf.xy - p.xz; float q = d.x * e.y - d.y * e.x; if (abs(q) < 0.001) q = 0.001;   // (where the way there crosses the leaf's line)
	v *= 1.0 - step(0.0, (h.x * e.y - h.y * e.x) / q) * smoothstep(-soft, soft, (1.0 - (h.x * d.y - h.y * d.x) / q) * abs(q));
	vec2 w = who.xz - p.xz; float al = dot(w, d);
	if (al > 0.04) { float y = (p.y + al * (s.y - p.y) / l - who.y) * 1.7 / who.w; float r = (y < 1.45 ? mix(0.15, 0.24, smoothstep(0.1, 1.0, y)) : 0.115) * who.w / 1.7; float sf = 0.02 + al * 0.045; v *= 1.0 - (1.0 - smoothstep(r - sf, r + sf, abs(w.x * d.y - w.y * d.x))) * (1.0 - smoothstep(1.74 - sf, 1.74 + sf, y)); }
	return v;
}
vec3 film(vec3 c) { c = max(c, vec3(0.0)); c = c * (1.0 + c / 5.0) / (1.0 + c); return mix(c * 12.92, 1.055 * pow(c, vec3(1.0 / 2.4)) - 0.055, step(vec3(0.0031308), c)); }
"""
const SPILL := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_back, fog_disabled, shadows_disabled;
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable, hint_default_white; uniform vec2 uv_scale = vec2(1.0); uniform float shine = 0.0; uniform float self = 0.0;
varying vec3 wp; varying vec3 wn; varying vec3 col;
//ALBEDO
//BEAM
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = MODEL_NORMAL_MATRIX * NORMAL; col = pow(max(COLOR.rgb, vec3(0.0)), vec3(2.2)); }
// the whole of either wall of bottles as this place has it through the doorway: by the part of it that is seen past the leaf
vec3 around(vec3 p, vec3 n) {
	float dz = max(71.0 - p.z, 0.03); float a0 = atan(-9.0 - p.x, dz); float a1 = atan(9.0 - p.x, dz); vec2 f = leaf.zw - p.xz; if (f.y > 0.0) a0 = max(a0, atan(f.x, f.y)); float w = a1 - a0; vec3 e = vec3(0.0); if (w <= 0.0) return e;
	for (int i = 0; i < 6; i++) {
		float a = a0 + w * (float(i) + 0.5) / 6.0; vec2 d = vec2(sin(a), max(cos(a), 0.02)); float s = d.x < 0.0 ? -1.0 : 1.0; float t = (s * 14.0 - p.x) / (abs(d.x) < 0.02 ? s * 0.02 : d.x); vec3 c = (s > 0.0 ? BLUE * 1.5 : GOLD * 1.15) * smoothstep(71.5, 76.0, p.z + d.y * t) * exp(-t * 0.006);
		float lo = atan((1.6 - p.y) / t); float hi = atan(min((38.0 - p.y) / t, (32.0 - p.y) * d.y / dz)); if (hi <= lo) continue;
		for (int j = 0; j < 2; j++) { float el = mix(lo, hi, (float(j) + 0.5) / 2.0); e += c * max(dot(n, vec3(d.x * cos(el), sin(el), d.y * cos(el))), 0.0) * cos(el) * (hi - lo) * 0.5; }
	}
	return e * w / 6.0 / 3.1416;
}
void fragment() {
	vec3 p = wp; vec3 n = normalize(wn); vec3 a = col * texture(tex, UV * uv_scale).rgb; vec3 lb = normalize(SB - p); vec3 lg = normalize(SG - p); vec3 v = normalize(CAMERA_POSITION_WORLD - p); float b = max(dot(n, lb), 0.0); float g = max(dot(n, lg), 0.0);
	float vb = self > 0.5 ? smoothstep(71.4, 76.0, p.z) : comes(p, SB); float vg = self > 0.5 ? smoothstep(71.4, 76.0, p.z) : comes(p, SG); vec3 e = BLUE * 0.80 * b * vb + GOLD * 0.42 * g * vg; if (self < 0.5) e += around(p, n) * 0.55;
	vec3 hb = normalize(lb + v); vec3 hg = normalize(lg + v); vec3 o = a * e + 0.5 * shine * (BLUE * vb * pow(max(dot(n, hb), 0.0), 60.0) * step(0.001, b) + GOLD * vg * pow(max(dot(n, hg), 0.0), 60.0) * step(0.001, g)); ALBEDO = show(film(o * lit * GAIN));
}
"""
## the light standing in the air: from this pane on (just past the 주인공, so that they stand dark before it) as far as the door
const SHAFT := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable; varying vec3 wp;
//ALBEDO
//BEAM
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec3 r = normalize(wp - CAMERA_POSITION_WORLD); float t1 = (70.9 - wp.z) / max(r.z, 0.02); if (r.y < 0.0) t1 = min(t1, (0.02 - wp.y) / r.y); t1 = clamp(t1, 0.0, 45.0); float j = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715)))); vec2 s = vec2(0.0);
	for (int i = 0; i < STEPS; i++) { vec3 p = wp + r * t1 * (float(i) + j) / float(STEPS); float k = exp((p.z - 71.0) * 0.045) * (0.55 + 0.9 * texture(noise_tex, vec2(p.x * 0.03 + clock * 0.004, p.y * 0.03 - clock * 0.006) + p.z * 0.011).r); s += k * vec2(comes(p, SB), comes(p, SG)); }
	s *= t1 / float(STEPS); ALBEDO = show(film((BLUE * s.x * 0.0105 + GOLD * s.y * 0.0032) * lit * (1.0 + (GAIN - 1.0) * 0.25)));
}
"""
const DUST := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;
varying vec3 tint;
//ALBEDO
//BEAM
void vertex() {
	vec4 q = INSTANCE_CUSTOM; vec3 c = MODEL_MATRIX[3].xyz + vec3(sin(clock * 0.21 + q.x * 40.0) * 1.2, mod(clock * (0.10 + 0.30 * q.y) + q.z * 18.0, 18.0), cos(clock * 0.17 + q.y * 50.0) * 1.2);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], vec4(c, 1.0)); float z = -(MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).z; float s = max(mix(0.018, 0.05, q.w), z * 0.0012); VERTEX = vec3(VERTEX.xy * s, 0.0);
	tint = (vec3(0.45, 0.50, 1.0) * comes(c, SB) + vec3(1.0, 0.72, 0.30) * comes(c, SG)) * smoothstep(0.4, 2.0, z) * (0.35 + 0.65 * pow(0.5 + 0.5 * sin(clock * (0.6 + q.x) + q.z * 60.0), 2.0));
}
void fragment() { float r = length(UV * 2.0 - 1.0); ALBEDO = show(tint * pow(max(1.0 - r, 0.0), 1.6) * lit); }
"""
static var _sh := {}
static func shader(n: String, code: String) -> Shader:
	if not _sh.has(n): var s := Shader.new(); s.code = code.replace("//ALBEDO", Gfx.ALBEDO_GLSL + PotionArt.SHOW).replace("//BEAM", BEAM); _sh[n] = s
	return _sh[n]

var leaf: Array[MeshInstance3D] = []; var lever: Array[MeshInstance3D] = []; var dark: Array[MeshInstance3D] = []; var over: Array[MeshInstance3D] = []; var own: Array = []   # (own: [a mesh of the leaf's, its material before])
var mats: Array[ShaderMaterial] = []; var days: Array[ShaderMaterial] = []; var pane: MeshInstance3D; var dust: MultiMeshInstance3D; var open := 0.0; var clock := 0.0

## drawn: the room's meshes by their names (RoomArt.drawn)
func make(parent: Node3D, drawn: Dictionary, phone := false) -> void:
	var none := ImageTexture.create_from_image(Image.create_empty(1, 1, false, Image.FORMAT_RGB8))
	for key: String in drawn:
		var mi: MeshInstance3D = drawn[key]; var on_leaf := key.begins_with("door|") or key.begins_with("lever|")
		if key.begins_with("doordark|"): dark.push_back(mi); continue
		if key.begins_with("lever|"): lever.push_back(mi)
		elif key.begins_with("door|"): leaf.push_back(mi)
		if not LINED.any(func(q: String) -> bool: return key.begins_with(q)): continue
		var was := mi.material_override as ShaderMaterial
		if was == null: continue
		var m := ShaderMaterial.new(); m.shader = shader("spill", SPILL); m.set_shader_parameter("tex", was.get_shader_parameter("tex")); m.set_shader_parameter("uv_scale", was.get_shader_parameter("uv_scale")); m.set_shader_parameter("self", 1.0 if on_leaf else 0.0)
		m.set_shader_parameter("shine", 0.9 if key.ends_with("chrome") else (0.22 if key.begins_with("floor|") or key.ends_with("wall_tile") else 0.03)); mi.material_overlay = m; over.push_back(mi); mats.push_back(m)
		if on_leaf: var d := was.duplicate() as ShaderMaterial; own.push_back([mi, was]); d.set_shader_parameter("ao_p", none); d.set_shader_parameter("ao_n", none); d.set_shader_parameter("ao_light", 1.0); mi.material_override = d; days.push_back(d)   # (the room's light on it goes as it turns from the room)
	var pm := ShaderMaterial.new(); pm.shader = shader("shaft_phone" if phone else "shaft", SHAFT.replace("STEPS", "8" if phone else "18")); pm.set_shader_parameter("noise_tex", RaceArt.noise_tex()); pm.render_priority = 6; mats.push_back(pm)
	var q := QuadMesh.new(); q.size = Vector2(90, 60); pane = MeshInstance3D.new(); pane.name = "Shaft"; pane.mesh = q; pane.material_override = pm; pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; pane.layers = 1 << (Gfx.MAIN_ONLY - 1); parent.add_child(pane)
	var r := RandomNumberGenerator.new(); r.seed = 61; var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; var dq := QuadMesh.new(); dq.size = Vector2(2, 2); mm.mesh = dq; mm.instance_count = 160 if phone else 420
	for i in mm.instance_count: mm.set_instance_transform(i, Transform3D(Basis(), Vector3(r.randf_range(-15, 13), 0.0, r.randf_range(50, 71)))); mm.set_instance_custom_data(i, Color(r.randf(), r.randf(), r.randf(), r.randf()))
	var dm := ShaderMaterial.new(); dm.shader = shader("dust", DUST); dm.render_priority = 7; mats.push_back(dm); dust = MultiMeshInstance3D.new(); dust.name = "Dust"; dust.multimesh = mm; dust.material_override = dm; dust.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; dust.layers = 1 << (Gfx.MAIN_ONLY - 1); dust.custom_aabb = AABB(Vector3(-20, 0, 46), Vector3(40, 24, 30)); parent.add_child(dust)

## the leaf so far open (radians), the lever so far down; who stands before it (null: nobody), and how strong the light is in the air
func put(angle: float, down: float, who: Variant, air: float, dt: float, eye := Vector3.ZERO) -> void:
	open = angle; clock += dt; var X := Transform3D(Basis(Vector3.UP, -angle), Vector3(HINGE.x, 0, HINGE.y)) * Transform3D(Basis(), Vector3(-HINGE.x, 0, -HINGE.y))
	for mi in leaf: if is_instance_valid(mi): mi.transform = X
	for mi in lever: if is_instance_valid(mi): mi.transform = X * Transform3D(Basis(), LEVER) * Transform3D(Basis(Vector3.BACK, down), Vector3.ZERO) * Transform3D(Basis(), -LEVER)
	for mi in dark: if is_instance_valid(mi): mi.visible = false
	var f := HINGE + Vector2(cos(angle), sin(angle)) * WIDTH; var w: Vector3 = who if who != null else Vector3(0, 0, -99)
	for m in mats: m.set_shader_parameter("leaf", Vector4(HINGE.x, HINGE.y, f.x, f.y)); m.set_shader_parameter("who", Vector4(w.x, w.y, w.z, 1.7)); m.set_shader_parameter("clock", clock)
	for d in days: d.set_shader_parameter("ao_amt", lerpf(0.30, 0.90, smoothstep(0.0, 1.2, angle)))
	var z := maxf(w.z + 0.45, eye.z + 1.2); pane.visible = air > 0.01 and z < 69.5; pane.global_position = Vector3(0, 24, z); pane.rotation.y = PI; mats[-2].set_shader_parameter("lit", air); dust.visible = air > 0.01; mats[-1].set_shader_parameter("lit", air)
## how strong all of it falls
func light(k: float) -> void:
	for i in mats.size() - 2: mats[i].set_shader_parameter("lit", k)
func free_() -> void:
	for mi in leaf + lever: if is_instance_valid(mi): mi.transform = Transform3D.IDENTITY
	for mi in dark: if is_instance_valid(mi): mi.visible = true
	for mi in over: if is_instance_valid(mi): mi.material_overlay = null
	for q: Array in own: if is_instance_valid(q[0]): (q[0] as MeshInstance3D).material_override = q[1]
	for n: Node in [pane, dust]: if is_instance_valid(n): n.queue_free()
	leaf.clear(); lever.clear(); dark.clear(); over.clear(); own.clear(); mats.clear(); days.clear()
