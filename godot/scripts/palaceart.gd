class_name PalaceArt
extends RefCounted
## How the 주석궁 of stage 8-1 is drawn ((다음 버전), the owner's): white marble, red granite, gold leaf, red carpet and
## velvet; the façade's and the tower's hundreds of windows. RaceArt's shader (ArtKit's meshes carry its paint) with five
## patterns of its own, in two lights: `out` in the sun, `inside` under the halls' own light, where the sun does not reach.

const WINDOWS := 20    # a wall of tall windows between ribs of stone, some lit (its bays 5 m wide, its floors 7 m)
const BLOCKS := 21     # dressed stone, its joints 1.5 m by 0.75
const TILES := 22      # polished slabs 2 m square, every other one darker, a gold line in the joints
const CARPET := 23     # red wool, a woven figure in it
const VELVET := 24     # a curtain's folds
const PAVE := 25       # the square's granite: slabs 3 m, great circles let into it
const PLANK := 26      # wood, its grain along z

const GOLD := Color("e8b545"); const MARBLE := Color("d6cfc2"); const RED := Color("9c1420"); const GRANITE := Color("6e2a2c"); const DARK := Color("3a2a26")

const _PATTERNS := """
		} else if (pat == 20) {
			float u = abs(onrm.x) > 0.6 ? opos.z : opos.x; vec2 q = vec2(u / 5.0, opos.y / 7.0); vec2 c = floor(q); vec2 f = fract(q) - 0.5;
			float aw = fwidth(q.x) + 0.002; float ah = fwidth(q.y) + 0.002; float blur = clamp(max(aw, ah) * 1.6, 0.0, 1.0);
			float win = (1.0 - smoothstep(0.27 - aw, 0.27 + aw, abs(f.x))) * (1.0 - smoothstep(0.38 - ah, 0.38 + ah, abs(f.y)));
			float rim = (1.0 - smoothstep(0.32 - aw, 0.32 + aw, abs(f.x))) * (1.0 - smoothstep(0.42 - ah, 0.42 + ah, abs(f.y))) - win;
			float bar = max(1.0 - smoothstep(0.012, 0.012 + aw, abs(f.x)), 1.0 - smoothstep(0.01, 0.01 + ah, abs(abs(f.y) - 0.14))) * win * (1.0 - blur);
			float hs = fract(sin(dot(c, vec2(12.9898, 78.233)) + floor(onrm.x * 2.0 + onrm.z * 5.0)) * 43758.5453); float on = step(0.80, hs);
			if (abs(onrm.y) > 0.5) { win = 0.0; rim = 0.0; bar = 0.0; }
			base = mix(base * (0.94 + 0.12 * nz.b), vec3(0.022, 0.042, 0.070), win); base = mix(base, vec3(0.62, 0.38, 0.09), clamp(rim + bar, 0.0, 1.0));
			metal = mix(metal, 0.9, clamp(rim + bar, 0.0, 1.0)); rough = mix(rough, 0.08, win); rough = mix(rough, 0.3, clamp(rim + bar, 0.0, 1.0));
			extra = vec3(1.0, 0.62, 0.26) * win * (1.0 - bar) * on * (0.5 + 0.7 * fract(hs * 7.0)) * lit;
		} else if (pat == 21) {
			float u = abs(onrm.x) > 0.6 ? opos.z : opos.x; float v = abs(onrm.y) > 0.6 ? opos.z * 0.5 : opos.y; vec2 q = vec2(u / 1.5, v / 0.75); q.x += 0.5 * mod(floor(q.y), 2.0); vec2 f = abs(fract(q) - 0.5); vec2 a = fwidth(q);
			float j = max(smoothstep(0.485 - a.x, 0.495, f.x), smoothstep(0.47 - a.y, 0.49, f.y)) * (1.0 - clamp(max(a.x, a.y) * 2.5, 0.0, 1.0));
			float hs = fract(sin(dot(floor(q), vec2(12.9898, 78.233))) * 43758.5453); base *= 0.92 + 0.1 * hs + 0.12 * (nz.b - 0.5); base *= 1.0 - 0.55 * j; rough += 0.15 * j;
		} else if (pat == 22) {
			vec2 q = opos.xz / 2.0; vec2 c = floor(q); vec2 f = abs(fract(q) - 0.5); vec2 a = fwidth(q); float k = 1.0 - clamp(max(a.x, a.y) * 1.6, 0.0, 1.0);
			float odd = mod(c.x + c.y, 2.0); base = mix(base, mix(base, base * vec3(0.32, 0.22, 0.2), odd), mix(0.5, 1.0, k) ); base *= 1.0 + 0.1 * (nz.b - 0.5);
			float v = smoothstep(0.70, 0.92, nz.r); base = mix(base, base * vec3(0.62), v * 0.6);
			float dia = 1.0 - smoothstep(0.10, 0.10 + a.x + a.y, (0.5 - f.x) + (0.5 - f.y)); float j = max(smoothstep(0.492 - a.x, 0.497, f.x), smoothstep(0.492 - a.y, 0.497, f.y)) * k; j = max(j, dia * k);
			base = mix(base, vec3(0.62, 0.40, 0.10), j); metal = mix(metal, 0.9, j); rough = mix(rough, 0.28, j);
		} else if (pat == 23) {
			vec2 q = opos.xz * 0.5; vec2 f = fract(q) - 0.5; float r = length(f); float an = atan(f.y, f.x); float a = fwidth(q.x) + fwidth(q.y); float k = 1.0 - clamp(a * 2.0, 0.0, 1.0);
			float fl = 1.0 - smoothstep(0.02, 0.03 + a, abs(r - 0.26 - 0.07 * cos(an * 8.0))); fl = max(fl, 1.0 - smoothstep(0.05, 0.06 + a, r)); vec2 g = abs(f); fl = max(fl, 1.0 - smoothstep(0.02, 0.03 + a, abs(g.x + g.y - 0.93)));
			base = mix(base * (0.86 + 0.3 * nz.b), vec3(0.50, 0.29, 0.06), fl * 0.55 * k);
		} else if (pat == 24) {
			float u = abs(onrm.x) > 0.6 ? opos.z : opos.x; float s = sin(u * 5.2 + sin(u * 1.7) * 1.2); base *= 0.55 + 0.45 * s * (0.5 + 0.5 * s) + 0.25; base *= 0.9 + 0.2 * nz.b;
		} else if (pat == 26) {
			float g = tri(opos * vec3(3.2, 3.2, 0.28), onrm).b; float h = tri(opos * vec3(11.0, 11.0, 0.7) + 0.3, onrm).b; base *= 0.72 + 0.34 * g + 0.22 * h;
		} else if (pat == 25) {
			vec2 q = opos.xz / 3.0; vec2 f = abs(fract(q) - 0.5); vec2 a = fwidth(q); float k = 1.0 - clamp(max(a.x, a.y) * 1.6, 0.0, 1.0); float hs = fract(sin(dot(floor(q), vec2(12.9898, 78.233))) * 43758.5453);
			base *= 0.88 + 0.14 * hs * k + 0.16 * (nz.b - 0.5) + 0.05 * (nz.g - 0.5); vec2 p = opos.xz - vec2(0.0, 165.0); float r = length(p); float w = fwidth(r); float ring = 0.0;
			for (int i = 1; i < 6; i++) ring = max(ring, 1.0 - smoothstep(0.9, 0.9 + w, abs(r - float(i) * 15.0)));
			float an = abs(mod(atan(p.x, p.y) + 0.62831853, 1.25663706) - 0.62831853); float star = 1.0 - smoothstep(0.0, w * 1.2, -(-6.633 * r / 28.0 * 9.6 * sin(an) - 2.156 * (r / 28.0 * 9.6 * cos(an) - 9.6))); if (r > 30.0) star = 0.0;
			float walk = 1.0 - smoothstep(10.0, 10.0 + fwidth(opos.x), abs(opos.x)); if (r < 76.0) walk = 0.0; if (opos.z < 88.0) walk = 0.0;
			base = mix(base, vec3(0.115, 0.075, 0.07), ring); base = mix(base, vec3(0.30, 0.025, 0.03), max(star, walk * 0.55));
			float j = max(smoothstep(0.488 - a.x, 0.496, f.x), smoothstep(0.488 - a.y, 0.496, f.y)) * k; base *= 1.0 - 0.45 * j; rough = clamp(rough - 0.2 * hs * k + 0.3 * j, 0.1, 1.0);
"""
## the halls' own light only: lamps, not the sun
const _LIGHT := """
void light() {
	if (!LIGHT_IS_DIRECTIONAL) {
		float nl = clamp(dot(NORMAL, LIGHT), 0.0, 1.0); DIFFUSE_LIGHT += LIGHT_COLOR * ATTENUATION * nl / 3.14159 * 1.0;
		vec3 h = normalize(LIGHT + VIEW); float g = exp2(9.0 * (1.0 - ROUGHNESS) + 1.0); SPECULAR_LIGHT += LIGHT_COLOR * ATTENUATION * nl * pow(clamp(dot(NORMAL, h), 0.0, 1.0), g) * 0.25 * (1.0 - ROUGHNESS);
	}
}
"""
static var _sh := {}
static var _flag: ShaderMaterial = null
static func forget() -> void: _sh.clear(); _flag = null

