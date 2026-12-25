class_name HeadPop
extends Node3D
## A zombie's head bursting as the shot that kills it strikes it (1.102.0, C-ㅂ-1, the owner's: "좀비를 헤드샷해서 죽이면
## 머리가 터지는 연출을 추가해"). What is left of the zombie, its torn neck and the blood out of it, is ZombieArt's
## (Rig.pop); this is what flies off and where it ends up:
## - the pieces: one mesh of twenty (six shards of the skull, green outside or with the hair still on, bone at their edges,
##   raw inside; the two eyes on their strings, the jaw with its teeth, three lumps of brain, the ears, tufts of hair, chips
##   of bone), one draw a burst. Where each goes is worked out once, as the head bursts (how it flies, where it comes down, its
##   one bounce, how it turns to lie flat at last); the shader flies them by the burst's age, nothing else done a frame.
## - the splats: blood thrown on the ground behind it, and on a wall close behind, running down it. Flat shapes, no picture.
## All of it on the zombie's own random numbers (Rig.rng): a fight goes as it would with none of it.

const N := 20            # the pieces
const G := 12.0          # their fall (m/s²)
const LIVE := 10         # bursts drawn at once (the oldest gives its place)
const LIFE := 5.2        # how long the pieces lie there before they are gone
const SPLATS := 22       # splats at once (the oldest gives its place)
const SPLAT_LIFE := 16.0
const SEEN := 55.0       # farther off than this from the camera: no pieces, no splats
const SCRAP := Color(0.45, 0.7, 0.12, 1.0)                                      # a zombie's green skin, in scraps
const ASHEN := Vector3(0.62, 0.25, 9.2); const ASHEN_SCRAP := Color(0.36, 0.33, 0.30, 1.0)   # ((다음 버전): stage 2-2's giant's, who are grey: what turns the pieces' green to it)

## where each piece is in the head as it bursts (the head's own frame, from its middle, metres at its drawn size), and how
## high its middle rests off the ground
const AT := [Vector3(-0.054, 0.025, 0.1), Vector3(0.054, 0.025, 0.1), Vector3(0.0, -0.1, 0.06),
	Vector3(0.0, 0.11, 0.09), Vector3(0.0, 0.12, -0.08), Vector3(-0.12, 0.05, 0.02), Vector3(0.12, 0.05, 0.02), Vector3(0.0, 0.0, -0.14), Vector3(0.03, -0.03, 0.12),
	Vector3(-0.03, 0.05, 0.0), Vector3(0.035, 0.04, 0.01), Vector3(0.0, 0.03, -0.04), Vector3(-0.145, -0.01, 0.0), Vector3(0.145, -0.01, 0.0),
	Vector3(-0.05, 0.17, 0.0), Vector3(0.05, 0.16, -0.05), Vector3(0.09, 0.09, 0.07), Vector3(-0.09, 0.09, -0.06), Vector3(0.07, -0.04, 0.09), Vector3(-0.06, -0.05, 0.09)]
const REST_H := [0.034, 0.034, 0.018, 0.03, 0.03, 0.026, 0.026, 0.03, 0.022, 0.026, 0.028, 0.022, 0.01, 0.01, 0.014, 0.014, 0.006, 0.006, 0.006, 0.006]
## how fast each is thrown out from the middle: the small ones farther
const FLING := [3.6, 3.9, 2.4, 3.2, 3.0, 3.4, 3.4, 2.8, 3.1, 1.7, 2.0, 1.5, 3.6, 3.6, 2.2, 2.4, 4.6, 4.4, 4.8, 5.0]

static var _mesh: ArrayMesh = null
static var _shader: Shader = null
static var _splat_shader: Shader = null
static var _floor_m: Array = []; static var _wall_m: Array = []

var bursts: Array = []   # [node, material, age, life, the pieces' flights (p0, v0), trail clock, rng]
var splats: Array = []   # [node, material, age (below 0: the blood still in the air), a wall's]
var count := 0           # heads burst since the stage began (the checks, the figures)

# =====================================================================================================================
# the pieces
# =====================================================================================================================
static func pieces_mesh() -> ArrayMesh:
	if _mesh == null:
		var k := ArtKit.new(); var rr := RandomNumberGenerator.new(); rr.seed = 77
		for i in N: _piece(k, i, rr)
		_mesh = k.mesh()
	return _mesh

## (paint: the colour, how wet, how rough, whose piece it is; its glow is how much of the zombie's own skin tint it takes)
static func _paint(k: ArtKit, i: int, c: Color, wet := 0.0, rough := 0.5, skin := 0.0) -> void: k.paint(c, wet, rough, i, 0, skin)

