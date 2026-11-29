class_name MuzzleFlash
extends Node3D
## A gun's own muzzle flash (the machine gun's), shaped by what is on its muzzle: out of its own slotted hider a star of
## five points of flame (one out of each slot) and a tongue of fire ahead; out of the three-prong hider three points; out of
## the brake the flame thrown out sideways through its ports and a short tongue; out of the suppressor only a dull glow in
## the can's mouth. Each shot's flash is its own: turned, sized and cut at random from the shot's number (the first shot of
## a burst the biggest), there as long as the game shows a flash (0.045 s), at its fullest in its first moments.
## In the gun's own space: its origin where the flash starts (GunModels' flash_z), the barrel's way -z.

var kind := "own"                  # "own", "hider", "comp" or "sup": what is on the muzzle
var cone: MeshInstance3D           # three crossed tongues of fire along the barrel
var star5: MeshInstance3D; var star3: MeshInstance3D   # the star across the muzzle: five points, or three
var jets: MeshInstance3D           # the brake's two side jets
var core: MeshInstance3D           # the white-hot middle
var _layers: Array[MeshInstance3D] = []
var _base := {}                    # each layer's own size (a scale) and colour
var _shot := -1; var _big := 1.0; var _roll := 0.0; var _len := 1.0; var _wide := 1.0; var _cut := 0   # this shot's draw

static var _tex := {}
func _init() -> void:
	var tongue: Array = [_tongue_tex(0), _tongue_tex(1)]
	cone = _layer(_cone_mesh(), tongue[0], Color(1.0, 0.62, 0.3, 0.55))
	star5 = _layer(_quad(0.09), _star_tex(5), Color(1.0, 0.74, 0.42, 0.9))
	star3 = _layer(_quad(0.085), _star_tex(3), Color(1.0, 0.74, 0.42, 0.9))
	jets = _layer(_jets_mesh(), tongue[1], Color(1.0, 0.64, 0.34, 0.6))
	core = _layer(_quad(0.034), _core_tex(), Color(1.0, 0.9, 0.72, 0.85))
	star5.position.z = -0.004; star3.position.z = -0.004; core.position.z = -0.002
	visible = false

## a layer of the flash: its mesh, its picture, its colour (added onto what is behind it)
func _layer(mesh: Mesh, tex: Texture2D, col: Color) -> MeshInstance3D:
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_texture = tex; m.albedo_color = col
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; m.disable_fog = true; m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	var mi := MeshInstance3D.new(); mi.mesh = mesh; mi.material_override = Gfx.see_through(m); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.set_meta("no_clear", true); add_child(mi); _layers.push_back(mi); _base[mi] = col
	return mi

## what is on the muzzle: "none" (the gun's own hider), "hider", "comp" or "sup"
func set_kind(muzzle: String) -> void:
	kind = "own" if muzzle == "none" else muzzle

## a shot: its flash drawn from its number (n), the first of a burst bigger
func fire(n: int, first: bool) -> void:
	var r := RandomNumberGenerator.new(); r.seed = hash(n * 7919 + 13)
	_shot = n; _big = r.randf_range(0.82, 1.18); _roll = r.randf_range(-0.22, 0.22)
	_len = r.randf_range(0.7, 1.25); _wide = r.randf_range(0.8, 1.15); _cut = r.randi_range(0, 2)
	if first: _big = 1.4; _wide = 1.15; _len = 1.25; _cut = 1   # (the first of a burst, out of a cold barrel: the biggest, full length)

