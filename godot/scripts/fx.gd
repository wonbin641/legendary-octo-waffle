class_name Fx
extends Node3D
## Effects, as src/05_fx.js has them: tracers, the two particle pools (glow and smoke) that sparks, dust, smoke and fire
## are made of, explosions, debris, bullet holes; and the toy room's own bits (Godot only: water, foam taps, caps, bottle
## rockets' fire, smoke and peonies).

var _tracers: Array = []
var _flames: Array = []
var _lights: Array = []
var _tmat: StandardMaterial3D; var _tmat_s: Material   # (the tracers' material, and as Forward+ draws it: Gfx.see_through)
var _bmat: StandardMaterial3D
var _glow: Pool
var _smoke: Pool
var _boom: OmniLight3D   # one light for every blast, moved to the newest (the browser game's boomLight)
var _boom_t := 0.0
const BOOM_COL := [1.0, 0.55, 0.2]

func _ready() -> void:
	_tmat = Gfx.unlit(World.lin(Color(1.0, 0.85, 0.6)), false); _tmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; _tmat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_bmat = Gfx.unlit(World.lin(Color(1.0, 0.62, 0.25)), false); _bmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; _bmat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_tmat_s = Gfx.see_through(_tmat)
	var dot := _dot_tex()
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

	func emit(at: Vector3, vel: Vector3, life: float, s0: float, s1: float, col: Color, grav: float, drag: float, raw := false) -> void:
		if not raw: col = Fx.shown(col)
		var s := [life, life, at, vel, s0, s1, col, grav, drag]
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
			var fy := 0.0 if Phys.PIT == null else Phys.floor_y(q.x, q.z)
			if q.y < fy + 0.02: q.y = fy + 0.02; v.y *= -0.35; v.x *= 0.6; v.z *= 0.6
			s[2] = q; s[3] = v
			var c: Color = s[6]; var z: float = lerpf(s[4], s[5], k); var r := rx * z; var u := uy * z; var o := n * 4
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

## specks in flight in both pools
func live() -> int:
	return _glow.p.size() + _smoke.p.size()

func tracer(from: Vector3, to: Vector3) -> void:
	var l := from.distance_to(to)
	if l < 0.5: return
	var m := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(0.024, 0.024, l); m.mesh = b; m.material_override = _tmat_s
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

