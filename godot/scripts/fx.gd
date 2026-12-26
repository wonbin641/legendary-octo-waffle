class_name Fx
extends Node3D
## Effects, as src/05_fx.js has them: tracers, the two particle pools (glow and smoke) that sparks, dust, smoke and fire
## are made of, explosions, debris, bullet holes; and the toy room's own bits (Godot only: water, foam taps, caps, bottle
## rockets' fire, smoke and peonies, the toy flamethrower's fire).

var _tracers: Array = []
var _lights: Array = []
var _tmat: StandardMaterial3D; var _tmat_s: Material   # (the tracers' material, and as Forward+ draws it: Gfx.see_through)
var _glow: Pool
var _smoke: Pool
var _gore: Pool = null   # stage 2's zombies hit: blood and bits (ZombieArt.gore), laid over as the smoke; and the motes of 피의 갈증 (sip); made the first time
var _dust: Pool = null   # what a rhino's feet throw up (RhinoArt, 1.98.0); made with the first rhino
var heads: HeadPop = null   # stage 2's heads bursting: the pieces and the splats (HeadPop, 1.102.0); made as a stage with zombies begins
var blood: Blood = null  # what an animal bleeds when it is hit (1.99.0); made with the first animal
var _dot_t: Texture2D
var _boom: OmniLight3D   # one light for every blast, moved to the newest (the browser game's boomLight)
var _boom_t := 0.0
const BOOM_COL := [1.0, 0.55, 0.2]

func _ready() -> void:
	_tmat = Gfx.unlit(World.lin(Color(1.0, 0.85, 0.6)), false); _tmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; _tmat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_tmat_s = Gfx.see_through(_tmat)
	var dot := _dot_tex(); _dot_t = dot
	_glow = Pool.new(900, true, dot); add_child(_glow.node)
	_smoke = Pool.new(260, false, dot); add_child(_smoke.node)
	_boom = OmniLight3D.new(); _boom.light_color = World.lin("ff8a3a"); _boom.omni_range = 16.0; _boom.light_energy = 0.0; _boom.visible = false; add_child(_boom)

# ---- the two particle pools (makeSystem): soft round specks that always face the camera; "glow" is added on top (sparks,
# fire, flashes), "smoke" is laid over (dust, smoke). A full pool gives the oldest place to the newest. Each pool is one mesh
# made again every frame from the specks in flight, so however many fly it costs one draw. (A MultiMesh changed in place
# does not always reach the screen on the web renderer; a mesh made afresh always does.) Sizes are widths in metres. ----
class Pool:
	var cap: int
	var mesh := ArrayMesh.new()
	var node := MeshInstance3D.new()
	var p: Array = []   # specks in flight: [life left, life, position, velocity, size at start, size at end, colour, gravity, drag]
	var cursor := 0
	var shown := 0
	var _vx := PackedVector3Array(); var _col := PackedColorArray(); var _uv := PackedVector2Array(); var _idx := PackedInt32Array()
	# the surface is made once at its full size; each frame only the specks' corners and colours go to it again (the specks
	# not in flight drawn at no size), not a new surface. Where the engine lays its buffers out other than expected (a corner
	# 12 bytes, a colour 4), it is made again each frame as before
	static var regions := true   # (false: made again each frame, as before: for the checks to compare)
	var whirl := false   # its specks are pictures of a puff, not round dots: each at an angle of its own (the rhino's dust, 1.98.0)
	var _whole := false; var _astride := 0; var _coff := 0; var _attr := PackedByteArray(); var _lit := 0

	func _init(n: int, add: bool, tex: Texture2D) -> void:
		cap = n
		var mat := StandardMaterial3D.new(); mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD if add else BaseMaterial3D.BLEND_MODE_MIX; mat.albedo_texture = tex
		mat.vertex_color_use_as_albedo = true; mat.vertex_color_is_srgb = true; mat.disable_fog = true
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED; mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		node.mesh = mesh; node.material_override = Gfx.see_through(mat); node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.custom_aabb = AABB(Vector3(-2000, -2000, -2000), Vector3(4000, 4000, 4000))   # never culled, as frustumCulled = false
		_vx.resize(n * 4); _col.resize(n * 4); _uv.resize(n * 4); _idx.resize(n * 6)
		for i in n:
			var o := i * 4
			_uv[o] = Vector2(0, 0); _uv[o + 1] = Vector2(1, 0); _uv[o + 2] = Vector2(1, 1); _uv[o + 3] = Vector2(0, 1)
			_idx[i * 6] = o; _idx[i * 6 + 1] = o + 1; _idx[i * 6 + 2] = o + 2; _idx[i * 6 + 3] = o; _idx[i * 6 + 4] = o + 2; _idx[i * 6 + 5] = o + 3
		if regions: _make_whole()

	func _make_whole() -> void:
		var nv := cap * 4; var arr := []; arr.resize(Mesh.ARRAY_MAX)
		var zv := PackedVector3Array(); zv.resize(nv); var zc := PackedColorArray(); zc.resize(nv)
		arr[Mesh.ARRAY_VERTEX] = zv; arr[Mesh.ARRAY_COLOR] = zc; arr[Mesh.ARRAY_TEX_UV] = _uv; arr[Mesh.ARRAY_INDEX] = _idx
		mesh.clear_surfaces(); mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		var fmt := mesh.surface_get_format(0)
		var vstride := RenderingServer.mesh_surface_get_format_vertex_stride(fmt, nv); _astride = RenderingServer.mesh_surface_get_format_attribute_stride(fmt, nv)
		_coff = RenderingServer.mesh_surface_get_format_offset(fmt, nv, Mesh.ARRAY_COLOR); var uoff := RenderingServer.mesh_surface_get_format_offset(fmt, nv, Mesh.ARRAY_TEX_UV)
		if vstride != 12 or _astride != 12 or not ((_coff == 0 and uoff == 4) or (_coff == 8 and uoff == 0)):
			mesh.clear_surfaces(); _whole = false; return
		_attr.resize(nv * _astride); _attr.fill(0)
		for v in nv: _attr.encode_float(v * _astride + uoff, _uv[v].x); _attr.encode_float(v * _astride + uoff + 4, _uv[v].y)
		_whole = true; _lit = 0

	func emit(at: Vector3, vel: Vector3, life: float, s0: float, s1: float, col: Color, grav: float, drag: float, raw := false, ang := 0.0) -> void:
		if not raw: col = Fx.shown(col)
		var s := [life, life, at, vel, s0, s1, col, grav, drag]
		if whirl: s.push_back(ang)
		if p.size() < cap: p.push_back(s)
		else: p[cursor] = s; cursor = (cursor + 1) % cap

	## move every speck (gravity, drag, a bounce off the floor), then lay them all out facing the camera (basis b)
	func step(dt: float, b: Basis) -> void:
		var i := 0; var n := 0; var rx := b.x * 0.5; var uy := b.y * 0.5
		while i < p.size():
			var s: Array = p[i]; s[0] -= dt
			if s[0] <= 0.0: p[i] = p[p.size() - 1]; p.pop_back(); continue
			var k: float = 1.0 - s[0] / s[1]
			var v: Vector3 = s[3]; v.y -= s[7] * dt; v *= exp(-s[8] * dt)
			var q: Vector3 = s[2] + v * dt
			var fy := 0.0 if Phys.PIT == null and Phys.land == null else Phys.floor_y(q.x, q.z)
			if q.y < fy + 0.02: q.y = fy + 0.02; v.y *= -0.35; v.x *= 0.6; v.z *= 0.6
			s[2] = q; s[3] = v
			var c: Color = s[6]; var z: float = lerpf(s[4], s[5], k); var r := rx * z; var u := uy * z; var o := n * 4
			if whirl:   # (turned its own way, and turning slowly as it hangs: one way or the other)
				var an: float = s[9] + (0.7 if s[9] > PI else -0.7) * k; z = lerpf(s[4], s[5], 1.0 - (1.0 - k) * (1.0 - k)); var ca := cos(an) * z; var sa := sin(an) * z; r = rx * ca + uy * sa; u = uy * ca - rx * sa
			_vx[o] = q - r - u; _vx[o + 1] = q + r - u; _vx[o + 2] = q + r + u; _vx[o + 3] = q - r + u
			var cc := Color(c.r, c.g, c.b, c.a * (1.0 - k * k)); _col[o] = cc; _col[o + 1] = cc; _col[o + 2] = cc; _col[o + 3] = cc
			if _whole:   # the colour as the engine stores a vertex colour: four bytes, each channel times 255 cut down to a whole number
				var c8 := int(clampf(cc.r * 255.0, 0.0, 255.0)) | (int(clampf(cc.g * 255.0, 0.0, 255.0)) << 8) | (int(clampf(cc.b * 255.0, 0.0, 255.0)) << 16) | (int(clampf(cc.a * 255.0, 0.0, 255.0)) << 24)
				var at := o * _astride + _coff
				_attr.encode_u32(at, c8); _attr.encode_u32(at + _astride, c8); _attr.encode_u32(at + 2 * _astride, c8); _attr.encode_u32(at + 3 * _astride, c8)
			n += 1; i += 1
		if _whole:
			var m := maxi(n, _lit)   # those in flight now, and those that were last frame (gone now: drawn at no size)
			for j in range(n * 4, m * 4): _vx[j] = Vector3.ZERO
			if m > 0:
				mesh.surface_update_vertex_region(0, 0, _vx.slice(0, m * 4).to_byte_array())
				mesh.surface_update_attribute_region(0, 0, _attr.slice(0, m * 4 * _astride))
			_lit = n
		elif n > 0 or shown > 0:
			mesh.clear_surfaces()
			if n > 0:
				var arr := []; arr.resize(Mesh.ARRAY_MAX)
				arr[Mesh.ARRAY_VERTEX] = _vx.slice(0, n * 4); arr[Mesh.ARRAY_COLOR] = _col.slice(0, n * 4); arr[Mesh.ARRAY_TEX_UV] = _uv.slice(0, n * 4); arr[Mesh.ARRAY_INDEX] = _idx.slice(0, n * 6)
				mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		shown = n

	func reset() -> void:
		p.clear(); cursor = 0; shown = 0
		if _whole:   # every corner back to nothing, the surface kept
			_vx.fill(Vector3.ZERO); mesh.surface_update_vertex_region(0, 0, _vx.to_byte_array()); _lit = 0
		else: mesh.clear_surfaces()

