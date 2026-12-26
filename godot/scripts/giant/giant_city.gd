class_name GiantCity
extends RefCounted
## The city the giant of lightning broke before he came home to his toys (the owner's tall film): small timbered houses with
## red roofs round a paved square, a fortress wall behind them as high as his hips, people running, a storm at dusk with the
## sun breaking through in one place. All of it at its true size (a man is 1.7 m, he is 43): a set for GiantFilm, up for ten
## seconds. The houses are three kinds, each drawn many times over; walls, tiles, stone and windows are worked out in one
## shader (the corners' alpha says which), the air between them and the eye in it too.

const WALL_Z := -58.0; const WALL_H := 21.0
const GAP := [-15.0, 17.0]                  # where he breaks the wall (x)
const SQUARE := Vector3(0.0, 0.0, 6.0); const SQ_R := Vector2(33.0, 27.0)
const AIR := Vector3(0.235, 0.150, 0.098)    # the dust and the dusk between you and what is far (light)
var root: Node3D; var fx: GiantFx; var bits := {}; var R := RandomNumberGenerator.new(); var clock := 0.0
var houses: Array = []                      # {kind, i, at, yaw, tall}: each one where it stands
var _mm: Array = []; var whole_wall: MeshInstance3D; var broken_wall: MeshInstance3D; var _mats: Array = []; var fires: Array = []; var _smoke := 0.0

const CODE := """
shader_type spatial;
render_mode cull_back, diffuse_lambert, specular_schlick_ggx, fog_disabled;
uniform vec3 air; uniform float haze = 0.0052; uniform vec4 inside = vec4(0.0);   // (inside: what shines out of its windows, how much: GiantHill)
varying vec3 wp; varying flat float tag;
//ALBEDO
float h1(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float vn(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h1(i), h1(i + vec2(1.0, 0.0)), f.x), mix(h1(i + vec2(0.0, 1.0)), h1(i + vec2(1.0, 1.0)), f.x), f.y); }
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; tag = h1(MODEL_MATRIX[3].xz); }
void fragment() {
	float kind = floor(COLOR.a * 8.0 + 0.5); vec3 c = pow(max(COLOR.rgb, vec3(0.0)), vec3(2.2)); float rough = 0.9; vec3 em = vec3(0.0); vec2 u = UV; float px = max(length(fwidth(u)), 0.0001); float sp = 0.25;
	if (kind < 1.5) { c *= 0.80 + 0.34 * vn(u * 1.3) * vn(u * 5.0 + 3.0) + 0.10 * vn(u * 0.4 + 9.0); c = mix(c, c * vec3(0.62, 0.55, 0.47), smoothstep(1.6, 0.0, wp.y) * 0.55); }   // plaster, dirty at its foot
	else if (kind < 2.5) { c *= 0.66 + 0.5 * vn(vec2(u.x * 9.0, u.y * 0.9)); }   // timber
	else if (kind < 3.5) {   // tiles, in rows, each its own red
		float row = floor(u.y / 0.34); vec2 q = vec2(u.x / 0.27 + 0.5 * mod(row, 2.0), fract(u.y / 0.34)); float id = h1(vec2(floor(q.x), row) + tag * 7.0); float x = fract(q.x) - 0.5; float fine = clamp(1.4 - px * 5.0, 0.0, 1.0);
		float edge = smoothstep(0.0, 0.22, q.y) * (1.0 - 0.45 * smoothstep(0.34, 0.5, abs(x))); c *= mix(0.86, (0.62 + 0.62 * id) * mix(0.42, 1.0, edge), fine); c = mix(c, c * vec3(0.72, 0.80, 0.66), smoothstep(0.55, 0.9, vn(u * 0.55 + tag * 30.0)) * 0.6);
		NORMAL = normalize(NORMAL + (TANGENT * x * 0.9 - BINORMAL * (0.5 - q.y) * 0.5) * fine * 0.0); rough = 0.78; }
	else if (kind < 4.5) {   // a window: small panes in lead, a light left on in some
		vec2 q = abs(fract(u / vec2(0.24, 0.28)) - 0.5); float lead = smoothstep(0.38, 0.45, max(q.x, q.y)) * clamp(1.3 - px * 6.0, 0.0, 1.0); float on = step(0.76, h1(floor(wp.xz * 0.7) + floor(wp.y / 2.4))); c = mix(vec3(0.020, 0.026, 0.034), vec3(0.03, 0.02, 0.012), on); em = mix(vec3(0.95, 0.46, 0.13) * on * 0.85, inside.rgb * 3.2, inside.w) * (1.0 - lead * 0.8); c = mix(c, vec3(0.05, 0.045, 0.04), lead); rough = 0.22; sp = 0.6; }
	else if (kind < 5.5) {   // the great wall's stones
		float row = floor(u.y / 1.05); float w = 1.9 + 0.8 * h1(vec2(row, 3.0)); vec2 q = vec2(u.x / w + h1(vec2(row, 8.0)), fract(u.y / 1.05)); float id = h1(vec2(floor(q.x), row)); vec2 f = min(vec2(fract(q.x), q.y), 1.0 - vec2(fract(q.x), q.y)) * vec2(w, 1.05); float j = smoothstep(0.02, 0.13, min(f.x, f.y));
		c *= mix(0.40, 0.72 + 0.46 * id, j) * (0.72 + 0.5 * vn(u * 1.7) * vn(u * 0.21 + 5.0) + 0.12); c = mix(c, c * vec3(0.55, 0.52, 0.50), smoothstep(0.45, 0.85, vn(vec2(u.x * 0.55, u.y * 0.045))) * 0.7); }   // (dark runs down it)
	else if (kind < 6.5) {   // the square's cobbles
		vec2 g = u / 0.62; g.x += 0.5 * mod(floor(g.y), 2.0); vec2 i = floor(g); vec2 f = fract(g) - 0.5; float id = h1(i); float fine = clamp(1.5 - px * 2.6, 0.0, 1.0); float d = length(max(abs(f) - 0.26, 0.0)); float j = 1.0 - smoothstep(0.12, 0.24, d); c *= mix(0.86, mix(0.38, 0.74 + 0.5 * id, j), fine) * (0.78 + 0.42 * vn(u * 0.17) + 0.12 * vn(u * 1.1)); rough = 0.72; }
	else { c *= 0.7 + 0.6 * vn(u * 0.8); }
	float dist = length(VERTEX); float a = (1.0 - exp(-max(dist - 14.0, 0.0) * haze * mix(1.35, 0.55, clamp(wp.y / 46.0, 0.0, 1.0))));
	ALBEDO = albedo_of(c * (1.0 - a)); EMISSION = albedo_of(em * (1.0 - a) + air * a); ROUGHNESS = rough; SPECULAR = sp * (1.0 - a);
}
"""
static func mat() -> ShaderMaterial: var m := ShaderMaterial.new(); m.shader = GiantFx.shader("city", CODE); m.set_shader_parameter("air", AIR); return m
const P := 1.0 / 8.0; const W := 2.0 / 8.0; const T := 3.0 / 8.0; const G := 4.0 / 8.0; const S := 5.0 / 8.0; const C := 6.0 / 8.0; const E := 7.0 / 8.0   # what a corner is of: plaster, wood, tiles, glass, stone, cobbles, earth and leaves
static func _c(c: Color, k: float) -> Color: return Color(c.r, c.g, c.b, k)

