class_name RoomArt
extends RefCounted
## Stage 5's room as it looks (1.67.0: the first of the three steps the owner set, half the look, after the owner's five
## pictures and film): a castle bunk bed of honey wood with building bricks on its posts and rails, a tower, a telescope,
## fairy lights and a spiral slide; beige walls with white mouldings, a ceiling, a window with sheer curtains, a plank
## floor; the study desk with its lamp, globe and pencils; a bridge of planks on brick pillars; the bookcase and the
## panelled wardrobe with a toy sniper on it; a play rug of roads and ponds; a wooden track and a wooden train.
## ToyRoom keeps every collider where it was (the few new things have their own) and calls these to draw what stands
## there. What every way of playing the room shares is made once and kept; what a team mode changes (the south wall, the
## track, the few things it takes away) is drawn each time (vol).

const HONEY := Color("e4a862")      # the bunk bed's wood (its grain takes about a seventh off)
const HONEY_DK := Color("ca8a48")
const DESK_C := Color("e6bb7c")
const CASE_C := Color("d4914c")      # the bookcase and the wardrobe
const FLOOR_C := Color("dcaa78")
const WALL := Color("d4c2a2")      # (1.81.0: the warm beige of the owner's video, its walls about 0.6 bright there; e9dcc4 before, near white in the light)
const TRIM := Color("f6f2ea")
const CEIL := Color("c4b49a")      # (1.81.0: warmer, as the afternoon light makes it)
const RED := Color("d22b22")
const BLUE := Color("1f63c3")
const YELLOW := Color("f5bf14")
const GREEN := Color("2e9a46")
const BRICKS := [RED, BLUE, YELLOW, GREEN]
const SLIDE_C := Color("f6c41d")
const BRASS := Color("cfa047")
const PAGES := Color("f1e6cb")
const COVERS := [Color("c8372d"), Color("2f5fa3"), Color("3c8d4e"), Color("e27b2a"), Color("e2b63a"), Color("2b8c8a"), Color("7a4fa0"), Color("b8323f")]
const FUR := Color("b07a43")
const FUR_LT := Color("e6c99c")
const INK := Color("241a12")

const HALF := 70.0
const TOP := 46.0                    # the ceiling
const WIN := [32.0, 62.0, 14.0, 40.0]   # the window in the east wall: z from, z to, y from, y to
const CORNERS := [Vector3(-HALF, 0, -HALF), Vector3(HALF, 0, -HALF), Vector3(HALF, 0, HALF), Vector3(-HALF, 0, HALF)]   # (the walls between them: 0 north, 1 east, 2 south, 3 west)

# ---------------- materials ----------------
static var _mats := {}
## (1.81.0) the names StandardMaterial3D still draws: the rope (a catapult copies it and stretches its picture), the lit
## glass and glows, the ceiling, the view and the sheer curtains. Every other one is the room's own shader (LIT) with what
## StandardMaterial3D gave it, and the room's light (RoomLight) on it.
const PLAIN := ["rope", "bulb", "glow", "ceil", "view", "sheer", "fall", "mirror", "frost", "screen", "clear", "bathwater", "suds", "steam", "glass_l", "shade", "ember"]   # (1.88.0: falling water, see-through; 1.89.0: 5-3's mirror and frosted window, lit as they are, and its glass, water, suds and steam; 1.90.0: 5-3's thin glass, its lamps' lit shades and its embers)
static func mat(name: String) -> Material:
	if _mats.has(name): return _mats[name]
	var m := StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true; m.vertex_color_is_srgb = true; m.roughness = 0.8
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	match name.trim_prefix("far_"):   # (1.88.0: a backdrop past the walls, "far_" its materials: the same, the room's light off them; the living room's hall since 1.90.0)
		"wood": m.albedo_texture = RoomTex.wood(); m.uv1_scale = Vector3(1.0 / 8.0, 1.0 / 2.0, 1.0); m.roughness = 0.55
		"floor": m.albedo_texture = RoomTex.wood(); m.uv1_scale = Vector3(1.0 / 14.0, 1.0 / 3.0, 1.0); m.roughness = 0.45
		"plastic": m.roughness = 0.3
		"metal": m.roughness = 0.35; m.metallic = 0.2
		"oak": m.albedo_texture = RoomTex.oak(); m.uv1_scale = Vector3(1.0 / 2.4, 1.0 / 0.6, 1.0); m.roughness = 0.42   # (1.72.0, the catapults: varnished)
		"endgrain": m.albedo_texture = RoomTex.endgrain(); m.uv1_scale = Vector3(1.0 / 0.8, 1.0 / 0.8, 1.0); m.roughness = 0.62
		"brass": m.roughness = 0.28; m.metallic = 0.55
		"powder": m.roughness = 0.52   # (1.73.0, the desk lamp's powder coat: satin, its light broad)
		"bulb": m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA   # (its glass, lit: see-through as its corners' alpha says)
		"steel": m.roughness = 0.3; m.metallic = 0.7
		"rope": m.albedo_texture = RoomTex.rope(); m.uv1_scale = Vector3(1.0 / 0.201, 1.0 / 0.2, 1.0); m.roughness = 0.95
		"gingham": m.albedo_texture = RoomTex.gingham(); m.uv1_scale = Vector3(1.0 / 12.0, 1.0 / 12.0, 1.0); m.roughness = 0.95   # (1.81.0: checks 1.5 m, as the video's bedding; 0.36 m read as plain blue)
		"knit": m.albedo_texture = RoomTex.knit(); m.uv1_scale = Vector3(1.0 / 1.44, 1.0 / 1.2, 1.0); m.roughness = 1.0
		"cloth", "fur": m.roughness = 1.0
		"paper": m.roughness = 0.9
		"cork": m.albedo_texture = RoomTex.cork(); m.uv1_scale = Vector3(1.0 / 3.0, 1.0 / 3.0, 1.0); m.roughness = 0.95   # (1.81.0: the board over the desk)
		"paint": m.roughness = 0.85
		"rug": m.albedo_texture = RoomTex.rug(ToyRoom.RUG); m.roughness = 1.0
		"globe": m.albedo_texture = RoomTex.globe(); m.roughness = 0.35
		"ticks": m.albedo_texture = RoomTex.ticks(); m.roughness = 0.4
		# (1.87.0) the kitchen's (KitchenArt, KitchenTex): its glazed floor tiles (5 m), the white tiles behind the counters, the
		# marble tops, the red gingham, satin paint, enamel, glass, chrome, glazed pottery, bread, a sponge
		"tile": m.albedo_texture = KitchenTex.tile(); m.uv1_scale = Vector3(0.1, 0.1, 1.0); m.roughness = 0.3
		"subway": m.albedo_texture = KitchenTex.subway(); m.uv1_scale = Vector3(0.2, 0.4, 1.0); m.roughness = 0.14
		"marble": m.albedo_texture = KitchenTex.marble(); m.uv1_scale = Vector3(1.0 / 16.0, 1.0 / 16.0, 1.0); m.roughness = 0.2
		"gingham_red": m.albedo_texture = KitchenTex.gingham_red(); m.uv1_scale = Vector3(1.0 / 8.0, 1.0 / 8.0, 1.0); m.roughness = 0.95
		"satin": m.roughness = 0.5
		"enamel": m.roughness = 0.16
		"glass": m.roughness = 0.05
		"chrome": m.roughness = 0.16; m.metallic = 0.5   # (a room has little bright round it to mirror: more metal than this read near black)
		"ceramic": m.roughness = 0.14
		"bread": m.albedo_texture = KitchenTex.bread(); m.uv1_scale = Vector3(1.0 / 3.0, 1.0 / 3.0, 1.0); m.roughness = 0.95
		"sponge": m.albedo_texture = KitchenTex.pores(); m.uv1_scale = Vector3(0.5, 0.5, 1.0); m.roughness = 1.0
		# (1.88.0) earth, stone, brick, clay, felt, leaves and falling water (RoomTex: the yard's, YardTex's, until it went in
		# 1.92.0): the pots' soil, the living room's fieldstone, its fireplace's bricks, its logs' bark, terracotta, the gramophone's
		# and the piano's felt, the plants' leaves and the monstera's fronds, the bathroom's running water
		"soil": m.albedo_texture = RoomTex.soil(); m.uv1_scale = Vector3(1.0 / 6.0, 1.0 / 6.0, 1.0); m.roughness = 1.0
		"bricks": m.albedo_texture = RoomTex.bricks(); m.uv1_scale = Vector3(1.0 / 7.2, 1.0 / 2.42, 1.0); m.roughness = 0.9
		"bark": m.albedo_texture = RoomTex.bark(); m.uv1_scale = Vector3(1.0 / 3.0, 1.0 / 6.0, 1.0); m.roughness = 0.95
		"leaf", "frond": m.roughness = 0.8
		"terracotta": m.albedo_texture = RoomTex.terracotta(); m.uv1_scale = Vector3(1.0 / 4.0, 1.0 / 4.0, 1.0); m.roughness = 0.85
		"stone": m.albedo_texture = RoomTex.stone(); m.uv1_scale = Vector3(1.0 / 5.0, 1.0 / 5.0, 1.0); m.roughness = 0.78
		"felt": m.albedo_texture = RoomTex.felt(); m.uv1_scale = Vector3(1.0 / 4.0, 1.0 / 4.0, 1.0); m.roughness = 0.95
		"fall": m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.roughness = 0.1; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.albedo_texture = RoomTex.falls(); m.uv1_scale = Vector3(1.0 / 2.0, 1.0 / 4.0, 1.0)
		# (1.89.0) the bathroom's (BathArt, BathTex): the floor's big tiles (5 m), the walls' glazed ones, the mosaic, terry
		# towels, bamboo, wicker; the mirror and the frosted window, lit as they are (their light in their pictures, under the
		# glare rule); the shower's screen and clear glass, the bath's water, its suds and its steam, see-through (the suds over
		# the water, the steam over both)
		"floor_tile": m.albedo_texture = BathTex.floor_tile(); m.uv1_scale = Vector3(1.0 / 20.0, 1.0 / 20.0, 1.0); m.roughness = 0.35
		"wall_tile": m.albedo_texture = BathTex.wall_tile(); m.uv1_scale = Vector3(0.1, 0.1, 1.0); m.roughness = 0.12
		"mosaic": m.albedo_texture = BathTex.mosaic(); m.uv1_scale = Vector3(1.0 / 4.8, 1.0 / 4.8, 1.0); m.roughness = 0.2
		"towel": m.albedo_texture = BathTex.terry(); m.uv1_scale = Vector3(1.0 / 1.2, 1.0 / 1.2, 1.0); m.roughness = 1.0
		"bamboo": m.albedo_texture = BathTex.bamboo(); m.uv1_scale = Vector3(1.0 / 6.0, 1.0 / 1.5, 1.0); m.roughness = 0.45
		"wicker": m.albedo_texture = BathTex.wicker(); m.uv1_scale = Vector3(1.0 / 2.0, 1.0 / 2.0, 1.0); m.roughness = 0.9
		"mirror": m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_texture = BathTex.mirror(); m.albedo_color = Color(0.8, 0.8, 0.8)
		"frost": m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_texture = BathTex.frost(); m.albedo_color = Color(0.82, 0.82, 0.82)
		"screen": m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.roughness = 0.05; m.albedo_texture = BathTex.screen()
		"clear": m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.roughness = 0.05
		"bathwater": m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.roughness = 0.08; m.albedo_texture = BathTex.bathwater(); m.uv1_scale = Vector3(1.0 / 5.0, 1.0 / 5.0, 1.0)   # (its light runs: BathArt.flow)
		"suds": m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.roughness = 0.6; m.albedo_texture = BathTex.suds(); m.uv1_scale = Vector3(1.0 / 6.0, 1.0 / 6.0, 1.0); m.render_priority = 1
		"steam": m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.albedo_texture = BathTex.steam(); m.render_priority = 2
		# (1.90.0) the living room's (LivingArt, LivingTex): the herringbone parquet (its repeat 9.6 m), the plaster's faint damask
		# (8 m), the panelling's satin teal, crushed velvet (its sheen at the edges as velvet's: VELVET_RIM), the piano's black
		# lacquer, walnut's grain (6 m along it), the keys' ivory, cast iron, the books' spines, the clock's dial, the sheet music, a
		# record's grooves, sleeves and magazines in stacks (3.2 m up them), the paintings and photographs, the round wool rug (its
		# pile as the play rug's), the hearth's slate; the lamps' lit shades and the embers lit as they are; the thin glass
		# see-through, as its corners' alpha says
		"parquet": m.albedo_texture = LivingTex.parquet(); m.uv1_scale = Vector3(1.0 / 9.6, 1.0 / 9.6, 1.0); m.roughness = 0.36
		"plaster": m.albedo_texture = LivingTex.damask(); m.uv1_scale = Vector3(1.0 / 8.0, 1.0 / 8.0, 1.0); m.roughness = 0.9
		"wainscot": m.roughness = 0.5
		"velvet", "drape": m.albedo_texture = LivingTex.velvet(); m.uv1_scale = Vector3(1.0 / 3.0, 1.0 / 3.0, 1.0); m.roughness = 0.92
		"lacquer": m.roughness = 0.12
		"walnut": m.albedo_texture = LivingTex.walnut(); m.uv1_scale = Vector3(1.0 / 6.0, 1.0 / 1.5, 1.0); m.roughness = 0.45
		"ivory": m.roughness = 0.3
		"iron": m.roughness = 0.55; m.metallic = 0.35
		"spines": m.albedo_texture = LivingTex.spines(); m.roughness = 0.72
		"dial": m.albedo_texture = LivingTex.dial(); m.roughness = 0.3
		"sheet": m.albedo_texture = LivingTex.sheet_music(); m.roughness = 0.9
		"record": m.albedo_texture = LivingTex.record(); m.roughness = 0.3
		"sleeves", "mags": m.albedo_texture = LivingTex.sleeves(); m.uv1_scale = Vector3(1.0 / 4.0, 1.0 / 3.2, 1.0); m.roughness = 0.55 if name == "mags" else 0.8
		"canvas": m.albedo_texture = LivingTex.pictures(); m.roughness = 0.6
		"wool": m.albedo_texture = LivingTex.rug_round(); m.roughness = 1.0
		"slate": m.roughness = 0.58
		"glass_l": m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.roughness = 0.04
		"shade", "ember": m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		"glow", "ceil": m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		"view": m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_texture = RoomTex.view(); m.albedo_color = Color(0.85, 0.85, 0.85)   # (1.81.0: under the room's fuller colours the garden came out near white, the owner's glare rule)
		"sheer": m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.roughness = 1.0; m.albedo_color = Color(1, 1, 1, 0.62)
	if map == "kitchen" and name == "steel": m.metallic = 0.42; m.roughness = 0.26   # (1.87.0: the kitchen's sink, hob, oven and hood, steel the size of a car: as the bedroom's 0.7 they read near black)
	if map == "living" and name == "paint": m.roughness = 0.55   # (1.90.0: the casings', the doors' and the bookcases' satin enamel)
	if map == "living" and name == "mirror": m.albedo_texture = LivingTex.mirror(); m.albedo_color = Color(0.8, 0.8, 0.8)   # (1.90.0: the room at dusk in the mirror over the mantel)
	if not (name in PLAIN):
		if _lit == null: _lit = Shader.new(); _lit.code = LIT.replace("//AO\n", RoomLight.shader_code())
		var piled := name == "rug" or name == "wool"
		if piled and _rug == null: _rug = Shader.new(); _rug.code = LIT.replace(LIT_TEX, RUG_TEX).replace("//AO\n", RoomLight.shader_code() + RUG_PILE)
		if name == "velvet" and _velvet == null: _velvet = Shader.new(); _velvet.code = LIT.replace(LIT_END, LIT_END + VELVET_RIM).replace("//AO\n", RoomLight.shader_code())
		if name == "drape" and _drape_sh == null: _drape_sh = Shader.new(); _drape_sh.code = LIT.replace(LIT_END, LIT_END + VELVET_RIM).replace("void vertex() {\n", "void vertex() {\n" + DRAPE_SWAY).replace("//AO\n", RoomLight.shader_code())
		if name == "frond" and _frond_sh == null: _frond_sh = Shader.new(); _frond_sh.code = LIT.replace("void vertex() {\n", "void vertex() {\n" + FROND_SWAY).replace("//AO\n", RoomLight.shader_code() + "uniform vec3 stem = vec3(0.0);\n")
		var sh: Shader = _lit
		if piled: sh = _rug
		elif name == "velvet": sh = _velvet
		elif name == "drape": sh = _drape_sh
		elif name == "frond": sh = _frond_sh
		if map == "living": sh = _lv_of(sh)   # (1.90.0: the TV's light in it, TV_F)
		var s := ShaderMaterial.new(); s.shader = sh
		if map == "living":
			var T: Dictionary = LivingFx.TV_LIGHT
			s.set_shader_parameter("tv_at", T.at); s.set_shader_parameter("tv_dir", (T.dir as Vector3).normalized())
			s.set_shader_parameter("tv_k", Vector2(1.0 / float(T.range), cos(deg_to_rad(float(T.angle))))); tv_mats.push_back(s)
		if name == "frond": s.set_shader_parameter("stem", ToyLiving.MONSTERA)
		if name == "rug":
			var R: Array = ToyRoom.RUG; var lean := 0.09   # (metres: the fibres carry the picture up to this far, the picture's pixel 5 cm)
			s.set_shader_parameter("pile", RoomTex.pile()); s.set_shader_parameter("pile_m", RoomTex.PILE_M)
			s.set_shader_parameter("pile_lean", Vector2(lean / (float(R[2]) - float(R[0])), lean / (float(R[3]) - float(R[1]))))
		elif name == "wool":   # (1.90.0: the living room's round rug, its picture 2 RUG_R across)
			var lw := 0.09 / (2.0 * ToyLiving.RUG_R)
			s.set_shader_parameter("pile", RoomTex.pile()); s.set_shader_parameter("pile_m", RoomTex.PILE_M); s.set_shader_parameter("pile_lean", Vector2(lw, lw))
		if m.albedo_texture: s.set_shader_parameter("tex", m.albedo_texture)
		s.set_shader_parameter("uv_scale", Vector2(m.uv1_scale.x, m.uv1_scale.y)); s.set_shader_parameter("rough", m.roughness); s.set_shader_parameter("metal", m.metallic)
		RoomLight.apply(s)
		if name.begins_with("far_"): s.set_shader_parameter("ao_amt", 0.0)   # (out past the room's walls: no light of the room's to read there)
		_mats[name] = s; return s
	_mats[name] = m; return m
