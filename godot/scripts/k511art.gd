class_name K511Art
extends RefCounted
## The final chapter's 두돈반 ((다음 버전), the owner's: "두돈반 북진 만들어", with five pictures of one to go by): the 2½-ton truck, its shape and its
## paint taken from those pictures (tools/k511 builds the mesh and the pictures in art/k511; CarArt draws it). 32 bones: what it does not
## carry (canvas and bows, racks, the gun's platform) is folded away, and what a hit tears off flies by itself.
## Its own frame: +z the way it drives, +x its left, y up, its wheels on 0.

const DIR := "res://art/k511/"
const NB := 32
# ---- the bones (tools/k511/rig.py's names, in its order) ----
const BODY := 0; const HOOD := 1; const DOOR := 2; const GLASS := 4; const TOP := 5; const BOWS := 6; const CANVAS := 7; const RACK := 8; const GATE := 11; const BED := 12; const MOUNT := 13
const AXLE := 14; const HUB := 17; const WHEEL := 19; const HELM := 25; const WIPE := 26; const TANK := 28; const BUMP := 29; const FENDER := 30
const R := 0.509            # a wheel's radius
const TRACK := [0.935, 0.895, 0.895]     # how far out the wheels of each axle stand (rig.py's TRACK)
const AT := [Vector3(0.935, 0, 2.365), Vector3(-0.935, 0, 2.365), Vector3(0.895, 0, -0.942), Vector3(-0.895, 0, -0.942), Vector3(0.895, 0, -2.158), Vector3(-0.895, 0, -2.158)]     # where its six wheels stand
const SEAT := Vector3(0, 1.850, -1.420)      # the top of the gun's platform: what stands on it turns about here
const FLOOR := 1.290; const BTOP := 1.675; const WIDE := 1.170; const TAIL := -3.310; const FRONT := 0.425      # its bed: floor, walls' top, half its width, from and to
# ---- its paints, and what each piece is made of: colour (linear), roughness, metal, how deep its grain, how easily it wears, what kind (CarArt) ----
const GREEN := [0.0780, 0.0880, 0.0520]; const BROWN := [0.1900, 0.1280, 0.0620]; const BLACK := [0.0290, 0.0300, 0.0330]; const SAND := [0.4100, 0.3750, 0.2700]
const PAINTS := [BROWN, BLACK, SAND, GREEN]      # k511_camo's red, green, blue, and what is left
const MATS := {
	"skin": [[1.0, 1.0, 1.0], 0.60, 0.0, 0.014, 0.65, CarArt.CAMO], "fit": [[0.94, 0.94, 0.94], 0.56, 0.0, 0.018, 0.9, CarArt.CAMO], "low": [[0.88, 0.88, 0.88], 0.64, 0.0, 0.03, 0.5, CarArt.CAMO], "under": [[0.62, 0.62, 0.62], 0.72, 0.0, 0.03, 0.3, CarArt.CAMO], "weld": [[1.02, 1.02, 1.02], 0.55, 0.0, 0.03, 0.6, CarArt.WELD],
	"wheel": [[0.96, 0.96, 0.96], 0.56, 0.0, 0.02, 0.7, CarArt.CAMO], "nut": [[0.0900, 0.0920, 0.0780], 0.50, 0.25, 0.03, 1.0, CarArt.PAINT], "tyre": [[0.0150, 0.0148, 0.0146], 0.86, 0.0, 0.14, 0.0, CarArt.RUBBER],
	"canvas": [[0.0400, 0.0440, 0.0470], 0.88, 0.0, 0.20, 0.0, CarArt.CLOTH], "strap": [[0.0460, 0.0480, 0.0400], 0.86, 0.0, 0.30, 0.0, CarArt.CLOTH], "plank": [[0.0620, 0.0640, 0.0400], 0.78, 0.0, 0.05, 0.5, CarArt.WOOD], "slat": [[0.0560, 0.0620, 0.0380], 0.74, 0.0, 0.05, 0.5, CarArt.WOOD],
	"steel": [[0.330, 0.320, 0.300], 0.38, 1.0, 0.05, 0.0, CarArt.METAL], "steel_dark": [[0.0520, 0.0540, 0.0500], 0.52, 0.5, 0.04, 0.3, CarArt.METAL], "exhaust": [[0.0500, 0.0420, 0.0350], 0.76, 0.3, 0.10, 0.0, CarArt.HOT], "engine": [[0.0420, 0.0520, 0.0400], 0.60, 0.1, 0.06, 0.4, CarArt.PAINT],
	"rubber": [[0.0160, 0.0162, 0.0168], 0.70, 0.0, 0.08, 0.0, CarArt.RUBBER], "black": [[0.0150, 0.0150, 0.0160], 0.50, 0.0, 0.04, 0.3, CarArt.PAINT], "seat": [[0.0420, 0.0470, 0.0330], 0.80, 0.0, 0.20, 0.0, CarArt.CLOTH], "chain": [[0.0900, 0.0850, 0.0760], 0.46, 0.8, 0.05, 0.0, CarArt.METAL], "mesh": [[0.0560, 0.0620, 0.0420], 0.62, 0.0, 0.02, 0.2, CarArt.LATTICE],
	"gauge": [[0.0300, 0.0320, 0.0330], 0.20, 0.0, 0.0, 0.0, CarArt.PAINT], "pane": [[0.0100, 0.0150, 0.0160], 0.06, 0.0, 0.0, 0.0, CarArt.GLASS], "headlamp": [[0.620, 0.640, 0.640], 0.12, 0.5, 0.0, 0.0, CarArt.LAMP], "amber": [[0.720, 0.250, 0.012], 0.24, 0.0, 0.0, 0.0, CarArt.LAMP], "lampred": [[0.420, 0.020, 0.014], 0.26, 0.0, 0.0, 0.0, CarArt.LAMP], "taillamp": [[0.400, 0.018, 0.014], 0.22, 0.0, 0.0, 0.0, CarArt.LAMP],
	"lampwhite": [[0.560, 0.580, 0.570], 0.20, 0.0, 0.0, 0.0, CarArt.PAINT], "mirror": [[0.700, 0.720, 0.740], 0.06, 1.0, 0.0, 0.0, CarArt.METAL], "dark": [[0.0110, 0.0110, 0.0105], 0.80, 0.0, 0.0, 0.0, CarArt.DARK], "gap": [[0.0040, 0.0040, 0.0040], 0.90, 0.0, 0.0, 0.0, CarArt.DARK], "box": [[0.0560, 0.0640, 0.0400], 0.66, 0.0, 0.03, 0.5, CarArt.PAINT],
	"letters": [[1.0, 1.0, 1.0], 0.60, 0.0, 0.014, 0.55, CarArt.LETTERS], "number": [[1.0, 1.0, 1.0], 0.60, 0.0, 0.014, 0.55, CarArt.NUMBER], "label": [[1.0, 1.0, 1.0], 0.46, 0.0, 0.006, 0.3, CarArt.LABEL]}