static func _piece(k: ArtKit, i: int, rr: RandomNumberGenerator) -> void:
	const RED := Color("8e1410"); const DARK := Color("4a0a08"); const BONE := Color("e8dfc0")
	var hs := ZombieArt.HS
	if i <= 1:   # an eye, white and bloodshot, on its string
		_paint(k, i, ZombieArt.C_EYE, 1.0, 0.08); k.ball(Vector3.ZERO, Vector3.ONE * ZombieArt.EYE_R * hs, 14, 10)
		var f := Vector3(0.35 if i == 0 else -0.5, 0.75, 0.55).normalized()   # (it lies looking up)
		k.toward(f * ZombieArt.EYE_R * hs * 0.93, -f); _paint(k, i, Color("171310"), 1.0, 0.1); k.ball(Vector3.ZERO, Vector3(0.0075, 0.0075, 0.0045), 10, 6); k.pop()
		_paint(k, i, RED, 1.0, 0.2)
		k.tube(ArtKit.spline([-f * 0.03, -f * 0.045 + Vector3(0.01, -0.012, 0.01), Vector3(-0.045, -0.028, -0.055), Vector3(-0.03, -0.03, -0.095)], 4), [0.008, 0.0075, 0.007, 0.007, 0.0065, 0.006, 0.006, 0.0055, 0.005, 0.0045, 0.004, 0.003, 0.002], 6)
	elif i == 2:   # the jaw: a horseshoe, green outside, its gums and teeth on top, the tongue lolling out
		var arc := PackedVector3Array()
		for j in 13: var a := PI * (0.02 + 0.96 * j / 12.0); arc.push_back(Vector3(cos(a) * 0.075, 0.0, -0.035 + sin(a) * 0.095))
		var rs: Array = []
		for j in 13: rs.push_back(0.021 - 0.006 * absf(j - 6.0) / 6.0)
		_paint(k, i, ZombieArt.C_SKIN, 0.2, 0.5, 1.0); k.tube(arc, rs, 8)
		var gum := PackedVector3Array()
		for p in arc: gum.push_back(p + Vector3(0, 0.014, 0))
		_paint(k, i, RED, 1.0, 0.2); k.tube(gum, 0.0115, 6)
		for j in [2, 3, 5, 6, 8, 9, 11]:
			_paint(k, i, ZombieArt.C_TOOTH, 0.4, 0.3); k.ball(arc[j] + Vector3(0, 0.03, 0), Vector3(0.0085, 0.013, 0.006), 6, 5)
		_paint(k, i, ZombieArt.C_TONGUE, 1.0, 0.18); k.at(Vector3(0.012, 0.012, 0.035), Vector3(0.1, 0.25, 0.1)); k.ball(Vector3.ZERO, Vector3(0.024, 0.009, 0.058), 10, 6); k.pop()
	elif i <= 8:   # a shard of the skull: the outside (skin, or the hair), the bone's broken edge, raw inside
		var hair := i in [3, 4, 7]; var m := 9; var R := 0.142; var th := 0.012; var al := PackedFloat32Array()
		for j in m: al.push_back(rr.randf_range(0.3, 0.62) * (1.0 if i != 8 else 0.8))
		var out: Array = []; var pt := func(a: float, j: int, r: float) -> Vector3:
			var ph := TAU * j / m; return Vector3(sin(a) * cos(ph) * r, cos(a) * r - R * 0.92, sin(a) * sin(ph) * r)
		for q: float in [0.02, 0.5, 1.0]:
			var row := PackedVector3Array()
			for j in m: row.push_back(pt.call(al[j] * q, j, R + (0.004 if hair else 0.0)))
			out.push_back(row)
		_paint(k, i, ZombieArt.C_HAIR if hair else ZombieArt.C_SKIN, 0.0, 0.65 if hair else 0.5, 0.0 if hair else 1.0); k.grid(out, true, true, [], PackedFloat32Array(), false, Vector3.UP)
		var e0: PackedVector3Array = out[2]; var e1 := PackedVector3Array(); var e2 := PackedVector3Array()
		for j in m: e1.push_back(pt.call(al[j] * 1.03, j, R - th * 0.4)); e2.push_back(pt.call(al[j] * 0.99, j, R - th))
		_paint(k, i, BONE, 0.3, 0.45); k.grid([e0, e1, e2], true, false)
		var ins: Array = [e2]
		for q: float in [0.55, 0.02]:
			var row := PackedVector3Array()
			for j in m: row.push_back(pt.call(al[j] * q, j, R - th - 0.004))
			ins.push_back(row)
		_paint(k, i, RED, 1.0, 0.18); k.grid(ins, true, true, [], PackedFloat32Array(), false, Vector3.DOWN)
		if hair:   # (tufts still on it)
			for t in 4:
				var a := rr.randf_range(0.05, 0.4); var ph := rr.randf() * TAU; var o := Vector3(sin(a) * cos(ph), cos(a), sin(a) * sin(ph)); var base := o * R - Vector3(0, R * 0.92, 0)
				var tip := base + (o + Vector3(rr.randf_range(-0.6, 0.6), 0.1, rr.randf_range(-0.6, 0.6))).normalized() * rr.randf_range(0.04, 0.075)
				_paint(k, i, ZombieArt.C_HAIR_LT, 0.0, 0.7); k.tube(PackedVector3Array([base, base.lerp(tip, 0.55), tip]), [0.019, 0.012, 0.001], 5)
	elif i <= 11:   # a lump of brain: folds, dark between them
		var r: Vector3 = [Vector3(0.045, 0.03, 0.038), Vector3(0.038, 0.032, 0.05), Vector3(0.032, 0.024, 0.034)][i - 9]; var nu := 16; var nv := 10; var rows: Array = []; var f0 := rr.randf() * TAU
		var fold := func(th: float, ph: float) -> float: return sin(ph * 4.0 + 2.2 * sin(th * 3.0 + f0) + f0) * sin(th * 5.0 + 1.6 * sin(ph * 2.0 - f0))
		var base := k.vs.size()
		for a in nv + 1:
			var th := PI * a / nv; var row := PackedVector3Array()
			for b in nu:
				var ph := TAU * b / nu; var w: float = fold.call(th, ph)
				row.push_back(Vector3(sin(th) * cos(ph), cos(th), sin(th) * sin(ph)) * r * (1.0 + 0.13 * w))
			rows.push_back(row)
		_paint(k, i, Color("d98d90"), 1.0, 0.16); k.grid(rows, true, true)
		for a in nv + 1:
			for b in nu:
				var w: float = fold.call(PI * a / nv, TAU * b / nu); var c := DARK.lerp(Color("e2a0a2"), clampf(0.5 + 0.9 * w + 0.25, 0.0, 1.0)); c.a = 0.0; k.cs[base + a * nu + b] = c
	elif i <= 13:   # an ear
		_paint(k, i, ZombieArt.C_SKIN, 0.0, 0.5, 1.0); k.ball(Vector3.ZERO, Vector3(0.037, 0.011, 0.05), 12, 8)
		_paint(k, i, ZombieArt.C_EAR_IN, 0.0, 0.55, 1.0); k.ball(Vector3(0.002, 0.007, 0.002), Vector3(0.022, 0.0075, 0.032), 10, 6)
		_paint(k, i, RED, 1.0, 0.2); k.ball(Vector3(-0.033 if i == 12 else 0.033, 0.0, 0.0), Vector3(0.011, 0.01, 0.026), 7, 5)
	elif i <= 15:   # a tuft of hair on a scrap of its scalp
		_paint(k, i, RED, 1.0, 0.2); k.ball(Vector3.ZERO, Vector3(0.026, 0.008, 0.022), 8, 5)
		for t in 5:
			var a := TAU * t / 5.0 + rr.randf() * 0.8; var tip := Vector3(cos(a) * rr.randf_range(0.03, 0.06), rr.randf_range(0.015, 0.045), sin(a) * rr.randf_range(0.03, 0.06))
			_paint(k, i, ZombieArt.C_HAIR if t % 2 == 0 else ZombieArt.C_HAIR_LT, 0.0, 0.7); k.tube(PackedVector3Array([Vector3(0, 0.003, 0), tip * 0.55 + Vector3(0, 0.008, 0), tip]), [0.015, 0.01, 0.001], 5)
	else:   # a chip of bone
		var pts := PackedVector2Array(); var m2 := 5
		for j in m2: var a := TAU * j / m2; var rad := rr.randf_range(0.009, 0.022); pts.push_back(Vector2(cos(a) * rad, sin(a) * rad))
		_paint(k, i, BONE, 0.3, 0.45); k.at(Vector3(0, -0.003, 0), Vector3(-PI / 2, 0, 0)); k.extrude(pts, 0.007); k.pop()

