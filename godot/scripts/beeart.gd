class_name BeeArt
extends RefCounted
## The bees of 4-2 as the owner's pictures draw them (1.29.0). The queen bee drone (여왕벌드론): a cartoon queen with a big
## round yellow head, blue eyes with lashes, olive lips, a gold crown with diamonds, curled black feelers, a black bodice, thin
## yellow arms in white gloves, a red-tipped spear in her right hand and a beehive (a skep with its hole and a handle) in her
## left, four wings and a striped body with a sting; drawn as the pictures are drawn, in flat colours with a dark outline. The
## drone bees (수컷벌 드론): archers in a great helm (a gold cross on its face, an eye slit with sleepy eyes, breathing holes,
## rivets), furred yellow and black, white gloves, a longbow, a leather strap and a quiver of arrows on the back, four veined
## wings and a sting; furred as their pictures are (the art shader's cloth).
## Shapes are ArtKit's, kept once built; each bee's moving parts are nodes of their own (Bees poses them).

static var _mesh := {}
static var _tex := {}
static var _sh := {}

# ---------------- the queen's paint: a cartoon's ----------------
## flat colour in two tones (a light from up and to the left of where you look from), a glint on what is glossy (the
## crown, the spear's head: the paint's metal), her honey's green round her edges while it lasts
const TOON := """
shader_type spatial;
render_mode unshaded, cull_back, fog_disabled, shadows_disabled;
stencil_mode write, compare_always, 2;
uniform float tint = 0.95;
uniform vec3 aura_col = vec3(0.3, 1.0, 0.35);
uniform float aura = 0.0;
%s
vec3 dec(vec3 s) { return mix(s / 12.92, pow((s + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), s)); }
void fragment() {
	vec3 base = dec(COLOR.rgb);
	vec3 L = normalize(vec3(-0.42, 0.6, 0.68));
	float lit = smoothstep(-0.14, 0.1, dot(NORMAL, L));
	vec3 c = base * mix(0.56, 1.0, lit);
	if (UV.x > 0.0) {
		float s = pow(max(0.0, dot(reflect(-L, NORMAL), VIEW)), 14.0);
		c += mix(base, vec3(1.0), 0.55) * smoothstep(0.3, 0.45, s) * UV.x * 0.75;
	}
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0);
	ALBEDO = albedo_of(c * tint + aura_col * aura * (0.04 + rim * 1.25));   // (her own colours kept: the green at her edges)
}
"""
## the outline: the same shapes again, a little bigger, their backs drawn dark; as wide on the screen near and far
const LINE := """
shader_type spatial;
render_mode unshaded, cull_front, fog_disabled, shadows_disabled;
stencil_mode write, compare_always, 2;
uniform float px = 2.2;
uniform float max_w = 0.045;
uniform vec3 col = vec3(0.035, 0.03, 0.025);
%s
void vertex() {
	float d = max(-(MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).z, 0.05);
	float per_px = 2.0 * d / max(abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y, 1.0);   // (the web renderer flips y: abs)
	float sc = max(length(MODEL_MATRIX[0].xyz), 0.001);
	VERTEX += NORMAL * min(px * per_px, max_w) / sc;
}
void fragment() { ALBEDO = albedo_of(col); }
"""

static func _shader(key: String) -> Shader:
	if not _sh.has(key):
		var s := Shader.new(); s.code = (TOON if key == "toon" else LINE) % Gfx.ALBEDO_GLSL; _sh[key] = s
	return _sh[key]

## a queen's own paints (her honey's aura is hers): {line: with the outline, flat: without}
static func queen_mats() -> Dictionary:
	var flat := ShaderMaterial.new(); flat.shader = _shader("toon")
	var line := ShaderMaterial.new(); line.shader = _shader("toon"); var o := ShaderMaterial.new(); o.shader = _shader("line"); line.next_pass = o
	return {"line": line, "flat": flat}

## the honey poured from her hive (the same cartoon paint)
static func queen_honey_mat() -> Material:
	if not _tex.has("honey"): var m := ShaderMaterial.new(); m.shader = _shader("toon"); _tex.honey = m
	return _tex.honey

static func set_aura(Q: Dictionary, k: float) -> void:
	var M: Dictionary = Q.mats
	for m: ShaderMaterial in [M.line, M.flat]: m.set_shader_parameter("aura", k)
	var g: MeshInstance3D = Q.aura; g.visible = k > 0.01
	if g.visible: Gfx.set_alpha(g.material_override, minf(1.0, 0.95 * k))

## the honey's aura round her: a soft green glow behind her, always turned to you (its strength: set_aura)
static func _aura(parent: Node3D) -> MeshInstance3D:
	if not _tex.has("aura"): _tex.aura = Gfx.glow_tex(Color(1, 1, 1, 1.0), Color(1, 1, 1, 0.55))
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_texture = _tex.aura; m.albedo_color = Color(0.35, 1.0, 0.42, 0.0)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; m.billboard_keep_scale = true; m.disable_fog = true
	var g := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(3.8, 4.6); g.mesh = q; g.material_override = Gfx.see_through(m)
	g.position = Vector3(0.0, -0.1, 0.0); g.visible = false; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; parent.add_child(g); return g

## a mesh built once by `make` and kept under `key`
static func built(key: String, make: Callable) -> ArrayMesh:
	if not _mesh.has(key): var k := ArtKit.new(); make.call(k); _mesh[key] = k.mesh()
	return _mesh[key]

static func _mi(parent: Node3D, mesh: Mesh, mat: Material, at := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); mi.mesh = mesh; mi.material_override = mat; mi.position = at; mi.set_meta("body", true); parent.add_child(mi); return mi   # (body: a hit's flash shows on it)

## a frame on a surface: at p, its +z out along n, its +y as near up as can be
static func _face(k: ArtKit, p: Vector3, n: Vector3) -> void: k.toward(p, -n.normalized())

