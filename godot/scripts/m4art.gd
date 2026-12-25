class_name M4Art
extends RefCounted
## The assault rifle (AR-7) as the reference pictures show it: an M4 carbine with an A2 flash hider, the stepped barrel and
## its triangular front sight base, a four-rail handguard, the flat-top upper with its rail, a flip-up rear sight and the
## charging handle, the lower with its flared magazine well, trigger guard and a stippled pistol grip, a curved 30-round
## magazine, the buffer tube and a wide collapsible stock; a tan laser box on the rail. Its parts go on as the pictures
## show them too: the holographic sight, the vertical grip (and the rest of the customisation's parts in the same make).
## Measured from the side view (2000 x 1116: the muzzle's tip at x 89, the butt at x 1911, the bore at y 560), scaled to
## the length the game's rifle has always had (the muzzle at -0.56 m, the butt at +0.38 m).
## Shapes are ArtKit's; what each is made of is drawn by the shader below, lit by the place's own light: anodised
## aluminium with fine scratches and its edges worn to the bright metal, parkerised steel, matte polymer, the grip's
## stippling, rubber, the tan laser box, white markings. The gun's paint (customisation) colours the aluminium (groups 1)
## and, darker, the polymer furniture (2); steel, rubber and the laser box keep their own colours.

const S := 0.94 / 1822.0
const BORE := 0.004
## the side view's pixels as the gun's own metres: x along the gun (z, + back toward you), y up
static func zp(px: float) -> float: return (px - 89.0) * S - 0.56
static func yp(py: float) -> float: return (560.0 - py) * S + BORE

# what each surface is (UV2.x in the mesh) and its paint group (UV2.y)
const PLAIN := 0; const ALU := 1; const STEEL := 2; const POLY := 3; const STIPPLE := 4; const RUBBER := 5; const TAN := 6; const MARK := 7
const C_ALU := Color("46494d"); const C_ALU2 := Color("3d4044"); const C_STEEL := Color("3a3c3f"); const C_POLY := Color("3a3b3e"); const C_POLY2 := Color("313235")
const C_RUBBER := Color("1e1f21"); const C_TAN := Color("9a8e6e"); const C_TAN2 := Color("847859"); const C_MARK := Color("c9c6bd"); const C_DARK := Color("0d0e10")
const C_LENS := Color("1a2430"); const C_RED := Color("d0301e"); const C_ENGR := Color("5c5f62")

## the soft studio in the guns' reflections (the game has no sky reflections); your arms' too (ArmArt)
const STUDIO_GLSL := """const vec3 S_TOP = vec3(0.86, 0.84, 0.8); const vec3 S_MID = vec3(0.34, 0.31, 0.28); const vec3 S_BOT = vec3(0.06, 0.055, 0.05);
vec3 sky(vec3 d) { return d.y >= 0.0 ? mix(S_MID, S_TOP, pow(d.y, 0.7)) : mix(S_MID, S_BOT, pow(-d.y, 0.5)); }
float panel(vec3 d, vec3 P, float w, float soft) {
	float dist = length(P); vec3 n = P / dist; float c = dot(d, n);
	if (c <= 0.0) return 0.0;
	vec3 z = -n; vec3 x = normalize(cross(vec3(0.0, 1.0, 0.0), z)); vec3 y = cross(z, x); vec3 h = d * (dist / c) - P; float e = soft * dist;
	return (1.0 - smoothstep(w * 0.5 - e, w * 0.5 + e, abs(dot(h, x)))) * (1.0 - smoothstep(w * 0.2 - e, w * 0.2 + e, abs(dot(h, y))));
}
vec3 studio(vec3 d, float r) {
	float soft = 0.02 + r * 0.35; vec3 c = sky(d);
	c = mix(c, vec3(1.25), panel(d, vec3(5.0, 6.0, 2.0), 6.0, soft));
	c = mix(c, vec3(1.1, 0.95, 0.75), panel(d, vec3(-6.0, 4.0, -3.0), 4.0, soft));
	c = mix(c, vec3(1.15), panel(d, vec3(0.0, 8.0, -6.0), 8.0, soft));
	c = mix(c, vec3(0.62, 0.78, 1.0), panel(d, vec3(3.0, -2.0, 7.0), 5.0, soft));
	return c;
}
"""
const SHADER := """
shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx, shadows_disabled;
stencil_mode write, compare_always, 4;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform vec3 paint = vec3(1.0);       // (a screen colour) the customisation's paint...
uniform float paint_on = 0.0;         // ...on or off
uniform float paint_metal = -1.0;     // its own metal and roughness (silver, gold), or the parts' own
uniform float paint_rough = -1.0;
uniform float env_k = 0.9;           // the soft studio in its reflections (the game has no sky reflections)
uniform float wear_k = 1.0;
uniform float heat = 0.0;            // the machine gun's heat (GunModels.heat): its metal reddens and glows
varying vec3 opos; varying vec3 onrm;
%s
%svec3 lin(vec3 s) { return mix(s / 12.92, pow((s + 0.055) / 1.055, vec3(2.4)), step(vec3(0.04045), s)); }
vec4 tri(vec3 p, vec3 n) {
	vec3 w = pow(abs(n), vec3(4.0)); w /= (w.x + w.y + w.z + 1e-5);
	return texture(noise_tex, p.yz) * w.x + texture(noise_tex, p.xz + 0.37) * w.y + texture(noise_tex, p.xy + 0.71) * w.z;
}
void vertex() { opos = VERTEX; onrm = NORMAL; }
void fragment() {
	vec3 base = lin(COLOR.rgb); float metal = UV.x; float rough = UV.y; float extra = COLOR.a;
	int pat = int(UV2.x + 0.5); int grp = int(UV2.y + 0.5);
	if (paint_on > 0.5 && grp > 0) {
		vec3 pc = lin(paint) * (grp == 2 ? 0.68 : 1.0);
		float l = dot(base, vec3(0.2126, 0.7152, 0.0722));
		base = pc * clamp(l / 0.05, 0.72, 1.3);   // (its own shading kept: a lighter part stays a little lighter)
		if (paint_metal >= 0.0) metal = grp == 1 ? paint_metal : paint_metal * 0.6;
		if (paint_rough >= 0.0) rough = grp == 1 ? paint_rough : paint_rough + 0.2;
	}
	float near_k = 1.0 - smoothstep(1.6, 3.2, length(VERTEX));   // the fine detail only close up: in your hands, on a card
	vec4 nz = tri(opos * 16.0, onrm); vec4 fz = tri(opos * vec3(70.0, 70.0, 22.0), onrm);
	// an edge: where the surface turns quickly on the screen (bevels, rims, ribs, the barrel's round) is worn to the metal
	float edge = clamp(length(fwidth(NORMAL)) * 2.6 - 0.22, 0.0, 1.0) * near_k;
	if (pat == 1 || pat == 2) {    // anodised aluminium, parkerised steel
		float sc = smoothstep(0.82, 0.96, fz.r) * near_k;            // fine scratches along the gun
		float bl = (nz.b - 0.5);
		float wear = clamp(edge * (0.35 + nz.g * 0.9) * wear_k + sc * 0.42 + extra, 0.0, 1.0);
		vec3 bare = pat == 1 ? vec3(0.34, 0.35, 0.37) : vec3(0.22, 0.22, 0.23);
		base = mix(base * (1.0 + bl * 0.14 * near_k), bare, wear * 0.6);
		metal = mix(metal, 0.92, wear * 0.75); rough = clamp(mix(rough + bl * 0.14 * near_k, 0.26, wear * 0.7), 0.05, 1.0);
	} else if (pat >= 3 && pat <= 6) {   // polymer, stippling, rubber, the tan box
		float bl = (nz.b - 0.5) * near_k;
		base *= 1.0 + bl * 0.2; rough = clamp(rough + bl * 0.12, 0.05, 1.0);
		if (pat == 4) {   // checkering: little four-sided pyramids in a diamond grid, their upper faces catching the light
			vec2 q = vec2(opos.z + opos.y, opos.z - opos.y) * 360.0; vec2 f = fract(q) - 0.5;
			float lit = abs(f.x) > abs(f.y) ? sign(f.x) : -sign(f.y);
			float groove = smoothstep(0.40, 0.48, max(abs(f.x), abs(f.y)));
			base *= 1.0 + (lit * 0.28 - groove * 0.35) * near_k; rough = clamp(rough - lit * 0.08 * near_k, 0.05, 1.0);
		}
		if (pat == 6) { base = mix(base, base * 1.32, clamp(edge * 0.8 + (fz.r > 0.9 ? 0.4 : 0.0) * near_k, 0.0, 1.0)); }   // scuffed paler at its edges
		if (pat == 3) { base = mix(base, base * 1.6, clamp(edge * 0.5, 0.0, 1.0)); }   // a polymer edge rubbed shiny
	}
	float hot = (pat == 1 || pat == 2) ? heat : 0.0;   // (as the browser game's: the paint mixed towards 0x8a0d06 by k x 0.85, a glow of (0.42, 0.012, 0.004) x k, in its linear numbers)
	base = mix(base, vec3(0.5412, 0.0510, 0.0235), hot * 0.85);
	ALBEDO = albedo_of(base); METALLIC = metal; ROUGHNESS = rough;
	vec3 n = NORMAL; vec3 v = VIEW; float nv = clamp(dot(n, v), 0.0, 1.0);
	vec3 f0 = max(mix(vec3(0.04), base, metal), vec3(0.06));   // (the anodising's coat: a dielectric's sheen, a little more)
	vec3 F = f0 + (max(vec3(1.0 - rough), f0) - f0) * pow(1.0 - nv, 5.0);
	EMISSION = albedo_of(studio(reflect(-v, n), rough) * F * env_k * (1.0 - rough * 0.55) + vec3(0.42, 0.012, 0.004) * hot);
}
"""