static func shader() -> Shader:
	if _shader == null: _shader = Shader.new(); _shader.code = PIECE_SHADER % [", shadows_disabled" if Gfx.fplus else "", Gfx.ALBEDO_GLSL]
	return _shader

const PIECE_SHADER := """
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx, fog_disabled%s;
stencil_mode write, compare_always, 2;   // (as the zombie: it takes no moon shadow)
uniform vec4 p0[20];   // each piece: where it starts, and how old the burst is when it comes down
uniform vec4 v0[20];   // ...how fast it is thrown, and its turn about the upright as it lies
uniform vec4 w0[20];   // ...what it tumbles about, and how many whole turns (so that it lies flat at the end)
uniform vec4 h0[20];   // ...its bounce: how fast, and how long it takes
uniform float age = 0.0;
uniform float life = 5.0;
uniform float size = 1.0;
uniform vec3 skin_tint = vec3(1.0);
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
varying vec3 rp;
varying flat float own;
%s
const float G = 12.0;
vec3 lin(vec3 s) { return mix(s / 12.92, pow((s + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), s)); }
vec3 turn(vec3 v, vec3 a, float g) { float c = cos(g); return v * c + cross(a, v) * sin(g) + a * dot(a, v) * (1.0 - c); }
void vertex() {
	int i = int(UV2.x + 0.5); own = UV2.x; rp = VERTEX;
	vec4 p = p0[i]; vec4 v = v0[i]; vec4 w = w0[i]; vec4 h = h0[i];
	float t = min(age, p.w);
	vec3 at = p.xyz + v.xyz * t; at.y -= 0.5 * G * t * t;
	float u = clamp(age - p.w, 0.0, h.w);
	at += h.xyz * u; at.y -= 0.5 * G * u * u;
	float k = clamp(age / max(p.w + h.w, 0.01), 0.0, 1.0);
	float g = 6.2831853 * w.w * (1.0 - pow(1.0 - k, 1.6));
	float s = size * (1.0 - smoothstep(life - 0.5, life, age));
	vec3 up = vec3(0.0, 1.0, 0.0);
	VERTEX = at + turn(turn(VERTEX * s, up, v.w), w.xyz, g);
	NORMAL = turn(turn(NORMAL, up, v.w), w.xyz, g);
}
void fragment() {
	vec3 base = lin(COLOR.rgb) * mix(vec3(1.0), skin_tint, COLOR.a);
	vec4 a = texture(noise_tex, rp.xz * 5.0 + own * 0.37); vec4 b = texture(noise_tex, rp.xy * 7.0 + own * 0.53);
	float n = (a.b + b.b) * 0.5; float wt = UV.x; float rough = UV.y;
	base *= 1.0 + (a.g - 0.5) * 0.3;
	float blood = smoothstep(0.47, 0.6, n + (a.r - 0.5) * 0.12) * (1.0 - 0.55 * wt);   // splashed with it
	base = mix(base, vec3(0.13, 0.005, 0.003), blood * 0.9); rough = mix(rough, 0.14, blood); wt = max(wt, blood);
	float nv = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	ALBEDO = albedo_of(base); ROUGHNESS = rough; SPECULAR = 0.35 + 0.25 * wt;
	EMISSION = albedo_of(vec3(0.01, 0.016, 0.028) * pow(1.0 - nv, 4.0));   // (the zombie's faint cold rim)
}
"""