## each frame: k the flash's time left (1 just fired, 0 gone), shown or not (none down the sights)
func show_k(k: float, on: bool) -> void:
	visible = on and k > 0.0 and _shot >= 0
	if not visible: return
	var f := clampf(k, 0.0, 1.0); var grow := (0.55 + 0.45 * f) * _big; var a := sqrt(f)
	for mi in _layers: mi.visible = false
	match kind:
		"sup":   # a dull glow in the can's mouth, no more
			core.visible = true; core.scale = Vector3.ONE * grow * 0.55; _alpha(core, a * 0.45)
		"comp":   # out sideways through the ports, a short tongue ahead
			jets.visible = true; jets.scale = Vector3(grow * _len, grow * _wide, grow); jets.position.z = 0.046; jets.rotation.z = _roll * 0.3; _alpha(jets, a)
			cone.visible = true; cone.scale = Vector3(grow * _wide * 0.8, grow * _wide * 0.8, grow * _len * 0.45); cone.rotation.z = _roll + _cut * 0.7; _alpha(cone, a * 0.8)
			core.visible = true; core.scale = Vector3.ONE * grow * 0.8; _alpha(core, a)
		"hider":   # three points, a tongue between
			star3.visible = true; star3.scale = Vector3.ONE * grow * _wide; star3.rotation.z = _roll * 0.4; _alpha(star3, a)
			cone.visible = true; cone.scale = Vector3(grow * _wide, grow * _wide, grow * _len * 0.8); cone.rotation.z = _roll + _cut * 0.7; _alpha(cone, a * 0.85)
			core.visible = true; core.scale = Vector3.ONE * grow; _alpha(core, a)
		_:   # its own five slots: five points of flame out of them, the tongue ahead (cut short on some shots)
			star5.visible = true; star5.scale = Vector3.ONE * grow * _wide; star5.rotation.z = _roll * 0.35; _alpha(star5, a)
			cone.visible = true; cone.scale = Vector3(grow * _wide, grow * _wide, grow * _len * (0.6 if _cut == 0 else 1.0)); cone.rotation.z = _roll + _cut * 0.7; _alpha(cone, a * 0.9)
			core.visible = true; core.scale = Vector3.ONE * grow; _alpha(core, a)

func _alpha(mi: MeshInstance3D, a: float) -> void:
	var c: Color = _base[mi]; c.a *= a
	var m := mi.material_override
	if m is ShaderMaterial: (m as ShaderMaterial).set_shader_parameter("albedo", c)
	elif m is BaseMaterial3D: (m as BaseMaterial3D).albedo_color = c

## the layer shown most (for the checks): "star5", "star3", "jets" or "glow"
func shape() -> String:
	if not visible: return ""
	if star5.visible: return "star5"
	if star3.visible: return "star3"
	if jets.visible: return "jets"
	return "glow"

# ---- the shapes: flat cards, each its picture ----
static func _quad(s: float) -> ArrayMesh:   # a square across the barrel (facing back along it)
	return _cards([[Vector3(-s, -s, 0), Vector3(s, -s, 0), Vector3(s, s, 0), Vector3(-s, s, 0)]])
static func _cone_mesh() -> ArrayMesh:   # three cards along the barrel, 60 degrees apart, the tongue's root at the muzzle
	var cards: Array = []
	for i in 3:
		var a := PI * i / 3.0; var u := Vector3(cos(a), sin(a), 0) * 0.034
		cards.push_back([u * -1.0, u, u + Vector3(0, 0, -0.12), u * -1.0 + Vector3(0, 0, -0.12)])
	return _cards(cards)
static func _jets_mesh() -> ArrayMesh:   # two cards out to either side (the brake's ports), flat to the top
	var w := Vector3(0, 0, 0.022)
	return _cards([[Vector3(0.012, 0, 0) - w, Vector3(0.012, 0, 0) + w, Vector3(0.085, 0, 0) + w, Vector3(0.085, 0, 0) - w],
		[Vector3(-0.012, 0, 0) - w, Vector3(-0.012, 0, 0) + w, Vector3(-0.085, 0, 0) + w, Vector3(-0.085, 0, 0) - w]])
## cards of four corners each, their picture's v from the first two corners (its root) to the last two
static func _cards(cards: Array) -> ArrayMesh:
	var v := PackedVector3Array(); var uv := PackedVector2Array(); var idx := PackedInt32Array(); var nm := PackedVector3Array()
	for c: Array in cards:
		var o := v.size()
		for j in 4: v.push_back(c[j]); nm.push_back(Vector3.BACK)
		uv.push_back(Vector2(0, 0)); uv.push_back(Vector2(1, 0)); uv.push_back(Vector2(1, 1)); uv.push_back(Vector2(0, 1))
		idx.append_array([o, o + 1, o + 2, o, o + 2, o + 3])
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = v; arr[Mesh.ARRAY_NORMAL] = nm; arr[Mesh.ARRAY_TEX_UV] = uv; arr[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); return m

