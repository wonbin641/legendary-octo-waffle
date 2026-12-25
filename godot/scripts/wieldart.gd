class_name WieldArt
extends RefCounted
## What the yard's sculpted men hold and wear besides their light-sabers ((다음 버전), the owner's: every man of stage 1-2 the
## light-saber man, each with the weapon he had): the player's own guns, a bat, a knife, grenades, a flamethrower, the bomber's
## vest, the helmet. tools/wield/pack.gd makes the meshes (art/wield), each with its plainer levels in it. Here is also how he holds
## each: where on it his hands are, and how he stands with it, waiting, on his guard (or aiming), running. SaberArt poses him by it.

static var _m := {}; static var _sh: Shader = null; static var _hose_sh: Shader = null; static var _hose_mesh: Mesh = null
static func mesh(n: String) -> Mesh:
	if not _m.has(n): _m[n] = load("res://art/wield/%s.res" % n)
	return _m[n]

## the guns' own make (M4Art), as a person's things are drawn: no moon's shadow on them, no fog, less of the soft studio in them than in a gun in your hands
static func mat(kit := "") -> ShaderMaterial:
	if _sh == null:
		_sh = Shader.new(); _sh.code = (M4Art.SHADER % [Gfx.ALBEDO_GLSL, M4Art.STUDIO_GLSL]).replace("stencil_mode write, compare_always, 4;", "stencil_mode write, compare_always, %d;" % MoonShadow.UNSHADOWED).replace("shadows_disabled;", "fog_disabled%s;" % (", shadows_disabled" if Gfx.fplus else "")).replace("uniform float heat = 0.0;", "uniform float flash = 0.0; uniform float heat = 0.0;").replace("+ vec3(0.42, 0.012, 0.004) * hot);", "+ vec3(0.6, 0.35, 0.2) * flash);")
	var m := ShaderMaterial.new(); m.shader = _sh; m.set_shader_parameter("noise_tex", RaceArt.noise_tex()); m.set_shader_parameter("env_k", 0.34)
	if kit == "deagle": M4Art.set_paint(m, {"c": "d9a531", "metal": 0.95, "rough": 0.2}); m.set_shader_parameter("env_k", 0.75)
	return m

static var _hat: ShaderMaterial = null
## a helmet's (stage 1-1): one for all of them
static func hat_mat() -> ShaderMaterial:
	if _hat == null: _hat = mat(); _hat.set_shader_parameter("env_k", 0.6)
	return _hat

## the flamethrower's hose, from the tanks on his back to the gun in his hands: a tube bent between two places, each with a way to go
const HOSE := """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, fog_disabled%s;
stencil_mode write, compare_always, 2;
uniform vec3 pa = vec3(0.0); uniform vec3 pb = vec3(0.0); uniform vec3 ta = vec3(0.0, 0.0, 1.0); uniform vec3 tb = vec3(0.0, 0.0, 1.0); uniform float flash = 0.0;
%s
void vertex() {
	float t = UV.y; float s = 1.0 - t; vec3 c0 = pa + ta; vec3 c1 = pb + tb;
	vec3 p = pa * s * s * s + c0 * 3.0 * s * s * t + c1 * 3.0 * s * t * t + pb * t * t * t; vec3 d = normalize((c0 - pa) * s * s + (c1 - c0) * 2.0 * s * t + (pb - c1) * t * t);
	vec3 x = normalize(cross(d, vec3(0.31, 0.94, 0.12))); vec3 y = cross(d, x); float a = UV.x * 6.2831853; NORMAL = x * cos(a) + y * sin(a); VERTEX = p + NORMAL * (0.0105 + 0.0012 * smoothstep(0.2, 0.5, abs(fract(t * 46.0) - 0.5)));
}
void fragment() { ALBEDO = albedo_of(vec3(0.012, 0.012, 0.013)); ROUGHNESS = 0.55; SPECULAR = 0.4; EMISSION = albedo_of(vec3(0.6, 0.35, 0.2) * flash); }
"""
static func hose() -> Mesh:
	if _hose_mesh == null:
		var v := PackedVector3Array(); var u := PackedVector2Array(); var n := PackedVector3Array(); var ix := PackedInt32Array(); var A := 9; var L := 24
		for j in L + 1:
			for i in A: v.push_back(Vector3(i, j, 0) * 0.001); n.push_back(Vector3.UP); u.push_back(Vector2(float(i) / (A - 1), float(j) / L))
			if j < L:
				for i in A - 1: var o := j * A + i; ix.append_array([o, o + 1, o + A, o + 1, o + A + 1, o + A])
		var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_NORMAL] = n; a[Mesh.ARRAY_TEX_UV] = u; a[Mesh.ARRAY_INDEX] = ix; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); _hose_mesh = m
	return _hose_mesh
static func hose_mat() -> ShaderMaterial:
	if _hose_sh == null: _hose_sh = Shader.new(); _hose_sh.code = HOSE % [", shadows_disabled" if Gfx.fplus else "", Gfx.ALBEDO_GLSL]
	var m := ShaderMaterial.new(); m.shader = _hose_sh; return m
const HOSE_FROM := [Vector3(-0.150, 0.978, -0.225), Vector3(0.0, 0.296, 0.955)]   # (on the tanks, by his right hip: where, and the way it leaves; pack.gd says)