## the soft round speck: white, its edge fading out as smoothstep(0.5, 0.05, distance from the middle)
static func _dot_tex() -> ImageTexture:
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for y in 64:
		for x in 64: img.set_pixel(x, y, Color(1, 1, 1, smoothstep(0.5, 0.05, Vector2((x + 0.5) / 64.0 - 0.5, (y + 0.5) / 64.0 - 0.5).length())))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

## one speck of light (FX.glow.emit): where, how fast, how long, width at start and end, colour with alpha, gravity, drag
## the browser game's specks are drawn by a shader of its own that writes their colour straight to the screen, with no tone
## mapping: here every material is tone mapped, so a speck gets the colour that tone maps to the one asked for
## (stage 5's own bits keep theirs). Cached per colour, to 1/255 a channel (a speck's colour on the screen has 8 bits a channel
## anyway), so colours picked at random a speck at a time come to a few hundred, worked out once each (about 0.26 ms each);
## and the cache is let go of past SHOWN_MAX colours rather than growing for ever. The stage's exposure is set by World
static var exposure := 1.15
static var _shown := {}
const SHOWN_MAX := 2048
static func shown(c: Color) -> Color:
	var q := Vector3(roundf(c.r * 255.0), roundf(c.g * 255.0), roundf(c.b * 255.0))
	var k := Vector4(q.x, q.y, q.z, exposure)
	if not _shown.has(k):
		if _shown.size() >= SHOWN_MAX: _shown.clear()
		var t := Vector3(minf(q.x / 255.0, 0.97), minf(q.y / 255.0, 0.97), minf(q.z / 255.0, 0.97))   # tone mapping never quite reaches white
		var a := Gfx.vcol_of(Gfx.scene_for(t, exposure)); _shown[k] = Color(a.x, a.y, a.z)
	var r: Color = _shown[k]
	return Color(r.r, r.g, r.b, c.a)

func glow(at: Vector3, vel: Vector3, life: float, s0: float, s1: float, col: Color, grav := 0.0, drag := 0.0) -> void:
	_glow.emit(at, vel, life, s0, s1, col, grav, drag)

## health drawn out of one you hurt into you (피의 갈증, Hud._sips, 1.107.0): a few red motes from him to you, there the sooner the nearer,
## rising a little on the way; to where you will be then, going as you go now (run). Laid over as blood is, a glow round each:
## light alone, added to snow or a pale wall, does not show
const SIP_G := 5.0
func sip(from: Vector3, to: Vector3, run: Vector3, n: int) -> void:
	for i in n:
		var at := from + Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * 0.24; var T := clampf(from.distance_to(to) / 15.0, 0.16, 0.6) * randf_range(0.85, 1.2)
		var v := (to + run * T - at) / T + Vector3(0.0, SIP_G * T * 0.5, 0.0)
		gore(at, v, T, 0.2, 0.08, Color(0.86, 0.03, 0.07, 0.95), SIP_G, 0.0); glow(at, v, T, 0.34, 0.14, Color(1.0, 0.13, 0.18, 0.4), SIP_G)

## a speck of blood or a bit off a zombie (ZombieArt.gore, 1.84.0): its own pool, laid over, so the blood never crowds out the
## sparks and smoke (nor they it); nothing drawn from the game's random numbers here
func gore(at: Vector3, vel: Vector3, life: float, s0: float, s1: float, col: Color, grav := 9.8, drag := 0.6) -> void:
	if _gore == null: _gore = Pool.new(420, false, _dot_t); add_child(_gore.node)
	_gore.emit(at, vel, life, s0, s1, col, grav, drag)

## a puff of the dust a running rhino throws up (RhinoArt, 1.98.0), at an angle of its own (ang, 0 to a whole turn): its own
## pool, laid over, so it never crowds out the smoke; nothing drawn from the game's random numbers here
func dust(at: Vector3, vel: Vector3, life: float, s0: float, s1: float, col: Color, ang: float, grav := -0.25, drag := 2.2) -> void:
	dust_ready(); _dust.emit(at, vel, life, s0, s1, col, grav, drag, false, ang)

## the animals' blood (Blood), made once an animal is there
func blood_ready(en) -> Blood:
	if blood == null: blood = Blood.new(en, self); add_child(blood); blood.ready_made(); dust_ready()
	return blood

func dust_live() -> int:
	return _dust.p.size() if _dust != null else 0

## the dust's pool and its picture made (as a rhino is built, so not at the first footfall in a fight)
func dust_ready() -> void:
	if _dust == null: _dust = Pool.new(360, false, _puff_tex()); _dust.whirl = true; add_child(_dust.node)

## a puff of dust: soft lumps run together, its edge torn (64 pixels a side, as the dot's; the same one each time)
static func _puff_tex() -> ImageTexture:
	var nz := FastNoiseLite.new(); nz.seed = 1980; nz.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH; nz.frequency = 0.042; nz.fractal_octaves = 3
	var lumps := nz.get_image(64, 64, false, false, false); var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for y in 64:
		for x in 64:
			var n := lumps.get_pixel(x, y).r; var d := Vector2((x + 0.5) / 64.0 - 0.5, (y + 0.5) / 64.0 - 0.5).length()
			img.set_pixel(x, y, Color(1, 1, 1, smoothstep(0.5, 0.06, d + (0.5 - n) * 0.5 * smoothstep(0.02, 0.2, d)) * clampf(0.35 + 1.1 * n, 0.0, 1.0) * smoothstep(0.5, 0.42, d)))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

## the heads' pieces and splats made ready (1.102.0: as a stage with zombies is built, so not at the first one in a fight)
func heads_ready() -> HeadPop:
	if heads == null: heads = HeadPop.new(); heads.name = "Heads"; add_child(heads); heads.warm(self)
	return heads

## blood and bits in flight
func gore_live() -> int:
	return _gore.p.size() if _gore != null else 0

## specks in flight in both pools
func live() -> int:
	return _glow.p.size() + _smoke.p.size()

func tracer(from: Vector3, to: Vector3, thin := 1.0) -> void:   # (thin: through the elf's scope, which would show it as a beam, FarScope.thin)
	var l := from.distance_to(to)
	if l < 0.5: return
	var m := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(0.024 * thin, 0.024 * thin, l); m.mesh = b; m.material_override = _tmat_s
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.transparency = 0.1; add_child(m)
	m.look_at_from_position((from + to) / 2, to, Vector3.UP if absf((to - from).normalized().y) < 0.99 else Vector3.RIGHT)
	_tracers.push_back([m, 0.06, 0.06])

## FX.explode: sparks flung out (colour as [r, g, b]), a ball of fire, dark smoke, and a flash of light
func explode(at: Vector3, big := true, col: Array = BOOM_COL) -> void:
	var sc := Color(col[0], col[1], col[2], 1.0)
	for i in (70 if big else 40):
		var a := randf() * TAU; var e := randf_range(-0.4, 1.2); var s := randf_range(2.0, 11.0 if big else 8.0)
		_glow.emit(at, Vector3(cos(a) * cos(e) * s, sin(e) * s, sin(a) * cos(e) * s), randf_range(0.3, 0.8), randf_range(0.08, 0.2), 0.02, sc, 8.0, 1.8)
	for i in (14 if big else 8):
		_glow.emit(at + Vector3(randf_range(-0.3, 0.3), randf_range(-0.3, 0.3), randf_range(-0.3, 0.3)), Vector3(randf_range(-1, 1), randf_range(0, 1.5), randf_range(-1, 1)),
			randf_range(0.25, 0.45), 1.6 if big else 1.0, 3.2 if big else 2.0, Color(1, 0.6, 0.25, 0.55), 0.0, 2.0)
	puff(at, 16 if big else 9, 0.12, 1.4 if big else 0.9)
	_boom.position = at + Vector3(0, 0.5, 0); _boom.light_energy = 8.0 if big else 5.2; _boom.visible = true; _boom_t = 0.35

# the toy room's bits go into the same pools; their sizes are radii (a speck as wide as twice that)
func _bit(at: Vector3, color: Color, life: float, vel: Vector3, s0: float, s1: float, grav := 0.0, add := true, drag := 0.0) -> void:
	(_glow if add else _smoke).emit(at, vel, life, s0 * 2.0, s1 * 2.0, color, grav, drag, true)

## a streak from the muzzle to where the shot went: a foam dart, a jet of water, a band, a tack
func streak(from: Vector3, to: Vector3, color: Color, width: float, life: float) -> void:
	var l := from.distance_to(to)
	if l < 0.3: return
	var m := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(width, width, l); m.mesh = b
	var mat := StandardMaterial3D.new(); mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; mat.albedo_color = color; m.material_override = Gfx.see_through(mat)
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m)
	m.look_at_from_position((from + to) / 2, to, Vector3.UP if absf((to - from).normalized().y) < 0.99 else Vector3.RIGHT)
	_tracers.push_back([m, life, 0.0])

## water hitting something: drops fly up and fall
func splash(at: Vector3) -> void:
	for i in 5: _bit(at, Color(0.45, 0.72, 1.0, 0.8), 0.45, Vector3(randf_range(-2, 2), randf_range(1.5, 4), randf_range(-2, 2)), 0.07, 0.03, 12.0, false)

## a soft bounce where a foam dart or a tack lands
func tap(at: Vector3, color: Color) -> void:
	_bit(at, color, 0.18, Vector3.ZERO, 0.04, 0.16, 0.0, false)