# ---- the pictures, drawn once ----
## a tongue of flame: from its root (v 0) to its tip (v 1), widest a third of the way, white-yellow in its middle going
## orange at its edges, rippled
static func _tongue_tex(variant: int) -> ImageTexture:
	var key := "tongue%d" % variant
	if _tex.has(key): return _tex[key]
	var W := 32; var H := 96; var img := Image.create(W, H, false, Image.FORMAT_RGBA8)
	for y in H:
		var t := (y + 0.5) / H
		var w := 0.1 + 0.75 * pow(sin(PI * minf(1.0, t * 1.15)), 0.85) * (1.0 - 0.6 * t)
		for x in W:
			var u := ((x + 0.5) / W - 0.5) * 2.0
			var rip := 0.78 + 0.22 * sin(t * (23.0 + variant * 7.0) + u * 3.0 + variant) * sin(t * 11.0 - u * 5.0 + variant * 2.0)
			var i := exp(-pow(u / maxf(0.05, w), 2.0) * 2.4) * pow(1.0 - t, 0.75) * rip
			var c := Color(1.0, 0.5, 0.12).lerp(Color(1.0, 0.97, 0.82), clampf(i * 1.5 - 0.2, 0.0, 1.0))
			img.set_pixel(x, y, Color(c.r, c.g, c.b, clampf(i * 1.3, 0.0, 1.0)))
	img.generate_mipmaps(); var tx := ImageTexture.create_from_image(img); _tex[key] = tx; return tx
## a star of n points across the muzzle (one along each slot or prong): each point narrowing out to its tip, a hot middle
static func _star_tex(n: int) -> ImageTexture:
	var key := "star%d" % n
	if _tex.has(key): return _tex[key]
	var N := 96; var img := Image.create(N, N, false, Image.FORMAT_RGBA8)
	var a0 := deg_to_rad(18.0) if n == 5 else PI * 0.5   # (as the slots and the prongs lie)
	for y in N:
		for x in N:
			var d := Vector2((x + 0.5) / N - 0.5, 0.5 - (y + 0.5) / N) * 2.0; var r := d.length(); var a := atan2(d.y, d.x)
			var i := exp(-r * r * 22.0) * 1.2
			for p in n:
				var da := wrapf(a - (a0 + TAU * p / n), -PI, PI); var along := r * cos(da); var off := absf(r * sin(da))
				if along <= 0.0: continue
				var w := 0.11 * (1.0 - along) + 0.02
				i += exp(-pow(off / w, 2.0) * 2.0) * pow(maxf(0.0, 1.0 - along), 1.3)
			var c := Color(1.0, 0.52, 0.14).lerp(Color(1.0, 0.97, 0.85), clampf(i - 0.25, 0.0, 1.0))
			img.set_pixel(x, y, Color(c.r, c.g, c.b, clampf(i, 0.0, 1.0)))
	img.generate_mipmaps(); var tx := ImageTexture.create_from_image(img); _tex[key] = tx; return tx
## the white-hot middle: a soft round glow
static func _core_tex() -> ImageTexture:
	if _tex.has("core"): return _tex["core"]
	var N := 48; var img := Image.create(N, N, false, Image.FORMAT_RGBA8)
	for y in N:
		for x in N:
			var r := Vector2((x + 0.5) / N - 0.5, (y + 0.5) / N - 0.5).length() * 2.0
			var i := exp(-r * r * 5.0) * (1.0 - smoothstep(0.8, 1.0, r))
			var c := Color(1.0, 0.9, 0.7).lerp(Color(1, 1, 1), i); c.a = i; img.set_pixel(x, y, c)
	img.generate_mipmaps(); var tx := ImageTexture.create_from_image(img); _tex["core"] = tx; return tx