## (1.81.0) what StandardMaterial3D drew for the room (its vertex colours as sRGB, a picture over them, roughness, metallic;
## lit as Gfx.three_like makes every StandardMaterial3D of a stage: Lambert's diffuse and no fog of its own), and the room's light (RoomLight.shader_code): the light from all round kept off where the room shuts it out (AO), and a
## little of the sun's with it (AO_LIGHT_AFFECT: its own shadow is the sun's)
const LIT := """shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_lambert, specular_schlick_ggx, fog_disabled;
uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable, hint_default_white;
uniform vec2 uv_scale = vec2(1.0, 1.0);
uniform float rough = 0.8;
uniform float metal = 0.0;
uniform float spec = 0.5;   // (more at 최고, where it mirrors the room: Finest.room, 1.106.0)
//AO
varying vec3 wp;
varying vec3 wn;
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = MODEL_NORMAL_MATRIX * NORMAL;
	if (!OUTPUT_IS_SRGB) {
		COLOR.rgb = mix(pow((COLOR.rgb + vec3(0.055)) * (1.0 / (1.0 + 0.055)), vec3(2.4)), COLOR.rgb * (1.0 / 12.92), lessThan(COLOR.rgb, vec3(0.04045)));
	}
}
void fragment() {
	ALBEDO = COLOR.rgb * texture(tex, UV * uv_scale).rgb;
	METALLIC = metal;
	SPECULAR = spec;
	ROUGHNESS = rough;
	AO = room_ao(wp, normalize(wn));
	AO_LIGHT_AFFECT = ao_light;
}
"""
static var _lit: Shader
## (1.81.0, B-66) the play rug: LIT with its pile (RoomTex.pile) over its picture: each tuft's top a little lighter than its
## sides, and the picture carried sideways as far as its fibres lean (read as the picture's own slope says, so it is no
## blurrier for it): up close, a printed rug's frayed edges and tufts, not the picture's pixels
const LIT_TEX := "ALBEDO = COLOR.rgb * texture(tex, UV * uv_scale).rgb;"
const RUG_TEX := """vec2 uv0 = UV * uv_scale;
	vec3 fb = texture(pile, wp.xz / pile_m).rgb;
	ALBEDO = COLOR.rgb * textureGrad(tex, uv0 + (fb.rg - 0.5) * 2.0 * pile_lean, dFdx(uv0), dFdy(uv0)).rgb * mix(0.86, 1.05, fb.b);"""
const RUG_PILE := """uniform sampler2D pile : filter_linear_mipmap, repeat_enable, hint_default_white;
uniform float pile_m = 0.8;
uniform vec2 pile_lean = vec2(0.0);
"""
static var _rug: Shader
## (1.90.0) crushed velvet: LIT with a sheen where it turns from you (its pile catching the light edge-on, as velvet's does)
const LIT_END := "AO_LIGHT_AFFECT = ao_light;"
const VELVET_RIM := "\n\tRIM = 0.55;\n\tRIM_TINT = 0.65;"
static var _velvet: Shader
## (1.90.0) the living room's curtains: velvet, and under their tie-backs (y 20) their fall breathes in and out from the wall,
## two slow sines along them (as much as 0.6 a hand's breadth above their pool, none at the tie-back or in the pool on the floor)
const DRAPE_SWAY := """	float fall = clamp((20.0 - VERTEX.y) / 17.0, 0.0, 1.0) * smoothstep(0.4, 2.6, VERTEX.y);
	VERTEX.x += fall * (0.38 * sin(TIME * 0.55 + VERTEX.z * 0.21) + 0.22 * sin(TIME * 0.93 + VERTEX.z * 0.47 + 1.3));
"""
static var _drape_sh: Shader
## (1.90.0) the monstera's leaves (by the radiator): each nods on its own in the warm air rising from it, the more the further out
## it reaches from the plant's middle ('stem'), its stems and its pot still (none under 7 over its foot)
const FROND_SWAY := """	vec2 o = VERTEX.xz - stem.xz; float lift = clamp((VERTEX.y - stem.y - 7.0) / 4.0, 0.0, 1.0); float ph = atan(o.y, o.x);
	VERTEX.y += lift * length(o) * (0.03 * sin(TIME * 1.1 + ph * 3.0) + 0.02 * sin(TIME * 1.9 + ph * 5.0 + 0.7));
"""
static var _frond_sh: Shader
## (1.90.0) the living room's television, its light baked into the room's own shaders (the guide's 10.3 sixth step: its spot
## light drew every mesh in its reach a second time, as Compat draws each light): Godot's spot light done in the fragment (its
## reach, its cone, Lambert's diffuse and the Schlick-GGX sheen at half, as a light's specular 0.5), no shadow as the light had
## none; its strength and colour LivingFx's (tv_col: linear, its energy in it), where it stands and how wide it reaches set
## once (TV_LIGHT); kept off where the room's light is (lv_ao, as AO_LIGHT_AFFECT keeps a light off)
const TV_U := """uniform vec3 tv_col = vec3(0.0);
uniform vec3 tv_at = vec3(0.0);
uniform vec3 tv_dir = vec3(0.0, 0.0, 1.0);
uniform vec2 tv_k = vec2(0.02, 0.5);
"""
const TV_F := """
	vec3 tv_v = tv_at - wp; float tv_d = max(length(tv_v), 0.0001); tv_v /= tv_d;
	float tv_a = tv_d * tv_k.x; tv_a *= tv_a; tv_a = max(1.0 - tv_a * tv_a, 0.0);
	float tv_c = max(dot(-tv_v, tv_dir), tv_k.y);
	float tv_l = tv_a * tv_a / tv_d * (1.0 - max(0.0001, (1.0 - tv_c) / (1.0 - tv_k.y))) * mix(1.0, lv_ao, ao_light);
	if (tv_l > 0.0) {
		vec3 tv_n = normalize(wn); vec3 tv_e = normalize(CAMERA_POSITION_WORLD - wp); vec3 tv_h = normalize(tv_v + tv_e);
		float tv_nl = max(dot(tv_n, tv_v), 0.0); float tv_nv = max(dot(tv_n, tv_e), 0.0001); float tv_nh = max(dot(tv_n, tv_h), 0.0);
		float tv_r = max(rough * rough, 0.002); float tv_r2 = tv_r * tv_r; float tv_q = tv_nh * tv_r; float tv_s = tv_r / (1.0 - tv_nh * tv_nh + tv_q * tv_q);
		float tv_g = 0.5 / (tv_nl * sqrt(tv_nv * tv_nv * (1.0 - tv_r2) + tv_r2) + tv_nv * sqrt(tv_nl * tv_nl * (1.0 - tv_r2) + tv_r2) + 0.00001);
		vec3 tv_f0 = mix(vec3(0.04), ALBEDO, metal); vec3 tv_fr = tv_f0 + (clamp(dot(tv_f0, vec3(16.5)), metal, 1.0) - tv_f0) * pow(1.0 - max(dot(tv_v, tv_h), 0.0), 5.0);
		EMISSION += tv_col * tv_l * tv_nl * (ALBEDO * (1.0 - metal) + 0.5 * tv_s * tv_s * tv_g * tv_fr);
	}"""
const AO_LINE := "AO = room_ao(wp, normalize(wn));"
static var _lv := {}                       # the shaders above as the living room has them: the TV's light in them
static var tv_mats: Array[ShaderMaterial] = []   # the living room's materials with it (LivingFx sets their tv_col)
static func _lv_of(sh: Shader) -> Shader:
	if not _lv.has(sh):
		var c := sh.code.replace(AO_LINE, "float lv_ao = room_ao(wp, normalize(wn));\n\tAO = lv_ao;").replace(LIT_END, LIT_END + TV_F).replace("uniform float metal = 0.0;\n", "uniform float metal = 0.0;\n" + TV_U)
		var n := Shader.new(); n.code = c; _lv[sh] = n
	return _lv[sh]
## (1.73.1) a pillow's cloth as "cloth" draws it, with a dent pressed into it where you stand on it: its middle 'at' (x, z),
## 'sink' deep there (metres), a round bowl 'r' wide, less the lower down the pillow a point is (none at its seam, 'base_y',
## all of it at its top, 'top_y': the bowl's floor under your feet, its seam and its underside where they were); the bowl's
## walls leaning as it does, the cloth a shade darker down in it. (the room's meshes are made where they stand: their own
## frame is the room's)
const DENT := """shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_lambert, specular_schlick_ggx, fog_disabled;
uniform vec2 at = vec2(0.0, 0.0);
uniform float sink = 0.0;
uniform float r = 2.2;
uniform float base_y = 0.0;
uniform float top_y = 1.0;
//AO
varying float shade;
varying vec3 wp;
varying vec3 wn;
void vertex() {
	vec2 d = VERTEX.xz - at;
	float f = exp(-dot(d, d) / (r * r));
	float k = clamp((VERTEX.y - base_y) / (top_y - base_y), 0.0, 1.0);
	float s = sink * f * k;
	VERTEX.y -= s;
	vec2 g = (-2.0 / (r * r)) * s * d;
	float up = max(NORMAL.y, 0.0);
	NORMAL = normalize(vec3(NORMAL.x + g.x * up, NORMAL.y, NORMAL.z + g.y * up));
	shade = 1.0 - 0.2 * f * k * clamp(sink / 0.6, 0.0, 1.0);
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = MODEL_NORMAL_MATRIX * NORMAL;
	if (!OUTPUT_IS_SRGB) {
		COLOR.rgb = mix(pow((COLOR.rgb + vec3(0.055)) * (1.0 / (1.0 + 0.055)), vec3(2.4)), COLOR.rgb * (1.0 / 12.92), lessThan(COLOR.rgb, vec3(0.04045)));
	}
}
void fragment() {
	ALBEDO = COLOR.rgb * shade;
	METALLIC = 0.0;
	SPECULAR = 0.5;
	ROUGHNESS = 1.0;
	AO = room_ao(wp, normalize(wn));
	AO_LIGHT_AFFECT = ao_light;
}
"""
static var _dent: Shader
## the pillows' shader as drawn: DENT with the room's light in it (1.81.0)
static func dent_code() -> String: return DENT.replace("//AO\n", RoomLight.shader_code())
static func dent_mat(base: float, top: float) -> ShaderMaterial:
	if _dent == null: _dent = Shader.new(); _dent.code = dent_code()
	var m := ShaderMaterial.new(); m.shader = _dent; RoomLight.apply(m)
	m.set_shader_parameter("base_y", base); m.set_shader_parameter("top_y", top)
	return m

# ---------------- what is drawn where ----------------
static var _kept: Array = []         # the shared meshes, once made: {mesh, mat, det, shadow, two}
var keep := true                     # (false: the shared ones are made already; only the team mode's part is drawn now)
var vol := false                     # drawing the team mode's part (never kept)
var region := "room"                 # a mesh for each part of the room and each material (each culled on its own)
var ceil_shadow := false             # (1.90.0) the ceiling casts the sun's shadow (5-3's low sun: else it comes in over the walls)
var xf := Transform3D.IDENTITY
var kits := {}
var drawn := {}                      # (each mesh flush() put in the room, by its key: "region|material")

func _init() -> void: keep = _kept.is_empty()
func live() -> bool: return keep or vol
## (for a test: the shared meshes made again by the next room; every map's, 1.87.0)
static func forget() -> void: _kept.clear(); _other.clear()
## (1.87.0) which map's shared meshes and materials are kept: "room" (stage 5's bedroom), "kitchen" (5-1's, KitchenArt), "bathroom" (5-2's, BathArt; 1.89.0) or "living" (5-3's, LivingArt; 1.90.0); "yard" (YardArt) from 1.88.0 till it went in 1.92.0.
## Each map keeps its own, made once, each material with its own light (RoomLight); a map built again takes back what it
## made before
static var map := "room"
static var _other := {}   # the maps not in use: name -> [kept, mats]
static func use(m: String) -> void:
	RoomLight.map = m
	if m == map: return
	_other[map] = [_kept, _mats]
	var back: Array = _other.get(m, [[], {}]); _other.erase(m)
	_kept = back[0]; _mats = back[1]; map = m
	CatArt._parts.clear()   # (the catapults' moving parts: made again with this map's materials, its light on them)

func k(m: String, det := false) -> RoomKit:
	var reg := "kitchen" if map == "kitchen" and not det and region in KitchenArt.ONE else region   # (1.87.0: the kitchen's furniture one mesh a material, KitchenArt.ONE)
	if map == "bathroom" and not det and region in BathArt.ONE: reg = "bathroom"   # (1.89.0: and the bathroom's, BathArt.ONE)
	if map == "living" and not det and region in LivingArt.ONE: reg = "living"   # (1.90.0: and the living room's, LivingArt.ONE)
	var key := ("v:" if vol else "") + reg + ("~" if det else "") + "|" + m
	var kit: RoomKit = kits.get(key)
	if kit == null:
		kit = RoomKit.new(); kits[key] = kit
		if map == "kitchen" and m in KitchenArt.CAPPED: kit.cap = KitchenArt.WHITE_CAP   # (1.87.0: the glare rule)
		elif map == "bathroom" and m in BathArt.CAPPED: kit.cap = BathArt.WHITE_CAP   # (1.89.0: white porcelain, enamel and towels under its lights)
		elif map == "living" and m in LivingArt.CAPPED: kit.cap = LivingArt.WHITE_CAP   # (1.90.0: the cream plaster, the keys' ivory, the lamps' shades)
	if kit.xf != xf: kit.set_xf(xf)
	return kit

## a transform that takes a shape's up (its y) to d, at 'at'
static func toward(d: Vector3, at: Vector3) -> Transform3D:
	var y := d.normalized(); var x := (Vector3.UP if absf(y.y) < 0.95 else Vector3.RIGHT).cross(y).normalized(); var z := x.cross(y)
	return Transform3D(Basis(x, y, z), at)

# ---------------- shapes the rooms share (the yard's, YardArt's, until it went in 1.92.0: the bathroom and the living room
# are made with them too, kept here as they were) ----------------
## a quad and a triangle with a colour at each corner (RoomKit's take one): n their normal
static func quad4(kit: RoomKit, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, ca: Color, cb: Color, cc: Color, cd: Color, ta := Vector2.ZERO, tb := Vector2.ZERO, tc := Vector2.ZERO, td := Vector2.ZERO) -> void:
	var o := kit._v(a, n, ca, ta); kit._v(b, n, cb, tb); kit._v(c, n, cc, tc); kit._v(d, n, cd, td)
	kit._tri(o, o + 1, o + 2); kit._tri(o, o + 2, o + 3)
static func tri3(kit: RoomKit, a: Vector3, b: Vector3, c: Vector3, n: Vector3, ca: Color, cb: Color, cc: Color) -> void:
	var o := kit._v(a, n, ca, Vector2(a.x + a.y, a.z)); kit._v(b, n, cb, Vector2(b.x + b.y, b.z)); kit._v(c, n, cc, Vector2(c.x + c.y, c.z)); kit._tri(o, o + 1, o + 2)
## a flat outline (x, z) at height y, its face up (or down), its picture in metres as it lies
static func flat_poly(kit: RoomKit, poly: PackedVector2Array, y: float, col: Color, up := true) -> void:
	var ti := Geometry2D.triangulate_polygon(poly); var n := Vector3.UP if up else Vector3.DOWN
	for i in range(0, ti.size(), 3):
		var a := poly[ti[i]]; var b := poly[ti[i + 1]]; var c := poly[ti[i + 2]]
		kit.tri(Vector3(a.x, y, a.y), Vector3(b.x, y, b.y), Vector3(c.x, y, c.y), n, col, a, b, c)
## a lumpy round mass (cotton wool in a jar, bath salts, a loofah, the washing; the yard's bushes until 1.92.0): an egg of radii r about c, its skin pushed in and out a
## little ('lump', sd: how), lighter on top and darker underneath ('under': its foot's share of the light it keeps from
## itself), its picture in metres
static func blob(kit: RoomKit, c: Vector3, r: Vector3, col: Color, sd: float, n := 10, rings := 7, lump := 0.14, under := 0.55) -> void:
	var base := kit.vs.size()
	for j in rings + 1:
		var v := float(j) / rings; var ph := PI * v; var sp := sin(ph); var cp := cos(ph)
		for i in n + 1:
			var u := float(i) / n; var t := TAU * u
			var d := Vector3(cos(t) * sp, cp, sin(t) * sp)
			var bump := 1.0 + lump * sp * (sin(t * 3.0 + sd) * sin(ph * 2.0 + sd * 1.7) + 0.5 * sin(t * 5.0 - sd * 2.3) * cos(ph * 3.0 + sd))
			var nn := Vector3(d.x / r.x, d.y / r.y, d.z / r.z).normalized(); var s := lerpf(under, 1.0, 0.5 + 0.5 * d.y)
			kit._v(c + d * r * bump, nn, Color(col.r * s, col.g * s, col.b * s, col.a), Vector2(u * TAU * maxf(r.x, r.z), v * PI * r.y))
	for j in rings:
		for i in n:
			var a := base + j * (n + 1) + i; var b := a + 1; var cc := a + n + 1; var d2 := cc + 1
			if j != 0: kit._tri(a, cc, b)
			if j != rings - 1: kit._tri(b, cc, d2)
## the shapes of a leaf (its stalk at 0, along y to 1 at its tip, across x): an oval one and a long blade
const LEAF_OVAL := [Vector2(0, 0), Vector2(-0.2, 0.12), Vector2(-0.3, 0.4), Vector2(-0.24, 0.7), Vector2(0, 1.0), Vector2(0.24, 0.7), Vector2(0.3, 0.4), Vector2(0.2, 0.12)]
const LEAF_BLADE := [Vector2(0, 0), Vector2(-0.5, 0.1), Vector2(-0.3, 0.6), Vector2(0, 1.0), Vector2(0.3, 0.6), Vector2(0.5, 0.1)]
## a flat leaf or petal of 'shape' (an outline: its stalk at 0, along y to its tip, across x), s long, from 'at' along 'along',
## its face toward n, its edges raised by 'cup'; both its faces if 'two' (its back a little darker)
static func leaf_of(kit: RoomKit, at: Vector3, along: Vector3, n: Vector3, s: float, col: Color, shape: Array, two := true, cup := 0.0, w := 1.0) -> void:
	var y := along.normalized(); var x := y.cross(n).normalized()
	if x.length_squared() < 0.5: x = y.cross(Vector3.RIGHT if absf(y.x) < 0.9 else Vector3.FORWARD).normalized()
	var nn := x.cross(y).normalized()
	if nn.dot(n) < 0.0: nn = -nn; x = -x
	var mid := at + y * s * 0.45; var c0 := col.darkened(0.14); var c1 := col.lightened(0.05); var m := shape.size()
	for i in m:
		var p0: Vector2 = shape[i]; var p1: Vector2 = shape[(i + 1) % m]
		var a := at + (x * p0.x * w + y * p0.y) * s + nn * cup * s * p0.x * p0.x * 4.0
		var b := at + (x * p1.x * w + y * p1.y) * s + nn * cup * s * p1.x * p1.x * 4.0
		tri3(kit, mid, a, b, nn, col, c0.lerp(c1, p0.y), c0.lerp(c1, p1.y))
		if two: tri3(kit, mid, b, a, -nn, col.darkened(0.12), c0.darkened(0.12).lerp(c1, p1.y * 0.6), c0.darkened(0.12).lerp(c1, p0.y * 0.6))