## the thin white smoke of a cap going off
func smoke(at: Vector3) -> void:
	for i in 2: _bit(at, Color(0.95, 0.95, 0.95, 0.45), 0.7, Vector3(randf_range(-0.2, 0.2), randf_range(0.5, 0.9), randf_range(-0.2, 0.2)), 0.02, 0.11, 0.0, false)

## a spark off a burning fuse or a rocket's tail
func spark(at: Vector3) -> void:
	_bit(at, Color(1.0, randf_range(0.6, 0.9), 0.3, 1.0), 0.3, Vector3(randf_range(-1, 1), randf_range(-0.5, 1), randf_range(-1, 1)), 0.05, 0.01, 4.0)

## a bottle rocket going off: a pop of coloured stars
func firework(at: Vector3) -> void:
	var cols := [Color(1, 0.3, 0.35), Color(1, 0.85, 0.3), Color(0.4, 0.8, 1), Color(0.5, 1, 0.6), Color(1, 0.5, 0.9)]
	_bit(at, Color(1, 0.95, 0.8, 1), 0.2, Vector3.ZERO, 0.4, 2.6)
	for i in 26:
		var a := randf() * TAU; var e := randf_range(-0.6, 1.2); var sp := randf_range(5, 11)
		_bit(at, Color(cols[i % 5], 1.0), randf_range(0.6, 1.0), Vector3(cos(a) * cos(e), sin(e), sin(a) * cos(e)) * sp, 0.16, 0.03, 7.0)
	var l := OmniLight3D.new(); l.light_color = Color(1, 0.8, 0.6); l.light_energy = 6.0; l.omni_range = 14.0; l.position = at; add_child(l); _lights.push_back([l, 0.3])

## a coin used where you fell (Game.revive, 1.80.0): a pillar of light comes down on the place and spreads out over the floor.
## The owner asked for the effects to follow Dungeon & Fighter's revival (its look only: nothing of it is used here). Two
## rings run out over the floor, cyan and then gold, as far as the enemies are thrown (Game.CONT_PUSH, by their speed and
## drag); sparkles rise round you in a column; a white-blue light flashes over the place (k: 번쩍임 줄이기's share of it).
## The screen's half of it (the flash, the beam, the coin) is Ui's (revive_fx). [specks in all]
const REVIVE_R := 7.0
const REVIVE_COLS := [Color(0.45, 0.95, 1.0), Color(1.0, 0.82, 0.35), Color(1.0, 0.98, 0.92)]   # cyan, gold, white
var _rv_rng := RandomNumberGenerator.new()   # (the sparkles' own: a look, so it never moves the fight's random numbers, the skill's "cosmetic randomness uses a separate generator")
func revive_burst(at: Vector3, k := 1.0) -> int:
	var n := 0; var drag := 2.0
	for ring: Array in [[48, 0.7, 0.55, 0.16, 0], [32, 0.95, 0.42, 0.1, 1]]:   # [specks, life, width at first, at last, colour]
		var life: float = ring[1]; var v0 := REVIVE_R * drag / (1.0 - exp(-drag * life))   # (out to REVIVE_R by the end of its life)
		if int(ring[4]) == 1: v0 *= 0.62
		for i in int(ring[0]):
			var a := TAU * (i + 0.5 * int(ring[4])) / float(ring[0]); var d := Vector3(cos(a), 0.0, sin(a))
			_glow.emit(at + d * 0.45 + Vector3(0, 0.12 + 0.2 * int(ring[4]), 0), d * v0, life, ring[2], ring[3], REVIVE_COLS[ring[4]], 0.0, drag); n += 1
	var q := _rv_rng
	for i in 42:   # the column of sparkles round you, rising
		var a := TAU * i / 42.0 + q.randf() * 0.15; var r := q.randf_range(0.55, 1.5)
		_glow.emit(at + Vector3(cos(a) * r, q.randf_range(0.0, 2.0), sin(a) * r), Vector3(0.0, q.randf_range(2.2, 4.8), 0.0), q.randf_range(0.6, 1.1), q.randf_range(0.14, 0.24), 0.02, REVIVE_COLS[i % 3], -2.0, 0.6); n += 1
	var l := OmniLight3D.new(); l.light_color = Color(0.78, 0.95, 1.0); l.omni_range = 14.0; l.position = at + Vector3(0, 2.4, 0); add_child(l); _lights.push_back([l, 0.6, 7.0 * k, 0.6])
	return n

## a twinkle the slingshot's bouncy ball leaves where it went (Proj), as the moving picture's: a little light, a white middle
## in a glow of gold, orange, pink, teal or violet, that drifts, hangs and goes out (counted, for the checks). Bigger than a
## fleck the ball's size would leave, so it shows in the room's daylight
const TWINKLE_COLS := [Color(1, 0.82, 0.2), Color(1, 0.55, 0.15), Color(1, 0.25, 0.7), Color(0.1, 0.85, 0.95), Color(0.6, 0.3, 1)]
var twinkles := 0
func twinkle(at: Vector3) -> void:
	twinkles += 1; var c: Color = TWINKLE_COLS[randi() % TWINKLE_COLS.size()]; var life := randf_range(0.45, 0.8)
	var v := Vector3(randf_range(-0.4, 0.4), randf_range(-0.2, 0.5), randf_range(-0.4, 0.4))
	_bit(at, Color(c, 0.8), life, v, randf_range(0.04, 0.055), 0.008, 0.0, false, 1.5)   # its glow
	_bit(at, Color(1, 1, 1, 1.0), life, v, randf_range(0.014, 0.02), 0.004, 0.0, false, 1.5)   # its white middle

# ---- stage 5's bottle rocket (BottleArt, 1.45.0), as the moving picture's. In flight: a tongue of yellow fire out of its
# tail with a white-hot core and a glow at its mouth, sparks of orange fire spat back off it that fall, and thick white
# smoke left hanging behind it, billowing and spreading, lit from above (rocket_trail). Where it meets something it bursts
# into a peony (peony) about as wide as its blast: a white flash and a light, stars flung out every way, each a streak of
# gold with a coloured head that slows, droops, flickers and burns out, shedding gold glitter that falls and twinkles; and
# a cloud of grey smoke where it burst. The colours are laid over what is behind them (so they show in the room's
# daylight), the white-hot middles added onto it. Far off, the thin parts are drawn no thinner than a few pixels, so a
# burst across the room still reads. The trail's smoke is thinner seen along its length than across it, and right in
# front of you: from behind your own rocket you see through it. The smoke, the sparks and the stars with their glitter are
# moved and drawn by the screen itself (FxLayer), each written down once when it is let go; only the tongue of fire, there
# a frame at a time, is made here each frame ----
const TRAIL_STEP := 0.28       # a puff of smoke every this far along the flight
const PUFF_W := Vector2(1.0, 2.8)      # a puff's width as it is left, and as it has spread when it is gone
const PUFF_LIFE := Vector2(2.2, 3.2)
const PUFF_A := 0.75
const PUFFS_MAX := 360         # (the oldest gives way)
const PUFF_DRAG := 1.4         # the smoke slows by this, rising this much faster each second
const PUFF_RISE := 0.12
const SPARK_LIFE := Vector2(0.35, 0.75)
const SPARK_DRAG := 1.2        # the sparks slow by this, falling this much faster each second
const SPARK_GRAV := 6.0
const PEONY_STARS := 90
const PEONY_SPEED := 18.0      # the stars' speed at the burst; they slow (DRAG) to reach out about SPEED / DRAG: the blast's reach
const PEONY_DRAG := 2.5
const PEONY_GRAV := 2.6
const STAR_LIFE := Vector2(1.05, 1.4)
const STAR_TAIL := 0.42        # a star's streak: from where it was this long ago
const STAR_W := 0.14           # ...this wide; its head this wide
const STAR_HEAD := 0.44
const GLITTER_DT := 0.1        # every other star sheds a speck of glitter this often...
const GLITTER_LIFE := Vector2(0.5, 0.9)
const GLITTER_W := 0.11        # ...this wide
const GLITTER_N := 13          # (the most a star sheds: its longest life, its glitter's clock at its soonest)
const GLIT_DRAG := 1.5         # the glitter slows by this, falling this much faster each second
const GLIT_GRAV := 3.0
const END_LIFE := Vector2(0.5, 1.1)   # where a star burns out, a last crackle of four specks: how long they last
const TONGUE := Vector2(1.0, 1.5)     # the rocket's tongue of fire: how long (it flickers between), how wide
const TONGUE_W := 0.36
const PX := 0.0021             # (about a pixel's width a metre off: the thin parts are kept to a few of these)
const PEONY_COLS := [Color(1.0, 0.16, 0.14), Color(0.18, 0.95, 0.3), Color(0.25, 0.45, 1.0), Color(1.0, 0.78, 0.15), Color(1.0, 0.97, 0.9), Color(0.85, 0.3, 1.0)]
const STAR_GOLD := Color(1.0, 0.7, 0.25)
const FIRE_COL := Color(1.0, 0.72, 0.22)
var _tongues: Array = [] # the rockets' fire this frame: [the tail, along the flight]
var _burst_mix: MeshInstance3D = null; var _burst_add: MeshInstance3D = null   # (the fire, made each frame)
var peonies := 0         # (counted, for the checks)
var _clock := 0.0        # the effects' own clock, the layers' now: it runs with update(), so it stops when the game does
var _puff_l: FxLayer = null; var _spark_l: FxLayer = null; var _star_l: FxLayer = null; var _fire_l: FxLayer = null
var _stars: Array = []   # each star's place: [when it burst (the clock), its life, where it burst, its velocity then, its colour,
                         # its glitter's clock at first (-1: none), its seed, its number] (or null)