# ---------------- a house ----------------
## w wide (along x), d deep (its ridge along z), its eaves at h, its roof 'up' higher; the upper floors stand out a little
static func house(w: float, d: float, h: float, up: float, sd: int) -> ArrayMesh:
	var k := RoomKit.new(); var r := RandomNumberGenerator.new(); r.seed = sd; var pl: Color = [Color("d8cbb0"), Color("cdbb9a"), Color("c9bfae"), Color("d6c29a")][sd % 4]; var wd := Color("4a3222").darkened(r.randf_range(0.0, 0.3)); var tile: Color = [Color("9d6c58"), Color("8f6453"), Color("a8745c"), Color("875e52")][sd % 4]
	var f := 2.9; var x := w * 0.5; var z := d * 0.5; var o := 0.35
	k.box(Vector3(-x, 0, -z), Vector3(x, f, z), _c(pl.darkened(0.16), P), 1, 0.0, Vector2.ZERO, 12); k.box(Vector3(-x - o, f, -z - o), Vector3(x + o, h, z + o), _c(pl, P), 1, 0.0, Vector2.ZERO, 12)
	k.box(Vector3(-x - 0.1, 0, -z - 0.1), Vector3(x + 0.1, 0.6, z + 0.1), _c(Color("6f675c"), S), 0, 0.0, Vector2.ZERO, 8); k.box(Vector3(-x - o - 0.08, f - 0.28, -z - o - 0.08), Vector3(x + o + 0.08, f + 0.05, z + o + 0.08), _c(wd, W), 0)
	# the timber on its four faces, the windows between
	for s in 4:
		var n: Vector3 = [Vector3.BACK, Vector3.RIGHT, Vector3.FORWARD, Vector3.LEFT][s]; var u := Vector3.UP.cross(n); var half := x if s % 2 == 0 else z; var out := z if s % 2 == 0 else x
		var bar := func(a: Vector2, b: Vector2, t: float, off: float, c: Color, kind: float) -> void:
			var e := (b - a).normalized().orthogonal() * t * 0.5; var q := func(p: Vector2) -> Vector3: return u * p.x + Vector3.UP * p.y + n * off
			var l := a.distance_to(b); k.quad(q.call(a - e), q.call(b - e), q.call(b + e), q.call(a + e), n, _c(c, kind), Vector2(0, 0), Vector2(0, l), Vector2(t, l), Vector2(t, 0))
		var pane := func(cx: float, y: float, ww: float, hh: float, off: float) -> void:
			bar.call(Vector2(cx, y - 0.12), Vector2(cx, y + hh + 0.12), ww + 0.3, off + 0.05, wd, W); var a := u * (cx - ww * 0.5) + Vector3.UP * y + n * (off + 0.08); k.quad(a, a + u * ww, a + u * ww + Vector3.UP * hh, a + Vector3.UP * hh, n, _c(Color.WHITE, G), Vector2(0, 0), Vector2(ww, 0), Vector2(ww, hh), Vector2(0, hh))
		var H := half + o; var fl := maxi(roundi((h - f) / 2.7), 1); var fh := (h - f) / fl
		for i in fl + 1: bar.call(Vector2(-H, f + i * fh - (0.12 if i == fl else 0.0)), Vector2(H, f + i * fh - (0.12 if i == fl else 0.0)), 0.26, out + o + 0.04, wd, W)
		var cols := maxi(roundi(H * 2.0 / 1.9), 2)
		for i in cols + 1: bar.call(Vector2(-H + 0.12 + (H * 2.0 - 0.24) * i / cols, f), Vector2(-H + 0.12 + (H * 2.0 - 0.24) * i / cols, h), 0.24, out + o + 0.045, wd, W)
		for j in fl:
			for i in cols:
				var x0 := -H + 0.12 + (H * 2.0 - 0.24) * i / cols; var x1 := -H + 0.12 + (H * 2.0 - 0.24) * (i + 1) / cols; var y := f + j * fh
				if (i + j + sd + s) % 2 == 0: pane.call((x0 + x1) * 0.5, y + 0.85, 0.95, 1.15, out + o)
				else: bar.call(Vector2(x0, y + 0.1), Vector2(x1, y + fh - 0.1), 0.2, out + o + 0.035, wd, W); if (i + sd) % 3 == 0: bar.call(Vector2(x1, y + 0.1), Vector2(x0, y + fh - 0.1), 0.2, out + o + 0.035, wd, W)
		for i in 3: pane.call(-half * 0.62 + half * 0.62 * i, 1.0, 0.9, 1.1, out) if i != 1 or s % 2 == 1 else bar.call(Vector2(0, 0.1), Vector2(0, 2.2), 1.15, out + 0.05, Color("3a2416"), W)
	# the roof: two slopes of tiles hanging over, the gables' triangles with their beams, a chimney, a dormer or two
	var ov := 0.75; var rx := x + o + ov; var rz := z + o + 0.55; var y0 := h - ov * up / (x + o); var top := h + up; var sl := Vector2(rx, top - y0).length()
	for s in [-1.0, 1.0]:
		var n := Vector3(s * (top - y0), rx, 0).normalized(); k.quad(Vector3(s * rx, y0, -rz), Vector3(s * rx, y0, rz), Vector3(0, top, rz), Vector3(0, top, -rz), n, _c(tile, T), Vector2(0, 0), Vector2(rz * 2, 0), Vector2(rz * 2, sl), Vector2(0, sl)); k.quad(Vector3(s * rx, y0 - 0.16, -rz), Vector3(s * rx, y0 - 0.16, rz), Vector3(0, top - 0.2, rz), Vector3(0, top - 0.2, -rz), -n, _c(wd.darkened(0.4), W))
		k.quad(Vector3(s * rx, y0 - 0.16, -rz), Vector3(s * rx, y0 - 0.16, rz), Vector3(s * rx, y0, rz), Vector3(s * rx, y0, -rz), Vector3(s, 0, 0), _c(wd, W))
		var e: float = s * (z + o); var q := Vector3(0, 0, s); k.tri(Vector3(-x - o, h, e), Vector3(x + o, h, e), Vector3(0, top - 0.1, e), q, _c(pl, P), Vector2(-x, 0), Vector2(x, 0), Vector2(0, up))
		for t: float in [-1.0, 0.0, 1.0]: var bx := t * x * 0.45; var bh := up * (1.0 - absf(bx) / (x + o)) - 0.1; k.box(Vector3(bx - 0.11, h, e + (0.0 if s > 0 else -0.05)), Vector3(bx + 0.11, h + bh, e + (0.05 if s > 0 else 0.0)), _c(wd, W), 1)
		for t in [-1.0, 1.0]: var a := Vector3(t * rx, y0 - 0.05, s * rz); var b := Vector3(0, top - 0.02, s * rz); var dn := (b - a).normalized().cross(Vector3(0, 0, 1)).normalized() * 0.16; k.quad(a - dn, b - dn, b + dn, a + dn, q, _c(wd.lightened(0.08), W))
		k.box(Vector3(-0.42, h + 0.75, e + (0.02 if s > 0 else -0.09)), Vector3(0.42, h + 1.75, e + (0.09 if s > 0 else -0.02)), _c(Color.WHITE, G), 1)
	var cz := r.randf_range(-0.5, 0.5) * d; k.box(Vector3(x * 0.42, h + up * 0.3, cz - 0.4), Vector3(x * 0.42 + 0.8, top + 0.7, cz + 0.4), _c(Color("7a6052"), S), 1)
	if sd % 2 == 0:   # (a dormer in each slope)
		for s: float in [-1.0, 1.0]: var yy := h + up * 0.30; var xx := s * (x + o) * 0.62; k.box(Vector3(xx - 0.9, yy - 0.8, -0.75), Vector3(xx + 0.9, yy + 0.75, 0.75), _c(pl.darkened(0.1), P), 1); k.quad(Vector3(xx + s * 0.93, yy - 0.35, -0.45), Vector3(xx + s * 0.93, yy - 0.35, 0.45), Vector3(xx + s * 0.93, yy + 0.55, 0.45), Vector3(xx + s * 0.93, yy + 0.55, -0.45), Vector3(s, 0, 0), _c(Color.WHITE, G), Vector2(0, 0), Vector2(0.9, 0), Vector2(0.9, 0.9), Vector2(0, 0.9)); for t in [-1.0, 1.0]: k.quad(Vector3(xx - 1.1, yy + 0.65, t * 1.0), Vector3(xx + 1.1, yy + 0.65, t * 1.0), Vector3(xx + 1.1, yy + 1.45, 0), Vector3(xx - 1.1, yy + 1.45, 0), Vector3(0, 1, t * 0.8).normalized(), _c(tile.darkened(0.06), T), Vector2(0, 0), Vector2(2.2, 0), Vector2(2.2, 1.3), Vector2(0, 1.3))
	return k.mesh()

