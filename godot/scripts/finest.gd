class_name Finest
extends RefCounted
## What 최고 draws beyond 매우 높음 on the computer's own game (1.106.0, the owner's, C-23: "최고그래픽은 화질과 그래픽을
## 사양상관없이 최고로 하는것에 신경쓰고"), whatever the computer: floors that mirror what stands on them (stage 3's tiles, the
## ship's plates, the docks' wet asphalt, stage 5's kitchen and bathroom), the lamps' own shadows, the moon's and the sun's
## twice as far and as sharp near by and as soft farther off as real ones, a field of short grass blade by blade (Lawn), and
## smaller things.
##
## Only where 최고 is chosen by hand. On 자동 the ladder's top step stays what it was: these come and go in the middle of a
## fight there, and each time the engine would stop to make its looks anew, and the floor would change before your eyes.
## Only on Forward+ (the web and the light renderer cannot draw them). Everything has its own value back at every other level.

static var on := false
static var mirrors := false     # the stage being built has something to see a reflection in

static func wanted(w: World) -> bool: return Gfx.fplus and not w.web and w.gfx_mode == "high"

# ---------------- what mirrors ----------------
static var _own: Array = []     # [weakref to the material, its own numbers, its numbers at 최고]
## a floor (or a worktop, a basin) that shines at 최고: its roughness there, and how metal, how shiny and how dark (a share of
## its colour: what mirrors more scatters less), where those change too (-1: as it is). Says so as its stage is built
static func polish(m: Material, rough: float, metal := -1.0, spec := -1.0, tint := 1.0) -> Material:
	mirrors = true
	for q in _own:
		if q[0].get_ref() == m: return m
	var was := {}; var to := {}
	if m is BaseMaterial3D:
		var b := m as BaseMaterial3D; was.roughness = b.roughness; to.roughness = rough
		if metal >= 0.0: was.metallic = b.metallic; to.metallic = metal
		if spec >= 0.0: was.metallic_specular = b.metallic_specular; to.metallic_specular = spec
		if tint != 1.0: var c := b.albedo_color; was.albedo_color = c; to.albedo_color = Color(c.r * tint, c.g * tint, c.b * tint, c.a)
	elif m is ShaderMaterial:
		for k: Array in [["rough", rough], ["metal", metal], ["spec", spec]]:
			if float(k[1]) >= 0.0: was["shader_parameter/" + k[0]] = m.get("shader_parameter/" + k[0]); to["shader_parameter/" + k[0]] = k[1]
	_own.push_back([weakref(m), was, to])
	return m
static func _shine() -> void:
	_own = _own.filter(func(q: Array) -> bool: return q[0].get_ref() != null)
	for q in _own:
		var v: Dictionary = q[2] if on else q[1]
		for k: String in v: q[0].get_ref().set(k, v[k])

## stage 5's rooms: what shines there (RoomArt's names), and how rough it is at 최고; twice as shiny as it was
const ROOMS := {
	"kitchen": {"tile": 0.1, "wood": 0.25, "marble": 0.08, "subway": 0.08, "enamel": 0.08, "chrome": 0.08, "steel": 0.15, "ceramic": 0.08, "plastic": 0.2},
	"bathroom": {"floor_tile": 0.1, "wall_tile": 0.06, "mosaic": 0.1, "enamel": 0.08, "chrome": 0.08, "ceramic": 0.08, "plastic": 0.2, "bamboo": 0.3},
	"living": {"parquet": 0.16, "lacquer": 0.05, "walnut": 0.28, "brass": 0.16, "wood": 0.3},
	"": {"floor": 0.2, "wood": 0.32, "plastic": 0.18, "oak": 0.25, "steel": 0.18, "brass": 0.16}}
static func room(which: String) -> void:
	var R: Dictionary = ROOMS.get(which, ROOMS[""])
	for n: String in R: polish(RoomArt.mat(n), R[n], -1.0, 1.0)

# ---------------- the whole of it ----------------
const SHADOW := 8192            # the moon's shadow map, a side; and the lamps'
const REACH := 160.0            # how far the moon's shadows are seen under an open sky (80 m below)
const SOFT := 0.6               # how wide the moon and the sun are in the sky, degrees (half a degree, the real ones): a shadow's edge blurs with what casts it farther off
const ESH := 85.0               # how far off enemies still cast one (45 m below)
const LAMPS := 4                # how many of the lamps nearest you have shadows of their own,
const LAMP_DARK := 0.8          # and how dark; a fire's less, for its light comes from all of its flames and off the smoke
const FIRE_DARK := 0.65
const LAMP_SIZE := 0.3          # how wide what gives the light is (metres): a shadow's edge blurs the farther it falls from
const FIRE_SIZE := 0.7          # what casts it, a lamp's little and a fire's much
const HOLES := 400              # how many bullet holes stay (64 below: Fx.HOLES)
const SEEM := [0.3, 0.5]        # (Gfx.seem, seem_far: how near far things look to what chooses their meshes)

