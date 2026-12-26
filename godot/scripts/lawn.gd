class_name Lawn
extends Node3D
## The short grass at 최고 (1.106.0, the owner's, C-23: "최고그래픽은 화질과 그래픽을 사양상관없이 최고로 하는것에 신경쓰고"):
## blade by blade, round you as far as 64 m, in the ground's own colour, so that nothing shows where it ends. The ground
## under it stays as it was, a flat picture, and is all there is at every other level and on the web.
##
## Three layers of tufts, thick at your feet and thin far off. None of them moves: the shader lays the same square of tufts
## over and over, round the camera, so that the processor has nothing to do as you walk.
## Where grass grows, how tall, and what colour the ground is there, one small picture of the stage tells (its Plot),
## painted from what the stage said about its ground while it was built.
##
## It never hides anything (the levels must play alike): a blade is drawn at the depth of the ground behind it, so what
## stands, lies or is marked on the ground is seen through it, a warning ring as well as a dropped magazine. It takes
## the moon's and the lamps' light and shadows as the ground does, casts none, and is left out of the occlusion.

## what a stage says of its ground: the area, the colour and how tall the grass is (0 none, 1 the stage's full), first all
## over and then piece by piece, in the order it was laid. Nothing is painted till the grass is wanted
class Plot extends RefCounted:
	var x0 := 0.0; var z0 := 0.0; var x1 := 0.0; var z1 := 0.0
	var base := Color.WHITE; var grows := 1.0
	var tall := 0.2                        # metres, where it grows full
	var foot := 0.55; var tip := 1.35      # how dark the ground's colour is at a blade's foot, how light at its tip
	var straw := Color(0, 0, 0, 0)         # a second colour some of its blades lean to, and how far
	var tex: Texture2D = null; var rep := Vector2.ZERO; var off := Vector2.ZERO   # the ground's own picture (for its colour), if it has one: how often a metre, and where it starts
	var level := 0.0                       # the height of the ground it grows on
	var sun := Vector3.UP; var through := 0.0   # toward the sun, and how brightly it shines through the blades (0: at night)
	var ops: Array = []
	func _init(a: float, b: float, c: float, d: float, col: Color, full := 1.0) -> void:
		x0 = a; z0 = b; x1 = c; z1 = d; base = col; grows = full
	func quad(q: PackedVector2Array, col: Color, full := 0.0) -> Plot:
		ops.push_back([q, Color(col, full)]); return self
	func rect(a: float, b: float, c: float, d: float, col: Color, full := 0.0) -> Plot:
		ops.push_back([PackedVector2Array([Vector2(a, b), Vector2(c, b), Vector2(c, d), Vector2(a, d)]), Color(col, full)]); return self
	func disc(x: float, z: float, r: float, col: Color, full := 0.0) -> Plot:
		ops.push_back([Vector3(x, z, r), Color(col, full)]); return self
	## a path from a to b, `w` wide
	func strip(a: Vector2, b: Vector2, w: float, col: Color, full := 0.0) -> Plot:
		var s := (b - a).normalized().orthogonal() * w * 0.5
		ops.push_back([PackedVector2Array([a - s, a + s, b + s, b - s]), Color(col, full)]); return self
	## the picture: the ground's colour as shown, and in alpha half of how tall the grass is there (it may be twice its full height)
	func image(px := 512) -> Image:
		var img := Image.create(px, px, false, Image.FORMAT_RGBA8); img.fill(Color(base, grows * 0.5)); var k := Vector2(px / (x1 - x0), px / (z1 - z0))
		for op: Array in ops:
			if op[0] is Vector3:
				var c := op[0] as Vector3; var r := c.z
				for y in range(maxi(0, int((c.y - r - z0) * k.y)), mini(px, int((c.y + r - z0) * k.y) + 1)):
					var dz := (y + 0.5) / k.y + z0 - c.y
					if absf(dz) < r: _row(img, y, c.x - sqrt(r * r - dz * dz), c.x + sqrt(r * r - dz * dz), k.x, op[1])
			else:
				var q := op[0] as PackedVector2Array; var lo := INF; var hi := -INF
				for p in q: lo = minf(lo, p.y); hi = maxf(hi, p.y)
				for y in range(maxi(0, int((lo - z0) * k.y)), mini(px, int((hi - z0) * k.y) + 1)):
					var z := clampf((y + 0.5) / k.y + z0, lo, hi); var a := INF; var b := -INF
					for i in q.size():
						var p := q[i]; var o := q[(i + 1) % q.size()]
						if (p.y - z) * (o.y - z) > 0.0: continue
						if is_equal_approx(p.y, o.y): a = minf(a, minf(p.x, o.x)); b = maxf(b, maxf(p.x, o.x))
						else: var x := lerpf(p.x, o.x, (z - p.y) / (o.y - p.y)); a = minf(a, x); b = maxf(b, x)
					if b > a: _row(img, y, a, b, k.x, op[1])
		return img
	func _row(img: Image, y: int, a: float, b: float, k: float, c: Color) -> void:
		var from := maxi(0, roundi((a - x0) * k)); var to := mini(img.get_width(), roundi((b - x0) * k))
		if to <= from: return
		if c.a >= 0.0: img.fill_rect(Rect2i(from, y, to - from, 1), Color(c, c.a * 0.5)); return
		for x in range(from, to): img.set_pixel(x, y, Color(c, img.get_pixel(x, y).a))   # (a full of -1: the colour alone)

