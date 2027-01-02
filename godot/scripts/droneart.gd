class_name DroneArt
extends RefCounted
## Stage 4's 드론 A (4-1's thirty-six, the ten about 4-2's queen bee), modelled (1.100.0, the owner's: "이 드론A의 3D모델링을
## 만들어. 최고화질로." and its buzz, how it goes up, the sounds and the effects of that; with a turntable, a sheet of four views and a
## film to go by): a quadcopter with two propellers on each arm, 1.12 m across as the boxes it takes the place of were. Its
## shape and its paint are tools/drone's (67 thousand triangles; four meshes by distance and three pictures in art/drone).
## One mesh a drone, its 23 parts told apart by a number in each point: the propellers turn, the camera under its nose looks
## at you, and once it is shot the same mesh comes apart into them. The metal, the paint and the lenses show the ship's own
## lamps (worked out in the shader, where they really hang). At speed the blades are a blur: a disc each, drawn over.
## All of it only shows: where it flies, what it shoots and when stay with Robots, and nothing here draws on the fights'
## random numbers (what the old burst drew is still drawn: spend).
## How it goes when it is shot (Rig.die, fall): hit in the nose or by a blast it bursts at once; hit in the body it stutters,
## sparks and bursts; hit in an arm it loses that arm's propellers and goes round and down, smoking, and bursts where it
## strikes. The kill counts at the shot as ever, and none of this hurts anyone. The burst itself is DroneBoom's.

const NB := 23
const FRAME := 0; const ARM := 1; const PROP := 5; const POD := 13; const BATT := 14; const SKID := 15; const YOKE := 17; const BALL := 18; const WHIP := 19; const BOX := 20; const ESC := 21
const HUB := [Vector3(0.345, 0, 0.2576), Vector3(-0.345, 0, 0.2576), Vector3(0.345, 0, -0.2576), Vector3(-0.345, 0, -0.2576)]   # (the motors: left and right in front, left and right behind; +z its front, +x its left)
const TURN := [1.0, -1.0, -1.0, 1.0, -1.0, 1.0, 1.0, -1.0]   # (which way each propeller turns: an arm's upper one, its lower one, ...)
const BALL_AT := Vector3(0, -0.139, 0.165)
const NOSE := Vector3(0, 0.103, 0.305)    # the red lens in its nose
const LOOK_DOWN := 0.50                   # (the camera ball's windows look this far down when it hangs level)
## each part's middle, and half its size each way (tools/drone's bones), and how it flies off: how fast, how much it spins, how the air holds it
const MID := [Vector3(0.003, -0.01, 0.009), Vector3(0.266, 0, 0.207), Vector3(-0.266, 0, 0.207), Vector3(0.266, 0, -0.207), Vector3(-0.266, 0, -0.207),
	Vector3(0.345, 0.054, 0.258), Vector3(0.345, -0.048, 0.258), Vector3(-0.345, 0.054, 0.258), Vector3(-0.345, -0.048, 0.258), Vector3(0.345, 0.054, -0.258), Vector3(0.345, -0.048, -0.258), Vector3(-0.345, 0.054, -0.258), Vector3(-0.345, -0.048, -0.258),
	Vector3(0, 0.095, 0.162), Vector3(0, 0.062, -0.074), Vector3(0.153, -0.137, -0.017), Vector3(-0.153, -0.137, -0.017), Vector3(0, -0.111, 0.165), Vector3(0, -0.14, 0.166), Vector3(0.09, 0.114, 0.052), Vector3(-0.101, 0, 0.189), Vector3(0.094, -0.05, -0.16), Vector3(-0.094, -0.05, -0.16)]
const HALF := [Vector3(0.12, 0.06, 0.23), Vector3(0.154, 0.045, 0.109), Vector3(0.154, 0.045, 0.109), Vector3(0.154, 0.045, 0.109), Vector3(0.154, 0.045, 0.109),
	Vector3(0.174, 0.009, 0.14), Vector3(0.16, 0.008, 0.156), Vector3(0.174, 0.009, 0.14), Vector3(0.176, 0.008, 0.136), Vector3(0.174, 0.009, 0.14), Vector3(0.158, 0.008, 0.158), Vector3(0.174, 0.009, 0.14), Vector3(0.174, 0.008, 0.139),
	Vector3(0.06, 0.06, 0.133), Vector3(0.062, 0.043, 0.101), Vector3(0.05, 0.09, 0.237), Vector3(0.05, 0.09, 0.237), Vector3(0.066, 0.051, 0.031), Vector3(0.05, 0.05, 0.05), Vector3(0.006, 0.097, 0.006), Vector3(0.033, 0.018, 0.036), Vector3(0.03, 0.016, 0.035), Vector3(0.03, 0.016, 0.035)]
const FLY := [2.0, 4.6, 4.6, 4.6, 4.6, 6.4, 6.4, 6.4, 6.4, 6.4, 6.4, 6.4, 6.4, 3.4, 2.6, 4.2, 4.2, 3.8, 4.4, 5.4, 5.2, 5.0, 5.0]
const WHIRL := [7.0, 13.0, 13.0, 13.0, 13.0, 30.0, 30.0, 30.0, 30.0, 30.0, 30.0, 30.0, 30.0, 9.0, 8.0, 12.0, 12.0, 12.0, 16.0, 24.0, 18.0, 18.0, 18.0]
const AIR := [0.25, 0.4, 0.4, 0.4, 0.4, 1.7, 1.7, 1.7, 1.7, 1.7, 1.7, 1.7, 1.7, 0.2, 0.2, 0.5, 0.5, 0.4, 0.3, 1.0, 0.7, 0.7, 0.7]
const LOD_R := [5.0, 13.0, 26.0]          # how far off each finer mesh is drawn (m)

## where it is hit: its body, the camera ball under its nose (its weak spot, the red eye's as ever), and the four motors out on its
## arms (that arm's propellers go: Rig.die). As big a target in all as the two balls of the boxes it takes the place of (0.363 m²
## from where you stand, 0.358 now; the weak spot 0.0085 and 0.0096)
static func parts() -> Array:
	var l := [{"o": Vector3.ZERO, "r": 0.30, "mult": 1.0, "weak": false, "bomb": false}, {"o": Vector3(0, -0.135, 0.185), "r": 0.075, "mult": 1.0, "weak": true, "bomb": false}]
	for i in 4: l.push_back({"o": HUB[i], "r": 0.095, "mult": 1.0, "weak": false, "bomb": false, "arm": i})
	return l

static var _meshes: Array = []; static var _hull: Array = []
static var _shader: Shader = null; static var _blur_shader: Shader = null
static var _discs: ArrayMesh = null
static var _made := 0

## the four meshes, near to far
static func meshes() -> Array:
	if _meshes.is_empty():
		for i in 4: _meshes.push_back(load("res://art/drone/drone_%d.res" % i))
	return _meshes
## each part's outermost points, a dozen or two of them (tools/drone/pack.gd): what strikes the floor when it is a piece of its own
static func hull() -> Array:
	if _hull.is_empty(): _hull = (meshes()[3] as ArrayMesh).get_meta("hull")
	return _hull

# =====================================================================================================================
# the shaders
# =====================================================================================================================
static func shader() -> Shader:
	if _shader == null: _shader = Shader.new(); _shader.code = BODY_SHADER.replace("$SHADOWS", ", shadows_disabled" if Gfx.fplus else "").replace("$ALBEDO", Gfx.ALBEDO_GLSL).replace("$HALL", HALL_GLSL)
	return _shader
static func blur_shader() -> Shader:
	if _blur_shader == null: _blur_shader = Shader.new(); _blur_shader.code = BLUR_SHADER.replace("$ALBEDO", Gfx.ALBEDO_GLSL).replace("$SHOWN", Gfx.SHOWN_GLSL).replace("$HALL", HALL_GLSL)
	return _blur_shader