func make(parent: Node3D, fx_: GiantFx) -> void:
	fx = fx_; root = Node3D.new(); root.name = "GiantCity"; parent.add_child(root); R.seed = 311; var m := mat()
	# the ground: the square and the streets all paved, the far of it lost in the air
	var gk := RoomKit.new()
	for i in 12:
		for j in 9: var a := Vector3(-240 + i * 40, 0, -130 + j * 30); gk.quad(a, a + Vector3(40, 0, 0), a + Vector3(40, 0, 30), a + Vector3(0, 0, 30), Vector3.UP, _c(Color("93897a"), C), Vector2(a.x, a.z), Vector2(a.x + 40, a.z), Vector2(a.x + 40, a.z + 30), Vector2(a.x, a.z + 30))
	_put("Ground", gk.mesh(), m, false); _wall(m); _houses(m); _people(); _birds(); _dome(); _trees(m)
	bits.stone = GiantFx.Bits.new(fx, "Stones", GiantRoom.chunk_mesh(21, Vector3(1.0, 0.72, 0.8), 0.17), 260, 0.95, {"g": 15.0, "grain": 0.9}); bits.beam = GiantFx.Bits.new(fx, "Beams", GiantRoom.box_mesh(Vector3.ONE * 0.5, 0.0), 160, 0.85, {"g": 15.0, "grain": 0.4}); bits.tile = GiantFx.Bits.new(fx, "Tiles", GiantRoom.box_mesh(Vector3.ONE * 0.5, 0.0), 260, 0.8, {"g": 15.0})