# =====================================================================================================================
# the splats
# =====================================================================================================================
## a splat lying in its own plane (up +y), thrown toward +z: a blot with fingers and the drops flung past it; on a wall
## (+z down it) with trickles that run down from it. UV2: how far down a trickle a corner is, and where the trickle begins
static func _splat(seed_n: int, wall: bool) -> ArrayMesh:
	var rr := RandomNumberGenerator.new(); rr.seed = seed_n
	var vs := PackedVector3Array(); var uv2 := PackedVector2Array(); var idx := PackedInt32Array()
	var fan := func(c: Vector2, pts: PackedVector2Array) -> void:
		var o := vs.size(); vs.push_back(Vector3(c.x, 0.0, c.y)); uv2.push_back(Vector2.ZERO)
		for p in pts: vs.push_back(Vector3(p.x, 0.0, p.y)); uv2.push_back(Vector2.ZERO)
		for j in pts.size(): idx.append_array([o, o + 1 + j, o + 1 + (j + 1) % pts.size()])   # (Godot: clockwise seen from above)
	var m := 64; var pts := PackedVector2Array(); var p1 := rr.randf() * TAU; var p2 := rr.randf() * TAU; var p3 := rr.randf() * TAU
	for j in m:   # (the pool in the middle: lobed, longer the way it was thrown)
		var a := TAU * j / m; var fwd := maxf(0.0, sin(a))
		var r := 0.15 * (1.0 + 0.13 * sin(a * 3.0 + p1) + 0.1 * sin(a * 5.0 + p2) + 0.07 * sin(a * 9.0 + p3)) * (1.0 + 0.35 * fwd * fwd)
		pts.push_back(Vector2(cos(a) * r, sin(a) * r))
	fan.call(Vector2.ZERO, pts)
	for i in 11:   # (tongues out of it, thin, each with a round drop at its end)
		var a := rr.randf() * TAU
		if sin(a) < 0.0 and rr.randf() < 0.5: a = -a
		var c := Vector2(cos(a), sin(a)); var q := Vector2(-c.y, c.x); var far := rr.randf_range(0.2, 0.3) * (1.0 + 0.6 * maxf(0.0, sin(a))); var end := rr.randf_range(0.01, 0.022); var tp := PackedVector2Array()
		var w0 := rr.randf_range(0.02, 0.034); var w1 := end * rr.randf_range(0.3, 0.6)
		tp.append_array([c * 0.09 - q * w0, c * 0.17 - q * w0 * 0.6, c * lerpf(0.17, far, 0.6) - q * w1])
		for k in 7: var b := -PI * 0.75 + PI * 1.5 * k / 6.0; tp.push_back(c * far + c * cos(b) * end * 1.25 + q * sin(b) * end)
		tp.append_array([c * lerpf(0.17, far, 0.6) + q * w1, c * 0.17 + q * w0 * 0.6, c * 0.09 + q * w0])
		fan.call(c * lerpf(0.17, far, 0.6), tp)
	for i in 24:   # the drops: long ones, pointing the way they flew, more of them and farther on the far side
		var a := rr.randf() * TAU
		if sin(a) < 0.0 and rr.randf() < 0.6: a = -a
		var far := rr.randf_range(0.25, 0.42) * (1.0 + 0.8 * maxf(0.0, sin(a))); var sz := rr.randf_range(0.006, 0.021) * (1.25 - far); var c := Vector2(cos(a), sin(a)); var q := Vector2(-c.y, c.x); var dp := PackedVector2Array()
		for j in 8: var b := TAU * j / 8.0; dp.push_back(c * far + c * cos(b) * sz * 1.9 + q * sin(b) * sz)
		fan.call(c * far, dp)
	if wall:
		for i in 5:
			var x := rr.randf_range(-0.14, 0.14); var z0 := rr.randf_range(0.02, 0.1); var ln := rr.randf_range(0.22, 0.62); var w := rr.randf_range(0.006, 0.012); var o := vs.size(); var steps := 7
			for s in steps + 1:
				var t := float(s) / steps; var ww := w * (1.0 - 0.35 * t) * (1.5 if s == steps - 1 else 1.0) * (0.2 if s == steps else 1.0); var xx := x + sin(t * 5.0 + i) * 0.006
				for side: float in [-1.0, 1.0]: vs.push_back(Vector3(xx + side * ww, 0.0, z0 + ln * t)); uv2.push_back(Vector2(t, z0))
				if s > 0: var b2 := o + s * 2; idx.append_array([b2 - 2, b2 - 1, b2 + 1, b2 - 2, b2 + 1, b2])
	var ns := PackedVector3Array(); ns.resize(vs.size()); ns.fill(Vector3.UP)
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = vs; arr[Mesh.ARRAY_NORMAL] = ns; arr[Mesh.ARRAY_TEX_UV2] = uv2; arr[Mesh.ARRAY_INDEX] = idx
	var out := ArrayMesh.new(); out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); return out