## a lick of flame from a spray can: a small bright ball that runs out along the jet and fades
## the spray can's fire: a ball of flame thrown out along a shot, slowing and swelling as it goes, gone after FLAME_LIFE s,
## by when it has gone about as far as the fire burns (reach): it travels 0.7 of its first speed times its life
const FLAME_LIFE := 0.55
static var _flame_mesh: SphereMesh = null
func flame(from: Vector3, dir: Vector3, reach := 9.5) -> void:
	if _flame_mesh == null: _flame_mesh = SphereMesh.new(); _flame_mesh.radius = 1.0; _flame_mesh.height = 2.0; _flame_mesh.radial_segments = 8; _flame_mesh.rings = 5
	var m := MeshInstance3D.new(); m.mesh = _flame_mesh
	var mat: StandardMaterial3D = _bmat.duplicate(); mat.albedo_color = World.lin(Color(1.0, randf_range(0.45, 0.8), 0.15)); m.material_override = Gfx.see_through(mat); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.position = from; add_child(m)
	var v := reach / (0.7 * FLAME_LIFE)
	_flames.push_back([m, 0.0, dir * v * randf_range(0.85, 1.05) + Vector3(randf_range(-1, 1), randf_range(-0.5, 1.5), randf_range(-1, 1)), 0.35 + reach * 0.05])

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
# a cloud of grey smoke where it burst. All of it is drawn as two meshes made again each frame (as the pools): the colours
# laid over what is behind them (so they show in the room's daylight), the white-hot middles added onto it. Far off, the
# thin parts are drawn no thinner than a few pixels, so a burst across the room still reads. The trail's smoke is thinner
# seen along its length than across it, and right in front of you: from behind your own rocket you see through it ----
const TRAIL_STEP := 0.28       # a puff of smoke every this far along the flight
const PUFF_W := Vector2(1.0, 2.8)      # a puff's width as it is left, and as it has spread when it is gone
const PUFF_LIFE := Vector2(2.2, 3.2)
const PUFF_A := 0.75
const PUFFS_MAX := 360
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
const TONGUE := Vector2(1.0, 1.5)     # the rocket's tongue of fire: how long (it flickers between), how wide
const TONGUE_W := 0.36
const PX := 0.0021             # (about a pixel's width a metre off: the thin parts are kept to a few of these)
const PEONY_COLS := [Color(1.0, 0.16, 0.14), Color(0.18, 0.95, 0.3), Color(0.25, 0.45, 1.0), Color(1.0, 0.78, 0.15), Color(1.0, 0.97, 0.9), Color(0.85, 0.3, 1.0)]
const STAR_GOLD := Color(1.0, 0.7, 0.25)
const FIRE_COL := Color(1.0, 0.72, 0.22)
var _stars: Array = []   # in flight: [age, life, where it burst, its velocity then, its colour, its glitter's clock (-1: none)]
var _glits: Array = []   # glitter falling: [age, life, where, velocity]
var _sparks: Array = []  # sparks off the rockets' tails: [age, life, where, velocity]
var _puffs: Array = []   # smoke: [age, life, where, velocity, width at first, width at last, along the trail (none: zero), turn, its
                         # turning, how thick, how grey (1: white), which picture (PUFF_KINDS), mirrored (-1) or not]
var _tongues: Array = [] # the rockets' fire this frame: [the tail, along the flight]
var _burst_mix: MeshInstance3D = null; var _burst_add: MeshInstance3D = null
var peonies := 0         # (counted, for the checks)

## the rocket's tail has gone from from to to this frame, flying along rd
func rocket_trail(from: Vector3, to: Vector3, rd: Vector3) -> void:
	var n := clampi(ceili(from.distance_to(to) / TRAIL_STEP), 1, 8)
	for i in n:   # the smoke, hanging where it went, swelling and thinning
		_puff(from.lerp(to, (i + randf()) / n), Vector3(randf_range(-0.35, 0.35), randf_range(0.05, 0.4), randf_range(-0.35, 0.35)), PUFF_W.x * randf_range(0.75, 1.2),
			PUFF_W.y * randf_range(0.8, 1.15), randf_range(PUFF_LIFE.x, PUFF_LIFE.y), rd, PUFF_A, 1.0)
	_tongues.push_back([to, rd])   # its tongue of fire (drawn this frame)
	for j in n * 2:   # sparks spat back off it, falling
		_sparks.push_back([0.0, randf_range(0.35, 0.75), from.lerp(to, randf()), -rd * randf_range(2.0, 5.0) + Vector3(randf_range(-1.6, 1.6), randf_range(-0.8, 1.4), randf_range(-1.6, 1.6))])

func _puff(at: Vector3, vel: Vector3, w0: float, w1: float, life: float, axis: Vector3, thick: float, grey: float) -> void:
	if _puffs.size() >= PUFFS_MAX: _puffs.pop_front()   # (the oldest gives way)
	_puffs.push_back([0.0, life, at, vel, w0, w1, axis, randf_range(-0.3, 0.3), randf_range(-0.15, 0.15), thick, grey, randi() % PUFF_KINDS, 1.0 if randf() < 0.5 else -1.0])