# ---- how each is held ----
## what he has, by the kit Enemies gives him. of: the mesh; at: where a fist closes on it, the right one's and the left one's (its own
## space: the fist's middle, the way out of its thumb's side, the way its knuckles go); mz: its muzzle; open: how far each hand's fingers
## are opened round it (rad: the right one's first joints, second, thumb, then the left one's); flat: which way of its own lies up or
## down once it has fallen (none: it rolls); ends: its corners then; on: what he wears ([mesh, bone]); kick: what a shot does to him
## (his hands back, the muzzle up, his chest back). st: how he stands: waiting, on his guard, running. Of each: his hips, how they and
## then his chest are turned (degrees: down ahead, to his left, over to his side), the thing in his right hand (where that fist's
## middle is, the way the thing points, its up), the ways his elbows point; the left hand by itself, when it is not on the thing (the
## same of its own fist: middle, thumb's way, knuckles' way); the collar bones (degrees: ahead, up; right, left)
const HOLD := {
	"rifle": {"of": "rifle", "at": [[Vector3(0, -0.085, 0.107), Vector3(0, 0.95, -0.31), Vector3(-0.543, -0.261, -0.798)], [Vector3(0, -0.012, -0.135), Vector3(-0.564, 0.454, -0.69), Vector3(0.825, 0.266, -0.499)]], "mz": Vector3(0, 0.004, -0.57), "open": [0.10, 0.0, 0.0, 0.62, 0.30, 0.5], "flat": Vector3.RIGHT, "ends": [Vector3(0, 0.0, -0.55), Vector3(0, -0.1, 0.37), Vector3(0, 0.04, 0.37), Vector3(0, -0.20, 0.0)], "kick": [1.3, 1.0, 0.5],
		"st": [[Vector3(0, 0.925, -0.01), Vector3.ZERO, Vector3(2, -8, 0), [Vector3(-0.163, 1.09, 0.141), Vector3(0.396, -0.484, 0.78), Vector3(0.033, 0.848, 0.529)], Vector3(-0.777, 0.406, -0.482), Vector3(0.546, -0.749, -0.375), null, [0, 0, 6, 0]],
			[Vector3(0, 0.895, 0.0), Vector3(0, -10, 0), Vector3(6, -30, 0), [Vector3(-0.113, 1.412, 0.313), Vector3(0.039, 0.011, 0.999), Vector3(0.042, 0.999, -0.001)], Vector3(-0.932, -0.295, 0.213), Vector3(0.278, -0.744, 0.608), null, [6, 4, 10, 2]],
			[Vector3(0, 0.9, 0), Vector3.ZERO, Vector3(4, -6, 0), [Vector3(-0.145, 1.153, 0.174), Vector3(0.615, 0.384, 0.689), Vector3(-0.352, 0.881, -0.316)], Vector3(-0.508, -0.856, -0.101), Vector3(-0.022, -0.989, 0.147), null, [4, 0, 8, 0]]]},
	"sniper": {"of": "sniper", "at": [[Vector3(0, -0.075, 0.112), Vector3(0, 0.93, -0.36), Vector3(-0.481, -0.317, -0.818)], [Vector3(0, -0.022, -0.115), Vector3(-0.51, 0.451, -0.733), Vector3(0.859, 0.229, -0.457)]], "mz": Vector3(0, 0.006, -0.71), "open": [0.10, 0.0, 0.0, 0.50, 0.25, 0.5], "flat": Vector3.RIGHT, "ends": [Vector3(0, 0.0, -0.69), Vector3(0, -0.12, 0.40), Vector3(0, 0.02, 0.40), Vector3(0, 0.08, 0.0)], "kick": [2.4, 2.4, 1.8],
		"st": [[Vector3(0, 0.925, -0.01), Vector3.ZERO, Vector3(2, -8, 0), [Vector3(-0.166, 1.095, 0.137), Vector3(0.374, -0.44, 0.817), Vector3(0.034, 0.845, 0.533)], Vector3(-0.95, -0.005, -0.313), Vector3(0.714, -0.55, -0.434), null, [0, 0, 6, 0]],
			[Vector3(0, 0.895, 0.0), Vector3(0, -14, 0), Vector3(5, -34, 0), [Vector3(-0.114, 1.409, 0.326), Vector3(0.08, 0.028, 0.996), Vector3(0.053, 0.999, 0)], Vector3(-0.905, -0.324, -0.276), Vector3(0.537, -0.808, 0.243), null, [6, 4, 10, 2]],
			[Vector3(0, 0.9, 0), Vector3.ZERO, Vector3(4, -6, 0), [Vector3(-0.146, 1.15, 0.176), Vector3(0.589, 0.43, 0.684), Vector3(-0.347, 0.882, -0.319)], Vector3(-0.567, -0.638, -0.521), Vector3(0.275, -0.946, -0.171), null, [4, 0, 8, 0]]]},
	"lmg": {"of": "lmg", "at": [[Vector3(0, -0.08, 0.157), Vector3(0, 0.95, -0.31), Vector3(-0.19, -0.305, -0.933)], [Vector3(0, -0.006, -0.125), Vector3(-0.38, 0.405, -0.832), Vector3(0.925, 0.144, -0.353)]], "mz": Vector3(0, 0.01, -0.63), "open": [0.10, 0.0, 0.0, 0.62, 0.30, 0.5], "flat": Vector3.RIGHT, "ends": [Vector3(0, 0.0, -0.61), Vector3(0, -0.12, 0.44), Vector3(0, 0.03, 0.44), Vector3(0, -0.20, -0.03)], "kick": [0.8, 0.5, 0.4],
		"st": [[Vector3(0, 0.925, -0.01), Vector3.ZERO, Vector3(2, -10, 0), [Vector3(-0.207, 1.064, 0.074), Vector3(0.382, -0.349, 0.856), Vector3(0.043, 0.904, 0.425)], Vector3(-0.564, 0.395, -0.725), Vector3(0.719, -0.524, -0.456), null, [0, 0, 8, 0]],
			[Vector3(0, 0.885, 0.0), Vector3(0, -12, 0), Vector3(7, -34, 0), [Vector3(-0.205, 1.173, 0.105), Vector3(0.104, 0.026, 0.994), Vector3(0.007, 1, -0.003)], Vector3(-0.354, 0.171, -0.919), Vector3(-0.344, -0.834, 0.431), null, [2, 2, 12, 0]],
			[Vector3(0, 0.9, 0), Vector3.ZERO, Vector3(4, -10, 0), [Vector3(-0.19, 1.111, 0.107), Vector3(0.492, 0.105, 0.864), Vector3(-0.143, 0.984, -0.108)], Vector3(-0.469, -0.697, -0.542), Vector3(0.525, -0.707, -0.474), null, [2, 0, 10, 0]]]},
	"deagle": {"of": "deagle", "at": [[Vector3(0, -0.05, 0.024), Vector3(0, 0.985, -0.17), Vector3(-0.36, -0.159, -0.919)], [Vector3(-0.016, -0.066, 0.002), Vector3(-0.136, 0.942, -0.308), Vector3(0.79, -0.084, -0.608)]], "mz": Vector3(0, 0.012, -0.165), "open": [0.10, 0.05, 0.0, 0.42, 0.12, 0.3], "flat": Vector3.RIGHT, "ends": [Vector3(0, 0.01, -0.16), Vector3(0, -0.09, 0.05), Vector3(0, 0.03, 0.06)], "kick": [4.2, 6.0, 1.6], "one": true,
		"st": [[Vector3(0, 0.925, -0.01), Vector3.ZERO, Vector3(1, -3, 0), [Vector3(-0.281, 0.865, 0.118), Vector3(0.001, -0.913, 0.409), Vector3(0.013, 0.361, 0.932)], Vector3(-0.704, -0.379, -0.6), Vector3(0.549, -0.011, -0.836), [Vector3(0.288, 0.833, 0.074), Vector3(-0.388, 0.277, 0.879), Vector3(0.069, -0.942, 0.328)], [0, 0, 0, 0]],
			[Vector3(0, 0.895, 0.0), Vector3(0, -4, 0), Vector3(7, -10, 0), [Vector3(-0.012, 1.467, 0.542), Vector3(0.009, 0.031, 0.999), Vector3(0.003, 1, -0.001)], Vector3(-0.673, -0.572, -0.469), Vector3(0.475, -0.262, -0.84), null, [10, 3, 10, 3]],
			[Vector3(0, 0.9, 0), Vector3.ZERO, Vector3(3, 0, 0), [Vector3(-0.229, 1.14, 0.266), Vector3(0.087, 0.277, 0.957), Vector3(-0.081, 0.886, -0.456)], Vector3(-0.285, -0.915, -0.286), Vector3(0.547, -0.664, -0.51), [Vector3(0.25, 1.12, 0.22), Vector3(-0.246, 0.941, 0.231), Vector3(-0.187, -0.28, 0.942)], [0, 0, 0, 0]]]},
	"flame": {"of": "lance", "at": [[Vector3(0, -0.083, 0.096), Vector3(0, 0.955, -0.296), Vector3(-0.022, -0.296, -0.955)], [Vector3(0, -0.085, -0.221), Vector3(0.035, 0.996, 0.085), Vector3(0.843, 0.016, -0.537)]], "mz": Vector3(0, 0, -0.47), "open": [0.06, 0.0, 0.0, 0.06, 0.0, 0.0], "flat": Vector3.RIGHT, "ends": [Vector3(0, 0.02, -0.45), Vector3(0, 0.02, 0.17), Vector3(0, -0.13, 0.11), Vector3(0, -0.13, -0.22)], "on": [["tanks", 2]], "hose": Vector3(0, 0, 0.17), "kick": [0.0, 0.0, 0.0],
		"st": [[Vector3(0, 0.925, -0.01), Vector3.ZERO, Vector3(3, -10, 0), [Vector3(-0.213, 1.056, 0.08), Vector3(0.515, -0.251, 0.82), Vector3(-0.038, 0.87, 0.492)], Vector3(-0.621, -0.498, -0.605), Vector3(0.511, -0.755, -0.41), null, [0, 0, 8, 0]],
			[Vector3(0, 0.89, 0.0), Vector3(0, -10, 0), Vector3(9, -26, 0), [Vector3(-0.205, 1.12, 0.09), Vector3(0.119, 0.026, 0.993), Vector3(-0.005, 1, 0)], Vector3(-0.053, 0.565, -0.823), Vector3(0.693, -0.574, -0.436), null, [2, 0, 10, 0]],
			[Vector3(0, 0.9, 0), Vector3.ZERO, Vector3(5, -10, 0), [Vector3(-0.196, 1.105, 0.103), Vector3(0.439, 0.103, 0.893), Vector3(-0.165, 0.966, -0.198)], Vector3(-0.267, -0.213, -0.94), Vector3(0.263, -0.924, -0.278), null, [2, 0, 10, 0]]]},
	"bat": {"of": "bat", "open": [0.0, 0.0, 0.0, 0.0, 0.0, 0.0], "flat": Vector3.ZERO, "ends": [Vector3(0, -0.16, 0), Vector3(0, 0.68, 0)], "blow": 0.4575, "late": 0.0925, "wind": 0.36, "cuts": ["swing"],
		"st": [[Vector3(0, 0.925, -0.01), Vector3.ZERO, Vector3(0, -4, 0), [Vector3(-0.252, 1.33, 0.177), Vector3(0.079, 0.78, -0.62), Vector3(-0.102, 0.625, 0.774)], Vector3(0.078, -0.909, -0.41), Vector3(0.232, 0.633, -0.739), [Vector3(0.3, 0.838, 0.08), Vector3(-0.343, 0.31, 0.887), Vector3(0.076, -0.932, 0.355)], [0, 0, 0, 0]],
			[Vector3(0, 0.89, 0.0), Vector3(0, -22, 0), Vector3(8, -34, 0), [Vector3(-0.234, 1.373, 0.13), Vector3(0.049, 0.85, -0.525), Vector3(0.13, 0.516, 0.847)], Vector3(-0.501, -0.844, -0.194), Vector3(-0.238, -0.97, 0.051), [Vector3(-0.239, 1.29, 0.181), Vector3(0.049, 0.85, -0.525), Vector3(-0.955, 0.193, 0.224)], [-6, 6, 14, 2]],
			[Vector3(0, 0.9, 0), Vector3.ZERO, Vector3(3, -10, 0), [Vector3(-0.195, 1.263, 0.236), Vector3(-0.191, 0.883, -0.428), Vector3(-0.023, 0.432, 0.901)], Vector3(0.011, -0.776, -0.631), Vector3(0.319, -0.946, 0.055), [Vector3(-0.177, 1.177, 0.277), Vector3(-0.191, 0.883, -0.428), Vector3(-0.869, 0.051, 0.493)], [2, 2, 10, 0]]]},
	"dagger": {"of": "knife", "open": [0.0, 0.0, 0.0, 0.0, 0.0, 0.0], "flat": Vector3.BACK, "ends": [Vector3(0, -0.066, 0), Vector3(0, 0.244, 0)], "blow": 0.192, "late": 0.128, "wind": 0.17, "pad": 0.8, "cuts": ["stab1", "stab2"], "runs": true,
		"st": [[Vector3(0, 0.925, -0.01), Vector3.ZERO, Vector3(1, -2, 0), [Vector3(-0.3, 0.842, 0.108), Vector3(0.111, 0.268, 0.957), Vector3(-0.065, -0.959, 0.277)], Vector3(-0.548, -0.407, -0.731), Vector3(0.488, 0.074, -0.87), [Vector3(0.299, 0.837, 0.08), Vector3(-0.343, 0.304, 0.889), Vector3(0.084, -0.933, 0.351)], [0, 0, 0, 0]],
			[Vector3(0, 0.875, 0.0), Vector3(0, 6, 0), Vector3(9, 10, 0), [Vector3(-0.225, 1.081, 0.333), Vector3(0.118, 0.802, 0.586), Vector3(0.459, -0.567, 0.684)], Vector3(-0.281, 0.573, -0.769), Vector3(0.614, -0.787, -0.051), [Vector3(0.15, 1.269, 0.33), Vector3(-0.182, 0.889, -0.42), Vector3(-0.52, 0.275, 0.808)], [4, 0, 6, 2]], null]},
	"nade": {"of": "grenade", "open": [0.42, 0.10, 0.35, 0.10, 0.10, 0.1], "flat": Vector3.ZERO, "ends": [Vector3(0, -0.034, 0), Vector3(0, 0.050, 0)], "on": [["pouch", 0]], "blow": 0.0, "cuts": ["throw"], "runs": true,
		"st": [[Vector3(0, 0.925, -0.01), Vector3.ZERO, Vector3(1, -2, 0), [Vector3(-0.295, 0.856, 0.115), Vector3(0.255, 0.375, 0.891), Vector3(-0.039, -0.917, 0.397)], Vector3(-0.562, -0.445, -0.697), Vector3(0.567, -0.371, -0.735), [Vector3(0.299, 0.837, 0.08), Vector3(-0.356, 0.301, 0.885), Vector3(0.079, -0.934, 0.35)], [0, 0, 0, 0]],
			[Vector3(0, 0.90, 0.0), Vector3(0, -8, 0), Vector3(4, -20, 0), [Vector3(-0.265, 1.34, 0.151), Vector3(0.373, 0.847, -0.377), Vector3(0.05, 0.388, 0.92)], Vector3(-0.472, -0.807, -0.355), Vector3(0.042, 0.318, -0.947), [Vector3(0.191, 1.228, 0.37), Vector3(-0.346, 0.922, -0.172), Vector3(-0.329, 0.052, 0.943)], [0, 4, 8, 0]], null,
			[Vector3(0, 0.905, 0.0), Vector3(0, 0, 0), Vector3(9, -4, 0), [Vector3(-0.089, 1.016, 0.214), Vector3(0.877, 0.473, 0.087), Vector3(0.48, -0.872, -0.101)], Vector3(-0.81, 0.433, 0.395), Vector3(0.564, -0.703, -0.432), [Vector3(0.2, 1.15, 0.331), Vector3(-0.37, 0.929, -0.016), Vector3(-0.307, -0.106, 0.946)], [6, 0, 4, 0]]]},
	"bomber": {"of": "", "open": [0.0, 0.0, 0.0, 0.0, 0.0, 0.0], "on": [["vest", 2]], "runs": true,
		"st": [[Vector3(0, 0.925, -0.01), Vector3.ZERO, Vector3(1, 0, 0), [Vector3(-0.300, 0.845, 0.090), Vector3(0.30, 0.30, 0.9), Vector3(0.05, -0.97, 0.2)], Vector3(-0.45, 0.0, -1.0), Vector3(0.45, 0.0, -1.0), [Vector3(0.300, 0.845, 0.090), Vector3(-0.30, 0.30, 0.9), Vector3(-0.05, -0.97, 0.2)], [0, 0, 0, 0]],
			[Vector3(0, 0.89, 0.0), Vector3.ZERO, Vector3(10, 0, 0), [Vector3(-0.250, 1.12, 0.290), Vector3(0.25, 0.85, 0.3), Vector3(0.20, -0.20, 0.95)], Vector3(-0.7, -0.5, -0.8), Vector3(0.7, -0.5, -0.8), [Vector3(0.250, 1.12, 0.290), Vector3(-0.25, 0.85, 0.3), Vector3(-0.20, -0.20, 0.95)], [2, 0, 2, 0]], null,
			[Vector3(0, 0.90, 0.0), Vector3.ZERO, Vector3(-9, 0, 0), [Vector3(-0.300, 1.900, 0.090), Vector3(0.55, 0.10, -0.80), Vector3(0.05, 0.98, 0.10)], Vector3(-1.0, -0.2, 0.35), Vector3(1.0, -0.2, 0.35), [Vector3(0.300, 1.900, 0.090), Vector3(-0.55, 0.10, -0.80), Vector3(-0.05, 0.98, 0.10)], [0, 24, 0, 24]]]},
}
## who else might be given him holds it as the nearest of these
const LIKE := {"pistol": "deagle", "smg": "rifle", "shotgun": "rifle", "gl": "rifle"}
static func hold_of(kit: String) -> Dictionary: return HOLD[LIKE.get(kit, kit) if HOLD.has(LIKE.get(kit, kit)) else "rifle"]