static var _shader: Shader = null
static var _parts_mat: ShaderMaterial = null
static var _meshes := {}

## the rifle's material: one for each gun of this make (its paint is its own)
static func mat() -> ShaderMaterial:
	if _shader == null: _shader = Shader.new(); _shader.code = SHADER % [Gfx.ALBEDO_GLSL, STUDIO_GLSL]
	var m := ShaderMaterial.new(); m.shader = _shader; m.set_shader_parameter("noise_tex", RaceArt.noise_tex())
	return m
## the parts' (never painted): one for all
static func parts_mat() -> ShaderMaterial:
	if _parts_mat == null: _parts_mat = mat()
	return _parts_mat

## the customisation's paint on the rifle (as GunModels.apply_look paints the other guns: the receiver takes the colour,
## the furniture a darker shade; silver and gold shinier)
static func set_paint(m: ShaderMaterial, p: Dictionary) -> void:
	if not p.has("c"): m.set_shader_parameter("paint_on", 0.0); m.set_shader_parameter("paint_metal", -1.0); m.set_shader_parameter("paint_rough", -1.0); return
	m.set_shader_parameter("paint_on", 1.0); m.set_shader_parameter("paint", Color(str(p.c)))
	m.set_shader_parameter("paint_metal", float(p.get("metal", -1.0))); m.set_shader_parameter("paint_rough", float(p.get("rough", -1.0)))

static func built(key: String, make: Callable) -> ArrayMesh:
	if not _meshes.has(key):
		var k := ArtKit.new(); make.call(k); _meshes[key] = k.mesh()
	return _meshes[key]

# ---------------- shapes the rifle is made of ----------------
## a round thing along the bore, its outline as [radius, metres forward of z_back] from back to front
static func bore(k: ArtKit, z_back: float, prof: Array, n := 24, y := BORE, x := 0.0, a0 := 0.0, a1 := TAU, caps := true) -> void:
	var p := PackedVector2Array()
	for q: Array in prof: p.push_back(Vector2(float(q[0]), float(q[1])))
	k.at(Vector3(x, y, z_back), Vector3(-PI / 2.0, 0, 0)); k.lathe(p, n, a0, a1, true, caps); k.pop()

## an outline side-on, as the side view's pixels [x, y], made a slab t thick across the gun at x
static func side_px(k: ArtKit, pts: Array, t: float, bevel := 0.002, steps := 2, x := 0.0) -> void:
	var zy: Array = []
	for q: Array in pts: zy.push_back(Vector2(zp(float(q[0])), yp(float(q[1]))))
	RaceArt.side(k, zy, t, bevel, steps, x)

## a Picatinny rail along z from z0 to z1 on a face: its spine and its teeth (the recoil slots between them), standing up
## from the face's own "up" (frame given by the caller)
const RAIL_W := 0.0262; const RAIL_PITCH := 0.0119; const RAIL_TOOTH := 0.0066
const RAIL_TOP := 0.0458                      # the rails' teeth top (the receiver's and the handguard's alike): y 479 in the picture
const HG_X := 0.0290; const HG_H := 0.0329    # the handguard's half width and half height without its rails
const HG_Y := RAIL_TOP - HG_H - 0.0060        # ...and its middle
## (w and pitch: another gun's rail, narrower or finer)
static func rail(k: ArtKit, z0: float, z1: float, base_h := 0.0016, w := RAIL_W, pitch := RAIL_PITCH) -> void:
	k.rbox(Vector3(w * 0.78, base_h, z1 - z0), Vector3(0, base_h * 0.5, (z0 + z1) * 0.5), 0.0004, 1)
	var n := int(floor((z1 - z0) / pitch)); var start := (z0 + z1) * 0.5 - (n - 1) * pitch * 0.5
	var hw := w * 0.5; var ch := minf(0.0028, w * 0.107)
	var tooth := PackedVector2Array([Vector2(-hw, base_h), Vector2(hw, base_h), Vector2(hw, base_h + 0.0015), Vector2(hw - ch, base_h + 0.0042),
		Vector2(-hw + ch, base_h + 0.0042), Vector2(-hw, base_h + 0.0015)])
	for i in n:
		k.at(Vector3(0, 0, start + i * pitch)); k.extrude(tooth, RAIL_TOOTH * pitch / RAIL_PITCH, 0.0004, 1); k.pop()

## rail numbers: the little white figures on every other tooth (as the pictures' "28"), each a few strokes. c: the teeth's
## top face (its z the rail's own), nrm its normal; u the way the figures read, v their up
static func rail_marks(k: ArtKit, z0: float, z1: float, c: Vector3, nrm: Vector3, u: Vector3, v: Vector3, pitch := RAIL_PITCH) -> void:
	k.paint(C_MARK, 0.0, 0.6, MARK)
	var n := int(floor((z1 - z0) / pitch)); var start := (z0 + z1) * 0.5 - (n - 1) * pitch * 0.5
	for i in range(1, n - 1, 2):
		var at := Vector3(c.x, c.y, start + i * pitch)
		_digit(k, 2, at - u * 0.00145, nrm, u, v); _digit(k, 8, at + u * 0.00145, nrm, u, v)

## a figure in seven little strokes on a face (facing nrm): u its width's way, v its height's
const SEGS := {2: "abged", 8: "abcdefg"}
static func _digit(k: ArtKit, n: int, c: Vector3, nrm: Vector3, u: Vector3, v: Vector3) -> void:
	var w := 0.00105; var h := 0.0013; var lw := 0.0004
	var P := {"a": [Vector2(-w, h), Vector2(w, h)], "b": [Vector2(w, h), Vector2(w, 0)], "c": [Vector2(w, 0), Vector2(w, -h)], "d": [Vector2(-w, -h), Vector2(w, -h)],
		"e": [Vector2(-w, 0), Vector2(-w, -h)], "f": [Vector2(-w, h), Vector2(-w, 0)], "g": [Vector2(-w, 0), Vector2(w, 0)]}
	for sg: String in str(SEGS.get(n, "")):
		var a: Vector2 = P[sg][0]; var b: Vector2 = P[sg][1]
		k.strip_line(c + u * a.x + v * a.y, c + u * b.x + v * b.y, lw, nrm)

# ---------------- the rifle's own pieces ----------------
## each piece of the body: [name, role, maker]. role: "" always shown; "iron" only with the iron sights (the front sight's
## frame and post, the rear sight up, the laser box on top); "optic" only with an optic on (the front sight folded, the
## rear sight down, the laser box on the left rail, out of the sight's way); "muzzle" the A2 flash hider, off when a
## muzzle part takes its place
static func pieces() -> Array:
	return [["hider", "muzzle", _hider], ["barrel", "", _barrel], ["fsb", "", _fsb_base], ["fsb_frame", "iron", _fsb_frame], ["fsb_post", "iron", _fsb_post],
		["fsb_fold", "optic", _fsb_fold], ["handguard", "", _handguard], ["peq_top", "iron", _peq_top], ["peq_left", "optic", _peq_left], ["upper", "", _upper],
		["buis_up", "iron", _buis_up], ["buis_down", "optic", _buis_down], ["lower", "", _lower], ["grip", "", _grip], ["mag", "", _mag], ["tube", "", _tube], ["stock", "", _stock]]

static func _hider(k: ArtKit) -> void:   # the birdcage (as the picture's): its collar's two rings, five slots round it, its bottom closed
	k.paint(C_STEEL, 0.42, 0.42, STEEL)
	var zb := zp(188.0); var L := zp(188.0) - zp(89.0)   # (it ends at the muzzle: -0.56)
	bore(k, zb, [[0.0098, 0.0], [0.0119, 0.0015], [0.0119, 0.0075], [0.0108, 0.0088], [0.0108, 0.0105], [0.0121, 0.0118], [0.0121, 0.0172], [0.0112, 0.0186], [0.0112, 0.0206]], 28)
	var s0 := 0.0206; var s1 := L - 0.0062
	var slots := [45.0, 90.0, 135.0, 195.0, 345.0]; var half := 10.0   # (from the right side round over the top: 135 and 195 are the two seen from the left)
	var a: float = float(slots[0]) - half
	for i in slots.size():   # the bars between the slots, and the closed bottom
		var b: float = float(slots[i]) - half
		if b > a: bore(k, zb - s0, [[0.0122, 0.0], [0.0122, s1 - s0]], 8, BORE, 0.0, deg_to_rad(a), deg_to_rad(b), false)
		a = float(slots[i]) + half
	bore(k, zb - s0, [[0.0122, 0.0], [0.0122, s1 - s0]], 20, BORE, 0.0, deg_to_rad(a), deg_to_rad(float(slots[0]) - half + 360.0), false)
	k.paint(C_DARK, 0.2, 0.9, PLAIN); bore(k, zb - s0, [[0.0086, 0.0], [0.0086, s1 - s0]], 20, BORE, 0.0, 0.0, TAU, false)   # its inside, seen through the slots
	k.paint(C_STEEL, 0.42, 0.42, STEEL)
	bore(k, zb - s1, [[0.0122, 0.0], [0.0122, 0.0045], [0.0112, 0.0062]], 28, BORE, 0.0, 0.0, TAU, false)   # the front ring, its edge chamfered
	bore(k, zb - L, [[0.0112, 0.0], [0.0045, 0.0]], 28, BORE, 0.0, 0.0, TAU, false)
	k.paint(C_DARK, 0.1, 0.9, PLAIN); bore(k, zb - L + 0.003, [[0.0045, 0.0], [0.0, 0.0]], 16, BORE, 0.0, 0.0, TAU, false)   # the bore, a little way in