## a band of a lathe outline: the outline f(u) -> (radius, height) from u0 to u1 in n steps, bottom up
static func _band(k: ArtKit, f: Callable, u0: float, u1: float, n := 5, sides := 22) -> void:
	var p := PackedVector2Array()
	for i in n + 1: p.push_back(f.call(lerpf(u0, u1, float(i) / n)))
	k.lathe(p, sides)

# ---------------- the queen bee drone ----------------
const Q_YEL := Color("f7d320"); const Q_BLACK := Color("1b1a1a"); const Q_GLOVE := Color("fafaf6"); const Q_CROWN := Color("d2b52c")
const Q_GEM := Color("8a7818"); const Q_LIPS := Color("6c6a30"); const Q_EYE := Color("fcfcf8"); const Q_IRIS := Color("3f9ee6")
const Q_SHAFT := Color("8d5c2c"); const Q_TIP := Color("cc151d"); const Q_HIVE := Color("f3c21d"); const Q_HIVE2 := Color("dea612")
const Q_THROAT := Color("7a1414")
const Q_HEAD := Vector3(0.0, 0.62, 0.02); const Q_HEAD_R := Vector3(0.315, 0.3, 0.3)
const Q_ABD := Vector3(0.0, -0.92, -0.06)
const Q_MOUTH := Vector3(0.0, 0.49, 0.3)   # (her lips, on her head)
## where her arms meet her shoulders (her right on her -x: she faces +z), and their two lengths
const Q_SH := [Vector3(-0.2, 0.16, 0.0), Vector3(0.2, 0.16, 0.0)]
const Q_ARM := [0.3, 0.3]
## the hive's hole in the hive's own frame (its +z out of the hole)
const HIVE_HOLE := Vector3(0.0, -0.47, 0.215)

## a point on her head toward dir, and the head's way out there
static func _on_head(dir: Vector3) -> Array:
	var d := dir.normalized(); var r := Q_HEAD_R
	var s := 1.0 / sqrt(pow(d.x / r.x, 2) + pow(d.y / r.y, 2) + pow(d.z / r.z, 2))
	var n := Vector3(d.x / (r.x * r.x), d.y / (r.y * r.y), d.z / (r.z * r.z)).normalized()
	return [Q_HEAD + d * s, n]

## her body: the neck, the black bodice, the shoulders, the striped abdomen and the sting (outlined)
static func _q_body(k: ArtKit) -> void:
	k.paint(Q_YEL); k.lathe(PackedVector2Array([Vector2(0.062, 0.26), Vector2(0.056, 0.32), Vector2(0.07, 0.38)]), 16)
	k.paint(Q_BLACK); k.at(Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 1.0, 0.8))
	k.lathe(PackedVector2Array([Vector2(0.125, -0.42), Vector2(0.12, -0.33), Vector2(0.15, -0.22), Vector2(0.2, -0.08), Vector2(0.226, 0.05), Vector2(0.212, 0.15),
		Vector2(0.165, 0.23), Vector2(0.1, 0.28), Vector2(0.05, 0.31)]), 22)
	k.pop()
	k.paint(Q_YEL)
	for s: float in [-1.0, 1.0]: k.ball(Vector3(s * 0.19, 0.155, 0.0), Vector3(0.055, 0.055, 0.055), 12, 8)
	# the abdomen: a big egg, its bands bottom up black, yellow, black, yellow, black, yellow; tipped back a little
	k.at(Q_ABD, Vector3(0.15, 0.0, 0.0))
	var f := func(u: float) -> Vector2: return Vector2(0.43 * pow(sin(PI * (0.06 + 0.86 * u)), 0.85), -0.54 + 1.08 * u)
	var bands := [0.0, 0.16, 0.33, 0.5, 0.67, 0.83, 1.0]
	for i in 6: k.paint(Q_BLACK if i % 2 == 0 else Q_YEL); _band(k, f, bands[i], bands[i + 1], 5, 24)
	k.paint(Q_BLACK, 0.4); k.lathe(PackedVector2Array([Vector2(0.0, -0.84), Vector2(0.05, -0.64), Vector2(0.1, -0.56), Vector2(0.104, -0.54)]), 14)
	k.pop()

## her head (outlined): the yellow ball
static func _q_head(k: ArtKit) -> void:
	k.paint(Q_YEL); k.ball(Q_HEAD, Q_HEAD_R, 28, 18)

## the whites of her eyes (outlined)
static func _q_eyes(k: ArtKit) -> void:
	for s: float in [-1.0, 1.0]:
		var h: Array = _on_head(Vector3(s * 0.34, 0.1, 0.94)); _face(k, h[0] - (h[1] as Vector3) * 0.016, h[1])
		k.paint(Q_EYE); k.ball(Vector3.ZERO, Vector3(0.074, 0.096, 0.05), 18, 12); k.pop()

## what is drawn on her face without an outline: the irises, pupils and glints, the lashes, the nose
static func _q_face(k: ArtKit) -> void:
	for s: float in [-1.0, 1.0]:
		var h: Array = _on_head(Vector3(s * 0.34, 0.1, 0.94)); _face(k, h[0] - (h[1] as Vector3) * 0.016, h[1])
		k.paint(Q_IRIS); k.ball(Vector3(-s * 0.008, -0.008, 0.04), Vector3(0.047, 0.054, 0.014), 16, 8)
		k.paint(Q_BLACK); k.ball(Vector3(-s * 0.01, -0.01, 0.05), Vector3(0.024, 0.029, 0.007), 12, 6)
		k.paint(Q_EYE); k.ball(Vector3(-s * 0.004 + 0.012, 0.012, 0.056), Vector3(0.011, 0.011, 0.004), 8, 4)
		# three lashes, curling up and out from the top of the eye on its outer side
		k.paint(Q_BLACK)
		for j in 3:
			var a := deg_to_rad(70.0 - j * 24.0); var b := Vector3(s * 0.074 * cos(a), 0.096 * sin(a), 0.026); var o := Vector3(s * cos(a), sin(a) + 0.25, 0.15).normalized()
			k.tube(PackedVector3Array([b, b + o * 0.03, b + o * 0.055 + Vector3(s * 0.01, 0.012, 0.0)]), PackedFloat32Array([0.007, 0.005, 0.002]), 5, false)
		k.pop()
	var nh: Array = _on_head(Vector3(0.0, -0.16, 1.0)); k.paint(Q_YEL); k.ball(nh[0], Vector3(0.03, 0.026, 0.03), 10, 6)