## what one of them carries: a canvas over its bed, the Vulcan's platform on it, or nothing
enum {CARGO, GUN, BARE}

## one of them, under parent, +z the way it drives; number (0 .. 31) is the one it wears
static func make(parent: Node3D, where := Transform3D.IDENTITY, load_ := CARGO, number := 0) -> Rig:
	var r := Rig.new(); r.build(parent, where, DIR, "k511", MATS, PAINTS, NB); r.carry(load_)
	var s: Array = (r.mi.mesh.get_meta("more") as Dictionary).step; var n := posmod(number, 32); r.mat.set_shader_parameter("number", Vector2(float(s[0]) * (n % int(s[2])), float(s[1]) * (n / int(s[2]))))
	r.mat.set_shader_parameter("tint", 0.93 + 0.14 * fposmod(number * 0.6180339, 1.0))
	var b: Array = (r.mi.mesh.get_meta("more") as Dictionary).bed; r.mat.set_shader_parameter("bed", Vector4(b[0], b[1], b[4], 1.95)); r.mat.set_shader_parameter("bed_z", Vector2(b[2], b[3]))
	r.pane = MeshInstance3D.new(); r.pane.name = "Pane"; r.pane.mesh = _panes(); r.pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; r.glass = ShaderMaterial.new(); r.glass.shader = _glass(); r.glass.set_shader_parameter("noise_tex", load(VulcanArt.DIR + "vulcan_grain.webp")); r.pane.material_override = r.glass; r.pane.visibility_range_end = 90.0; r.root.add_child(r.pane)
	r.pose(); return r

# ---- its windscreen: two panes, seen through; the sky in them, and the road's dust on them where no wiper goes ----
static var _pane: ArrayMesh = null; static var _pane_sh: Shader = null
const PANE := Vector4(0.381, 2.112, 0.668, 0.424); const PANE_Z := 1.650; const PIVOT := Vector2(0.400, 2.335)      # (each pane's middle, width and height; where its wiper turns: tools/k511/cab.py's screen)
static func _panes() -> ArrayMesh:
	if _pane == null:
		var p := PackedVector3Array(); var n := PackedVector3Array(); var ix := PackedInt32Array()
		for s: float in [1.0, -1.0]:
			var i := p.size(); for q: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]: p.push_back(Vector3(s * PANE.x + q.x * PANE.z * 0.5, PANE.y + q.y * PANE.w * 0.5, PANE_Z)); n.push_back(Vector3(0, 0, 1))
			ix.append_array([i, i + 2, i + 1, i, i + 3, i + 2])
		var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = p; a[Mesh.ARRAY_NORMAL] = n; a[Mesh.ARRAY_INDEX] = ix; _pane = ArrayMesh.new(); _pane.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return _pane
