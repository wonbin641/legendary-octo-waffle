class_name GunSmoke
extends MeshInstance3D
## The smoke about the gun in your hands: soft grey puffs that drift, curl as they rise, grow and fade in and out (as the
## browser game's smoke off the overheated machine gun: faded in over the first sixth of its life, out over the rest). Let
## out in the gun's own lens (main's view_lens, whose child this is: the camera's space, the gun drawn in it), each puff is
## kept where it was let out in the world: it hangs in the air as you turn away from it or walk through it (fading as it
## comes up to your eye), and rises as warm air does. One mesh made again each frame from the puffs in flight, where the
## lens sees them now, facing the camera, each puff turned its own way; nothing drawn when there are none.

const CAP := 120
const BROAD := ["shot", "cloud"]   # the kinds drawn as broad soft puffs, thick to their edge (the gun's own smoke as it fires: its cloud)
var p: Array = []   # puffs in flight: [age, life, position (in the world), velocity, size at start, size at end, opacity, turn, spin, kind, curl]
var _tex: ImageTexture
var _seed := 0

func _init() -> void:
	mesh = ArrayMesh.new(); cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_texture = _puff_tex(); m.vertex_color_use_as_albedo = true; m.vertex_color_is_srgb = true; m.disable_fog = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	material_override = Gfx.see_through(m)
	custom_aabb = AABB(Vector3(-50, -50, -50), Vector3(100, 100, 100))   # (never culled: it is always about the camera)

## a puff: where and how fast (in the lens's space, as the gun is), how long, its size at start and at end (metres across),
## its opacity, its kind (to count by), and how much it curls as it rises; and, given one (0 or more), its turn, not spun:
## puffs let out one after another with turns close together curl the same way, a thread of smoke (as a cigarette's) that
## sways as the turns move on
func emit(at: Vector3, vel: Vector3, life: float, s0: float, s1: float, alpha: float, kind := "", curl := 0.0, turn := -1.0) -> void:
	_seed += 1
	var r := RandomNumberGenerator.new(); r.seed = hash(_seed * 31 + 7); var L := _lens()
	var q := [0.0, life, L * at, L.basis * vel, s0, s1, alpha, r.randf() * TAU, r.randf_range(-1.2, 1.2), kind, curl]
	if turn >= 0.0: q[7] = turn; q[8] = 0.0
	if p.size() < CAP: p.push_back(q)
	else:   # (a full pool: the oldest goes)
		var old := 0
		for i in p.size():
			if float(p[i][0]) / float(p[i][1]) > float(p[old][0]) / float(p[old][1]): old = i
		p[old] = q

## how many of a kind are in flight
func count(kind: String) -> int:
	var n := 0
	for q: Array in p:
		if str(q[9]) == kind: n += 1
	return n

func clear() -> void:
	p.clear(); (mesh as ArrayMesh).clear_surfaces()

## the lens's place in the world (this smoke's own: it sits at the lens's origin)
func _lens() -> Transform3D:
	return global_transform if is_inside_tree() else Transform3D.IDENTITY