## her brows: calm (arched) or angry (down toward her nose)
static func _q_brows(k: ArtKit, angry: bool) -> void:
	for s: float in [-1.0, 1.0]:
		var h: Array = _on_head(Vector3(s * 0.34, 0.1, 0.94)); _face(k, h[0] - (h[1] as Vector3) * 0.006, h[1])
		var pts := [Vector3(-s * 0.06, 0.112, 0.03), Vector3(s * 0.0, 0.135, 0.04), Vector3(s * 0.07, 0.15, 0.03)] if angry else [Vector3(-s * 0.05, 0.13, 0.03), Vector3(s * 0.005, 0.152, 0.036), Vector3(s * 0.065, 0.138, 0.026)]
		k.paint(Q_BLACK); k.tube(ArtKit.spline(pts, 4), PackedFloat32Array([0.006, 0.009, 0.007, 0.004]), 5, true); k.pop()

## her mouth: a smile (olive lips) or wide open in a shout
static func _q_mouth(k: ArtKit, open: bool) -> void:
	var h: Array = _on_head(Vector3(0.0, -0.44, 0.9)); _face(k, h[0] - (h[1] as Vector3) * 0.01, h[1])
	if open:
		k.paint(Q_THROAT); k.ball(Vector3(0.0, -0.01, 0.0), Vector3(0.062, 0.045, 0.022), 16, 8)
		k.paint(Q_EYE); k.ball(Vector3(0.0, 0.018, 0.012), Vector3(0.048, 0.012, 0.008), 12, 4)
		k.paint(Q_LIPS); k.at(Vector3(0.0, -0.01, 0.012), Vector3(PI / 2.0, 0.0, 0.0), Vector3(1.25, 1.0, 0.85)); k.torus(0.05, 0.012, 22, 6); k.pop()
	else:
		var up := PackedVector3Array(); var lo := PackedVector3Array()
		for i in 9:
			var x := lerpf(-0.085, 0.085, i / 8.0); var t := x / 0.085
			up.push_back(Vector3(x, -0.012 + 0.03 * t * t, 0.012 - 0.01 * t * t))
			if i >= 1 and i <= 7: lo.push_back(Vector3(x * 0.8, -0.03 + 0.016 * t * t, 0.012 - 0.008 * t * t))
		k.paint(Q_LIPS); k.tube(up, PackedFloat32Array([0.006, 0.01, 0.013, 0.014, 0.014, 0.014, 0.013, 0.01, 0.006]), 6, true)
		k.tube(lo, PackedFloat32Array([0.008, 0.014, 0.018, 0.019, 0.018, 0.014, 0.008]), 6, true)
	k.pop()

## her crown (outlined): a gold band flaring up, five points with a ball on each, a dark diamond on each point
static func _q_crown(k: ArtKit) -> void:
	k.at(Q_HEAD + Vector3(0.0, 0.255, -0.03), Vector3(-0.12, 0.0, 0.0))
	k.paint(Q_CROWN, 0.9)
	k.lathe(PackedVector2Array([Vector2(0.19, 0.0), Vector2(0.2, 0.02), Vector2(0.214, 0.1), Vector2(0.222, 0.13)]), 26)
	k.lathe(PackedVector2Array([Vector2(0.208, 0.13), Vector2(0.2, 0.1), Vector2(0.186, 0.02), Vector2(0.176, 0.0)]), 26)
	k.at(Vector3(0.0, 0.13, 0.0)); k.torus(0.215, 0.011, 26, 5); k.pop()
	k.at(Vector3(0.0, 0.0, 0.0)); k.torus(0.183, 0.012, 26, 5); k.pop()
	for i in 5:
		var a := TAU * i / 5.0; var n := Vector3(sin(a), 0.0, cos(a)); var p := n * 0.214 + Vector3(0.0, 0.115, 0.0)
		k.paint(Q_CROWN, 0.9); _face(k, p, n)
		k.extrude(PackedVector2Array([Vector2(-0.075, 0.0), Vector2(0.075, 0.0), Vector2(0.0, 0.16)]), 0.024, 0.004, 1)
		k.ball(Vector3(0.0, 0.17, 0.0), Vector3.ONE * 0.032, 10, 6)
		k.paint(Q_GEM, 0.5); k.at(Vector3(0.0, 0.06, 0.012), Vector3.ZERO, Vector3(1.0, 1.0, 0.25)); k.gem(0.026, 0.04, 0.04, 4, PI / 4.0); k.pop()
		k.pop()
	k.pop()

## her feelers: from the top of her head behind the crown, up and out, curling into a spiral at the end
static func _q_feelers(k: ArtKit) -> void:
	k.paint(Q_BLACK)
	for s: float in [-1.0, 1.0]:
		var pts := [Vector3(s * 0.1, 0.84, -0.09), Vector3(s * 0.18, 1.02, -0.07), Vector3(s * 0.3, 1.18, -0.05)]
		var c := Vector3(s * 0.39, 1.15, -0.04)
		for j in 9:
			var th := deg_to_rad(110.0 - j * 38.0); var r := lerpf(0.085, 0.028, j / 8.0)
			pts.push_back(c + Vector3(s * cos(th) * r, sin(th) * r, 0.0))
		var path := ArtKit.spline(pts, 3); var rad := PackedFloat32Array()
		for i in path.size(): rad.push_back(lerpf(0.016, 0.009, float(i) / (path.size() - 1)))
		k.tube(path, rad, 6, true)