static func _shader(inside: bool) -> Shader:
	if not _sh.has(inside):
		var c: String = RaceArt.ART % [", cull_disabled", "", Gfx.ALBEDO_GLSL]
		c = c.replace("\t\t} else if (pat == 9) {", _PATTERNS.trim_prefix("\n").trim_suffix("\n") + "\n\t\t} else if (pat == 9) {").replace("float crack = 0.0;", "float crack = 0.0; vec3 extra = vec3(0.0);")
		c = c.replace("\tif (pat == 10) emis", "\temis += extra;\n\tif (pat == 10) emis").replace("varying vec3 opos;", "uniform float lit = 1.0;\nvarying vec3 opos;")
		if inside: c += _LIGHT
		var s := Shader.new(); s.code = c; _sh[inside] = s
	return _sh[inside]

## what the sun lights (the square, the façade, the tower, the statues' feet), or what only the halls' lamps do
static func mat(inside := false) -> ShaderMaterial:
	var m := RaceArt.mat(false, {1: [Color("ffd9a0"), 1.6], 2: [Color("ff2a20"), 3.2], 3: [Color("9fd0ff"), 1.4]}); m.shader = _shader(inside)
	m.set_shader_parameter("pscale", 0.33); m.set_shader_parameter("far", 2000.0); m.set_shader_parameter("env_k", 0.6 if inside else 0.32); m.set_shader_parameter("amb_k", 0.50 if inside else 0.10); m.set_shader_parameter("tint", Vector3(1.0, 0.9, 0.76) if inside else Vector3.ONE)
	return m