func _put(nm: String, mesh: Mesh, m: Material, shadow := true) -> MeshInstance3D: var mi := MeshInstance3D.new(); mi.name = nm; mi.mesh = mesh; mi.material_override = m; root.add_child(mi); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; return mi

# ---------------- the fortress wall ----------------
func _wall(m: Material) -> void:
	var st := Color("5e574e"); var k := RoomKit.new(); var piece := func(kit: RoomKit, x0: float, x1: float) -> void:
		kit.box(Vector3(x0, 0, WALL_Z - 5.0), Vector3(x1, WALL_H, WALL_Z), _c(st, S), 0, 0.0, Vector2.ZERO, 3); kit.box(Vector3(x0, WALL_H - 1.6, WALL_Z - 0.1), Vector3(x1, WALL_H - 0.6, WALL_Z + 0.55), _c(st.lightened(0.05), S), 0)
		var x := x0 + 0.4
		while x < x1 - 1.0: kit.box(Vector3(x, WALL_H, WALL_Z - 1.1), Vector3(minf(x + 1.7, x1), WALL_H + 1.7, WALL_Z), _c(st, S), 0); x += 2.9
	piece.call(k, -200.0, GAP[0]); piece.call(k, GAP[1], 200.0)
	for x in range(-190, 200, 12):   # (buttresses, and a tower at every fourth)
		if x > GAP[0] - 5 and x < GAP[1] + 4: continue
		if posmod(x + 190, 48) == 12: k.box(Vector3(x - 4.4, 0, WALL_Z - 7), Vector3(x + 4.4, WALL_H + 6.0, WALL_Z + 3.6), _c(st.darkened(0.04), S), 0); for i in 4: k.box(Vector3(x - 4.7 + i * 2.6, WALL_H + 6.0, WALL_Z + 2.4), Vector3(x - 3.1 + i * 2.6, WALL_H + 7.8, WALL_Z + 3.9), _c(st, S), 0)
		else: k.box(Vector3(x - 1.1, 0, WALL_Z), Vector3(x + 1.1, WALL_H - 4.0, WALL_Z + 2.3), _c(st, S), 0); k.box(Vector3(x - 0.8, WALL_H - 4.0, WALL_Z), Vector3(x + 0.8, WALL_H - 1.6, WALL_Z + 1.2), _c(st, S), 0)
	_put("Wall", k.mesh(), m)
	var w := RoomKit.new(); piece.call(w, GAP[0], GAP[1]); for x in [-7.0, 7.0]: w.box(Vector3(x - 1.1, 0, WALL_Z), Vector3(x + 1.1, WALL_H - 4.0, WALL_Z + 2.3), _c(st, S), 0)
	whole_wall = _put("Whole", w.mesh(), m)
	# broken: what is left of that part, higher toward its ends, its top in steps, its heart showing
	var b := RoomKit.new(); var n := 26
	for i in n:
		var t := (i + 0.5) / n; var x0 := lerpf(GAP[0], GAP[1], float(i) / n); var x1 := lerpf(GAP[0], GAP[1], float(i + 1) / n); var hh := clampf(pow(absf(t - 0.52) * 2.0, 1.5) * WALL_H * 0.92 + R.randf_range(-1.6, 2.2) + 1.6, 0.8, WALL_H)
		var z1 := WALL_Z - R.randf_range(0.0, 1.0); b.box(Vector3(x0, 0, WALL_Z - 5.0), Vector3(x1, hh, z1), _c(st.darkened(R.randf_range(0.0, 0.2)), S), 0); b.box(Vector3(x0 + 0.1, hh, WALL_Z - 4.4), Vector3(x1 - 0.2, hh + R.randf_range(0.2, 1.2), WALL_Z - 1.6), _c(Color("8a7a66").darkened(R.randf_range(0.0, 0.3)), S), 0)
	broken_wall = _put("Broken", b.mesh(), m); broken_wall.visible = false