const PUFF_BLOCK := 90; const SPARK_BLOCK := 128
## the toy flamethrower's fire (1.47.0): balls of burning gas out of its burner, FIRE_PER a shot one after another, each
## burning TORCH_LIFE, slowing by TORCH_DRAG and rising faster each second by TORCH_RISE, swelling from TORCH_W.x wide to
## TORCH_W.y (for the whole reach: less where a wall stops it), most of it as it goes out (slowly at first: a narrow jet
## out of the burner that billows out at its end) and the rest as it burns (torch_w). Two blocks of FIRE_BLOCK (it is 20
## shots a second: some 70 alive)
const TORCH_LIFE := Vector2(0.75, 0.95)
const TORCH_DRAG := 2.2
const TORCH_RISE := 3.5
const TORCH_W := Vector2(0.05, 4.0)
const TORCH_GO := 0.8
const FIRE_PER := 4
const FIRE_BLOCK := 64
var torches := 0         # (counted, for the checks)
var torch_last := []     # the newest ball: [where from, its velocity, its life, how far it burns out, how wide at last, the way it was sent, how far it was sent] (for the checks)

## the layers, made at the first need (or warm)
func _layers() -> void:
	if _star_l != null: return
	_puff_l = FxLayer.new("puff", PUFF_BLOCK, 4, self, 0.0)       # (PUFFS_MAX in all)
	_spark_l = FxLayer.new("spark", SPARK_BLOCK, 6, self, 0.01)
	_star_l = FxLayer.new("star", PEONY_STARS, 4, self, 0.01)     # (a peony a block)
	_fire_l = FxLayer.new("fire", FIRE_BLOCK, 2, self, 0.02)      # (over the smoke; its own pictures, _fire_tex)
	_stars.resize(_star_l.cap)

## the layers made and drawn a moment with nothing in them as the toy room starts: their shaders are made ready then, not
## at the first rocket. The flying bottle rocket too (1.45.0): its mesh built now (it took 6 ms at the first launch) and
## drawn a few frames as a speck, unseen, so that its look is ready as well
var warm_rocket: MeshInstance3D = null; var _warm_n := 0
const WARM_FRAMES := 3
func warm() -> void:
	_layers()
	for l: FxLayer in [_puff_l, _spark_l, _star_l, _fire_l]: l.warm(_clock)
	if warm_rocket == null:
		warm_rocket = MeshInstance3D.new(); warm_rocket.scale = Vector3.ONE * 0.001; warm_rocket.extra_cull_margin = 16384.0
		warm_rocket.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(warm_rocket)
	warm_rocket.mesh = BottleArt.flying_mesh(); warm_rocket.material_override = BottleArt.mat(false)   # (made now if it is not yet: kept after)
	warm_rocket.visible = true; _warm_n = WARM_FRAMES

## things drawn for a stage's first frames too small to see: their shaders and meshes are made ready then, not when the first
## of them comes into sight (a rhino's: RhinoArt.warm, 1.98.0; a zebra's, 1.99.0)
var _unseen: Node3D = null; var _unseen_n := 0
func unseen(things: Array) -> void:   # (called more than once as a stage begins, 2-2's heads and its giant: all of them, 1.105.0)
	if _unseen_n < WARM_FRAMES: _drop_unseen()
	if _unseen == null: _unseen = Node3D.new(); add_child(_unseen); _unseen_n = WARM_FRAMES
	for m: Node3D in things: _unseen.add_child(m)
func _drop_unseen() -> void:
	if _unseen != null: _unseen.queue_free(); _unseen = null
	_unseen_n = 0

## what comes with a shot, a hit, a blast and not before, for Rehearsal: [a mesh, how it looks, (many at once: Rehearsal.many_of)]
func first() -> Array:
	var box := BoxMesh.new(); var see := StandardMaterial3D.new(); see.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; see.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var bar := ShaderMaterial.new(); bar.shader = HpBar.bar_shader()
	return [[box, _tmat_s], [QuadMesh.new(), bar], [Rehearsal.tri(Rehearsal.FLAT), _hole_mat()], [box, _stone()], [box, Gfx.see_through(see)]]

static func _c4(v: Vector3, w: float) -> Color:
	return Color(v.x, v.y, v.z, w)

## the rocket's tail has gone from from to to this frame, flying along rd
func rocket_trail(from: Vector3, to: Vector3, rd: Vector3) -> void:
	_layers()
	var n := clampi(ceili(from.distance_to(to) / TRAIL_STEP), 1, 8)
	for i in n:   # the smoke, hanging where it went, swelling and thinning
		_puff(from.lerp(to, (i + randf()) / n), Vector3(randf_range(-0.35, 0.35), randf_range(0.05, 0.4), randf_range(-0.35, 0.35)), PUFF_W.x * randf_range(0.75, 1.2),
			PUFF_W.y * randf_range(0.8, 1.15), randf_range(PUFF_LIFE.x, PUFF_LIFE.y), rd, PUFF_A, 1.0)
	_tongues.push_back([to, rd])   # its tongue of fire (drawn this frame)
	for j in n * 2:   # sparks spat back off it, falling: [where, when] [velocity, life]
		var life := randf_range(SPARK_LIFE.x, SPARK_LIFE.y)
		_spark_l.put(_spark_l.take(), [_c4(from.lerp(to, randf()), _clock), _c4(-rd * randf_range(2.0, 5.0) + Vector3(randf_range(-1.6, 1.6), randf_range(-0.8, 1.4), randf_range(-1.6, 1.6)), life)], _clock + life)

## a puff of smoke: [where, when] [velocity, life] [along the trail (none: zero), width at first] [width at last, turn,
## turning, how thick] [how grey (1: white), which picture (PUFF_KINDS), mirrored (-1) or not]
func _puff(at: Vector3, vel: Vector3, w0: float, w1: float, life: float, axis: Vector3, thick: float, grey: float, delay := 0.0) -> void:
	_layers()
	_puff_l.put(_puff_l.take(), [_c4(at, _clock + delay), _c4(vel, life), _c4(axis, w0), Color(w1, randf_range(-0.3, 0.3), randf_range(-0.15, 0.15), thick),
		Color(grey, randi() % PUFF_KINDS, 1.0 if randf() < 0.5 else -1.0, 0.0)], _clock + delay + life)

## a ball of the toy flamethrower's fire, thrown from from along dir to burn out about reach off (delay: let go that much
## later, so that a shot's balls come one after another): [where, when] [velocity, life] [width at first, at last, turn,
## turning] [which picture (FIRE_KINDS), mirrored (-1) or not]. With smoke: a little dark smoke left where it burns out,
## and an ember flying up out of it
func torch_flame(from: Vector3, dir: Vector3, reach: float, delay := 0.0, smoke := false) -> void:
	_layers(); torches += 1
	var life := randf_range(TORCH_LIFE.x, TORCH_LIFE.y); var e := (1.0 - exp(-TORCH_DRAG * life)) / TORCH_DRAG
	var v := dir * (reach / e) * randf_range(0.92, 1.04) + Vector3(randf_range(-0.4, 0.4), randf_range(-0.2, 0.5), randf_range(-0.4, 0.4))
	var born := _clock + delay; var w1 := TORCH_W.y * clampf(reach / 12.0, 0.4, 1.0) * randf_range(0.85, 1.1)
	_fire_l.put(_fire_l.take(), [_c4(from, born), _c4(v, life), Color(TORCH_W.x, w1, randf() * TAU, randf_range(-3.0, 3.0)), Color(randi() % FIRE_KINDS, 1.0 if randf() < 0.5 else -1.0, 0.0, 0.0)], born + life)
	torch_last = [from, v, life, v.length() * e, w1, dir, reach]
	if smoke:   # (where it is three quarters burnt, as the shader has it: slowed, risen)
		var t := life * 0.75; var et := (1.0 - exp(-TORCH_DRAG * t)) / TORCH_DRAG; var at := from + v * et + Vector3(0.0, TORCH_RISE * (t - et) / TORCH_DRAG, 0.0)
		var vt := v * exp(-TORCH_DRAG * t) + Vector3(0.0, TORCH_RISE * (1.0 - exp(-TORCH_DRAG * t)) / TORCH_DRAG, 0.0); var wt := torch_w(TORCH_W.x, w1, life, t)
		_puff(at + Vector3(0.0, wt * 0.3, 0.0), vt * 0.3 + Vector3(randf_range(-0.2, 0.2), randf_range(0.5, 0.9), randf_range(-0.2, 0.2)), wt * 0.6, wt * 1.6, randf_range(1.4, 2.0), Vector3.ZERO, 0.22, 0.4, delay + t)
		var el := randf_range(SPARK_LIFE.x, SPARK_LIFE.y)
		_spark_l.put(_spark_l.take(), [_c4(at + Vector3(randf_range(-0.3, 0.3), randf_range(0.0, 0.4), randf_range(-0.3, 0.3)), born + t), _c4(vt * 0.2 + Vector3(randf_range(-1.2, 1.2), randf_range(2.0, 4.0), randf_range(-1.2, 1.2)), el)], born + t + el)
## how wide a ball of fire is t seconds into its life (as the shader has it): from w0 to w1, TORCH_GO of it by how far
## it has gone of its way (about as it goes, a little more at its end: seen from behind, a cone that opens out), the rest
## by how long it has burnt (most of it at the last, where it rolls up)
static func torch_w(w0: float, w1: float, life: float, t: float) -> float:
	var s := clampf((1.0 - exp(-TORCH_DRAG * t)) / maxf(1.0 - exp(-TORCH_DRAG * life), 1e-6), 0.0, 1.0); var k := clampf(t / life, 0.0, 1.0)
	return lerpf(w0, w1, clampf(TORCH_GO * (0.8 * s + 0.2 * s * s) + (1.0 - TORCH_GO) * pow(k, 1.5), 0.0, 1.0))
func fires() -> int:
	return _fire_l.alive(_clock) if _fire_l != null else 0

