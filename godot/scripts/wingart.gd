class_name WingArt
extends MeshInstance3D
## 악마의 날개 on the 주인공's back ((다음 버전), Wings, Hero.wear_wings): a bat's, as the demons' of stage 6 have them (RaceArt), but big
## enough to carry someone: near-black bones with a claw at the wrist, four long fingers, and a deep crimson membrane between
## them, its veins and its edge caught by the light. One mesh for the two (the left the right one mirrored in the shader) and
## seven bones to a wing (BODY .. the four fingers) moved by sums, as the hero is: spread and beating (pose: the arm goes down
## with the fingers wide and trailing, and comes up with them drawn in), or folded, the wrists up behind the shoulders and
## the fingers hanging (a gargoyle's). From behind you in a fight they are not drawn round the crosshair (hole): what you aim
## at is never behind a wing.
## Its own space is the hero's chest's: x right, y up, the back +z.

const ROOT := Vector3(0.105, 0.115, 0.115)   # where the right one grows, from the chest's own middle
# the right wing at rest, spread, from its root
const ELBOW := Vector3(0.27, 0.12, 0.1); const WRIST := Vector3(0.58, 0.18, 0.05)
const TIPS := [Vector3(1.3, 0.1, 0.0), Vector3(1.2, -0.3, 0.07), Vector3(0.88, -0.56, 0.1), Vector3(0.52, -0.6, 0.08)]
const HIP := Vector3(0.0, -0.4, 0.0)         # where the membrane's near edge ends, at the small of the back
# how far each is turned in the wing's own plane when it is folded (the whole turn, not one on top of another): the arm, the forearm, the fingers
const FOLD := [-1.25, 1.18, -1.42, -1.0, -0.6, -0.12]
const BODY := 0; const ARM := 1; const FORE := 2; const FINGER := 3
const NB := 7
const INK := Vector3(0.022, 0.016, 0.019); const SKIN := Vector3(0.082, 0.008, 0.015)

var mat: ShaderMaterial
var rows := PackedVector4Array()
var spread := 0.0; var soft := 11.0; var _b := Basis.IDENTITY; var _set := false   # (how far open; how closely they follow the chest's turns)
var across := 0.0; var behind := 0.0         # (your own out of your own eyes, View3.ends: brought round forward till the longest finger's end is seen so far to the side, the tangent of its angle, their roots so far behind the eye; 0: the hero's, as the beat has them)

func _init() -> void:
	name = "HeroWings"; rows.resize(NB * 3); mesh = shape(); mat = ShaderMaterial.new(); mat.shader = shader(); material_override = mat
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; custom_aabb = AABB(Vector3(-1.6, -1.4, -1.0), Vector3(3.2, 2.8, 2.0))