# ---- hands and stances ----
## a fist on something: the thing's space -> the hilt's in that hand (0 the right one, 1 the left). q: [the fist's middle, the way out of its thumb's side, the way its knuckles go]
static func fist(q: Array, h: int) -> Transform3D:
	var d := (q[1] as Vector3).normalized(); var k: Vector3 = q[2]; return Transform3D(SaberArt._hilt_axes(d, d.cross(k) if h == 0 else k.cross(d)), q[0])
## a gun's three axes: it points along d, its top side toward u
static func along(d: Vector3, u: Vector3) -> Basis: var z := -d.normalized(); var x := u.cross(z).normalized(); return Basis(x, z.cross(x), z)
static var _held := {}
## a gun as each hand has it: [from the right hand's joint to the gun; from the gun to the left hand's joint]
static func held(kit: String) -> Array:
	if not _held.has(kit): var a: Array = hold_of(kit).at; _held[kit] = [SaberArt._hilt0[0] * fist(a[0], 0).affine_inverse(), fist(a[1], 1) * SaberArt._hilt0[1].affine_inverse()]
	return _held[kit]
static var _stances := {}
## his stances with it as SaberArt keeps them ([hips, right wrist, elbow, left wrist, elbow], [hips, chest, right collar bone, hand, left ones]; the arms as his chest sees them)
static func stances(kit: String) -> Array:
	if not _stances.has(kit):
		var l := []
		for q in hold_of(kit).st: l.push_back(null if q == null else _stance(kit, q))
		_stances[kit] = l
	return _stances[kit]