static func splat_meshes(wall: bool) -> Array:
	if _floor_m.is_empty():
		for i in 4: _floor_m.push_back(_splat(301 + i, false))
		for i in 3: _wall_m.push_back(_splat(331 + i, true))
	return _wall_m if wall else _floor_m

static func splat_shader() -> Shader:
	if _splat_shader == null: _splat_shader = Shader.new(); _splat_shader.code = SPLAT_SHADER % Gfx.ALBEDO_GLSL
	return _splat_shader

const SPLAT_SHADER := """
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx, fog_disabled;
uniform float grow = 0.0;    // spreading as it lands
uniform float run = 0.0;     // its trickles, how far down
uniform float dry = 0.0;
%s
void vertex() {
	VERTEX.xz *= grow;
	if (UV2.x > 0.0 || UV2.y > 0.0) VERTEX.z = mix(UV2.y * grow, VERTEX.z, run);
}
void fragment() {
	ALBEDO = albedo_of(mix(vec3(0.105, 0.004, 0.003), vec3(0.042, 0.003, 0.002), dry));
	ROUGHNESS = mix(0.1, 0.6, dry); SPECULAR = mix(0.24, 0.08, smoothstep(0.0, 0.3, dry));   // (any glossier, or duller with the same gloss, and one between you and the campfire shone pale all over, seen low)
}
"""