## the layers of tufts, each a square laid over and over round you: how far it reaches (metres; the square is twice that), and how
## many tufts it has: 45 to a square metre at your feet, eight as far as 26 m, and one and a half to the end, where a blade stands
## before metres of ground
const LAYERS := [[10.0, 18000], [26.0, 21600], [64.0, 26000]]
const BLADES := 7       # ...of so many blades

var parts: Array[MultiMeshInstance3D] = []
var mats: Array[ShaderMaterial] = []

## (a blade's corner: VERTEX its place in the tuft, y from 0 at the foot to 1 at the tip; NORMAL the way across the blade, UV.x
## which side of it (0 at the tip), UV.y how far up; UV2.x the blade's own random number, INSTANCE_CUSTOM.x the tuft's)
const CODE := """
shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled, fog_disabled, skip_vertex_transform;
uniform sampler2D plot : filter_linear, repeat_disable;
uniform vec4 area;                       // x, z, and one over the width and the depth
uniform float level = 0.0;
uniform float reach = 21.0;
uniform float tall = 0.16; uniform float wide = 0.005;
uniform float foot = 0.55; uniform float tip = 1.35;   // how dark the ground's colour is at a blade's foot, how light at its tip
uniform vec4 straw = vec4(0.0);          // a second colour (as shown) some blades lean to, and how far
uniform vec3 sun = vec3(0.0, 1.0, 0.0); uniform float through = 0.0;   // (the low sun seen through the blades)
uniform sampler2D tex : filter_linear_mipmap, repeat_enable;
uniform vec4 rep = vec4(0.0);            // the ground's own picture: times a metre, and its start
varying vec3 col;
%s
vec3 lin(vec3 s) { return mix(s / 12.92, pow((s + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), s)); }
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void vertex() {
	vec3 e = CAMERA_POSITION_WORLD; vec2 o = MODEL_MATRIX[3].xz; float tile = reach * 2.0;
	vec2 cell = floor((e.xz - o) / tile + 0.5); vec2 p = o + cell * tile; float d = distance(p, e.xz);
	vec2 in01 = (p - area.xy) * area.zw; vec4 g = textureLod(plot, in01, 0.0);
	float r = INSTANCE_CUSTOM.x; float r2 = fract(r * 7.13 + hash(cell)); float r3 = fract(UV2.x + r2 * 3.7);
	// tall here and short there, a few metres across, and an uneven edge where it ends
	float drift = 0.5 + 0.5 * sin(p.x * 0.61 + 1.7 * sin(p.y * 0.23)) * sin(p.y * 0.53 + 1.3 * sin(p.x * 0.31));
	float edge = reach * (0.7 + 0.3 * r2);
	float k = g.a * 2.0 * (0.55 + 0.45 * drift) * (1.0 - smoothstep(edge * 0.75, edge, d));
	k *= step(0.0, min(min(in01.x, in01.y), min(1.0 - in01.x, 1.0 - in01.y)));
	float up = UV.y; float h = tall * k * (0.55 + 0.45 * r + 0.3 * r2); vec3 v = mat3(MODEL_MATRIX) * VERTEX; float full = smoothstep(0.02, 0.3, k);
	v.y *= h; v.xz *= full;
	// a blade is wider the farther off (there are fewer of them), and never less than a pixel of the picture
	float px = 2.0 * d / (PROJECTION_MATRIX[1][1] * VIEWPORT_SIZE.y);
	v.xz += (mat3(MODEL_MATRIX) * NORMAL).xz * UV.x * max(wide + 0.00055 * d, 0.5 * px) * full;
	float gust = sin(TIME * 1.35 + p.x * 0.27 + p.y * 0.19) * 0.6 + sin(TIME * 2.7 + p.x * 0.8 - p.y * 0.63 + r * 6.3) * 0.4;
	v.xz += vec2(0.8, 0.6) * (0.18 + 0.26 * gust) * up * up * h;
	vec3 at = vec3(p.x + v.x, level + v.y, p.y + v.z); vec3 w = at - e;
	vec3 c = rep.x > 0.0 ? lin(textureLod(tex, p * rep.xy + rep.zw, 3.0).rgb) : lin(g.rgb);
	c = mix(c, lin(straw.rgb), straw.a * smoothstep(0.25, 1.0, r3 * 0.6 + drift * 0.4)); c *= 0.8 + 0.4 * r3;
	col = mix(c * foot, c * tip, up) * (1.0 + through * up * pow(max(dot(normalize(w), sun), 0.0), 3.0));
	VERTEX = (VIEW_MATRIX * vec4(at, 1.0)).xyz; NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	// drawn at the depth of the ground behind it (a plane's is even over the screen, so its corners' will do for all of the
	// blade), but for an eighth of its own: what stands or lies on the ground is in front of it
	vec4 q = PROJECTION_MATRIX * vec4(VERTEX, 1.0);
	if (e.y > level + 0.1) {
		vec4 b = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(e + w * clamp((e.y - level) / max(-w.y, 0.001), 1.0, 4.0), 1.0));
		q.z = mix(b.z / b.w, q.z / q.w, %f) * q.w;
	}
	POSITION = q;
}
void fragment() {
	NORMAL = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	ALBEDO = albedo_of(col); ROUGHNESS = 1.0; METALLIC = 0.0;
}
"""
const OWN := 0.125      # how much of its own depth a blade keeps: at 24 cm it hides what is lower than 3 cm