static func _stance(kit: String, q: Array) -> Array:
	var R := func(v: Vector3) -> Basis: return Basis.from_euler(v * (PI / 180.0), EULER_ORDER_YXZ)
	var gh: Basis = R.call(q[1]); var gc: Basis = R.call(q[2]); var off := SaberArt._off; var sp: Vector3 = (q[0] as Vector3) + gh * off[SaberBones.B_SPINE]; var pc := sp + Basis(gh.get_rotation_quaternion().slerp(gc.get_rotation_quaternion(), 0.5)) * off[SaberBones.B_CHEST]
	var a: Array = q[3]; var rt: Transform3D; var lt: Transform3D
	if hold_of(kit).has("mz"):
		var g: Array = held(kit); var W := Transform3D(along(a[1], a[2]), Vector3.ZERO); W.origin = (a[0] as Vector3) - W.basis * (hold_of(kit).at[0][0] as Vector3); rt = W * (g[0] as Transform3D).affine_inverse(); lt = W * (g[1] as Transform3D)
	else: rt = fist(a, 0) * SaberArt._hilt0[0].affine_inverse()
	if q[6] != null: lt = fist(q[6], 1) * SaberArt._hilt0[1].affine_inverse()
	var T := gc.transposed(); var c: Array = q[7]; var D := PI / 180.0
	return [[q[0], T * (rt.origin - pc), T * (q[4] as Vector3).normalized(), T * (lt.origin - pc), T * (q[5] as Vector3).normalized()],
		[gh.get_rotation_quaternion(), gc.get_rotation_quaternion(), Quaternion(Vector3.UP, c[0] * D) * Quaternion(Vector3.BACK, -c[1] * D), (T * rt.basis).get_rotation_quaternion(), Quaternion(Vector3.UP, -c[2] * D) * Quaternion(Vector3.BACK, c[3] * D), (T * lt.basis).get_rotation_quaternion()]]

