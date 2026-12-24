class_name ElderArt
extends ElderBones
## Stage 1's old man (1.100.0, the owner's: 24 of its hundred men are to be him; their words are in the README; with four pictures of him,
## from the front, the side, behind and above, and a film of him raising a pistol and firing it): grey hair combed back, a
## twisted white and navy cloth round his head, thin gold glasses, a dark brown festival coat (a hanten) with its cream
## stripes, crests and lettering, navy shorts, bare legs and white split-toed boots, a big steel pistol in his hand. He is
## 24 of the hundred men in the yard (is_him). His shape is measured from the pictures and what he wears is painted from
## them; his face is an old man's of our own (tools/elder makes the three meshes and the two pictures in art/elder).
## One skinned mesh a man, by distance one of three; 43 bones posed here and given to the shader in a uniform (no Skeleton3D).
## How he moves: his feet stand where they stand (each print kept in the world until that foot lifts, the legs bent to them);
## he jogs with the pistol low in his right hand, brings it up across his belly into both hands and pushes it out as the film
## has it, and fires: the slide back, the ball of fire, grey smoke rolling on ahead, the brass case spinning up. Shot, he
## starts; killed, he goes down backwards or forwards as he was hit, and the pistol falls out of his hand.
## All of it only shows: his health, his speed, his aim, the balls the bullets meet and where his own set off from are any
## other man's there (Enemies), and nothing here draws on the fights' random numbers.

const NEAR_R := 11.0; const MID_R := 27.0; const LENS_R := 8.0; const FIRE_R := 45.0   # (metres: the finest mesh, the middle one, his glasses' lenses, his shot's own fire)
const HOW_MANY := 24
## whether the sid-th man put down in stage 1 is him: 24 of the 99 who are not the boss (0), as evenly through them as can
## be: one of him at 24 of the yard's 33 guard posts, never two at one (Game.populate)
static func is_him(sid: int) -> bool: return sid > 0 and sid * HOW_MANY % 99 < HOW_MANY

static var _meshes: Array = []; static var _lens: Mesh = null; static var _lens_mat: Material = null; static var _case: Mesh = null; static var _case_mat: Material = null
static var _shader: Shader = null; static var _made := 0
static var _off := PackedVector3Array()      # each joint from its parent's, at rest
static var _fr: Array[Basis] = []            # each limb's two bones' frames at rest (undone): the arms' (left, right), the legs'
static var _len := PackedFloat32Array()      # and how long the two are
static var _arm0 := PackedVector3Array()     # the way each arm's upper and lower part lie at rest
static var _gun8: Array[Vector3] = []        # the pistol's corners from its middle, as it lies in his hand at rest

static func meshes() -> Array:
	if _meshes.is_empty():
		for i in 3: _meshes.push_back(load("res://art/elder/elder_%d.res" % i))
		_lens = load("res://art/elder/elder_lens.res")
		var m := Gfx.unlit(World.lin("2e1c10"), false); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.albedo_color.a = 0.3; m.render_priority = -1; _lens_mat = Gfx.see_through(m)   # (before the fire and the smoke, which lie between them and you)
		var c := CylinderMesh.new(); c.top_radius = 0.0062; c.bottom_radius = 0.0062; c.height = 0.031; c.radial_segments = 8; c.rings = 1; _case = c; _case_mat = Gfx.std(World.lin("c8963c"), 0.3, 0.6)
	return _meshes

const LIMBS := [[B_UAL, B_FAL, B_HANDL], [B_UAR, B_FAR, B_HANDR], [B_THL, B_SHL, B_FTL], [B_THR, B_SHR, B_FTR]]
static func _ready_made() -> void:
	if not _off.is_empty(): return
	for b in NB: _off.push_back(REST[b] if PARENT[b] < 0 else (REST[b] as Vector3) - (REST[PARENT[b]] as Vector3))
	for i in 4:
		var a: Vector3 = REST[LIMBS[i][0]]; var m: Vector3 = REST[LIMBS[i][1]]; var w: Vector3 = REST[LIMBS[i][2]]; var u := (w - a).normalized()
		var pole := m - (a + u * (m - a).dot(u)) if i < 2 else Vector3.BACK
		_fr.push_back(frame(m - a, pole).transposed()); _fr.push_back(frame(w - m, pole).transposed()); _len.push_back(a.distance_to(m)); _len.push_back(m.distance_to(w))
		if i < 2: _arm0.push_back((m - a).normalized()); _arm0.push_back((w - m).normalized())
	for q: Vector2 in [Vector2(-0.058, -0.030), Vector2(-0.058, 0.040), Vector2(0.087, -0.036), Vector2(0.087, 0.206), Vector2(0.030, 0.206)]:
		for sd: float in [-0.015, 0.015]: _gun8.push_back(GUN_UP * q.x + BORE * (q.y - 0.05) + GUN_UP.cross(BORE) * sd)

## three axes: along d, and as near `pole` as goes with it
static func frame(d: Vector3, pole: Vector3) -> Basis:
	var x := d.normalized(); var z := pole - x * pole.dot(x)
	if z.length_squared() < 1e-6: z = Vector3.BACK - x * x.z
	if z.length_squared() < 1e-6: z = Vector3.RIGHT - x * x.x
	z = z.normalized(); return Basis(x, z.cross(x), z)

## how far under its own middle a thing goes, turned so: the lowest of its corners
static func lowest(q: Basis, corners: Array) -> float:
	var y := 0.0
	for p: Vector3 in corners: y = minf(y, q.x.y * p.x + q.y.y * p.y + q.z.y * p.z)
	return y

static func shader() -> Shader:
	if _shader == null: _shader = Shader.new(); _shader.code = BODY_SHADER % [", shadows_disabled" if Gfx.fplus else "", Gfx.ALBEDO_GLSL]
	return _shader

const BODY_SHADER := """
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx, fog_disabled%s;
stencil_mode write, compare_always, 2;   // (people take no moon shadow: MoonShadow.UNSHADOWED, as the other men's material)
uniform vec4 bones[129];       // each bone's move from where it lies at rest, three rows of a matrix each
uniform vec4 was[129];         // ... and in the pose before; he is so far on from that one to this (ManRig)
uniform float mixed = 1.0;
uniform sampler2D skin_tex : filter_linear_mipmap_anisotropic, repeat_disable;   // his colours
uniform sampler2D bump_tex : filter_linear_mipmap_anisotropic, repeat_disable;   // how the surface leans (r, g), and the shade down in its folds (b)
uniform vec3 tint = vec3(1.0);
uniform float flash = 0.0;         // a hit's warm glow
uniform vec4 fire = vec4(0.0);     // his own shot's fire: where it burns (his own space), how bright: it lights him
varying vec3 lit;
%s
vec3 lin(vec3 s) { return mix(s / 12.92, pow((s + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), s)); }
void vertex() {
	float bw = dot(cross(NORMAL, TANGENT), BINORMAL) < 0.0 ? -1.0 : 1.0;
	vec3 n = NORMAL; vec3 t = TANGENT; vec4 v = vec4(VERTEX, 1.0);
	ivec4 b = ivec4(CUSTOM0 + 0.5) * 3; vec4 w = CUSTOM1;
	vec4 r0 = bones[b.x] * w.x; vec4 r1 = bones[b.x + 1] * w.x; vec4 r2 = bones[b.x + 2] * w.x;
	if (w.y > 0.0) { r0 += bones[b.y] * w.y; r1 += bones[b.y + 1] * w.y; r2 += bones[b.y + 2] * w.y; }
	if (w.z > 0.0) { r0 += bones[b.z] * w.z; r1 += bones[b.z + 1] * w.z; r2 += bones[b.z + 2] * w.z; }
	if (w.w > 0.0) { r0 += bones[b.w] * w.w; r1 += bones[b.w + 1] * w.w; r2 += bones[b.w + 2] * w.w; }
	if (mixed < 1.0) {
		vec4 q0 = was[b.x] * w.x; vec4 q1 = was[b.x + 1] * w.x; vec4 q2 = was[b.x + 2] * w.x;
		if (w.y > 0.0) { q0 += was[b.y] * w.y; q1 += was[b.y + 1] * w.y; q2 += was[b.y + 2] * w.y; }
		if (w.z > 0.0) { q0 += was[b.z] * w.z; q1 += was[b.z + 1] * w.z; q2 += was[b.z + 2] * w.z; }
		if (w.w > 0.0) { q0 += was[b.w] * w.w; q1 += was[b.w + 1] * w.w; q2 += was[b.w + 2] * w.w; }
		r0 = mix(q0, r0, mixed); r1 = mix(q1, r1, mixed); r2 = mix(q2, r2, mixed);
	}
	VERTEX = vec3(dot(r0, v), dot(r1, v), dot(r2, v));
	NORMAL = normalize(vec3(dot(r0.xyz, n), dot(r1.xyz, n), dot(r2.xyz, n)));
	TANGENT = normalize(vec3(dot(r0.xyz, t), dot(r1.xyz, t), dot(r2.xyz, t)));
	BINORMAL = cross(NORMAL, TANGENT) * bw;
	lit = vec3(0.0);
	if (fire.w > 0.0) { vec3 l = fire.xyz - VERTEX; float d2 = dot(l, l); lit = vec3(1.0, 0.52, 0.2) * fire.w * max(dot(NORMAL, l * inversesqrt(d2)) * 0.85 + 0.15, 0.0) / (0.12 + d2 * 2.2); }
}
void fragment() {
	vec3 k = texture(bump_tex, UV).rgb; vec2 s = k.rg * 2.0 - 1.0;
	NORMAL = normalize(NORMAL + TANGENT * s.x + BINORMAL * s.y);
	vec3 base = lin(texture(skin_tex, UV).rgb); float kind = COLOR.g; float rough = 0.94; float spec = 0.22; float metal = 0.0;
	float shade = clamp(k.b * 1.18, 0.0, 1.0);
	if (kind < 0.1) base *= tint;                                             // cloth
	else if (kind < 0.3) { rough = 0.8; spec = 0.3; }                         // the boots
	else if (kind < 0.5) { rough = 0.52; spec = 0.4; BACKLIGHT = vec3(0.05, 0.014, 0.008); }   // skin
	else if (kind < 0.7) { rough = 0.6; spec = 0.35; }                        // hair
	else if (kind < 0.9) { rough = 0.34; spec = 0.6; metal = 0.55; }          // gold and steel
	else { rough = 0.07; spec = 0.6; }                                        // the eyes, wet
	base *= mix(1.0, 0.6 + 0.4 * shade, 0.85);
	ALBEDO = albedo_of(base); ROUGHNESS = rough; SPECULAR = spec; METALLIC = metal; AO = COLOR.r * shade; AO_LIGHT_AFFECT = 0.42;
	EMISSION = albedo_of(vec3(0.6, 0.35, 0.2) * flash + base * lit);   // (a hit lights him as brightly as it does every other man: Enemies._glow)
}
"""