static func _barrel(k: ArtKit) -> void:   # stepped as the picture's: thick out front, the thin stretch ahead of the front sight, then on into the handguard
	k.paint(C_STEEL, 0.43, 0.4, STEEL)
	var zb := zp(188.0)
	bore(k, zp(997.0), [[0.0098, 0.0], [0.0098, zp(997.0) - zp(415.0)]], 22, BORE, 0.0, 0.0, TAU, false)   # (inside the handguard, seen through its vents)
	var f := zb - zp(400.0); var r0 := zp(400.0)
	bore(k, r0, [[0.0106, 0.0], [0.0106, r0 - zp(348.0)], [0.0084, r0 - zp(344.5)], [0.0084, r0 - zp(304.0)], [0.0104, r0 - zp(300.5)], [0.0104, -f + 0.0005]], 26, BORE, 0.0, 0.0, TAU, false)

static func _fsb_base(k: ArtKit) -> void:   # the front sight base's clamp round the barrel, its bayonet lug and sling swivel
	k.paint(C_STEEL, 0.39, 0.45, STEEL)
	var zf := zp(380.0); var zr := zp(470.0)
	k.rbox(Vector3(0.023, 0.03, zr - zf), Vector3(0, BORE + 0.004, (zf + zr) * 0.5), 0.003, 2)
	bore(k, zr - 0.002, [[0.0118, 0.0], [0.0118, zr - zf - 0.004]], 22)   # (the round of it under the barrel)
	k.rbox(Vector3(0.009, 0.007, zp(418.0) - zp(385.0)), Vector3(0, yp(585.0), (zp(385.0) + zp(418.0)) * 0.5), 0.0015, 1)   # the bayonet lug
	k.rbox(Vector3(0.006, 0.012, 0.009), Vector3(0, yp(600.0), zp(478.0)), 0.0015, 1)   # the swivel's ear
	k.at(Vector3(0, yp(628.0), zp(478.0)), Vector3(0, 0, PI / 2.0)); k.torus(0.011, 0.0017, 18, 6); k.pop()
	# the gas block's pin heads, both sides
	for sx: float in [-1.0, 1.0]:
		k.at(Vector3(sx * 0.0115, BORE + 0.011, (zf + zr) * 0.5 - 0.006), Vector3(0, 0, -PI / 2.0 * sx)); k.cyl(0.0024, 0.0024, 0.0012, 10); k.pop()

## the front sight's A-frame (as the picture's): its upright front leg and the deck over the window, the raked rear leg,
## the bar under the window, the two ears at the top (the post stands on the deck between them)
static func _frame(k: ArtKit) -> void:
	k.paint(C_STEEL, 0.39, 0.45, STEEL)
	var t := 0.0112
	side_px(k, [[399.0, 534.0], [399.0, 448.0], [452.0, 448.0], [452.0, 454.0], [412.0, 454.0], [412.0, 534.0]], t, 0.0012, 2)
	side_px(k, [[432.0, 452.0], [451.0, 452.0], [495.0, 529.0], [495.0, 534.0], [476.0, 534.0]], t, 0.0012, 2)
	side_px(k, [[410.0, 534.0], [410.0, 514.0], [466.0, 514.0], [478.0, 534.0]], t, 0.0012, 2)
	for sx: float in [-1.0, 1.0]:   # the ears, the rear leg going on up into them
		k.at(Vector3(sx * 0.0068, 0, 0)); side_px(k, [[398.0, 452.0], [398.0, 420.0], [406.0, 411.0], [426.0, 411.0], [434.0, 420.0], [453.0, 452.0]], 0.0034, 0.0011, 1); k.pop()
static func _fsb_frame(k: ArtKit) -> void: _frame(k)
static func _fsb_post(k: ArtKit) -> void:   # the post on the frame's deck, a bright dot on its tip to find it by
	k.paint(C_STEEL, 0.35, 0.5, STEEL); k.rbox(Vector3(0.0028, yp(420.0) - yp(449.0), 0.0028), Vector3(0, (yp(420.0) + yp(449.0)) * 0.5, zp(410.0)), 0.0006, 1)
	k.paint(Color("ff5a3a"), 0.0, 0.3, PLAIN, 0, 0.0); k.ball(Vector3(0, yp(421.0), zp(410.0)), Vector3(0.0016, 0.0016, 0.0016), 8, 5)
## with an optic on, the front sight lies folded: a flat leaf back over the gas block, its post's dot at its end
static func _fsb_fold(k: ArtKit) -> void:
	var y := BORE + 0.0195; var z0 := zp(398.0); var z1 := zp(468.0)
	k.paint(C_STEEL, 0.39, 0.45, STEEL)
	k.rbox(Vector3(0.012, 0.0036, z1 - z0), Vector3(0, y + 0.0018, (z0 + z1) * 0.5), 0.0012, 1)
	for sx: float in [-1.0, 1.0]: k.rbox(Vector3(0.0028, 0.0052, 0.016), Vector3(sx * 0.0066, y + 0.0026, z1 - 0.008), 0.0009, 1)   # its ears, folded with it
	k.at(Vector3(0.0066, y + 0.0026, z0 + 0.004), Vector3(0, 0, -PI / 2.0)); k.cyl(0.0026, 0.0026, 0.0022, 10); k.pop()   # its hinge pin
	k.paint(Color("ff5a3a"), 0.0, 0.3, PLAIN); k.ball(Vector3(0, y + 0.0038, z1 - 0.003), Vector3(0.0013, 0.0009, 0.0013), 8, 4)

static func _handguard(k: ArtKit) -> void:   # the four-rail handguard: an eight-sided tube, a rail on each flat, vents on its corners
	var z0 := zp(490.0); var z1 := zp(997.0); var yc := HG_Y; var hx := HG_X; var hy := HG_H; var c := 0.0105
	k.paint(C_ALU, 0.19, 0.5, ALU, 1)
	var oct := PackedVector2Array([Vector2(hx - c, hy), Vector2(-(hx - c), hy), Vector2(-hx, hy - c), Vector2(-hx, -(hy - c)), Vector2(-(hx - c), -hy), Vector2(hx - c, -hy), Vector2(hx, -(hy - c)), Vector2(hx, hy - c)])
	k.at(Vector3(0, yc, (z0 + z1) * 0.5)); k.extrude(oct, z1 - z0, 0.0016, 2); k.pop()
	var zs := zp(528.0)   # (the side rails start behind the front screws, as in the picture)
	for face: Array in [[Vector3(0, yc + hy + 0.0002, 0), 0.0, z0 + 0.004], [Vector3(0, yc - hy - 0.0002, 0), PI, z0 + 0.004], [Vector3(hx + 0.0002, yc, 0), -PI / 2.0, zs], [Vector3(-hx - 0.0002, yc, 0), PI / 2.0, zs]]:
		k.at(face[0], Vector3(0, 0, float(face[1]))); rail(k, float(face[2]), z1 - 0.002); k.pop()
	# the vents on the four corners, as the picture's: a round-ended hole, two long slots, a round hole; dark (seen into)
	k.paint(C_DARK, 0.1, 0.9, PLAIN)
	var L := z1 - z0
	for cs: Array in [[1.0, 1.0], [-1.0, 1.0], [1.0, -1.0], [-1.0, -1.0]]:
		var sx: float = cs[0]; var sy: float = cs[1]
		var nrm := Vector3(sx * c, sy * c, 0).normalized(); var at := Vector3(sx * (hx - c * 0.5), yc + sy * (hy - c * 0.5), 0) + nrm * 0.0004
		for v: Array in [[0.128, 0.027, 0.0066], [0.351, 0.057, 0.0054], [0.631, 0.061, 0.0054], [0.817, 0.0142, 0.0072]]:
			var w: float = v[2]
			k.toward(at + Vector3(0, 0, z0 + L * float(v[0])), -nrm, Vector3(0, 0, -1)); k.extrude(ArtKit.rrect(w, float(v[1]), w * 0.49, 4), 0.001, 0.0, 0); k.pop()
	for sx: float in [-1.0, 1.0]:   # the slotted screws at its front, either side
		k.paint(C_STEEL, 0.35, 0.45, STEEL); k.at(Vector3(sx * (hx + 0.0006), yc, zp(510.0)), Vector3(0, 0, -PI / 2.0 * sx)); k.cyl(0.0056, 0.0056, 0.0014, 16); k.pop()
		k.paint(C_DARK, 0.2, 0.7, PLAIN); k.rbox(Vector3(0.0008, 0.0014, 0.0092), Vector3(sx * (hx + 0.0013), yc, zp(510.0)), 0.0003, 1)
	var tx := hx + 0.0062   # (the side rails' teeth tops)
	rail_marks(k, zs, z1 - 0.002, Vector3(-tx, yc, 0), Vector3(-1, 0, 0), Vector3.UP, Vector3(0, 0, -1))
	rail_marks(k, zs, z1 - 0.002, Vector3(tx, yc, 0), Vector3(1, 0, 0), Vector3.UP, Vector3(0, 0, 1))
	rail_marks(k, z0 + 0.004, z1 - 0.002, Vector3(0, yc + hy + 0.0062, 0), Vector3.UP, Vector3(0, 0, 1), Vector3(1, 0, 0))

