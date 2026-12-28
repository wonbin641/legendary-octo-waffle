class_name Cloak
extends RefCounted
## 바람걸음's look on yourself (1.107.0, WindWalk): while nobody of theirs can see you, what you hold, and from behind the whole of
## the 주인공 (Hero.wrap), is no more than glass of the elves' wind with its edges lit. It comes over you in a flush of light
## and leaves you in one. Each solid mesh has its own material laid over by this one (material_override) and given back at the
## end; what is see-through or shines of itself (a lens, a laser, a sight's dot, the muzzle's flash) stays as it is, so you aim
## as ever. Your own arms (ArmArt) bend at the wrist by their shader: each has a glass of its own that bends with it.
## A picture and nothing else: what you are to the enemies is WindWalk's. On Forward+ it is mixed in as the picture
## shows it (Gfx.SHOWN_GLSL), so both renderers show the same glass

const IN := 0.45; const OUT := 0.3   # s: how long it takes to come over you, and to leave
const FIGHT := ["playing", "paused", "cutscene", "ask", "cont", "down", "gameover"]
const WARM := 4                      # frames it is drawn as a speck as a stage begins, its shaders made ready there

const HEAD := "shader_type spatial;\nrender_mode blend_mix, depth_draw_always, cull_back, unshaded, fog_disabled, shadows_disabled;\n"
const VERT := "varying vec3 rp;\nvoid vertex() { rp = VERTEX; }\n"
const FRAG := """
uniform float thin = 1.0;      // 1 glass, 0 all light
uniform float there = 1.0;     // how much of it is there at all (the camera right behind the hero)
void fragment() {
	vec3 n = normalize(NORMAL);
	float f = clamp(1.0 - abs(dot(n, normalize(VIEW))), 0.0, 1.0);
	float up = pow(clamp(dot(n, normalize(vec3(0.3, 0.85, 0.42))), 0.0, 1.0), 4.0);     // the sky's sheen on what is turned up: flat sides tell apart by it
	float w = 0.5 + 0.5 * sin(rp.y * 31.0 + rp.x * 17.0 + rp.z * 21.0 - TIME * 4.0);   // the wind running over it
	float a = mix(0.9, 0.05 + 0.66 * pow(f, 2.0) + 0.3 * up + 0.09 * w * (0.35 + f), thin) * there;
	vec3 c = mix(vec3(0.3, 0.74, 0.68), vec3(0.8, 1.0, 0.96), max(max(f * f, up), 1.0 - thin));   // (as the screen shows it)
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	ALBEDO = pow(c, vec3(2.2)); ALPHA = clamp(a, 0.0, 1.0);
#else
	vec4 s = shown(c, clamp(a, 0.0, 1.0), SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX); ALBEDO = s.rgb; ALPHA = s.a;
#endif
}
"""

var k := 0.0                         # how far it has come over you: 0 not at all, 1 glass
var glass: ShaderMaterial = null; var skin: ShaderMaterial = null   # over what you hold; over the hero, whose bones it moves by
var _arms := {}                      # over your own arms: each mesh -> its glass
var _was: Array = []                 # what it lies over: [the mesh, its own override]
var _gun := ""                       # (the gun in your hands when it was last laid: another one's parts are put on as you take it up)
var _hero: Hero = null
var _specks: Array = []; var _left := 0

static var _shaders := {}
static func shader(of: String) -> Shader:   # "": what you hold, "hero", "arm"
	if not _shaders.has(of):
		var v := VERT
		if of == "hero": var c := HeroArt.shader().code; v = c.substr(c.find("uniform vec4 bones")).get_slice("void fragment()", 0)
		if of == "arm": v = "varying vec3 rp;\n" + ArmArt.BEND_GLSL.replace("void vertex() {", "void vertex() {\n\trp = VERTEX;") + "\n"
		var sh := Shader.new(); sh.code = HEAD + v + Gfx.SHOWN_GLSL + FRAG; _shaders[of] = sh
	return _shaders[of]
static func _new(of: String) -> ShaderMaterial: var m := ShaderMaterial.new(); m.shader = shader(of); return m