## where they are now. chest: the chest in the hero's space; open: 0 folded .. 1 spread; beat: how many beats so far; rise: -1
## sinking .. 1 rising (2: thrown up by them); go: how fast ahead (m/s); calm: 0 beating .. 1 held spread, holding a fall: a little
## raised, their tips highest, hardly stirring
func pose(chest: Transform3D, open: float, beat: float, rise: float, go: float, dt: float, calm := 0.0) -> void:
	var b := chest.basis.orthonormalized(); _b = b if not _set else Basis(_b.get_rotation_quaternion().slerp(b.get_rotation_quaternion(), 1.0 - exp(-dt * soft))); _set = true   # (they follow the chest's turns softly: it turns with the weapon)
	transform = Transform3D(_b, chest.origin); spread = open
	var o := smoothstep(0.0, 1.0, open); var f := 1.0 - o; var ph := beat * TAU; var fast := clampf(go / 8.0, 0.0, 1.0)
	var amp := (0.36 + 0.2 * maxf(0.0, rise) - 0.12 * maxf(0.0, -rise) - 0.12 * fast) * o * (1.0 - 0.72 * calm); var up := cos(ph)   # (1 at the top of a beat; down from 0 to a half of it)
	var goes_up := maxf(0.0, -sin(ph)) * o * (1.0 - 0.85 * calm)   # (on the way up again: the fingers drawn in)
	var lift := (-0.1 + 0.22 * maxf(0.0, -rise) + 0.1 * fast + 0.16 * calm) * o + amp * up; var sweep := (-0.1 + 0.22 * sin(ph) * (1.0 - 0.5 * fast) * (1.0 - 0.72 * calm) - 0.18 * fast) * o - 0.55 * f
	var turn := [FOLD[0] * f, FOLD[1] * f, 0.0, 0.0, 0.0, 0.0]; turn[1] = float(turn[1]) - 0.22 * goes_up + 0.16 * amp * up
	for i in 4: turn[2 + i] = float(FOLD[2 + i]) * f - (0.34 - 0.1 * i) * goes_up - amp * (0.55 - 0.09 * i) * sin(ph + 0.5) * 0.9 + 0.1 * calm * o
	if across > 0.0:
		var a: Vector3 = Basis(Vector3.BACK, lift) * (Basis(Vector3.BACK, float(turn[0])) * ELBOW + Basis(Vector3.BACK, float(turn[1])) * (WRIST - ELBOW) + Basis(Vector3.BACK, float(turn[2])) * ((TIPS[0] as Vector3) - WRIST))
		sweep = acos(clampf(-(across * (ROOT.z + behind) + ROOT.x) / (Vector2(a.x, a.z).length() * sqrt(1.0 + across * across)), -1.0, 1.0)) - atan(across) - atan2(-a.z, a.x)
	var whole := Basis(Vector3.UP, sweep) * Basis(Vector3.BACK, lift)
	_row(BODY, Basis.IDENTITY, Vector3.ZERO, Vector3.ZERO)
	var A := whole * Basis(Vector3.BACK, float(turn[0])); _row(ARM, A, Vector3.ZERO, Vector3.ZERO); var el := A * ELBOW
	var F := whole * Basis(Vector3.BACK, float(turn[1])); _row(FORE, F, el, ELBOW); var wr := el + F * (WRIST - ELBOW)
	for i in 4:
		var Q := whole * Basis(Vector3.UP, (0.12 * i - 0.2) * f) * Basis(Vector3.BACK, float(turn[2 + i])) * Basis(Vector3.RIGHT, 0.0); _row(FINGER + i, Q, wr, WRIST)
	mat.set_shader_parameter("bones", rows)
## bone i: turned by b about `was` (its joint at rest), which is now at `now`
func _row(i: int, b: Basis, now: Vector3, was: Vector3) -> void:
	var o := now - b * was; var k := i * 3
	rows[k] = Vector4(b.x.x, b.y.x, b.z.x, o.x); rows[k + 1] = Vector4(b.x.y, b.y.y, b.z.y, o.y); rows[k + 2] = Vector4(b.x.z, b.y.z, b.z.z, o.z)

## what is seen of them: fade as the hero's (the camera right behind it), hole: how far round the crosshair is kept clear of them, room: stage 5's bright rooms
func look(fade: float, hole: float, room: bool) -> void:
	mat.set_shader_parameter("fade", fade); mat.set_shader_parameter("hole", hole); mat.set_shader_parameter("lift", 1.0 if room else 0.0)

# ---------------- the mesh ----------------
static var _mesh: ArrayMesh = null
static func shape() -> ArrayMesh:
	if _mesh == null: _mesh = Make.new().made()
	return _mesh