## (1.89.0) the materials left as they are drawn (no darkening toward their foot) and casting no shadow: the rug, the lights,
## the views out and what you see through
const SEE_THROUGH := ["rug", "glow", "view", "sheer", "ceil", "fall", "mirror", "frost", "screen", "clear", "bathwater", "suds", "steam", "wool", "glass_l", "ember"]   # (1.90.0: 5-3's round rug, its thin glass, its embers)
## the meshes into the room's group: the shared ones (made now if they were not), and this time's team mode's
func flush(G: Node3D) -> void:
	var made: Array = []
	for key: String in kits:
		var kit: RoomKit = kits[key]
		if kit.is_empty(): continue
		var v := key.begins_with("v:"); var rest := key.substr(2) if v else key
		var bar := rest.find("|"); var reg := rest.substr(0, bar); var m := rest.substr(bar + 1)
		var det := reg.ends_with("~"); reg = reg.trim_suffix("~")
		if not (reg in ["floor", "ceil", "walls", "train", "far"] or m in SEE_THROUGH): _low_shade(kit)
		var e := {"key": key, "mesh": kit.mesh(), "mat": m, "det": det, "shadow": not (reg in ["floor", "far"] or (reg == "ceil" and not ceil_shadow) or m in SEE_THROUGH), "two": reg == "walls" or (reg == "ceil" and ceil_shadow)}
		if v: made.push_back(e)
		elif keep: _kept.push_back(e)
	for e: Dictionary in _kept + made:
		var mi := MeshInstance3D.new(); mi.mesh = e.mesh; mi.material_override = mat(e.mat)
		if not e.shadow or e.det: mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		elif e.two: mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED   # (the walls are drawn from inside: the sun is outside them)
		if e.det:   # (bolts, studs and such: gone a way off, faded out)
			mi.visibility_range_end = 64.0; mi.visibility_range_end_margin = 8.0; mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		G.add_child(mi); drawn[e.key] = mi
	kits.clear()
## what stands on the floor a little darker at its foot (the light the floor round it keeps off it)
static func _low_shade(kit: RoomKit) -> void:
	var cs := kit.cs
	for i in kit.vs.size():
		var y: float = kit.vs[i].y
		if y < 1.2 and y > -0.5: var c := cs[i]; var f := lerpf(0.8, 1.0, maxf(y, 0.0) / 1.2); cs[i] = Color(c.r * f, c.g * f, c.b * f, c.a)
	kit.cs = cs

# ---------------- small things everything is made of ----------------
## (each board's grain starts somewhere else)
static func _off(p: Vector3) -> Vector2: return Vector2(fposmod(p.x * 7.31 + p.z * 3.17 + p.y * 1.3, 8.0), fposmod(p.y * 5.71 + p.z * 1.37 + p.x * 0.7, 2.0))
func bx(m: String, lo: Vector3, hi: Vector3, c: Color, grain := 0, bev := 0.0, skip := 0, det := false) -> void:
	if live(): k(m, det).box(lo, hi, c, grain, bev, _off(lo), skip)
## a board of wood, its grain along 'grain' (0 x, 1 y, 2 z), its edges eased
func wood(lo: Vector3, hi: Vector3, c: Color, grain := 0, bev := 0.12, skip := 0) -> void: bx("wood", lo, hi, c, grain, bev, skip)

## a building brick, lo to hi, its studs on top (one each 'pitch' along x and z)
func brick(lo: Vector3, hi: Vector3, c: Color, pitch := 0.8, studs := true) -> void:
	if not live(): return
	k("plastic").box(lo, hi, c, 0, minf(0.05, (hi.y - lo.y) * 0.1))
	if not studs: return
	var nx := maxi(roundi((hi.x - lo.x) / pitch), 1); var nz := maxi(roundi((hi.z - lo.z) / pitch), 1)
	var kd := k("plastic", true); var r := pitch * 0.3
	for i in nx:
		for j in nz: kd.cyl(Vector3(lo.x + (i + 0.5) * (hi.x - lo.x) / nx, hi.y, lo.z + (j + 0.5) * (hi.z - lo.z) / nz), r, r, pitch * 0.2, c, 10)

## a book lying from lo to hi: its two covers, the pages between them, its spine on the side 'spine' points to
func book(lo: Vector3, hi: Vector3, c: Color, spine := Vector3.BACK) -> void:
	if not live(): return
	var t := clampf((hi.y - lo.y) * 0.1, 0.04, 0.12); var ov := minf(0.14, minf(hi.x - lo.x, hi.z - lo.z) * 0.05)
	var kp := k("paint")
	kp.box(lo, Vector3(hi.x, lo.y + t, hi.z), c, 0, t * 0.4)
	kp.box(Vector3(lo.x, hi.y - t, lo.z), hi, c, 0, t * 0.4)
	var plo := Vector3(lo.x + ov, lo.y + t, lo.z + ov); var phi := Vector3(hi.x - ov, hi.y - t, hi.z - ov)
	var slo := lo; var shi := hi
	if spine.x > 0.5: phi.x = hi.x - t; slo.x = hi.x - t * 1.6
	elif spine.x < -0.5: plo.x = lo.x + t; shi.x = lo.x + t * 1.6
	elif spine.z > 0.5: phi.z = hi.z - t; slo.z = hi.z - t * 1.6
	else: plo.z = lo.z + t; shi.z = lo.z + t * 1.6
	k("paper").box(plo, phi, PAGES, 0, 0.0, Vector2.ZERO, 8)
	kp.box(slo, shi, c.darkened(0.08), 0, t * 0.7)
## a book standing on a shelf, its spine at z = front looking +z: its colour, two gilt bands, its pages' top
func spine_book(x0: float, x1: float, y0: float, y1: float, front: float, depth: float, c: Color, gilt: bool) -> void:
	var kp := k("paint")
	kp.box(Vector3(x0, y0, front - depth), Vector3(x1, y1, front), c, 1, 0.0, Vector2.ZERO, 8 | 32)
	var y := y1 + 0.005
	k("paper").quad(Vector3(x0 + 0.06, y, front - depth + 0.06), Vector3(x1 - 0.06, y, front - depth + 0.06), Vector3(x1 - 0.06, y, front - 0.1), Vector3(x0 + 0.06, y, front - 0.1), Vector3.UP, PAGES)
	if gilt:
		var kg := k("paint", true); var g := Color("e2c25a")
		for f in [0.12, 0.8]:
			var yy := lerpf(y0, y1, f)
			kg.quad(Vector3(x0 + 0.04, yy, front + 0.01), Vector3(x1 - 0.04, yy, front + 0.01), Vector3(x1 - 0.04, yy + 0.12, front + 0.01), Vector3(x0 + 0.04, yy + 0.12, front + 0.01), Vector3.BACK, g)
## a ball of coloured gores (a beach ball), one colour after another round it
func gore_ball(c: Vector3, r: float, cols: Array, n := 6, rings := 10) -> void:
	if not live(): return
	var prof := PackedVector2Array()
	for j in rings + 1: var ph := PI * (1.0 - float(j) / rings); prof.push_back(Vector2(r * sin(ph), r * cos(ph)))
	var kp := k("plastic"); var per := maxi(24 / n, 2)
	for i in n: kp.lathe(c, prof, cols[i % cols.size()], per, true, TAU * i / n, TAU * (i + 1) / n)
## a round bolt head on a face (d: the way the face looks)
func bolt(p: Vector3, d: Vector3, r := 0.3) -> void:
	if not live(): return
	xf = toward(d, p)
	k("metal", true).lathe(Vector3.ZERO, PackedVector2Array([Vector2(r, 0.0), Vector2(r, 0.05), Vector2(r * 0.8, 0.13), Vector2(r * 0.45, 0.18), Vector2(0.0, 0.2)]), Color("5b5f66"), 10)
	xf = Transform3D.IDENTITY
## a beam from p0 to p1, w wide and h deep, its grain along it
func beam(p0: Vector3, p1: Vector3, w: float, h: float, c: Color, m := "wood") -> void:
	if not live(): return
	var d := p1 - p0; var L := d.length() / 2.0
	xf = Transform3D(Basis.looking_at(d, Vector3.UP if absf(d.normalized().y) < 0.95 else Vector3.BACK), (p0 + p1) / 2.0)
	bx(m, Vector3(-w / 2.0, -h / 2.0, -L), Vector3(w / 2.0, h / 2.0, L), c, 2, minf(0.06, minf(w, h) * 0.2))
	xf = Transform3D.IDENTITY

# ---------------- the room's shell ----------------
## the room round you: the plank floor, the ceiling, the walls with their skirting and the crown under the ceiling, the
## window and its curtains. 'south': the south wall's face and skirting too (a team mode may build that wall with a door)
func shell(south: bool) -> void:
	_floor(); _ceiling(); _walls(south); _window()

func _floor() -> void:
	if not keep: return
	region = "floor"; var R := RandomNumberGenerator.new(); R.seed = 505
	var kf := k("floor"); var w := 4.0; var n := int(2.0 * HALF / w)
	for i in n:
		var x0 := -HALF + i * w; var z := -HALF - R.randf_range(0.0, 30.0)
		while z < HALF:
			var l := R.randf_range(26.0, 44.0); var za := maxf(z, -HALF); var zb := minf(z + l, HALF)
			var c := FLOOR_C.lerp(Color("85482a") if R.randf() < 0.5 else Color("b8774a"), R.randf_range(0.0, 0.55))
			kf.box(Vector3(x0 + 0.05, -0.3, za + 0.05), Vector3(x0 + w - 0.05, 0.0, zb - 0.05), c, 2, 0.07, Vector2(R.randf() * 14.0, R.randf() * 3.0), 8)
			z += l
	k("paint").quad(Vector3(-HALF, -0.32, -HALF), Vector3(HALF, -0.32, -HALF), Vector3(HALF, -0.32, HALF), Vector3(-HALF, -0.32, HALF), Vector3.UP, Color("2a180c"))

func _ceiling() -> void:
	if not keep: return
	region = "ceil"; var rows := []; var n := 8
	for i in n + 1:   # (rows along x, each along z: its face looks down)
		var row := PackedVector3Array()
		for j in n + 1: row.push_back(Vector3(-HALF + 2.0 * HALF * i / n, TOP, -HALF + 2.0 * HALF * j / n))
		rows.push_back(row)
	k("ceil").grid(rows, func(r: int, c: int) -> Color:
		var e := minf(minf(r, n - r), minf(c, n - c)) / (n / 2.0)   # 0 at the walls, 1 in the middle
		return CEIL.darkened(0.12 * (1.0 - e)))

## the skirting's and the crown's outlines: (out from the wall, height)
const BASE := [Vector2(0.34, 0.0), Vector2(0.34, 1.55), Vector2(0.3, 1.7), Vector2(0.22, 1.78), Vector2(0.22, 1.9), Vector2(0.14, 2.05), Vector2(0.05, 2.16), Vector2(0.0, 2.2)]
const CROWN := [Vector2(0.0, 42.4), Vector2(0.12, 42.5), Vector2(0.14, 42.8), Vector2(0.3, 43.0), Vector2(0.6, 43.5), Vector2(0.9, 44.1), Vector2(1.15, 44.7), Vector2(1.2, 45.1), Vector2(1.38, 45.3), Vector2(1.42, 45.6), Vector2(1.5, 45.75), Vector2(1.5, TOP)]
func _walls(south: bool) -> void:
	region = "walls"
	if keep:
		_face(CORNERS[0], CORNERS[1], 0.0, TOP); _face(CORNERS[3], CORNERS[0], 0.0, TOP)
		var e0: Vector3 = CORNERS[1]; var e1: Vector3 = CORNERS[2]; var wa := Vector3(HALF, 0, WIN[0]); var wb := Vector3(HALF, 0, WIN[1])
		_face(e0, wa, 0.0, TOP); _face(wb, e1, 0.0, TOP); _face(wa, wb, 0.0, WIN[2]); _face(wa, wb, WIN[3], TOP)
		_trim(BASE, [0, 1, 3]); _trim(CROWN, [0, 1, 2, 3])
	if south:
		vol = true; _face(CORNERS[2], CORNERS[3], 0.0, TOP); _trim(BASE, [2]); vol = false
## the south wall with a doorway in it (a team mode's: the door's room): its face either side of x0..x1 and over 'head', its
## skirting either side
func south_wall(x0: float, x1: float, head: float) -> void:
	var v := vol; var r := region; vol = true; region = "walls"
	_face(CORNERS[2], Vector3(x1, 0, HALF), 0.0, TOP); _face(Vector3(x0, 0, HALF), CORNERS[3], 0.0, TOP); _face(Vector3(x1, 0, HALF), Vector3(x0, 0, HALF), head, TOP)
	var kt := k("paint")
	for seg in [[HALF, x1], [x0, -HALF]]:
		var ra := PackedVector3Array(); var rb := PackedVector3Array()
		for q: Vector2 in BASE: ra.push_back(Vector3(seg[0], q.y, HALF - q.x)); rb.push_back(Vector3(seg[1], q.y, HALF - q.x))
		kt.grid([ra, rb], TRIM)
	vol = v; region = r
## a wall's face from a to b (along the wall), y0 to y1, looking into the room: a little darker toward the floor
func _face(a: Vector3, b: Vector3, y0: float, y1: float) -> void:
	var hs := [y0]
	for h in [5.0, 18.0]:
		if h > y0 + 0.01 and h < y1 - 0.01: hs.push_back(h)
	hs.push_back(y1)
	var rows := []
	for p: Vector3 in [a, b]:
		var row := PackedVector3Array()
		for h: float in hs: row.push_back(Vector3(p.x, h, p.z))
		rows.push_back(row)
	k("paint").grid(rows, func(_r: int, c: int) -> Color: return WALL.darkened(0.1 * (1.0 - smoothstep(0.0, 18.0, float(hs[c])))))
## a moulding's outline run along the walls on these sides, its ends cut to meet at the corners
func _trim(shape: Array, sides: Array) -> void:
	var kt := k("paint")
	for i: int in sides:
		var a: Vector3 = CORNERS[i]; var b: Vector3 = CORNERS[(i + 1) % 4]
		var s := (b - a).normalized().cross(Vector3.UP)
		var sp := (a - (CORNERS[(i + 3) % 4] as Vector3)).normalized().cross(Vector3.UP); var sn := ((CORNERS[(i + 2) % 4] as Vector3) - b).normalized().cross(Vector3.UP)
		var ra := PackedVector3Array(); var rb := PackedVector3Array()
		for q: Vector2 in shape: ra.push_back(a + (s + sp) * q.x + Vector3.UP * q.y); rb.push_back(b + (s + sn) * q.x + Vector3.UP * q.y)
		kt.grid([ra, rb], TRIM)

## the window in the east wall: its reveal, the garden beyond its glass, its sashes and glazing bars, the casing round it,
## its sill and apron; the curtain rod over it and two sheer curtains
func _window() -> void:
	if not keep: return
	region = "walls"
	var z0: float = WIN[0]; var z1: float = WIN[1]; var y0: float = WIN[2]; var y1: float = WIN[3]; var X := HALF; var D := 0.9
	var kp := k("paint")
	kp.quad(Vector3(X, y0, z0), Vector3(X + D, y0, z0), Vector3(X + D, y0, z1), Vector3(X, y0, z1), Vector3.UP, TRIM)
	kp.quad(Vector3(X, y1, z0), Vector3(X + D, y1, z0), Vector3(X + D, y1, z1), Vector3(X, y1, z1), Vector3.DOWN, TRIM)
	kp.quad(Vector3(X, y0, z0), Vector3(X + D, y0, z0), Vector3(X + D, y1, z0), Vector3(X, y1, z0), Vector3.BACK, TRIM)
	kp.quad(Vector3(X, y0, z1), Vector3(X + D, y0, z1), Vector3(X + D, y1, z1), Vector3(X, y1, z1), Vector3.FORWARD, TRIM)
	region = "view"
	k("view").quad(Vector3(X + D, y0, z0), Vector3(X + D, y0, z1), Vector3(X + D, y1, z1), Vector3(X + D, y1, z0), Vector3.LEFT, Color(1, 1, 1), Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0))
	region = "walls"; kp = k("paint")
	var fx0 := X + 0.35; var fx1 := X + 0.75; var zm := (z0 + z1) / 2.0; var ym := (y0 + y1) / 2.0
	for b in [[z0, z0 + 1.0, y0, y1], [z1 - 1.0, z1, y0, y1], [zm - 0.5, zm + 0.5, y0, y1], [z0, z1, y1 - 1.0, y1], [z0, z1, y0, y0 + 1.2], [z0, z1, ym - 0.6, ym + 0.6]]:
		kp.box(Vector3(fx0, b[2], b[0]), Vector3(fx1, b[3], b[1]), TRIM, 0, 0.06)
	for zz in [(z0 + zm) / 2.0, (zm + z1) / 2.0]: kp.box(Vector3(fx0 + 0.1, y0, zz - 0.15), Vector3(fx1 - 0.05, y1, zz + 0.15), TRIM, 0, 0.04)
	for yy in [(y0 + ym) / 2.0, (ym + y1) / 2.0]: kp.box(Vector3(fx0 + 0.1, yy - 0.15, z0), Vector3(fx1 - 0.05, yy + 0.15, z1), TRIM, 0, 0.04)
	kp.box(Vector3(X - 0.3, y0, z0 - 1.5), Vector3(X, y1 + 1.5, z0), TRIM, 0, 0.08); kp.box(Vector3(X - 0.3, y0, z1), Vector3(X, y1 + 1.5, z1 + 1.5), TRIM, 0, 0.08)
	kp.box(Vector3(X - 0.3, y1, z0 - 1.5), Vector3(X, y1 + 1.5, z1 + 1.5), TRIM, 0, 0.08); kp.box(Vector3(X - 0.45, y1 + 1.5, z0 - 1.8), Vector3(X, y1 + 1.8, z1 + 1.8), TRIM, 0, 0.06)
	kp.box(Vector3(X - 1.3, y0 - 0.7, z0 - 2.0), Vector3(X + D, y0, z1 + 2.0), TRIM, 0, 0.1)
	kp.box(Vector3(X - 0.3, y0 - 2.4, z0 - 1.2), Vector3(X, y0 - 0.7, z1 + 1.2), TRIM, 0, 0.06)
	var rx := X - 1.6; var ry := y1 + 3.0; var rod := Color("d9d4c8"); var km := k("metal")
	km.tube(PackedVector3Array([Vector3(rx, ry, z0 - 6.0), Vector3(rx, ry, z1 + 6.0)]), 0.22, rod, 10)
	for zz in [z0 - 6.4, z1 + 6.4]: km.ball(Vector3(rx, ry, zz), Vector3(0.45, 0.45, 0.45), rod, 10, 6)
	for zz in [z0 - 4.0, z1 + 4.0]: km.box(Vector3(rx - 0.1, ry - 0.15, zz - 0.15), Vector3(X, ry + 0.15, zz + 0.15), rod)
	region = "sheer"
	_curtain(z0 - 5.4, z0 + 1.0, rx + 0.1, ry - 0.3, 0.0)
	_curtain(z1 - 1.0, z1 + 5.4, rx + 0.1, ry - 0.3, 1.3)