func _houses(m: Material) -> void:
	var kinds := [[6.4, 8.2, 5.7, 4.0], [7.2, 9.4, 8.4, 4.6], [5.8, 7.2, 5.6, 3.6], [8.2, 8.0, 8.2, 5.0]]; var at: Array = [[], [], [], []]
	var add := func(x: float, z: float, yaw: float) -> void: var kd := R.randi() % 4; houses.push_back({"kind": kd, "i": at[kd].size(), "at": Vector3(x, 0, z), "yaw": yaw, "tall": float(kinds[kd][2]) + float(kinds[kd][3])}); at[kd].push_back(Transform3D(Basis(Vector3.UP, yaw) * Basis.from_scale(Vector3(R.randf_range(0.94, 1.1), R.randf_range(0.9, 1.12), R.randf_range(0.94, 1.08))), Vector3(x, 0, z)))
	# round the square, their doors to it; then rows behind them, street upon street
	var a := 0.0
	while a < TAU - 0.1:
		var p := Vector2(cos(a) * (SQ_R.x + 5.5), sin(a) * (SQ_R.y + 5.5)); if not (absf(p.x + 6.0) < 6.5 and p.y > 0.0): add.call(SQUARE.x + p.x, SQUARE.z + p.y, atan2(-p.x / SQ_R.x, -p.y / SQ_R.y) + R.randf_range(-0.08, 0.08))
		a += 9.4 / Vector2(SQ_R.x * sin(a), SQ_R.y * cos(a)).length()
	for j in 13:
		var z := WALL_Z + 9.0 + j * 11.6; var x := -176.0 + R.randf_range(0.0, 6.0)
		while x < 176.0:
			var q := Vector2((x - SQUARE.x) / (SQ_R.x + 12.5), (z - SQUARE.z) / (SQ_R.y + 11.5)); if q.length() > 1.0 and not (absf(x + 6.0) < 6.0 and z > 6.0): add.call(x, z + R.randf_range(-1.3, 1.3), (PI / 2.0 if R.randf() < 0.5 else 0.0) + (PI if R.randf() < 0.5 else 0.0) + R.randf_range(-0.10, 0.10))
			x += R.randf_range(9.6, 12.6)
	for kd in 4:
		var mi := Gfx.multimesh(house(kinds[kd][0], kinds[kd][1], kinds[kd][2], kinds[kd][3], kd), at[kd]); mi.name = "Houses%d" % kd; mi.material_override = m; root.add_child(mi); _mm.push_back(mi.multimesh)
	# a church with a spire off to one side
	var k := RoomKit.new(); var st := Color("8b8070"); k.box(Vector3(-5, 0, -5), Vector3(5, 19, 5), _c(st, S), 0); k.box(Vector3(-5.4, 18.4, -5.4), Vector3(5.4, 19.4, 5.4), _c(st.lightened(0.1), S), 0); for s in 4: var c := [Vector3(-5.6, 19.4, -5.6), Vector3(5.6, 19.4, -5.6), Vector3(5.6, 19.4, 5.6), Vector3(-5.6, 19.4, 5.6)]; var p0: Vector3 = c[s]; var p1: Vector3 = c[(s + 1) % 4]; k.tri(p0, p1, Vector3(0, 35, 0), Vector3((p0.x + p1.x), 4.0, (p0.z + p1.z)).normalized(), _c(Color("4d5a5c"), T), Vector2(0, 0), Vector2(11, 0), Vector2(5.5, 16))
	k.box(Vector3(5, 0, -6), Vector3(27, 10, 6), _c(st, S), 0); for s in [-1.0, 1.0]: k.quad(Vector3(4, 9.6, s * 7), Vector3(28, 9.6, s * 7), Vector3(28, 17, 0), Vector3(4, 17, 0), Vector3(0, 1, s).normalized(), _c(Color("8f6453"), T), Vector2(0, 0), Vector2(24, 0), Vector2(24, 10), Vector2(0, 10))
	k.tri(Vector3(27, 10, -6), Vector3(27, 10, 6), Vector3(27, 17, 0), Vector3.RIGHT, _c(st, S)); var ch := _put("Church", k.mesh(), m); ch.position = Vector3(-74, 0, -26)
func _trees(m: Material) -> void:
	var k := RoomKit.new()
	for i in 34: var d := Vector3(R.randfn(), R.randfn() * 0.85, R.randfn()).normalized() * R.randf_range(0.9, 1.75); var c := Color("4a4c34").lerp(Color("343a28"), R.randf()); k.ball(Vector3(0, 4.3, 0) + d, Vector3.ONE * R.randf_range(0.45, 0.85), _c(c if d.y < 0.4 else c.lightened(0.10), E), 7, 5)
	k.ball(Vector3(0, 4.3, 0), Vector3.ONE * 1.35, _c(Color("2c3022"), E), 8, 6); k.tube(PackedVector3Array([Vector3(0, 0, 0), Vector3(0.08, 1.6, 0), Vector3(-0.05, 3.6, 0.05)]), 0.22, _c(Color("4a3626"), W), 7); var xs := []
	for i in 34: var a := R.randf() * TAU; var r := R.randf_range(1.15, 3.4); xs.push_back(Transform3D(Basis(Vector3.UP, a * 3.0) * Basis.from_scale(Vector3.ONE * R.randf_range(0.7, 1.1)), SQUARE + Vector3(cos(a) * (SQ_R.x - 1.0) * (1.0 if i < 9 else r), 0, sin(a) * (SQ_R.y - 1.5) * (1.0 if i < 9 else r))))
	xs = xs.filter(func(x: Transform3D) -> bool: return x.origin.z > WALL_Z + 6.0 and not (absf(x.origin.x + 6.0) < 9.0 and x.origin.z > 0.0) and x.origin.distance_to(Vector3(-16, 0, 5)) > 15.0 and absf(x.origin.x + 3.0) > 8.0); var mi := Gfx.multimesh(k.mesh(), xs); mi.material_override = m; mi.name = "Trees"; root.add_child(mi)