static func _peq(k: ArtKit) -> void:   # the tan laser box, in its own frame: its base on the rail at y 0, its front toward -z
	var H := yp(418.0) - yp(479.0); var W := 0.066; var zf := -0.042; var zb := 0.05; var fwd := Transform3D(Basis(Vector3.RIGHT, -PI / 2.0), Vector3.ZERO)
	k.paint(C_TAN, 0.15, 0.72, TAN)
	k.rbox(Vector3(W, H - 0.004, zb - zf), Vector3(0, 0.004 + (H - 0.004) * 0.5, (zf + zb) * 0.5), 0.005, 2)   # the housing
	k.paint(C_TAN2, 0.15, 0.75, TAN)
	k.rbox(Vector3(0.03, 0.006, (zb - zf) * 0.8), Vector3(0, 0.003, (zf + zb) * 0.5), 0.0012, 1)   # its rail clamp
	for sx: float in [-1.0, 1.0]:   # its side panels, a little sunk
		k.rbox(Vector3(0.0016, (H - 0.004) * 0.56, (zb - zf) * 0.55), Vector3(sx * (W * 0.5 + 0.0002), 0.004 + (H - 0.004) * 0.52, (zf + zb) * 0.5 + 0.004), 0.0006, 1)
	k.paint(C_TAN, 0.15, 0.72, TAN)
	k.at(Vector3(0.016, 0.004 + H * 0.5, zf + 0.008)); k.push(fwd); k.cyl(0.0125, 0.0125, 0.018, 22); k.pop(); k.pop()   # the illuminator's barrel...
	k.at(Vector3(-0.015, 0.004 + H * 0.42, zf + 0.008)); k.push(fwd); k.cyl(0.0085, 0.0085, 0.013, 18); k.pop(); k.pop()   # ...and the aiming laser's
	k.paint(C_LENS, 0.6, 0.08, PLAIN)
	k.at(Vector3(0.016, 0.004 + H * 0.5, zf - 0.0102)); k.push(fwd); k.cyl(0.0098, 0.0098, 0.001, 22); k.pop(); k.pop()
	k.at(Vector3(-0.015, 0.004 + H * 0.42, zf - 0.0052)); k.push(fwd); k.cyl(0.0062, 0.0062, 0.001, 16); k.pop(); k.pop()
	k.paint(C_RED, 0.0, 0.4, PLAIN); k.ball(Vector3(-0.015, 0.004 + H * 0.42, zf - 0.0062), Vector3(0.0018, 0.0018, 0.0012), 8, 4)
	k.paint(C_TAN2, 0.15, 0.7, TAN)   # the selector knob, the two adjusters on top, the battery cap at the back
	k.at(Vector3(0.004, H - 0.0005, 0.016)); k.cyl(0.0095, 0.009, 0.0045, 20); k.pop()
	k.paint(C_DARK, 0.2, 0.7, PLAIN); k.rbox(Vector3(0.0016, 0.0012, 0.013), Vector3(0.004, H + 0.0045, 0.016), 0.0004, 1)
	k.paint(C_TAN2, 0.15, 0.7, TAN)
	for q: Vector3 in [Vector3(-0.017, H - 0.0005, -0.02), Vector3(0.022, H - 0.0005, -0.02)]: k.at(q); k.cyl(0.0042, 0.0042, 0.0032, 12); k.pop()
	k.at(Vector3(0.012, 0.004 + H * 0.5, zb - 0.002)); k.push(Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3.ZERO)); k.cyl(0.0105, 0.0105, 0.009, 20); k.pop(); k.pop()
	k.at(Vector3(-W * 0.5 - 0.0002, 0.004 + H * 0.52, -0.004), Vector3(0, 0, PI / 2.0)); k.cyl(0.0098, 0.0094, 0.0035, 22); k.pop()   # the dial on its left side...
	k.paint(C_DARK, 0.2, 0.7, PLAIN); k.rbox(Vector3(0.0012, 0.0016, 0.014), Vector3(-W * 0.5 - 0.0038, 0.004 + H * 0.52, -0.004), 0.0004, 1)   # ...its slot
	k.paint(C_MARK, 0.0, 0.6, MARK); k.rbox(Vector3(0.0008, H * 0.3, 0.024), Vector3(W * 0.5 + 0.0012, 0.004 + H * 0.62, 0.026), 0.0002, 1)   # the white labels
	k.rbox(Vector3(0.0008, H * 0.3, 0.024), Vector3(-W * 0.5 - 0.0012, 0.004 + H * 0.62, 0.026), 0.0002, 1)
const PEQ_Z := -0.296   # the laser box's middle along the gun (x 492..700 in the picture)
static func _peq_top(k: ArtKit) -> void:
	k.at(Vector3(0, RAIL_TOP, PEQ_Z)); _peq(k); k.pop()
static func _peq_left(k: ArtKit) -> void:   # on the left rail: its top to the left
	k.at(Vector3(-(HG_X + 0.0062), HG_Y, PEQ_Z), Vector3(0, 0, PI / 2.0)); _peq(k); k.pop()

static func _upper(k: ArtKit) -> void:   # the flat-top upper: its body, the rail along its top, the port, the forward assist, the charging handle
	k.paint(C_ALU, 0.19, 0.48, ALU, 1)
	side_px(k, [[997.0, 500.0], [1392.0, 500.0], [1436.0, 505.0], [1452.0, 516.0], [1460.0, 534.0], [1460.0, 572.0], [997.0, 572.0]], 0.032, 0.0026, 2)   # its body
	side_px(k, [[997.0, 487.0], [1386.0, 487.0], [1428.0, 491.0], [1446.0, 499.0], [1446.0, 503.0], [997.0, 503.0]], 0.026, 0.0016, 2)   # the deck under the rail, narrower
	k.paint(C_ALU2, 0.19, 0.5, ALU, 1)
	k.at(Vector3(0, RAIL_TOP - 0.0058, 0)); rail(k, zp(1001.0), zp(1385.0)); k.pop()
	rail_marks(k, zp(1001.0), zp(1385.0), Vector3(0, RAIL_TOP + 0.0002, 0), Vector3.UP, Vector3(0, 0, 1), Vector3(1, 0, 0))
	# the right side: the dust cover over the ejection port, its catch, the brass deflector behind it, the forward assist
	k.paint(C_ALU2, 0.2, 0.45, ALU, 1)
	k.rbox(Vector3(0.0016, yp(512.0) - yp(548.0), zp(1205.0) - zp(1062.0)), Vector3(0.0166, (yp(512.0) + yp(548.0)) * 0.5, (zp(1062.0) + zp(1205.0)) * 0.5), 0.0006, 1)
	for i in 3: k.rbox(Vector3(0.0008, 0.0008, zp(1190.0) - zp(1078.0)), Vector3(0.0176, yp(518.0 + i * 10.0), (zp(1078.0) + zp(1190.0)) * 0.5), 0.0002, 1)   # its ribs
	k.paint(C_STEEL, 0.35, 0.45, STEEL); k.rbox(Vector3(0.0022, 0.004, 0.006), Vector3(0.0172, yp(541.0), zp(1068.0)), 0.0008, 1)
	k.paint(C_ALU, 0.19, 0.48, ALU, 1)
	side_px(k, [[1212.0, 500.0], [1262.0, 500.0], [1262.0, 520.0], [1218.0, 526.0]], 0.006, 0.0012, 1, 0.0175)   # the deflector
	k.at(Vector3(0.0178, yp(522.0), zp(1300.0)), Vector3(0, deg_to_rad(4.0), 0)); k.push(Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3.ZERO))
	k.cyl(0.0082, 0.0082, zp(1395.0) - zp(1300.0), 18); k.pop(); k.pop()   # the forward assist's housing
	k.paint(C_STEEL, 0.35, 0.42, STEEL)
	k.at(Vector3(0.0185, yp(522.0), zp(1395.0)), Vector3(0, deg_to_rad(4.0), 0)); k.push(Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3.ZERO)); k.cyl(0.0074, 0.0068, 0.008, 18); k.pop(); k.pop()
	# the charging handle at the back: its stem in the channel, the T, the latch on its left
	k.paint(C_ALU2, 0.19, 0.5, ALU, 1)
	k.rbox(Vector3(0.012, 0.007, zp(1442.0) - zp(1385.0)), Vector3(0, yp(492.0), (zp(1385.0) + zp(1442.0)) * 0.5), 0.0012, 1)
	side_px(k, [[1430.0, 487.0], [1448.0, 487.0], [1452.0, 498.0], [1448.0, 506.0], [1430.0, 506.0]], 0.05, 0.002, 2)
	k.paint(C_STEEL, 0.35, 0.45, STEEL); k.rbox(Vector3(0.012, 0.004, 0.01), Vector3(-0.028, yp(496.0), zp(1442.0)), 0.0012, 1)
	# its left side (yours), as the picture's: the round-ended pad, the ridge curving round its back, the serial number
	k.paint(C_ALU2, 0.19, 0.48, ALU, 1)
	var ph := yp(503.0) - yp(522.0)
	k.toward(Vector3(-0.0162, yp(512.5), zp(1092.5)), Vector3(1, 0, 0), Vector3.UP); k.extrude(ArtKit.rrect(zp(1125.0) - zp(1060.0), ph, ph * 0.48, 4), 0.0014, 0.0005, 1); k.pop()
	k.paint(C_ALU, 0.19, 0.46, ALU, 1)
	var rp := PackedVector3Array()
	for q: Array in [[1388.0, 501.0], [1408.0, 508.0], [1420.0, 524.0], [1425.0, 546.0], [1425.0, 572.0]]: rp.push_back(Vector3(-0.0161, yp(float(q[1])), zp(float(q[0]))))
	k.sweep(ArtKit.spline(Array(rp), 4), ArtKit.rrect(0.0042, 0.0024, 0.0009, 2), Vector2.ONE, Vector3.RIGHT)
	k.paint(C_MARK, 0.0, 0.6, MARK)
	for i in 8:
		if i != 2: k.rbox(Vector3(0.0005, 0.0024, 0.0021), Vector3(-0.0162, yp(512.0), zp(1007.0) + i * 0.003), 0.0001, 1)