## the burst at at
func peony(at: Vector3) -> void:
	peonies += 1
	_bit(at, Color(1.0, 0.97, 0.88, 1.0), 0.16, Vector3.ZERO, 0.5, 3.0)   # the flash
	_bit(at, Color(1.0, 0.75, 0.4, 0.6), 0.4, Vector3.ZERO, 1.2, 2.4)
	var l := OmniLight3D.new(); l.light_color = Color(1.0, 0.86, 0.66); l.light_energy = 7.0; l.omni_range = 20.0; l.position = at; add_child(l); _lights.push_back([l, 0.7, 7.0, 0.7])
	var c0 := randi() % PEONY_COLS.size()
	for i in PEONY_STARS:   # out every way, evenly (a spiral over the sphere), each a little off its line
		var y := 1.0 - 2.0 * (i + 0.5) / PEONY_STARS; var r := sqrt(1.0 - y * y); var ph := i * 2.39996
		var dir := (Vector3(cos(ph) * r, y, sin(ph) * r) + Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * 0.08).normalized()
		_stars.push_back([0.0, randf_range(STAR_LIFE.x, STAR_LIFE.y), at, dir * PEONY_SPEED * randf_range(0.88, 1.08), PEONY_COLS[(c0 + i) % PEONY_COLS.size()], randf_range(0.1, 0.2) if i % 2 == 0 else -1.0])
	for i in 8:   # its smoke, grey
		_puff(at + Vector3(randf_range(-0.5, 0.5), randf_range(-0.5, 0.5), randf_range(-0.5, 0.5)), Vector3(randf_range(-0.6, 0.6), randf_range(0.1, 0.5), randf_range(-0.6, 0.6)),
			randf_range(1.0, 1.6), randf_range(3.0, 4.2), randf_range(1.8, 2.8), Vector3.ZERO, 0.34, 0.78)

## the peony's stars in flight; its glitter falling; the smoke hanging
func stars() -> int:
	return _stars.size()
func glitter() -> int:
	return _glits.size()
func puffs() -> int:
	return _puffs.size()

## where a star is a seconds after the burst (slowing by its drag, drooping)
static func _star_at(s: Array, a: float) -> Vector3:
	var e := (1.0 - exp(-PEONY_DRAG * a)) / PEONY_DRAG
	return (s[2] as Vector3) + (s[3] as Vector3) * e - Vector3(0.0, PEONY_GRAV * (a - e) / PEONY_DRAG, 0.0)

## the picture they are drawn with, in parts across: a soft line brightest at its head (the top), a round speck, and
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

static func _burst_mat(add: bool) -> Material:
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_texture = _bursts_tex(); m.vertex_color_use_as_albedo = true; m.vertex_color_is_srgb = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.disable_fog = true; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	if add: m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	return Gfx.see_through(m)

# the two meshes' corners, colours and picture places as they are made each frame (kept from frame to frame, and grown
# as needed: written in place), and how many quads each has this frame
var _mv := PackedVector3Array(); var _mc := PackedColorArray(); var _mu := PackedVector2Array()
var _av := PackedVector3Array(); var _ac := PackedColorArray(); var _au := PackedVector2Array()
var _bn := [0, 0]
var _eye := Vector3.ZERO; var _bx := Vector3.RIGHT; var _by := Vector3.UP
const _PART_W := 1.0 / (1 + PUFF_KINDS)   # (the picture's parts, across: line, speck (half as wide each), the puffs)
func _quad(m: int, p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, c0: Color, c1: Color, part: int) -> void:
	var o: int = _bn[m] * 4; var u0 := _PART_W * (part * 0.5 if part < 2 else part - 1.0); var u1 := u0 + _PART_W * (0.5 if part < 2 else 1.0)
	if m == 0:
		if o + 4 > _mv.size(): var nn: int = maxi(256, _mv.size() * 2); _mv.resize(nn); _mc.resize(nn); _mu.resize(nn)
		_mv[o] = p0; _mv[o + 1] = p1; _mv[o + 2] = p2; _mv[o + 3] = p3; _mc[o] = c0; _mc[o + 1] = c0; _mc[o + 2] = c1; _mc[o + 3] = c1
		_mu[o] = Vector2(u0, 1.0); _mu[o + 1] = Vector2(u1, 1.0); _mu[o + 2] = Vector2(u1, 0.0); _mu[o + 3] = Vector2(u0, 0.0)
	else:
		if o + 4 > _av.size(): var nn: int = maxi(256, _av.size() * 2); _av.resize(nn); _ac.resize(nn); _au.resize(nn)
		_av[o] = p0; _av[o + 1] = p1; _av[o + 2] = p2; _av[o + 3] = p3; _ac[o] = c0; _ac[o + 1] = c0; _ac[o + 2] = c1; _ac[o + 3] = c1
		_au[o] = Vector2(u0, 1.0); _au[o + 1] = Vector2(u1, 1.0); _au[o + 2] = Vector2(u1, 0.0); _au[o + 3] = Vector2(u0, 0.0)
	_bn[m] += 1