## the North's flag, `at` its middle
static func flag(into: Node3D, at: Vector3, w: float, yaw := 0.0) -> MeshInstance3D:
	if _flag == null: var sh := Shader.new(); sh.code = KoreaArt.FLAG % Gfx.ALBEDO_GLSL; _flag = ShaderMaterial.new(); _flag.shader = sh; _flag.set_shader_parameter("north", 1.0)
	var q := PlaneMesh.new(); q.orientation = PlaneMesh.FACE_Z; q.size = Vector2(w, w * 0.5); q.subdivide_width = 16
	var mi := MeshInstance3D.new(); mi.mesh = q; mi.material_override = _flag; mi.position = at; mi.rotation.y = yaw; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; into.add_child(mi); return mi

## a five-pointed star's outline, R to its points
static func star(R: float) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in 10: var a := PI * 0.5 + TAU * i / 10.0; var r := R if i % 2 == 0 else R * 0.40; p.push_back(Vector2(cos(a) * r, sin(a) * r))
	return p

## a column: its square foot, a fluted shaft, a gilded capital; h high, r thick
static func column(k: ArtKit, h: float, r: float, shaft := MARBLE) -> void:
	k.paint(GRANITE, 0.0, 0.25, ArtKit.MARBLE); k.slab(-r * 1.5, 0, -r * 1.5, r * 1.5, r * 0.7, r * 1.5)
	k.paint(GOLD, 0.9, 0.3); k.at(Vector3(0, r * 0.7, 0)); k.lathe(PackedVector2Array([Vector2(r * 1.4, 0), Vector2(r * 1.45, r * 0.15), Vector2(r * 1.15, r * 0.35), Vector2(r * 1.2, r * 0.5), Vector2(r, r * 0.62)]), 20); k.pop()
	var n := 32; var ring := PackedVector2Array()
	for i in n: ring.push_back(Vector2.from_angle(TAU * i / n) * r * (1.0 if i % 2 == 0 else 0.93))
	var rows := []
	for q: Array in [[r * 1.3, 1.0], [h * 0.35, 1.0], [h * 0.7, 0.94], [h - r * 2.4, 0.86]]:
		var row := PackedVector3Array()
		for v in ring: row.push_back(Vector3(v.x * q[1], q[0], v.y * q[1]))
		rows.push_back(row)
	k.paint(shaft, 0.0, 0.16, ArtKit.MARBLE); k.grid(rows, true, true)
	k.paint(GOLD, 0.92, 0.28); k.at(Vector3(0, h - r * 2.4, 0)); k.lathe(PackedVector2Array([Vector2(r * 0.86, 0), Vector2(r * 1.0, r * 0.12), Vector2(r * 0.88, r * 0.3), Vector2(r * 0.95, r * 0.8), Vector2(r * 1.3, r * 1.5), Vector2(r * 1.55, r * 1.9)]), 20)
	for i in 8:   # the capital's leaves
		var a := TAU * i / 8.0; var d := Vector3(cos(a), 0, sin(a)); k.tube(PackedVector3Array([d * r * 0.9 + Vector3(0, r * 0.3, 0), d * r * 1.15 + Vector3(0, r * 0.9, 0), d * r * 1.5 + Vector3(0, r * 1.35, 0), d * r * 1.42 + Vector3(0, r * 1.12, 0)]), [r * 0.16, r * 0.15, r * 0.1, r * 0.05], 5)
	k.pop(); k.slab(-r * 1.5, h - r * 0.55, -r * 1.5, r * 1.5, h, r * 1.5, true)