## through a scope he looks nearer than he is: by how much (1: not at all; the sights of the other guns are not so narrow)
static var _k_frame := -1; static var _k := 1.0
static func lens_k(n: Node3D) -> float:
	var f := Engine.get_process_frames()
	if f != _k_frame:
		_k_frame = f; var c := n.get_viewport().get_camera_3d() if n.is_inside_tree() else null; _k = 1.0
		if c != null and c.fov < 45.0: _k = clampf(tan(deg_to_rad(c.fov) * 0.5) / tan(deg_to_rad(74.0) * 0.5), 0.1, 1.0)
	return _k

## the body for one of him just built (Enemies._build)
static func make(e, parent: Node3D, fx_) -> Rig:
	_ready_made()
	if fx_ != null: fx_.dust_ready()
	var r := Rig.new(); r.e = e; r.fx = fx_; _made += 1; r.rng.seed = 24001 + _made * 7333
	r.mi = MeshInstance3D.new(); r.mi.name = "Elder"; r.mi.mesh = meshes()[2]; r.mi.set_meta("body", true)
	r.mi.custom_aabb = AABB(Vector3(-1.5, -0.4, -1.7), Vector3(3.0, 2.7, 3.4))   # (what the bones can reach, lying down too)
	r.mat = ShaderMaterial.new(); r.mat.shader = shader()
	r.mat.set_shader_parameter("skin_tex", load("res://art/elder/elder_skin.webp")); r.mat.set_shader_parameter("bump_tex", load("res://art/elder/elder_bump.webp"))
	r.mat.set_shader_parameter("tint", Vector3.ONE * r.rng.randf_range(0.9, 1.12))   # (each one's coat washed a little more or less)
	r.mi.material_override = r.mat; parent.add_child(r.mi)
	# his shadow is cast from the plainest mesh, posed by the same bones (as ZombieArt's)
	r.stand = MeshInstance3D.new(); r.stand.name = "ElderShade"; r.stand.mesh = meshes()[2]; r.stand.custom_aabb = r.mi.custom_aabb
	r.stand.material_override = r.mat; r.stand.visible = false; parent.add_child(r.stand)
	if Gfx.fplus: r.mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; r.stand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	else: r.stand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	r.lens = MeshInstance3D.new(); r.lens.name = "ElderLens"; r.lens.mesh = _lens; r.lens.material_override = _lens_mat; r.lens.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; r.lens.visible = false; parent.add_child(r.lens)
	r.setup(); r.mi.tree_exiting.connect(r.gone)
	return r

## as the stage begins: each thing he is drawn with, too small to see, for the first frames (Fx.unseen), so that no frame
## waits for a shader as the first of him comes into sight (as RhinoArt.warm)
static func warm(r: Rig) -> Array:
	var shade := 1 << ((MoonShadow.CASTER if Gfx.fplus else Gfx.STAND_IN) - 1); var M := meshes()
	var what := [[M[0], r.mi, r.mi.layers], [M[1], r.mi, r.mi.layers], [M[2], r.mi, r.mi.layers], [M[2], r.stand, shade], [_lens, r.lens, r.lens.layers]]
	if r.hat != null: what.push_back([r.hat.mesh, r.hat, r.hat.layers])   # (his helmet: stage 1-1)
	if r.phone: what = what.filter(func(q: Array) -> bool: return q[0] != M[0] and q[1] != r.stand)   # (a phone draws neither the finest nor a shadow)
	return RhinoArt.tiny(what)

# ---- how he goes: a stride (two steps) at s m/s, how much of it each foot is down: an old man's, shorter and quicker than
# the hero's ----
static func stride(s: float) -> float: return clampf(0.84 + 0.47 * s, 0.9, 4.0)
static func duty(s: float) -> float: return lerpf(0.66, 0.36, smoothstep(0.4, 4.4, s))
const RAISE_T := 0.42      # the pistol up into both hands (the shortest a man waits before his first shot is 0.29 s, mostly 0.45 to 0.9)
const LOWER_T := 0.6

# ---- where his hands are: the pistol's grip, the way it points, its top; the left wrist, the way its knuckles lie, its palm ----
const HANG_G := Vector3(-0.285, 0.815, 0.085); const HANG_D := Vector3(0.26, -0.88, 0.40); const HANG_U := Vector3(0.10, 0.42, 0.90)      # hanging by his thigh, as the film begins
const RUN_G := Vector3(-0.265, 1.02, 0.215); const RUN_D := Vector3(0.16, -0.50, 0.85); const RUN_U := Vector3(0.05, 0.86, 0.51)          # low in his hand as he jogs
const BELLY_G := Vector3(-0.045, 1.17, 0.33); const BELLY_D := Vector3(0.42, 0.10, 0.90); const BELLY_U := Vector3(-0.12, 0.98, -0.05)    # across his belly, the left hand meeting it
const AIM_G := Vector3(0.05, 1.525, 0.575)                                                                                         # pushed out, the barrel at his mouth's height
const HANG_L := Vector3(0.285, 0.905, 0.045); const HANG_LF := Vector3(-0.03, -0.97, 0.22); const HANG_LP := Vector3(-0.96, 0.05, -0.28)
const RUN_L := Vector3(0.27, 1.06, 0.13); const RUN_LF := Vector3(-0.22, -0.18, 0.95); const RUN_LP := Vector3(-0.93, -0.25, -0.26)
## the left hand on the pistol, by its own axes (x his left, y its top, z its muzzle) from the grip's middle: its palm, how it
## lies, how far the fingers are bent and the thumb is turned, so that it touches all round and goes in nowhere (tools/elder/hold.py)
const HOLD_AT := Vector3(0.022, 0.014, 0.000); const HOLD_F := Vector3(0.030, 0.389, 0.921); const HOLD_P := Vector3(-0.909, 0.394, -0.137); const HOLD_1 := 0.88; const HOLD_2 := 1.09; const HOLD_T := Vector3(0.354, 0.108, 0.023)
const PALM := 0.078; const PALM_IN := 0.026   # (the palm's middle from the wrist: along the knuckles, and out of the palm)

# ---- springs (each a twitch that settles): the chest back (rad), its turn, its roll; the head's nod and turn; the pistol's
# kick (rad) and its push back (m); the sleeves' swing fore and aft and across; the skirt's; the belt's bow; the cloth's ends ----
const SK := [150.0, 130.0, 130.0, 210.0, 190.0, 210.0, 320.0, 70.0, 70.0, 120.0, 90.0, 80.0]
const SD := [13.0, 12.0, 12.0, 15.0, 14.0, 15.0, 24.0, 6.0, 6.0, 9.0, 5.5, 5.0]
const S_BACK := 0; const S_TURN := 1; const S_ROLL := 2; const S_NOD := 3; const S_HTURN := 4; const S_KICK := 5; const S_PUSH := 6; const S_SLV := 7; const S_SLVX := 8; const S_SKIRT := 9; const S_BOW := 10; const S_KNOT := 11