class Make:
	var v := PackedVector3Array(); var n := PackedVector3Array(); var uv := PackedVector2Array(); var side := PackedVector2Array(); var b0 := PackedFloat32Array(); var w0 := PackedFloat32Array(); var ix := PackedInt32Array()
	func at(p: Vector3, nn: Vector3, u: Vector2, bw: Array) -> int:
		v.push_back(p); n.push_back(nn); uv.push_back(u); side.push_back(Vector2(1, 0)); var i: Array = [0.0, 0.0, 0.0, 0.0]; var w: Array = [0.0, 0.0, 0.0, 0.0]; var sum := 0.0
		for k in mini(4, bw.size()): i[k] = float(bw[k][0]); w[k] = maxf(0.0, float(bw[k][1])); sum += w[k]
		for k in 4: b0.push_back(i[k]); w0.push_back(w[k] / maxf(sum, 1e-5))
		return v.size() - 1
	## a round bone along path (its thickness r at each point), its corners held by the bones who(t) names; kind: UV.y (1 bone, 2 claw)
	func bone(path: PackedVector3Array, r: PackedFloat32Array, who: Callable, kind := 1.0, m := 7) -> void:
		var first := v.size(); var N := path.size()
		for i in N:
			var d := (path[mini(i + 1, N - 1)] - path[maxi(i - 1, 0)]).normalized(); var a := d.cross(Vector3(0, 0, 1)).normalized(); var c := a.cross(d); var t := float(i) / (N - 1)
			for j in m + 1: var q := TAU * j / m; var nn := a * cos(q) + c * sin(q); at(path[i] + nn * r[i], nn, Vector2(t, kind), who.call(t))
		for i in N - 1:
			for j in m: var k := first + i * (m + 1) + j; ix.append_array([k, k + 1, k + m + 1, k + 1, k + m + 2, k + m + 1])
	## the membrane as a sheet of rows x cols: f(s, t) -> [where, the bones]; its shade from how near a finger it is (UV.x: 0 at one .. 1 between two), UV.y 0 .. 0.9 out to its edge
	func skin(rows: int, cols: int, f: Callable) -> void:
		var first := v.size()
		for i in rows + 1:
			for j in cols + 1:
				var s := float(j) / cols; var t := float(i) / rows; var q: Array = f.call(s, t); var e := 0.01
				var ds: Vector3 = (f.call(minf(1.0, s + e), t)[0] as Vector3) - (f.call(maxf(0.0, s - e), t)[0] as Vector3); var dt: Vector3 = (f.call(s, minf(1.0, t + e))[0] as Vector3) - (f.call(s, maxf(0.0, t - e))[0] as Vector3)
				var nn := ds.cross(dt); nn = nn.normalized() if nn.length() > 1e-9 else Vector3(0, 0, 1)
				at(q[0], nn, Vector2(sin(s * PI), 0.9 * t), q[1])
		for i in rows:
			for j in cols: var k := first + i * (cols + 1) + j; ix.append_array([k, k + 1, k + cols + 1, k + 1, k + cols + 2, k + cols + 1])
	func made() -> ArrayMesh:
		var bow := func(tip: Vector3, t: float) -> Vector3: return WRIST.lerp(tip, t) + Vector3(0.05, 0.05, 0.0) * sin(t * PI) * (tip - WRIST).length()   # (a finger bows a little)
		# the membrane first, then what holds it
		for i in 3:   # between two fingers
			var a: Vector3 = TIPS[i]; var c: Vector3 = TIPS[i + 1]; var ka := FINGER + i
			skin(9, 8, func(s: float, t: float) -> Array:
				var u := t * (1.0 - 0.17 * sin(s * PI)); var p := (bow.call(a, u) as Vector3).lerp(bow.call(c, u), s); p.z += 0.055 * sin(s * PI) * sin(minf(1.0, u * 1.1) * PI * 0.6)
				return [p, [[ka, 1.0 - s], [ka + 1, s]]])
		skin(9, 12, func(s: float, t: float) -> Array:   # between the last finger and the body, under the arm
			var top := Vector3.ZERO.lerp(ELBOW, s * 2.0) if s < 0.5 else ELBOW.lerp(WRIST, s * 2.0 - 1.0); var u := t * (1.0 - 0.14 * sin(s * PI))
			var low := HIP.lerp(TIPS[3], s); var p := top.lerp(low, u) + s * ((bow.call(TIPS[3], u) as Vector3) - WRIST.lerp(TIPS[3], u)); p.z += 0.06 * sin(s * PI) * sin(u * PI * 0.6)
			var arm := smoothstep(0.35, 0.65, s); var by := maxf(s * (1.0 - s), 1e-4)   # (each corner goes with the edges it is near: the arm's over it, the body's at s 0, the finger's at s 1)
			return [p, [[ARM, (1.0 - arm) * by], [FORE, arm * by], [BODY, (1.0 - s) * u], [FINGER + 3, s * u]]])
		skin(3, 6, func(s: float, t: float) -> Array:   # and the little one before the elbow, from the shoulder to the wrist
			var arm := Vector3.ZERO.lerp(ELBOW, s * 2.0) if s < 0.5 else ELBOW.lerp(WRIST, s * 2.0 - 1.0); var to := Vector3(0.0, 0.05, 0.0).lerp(WRIST, s) + Vector3(0, 0.045, -0.01) * sin(s * PI)
			var m := smoothstep(0.35, 0.65, s); return [arm.lerp(to, t), [[ARM, 1.0 - m], [FORE, m]]])
		var one := func(b: int) -> Callable: return func(_t: float) -> Array: return [[b, 1.0]]
		bone(PackedVector3Array([Vector3(-0.03, -0.02, -0.03), ELBOW * 0.35 + Vector3(0, 0.01, 0), ELBOW * 0.7, ELBOW]), PackedFloat32Array([0.034, 0.036, 0.026, 0.024]), one.call(ARM))
		bone(PackedVector3Array([ELBOW, ELBOW.lerp(WRIST, 0.35), ELBOW.lerp(WRIST, 0.75), WRIST, WRIST + Vector3(0.02, 0.003, 0)]), PackedFloat32Array([0.027, 0.023, 0.017, 0.021, 0.006]), one.call(FORE))
		bone(PackedVector3Array([WRIST, WRIST + Vector3(0.02, 0.05, -0.015), WRIST + Vector3(0.055, 0.085, -0.035), WRIST + Vector3(0.1, 0.095, -0.05)]), PackedFloat32Array([0.016, 0.013, 0.008, 0.001]), one.call(FORE), 2.0)   # (the thumb's claw)
		for i in 4:
			var tip: Vector3 = TIPS[i]; var path := PackedVector3Array(); var r := PackedFloat32Array(); var fat := 0.0135 - 0.0015 * i
			for j in 9: var t := j / 8.0; path.push_back(bow.call(tip, t)); r.push_back(lerpf(fat, 0.0035, pow(t, 0.8)) * (1.35 if j == 4 else 1.0))   # (a knuckle half way)
			bone(path, r, one.call(FINGER + i), 1.0, 6)
			var d := ((bow.call(tip, 1.0) as Vector3) - (bow.call(tip, 0.9) as Vector3)).normalized(); bone(PackedVector3Array([tip, tip + d * 0.03, tip + d * 0.055 + Vector3(0, -0.012, 0)]), PackedFloat32Array([0.005, 0.0045, 0.0005]), one.call(FINGER + i), 2.0, 5)
		var half := v.size(); var hn := ix.size()   # the left: the same, to be mirrored by the shader
		v.append_array(v.slice(0, half)); n.append_array(n.slice(0, half)); uv.append_array(uv.slice(0, half)); b0.append_array(b0.slice(0, half * 4)); w0.append_array(w0.slice(0, half * 4))
		for i in half: side.push_back(Vector2(-1, 0))
		for i in hn: ix.push_back(ix[i] + half)
		var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = v; arr[Mesh.ARRAY_NORMAL] = n; arr[Mesh.ARRAY_TEX_UV] = uv; arr[Mesh.ARRAY_TEX_UV2] = side; arr[Mesh.ARRAY_CUSTOM0] = b0; arr[Mesh.ARRAY_CUSTOM1] = w0; arr[Mesh.ARRAY_INDEX] = ix
		var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)); return m