## a chandelier hung by its top: tiers of gilded rings, candles and crystal; R wide
static func chandelier(k: ArtKit, R: float, drop: float) -> void:
	k.paint(GOLD, 0.95, 0.25); k.cyl(0.05, 0.05, drop, 6); 
	for t in 3:
		var r: float = R * [1.0, 0.68, 0.36][t]; var y: float = R * [0.0, 0.42, 0.8][t]; k.at(Vector3(0, y, 0)); k.paint(GOLD, 0.95, 0.25); k.torus(r, R * 0.035, 36, 6)
		var n: int = [24, 16, 8][t]
		for i in n:
			var a := TAU * i / n; var p := Vector3(cos(a) * r, 0, sin(a) * r)
			if i % 4 == 0: k.paint(GOLD, 0.95, 0.25); k.tube(PackedVector3Array([p, p * 0.6 + Vector3(0, R * 0.12, 0), Vector3(0, R * 0.34, 0)]), R * 0.02, 5)
			k.at(p); k.paint(Color("f6efe0"), 0.0, 0.4); k.cyl(R * 0.02, R * 0.02, R * 0.12, 6); k.at(Vector3(0, R * 0.15, 0)); k.paint(Color("fff0cf"), 0.0, 0.5, ArtKit.PLAIN, 1, 1.0); k.ball(Vector3.ZERO, Vector3(R * 0.025, R * 0.05, R * 0.025), 6, 5); k.pop()
			k.at(Vector3(0, -R * 0.1, 0)); k.paint(Color("dfeaf5"), 0.1, 0.05, ArtKit.CRYSTAL, 3, 0.25); k.gem(R * 0.03, R * 0.05, R * 0.09, 5); k.pop(); k.pop()
		k.pop()
	k.paint(Color("dfeaf5"), 0.1, 0.05, ArtKit.CRYSTAL, 3, 0.3); k.at(Vector3(0, -R * 0.25, 0)); k.gem(R * 0.14, R * 0.2, R * 0.3, 8); k.pop()