## a strip from a to b (its head), w wide, turned to face you
func _strip(m: int, a: Vector3, b: Vector3, w: float, ca: Color, cb: Color) -> void:
	var along := b - a; var side := along.cross(_eye - b)
	side = (side.normalized() if side.length_squared() > 1e-12 else _bx) * (w * 0.5)
	var tip := b + (along.normalized() * (w * 0.5) if along.length_squared() > 1e-12 else Vector3.ZERO)
	_quad(m, a - side, a + side, tip + side, tip - side, ca, cb, 0)
## a round speck at p, w wide, facing you
func _dot(m: int, p: Vector3, w: float, c: Color) -> void:
	var hx := _bx * (w * 0.5); var hy := _by * (w * 0.5)
	_quad(m, p - hx - hy, p + hx - hy, p + hx + hy, p - hx + hy, c, c, 1)
## how wide n pixels are at p, about
func _px(p: Vector3, n: float) -> float:
	return _eye.distance_to(p) * PX * n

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

## everything a step on, and drawn as it is now (the smoke first: the fire and the stars over it)
func _step_bursts(dt: float, cam: Camera3D) -> void:
	if _burst_mix == null:
		for k in 2:
			var mi := MeshInstance3D.new(); mi.mesh = ArrayMesh.new(); mi.material_override = _burst_mat(k == 1); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mi.custom_aabb = AABB(Vector3(-2000, -2000, -2000), Vector3(4000, 4000, 4000)); add_child(mi)
			if k == 0: _burst_mix = mi
			else: _burst_add = mi
	_eye = cam.global_position if cam != null else Vector3.ZERO; _bx = cam.global_basis.x if cam != null else Vector3.RIGHT; _by = cam.global_basis.y if cam != null else Vector3.UP
	_bn = [0, 0]
	var i := 0
	while i < _puffs.size():   # the smoke: drifting, rising a little, spreading and thinning
		var f: Array = _puffs[i]; f[0] += dt
		if float(f[0]) >= float(f[1]): _puffs.remove_at(i); continue
		var v: Vector3 = f[3]; v *= exp(-1.4 * dt); v.y += 0.12 * dt; f[3] = v; f[2] = (f[2] as Vector3) + v * dt
		var k: float = float(f[0]) / float(f[1]); var at: Vector3 = f[2]; var w: float = lerpf(f[4], f[5], 1.0 - (1.0 - k) * (1.0 - k))
		var thick: float = float(f[9]) * pow(1.0 - k, 1.3) * minf(1.0, float(f[0]) * 12.0); var axis: Vector3 = f[6]
		if axis != Vector3.ZERO:   # (thin along the trail, and right in front of you)
			var to := at - _eye; var dl := to.length()
			thick *= clampf(1.0 - pow(absf(to.dot(axis)) / maxf(dl, 0.001), 6.0), 0.025, 1.0) * smoothstep(0.5, 2.0, dl)
		if thick > 0.008:
			var t: float = f[7] + float(f[0]) * float(f[8]); var cs := cos(t) * w * 0.5; var sn := sin(t) * w * 0.5
			var hx := (_bx * cs + _by * sn) * float(f[12]); var hy := _by * cs - _bx * sn; var g: float = f[10]
			_quad(0, at - hx - hy, at + hx - hy, at + hx + hy, at - hx + hy, Color(0.9 * g, 0.9 * g, 0.92 * g, thick), Color(g, g, g, thick), 2 + int(f[11]))
		i += 1
	i = 0
	while i < _stars.size():
		var s: Array = _stars[i]; s[0] += dt; var a: float = s[0]; var life: float = s[1]
		if a >= life:   # burnt out: its last crackle of glitter, drifting down
			var end := _star_at(s, life)
			for j in 4: _glits.push_back([0.0, randf_range(0.5, 1.1), end, Vector3(randf_range(-1, 1), randf_range(-0.6, 1), randf_range(-1, 1)) * 1.1])
			_stars[i] = _stars[_stars.size() - 1]; _stars.pop_back(); continue
		var head := _star_at(s, a)
		if float(s[5]) >= 0.0:
			s[5] -= dt
			if s[5] <= 0.0: s[5] += GLITTER_DT; _glits.push_back([0.0, randf_range(GLITTER_LIFE.x, GLITTER_LIFE.y), head, Vector3(randf_range(-0.3, 0.3), randf_range(-0.2, 0.3), randf_range(-0.3, 0.3))])
		var k := a / life; var fade := 1.0 - k * k
		if k > 0.6 and (int(a * 24.0) + i) % 3 == 0: fade *= 0.35   # it flickers as it burns out
		var col: Color = s[4]
		_strip(0, _star_at(s, maxf(0.0, a - STAR_TAIL)), head, maxf(STAR_W, _px(head, 3.0)), Color(STAR_GOLD, 0.7 * fade), Color(col.lerp(Color.WHITE, 0.15), fade))
		var hw := maxf(STAR_HEAD * (1.0 - 0.45 * k), _px(head, 7.0))
		_dot(0, head, hw, Color(col, fade)); _dot(1, head, hw * 0.38, Color(col.lerp(Color.WHITE, 0.6), 0.85 * fade))
		i += 1
	i = 0
	while i < _glits.size():   # the glitter: falling, slowing, twinkling
		var g: Array = _glits[i]; g[0] += dt
		if float(g[0]) >= float(g[1]): _glits[i] = _glits[_glits.size() - 1]; _glits.pop_back(); continue
		var v: Vector3 = g[3]; v.y -= 3.0 * dt; v *= exp(-1.5 * dt); g[3] = v; g[2] = (g[2] as Vector3) + v * dt
		var u: float = float(g[0]) / float(g[1]); var tw := 0.45 + 0.55 * absf(sin(float(g[0]) * 31.0 + i * 1.7))
		_dot(0, g[2], maxf(GLITTER_W * (1.0 - 0.5 * u), _px(g[2], 2.2)), Color(1.0, 0.8, 0.35, (1.0 - u * u) * tw))
		i += 1
	for t: Array in _tongues:   # the rockets' fire: yellow, its white-hot core, flickering; the glow at its mouth
		var tail: Vector3 = t[0]; var rd: Vector3 = t[1]; var ln := randf_range(TONGUE.x, TONGUE.y)
		_strip(0, tail - rd * ln, tail, maxf(TONGUE_W, _px(tail, 4.0)), Color(1.0, 0.4, 0.08, 0.0), Color(FIRE_COL, 0.95))
		_strip(1, tail - rd * ln * 0.55, tail, maxf(TONGUE_W * 0.45, _px(tail, 2.0)), Color(1.0, 0.9, 0.6, 0.0), Color(1.0, 0.98, 0.9, 1.0))
		_dot(0, tail, maxf(0.5, _px(tail, 10.0)), Color(1.0, 0.62, 0.2, 0.85)); _dot(1, tail, maxf(0.24, _px(tail, 5.0)), Color(1.0, 0.95, 0.8, 1.0))
	_tongues.clear()
	i = 0
	while i < _sparks.size():   # the sparks: short streaks of orange fire with a hot speck at the head, falling
		var p: Array = _sparks[i]; p[0] += dt
		if float(p[0]) >= float(p[1]): _sparks[i] = _sparks[_sparks.size() - 1]; _sparks.pop_back(); continue
		var v: Vector3 = p[3]; v.y -= 6.0 * dt; v *= exp(-1.2 * dt); p[3] = v; p[2] = (p[2] as Vector3) + v * dt
		var u: float = float(p[0]) / float(p[1]); var at: Vector3 = p[2]; var near := smoothstep(0.8, 2.5, _eye.distance_to(at))
		if near > 0.0:
			_strip(0, at - v * 0.05, at, maxf(0.04, _px(at, 1.8)), Color(1.0, 0.45, 0.1, 0.0), Color(1.0, lerpf(0.85, 0.5, u), lerpf(0.45, 0.15, u), (1.0 - u * u) * near))
			_dot(1, at, maxf(0.04, _px(at, 2.5)), Color(1.0, 0.85, 0.55, 0.8 * (1.0 - u) * near))
		i += 1
	_show_bursts(_burst_mix, 0); _show_bursts(_burst_add, 1)