## the burst at at
func peony(at: Vector3) -> void:
	_layers(); peonies += 1
	_bit(at, Color(1.0, 0.97, 0.88, 1.0), 0.16, Vector3.ZERO, 0.5, 3.0)   # the flash
	_bit(at, Color(1.0, 0.75, 0.4, 0.6), 0.4, Vector3.ZERO, 1.2, 2.4)
	var l := OmniLight3D.new(); l.light_color = Color(1.0, 0.86, 0.66); l.light_energy = 7.0; l.omni_range = 20.0; l.position = at; add_child(l); _lights.push_back([l, 0.7, 7.0, 0.7])
	var c0 := randi() % PEONY_COLS.size()
	for i in PEONY_STARS:   # out every way, evenly (a spiral over the sphere), each a little off its line: [where, when] [velocity, life] [colour, glitter's clock] [seed, number]
		var y := 1.0 - 2.0 * (i + 0.5) / PEONY_STARS; var r := sqrt(1.0 - y * y); var ph := i * 2.39996
		var dir := (Vector3(cos(ph) * r, y, sin(ph) * r) + Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * 0.08).normalized()
		var life := randf_range(STAR_LIFE.x, STAR_LIFE.y); var vel := dir * PEONY_SPEED * randf_range(0.88, 1.08); var col: Color = PEONY_COLS[(c0 + i) % PEONY_COLS.size()]
		var gc := randf_range(0.1, 0.2) if i % 2 == 0 else -1.0; var sd := randf(); var s := _star_l.take()
		_stars[s] = [_clock, life, at, vel, col, gc, sd, i]
		_star_l.put(s, [_c4(at, _clock), _c4(vel, life), Color(col.r, col.g, col.b, gc), Color(sd, i, 0.0, 0.0)], _clock + life + END_LIFE.y)
	for i in 8:   # its smoke, grey
		_puff(at + Vector3(randf_range(-0.5, 0.5), randf_range(-0.5, 0.5), randf_range(-0.5, 0.5)), Vector3(randf_range(-0.6, 0.6), randf_range(0.1, 0.5), randf_range(-0.6, 0.6)),
			randf_range(1.0, 1.6), randf_range(3.0, 4.2), randf_range(1.8, 2.8), Vector3.ZERO, 0.34, 0.78)

## the peony's stars in flight; its glitter falling (each star's specks worked out as the screen works them out: born every
## GLITTER_DT from its clock while it burns, four where it burns out, each lasting as its seed says); the smoke hanging; the
## sparks off the rockets
func stars() -> int:
	var n := 0
	for s in _stars:
		if s != null and _clock - float(s[0]) < float(s[1]): n += 1
	return n
func glitter() -> int:
	var n := 0
	for s in _stars:
		if s == null: continue
		var a: float = _clock - float(s[0]); var life: float = s[1]; var gc: float = s[5]; var sd: float = s[6]
		if gc >= 0.0:
			for j in GLITTER_N:
				var tb := gc + GLITTER_DT * j
				if tb >= life or tb > a: break
				if a - tb < GLITTER_LIFE.x + (GLITTER_LIFE.y - GLITTER_LIFE.x) * fposmod(sd + j * 0.618034, 1.0): n += 1
		if a >= life:
			for j in 4:
				if a - life < END_LIFE.x + (END_LIFE.y - END_LIFE.x) * fposmod(sd * 1.37 + j * 0.7548777 + 0.31, 1.0): n += 1
	return n
func puffs() -> int:
	return _puff_l.alive(_clock) if _puff_l != null else 0
func trail_sparks() -> int:
	return _spark_l.alive(_clock) if _spark_l != null else 0
## the stars in flight, each [its age, life, where it burst, its velocity then, its colour, its glitter's clock]
func live_stars() -> Array:
	var r := []
	for s in _stars:
		if s != null and _clock - float(s[0]) < float(s[1]): r.push_back([_clock - float(s[0]), s[1], s[2], s[3], s[4], s[5]])
	return r
## [something laid over drawn, something added drawn]: the rockets' fire and the layers
func burst_shown() -> Array:
	var r := [_burst_mix != null and _burst_mix.visible, _burst_add != null and _burst_add.visible]
	for l in [_puff_l, _spark_l, _star_l, _fire_l]:
		if l != null: var sh: Array = (l as FxLayer).shown(); r = [r[0] or sh[0], r[1] or sh[1]]
	return r

## where a star is a seconds after the burst (slowing by its drag, drooping)
static func _star_at(s: Array, a: float) -> Vector3:
	var e := (1.0 - exp(-PEONY_DRAG * a)) / PEONY_DRAG
	return (s[2] as Vector3) + (s[3] as Vector3) * e - Vector3(0.0, PEONY_GRAV * (a - e) / PEONY_DRAG, 0.0)

## the picture they are drawn with (the layers and the fire), in parts across: a soft line brightest at its head (the top), a round speck, and
## PUFF_KINDS puffs of smoke, each a few soft lumps run together, grainy, lit from above (darker under the smoke over it)
static var _burst_tex: ImageTexture = null
const PUFF_KINDS := 4
static func _bursts_tex() -> ImageTexture:
	if _burst_tex == null:
		var img := Image.create(64 * (1 + PUFF_KINDS), 64, false, Image.FORMAT_RGBA8)
		for y in 64:
			var v := 1.0 - (y + 0.5) / 64.0
			for x in 32: var u := (x + 0.5) / 32.0; img.set_pixel(x, y, Color(1, 1, 1, pow(1.0 - absf(2.0 * u - 1.0), 1.2) * (0.2 + 0.8 * pow(v, 1.3))))
			for x in 32: var d := Vector2((x + 0.5) / 32.0 - 0.5, (y + 0.5) / 64.0 - 0.5).length(); img.set_pixel(32 + x, y, Color(1, 1, 1, smoothstep(0.5, 0.15, d)))
		var fn := FastNoiseLite.new(); fn.seed = 1451; fn.frequency = 0.08; fn.fractal_octaves = 3
		var grain := fn.get_image(64 * PUFF_KINDS, 64)
		var r := RandomNumberGenerator.new(); r.seed = 1451
		for p in PUFF_KINDS:
			var dens := PackedFloat32Array(); dens.resize(64 * 64)
			for i in 7:   # its lumps: one in the middle, the rest about it (a little wider than high), each adding its soft round
				var a := r.randf() * TAU; var o := r.randf_range(0.06, 0.17) if i > 0 else 0.0; var rr := r.randf_range(0.15, 0.22) if i > 0 else 0.24
				var cx := (0.5 + cos(a) * o) * 64.0; var cy := (0.53 + sin(a) * o * 0.75) * 64.0; var R := rr * 64.0
				for y in range(maxi(0, int(cy - R)), mini(64, int(cy + R) + 1)):
					for x in range(maxi(0, int(cx - R)), mini(64, int(cx + R) + 1)):
						var k := 1.0 - (Vector2(x + 0.5 - cx, y + 0.5 - cy).length_squared()) / (R * R)
						if k > 0.0: dens[y * 64 + x] += k * k
			for y in 64:
				for x in 64:
					var g := grain.get_pixel(p * 64 + x, y).r; var d := dens[y * 64 + x] * (0.5 + g)
					var over := dens[maxi(0, y - 7) * 64 + mini(63, x + 2)]   # (the smoke above it, towards the light)
					var sh := 1.0 - 0.28 * clampf(over * 0.8, 0.0, 1.0) + 0.08 * (g - 0.5)
					var edge := smoothstep(0.5, 0.4, Vector2((x + 0.5) / 64.0 - 0.5, (y + 0.5) / 64.0 - 0.5).length())
					img.set_pixel(64 * (p + 1) + x, y, Color(sh, sh, minf(1.0, sh + 0.03 * (1.0 - sh)), (1.0 - exp(-1.8 * d)) * edge))
		_burst_tex = ImageTexture.create_from_image(img)
	return _burst_tex

## the fire's pictures (1.47.0), FIRE_PX square each, across: a soft round glow, then FIRE_KINDS balls of burning gas,
## each lumps run together and torn at its edge (as the film's fire rolls); its heat in red (the white heart 1, its edge
## 0: FxLayer colours it so), how thick in alpha
static var _fire_t: ImageTexture = null
const FIRE_KINDS := 4
const FIRE_PX := 96
static func _fire_tex() -> ImageTexture:
	if _fire_t == null:
		var n := FIRE_PX; var img := Image.create(n * (1 + FIRE_KINDS), n, false, Image.FORMAT_RGBA8)
		for y in n:
			for x in n: var d := Vector2((x + 0.5) / n - 0.5, (y + 0.5) / n - 0.5).length(); img.set_pixel(x, y, Color(1, 1, 1, pow(smoothstep(0.5, 0.0, d), 1.6)))
		var fn := FastNoiseLite.new(); fn.seed = 1471; fn.frequency = 0.045; fn.fractal_octaves = 4
		var grain := fn.get_image(n * FIRE_KINDS, n); var warp := FastNoiseLite.new(); warp.seed = 1473; warp.frequency = 0.03; warp.fractal_octaves = 2
		var r := RandomNumberGenerator.new(); r.seed = 1471
		for p in FIRE_KINDS:
			var lumps: Array = []   # [middle x, y, radius]: one in the middle, the rest about it, a little more above (it rises)
			for i in 9:
				var a := r.randf() * TAU; var o := r.randf_range(0.07, 0.2) if i > 0 else 0.0
				lumps.push_back(Vector3(0.5 + cos(a) * o, 0.5 + sin(a) * o * 0.85 - (0.03 if sin(a) < 0.0 else 0.0), r.randf_range(0.12, 0.2) if i > 0 else 0.24))
			for y in n:
				for x in n:
					var wx := warp.get_noise_2d(p * 211.0 + x, y) * 0.07; var wy := warp.get_noise_2d(p * 211.0 + x + 97.0, y + 51.0) * 0.07
					var q := Vector2((x + 0.5) / n + wx, (y + 0.5) / n + wy); var dens := 0.0
					for l: Vector3 in lumps:
						var k := 1.0 - (q - Vector2(l.x, l.y)).length_squared() / (l.z * l.z)
						if k > 0.0: dens += k * k
					var g := grain.get_pixel(p * n + x, y).r
					var edge := smoothstep(0.5, 0.38, Vector2((x + 0.5) / n - 0.5, (y + 0.5) / n - 0.5).length())
					var heat := smoothstep(0.25, 1.3, dens * (0.6 + 0.8 * g))
					img.set_pixel(n * (p + 1) + x, y, Color(heat, heat, heat, (1.0 - exp(-2.6 * dens * (0.55 + 0.9 * g))) * edge))
		_fire_t = ImageTexture.create_from_image(img)
	return _fire_t