## the great one's chair: gold, red velvet, a star over it. Its seat 1.05 m up, facing +z
static func throne(k: ArtKit) -> void:
	var g := func() -> void: k.paint(GOLD, 0.92, 0.27, ArtKit.WORN)
	g.call(); k.rbox(Vector3(2.5, 0.5, 2.0), Vector3(0, 0.25, 0), 0.06); k.rbox(Vector3(2.2, 0.36, 1.8), Vector3(0, 0.68, 0), 0.05)
	k.paint(RED, 0.0, 0.75, ArtKit.CLOTH); k.rbox(Vector3(1.5, 0.26, 1.45), Vector3(0, 0.95, 0.12), 0.1, 3); k.rbox(Vector3(1.5, 2.3, 0.3), Vector3(0, 2.3, -0.72), 0.12, 3)
	for i in 3: for j in 5: k.paint(GOLD, 0.95, 0.2); k.ball(Vector3(-0.45 + i * 0.45 + (0.22 if j % 2 else 0.0) * (0 if i == 2 else 1), 1.5 + j * 0.38, -0.56), Vector3.ONE * 0.035, 8, 5)
	g.call()
	for s: float in [-1.0, 1.0]:
		k.rbox(Vector3(0.26, 3.7, 0.4), Vector3(s * 0.92, 1.95, -0.78), 0.05); k.rbox(Vector3(0.34, 0.2, 1.7), Vector3(s * 0.95, 1.55, 0.05), 0.07, 3); k.rbox(Vector3(0.22, 0.9, 0.24), Vector3(s * 0.95, 1.05, 0.75), 0.05)
		k.ball(Vector3(s * 0.95, 1.6, 0.95), Vector3(0.2, 0.22, 0.24), 14, 10); k.ball(Vector3(s * 0.92, 3.95, -0.78), Vector3(0.2, 0.26, 0.2), 14, 10)
		k.tube(PackedVector3Array([Vector3(s * 0.92, 3.7, -0.78), Vector3(s * 0.75, 4.35, -0.78), Vector3(s * 0.4, 4.35, -0.78), Vector3(s * 0.3, 4.75, -0.78)]), [0.12, 0.13, 0.1, 0.06], 8)
	k.rbox(Vector3(1.9, 0.5, 0.34), Vector3(0, 3.62, -0.78), 0.08)
	k.at(Vector3(0, 4.85, -0.78)); k.extrude(star(0.62), 0.2, 0.05, 2); k.paint(RED, 0.2, 0.15, ArtKit.PLAIN, 2, 0.35); k.at(Vector3(0, 0, 0.09)); k.extrude(star(0.42), 0.1, 0.03, 1); k.pop(); k.pop()