static func _glass() -> Shader:
	if _pane_sh == null: _pane_sh = Shader.new(); _pane_sh.code = PANE_SHADER % (Gfx.ALBEDO_GLSL + AirbaseArt.HAZE_GLSL)
	return _pane_sh
const PANE_SHADER := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform vec3 horizon = vec3(0.46, 0.55, 0.64); uniform vec3 zenith = vec3(0.15, 0.31, 0.6); uniform vec3 ground = vec3(0.16, 0.15, 0.13);
uniform vec3 film = vec3(0.30, 0.25, 0.19); uniform float dirty = 0.35; uniform float beads = 0.0;
varying vec3 rp;
%s
void vertex() { rp = VERTEX; }
void fragment() {
	vec3 n = normalize(NORMAL); float nv = abs(dot(n, VIEW)); vec3 wn = (INV_VIEW_MATRIX * vec4(n, 0.0)).xyz; vec3 wv = (INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz; if (dot(wn, wv) < 0.0) { wn = -wn; }
	vec3 r = reflect(-wv, wn); float f = 0.06 + 0.90 * pow(1.0 - nv, 5.0); vec3 sky = mix(horizon, zenith, pow(clamp(r.y, 0.0, 1.0), 0.62)); sky = mix(ground, sky, smoothstep(-0.05, 0.05, r.y));
	vec2 q = vec2(abs(rp.x), rp.y) - vec2(0.400, 2.335); float d = length(q); float a = atan(q.x, -q.y); float swept = smoothstep(0.355, 0.345, d) * smoothstep(0.10, 0.11, d) * smoothstep(-1.02, -0.98, a) * smoothstep(1.02, 0.98, a);
	vec4 t = texture(noise_tex, rp.xy * 1.7); vec4 u = texture(noise_tex, rp.yx * 7.3); float du = dirty * (0.35 + 0.9 * t.a * u.a + 0.35 * smoothstep(2.05, 1.90, rp.y)) * mix(1.0, 0.10, swept); float bd = beads * smoothstep(0.62, 0.70, u.b) * (1.0 - 0.8 * swept); du = clamp(du + bd * 0.35, 0.0, 1.0);
	float al = clamp(f + du, 0.0, 1.0); ALBEDO = albedo_of(mix(film * (horizon * 0.6 + 0.4 * zenith) * 1.6, sky, f / max(al, 1e-3))); ALPHA = al; HAZE
}
"""

class Rig extends CarArt.Rig:
	var pane: MeshInstance3D; var glass: ShaderMaterial
	# where its parts stand (rig.py's pose)
	var roll := PackedFloat32Array([0, 0, 0, 0, 0, 0])      # how far each wheel has rolled (m): the front's left and right, the middle's, the rear's
	var lift := PackedFloat32Array([0, 0, 0, 0, 0, 0])      # how far each has come up (m)
	var steer := 0.0          # its front wheels, + to its left (degrees), as all angles here
	var hood := 0.0; var door := Vector2.ZERO; var gate := 0.0; var wipe := 0.0
	var what := CARGO

	func around(horizon: Color, zenith: Color, ground: Color) -> void:
		super.around(horizon, zenith, ground); for q: Array in [["horizon", horizon], ["zenith", zenith], ["ground", ground]]: glass.set_shader_parameter(q[0], Vector3(q[1].r, q[1].g, q[1].b))

	func carry(load_: int) -> void:
		what = load_; for b: int in [CANVAS, BOWS, RACK, RACK + 1, RACK + 2, MOUNT]: gone.erase(b)
		var no: Array = [MOUNT] if load_ == CARGO else ([CANVAS, BOWS, RACK, RACK + 1, RACK + 2] if load_ == GUN else [CANVAS, BOWS, RACK, RACK + 1, RACK + 2, MOUNT])
		for b: int in no: gone[b] = true
		mat.set_shader_parameter("covered", 1.0 if load_ == CARGO else 0.0)

	func _bones() -> void:
		g[HOOD] = _turn(HOOD, hood); g[DOOR] = _turn(DOOR, door.x); g[DOOR + 1] = _turn(DOOR + 1, door.y); g[GATE] = _turn(GATE, gate); g[HELM] = _turn(HELM, steer * 12.0); g[WIPE] = _turn(WIPE, wipe); g[WIPE + 1] = _turn(WIPE + 1, wipe)
		for i in 3: var l := lift[i * 2]; var r := lift[i * 2 + 1]; g[AXLE + i] = Transform3D(Basis.IDENTITY, Vector3(0, (l + r) * 0.5, 0)) * _turn(AXLE + i, rad_to_deg(atan2(l - r, 2.0 * TRACK[i])))
		for i in 2: g[HUB + i] = g[AXLE] * _turn(HUB + i, steer)
		for i in 6: g[WHEEL + i] = g[HUB + i if i < 2 else AXLE + i / 2] * _turn(WHEEL + i, rad_to_deg(roll[i] / R))