## sparks (FX.sparks): bright specks thrown out, falling and slowing; colour as [r, g, b]
func sparks(p: Vector3, n: int, col: Array, speed: float) -> void:
	var c := Color(col[0], col[1], col[2], 1.0)
	for i in n:
		_glow.emit(p, Vector3(randf_range(-1, 1) * speed, randf_range(-0.3, 1.2) * speed, randf_range(-1, 1) * speed), randf_range(0.18, 0.45), randf_range(0.05, 0.1), 0.01, c, 9.0, 2.5)

## debris (FX.chunks): splinters of wood or bits of metal that fly, bounce on the ground, tumble and shrink away
var _debris: Array = []
var _wood_mat: StandardMaterial3D; var _metal_mat: StandardMaterial3D
func chunks(p: Vector3, n: int, size: float, kind: String) -> void:
	if _wood_mat == null:
		_wood_mat = StandardMaterial3D.new(); _wood_mat.albedo_color = World.lin("8a6238"); _wood_mat.roughness = 0.9
		_metal_mat = StandardMaterial3D.new(); _metal_mat.albedo_color = World.lin("6a7280"); _metal_mat.roughness = 0.5; _metal_mat.metallic = 0.6
	for i in n:
		if _debris.size() >= 48: var old: Array = _debris.pop_front(); (old[0] as Node3D).queue_free()
		var m := MeshInstance3D.new(); var b := BoxMesh.new(); m.mesh = b; m.material_override = _wood_mat if kind == "wood" else _metal_mat
		var s := size * randf_range(0.5, 1.2); m.scale = Vector3(s, s * randf_range(0.4, 1.0), s * randf_range(0.6, 1.4)); m.position = p + Vector3(randf_range(-0.3, 0.3), randf_range(-0.2, 0.3), randf_range(-0.3, 0.3)); add_child(m)
		_debris.push_back([m, Vector3(randf_range(-4, 4), randf_range(3, 8), randf_range(-4, 4)), Vector3(randf_range(-10, 10), randf_range(-10, 10), randf_range(-10, 10)), randf_range(2.5, 4.0)])