## a sheer curtain hung at x from 'top' to the floor, za to zb, in folds, gathered a little at its top
func _curtain(za: float, zb: float, x: float, top: float, ph: float) -> void:
	var rows := []; var n := 30; var m := 12; var zc := (za + zb) / 2.0; var hw := (zb - za) / 2.0
	for j in m + 1:
		var y := lerpf(top, 0.4, float(j) / m); var row := PackedVector3Array(); var spread := lerpf(0.86, 1.0, float(j) / m)
		for i in n + 1:
			var f := float(i) / n
			row.push_back(Vector3(x - 0.15 - 0.35 * sin(f * TAU * 4.5 + ph), y, zc + (f * 2.0 - 1.0) * hw * spread))
		rows.push_back(row)
	k("sheer").grid(rows, Color(1, 1, 1), [], true)

# ---------------- the bunk bed ----------------
## a post of the bunk bed, px..px+2.4 by pz..pz+2.4, to 'top': honey wood, a crown of bricks on it, a collar of them half
## way up, bolts where the rails meet it
func post(px: float, pz: float, top: float) -> void:
	if not live(): return
	var c := Vector3(px + 1.2, 0.0, pz + 1.2)
	wood(Vector3(px, 0, pz), Vector3(px + 2.4, top - 3.0, pz + 2.4), HONEY, 1, 0.14)
	_cap(Vector3(c.x, top - 3.0, c.z)); _collar(Vector3(c.x, 14.0, c.z))
	for y in [4.8, top - 3.2]:
		for d: Vector3 in [Vector3.RIGHT, Vector3.LEFT, Vector3.BACK, Vector3.FORWARD]: bolt(c + d * 1.2 + Vector3(0, y, 0), d)
## four bricks round a post: long ones on two sides, short ones between them (turned a course later), the colours turning
func _ring(c: Vector3, hw: float, t: float, h: float, L: int, studs: bool) -> void:
	var a := Vector3(c.x - hw, c.y, c.z - hw); var b := Vector3(c.x + hw, c.y + h, c.z + hw)
	var cols: Array = [BRICKS[L % 4], BRICKS[(L + 1) % 4], BRICKS[(L + 2) % 4], BRICKS[(L + 3) % 4]]
	if L % 2 == 0:
		brick(a, Vector3(b.x, b.y, a.z + t), cols[0], 0.8, studs); brick(Vector3(a.x, a.y, b.z - t), b, cols[1], 0.8, studs)
		brick(Vector3(a.x, a.y, a.z + t), Vector3(a.x + t, b.y, b.z - t), cols[2], 0.8, studs); brick(Vector3(b.x - t, a.y, a.z + t), Vector3(b.x, b.y, b.z - t), cols[3], 0.8, studs)
	else:
		brick(a, Vector3(a.x + t, b.y, b.z), cols[0], 0.8, studs); brick(Vector3(b.x - t, a.y, a.z), b, cols[1], 0.8, studs)
		brick(Vector3(a.x + t, a.y, a.z), Vector3(b.x - t, b.y, a.z + t), cols[2], 0.8, studs); brick(Vector3(a.x + t, a.y, b.z - t), Vector3(b.x - t, b.y, b.z), cols[3], 0.8, studs)
## the crown of bricks on a post's top: three courses, each wider than the last, a plate over the middle, and a brick
## standing up at each corner
func _cap(c: Vector3) -> void:
	var y := c.y
	for L in 3: _ring(Vector3(c.x, y, c.z), [1.45, 1.7, 1.85][L], 0.85, 1.0, L, L == 2); y += 1.0
	brick(Vector3(c.x - 1.0, y - 1.0, c.z - 1.0), Vector3(c.x + 1.0, y, c.z + 1.0), BLUE, 0.8, true)
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]: brick(Vector3(c.x + sx * 1.3 - 0.55, y, c.z + sz * 1.3 - 0.55), Vector3(c.x + sx * 1.3 + 0.55, y + 0.8, c.z + sz * 1.3 + 0.55), BRICKS[(int(sx + 1.0) + int(sz + 1.0)) % 4], 0.55, true)
func _collar(c: Vector3) -> void:
	_ring(c, 1.6, 0.7, 0.9, 1, false); _ring(c + Vector3(0, 0.9, 0), 1.6, 0.7, 0.9, 2, true)

## the rails round a bed's frame (y0 to y1 on its outside, the slab's underside at u): south, north and at its foot; under
## it, boards across on a dark bed of them
func frame(x0: float, x1: float, z0: float, z1: float, y0: float, y1: float, u: float) -> void:
	if not live(): return
	wood(Vector3(x0 + 2.4, y0, z1 - 0.4), Vector3(x1 - 2.4, y1, z1 + 0.25), HONEY, 0, 0.12)
	wood(Vector3(x0 + 2.4, y0, z0 - 0.25), Vector3(x1 - 2.4, y1, z0 + 0.4), HONEY, 0, 0.12)
	wood(Vector3(x0 - 0.25, y0, z0 + 2.4), Vector3(x0 + 0.4, y1, z1 - 2.4), HONEY, 2, 0.12)
	k("wood").quad(Vector3(x0, u - 0.01, z0), Vector3(x1, u - 0.01, z0), Vector3(x1, u - 0.01, z1), Vector3(x0, u - 0.01, z1), Vector3.DOWN, HONEY_DK.darkened(0.25), Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1))
	var n := int((x1 - x0 - 5.0) / 3.6)
	for i in n:
		var x := x0 + 2.6 + i * 3.6
		wood(Vector3(x, u - 0.26, z0 + 0.6), Vector3(x + 3.1, u - 0.01, z1 - 0.6), HONEY_DK, 2, 0.06, 4)
## the headboard against the east wall: a board, upright boards before it between rails, a cap along its top
func headboard(x0: float, x1: float, z0: float, z1: float, top: float) -> void:
	if not live(): return
	wood(Vector3(x0 + 0.15, 0, z0), Vector3(x1, top, z1), HONEY_DK, 1, 0.1)
	var n := 22; var w := (z1 - z0 - 4.8) / n
	for i in n:
		var z := z0 + 2.4 + i * w
		wood(Vector3(x0, 0.6, z + 0.06), Vector3(x0 + 0.2, top - 0.6, z + w - 0.06), HONEY.darkened(0.04 * (i % 3)), 1, 0.07)
	for y in [[4.0, 5.6], [13.0, 14.2], [20.0, 21.2], [26.4, 28.0]]: wood(Vector3(x0 - 0.25, y[0], z0 + 2.4), Vector3(x0 + 0.1, y[1], z1 - 2.4), HONEY, 2, 0.1)
	wood(Vector3(x0 - 0.35, top, z0 - 0.3), Vector3(x1 + 0.3, top + 0.6, z1 + 0.3), HONEY, 2, 0.15)

## a mattress, lo to hi, in its blue and white gingham
func mattress(lo: Vector3, hi: Vector3) -> void:
	if live(): k("gingham").cushion(lo, hi, Color(0.93, 0.93, 0.93), 0.12, 0.25, 0.0, 8)
## a pillow lying from lo to hi (its collider; 1.73.0, the owner's picture: "white, its colour and its pattern gone"): plain
## white cloth stuffed plump, full in its middle and down to its seam low round its edge (a thin lip sewn out there, the
## corners pointed, the sides drawn in between them by the stuffing), its underside tucked round under the seam onto what it
## lies on; soft creases from its corners, the cloth a shade greyer down in them and low by the seam
const PILLOW := Color("f4f1ea")
func pillow(lo: Vector3, hi: Vector3) -> void:
	if not live(): return
	var c := (lo + hi) * 0.5; var H := hi.y - lo.y; var fl := 0.14   # (the lip: how far out round the seam)
	var a := (hi.x - lo.x) * 0.5 - fl; var b := (hi.z - lo.z) * 0.5 - fl; var ys := lo.y + H * 0.17; var W := 2.2 * H / 2.6
	var body := func(u: float, v: float) -> Vector2:   # the seam's line (u, v from -1 to 1), its sides drawn in up to 0.32 m
		return Vector2(a * u * (1.0 - 0.32 / a * pow(1.0 - v * v, 0.7)), b * v * (1.0 - 0.32 / b * pow(1.0 - u * u, 0.7)))
	var G := func(d: float) -> float: var q := 1.0 - minf(maxf(d, 0.0), 1.0); return pow(1.0 - q * q * q, 1.0 / 3.0)
	# its creases: from each corner in toward the middle, two a corner, deepest a quarter of the way in, gone by half way; and
	# short pleats in from its sides where the stuffing draws them in ([from, its way, how far, how deep, how wide there, and in])
	var creases: Array = []; var dp := 0.2 * H / 2.6
	for cx: float in [-1.0, 1.0]:
		for cz: float in [-1.0, 1.0]:
			var corner := Vector2(cx * a, cz * b)
			for tw: float in [-0.2, 0.17]: creases.push_back([corner, (-corner).normalized().rotated(tw * cx * cz), corner.length() * 0.5, dp * (1.0 if tw < 0.0 else 0.7), 0.2, 0.6])
	for sz: float in [-0.32, 0.3]:
		for sx: float in [-1.0, 1.0]: creases.push_back([Vector2(sx * a, sz * b * sx), Vector2(-sx, 0.08 * sx), a * 0.42, dp * 0.6, 0.16, 0.4])
	for sz: float in [-1.0, 1.0]: creases.push_back([Vector2(0.18 * a * sz, sz * b), Vector2(0.1 * sz, -sz), b * 0.3, dp * 0.55, 0.16, 0.4])
	var dent := func(p: Vector2) -> float:
		var d := 0.0
		for cr: Array in creases:
			var q: Vector2 = p - (cr[0] as Vector2); var dir: Vector2 = (cr[1] as Vector2).normalized(); var t := q.dot(dir); var L: float = cr[2]
			if t <= 0.0 or t >= L: continue
			var off := (q - dir * t).length(); var w := float(cr[4]) + float(cr[5]) * t / L
			d += float(cr[3]) * exp(-(off * off) / (w * w)) * sin(PI * t / L)
		return d
	# the top: rows along x, from -z to +z; its first and last row and column the lip
	var us := [-1.0]; var n := 26
	for i in n: us.push_back(sin(PI * 0.5 * (-1.0 + 2.0 * i / (n - 1))))
	us.push_back(1.0)
	var vs := [-1.0]; var m := maxi(roundi(n * b / a), n)
	for i in m: vs.push_back(sin(PI * 0.5 * (-1.0 + 2.0 * i / (m - 1))))
	vs.push_back(1.0)
	var rows := []; var cols := []
	for j in vs.size():
		var row := PackedVector3Array(); var crow := PackedColorArray(); var lip_v := j == 0 or j == vs.size() - 1
		for i in us.size():
			var u: float = us[i]; var v: float = vs[j]; var p: Vector2 = body.call(u, v)
			if lip_v or i == 0 or i == us.size() - 1:   # the lip: out from the seam, a little down
				var o := Vector2(fl * u if (i == 0 or i == us.size() - 1) else 0.0, fl * v if lip_v else 0.0)
				row.push_back(Vector3(c.x + p.x + o.x, ys - 0.03, c.z + p.y + o.y)); crow.push_back(PILLOW.darkened(0.05)); continue
			var g: float = G.call(a * (1.0 - absf(u)) / W) * G.call(b * (1.0 - absf(v)) / W)
			var dn: float = dent.call(p) * g
			var y := ys + (hi.y - ys) * g * (1.0 - 0.13 * (u * u + v * v)) - dn
			row.push_back(Vector3(c.x + p.x, y, c.z + p.y)); crow.push_back(PILLOW.darkened(0.1 * (1.0 - g) + 1.6 * dn / H))
		rows.push_back(row); cols.push_back(crow)
	var kc := k("cloth")
	kc.grid(rows, func(r: int, cc: int) -> Color: return (cols[r] as PackedColorArray)[cc])
	# the underside: round the lip's loop, from it in under the seam and down onto what it lies on (its middle, flat on it, unseen)
	var loop := PackedVector3Array(); var R := rows.size(); var C: int = (rows[0] as PackedVector3Array).size()
	for i in C: loop.push_back((rows[0] as PackedVector3Array)[i])
	for j in range(1, R): loop.push_back((rows[j] as PackedVector3Array)[C - 1])
	for i in range(C - 2, -1, -1): loop.push_back((rows[R - 1] as PackedVector3Array)[i])
	for j in range(R - 2, 0, -1): loop.push_back((rows[j] as PackedVector3Array)[0])
	loop.reverse()   # (round it the way that turns its faces out and down)
	var srows := [loop]; var scol := [PILLOW.darkened(0.05)]; var Wb := 0.55 * H / 2.6
	for r in range(1, 6):
		var th := PI * 0.5 * (r - 1) / 4.0; var ring := PackedVector3Array()
		for p in loop:
			var q := Vector2(p.x - c.x, p.z - c.z); var dirn := Vector2(signf(q.x) * maxf(absf(q.x) - a + 1.2, 0.0) / 1.2, signf(q.y) * maxf(absf(q.y) - b + 1.2, 0.0) / 1.2)
			dirn = dirn.normalized() if dirn.length_squared() > 1e-6 else q.normalized()
			var e := q - dirn * fl - dirn * Wb * (1.0 - cos(th))
			ring.push_back(Vector3(c.x + e.x, lo.y + (ys - 0.05 - lo.y) * (1.0 - sin(th)), c.z + e.y))
		srows.push_back(ring); scol.push_back(PILLOW.darkened(0.12 + 0.06 * r / 5.0))
	kc.grid(srows, func(r: int, _cc: int) -> Color: return scol[r], [], false, true)
## a rolled fold of blanket, lo to hi: plain cloth (1.73.1, the owner: "just paint it blue", its knitted stitches
## that read as a check gone), finer round than the knitted one was (no stitches now to hide its facets), a shade darker low
## down where it lies on the bed
func roll(lo: Vector3, hi: Vector3, c: Color) -> void:
	if not live(): return
	var kit := k("cloth"); var n0 := kit.vs.size(); var H := maxf(hi.y - lo.y, 0.01)
	kit.cushion(lo, hi, c, 0.45, 0.85, 0.0, 8)
	var cs := kit.cs
	for i in range(n0, kit.vs.size()): var t := clampf((kit.vs[i].y - lo.y) / H, 0.0, 1.0); cs[i] = cs[i].darkened(0.2 * (1.0 - t) * (1.0 - t))
	kit.cs = cs
## a blanket lying flat over the mattress at y, a little rumpled (knitted until 1.81.0: gingham now, as the owner's video)
func knit_sheet(x0: float, x1: float, z0: float, z1: float, y: float, c: Color) -> void:
	if not live(): return
	var rows := []
	for j in 21:   # (rows along z, each along x: its face looks up)
		var z := lerpf(z0, z1, j / 20.0); var row := PackedVector3Array()
		for i in 19: var x := lerpf(x0, x1, i / 18.0); row.push_back(Vector3(x, y + 0.03 + 0.03 * sin(x * 0.9) * sin(z * 0.7), z))
		rows.push_back(row)
	k("gingham").grid(rows, c.lerp(Color.WHITE, 0.8))   # (1.81.0: the blanket in the bedding's gingham, as the owner's video; its rolls stay plain blue, 1.73.1)
## the blanket hanging over the bed's west edge to the floor (its steps are what you climb, x_foot to x_top): a sheet along
## the line of the steps' middles, in folds, its sides hanging over them, a heap of it on the floor at its foot
func drape(x_foot: float, x_top: float, y_top: float, z0: float, z1: float, c: Color) -> void:
	if not live(): return
	var slope := y_top / (x_top - x_foot); var rows := []
	# (rows across it; the three either side fall to the floor, or onto the mattress past the bed's edge: the steps under it
	# stand in the way, so its sides hang down over theirs)
	var zs: Array = [[z0 - 0.75, 1.0], [z0 - 0.45, 0.8], [z0 - 0.2, 0.35]]
	for j in 13: zs.push_back([lerpf(z0, z1, j / 12.0), 0.0])
	zs.append_array([[z1 + 0.2, 0.35], [z1 + 0.45, 0.8], [z1 + 0.75, 1.0]])
	for zf: Array in zs:
		var z: float = zf[0]; var fall: float = zf[1]; var zc := clampf(z, z0, z1)
		var row := PackedVector3Array()
		for i in 37:
			var x := lerpf(x_foot - 2.6, x_top + 2.2, i / 36.0); var y: float
			if x < x_foot:
				var t := (x - (x_foot - 2.6)) / 2.6; y = lerpf(0.06, 0.21, t) + 0.3 * sin(PI * t)
			elif x < x_top:
				y = slope * (x - x_foot) + 0.21 + 0.12 * sin((zc - z0) * 2.4) * smoothstep(x_foot, x_foot + 1.0, x) * (1.0 - smoothstep(x_top - 1.0, x_top, x))
			else: y = lerpf(y_top + 0.21, y_top + 0.02, smoothstep(x_top, x_top + 1.2, x))
			var ground := 0.04 if x < x_top else y_top + 0.02
			row.push_back(Vector3(x, lerpf(y, minf(ground, y), fall), z))
		rows.push_back(row)
	var cw := c.lerp(Color.WHITE, 0.8); k("gingham").grid(rows, cw)
	# (its back, seen from under the bed: tucked down the steps' end)
	k("gingham").quad(Vector3(x_top, 0.04, z0 - 0.75), Vector3(x_top, 0.04, z1 + 0.75), Vector3(x_top, y_top, z1 + 0.75), Vector3(x_top, y_top, z0 - 0.75), Vector3.RIGHT, cw.darkened(0.12),
		Vector2(z0, 0.0), Vector2(z1, 0.0), Vector2(z1, y_top), Vector2(z0, y_top))