# =====================================================================================================================
# a head bursting
# =====================================================================================================================
## the meshes and the shaders made ready as a stage with zombies begins, not at the first shot to a head: the first of each drawn a
## few frames too small to see (Fx.unseen), once within every lamp's reach and once where none reaches, as the rhinos' are (RhinoArt.warm)
func warm(fx) -> void:
	_slot().visible = false; _splat_slot(false).visible = false; var l: Array = []
	for lit: bool in [true, false]:
		for q: Array in [[pieces_mesh(), bursts.back()[1]], [splat_meshes(false)[0], splats.back()[1]]]:
			var m := MeshInstance3D.new(); m.mesh = q[0]; m.material_override = q[1]; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.scale = Vector3.ONE * 0.001
			if lit: m.extra_cull_margin = 16384.0
			else: m.position.y = -600.0; RenderingServer.instance_set_ignore_culling(m.get_instance(), true)
			l.push_back(m)
	fx.unseen(l)

## hc: the middle of the head in the world; hb: how it is turned; sc: its size; dir: the shot's way; tint: the zombie's skin;
## rng: the zombie's own numbers; fx: the blood's pool; from: what it leaves behind is not drawn farther off than SEEN from here
func burst(hc: Vector3, hb: Basis, sc: float, dir: Vector3, tint: Vector3, rng: RandomNumberGenerator, fx, from := Vector3.INF, scrap := SCRAP) -> void:
	count += 1
	blood(hc, sc, dir, rng, fx, scrap)
	if from.is_finite() and from.distance_to(hc) > SEEN: return
	var p := PackedVector4Array(); var v := PackedVector4Array(); var w := PackedVector4Array(); var h := PackedVector4Array(); p.resize(N); v.resize(N); w.resize(N); h.resize(N)
	var walls: Array = []   # the walls about it, as planes: [the way out of it, how far the head is from it]
	for k in 8:
		if Phys.raycast_static(hc, Vector3(cos(k * TAU / 8.0), 0.0, sin(k * TAU / 8.0)), 6.0) and absf(Phys.rh_n.y) < 0.5:
			var n := Vector2(Phys.rh_n.x, Phys.rh_n.z).normalized(); walls.push_back([n, -Vector2(cos(k * TAU / 8.0), sin(k * TAU / 8.0)).dot(n) * Phys.rh_t])
	var last := 0.0
	for i in N:
		var o: Vector3 = hb * ((AT[i] as Vector3) * sc); var s := hc + o; var f := float(FLING[i]) * rng.randf_range(0.65, 1.25)
		var vel := o.normalized() * f + dir * rng.randf_range(0.6, 2.8) + Vector3(rng.randf_range(-0.7, 0.7), rng.randf_range(0.5, 2.5), rng.randf_range(-0.7, 0.7))
		var rest: float = REST_H[i] * sc; var back := rng.randf_range(0.2, 0.34); var g := Phys.ground_at(s.x, s.y, s.z, 0.03) + rest; var t1 := 0.0; var hop := 0.0; var vy := 0.0
		for pass_ in 2:   # (twice: where it comes down can be higher or lower than where it started)
			t1 = _fall(vel.y, s.y - g); vy = absf(vel.y - G * t1) * back; hop = 2.0 * vy / G
			for q: Array in walls:   # (not through a wall: slower, to come to rest short of it)
				var into := -Vector2(o.x + vel.x * (t1 + 0.34 * hop), o.z + vel.z * (t1 + 0.34 * hop)).dot(q[0]); var room := maxf(0.03, float(q[1]) - 0.1 * sc)
				if into > room: var cut := room / into; vel.x *= cut; vel.z *= cut
			g = Phys.ground_at(s.x + vel.x * t1, s.y + 0.1, s.z + vel.z * t1, 0.03) + rest
		p[i] = Vector4(s.x, s.y, s.z, t1); v[i] = Vector4(vel.x, vel.y, vel.z, rng.randf() * TAU)
		var ax := Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.6, 0.6), rng.randf_range(-1, 1)); ax = ax.normalized() if ax.length() > 0.1 else Vector3.RIGHT
		w[i] = Vector4(ax.x, ax.y, ax.z, 1.0 + rng.randi() % 3)
		h[i] = Vector4(vel.x * 0.34, vy, vel.z * 0.34, hop); last = maxf(last, t1 + hop)
	var mi := _slot(); var b: Array = bursts.back(); var mat: ShaderMaterial = b[1]
	b[2] = 0.0; b[3] = LIFE + last; b[4] = p; b[5] = v; b[6] = 0.0; b[7] = rng
	mat.set_shader_parameter("p0", p); mat.set_shader_parameter("v0", v); mat.set_shader_parameter("w0", w); mat.set_shader_parameter("h0", h)
	mat.set_shader_parameter("age", 0.0); mat.set_shader_parameter("life", b[3]); mat.set_shader_parameter("size", sc); mat.set_shader_parameter("skin_tint", tint)
	mi.custom_aabb = AABB(hc - Vector3(9, 9, 9), Vector3(18, 18, 18)); mi.visible = true
	_throw_splats(hc, sc, dir, rng)