static func _buis(k: ArtKit, up: bool) -> void:   # the flip-up rear sight: its base on the rail; the leaf up (an aperture on the sight line) or folded
	var yb := yp(479.0); var zc := (zp(1290.0) + zp(1380.0)) * 0.5
	k.paint(C_ALU2, 0.19, 0.5, ALU, 1)
	k.rbox(Vector3(0.026, 0.0085, zp(1380.0) - zp(1290.0)), Vector3(0, yb + 0.004, zc), 0.0016, 2)
	k.paint(C_STEEL, 0.35, 0.45, STEEL); k.at(Vector3(0.0136, yb + 0.004, zc + 0.006), Vector3(0, 0, -PI / 2.0)); k.cyl(0.004, 0.004, 0.0025, 12); k.pop()   # the clamp's knob
	k.paint(C_ALU2, 0.19, 0.5, ALU, 1)
	var hinge := Vector3(0, yb + 0.0085, zc - 0.006)
	k.push(Transform3D(Basis.IDENTITY if up else Basis(Vector3.RIGHT, -PI / 2.0 + 0.08), hinge))
	var top := 0.074 - hinge.y + 0.0062   # (the aperture on the sight line: 0.074 over the bore)
	for sx: float in [-1.0, 1.0]: k.rbox(Vector3(0.004, top, 0.004), Vector3(sx * 0.0072, top * 0.5, 0), 0.0008, 1)   # the leaf's two sides
	k.rbox(Vector3(0.0184, 0.004, 0.004), Vector3(0, 0.0022, 0), 0.0008, 1)
	k.at(Vector3(0, 0.074 - hinge.y, 0), Vector3(PI / 2.0, 0, 0)); k.torus(0.0044, 0.0016, 16, 6); k.pop()   # the aperture
	k.rbox(Vector3(0.0184, 0.0034, 0.004), Vector3(0, top - 0.0017, 0), 0.0008, 1)
	k.pop()
static func _buis_up(k: ArtKit) -> void: _buis(k, true)
static func _buis_down(k: ArtKit) -> void: _buis(k, false)

static func _lower(k: ArtKit) -> void:   # the lower (as the picture's): its body, the flared magazine well, the trigger guard and trigger, its pins, catch and selector
	k.paint(C_ALU, 0.19, 0.5, ALU, 1)
	side_px(k, [[1003.0, 572.0], [1440.0, 572.0], [1452.0, 580.0], [1458.0, 598.0], [1455.0, 622.0], [1445.0, 645.0], [1428.0, 662.0], [1416.0, 668.0],
		[1196.0, 668.0], [1193.0, 700.0], [1190.0, 728.0], [1034.0, 698.0], [1036.0, 640.0], [1032.0, 624.0], [1022.0, 618.0], [1011.0, 614.0],
		[1005.0, 604.0], [1005.0, 588.0]], 0.032, 0.0026, 2)
	side_px(k, [[1020.0, 697.0], [1036.0, 696.0], [1194.0, 726.0], [1196.0, 742.0], [1188.0, 748.0], [1030.0, 715.0], [1020.0, 708.0]], 0.0405, 0.0028, 2)   # the well's flared lip
	# the trigger guard, a thick bar bent round under the trigger
	var g := PackedVector3Array()
	for q: Array in [[1196.0, 668.0], [1196.0, 712.0], [1206.0, 736.0], [1232.0, 742.0], [1296.0, 742.0], [1312.0, 730.0], [1314.0, 700.0], [1314.0, 668.0]]:
		g.push_back(Vector3(0, yp(float(q[1])), zp(float(q[0]))))
	k.sweep(ArtKit.spline(Array(g), 4), ArtKit.rrect(0.0058, 0.012, 0.002, 2), Vector2.ONE, Vector3.RIGHT)
	for sx: float in [-1.0, 1.0]:   # the well's raised panel, the magazine catch's fence and its button
		side_px(k, [[1121.0, 584.0], [1157.0, 584.0], [1157.0, 700.0], [1121.0, 693.0]], 0.0014, 0.0005, 1, sx * 0.0164)
		side_px(k, [[1124.0, 622.0], [1210.0, 622.0], [1216.0, 628.0], [1216.0, 646.0], [1210.0, 652.0], [1124.0, 652.0], [1118.0, 646.0], [1118.0, 628.0]], 0.0024, 0.0008, 1, sx * 0.0168)
		k.at(Vector3(sx * 0.0184, yp(637.0), zp(1140.0)), Vector3(0, 0, -PI / 2.0 * sx)); k.cyl(0.0046, 0.0046, 0.0022, 16); k.pop()
	k.paint(C_STEEL, 0.39, 0.42, STEEL)   # the trigger: its blade curving forward at its tip
	var tr := PackedVector3Array()
	for q: Array in [[1282.0, 668.0], [1286.0, 690.0], [1280.0, 712.0], [1264.0, 728.0]]: tr.push_back(Vector3(0, yp(float(q[1])), zp(float(q[0]))))
	k.sweep(ArtKit.spline(Array(tr), 4), ArtKit.rrect(0.0038, 0.0052, 0.0013, 2), Vector2.ONE, Vector3.RIGHT)
	for pin: Array in [[1018.0, 607.0], [1392.0, 606.0]]:   # the pivot and takedown pins, both sides
		for sx: float in [-1.0, 1.0]:
			k.at(Vector3(sx * 0.0159, yp(float(pin[1])), zp(float(pin[0]))), Vector3(0, 0, -PI / 2.0 * sx)); k.cyl(0.0046, 0.0042, 0.0016, 16); k.pop()
	for pin: Array in [[1226.0, 627.0], [1272.0, 645.0]]:   # the hammer and trigger pins
		for sx: float in [-1.0, 1.0]: k.at(Vector3(sx * 0.0161, yp(float(pin[1])), zp(float(pin[0]))), Vector3(0, 0, -PI / 2.0 * sx)); k.cyl(0.0021, 0.0021, 0.0008, 10); k.pop()
	# the left side (yours): the bolt catch, the selector with its lever back
	side_px(k, [[1184.0, 566.0], [1206.0, 566.0], [1210.0, 590.0], [1206.0, 628.0], [1190.0, 628.0], [1186.0, 600.0]], 0.0024, 0.0008, 1, -0.0178)
	k.at(Vector3(-0.0192, yp(578.0), zp(1196.0)), Vector3(0, 0, PI / 2.0)); k.cyl(0.0021, 0.0021, 0.001, 10); k.pop()
	k.at(Vector3(-0.0172, yp(630.0), zp(1342.0)), Vector3(0, 0, PI / 2.0)); k.cyl(0.0062, 0.0062, 0.0022, 18); k.pop()
	side_px(k, [[1340.0, 622.0], [1388.0, 619.0], [1393.0, 626.0], [1388.0, 633.0], [1340.0, 638.0]], 0.0022, 0.0007, 1, -0.0186)
	k.paint(C_ENGR, 0.0, 0.7, MARK)   # the stamped words and marks (as the picture's, worn lighter): the selector's SAFE and SEMI, the well's, the maker's
	for q: Array in [[1330.0, 606.0, 0.007], [1356.0, 604.0, 0.006], [1376.0, 646.0, 0.008]]: k.rbox(Vector3(0.0004, 0.0018, float(q[2])), Vector3(-0.0161, yp(float(q[1])), zp(float(q[0]))), 0.0001, 1)
	for row: Array in [[1238.0, 600.0, 10], [1244.0, 609.0, 8], [1048.0, 667.0, 9], [1050.0, 676.0, 8], [1052.0, 686.0, 6]]:
		for i in int(row[2]): k.rbox(Vector3(0.0004, 0.0019, 0.0018), Vector3(-0.0161, yp(float(row[1])), zp(float(row[0])) + i * 0.0028), 0.0001, 1)
	for q: Array in [[1066.0, 604.0, 1090.0, 630.0], [1090.0, 604.0, 1066.0, 630.0], [1078.0, 598.0, 1078.0, 636.0]]:   # the maker's crossed mark
		k.strip_line(Vector3(-0.0161, yp(float(q[1])), zp(float(q[0]))), Vector3(-0.0161, yp(float(q[3])), zp(float(q[2]))), 0.0007, Vector3(-1, 0, 0))

static func _grip(k: ArtKit) -> void:   # the A2 pistol grip (as the picture's): raked back, the finger rest at its front, checkered panels on its sides
	k.paint(C_POLY, 0.0, 0.72, POLY, 2)
	side_px(k, [[1318.0, 668.0], [1414.0, 668.0], [1428.0, 700.0], [1504.0, 852.0], [1500.0, 866.0], [1392.0, 892.0], [1382.0, 880.0], [1362.0, 822.0],
		[1342.0, 798.0], [1330.0, 784.0], [1334.0, 765.0], [1322.0, 720.0]], 0.029, 0.0062, 3)
	k.paint(C_POLY2, 0.0, 0.8, STIPPLE, 2)
	for sx: float in [-1.0, 1.0]:
		side_px(k, [[1358.0, 728.0], [1410.0, 722.0], [1486.0, 856.0], [1426.0, 868.0]], 0.0016, 0.0006, 1, sx * 0.0146)