# ---------------- the people ----------------
const FOLK := """
shader_type spatial;
render_mode cull_back, diffuse_lambert, fog_disabled, world_vertex_coords;
uniform float now = 0.0; uniform float fear = 0.0; uniform vec3 air;
varying vec3 tone_; varying float a_;
//ALBEDO
void vertex() {   // (UV.x: 0 the trunk, 1 a leg or an arm on one side, 2 on the other; UV.y: how far down it)
	vec3 o = MODEL_MATRIX[3].xyz; vec3 q = VERTEX - o; vec3 f = normalize(MODEL_MATRIX[2].xyz); float v = INSTANCE_CUSTOM.x; float ph = now * v * 2.1 + INSTANCE_CUSTOM.y * 6.28; float s = UV.x > 0.5 ? (UV.x > 1.5 ? 1.0 : -1.0) : 0.0;
	q += f * sin(ph) * s * UV.y * 0.55; q.y += abs(sin(ph)) * 0.10 + abs(s) * UV.y * max(cos(ph) * s, 0.0) * 0.22; q += f * q.y * 0.16;
	vec3 at = o + f * v * max(now - INSTANCE_CUSTOM.z, 0.0); VERTEX = at + q; tone_ = pow(COLOR.rgb, vec3(2.2)); a_ = 1.0 - exp(-max(length((VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz) - 14.0, 0.0) * 0.006);
}
void fragment() { ALBEDO = albedo_of(tone_ * (1.0 - a_)); EMISSION = albedo_of(air * a_); ROUGHNESS = 0.9; SPECULAR = 0.2; }
"""
var _folk: ShaderMaterial
func _people() -> void:
	var k := RoomKit.new(); var uv := PackedVector2Array(); var done := func(limb: float, top: float) -> void:   # (whose those last corners are: the trunk's, or a limb's from its joint at 'top' down)
		for i in range(uv.size(), k.vs.size()): uv.push_back(Vector2(limb, 0.0 if limb == 0.0 else clampf((top - k.vs[i].y) / 0.8, 0.0, 1.0)))
	var flat := Transform3D(Basis.from_scale(Vector3(1.0, 1.0, 0.68)), Vector3.ZERO); var hide := Color(1.0, 0.80, 0.64)
	k.set_xf(flat); k.lathe(Vector3.ZERO, PackedVector2Array([Vector2(0.24, 0.50), Vector2(0.21, 0.74), Vector2(0.17, 0.98), Vector2(0.19, 1.18), Vector2(0.215, 1.34), Vector2(0.17, 1.43), Vector2(0.06, 1.48)]), Color.WHITE, 10); k.lathe(Vector3.ZERO, PackedVector2Array([Vector2(0.182, 0.95), Vector2(0.186, 1.02)]), Color(0.35, 0.28, 0.22), 10); k.set_xf(Transform3D.IDENTITY)
	k.cyl(Vector3(0, 1.45, 0), 0.055, 0.05, 0.08, hide, 7, false); k.ball(Vector3(0, 1.605, 0.01), Vector3(0.098, 0.125, 0.112), hide, 9, 7); k.ball(Vector3(0, 1.635, -0.015), Vector3(0.108, 0.120, 0.118), Color(0.34, 0.25, 0.19), 9, 6); done.call(0.0, 0.0)
	for s in [-1.0, 1.0]:
		k.tube(PackedVector3Array([Vector3(s * 0.10, 0.84, 0), Vector3(s * 0.105, 0.46, 0.01), Vector3(s * 0.11, 0.07, -0.01)]), 0.068, Color(0.42, 0.36, 0.32), 7, true); k.ball(Vector3(s * 0.11, 0.05, 0.05), Vector3(0.055, 0.05, 0.13), Color(0.26, 0.20, 0.16), 7, 5); done.call(1.5 + s * 0.5, 0.86)
		k.tube(PackedVector3Array([Vector3(s * 0.215, 1.37, 0), Vector3(s * 0.265, 1.10, 0.0), Vector3(s * 0.275, 0.86, 0.05)]), 0.050, Color(0.92, 0.88, 0.84), 7, true); k.ball(Vector3(s * 0.275, 0.80, 0.06), Vector3(0.042, 0.06, 0.045), hide, 7, 5); done.call(1.5 - s * 0.5, 1.40)
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = k.vs; A[Mesh.ARRAY_NORMAL] = k.ns; A[Mesh.ARRAY_COLOR] = k.cs; A[Mesh.ARRAY_TEX_UV] = uv; A[Mesh.ARRAY_INDEX] = k.idx; var am := ArrayMesh.new(); am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = am; mm.instance_count = 130; var cols := ["7d6554", "6a7079", "968a70", "77584f", "636a58", "a5957e", "6c6370", "b3a78f"]
	for i in 130:   # (away from the wall: down the street by the camera, or to the sides)
		var z := R.randf_range(-24.0, 22.0); var x := R.randf_range(-26.0, 26.0); var to := Vector3(-6.0 + R.randf_range(-3, 3), 0, 66.0) if R.randf() < 0.7 else Vector3(signf(x) * 60.0, 0, 30.0); var d := (to - Vector3(x, 0, z)).normalized(); var sp := R.randf_range(3.4, 6.0)
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, atan2(d.x, d.z) + R.randf_range(-0.15, 0.15)) * Basis.from_scale(Vector3.ONE * R.randf_range(0.85, 1.06)), Vector3(x, 0, z))); mm.set_instance_color(i, Color(cols[i % 8])); mm.set_instance_custom_data(i, Color(sp, R.randf(), 0.0, 0.0))
	_folk = ShaderMaterial.new(); _folk.shader = GiantFx.shader("folk", FOLK); _folk.set_shader_parameter("air", AIR); var mi := MultiMeshInstance3D.new(); mi.name = "People"; mi.multimesh = mm; mi.material_override = _folk; mi.custom_aabb = AABB(Vector3(-120, 0, -120), Vector3(240, 6, 260)); root.add_child(mi)