## a guard rail round the upper bunk, lo to hi (its collider): a board, a battlement of bricks on it, uprights on a long one
func bunk_rail(lo: Vector3, hi: Vector3, gap := Vector2.ZERO) -> void:
	if not live(): return
	var along_x := hi.x - lo.x > hi.z - lo.z; var cols := [RED, YELLOW, BLUE]
	wood(lo, Vector3(hi.x, lo.y + 0.8, hi.z), HONEY, 0 if along_x else 2, 0.1)
	var L := (hi.x - lo.x) if along_x else (hi.z - lo.z); var n := maxi(int(L / 2.4), 1); var step := L / n
	for i in n:
		var a := i * step + (step - 1.6) / 2.0; var c: Color = cols[posmod(i + int(lo.x * 0.4 + lo.z * 0.3), 3)]
		var at := (lo.x if along_x else lo.z) + a
		if at + 1.6 > gap.x and at < gap.y: continue
		if along_x: brick(Vector3(lo.x + a, lo.y + 0.8, lo.z - 0.1), Vector3(lo.x + a + 1.6, lo.y + 1.6, hi.z + 0.1), c, 0.8, true)
		else: brick(Vector3(lo.x - 0.1, lo.y + 0.8, lo.z + a), Vector3(hi.x + 0.1, lo.y + 1.6, lo.z + a + 1.6), c, 0.8, true)
	if L > 20.0:
		for f in [1.0 / 3.0, 2.0 / 3.0]:
			var p := lo.lerp(hi, f)
			var ulo := Vector3(p.x - 0.5, lo.y - 1.4, lo.z - 0.2) if along_x else Vector3(lo.x - 0.2, lo.y - 1.4, p.z - 0.5)
			var uhi := Vector3(p.x + 0.5, lo.y + 0.9, hi.z + 0.2) if along_x else Vector3(hi.x + 0.2, lo.y + 0.9, p.z + 0.5)
			wood(ulo, uhi, HONEY_DK, 1, 0.1)
			for s in [-1.0, 1.0]:
				var d := Vector3(0, 0, s) if along_x else Vector3(s, 0, 0)
				bolt(Vector3(p.x if along_x else (hi.x + 0.2 if s > 0 else lo.x - 0.2), lo.y - 0.7, (hi.z + 0.2 if s > 0 else lo.z - 0.2) if along_x else p.z), d)
## a step of the stairs up to the upper bunk
func tread(lo: Vector3, hi: Vector3, i: int) -> void: wood(lo, hi, HONEY if i % 2 == 0 else HONEY.darkened(0.07), 2, 0.09)
## a handrail from p0 to p1 (its top), on posts
func handrail(p0: Vector3, p1: Vector3, posts: int) -> void:
	if not live(): return
	beam(p0, p1, 0.4, 0.3, HONEY)
	for i in posts + 1:
		var p := p0.lerp(p1, float(i) / posts)
		wood(Vector3(p.x - 0.18, p.y - 1.4, p.z - 0.18), Vector3(p.x + 0.18, p.y - 0.1, p.z + 0.18), HONEY_DK, 1, 0.05)

## a spring to jump on (y: its foot): a plate, a coil and a red pad with a yellow spot, its top a little above where you stand
func spring(x: float, z: float, y: float) -> void:
	if not live(): return
	k("metal").cyl(Vector3(x, y, z), 1.75, 1.7, 0.07, Color("9aa0a8"), 20)
	var path := PackedVector3Array(); var n := 56
	for i in n + 1:
		var t := float(i) / n; var a := t * 3.5 * TAU
		path.push_back(Vector3(x + cos(a) * 1.3, y + 0.1 + t * 0.17, z + sin(a) * 1.3))
	k("metal").tube(path, 0.06, Color("c3c8cf"), 6)
	k("plastic").lathe(Vector3(x, y, z), PackedVector2Array([Vector2(0.0, 0.28), Vector2(1.85, 0.28), Vector2(1.95, 0.33), Vector2(1.9, 0.41), Vector2(1.6, 0.455), Vector2(0.0, 0.46)]), Color("e0322a"), 24)
	k("plastic").disc(Vector3(x, y + 0.462, z), 0.8, YELLOW, 16)

## a pile of books, lo to hi (its collider): n books each as thick, each a little smaller than the pile, spines turned
## this way and that
func book_pile(lo: Vector3, hi: Vector3, n: int, sd: int, spines: Array) -> void:
	if not live(): return
	var R := RandomNumberGenerator.new(); R.seed = sd; var h := (hi.y - lo.y) / n
	for i in n:
		var a := Vector3(lo.x + R.randf_range(0.0, 0.5), lo.y + i * h, lo.z + R.randf_range(0.0, 0.4))
		var b := Vector3(hi.x - R.randf_range(0.0, 0.5), lo.y + (i + 1) * h, hi.z - R.randf_range(0.0, 0.4))
		book(a, b, COVERS[R.randi() % COVERS.size()], spines[i % spines.size()])
## a pile of books as stairs: layer k from x_end to the step's riser (they rise toward x_end), each a book
func book_stairs(x_low: float, x_end: float, y: float, z0: float, z1: float, n: int, rise: float, run: float, spine: Vector3, sd: int) -> void:
	if not live(): return
	var s := signf(x_end - x_low); var R := RandomNumberGenerator.new(); R.seed = sd
	for i in n:
		var xa := x_low + s * run * i; var L := absf(x_end - xa); var m := maxi(ceili(L / 10.0), 1)
		for j in m:
			var a := xa + s * L * j / m; var b := xa + s * L * (j + 1) / m
			var lo := Vector3(minf(a, b) + (0.06 if j > 0 or s < 0.0 else 0.0), y + i * rise, z0 + R.randf_range(0.0, 0.35)); var hi := Vector3(maxf(a, b) - (0.06 if j > 0 or s > 0.0 else 0.0), y + (i + 1) * rise, z1 - R.randf_range(0.0, 0.35))
			book(lo, hi, COVERS[(i * 3 + j * 5 + R.randi() % 2) % COVERS.size()], spine)

## a sock lying on the floor, lo to hi, its long way along the longer side: its foot, a band of another colour at its top
func sock(lo: Vector3, hi: Vector3, c: Color) -> void:
	if not live(): return
	var c2 := Color("e94f4f") if c.get_luminance() > 0.8 else Color("f4f1ea"); var along_x := hi.x - lo.x > hi.z - lo.z
	k("cloth").cushion(lo, Vector3(hi.x, lo.y + (hi.y - lo.y) * 0.85, hi.z), c, 0.45, 0.7, 0.2, 6)
	var blo := lo - Vector3(0.08, 0.0, 0.08); var bhi := hi + Vector3(0.08, 0.0, 0.08)
	if along_x: bhi.x = lo.x + (hi.x - lo.x) * 0.26
	else: bhi.z = lo.z + (hi.z - lo.z) * 0.26
	k("cloth").cushion(blo, bhi, c2, 0.4, 0.7, 0.15, 6)
## the slipper under the bed: its sole (lo to hi_sole), its closed toe (lo to hi_toe), a fluffy ball on it
func slipper(sole_lo: Vector3, sole_hi: Vector3, toe_hi: Vector3) -> void:
	if not live(): return
	k("plastic").cushion(sole_lo, Vector3(sole_hi.x, sole_lo.y + 0.55, sole_hi.z), Color("26406e"), 0.2, 0.4, 0.0, 6)
	k("cloth").cushion(Vector3(sole_lo.x + 0.3, sole_lo.y + 0.5, sole_lo.z + 0.3), Vector3(sole_hi.x - 0.3, sole_hi.y, sole_hi.z - 0.3), Color("9fc0e8"), 0.25, 0.5, 0.0, 6)
	k("cloth").cushion(Vector3(sole_lo.x, sole_lo.y + 0.45, sole_lo.z), toe_hi, Color("3d7dca"), 0.4, 0.7, 0.1, 6)
	k("cloth").ball(Vector3((sole_lo.x + toe_hi.x) / 2.0, toe_hi.y + 0.2, (sole_lo.z + toe_hi.z) / 2.0), Vector3(1.0, 0.8, 1.0), Color("f4f1ea"), 10, 6)
## a toy ball: 0 a basketball (orange, dark seams), 1 a beach ball (six gores), 2 a rubber ball with a white band
func toy_ball(c: Vector3, r: float, kind: int, col: Color) -> void:
	if not live(): return
	match kind:
		0:
			k("plastic").ball(c, Vector3(r, r, r), col, 20, 12)
			var kd := k("paint")
			for a in [0.0, PI / 2.0, -1.0]:
				var path := PackedVector3Array()
				for i in 41:
					var t := TAU * i / 40.0
					path.push_back(c + (Vector3(cos(t), 0, sin(t)) if a < 0.0 else Basis(Vector3.UP, a) * Vector3(cos(t), sin(t), 0)) * r * 1.005)
				kd.tube(path, r * 0.025, INK, 4)
		1: gore_ball(c, r, [col, Color("f4f1ea"), YELLOW, Color("f4f1ea"), Color("e0322a"), Color("f4f1ea")])
		_:
			k("plastic").ball(c, Vector3(r, r, r), col, 18, 10)
			var band := PackedVector3Array()
			for i in 33: var t := TAU * i / 32.0; band.push_back(c + Vector3(cos(t), 0, sin(t)) * r * 1.0)
			k("plastic").tube(band, r * 0.09, Color("f4f1ea"), 6)

## a teddy bear sitting at 'at' (its seat), facing along yaw (0: +z), s times the size of the one on the bed
func teddy(at: Vector3, yaw: float, s: float, wide := 1.0) -> void:
	if not live(): return
	xf = Transform3D(Basis(Vector3.UP, yaw) * Basis.from_scale(Vector3(s * wide, s, s)), at)   # (wide: plumper, shoulder to shoulder)
	var kf := k("fur"); var kp := k("plastic")
	kf.ball(Vector3(0, 3.0, 0), Vector3(3.3, 3.4, 3.0), FUR, 16, 10)
	kf.ball(Vector3(0, 2.8, 1.5), Vector3(2.2, 2.4, 1.6), FUR_LT, 14, 8)
	for e in [-1.0, 1.0]:
		kf.ball(Vector3(e * 1.9, 1.3, 2.0), Vector3(1.4, 1.3, 2.4), FUR, 12, 8)
		kf.ball(Vector3(e * 1.9, 1.3, 4.2), Vector3(1.0, 1.0, 0.25), FUR_LT, 12, 6)
		kf.ball(Vector3(e * 3.0, 4.0, 0.9), Vector3(1.1, 2.2, 1.1), FUR, 12, 8)
		kf.ball(Vector3(e * 2.0, 9.4, 0.0), Vector3(0.95, 0.95, 0.5), FUR, 10, 6)
		kf.ball(Vector3(e * 2.0, 9.35, 0.32), Vector3(0.6, 0.6, 0.25), FUR_LT, 10, 6)
		kp.ball(Vector3(e * 0.95, 8.0, 2.3), Vector3(0.3, 0.3, 0.3), INK, 8, 6)
		k("cloth").ball(Vector3(e * 0.75, 5.3, 2.45), Vector3(0.75, 0.48, 0.3), Color("d8302a"), 10, 6)
	kf.ball(Vector3(0, 7.3, 0.2), Vector3(2.7, 2.5, 2.6), FUR, 16, 10)
	kf.ball(Vector3(0, 6.9, 2.35), Vector3(1.2, 0.95, 0.9), FUR_LT, 12, 8)
	kp.ball(Vector3(0, 7.25, 3.2), Vector3(0.42, 0.32, 0.3), INK, 8, 6)
	k("cloth").ball(Vector3(0, 5.3, 2.5), Vector3(0.32, 0.32, 0.3), Color("b0221d"), 8, 6)
	xf = Transform3D.IDENTITY

## the tower on the upper bunk, lo to hi (its body: its collider): honey wood with posts at its corners, a band between its
## two floors, arched windows, a band of bricks at its top, a pyramid roof, a green flag
func tower(lo: Vector3, hi: Vector3) -> void:
	if not live(): return
	wood(lo, hi, HONEY, 1, 0.12)
	for sx in [lo.x - 0.15, hi.x - 0.75]:
		for sz in [lo.z - 0.15, hi.z - 0.75]: wood(Vector3(sx, lo.y, sz), Vector3(sx + 0.9, hi.y - 1.0, sz + 0.9), HONEY_DK, 1, 0.1)
	var mid := (lo.y + hi.y) / 2.0
	wood(Vector3(lo.x - 0.3, mid - 0.4, lo.z - 0.3), Vector3(hi.x + 0.3, mid + 0.4, hi.z + 0.3), HONEY_DK, 0, 0.12)
	_brick_band(lo, hi, hi.y - 1.0)
	for fl in [[lo.y + 0.9, mid - 1.0], [mid + 0.9, hi.y - 1.5]]:
		var y0: float = fl[0]; var h: float = fl[1] - fl[0]
		for f in [0.3, 0.7]: arch(Vector3(lerpf(lo.x, hi.x, f), y0, hi.z), Vector3.BACK, Vector3.RIGHT, 1.5, h)
		arch(Vector3(lo.x, y0, (lo.z + hi.z) / 2.0), Vector3.LEFT, Vector3.BACK, 1.6, h)
	var e := 0.55; var ya := hi.y + 0.15
	var cs := [Vector3(lo.x - e, ya, lo.z - e), Vector3(hi.x + e, ya, lo.z - e), Vector3(hi.x + e, ya, hi.z + e), Vector3(lo.x - e, ya, hi.z + e)]
	var apex := Vector3((lo.x + hi.x) / 2.0, hi.y + 4.0, (lo.z + hi.z) / 2.0); var mid_b := Vector3(apex.x, ya, apex.z)
	var kr := k("wood"); var rc := Color("b5662e")
	for i in 4:
		var p: Vector3 = cs[i]; var q: Vector3 = cs[(i + 1) % 4]; var n := (q - p).cross(apex - p).normalized()
		if n.dot((p + q) / 2.0 - mid_b) < 0.0: n = -n
		var w := (q - p).length(); var sl := apex.distance_to((p + q) / 2.0)
		kr.tri(p, q, apex, n, rc, Vector2(0, 0), Vector2(w, 0), Vector2(w / 2.0, sl))
		for r in 4:   # rows of shingles: ridges across the face
			var f0 := 0.15 + r * 0.2; var a := p.lerp(apex, f0); var b := q.lerp(apex, f0)
			kr.quad(a, b, b + n * 0.06 + Vector3(0, 0.08, 0), a + n * 0.06 + Vector3(0, 0.08, 0), (n + Vector3.DOWN * 0.5).normalized(), rc.darkened(0.25))
	kr.quad(cs[0], cs[1], cs[2], cs[3], Vector3.DOWN, rc.darkened(0.35))
	k("metal").cyl(apex - Vector3(0, 0.2, 0), 0.09, 0.07, 1.65, BRASS, 8)
	k("metal").ball(apex + Vector3(0, 1.5, 0), Vector3(0.15, 0.15, 0.15), BRASS, 8, 4)
	flag(apex + Vector3(0, 1.38, 0), 1.9, 0.95, GREEN)
func _brick_band(lo: Vector3, hi: Vector3, y: float) -> void:
	var o := 0.35; var i := 0; var x := lo.x - o
	while x < hi.x + o - 0.2:
		var x1 := minf(x + 1.6, hi.x + o)
		brick(Vector3(x, y, lo.z - o), Vector3(x1, y + 1.0, lo.z + 0.5), [BLUE, YELLOW][i % 2], 0.8, true)
		brick(Vector3(x, y, hi.z - 0.5), Vector3(x1, y + 1.0, hi.z + o), [YELLOW, BLUE][i % 2], 0.8, true)
		x = x1; i += 1
	var z := lo.z + 0.5
	while z < hi.z - 0.7:
		var z1 := minf(z + 1.6, hi.z - 0.5)
		brick(Vector3(lo.x - o, y, z), Vector3(lo.x + 0.5, y + 1.0, z1), [YELLOW, BLUE][i % 2], 0.8, true)
		brick(Vector3(hi.x - 0.5, y, z), Vector3(hi.x + o, y + 1.0, z1), [BLUE, YELLOW][i % 2], 0.8, true)
		z = z1; i += 1
## an arched window, dark inside, a wooden frame round it: its foot's middle at c, on a face looking n, 'right' along it
func arch(c: Vector3, n: Vector3, right: Vector3, w: float, h: float) -> void:
	var r := w / 2.0; var pts := PackedVector2Array([Vector2(-r, 0), Vector2(r, 0)])
	for i in 9: var a := PI * float(i) / 8.0; pts.push_back(Vector2(r * cos(a), h - r + r * sin(a)))
	xf = Transform3D(Basis(right, Vector3.UP, n), c + n * 0.02)
	k("paint").extrude(pts, 0.03, Color("2a1a0e"), true, false, false)
	var path := PackedVector3Array([Vector3(-r - 0.12, 0, 0)])
	for i in 13: var a := PI * (1.0 - float(i) / 12.0); path.push_back(Vector3((r + 0.12) * cos(a), h - r + (r + 0.12) * sin(a), 0))
	path.push_back(Vector3(r + 0.12, 0, 0))
	k("wood").sweep(path, PackedVector2Array([Vector2(-0.14, 0), Vector2(0.14, 0), Vector2(0.14, 0.16), Vector2(-0.14, 0.16)]), HONEY_DK, Vector3(0, 0, 1), true)
	xf = Transform3D.IDENTITY
## a flag on a pole's top (at: where its top edge meets the pole), w long and h high, in a breeze, two-sided
func flag(at: Vector3, w: float, h: float, c: Color, dir := Vector3.RIGHT) -> void:
	var rows := []
	for j in 7:
		var y := at.y - h * j / 6.0; var row := PackedVector3Array()
		for i in 11:
			var f := float(i) / 10.0; var side := dir.cross(Vector3.UP).normalized()
			row.push_back(Vector3(at.x, y, at.z) + dir * (0.08 + f * w) + side * (0.22 * sin(f * 5.0 + y * 0.6) * f))
		rows.push_back(row)
	k("cloth").grid(rows, c, [], true)

## a brass telescope on a tripod: its feet round 'foot', its head h over them, looking along dir
func telescope(foot: Vector3, h: float, dir: Vector3) -> void:
	if not live(): return
	var head := foot + Vector3(0, h, 0); var km := k("metal")
	for i in 3:
		var a := TAU * i / 3.0 + 0.5; var f := foot + Vector3(cos(a) * 1.5, 0.0, sin(a) * 1.5)
		km.tube(PackedVector3Array([head + Vector3(cos(a) * 0.2, -0.15, sin(a) * 0.2), f]), 0.1, Color("a5793a"), 6)
		km.ball(f + Vector3(0, 0.06, 0), Vector3(0.15, 0.08, 0.15), INK, 6, 3)
	km.cyl(head - Vector3(0, 0.3, 0), 0.32, 0.26, 0.5, BRASS, 12)
	var d := dir.normalized(); var c := head + Vector3(0, 0.6, 0)
	for s in [[-2.6, -2.2, 0.13, INK], [-2.2, -1.6, 0.2, BRASS], [-1.6, -0.9, 0.27, BRASS], [-0.9, 2.3, 0.38, Color("3a2b1d")], [2.3, 2.9, 0.47, BRASS]]:
		var p0 := c + d * float(s[0]); xf = toward(d, p0)
		k("metal").cyl(Vector3.ZERO, s[2], s[2], float(s[1]) - float(s[0]), s[3], 14, true, true)
	for r in [-0.5, 0.6, 1.8]: xf = toward(d, c + d * float(r)); k("metal").cyl(Vector3.ZERO, 0.42, 0.42, 0.16, BRASS, 14, true, true)
	xf = Transform3D.IDENTITY
	km = k("metal"); km.box(c - Vector3(0.1, 0.62, 0.1), c + Vector3(0.1, -0.3, 0.1), BRASS)