static func _burst_mat(add: bool) -> Material:
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_texture = _bursts_tex(); m.vertex_color_use_as_albedo = true; m.vertex_color_is_srgb = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.disable_fog = true; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	if add: m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	return Gfx.see_through(m)

# the fire's two meshes' corners, colours and picture places as they are made each frame (kept from frame to frame, and grown
# as needed: written in place), and how many quads each has this frame
var _mv := PackedVector3Array(); var _mc := PackedColorArray(); var _mu := PackedVector2Array()
var _av := PackedVector3Array(); var _ac := PackedColorArray(); var _au := PackedVector2Array()
var _bn := [0, 0]
var _eye := Vector3.ZERO; var _bx := Vector3.RIGHT; var _by := Vector3.UP
const _PART_W := 1.0 / (1 + PUFF_KINDS)   # (the picture's parts, across: line, speck (half as wide each), the puffs)
func _quad(m: int, p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, c0: Color, c1: Color, part: int, v0 := 1.0, v1 := 0.0) -> void:
	var o: int = _bn[m] * 4; var u0 := _PART_W * (part * 0.5 if part < 2 else part - 1.0); var u1 := u0 + _PART_W * (0.5 if part < 2 else 1.0)
	if m == 0:
		if o + 4 > _mv.size(): var nn: int = maxi(256, _mv.size() * 2); _mv.resize(nn); _mc.resize(nn); _mu.resize(nn)
		_mv[o] = p0; _mv[o + 1] = p1; _mv[o + 2] = p2; _mv[o + 3] = p3; _mc[o] = c0; _mc[o + 1] = c0; _mc[o + 2] = c1; _mc[o + 3] = c1
		_mu[o] = Vector2(u0, v0); _mu[o + 1] = Vector2(u1, v0); _mu[o + 2] = Vector2(u1, v1); _mu[o + 3] = Vector2(u0, v1)
	else:
		if o + 4 > _av.size(): var nn: int = maxi(256, _av.size() * 2); _av.resize(nn); _ac.resize(nn); _au.resize(nn)
		_av[o] = p0; _av[o + 1] = p1; _av[o + 2] = p2; _av[o + 3] = p3; _ac[o] = c0; _ac[o + 1] = c0; _ac[o + 2] = c1; _ac[o + 3] = c1
		_au[o] = Vector2(u0, v0); _au[o + 1] = Vector2(u1, v0); _au[o + 2] = Vector2(u1, v1); _au[o + 3] = Vector2(u0, v1)
	_bn[m] += 1
## a strip from a to b (its head), w wide, turned to face you
func _strip(m: int, a: Vector3, b: Vector3, w: float, ca: Color, cb: Color) -> void:
	var along := b - a; var side := along.cross(_eye - b)
	side = (side.normalized() if side.length_squared() > 1e-12 else _bx) * (w * 0.5)
	var tip := b + (along.normalized() * (w * 0.5) if along.length_squared() > 1e-12 else Vector3.ZERO)
	_quad(m, a - side, a + side, tip + side, tip - side, ca, cb, 0)
## a beam from a to b, as bright all along (the line's bright end), wa wide at a and wb at b, turned to face you
func _beam(m: int, a: Vector3, b: Vector3, wa: float, wb: float, ca: Color, cb: Color) -> void:
	var along := b - a; var sa := along.cross(_eye - a); var sb := along.cross(_eye - b)
	sa = (sa.normalized() if sa.length_squared() > 1e-12 else _bx) * (wa * 0.5); sb = (sb.normalized() if sb.length_squared() > 1e-12 else _bx) * (wb * 0.5)
	_quad(m, a - sa, a + sa, b + sb, b - sb, ca, cb, 0, 0.03, 0.03)   # (just in from the picture's edge, not blurred into its far end)
## a round speck at p, w wide, facing you
func _dot(m: int, p: Vector3, w: float, c: Color) -> void:
	var hx := _bx * (w * 0.5); var hy := _by * (w * 0.5)
	_quad(m, p - hx - hy, p + hx - hy, p + hx + hy, p - hx + hy, c, c, 1)
## how wide n pixels are at p, about
func _px(p: Vector3, n: float) -> float:
	return _eye.distance_to(p) * PX * n / glass
var glass := 1.0   # by how much the elf's scope magnifies while you look through it (1.101.0, FarScope)

static var _bidx := PackedInt32Array()
func _show_bursts(mi: MeshInstance3D, m: int) -> void:
	var am := mi.mesh as ArrayMesh; am.clear_surfaces(); var n: int = _bn[m]
	mi.visible = n > 0
	if n == 0: return
	if _bidx.size() < n * 6:
		var k := _bidx.size() / 6; _bidx.resize(n * 6)
		for q in range(k, n): var v := q * 4; var b := q * 6; _bidx[b] = v; _bidx[b + 1] = v + 1; _bidx[b + 2] = v + 2; _bidx[b + 3] = v; _bidx[b + 4] = v + 2; _bidx[b + 5] = v + 3
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = (_mv if m == 0 else _av).slice(0, n * 4); arr[Mesh.ARRAY_COLOR] = (_mc if m == 0 else _ac).slice(0, n * 4)
	arr[Mesh.ARRAY_TEX_UV] = (_mu if m == 0 else _au).slice(0, n * 4); arr[Mesh.ARRAY_INDEX] = _bidx.slice(0, n * 6)
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)

## the rockets' fire this frame, made here; the layers drawn as they are now
func _step_bursts(_dt: float, cam: Camera3D) -> void:
	if _burst_mix == null:
		for k in 2:
			var mi := MeshInstance3D.new(); mi.mesh = ArrayMesh.new(); mi.material_override = _burst_mat(k == 1); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.custom_aabb = AABB(Vector3(-2000, -2000, -2000), Vector3(4000, 4000, 4000)); mi.sorting_offset = 0.01 * (k + 1); add_child(mi)   # (over the smoke, as the layers)
			if k == 0: _burst_mix = mi
			else: _burst_add = mi
	_eye = cam.global_position if cam != null else Vector3.ZERO; _bx = cam.global_basis.x if cam != null else Vector3.RIGHT; _by = cam.global_basis.y if cam != null else Vector3.UP
	_bn = [0, 0]
	for t: Array in _tongues:   # the rockets' fire: yellow, its white-hot core, flickering; the glow at its mouth
		var tail: Vector3 = t[0]; var rd: Vector3 = t[1]; var ln := randf_range(TONGUE.x, TONGUE.y)
		_strip(0, tail - rd * ln, tail, maxf(TONGUE_W, _px(tail, 4.0)), Color(1.0, 0.4, 0.08, 0.0), Color(FIRE_COL, 0.95))
		_strip(1, tail - rd * ln * 0.55, tail, maxf(TONGUE_W * 0.45, _px(tail, 2.0)), Color(1.0, 0.9, 0.6, 0.0), Color(1.0, 0.98, 0.9, 1.0))
		_dot(0, tail, maxf(0.5, _px(tail, 10.0)), Color(1.0, 0.62, 0.2, 0.85)); _dot(1, tail, maxf(0.24, _px(tail, 5.0)), Color(1.0, 0.95, 0.8, 1.0))
	_tongues.clear()
	_cam_xf = cam.global_transform if cam != null else Transform3D.IDENTITY
	_draw_bolts(_dt)
	_show_bursts(_burst_mix, 0); _show_bursts(_burst_add, 1)
	for l in [_puff_l, _spark_l, _star_l, _fire_l]:
		if l != null: (l as FxLayer).show(_clock)

# ---- stage 5's laser pointer rifle (LaserArt, 1.53.0), as the owner's film. Each shot a bolt of green light from its muzzle
# to where it struck, there a moment (BOLT_LIFE): its green body laid over what is behind it (green on the toy room's
# bright walls too), a thick green glow and a white-hot core added onto it, a brighter pulse running out along it
# (BOLT_RUN), a glow at the muzzle; kept a few pixels wide far off (laser_bolt). Where it strikes, it burns (burn): a white
# flash in a green one and a green light, the fire laid over the wall, green sparks flung off fast, gold ones and orange
# embers that glow, fall and go out, an orange glow where it burns, a puff of dark smoke, and on a wall or the floor a
# scorch ----
const BOLT_LIFE := 0.2
const BOLT_W := Vector2(0.06, 0.016)   # the glow's width and its core's (metres; never less than a few pixels)
const BOLT_RUN := 0.06                 # the pulse's run from the muzzle to where it struck
var _bolts: Array = []   # the bolts shown: [from, to, how old, whether it keeps to the muzzle, whether it found you]
var bolts := 0           # (counted, for the checks)
var burns := 0
var bolt_eye := Vector3.INF   # where the laser rifle's muzzle is in your eye's own frame, while it is in your hands (main)
var _cam_xf := Transform3D.IDENTITY
## a bolt from the muzzle (from) to where it struck (to); follow: yours, its start kept at the rifle's muzzle as the kick
## lifts your view (else it would be left hanging under it, a hand's breadth from your eye)
func laser_bolt(from: Vector3, to: Vector3, follow := false, found := false) -> void:
	if from.distance_to(to) < 0.3: return
	_bolts.push_back([from, to, 0.0, follow, found]); bolts += 1