## move the puffs on (a little lift as they warm the air, slowed by it, curling) and draw them
func step(dt: float) -> void:
	var i := 0
	while i < p.size():
		var q: Array = p[i]; q[0] = float(q[0]) + dt
		if float(q[0]) >= float(q[1]): p[i] = p[p.size() - 1]; p.pop_back(); continue
		var v: Vector3 = q[3]; var c: float = q[10]; var t: float = q[0]
		if c > 0.0: v += Vector3(sin(t * 3.1 + float(q[7]) * 5.0), 0.25, cos(t * 2.3 + float(q[7]) * 3.0) * 0.6) * c * dt
		v *= exp(-dt * 0.6 * (1.0 if c > 0.0 else 0.0))
		q[3] = v; q[2] = (q[2] as Vector3) + v * dt; q[7] = float(q[7]) + float(q[8]) * dt * 0.4
		i += 1
	var am := mesh as ArrayMesh; am.clear_surfaces()
	if p.is_empty(): return
	var vx := PackedVector3Array(); var col := PackedColorArray(); var uv := PackedVector2Array(); var idx := PackedInt32Array()
	var grey := Fx.shown(Color(0.86, 0.86, 0.87, 1.0))   # (the colour that shows as this grey once the picture is tone mapped, as the effects' own smoke)
	var dull := Fx.shown(Color(0.6, 0.6, 0.62, 1.0))     # (the firing gun's cloud: a darker grey, as the moving picture's)
	var inv := _lens().affine_inverse()
	for q: Array in p:
		var u: float = float(q[0]) / float(q[1]); var broad: bool = str(q[9]) in BROAD
		var s: float = lerpf(float(q[4]), float(q[5]), 1.0 - (1.0 - u) * (1.0 - u) if broad else u) * 0.5   # (the broad ones billowing out at once, then slower)
		var at: Vector3 = inv * (q[2] as Vector3)   # (where the lens sees it now)
		var a: float = float(q[6]) * (1.0 - u) * minf(1.0, u * 6.0) * smoothstep(0.16, 0.4, -at.z)   # (fading as it comes up to your eye)
		if a < 0.002: continue
		var ang: float = q[7]; var rx := Vector3(cos(ang), sin(ang), 0) * s; var uy := Vector3(-sin(ang), cos(ang), 0) * s; var o := vx.size()
		vx.append_array([at - rx - uy, at + rx - uy, at + rx + uy, at - rx + uy])
		var gc := dull if broad else grey; var cc := Color(gc.r, gc.g, gc.b, a); col.append_array([cc, cc, cc, cc])
		var u0 := 0.5 if broad else 0.0   # (the shots' and the cloud's puffs the broad one, the rest the browser game's)
		uv.append_array([Vector2(u0, 1), Vector2(u0 + 0.5, 1), Vector2(u0 + 0.5, 0), Vector2(u0, 0)])
		idx.append_array([o, o + 1, o + 2, o, o + 2, o + 3])
	if vx.is_empty(): return
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = vx; arr[Mesh.ARRAY_COLOR] = col; arr[Mesh.ARRAY_TEX_UV] = uv; arr[Mesh.ARRAY_INDEX] = idx
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)

## the puffs' pictures, side by side: on the left a soft puff, its edge broken (as the browser game's: white in its middle,
## 0.35 half-way out, nothing at its edge; here with a cloud's lumps in it); on the right a broad one, thick almost to its
## lumpy edge (the cloud a gun firing on makes)
static var _ptex: ImageTexture
static func _puff_tex() -> ImageTexture:
	if _ptex != null: return _ptex
	var N := 64; var img := Image.create(N * 2, N, false, Image.FORMAT_RGBA8)
	for y in N:
		for x in N:
			var d := Vector2((x + 0.5) / N - 0.5, (y + 0.5) / N - 0.5) * 2.0; var r := d.length(); var a := atan2(d.y, d.x)
			var lump := 0.82 + 0.1 * sin(a * 3.0 + r * 6.0) + 0.08 * sin(a * 7.0 - r * 9.0)
			var g := 0.9 * (1.0 - smoothstep(0.0, 0.5, r)) + 0.35 * smoothstep(0.0, 0.5, r) * (1.0 - smoothstep(0.5, 1.0, r / lump))
			if r >= 0.5: g = 0.35 * (1.0 - smoothstep(0.5, 1.0, r / lump))
			img.set_pixel(x, y, Color(1, 1, 1, clampf(g, 0.0, 1.0)))
			var lump2 := 0.86 + 0.07 * sin(a * 3.0 + 1.3) + 0.05 * sin(a * 5.0 - 0.7 + r * 3.0) + 0.03 * sin(a * 11.0 + r * 7.0)
			var b := 0.82 * (1.0 - smoothstep(0.3, 1.0, r / lump2)) * (0.9 + 0.1 * sin(a * 4.0 + r * 8.0))
			img.set_pixel(N + x, y, Color(1, 1, 1, clampf(b, 0.0, 1.0)))
	img.generate_mipmaps(); _ptex = ImageTexture.create_from_image(img); return _ptex