class Rig extends ManRig:
	const SMOKE := Color(0.66, 0.71, 0.77)   # (as it is seen, by the film)
	var fx = null
	var mi: MeshInstance3D; var stand: MeshInstance3D = null; var lens: MeshInstance3D = null
	var rng := RandomNumberGenerator.new()   # his own: how he looks never draws on the fights' numbers
	var _off := ElderArt._off; var _len := ElderArt._len; var _fr := ElderArt._fr; var _arm0 := ElderArt._arm0   # (one table for all of them)
	var lod := -1; var tick := 0; var clock := 0.0; var phone := false; var nearer := 1.0
	var P := PackedVector3Array(); var G: Array[Basis] = []; var rows := PackedVector4Array()   # (each bone: where it is, how it is turned from rest)
	var sx := PackedFloat32Array(); var sv := PackedFloat32Array()
	# how he goes
	var last := Vector3.ZERO; var vel := Vector3.ZERO; var was_vel := Vector3.ZERO; var moving := false; var back := false; var ph := 0.0; var run_k := 0.0; var hip_y := 0.0; var stood := 0.0; var drop := 0.0
	var at: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]; var turned := PackedFloat32Array([0, 0]); var tilt := PackedFloat32Array([0, 0]); var lift := PackedFloat32Array([0, 0]); var on := [true, true]   # (each foot, the left first: where it is in the world, its yaw, its heel up, how high it is, whether it stands)
	var put := false; var from: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]; var fturn := PackedFloat32Array([0, 0]); var ftilt := PackedFloat32Array([0, 0]); var own := PackedFloat32Array([1, 1])   # (where it left the ground; own: a step taken standing, 0..1)
	# what he does with the pistol
	var up := 0.0; var pitch := 0.0; var side := 0.0; var look := 0.0; var gaze := 0.0; var gaze_t := 0.0; var slide := 0.0; var slide_t := 9.0; var pull := 0.0; var wisp := 0.0; var wisp_n := 0.0; var smoke := 0.0; var fire := 0.0; var shots := 0
	var shell: Array = []; var shell_n := 0
	# falling
	var fell := -1.0; var way := -1.0; var over := 0.0; var struck := Vector3.ZERO; var thud := false; var p0 := PackedVector3Array(); var g0: Array[Quaternion] = []; var gun_at := Vector3.ZERO; var gun_v := Vector3.ZERO; var gun_q := Quaternion.IDENTITY; var gun_w := Vector3.ZERO; var loose := false; var gun_down := false
	var flash_on := false
	var slim := PackedFloat32Array([1, 1, 1, 1, 1, 1])   # (each sleeve: how much of its width is left over the upper arm, under the forearm and over it)

	func setup() -> void:
		P.resize(NB); rows.resize(NB * 3); sx.resize(SK.size()); sv.resize(SK.size())
		for b in NB: G.push_back(Basis.IDENTITY); P[b] = REST[b]
		clock = rng.randf() * 20.0; ph = rng.randf(); gaze_t = rng.randf_range(0.5, 4.0); last = e.pos; stood = e.yaw
		_afresh(); _pose(0.016, Vector3.ZERO, false); _skin(0.0); fresh = true; acc = rng.randf() * 0.1

	## his body is taken away: the man and it let go of each other (each held the other in memory for good)
	func gone() -> void: e = null

	## how near he is seen, 0 (close) to 2: by his distance, and through a scope by how near that makes him look
	func band() -> int:
		var s: float = e.scale; var d: float = e.dist * nearer
		return 0 if d < NEAR_R * s else (1 if d < MID_R * s else 2)
	func want_lod() -> int: return maxi(band(), 1 if phone else 0)
	func _skull() -> Array: return [Vector3(0.0, 1.692, 0.008), [B_HEAD], [B_KNOT]]
	## how far off he looks, for what is only drawn from near by: as far as he is, or in the elf's scope as much nearer as it brings him
	func _away() -> float: return e.dist * e.lens

	## what casts his shadow: the stand-in while he casts at all (Enemies.cast_shadow), nothing else of him (as ZombieArt.Rig.shade)
	func shade() -> void:
		var cast: bool = e.casts == 1 and tick > 1
		for m: MeshInstance3D in [mi, lens]:
			if m.get_layer_mask_value(MoonShadow.CASTER): m.set_layer_mask_value(MoonShadow.CASTER, false)
		var want := (1 << (MoonShadow.CASTER - 1) if cast else 0) | (1 << (Gfx.STAND_IN - 1)) if Gfx.fplus else (1 << (Gfx.STAND_IN - 1) if cast else 0)   # (Forward+: on some layer always. With none at all the engine forgets to part it from the lamps near it)
		if stand.layers != want: stand.layers = want
		if stand.visible != cast: stand.visible = cast

	func glow(kind: String) -> void:
		var f := kind == "flash"
		if f != flash_on: flash_on = f; mat.set_shader_parameter("flash", 1.0 if f else 0.0)

	## each frame he is drawn (Enemies.update): his mesh by distance, and his bones when it is time for them (ManRig.due).
	## seen: whether any of him can be in the picture (Enemies.in_picture)
	func sync(dt: float, cam: Transform3D, seen := true) -> void:
		tick += 1; clock += dt; var to: Vector3 = (e.pos as Vector3) - cam.origin
		nearer = ElderArt.lens_k(e.g)
		if nearer < 1.0 and to.dot(-cam.basis.z) < 0.9 * to.length(): nearer = 1.0   # (only whom the scope is on)
		if e.lens < 1.0: nearer = e.lens   # (in the elf's scope, as near as it brings him: Enemies.lensed, 1.101.0)
		shade(); _bits(dt)
		if not due(dt, seen): return
		var real := acc; acc = 0.0; var st := minf(real, 0.1)
		_mesh(); _feet(st, real); _hands(st); _springs(st); _pose(st, cam.origin, true); _skin(real)

	func _mesh() -> void:
		var lw := want_lod()
		if lw != lod: lod = lw; mi.mesh = ElderArt.meshes()[lod]
		var seen: bool = _away() < LENS_R * float(e.scale) and not phone and hat == null
		if lens.visible != seen: lens.visible = seen

	func _springs(dt: float) -> void:
		var n := int(ceil(dt / 0.02)); var h := dt / maxf(1.0, n)
		for k in n:
			for i in sx.size(): sv[i] += (-SK[i] * sx[i] - SD[i] * sv[i]) * h; sx[i] += sv[i] * h

	# ---- his feet ----
	func _own(p: Vector3) -> Vector3:
		var y: float = e.yaw; var c := cos(y); var s := sin(y); var d := (p - (e.pos as Vector3)) / float(e.scale)
		return Vector3(d.x * c - d.z * s, d.y, d.x * s + d.z * c)
	func _world(p: Vector3) -> Vector3:
		var y: float = e.yaw; var c := cos(y); var s := sin(y); var k: float = e.scale
		return (e.pos as Vector3) + Vector3(p.x * c + p.z * s, p.y, -p.x * s + p.z * c) * k

	## where a foot stands when he does (his own space, and turned how far): the left one ahead and the right one back as he aims
	func _stance(i: int) -> Vector3:
		var k := smoothstep(0.0, 1.0, up)
		return Vector3(0.152 + 0.012 * k, 0.0, 0.0 + 0.10 * k) if i == 0 else Vector3(-0.152 - 0.02 * k, 0.0, -0.02 - 0.12 * k)
	func _afresh() -> void:
		stood = e.yaw; moving = false; vel = Vector3.ZERO; was_vel = Vector3.ZERO
		for i in 2: at[i] = _world(_stance(i)); turned[i] = e.yaw; tilt[i] = 0.0; lift[i] = 0.0; on[i] = true; own[i] = 1.0

	func _feet(dt: float, real: float) -> void:
		var pos: Vector3 = e.pos; var yaw: float = e.yaw; var sc: float = e.scale; var d := pos - last; last = pos
		if not put or d.length_squared() > 2.25 or real > 0.5:   # (just put down, moved in one go, or unseen a while)
			put = true; _afresh()
			if Vector2(going.x, going.z).length() < 0.5 * sc: return
			vel = Vector3(going.x, 0.0, going.z); d = vel * real; moving = true; run_k = clampf((vel.length() / sc - 0.4) / 2.6, 0.0, 1.0); ph = rng.randf()   # (come upon at a run: in the middle of a stride)
			for i in 2: on[i] = false; from[i] = Vector3.ZERO; ftilt[i] = 0.3; fturn[i] = yaw
		was_vel = vel; vel = vel.lerp(Vector3(d.x, 0.0, d.z) / maxf(real, 0.001), 1.0 - exp(-dt * 13.0)); var s := vel.length() / sc
		var went := moving; moving = s > (0.28 if moving else 0.5); run_k = lerpf(run_k, clampf((s - 0.4) / 2.6, 0.0, 1.0) if moving else 0.0, 1.0 - exp(-dt * 8.0))
		if moving:
			var wd := vel.normalized(); var w := wrapf(atan2(wd.x, wd.z) - yaw, -PI, PI)   # (the way he goes from the way he faces: + to his left)
			back = absf(w) > (1.5 if back else 1.85); var t := wrapf(w + PI, -PI, PI) if back else w
			hip_y = lerpf(hip_y, clampf(t * 0.72, -0.85, 0.85), 1.0 - exp(-dt * 8.0)); stood = yaw
			var st := ElderArt.stride(s); var du := ElderArt.duty(s); var c := du * st; var hy := yaw + hip_y; var left := Basis(Vector3.UP, hy).x; var fw := 0.0 if back else clampf(cos(t), 0.0, 1.0)
			var wide := lerpf(0.115, 0.07, run_k); var a0 := -0.54 * c; var a1 := 0.46 * c; var away := (1.0 - du) * st; var lag := 0.0
			if not went: ph = fposmod(du - 0.02 - (0.0 if (at[0] - at[1]).dot(wd) < 0.0 else 0.5), 1.0)   # (off from standing: the foot that is behind goes first)
			for i in 2:
				var q := fposmod(ph + 0.5 * i, 1.0)
				if on[i] and q < du: lag = maxf(lag, a1 - q * st - (at[i] - pos).dot(wd) / sc)
			ph = fposmod(ph + s * dt / st * (1.0 + 4.0 * clampf(lag / st, 0.0, 0.5)), 1.0)   # (a foot farther behind than it should be by now: quick steps till they are under him again, or he sinks to his knees over it)
			for i in 2:
				var q := fposmod(ph + 0.5 * i, 1.0); var sd := left * ((wide if i == 0 else -wide) * sc); own[i] = 1.0
				if q < du:
					var g := q / du
					if not on[i]: on[i] = true; at[i] = pos + wd * ((a1 - q * st) * sc) + sd; at[i].y = pos.y; turned[i] = hy
					lift[i] = 0.0; at[i].y = pos.y
					tilt[i] = lerpf(tilt[i], (0.62 * smoothstep(0.52, 1.0, g) * lerpf(0.55, 1.0, run_k) - 0.17 * (1.0 - smoothstep(0.0, 0.22, g))) * fw + (0.3 * (1.0 - smoothstep(0.0, 0.35, g)) if back else 0.0), 1.0 - exp(-dt * 30.0))
				else:
					var u := (q - du) / (1.0 - du)
					if on[i]: on[i] = false; from[i] = at[i] - (pos + wd * (a0 * sc) + sd); ftilt[i] = tilt[i]; fturn[i] = turned[i]
					var u2 := u * u; var u3 := u2 * u; var along := lerpf(a0, a1, 3.0 * u2 - 2.0 * u3) - away * ((u3 - 2.0 * u2 + u) * 0.5 + (u3 - u2) * 0.55)
					at[i] = pos + wd * (along * sc) + sd + from[i] * (1.0 - smoothstep(0.0, 0.7, u)); at[i].y = pos.y
					lift[i] = (0.035 + 0.036 * s) * pow(sin(PI * pow(u, 0.8)), 1.2); turned[i] = lerp_angle(fturn[i], hy, smoothstep(0.0, 0.7, u))
					tilt[i] = lerpf(lerpf(ftilt[i], (0.35 + 0.17 * s) * fw, smoothstep(0.0, 0.3, u)), -0.17 * fw, smoothstep(0.35, 0.95, u))
			return
		# standing: the feet stay as he turns, and step round one after the other once he has turned too far for them
		if absf(wrapf(yaw - stood, -PI, PI)) > 0.55: stood = yaw
		hip_y = lerpf(hip_y, clampf(wrapf(stood - yaw, -PI, PI), -0.6, 0.6) - 0.16 * up, 1.0 - exp(-dt * 7.0))
		var c2 := cos(stood); var s2 := sin(stood); var worst := -1; var most := 1.0
		for i in 2:
			var q := _stance(i); var to := pos + Vector3(q.x * c2 + q.z * s2, 0.0, -q.x * s2 + q.z * c2) * sc; var ty := stood + (0.10 if i == 1 else -0.06) * -up
			if own[i] < 1.0:
				own[i] = minf(1.0, own[i] + dt / 0.24); var k := smoothstep(0.0, 1.0, own[i])
				at[i] = from[i].lerp(to, k); turned[i] = lerp_angle(fturn[i], ty, k); lift[i] = 0.045 * sin(PI * own[i]) + (1.0 - k) * lift[i] * 0.5; tilt[i] = ftilt[i] * (1.0 - k) + 0.28 * sin(PI * own[i]); on[i] = own[i] >= 1.0
			else:
				tilt[i] = lerpf(tilt[i], 0.0, 1.0 - exp(-dt * 14.0)); lift[i] = lerpf(lift[i], 0.0, 1.0 - exp(-dt * 14.0)); at[i].y = pos.y
				var far := Vector2(at[i].x - to.x, at[i].z - to.z).length() / (0.075 * sc) + absf(wrapf(turned[i] - ty, -PI, PI)) / 0.5 + (2.0 if not on[i] else 0.0)
				if far > most: most = far; worst = i
		if worst >= 0 and own[1 - worst] >= 1.0: own[worst] = 0.0; from[worst] = at[worst]; fturn[worst] = turned[worst]; ftilt[worst] = tilt[worst]; on[worst] = false

	# ---- the pistol up and down, where he looks, the slide and the trigger ----
	func _hands(dt: float) -> void:
		var aims: bool = e.alive and e.state == "engage" and e.alert and float(e.hold_t) <= 0.0
		up = move_toward(up, 1.0 if aims else 0.0, dt / (RAISE_T if aims else LOWER_T))
		slide_t += dt; slide = -0.042 * (smoothstep(0.0, 0.03, slide_t) - smoothstep(0.055, 0.13, slide_t)); pull = 1.0 - smoothstep(0.05, 0.22, slide_t)
		var a := (vel - was_vel) / maxf(dt, 0.001); var y: float = e.yaw; var af := clampf(a.x * sin(y) + a.z * cos(y), -20.0, 20.0); var al := clampf(a.x * cos(y) - a.z * sin(y), -20.0, 20.0)
		sv[S_SLV] -= af * dt * 0.9; sv[S_SLVX] -= al * dt * 0.9; sv[S_SKIRT] -= af * dt * 0.8; sv[S_BOW] -= af * dt * 1.2; sv[S_KNOT] -= af * dt * 1.5

	# ---- every bone, for this moment ----
	func _on(b: int, turn: Basis) -> void:
		var a: int = PARENT[b]; P[b] = P[a] + G[a] * _off[b]; G[b] = G[a] * turn

	## a limb (LIMBS: 0, 1 the arms, 2, 3 the legs) from where its top joint is to w, its middle joint out toward `pole`
	func _limb(i: int, w: Vector3, pole: Vector3, y0 := -9.0) -> void:
		var L: Array = LIMBS[i]; var s := P[L[0]]; var l1 := _len[i * 2]; var l2 := _len[i * 2 + 1]; var to := w - s; var d := clampf(to.length(), absf(l1 - l2) + 0.02, l1 + l2 - 0.0012); var u := to.normalized()
		var a := (l1 * l1 - l2 * l2 + d * d) / (2.0 * d); var h := sqrt(maxf(0.0, l1 * l1 - a * a)); var pp := pole - u * pole.dot(u); pp = pp.normalized() if pp.length_squared() > 1e-8 else Vector3.BACK
		var m := s + u * a + pp * h; var n := s + u * d
		if m.y < y0: m = Hero.off_floor(s, m, n, y0); pp = m - s - u * (m - s).dot(u); pp = pp if pp.length_squared() > 1e-6 else pole   # (lying down: the elbow or the knee kept off the ground)
		P[L[1]] = m; P[L[2]] = n; G[L[0]] = ElderArt.frame(m - s, pp) * _fr[i * 2]; G[L[1]] = ElderArt.frame(n - m, pp) * _fr[i * 2 + 1]

	func _pose(dt: float, eye: Vector3, aimed: bool) -> void:
		var s := vel.length() / float(e.scale); var go := run_k; var sw := cos(TAU * ph) * go; var k := up * up * (3.0 - 2.0 * up); var br := sin(clock * 1.9) * 0.012; var fl: float = e.upper.rotation.x if e.upper != null else 0.0
		# the hips: over his feet, down as far as a planted leg asks, up and down with each step
		var bob := -(0.008 + 0.02 * go) * cos(2.0 * TAU * (ph - 0.16)) * clampf(go * 3.0, 0.0, 1.0)
		var hp := Vector3(0.0, 0.955 - 0.016 - 0.03 * go - 0.03 * k + bob, -0.015 + 0.02 * k)
		var f0 := _own(at[0]); var f1 := _own(at[1])
		if not moving: hp.x += (f0.x + f1.x) * 0.5 + 0.02 * sin(clock * 0.43) * (1.0 - k); hp.z += (f0.z + f1.z) * 0.5
		else: hp.x += 0.018 * go * sin(TAU * (ph + 0.08)) * (1.0 - 0.5 * go)
		var hb := Basis.from_euler(Vector3(0.03 + 0.05 * go, hip_y + 0.10 * sw, 0.03 * go * sin(TAU * (ph + 0.05))))
		var ank: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]; var need := 0.0
		for i in 2:
			var sg := 1.0 if i == 0 else -1.0; var o := f0 if i == 0 else f1; var fy := wrapf(turned[i] - float(e.yaw), -PI, PI) - sg * TOE_OUT * 0.55 * go; var a := tilt[i]; var ca := cos(a); var sa := sin(a); var fd := Basis(Vector3.UP, fy + sg * TOE_OUT).z
			var ahead := BALL - BALL * ca + ANKLE * sa if a > 0.0 else -0.055 + 0.055 * ca + ANKLE * sa; var high := ANKLE * ca + (BALL * sa if a > 0.0 else -0.055 * sa)
			ank[i] = Vector3(o.x, maxf(o.y, 0.0) + lift[i] + high, o.z) + fd * ahead
			G[B_FTL if i == 0 else B_FTR] = Basis(Vector3.UP, fy) * Basis(Vector3(cos(sg * TOE_OUT), 0.0, -sin(sg * TOE_OUT)), a)
			G[B_TOEL if i == 0 else B_TOER] = Basis(Vector3.UP, fy) * Basis(Vector3(cos(sg * TOE_OUT), 0.0, -sin(sg * TOE_OUT)), minf(a, 0.0) + (a * 0.6 if not on[i] and a > 0.0 else 0.0))
			var j := hp + hb * _off[B_THL if i == 0 else B_THR]; var r2 := 0.8150 * 0.8150 - Vector2(j.x - ank[i].x, j.z - ank[i].z).length_squared()
			if on[i]: need = maxf(need, j.y - ank[i].y - sqrt(maxf(r2, 0.04)))
		drop = maxf(need, lerpf(drop, need, 1.0 - exp(-dt * 12.0))); hp.y -= minf(drop, 0.2)
		P[B_HIPS] = hp; G[B_HIPS] = hb
		# the trunk: an old man's stoop, forward as he jogs, square behind the pistol as he aims
		var want := 0.0; var wp := 0.0; var pt := 0.0; var sy := 0.0
		if aimed:
			var to := _own(eye); var flat := Vector2(to.x, to.z).length()
			if e.alert and flat > 0.3: want = clampf(atan2(to.x, to.z), -1.1, 1.1); wp = clampf(-atan2(to.y - 1.7, flat), -0.5, 0.5); pt = clampf(atan2(to.y - 0.35 - 1.59, flat), -0.6, 0.6); sy = clampf(want, -0.35, 0.35)
			else:
				gaze_t -= dt
				if gaze_t <= 0.0: gaze_t = rng.randf_range(1.4, 5.0); gaze = rng.randf_range(-0.7, 0.7)
				want = gaze
		look = lerpf(look, want, 1.0 - exp(-dt * 6.0)); pitch = lerpf(pitch, pt, 1.0 - exp(-dt * 10.0)); side = lerpf(side, sy, 1.0 - exp(-dt * 12.0))
		var ct := -hip_y - 0.10 * sw - 0.13 * sw + side * 0.5 * k + sx[S_TURN]; var lean := 0.045 + 0.09 * go + 0.055 * k + br * 0.5 + fl * 0.55 - sx[S_BACK] - pitch * 0.25 * k
		_on(B_SPINE, Basis.from_euler(Vector3(lean * 0.5 - 0.03, ct * 0.45, sx[S_ROLL] * 0.5 - hb.x.y * 0.6))); _on(B_CHEST, Basis.from_euler(Vector3(lean * 0.6 + br, ct * 0.55, sx[S_ROLL] * 0.5 - hb.x.y * 0.4)))
		var bend := lean + 0.02 + 0.05 * go; _on(B_NECK, Basis.from_euler(Vector3(0.05 + 0.06 * k - bend * 0.35 + wp * 0.3, (look - ct - hip_y) * 0.4, 0.0)))
		_on(B_HEAD, Basis.from_euler(Vector3(-bend * 0.55 - 0.02 + 0.02 * k + wp * 0.7 + sx[S_NOD] + 0.02 * go * sin(2.0 * TAU * ph), (look - ct - hip_y) * 0.6 + sx[S_HTURN], -0.05 * k + sx[S_ROLL] * 0.5)))
		_on(B_KNOT, Basis.from_euler(Vector3(clampf(-sx[S_KNOT] + 0.05 * go * sin(2.0 * TAU * ph + 1.0), -0.7, 0.9), 0.0, 0.0))); _on(B_BOW, Basis.from_euler(Vector3(clampf(sx[S_BOW] * 0.7 - 0.08 * go * absf(sw), -0.7, 0.35), 0.0, 0.0)))
		_on(B_CLAVL, Basis.from_euler(Vector3(0.0, -0.20 * k - 0.05 * sw, 0.07 * k + br))); _on(B_CLAVR, Basis.from_euler(Vector3(0.0, 0.26 * k - 0.05 * sw, -0.09 * k - br)))
		_on(B_UAL, Basis.IDENTITY); _on(B_UAR, Basis.IDENTITY)
		_arms(k, go, sw); _legs(ank); _cloth()

	## the pistol's three axes: his left, its top, its muzzle
	static func _axes(d: Vector3, u: Vector3) -> Basis:
		var z := d.normalized(); var y := (u - z * u.dot(z)).normalized(); return Basis(y.cross(z), y, z)

	func _arms(k: float, go: float, sw: float) -> void:
		var hang := Quaternion(_axes(HANG_D, HANG_U)); var run := Quaternion(_axes(RUN_D + Vector3(0, 0.25 * sw, 0), RUN_U)); var g := HANG_G.lerp(RUN_G + Vector3(0.03 * sw, 0.055 * sw, 0.15 * sw), go); var q := hang.slerp(run, go); var wide := P[B_CHEST] - (REST[B_CHEST] as Vector3)
		g += Vector3(wide.x, wide.y * 0.8, wide.z)
		var pr := Vector3(-0.35, -0.12, -1.0).lerp(Vector3(-0.55, -0.3, -0.85), go); var pl := Vector3(0.35, -0.12, -1.0).lerp(Vector3(0.5, -0.25, -0.9), go)
		if up > 0.0:   # across the belly into both hands, then out: one sweep through the two
			var a := pitch + sx[S_KICK]; var ad := Vector3(sin(side) * cos(a), sin(a), cos(side) * cos(a)); var ag := AIM_G + Vector3(wide.x * 0.6 + side * 0.42, sin(pitch) * 0.45 + sx[S_KICK] * 0.10, -absf(sin(pitch)) * 0.08) - ad * sx[S_PUSH] * 1.0
			var aq := Quaternion(_axes(ad, Vector3(-0.06, 1.0, 0.0))); var bq := Quaternion(_axes(BELLY_D, BELLY_U)); var bg := BELLY_G + wide
			var t := up; var m := clampf(t * 1.9, 0.0, 1.0); m = m * m * (3.0 - 2.0 * m); var o := clampf((t - 0.38) / 0.62, 0.0, 1.0); o = o * o * (3.0 - 2.0 * o)
			g = g.lerp(bg, m).lerp(ag, o); q = q.slerp(bq, m).slerp(aq, o); pr = pr.lerp(Vector3(-0.75, -0.85, -0.2), m); pl = pl.lerp(Vector3(0.6, -1.0, -0.1), m)
		var R := Basis(q); var H := R * _axes(BORE, GUN_UP).transposed(); var rw := g - H * (GRIP - (REST[B_HANDR] as Vector3))
		_limb(1, rw, pr); G[B_HANDR] = H; P[B_HANDR] = P[LIMBS[1][2]]
		# the left: by itself, or on the pistol
		var f := HANG_LF.lerp(RUN_LF + Vector3(0, -0.35 * sw, 0), go); var p := HANG_LP.lerp(RUN_LP, go); var lw := HANG_L.lerp(RUN_L + Vector3(-0.03 * sw, -0.05 * sw, -0.17 * sw), go) + Vector3(wide.x, wide.y * 0.8, wide.z); var hold := smoothstep(0.22, 0.62, up)
		var L0 := _axes2(HAND_L[0], HAND_L[1]).transposed(); var lh := Quaternion(_axes2(f, p) * L0)
		var fi := 0.22 + 0.18 * go + 0.03 * sin(clock * 0.8)
		if hold > 0.0:
			var gx := _axes_now(H); var hq := Quaternion(_axes2(gx * HOLD_F, gx * HOLD_P) * L0); var hb := Basis(hq); var palm := P[B_HANDR] + H * (GRIP - (REST[B_HANDR] as Vector3)) + gx * HOLD_AT; var hw := palm - hb * ((HAND_L[0] as Vector3) * PALM + (HAND_L[1] as Vector3) * PALM_IN)
			lw = lw.lerp(hw, hold); lh = lh.slerp(hq, hold)
		_limb(0, lw, pl); var HL := Basis(lh); G[B_HANDL] = HL
		var ax := (HAND_L[0] as Vector3).cross(HAND_L[1]).normalized()   # (what the left fingers close about)
		var tw := ax * (0.05 * (1.0 - hold)) + HOLD_T * hold; _on(B_F1L, Basis(ax, lerpf(fi, HOLD_1, hold))); _on(B_F2L, Basis(ax, lerpf(fi * 1.2, HOLD_2, hold))); _on(B_THUMB, Basis(tw.normalized(), tw.length()))
		_on(B_TRIG, Basis((HAND_R[1] as Vector3).cross(HAND_R[0]).normalized(), -0.20 * pull))
		if not loose: _on(B_GUN, Basis.IDENTITY)
		P[B_SLIDE] = P[B_GUN] + G[B_GUN] * (BORE * slide); G[B_SLIDE] = G[B_GUN]
		_helpers()

	static func _axes2(f: Vector3, p: Vector3) -> Basis:
		var x := f.normalized(); var y := (p - x * p.dot(x)).normalized(); return Basis(x, y, x.cross(y))
	## the pistol's axes now, the hand that holds it turned as H
	static func _axes_now(H: Basis) -> Basis: return H * _axes(BORE, GUN_UP)

	## what goes half way with its neighbours: the shoulders' caps, the forearms' twist, and the sleeves, which hang whichever way the arm is
	func _helpers() -> void:
		for i in 2:
			var c := B_CLAVL if i == 0 else B_CLAVR; var ua: int = LIMBS[i][0]; var fa: int = LIMBS[i][1]; var ha: int = LIMBS[i][2]; var so := B_SHOL if i == 0 else B_SHOR; var ft := B_FATL if i == 0 else B_FATR; var sl := B_SLVL if i == 0 else B_SLVR
			P[so] = P[ua]; G[so] = Basis(G[c].get_rotation_quaternion().slerp(G[ua].get_rotation_quaternion(), 0.5))
			var x0 := ((REST[ha] as Vector3) - (REST[fa] as Vector3)).normalized(); var qr := (G[fa].transposed() * G[ha]).get_rotation_quaternion(); var tw := 2.0 * atan2(Vector3(qr.x, qr.y, qr.z).dot(x0), qr.w); tw = wrapf(tw, -PI, PI)
			P[ft] = P[fa] + G[fa] * _off[ft]; G[ft] = G[fa] * Basis(x0, tw * 0.5)
			var d := (P[ha] - P[fa]).normalized(); var sg := 1.0 if i == 0 else -1.0; var dn := Vector3(0.10 * sg - sx[S_SLVX], -1.0, -0.12 + sx[S_SLV]) + Vector3(0.35 * sg, 0.0, -0.5) * smoothstep(0.80, 1.0, -d.y)
			var dn0 := Vector3(0.10 * sg, -1.0, -0.12)
			P[sl] = P[fa]; G[sl] = ElderArt.frame(d, dn) * ElderArt.frame(x0, dn0).transposed()
			var d0 := (P[fa] - P[ua]).normalized(); var bent := clampf(1.0 - d0.dot(d), 0.0, 1.0)   # (a wide sleeve falls in about an arm that hangs, and lies close round the point of a bent elbow)
			slim[i * 3] = 1.0 - 0.10 * smoothstep(0.45, 0.95, -d0.y) - 0.40 * bent; slim[i * 3 + 1] = 1.0 - 0.05 * smoothstep(0.55, 1.0, -d.y) - 0.18 * bent; slim[i * 3 + 2] = 1.0 - 0.30 * bent

	func _legs(ank: Array[Vector3]) -> void:
		for i in 2:
			var th: int = LIMBS[i + 2][0]; var sh: int = LIMBS[i + 2][1]; var ft: int = LIMBS[i + 2][2]; var hi := B_HIPL if i == 0 else B_HIPR; var kn := B_KNEEL if i == 0 else B_KNEER; var toe := B_TOEL if i == 0 else B_TOER
			var tf := G[ft]; var tt := G[toe]; P[th] = P[B_HIPS] + G[B_HIPS] * _off[th]
			_limb(i + 2, ank[i], G[B_HIPS].z + tf.z * 0.6 + G[B_HIPS].x * (0.16 if i == 0 else -0.16)); G[ft] = tf; G[toe] = tt; P[toe] = P[ft] + tf * _off[toe]
			P[hi] = P[th]; G[hi] = Basis(G[B_HIPS].get_rotation_quaternion().slerp(G[th].get_rotation_quaternion(), 0.5)); P[kn] = P[sh]; G[kn] = Basis(G[th].get_rotation_quaternion().slerp(G[sh].get_rotation_quaternion(), 0.5))

	## the coat's skirt: each corner pushed out by the thigh under it, and swinging after him
	func _cloth() -> void:
		var I := G[B_HIPS].transposed()
		for i in 2:
			var d := I * (P[LIMBS[i + 2][1]] - P[LIMBS[i + 2][0]]); var a := atan2(-d.z, -d.y); var sg := 1.0 if i == 0 else -1.0; var out := atan2(d.x * sg, -d.y) - 0.08; var f := sx[S_SKIRT] * 0.6
			_on(B_SKFL if i == 0 else B_SKFR, Basis.from_euler(Vector3(minf(a * 0.72 + 0.02, 0.06) + clampf(f, -0.25, 0.12), 0.0, clampf(out, 0.0, 0.5) * 0.6 * sg)))
			_on(B_SKBL if i == 0 else B_SKBR, Basis.from_euler(Vector3(maxf(a * 0.72 - 0.02, -0.06) + clampf(f, -0.12, 0.3), 0.0, clampf(out, 0.0, 0.5) * 0.6 * sg)))

	const SLEEVE := {B_UAL: 0, B_SLVL: 1, B_FAL: 2, B_UAR: 3, B_SLVR: 4, B_FAR: 5}   # (slim's places)
	## all that is across u made k as wide, along it left as it is
	static func _narrow(u: Vector3, k: float) -> Basis:
		var a := u * (1.0 - k); return Basis(u * a.x + Vector3(k, 0, 0), u * a.y + Vector3(0, k, 0), u * a.z + Vector3(0, 0, k))

	## the bones out to the shader, and what is drawn beside him
	func _skin(real: float) -> void:
		for b in NB:
			var bs := G[b]
			var q: int = SLEEVE.get(b, -1)
			if q >= 0 and slim[q] < 0.999: bs = bs * _narrow(_arm0[q / 3 * 2 + (0 if q % 3 == 0 else 1)], slim[q])
			var X := bs.x; var Y := bs.y; var Z := bs.z; var o := P[b] - bs * (REST[b] as Vector3); var k := b * 3
			rows[k] = Vector4(X.x, Y.x, Z.x, o.x); rows[k + 1] = Vector4(X.y, Y.y, Z.y, o.y); rows[k + 2] = Vector4(X.z, Y.z, Z.z, o.z)
		send(rows, real)
		if lens.visible: lens.transform = Transform3D(G[B_HEAD], P[B_HEAD] - G[B_HEAD] * (REST[B_HEAD] as Vector3))

	# ---- his shot ----
	func muzzle() -> Vector3: return _world(P[B_GUN] + G[B_GUN] * (MUZZLE - (REST[B_GUN] as Vector3)))
	func bore() -> Vector3: return Basis(Vector3.UP, e.yaw) * (G[B_GUN] * BORE)

	## a round has gone off (Enemies._fight): the slide back, the kick up his arms, and near enough to see it the film's ball of
	## fire, the smoke rolling on ahead of it, the brass case spinning up; the smoke curling off the muzzle afterwards
	func shot() -> void:
		shots += 1; slide_t = 0.0; sv[S_KICK] += 3.1; sv[S_PUSH] += 1.15; sv[S_BACK] += 0.75; sv[S_NOD] -= 0.5; sv[S_TURN] += rng.randf_range(-0.25, 0.25); sv[S_SLV] -= 2.4
		if fx == null or not e.g.visible or _away() > FIRE_R: return
		var m := muzzle(); var d := bore(); var k: float = e.scale; var few: bool = phone or _away() > 24.0
		fire = 1.0; wisp = 1.5; wisp_n = 0.12
		fx.glow(m + d * 0.10 * k, d * 1.6, 0.09, 0.26 * k, 0.42 * k, Color(1.0, 0.93, 0.7, 0.95))
		for j in (4 if few else 9):   # the fire: white hot at the muzzle, orange tongues beyond, torn at its edge
			var t := (j + 1.0) / (4.0 if few else 9.0); var r := Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.8, 1), rng.randf_range(-1, 1)) * (0.05 + 0.11 * t) * k
			fx.glow(m + d * (0.08 + 0.52 * t) * k + r, d * rng.randf_range(1.2, 3.4) + r * 5.0, rng.randf_range(0.10, 0.21), rng.randf_range(0.18, 0.30) * k, rng.randf_range(0.30, 0.46) * k, Color(1.0, rng.randf_range(0.45, 0.68), 0.16, 0.8), 0.0, 3.0)
		for j in (3 if few else 9):
			fx.glow(m + d * 0.2, d * rng.randf_range(4.0, 11.0) + Vector3(rng.randf_range(-2.4, 2.4), rng.randf_range(-1.4, 2.6), rng.randf_range(-2.4, 2.4)), rng.randf_range(0.16, 0.42), 0.035, 0.012, Color(1.0, 0.78, 0.4, 1.0), 7.0, 1.2)
		smoke = 0.075
		if not phone and _away() < 14.0: _eject()

	## the smoke the fire leaves as it goes out, grey and a little blue: a ball of it at first, then rolling on ahead and opening
	## as a ring does, so that from where he aims (your eyes) his face is soon seen through the middle of it
	func _smoke() -> void:
		var m := muzzle(); var d := bore(); var k: float = e.scale; var few: bool = phone or _away() > 24.0
		var sx := d.cross(Vector3.UP).normalized(); var sy := sx.cross(d); var ns := 4 if few else 13; var turn := rng.randf() * TAU
		for j in (1 if few else 3): fx.dust(m + d * (0.16 + 0.16 * j) * k, d * rng.randf_range(1.4, 2.4) + Vector3(0, 0.3, 0), rng.randf_range(0.26, 0.4), 0.2 * k, rng.randf_range(0.46, 0.6) * k, Color(SMOKE.r, SMOKE.g, SMOKE.b, 0.5), rng.randf() * TAU, -0.12, 2.6)
		for j in ns:
			var a := turn + TAU * (j + rng.randf_range(-0.3, 0.3)) / ns; var r := sx * cos(a) + sy * sin(a)
			fx.dust(m + (d * rng.randf_range(0.1, 0.5) + r * 0.07) * k, (d * rng.randf_range(0.7, 2.7) + r * rng.randf_range(0.95, 1.7)) * k + Vector3(0, 0.3, 0), rng.randf_range(0.7, 1.3), 0.17 * k, rng.randf_range(0.45, 0.75) * k, Color(SMOKE.r, SMOKE.g, SMOKE.b, 0.55), rng.randf() * TAU, -0.12, 2.6)

	## the spent case: up out of the slide, over to his right, turning as it goes, down on the ground
	func _eject() -> void:
		if shell.size() < 3:
			var c := MeshInstance3D.new(); c.mesh = ElderArt._case; c.material_override = ElderArt._case_mat; c.top_level = true; c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; e.g.add_child(c); shell.push_back([c, Vector3.ZERO, 9.0, Vector3.ZERO])
		shell_n = (shell_n + 1) % shell.size(); var q: Array = shell[shell_n]; var B := Basis(Vector3.UP, e.yaw); var n: MeshInstance3D = q[0]
		n.global_transform = Transform3D(Basis.from_euler(Vector3(1.4, rng.randf() * TAU, 0.0)), _world(P[B_GUN] + G[B_GUN] * (PORT - (REST[B_GUN] as Vector3)))); n.visible = true
		q[1] = B * Vector3(rng.randf_range(-1.5, -0.7), rng.randf_range(1.9, 2.7), rng.randf_range(-0.5, 0.3)); q[2] = 0.0; q[3] = Vector3(rng.randf_range(12, 26), rng.randf_range(-8, 8), rng.randf_range(-14, 14))

	## each frame: the case in the air, the last of the fire's light on him, the thread of smoke off the muzzle
	func _bits(dt: float) -> void:
		for q: Array in shell:
			if q[2] > 1.6: continue
			q[2] += dt; var n: MeshInstance3D = q[0]; var v: Vector3 = q[1]; v.y -= 9.8 * dt; var p := n.global_position + v * dt; var fl: float = (e.pos as Vector3).y + 0.008
			if p.y < fl: p.y = fl; v = Vector3(v.x * 0.45, absf(v.y) * 0.3, v.z * 0.45); q[3] = (q[3] as Vector3) * 0.4
			q[1] = v; n.global_position = p; var w: Vector3 = q[3]; n.global_basis = Basis.from_euler(w * dt) * n.global_basis
			if q[2] > 1.6: n.visible = false
		if fire > 0.0:
			fire = maxf(0.0, fire - dt / 0.17); var p := P[B_GUN] + G[B_GUN] * (MUZZLE + BORE * 0.22 - (REST[B_GUN] as Vector3)); mat.set_shader_parameter("fire", Vector4(p.x, p.y, p.z, 1.5 * fire * fire))
		if smoke > 0.0:
			smoke -= dt
			if smoke <= 0.0 and fx != null: _smoke()
		if wisp > 0.0 and fx != null:
			wisp -= dt; wisp_n -= dt
			if wisp_n <= 0.0 and _away() < 16.0 and e.g.visible and not loose:
				wisp_n = 0.075; var a := wisp / 1.5; fx.dust(muzzle(), Vector3(0.10 * sin(clock * 5.0), rng.randf_range(0.32, 0.5), 0.10 * cos(clock * 4.0)), rng.randf_range(0.8, 1.3), 0.03, rng.randf_range(0.12, 0.2), Color(SMOKE.r, SMOKE.g, SMOKE.b, 0.5 * a), rng.randf() * TAU, -0.1, 1.0)

	## a shot has struck him (Enemies.damage): he starts away from it, his head thrown back if it was that
	func hit(p: Vector3, dir: Vector3, weak: bool, dmg: float, _fx) -> void:
		var k := clampf(dmg / 45.0, 0.35, 1.3); var y: float = e.yaw; var dl := dir.x * cos(y) - dir.z * sin(y); var df := dir.x * sin(y) + dir.z * cos(y); var o := _own(p); struck = Vector3(dl, 0.0, df)
		sv[S_BACK] -= df * 3.6 * k; sv[S_ROLL] -= dl * 2.2 * k; sv[S_TURN] += (dl * signf(o.z + 0.01) * 1.6 + df * -clampf(o.x / 0.2, -1.0, 1.0) * 2.6) * k; sv[S_KICK] += rng.randf_range(-1.6, 2.2) * k; sv[S_SLV] += df * 3.0 * k
		if weak: sv[S_NOD] += df * 5.5 * k; sv[S_HTURN] += dl * 5.0 * k
		else: sv[S_NOD] -= df * 1.6 * k

	# ---- his death ----
	const FOOT := [Vector3(0, -0.092, -0.062), Vector3(0, -0.092, 0.180), Vector3(0, -0.050, 0.197), Vector3(0, 0.016, 0.05)]   # (a boot's corners from its ankle)
	## he goes down (Enemies.update_dying, each frame): shot from the front his knees give and he goes over backwards; from
	## behind, down on his knees and on to his face; the pistol slips from his hand. He lies there till he sinks
	func fall(dt: float) -> void:
		clock += dt; tick += 1; shade(); _mesh(); _bits(dt); every = 0.0
		if fell < 0.0:
			fell = 0.0; way = e.fall_dir; p0 = P.duplicate(); g0.clear(); loose = false
			for b in NB: g0.push_back(G[b].get_rotation_quaternion())
			over = clampf(struck.x * 1.2, -1.0, 1.0) * 0.5 + rng.randf_range(-0.3, 0.3)
		if fell > 1.5: return
		fell += dt; _springs(minf(dt, 0.05)); _lie(fell); _skin(0.0)

	## where he is t seconds into his fall
	func _lie(t: float) -> void:
		var bk := way < 0.0; var T := 0.62 if bk else 0.74; var u := clampf(t / T, 0.0, 1.0); var dn := u * u * (1.6 - 0.6 * u); var end := clampf((t - T) / 0.3, 0.0, 1.0); var jar := 0.035 * sin(PI * end) * (1.0 - end)
		if u >= 1.0 and not thud:
			thud = true
			if fx != null and _away() < 40.0:
				for j in (3 if phone else 8): fx.dust(_world(Vector3(rng.randf_range(-0.4, 0.4), 0.05, way * rng.randf_range(0.0, 1.1))), Vector3(rng.randf_range(-0.9, 0.9), rng.randf_range(0.15, 0.6), rng.randf_range(-0.9, 0.9)), rng.randf_range(0.5, 0.9), 0.15, rng.randf_range(0.4, 0.7), Color(0.74, 0.77, 0.82, 0.22), rng.randf() * TAU)
		var h0 := p0[B_HIPS]; var kn := smoothstep(0.0, 0.42, t); var hp: Vector3; var nod := 0.0
		if bk: hp = Vector3(h0.x + over * 0.10 * dn, lerpf(h0.y, 0.148, dn) + jar, h0.z - 0.50 * smoothstep(0.0, 1.0, u)); nod = -1.50 * smoothstep(0.10, 1.0, u)
		else:   # first down on the knees
			hp = h0.lerp(Vector3(h0.x, 0.47, h0.z + 0.10), kn * kn); var v := smoothstep(0.36, 1.0, u); v = v * v; hp = hp.lerp(Vector3(h0.x + over * 0.12, 0.170, h0.z + 0.50), v); hp.y += jar; nod = 0.22 * kn + 1.27 * v
		var fin := Quaternion(Basis.from_euler(Vector3(nod, over * 0.35 * dn, over * (0.30 if bk else 0.22) * dn), EULER_ORDER_YXZ)); var tq := g0[B_HIPS].slerp(Quaternion.IDENTITY, dn); var hb := Basis(fin * tq); P[B_HIPS] = hp; G[B_HIPS] = hb
		var loc := func(b: int) -> Quaternion: return g0[PARENT[b]].inverse() * g0[b]
		var lp := smoothstep(0.0, 0.8, u); var arch := sin(PI * minf(u * 1.15, 1.0))
		_on(B_SPINE, Basis((loc.call(B_SPINE) as Quaternion).slerp(Quaternion(Basis.from_euler(Vector3((-0.10 if bk else 0.05) * arch - (0.0 if bk else 0.05), 0.0, over * 0.12))), lp)) * Basis(Vector3.RIGHT, -sx[S_BACK] * 0.6)); _on(B_CHEST, Basis((loc.call(B_CHEST) as Quaternion).slerp(Quaternion(Basis.from_euler(Vector3((0.20 if bk else -0.05) * arch - (0.02 if bk else 0.02), over * 0.10, over * 0.12))), lp)))
		var hn := smoothstep(0.55, 1.0, u); var hr := signf(over + 0.001)
		_on(B_NECK, Basis((loc.call(B_NECK) as Quaternion).slerp(Quaternion(Basis.from_euler(Vector3(0.45 * arch - 0.10 * hn, hr * 0.25 * hn, 0.0) if bk else Vector3(0.30 * arch - 0.28 * hn, hr * 0.45 * hn, 0.0))), lp))); _on(B_HEAD, Basis((loc.call(B_HEAD) as Quaternion).slerp(Quaternion(Basis.from_euler(Vector3(0.45 * arch - 0.12 * hn + jar * 2.0, hr * 0.42 * hn, 0.0) if bk else Vector3(0.25 * arch - 0.18 * hn, hr * 0.75 * hn, 0.0))), lp)) * Basis(Vector3.RIGHT, sx[S_NOD] * 0.6))
		_on(B_KNOT, Basis.IDENTITY); _on(B_BOW, Basis(Vector3.RIGHT, -0.15 * dn if bk else 0.1)); _on(B_CLAVL, Basis.IDENTITY); _on(B_CLAVR, Basis.IDENTITY); _on(B_UAL, Basis.IDENTITY); _on(B_UAR, Basis.IDENTITY)
		# the legs: the feet slide out from under him; or stay behind, the toes laid back
		var ank: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
		for i in 2:
			var ft: int = LIMBS[i + 2][2]; var toe := B_TOEL if i == 0 else B_TOER; var sg := 1.0 if i == 0 else -1.0; var bent := (i == 0) == (over > 0.0); var a := p0[ft]; var q := g0[ft]; var to: Vector3; var tq2: Quaternion; var w := smoothstep(0.30, 1.0, u)
			if bk: to = Vector3(hp.x + sg * (0.20 if bent else 0.15), 0.092, h0.z - 0.50 + (0.50 if bent else 0.73)); tq2 = Quaternion(Basis.from_euler(Vector3(0.0 if bent else -0.75, sg * 0.45, 0.0), EULER_ORDER_YXZ)); to.y = 0.092
			else: to = Vector3(hp.x + sg * (0.19 if bent else 0.13), 0.105, h0.z + 0.50 - (0.70 if bent else 0.785)); tq2 = Quaternion(Basis.from_euler(Vector3(2.45, sg * 0.35, 0.0), EULER_ORDER_YXZ)); w = smoothstep(0.05, 0.85, u)
			ank[i] = a.lerp(to, w) + Vector3(0.0, 0.07 * sin(PI * w) * (1.0 if bk else 0.4), 0.0); G[ft] = Basis(q.slerp(tq2, w)); G[toe] = G[ft]; ank[i].y = maxf(ank[i].y, -ElderArt.lowest(G[ft], FOOT))
			var th: int = LIMBS[i + 2][0]; P[th] = P[B_HIPS] + G[B_HIPS] * _off[th]; var tf := G[ft]
			_limb(i + 2, ank[i], (Vector3(sg * (0.35 if bent else 0.12), 1.0, 0.5) if bk else Vector3(sg * 0.4, -0.35, 1.0)).lerp(Vector3(sg * 0.1, 0.0, 1.0), 1.0 - u), 0.055 if u > 0.3 else -9.0); G[ft] = tf; G[toe] = tf; P[toe] = P[ft] + tf * _off[toe]
			var hi := B_HIPL if i == 0 else B_HIPR; var kb := B_KNEEL if i == 0 else B_KNEER; var sh: int = LIMBS[i + 2][1]
			P[hi] = P[th]; G[hi] = Basis(G[B_HIPS].get_rotation_quaternion().slerp(G[th].get_rotation_quaternion(), 0.5)); P[kb] = P[sh]; G[kb] = Basis(G[th].get_rotation_quaternion().slerp(G[sh].get_rotation_quaternion(), 0.5))
		# the arms: thrown up as he goes, then down where they fall
		var al := smoothstep(0.0, 1.0, u); var sp := P[B_CHEST]
		for i in 2:
			var sg := 1.0 if i == 0 else -1.0; var ha: int = LIMBS[i][2]; var wide := (i == 0) == (over > 0.0); var sh := P[LIMBS[i][0]]; var to: Vector3; var f: Vector3; var p: Vector3
			if bk: to = Vector3(sh.x + sg * (0.44 if wide else 0.33), 0.058, sh.z + (-0.18 if wide else 0.34)); f = Vector3(sg * 0.8, 0.0, -0.5 if wide else 0.6); p = Vector3(0.1 * sg, 1.0, 0.1)
			else: to = Vector3(sh.x + sg * (0.20 if wide else 0.30), 0.080, sh.z + (0.42 if wide else -0.26)); f = Vector3(-0.25 * sg, 0.0, 0.95 if wide else -0.9); p = Vector3(0.1 * sg, -1.0, 0.1)
			var q1 := Quaternion(_axes2(f, p) * _axes2(HAND_L[0] if i == 0 else HAND_R[0], HAND_L[1] if i == 0 else HAND_R[1]).transposed())
			var rel := p0[ha] - p0[B_CHEST]; var fly := sp + G[B_CHEST] * (g0[B_CHEST].inverse() * rel); fly = fly.lerp(sh + Vector3(sg * 0.32, 0.25, 0.25), 0.7 * arch); fly.y = maxf(fly.y, 0.05)
			_limb(i, fly.lerp(to, al * al), Vector3(sg * 0.6, -0.5, 0.0) if bk else Vector3(sg * 1.0, 0.3, -0.2), (0.112 if bk else 0.065) if u > 0.3 else -9.0); G[ha] = Basis((G[B_CHEST].get_rotation_quaternion() * g0[B_CHEST].inverse() * g0[ha]).slerp(q1, al))
		var ax := (HAND_L[0] as Vector3).cross(HAND_L[1]).normalized(); _on(B_F1L, Basis(ax, 0.25 if bk else 0.05)); _on(B_F2L, Basis(ax, 0.35 if bk else 0.10)); _on(B_THUMB, Basis(ax, 0.05)); _on(B_TRIG, Basis.IDENTITY)
		_helpers(); _cloth(); _slip(t)
		for i in 2:   # (what hung loose lies flat on the ground: the sleeves' undersides; the coat's front under him)
			slim[i * 3 + 1] *= 1.0 - 0.34 * al
			if not bk: var sk := B_SKFL if i == 0 else B_SKFR; G[sk] = G[sk] * Basis(Vector3.RIGHT, 0.13 * al)

	## the pistol out of his hand: thrown a little way, turning, down on its side
	var _t := 0.0
	func _slip(t: float) -> void:
		var mid := GRIP + BORE * 0.05 - (REST[B_GUN] as Vector3)
		if t < 0.16 and not loose: _on(B_GUN, Basis.IDENTITY); _t = t
		else:
			if not loose: loose = true; _t = t; gun_q = G[B_HANDR].get_rotation_quaternion(); gun_at = P[B_HANDR] + G[B_HANDR] * mid; gun_v = Vector3(rng.randf_range(-0.9, -0.2), rng.randf_range(0.5, 1.4), (0.5 if way < 0.0 else 1.3) * rng.randf_range(0.6, 1.2)); gun_w = Vector3(rng.randf_range(-6, 6), rng.randf_range(-5, 5), rng.randf_range(-3, 3))
			var dt := t - _t; _t = t
			if not gun_down:
				gun_v.y -= 9.8 * dt; gun_at += gun_v * dt; gun_q = (Quaternion(gun_w.normalized(), gun_w.length() * dt) * gun_q).normalized()
				if gun_at.y < -ElderArt.lowest(Basis(gun_q), ElderArt._gun8): gun_down = true
			else:
				var d := gun_q * BORE; var flat := Vector3(d.x, 0.0, d.z); flat = flat if flat.length_squared() > 0.01 else Vector3.BACK; var y := (gun_q * GUN_UP); var q := Quaternion(_axes(flat, Vector3(0, 0, 0) + flat.cross(Vector3.UP) * (1.0 if y.dot(flat.cross(Vector3.UP)) >= 0.0 else -1.0)) * _axes(BORE, GUN_UP).transposed())
				gun_q = gun_q.slerp(q, 1.0 - exp(-dt * 22.0)); gun_at += Vector3(gun_v.x, 0.0, gun_v.z) * dt * 0.4; gun_v *= exp(-dt * 7.0)
			G[B_GUN] = Basis(gun_q)
			if gun_down: gun_at.y = 0.002 - ElderArt.lowest(G[B_GUN], ElderArt._gun8)   # (on whichever corner is the lowest, till it is flat)
			P[B_GUN] = gun_at - G[B_GUN] * mid
		P[B_SLIDE] = P[B_GUN] + G[B_GUN] * (BORE * slide); G[B_SLIDE] = G[B_GUN]