## 응애 aiming that rifle at you from its saucer (1.102.0, Mite._gun): the pointer's thin beam from the rifle (from) to where it
## falls (to), and its dot there; k how strong (up to 1 as the shots come); glare (0 to 1) how much of it looks into your eye: a
## star of green light at the rifle, seen from across the hall. Asked for again each frame it is on. found: whether it is you it
## falls on: then no dot there, nor at the end of a bolt that finds you: within half a metre of your eyes it hid the hall behind it
var _aims: Array = []
func aim_beam(from: Vector3, to: Vector3, k: float, glare := 0.0, found := false) -> void: _aims.push_back([from, to, k, glare, found])
## the bolts this frame (with the rockets' fire, _step_bursts), and the beam of a rifle aimed at you
func _draw_bolts(dt: float) -> void:
	for q: Array in _aims:
		var a: Vector3 = q[0]; var z: Vector3 = q[1]; var k: float = q[2]; var gl: float = q[3]
		_beam(0, a, z, maxf(0.02, _px(a, 2.2)), maxf(0.02, _px(z, 2.2)), Color(0.1, 0.86, 0.3, 0.85 * k), Color(0.1, 0.86, 0.3, 0.7 * k))
		_beam(1, a, z, maxf(0.07, _px(a, 5.0)), maxf(0.05, _px(z, 5.0)), Color(0.18, 1.0, 0.34, 0.4 * k), Color(0.18, 1.0, 0.34, 0.3 * k))
		_dot(1, a, maxf(0.3, _px(a, 14.0)) * (0.7 + 0.6 * k), Color(0.35, 1.0, 0.5, 0.8 * k))
		if not bool(q[4]): _dot(1, z, maxf(0.24, _px(z, 9.0)), Color(0.6, 1.0, 0.7, 0.95 * k))
		if gl > 0.01:
			var g := a + (_eye - a).limit_length(0.55); var kk := gl * k; var f := Color(0.35, 1.0, 0.5, 0.85 * kk)   # (this side of the barrel's mouth)
			_dot(1, g, maxf(3.0, _px(g, 90.0)) * (0.55 + 0.45 * kk), Color(0.2, 1.0, 0.4, 0.6 * kk)); _dot(1, g, maxf(0.85, _px(g, 26.0)) * (0.5 + 0.5 * kk), Color(0.85, 1.0, 0.9, kk))
			for i in 4: var w := (_bx * cos(0.35 + i * PI / 2.0) + _by * sin(0.35 + i * PI / 2.0)) * maxf(2.5, _px(g, 72.0)) * kk * (1.0 if i % 2 == 0 else 0.6); _beam(1, g, g + w, maxf(0.16, _px(g, 6.0)), 0.0, f, Color(f, 0.0))
	_aims.clear()
	for i in range(_bolts.size() - 1, -1, -1):
		var q: Array = _bolts[i]; q[2] = float(q[2]) + dt
		if float(q[2]) >= BOLT_LIFE: _bolts.remove_at(i)
	for q: Array in _bolts:
		var a: Vector3 = _cam_xf * bolt_eye if bool(q[3]) and bolt_eye.is_finite() else q[0]
		var z: Vector3 = q[1]; var age: float = q[2]; var k := 1.0 - age / BOLT_LIFE; var kk := k * k
		_beam(0, a, z, maxf(BOLT_W.x * 0.55, _px(a, 6.0)) * (0.6 + 0.4 * k), maxf(BOLT_W.x * 0.55, _px(z, 4.0)) * (0.6 + 0.4 * k), Color(0.1, 0.86, 0.3, 0.92 * k), Color(0.1, 0.86, 0.3, 0.75 * k))
		_beam(1, a, z, maxf(BOLT_W.x, _px(a, 9.0)) * (0.55 + 0.45 * k), maxf(BOLT_W.x, _px(z, 5.0)) * (0.55 + 0.45 * k), Color(0.18, 1.0, 0.32, 0.6 * k), Color(0.18, 1.0, 0.32, 0.45 * k))
		_beam(1, a, z, maxf(BOLT_W.y * 0.7, _px(a, 1.8)), maxf(BOLT_W.y * 0.7, _px(z, 1.2)), Color(0.8, 1.0, 0.84, kk), Color(0.8, 1.0, 0.84, 0.8 * kk))
		var u := clampf(age / BOLT_RUN, 0.0, 1.0)
		if u < 1.0:   # (the pulse: its head out along the bolt, its tail fading behind it)
			var head := a.lerp(z, u); var tail := a.lerp(z, maxf(0.0, u - 0.3))
			_strip(1, tail, head, maxf(BOLT_W.x * 2.0, _px(head, 12.0)), Color(0.3, 1.0, 0.45, 0.0), Color(0.75, 1.0, 0.8, 0.9))
		_dot(1, a, maxf(0.16, _px(a, 22.0)) * (0.4 + 0.6 * k), Color(0.35, 1.0, 0.5, 0.75 * kk * k))
		if not bool(q[4]): _dot(1, z, maxf(0.2, _px(z, 14.0)) * (0.5 + 0.5 * k), Color(0.6, 1.0, 0.7, 0.8 * kk))
## where a bolt strikes (nrm: the way out of what it struck): it burns; a scorch on a wall or the floor (mark). lite: one of
## a burst's (응애's laser rifle, 1.54.0: eleven a second): the same fire with two fifths of the sparks, embers and smoke,
## and one light that moves on to the newest
var _burn_l: Array = []   # (that light's entry in _lights, while it is lit)
func burn(at: Vector3, nrm: Vector3, mark := true, lite := false) -> void:
	burns += 1
	var n := nrm.normalized() if nrm.length_squared() > 1e-6 else Vector3.UP; var o := at + n * 0.03; var q := 0.4 if lite else 1.0
	_bit(o, Color(0.95, 1.0, 0.95, 1.0), 0.08, Vector3.ZERO, 0.1, 0.35)    # the white flash
	_bit(o, Color(0.3, 1.0, 0.45, 0.9), 0.2, Vector3.ZERO, 0.18, 0.6)      # the green round it
	_bit(o, Color(0.2, 0.9, 0.35, 0.75), 0.14, Vector3.ZERO, 0.08, 0.3, 0.0, false)   # ...and the fire laid over the wall (seen on a bright one too): green, then orange
	_bit(o, Color(1.0, 0.5, 0.1, 0.85), 0.4, Vector3(0.0, 0.3, 0.0), 0.06, 0.2, -0.4, false)
	for i in roundi(16 * q):   # green sparks, flung off fast
		var d := (n + Vector3(randf_range(-1, 1), randf_range(-0.6, 1), randf_range(-1, 1)) * 0.9).normalized()
		_glow.emit(o, d * randf_range(3.0, 8.0), randf_range(0.12, 0.32), randf_range(0.035, 0.06), 0.008, Color(0.35, 1.0, 0.45, 1.0), 6.0, 3.0, true)
	for i in roundi(22 * q):   # gold sparks and orange embers: they glow, fall and go out
		var d := (n * 0.8 + Vector3(randf_range(-1, 1), randf_range(-0.2, 1.2), randf_range(-1, 1))).normalized()
		_glow.emit(o, d * randf_range(0.8, 4.2), randf_range(0.5, 1.4), randf_range(0.035, 0.065), 0.012, Color(1.0, randf_range(0.42, 0.78), 0.12, 1.0), 9.0, 1.2, true)
	for i in roundi(6 * q):    # the glow where it burns: orange, a moment
		var jit := Vector3(randf_range(-0.05, 0.05), randf_range(-0.05, 0.05), randf_range(-0.05, 0.05))
		_glow.emit(o + jit, Vector3(0.0, 0.12, 0.0), randf_range(0.5, 1.1), randf_range(0.14, 0.22), 0.04, Color(1.0, 0.48, 0.1, 0.75), 0.0, 1.0, true)
	for i in roundi(4 * q):    # its smoke
		_smoke.emit(o, n * 0.3 + Vector3(randf_range(-0.2, 0.2), randf_range(0.4, 0.8), randf_range(-0.2, 0.2)), randf_range(1.0, 1.8), 0.14, randf_range(0.5, 0.85), Color(0.2, 0.2, 0.21, 0.5), -0.3, 1.2, true)
	if lite and not _burn_l.is_empty() and _lights.has(_burn_l): (_burn_l[0] as OmniLight3D).position = o + n * 0.25; _burn_l[1] = 0.25
	else:
		var l := OmniLight3D.new(); l.light_color = Color(0.45, 1.0, 0.55); l.light_energy = 3.0; l.omni_range = 5.0; l.position = o + n * 0.25; add_child(l); _lights.push_back([l, 0.25, 3.0, 0.25])
		if lite: _burn_l = _lights.back()
	if mark: decal(at, n)

## sparks (FX.sparks): bright specks thrown out, falling and slowing; colour as [r, g, b]
## (seen false: nothing drawn, only the same random numbers used up: an animal bleeds instead, 1.99.0, and its fights stay as they were)
func sparks(p: Vector3, n: int, col: Array, speed: float, seen := true) -> void:
	var c := Color(col[0], col[1], col[2], 1.0)
	for i in n:
		var v := Vector3(randf_range(-1, 1) * speed, randf_range(-0.3, 1.2) * speed, randf_range(-1, 1) * speed); var life := randf_range(0.18, 0.45); var s0 := randf_range(0.05, 0.1)
		if seen: _glow.emit(p, v, life, s0, 0.01, c, 9.0, 2.5)