## a white cartoon glove closed in a fist round what it holds (outlined); its wrist at the origin, the fist along -z
static func _glove(k: ArtKit, r: float) -> void:
	k.paint(Q_GLOVE)
	k.ball(Vector3(0.0, 0.0, -r * 1.05), Vector3(r * 1.0, r * 0.92, r * 0.95), 14, 10)
	for j in 3: k.ball(Vector3((j - 1) * r * 0.55, -r * 0.35, -r * 1.75), Vector3(r * 0.32, r * 0.42, r * 0.36), 8, 6)
	k.ball(Vector3(r * 0.62, r * 0.5, -r * 1.25), Vector3(r * 0.36, r * 0.3, r * 0.48), 8, 6)
	k.at(Vector3(0.0, 0.0, -r * 0.12), Vector3(PI / 2.0, 0.0, 0.0)); k.torus(r * 0.62, r * 0.28, 16, 6); k.pop()

## a unit limb along -z (scaled to its length where it is used)
static func limb_mesh(key: String, r: float, c: Color, pat := 0) -> ArrayMesh:
	return built(key, func(k: ArtKit) -> void:
		k.paint(c, 0.0, 0.85, pat); k.tube(PackedVector3Array([Vector3.ZERO, Vector3(0.0, 0.0, -1.0)]), r, 10, false))

## her spear (outlined), held upright at its middle: a wooden shaft, a gold collar, a red diamond head, a knob at its foot
static func _q_spear(k: ArtKit) -> void:
	k.paint(Q_SHAFT); k.lathe(PackedVector2Array([Vector2(0.0, -1.34), Vector2(0.024, -1.32), Vector2(0.023, 1.1), Vector2(0.0, 1.12)]), 12)
	k.paint(Q_SHAFT.darkened(0.25)); k.ball(Vector3(0.0, -1.34, 0.0), Vector3.ONE * 0.034, 10, 6)
	k.paint(Q_CROWN, 0.9); k.ball(Vector3(0.0, 1.12, 0.0), Vector3(0.036, 0.05, 0.036), 12, 8)
	k.paint(Q_TIP, 0.55); k.at(Vector3(0.0, 1.2, 0.0), Vector3.ZERO, Vector3(1.0, 1.0, 0.42)); k.gem(0.085, 0.3, 0.075, 4, 0.0); k.pop()

## her hive (outlined), hanging from its handle at the origin: a skep of yellow coils, its round hole in front
static func _q_hive(k: ArtKit) -> void:
	k.paint(Q_HIVE2); k.at(Vector3(0.0, -0.075, 0.0), Vector3(PI / 2.0, 0.0, 0.0)); k.torus(0.075, 0.014, 16, 6, PI - 0.35, TAU + 0.35); k.pop()
	k.at(Vector3(0.0, 0.03, 0.0))
	var prof := [Vector2(0.0, -0.665), Vector2(0.1, -0.65), Vector2(0.17, -0.605), Vector2(0.205, -0.5), Vector2(0.21, -0.4), Vector2(0.19, -0.29), Vector2(0.15, -0.2), Vector2(0.09, -0.15), Vector2(0.0, -0.13)]
	k.paint(Q_HIVE); k.lathe(PackedVector2Array(prof), 26)
	for y: float in [-0.605, -0.53, -0.45, -0.37, -0.29, -0.215, -0.16]:
		var r := 0.0
		for i in prof.size() - 1:
			if y >= prof[i].y and y <= prof[i + 1].y: r = lerpf(prof[i].x, prof[i + 1].x, (y - prof[i].y) / (prof[i + 1].y - prof[i].y))
		k.paint(Q_HIVE2); k.at(Vector3(0.0, y, 0.0)); k.torus(r + 0.004, 0.026, 26, 6); k.pop()
	k.pop()

## its hole (no outline): dark, a little in
static func _q_hole(k: ArtKit) -> void:
	k.paint(Color("2e1906")); k.ball(HIVE_HOLE + Vector3(0.0, 0.0, -0.02), Vector3(0.045, 0.045, 0.02), 14, 6)

# ---------------- the wings ----------------
## a wing's picture, its root at the left: the queen's cream with a black edge and a vein down its middle; the drones'
## clear with golden veins in cells
static func wing_tex(queen: bool) -> ImageTexture:
	var key := "wq" if queen else "wd"
	if _tex.has(key): return _tex[key]
	var w := 256; var h := 128; var img := Image.create(w, h, false, Image.FORMAT_RGBA8); img.fill(Color(0, 0, 0, 0))
	var edge := Color(0.05, 0.045, 0.04, 1.0) if queen else Color(0.86, 0.74, 0.46, 0.7)
	var fill := Color(0.97, 0.95, 0.88, 0.78) if queen else Color(0.93, 0.96, 1.0, 0.1)
	Gfx.fellipse(img, 130, 64, 124, 58, 0.0, edge)
	Gfx.fellipse(img, 130, 64, 119 if queen else 121, 53 if queen else 55, 0.0, fill)
	if queen:
		Gfx.fline(img, Vector2(14, 66), Vector2(150, 60), edge, 3.0); Gfx.fline(img, Vector2(150, 60), Vector2(226, 58), edge, 2.0)
	else:   # veins from the root out, crossed into cells
		var vein := Color(0.88, 0.76, 0.5, 0.62)
		var rays := [[Vector2(10, 64), Vector2(250, 52)], [Vector2(10, 64), Vector2(232, 24)], [Vector2(10, 64), Vector2(236, 92)], [Vector2(10, 64), Vector2(160, 112)], [Vector2(10, 64), Vector2(150, 14)]]
		for r in rays: Gfx.fline(img, r[0], r[1], vein, 2.0)
		for q in [[Vector2(70, 40), Vector2(80, 88)], [Vector2(118, 26), Vector2(126, 104)], [Vector2(166, 22), Vector2(176, 100)], [Vector2(210, 30), Vector2(214, 84)], [Vector2(96, 58), Vector2(150, 38)], [Vector2(140, 74), Vector2(200, 92)]]:
			Gfx.fline(img, q[0], q[1], vein, 1.6)
	img.generate_mipmaps(); _tex[key] = ImageTexture.create_from_image(img)
	return _tex[key]