const BIRD := """
shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled, shadows_disabled, world_vertex_coords;
uniform float now = 0.0;
//ALBEDO
void vertex() { vec3 o = MODEL_MATRIX[3].xyz; vec3 q = VERTEX - o; float s = length(MODEL_MATRIX[0].xyz); q.y += abs(UV.x) * sin(now * (7.0 + INSTANCE_CUSTOM.y * 4.0) + INSTANCE_CUSTOM.x * 6.28) * 0.55 * s; vec3 f = normalize(MODEL_MATRIX[2].xyz); VERTEX = o + f * now * 9.0 + vec3(0.0, sin(now * 0.8 + INSTANCE_CUSTOM.x * 9.0) * 1.2, 0.0) + q; }
void fragment() { ALBEDO = albedo_of(vec3(0.030, 0.022, 0.022)); }
"""
var _bird: ShaderMaterial
func _birds() -> void:
	var vs := PackedVector3Array([Vector3(0, 0, 0.5), Vector3(0, 0, -0.4), Vector3(1.0, 0.1, -0.15), Vector3(0, 0, 0.5), Vector3(0, 0, -0.4), Vector3(-1.0, 0.1, -0.15)]); var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = vs; A[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2(1, 0), Vector2.ZERO, Vector2.ZERO, Vector2(-1, 0)]); var am := ArrayMesh.new(); am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = am; mm.instance_count = 44
	for i in 44: mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, 1.3 + R.randf_range(-0.25, 0.25)) * Basis.from_scale(Vector3.ONE * R.randf_range(0.6, 1.0)), Vector3(-70 + R.randfn() * 22, 40 + R.randfn() * 9, -46 + R.randfn() * 16))); mm.set_instance_custom_data(i, Color(R.randf(), R.randf(), 0, 0))
	_bird = ShaderMaterial.new(); _bird.shader = GiantFx.shader("bird", BIRD); var mi := MultiMeshInstance3D.new(); mi.name = "Birds"; mi.multimesh = mm; mi.material_override = _bird; mi.custom_aabb = AABB(Vector3(-200, 0, -200), Vector3(400, 120, 400)); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; root.add_child(mi)

const DOME := """
shader_type spatial;
render_mode unshaded, cull_front, depth_draw_never, fog_disabled, shadows_disabled;
uniform sampler2D sky : filter_linear, repeat_disable; uniform float glow = 0.0; uniform vec3 at_ = vec3(0.3, 0.5, -0.8); uniform float gain = 1.0;
varying vec3 way;
//ALBEDO
void vertex() { way = VERTEX; }
void fragment() {
	vec3 n = normalize(way); float az = degrees(atan(n.x, -n.z)); float el = degrees(asin(clamp(n.y, -1.0, 1.0))); float u = abs(az) > 110.0 ? sign(az) * (220.0 - abs(az)) : az; vec3 c = pow(texture(sky, vec2(u / 220.0 + 0.5, clamp((90.0 - el) / 98.0, 0.002, 0.998))).rgb, vec3(2.2)) * gain;
	float a = max(dot(n, normalize(at_)), 0.0); c *= 1.0 + glow * (2.6 * pow(a, 9.0) + 0.35); c += vec3(0.9, 0.62, 0.30) * glow * pow(a, 40.0) * 0.5;   // (lightning behind the clouds)
	ALBEDO = albedo_of(c);
}
"""
var dome: ShaderMaterial
func _dome() -> void:
	var s := SphereMesh.new(); s.radius = 420.0; s.height = 840.0; s.radial_segments = 48; s.rings = 24; dome = ShaderMaterial.new(); dome.shader = GiantFx.shader("dome", DOME); dome.set_shader_parameter("sky", Gfx.pic("res://art/giant/giant_sky.webp")); var mi := _put("Sky", s, dome, false); mi.position.y = -6.0; mi.rotation.y = -0.16

# ---------------- what happens to it ----------------
func _v(a: float, b: float) -> float: return R.randf_range(a, b)
func frame(dt: float) -> void:
	clock += dt; _folk.set_shader_parameter("now", clock); _bird.set_shader_parameter("now", clock); _smoke -= dt
	if _smoke <= 0.0:
		_smoke = 0.10; for f: Dictionary in fires: fx.clouds.add(f.at + Vector3(_v(-2, 2), 0.5, _v(-2, 2)), Vector3(_v(0.5, 3.0), _v(6.0, 10.0), _v(-1, 1)), _v(2.4, 3.6), 3.0, _v(9.0, 15.0), Color(0.34, 0.27, 0.24, 0.62), 0.5, 0.8, false, _v(0.9, 1.7))