static func _mag(k: ArtKit) -> void:   # the 30-round magazine: curved forward as it goes down, ribbed sides, its floor plate
	k.paint(C_ALU2, 0.17, 0.55, ALU, 1, 0.04)
	var path := ArtKit.spline([Vector3(0, yp(700.0), (zp(1035.0) + zp(1180.0)) * 0.5), Vector3(0, yp(800.0), (zp(1022.0) + zp(1168.0)) * 0.5 - 0.002),
		Vector3(0, yp(880.0), (zp(1004.0) + zp(1152.0)) * 0.5 - 0.004), Vector3(0, yp(948.0), (zp(990.0) + zp(1136.0)) * 0.5 - 0.005)], 5)
	var depth := zp(1180.0) - zp(1035.0); var w := 0.0236
	k.sweep(path, ArtKit.rrect(depth, w, 0.0034, 3), Vector2.ONE, Vector3.RIGHT)
	for sx: float in [-1.0, 1.0]:   # its three broad ribs down each side
		for off: float in [-0.0196, 0.0026, 0.0206]:
			var rp := PackedVector3Array()
			for i in range(1, path.size() - 1): rp.push_back(path[i] + Vector3(sx * (w * 0.5 + 0.0002), 0, off))
			k.sweep(rp, ArtKit.rrect(0.0062, 0.0018, 0.0008, 2), Vector2.ONE, Vector3.RIGHT)
	var end := path[path.size() - 1]; var d := (path[path.size() - 1] - path[path.size() - 2]).normalized()
	k.toward(end + d * 0.003, d, Vector3.RIGHT); k.extrude(ArtKit.rrect(depth + 0.006, w + 0.004, 0.003, 3), 0.008, 0.0016, 2); k.pop()   # the floor plate

static func _tube(k: ArtKit) -> void:   # the buffer tube out of the receiver's back, its castle nut and end plate
	k.paint(C_ALU2, 0.19, 0.5, ALU, 1)
	k.at(Vector3(0, yp(552.0), zp(1460.0)), Vector3(PI / 2.0, 0, 0)); k.cyl(0.0168, 0.0168, zp(1560.0) - zp(1460.0), 24); k.pop()
	k.paint(C_STEEL, 0.39, 0.45, STEEL)
	k.at(Vector3(0, yp(552.0), zp(1462.0)), Vector3(PI / 2.0, 0, 0)); k.cyl(0.0205, 0.0205, 0.0035, 24); k.pop()   # the end plate
	k.at(Vector3(0, yp(552.0), zp(1469.0)), Vector3(PI / 2.0, 0, 0)); k.cyl(0.0196, 0.0196, 0.0085, 24); k.pop()   # the castle nut...
	k.paint(C_DARK, 0.2, 0.8, PLAIN)
	for i in 6:   # ...its notches
		var a := TAU * i / 6.0 + 0.3
		k.rbox(Vector3(0.003, 0.0028, 0.0086), Vector3(cos(a) * 0.0196, yp(552.0) + sin(a) * 0.0196, zp(1469.0) + 0.0042), 0.0004, 1)

static func _stock(k: ArtKit) -> void:   # the collapsible stock (as the picture's): its body round the tube, the web under it in its frame, the butt pad
	k.paint(C_POLY, 0.0, 0.7, POLY, 2)
	side_px(k, [[1513.0, 524.0], [1521.0, 516.0], [1880.0, 516.0], [1880.0, 606.0], [1560.0, 606.0], [1547.0, 614.0], [1530.0, 613.0], [1518.0, 602.0], [1513.0, 586.0]], 0.064, 0.0085, 3)
	side_px(k, [[1552.0, 600.0], [1868.0, 600.0], [1868.0, 778.0], [1852.0, 781.0], [1592.0, 664.0], [1556.0, 662.0]], 0.022, 0.003, 2)   # the web
	k.paint(C_POLY2, 0.0, 0.74, POLY, 2)
	for sx: float in [-1.0, 1.0]:   # the web's frame standing proud each side: along its foot, up its back, the strut across, under the body
		var x := sx * 0.0122
		for seg: Array in [[1594.0, 656.0, 1862.0, 774.0], [1860.0, 610.0, 1860.0, 772.0], [1744.0, 712.0, 1858.0, 624.0], [1566.0, 611.0, 1858.0, 611.0]]:
			k.sweep(PackedVector3Array([Vector3(x, yp(float(seg[1])), zp(float(seg[0]))), Vector3(x, yp(float(seg[3])), zp(float(seg[2])))]), ArtKit.rrect(0.0072, 0.0034, 0.0012, 2), Vector2.ONE, Vector3.RIGHT)
		k.at(Vector3(sx * 0.0132, yp(675.0), zp(1820.0)), Vector3(0, 0, -PI / 2.0 * sx)); k.cyl(0.0082, 0.0082, 0.0042, 18); k.pop()   # the sling socket
	side_px(k, [[1554.0, 624.0], [1600.0, 624.0], [1604.0, 660.0], [1556.0, 662.0]], 0.03, 0.004, 2)   # the adjusting lever's housing...
	side_px(k, [[1624.0, 662.0], [1646.0, 662.0], [1646.0, 680.0], [1624.0, 680.0]], 0.012, 0.002, 1)   # ...and its lever
	k.paint(C_DARK, 0.2, 0.7, PLAIN)
	for sx: float in [-1.0, 1.0]:
		k.at(Vector3(sx * 0.0156, yp(675.0), zp(1820.0)), Vector3(0, 0, -PI / 2.0 * sx)); k.cyl(0.0042, 0.0042, 0.0006, 14); k.pop()
		k.at(Vector3(sx * 0.0152, yp(641.0), zp(1576.0)), Vector3(0, 0, -PI / 2.0 * sx)); k.cyl(0.0034, 0.0034, 0.0006, 12); k.pop()
		k.toward(Vector3(sx * 0.0112, yp(640.0), zp(1789.0)), Vector3(-sx, 0, 0), Vector3.UP); k.extrude(ArtKit.rrect(zp(1835.0) - zp(1742.0), 0.0052, 0.0025, 3), 0.0006, 0.0, 0); k.pop()   # the slot
	k.paint(C_RUBBER, 0.0, 0.92, RUBBER)
	side_px(k, [[1874.0, 518.0], [1902.0, 520.0], [1911.0, 534.0], [1911.0, 764.0], [1902.0, 780.0], [1874.0, 782.0]], 0.054, 0.006, 2)   # the butt pad
	k.paint(C_MARK, 0.0, 0.6, MARK)   # the white star on its sides, as in the picture
	for sx: float in [-1.0, 1.0]:
		var star := PackedVector2Array()
		for i in 10:
			var a := PI * 0.5 + TAU * i / 10.0; var r := 0.0085 if i % 2 == 0 else 0.0036
			star.push_back(Vector2(cos(a) * r, sin(a) * r))
		k.at(Vector3(sx * 0.0322, yp(544.0), zp(1552.0)), Vector3(0, PI / 2.0 * sx, 0)); k.extrude(star, 0.0006, 0.0, 0); k.pop()

# ---------------- its parts (the customisation's), made to go with it ----------------
const SIGHT_Z := -0.032      # an optic's middle along the rail (the picture's holographic sight: x 1012..1212)
const UNDER_Z := -0.20       # where the under-barrel parts clamp (under your left hand)
const WIN_UP := (479.0 - 378.0) * S   # the holographic sight's window, its middle over the rail (as in the picture: y 378)
static func rail_under() -> float: return HG_Y - HG_H - 0.006   # the bottom rail's teeth

## a tall riser's lightening cuts, both sides: dark slots between y0 and y1 along z0..z1, on its faces at +-x
static func _windows(k: ArtKit, y0: float, y1: float, z0: float, z1: float, x: float) -> void:
	var n := maxi(1, int(round((z1 - z0) / 0.02))); var w := (z1 - z0) / n
	k.paint(C_DARK, 0.2, 0.8, PLAIN)
	for i in n:
		var zc := z0 + w * (i + 0.5)
		for sx: float in [-1.0, 1.0]:
			k.toward(Vector3(sx * x, (y0 + y1) * 0.5, zc), Vector3(-sx, 0, 0), Vector3.UP); k.extrude(ArtKit.rrect(w - 0.005, y1 - y0, minf(0.004, (w - 0.005) * 0.45), 3), 0.0006, 0.0, 0); k.pop()
	k.paint(C_ALU2, 0.19, 0.5, ALU)

## a riser under an optic: a black block on its own clamp from the rail up to `top`
static func _riser(k: ArtKit, top: float, length: float, z: float) -> void:
	var h := top - RAIL_TOP
	if h < 0.0015: return
	k.paint(C_ALU2, 0.19, 0.5, ALU)
	k.rbox(Vector3(0.03, h, length), Vector3(0, RAIL_TOP + h * 0.5, z), 0.0018, 2)
	if h > 0.014: _windows(k, RAIL_TOP + 0.005, top - 0.005, z - length * 0.5 + 0.005, z + length * 0.5 - 0.005, 0.0151)   # (a tall one cut through to lighten it)
	for sx: float in [-1.0, 1.0]: k.rbox(Vector3(0.004, 0.009, length * 0.9), Vector3(sx * 0.0152, RAIL_TOP - 0.002, z), 0.001, 1)   # its jaws round the rail
	k.paint(C_STEEL, 0.35, 0.45, STEEL); k.at(Vector3(0.0172, RAIL_TOP - 0.001, z), Vector3(0, 0, -PI / 2.0)); k.cyl(0.005, 0.005, 0.004, 14); k.pop()   # its thumb screw