## fairy lights hung from hook to hook, each loop sagging, a warm bulb every so often along the wire
func lights(hooks: Array, sag := 0.55, every := 0.85) -> void:
	if not live(): return
	var wire := PackedVector3Array()
	for i in hooks.size() - 1:
		var a: Vector3 = hooks[i]; var b: Vector3 = hooks[i + 1]
		for j in 10: var t := j / 10.0; wire.push_back(a.lerp(b, t) - Vector3(0, sag * 4.0 * t * (1.0 - t), 0))
	wire.push_back(hooks[-1])
	k("paint", true).tube(wire, 0.05, Color("2f3b26"), 4)
	var acc := 0.0; var next := every * 0.5
	for i in range(1, wire.size()):
		var seg := wire[i].distance_to(wire[i - 1])
		while seg > 0.0 and next <= acc + seg:
			var p := wire[i - 1].lerp(wire[i], (next - acc) / seg)
			k("glow").ball(p - Vector3(0, 0.22, 0), Vector3(0.17, 0.21, 0.17), Color("ffc65c"), 6, 4)
			k("paint", true).cyl(p - Vector3(0, 0.1, 0), 0.07, 0.07, 0.1, Color("2f3b26"), 6)
			next += every
		acc += seg

## the spiral slide from the upper bunk to the floor in the south-east corner: straight down from the bunk's edge to the
## top of its spiral, round its pole one and three quarter times, out along the floor going west
const SLIDE := {"c": Vector3(61.2, 0, 47.0), "r": 4.2, "x": 57.0, "z0": 30.6, "y0": 28.6, "top": 21.0, "end": 0.9, "turns": 1.75, "out": 55.6}
static func slide_path() -> PackedVector3Array:
	var C: Vector3 = SLIDE.c; var R: float = SLIDE.r; var top: float = SLIDE.top; var turns: float = SLIDE.turns
	var arc := turns * TAU * R; var k_h := (top - float(SLIDE.end)) / arc; var path := PackedVector3Array()
	var zs: float = SLIDE.z0; var L := C.z - zs; var y0: float = SLIDE.y0
	for i in 16:   # (Hermite: level-ish at the bunk, into the spiral's slope at its top)
		var t := i / 16.0; var t2 := t * t; var t3 := t2 * t
		var y := (2 * t3 - 3 * t2 + 1) * y0 + (t3 - 2 * t2 + t) * (-0.2 * L) + (-2 * t3 + 3 * t2) * top + (t3 - t2) * (-k_h * L)
		path.push_back(Vector3(float(SLIDE.x), y, zs + L * t))
	var n := int(turns * 48.0)
	for i in n + 1:
		var a := PI - turns * TAU * i / n
		path.push_back(Vector3(C.x + R * cos(a), top - k_h * R * (PI - a), C.z + R * sin(a)))
	var e := path[path.size() - 1]; var ox: float = SLIDE.out
	for i in range(1, 7):
		var t := i / 6.0; path.push_back(Vector3(lerpf(e.x, ox, t), lerpf(e.y, 0.45, smoothstep(0.0, 1.0, t)) + 0.12 * t * t * t, e.z))
	return path
func slide() -> void:
	if not live(): return
	var P := PackedVector2Array([Vector2(1.45, 1.05), Vector2(1.45, 0.4), Vector2(1.25, 0.12), Vector2(0.7, 0.0), Vector2(0.0, -0.02), Vector2(-0.7, 0.0), Vector2(-1.25, 0.12), Vector2(-1.45, 0.4), Vector2(-1.45, 1.05),
		Vector2(-1.55, 1.15), Vector2(-1.68, 1.05), Vector2(-1.68, 0.35), Vector2(-1.4, -0.12), Vector2(-0.7, -0.24), Vector2(0.0, -0.26), Vector2(0.7, -0.24), Vector2(1.4, -0.12), Vector2(1.68, 0.35), Vector2(1.68, 1.05), Vector2(1.55, 1.15)])
	var path := slide_path()
	k("plastic").sweep(path, P, SLIDE_C, Vector3.UP, true)
	var C: Vector3 = SLIDE.c; var R: float = SLIDE.r; var top: float = SLIDE.top
	k("wood").lathe(C, PackedVector2Array([Vector2(0.75, 0.0), Vector2(0.7, 0.3), Vector2(0.65, top + 1.5), Vector2(0.0, top + 1.6)]), HONEY, 16)
	_ring(Vector3(C.x, top + 1.6, C.z), 0.95, 0.6, 0.8, 0, false); brick(Vector3(C.x - 0.6, top + 2.4, C.z - 0.6), Vector3(C.x + 0.6, top + 2.9, C.z + 0.6), RED, 0.6, true)
	var k_h := (top - float(SLIDE.end)) / (float(SLIDE.turns) * TAU * R)
	for i in range(1, 7):   # arms from the pole out under the chute, a quarter turn apart
		var a := PI - i * PI / 2.0; var y := top - k_h * R * (PI - a) - 0.45
		beam(Vector3(C.x, y, C.z), Vector3(C.x + (R - 0.9) * cos(a), y, C.z + (R - 0.9) * sin(a)), 0.35, 0.35, HONEY_DK)
	# the top of the chute: a lip over the bunk's edge, the rail's bricks open there
	beam(Vector3(float(SLIDE.x) - 1.7, float(SLIDE.y0) + 1.1, float(SLIDE.z0)), Vector3(float(SLIDE.x) + 1.7, float(SLIDE.y0) + 1.1, float(SLIDE.z0)), 0.25, 0.25, SLIDE_C, "plastic")

# ---------------- the desk ----------------
## the study desk (x0..x1 by z0..z1, its top y0..y1): its top, legs and the rails under the top, the drawer unit with its
## three drawers, the drawers' fronts on its east side
func desk(x0: float, x1: float, z0: float, z1: float, y0: float, y1: float) -> void:
	if not live(): return
	wood(Vector3(x0, y0, z0), Vector3(x1, y1, z1), DESK_C, 0, 0.18)
	for p in [[x1 - 2.0, z0], [x1 - 2.0, z1 - 2.0], [x0, z1 - 2.0]]: wood(Vector3(p[0], 0, p[1]), Vector3(p[0] + 2.0, y0, p[1] + 2.0), DESK_C.darkened(0.06), 1, 0.12)
	var a0 := y0 - 1.1
	wood(Vector3(x0 + 2.0, a0, z1 - 1.6), Vector3(x1 - 2.0, y0, z1 - 1.0), DESK_C.darkened(0.1), 0, 0.08)    # (south)
	wood(Vector3(x1 - 1.6, a0, z0 + 2.0), Vector3(x1 - 1.0, y0, z1 - 2.0), DESK_C.darkened(0.1), 2, 0.08)    # (east)
	wood(Vector3(x0 + 18.0, a0, z0 + 1.0), Vector3(x1 - 2.0, y0, z0 + 1.6), DESK_C.darkened(0.1), 0, 0.08)   # (north, from the drawers)
	wood(Vector3(x0 + 1.0, a0, z0 + 16.0), Vector3(x0 + 1.6, y0, z1 - 2.0), DESK_C.darkened(0.1), 2, 0.08)   # (west, from the drawers)
	wood(Vector3(x0, 0, z0), Vector3(x0 + 18.0, y0, z0 + 16.0), DESK_C.darkened(0.04), 1, 0.12)
	wood(Vector3(x0 + 17.6, 0, z0 + 0.4), Vector3(x0 + 18.05, 0.5, z0 + 15.6), DESK_C.darkened(0.3), 2, 0.04)   # (its kick, dark)
	for i in 3:   # each drawer's front: a board, a raised field on it, a round knob
		var ya := 0.6 + i * 2.6; var yb := 2.8 + i * 2.6; var xf0 := x0 + 18.0
		wood(Vector3(xf0, ya, z0 + 1.0), Vector3(xf0 + 0.4, yb, z0 + 15.0), DESK_C, 2, 0.1)
		wood(Vector3(xf0 + 0.3, ya + 0.35, z0 + 1.6), Vector3(xf0 + 0.5, yb - 0.35, z0 + 14.4), DESK_C.lightened(0.05), 2, 0.12)
		knob(Vector3(xf0 + 0.5, (ya + yb) / 2.0, z0 + 8.0), Vector3.RIGHT, 0.45, BRASS)
## (1.81.0, B-66: the owner's video, the wall by the desk) on the west wall over the desk: a cork board in a pine frame with
## notes and drawings pinned to it, and beside it a child's drawing taped up. Flat on the wall (half a metre at most), so
## nothing stands in the way for it: the wall is what you meet. (Each sheet faces the room, +x: seen from there, its right
## is -z; RoomKit's faces turn clockwise as seen)
func wall_board(z0: float, z1: float, y0: float, y1: float) -> void:
	if not live(): return
	var x := -HALF; var fw := 0.7; var fd := 0.5
	k("cork").box(Vector3(x, y0, z0), Vector3(x + 0.3, y1, z1), Color("c99c6b"), 2, 0.0, Vector2.ZERO, 63 ^ 1)   # (its face only)
	for f in [[y0 - fw, y0, z0 - fw, z1 + fw], [y1, y1 + fw, z0 - fw, z1 + fw], [y0, y1, z0 - fw, z0], [y0, y1, z1, z1 + fw]]:
		wood(Vector3(x, f[0], f[2]), Vector3(x + fd, f[1], f[3]), CASE_C.lightened(0.12), 2 if f[1] - f[0] < 1.0 else 1, 0.14, 2)
	var R := RandomNumberGenerator.new(); R.seed = 81
	var papers := [Color("f6f3ea"), Color("fbeea0"), Color("f7c6cf"), Color("bfe0f2"), Color("f6f3ea"), Color("d5efc0")]
	var pins := [RED, BLUE, YELLOW, GREEN]
	var spots := [[0.18, 0.7, 3.2, 3.8], [0.5, 0.72, 3.6, 2.8], [0.82, 0.68, 3.0, 3.6], [0.3, 0.26, 3.8, 3.0], [0.7, 0.27, 3.2, 3.8]]
	for i in spots.size():
		var s: Array = spots[i]; var cz := lerpf(z1 - 1.6, z0 + 1.6, s[0]); var cy := lerpf(y0 + 1.6, y1 - 1.6, s[1])
		var a := R.randf_range(-0.12, 0.12); var at := Vector3(x + 0.36 + i * 0.05, cy, cz)
		xf = Transform3D(Basis(Vector3.RIGHT, a), at)
		_sheet(k("paper"), s[2], s[3], papers[i % papers.size()], i, R)
		xf = toward(Vector3.RIGHT, at + Basis(Vector3.RIGHT, a) * Vector3(0, s[3] / 2.0 - 0.45, 0) + Vector3(0.03, 0, 0))
		k("plastic").lathe(Vector3.ZERO, PackedVector2Array([Vector2(0.32, 0.0), Vector2(0.34, 0.1), Vector2(0.2, 0.2), Vector2(0.16, 0.42), Vector2(0.3, 0.5), Vector2(0.28, 0.62), Vector2(0.0, 0.66)]), pins[i % pins.size()], 10)
	xf = Transform3D.IDENTITY
## (beside the board) a child's drawing taped to the wall: the sun, a house, a tree, grass, a strip of tape over each corner
func wall_drawing(zc: float, yc: float, w: float, h: float) -> void:
	if not live(): return
	var R := RandomNumberGenerator.new(); R.seed = 82
	xf = Transform3D(Basis(Vector3.RIGHT, 0.05), Vector3(-HALF + 0.08, yc, zc))
	var kp := k("paper"); _sheet(kp, w, h, Color("f8f5ee"), 9, R)
	for c in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:   # (seen from the room, c: right and up)
		var p := Vector3(0.1, c.y * (h / 2.0 - 0.2), -c.x * (w / 2.0 - 0.2)); var d := Vector3(0, c.y, -c.x).normalized() * 0.6; var e := Vector3(0, c.x, c.y).normalized() * 0.28
		kp.quad(p - d + e, p + d + e, p + d - e, p - d - e, Vector3.RIGHT, Color(0.93, 0.9, 0.78))
	xf = Transform3D.IDENTITY
## a sheet of paper w across and h up, facing +x (xf puts it), and a child's crayon drawing on it: which one is 'which'
func _sheet(kp: RoomKit, w: float, h: float, pc: Color, which: int, R: RandomNumberGenerator) -> void:
	var q := func(u0: float, v0: float, u1: float, v1: float, c: Color, lift := 0.05) -> void:   # (u: right as seen from the room, v: up)
		kp.quad(Vector3(lift, v0, -u1), Vector3(lift, v0, -u0), Vector3(lift, v1, -u0), Vector3(lift, v1, -u1), Vector3.RIGHT, c)
	q.call(-w / 2.0, -h / 2.0, w / 2.0, h / 2.0, pc, 0.0)
	var kinds := which % 5
	if which == 9 or kinds == 0:   # the sun in a corner, a house with a red roof, a tree, grass along the bottom
		q.call(-w * 0.42, h * 0.22, -w * 0.18, h * 0.44, Color("f5c518"))
		for r in 6:
			var ang := TAU * r / 6.0; var c := Vector2(-w * 0.3, h * 0.33) + Vector2(cos(ang), sin(ang)) * w * 0.17
			q.call(c.x - 0.08, c.y - 0.08, c.x + 0.08, c.y + 0.08, Color("f0a818"))
		q.call(-w * 0.05, -h * 0.3, w * 0.3, -h * 0.02, Color("e0603a"))
		kp.tri(Vector3(0.06, -h * 0.02, w * 0.1), Vector3(0.06, h * 0.2, -w * 0.125), Vector3(0.06, -h * 0.02, -w * 0.35), Vector3.RIGHT, Color("c62f2f"))
		q.call(w * 0.08, -h * 0.3, w * 0.16, -h * 0.14, Color("6b4a2a"), 0.07)
		q.call(-w * 0.36, -h * 0.32, -w * 0.3, -h * 0.08, Color("7a5230")); q.call(-w * 0.45, -h * 0.12, -w * 0.21, h * 0.08, Color("3e9e44"))
		q.call(-w * 0.46, -h * 0.42, w * 0.46, -h * 0.32, Color("58b04a"))
	elif kinds == 1:   # lines of writing
		for r in 5: q.call(-w * 0.38, h * (0.3 - r * 0.15), w * R.randf_range(0.0, 0.38), h * (0.3 - r * 0.15) + 0.14, Color(0.25, 0.3, 0.5))
	elif kinds == 2:   # a rainbow
		var cs := [Color("e34b4b"), Color("f39c34"), Color("f2d24a"), Color("5cb85c"), Color("4a8fd6")]
		for r in 5: q.call(-w * (0.4 - r * 0.06), -h * 0.2 + r * 0.25, w * (0.4 - r * 0.06), -h * 0.2 + r * 0.25 + 0.22, cs[r])
	elif kinds == 3:   # a star and a smile
		q.call(-w * 0.3, -h * 0.1, -w * 0.05, h * 0.25, Color("f2c230"))
		q.call(w * 0.05, -h * 0.25, w * 0.35, h * 0.2, Color("f08080")); q.call(w * 0.12, -h * 0.15, w * 0.28, -h * 0.08, Color("8a2a2a"), 0.07)
	else:   # a car
		q.call(-w * 0.35, -h * 0.1, w * 0.35, h * 0.12, Color("3b7dd8")); q.call(-w * 0.18, h * 0.12, w * 0.2, h * 0.3, Color("8fc3f0"))
		q.call(-w * 0.28, -h * 0.24, -w * 0.12, -h * 0.08, Color(0.15, 0.15, 0.15), 0.07); q.call(w * 0.12, -h * 0.24, w * 0.28, -h * 0.08, Color(0.15, 0.15, 0.15), 0.07)
## a round knob on a face (d: the way it looks): a neck and a mushroom head
func knob(p: Vector3, d: Vector3, r: float, c: Color, m := "metal") -> void:
	xf = toward(d, p)
	k(m).lathe(Vector3.ZERO, PackedVector2Array([Vector2(r * 0.45, 0.0), Vector2(r * 0.35, r * 0.5), Vector2(r * 0.9, r * 0.75), Vector2(r, r * 1.05), Vector2(r * 0.8, r * 1.3), Vector2(0.0, r * 1.38)]), c, 14)
	xf = Transform3D.IDENTITY

## the pencil cup at c (its foot), r round and h high, and its pencils: [x, z, colour, lean] each (their middles at mid_y,
## 9 long, leaning over x)
func pencil_cup(c: Vector3, r: float, h: float, pencils: Array, mid_y: float) -> void:
	if not live(): return
	k("plastic").lathe(c, PackedVector2Array([Vector2(r - 0.15, 0.0), Vector2(r, 0.25), Vector2(r, h - 0.25), Vector2(r - 0.1, h), Vector2(r - 0.3, h - 0.1), Vector2(r - 0.3, 1.0), Vector2(0.0, 1.0)]), Color("2a8fa0"), 28)
	k("plastic").lathe(c + Vector3(0, h * 0.32, 0), PackedVector2Array([Vector2(r + 0.02, 0.0), Vector2(r + 0.04, 0.4), Vector2(r + 0.02, 0.8)]), Color("f2c14e"), 28)
	# it is full: pencils and felt pens packed to its rim (the whole cup stands in the way: you stand on their ends)
	var R := RandomNumberGenerator.new(); R.seed = 515; var y_in := c.y + h - 1.4; var sp := 0.72
	k("paint").disc(Vector3(c.x, y_in, c.z), r - 0.3, Color("1c1a18"), 24)   # (the dark between them)
	var pc := [Color("f4d35e"), Color("e63946"), Color("3d7dca"), Color("5fbf8f"), Color("f08a24"), Color("7a4fa0"), Color("2b2b2e"), Color("e9e4d8")]
	for gz in range(-5, 6):
		for gx in range(-5, 6):
			var p := Vector2((gx + 0.5 * (gz & 1)) * sp, gz * sp * 0.866)
			if p.length() > r - 0.65: continue
			var col: Color = pc[R.randi() % pc.size()]; var top := c.y + h - 0.3 + R.randf_range(-0.25, 0.25)
			var at := Vector3(c.x + p.x, y_in, c.z + p.y); var up := Vector3(0, top - y_in, 0)
			k("paint").lathe(at, PackedVector2Array([Vector2(0.33, 0.0), Vector2(0.33, top - y_in)]), col, 6, false)
			if R.randf() < 0.5:   # a pencil's back: its ferrule and rubber
				k("metal").lathe(at + up, PackedVector2Array([Vector2(0.34, 0.0), Vector2(0.34, 0.22)]), Color("c9ccd1"), 8, false)
				k("cloth").lathe(at + up + Vector3(0, 0.22, 0), PackedVector2Array([Vector2(0.31, 0.0), Vector2(0.3, 0.18), Vector2(0.0, 0.22)]), Color("e8a0a8"), 8)
			else:   # a felt pen's cap
				k("plastic").lathe(at + up, PackedVector2Array([Vector2(0.36, 0.0), Vector2(0.36, 0.3), Vector2(0.22, 0.42), Vector2(0.0, 0.44)]), col.darkened(0.12), 8)
	for p in pencils:
		xf = Transform3D(Basis(Vector3.BACK, float(p[3])), Vector3(float(p[0]), mid_y, float(p[1])))
		pencil(Vector3(0, -4.5, 0), 9.0, Color(str(p[2])))
	xf = Transform3D.IDENTITY