## what the ship looks like from where the drone is, for its shine: gold walls under a dark ceiling with its two long lights, broken
## at every rib (tools/ship/corridor.py: 3.2 m of each 4 m bay, 2.1 m out from the middle), an amber line along the foot of the
## walls, the brown floor (blue walls and lit panels until 1.107.0). r: how rough what shows it is
const HALL_GLSL := """
uniform vec4 hall = vec4(0.0, -41.75, 5.97, 2.0);   // which way its lamps run (1: along x), the middle across, the ceiling, where a bay's middle lies
uniform vec2 hall_w = vec2(4.8, 1.0);               // half its width, how bright its lamps are
vec3 hall_at(vec3 d, vec3 p, float r) {
	vec3 wall = vec3(0.150, 0.068, 0.019); vec3 c = mix(wall, vec3(0.017, 0.010, 0.005), smoothstep(0.20 - r * 0.4, 0.62 + r * 0.3, d.y));
	c = mix(c, vec3(0.070, 0.033, 0.014), smoothstep(-0.02 + r * 0.3, -0.45 - r * 0.2, d.y));
	bool ax = hall.x > 0.5; float across = ax ? p.z : p.x; float da = ax ? d.z : d.x; float along = ax ? p.x : p.z; float dl = ax ? d.x : d.z;
	if (d.y > 0.03) {   // a long light overhead
		float t = max(hall.z - p.y, 0.4) / d.y; float s = 0.05 + r * r * t * 1.5 + r * 0.25; float a = abs(abs(across + da * t - hall.y) - hall_w.x * 0.4375);
		float l = abs(fract((along + dl * t - hall.w) / 4.0 + 0.5) - 0.5) * 4.0;
		float k = smoothstep(0.14 + s, 0.14 - s, a) * smoothstep(1.6 + s, 1.6 - s, l) * min(1.0, 0.14 / s + 0.05) * min(1.0, 1.6 / s + 0.12);
		c += vec3(1.22, 0.83, 0.42) * (k * 7.0 * hall_w.y / (1.0 + t * t * 0.004));
	}
	if (abs(da) > 0.04) {   // the line of light at the foot of the wall it looks at
		float t = (da > 0.0 ? hall.y + hall_w.x - across : across - hall.y + hall_w.x) / abs(da);
		if (t > 0.0) { float s = 0.05 + r * t * 0.9; float y = p.y + d.y * t - 0.1; c += vec3(1.0, 0.50, 0.13) * (exp(-y * y / (s * s)) * 0.07 / s / (1.0 + t * 0.12)); }
	}
	return c;
}
"""

const BODY_SHADER := """
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx$SHADOWS;
stencil_mode write, compare_always, 2;   // (robots take no moon shadow: MoonShadow.UNSHADOWED)
uniform sampler2D col_tex : filter_linear_mipmap_anisotropic, repeat_disable;   // its paint (sRGB)
uniform sampler2D nrm_tex : filter_linear_mipmap_anisotropic, repeat_disable;   // how the surface leans (r, g: seams, screws, the weave), the shade in its corners (b)
uniform sampler2D mat_tex : filter_linear_mipmap, repeat_disable;               // how rough, how much metal, what glows (the lenses)
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform vec4 bones[69];            // once it comes apart: each part's move from its place, three rows of a matrix each
uniform float apart = 0.0;         // (0: whole, the bones not looked at)
uniform vec4 props[8];             // each propeller: how far round, whether it is a blur (1: its blades drawn as a disc instead)
uniform vec4 look = vec4(0.0);     // the camera: turned (yaw), tipped (pitch); the aerial's lean (x, z)
uniform float eye = 0.0;           // the red light in its lenses
uniform float char_k = 0.0;        // burnt black
uniform vec4 wound = vec4(0.0, 0.0, 0.0, 9.0);   // ...so far out from here (its own place on it, and how far)
uniform float heat = 0.0;          // ...and glowing at the edges still
uniform float flash = 0.0;         // a hit's warm glow
uniform float seed = 0.0;
$HALL
varying vec3 rp; varying float shade; varying vec3 wp;
$ALBEDO
const vec3 HUB[4] = {vec3(0.345, 0.0, 0.2576), vec3(-0.345, 0.0, 0.2576), vec3(0.345, 0.0, -0.2576), vec3(-0.345, 0.0, -0.2576)};
const vec3 BALL_AT = vec3(0.0, -0.139, 0.165);
vec3 lin(vec3 s) { return mix(s / 12.92, pow((s + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), s)); }
vec3 yaw(vec3 v, float c, float s) { return vec3(v.x * c + v.z * s, v.y, v.z * c - v.x * s); }
void vertex() {
	int b = int(CUSTOM0.x + 0.5); rp = VERTEX; shade = CUSTOM0.y;
	float bw = dot(cross(NORMAL, TANGENT), BINORMAL) < 0.0 ? -1.0 : 1.0;
	vec3 v = VERTEX; vec3 n = NORMAL; vec3 t = TANGENT;
	if (b >= 5 && b <= 12) {   // a propeller
		vec4 q = props[b - 5]; vec3 h = HUB[(b - 5) / 2]; float c = cos(q.x); float s = sin(q.x);
		if (CUSTOM0.w > 0.5 && q.y > 0.5) v = h;   // (its blades a blur: nothing of them here)
		else { v = h + yaw(v - h, c, s); n = yaw(n, c, s); t = yaw(t, c, s); }
	} else if (b == 17 || b == 18) {   // the camera's yoke and its ball
		if (b == 18) {
			float c = cos(look.y); float s = sin(look.y); v -= BALL_AT;
			v = BALL_AT + vec3(v.x, v.y * c - v.z * s, v.y * s + v.z * c); n = vec3(n.x, n.y * c - n.z * s, n.y * s + n.z * c); t = vec3(t.x, t.y * c - t.z * s, t.y * s + t.z * c);
		}
		float c = cos(look.x); float s = sin(look.x); v = BALL_AT + yaw(v - BALL_AT, c, s); n = yaw(n, c, s); t = yaw(t, c, s);
	} else if (b == 19) { float h = max(v.y - 0.03, 0.0); v.xz += look.zw * h * h * 26.0; }   // the aerial, bending
	if (apart > 0.5) {
		vec4 r0 = bones[b * 3]; vec4 r1 = bones[b * 3 + 1]; vec4 r2 = bones[b * 3 + 2]; vec4 q = vec4(v, 1.0);
		v = vec3(dot(r0, q), dot(r1, q), dot(r2, q)); n = normalize(vec3(dot(r0.xyz, n), dot(r1.xyz, n), dot(r2.xyz, n)) + vec3(0.0, 1e-6, 0.0)); t = normalize(vec3(dot(r0.xyz, t), dot(r1.xyz, t), dot(r2.xyz, t)) + vec3(1e-6, 0.0, 0.0));
	}
	VERTEX = v; NORMAL = n; TANGENT = t; BINORMAL = cross(n, t) * bw; wp = (MODEL_MATRIX * vec4(v, 1.0)).xyz;
}
void fragment() {
	vec3 k = texture(nrm_tex, UV).rgb; vec2 sl = k.rg * 2.0 - 1.0; sl /= sqrt(max(1.0 - dot(sl, sl), 0.06));
	NORMAL = normalize(NORMAL - TANGENT * sl.x - BINORMAL * sl.y);
	vec3 base = lin(texture(col_tex, UV).rgb); vec3 m = texture(mat_tex, UV).rgb; float rough = m.r; float metal = m.g; float ao = k.b * shade; vec3 emis = vec3(0.0);
	if (char_k > 0.0) {   // burnt: soot over the paint, thick in patches, embers along their edges
		vec4 nz = texture(noise_tex, rp.xz * 1.9 + rp.y * vec2(1.3, 2.1) + seed); float wd = 1.0 - smoothstep(wound.w * 0.35, wound.w, distance(rp, wound.xyz) + (nz.b - 0.5) * 0.12); float s = clamp(char_k * 1.5 - 0.75 + nz.b * 1.1 + (1.0 - ao) * 0.3, 0.0, 1.0) * char_k * wd;
		base = mix(base, vec3(0.010, 0.0095, 0.009) * (0.6 + nz.g), s * 0.94); rough = mix(rough, 0.92, s); metal *= 1.0 - s * 0.85; m.b *= 1.0 - char_k * wd;
		vec4 nf = texture(noise_tex, rp.xz * 5.3 + rp.y * vec2(3.1, 4.7) - seed); float h = heat * wd * smoothstep(0.66, 0.95, nz.r * 0.55 + nf.r * 0.62); emis += mix(vec3(0.6, 0.045, 0.004), vec3(2.2, 0.62, 0.09), h) * h;
	}
	ALBEDO = albedo_of(base); METALLIC = metal; ROUGHNESS = rough; SPECULAR = 0.5; AO = ao; AO_LIGHT_AFFECT = 0.3;
	// the ship in its metal, its paint and its glass (Godot's own reflections are off everywhere: as BotLook.SHINE, three.js's formulas)
	vec3 n = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz); vec3 v = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz); float nv = clamp(dot(n, v), 0.0, 1.0);
	vec3 f0 = mix(vec3(0.04), base, metal); vec4 r4 = rough * vec4(-1.0, -0.0275, -0.572, 0.022) + vec4(1.0, 0.0425, 1.04, -0.04);
	float a004 = min(r4.x * r4.x, exp2(-9.28 * nv)) * r4.x + r4.y; vec2 brdf = vec2(-1.04, 1.04) * a004 + r4.zw; vec3 d = reflect(-v, n);
	float so = clamp(pow(nv + ao, exp2(-16.0 * rough - 1.0)) - 1.0 + ao, 0.0, 1.0);   // (what the corners' shade leaves of a reflection)
	emis += hall_at(d, wp, rough) * (f0 * brdf.x + brdf.y) * so;
	emis += vec3(0.42, 0.52, 0.66) * (pow(1.0 - nv, 2.0) * (0.35 + 0.65 * so) * mix(0.22, 1.0, smoothstep(3.0, 16.0, length(VERTEX))) * (1.0 - char_k));   // (a cool light along its edges, the more the farther off it is: it is dark, and so is the ceiling behind it. The lamps' own gold till 1.121.0: it went into the gold walls, the owner's "적이 잘 안보여")
	emis += vec3(1.0, 0.035, 0.018) * (m.b * eye * 3.2);
	emis += vec3(0.319, 0.1, 0.033) * flash;
	EMISSION = albedo_of(emis);
}
"""