## the holographic sight (as the picture's): the hood round its window, its body under it with the buttons and the knob on
## the left, the battery tube across its front with its cap on the left, its base on the rail with the clamp's lever on
## the left. ys: the eye line (the window's middle). Drawn at the picture's heights, raised by what the eye line asks
## (a few millimetres: its base the taller for it)
const HOLO_WIN := Vector2(0.0458, 0.0279)   # its window, inside the hood (x 1092..1186, y 351..405 in the picture)
const HOLO_FRONT := (1095.0 - 89.0) * S - 0.56   # its front glass, and the rear one (z), a little inside the hood's ends
const HOLO_BACK := (1182.0 - 89.0) * S - 0.56
static func holo(k: ArtKit, ys: float) -> void:
	var base := ys - WIN_UP; var up := base - RAIL_TOP; var hw := 0.0263
	k.paint(C_ALU2, 0.19, 0.5, ALU)
	var bt := yp(470.0) + up
	k.rbox(Vector3(0.032, bt - RAIL_TOP + 0.0015, zp(1212.0) - zp(1060.0)), Vector3(0, (bt + RAIL_TOP - 0.0015) * 0.5, (zp(1060.0) + zp(1212.0)) * 0.5), 0.0015, 1)   # its base
	if bt - RAIL_TOP > 0.014: _windows(k, RAIL_TOP + 0.005, bt - 0.004, zp(1068.0), zp(1204.0), 0.0161); k.paint(C_ALU2, 0.19, 0.5, ALU)
	for sx: float in [-1.0, 1.0]:   # the clamp's jaws round the rail
		k.rbox(Vector3(0.004, 0.0085, zp(1208.0) - zp(1064.0)), Vector3(sx * 0.0148, RAIL_TOP - 0.0025, (zp(1064.0) + zp(1208.0)) * 0.5), 0.0008, 1)
	k.paint(C_STEEL, 0.35, 0.45, STEEL)   # the clamp's lever along its left side, its round boss
	side_px(k, [[1062.0, 474.0], [1096.0, 474.0], [1098.0, 484.0], [1092.0, 492.0], [1064.0, 492.0]], 0.0034, 0.0008, 1, -0.0182)
	k.at(Vector3(-0.0196, yp(483.0), zp(1078.0)), Vector3(0, 0, PI / 2.0)); k.cyl(0.0042, 0.0042, 0.0014, 14); k.pop()
	k.at(Vector3(0, up, 0))
	k.paint(C_ALU, 0.19, 0.48, ALU)
	side_px(k, [[1072.0, 471.0], [1058.0, 463.0], [1054.0, 440.0], [1060.0, 425.0], [1076.0, 412.0], [1092.0, 405.0], [1186.0, 405.0], [1200.0, 404.0], [1209.0, 408.0],
		[1213.0, 416.0], [1213.0, 471.0]], hw * 2.0, 0.003, 2)   # the body (its front behind the battery cap, joined to it)
	for sx: float in [-1.0, 1.0]:   # the hood's walls either side of the window
		side_px(k, [[1092.0, 407.0], [1092.0, 349.0], [1096.0, 344.0], [1102.0, 343.0], [1178.0, 343.0], [1184.0, 345.0], [1186.0, 351.0], [1186.0, 407.0]], 0.0034, 0.0012, 2, sx * (hw - 0.0017))
	side_px(k, [[1092.0, 351.0], [1094.0, 345.0], [1102.0, 343.0], [1178.0, 343.0], [1184.0, 345.0], [1186.0, 351.0]], hw * 2.0, 0.0016, 2)   # its top across them
	var cy := yp(441.0); var cz := zp(1040.0)   # the battery tube across its front, the knurled cap on its left
	k.at(Vector3(0.001, cy, cz), Vector3(0, 0, PI / 2.0)); k.cyl(0.0128, 0.0128, hw * 2.0 - 0.002, 26); k.pop()
	k.paint(C_ALU2, 0.19, 0.52, ALU)
	k.at(Vector3(-hw - 0.0034, cy, cz), Vector3(0, 0, PI / 2.0)); k.cyl(0.0142, 0.0142, 0.0068, 30); k.pop()
	k.at(Vector3(-hw - 0.0074, cy, cz), Vector3(0, 0, PI / 2.0)); k.cyl(0.0126, 0.0122, 0.0014, 30); k.pop()
	k.paint(C_DARK, 0.2, 0.6, PLAIN)   # the buttons on its left side in their bezel, the knob above them
	k.rbox(Vector3(0.001, yp(442.0) - yp(463.0), zp(1205.0) - zp(1155.0)), Vector3(-hw - 0.0003, (yp(442.0) + yp(463.0)) * 0.5, (zp(1155.0) + zp(1205.0)) * 0.5), 0.0004, 1)
	k.paint(C_ALU2, 0.14, 0.55, ALU)
	for zc: float in [1166.5, 1193.0]: k.rbox(Vector3(0.0022, yp(445.0) - yp(460.0), 0.0094), Vector3(-hw - 0.0008, (yp(445.0) + yp(460.0)) * 0.5, zp(zc)), 0.0007, 1)
	k.paint(C_STEEL, 0.35, 0.42, STEEL)
	k.at(Vector3(-hw - 0.0012, yp(420.0), zp(1185.0)), Vector3(0, 0, PI / 2.0)); k.cyl(0.0052, 0.0049, 0.0026, 20); k.pop()
	k.paint(C_DARK, 0.2, 0.7, PLAIN); k.rbox(Vector3(0.0008, 0.0012, 0.0078), Vector3(-hw - 0.0025, yp(420.0), zp(1185.0)), 0.0003, 1)
	k.paint(C_STEEL, 0.35, 0.45, STEEL)   # the screws in its left side, the adjusters on its right
	for zc: float in [1083.0, 1137.0]:
		k.at(Vector3(-hw - 0.0004, yp(462.0), zp(zc)), Vector3(0, 0, PI / 2.0)); k.cyl(0.0027, 0.0027, 0.0009, 12); k.pop()
	for q: Array in [[1150.0, 420.0], [1176.0, 446.0]]:
		k.at(Vector3(hw + 0.0008, yp(float(q[1])), zp(float(q[0]))), Vector3(0, 0, -PI / 2.0)); k.cyl(0.0046, 0.0046, 0.002, 16); k.pop()
	k.paint(Color("c8a634"), 0.0, 0.5, MARK)   # the yellow label with its small print, the writing under it, the maker's mark on the hood (its own: a box with three bars)
	k.rbox(Vector3(0.0005, yp(412.0) - yp(430.0), zp(1157.0) - zp(1120.0)), Vector3(-hw - 0.0002, (yp(412.0) + yp(430.0)) * 0.5, (zp(1120.0) + zp(1157.0)) * 0.5), 0.0001, 1)
	k.paint(Color("6e5c1c"), 0.0, 0.6, MARK)
	for r in 4: k.rbox(Vector3(0.0003, 0.0007, zp(1154.0) - zp(1123.0)), Vector3(-hw - 0.0005, yp(416.0 + r * 4.0), (zp(1123.0) + zp(1154.0)) * 0.5), 0.0001, 1)
	k.paint(C_ENGR, 0.0, 0.6, MARK)
	for i in 26: k.rbox(Vector3(0.0004, 0.0009, 0.0014), Vector3(-hw - 0.0002, yp(434.0), zp(1074.0) + i * 0.0019), 0.0001, 1)
	k.paint(C_MARK, 0.0, 0.6, MARK)
	for sx: float in [-1.0, 1.0]:
		var fx := sx * (hw + 0.0002); var nrm := Vector3(sx, 0, 0)
		for e: Array in [[1127.0, 363.0, 1148.0, 363.0], [1148.0, 363.0, 1148.0, 379.0], [1148.0, 379.0, 1127.0, 379.0], [1127.0, 379.0, 1127.0, 363.0],
				[1132.0, 367.0, 1143.0, 367.0], [1132.0, 371.0, 1141.0, 371.0], [1132.0, 375.0, 1143.0, 375.0], [1132.0, 367.0, 1132.0, 375.0]]:
			k.strip_line(Vector3(fx, yp(float(e[1])), zp(float(e[0]))), Vector3(fx, yp(float(e[3])), zp(float(e[2]))), 0.0007, nrm)
		for i in 6: k.rbox(Vector3(0.0004, 0.001, 0.0022), Vector3(fx, yp(386.0), zp(1129.0) + i * 0.0035), 0.0001, 1)
	k.pop()

## the red dot: a round tube on a riser, its knobs on top and to the right, the battery on the left
static func dot(k: ArtKit, ys: float) -> void:
	var z := SIGHT_Z + 0.006; var r := 0.0165
	_riser(k, ys - r - 0.004, 0.036, z)
	k.paint(C_ALU2, 0.19, 0.5, ALU); k.rbox(Vector3(0.026, 0.007, 0.032), Vector3(0, ys - r - 0.0005, z), 0.0018, 2)   # the ring's foot
	k.paint(C_ALU, 0.19, 0.48, ALU)
	bore(k, z + 0.034, [[r - 0.002, 0.0], [r, 0.003], [r, 0.065], [r + 0.0015, 0.066], [r + 0.0015, 0.068]], 28, ys, 0.0, 0.0, TAU, false)   # the tube (open)...
	k.paint(C_DARK, 0.2, 0.7, PLAIN); bore(k, z + 0.034, [[r - 0.0016, 0.068], [r - 0.0016, 0.0]], 28, ys, 0.0, 0.0, TAU, false)   # ...and its inside
	k.paint(C_ALU, 0.19, 0.48, ALU)
	k.at(Vector3(0, ys + r - 0.001, z)); k.cyl(0.0075, 0.0072, 0.0085, 18); k.pop()   # the elevation knob
	k.at(Vector3(r - 0.001, ys, z), Vector3(0, 0, -PI / 2.0)); k.cyl(0.0075, 0.0072, 0.0085, 18); k.pop()   # windage
	k.at(Vector3(-r + 0.001, ys, z + 0.004), Vector3(0, 0, PI / 2.0)); k.cyl(0.0085, 0.0085, 0.011, 18); k.pop()   # the battery
	k.paint(C_DARK, 0.2, 0.6, PLAIN); bore(k, z + 0.033, [[r - 0.0035, 0.0], [r - 0.0018, 0.0]], 28, ys, 0.0, 0.0, TAU, false)   # its back rim