## when something thrown up at vy comes down to d below where it started
static func _fall(vy: float, d: float) -> float: return (vy + sqrt(maxf(0.0, vy * vy + 2.0 * G * maxf(0.0, d)))) / G

## the blood of it: a red mist that hangs a moment, strings of drops flung out every way (each string's drops along one line, the
## faster ahead), heavy gouts the way the shot went, green scraps
func blood(hc: Vector3, sc: float, dir: Vector3, rng: RandomNumberGenerator, fx, scrap := SCRAP) -> void:
	if fx == null: return
	for i in 7:
		var o := Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.7, 1), rng.randf_range(-1, 1)) * 0.1 * sc
		fx.gore(hc + o, o * 7.0 + dir * rng.randf_range(0.3, 1.3), rng.randf_range(0.3, 0.6), 0.2 * sc, rng.randf_range(0.55, 0.95) * sc, Color(0.44, 0.022, 0.014, 0.5), 0.6, 3.6)
	for i in 13:
		var d := (Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.35, 1.25), rng.randf_range(-1, 1)).normalized() + dir * 0.35).normalized(); var top := rng.randf_range(3.2, 6.2); var life := rng.randf_range(0.45, 0.8)
		for j in 4: fx.gore(hc + d * 0.06 * sc, d * top * (1.0 - 0.17 * j) * (0.8 + 0.2 * sc), life, (0.03 + 0.012 * j) * sc, 0.012, Color(0.33, 0.012, 0.008, 0.97), 9.8, 0.7)
	for i in 10:
		fx.gore(hc, dir * rng.randf_range(1.0, 4.4) + Vector3(rng.randf_range(-1.3, 1.3), rng.randf_range(0.3, 2.4), rng.randf_range(-1.3, 1.3)), rng.randf_range(0.6, 1.0), rng.randf_range(0.06, 0.1) * sc, 0.02, Color(0.27, 0.01, 0.007, 0.97), 9.8, 0.5)
	for i in 6:
		fx.gore(hc, Vector3(rng.randf_range(-2.6, 2.6), rng.randf_range(0.8, 3.6), rng.randf_range(-2.6, 2.6)), rng.randf_range(0.6, 1.0), rng.randf_range(0.035, 0.06) * sc, 0.02, scrap if i % 2 == 0 else Color(0.8, 0.5, 0.48, 1.0), 9.0, 0.9)

## where the spray lands: on the ground beyond it, and on a wall within reach behind it (the blood takes a moment to get there)
func _throw_splats(hc: Vector3, sc: float, dir: Vector3, rng: RandomNumberGenerator) -> void:
	var hd := Vector3(dir.x, 0.0, dir.z)
	if hd.length() < 0.05: hd = Vector3(0, 0, 1)
	hd = hd.normalized(); var reach := rng.randf_range(0.8, 1.7) * (0.7 + 0.3 * sc)
	var fly := (hd + Vector3(0, minf(0.0, dir.y) - 0.04, 0)).normalized()
	if Phys.raycast_static(hc, fly, 3.4) and absf(Phys.rh_n.y) < 0.5:
		var n := Phys.rh_n; var t := Phys.rh_t; var at := hc + fly * t + n * 0.014; var down := (Vector3.DOWN - n * Vector3.DOWN.dot(n)).normalized()
		_put(at, Basis(n.cross(down), n, down), rng.randf_range(0.85, 1.25) * sc * (1.0 - 0.1 * t), t / 14.0, true, rng)
		reach = minf(reach, maxf(0.15, t - 0.35))
	var g := hc + hd * reach; var y := Phys.ground_at(g.x, hc.y, g.z, 0.05)
	if hc.y - y > 6.0: return
	_put(Vector3(g.x, y + 0.016, g.z), Basis(Vector3(hd.z, 0.0, -hd.x), Vector3.UP, hd), rng.randf_range(1.0, 1.5) * sc, 0.16 + 0.1 * reach, false, rng)