## a pencil from its end at 'at' (in the current transform) up 'len_': six-sided, painted, sharpened to a lead point
func pencil(at: Vector3, len_: float, c: Color) -> void:
	var b := len_ - 1.0
	k("paint").lathe(at, PackedVector2Array([Vector2(0.0, 0.0), Vector2(0.34, 0.0), Vector2(0.34, b)]), c, 6, false)
	k("wood").lathe(at, PackedVector2Array([Vector2(0.34, b), Vector2(0.12, b + 0.75)]), Color("e8c28e"), 6, false)
	k("paint").lathe(at, PackedVector2Array([Vector2(0.12, b + 0.75), Vector2(0.0, b + 1.0)]), Color("3a3a3c"), 6)

## the eraser block standing on the desk, lo to hi: soft white rubber, a paper sleeve round its middle
func eraser(lo: Vector3, hi: Vector3) -> void:
	if not live(): return
	k("cloth").box(lo, hi, Color("f1ede6"), 0, 0.45)
	var a := lerpf(lo.z, hi.z, 0.3); var b := lerpf(lo.z, hi.z, 0.78)
	k("paper").box(Vector3(lo.x - 0.05, lo.y + 0.02, a), Vector3(hi.x + 0.05, hi.y + 0.05, b), Color("2f6fb8"), 2, 0.12, Vector2.ZERO, 8)
	k("paper").box(Vector3(lo.x - 0.07, lo.y + 0.02, a + 0.5), Vector3(hi.x + 0.07, hi.y + 0.07, a + 1.1), Color("f4f1ea"), 2, 0.1, Vector2.ZERO, 8)
## a box of crayons lying flat, lo to hi: open, its crayons in a row along x, their points toward -z
func crayons(lo: Vector3, hi: Vector3) -> void:
	if not live(): return
	var kp := k("paper"); var t := 0.12
	kp.box(lo, Vector3(hi.x, lo.y + t, hi.z), Color("e9b318"), 0, 0.05)
	kp.box(Vector3(lo.x, lo.y, lo.z), Vector3(lo.x + t, hi.y, hi.z), Color("e9b318"), 0, 0.04); kp.box(Vector3(hi.x - t, lo.y, lo.z), Vector3(hi.x, hi.y, hi.z), Color("e9b318"), 0, 0.04)
	kp.box(Vector3(lo.x, lo.y, hi.z - t), Vector3(hi.x, hi.y, hi.z), Color("2e8b4e"), 0, 0.04); kp.box(Vector3(lo.x, lo.y, lo.z), Vector3(hi.x, hi.y - 0.6, lo.z + t), Color("2e8b4e"), 0, 0.04)
	var cols := [Color("d93a2b"), Color("f08a24"), Color("f5d13c"), Color("4caf50"), Color("2f7fd1"), Color("7a4fa0"), Color("8b5a2b"), Color("222222")]
	var n := cols.size(); var w := (hi.x - lo.x - 2.0 * t) / n; var r := w * 0.42
	for i in n:
		var x := lo.x + t + (i + 0.5) * w; var y := hi.y - r - 0.05
		var path := PackedVector3Array([Vector3(x, y, hi.z - t), Vector3(x, y, lo.z + 1.6)])
		k("paint").tube(path, r, cols[i], 8, true, Vector3.UP)
		xf = toward(Vector3.FORWARD, Vector3(x, y, lo.z + 1.6)); k("paint").cyl(Vector3.ZERO, r, r * 0.25, 1.1, cols[i], 8); xf = Transform3D.IDENTITY
		k("paper").tube(PackedVector3Array([Vector3(x, y, lo.z + 3.0), Vector3(x, y, hi.z - 1.4)]), r + 0.02, Color("f4f1ea").lerp(cols[i], 0.25), 8)
## the globe on the desk: its base at b (r, h), a stem up, the ball (centre c, radius r) on its tilted axis, a brass meridian
func globe(b: Vector3, br: float, bh: float, c: Vector3, r: float) -> void:
	if not live(): return
	k("wood").lathe(b, PackedVector2Array([Vector2(br, 0.0), Vector2(br, bh * 0.5), Vector2(br * 0.8, bh), Vector2(0.5, bh * 1.15), Vector2(0.0, bh * 1.2)]), Color("6b4a2e"), 24)
	k("metal").cyl(b + Vector3(0, bh, 0), 0.35, 0.3, c.y - r - b.y - bh + 0.4, BRASS, 10)
	var tl := deg_to_rad(23.5); var B := Basis(Vector3.BACK, tl)
	xf = Transform3D(B, c); k("globe").ball(Vector3.ZERO, Vector3(r, r, r), Color(1, 1, 1), 32, 16, true)
	var arc := PackedVector3Array()
	for i in 25: var a := -PI * 0.5 - 0.2 + (PI + 0.4) * i / 24.0; arc.push_back(Vector3(cos(a) * (r + 0.25), sin(a) * (r + 0.25), 0.0))
	k("metal").tube(arc, 0.12, BRASS, 6, true, Vector3.BACK)
	for s in [-1.0, 1.0]: k("metal").ball(Vector3(0, s * (r + 0.1), 0), Vector3(0.2, 0.2, 0.2), BRASS, 8, 4)
	xf = Transform3D.IDENTITY
## an open notebook lying on the desk (lo to hi), turned 'yaw' about its middle: lined pages, a spiral down its middle
func notebook(lo: Vector3, hi: Vector3, yaw: float) -> void:
	if not live(): return
	var mid := (lo + hi) / 2.0; var h := (hi - lo) / 2.0
	xf = Transform3D(Basis(Vector3.UP, yaw), Vector3(mid.x, lo.y, mid.z))
	k("paint").box(Vector3(-h.x, 0, -h.z), Vector3(h.x, 0.06, h.z), Color("c8372d"), 0, 0.02)
	for s in [-1.0, 1.0]:
		var x0 := 0.15 if s > 0 else -h.x + 0.12; var x1 := h.x - 0.12 if s > 0 else -0.15
		k("paper").box(Vector3(x0, 0.06, -h.z + 0.12), Vector3(x1, 0.12 + 0.03 * absf(s), h.z - 0.12), PAGES.lightened(0.4), 0, 0.02)
		for j in int((2.0 * h.z - 1.2) / 0.55):
			var z := -h.z + 0.9 + j * 0.55
			k("paint", true).quad(Vector3(x0 + 0.3, 0.155, z), Vector3(x1 - 0.3, 0.155, z), Vector3(x1 - 0.3, 0.155, z + 0.04), Vector3(x0 + 0.3, 0.155, z + 0.04), Vector3.UP, Color("8fb0d8"))
	for j in int((2.0 * h.z - 0.6) / 0.45):
		var z := -h.z + 0.4 + j * 0.45; var ring := PackedVector3Array()
		for q in 9: var a := PI * q / 8.0; ring.push_back(Vector3(cos(a) * 0.22, 0.12 + sin(a) * 0.22, z))
		k("metal", true).tube(ring, 0.03, Color("9aa0a8"), 4)
	xf = Transform3D.IDENTITY

# ---------------- the bridge ----------------
## a plank of the bridge's deck, lo to hi: light wood, its grain across the bridge, its ends a little worn
func plank(lo: Vector3, hi: Vector3, i: int) -> void:
	if live(): wood(lo, hi, Color("e9c48e").darkened(0.06 * (i % 3)), 2, 0.12)
## a pillar of building bricks under the bridge: (px, z0..z1 wide 2·hw), courses 0.8 high to h, the joints staggered
func pillar(px: float, hw: float, z0: float, z1: float, h: float, studs_top: bool) -> void:
	if not live(): return
	var n := int(round(h / 0.8)); var ch := h / n
	for c in n:
		var y := c * ch; var col0 := c * 3
		var cuts: Array = [z0, (z0 + z1) / 2.0, z1] if c % 2 == 0 else [z0, z0 + (z1 - z0) * 0.25, z0 + (z1 - z0) * 0.75, z1]
		for j in cuts.size() - 1:
			brick(Vector3(px - hw, y, cuts[j] + 0.02), Vector3(px + hw, y + ch - 0.02, cuts[j + 1] - 0.02), BRICKS[(col0 + j) % 4], 0.8, studs_top and c == n - 1)
## a block to duck behind on the bridge, lo to hi
func cover_block(lo: Vector3, hi: Vector3, c: Color) -> void: brick(lo, hi, c, 1.0, true)

# ---------------- north: the bookcase and the wardrobe ----------------
## the bookcase (x0..x1, its front at z1, its back at z0, 'top' high): sides, top and kick, shelves (at 'shelves'), two
## upright dividers, and books on every shelf (a teddy on one, a pile lying on another)
func bookcase(x0: float, x1: float, z0: float, z1: float, top: float, shelves: Array) -> void:
	if not live(): return
	var C := CASE_C; var t := 1.0
	wood(Vector3(x0, 0, z0), Vector3(x0 + t, top, z1), C, 1, 0.14); wood(Vector3(x1 - t, 0, z0), Vector3(x1, top, z1), C, 1, 0.14)
	wood(Vector3(x0 - 0.3, top - 0.8, z0), Vector3(x1 + 0.3, top, z1 + 0.35), C, 0, 0.16)
	wood(Vector3(x0 + t, 0, z0), Vector3(x1 - t, 0.8, z1 - 0.15), C.darkened(0.12), 0, 0.06)
	k("wood").quad(Vector3(x0 + t, 0.8, z0 + 0.4), Vector3(x1 - t, 0.8, z0 + 0.4), Vector3(x1 - t, top - 0.8, z0 + 0.4), Vector3(x0 + t, top - 0.8, z0 + 0.4), Vector3.BACK, C.darkened(0.35), Vector2(x0, 0), Vector2(x1, 0), Vector2(x1, top), Vector2(x0, top))
	for y: float in shelves: wood(Vector3(x0 + t, y, z0 + 0.4), Vector3(x1 - t, y + 0.4, z1), C, 0, 0.08)
	var bays := 3; var wb := (x1 - x0 - 2.0 * t) / bays; var divs: Array = []
	for b in range(1, bays): var dx := x0 + t + b * wb; divs.push_back(dx); wood(Vector3(dx - 0.4, 0.8, z0 + 0.4), Vector3(dx + 0.4, top - 0.8, z1), C, 1, 0.08)
	var R := RandomNumberGenerator.new(); R.seed = 707
	var floors: Array = [0.8] + shelves.map(func(v): return float(v) + 0.4); var ceils: Array = shelves + [top - 0.8]
	for f in floors.size():
		for b in bays:
			var bx0 := x0 + t + b * wb + (0.4 if b > 0 else 0.0); var bx1 := x0 + t + (b + 1) * wb - (0.4 if b < bays - 1 else 0.0)
			var fy: float = floors[f]; var cy: float = ceils[f]; var room := cy - fy
			var x := bx0 + R.randf_range(0.1, 0.6); var lean_done := false
			if f == 2 and b == 1:   # the teddy sits in the middle, books either side of it
				teddy(Vector3((bx0 + bx1) / 2.0, fy, z1 - 1.9), 0.0, minf(room / 11.0, 0.32)); x = bx1 + 1.0
			if f == 1 and b == 2:   # a pile lying down at this end
				book_pile(Vector3(bx0 + 0.3, fy, z1 - 6.0), Vector3(bx0 + 7.0, fy + 2.0, z1 - 0.6), 4, 31, [Vector3.BACK, Vector3.FORWARD]); x = bx0 + 7.6
			while x < bx1 - 0.6:
				var th := R.randf_range(0.45, 1.05); var hh := room * R.randf_range(0.62, 0.93); var dep := R.randf_range(4.0, 5.6)
				if x + th > bx1 - 0.1: break
				var c: Color = COVERS[R.randi() % COVERS.size()].lerp(Color("2a2018"), R.randf_range(0.0, 0.35))
				if f == 3 and b == 0 and not lean_done and x > bx0 + 9.0:   # one book leaning on the next
					lean_done = true; xf = Transform3D(Basis(Vector3.BACK, 0.32), Vector3(x + 0.2, fy, z1 - 0.25))
					spine_book(0.0, th, 0.0, hh, 0.0, dep, c, true); xf = Transform3D.IDENTITY; x += th + hh * sin(0.32) + 0.2; continue
				spine_book(x, x + th, fy, fy + hh, z1 - 0.25, dep, c, R.randf() < 0.55)
				x += th + R.randf_range(0.0, 0.08)
				if R.randf() < 0.05: x += R.randf_range(1.0, 2.5)   # (a gap where one was taken out)

## the wardrobe (x0..x1, its front at z1, 'top' high): a plinth, two doors with raised panels and round knobs, a cornice
func wardrobe(x0: float, x1: float, z0: float, z1: float, top: float) -> void:
	if not live(): return
	var C := CASE_C.lightened(0.04)
	wood(Vector3(x0, 0, z0), Vector3(x1, top - 1.6, z1 - 0.3), C, 1, 0.12)
	wood(Vector3(x0 + 0.4, 0, z1 - 0.6), Vector3(x1 - 0.4, 1.3, z1), C.darkened(0.15), 0, 0.1)
	wood(Vector3(x0 - 0.2, top - 1.6, z0), Vector3(x1 + 0.2, top - 0.9, z1 + 0.2), C, 0, 0.12)
	wood(Vector3(x0 - 0.45, top - 0.9, z0), Vector3(x1 + 0.45, top - 0.35, z1 + 0.45), C.darkened(0.05), 0, 0.15)
	wood(Vector3(x0 - 0.3, top - 0.35, z0), Vector3(x1 + 0.3, top, z1 + 0.3), C, 0, 0.1)
	var mid := (x0 + x1) / 2.0
	for d in [[x0 + 0.4, mid - 0.1], [mid + 0.1, x1 - 0.4]]:
		var a: float = d[0]; var b: float = d[1]; var y0 := 1.5; var y1 := top - 1.8
		wood(Vector3(a, y0, z1 - 0.3), Vector3(b, y1, z1), C, 1, 0.1)
		for p in [[y0 + 1.2, y0 + 6.6], [y0 + 7.8, y1 - 1.2]]:
			var pa: float = p[0]; var pb: float = p[1]
			wood(Vector3(a + 1.4, pa, z1), Vector3(b - 1.4, pb, z1 + 0.08), C.darkened(0.08), 1, 0.05)   # (the panel's sunk border)
			wood(Vector3(a + 2.0, pa + 0.6, z1), Vector3(b - 2.0, pb - 0.6, z1 + 0.22), C.lightened(0.03), 1, 0.35)   # (its raised field)
	knob(Vector3(mid - 2.0, 12.0, z1), Vector3.BACK, 0.55, C.darkened(0.1), "wood"); knob(Vector3(mid + 2.0, 12.0, z1), Vector3.BACK, 0.55, C.darkened(0.1), "wood")
	for s in [-1.0, 1.0]:   # hinges
		for y in [3.0, top - 4.0]:
			var hx := (x0 + 0.5) if s < 0.0 else (x1 - 0.5)
			k("metal", true).box(Vector3(hx - 0.15, y, z1 - 0.05), Vector3(hx + 0.15, y + 1.2, z1 + 0.08), BRASS)

## a cardboard shoe box with its lid on, lo to hi
func shoe_box(lo: Vector3, hi: Vector3) -> void:
	if not live(): return
	var c := Color("c98b5a")
	k("paper").box(lo + Vector3(0.1, 0, 0.1), Vector3(hi.x - 0.1, hi.y - 0.6, hi.z - 0.1), c, 0, 0.04)
	k("paper").box(Vector3(lo.x, hi.y - 0.9, lo.z), hi, c.lightened(0.08), 0, 0.06)
	k("paper", true).quad(Vector3(lo.x + 1.5, hi.y + 0.01, lo.z + 2.0), Vector3(hi.x - 1.5, hi.y + 0.01, lo.z + 2.0), Vector3(hi.x - 1.5, hi.y + 0.01, hi.z - 2.0), Vector3(lo.x + 1.5, hi.y + 0.01, hi.z - 2.0), Vector3.UP, Color("f4f1ea"))
## a folded jumper, lo to hi: two folds of knitting, one on the other
func jumper(lo: Vector3, hi: Vector3, c: Color) -> void:
	if not live(): return
	var mid := lerpf(lo.y, hi.y, 0.5)
	k("knit").cushion(lo, Vector3(hi.x, mid + 0.1, hi.z), c, 0.3, 0.6, 0.0, 6)
	k("knit").cushion(Vector3(lo.x + 0.2, mid - 0.05, lo.z + 0.3), Vector3(hi.x - 0.1, hi.y, hi.z - 0.2), c.lightened(0.06), 0.3, 0.6, 0.0, 6)
	k("knit").cushion(Vector3(lo.x + 0.6, hi.y - 0.4, hi.z - 1.6), Vector3(hi.x - 0.6, hi.y + 0.1, hi.z - 0.1), c.darkened(0.08), 0.4, 0.7, 0.0, 6)   # (its rib)
## a plastic ruler lying from lo to hi: its marks along it on top
func ruler(lo: Vector3, hi: Vector3, c: Color, cm := 30.0) -> void:
	if not live(): return
	k("plastic").box(lo, hi, c, 0, 0.06, Vector2.ZERO, 4)
	var y := hi.y + 0.005; var u := cm / 8.0
	k("ticks").quad(Vector3(lo.x, y, lo.z), Vector3(hi.x, y, lo.z), Vector3(hi.x, y, hi.z), Vector3(lo.x, y, hi.z), Vector3.UP, c, Vector2(0, 1), Vector2(u, 1), Vector2(u, 0), Vector2(0, 0))