static func wing_mat(queen: bool) -> Material:
	var key := "mq" if queen else "md"
	if not _tex.has(key):
		var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_texture = wing_tex(queen)
		m.albedo_color = Color(0.95, 0.95, 0.95, 1.0) if queen else Color(1.0, 1.0, 1.0, 1.0)
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED; m.disable_fog = true
		_tex[key] = Gfx.see_through(m)
	return _tex[key]

## four wings on pivots at the back: [{g, sx, base (its rest turn), up}]; size: the big pair's length
static func wings(parent: Node3D, queen: bool, roots: Array, size: float) -> Array:
	var out := []; var mat := wing_mat(queen)
	for q in roots:   # [root, side, length, tilt up, sweep back]
		var s: float = q[1]; var L: float = float(q[2]) * size; var g := Node3D.new(); g.position = q[0]; g.rotation_order = EULER_ORDER_YXZ; parent.add_child(g)
		var mi := MeshInstance3D.new(); var qm := QuadMesh.new(); qm.size = Vector2(L, L * 0.46); mi.mesh = qm; mi.material_override = mat
		mi.position = Vector3(s * L * 0.47, 0.0, 0.0); mi.scale = Vector3(s, 1.0, 1.0); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; g.add_child(mi)
		var base := Vector3(0.0, s * float(q[4]), s * float(q[3])); g.rotation = base
		out.push_back({"g": g, "sx": s, "base": base})
	return out

## the wings beating: k how fast (0 still), t the clock, amp how far they sweep
static func beat(W: Array, t: float, rate: float, amp := 0.38) -> void:
	for w in W:
		var b: Vector3 = w.base; var s: float = w.sx
		(w.g as Node3D).rotation = Vector3(b.x, b.y + s * sin(t * rate) * amp, b.z + s * sin(t * rate + 1.2) * amp * 0.35)

# ---------------- the queen, put together ----------------
## builds her under root (her frame: +z ahead, origin at her middle) and gives what moves: {mats, head, brow_calm, brow_angry,
## mouth_smile, mouth_open, arms: [{up, fore, elbow, hand}], spear, hive, hole, wings, body}
static func queen(root: Node3D) -> Dictionary:
	var M := queen_mats(); var L: ShaderMaterial = M.line; var F: ShaderMaterial = M.flat
	var body := Node3D.new(); body.rotation_order = EULER_ORDER_YXZ; root.add_child(body)
	_mi(body, built("q_body", _q_body), L)
	var head := Node3D.new(); head.position = Q_HEAD; body.add_child(head)
	var off := -Q_HEAD   # (the head's shapes are built where they sit on her: moved back onto the head's own pivot)
	for q in [["q_head", _q_head, L], ["q_eyes", _q_eyes, L], ["q_face", _q_face, F], ["q_crown", _q_crown, L], ["q_feelers", _q_feelers, F]]:
		_mi(head, built(q[0], q[1]), q[2], off)
	var bc := _mi(head, built("q_brow_c", _q_brows_calm), F, off)
	var ba := _mi(head, built("q_brow_a", _q_brows_angry), F, off); ba.visible = false
	var ms := _mi(head, built("q_mouth_s", _q_smile), F, off)
	var mo := _mi(head, built("q_mouth_o", _q_shout), F, off); mo.visible = false
	# the arms: an upper arm and a forearm on each side (yellow, outlined), a ball at the elbow, a glove; Bees lays them each frame
	var arms := []
	for i in 2:
		var A := {"up": _mi(body, limb_mesh("q_arm", 0.034, Q_YEL), L), "fore": _mi(body, limb_mesh("q_arm", 0.034, Q_YEL), L),
			"elbow": _mi(body, built("q_elbow", _q_elbow), L), "hand": _mi(body, built("q_glove", _q_glove), L), "sh": Q_SH[i], "len": Q_ARM}
		arms.push_back(A)
	var spear := Node3D.new(); body.add_child(spear); _mi(spear, built("q_spear", _q_spear), L)
	var hive := Node3D.new(); body.add_child(hive); _mi(hive, built("q_hive", _q_hive), L); _mi(hive, built("q_hole", _q_hole), F)
	var hole := Node3D.new(); hole.position = HIVE_HOLE; hive.add_child(hole)
	var W := wings(body, true, [[Vector3(-0.07, 0.24, -0.16), -1.0, 1.0, 0.42, 0.5], [Vector3(0.07, 0.24, -0.16), 1.0, 1.0, 0.42, 0.5],
		[Vector3(-0.07, 0.04, -0.16), -1.0, 0.74, -0.12, 0.62], [Vector3(0.07, 0.04, -0.16), 1.0, 0.74, -0.12, 0.62]], 1.12)
	return {"mats": M, "body": body, "head": head, "brow_calm": bc, "brow_angry": ba, "mouth_smile": ms, "mouth_open": mo, "arms": arms, "spear": spear, "hive": hive, "hole": hole, "wings": W,
		"aura": _aura(root)}

## her look: smiling, or angry with her mouth open
static func mood(Q: Dictionary, angry: bool) -> void:
	(Q.brow_calm as Node3D).visible = not angry; (Q.brow_angry as Node3D).visible = angry
	(Q.mouth_smile as Node3D).visible = not angry; (Q.mouth_open as Node3D).visible = angry

## lays an arm from its shoulder to the hand at h (in her body's frame), the elbow bent toward pole; the glove's fist
## along `fist` (its palm's up as near up as can be)
static func lay_arm(A: Dictionary, h: Vector3, pole: Vector3, fist: Vector3) -> void:
	var s: Vector3 = A.sh; var a: float = A.len[0]; var b: float = A.len[1]
	var d := h - s; var L := clampf(d.length(), absf(a - b) + 0.01, a + b - 0.005); var dir := d.normalized() if d.length() > 0.0001 else Vector3.DOWN
	var along := (a * a - b * b + L * L) / (2.0 * L); var hh := sqrt(maxf(0.0, a * a - along * along))
	var pp := pole - dir * pole.dot(dir)
	if pp.length() < 0.001: pp = Vector3.DOWN - dir * dir.y
	var e := s + dir * along + pp.normalized() * hh; var w := s + dir * L
	RaceArt.stretch(A.up, s, e); RaceArt.stretch(A.fore, e, w); (A.elbow as Node3D).position = e
	var z := -fist.normalized(); var x := Vector3.UP.cross(z)
	if x.length() < 0.001: x = Vector3.RIGHT
	x = x.normalized(); (A.hand as Node3D).transform = Transform3D(Basis(x, z.cross(x), z), w)