## debris (FX.chunks): splinters of wood or bits of metal that fly, bounce on the ground, tumble and shrink away
var _debris: Array = []
var _wood_mat: StandardMaterial3D; var _metal_mat: StandardMaterial3D
func chunks(p: Vector3, n: int, size: float, kind: String) -> void:
	if _wood_mat == null:
		_wood_mat = StandardMaterial3D.new(); _wood_mat.albedo_color = World.lin("8a6238"); _wood_mat.roughness = 0.9
		_metal_mat = StandardMaterial3D.new(); _metal_mat.albedo_color = World.lin("6a7280"); _metal_mat.roughness = 0.5; _metal_mat.metallic = 0.6
	for i in n:
		if _debris.size() >= 48: var old: Array = _debris.pop_front(); (old[0] as Node3D).queue_free()
		var m := MeshInstance3D.new(); var b := BoxMesh.new(); m.mesh = b; m.material_override = _wood_mat if kind == "wood" else (_stone() if kind == "stone" else (_old_wood() if kind == "oldwood" else _metal_mat))
		var s := size * randf_range(0.5, 1.2); m.scale = Vector3(s, s * randf_range(0.4, 1.0), s * randf_range(0.6, 1.4)); m.position = p + Vector3(randf_range(-0.3, 0.3), randf_range(-0.2, 0.3), randf_range(-0.3, 0.3)); add_child(m)
		_debris.push_back([m, Vector3(randf_range(-4, 4), randf_range(3, 8), randf_range(-4, 4)), Vector3(randf_range(-10, 10), randf_range(-10, 10), randf_range(-10, 10)), randf_range(2.5, 4.0)])

## (the docks' crates gone grey: what flies off them is, too, 1.107.0, C-ㅁ-13)
var _old_mat: StandardMaterial3D = null
func _old_wood() -> StandardMaterial3D:
	if _old_mat == null: _old_mat = StandardMaterial3D.new(); _old_mat.albedo_color = Color("6f624d"); _old_mat.roughness = 0.95   # (crate_worn.webp's middle colour, as it is written: as light as the crate it flew off)
	return _old_mat
## (stage 2-2: broken concrete, 1.102.0)
var _stone_mat: StandardMaterial3D = null
func _stone() -> StandardMaterial3D:
	if _stone_mat == null: _stone_mat = StandardMaterial3D.new(); _stone_mat.albedo_color = World.lin("4d4943"); _stone_mat.roughness = 0.95
	return _stone_mat

## dust or smoke (FX.puff): soft grey specks that drift up, grow and fade
## (seen false: nothing drawn, only the same random numbers used up: a rhino throws up dust of its own now, 1.98.0, and its
## fights stay as they were)
func puff(p: Vector3, n: int, shade: float, size: float, seen := true) -> void:
	var c := Color(shade, shade, minf(1.0, shade * 1.08), 0.5)
	for i in n:
		var at := p + Vector3(randf_range(-0.1, 0.1), randf_range(-0.1, 0.1), randf_range(-0.1, 0.1)); var v := Vector3(randf_range(-0.6, 0.6), randf_range(0.2, 1.1), randf_range(-0.6, 0.6))
		var life := randf_range(0.6, 1.4); var s1 := size * randf_range(1.3, 2.0)
		if seen: _smoke.emit(at, v, life, size * 0.5, s1, c, -0.4, 1.5)

## bullet holes (FX.decal): 64 dark marks on what the shots struck, the oldest reused first; drawn as one mesh, made again
## when a mark is added. (1.106.0) A hole broken into the wall, its edge chipped and cracks running from it, one of four
## (tools/make_holes.py: only darker or less dark, since nothing lights it), where a soft round blot was; and at 최고 the
## last Finest.HOLES of them stay
const HOLES := 64
const HOLE_TEX := "res://art/fx/holes.webp"
var _holes: ArrayMesh
var _hole_n := 0
var hole_xf: Array = []   # where each mark lies
var _hv := PackedVector3Array(); var _hu := PackedVector2Array(); var _hi := PackedInt32Array()   # (their corners: only the new one's are worked out)
var _hole_m: Material = null
func _hole_mat() -> Material:
	if _hole_m == null:
		var mat := StandardMaterial3D.new(); mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_texture = load(HOLE_TEX); mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC; mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED; _hole_m = Gfx.see_through(mat)
	return _hole_m
func decal(p: Vector3, n: Vector3) -> void:
	if _holes == null:
		_holes = ArrayMesh.new()
		var mi := MeshInstance3D.new(); mi.mesh = _holes; mi.material_override = _hole_mat(); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.custom_aabb = AABB(Vector3(-2000, -2000, -2000), Vector3(4000, 4000, 4000)); add_child(mi)
	var b := Basis.looking_at(-n, Vector3.UP if absf(n.y) < 0.99 else Vector3.FORWARD) * Basis(Vector3.BACK, randf() * TAU)   # its face along the surface's normal, turned at random
	var xf := Transform3D(b.scaled(Vector3.ONE * randf_range(0.7, 1.3)), p + n * 0.02)
	var most := Finest.HOLES if Finest.on else HOLES; var i := hole_xf.size() if hole_xf.size() < most else _hole_n % hole_xf.size(); var j := i * 4
	if i == hole_xf.size(): hole_xf.push_back(xf); _hv.resize(j + 4); _hu.resize(j + 4); _hi.append_array([j, j + 2, j + 1, j, j + 3, j + 2])
	else: hole_xf[i] = xf
	var r := xf.basis.x * 0.08; var u := xf.basis.y * 0.08; var o := xf.origin; var q := Vector2(_hole_n % 2, _hole_n / 2 % 2) * 0.5
	_hv[j] = o - r - u; _hv[j + 1] = o + r - u; _hv[j + 2] = o + r + u; _hv[j + 3] = o - r + u
	_hu[j] = q + Vector2(0, 0.5); _hu[j + 1] = q + Vector2(0.5, 0.5); _hu[j + 2] = q + Vector2(0.5, 0); _hu[j + 3] = q
	_hole_n += 1
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = _hv; arr[Mesh.ARRAY_TEX_UV] = _hu; arr[Mesh.ARRAY_INDEX] = _hi
	_holes.clear_surfaces(); _holes.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)

func chips(at: Vector3) -> void:
	explode(at, false)

func update(dt: float) -> void:
	_clock += dt
	if _warm_n > 0:
		_warm_n -= 1
		if _warm_n == 0: warm_rocket.visible = false
	if _unseen != null:
		_unseen_n -= 1
		if _unseen_n < 0: _drop_unseen()
	var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
	var cb := cam.global_transform.basis if cam != null else Basis.IDENTITY
	_glow.step(dt, cb); _smoke.step(dt, cb)
	if _gore != null: _gore.step(dt, cb)
	if blood != null: blood.update(dt)   # (before the dust: its mist is let go into that)
	if _dust != null: _dust.step(dt, cb)
	if heads != null: heads.step(dt, self)
	if _boom_t > 0.0:
		_boom_t -= dt; _boom.light_energy *= exp(-dt * 9.0)
		if _boom_t <= 0.0: _boom.light_energy = 0.0; _boom.visible = false
	for i in range(_debris.size() - 1, -1, -1):
		var d: Array = _debris[i]; var m: MeshInstance3D = d[0]; d[3] -= dt
		if d[3] <= 0.0: m.queue_free(); _debris.remove_at(i); continue
		d[1] = (d[1] as Vector3) + Vector3(0, -16.0 * dt, 0); m.position += (d[1] as Vector3) * dt; m.rotation += (d[2] as Vector3) * dt
		var floor_y := m.scale.y * 0.5 + Phys.ground_at(m.position.x, m.position.y + 0.5, m.position.z, 0.05)
		if m.position.y < floor_y: m.position.y = floor_y; var v: Vector3 = d[1]; d[1] = Vector3(v.x * 0.6, -v.y * 0.3, v.z * 0.6); d[2] = (d[2] as Vector3) * 0.6
		if d[3] < 0.5: m.scale *= 1.0 - dt * 3.0
	for i in range(_tracers.size() - 1, -1, -1):
		var t: Array = _tracers[i]; t[1] -= dt
		if t[1] <= 0.0: t[0].queue_free(); _tracers.remove_at(i); continue
		if t[2] > 0.0: (t[0] as GeometryInstance3D).transparency = 1.0 - t[1] / t[2] * 0.9   # a gun's tracer fades out over its 0.06 s
	for i in range(_lights.size() - 1, -1, -1):   # [light, time left] (6 at first, out in 0.3 s), or [light, time left, energy at first, time at first]
		var lt: Array = _lights[i]; lt[1] -= dt; var e0: float = lt[2] if lt.size() > 2 else 6.0; var t0: float = lt[3] if lt.size() > 2 else 0.3
		(lt[0] as OmniLight3D).light_energy = e0 * maxf(0.0, lt[1] / t0)
		if lt[1] <= 0.0: lt[0].queue_free(); _lights.remove_at(i)
	if not _tongues.is_empty() or not _bolts.is_empty() or not _aims.is_empty() or (_burst_mix != null and (_burst_mix.visible or _burst_add.visible)) or (_star_l != null and (_puff_l.busy(_clock) or _spark_l.busy(_clock) or _star_l.busy(_clock) or _fire_l.busy(_clock))): _step_bursts(dt, cam)

func clear() -> void:
	for d in _debris: (d[0] as Node3D).queue_free()
	_debris.clear()
	for t in _tracers: t[0].queue_free()
	for l in _lights: l[0].queue_free()
	_lights.clear(); _tracers.clear()
	_tongues.clear(); _stars.fill(null); _bolts.clear(); _aims.clear()
	if warm_rocket != null: warm_rocket.visible = false; _warm_n = 0
	_drop_unseen()
	for l in [_puff_l, _spark_l, _star_l, _fire_l]:
		if l != null: (l as FxLayer).reset()
	if _burst_mix != null:
		for mi: MeshInstance3D in [_burst_mix, _burst_add]: (mi.mesh as ArrayMesh).clear_surfaces(); mi.visible = false
	_glow.reset(); _smoke.reset()
	if _gore != null: _gore.reset()
	if _dust != null: _dust.reset()
	if heads != null: heads.clear()
	if blood != null: blood.clear()
	_boom_t = 0.0; _boom.light_energy = 0.0; _boom.visible = false
	_hole_n = 0; hole_xf.clear(); _hv.clear(); _hu.clear(); _hi.clear()
	if _holes != null: _holes.clear_surfaces()