## the tape measure's case on the upper bunk, lo to hi: yellow, a black grip round it, its lock, the slot the tape comes out of
func tape_case(lo: Vector3, hi: Vector3) -> void:
	if not live(): return
	k("plastic").box(lo, hi, YELLOW, 0, 0.6)
	var m := (lo + hi) / 2.0
	k("plastic").box(Vector3(lo.x + 0.5, lo.y + 0.3, lo.z - 0.04), Vector3(hi.x - 0.5, hi.y - 0.3, hi.z + 0.04), Color("2b2b2e"), 0, 0.3)
	k("plastic").box(Vector3(lo.x + 0.9, m.y - 0.6, hi.z + 0.02), Vector3(hi.x - 0.9, m.y + 0.6, hi.z + 0.15), Color("cfd3d8"), 0, 0.1)
	k("plastic").box(Vector3(m.x - 0.3, hi.y - 0.1, m.z - 0.6), Vector3(m.x + 0.3, hi.y + 0.2, m.z + 0.2), Color("d32f2f"), 0, 0.08)
	k("metal").box(Vector3(lo.x - 0.08, lo.y + 0.25, lo.z + 0.1), Vector3(lo.x + 0.1, lo.y + 0.75, lo.z + 1.3), Color("8a8f96"))
## the tape pulled out of its case from a to b: a thin yellow strip, cupped, its marks on it, the hook at b
func tape(a: Vector3, b: Vector3) -> void:
	if not live(): return
	var d := (b - a); var L := d.length(); var t := d / L; var s := t.cross(Vector3.UP).normalized(); var u := s.cross(t)
	var rows := []; var uvs := []
	for r in 2:
		var p := a if r == 0 else b; var row := PackedVector3Array(); var ur := PackedVector2Array()
		for c in 5:
			var f := c / 4.0 - 0.5; row.push_back(p + s * f * 0.5 + u * (0.04 * (4.0 * f * f) - 0.02)); ur.push_back(Vector2(L * r / 10.0, f + 0.5))
		rows.push_back(row); uvs.push_back(ur)
	k("ticks").grid(rows, Color("f2c616"), uvs, true)
	k("metal").box(b - s * 0.3 - t * 0.12 + Vector3(0, -0.05, 0), b + s * 0.3 + Vector3(0, 0.05, 0), Color("8a8f96"))
	k("metal").box(b - s * 0.3 - Vector3(0, 0.5, 0), b + s * 0.3 + t * 0.1, Color("8a8f96"))
## a lace stretched from a to b, tied at each end
func lace(a: Vector3, b: Vector3, c: Color) -> void:
	if not live(): return
	var path := PackedVector3Array()
	for i in 13:
		var f := i / 12.0; var tw := Vector3(0, sin(f * 31.0) * 0.03, cos(f * 27.0) * 0.03)
		path.push_back(a.lerp(b, f) + tw)
	k("cloth").tube(path, 0.13, c, 6)
	for p in [a, b]: k("cloth").ball(p, Vector3(0.32, 0.26, 0.32), c.darkened(0.08), 8, 5)
	k("plastic").tube(PackedVector3Array([b, b + (b - a).normalized() * 0.9 + Vector3(0, -0.5, 0)]), 0.15, Color("e8e2d6"), 6, true)
## a toy sniper rifle lying on its bipod, its muzzle at 'muzzle', its butt at 'back' (made 3.6 long, scaled to fit)
func sniper(muzzle: Vector3, back: Vector3) -> void:
	if not live(): return
	var d := (back - muzzle).normalized(); var L := 3.6; var sc := muzzle.distance_to(back) / L
	xf = Transform3D(Basis.looking_at(-d, Vector3.UP).scaled(Vector3(sc, sc, sc)), muzzle)   # (local +z: from the muzzle toward the butt)
	var kw := k("wood"); var kp := k("plastic"); var blk := Color("1f1f22")
	kw.box(Vector3(-0.17, 0.35, L * 0.42), Vector3(0.17, 0.72, L), Color("a5652e"), 2, 0.08)
	kw.box(Vector3(-0.17, 0.12, L * 0.8), Vector3(0.17, 0.72, L), Color("a5652e"), 2, 0.08)
	kw.box(Vector3(-0.16, 0.38, L * 0.22), Vector3(0.16, 0.66, L * 0.45), Color("8e5426"), 2, 0.07)
	kp.box(Vector3(-0.07, 0.62, 0.0), Vector3(0.07, 0.72, L * 0.45), blk, 2, 0.02)
	kp.box(Vector3(-0.1, 0.6, -0.12), Vector3(0.1, 0.76, 0.05), Color("f07a1a"), 2, 0.03)
	kp.box(Vector3(-0.12, 0.66, L * 0.42), Vector3(0.12, 0.82, L * 0.62), Color("2b2b2e"), 2, 0.03)
	kp.tube(PackedVector3Array([Vector3(0, 1.0, L * 0.34), Vector3(0, 1.0, L * 0.38), Vector3(0, 1.0, L * 0.4), Vector3(0, 1.0, L * 0.6), Vector3(0, 1.0, L * 0.62), Vector3(0, 1.0, L * 0.67)]), PackedFloat32Array([0.21, 0.21, 0.16, 0.16, 0.19, 0.19]), blk, 12, true)
	for z in [L * 0.45, L * 0.56]: kp.box(Vector3(-0.06, 0.8, z - 0.06), Vector3(0.06, 0.86, z + 0.06), blk)
	for s in [-1.0, 1.0]: kp.tube(PackedVector3Array([Vector3(s * 0.06, 0.62, L * 0.08), Vector3(s * 0.45, 0.0, L * 0.02)]), 0.04, Color("2b2b2e"), 5)
	kp.tube(PackedVector3Array([Vector3(0, 0.38, L * 0.5), Vector3(0, 0.25, L * 0.53), Vector3(0, 0.36, L * 0.58)]), 0.03, Color("2b2b2e"), 4)
	xf = Transform3D.IDENTITY
## a pair of toy binoculars lying at 'at', turned 'yaw'
func binoculars(at: Vector3, yaw: float) -> void:
	if not live(): return
	for s in [-1.0, 1.0]:
		xf = Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, PI / 2.0), at + Basis(Vector3.UP, yaw) * Vector3(s * 0.36, 0.3, 0))
		k("plastic").cyl(Vector3(0, -0.5, 0), 0.3, 0.3, 1.0, Color("2f3b26"), 12, true, true)
		k("plastic").cyl(Vector3(0, 0.45, 0), 0.33, 0.33, 0.12, Color("1f1f22"), 12, true, false)
	xf = Transform3D(Basis(Vector3.UP, yaw), at); k("plastic").box(Vector3(-0.1, 0.2, -0.25), Vector3(0.1, 0.42, 0.25), Color("1f1f22")); xf = Transform3D.IDENTITY

# ---------------- south: the rug, the toy bins, what lies about ----------------
## the play rug (R: its edge, as ToyRoom.RUG): its picture over its top, its middle a little higher, its edges bound
func rug(R: Array) -> void:
	if not live(): return
	var xs := [float(R[0]), float(R[0]) + 3.0, float(R[2]) - 3.0, float(R[2])]; var zs := [float(R[1]), float(R[1]) + 2.0, float(R[3]) - 2.0, float(R[3])]
	var W := float(R[2]) - float(R[0]); var D := float(R[3]) - float(R[1])
	var rows := []; var uvs := []
	for j in 4:   # (rows along z, each along x: it looks up)
		var row := PackedVector3Array(); var ur := PackedVector2Array()
		for i in 4:
			var y := 0.1 if (i == 1 or i == 2) and (j == 1 or j == 2) else 0.08
			row.push_back(Vector3(xs[i], y, zs[j])); ur.push_back(Vector2((xs[i] - float(R[0])) / W, (zs[j] - float(R[1])) / D))
		rows.push_back(row); uvs.push_back(ur)
	k("rug").grid(rows, Color(1, 1, 1), uvs)
	var bind := Color("2d5a2a"); var kc := k("cloth")
	var c4 := [Vector3(xs[0], 0, zs[0]), Vector3(xs[3], 0, zs[0]), Vector3(xs[3], 0, zs[3]), Vector3(xs[0], 0, zs[3])]
	for i in 4:
		var a: Vector3 = c4[i]; var b: Vector3 = c4[(i + 1) % 4]; var n := (b - a).normalized().cross(Vector3.UP)
		kc.quad(a, b, b + Vector3(0, 0.08, 0), a + Vector3(0, 0.08, 0), -n, bind)

## a toy bin (x0..x0+10 by z0..z1, 'h' high, walls 'w' thick): rounded plastic, a lip round its top, a hand hole in each
## end, a heap of toys in it to 'fill'
func bin(x0: float, z0: float, z1: float, h: float, w: float, c: Color, fill: float) -> void:
	if not live(): return
	var x1 := x0 + 10.0; var kp := k("plastic")
	kp.box(Vector3(x0, 0, z0), Vector3(x1, h - 0.4, z0 + w), c, 0, 0.25); kp.box(Vector3(x0, 0, z1 - w), Vector3(x1, h - 0.4, z1), c, 0, 0.25)
	kp.box(Vector3(x0, 0, z0 + w), Vector3(x0 + w, h - 0.4, z1 - w), c, 0, 0.25); kp.box(Vector3(x1 - w, 0, z0 + w), Vector3(x1, h - 0.4, z1 - w), c, 0, 0.25)
	var lc := c.lightened(0.08)
	kp.box(Vector3(x0 - 0.2, h - 0.5, z0 - 0.2), Vector3(x1 + 0.2, h, z0 + w), lc, 0, 0.2); kp.box(Vector3(x0 - 0.2, h - 0.5, z1 - w), Vector3(x1 + 0.2, h, z1 + 0.2), lc, 0, 0.2)
	kp.box(Vector3(x0 - 0.2, h - 0.5, z0 + w), Vector3(x0 + w, h, z1 - w), lc, 0, 0.2); kp.box(Vector3(x1 - w, h - 0.5, z0 + w), Vector3(x1 + 0.2, h, z1 - w), lc, 0, 0.2)
	for s in [-1.0, 1.0]:   # (the hand holes, dark ovals in the ends)
		var hx := (x0 - 0.01) if s < 0.0 else (x1 + 0.01); var zc := (z0 + z1) / 2.0; var pts := PackedVector2Array()
		for i in 16:
			var a := TAU * i / 16.0; var e := 1.6 + 0.4 * absf(cos(a))
			pts.push_back(Vector2(cos(a) * e, sin(a) * 0.55))
		xf = Transform3D(Basis(Vector3(0, 0, -s), Vector3.UP, Vector3(s, 0, 0)), Vector3(hx, h - 1.5, zc))
		k("paint").extrude(pts, 0.02, c.darkened(0.55), true, false, false)
	xf = Transform3D.IDENTITY
	k("paint").box(Vector3(x0 + w, fill - 1.2, z0 + w), Vector3(x1 - w, fill - 1.0, z1 - w), c.darkened(0.5), 0, 0.0, Vector2.ZERO, 63 ^ 4)
	var R := RandomNumberGenerator.new(); R.seed = int(absf(x0) * 13.0)
	for i in 11:   # a heap of toys: bricks and balls
		var p := Vector3(R.randf_range(x0 + w + 1.0, x1 - w - 1.0), fill - 0.9, R.randf_range(z0 + w + 1.0, z1 - w - 1.0))
		if i % 3 == 0: toy_ball(p + Vector3(0, 0.55, 0), R.randf_range(0.7, 1.0), 2, COVERS[R.randi() % COVERS.size()])
		else:
			var sx := R.randf_range(1.2, 2.4); var sz := R.randf_range(0.8, 1.6)
			brick(p - Vector3(sx / 2.0, 0, sz / 2.0), p + Vector3(sx / 2.0, R.randf_range(0.6, 1.2), sz / 2.0), BRICKS[i % 4], 0.8, true)
## a building block lying on the floor, lo to hi
func block(lo: Vector3, hi: Vector3, c: Color) -> void: brick(lo, hi, c, 1.0, true)
## a thumbtack lying point up at p: its coloured head, its pin
func tack(p: Vector3, c: Color) -> void:
	if not live(): return
	k("plastic").lathe(p, PackedVector2Array([Vector2(0.5, 0.0), Vector2(0.52, 0.06), Vector2(0.46, 0.13), Vector2(0.2, 0.17), Vector2(0.15, 0.3), Vector2(0.0, 0.32)]), c, 14)
	k("metal").lathe(p + Vector3(0, 0.3, 0), PackedVector2Array([Vector2(0.05, 0.0), Vector2(0.045, 0.5), Vector2(0.0, 0.6)]), Color("c9ced6"), 6)
# ---------------- the train ----------------
## the wooden track round the loop: a strip of pale wood with two grooves in it for the wheels, a square where it turns
func track(loop: Array) -> void:
	if not live(): return
	var hw := 1.3; var g0 := 0.6; var g1 := 1.2
	for i in loop.size():
		var a: Vector3 = loop[i]; var b: Vector3 = loop[(i + 1) % loop.size()]
		var along_x := absf(b.x - a.x) > absf(b.z - a.z); var lo := Vector3(minf(a.x, b.x), 0.0, minf(a.z, b.z)); var hi := Vector3(maxf(a.x, b.x), 0.0, maxf(a.z, b.z))
		if along_x: lo.x += hw; hi.x -= hw; lo.z -= hw; hi.z += hw
		else: lo.z += hw; hi.z -= hw; lo.x -= hw; hi.x += hw
		if (hi.x - lo.x) < 0.1 or (hi.z - lo.z) < 0.1: continue
		k("wood").box(Vector3(lo.x, 0.0, lo.z), Vector3(hi.x, 0.14, hi.z), Color("e3c08a"), 0 if along_x else 2, 0.04, Vector2.ZERO, 8)
		var m := Vector3((lo.x + hi.x) / 2.0, 0.0, (lo.z + hi.z) / 2.0)
		for s in [-1.0, 1.0]:
			var gl := lo; var gh := hi
			if along_x: gl.z = m.z + s * g0 if s > 0 else m.z - g1; gh.z = m.z + g1 if s > 0 else m.z - g0
			else: gl.x = m.x + g0 if s > 0 else m.x - g1; gh.x = m.x + g1 if s > 0 else m.x - g0
			k("paint").quad(Vector3(gl.x, 0.145, gl.z), Vector3(gh.x, 0.145, gl.z), Vector3(gh.x, 0.145, gh.z), Vector3(gl.x, 0.145, gh.z), Vector3.UP, Color("8a6238"))
	for p: Vector3 in loop:   # the corners: a square piece each
		k("wood").box(Vector3(p.x - hw, 0.0, p.z - hw), Vector3(p.x + hw, 0.16, p.z + hw), Color("d9b47e"), 0, 0.06, Vector2.ZERO, 8)
		k("paint").disc(Vector3(p.x, 0.165, p.z), 1.2, Color("8a6238"), 16, 0.6)

## the wooden train's cars (0: the engine, 1 and 2: flat wagons), each one mesh of a surface a material, made once: its
## front along +z, its foot at 0 (the wagons' deck at 0.45, where you ride; the engine 3.4 high)
static var _cars := {}
static func car(i: int) -> ArrayMesh:
	if _cars.has(i): return _cars[i]
	var A := RoomArt.new(); A.keep = true; A.region = "car"
	var red := Color("d8342c"); var blk := Color("2b2d42"); var yel := Color("f4c430")
	var body := Color("3d7dca") if i == 1 else Color("4caf6e")
	if i == 0:
		A.bx("wood", Vector3(-1.3, 0.2, -2.5), Vector3(1.3, 0.7, 2.5), blk, 2, 0.12)
		A.xf = Transform3D(Basis(Vector3.RIGHT, PI / 2.0), Vector3(0, 1.7, -0.7))   # (the boiler, lying along it)
		A.k("wood").cyl(Vector3.ZERO, 1.05, 1.05, 3.0, red, 18, true, true); A.k("paint").disc(Vector3(0, 3.01, 0), 0.75, Color("e8e2d6"), 18)
		A.xf = Transform3D.IDENTITY
		A.bx("wood", Vector3(-1.2, 0.7, -2.45), Vector3(1.2, 3.1, -0.8), red, 1, 0.12)
		A.bx("paint", Vector3(-1.21, 1.9, -2.2), Vector3(1.21, 2.7, -1.1), Color("f6efd8"), 0, 0.05)
		A.bx("wood", Vector3(-1.35, 3.1, -2.6), Vector3(1.35, 3.4, -0.65), yel, 0, 0.1)
		A.k("wood").lathe(Vector3(0, 2.6, 1.4), PackedVector2Array([Vector2(0.35, 0.0), Vector2(0.35, 0.6), Vector2(0.55, 0.8), Vector2(0.55, 1.0), Vector2(0.0, 1.02)]), blk, 14)
		A.k("wood").lathe(Vector3(0, 2.7, 0.2), PackedVector2Array([Vector2(0.4, 0.0), Vector2(0.38, 0.3), Vector2(0.0, 0.45)]), yel, 14)
		A.bx("wood", Vector3(-0.9, 0.25, 2.45), Vector3(0.9, 0.55, 2.9), yel, 0, 0.08)
	else:
		A.bx("wood", Vector3(-1.4, 0.15, -2.5), Vector3(1.4, 0.45, 2.5), body, 2, 0.1)
		for s in [-1.0, 1.0]: A.bx("wood", Vector3(s * 1.3 - 0.1, 0.45, -2.3), Vector3(s * 1.3 + 0.1, 1.15, 2.3), yel, 2, 0.06)
		A.bx("wood", Vector3(-0.9, 0.2, 2.45), Vector3(0.9, 0.4, 2.85), Color("6b4a2e"), 0, 0.05)
	for zc in ([-1.6, 0.0, 1.6] if i == 0 else [-1.5, 1.5]):   # wheels
		for s in [-1.0, 1.0]:
			A.xf = Transform3D(Basis(Vector3.BACK, -PI / 2.0 * s), Vector3(s * 1.25, 0.5, zc))   # (its face looking out)
			A.k("plastic").cyl(Vector3.ZERO, 0.5, 0.5, 0.22, red if i == 0 else Color("f4c430"), 16, true, false)
			A.k("plastic").cyl(Vector3(0, 0.22, 0), 0.18, 0.18, 0.06, blk, 10, true, false)
	A.xf = Transform3D.IDENTITY
	var m := ArrayMesh.new()
	for key: String in A.kits:
		var kit: RoomKit = A.kits[key]
		if kit.is_empty(): continue
		var arr := []; arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = kit.vs; arr[Mesh.ARRAY_NORMAL] = kit.ns; arr[Mesh.ARRAY_COLOR] = kit.cs; arr[Mesh.ARRAY_TEX_UV] = kit.uv; arr[Mesh.ARRAY_INDEX] = kit.idx
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); m.surface_set_material(m.get_surface_count() - 1, mat(key.substr(key.find("|") + 1)))
	_cars[i] = m; return m