# ---------------- the drone bee ----------------
const D_YEL := Color("e9ac12"); const D_BLACK := Color("171513"); const D_STEEL := Color("c3c7cb"); const D_GOLD := Color("c79b2c")
const D_LEATHER := Color("6f4526"); const D_WOOD := Color("845530"); const D_FEATHER := Color("d8d4cc"); const D_GLOVE := Color("efefec")
const D_HELM := Vector3(0.0, 0.5, 0.1)
const D_ABD := Vector3(0.0, -0.42, -0.6)
const D_SH := [Vector3(-0.21, 0.1, 0.07), Vector3(0.21, 0.1, 0.07)]
const D_ARM := [0.26, 0.26]
## the bow in its own frame: the grip at the origin, its tips, the string's rest
const BOW_TOP := Vector3(0.0, 0.7, -0.14); const BOW_BOT := Vector3(0.0, -0.7, -0.14)

static func art() -> ShaderMaterial:
	if not _tex.has("art"): _tex.art = RaceArt.mat(false)
	return _tex.art

## the drone's body: thorax, the fur at its neck, the waist's rings, the striped abdomen, the sting, the strap, the quiver
static func _d_body(k: ArtKit) -> void:
	k.paint(D_BLACK, 0.25, 0.3); k.ball(Vector3.ZERO, Vector3(0.26, 0.29, 0.25), 20, 14)
	k.paint(D_YEL, 0.0, 0.95, ArtKit.CLOTH); k.ball(Vector3(0.0, 0.25, 0.08), Vector3(0.18, 0.09, 0.17), 16, 8)
	for s: float in [-1.0, 1.0]: k.ball(Vector3(s * 0.2, 0.1, 0.07), Vector3.ONE * 0.075, 12, 8)
	var ax := Vector3(0.0, -0.45, -0.89).normalized()
	for q in [[0.3, 0.17], [0.37, 0.155]]:
		k.paint(D_YEL, 0.1, 0.45); k.toward(ax * float(q[0]) + Vector3(0.0, -0.05, 0.0), ax); k.at(Vector3.ZERO, Vector3(PI / 2.0, 0.0, 0.0)); k.torus(float(q[1]), 0.05, 20, 8); k.pop(); k.pop()
	# the abdomen: along ax, bands from its tail up: black, yellow, black, yellow, black, yellow; the sting at its tail
	k.toward(D_ABD, -ax); k.at(Vector3.ZERO, Vector3(-PI / 2.0, 0.0, 0.0))
	var f := func(u: float) -> Vector2: return Vector2(0.36 * pow(sin(PI * (0.08 + 0.84 * u)), 0.8), -0.52 + 1.04 * u)
	var bands := [0.0, 0.2, 0.38, 0.56, 0.74, 0.88, 1.0]
	for i in 6: k.paint(D_BLACK if i % 2 == 0 else D_YEL, 0.0, 0.95, ArtKit.CLOTH); _band(k, f, bands[i], bands[i + 1], 5, 22)
	k.paint(D_BLACK, 0.3, 0.25); k.lathe(PackedVector2Array([Vector2(0.0, -0.86), Vector2(0.05, -0.62), Vector2(0.09, -0.54), Vector2(0.092, -0.52)]), 12)
	k.pop(); k.pop()
	# the strap over its right shoulder to its left hip, a buckle on its chest; the quiver on its back with arrows in it
	k.paint(D_LEATHER, 0.0, 0.7, ArtKit.LEATHER); k.at(Vector3(0.0, 0.02, 0.0), Vector3(0.0, 0.0, -0.72), Vector3(1.0, 1.0, 0.98)); k.torus(0.285, 0.024, 26, 6); k.pop()
	k.paint(D_GOLD, 1.0, 0.35, ArtKit.WORN); k.at(Vector3(0.05, 0.05, 0.255), Vector3(0.0, 0.0, -0.72)); k.rbox(Vector3(0.07, 0.05, 0.02), Vector3.ZERO, 0.004); k.pop()
	var q0 := Vector3(0.12, -0.2, -0.27); var q1 := Vector3(-0.12, 0.36, -0.31); var qd := (q1 - q0).normalized()
	k.paint(D_LEATHER, 0.0, 0.72, ArtKit.LEATHER); k.toward(q0, -qd); k.at(Vector3.ZERO, Vector3(PI / 2.0, 0.0, 0.0))
	k.lathe(PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.075, 0.0), Vector2(0.08, 0.3), Vector2(0.085, (q1 - q0).length())]), 14)
	k.paint(D_LEATHER.darkened(0.3), 0.0, 0.7, ArtKit.LEATHER); k.at(Vector3(0.0, (q1 - q0).length(), 0.0)); k.torus(0.083, 0.012, 14, 5); k.pop()
	for j in 6:   # arrows standing out of it
		var o := Vector3(cos(j * 2.4) * 0.04, (q1 - q0).length() - 0.12, sin(j * 2.4) * 0.04); var tilt := Vector3(cos(j * 2.4) * 0.12, 1.0, sin(j * 2.4) * 0.12).normalized()
		k.toward(o, -tilt); _arrow(k, false); k.pop()
	k.pop(); k.pop()