## a hall's mural: the sun coming up behind a mountain, in gold and red relief; w wide, h high, facing +z
static func mural(k: ArtKit, w: float, h: float) -> void:
	k.paint(Color("6b0f18"), 0.0, 0.6, ArtKit.CLOTH); k.slab(-w * 0.5, 0, -0.3, w * 0.5, h, 0.0, true)
	for i in 28:
		var a := PI * (i + 0.5) / 28.0; var d := Vector2(cos(a), sin(a)); var l := minf(w * 0.48 / maxf(absf(d.x), 0.01), h * 0.60 / maxf(d.y, 0.01)); var o := Vector2(0, h * 0.36); var s := Vector2(-d.y, d.x)
		var p := o + d * h * 0.2; var q := o + d * l * (1.0 if i % 2 else 0.86); k.paint(GOLD if i % 2 else Color("c8862c"), 0.85, 0.35); k.quad(Vector3(p.x - s.x * 0.12, p.y - s.y * 0.12, 0.06), Vector3(p.x + s.x * 0.12, p.y + s.y * 0.12, 0.06), Vector3(q.x + s.x * l * 0.045, q.y + s.y * l * 0.045, 0.06), Vector3(q.x - s.x * l * 0.045, q.y - s.y * l * 0.045, 0.06), Vector3.BACK)
	k.paint(GOLD, 0.9, 0.25); k.at(Vector3(0, h * 0.36, 0.05), Vector3(PI * 0.5, 0, 0)); k.cyl(h * 0.17, h * 0.16, 0.25, 48); k.pop()
	k.paint(RED, 0.1, 0.3, ArtKit.PLAIN, 2, 0.12); k.at(Vector3(0, h * 0.36, 0.42)); k.extrude(star(h * 0.14), 0.25, 0.08, 2); k.pop()
	for m in 3:   # the mountains, one before another
		var pts := PackedVector2Array([Vector2(-w * 0.5, 0)]); var n := 24
		for i in n + 1: var x := -1.0 + 2.0 * i / n; pts.push_back(Vector2(x * w * 0.5, h * (0.30 - m * 0.075) * (0.45 + 0.55 * exp(-pow((x - [0.0, -0.45, 0.5][m]) * 2.4, 2.0))) + h * 0.022 * sin(i * 2.7 + m * 2.0)))
		pts.push_back(Vector2(w * 0.5, 0)); pts.reverse(); k.paint([Color("d9b46a"), Color("a8752c"), Color("6a3f1c")][m], 0.75, 0.4, ArtKit.WORN); k.at(Vector3(0, 0, 0.25 + m * 0.22)); k.extrude(pts, 0.2, 0.04, 1); k.pop()
	k.paint(GOLD, 0.92, 0.26)
	for q: Array in [[0.0, -0.3, w + 1.2, 0.6], [0.0, h + 0.3, w + 1.2, 0.6]]: k.rbox(Vector3(q[2], q[3], 0.7), Vector3(q[0], q[1], 0.1), 0.1)
	for s: float in [-1.0, 1.0]: k.rbox(Vector3(0.6, h + 0.6, 0.7), Vector3(s * (w * 0.5 + 0.3), h * 0.5, 0.1), 0.1)

## a pine clipped to a cone, and a street lamp of the square's, on the ground at the kit's place
static func pine(k: ArtKit, h: float) -> void:
	k.paint(Color("4a3524"), 0.0, 0.9); k.cyl(h * 0.03, h * 0.025, h * 0.2, 6)
	for i in 4: var y := h * (0.13 + i * 0.2); k.at(Vector3(0, y, 0)); k.paint(Color("23402b").lightened(0.03 * i), 0.0, 0.95, ArtKit.CLOTH); k.cyl(h * (0.24 - i * 0.05), h * 0.02, h * 0.32, 9); k.pop()
static func lamp(k: ArtKit) -> void:
	k.paint(Color("2f3431"), 0.6, 0.45); k.lathe(PackedVector2Array([Vector2(0.4, 0), Vector2(0.38, 0.35), Vector2(0.16, 0.6), Vector2(0.11, 5.6), Vector2(0.2, 5.8), Vector2(0.06, 6.0), Vector2(0.05, 6.8)]), 10)
	k.paint(GOLD, 0.9, 0.3)
	for i in 5:
		var a := TAU * i / 5.0; var d := Vector3(cos(a), 0, sin(a)) if i < 4 else Vector3.ZERO; var at := d * 0.9 + Vector3(0, 6.1 if i < 4 else 7.0, 0)
		if i < 4: k.tube(PackedVector3Array([Vector3(0, 5.6, 0), d * 0.6 + Vector3(0, 5.5, 0), at]), 0.05, 5)
		k.paint(Color("fff4dc"), 0.0, 0.3, ArtKit.PLAIN, 1, 0.75); k.ball(at + Vector3(0, 0.24, 0), Vector3.ONE * 0.27, 10, 8); k.paint(GOLD, 0.9, 0.3)