func flash(k: float, at: Vector3) -> void: dome.set_shader_parameter("glow", k); dome.set_shader_parameter("at_", at)
## the wall gives way under his fist: its stones fly at you
func breach(at: Vector3, ring := true) -> void:
	whole_wall.visible = false; broken_wall.visible = true
	for i in 230:
		var p := Vector3(_v(GAP[0] + 1, GAP[1] - 1), _v(1.0, WALL_H + 1.0), WALL_Z + _v(-3.0, 0.5)); var o := p - at; var f := clampf(1.35 - o.length() / 24.0, 0.25, 1.2); var s := _v(0.5, 1.5) if i % 5 else _v(2.0, 3.8)
		(bits.stone as GiantFx.Bits).throw(Transform3D(Basis.from_euler(Vector3(_v(0, 6), _v(0, 6), _v(0, 6))) * Basis.from_scale(Vector3(s * _v(0.8, 1.5), s, s)), p), Vector3(o.x * 1.1 + _v(-9, 9), maxf(o.y, -2.0) * 0.9 + _v(6, 26), _v(10, 44)) * f, Color("8a7e70").darkened(_v(0.0, 0.32)))
	var smoke := Color(0.52, 0.42, 0.335, 0.88)   # (to both sides of him and low: he stays in sight over it)
	for q: Vector3 in [Vector3(-15, -6, 2), Vector3(-10, 2, 1), Vector3(-20, -10, 3), Vector3(13, -7, 2), Vector3(0, -15, 3)]: fx.dust(at + q, 9, 15.0, 13.5, smoke, 4.4, 0.7, Vector3(signf(q.x) * 0.35, 0.2, 0.7), 0.5 if q.x < -12.0 else 0.0)
	fx.dust(Vector3(at.x, 2.0, WALL_Z + 6.0), 18, 24.0, 17.0, Color(smoke, 0.80), 4.8, 0.3, Vector3(0, 0, 0.5)); fx.dust(Vector3(at.x - 13.0, 3.0, WALL_Z + 5.0), 6, 5.0, 8.0, Color(smoke, 0.80), 2.6, 0.7, Vector3(0, 0.6, 0.2), 1.9)   # (and something catches fire at its foot)
	for d: Vector3 in [Vector3(-26, 34, 6), Vector3(-11, 46, 4), Vector3(5, 50, 6), Vector3(19, 40, 5), Vector3(-36, 15, 9), Vector3(33, 20, 8)]: fx.jet(at + Vector3(0, 2, 2), d, 14, 5.2, Color(0.72, 0.63, 0.54, 0.66))
	fx.spark(at, 90, 46.0, 0.34, 1.0, Vector3(0, 0.25, 0.7)); if ring: fx.ring(at + Vector3(0, 0, 3), Vector3.BACK, 6.0, 38.0, 0.50, 0.52)
## what stands within r of a place is trodden flat
func crush(at: Vector3, r: float) -> int:
	var n := 0
	for h: Dictionary in houses:
		var o: Vector3 = h.at - at; o.y = 0.0
		if h.get("down", false) or o.length() > r: continue
		h.down = true; n += 1; (_mm[h.kind] as MultiMesh).set_instance_transform(h.i, Transform3D(Basis.from_scale(Vector3.ZERO), Vector3(0, -50, 0))); var c: Vector3 = h.at; var push := o.normalized()
		for i in 22: (bits.beam as GiantFx.Bits).throw(Transform3D(Basis.from_euler(Vector3(_v(0, 6), _v(0, 6), _v(0, 6))) * Basis.from_scale(Vector3(_v(0.2, 0.34), _v(0.2, 0.3), _v(1.6, 5.4))), c + Vector3(_v(-3, 3), _v(0.5, float(h.tall) * 0.8), _v(-3, 3))), push * _v(3, 15) + Vector3(_v(-6, 6), _v(3, 14), _v(-6, 6)), Color("4a3222").lightened(_v(0.0, 0.14)))
		for i in 46: (bits.tile as GiantFx.Bits).throw(Transform3D(Basis.from_euler(Vector3(_v(0, 6), _v(0, 6), _v(0, 6))) * Basis.from_scale(Vector3(_v(0.4, 1.3), 0.12, _v(0.4, 1.1))), c + Vector3(_v(-4, 4), _v(float(h.tall) * 0.4, h.tall), _v(-4, 4))), push * _v(4, 24) + Vector3(_v(-8, 8), _v(6, 24), _v(-8, 8)), Color("9d6c58").darkened(_v(0.0, 0.35)))
		for i in 12: (bits.stone as GiantFx.Bits).throw(Transform3D(Basis.from_euler(Vector3(_v(0, 6), _v(0, 6), _v(0, 6))) * Basis.from_scale(Vector3.ONE * _v(0.6, 1.9)), c + Vector3(_v(-3, 3), _v(0.5, 5), _v(-3, 3))), push * _v(2, 15) + Vector3(_v(-6, 6), _v(3, 15), _v(-6, 6)), Color("d2c4a8").darkened(_v(0.0, 0.3)))
	return n
func free_() -> void:
	if root != null: root.queue_free(); root = null