## a fight begun with the skill yours: its shaders drawn once as specks before the eye, so that the first use is no hitch
func warm(cam: Node3D) -> void:
	_make(); _left = WARM
	if not _specks.is_empty(): return
	for m: ShaderMaterial in [glass, skin, _new("arm")]:
		var s := MeshInstance3D.new(); s.name = "CloakSpeck"; s.mesh = QuadMesh.new() if m == glass or m == skin else ArmArt.mesh("pistol_r"); s.material_override = m; s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		s.scale = Vector3.ONE * 0.001; s.position = Vector3(0.0, 0.0, -0.6); s.extra_cull_margin = 1.0; cam.add_child(s); _specks.push_back(s)
func _make() -> void:
	if glass == null: glass = _new(""); skin = _new("hero")

## each frame (m: Main), whatever the state: over you while the skill is on, off you else; at once off you once the fight is left
func update(m, dt: float) -> void:
	if _left > 0:
		_left -= 1
		for s in _specks: s.visible = _left > 0
	var w: WindWalk = m.enemies.wind if m.enemies != null else null
	if w == null or not m.state in FIGHT: k = 0.0
	elif m.state != "paused": k = minf(1.0, k + dt / IN) if w.on and not (m.game.ended and m.game.result == "clear") else maxf(0.0, k - dt / OUT)
	if k <= 0.0: shed(); return
	_make()
	if _was.is_empty() or _gun != m.guns.cur:
		_gun = m.guns.cur; wear(m.view_lens)
		if m.needle != null: wear(m.needle)
	var h: Hero = m.v3.hero
	if h != _hero and is_instance_valid(_hero): _hero.wrap(null)
	if h != null and h.cloak != skin: h.wrap(skin)
	_hero = h
	var thin := smoothstep(0.2, 1.0, k); glass.set_shader_parameter("thin", thin); skin.set_shader_parameter("thin", thin)
	for a in _arms.values(): a.set_shader_parameter("thin", thin)

func wear(root: Node) -> void:
	for mi: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		if mi.has_meta("arm"): _sleeve(mi)
		elif mi.material_override != glass and solid(mi): _was.push_back([mi, mi.material_override]); mi.material_override = glass
func _sleeve(mi: MeshInstance3D) -> void:
	if _arms.has(mi) and mi.material_override == _arms[mi]: return
	if not _arms.has(mi): _arms[mi] = _new("arm")
	var own: ShaderMaterial = mi.material_override; var g: ShaderMaterial = _arms[mi]; _was.push_back([mi, own]); mi.material_override = g
	for q in ["wrist", "bend"]: if own.get_shader_parameter(q) != null: g.set_shader_parameter(q, own.get_shader_parameter(q))
func shed() -> void:
	for q: Array in _was:
		if is_instance_valid(q[0]) and (q[0] as MeshInstance3D).material_override in [glass, _arms.get(q[0])]: (q[0] as MeshInstance3D).material_override = q[1]
	_was.clear()
	if _hero != null and is_instance_valid(_hero): _hero.wrap(null)
	_hero = null

## what a mesh is made of, under this if it lies over it just now (a friend's copy of your gun, made meanwhile: GunModels.twin, 1.119.0)
func beneath(mi: MeshInstance3D) -> Material:
	for q: Array in _was: if q[0] == mi: return q[1]
	return mi.material_override

## whether a mesh is a solid thing's: lit, nothing seen through it, and not bent by a shader of its own (stage 5's ruler)
static var _solid := {}
static func solid(mi: MeshInstance3D) -> bool:
	var m: Material = mi.material_override
	if m == null and mi.mesh != null and mi.mesh.get_surface_count() > 0: m = mi.get_active_material(0)
	if m is BaseMaterial3D: return (m as BaseMaterial3D).transparency == BaseMaterial3D.TRANSPARENCY_DISABLED and (m as BaseMaterial3D).shading_mode != BaseMaterial3D.SHADING_MODE_UNSHADED
	if not (m is ShaderMaterial) or (m as ShaderMaterial).shader == null: return false
	var sh := (m as ShaderMaterial).shader
	if not _solid.has(sh):
		var c := sh.code; var modes := c.get_slice("render_mode", 1).get_slice(";", 0)
		_solid[sh] = not modes.contains("blend_") and not modes.contains("unshaded") and not c.contains("ALPHA =") and not c.contains("VERTEX =") and not c.contains("VERTEX +=") and not c.contains("VERTEX.")
	return _solid[sh]