## the finest on or off as the setting says, on all there is of the stage: after a level is set and after a stage is built
static func dress(w: World) -> void:
	on = wanted(w); _shine(); ShipArt.mirrors(on)
	if on: Gfx.seem = SEEM[0]; Gfx.seem_far = SEEM[1]
	if not Gfx.fplus: return
	var e := w.env
	e.ssr_enabled = on and mirrors
	if e.ssr_enabled:
		e.ssr_max_steps = 128; e.ssr_fade_in = 0.1; e.ssr_fade_out = 1.5; e.ssr_depth_tolerance = 0.4; RenderingServer.environment_set_ssr_half_size(false)
	var room := w.toy != null; var m := w.moon
	m.light_angular_distance = SOFT if on else 0.0
	m.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS if on and not room else DirectionalLight3D.SHADOW_ORTHOGONAL
	m.directional_shadow_max_distance = moon_far(w); m.directional_shadow_blend_splits = on
	if on: RenderingServer.directional_shadow_atlas_set_size(SHADOW, true)
	elif _was_on: RenderingServer.directional_shadow_atlas_set_size(w.moon_shadow.size.x, true)
	_was_on = on
	var fire: bool = w.style.get("fire", false)
	for i in w.lights.size():
		var l := w.lights[i]; l.shadow_enabled = on and i < LAMPS; l.shadow_caster_mask = 1 << (MoonShadow.CASTER - 1)
		l.light_size = (FIRE_SIZE if fire else LAMP_SIZE) if on else 0.0
		l.shadow_opacity = 0.0; l.shadow_bias = 0.06; l.shadow_normal_bias = 1.0; l.shadow_blur = 1.5
	w._lamp_t = 0.0   # (their places, and how dark their shadows are, at the next frame)
	var q := RenderingServer.SHADOW_QUALITY_SOFT_HIGH if on else RenderingServer.SHADOW_QUALITY_SOFT_LOW
	if q != _soft: _soft = q; RenderingServer.positional_soft_shadow_filter_set_quality(q)   # (asked only as it changes: each ask makes every look of the scene anew)
	if w.picture != null and w.picture.scene_vp != null: _picture(w.picture.scene_vp)
	if w.ao != null: w.ao.set_fine(on)
	if on and w.plot != null and w.lawn == null and w.group != null: w.plot.sun = w.moon.global_basis.z; w.lawn = Lawn.make(w.plot); w.group.add_child(w.lawn)
	elif not on and w.lawn != null: w.lawn.queue_free(); w.lawn = null
static var _was_on := false
static var _soft := RenderingServer.SHADOW_QUALITY_SOFT_LOW

## how dark the shadows of each of the nearest lamps are (near: the lamps, the nearest first): less and less toward the first
## one without, so that nothing springs up or goes out as you walk and the next lamp takes a light over
static func fade(w: World, near: Array, px: float, pz: float) -> void:
	var out := 1e6 if near.size() <= LAMPS else Vector2(near[LAMPS].x - px, near[LAMPS].z - pz).length(); var dark := FIRE_DARK if w.style.get("fire", false) else LAMP_DARK
	for i in mini(LAMPS, mini(near.size(), w.lights.size())):
		w.lights[i].shadow_opacity = dark * clampf((out - Vector2(near[i].x - px, near[i].z - pz).length()) / maxf(0.3 * out, 0.01), 0.0, 1.0)

## how far the moon's shadows are seen: the stage's own, and at 최고 farther where it is open
static func moon_far(w: World) -> float:
	var own := float(w.style.get("shadowFar", 80.0))
	return maxf(own, REACH) if on and w.toy == null and not w.style.get("indoor", false) else own

## the picture itself: textures seen aslant kept sharp, dark skies without steps, and room for the lamps' shadows
static func _picture(vp: SubViewport) -> void:
	vp.anisotropic_filtering_level = Viewport.ANISOTROPY_16X if on else Viewport.ANISOTROPY_4X
	vp.use_debanding = on
	vp.positional_shadow_atlas_size = SHADOW if on else 0
	if on:
		for q in 4: vp.set_positional_shadow_atlas_quadrant_subdiv(q, Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_4)   # (a lamp that shines all round takes two places side by side: eight lamps' worth. In a quarter left whole it finds none and casts no shadow, without a word)