## dust or smoke (FX.puff): soft grey specks that drift up, grow and fade
func puff(p: Vector3, n: int, shade: float, size: float) -> void:
	var c := Color(shade, shade, minf(1.0, shade * 1.08), 0.5)
	for i in n:
		_smoke.emit(p + Vector3(randf_range(-0.1, 0.1), randf_range(-0.1, 0.1), randf_range(-0.1, 0.1)), Vector3(randf_range(-0.6, 0.6), randf_range(0.2, 1.1), randf_range(-0.6, 0.6)),
			randf_range(0.6, 1.4), size * 0.5, size * randf_range(1.3, 2.0), c, -0.4, 1.5)

## bullet holes (FX.decal): 64 dark marks on what the shots struck, the oldest reused first; drawn as one mesh, made again
## when a mark is added
const HOLES := 64
var _holes: ArrayMesh
var _hole_n := 0
var hole_xf: Array = []   # where each mark lies
func decal(p: Vector3, n: Vector3) -> void:
	if _holes == null:
		_holes = ArrayMesh.new()
		var mat := StandardMaterial3D.new(); mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_texture = Gfx.glow_tex(Color8(8, 8, 10, 242), Color8(20, 20, 24, 153)); mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		var mi := MeshInstance3D.new(); mi.mesh = _holes; mi.material_override = Gfx.see_through(mat); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.custom_aabb = AABB(Vector3(-2000, -2000, -2000), Vector3(4000, 4000, 4000)); add_child(mi)
	var b := Basis.looking_at(-n, Vector3.UP if absf(n.y) < 0.99 else Vector3.FORWARD) * Basis(Vector3.BACK, randf() * TAU)   # its face along the surface's normal, turned at random
	var xf := Transform3D(b.scaled(Vector3.ONE * randf_range(0.7, 1.3)), p + n * 0.02)
	if hole_xf.size() < HOLES: hole_xf.push_back(xf)
	else: hole_xf[_hole_n % HOLES] = xf
	_hole_n += 1
	var vx := PackedVector3Array(); var uv := PackedVector2Array(); var idx := PackedInt32Array()
	for i in hole_xf.size():
		var h: Transform3D = hole_xf[i]; var r := h.basis.x * 0.08; var u := h.basis.y * 0.08; var o := h.origin; var j := i * 4
		vx.append_array([o - r - u, o + r - u, o + r + u, o - r + u]); uv.append_array([Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)])
		idx.append_array([j, j + 2, j + 1, j, j + 3, j + 2])
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = vx; arr[Mesh.ARRAY_TEX_UV] = uv; arr[Mesh.ARRAY_INDEX] = idx
	_holes.clear_surfaces(); _holes.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)