const FEET := {   # (where his feet stand on his guard, the left one's and the right one's: to his left, ahead)
	"rifle": [0.15, 0.19, -0.19, -0.17], "sniper": [0.17, 0.24, -0.21, -0.20], "lmg": [0.22, 0.26, -0.24, -0.20], "flame": [0.21, 0.24, -0.23, -0.18], "deagle": [0.19, 0.12, -0.19, -0.12],
	"bat": [0.21, 0.20, -0.25, -0.16], "dagger": [0.17, 0.17, -0.18, -0.16], "nade": [0.18, 0.20, -0.20, -0.17], "bomber": [0.20, 0.04, -0.20, -0.04]}
const FAR := 45.0   # (beyond this nobody sees a knife or a grenade on him, m)

## the man with one of these. His body, his legs, his cloth, how he is hit and how he falls are the light-saber man's (SaberArt.Rig);
## here is what his arms do, and the thing in them
class Rig extends SaberArt.Rig:
	var kit := ""; var H: Dictionary; var gun := false; var worn: Array = []; var nx: Array[Transform3D] = []; var nx0: Array[Transform3D] = []; var tube: MeshInstance3D = null; var tmat: ShaderMaterial = null   # (worn: [what hangs on him, its bone]; nx, nx0: where each is, and was a pose ago; tube: the flamethrower's hose)
	var aim_v := 0.0; var gy := 0.0; var gp := 0.0; var on_you := false; var mark := Vector3.ZERO; var W := Transform3D.IDENTITY   # (gy, gp: which way his gun points, round the upright and up, in the world; mark: what it is on; W: where it is, his own space)
	var up := 0.0; var up_v := 0.0; var empty := 9.0; var shots := 0   # (up: his fourth stance, a bomber's last or a hand at the grenades; empty: so long since he threw one)

	func dress(parent: Node3D) -> void:
		kit = WieldArt.LIKE.get(e.kit, e.kit); H = WieldArt.hold_of(kit); gun = H.has("mz"); st = WieldArt.stances(kit); hmat = WieldArt.mat(e.kit); bare = [mi]; grip0 = _hilt0
		if gun: grip0 = [WieldArt.held(kit)[0]] as Array[Transform3D]
		if H.of != "": hilts.push_back(SaberArt._put(parent, "Arm", WieldArt.mesh(H.of), hmat, true))
		for q: Array in H.get("on", []): worn.push_back([SaberArt._put(parent, "Worn", WieldArt.mesh(q[0]), hmat, true), q[1]]); nx.push_back(Transform3D.IDENTITY); nx0.push_back(Transform3D.IDENTITY)
		if H.has("hose"): tmat = WieldArt.hose_mat(); tube = SaberArt._put(parent, "Hose", WieldArt.hose(), tmat, true); tube.custom_aabb = AABB(Vector3(-1.2, -0.2, -1.2), Vector3(2.4, 2.2, 2.4))
		if kit == "bomber":   # (the red light on his vest: Enemies blinks it)
			var l := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(0.022, 0.022, 0.012); l.mesh = b; l.material_override = Gfx.unlit(World.lin("ff2a1a"), false); l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; l.position = Vector3(0.076, 1.428, 0.1575); (worn[0][0] as Node3D).add_child(l); e.vest_light = l
		blow = H.get("blow", BLOW); late = H.get("late", 0.0); wind = H.get("wind", WIND); pad = H.get("pad", 0.9); from_r = H.get("cuts", []); from_l = from_r; in_run = ""
	func things(L: int) -> Array:
		var l := []
		for h in hilts: l.push_back([h.mesh, h, L])
		for q: Array in worn: l.push_back([(q[0] as MeshInstance3D).mesh, q[0], L])
		return l + ([[tube.mesh, tube, L]] if tube != null else [])
	func glow(kind: String) -> void:
		super(kind)
		if e.kit == "deagle": hmat.set_shader_parameter("flash", 0.0)   # (a hit lights him, not the gold in his hands, as ever)
		if tmat != null: tmat.set_shader_parameter("flash", 1.0 if flash_on else 0.0)

	func _mesh() -> void:
		var lw := want_lod()
		if lw != lod: lod = lw; mi.mesh = SaberArt.meshes()[lod]
		var near_: bool = e.dist * nearer < WieldArt.FAR * float(e.scale); var has := (near_ or gun or kit == "bat") and not (kit == "nade" and empty < 1.0)
		for h in hilts:
			if h.visible != has and not loose: h.visible = has
		if kit == "nade" and (worn[0][0] as Node3D).visible != near_: (worn[0][0] as Node3D).visible = near_

	func _stance(i: int) -> Vector3:
		var F: Array = WieldArt.FEET[kit]; return Vector3(0.150, 0, 0.02).lerp(Vector3(F[0], 0, F[1]), al) if i == 0 else Vector3(-0.150, 0, -0.02).lerp(Vector3(F[2], 0, F[3]), al)

	# ---- what he does with it ----
	func _cuts(dt: float) -> void:
		var fights: bool = e.alive and e.alert and e.state == "engage" and float(e.hold_t) <= 0.0; empty += dt; yell = 0.0; var hi := 0.0
		if gun:
			var k := _to(aim, aim_v, 1.0 if fights and float(e.no_los) < 1.2 else 0.0, 0.10, dt); aim = clampf(k.x, 0.0, 1.0); aim_v = k.y; _alert(dt)
			if kit == "flame" and float(e.flame_on) > 0.0: sv[S_KICK] += rng.randf_range(-0.10, 0.16); sv[S_RISE] += rng.randf_range(-0.10, 0.10); yell = 0.5   # (it shakes in his hands)
			if kit == "lmg" and e.burst > 0: yell = 0.8
		elif kit == "bomber": hi = 1.0 if e.fuse > 0.0 else 0.0; yell = hi; _alert(dt)
		elif kit == "nade": _throws(dt, fights); hi = smoothstep(0.42, 0.70, empty) * (1.0 - smoothstep(1.00, 1.25, empty))
		else: super(dt)
		var u := _to(up, up_v, hi, 0.075, dt); up = clampf(u.x, 0.0, 1.0); up_v = u.y
	func _going() -> bool:   # (come upon as he fights: his gun is on you already)
		var g := super(); aim = 1.0 if gun and e.alive and e.alert and e.state == "engage" and float(e.hold_t) <= 0.0 and float(e.no_los) < 1.2 else 0.0; aim_v = 0.0; on_you = false; up = 0.0; up_v = 0.0; return g
	func _alert(dt: float) -> void: var k := _to(al, al_v, 1.0 if e.alert or cut[0].on else 0.0, 0.11, dt); al = clampf(k.x, 0.0, 1.0); al_v = k.y

	## a grenade: both hands to it, drawn back as his next throw comes due (Enemies: fire_t), and it is gone from his hand as that throws (shot)
	func _throws(dt: float, fights: bool) -> void:
		var q := cut[0]; var due: float = maxf(e.fire_t, 0.0) if fights and e.los and float(e.react) <= 0.0 else 9.0
		if q.on and q.c < 0.0 and not q.swung:
			if due > 1.0: q.on = false; q.rest = 0.0   # (you are out of his sight again)
			else: _clock(q, minf(-due, -0.004), dt)
		elif q.on:
			q.c += dt
			if q.c >= q.t1: q.on = false; q.rest = 0.0
		elif due < 0.60 and empty > 1.2: _begin(q, due)
		_alert(dt)

	func _stands(g: int, ago: float) -> void:
		super(g, ago)
		if up <= 0.0 or st.size() < 4: return
		for i: int in [[0], [1, 2], [3, 4]][g]: sV[i] = sV[i].lerp(st[3][0][i], up)
		for i: int in [[0, 1], [2, 3], [4, 5]][g]: sQ[i] = sQ[i].slerp(st[3][1][i], up)

	func _pose(dt: float, eye: Vector3, aimed: bool) -> void:
		mark = _own(eye + Vector3(0.0, (1.58 if kit == "sniper" else 1.25) - Player.EYE, 0.0)); super(dt, eye, aimed)   # (as high as Enemies aims at you)
	## his cheek to the stock
	func _head(dt: float, eye: Vector3, aimed: bool) -> void:
		super(dt, eye, aimed)
		if kit == "rifle" or kit == "sniper": G[B_HEAD] = G[B_HEAD] * Basis.from_euler(Vector3(0.10, 0.0, -0.17) * aim)

	const HUG := 0.006   # (an arm never quite straight)
	## his arms: a gun goes with his right hand, on you while he fights whatever his chest does, his left hand on it wherever it goes; else each hand by itself
	func _arms(dt: float) -> void:
		if kit == "bat": super(dt); return
		var C := G[B_CHEST]; var c := P[B_CHEST]; var go := run_k; var hurt := 1.0 - 0.7 * cw; _on(B_CLAVR, Basis(Q[2])); _on(B_CLAVL, Basis(Q[4])); P[B_UAL] = P[B_CLAVL] + G[B_CLAVL] * _off[B_UAL]; P[B_UAR] = P[B_CLAVR] + G[B_CLAVR] * _off[B_UAR]
		var jolt := Vector3(0.0, 0.10, -0.30) * clampf(sx[S_HANDS], -0.1, 0.4) * hurt; var tip := Basis.from_euler(Vector3(-sx[S_TIPX], 0.0, sx[S_TIPZ]) * hurt * (1.0 - 0.6 * aim)); var A := C
		if not gun:
			G[B_HANDR] = C * tip * Basis(Q[3]); G[B_HANDL] = C * tip * Basis(Q[5]); var hr := G[B_HANDR]; var hl := G[B_HANDL]; _limb(1, c + C * (V[1] + jolt), C * V[2]); _limb(0, c + C * (V[3] + jolt), C * V[4]); G[B_HANDR] = hr; G[B_HANDL] = hl
			var o: Array = H.open; var f := 1.0 if kit != "nade" else 1.0 - 0.9 * smoothstep(0.35, 0.6, empty) * (1.0 - smoothstep(0.75, 0.95, empty)); _fingers(0, o[0] + (0.5 if empty < 0.35 else 0.0) * (1.0 if kit == "nade" else 0.0), o[1] * f, o[2]); _fingers(1, 0.55 - 0.35 * al, 0.7 - 0.45 * al, 0.2); return
		jolt += Vector3(0.0, 0.016 * sin(2.0 * TAU * ph + 0.9), 0.012 * sin(2.0 * TAU * ph)) * go * (1.0 - 0.75 * aim); var g0_: Transform3D = grip0[0]
		if aim > 0.001:   # (which way it would point, and which way you are: his arms turned, and up, by what is between the two)
			var B := Basis(Vector3.UP, ry) * Basis(Q[1]); var b := B * Basis(Q[3]) * g0_.basis * Vector3.FORWARD; var to := mark - (c + B * V[1]); var yw: float = e.yaw; var wy := yw + atan2(to.x, to.z); var wp := atan2(to.y, Vector2(to.x, to.z).length())
			if not on_you: on_you = true; gy = yw + atan2(b.x, b.z); gp = asin(clampf(b.y, -1.0, 1.0))
			var k := 1.0 - exp(-dt * 16.0); gy += wrapf(wy - gy, -PI, PI) * k; gp += (wp - gp) * k
			var y0 := atan2(b.x, b.z); var dy := clampf(wrapf(gy - yw, -PI, PI), -0.75, 0.75) - y0; var dp := clampf(gp, -0.7, 0.8) - asin(clampf(b.y, -1.0, 1.0)); var A1 := Basis(Vector3.UP, dy) * Basis(Vector3(cos(y0), 0.0, -sin(y0)), -dp) * B
			A = Basis(C.get_rotation_quaternion().slerp(A1.get_rotation_quaternion(), aim))
		else: on_you = false
		W = Transform3D(A * tip * Basis(Q[3]), c + A * (V[1] + jolt)) * g0_; W = W * Transform3D(Basis(Vector3.RIGHT, sx[S_RISE]), Vector3(0.0, 0.0, sx[S_KICK]))
		var J: Transform3D = WieldArt.held(kit)[1]; var L := W * J; var hold := smoothstep(0.30, 0.90, al * (1.0 - go * (1.0 - aim))) if H.get("one", false) else 1.0; var far_ := L.origin - P[B_UAL]; var most := _len[0] + _len[1] - HUG
		if hold > 0.9 and far_.length() > most: W.origin += far_.normalized() * (most - far_.length()); L = W * J   # (out of the left hand's reach: the gun nearer)
		var R := W * g0_.affine_inverse(); var near_ := R.origin - P[B_UAR]
		if near_.length() > most: W.origin += near_.normalized() * (most - near_.length()); L = W * J; R = W * g0_.affine_inverse()
		var HL := A * tip * Basis(Q[5]); var wl := c + A * (V[3] + jolt)
		if hold > 0.0: wl = wl.lerp(L.origin, hold); HL = Basis(HL.get_rotation_quaternion().slerp(L.basis.get_rotation_quaternion(), hold))
		_limb(1, R.origin, A * V[2]); _limb(0, wl, A * V[4]); G[B_HANDR] = R.basis; G[B_HANDL] = HL; var o: Array = H.open; _fingers(0, o[0], o[1], o[2]); _fingers(1, lerpf(0.55, o[3], hold), lerpf(0.7, o[4], hold), lerpf(0.2, o[5], hold))
	## a hand's fingers opened so far from the fist he is made with (0 the right one's)
	func _fingers(h: int, a: float, b: float, t: float) -> void:
		var K: Array = HAND_R if h == 0 else HAND_L; var ax := (K[0] as Vector3).cross(K[1]).normalized(); _on(B_F1R if h == 0 else B_F1L, Basis(ax, -a)); _on(B_F2R if h == 0 else B_F2L, Basis(ax, -b)); _on(B_THBR if h == 0 else B_THBL, Basis(ax, -t))

	func _skin(dt: float, real: float) -> void:
		for i in worn.size(): var b: int = worn[i][1]; nx0[i] = nx[i]; nx[i] = Transform3D(G[b], P[b] - G[b] * (REST[b] as Vector3))
		super(dt, real)
	func _between(_dt: float) -> void:
		for i in hilts.size(): hilts[i].transform = hx[i] if mixed >= 1.0 else hx0[i].interpolate_with(hx[i], mixed)
		for i in worn.size(): (worn[i][0] as Node3D).transform = nx[i] if mixed >= 1.0 else nx0[i].interpolate_with(nx[i], mixed)
		if tube == null: return
		var T: Transform3D = (worn[0][0] as Node3D).transform; var g := hilts[0].transform; tmat.set_shader_parameter("pa", T * (WieldArt.HOSE_FROM[0] as Vector3)); tmat.set_shader_parameter("ta", T.basis * (WieldArt.HOSE_FROM[1] as Vector3) * 0.20); tmat.set_shader_parameter("pb", g * (H.hose as Vector3)); tmat.set_shader_parameter("tb", g.basis * Vector3(0.0, -0.06, 0.20))

	# ---- its shots ----
	## where they leave it, in the world: a gun's muzzle, a grenade's hand
	func muzzle() -> Vector3: return (e.g as Node3D).transform * (hilts[0].transform * (H.get("mz", Vector3.ZERO) as Vector3)) if not hilts.is_empty() else (e.g as Node3D).transform * Vector3(0.0, 1.3, 0.3)
	## a round has gone off, or a grenade is thrown (Enemies._fight): only seen
	func shot() -> void:
		shots += 1
		if kit == "nade":
			empty = 0.0; var q := cut[0]; q.swung = true; q.c = maxf(q.c, 0.0)
			for h in hilts: h.visible = false
			return
		var k: Array = H.get("kick", [0.0, 0.0, 0.0]); sv[S_KICK] += k[0]; sv[S_RISE] += k[1] * rng.randf_range(0.8, 1.2); sv[S_BACK] += k[2]; sv[S_TURN] -= k[2] * 0.5
		if fx == null or not e.g.visible or _away() > 60.0: return
		var m := muzzle(); var d: Vector3 = -((e.g as Node3D).transform.basis * hilts[0].transform.basis.z).normalized(); var s: float = float(e.scale) * (1.5 if kit in ["sniper", "deagle"] else 1.0)
		fx.glow(m + d * 0.05 * s, d * 1.2, 0.05, 0.20 * s, 0.30 * s, Color(1.0, 0.92, 0.68, 0.95)); fx.glow(m + d * 0.16 * s, d * 2.4, 0.06, 0.13 * s, 0.24 * s, Color(1.0, 0.66, 0.26, 0.85))
		if _away() < 26.0 and not phone: fx._bit(m + d * 0.12 * s, Color(0.62, 0.62, 0.64, 0.16), rng.randf_range(0.5, 0.9), d * 1.1 + Vector3(0, 0.35, 0), 0.04, 0.16, 0.0, false, 2.0)

	# ---- as he falls ----
	## it slips from his hands: a little way through the air, down on the ground, there on its side
	func _drop_hilts(dt: float) -> void:
		if fell < 0.14 or hilts.is_empty(): return
		var heavy := gun and kit != "deagle"
		if not loose:
			loose = true; var w := 2.4 if heavy else 6.0; hv[0] = Vector3(-rng.randf_range(0.2, 0.8), rng.randf_range(0.3, 1.0), (0.4 if way < 0.0 else 1.2) * rng.randf_range(0.5, 1.1)) * (0.8 if heavy else 1.2); ha[0] = Vector3(rng.randf_range(-w, w), rng.randf_range(-w, w), rng.randf_range(-w, w))
		var C: Array = H.ends; var m0 := Vector3.ZERO; var T := hx[0]; var low := INF; var r := 0.022
		for q: Vector3 in C: m0 += q / C.size()
		var mid := T * m0; var fl: Vector3 = H.flat
		if not down[0]:
			hv[0].y -= 9.8 * dt; mid += hv[0] * dt; var w := ha[0].length(); T.basis = (Basis(ha[0] / maxf(w, 0.001), w * dt) * T.basis).orthonormalized()
			for q: Vector3 in C: low = minf(low, mid.y + (T.basis * (q - m0)).y - r)
			if low < 0.0:
				mid.y -= low
				if hv[0].y < -1.4: hv[0] = Vector3(hv[0].x * 0.5, -hv[0].y * 0.22, hv[0].z * 0.5); ha[0] = ha[0] * -0.35
				else: down[0] = true
		else:   # (tipping over on to its side; what is round rolls on a little)
			var a := T.basis * fl if fl != Vector3.ZERO else T.basis.y; var to := Vector3(0.0, signf(a.y + 1e-4), 0.0) if fl != Vector3.ZERO else Vector3(a.x, 0.0, a.z)
			to = to.normalized() if to.length_squared() > 1e-4 else Vector3.BACK; var ax := a.cross(to); var an := atan2(ax.length(), a.dot(to))
			if ax.length_squared() > 1e-9: T.basis = (Basis(ax.normalized(), an * (1.0 - exp(-dt * 11.0))) * T.basis).orthonormalized()
			var v := Vector3(hv[0].x, 0.0, hv[0].z); mid += v * dt; hv[0] = v * exp(-dt * (6.0 if fl != Vector3.ZERO else 3.0))
			if fl == Vector3.ZERO: var y := T.basis.y; T.basis = (Basis(y, (v - y * v.dot(y)).dot(Vector3.UP.cross(y)) * -dt / 0.03) * T.basis).orthonormalized()
			for q: Vector3 in C: low = minf(low, mid.y + (T.basis * (q - m0)).y - r)
			mid.y -= low
		T.origin = mid - T.basis * m0; hx[0] = T