static var _mesh: ArrayMesh = null
## one tuft: blades of two pieces and a tip, bent outward
static func tuft() -> ArrayMesh:
	if _mesh != null: return _mesh
	var R := RandomNumberGenerator.new(); R.seed = 1106; var vs := PackedVector3Array(); var ns := PackedVector3Array(); var uv := PackedVector2Array(); var u2 := PackedVector2Array(); var ix := PackedInt32Array()
	for i in BLADES:
		var a := i * TAU / BLADES + R.randf_range(-0.4, 0.4); var d := Vector3(cos(a), 0, sin(a)); var foot := d * R.randf_range(0.01, 0.12); var lean := R.randf_range(0.03, 0.13); var h := R.randf_range(0.55, 1.0); var own := Vector2(R.randf(), 0)
		var s := Vector3(-d.z, 0, d.x).rotated(Vector3.UP, R.randf_range(-0.9, 0.9)); var o := vs.size()
		for q: Vector2 in [Vector2(0.0, 1.0), Vector2(0.55, 0.8)]:
			var p := foot + d * lean * q.x * q.x + Vector3.UP * h * q.x
			for side: float in [-1.0, 1.0]: vs.push_back(p); ns.push_back(s); uv.push_back(Vector2(side * q.y, q.x)); u2.push_back(own)
		vs.push_back(foot + d * lean + Vector3.UP * h); ns.push_back(s); uv.push_back(Vector2(0, 1)); u2.push_back(own)
		ix.append_array([o, o + 1, o + 2, o + 2, o + 1, o + 3, o + 2, o + 3, o + 4])
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = vs; arr[Mesh.ARRAY_NORMAL] = ns; arr[Mesh.ARRAY_TEX_UV] = uv; arr[Mesh.ARRAY_TEX_UV2] = u2; arr[Mesh.ARRAY_INDEX] = ix
	_mesh = ArrayMesh.new(); _mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return _mesh