func _put(at: Vector3, bas: Basis, s: float, wait: float, wall: bool, rng: RandomNumberGenerator) -> void:
	var mi := _splat_slot(wall); var a: Array = splats.back(); var ms := splat_meshes(wall)
	mi.mesh = ms[rng.randi() % ms.size()]; mi.global_transform = Transform3D(bas * Basis.from_scale(Vector3(s * (1.0 if wall or rng.randf() < 0.5 else -1.0), 1.0, s)), at); a[2] = -wait; mi.visible = false
	for q in ["grow", "run", "dry"]: (a[1] as ShaderMaterial).set_shader_parameter(q, 0.0)

## a burst's node: one that lies unused, or a new one, or (LIVE of them flying) the oldest; the last of the list then
func _slot() -> MeshInstance3D:
	var i := bursts.find_custom(func(b) -> bool: return not (b[0] as MeshInstance3D).visible)
	if i < 0 and bursts.size() >= LIVE: i = 0
	if i >= 0: var b: Array = bursts[i]; bursts.remove_at(i); bursts.push_back(b); return b[0]
	var mi := MeshInstance3D.new(); mi.name = "HeadBits"; mi.mesh = pieces_mesh(); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := ShaderMaterial.new(); mat.shader = shader(); mat.set_shader_parameter("noise_tex", RaceArt.noise_tex()); mi.material_override = mat; add_child(mi)
	bursts.push_back([mi, mat, 0.0, LIFE, PackedVector4Array(), PackedVector4Array(), 0.0, null]); return mi

## a splat's node, as a burst's (one still waiting for its blood to land is not unused: its age is below 0)
func _splat_slot(wall: bool) -> MeshInstance3D:
	var i := splats.find_custom(func(a) -> bool: return not (a[0] as MeshInstance3D).visible and float(a[2]) > 0.0)
	if i < 0 and splats.size() >= SPLATS: i = 0
	if i >= 0: var a: Array = splats[i]; splats.remove_at(i); splats.push_back(a); a[3] = wall; return a[0]
	var mi := MeshInstance3D.new(); mi.name = "Splat"; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := ShaderMaterial.new(); mat.shader = splat_shader(); mi.material_override = mat; add_child(mi)
	splats.push_back([mi, mat, 1.0, wall]); return mi

## how many are drawn now: [bursts, splats]
func live() -> Array: return [bursts.filter(func(b): return (b[0] as MeshInstance3D).visible).size(), splats.filter(func(a): return (a[0] as MeshInstance3D).visible).size()]

## where a piece is, dt after its burst (as the shader works it out: for its trail of blood, and the checks)
static func piece_at(p: Vector4, v: Vector4, age: float) -> Vector3:
	var t := minf(age, p.w); return Vector3(p.x + v.x * t, p.y + v.y * t - 0.5 * G * t * t, p.z + v.z * t)

func step(dt: float, fx) -> void:
	for b in bursts:
		var mi: MeshInstance3D = b[0]
		if not mi.visible: continue
		b[2] += dt
		if b[2] >= b[3]: mi.visible = false; continue
		(b[1] as ShaderMaterial).set_shader_parameter("age", b[2])
		if b[2] < 0.6 and fx != null:   # drops off the pieces as they fly
			b[6] += dt
			if b[6] >= 0.035:
				b[6] = 0.0; var rng: RandomNumberGenerator = b[7]
				for k in 3:
					var i := rng.randi() % 9; var p: Vector4 = b[4][i]
					if b[2] < p.w: fx.gore(piece_at(p, b[5][i], b[2]), Vector3(rng.randf_range(-0.3, 0.3), 0.0, rng.randf_range(-0.3, 0.3)), 0.45, 0.034, 0.01, Color(0.33, 0.012, 0.008, 0.95), 9.8, 0.4)
	for a in splats:
		var mi2: MeshInstance3D = a[0]; var was: float = a[2]
		if was > 0.0 and not mi2.visible: continue
		a[2] = was + dt; var t: float = a[2]
		if t <= 0.0: continue
		mi2.visible = true
		if t >= SPLAT_LIFE: mi2.visible = false; continue
		var mat: ShaderMaterial = a[1]
		if t < 0.4 or t > SPLAT_LIFE - 1.2: mat.set_shader_parameter("grow", (0.35 + 0.65 * smoothstep(0.0, 0.13, t)) * (1.0 - smoothstep(SPLAT_LIFE - 1.1, SPLAT_LIFE, t)))
		if a[3] and t < 3.6: var r := clampf(t / 3.4, 0.0, 1.0); mat.set_shader_parameter("run", 1.0 - (1.0 - r) * (1.0 - r))
		mat.set_shader_parameter("dry", smoothstep(3.0, 11.0, t))

func clear() -> void:
	count = 0
	for b in bursts: (b[0] as MeshInstance3D).visible = false
	for a in splats: (a[0] as MeshInstance3D).visible = false; a[2] = 1.0