# ---------------- the shader ----------------
static var _shader: Shader = null
static func shader() -> Shader:
	if _shader == null: _shader = Shader.new(); _shader.code = CODE % [", shadows_disabled" if Gfx.fplus else "", NB * 3, ROOT.x, ROOT.y, ROOT.z, Gfx.ALBEDO_GLSL, INK.x, INK.y, INK.z, SKIN.x, SKIN.y, SKIN.z]
	return _shader
const CODE := """
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx, fog_disabled%s;
stencil_mode write, compare_always, 2;   // (people take no moon shadow: MoonShadow.UNSHADOWED)
uniform vec4 bones[%d];
uniform float fade = 1.0;
uniform float hole = 0.0;      // how far round the crosshair they are left out (a share of the picture's height; 0: nowhere)
uniform float lift = 0.0;
const vec3 root = vec3(%f, %f, %f);
varying vec2 k;                // the membrane: (0 at a finger .. 1 between two, 0 .. 0.9 out to its edge); a bone: (along it, 1); a claw: (along it, 2)
varying vec3 at;
%s
float grain(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); vec4 h = fract(sin(vec4(dot(i, vec2(12.99, 78.23)), dot(i + vec2(1, 0), vec2(12.99, 78.23)), dot(i + vec2(0, 1), vec2(12.99, 78.23)), dot(i + vec2(1, 1), vec2(12.99, 78.23)))) * 437.58); return mix(mix(h.x, h.y, f.x), mix(h.z, h.w, f.x), f.y); }
void vertex() {
	k = UV; at = VERTEX;
	vec4 v = vec4(VERTEX, 1.0); ivec4 b = ivec4(CUSTOM0 + 0.5) * 3; vec4 w = CUSTOM1; vec3 p = vec3(0.0); vec3 n = vec3(0.0);
	for (int i = 0; i < 4; i++) {
		if (w[i] <= 0.0) continue;
		int j = b[i];
		p += w[i] * vec3(dot(bones[j], v), dot(bones[j + 1], v), dot(bones[j + 2], v));
		n += w[i] * vec3(dot(bones[j].xyz, NORMAL), dot(bones[j + 1].xyz, NORMAL), dot(bones[j + 2].xyz, NORMAL));
	}
	p += root; p.x *= UV2.x; n.x *= UV2.x;
	VERTEX = p; NORMAL = normalize(n);
}
void fragment() {
	vec2 q = (SCREEN_UV - 0.5) * vec2(VIEWPORT_SIZE.x / VIEWPORT_SIZE.y, 1.0);
	float there = fade * (hole > 0.0 ? smoothstep(hole * 0.35, hole, length(q)) : 1.0);
	if (there < 0.996) {   // (left out dot by dot, as the hero: a 4 by 4 pattern)
		ivec2 px = ivec2(FRAGCOORD.xy) %% 4; int bx = px.x ^ px.y;
		int bay = ((bx & 1) << 3) | ((px.y & 1) << 2) | (bx & 2) | ((px.y & 2) >> 1);
		if ((float(bay) + 0.5) / 16.0 >= there) discard;
	}
	vec3 n = normalize(NORMAL); if (dot(n, VIEW) < 0.0) n = -n;
	float nv = clamp(dot(n, VIEW), 0.0, 1.0); vec3 base; vec3 emis; float rough;
	if (k.y > 0.95) {   // bones and claws
		base = k.y > 1.5 ? vec3(0.12, 0.1, 0.09) : mix(vec3(%f, %f, %f), vec3(0.075, 0.035, 0.035), 0.5 * grain(at.xy * 60.0)); rough = k.y > 1.5 ? 0.28 : 0.5;
		emis = vec3(0.05, 0.022, 0.03) * pow(1.0 - nv, 3.0);
	} else {            // the membrane: darker at the fingers, its veins, the light through it toward the edge
		float edge = k.y / 0.9; float g = grain(at.xy * 26.0); float vein = 1.0 - smoothstep(0.0, 0.09, abs(fract(at.x * 7.0 + at.y * 3.0 + 0.6 * grain(at.xy * 9.0)) - 0.5));
		base = vec3(%f, %f, %f) * (0.35 + 0.65 * k.x) * (0.75 + 0.5 * g); base = mix(base, base * 0.35, vein * 0.55);
		base = mix(base, base * vec3(1.7, 1.2, 1.2), smoothstep(0.8, 1.0, edge)); rough = 0.62;
		emis = vec3(0.011, 0.001, 0.0025) * k.x * (0.4 + 0.6 * edge) + vec3(0.02, 0.011, 0.02) * pow(1.0 - nv, 3.0);
	}
	base = mix(base, pow(base, vec3(0.72)), lift);
	NORMAL = n; ALBEDO = albedo_of(base); ROUGHNESS = rough; SPECULAR = 0.4; EMISSION = albedo_of(emis);
}
"""