## the propellers at speed: eight discs, as thick at each distance from the hub as the blades cover it, a faint ghost of the
## blades going slowly round in them (as a camera catches them), and the lamps' gleam running over the tilt of the blades
const BLUR_SHADER := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;
uniform vec4 props[8]; uniform float ghost = 0.0; uniform float eye = 0.0;
$HALL
$ALBEDO
$SHOWN
varying vec3 wp; varying vec2 q; varying vec3 ax; varying vec3 az; varying vec3 up; varying float on; varying float way; varying float ph; varying float dist; varying float depth;
void vertex() {
	int i = int(UV2.x + 0.5); on = i < 8 ? props[i].y : 1.0; way = UV2.y; ph = ghost * way + float(i) * 1.37; q = UV; if (on < 0.02) VERTEX = vec3(0.0);
	ax = normalize(MODEL_MATRIX[0].xyz); az = normalize(MODEL_MATRIX[2].xyz); up = normalize(MODEL_MATRIX[1].xyz);
	if (i == 8) {   // the lens's glare: turned to you, a little to your side of it, no smaller than a few points of the screen far off
		vec3 at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; vec3 ey = INV_VIEW_MATRIX[3].xyz - at; float d = length(ey); float w = (0.055 + 0.0042 * d) * (0.8 + 0.25 * min(eye, 3.0));
		vec3 o = normalize(ey) * 0.05 + (INV_VIEW_MATRIX[0].xyz * q.x + INV_VIEW_MATRIX[1].xyz * q.y) * w; VERTEX += vec3(dot(o, ax), dot(o, up), dot(o, az)) / length(MODEL_MATRIX[0].xyz);
	} else {
	// (blades are not flat: seen from the side a disc still shows as a band as thick as they are tilted, so it is tipped that much towards you)
	vec3 to = INV_VIEW_MATRIX[3].xyz - (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; vec2 h = normalize(vec2(dot(to, ax), dot(to, az)) + 1e-5); VERTEX.y -= sign(dot(to, up)) * dot(vec2(q.x, -q.y), h) * 0.0065;
	}
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; vec3 vp = (VIEW_MATRIX * vec4(wp, 1.0)).xyz; dist = length(vp); depth = -vp.z;
}
void fragment() {
	float r = length(q); if (r > 1.0) discard;
	vec3 c; float a;
	if (way == 0.0) { float g = 1.0 - r; a = clamp(g * g * (0.30 + 0.45 * eye) + smoothstep(0.30, 0.0, r) * eye * 0.5, 0.0, 0.92); c = mix(vec3(0.95, 0.012, 0.006), vec3(3.2, 0.30, 0.16), smoothstep(0.5, 0.0, r)); if (a < 0.004) discard; }
	else {
	if (r < 0.085) discard;
	float chord = 0.17 * smoothstep(0.05, 0.34, r) * mix(1.0, 0.50, smoothstep(0.36, 1.0, r)); float th = atan(q.y, q.x);
	float cover = chord * 2.0 / (6.2832 * r); float px = fwidth(r);
	float bar = 0.0;   // the ghosts: two blades and, fainter, where they were
	for (int j = 0; j < 3; j++) { float a = th - ph + float(j) * 0.42 * way; float s = sin(a) * r / (chord * (0.62 + 0.25 * float(j))); bar += exp(-s * s) * (0.34 - 0.10 * float(j)); }
	a = cover * 1.55 + bar * 0.80 + 0.09 * smoothstep(0.88, 0.97, r); a *= smoothstep(1.0, 1.0 - max(px * 1.5, 0.02), r) * smoothstep(0.085, 0.16, r) * on;
	vec3 v = normalize(INV_VIEW_MATRIX[3].xyz - wp); a = 1.0 - pow(1.0 - min(a, 0.9), 1.0 + 0.25 / (abs(dot(up, v)) + 0.06));   // (the flatter you see it the more of its blades you look through)
	vec3 t = (-ax * sin(th) - az * cos(th)) * way; vec3 n = normalize(up * 1.0 + t * mix(0.42, 0.16, r)); if (dot(n, v) < 0.0) n = -n;
	float nv = clamp(dot(n, v), 0.0, 1.0); vec3 h = hall_at(reflect(-v, n), wp, 0.34);
	c = vec3(0.110, 0.130, 0.165) * (1.0 + 0.7 * smoothstep(6.0, 18.0, dist)) /* (paler since 1.121.0, and paler still far off: four dark discs before a dark ceiling were hard to see) */ + h * (0.13 + 0.6 * pow(1.0 - nv, 5.0)); a = clamp(a * (1.0 + 1.6 * dot(h, vec3(0.3)) * (0.10 + 0.5 * pow(1.0 - nv, 4.0))), 0.0, 0.85);
	}
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	ALBEDO = albedo_of(c); ALPHA = a;
#else
	vec4 s = shown(sh_show_fog(c, dist, depth), a, SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX); ALBEDO = s.rgb; ALPHA = s.a;
#endif
}
"""
## the eight discs: a fan of sixteen each, its place on the disc (-1..1) in UV, which propeller and which way it turns in UV2; and
## the square its red lens glares in (8, turning no way)
static func discs() -> ArrayMesh:
	if _discs == null:
		var vs := PackedVector3Array(); var uv := PackedVector2Array(); var u2 := PackedVector2Array(); var ix := PackedInt32Array(); var R := 0.2154
		for i in 8:
			var c: Vector3 = (HUB[i / 2] as Vector3) + Vector3(0, 0.0535 if i % 2 == 0 else -0.0535, 0); var o := vs.size(); vs.push_back(c); uv.push_back(Vector2.ZERO); u2.push_back(Vector2(i, TURN[i]))
			for j in 16: var a := TAU * j / 16.0; var q := Vector2(cos(a), sin(a)) / cos(PI / 16.0); vs.push_back(c + Vector3(q.x, 0, -q.y) * R); uv.push_back(q); u2.push_back(Vector2(i, TURN[i])); ix.append_array([o, o + 1 + j, o + 1 + (j + 1) % 16])
		var g := vs.size()
		for q: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]: vs.push_back(NOSE); uv.push_back(q); u2.push_back(Vector2(8, 0))
		ix.append_array([g, g + 1, g + 2, g, g + 2, g + 3])
		var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = vs; arr[Mesh.ARRAY_TEX_UV] = uv; arr[Mesh.ARRAY_TEX_UV2] = u2; arr[Mesh.ARRAY_INDEX] = ix
		_discs = ArrayMesh.new(); _discs.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return _discs

# =====================================================================================================================
# one drone
# =====================================================================================================================
## the body for a drone just built (Robots.build)
static func make(e, parent: Node3D, crew_) -> Rig:
	var r := Rig.new(); r.e = e; r.crew = crew_; _made += 1; r.nth = _made; r.rng.seed = 52009 + _made * 7919
	r.tilt = Node3D.new(); r.tilt.name = "Tilt"; parent.add_child(r.tilt)
	r.mi = MeshInstance3D.new(); r.mi.name = "Drone"; r.mi.mesh = meshes()[3]; r.mi.set_meta("body", true)
	r.mat = ShaderMaterial.new(); r.mat.shader = shader(); var m := r.mat
	m.set_shader_parameter("col_tex", Gfx.pic("res://art/drone/drone_col.webp")); m.set_shader_parameter("nrm_tex", Gfx.pic("res://art/drone/drone_nrm.webp")); m.set_shader_parameter("mat_tex", Gfx.pic("res://art/drone/drone_mat.webp")); m.set_shader_parameter("noise_tex", RaceArt.noise_tex())
	m.set_shader_parameter("seed", r.rng.randf() * 7.0); r.mi.material_override = m; r.tilt.add_child(r.mi)
	r.disc = MeshInstance3D.new(); r.disc.name = "Blur"; r.disc.mesh = discs(); r.dmat = ShaderMaterial.new(); r.dmat.shader = blur_shader(); r.disc.material_override = r.dmat; r.disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; r.disc.layers = 1 << (Gfx.MAIN_ONLY - 1); r.tilt.add_child(r.disc)
	# its shadow is cast from a light mesh, moved by the same numbers (as ZombieArt's and RhinoArt's)
	r.stand = MeshInstance3D.new(); r.stand.name = "DroneShade"; r.stand.mesh = meshes()[3]; r.stand.material_override = m; r.stand.visible = false; r.tilt.add_child(r.stand)
	if Gfx.fplus: r.mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; r.stand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	else: r.stand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	r.setup(); return r

## the random numbers the old boxes' burst drew (Fx.explode, Fx.chunks, and the take of its bang), drawn as they were, so the fights
## after a drone's fall go as they always have
static func spend(fx_) -> void:
	if fx_ != null:
		for i in 40:
			randf()
			for j in 4: randf_range(0.0, 1.0)
		for i in 8 * 7 + 9 * 8 + 8 * 13: randf_range(0.0, 1.0)
	if Snd.volume > 0.0: randi()

## the shaders and meshes made ready as the stage begins, not at the first sight of one (as RhinoArt.warm)
static func warm(r: Rig) -> Array:
	var shade := 1 << ((MoonShadow.CASTER if Gfx.fplus else Gfx.STAND_IN) - 1); var M := meshes()
	var what := [[M[0], r.mi, r.mi.layers], [M[1], r.mi, r.mi.layers], [M[2], r.mi, r.mi.layers], [M[3], r.mi, r.mi.layers], [M[3], r.stand, shade], [discs(), r.disc, r.disc.layers]]
	Snd.hum_ready()
	if r.phone: what = what.filter(func(q: Array) -> bool: return q[0] != M[0] and q[1] != r.stand)   # (a phone draws neither the finest nor a shadow)
	return RhinoArt.tiny(what)

class Rig:
	var _ew: WeakRef = null   # (its Enemies.Foe holds it: a weak way back, so the two never keep each other alive, as Bees._rw)
	var e:
		get: return _ew.get_ref() if _ew != null else null
		set(v): _ew = weakref(v)
	var crew: Robots = null; var nth := 0
	var tilt: Node3D; var mi: MeshInstance3D; var mat: ShaderMaterial; var disc: MeshInstance3D; var dmat: ShaderMaterial; var stand: MeshInstance3D
	var rng := RandomNumberGenerator.new()   # its own: how it looks never draws on the fights' numbers
	var lod := -1; var tick := 0; var acc := 0.0; var clock := 0.0; var phone := false
	var last := Vector3.INF; var vel := Vector3.ZERO; var lean := Vector2.ZERO; var lean_v := Vector2.ZERO   # (how it goes: its speed over the floor (own axes: x its left, z its front), its bank and pitch on top of Robots')
	var gaze := Vector2.ZERO; var kick := 0.0; var eye := -1.0; var flash_on := false; var hall := Vector4.ZERO
	var spin := 0.0; var props := PackedVector4Array()

	func setup() -> void:
		props.resize(8)
		for i in 8: props[i] = Vector4(rng.randf() * TAU, 1.0, 0.0, 0.0)
		clock = rng.randf() * 40.0; _props(); _hall()

	func want_lod() -> int:
		var d: float = e.dist * crew.near * Gfx.seem; var l := 0   # (through a sight it looks nearer)
		while l < 3 and d > float(LOD_R[l]) * (1.0 if l < lod else 1.06): l += 1   # (the other way round until 1.102.0: from the line to 6% past it its mesh changed every frame)
		return maxi(l, 1 if phone else 0)

	## what casts its shadow: the stand-in while it casts at all (Enemies.cast_shadow), its own body never (as RhinoArt.Rig.shade)
	func shade() -> void:
		var on: bool = e.casts == 1 and tick > 1
		for m: MeshInstance3D in [mi, disc]:
			if m.get_layer_mask_value(MoonShadow.CASTER): m.set_layer_mask_value(MoonShadow.CASTER, false)
		var want := Gfx.stand_layers(on)
		if stand.layers != want: stand.layers = want
		if stand.visible != on: stand.visible = on

	func glow(kind: String) -> void:
		var f := kind == "flash"
		if f != flash_on: flash_on = f; mat.set_shader_parameter("flash", 1.0 if f else 0.0)

	func _eye(k: float) -> void: eye = k; mat.set_shader_parameter("eye", k); dmat.set_shader_parameter("eye", k)
	func _props() -> void: mat.set_shader_parameter("props", props); dmat.set_shader_parameter("props", props)

	## where it is in the ship, for what its metal shows (HALL_GLSL)
	func _hall() -> void:
		var p: Vector3 = e.pos; var h := Vector4(0.0, -41.75, 5.97, 2.0); var w := Vector2(4.75, 1.0)
		if p.z < -60.0 and p.x < 58.0 and p.z > -70.5: h = Vector4(1.0, -65.0, 5.97, 0.0); w.x = 5.0
		elif p.x >= 58.0: h = Vector4(1.0, -65.0, 16.0, 0.0); w = Vector2(20.0, 1.6)
		if h != hall: hall = h; mat.set_shader_parameter("hall", h); dmat.set_shader_parameter("hall", h); mat.set_shader_parameter("hall_w", w); dmat.set_shader_parameter("hall_w", w)

	## it has just let a bolt go (Robots.fire): the lens blinks bright, and it rocks back
	func fired() -> void: kick = 1.0

	## each frame it is drawn (Enemies.update): its mesh by distance, how it leans and rocks in the air, where its camera
	## looks, the light in its lenses (every frame up close, less often further off)
	func sync(dt: float, cam: Transform3D) -> void:
		tick += 1; acc += dt; clock += dt; shade(); kick = maxf(0.0, kick - dt * 7.0)
		var lw := want_lod()
		if lw != lod: lod = lw; mi.mesh = DroneArt.meshes()[lod]
		if (tick + nth) % (1 if lod == 0 else mini(lod, 3)) != 0: return
		var st := minf(acc, 0.1); var real := maxf(acc, 0.001); acc = 0.0; var p: Vector3 = e.pos; var yaw: float = e.yaw; var c := cos(yaw); var s := sin(yaw)
		var d := (p - last) / real if last.is_finite() else Vector3.ZERO
		if d.length_squared() > 900.0: d = Vector3.ZERO   # (moved in one go)
		last = p; vel = vel.lerp(Vector3(d.x * c - d.z * s, d.y, d.x * s + d.z * c), 1.0 - exp(-st * 7.0))
		# banking into the way it slides, rocking as it catches itself, never quite still in the air
		var want := Vector2(clampf(-vel.x * 0.052, -0.34, 0.34) + sin(clock * 2.3 + nth) * 0.020 + sin(clock * 5.1) * 0.008, clampf(vel.z * 0.022, -0.14, 0.16) + sin(clock * 1.9 + nth * 2.0) * 0.018 - kick * 0.10)
		var n := ceili(st / 0.02)
		for i in n: lean_v += ((want - lean) * 95.0 - lean_v * 10.5) * (st / n); lean += lean_v * (st / n)
		tilt.rotation = Vector3(lean.y, sin(clock * 1.3 + nth) * 0.03, lean.x); tilt.position = Vector3(sin(clock * 1.7 + nth) * 0.012, sin(clock * 2.6 + nth * 1.3) * 0.018, -0.03 * kick)
		var lit := (0.55 + 0.12 * sin(clock * 9.0) + 2.6 * kick) if e.alert else 0.16 + 0.12 * maxf(0.0, sin(clock * 2.2))
		if absf(lit - eye) > 0.02: _eye(lit)
		if (tick + nth) % 16 < 3: _hall()
		dmat.set_shader_parameter("ghost", fmod(clock * 7.5, TAU))
		if lod > 1: return
		spin = fmod(spin + st * 31.0, TAU)
		for i in 8: props[i].x = spin * float(TURN[i]) + i
		var aim := Vector2(sin(clock * 0.55 + nth) * 1.1, 0.35 + 0.25 * sin(clock * 0.37))
		if e.alert:   # the camera on you
			var q: Vector3 = tilt.global_transform.affine_inverse() * (e.eyes(cam.origin) as Vector3) - BALL_AT; aim = Vector2(clampf(atan2(q.x, q.z), -2.4, 2.4), clampf(atan2(-q.y, Vector2(q.x, q.z).length()), -0.5, 1.35))
		gaze += (aim - gaze) * (1.0 - exp(-st * (9.0 if e.alert else 2.0)))
		mat.set_shader_parameter("props", props); mat.set_shader_parameter("look", Vector4(gaze.x, gaze.y - LOOK_DOWN, lean_v.x * 0.05 - lean.x * 0.25, -lean_v.y * 0.05 - lean.y * 0.25))

	## what it sounds like now (Robots._hum): which loop, how loud, how high; nothing once it has burst. Working harder as it goes or
	## climbs, each tuned a little apart; shot, what is left of it over-revs and knocks, or (its queen dead) runs down
	func voice() -> Array:
		match how:
			"": return ["drone_hum", 1.0, 1.0 + 0.013 * (nth % 5 - 2) + minf(vel.length(), 7.0) * 0.016 + clampf(vel.y, -2.0, 2.0) * 0.03 + 0.05 * kick]
			"spin": return ["drone_wail", 1.5, 1.10 + 0.14 * sin(age * 9.0) - 0.24 * minf(1.0, age / 1.6)]
			"short": return ["drone_wail", 1.3, 0.74 + 0.5 * absf(sin(age * 47.0))]
			"drop": return ["drone_hum", 0.15 + 0.85 * props[0].y, 0.45 + 0.55 * props[0].y] if props[0].y > 0.02 else []
		return []
	func where() -> Vector3: return e.pos if how == "" else pp[FRAME]

	# ---- how it comes down ----
	var how := ""                      # "": flying. Shot: "spin" an arm's propellers gone, round and down; "short" its battery about to go; "drop" its queen dead, its motors cut; "gone" up in a burst
	var age := 0.0; var go_t := 0.0; var gone_t := -1.0   # how long since it was shot, when it is to burst (if it has struck nothing by then), when it did
	var arm := -1; var bend := Transform3D.IDENTITY       # the arm that was hit, and how it hangs
	var shot: DroneBoom.Shot = null; var stamp := 0; var at0 := Vector3.ZERO; var push := Vector3.ZERO
	var hit_l := Vector3.ZERO; var hit_f := -1; var hit_big := false   # the last hit: where on it, in which frame, whether a blast's
	# its pieces: which one each part goes with (its root; at first all with the frame), and each root's place, speed, turn and spin
	var root := PackedInt32Array(); var kids := {}; var pp: Array[Vector3] = []; var pv: Array[Vector3] = []; var pb: Array[Basis] = []; var pw: Array[Vector3] = []; var k2 := PackedFloat32Array(); var far := PackedFloat32Array(); var rest := PackedFloat32Array(); var burn := PackedFloat32Array()
	var rows := PackedVector4Array(); var ya := 0.0; var yw := 0.0; var tip := 0.0; var yaw0 := 0.0; var room: Array = []; var floor_y := 0.0; var top_y := 30.0; var puff_t := 0.0; var zap_t := 0.0; var clinks := 0; var moving := true; var b0 := Basis.IDENTITY
	var left := {}   # (where each piece last let its smoke go)
	var solid: Array[AABB] = []; var solid_at := Vector3.ZERO; var slack := PackedFloat32Array(); var atop := false   # what stands within reach (walls, the ceiling, barricades, desks), how far each piece may go before there is any of it to strike, and whether the one in hand is just over some of it

	func hit(at: Vector3, _dir, _weak: bool, _dmg: float, _fx) -> Vector3:   # (gives back where on it that was, as the rhino's and the zebra's)
		var d := at - (e.pos as Vector3); var c := cos(e.yaw); var s := sin(e.yaw); hit_l = Vector3(d.x * c - d.z * s, d.y, d.x * s + d.z * c); hit_f = Engine.get_process_frames(); hit_big = crew != null and crew.en != null and crew.en.blast
		return at

	## it has been shot down (Enemies.kill). What the burst of the boxes it takes the place of drew from the fights' random numbers is
	## drawn all the same; the rest draws on its own. weak: its camera hit; dir: the way the shot went
	func die(weak: bool, dir) -> bool:
		DroneArt.spend(crew.fx); var known := hit_f == Engine.get_process_frames(); push = (dir as Vector3) if dir != null else Vector3.ZERO; push.y = clampf(push.y, -0.3, 0.6); arm = -1
		if known and not hit_big and not weak:
			for i in 4:
				if hit_l.distance_to(HUB[i]) < 0.17: arm = i
		if e.bee_fall: how = "drop"; go_t = 4.0; puff_t = rng.randf_range(0.0, 0.5)   # (one after another, not all in the one instant)
		elif weak or (known and hit_big): how = "short"; go_t = 0.0
		elif arm >= 0: how = "spin"; go_t = 1.9
		elif rng.randf() < 0.3: how = "spin"; go_t = 1.9; arm = rng.randi() % 4
		else: how = "short"; go_t = rng.randf_range(0.16, 0.34)
		age = 0.0; gone_t = -1.0; at0 = e.pos; yaw0 = e.yaw; b0 = (Basis(Vector3.UP, e.yaw) * Basis(Vector3.RIGHT, e.g.rotation.x) * tilt.basis).orthonormalized(); room = Ship.room_at(at0.x, at0.z)
		if room.is_empty(): room = [at0.x - 40.0, at0.z - 40.0, at0.x + 40.0, at0.z + 40.0, 30.0, ""]
		top_y = Ship.ceil_at(at0.x, at0.z) - 0.08; root.resize(NB); root.fill(FRAME); k2.resize(NB); far.resize(NB); rest.resize(NB); rest.fill(0.0); burn.resize(NB); burn.fill(-1.0); rows.resize(NB * 3)
		for a: Array in [pp, pv, pw]: a.resize(NB); a.fill(Vector3.ZERO)
		slack.resize(NB); _about(at0)
		pb.resize(NB); pb.fill(b0); var c := cos(yaw0); var s := sin(yaw0); var v := Vector3(vel.x * c + vel.z * s, vel.y, -vel.x * s + vel.z * c).limit_length(7.0)
		pp[FRAME] = at0 + b0 * (MID[FRAME] + b0.inverse() * Basis(Vector3.UP, e.yaw) * tilt.position); pv[FRAME] = v + push * 1.3; yw = 0.0; ya = 0.0; tip = 0.0; bend = Transform3D.IDENTITY; clinks = 0; moving = true; _family()
		e.g.transform = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * e.scale), at0); tilt.transform = Transform3D.IDENTITY; mi.custom_aabb = AABB(Vector3.ONE * -8.0, Vector3.ONE * 16.0); stand.custom_aabb = mi.custom_aabb; disc.custom_aabb = mi.custom_aabb
		if lod < 0: lod = want_lod(); mi.mesh = DroneArt.meshes()[lod]
		mat.set_shader_parameter("apart", 1.0); if flash_on: glow("")
		floor_y = Phys.ground_at(at0.x, at0.y, at0.z, 0.2); shot = crew.boom().take(at0, floor_y, room); stamp = shot.stamp
		if how == "spin":   # that arm's two propellers fly off it, still turning, and the arm hangs
			for i in 2: _loose(PROP + arm * 2 + i, _dir() * 1.5 + Vector3(0, 2.2 - 3.0 * i, 0) + pb[FRAME] * (HUB[arm] as Vector3).normalized() * 3.0, Vector3(0, 34.0 * float(TURN[arm * 2 + i]), 0)); props[arm * 2 + i].y = 0.0
			var h: Vector3 = HUB[arm]; var j := h * 0.36; bend = Transform3D(Basis(Vector3(h.z, 0, -h.x).normalized(), rng.randf_range(0.18, 0.5)) * Basis(Vector3.UP, rng.randf_range(-0.2, 0.2)), Vector3.ZERO); bend.origin = j - bend.basis * j
			crew.boom().spurt(shot, _at(h), 12, pb[FRAME] * h.normalized() - push, 6.5, true); _props()
		if how != "drop": Snd.play("drone_hit", 1.0, at0, true)
		if how == "short" and go_t > 0.0: Snd.play("drone_zap", 1.0, at0, true); crew.boom().spurt(shot, at0 + b0 * hit_l if known else at0, 10, -push, 5.0, true)
		if go_t <= 0.0: _burst(false)
		_show(1.0); return true

	func _dir() -> Vector3:
		var z := rng.randf_range(-1.0, 1.0); var a := rng.randf() * TAU; var r := sqrt(1.0 - z * z); return Vector3(cos(a) * r, z, sin(a) * r)
	## where a point of the whole drone is now (as long as it goes with the frame)
	func _at(p: Vector3) -> Vector3: return pp[FRAME] + pb[FRAME] * (p - (MID[FRAME] as Vector3))

	## which parts go with each root, how hard each is to turn (its radius of gyration squared), how far its furthest point is from its middle
	func _family() -> void:
		kids.clear()
		for i in NB:
			if not kids.has(root[i]): kids[root[i]] = []
			kids[root[i]].push_back(i)
		for r: int in kids:
			var s := 0.0; var n := 0.0; var m: Vector3 = MID[r]; var d := 0.0
			for i: int in kids[r]:
				var h: Vector3 = HALF[i]; var w := h.x * h.y * h.z + 2e-5; s += w * ((MID[i] as Vector3).distance_squared_to(m) + h.length_squared() / 3.0); n += w
				for q: Vector3 in DroneArt.hull()[i]: d = maxf(d, m.distance_squared_to(q))
			k2[r] = maxf(s / n, 0.0004); far[r] = sqrt(d)
	## part i comes off whatever it goes with, thrown at v (over what it had), spinning at w (in its own axes)
	func _loose(i: int, v: Vector3, w: Vector3) -> void:
		var r := root[i]; var b := pb[r]; var c := pp[r] + b * ((MID[i] as Vector3) - (MID[r] as Vector3)); root[i] = i; pp[i] = c; pb[i] = b; pv[i] = pv[r] + pw[r].cross(c - pp[r]) + v; pw[i] = b * w; rest[i] = 0.0; _family()

	## up it goes. low: on the floor
	func _burst(low: bool) -> void:
		how = "gone"; gone_t = age; var o := _at(Vector3(0, 0.02, 0)); var B := pb[FRAME]; var v := pv[FRAME]; var bm := crew.boom()
		if shot == null or shot.stamp != stamp: shot = bm.take(o, floor_y, room); stamp = shot.stamp
		floor_y = Phys.ground_at(o.x, o.y + 0.1, o.z, 0.2); shot.floor_y = floor_y; _about(o)
		bm.burst(shot, o, v, push * (0.4 if low else 1.0), low, rng.randf_range(0.92, 1.12)); Snd.play("drone_boom", 1.0, o, true)
		# what tears off, and what stays with the frame: its battery is what went up, so nothing is left of that
		root[BATT] = BATT; rest[BATT] = -1.0; var stay := {ARM: 0.34, ARM + 1: 0.34, ARM + 2: 0.34, ARM + 3: 0.34, POD: 0.22, SKID: 0.45, SKID + 1: 0.45, YOKE: 0.5, WHIP: 0.4, BOX: 0.5, ESC: 0.5, ESC + 1: 0.5}
		var was := root.duplicate(); var c0 := pp[FRAME]
		for i in range(1, NB):
			if was[i] != FRAME: continue   # (already gone)
			var mum := FRAME
			if i >= PROP and i < PROP + 8: mum = ARM + (i - PROP) / 2
			elif i == BALL: mum = YOKE
			if rng.randf() < (float(stay.get(i, 0.35))): root[i] = root[mum]; continue
			var d := B * (MID[i] as Vector3); d = (d.normalized() + _dir() * 0.7 + push * 0.45 + Vector3(0, 0.35, 0)).normalized(); var c := c0 + B * ((MID[i] as Vector3) - (MID[FRAME] as Vector3))
			root[i] = i; pp[i] = c; pb[i] = B; rest[i] = 0.0; pv[i] = v * 0.55 + pw[FRAME].cross(c - c0) + d * float(FLY[i]) * rng.randf_range(0.6, 1.25) + Vector3(0, rng.randf_range(0.6, 2.4), 0); pw[i] = _dir() * float(WHIRL[i]) * rng.randf_range(0.4, 1.0)
			if low: pv[i].y = absf(pv[i].y) + 0.8
			if i >= PROP and i < PROP + 8: pw[i] = B.y * float(TURN[i - PROP]) * rng.randf_range(20.0, 38.0) + _dir() * 5.0   # (a propeller goes on turning, and sails)
		for i in range(PROP, PROP + 8):   # (one that stayed on an arm that went goes with that arm)
			if was[i] == FRAME and root[i] != i: root[i] = root[ARM + (i - PROP) / 2]
		pv[FRAME] = v * 0.4 + push * 1.0 + Vector3(rng.randf_range(-1, 1), rng.randf_range(1.6, 3.0) if low else rng.randf_range(0.2, 1.4), rng.randf_range(-1, 1)); pw[FRAME] = _dir() * rng.randf_range(4.0, 9.0); _family()
		var f := kids.keys().filter(func(q: int) -> bool: return q != BATT and (q < PROP or q > PROP + 7))   # (three of the pieces trail smoke; what is left of the frame burns on)
		for i in mini(3, f.size()): burn[f[rng.randi() % f.size()]] = rng.randf_range(0.5, 1.0)
		burn[FRAME] = 2.4
		for i in 8: props[i].y = 0.0
		disc.visible = false; _props(); _eye(0.0); mat.set_shader_parameter("wound", Vector4(0, 0, 0, 9)); left.clear()

	## each frame once it is shot (Enemies.update_dying)
	func fall(dt: float, cam: Transform3D) -> void:
		if how == "": return
		tick += 1; clock += dt; age += dt; e.dist = cam.origin.distance_to(pp[FRAME]); shade(); var lw := want_lod()
		if lw != lod: lod = lw; mi.mesh = DroneArt.meshes()[lod]
		var end := clampf((float(e.dead_t) - 4.15) / 0.55, 0.0, 1.0)   # (at the last its pieces shrink away, as every other's do)
		if moving:
			var n := clampi(ceili(dt / 0.0175), 1, 4); moving = false
			for i in n: _step(dt / n)
		if how != "gone": moving = true; _dress(dt)
		else:
			var g := age - gone_t; mat.set_shader_parameter("char_k", 0.86); mat.set_shader_parameter("heat", exp(-g * 1.7))
			_smoulder(dt, g)
		if moving or end > 0.0 or tick % 30 == 0: _show(1.0 - end * end * (3.0 - 2.0 * end))

	func _step(h: float) -> void:
		var F := FRAME
		if how != "gone":
			var v := pv[F]
			if how == "spin":   # the lift that is left holds it up less and less; its motors' twist, no longer made up for, turns it faster and faster, the arm it lost low
				var k := minf(1.0, age / 0.8); v += (pb[F].y * lerpf(0.86, 0.40, k) - Vector3.UP) * (9.8 * h); v.x *= exp(-0.35 * h); v.z *= exp(-0.35 * h)
				yw = lerpf(yw, 10.5 * (1.0 if arm % 3 == 0 else -1.0), 1.0 - exp(-h * 3.2)); ya += yw * h; tip = lerpf(tip, 0.62 + 0.30 * sin(age * 8.5), 1.0 - exp(-h * 5.0)); var r: Vector3 = (HUB[arm] as Vector3).normalized()
				pb[F] = Basis(Vector3.UP, ya) * b0 * Basis(Vector3.UP.cross(r).normalized(), tip); pw[F] = Vector3(0, yw, 0)
			elif how == "drop":
				if puff_t > 0.0: puff_t -= h; v *= exp(-2.0 * h)
				else:
					if pw[F] == Vector3.ZERO: pw[F] = _dir() * rng.randf_range(1.2, 3.2); pw[F].y *= 0.4
					v.y -= 9.8 * h; v.x *= exp(-0.3 * h); v.z *= exp(-0.3 * h); _turn(F, h)
			else:   # it stutters where it is
				v *= exp(-3.0 * h); v.y -= 3.0 * h; var j := 0.05 + 0.12 * age / maxf(go_t, 0.01); pb[F] = b0 * Basis.from_euler(Vector3(sin(age * 71.0) * j, sin(age * 43.0) * j * 0.6, sin(age * 57.0 + 1.0) * j))
			pv[F] = v; pp[F] += v * h; var p := pp[F]; var fl := Phys.ground_at(p.x, p.y, p.z, 0.12); var side := Vector3.ZERO; slack[F] -= v.length() * h
			if p.distance_squared_to(solid_at) > 9.0: _about(p)
			if slack[F] <= 0.0 and how != "short": side = _beside(p)
			if p.y < fl + 0.17: pp[F].y = fl + 0.17; _burst(true)
			elif side != Vector3.ZERO: push = side * 0.5; pv[F] *= 0.2; _burst(false)
			elif age >= go_t: _burst(false)
		for r: int in kids:
			if rest[r] < 0.0 or (r == F and how != "gone"): continue
			_fly(r, h); moving = true

	func _turn(r: int, h: float) -> void:
		var w := pw[r]; var l := w.length()
		if l > 1e-4: pb[r] = (Basis(w / l, l * h) * pb[r]).orthonormalized()

	## a piece in the air, or rolling to a stop on the floor: it falls, turns, and is pushed back at its lowest corner where that
	## strikes (so it tumbles as a thing of its shape would), then lies as it can stand, still (rest -1)
	func _fly(r: int, h: float) -> void:
		var v := pv[r]; var w := pw[r]; var a: float = AIR[r]; var prop := r >= PROP and r < PROP + 8; v.y -= 9.8 * h
		if prop: var u := pb[r].y; v -= u * u.dot(v) * minf(1.0, 3.4 * h); v += Vector3(u.x, absf(u.y), u.z) * absf(w.dot(u)) * 0.10 * h   # (a blade's flat side holds the air; still turning, it sails)
		v *= exp(-a * h); w *= exp(-(0.5 + a * 0.5) * h); pv[r] = v; pw[r] = w; pp[r] += v * h; _turn(r, h)
		var c := pp[r]
		if v.y > 0.0 and c.y > top_y: v.y *= -0.3; c.y = top_y; pv[r] = v; pp[r] = c   # (the ceiling, where there is no more of it than its height)
		slack[r] -= v.length() * h; atop = false; var held := slack[r] <= 0.0 and _against(r)
		if held: v = pv[r]; w = pw[r]; c = pp[r]
		if c.y - far[r] > 0.35 + floor_y and v.y > -2.0 and not atop: return   # (well clear of the floor)
		var B := pb[r]; var up := Vector3(B.x.y, B.y.y, B.z.y); var m: Vector3 = MID[r]; var low := INF; var at := m; var big := r == FRAME
		for i: int in kids[r]:   # its lowest point
			for q: Vector3 in DroneArt._hull[i]:
				var y := up.dot(q)
				if y < low: low = y; at = q
		low = up.dot(at - m)
		var fl := Phys.ground_at(c.x, maxf(c.y + low + 0.25, c.y - 0.06), c.z, 0.0); var gap := c.y + low - fl   # (what is under its middle, no higher than that)
		if gap > 0.0: return
		# where it stands: of all that touches (within 6 mm) the point nearest under its middle. Under it, it stands; beside it, it tips over
		var on := PackedVector2Array(); var lim := low + up.dot(m) + 0.006
		for i: int in kids[r]:
			for q: Vector3 in DroneArt._hull[i]:
				if up.dot(q) < lim: var x := B * (q - m); on.push_back(Vector2(x.x, x.z))
		var p := on[0]
		for k in 6:
			var s := p; var sd := INF
			for q in on:
				var d := p.dot(q)
				if d < sd: sd = d; s = q
			if p.length_squared() - sd < 1e-6: break
			var d := s - p; p += d * clampf(-p.dot(d) / d.length_squared(), 0.0, 1.0)
		pp[r].y -= gap if gap > -0.15 else -0.05; _strike(r, Vector3(p.x, low, p.y), Vector3.UP); v = pv[r]; w = pw[r]   # (tipped over onto the top of something it stood against, it is lifted onto it, not all at once)
		# on the floor: it slides and rolls to a stop. Slow, and standing on what is under its middle, it only rocks (within those 6 mm):
		# held harder then, and still after a seventh of a second of it, all told; tipping over it is let go its own way
		var sits := p.length_squared() < 2e-4 and v.length_squared() < 0.16 and w.length_squared() < 4.0
		w *= exp(-(26.0 if sits else 4.0) * h); v.x *= exp(-3.5 * h); v.z *= exp(-3.5 * h); pv[r] = v; pw[r] = w
		rest[r] = rest[r] + h if sits and not held else maxf(0.0, rest[r] - h * 0.4)
		if rest[r] > 0.14: rest[r] = -1.0

	## a piece strikes something with one of its corners (at: from its middle), a face that looks along n: it is turned back there, a
	## little of it springing, and the face rubs along it
	func _strike(r: int, at: Vector3, n: Vector3) -> void:
		var v := pv[r]; var w := pw[r]; var vc := v + w.cross(at); var hard := -vc.dot(n)
		if hard <= 0.0: return
		var K := k2[r]; var rn := at.cross(n); var j := hard * (1.0 + (0.34 if hard > 0.9 else 0.0)) / (1.0 + rn.length_squared() / K); v += n * j; w += rn * (j / K)
		var sl := vc + n * hard; var sp := sl.length()
		if sp > 0.001: var t := sl / sp; var rt := at.cross(t); var jt := minf(0.45 * j, sp / (1.0 + rt.length_squared() / K)); v -= t * jt; w -= rt * (jt / K)
		pv[r] = v; pw[r] = w.limit_length(34.0); var c := pp[r]; var big := r == FRAME
		if hard > 1.7 and clinks < 4 and (big or HALF[r].length() > 0.09): clinks += 1; _clink(c, minf(1.0, hard * 0.16) * (1.0 if big else 0.7))
		if hard > 2.6 and shot.stamp == stamp and age - gone_t < 1.6: crew.boom().spurt(shot, c + at, 3, n, 2.8)

	## what stands within reach of a place
	func _about(p: Vector3) -> void:
		solid.clear(); solid_at = p; slack.fill(0.0); var f := Phys.floor_y(p.x, p.z) + 0.1
		for b in Phys.query_near(p.x - 9.0, p.z - 9.0, p.x + 9.0, p.z + 9.0):
			if b.maxy > f: var y := b.miny if b.miny > f else b.miny - 2.0; solid.push_back(AABB(Vector3(b.minx, y, b.minz), Vector3(b.maxx - b.minx, b.maxy - y, b.maxz - b.minz)))   # (what stands on the floor goes on down through it: a piece a moment under the floor beside it has not come from below)

	## the drone, still whole, by the side of something: the way off it (zero: nothing there; then how far it is to the nearest is kept)
	func _beside(p: Vector3) -> Vector3:
		var to := 3.0
		for b in solid:
			var d := (b.position - p).max(p - b.end); var o := d.max(Vector3.ZERO); to = minf(to, o.length() - 0.34)
			if d.y < 0.0 and o.length_squared() < 0.1156: return (Vector3(signf(p.x - b.get_center().x) if d.x > d.z else 0.0, 0.2, signf(p.z - b.get_center().z) if d.z >= d.x else 0.0))
		slack[FRAME] = to; return Vector3.ZERO

	## a piece against what stands about it: the corner of it that is furthest in comes out by the shortest of the ways it can have
	## gone in, and is turned back there. True while any of it is in. In the open it only finds how far it is to the nearest thing,
	## and is not asked again until it has gone as far
	func _against(r: int) -> bool:
		var to := 3.0; var held := false; var m: Vector3 = MID[r]
		for b in solid:
			var c := pp[r]; var lo := b.position; var hi := b.end; var gap := (lo - c).max(c - hi).max(Vector3.ZERO).length() - far[r]
			if gap > 0.0: to = minf(to, gap); continue
			to = 0.0; var o := c if not b.has_point(c) else solid_at   # (its middle in it already: it came from where the drone was)
			if o.y >= hi.y and o.x > lo.x and o.x < hi.x and o.z > lo.z and o.z < hi.z: atop = true; continue   # (over it: it is the floor there, _fly's)
			var B := pb[r]; var deep := 0.0; var n := Vector3.ZERO; var at := Vector3.ZERO; var mid := 0.0
			for k in 4:   # its furthest point each way it can have come (and its middle, 3: a piece astride a corner has no point of its own in)
				var x := Vector3.ZERO
				if k < 3:
					var s := 1.0 if o[k] > hi[k] else (-1.0 if o[k] < lo[k] else 0.0)
					if s == 0.0: continue
					var l := Vector3(B.x[k], B.y[k], B.z[k]) * s; var low := INF; var q0 := m
					for i: int in kids[r]:
						for q: Vector3 in DroneArt._hull[i]:
							var y := l.dot(q)
							if y < low: low = y; q0 = q
					x = B * (q0 - m)
				var w := c + x
				if not b.has_point(w): continue
				var d := INF; var nn := Vector3.ZERO
				for j in 3:
					var dj := hi[j] - w[j] if o[j] > hi[j] else (w[j] - lo[j] if o[j] < lo[j] else INF)
					if dj < d: d = dj; nn = Vector3.ZERO; nn[j] = 1.0 if o[j] > hi[j] else -1.0
				if k == 3: mid = d + 0.01
				if d < INF and d > deep: deep = d; n = nn; at = x
			if deep <= 0.0: continue
			pp[r] = c + n * maxf(minf(deep, 0.03), mid); _strike(r, at, n); held = held or deep > 0.004   # (its middle comes out at once, the rest of it in a step or two)
		slack[r] = to; return held

	func _clink(at: Vector3, k: float) -> void:
		if e.dist < 30.0 and Snd.spare() > 4: Snd.play("drone_bits", k, at, true)

	## while it is still whole: the smoke and the sparks behind it, the arcs over it, its propellers
	func _dress(dt: float) -> void:
		var bm := crew.boom(); var ours := shot != null and shot.stamp == stamp; var o := pp[FRAME] - at0; disc.transform = Transform3D(pb[FRAME], o - pb[FRAME] * (MID[FRAME] as Vector3)); spin = fmod(spin + dt * 31.0, TAU)
		for i in 8: props[i].x = spin * float(TURN[i]) + i
		dmat.set_shader_parameter("ghost", fmod(clock * 7.5, TAU))
		if how == "drop" and puff_t <= 0.0:
			for i in 8: props[i].y = maxf(0.0, props[i].y - dt * 3.0)
		_props()
		if how == "spin":
			puff_t -= dt; zap_t -= dt; var stump := _at(bend * (HUB[arm] as Vector3))
			if puff_t <= 0.0 and ours: puff_t = 0.032; bm.smoke(shot, stump, pv[FRAME] * 0.25, 0.15, 1.1, 0.72, left.get(-1, stump)); left[-1] = stump
			if zap_t <= 0.0 and ours: zap_t = rng.randf_range(0.03, 0.09); bm.spurt(shot, stump, 2, pb[FRAME] * (HUB[arm] as Vector3).normalized(), 5.0, true)
			var hb: Vector3 = HUB[arm]; mat.set_shader_parameter("char_k", minf(0.9, age * 2.0)); mat.set_shader_parameter("heat", minf(1.0, age * 3.0)); mat.set_shader_parameter("wound", Vector4(hb.x, hb.y, hb.z, 0.16 + 0.22 * age)); _eye(1.1 if fmod(age * 9.0, 1.0) < 0.5 else 0.1)
		elif how == "short":
			zap_t -= dt; var u := age / maxf(go_t, 0.01); _eye(2.4 if fmod(age * 27.0, 1.0) < 0.45 else 0.0); mat.set_shader_parameter("char_k", 0.8 * u); mat.set_shader_parameter("heat", u); mat.set_shader_parameter("wound", Vector4(0.0, 0.07, -0.07, 0.10 + 0.16 * u))
			if zap_t <= 0.0 and ours:
				zap_t = 0.022; var a := _at(Vector3(rng.randf_range(-0.13, 0.13), rng.randf_range(-0.06, 0.17), rng.randf_range(-0.2, 0.2))); bm.arc(shot, a, a + _dir() * rng.randf_range(0.16, 0.42), 0.06)
				bm.spurt(shot, a, 2, Vector3.UP, 4.5, true); bm.smoke(shot, _at(Vector3(0, 0.1, -0.07)), Vector3(0, 0.6, 0), 0.16, 0.8 * u, 0.5)
		elif puff_t <= 0.0: _eye(0.0)

	## the smoke off the pieces that still burn
	func _smoulder(dt: float, g: float) -> void:
		if shot == null or shot.stamp != stamp or g > 2.4: return
		puff_t -= dt
		if puff_t > 0.0: return
		puff_t = 0.045 if g < 1.0 else 0.13
		for r: int in kids:
			if burn[r] > g: crew.boom().smoke(shot, pp[r], pv[r] * 0.2, 0.10 if r != FRAME else 0.14, clampf(1.05 - g * 0.6, 0.0, 1.0), 0.55 * (1.0 - 0.3 * g), left.get(r, pp[r])); left[r] = pp[r]

	## the parts' places into the mesh (k: how big each still is)
	func _show(k: float) -> void:
		for i in NB:
			var r := root[i]; var B := pb[r]; var m: Vector3 = MID[i]; var s := k if i != BATT or how != "gone" else 0.0; var L := B
			var o := pp[r] - at0 + B * (m - (MID[r] as Vector3))
			if r == FRAME and i == ARM + arm: L = B * bend.basis; o = pp[r] - at0 + B * (bend * m - (MID[r] as Vector3))
			o -= L * m * s; L = L.scaled(Vector3.ONE * s); var j := i * 3
			rows[j] = Vector4(L.x.x, L.y.x, L.z.x, o.x); rows[j + 1] = Vector4(L.x.y, L.y.y, L.z.y, o.y); rows[j + 2] = Vector4(L.x.z, L.y.z, L.z.z, o.z)
		mat.set_shader_parameter("bones", rows)