static var _squares: Array[MultiMesh] = []   # (made once for the game: the same for every stage)
## a layer's square of tufts, in rows and columns shaken well (so that there are neither bald spots nor clumps)
static func square(i: int) -> MultiMesh:
	while _squares.size() < LAYERS.size():
		var side: float = LAYERS[_squares.size()][0] * 2.0; var n: int = LAYERS[_squares.size()][1]
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = tuft(); mm.instance_count = n
		var R := RandomNumberGenerator.new(); R.seed = 7 + _squares.size(); var rows := ceili(sqrt(n)); var gap := side / rows; var buf := PackedFloat32Array(); buf.resize(n * 16)
		for t in n:
			var a := R.randf() * TAU; var c := cos(a); var w := sin(a); var j := t * 16
			buf[j] = c; buf[j + 2] = w; buf[j + 3] = (t % rows + R.randf()) * gap; buf[j + 5] = 1.0; buf[j + 8] = -w; buf[j + 10] = c; buf[j + 11] = (t / rows + R.randf()) * gap; buf[j + 12] = R.randf()
		mm.buffer = buf; _squares.push_back(mm)
	return _squares[i]

static func make(plot: Plot) -> Lawn:
	var L := Lawn.new(); L.name = "Lawn"; var pic := ImageTexture.create_from_image(plot.image())
	for i in LAYERS.size():
		var m := ShaderMaterial.new(); m.shader = Gfx.shader(CODE % [Gfx.ALBEDO_GLSL, OWN]); L.mats.push_back(m)
		var num := {"plot": pic, "area": Vector4(plot.x0, plot.z0, 1.0 / (plot.x1 - plot.x0), 1.0 / (plot.z1 - plot.z0)), "reach": LAYERS[i][0], "tall": plot.tall, "level": plot.level,
			"foot": plot.foot, "tip": plot.tip, "straw": Vector4(plot.straw.r, plot.straw.g, plot.straw.b, plot.straw.a), "sun": plot.sun, "through": plot.through}
		if plot.tex != null: num.tex = plot.tex; num.rep = Vector4(plot.rep.x, plot.rep.y, plot.off.x, plot.off.y)
		for k: String in num: m.set_shader_parameter(k, num[k])
		var mi := MultiMeshInstance3D.new(); mi.name = "Tufts%d" % i; mi.multimesh = square(i); mi.material_override = m; L.parts.push_back(mi)
		mi.layers = 1 << (Gfx.MAIN_ONLY - 1); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.custom_aabb = AABB(Vector3(-2000, -50, -2000), Vector3(4000, 100, 4000))   # (its corners are laid by the shader: always drawn)
		L.add_child(mi)
	return L