## the 2x: a short scope, open along the eye line (you look through it): the objective's bell in front, the tube, the
## eyepiece behind with its rubber rim, the turrets on top and to the right, its two rings on a tall mount
static func x2(k: ArtKit, ys: float) -> void:
	var z := SIGHT_Z + 0.008
	_riser(k, ys - 0.0135, 0.046, z + 0.004)   # (the mount: from the rail up to under the tube)
	k.paint(C_ALU2, 0.19, 0.5, ALU)
	for zr: float in [z - 0.012, z + 0.02]:   # the rings round the tube
		k.at(Vector3(0, ys, zr), Vector3(PI / 2.0, 0, 0)); k.torus(0.0152, 0.0024, 26, 6); k.pop()
	k.paint(C_ALU, 0.19, 0.48, ALU)
	bore(k, z + 0.031, [[0.0145, 0.0], [0.0145, 0.056]], 28, ys, 0.0, 0.0, TAU, false)   # the tube
	bore(k, z - 0.024, [[0.0145, 0.0], [0.0195, 0.008], [0.0195, 0.03], [0.0205, 0.031], [0.0205, 0.034]], 28, ys, 0.0, 0.0, TAU, false)   # the objective
	bore(k, z + 0.06, [[0.0185, 0.0], [0.0185, 0.004], [0.016, 0.006], [0.016, 0.03]], 28, ys, 0.0, 0.0, TAU, false)   # the eyepiece
	k.at(Vector3(0, ys + 0.0142, z + 0.004)); k.cyl(0.0068, 0.0065, 0.0078, 16); k.pop()   # the turrets
	k.at(Vector3(0.0142, ys, z + 0.004), Vector3(0, 0, -PI / 2.0)); k.cyl(0.0068, 0.0065, 0.0078, 16); k.pop()
	k.paint(C_RUBBER, 0.0, 0.9, RUBBER); bore(k, z + 0.0605, [[0.0164, 0.0], [0.0188, 0.0]], 28, ys, 0.0, 0.0, TAU, false)   # the eyepiece's rim

## the vertical grip (as the picture's): its clamp on the bottom rail, the round grip with rings near its foot, the cap
static func vgrip(k: ArtKit) -> void:
	var y0 := rail_under(); var z := UNDER_Z
	k.paint(C_POLY2, 0.0, 0.7, POLY)
	k.rbox(Vector3(0.03, 0.013, 0.046), Vector3(0, y0 - 0.0055, z), 0.003, 2)   # the clamp
	k.paint(C_POLY, 0.0, 0.72, POLY)
	var y := y0 - 0.011
	k.at(Vector3(0, y, z), Vector3(PI, 0, 0)); k.lathe(PackedVector2Array([Vector2(0.0168, 0.0), Vector2(0.0176, 0.012), Vector2(0.0172, 0.066)]), 24); k.pop()   # the grip
	for i in 5:   # the rings
		var yy := y - 0.068 - i * 0.0062
		k.at(Vector3(0, yy, z), Vector3(PI, 0, 0)); k.lathe(PackedVector2Array([Vector2(0.0172, 0.0), Vector2(0.0184, 0.0012), Vector2(0.0184, 0.0036), Vector2(0.0172, 0.0048), Vector2(0.0168, 0.0062)]), 24); k.pop()
	k.at(Vector3(0, y - 0.099, z), Vector3(PI, 0, 0)); k.lathe(PackedVector2Array([Vector2(0.0186, 0.0), Vector2(0.0188, 0.012), Vector2(0.0168, 0.0155), Vector2(0.0, 0.0158)]), 24); k.pop()   # the cap
	k.paint(C_DARK, 0.1, 0.9, PLAIN)
	for i in 6:   # the cap's notches
		var a := TAU * i / 6.0
		k.rbox(Vector3(0.0034, 0.008, 0.0034), Vector3(cos(a) * 0.0186, y - 0.105, z + sin(a) * 0.0186), 0.0006, 1)
	for sx: float in [-1.0, 1.0]: k.at(Vector3(sx * 0.0172, y - 0.009, z), Vector3(0, 0, -PI / 2.0 * sx)); k.cyl(0.0035, 0.0035, 0.0008, 12); k.pop()   # the sling hole

## the angled grip: a wedge raked forward under the rail
static func agrip(k: ArtKit) -> void:
	var y0 := rail_under(); var z := UNDER_Z
	k.paint(C_POLY, 0.0, 0.72, POLY)
	var pts: Array = []
	for q: Vector2 in [Vector2(z - 0.034, y0 - 0.001), Vector2(z + 0.036, y0 - 0.001), Vector2(z + 0.036, y0 - 0.012), Vector2(z - 0.006, y0 - 0.046), Vector2(z - 0.028, y0 - 0.04)]: pts.push_back(q)
	RaceArt.side(k, pts, 0.026, 0.005, 2)
	k.paint(C_POLY2, 0.0, 0.8, STIPPLE)
	for sx: float in [-1.0, 1.0]: RaceArt.side(k, [Vector2(z - 0.02, y0 - 0.012), Vector2(z + 0.02, y0 - 0.012), Vector2(z - 0.004, y0 - 0.034), Vector2(z - 0.018, y0 - 0.03)], 0.0014, 0.0005, 1, sx * 0.0128)

## the under-barrel laser: a small black box on the bottom rail, its lens forward
static func laser(k: ArtKit) -> void:
	var y0 := rail_under(); var z := UNDER_Z
	k.paint(C_ALU2, 0.19, 0.5, ALU)
	k.rbox(Vector3(0.026, 0.006, 0.05), Vector3(0, y0 - 0.003, z), 0.0012, 1)
	k.paint(C_ALU, 0.19, 0.48, ALU)
	k.rbox(Vector3(0.03, 0.022, 0.058), Vector3(0, y0 - 0.017, z - 0.002), 0.0045, 2)
	k.at(Vector3(0, y0 - 0.017, z - 0.031)); k.push(Transform3D(Basis(Vector3.RIGHT, -PI / 2.0), Vector3.ZERO)); k.cyl(0.0085, 0.0085, 0.008, 18); k.pop(); k.pop()
	k.paint(C_LENS, 0.6, 0.08, PLAIN); k.at(Vector3(0, y0 - 0.017, z - 0.0392)); k.push(Transform3D(Basis(Vector3.RIGHT, -PI / 2.0), Vector3.ZERO)); k.cyl(0.0065, 0.0065, 0.0008, 16); k.pop(); k.pop()
	k.paint(C_DARK, 0.2, 0.6, PLAIN); k.rbox(Vector3(0.01, 0.0016, 0.012), Vector3(0, y0 - 0.028, z + 0.012), 0.0005, 1)   # its switch
static func laser_eye() -> Vector3: return Vector3(0, rail_under() - 0.017, UNDER_Z - 0.0398)

# the muzzle parts in place of the A2 hider, from the barrel's thread: each ends where the game puts its flash
## the suppressor: a fat can ending at -0.62
static func sup(k: ArtKit) -> void:
	bore(k, zp(188.0) + 0.004, [[0.0105, 0.0], [0.0178, 0.006], [0.0182, 0.012], [0.0182, 0.105], [0.0178, 0.11], [0.0122, 0.1152], [0.0042, 0.1152]], 30)
static func sup_rings(k: ArtKit) -> void:   # its knurled bands
	for d: float in [0.016, 0.022, 0.094, 0.1]: bore(k, zp(188.0) + 0.004 - d, [[0.0185, 0.0], [0.0185, 0.003]], 30, BORE, 0.0, 0.0, TAU, false)
## the muzzle brake: a block with ports cut in its sides, ending at -0.60
static func comp(k: ArtKit) -> void:
	var zb := zp(188.0) + 0.002; var L := zb - (-0.60)
	bore(k, zb, [[0.0108, 0.0], [0.0128, 0.004], [0.0128, L - 0.004], [0.0112, L], [0.0042, L]], 24)
static func comp_ports(k: ArtKit) -> void:
	var zb := zp(188.0) + 0.002
	for i in 3:
		for sx: float in [-1.0, 1.0]: k.rbox(Vector3(0.0028, 0.0102, 0.0072), Vector3(sx * 0.0123, BORE, zb - 0.016 - i * 0.0125), 0.0008, 1)
## the three-prong flash hider, ending at -0.61
static func hider3(k: ArtKit) -> void:
	var zb := zp(188.0) + 0.002; var L := zb - (-0.61)
	bore(k, zb, [[0.0102, 0.0], [0.0115, 0.003], [0.0115, 0.022]], 24)
	for i in 3:
		var a := TAU * i / 3.0 + PI * 0.5
		var pz0 := zb - 0.021; var pz1 := zb - L
		k.toward(Vector3(cos(a) * 0.0088, BORE + sin(a) * 0.0088, (pz0 + pz1) * 0.5), Vector3(0, 0, -1), Vector3(cos(a), sin(a), 0))
		k.extrude(PackedVector2Array([Vector2(-0.0036, -0.0018), Vector2(0.0036, -0.0018), Vector2(0.0024, 0.0026), Vector2(-0.0024, 0.0026)]), pz0 - pz1, 0.0006, 1)
		k.pop()