## the great helm: steel, a flat top with rivets round it, the eye slit with sleepy eyes in it, breathing holes, a gold cross
static func _d_helm(k: ArtKit) -> void:
	k.at(D_HELM, Vector3(0.12, 0.0, 0.0))
	k.paint(D_STEEL, 0.9, 0.3)
	k.lathe(PackedVector2Array([Vector2(0.268, -0.24), Vector2(0.272, -0.1), Vector2(0.268, 0.1), Vector2(0.256, 0.2), Vector2(0.246, 0.235)]), 28)
	k.lathe(PackedVector2Array([Vector2(0.246, 0.235), Vector2(0.17, 0.24), Vector2(0.0, 0.242)]), 28)
	k.paint(D_BLACK.lightened(0.05), 0.2, 0.6); k.lathe(PackedVector2Array([Vector2(0.0, -0.225), Vector2(0.262, -0.235)]), 28)
	k.paint(D_STEEL.darkened(0.12), 0.9, 0.35)
	for i in 12: var a := TAU * i / 12.0; k.dome(Vector3(sin(a) * 0.25, 0.215, cos(a) * 0.25), Vector3(sin(a), 0.4, cos(a)), 0.011, -1.0, 6)
	# the slit, dark, and the eyes in it: whites with black pupils under heavy lids
	k.paint(Color("0c0b0a"), 0.0, 0.8); k.lathe(PackedVector2Array([Vector2(0.274, 0.0), Vector2(0.274, 0.055)]), 28, deg_to_rad(40.0), deg_to_rad(140.0))
	for s: float in [-1.0, 1.0]:
		var a := deg_to_rad(90.0 - s * 21.0); var p := Vector3(cos(a) * 0.262, 0.024, sin(a) * 0.262)
		k.paint(Color("f4f2ec"), 0.0, 0.4); k.ball(p, Vector3(0.034, 0.024, 0.02), 10, 6)
		k.paint(Color("0b0a09"), 0.0, 0.3); k.ball(p + Vector3(-s * 0.004, -0.004, 0.016), Vector3(0.013, 0.013, 0.008), 8, 5)
		k.paint(D_STEEL.darkened(0.2), 0.8, 0.4); k.ball(p + Vector3(0.0, 0.017, 0.004), Vector3(0.038, 0.014, 0.024), 10, 5)
	# breathing holes on either side of the cross, below the slit
	k.paint(Color("141312"), 0.0, 0.8)
	for row in 4:
		for col in 4:
			for s: float in [-1.0, 1.0]:
				var a := deg_to_rad(90.0 + s * (13.0 + col * 9.0 + (row % 2) * 4.5)); var y := -0.05 - row * 0.042
				k.dome(Vector3(cos(a) * 0.271, y, sin(a) * 0.271), Vector3(cos(a), 0.0, sin(a)), 0.009, 0.004, 6)
	# the gold cross: a bar down its face and one along the top of the slit, their ends flared
	k.paint(D_GOLD, 1.0, 0.32, ArtKit.WORN)
	k.lathe(PackedVector2Array([Vector2(0.279, 0.058), Vector2(0.279, 0.092)]), 28, deg_to_rad(36.0), deg_to_rad(144.0))
	k.at(Vector3(0.0, -0.01, 0.276)); k.rbox(Vector3(0.05, 0.42, 0.016), Vector3.ZERO, 0.005)
	for y: float in [0.2, -0.22]: k.at(Vector3(0.0, y, 0.004), Vector3.ZERO, Vector3(1.0, 1.0, 0.35)); k.gem(0.042, 0.03, 0.03, 4, PI / 4.0); k.pop()
	k.pop()
	for s: float in [-1.0, 1.0]:
		var a := deg_to_rad(90.0 + s * 54.0); var n := Vector3(cos(a), 0.0, sin(a))
		_face(k, n * 0.279 + Vector3(0.0, 0.075, 0.0), n); k.at(Vector3.ZERO, Vector3.ZERO, Vector3(1.0, 1.0, 0.35)); k.gem(0.03, 0.03, 0.03, 4, PI / 4.0); k.pop(); k.pop()
	# the feelers out of its top, furred and curling
	k.paint(D_BLACK, 0.0, 0.95, ArtKit.CLOTH)
	for s: float in [-1.0, 1.0]:
		var pts := [Vector3(s * 0.08, 0.235, 0.02), Vector3(s * 0.1, 0.36, 0.0), Vector3(s * 0.12, 0.47, -0.01)]
		var c := Vector3(s * 0.17, 0.48, -0.02)
		for j in 8: var th := deg_to_rad(170.0 - j * 40.0); var r := lerpf(0.055, 0.02, j / 7.0); pts.push_back(c + Vector3(s * cos(th) * r, sin(th) * r, 0.0))
		var path := ArtKit.spline(pts, 3); var rad := PackedFloat32Array()
		for i in path.size(): rad.push_back(lerpf(0.02, 0.013, float(i) / (path.size() - 1)))
		k.tube(path, rad, 6, true)
	k.pop()

## an arrow along +z (its head forward): a wooden shaft, a steel head, three grey vanes, a nock; built where k stands
static func _arrow(k: ArtKit, big: bool) -> void:
	var sc := 1.25 if big else 1.0
	k.push(Transform3D(Basis.from_scale(Vector3.ONE * sc), Vector3.ZERO))
	k.paint(D_WOOD.lightened(0.15), 0.0, 0.7, ArtKit.WOOD); k.tube(PackedVector3Array([Vector3(0, 0, -0.42), Vector3(0, 0, 0.33)]), 0.009, 6, true)
	k.paint(Color("9aa0a6"), 0.9, 0.3); k.at(Vector3(0.0, 0.0, 0.34), Vector3(PI / 2.0, 0.0, 0.0), Vector3(1.0, 1.0, 0.3)); k.gem(0.03, 0.12, 0.015, 4, PI / 4.0); k.pop()
	k.paint(D_FEATHER, 0.0, 0.9, ArtKit.CLOTH)
	for j in 3:
		var a := TAU * j / 3.0; k.at(Vector3.ZERO, Vector3(0.0, 0.0, a))
		k.at(Vector3(0.0, 0.009, -0.34), Vector3(0.0, PI / 2.0, 0.0)); k.extrude(PackedVector2Array([Vector2(-0.075, 0.0), Vector2(0.06, 0.0), Vector2(0.075, 0.03), Vector2(-0.05, 0.035)]), 0.003); k.pop()
		k.pop()
	k.paint(Color("2a2420"), 0.0, 0.6); k.ball(Vector3(0.0, 0.0, -0.425), Vector3.ONE * 0.012, 6, 4)
	k.pop()