func chips(at: Vector3) -> void:
	explode(at, false)

func update(dt: float) -> void:
	var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
	var cb := cam.global_transform.basis if cam != null else Basis.IDENTITY
	_glow.step(dt, cb); _smoke.step(dt, cb)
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
	if not (_stars.is_empty() and _glits.is_empty() and _tongues.is_empty() and _puffs.is_empty() and _sparks.is_empty()) or (_burst_mix != null and (_burst_mix.visible or _burst_add.visible)): _step_bursts(dt, cam)
	for i in range(_flames.size() - 1, -1, -1):
		var f: Array = _flames[i]; f[1] += dt; var u: float = f[1] / FLAME_LIFE
		if u >= 1.0: f[0].queue_free(); _flames.remove_at(i); continue
		(f[0] as MeshInstance3D).position += (f[2] as Vector3) * dt * (1.0 - u * 0.6); (f[0] as MeshInstance3D).scale = Vector3.ONE * lerpf(0.06, float(f[3]), u)
		Gfx.set_alpha((f[0] as MeshInstance3D).material_override, 1.0 - u)

func clear() -> void:
	for d in _debris: (d[0] as Node3D).queue_free()
	_debris.clear()
	for t in _tracers: t[0].queue_free()
	for f in _flames: f[0].queue_free()
	for l in _lights: l[0].queue_free()
	_lights.clear(); _tracers.clear(); _flames.clear()
	_stars.clear(); _glits.clear(); _tongues.clear(); _puffs.clear(); _sparks.clear()
	if _burst_mix != null:
		for mi: MeshInstance3D in [_burst_mix, _burst_add]: (mi.mesh as ArrayMesh).clear_surfaces(); mi.visible = false
	_glow.reset(); _smoke.reset()
	_boom_t = 0.0; _boom.light_energy = 0.0; _boom.visible = false
	_hole_n = 0; hole_xf.clear()
	if _holes != null: _holes.clear_surfaces()