static func arrow_mesh() -> ArrayMesh: return built("d_arrow", _arrow_big)
static func _arrow_big(k: ArtKit) -> void: _arrow(k, true)
static func _arrow_small(k: ArtKit) -> void: _arrow(k, false)
static func _d_elbow(k: ArtKit) -> void: k.paint(D_YEL, 0.0, 0.95, ArtKit.CLOTH); k.ball(Vector3.ZERO, Vector3.ONE * 0.048, 10, 6)
static func _q_elbow(k: ArtKit) -> void: k.paint(Q_YEL); k.ball(Vector3.ZERO, Vector3.ONE * 0.036, 10, 6)
static func _q_glove(k: ArtKit) -> void: _glove(k, 0.07)
static func _q_brows_calm(k: ArtKit) -> void: _q_brows(k, false)
static func _q_brows_angry(k: ArtKit) -> void: _q_brows(k, true)
static func _q_smile(k: ArtKit) -> void: _q_mouth(k, false)
static func _q_shout(k: ArtKit) -> void: _q_mouth(k, true)

## the longbow in its own frame (grip at the origin, its belly toward -z): limbs of wood tapering to the tips, a leather grip
static func _d_bow(k: ArtKit) -> void:
	for s: float in [1.0, -1.0]:
		var pts := [Vector3(0.0, 0.0, 0.0), Vector3(0.0, s * 0.24, -0.025), Vector3(0.0, s * 0.48, -0.09), Vector3(0.0, s * 0.64, -0.15), Vector3(0.0, s * 0.7, -0.14)]
		var path := ArtKit.spline(pts, 4); var rad := PackedFloat32Array()
		for i in path.size(): rad.push_back(lerpf(0.03, 0.012, float(i) / (path.size() - 1)))
		k.paint(D_WOOD, 0.0, 0.6, ArtKit.WOOD); k.tube(path, rad, 8, true)
		k.paint(D_WOOD.darkened(0.3), 0.0, 0.6); k.ball(Vector3(0.0, s * 0.7, -0.14), Vector3.ONE * 0.016, 6, 4)
	k.paint(D_LEATHER.darkened(0.15), 0.0, 0.75, ArtKit.LEATHER); k.tube(PackedVector3Array([Vector3(0, -0.08, 0.0), Vector3(0, 0.08, 0.0)]), 0.036, 10, true)

## builds a drone bee under root: {head, arms (left with the bow, right drawing), bow, string (two sticks), nock (the arrow
## on the string), wings}
static func drone(root: Node3D) -> Dictionary:
	var A := art(); var body := Node3D.new(); body.rotation_order = EULER_ORDER_YXZ; root.add_child(body)
	_mi(body, built("d_body", _d_body), A); _mi(body, built("d_helm", _d_helm), A)
	var arms := []
	for i in 2:
		arms.push_back({"up": _mi(body, limb_mesh("d_arm", 0.046, D_YEL, ArtKit.CLOTH), A), "fore": _mi(body, limb_mesh("d_arm", 0.046, D_YEL, ArtKit.CLOTH), A),
			"elbow": _mi(body, built("d_elbow", _d_elbow), A), "hand": _mi(body, built("d_glove", _d_glove), A), "sh": D_SH[i], "len": D_ARM})
	var bow := Node3D.new(); body.add_child(bow); _mi(bow, built("d_bow", _d_bow), A)
	var sm := RaceArt.stick_mesh("d_string", 0.0045, Color("e8e4da"), 0, 0.0)
	var s1 := _mi(bow, sm, A); var s2 := _mi(bow, sm, A)
	var nock := Node3D.new(); body.add_child(nock); _mi(nock, built("d_arrow1", _arrow_small), A)
	var W := wings(body, false, [[Vector3(-0.08, 0.2, -0.14), -1.0, 1.0, 0.5, 0.75], [Vector3(0.08, 0.2, -0.14), 1.0, 1.0, 0.5, 0.75],
		[Vector3(-0.08, 0.1, -0.2), -1.0, 0.76, 0.15, 0.95], [Vector3(0.08, 0.1, -0.2), 1.0, 0.76, 0.15, 0.95]], 0.82)
	return {"body": body, "arms": arms, "bow": bow, "strings": [s1, s2], "nock": nock, "wings": W}

## the drone's glove: puffy white, its wrist at the origin, the fist along -z
static func _d_glove(k: ArtKit) -> void:
	var r := 0.075
	k.paint(D_GLOVE, 0.0, 0.85, ArtKit.CLOTH)
	k.ball(Vector3(0.0, 0.0, -r * 1.05), Vector3(r * 1.0, r * 0.9, r * 0.95), 14, 10)
	for j in 3: k.ball(Vector3((j - 1) * r * 0.55, -r * 0.35, -r * 1.75), Vector3(r * 0.32, r * 0.42, r * 0.36), 8, 6)
	k.ball(Vector3(r * 0.62, r * 0.5, -r * 1.25), Vector3(r * 0.36, r * 0.3, r * 0.48), 8, 6)
	k.at(Vector3(0.0, 0.0, -r * 0.1), Vector3(PI / 2.0, 0.0, 0.0)); k.torus(r * 0.66, r * 0.3, 16, 6); k.pop()

## the string from the bow's top tip to the nock point n and down to its bottom tip (n in the bow's frame)
static func string_to(D: Dictionary, n: Vector3) -> void:
	RaceArt.stretch(D.strings[0], BOW_TOP, n); RaceArt.stretch(D.strings[1], n, BOW_BOT)
