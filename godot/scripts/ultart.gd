class_name UltArt
extends RefCounted
## What the four peoples' ultimates of stage 6 look like, and how far each of them reaches (1.107.0, C-ㄷ-14, the owner's:
## "솔직히 각 종족들의 궁극기가 이펙트가 불분명하고 범위도 잘 모르겠어. 좀 눈에 띄게 해봐."). Until then each was one flat disc of one
## faint colour, and nobody could say where it ended.
## - the line (Area.mark): on whatever lies there, the ground, a stair, a wall, worked out from the picture's own depth, its
##   outer edge exactly where the ultimate ends (RealmKit.inside). It is never thinner than two dots of the picture, and has a
##   dark hem: it is read on white marble as on black rock. Yours and your side's in your people's own colour; one of theirs in
##   the game's danger red (Tele.DANGER) with a band of slanting stripes inside it, so that colour is never all that tells it;
## - within it each people's own ground: the elves' star, filled from its middle as the arrows' time comes; the dwarves' two
##   cogs, and a dashed line as far as the turret shoots; the demons' floor cracked and burning; the orcs' only the line, as far
##   as their sword's waves strike;
## - over it: the elves' starlight up to a circle in the sky, and the arrows out of that; the dwarves' wall of steam with its
##   band of runes; the demons' fire; the orc's own blood in flames about him;
## - and where the elves' would come down while yours is ready (kind "aim"): a dashed line round the place.
## Nothing is worked out here but how it looks: RealmLook (stage 6) and HeroTower (the dwarf's reward) say what stands where,
## how long it has left and whose it is.
## And one that is nobody's (class Spring, (다음 버전), C-ㄷ-16): the ring in the middle of 6-2 that mends whoever stands in it.

const KIND := {"star": 0, "dome": 1, "furnace": 2, "rage": 3, "aim": 5, "spring": 6}
## [the line, the ground within] as the screen shows them, for you and yours
const OWN := {"star": [Color("6a4dff"), Color("a9b8ff")], "dome": [Color("ffa21f"), Color("ffcf7a")], "furnace": [Color("ff6a0a"), Color("ff8a1e")],
	"rage": [Color("ffb52e"), Color("e01818")], "aim": [Color("8f74ff"), Color("efe8ff")], "spring": [Color("1fd6b0"), Color("a8fff0")]}
const FOE_IN := {"star": Color("c98bff"), "dome": Color("ffb0a0"), "furnace": Color("ff5a1e"), "rage": Color("e01818"), "aim": Color("ff5260")}
const SIDES := 72          # how many places round it what stands on its line is put on the ground at
const IN := 0.12; const OUT := 0.4   # (s) coming and going
const SHOCK := 0.42        # (s) the light that runs from its middle to its line as it begins
const TALL := {"star": 1.7, "furnace": 1.55, "rage": 0.9, "aim": 1.1, "spring": 2.0}   # (m) how high what stands on the line is: from far off, low over the ground, it is all there is to be seen of it
const SKY := 13.5          # (m) how high the elves' circle hangs (their arrows fall from there)
const PAINT := 4.5         # (m) how far up a wall the line is drawn
const DOWN := 2.5          # (m) how far under its middle it reaches (RealmKit.inside)
const LAMP := {"star": 2.2, "dome": 1.6, "furnace": 4.5}   # its own light on what stands about (the computer's own game, but for 낮음)

static var plain := false  # 낮음: the same line, less within it (whoever draws sets it)

## how far off, over level ground, something that reaches `reach` metres from `up` metres higher comes (the turret's eye)
static func flat(reach: float, up: float) -> float: return sqrt(maxf(0.0, reach * reach - up * up))

# ---------------- one ultimate ----------------
class Area extends Node3D:
	var kind := ""; var foe := false; var r := 9.0; var h := 4.0; var age := 0.0; var closing := -1.0; var done := false
	var mark: MeshInstance3D; var wall: MeshInstance3D = null; var sky: MeshInstance3D = null; var lamp: OmniLight3D = null
	var all: Array[ShaderMaterial] = []; var hs := PackedFloat32Array(); var _from := 0; var _due := 0; var _was := Vector3(INF, INF, INF); var _roof := SKY; var _k := 0.0

	## far: a second, dashed line (how far the dwarves' turret shoots)
	func _init(k: String, theirs: bool, reach: float, high: float, far := 0.0) -> void:
		kind = k; foe = theirs; r = reach; h = high; name = "Ult_" + k; top_level = true
		mark = _mi(UltArt.volume(), "mark"); mark.position.y = -DOWN; var wide := maxf(r, far) + 0.4; mark.scale = Vector3(wide, DOWN + minf(h, PAINT), wide)
		(mark.material_override as ShaderMaterial).render_priority = -40
		if TALL.has(kind): hs.resize(SIDES); hs.fill(0.0); wall = _mi(UltArt.ribbon(), "wall"); wall.custom_aabb = AABB(Vector3(-r - 1.0, -4.0, -r - 1.0), Vector3(2.0 * r + 2.0, SKY + 6.0, 2.0 * r + 2.0))
		if kind == "dome": wall = _mi(UltArt.shell(), "dome"); wall.scale = Vector3(r, h, r)
		if kind == "star": sky = _mi(UltArt.card(), "sky")
		var line: Color = Tele.DANGER if foe else OWN[kind][0]
		for m in all:
			m.set_shader_parameter("u_kind", int(KIND[kind])); m.set_shader_parameter("u_r", r); m.set_shader_parameter("u_far", far); m.set_shader_parameter("u_foe", 1.0 if foe else 0.0)
			m.set_shader_parameter("u_line", UltArt.rgb(line)); m.set_shader_parameter("u_in", UltArt.rgb(FOE_IN[kind] if foe else OWN[kind][1]))
			m.set_shader_parameter("u_tall", float(TALL.get(kind, 1.0))); m.set_shader_parameter("u_high", h); m.set_shader_parameter("u_top", minf(h, PAINT))
		if Gfx.fplus and not UltArt.plain and LAMP.has(kind):
			lamp = OmniLight3D.new(); lamp.light_color = line.lerp(Color.WHITE, 0.15); lamp.omni_range = r * 1.5; lamp.omni_attenuation = 1.2; lamp.light_energy = 0.0; lamp.shadow_enabled = false; lamp.position.y = 2.6; add_child(lamp)
	func _mi(mesh: Mesh, look: String) -> MeshInstance3D:
		var n := MeshInstance3D.new(); var m := UltArt.look(look); n.mesh = mesh; n.material_override = m; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; all.push_back(m); add_child(n); return n

	## where it is, how far it is through its warning (1: it has begun), how long it has left (s), how strongly it is drawn
	func step(at: Vector3, fill: float, left: float, dt: float, k := 1.0) -> void:
		age += dt; _k = move_toward(_k, k, dt / IN)
		if closing >= 0.0: closing += dt; done = closing >= OUT
		var on := _k * (1.0 - smoothstep(0.0, OUT, closing) if closing >= 0.0 else 1.0)
		position = at
		if TALL.has(kind): _stand(at)
		if sky != null: sky.position.y = _roof; sky.scale = Vector3(r, 1.0, r) * smoothstep(0.0, 0.5, age)
		var calm := bool(Store.settings.get("flashLess", false)); var still := bool(Store.settings.get("motionLess", false))
		if lamp != null: lamp.light_energy = float(LAMP[kind]) * on * (1.0 if calm else 0.88 + 0.12 * sin(age * 11.0) * sin(age * 7.3))
		for m in all:
			m.set_shader_parameter("u_mid", at); m.set_shader_parameter("u_k", on); m.set_shader_parameter("u_fill", fill); m.set_shader_parameter("u_left", left); m.set_shader_parameter("u_clock", age); m.set_shader_parameter("u_turn", 0.0 if still else age)
			m.set_shader_parameter("u_shock", clampf(age / SHOCK, 0.0, 1.0)); m.set_shader_parameter("u_plain", 1.0 if UltArt.plain else 0.0)
			m.set_shader_parameter("u_beat", 1.0 if calm else 0.72 + 0.28 * Tele.beat(fill if fill < 1.0 else 0.25, age))
	func close() -> void:
		if closing < 0.0: closing = 0.0
	func faded() -> bool: return _k <= 0.0
	func roof() -> float: return _roof

	## what stands on its line, on the ground there: all of it as it begins; some places of it a frame, once round, after it has moved
	func _stand(at: Vector3) -> void:
		var first := _was.x == INF
		if first and kind == "star" and Phys.raycast_static(at + Vector3(0, 1.0, 0), Vector3.UP, SKY): _roof = Phys.rh_t + 0.7   # (indoors: under the ceiling)
		if first or _was.distance_squared_to(at) > 0.0004: _due = SIDES; _was = at
		if _due <= 0: return
		for i in (SIDES if first else mini(18 if kind == "aim" else 10, _due)):
			var j := _from; _from = (_from + 1) % SIDES; _due -= 1; var a := TAU * j / SIDES
			hs[j] = clampf(Phys.ground_at(at.x + cos(a) * r, at.y + 1.6, at.z + sin(a) * r, 0.12) - at.y, -DOWN, DOWN)
		(wall.material_override as ShaderMaterial).set_shader_parameter("u_h", hs)

# ---------------- the ring that mends (6-2's middle) ----------------
## always there, so it is laid on the ground as a sheet of its own and asks nothing of the picture's depths: rings of light going out
## from its middle as a drop's do on water, thicker toward its line; and on the line a low wall of light with small crosses rising in
## it, to be seen from across the plain. Its colour is the moonwell's (6-1), which no people's ultimate has
class Spring extends Node3D:
	const HEM := 0.35; const LIE := 0.05   # (how far past its line the sheet goes; how high over the ground it lies)
	var r := 10.0; var age := 0.0; var work := 0.0; var pool: MeshInstance3D; var wall: MeshInstance3D; var all: Array[ShaderMaterial] = []

	## high: how high the ground lies at so many metres from its middle, [[metres, height], ...] from the middle outward
	func _init(reach: float, high: Array) -> void:
		r = reach; name = "Spring"
		pool = _mi(_sheet_of(high), "pool"); (pool.material_override as ShaderMaterial).render_priority = -45   # (under the ultimates' own)
		wall = _mi(UltArt.ribbon(), "wall"); wall.custom_aabb = AABB(Vector3(-r - 1.0, -1.0, -r - 1.0), Vector3(2.0 * r + 2.0, 5.0, 2.0 * r + 2.0))
		var hs := PackedFloat32Array(); hs.resize(SIDES); hs.fill(0.0); (wall.material_override as ShaderMaterial).set_shader_parameter("u_h", hs)
		for m in all:
			m.set_shader_parameter("u_kind", int(KIND.spring)); m.set_shader_parameter("u_r", r); m.set_shader_parameter("u_tall", float(TALL.spring))
			m.set_shader_parameter("u_line", UltArt.rgb(OWN.spring[0])); m.set_shader_parameter("u_in", UltArt.rgb(OWN.spring[1]))
	func _mi(mesh: Mesh, look: String) -> MeshInstance3D:
		var n := MeshInstance3D.new(); var m := UltArt.look(look); n.mesh = mesh; n.material_override = m; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; all.push_back(m); add_child(n); return n
	func _sheet_of(high: Array) -> ArrayMesh:
		var rows: Array = high.filter(func(q: Array) -> bool: return float(q[0]) < r) + [[r + HEM, float(high.back()[1])]]; var v := PackedVector3Array(); var ix := PackedInt32Array(); var n := rows.size()
		for i in SIDES + 1:
			var a := TAU * i / SIDES
			for q: Array in rows: v.push_back(Vector3(cos(a) * float(q[0]), float(q[1]) + LIE, sin(a) * float(q[0])))
		for i in SIDES:
			for j in n - 1: var o := i * n + j; ix.append_array([o, o + 1, o + n, o + 1, o + n + 1, o + n])
		var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = v; arr[Mesh.ARRAY_INDEX] = ix; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); return m
	## on: somebody is being mended in it (it shines the stronger)
	func step(on: bool, dt: float) -> void:
		age += dt; work = move_toward(work, 1.0 if on else 0.0, dt * 2.5); var still := bool(Store.settings.get("motionLess", false))
		for m in all: m.set_shader_parameter("u_clock", age); m.set_shader_parameter("u_turn", 0.0 if still else age); m.set_shader_parameter("u_fill", work); m.set_shader_parameter("u_plain", 1.0 if UltArt.plain else 0.0)

# ---------------- the arrows ----------------
## the elves' arrows as they come down, and what each leaves on the ground: all of them two meshes
class Rain extends Node3D:
	const MOST := 160; const T := 0.42
	var arrows := MultiMeshInstance3D.new(); var rings := MultiMeshInstance3D.new(); var list: Array = []
	func _init() -> void:
		name = "UltRain"; top_level = true
		for q: Array in [[arrows, UltArt.strip(), "arrow"], [rings, UltArt.card(), "ring"]]:
			var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = q[1]; mm.instance_count = MOST; mm.visible_instance_count = 0
			var n: MultiMeshInstance3D = q[0]; n.multimesh = mm; n.material_override = UltArt.look(q[2]); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.custom_aabb = AABB(Vector3(-400, -100, -400), Vector3(800, 400, 800)); n.visible = false; add_child(n)
	## one from there to here (k: how bright; w: how wide; hit: it leaves a ring)
	func fall(from: Vector3, to: Vector3, foe: bool, k := 1.0, w := 0.42, hit := true) -> void:
		if list.size() >= MOST: list.pop_front()
		list.push_back([from, to, 0.0, k, w, 1.0 if foe else 0.0, hit])
	func step(dt: float) -> void:
		if list.is_empty() and not arrows.visible: return
		for i in range(list.size() - 1, -1, -1):
			list[i][2] += dt / T
			if list[i][2] >= 1.0: list.remove_at(i)
		var n := list.size(); var j := 0; arrows.visible = n > 0; arrows.multimesh.visible_instance_count = n
		for i in n:
			var q: Array = list[i]; var a: Vector3 = q[0]; var b: Vector3 = q[1]; var c := Color(q[2], q[3], q[4], q[5])
			arrows.multimesh.set_instance_transform(i, Transform3D(Basis(b - a, Vector3(q[4], 0, 0), Vector3(0, 0, 1)), a)); arrows.multimesh.set_instance_custom_data(i, c)
			if q[6]: rings.multimesh.set_instance_transform(j, Transform3D(Basis.IDENTITY.scaled(Vector3(1.25, 1.0, 1.25)), b + Vector3(0, 0.07, 0))); rings.multimesh.set_instance_custom_data(j, c); j += 1
		rings.visible = j > 0; rings.multimesh.visible_instance_count = j

# ---------------- the warlord's blood ----------------
## the flames about an orc in his rage: a coat of them, his size (not round your own eyes: RealmLook)
static func coat(foe: bool) -> MeshInstance3D:
	var n := MeshInstance3D.new(); var m := look("coat"); n.mesh = robe(); n.material_override = m; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.top_level = true
	m.set_shader_parameter("u_foe", 1.0 if foe else 0.0); return n
## the wave his sword sends: an arc as wide as what it strikes (2.6 m), across the way it flies
static func wave(foe: bool, dark: bool) -> MeshInstance3D:
	var n := MeshInstance3D.new(); var key := "wave%d%d" % [int(foe), int(dark)]
	if not _held.has(key):
		var m := look("wave"); m.set_shader_parameter("u_foe", 1.0 if foe else 0.0); m.set_shader_parameter("u_dark", 1.0 if dark else 0.0); _held[key] = m
	if not Gfx.fplus: (_held[key] as ShaderMaterial).set_shader_parameter("exposure", Gfx.exposure(Fx.exposure))   # (kept from stage to stage, each with its own)
	n.mesh = blade(); n.material_override = _held[key]; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; return n
static var _held := {}

## one of everything here, for Rehearsal (RealmLook.first): [mesh, material(, a MultiMesh: 4 its own numbers)]
static func first(races: Array) -> Array:
	var l: Array = [[volume(), look("mark")]]
	if ["elf", "demon", "orc"].any(func(k: String) -> bool: return k in races): l.push_back([ribbon(), look("wall")])
	if "elf" in races: l.append_array([[card(), look("sky")], [strip(), look("arrow"), 5], [card(), look("ring"), 5]])
	if "dwarf" in races: l.push_back([shell(), look("dome")])
	if "orc" in races: l.append_array([[robe(), look("coat")], [blade(), look("wave")]])
	return l

# ---------------- the shapes ----------------
static var _meshes := {}
static func _made(key: String, v: PackedVector3Array, uv: PackedVector2Array, ix: PackedInt32Array, nr := PackedVector3Array()) -> ArrayMesh:
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = v; arr[Mesh.ARRAY_INDEX] = ix
	if not uv.is_empty(): arr[Mesh.ARRAY_TEX_UV] = uv
	if not nr.is_empty(): arr[Mesh.ARRAY_NORMAL] = nr
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); _meshes[key] = m; return m
## a sheet of n by k places: each (0 .. 1, 0 .. 1), joined up
static func _sheet(n: int, k: int) -> Array:
	var uv := PackedVector2Array(); var ix := PackedInt32Array()
	for i in n + 1:
		for j in k + 1: uv.push_back(Vector2(float(i) / n, float(j) / k))
	for i in n:
		for j in k: var o := i * (k + 1) + j; ix.append_array([o, o + 1, o + k + 1, o + 1, o + k + 2, o + k + 1])
	return [uv, ix]
## what the line is drawn within: a drum round it, shut above and below
static func volume() -> Mesh:
	if not _meshes.has("volume"):
		var c := CylinderMesh.new(); c.top_radius = 1.006; c.bottom_radius = 1.006; c.height = 1.0; c.radial_segments = 32; c.rings = 1
		var a := c.get_mesh_arrays(); var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		for i in v.size(): v[i].y += 0.5
		_made("volume", v, PackedVector2Array(), a[Mesh.ARRAY_INDEX])
	return _meshes.volume
## what stands on it: x the way round, y up (the shader puts it on the ground)
static func ribbon() -> Mesh:
	if not _meshes.has("ribbon"):
		var q := _sheet(SIDES, 4); var v := PackedVector3Array()
		for u: Vector2 in q[0]: v.push_back(Vector3(u.x, u.y, 0.0))
		_made("ribbon", v, q[0], q[1])
	return _meshes.ribbon
## the steam's wall: upright as high as anybody stands, and closed over the turret (a rounded box turned round), a skirt under it
static func shell() -> Mesh:
	if not _meshes.has("shell"):
		var q := _sheet(56, 16); var v := PackedVector3Array(); var nr := PackedVector3Array()
		for u: Vector2 in q[0]:
			var a := u.x * TAU; var s := (u.y - 0.06) / 0.94; var w := sin(clampf(s, 0.0, 1.0) * PI * 0.5); var y := pow(w, 0.8); var x := pow(maxf(0.0, 1.0 - pow(y, 4.0)), 0.25)
			if s < 0.0: y = -0.36; x = 1.0
			v.push_back(Vector3(cos(a) * x, y, sin(a) * x)); var n := Vector3(cos(a) * pow(x, 3.0), pow(maxf(y, 0.0), 3.0), sin(a) * pow(x, 3.0)); nr.push_back(n.normalized() if n.length() > 0.001 else Vector3.UP)
		_made("shell", v, q[0], q[1], nr)
	return _meshes.shell
## a flat square, lying (-1 .. 1 either way)
static func card() -> Mesh:
	if not _meshes.has("card"): _made("card", PackedVector3Array([Vector3(-1, 0, -1), Vector3(1, 0, -1), Vector3(-1, 0, 1), Vector3(1, 0, 1)]), PackedVector2Array(), PackedInt32Array([0, 1, 2, 1, 3, 2]))
	return _meshes.card
## a strip of two sides: x along it, y across
static func strip() -> Mesh:
	if not _meshes.has("strip"):
		var q := _sheet(6, 1); var v := PackedVector3Array()
		for u: Vector2 in q[0]: v.push_back(Vector3(u.x, u.y * 2.0 - 1.0, 0.0))
		_made("strip", v, PackedVector2Array(), q[1])
	return _meshes.strip
## a coat of flames for a body one metre tall: wide at the feet, drawn in over the head
static func robe() -> Mesh:
	if not _meshes.has("robe"):
		var q := _sheet(20, 7); var v := PackedVector3Array(); var nr := PackedVector3Array()
		for u: Vector2 in q[0]: var a := u.x * TAU; var x := lerpf(0.4, 0.17, pow(u.y, 1.6)); v.push_back(Vector3(cos(a) * x, u.y * 1.34, sin(a) * x)); nr.push_back(Vector3(cos(a), 0.18, sin(a)).normalized())
		_made("robe", v, q[0], q[1], nr)
	return _meshes.robe
## an arc across the way it flies (-z), bent back at its ends: 1.3 m to either side, thickest in its middle; the light it leaves
## behind it (y: 0 its edge, 1 the last of that light)
static func blade() -> Mesh:
	if not _meshes.has("blade"):
		var q := _sheet(20, 5); var v := PackedVector3Array()
		for u: Vector2 in q[0]:
			var a := (u.x - 0.5) * 2.35; var thick := 0.95 * pow(maxf(0.0, 1.0 - pow(absf(u.x - 0.5) * 2.0, 2.2)), 0.8); var x := 1.41 - thick * u.y
			v.push_back(Vector3(sin(a) * x, cos(a) * x - 1.05, (1.0 - cos(a)) * 0.9 + u.y * u.y * 1.5))
		_made("blade", v, q[0], q[1])
	return _meshes.blade

# ---------------- the shaders ----------------
static func rgb(c: Color) -> Vector3: return Vector3(c.r, c.g, c.b)
static var _shaders := {}
static func look(key: String) -> ShaderMaterial:
	if not _shaders.has(key):
		var sh := Shader.new(); var head := HEAD
		if key == "mark": head = HEAD.replace("cull_disabled", "cull_front, depth_test_disabled")
		elif key == "arrow": head = HEAD.replace("unshaded,", "unshaded, skip_vertex_transform,")
		sh.code = head + Gfx.ALBEDO_GLSL + SHOWS + Gfx.UNSHOW_GLSL + "#endif\n" + Gfx.SHOWN_GLSL + SHARED + str({"mark": MARK, "pool": POOL, "wall": WALL, "dome": DOME, "sky": SKY_GLSL, "arrow": ARROW, "ring": RING, "coat": COAT, "wave": WAVE}[key]).replace("$SHOW", SHOW); _shaders[key] = sh
	var m := ShaderMaterial.new(); m.shader = _shaders[key]
	if key in ["mark", "wall", "dome", "coat"]: m.set_shader_parameter("u_noise", RaceArt.noise_tex())
	if not Gfx.fplus: m.set_shader_parameter("exposure", Gfx.exposure(Fx.exposure))
	return m
## mixed into the picture as it is shown, on either renderer (Gfx.UNSHOW_GLSL, Gfx.SHOWN_GLSL): the danger red is the HUD's own.
## No uniform here may have the name of a thing of those parts' own (t, s, c, a ...): it is read there too, and on Forward+
## nothing is drawn. So each begins with u_
const HEAD := "shader_type spatial;\nrender_mode unshaded, blend_mix, depth_draw_never, cull_disabled, fog_disabled, shadows_disabled;\n"
const SHOWS := "#if CURRENT_RENDERER == RENDERER_COMPATIBILITY\nuniform float exposure = 1.0;\n"
const SHOW := """	if (a < 0.004) discard;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	ALBEDO = albedo_of(unshow(clamp(col, vec3(0.0), vec3(1.0)))); ALPHA = clamp(a, 0.0, 1.0);
#else
	vec4 mixed = shown(clamp(col, vec3(0.0), vec3(1.0)), clamp(a, 0.0, 1.0), SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX); ALBEDO = mixed.rgb; ALPHA = mixed.a;
#endif
"""
const SHARED := """
uniform int u_kind = 0; uniform float u_foe = 0.0; uniform vec3 u_line = vec3(1.0); uniform vec3 u_in = vec3(1.0);
uniform float u_r = 9.0; uniform float u_far = 0.0; uniform float u_high = 4.0; uniform float u_top = 4.0; uniform float u_tall = 1.6; uniform vec3 u_mid = vec3(0.0);
uniform float u_k = 1.0; uniform float u_fill = 1.0; uniform float u_left = 9.0; uniform float u_clock = 0.0; uniform float u_turn = 0.0; uniform float u_shock = 1.0; uniform float u_beat = 1.0; uniform float u_plain = 0.0;
const float ROUND = 6.2831853;
float of(vec2 q) { return fract(sin(dot(q, vec2(12.99, 78.23))) * 437.58); }
// one more layer over what there is
void over(inout vec3 col, inout float a, vec3 more, float b) { b = clamp(b, 0.0, 1.0); float n = b + a * (1.0 - b); col = n > 0.0001 ? (more * b + col * a * (1.0 - b)) / n : more; a = n; }
// the eight-pointed star of the elves' circle: how near its lines are; R: its points' distance from the middle
float star_of(vec2 q, float R) { float near = 9.0; for (int i = 0; i < 4; i++) { float g = (float(i) + 0.5) * 0.7853982; near = min(near, abs(abs(dot(q, vec2(cos(g), sin(g)))) - R * 0.3826834)); } return length(q) > R ? 9.0 : near; }
float bit(vec2 q, vec2 from, vec2 to) { vec2 w = q - from, e = to - from; return length(w - e * clamp(dot(w, e) / dot(e, e), 0.0, 1.0)); }
// a dwarven rune: a stem and two or three strokes off it (q: 0 .. 1 either way; which: its number): how near its strokes are
float rune(vec2 q, float which) {
	float h1 = of(vec2(which, 1.7)), h2 = of(vec2(which, 4.1)), h3 = of(vec2(which, 9.3)); float at = h3 > 0.5 ? 0.28 : 0.72; float side = at < 0.5 ? 0.44 : -0.44;
	float e = bit(q, vec2(at, 0.05), vec2(at, 0.95)); float hi = 0.95 - 0.25 * h1; e = min(e, bit(q, vec2(at, hi), vec2(at + side, hi - 0.28)));
	if (h2 > 0.3) e = min(e, bit(q, vec2(at + side, hi - 0.28), vec2(at, hi - 0.52)));
	if (h1 > 0.35) e = min(e, bit(q, vec2(at, 0.3), vec2(at + side, h2 > 0.6 ? 0.05 : 0.5)));
	if (h3 > 0.8 || h3 < 0.2) e = min(e, bit(q, vec2(at + side, 0.05), vec2(at + side, 0.95)));
	return e;
}
"""
## the line and the ground within it. What lies under this dot of the picture, and which way it faces, from the depths of it and
## of its four neighbours (of the two on each side the nearer in depth: on the edge of somebody standing before the line there
## is then no smear of it)
const MARK := """
uniform sampler2D u_deep : hint_depth_texture, filter_nearest, repeat_disable;
uniform sampler2D u_noise : filter_linear_mipmap, repeat_enable;
vec3 seen_at(vec2 suv, float d, mat4 ipm) { vec4 e = ipm * vec4(suv * 2.0 - 1.0, ndc_z(max(d, 0.000001)), 1.0); return e.xyz / e.w; }
// how far what lies there goes from dot to dot, along the picture (gx) and up it (gy), from the neighbours so many dots off
void slopes(vec2 suv, vec3 seen, float off, mat4 ipm, out vec3 gx, out vec3 gy) {
	vec2 one = off / vec2(textureSize(u_deep, 0)); vec2 ox = vec2(one.x, 0.0), oy = vec2(0.0, one.y);
	vec3 s1 = seen - seen_at(suv - ox, textureLod(u_deep, suv - ox, 0.0).r, ipm), s2 = seen_at(suv + ox, textureLod(u_deep, suv + ox, 0.0).r, ipm) - seen, s3 = seen - seen_at(suv - oy, textureLod(u_deep, suv - oy, 0.0).r, ipm), s4 = seen_at(suv + oy, textureLod(u_deep, suv + oy, 0.0).r, ipm) - seen;
	gx = (abs(s1.z) < abs(s2.z) ? s1 : s2) / off; gy = (abs(s3.z) < abs(s4.z) ? s3 : s4) / off;
}
float floor_of(vec3 gx, vec3 gy, vec3 up) { return smoothstep(0.45, 0.8, abs(dot(normalize(cross(gx, gy) * 1000.0 + vec3(0.0, 0.0, 1e-7)), up))); }
void fragment() {
	float deep = textureLod(u_deep, SCREEN_UV, 0.0).r; vec3 seen = seen_at(SCREEN_UV, deep, INV_PROJECTION_MATRIX); vec3 w = (INV_VIEW_MATRIX * vec4(seen, 1.0)).xyz; vec3 p = w - u_mid; float q = length(p.xz); float most = max(u_r, u_far);
	// (what is nearer than a metre is what you hold)
	if (deep <= 0.000001 || -seen.z < 0.95 || p.y < -2.6 || p.y > u_top || q > most + 0.6 || (u_far > 0.0 && q > u_r + 0.6 && q < u_far - 1.5)) discard;
	float part = 1.0; vec3 gx; vec3 gy;
#if CURRENT_RENDERER != RENDERER_COMPATIBILITY
	if (yard_edges > 0.5) {   // (several samples a dot: the depth on an edge is a mean of what stands before and behind it: Gfx.SHOWN_GLSL's sh_fog_m)
		vec2 one = 1.0 / vec2(textureSize(u_deep, 0)); vec4 n = vec4(textureLod(u_deep, SCREEN_UV + vec2(one.x, 0.0), 0.0).r, textureLod(u_deep, SCREEN_UV - vec2(one.x, 0.0), 0.0).r, textureLod(u_deep, SCREEN_UV + vec2(0.0, one.y), 0.0).r, textureLod(u_deep, SCREEN_UV - vec2(0.0, one.y), 0.0).r);
		float low = min(min(n.x, n.y), min(n.z, n.w)), top = max(max(n.x, n.y), max(n.z, n.w));
		if (deep > low && deep < top && top > low * 1.2 + 0.000002) { part = 1.0 - (deep - low) / (top - low); deep = low; seen = seen_at(SCREEN_UV, deep, INV_PROJECTION_MATRIX); w = (INV_VIEW_MATRIX * vec4(seen, 1.0)).xyz; p = w - u_mid; q = length(p.xz); }
	}
#endif
	slopes(SCREEN_UV, seen, 2.0, INV_PROJECTION_MATRIX, gx, gy); vec3 up = (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz;
	vec3 out_way = (VIEW_MATRIX * vec4(p.x / max(q, 0.01), 0.0, p.z / max(q, 0.01), 0.0)).xyz; float px = clamp(abs(dot(out_way, gx)) + abs(dot(out_way, gy)), 0.002, 0.7);   // (how far out one dot of the picture goes here, m)
	float flat_ = floor_of(gx, gy, up);
	if (u_plain < 0.5 && flat_ < 0.99) { slopes(SCREEN_UV, seen, 9.0, INV_PROJECTION_MATRIX, gx, gy); flat_ = max(flat_, floor_of(gx, gy, up)); }   // (the low edge of a flagstone is no wall: seen from a little farther off it is flat)
	float in_ = u_r - q;   // how far within the line it is
	vec3 col = vec3(0.0); float a = 0.0; float ang = atan(p.z, p.x) / ROUND; float inside = smoothstep(-px, 0.0, in_); float fine = clamp(log2(px * 40.0), 0.0, 6.0);
	float thin = u_kind == 5 ? 0.09 : (u_kind == 3 ? 0.14 : 0.18); float wide = max(thin, (u_kind == 5 ? 1.6 : 2.4) * px); vec3 dark = u_line * 0.16;
	if (in_ > -1.0) {
		if (u_kind == 0) {
			vec2 g = p.xz / u_r; float tu = u_turn * 0.2; g = vec2(g.x * cos(tu) - g.y * sin(tu), g.x * sin(tu) + g.y * cos(tu)); float gp = px / u_r; float lw = max(0.0055, 0.9 * gp); float gl = length(g);
			float falling = step(1.0, u_fill); float rim = u_fill * u_r;   // the warning: filled out from the middle in the time there is left
			over(col, a, u_line, inside * flat_ * (falling > 0.5 ? 0.30 : (q < rim ? 0.42 : 0.12)));
			over(col, a, vec3(0.94, 0.97, 1.0), (1.0 - falling) * inside * smoothstep(0.55 + px, 0.0, abs(rim - q)) * 0.8);
			float lines = min(star_of(g, 0.86), min(abs(gl - 0.86), min(abs(gl - 0.93), abs(gl - 0.329)))); float lit = 1.0 - smoothstep(lw, lw + gp * 1.2, lines);
			float tick = step(0.86, gl) * step(gl, 0.93) * step(0.62, fract(ang * 48.0 + tu * 7.64)); lit = max(lit, 0.7 * tick);
			float come = smoothstep(0.0, 0.35, u_clock) * inside * flat_; over(col, a, u_line, come * (0.45 * exp(-lines * 34.0) + 0.75 * (1.0 - smoothstep(lw * 1.7, lw * 1.7 + gp * 1.5, lines))));
			over(col, a, mix(u_in, vec3(1.0), 0.7), come * lit * 0.95);
			if (u_plain < 0.5) { vec2 cell = floor(w.xz / 0.7); float hh = of(cell); vec2 o = abs(fract(w.xz / 0.7) - 0.5 - 0.3 * (vec2(of(cell + 3.1), of(cell + 7.7)) - 0.5)); float blink = pow(0.5 + 0.5 * sin(u_clock * (4.0 + 6.0 * hh) + hh * 40.0), 6.0); over(col, a, vec3(1.0), inside * flat_ * blink * (1.0 - smoothstep(0.0, 0.05 + px, min(o.x, o.y) + 0.35 * max(o.x, o.y))) * 0.9 * falling); }
		} else if (u_kind == 1) {
			over(col, a, u_in, inside * flat_ * 0.12);
			float tw = u_turn * 0.018; float teeth = step(0.5, fract((ang + tw) * 36.0));
			float cog = smoothstep(0.36 - px, 0.36, in_) * (1.0 - smoothstep(0.62 + 0.26 * teeth, 0.62 + 0.26 * teeth + px, in_));
			float q2 = q / u_r; float gp = px / u_r; float teeth2 = step(0.5, fract((ang - tw * 2.2) * 20.0)); float cog2 = smoothstep(0.50 - gp, 0.50, q2) * (1.0 - smoothstep(0.545 + 0.05 * teeth2, 0.545 + 0.05 * teeth2 + gp, q2));
			over(col, a, dark, inside * flat_ * 0.35 * max(smoothstep(0.24, 0.36, in_) * (1.0 - smoothstep(0.9, 1.05, in_)), smoothstep(0.47, 0.5, q2) * (1.0 - smoothstep(0.61, 0.64, q2))));
			over(col, a, mix(u_line, vec3(1.0, 0.95, 0.8), 0.25), inside * flat_ * max(cog, 0.75 * cog2) * 0.85);
			if (u_plain < 0.5) { float mist = textureLod(u_noise, vec2(ang * 4.0, q * 0.12 - u_clock * 0.09), fine).b; over(col, a, vec3(0.93, 0.97, 1.0), inside * flat_ * smoothstep(0.42, 0.85, mist) * 0.34 * smoothstep(u_r, u_r * 0.3, in_)); }
		} else if (u_kind == 2) {
			vec4 n = textureLod(u_noise, w.xz * 0.15, fine * 0.7); float beat = fract(q / u_r - u_clock * 0.62); float wave = smoothstep(0.55, 1.0, beat) * (1.0 - smoothstep(0.97, 1.0, beat));   // (a wave of heat out from him, over and over)
			float gone = q - u_r * 1.04 * u_shock; float open = 1.0 - smoothstep(0.0, 0.4, gone);
			over(col, a, vec3(0.085, 0.018, 0.012), inside * flat_ * open * 0.66);
			float crack = 1.0 - smoothstep(0.05, 0.05 + 0.075 + px * 0.12, n.a); if (u_plain < 0.5) crack = max(crack, 0.55 * (1.0 - smoothstep(0.04, 0.14 + px * 0.3, textureLod(u_noise, w.xz * 0.43 + 0.31, fine).a)) * smoothstep(0.9, 0.2, n.a) * step(0.4, n.g + 0.3 * n.b)); float halo = 1.0 - smoothstep(0.0, 0.62, n.a); float heat = 0.62 + 0.38 * n.b + 0.8 * wave;
			over(col, a, u_line * 0.95, inside * flat_ * open * halo * (0.34 + 0.4 * wave)); over(col, a, mix(u_in, vec3(1.0, 0.93, 0.55), clamp(heat - 0.45, 0.0, 1.0)), inside * flat_ * open * crack * clamp(heat, 0.0, 1.0) * 0.97);
		} else if (u_kind == 3) {
			float each = fract(ang * 40.0 + u_turn * 0.05) - 0.5; float cut = (in_ - 0.3) / 0.62; float tooth = abs(each) * 2.0; float fang = step(0.0, cut) * step(cut, 1.0) * (1.0 - smoothstep(0.0, px * 1.2 + 0.05, tooth - (1.0 - cut) * 0.62));
			over(col, a, u_in, inside * mix(0.4, 1.0, flat_) * fang * 0.85);
		}
		// the light that runs out to the line as it begins
		if (u_kind != 5 && u_kind != 0 && u_shock < 1.0) { float gap = abs(q - u_r * u_shock); over(col, a, mix(u_line, vec3(1.0), 0.45), inside * flat_ * (1.0 - smoothstep(0.0, 0.9 + px, gap)) * (1.0 - u_shock * 0.6) * 0.9); }
		// one of theirs: stripes within the line
		if (u_foe > 0.5) { float run = fract((ang * ROUND * u_r + in_ * 1.1) / 1.15 - u_turn * 0.45); float in2 = smoothstep(wide, wide + 0.05 + px, in_) * (1.0 - smoothstep(wide + 0.95, wide + 1.05 + px, in_)); over(col, a, u_line, in2 * mix(0.5, 1.0, flat_) * smoothstep(0.5, 0.5 + px + 0.03, abs(run - 0.5) * 2.0) * 0.72); }
		float broken = u_kind == 5 ? smoothstep(0.30, 0.30 + clamp(px * 0.6, 0.02, 0.3), abs(fract(ang * floor(u_r * 3.4) + u_turn * 0.08) - 0.5) * 2.0) : 1.0;
		over(col, a, u_line, inside * exp(-in_ / (u_kind == 3 ? 0.5 : 0.85)) * (u_kind == 5 ? 0.12 : 0.5));
		float hem = max(thin * 0.75, 1.2 * px); over(col, a, dark, (1.0 - smoothstep(hem * 0.5, hem, abs(in_ - wide * 0.5) - wide * 0.5)) * 0.62 * broken);
		over(col, a, mix(u_line, vec3(1.0), 0.12 + 0.5 * (1.0 - smoothstep(0.0, 0.5, abs(in_ / wide - 0.5)))), smoothstep(-px * 0.5, px * 0.5, in_) * (1.0 - smoothstep(wide, wide + px, in_)) * broken * mix(1.0, u_beat, u_foe));
	} else {   // how far the dwarves' turret shoots: a dashed line, the ground within it left as it is
		float gap = u_far - q; float w2 = max(0.13, 2.0 * px); float dash = smoothstep(0.42, 0.42 + clamp(px * 0.4, 0.02, 0.3), abs(fract(ang * floor(u_far * 1.6) + u_turn * 0.03) - 0.5) * 2.0);
		over(col, a, dark, (1.0 - smoothstep(0.5, 1.0, (abs(gap - w2 * 0.5) - w2 * 0.5) / max(0.1, 1.2 * px))) * 0.5 * dash); over(col, a, mix(u_line, vec3(1.0), 0.25), smoothstep(-px * 0.5, px * 0.5, gap) * (1.0 - smoothstep(w2, w2 + px, gap)) * dash * 0.9);
	}
	a *= u_k * part;
$SHOW
}
"""
## the ground within the ring that mends (a sheet of its own: class Spring)
const POOL := """
varying vec2 at;
void vertex() { at = VERTEX.xz; }
void fragment() {
	float q = length(at); float in_ = u_r - q; float px = clamp(fwidth(q), 0.002, 0.7); float inside = smoothstep(-px, 0.0, in_); vec3 col = vec3(0.0); float a = 0.0; float wide = max(0.22, 2.4 * px);
	over(col, a, u_line, inside * (0.10 + 0.05 * u_fill + 0.30 * exp(-in_ / 1.3)));
	if (u_plain < 0.5) {   // (rings going out over it, one after the other)
		float beat = fract(q / 3.3 - u_turn * 0.30); float crest = smoothstep(0.72, 0.965, beat) * (1.0 - smoothstep(0.965, 1.0, beat)); over(col, a, u_in, inside * crest * (0.22 + 0.24 * u_fill) * smoothstep(0.2, 2.2, q) * smoothstep(1.2, 0.35, px));
	}
	float hem = max(0.16, 1.2 * px); over(col, a, u_line * 0.14, (1.0 - smoothstep(hem * 0.5, hem, abs(in_ - wide * 0.5) - wide * 0.5)) * 0.6);
	over(col, a, mix(u_in, vec3(1.0), 0.25), smoothstep(-px * 0.5, px * 0.5, in_) * (1.0 - smoothstep(wide, wide + px, in_)) * 0.95);
$SHOW
}
"""
## what stands on it: the elves' starlight, the demons' fire; a low red haze for the orcs', short dashes where the elves' would be
const WALL := """
uniform sampler2D u_noise : filter_linear_mipmap, repeat_enable;
uniform float u_h[72];
varying vec2 at; varying float up;
void vertex() {
	int i = int(floor(VERTEX.x * 72.0 + 0.5)); if (i >= 72) i -= 72; float g = VERTEX.x * ROUND; at = VERTEX.xy; float tall = u_kind == 0 ? 13.5 : u_tall;
	float y = u_kind == 0 ? pow(VERTEX.y, 2.2) * tall : VERTEX.y * tall; up = y; float r_ = u_r - (u_kind == 0 ? 0.0 : 0.12);
	VERTEX = vec3(cos(g) * r_, u_h[i] * (1.0 - clamp(y / 6.0, 0.0, 1.0)) + y, sin(g) * r_); NORMAL = vec3(cos(g), 0.0, sin(g));
}
void fragment() {
	vec3 col; float a; float far_ = u_r * ROUND;
	if (u_kind == 0) {
		float ray = texture(u_noise, vec2(at.x * 5.0 + u_clock * 0.02, u_clock * 0.03)).b; float ray2 = texture(u_noise, vec2(at.x * 17.0 - u_clock * 0.05, 0.37 + u_clock * 0.02)).b; float rays = smoothstep(0.35, 0.8, ray) * 0.6 + smoothstep(0.45, 0.8, ray2) * 0.6;
		float low = pow(clamp(1.0 - up / u_tall, 0.0, 1.0), 1.5); float high = 0.16 * rays * (1.0 - smoothstep(9.0, 13.5, up)) * step(0.001, up);
		a = (low * (0.42 + 0.5 * rays) + high) * smoothstep(0.0, 0.4, u_clock); col = mix(u_line, mix(u_in, vec3(1.0), 0.4), clamp(rays * 0.7 + 0.25 * low, 0.0, 1.0));
		if (u_plain < 0.5) { vec2 cell = vec2(floor(at.x * far_ / 0.8), floor(up / 0.8 - u_clock * 1.6)); float hh = of(cell); vec2 o = abs(vec2(fract(at.x * far_ / 0.8), fract(up / 0.8 - u_clock * 1.6)) - 0.5); float speck = step(0.8, hh) * (1.0 - smoothstep(0.02, 0.09, min(o.x, o.y) + 0.45 * max(o.x, o.y))); a = max(a, speck * 0.9 * (1.0 - smoothstep(3.0, 7.0, up))); col = mix(col, vec3(1.0), speck); }
	} else if (u_kind == 5) {
		float dash = smoothstep(0.30, 0.42, abs(fract(at.x * floor(u_r * 3.4) + u_turn * 0.08) - 0.5) * 2.0); a = dash * (0.18 + 0.82 * pow(1.0 - at.y, 1.3)); col = mix(u_line, u_in, pow(1.0 - at.y, 2.0));
	} else if (u_kind == 3) {
		float haze = texture(u_noise, vec2(at.x * 14.0 + u_clock * 0.01, at.y * 0.25 - u_clock * 0.35)).b; float low = 1.0 - at.y;
		a = low * low * (0.34 + 0.75 * smoothstep(0.35, 0.8, haze)) * 0.8; col = mix(u_in, u_line, low * low * low);
	} else if (u_kind == 6) {   // (the ring that mends: low on its line, small crosses rising out of it)
		float low = 1.0 - at.y; a = (low * low * 0.42 + 0.5 * smoothstep(0.9, 1.0, low)) * (0.8 + 0.2 * u_fill); col = mix(u_line, u_in, low * 0.75);
		float many = floor(far_ / 0.95); vec2 g = vec2(at.x * many, up / 0.95 - u_turn * 0.42); vec2 cell = floor(g); vec2 o = abs(fract(g) - 0.5); float aa = clamp(fwidth(g.y) * 0.7, 0.004, 0.2);
		float sign_ = step(0.58, of(vec2(mod(cell.x, many), cell.y))) * max((1.0 - smoothstep(0.065, 0.065 + aa, o.x)) * (1.0 - smoothstep(0.21, 0.21 + aa, o.y)), (1.0 - smoothstep(0.065, 0.065 + aa, o.y)) * (1.0 - smoothstep(0.21, 0.21 + aa, o.x)));
		over(col, a, vec3(0.94, 1.0, 0.98), sign_ * (1.0 - smoothstep(0.55, 1.0, at.y)) * (0.62 + 0.38 * u_fill) * smoothstep(1.2, 5.0, length(VERTEX)));   // (not in your face as you fight on its line)
	} else {
		float lick = texture(u_noise, vec2(at.x * 11.0, at.y * 0.32 - u_clock * 0.85)).b; float slow = texture(u_noise, vec2(at.x * 4.0 + 0.3, at.y * 0.16 - u_clock * 0.45)).r;
		float tongue = 0.18 + 0.95 * lick * (0.55 + 0.75 * slow); float body = smoothstep(at.y - 0.06, at.y + 0.22, tongue); float hot = smoothstep(at.y, at.y + 0.6, tongue);
		a = body * (0.94 - 0.35 * at.y) * smoothstep(0.0, 0.25, u_clock) * (1.0 - smoothstep(0.75, 1.0, at.y)); col = mix(mix(vec3(0.62, 0.05, 0.01), u_line, smoothstep(0.0, 0.45, hot)), mix(u_in, vec3(1.0, 0.92, 0.5), 0.6), smoothstep(0.45, 1.0, hot));
	}
	if (u_foe > 0.5) col = mix(col, u_line * (0.55 + 0.6 * max(col.r, max(col.g, col.b))), 0.55);
	a *= u_k;
$SHOW
}
"""
## the dwarves' wall of steam, with their runes going round it over everybody's heads
const DOME := """
uniform sampler2D u_noise : filter_linear_mipmap, repeat_enable;
varying vec3 at; varying vec2 way;
void vertex() { at = VERTEX * vec3(u_r, u_high, u_r); way = UV; }
void fragment() {
	float nv = abs(dot(normalize(NORMAL), VIEW)); float rim = pow(1.0 - nv, 2.2); float far_ = u_r * ROUND; bool within = FRONT_FACING;   // (its sheet is wound the other way round: Godot's front is the inside of it)
	float rising = clamp(u_clock / 0.5, 0.0, 1.0); float edge = mix(-0.5, u_high + 0.4, rising * rising * (3.0 - 2.0 * rising)); float there = 1.0 - smoothstep(edge - 0.5, edge, at.y); float seam = (1.0 - smoothstep(0.0, 0.5, abs(at.y - edge + 0.2))) * step(rising, 0.999);
	float mist = texture(u_noise, vec2(way.x * 5.0 + u_clock * 0.012, at.y * 0.11 - u_clock * 0.16)).b; float fine = u_plain > 0.5 ? 0.5 : texture(u_noise, vec2(way.x * 13.0 - u_clock * 0.02, at.y * 0.23 - u_clock * 0.33)).b; float steam = smoothstep(0.34, 0.8, mist * 0.65 + fine * 0.4);
	float thin = within ? 0.6 : mix(1.0, 0.12, smoothstep(0.66, 0.92, nv));   // (from without next to nothing before the middle: the turret and whoever stands by it are seen as they are; from within thinner all round: what you aim at is beyond it)
	float low = 1.0 - smoothstep(0.0, 1.5, at.y); float body = (0.10 + 0.34 * steam) * mix(0.55, 1.0, low) * mix(1.0, thin, 0.7) + 0.30 * low * low + 0.42 * rim;
	body *= mix(0.95, 0.72, clamp(at.y / u_high, 0.0, 1.0)); vec3 col = mix(vec3(0.70, 0.80, 0.90), vec3(1.0), steam); float a = body; col = mix(col, u_foe > 0.5 ? u_line : u_in, u_foe > 0.5 ? 0.5 : 0.28 + 0.35 * low);
	// the ribs of it, and the band
	float ribs = abs(fract(way.x * 12.0) - 0.5) * far_ / 12.0; over(col, a, mix(u_line, vec3(1.0), 0.15), (1.0 - smoothstep(0.02, 0.09, ribs)) * 0.38 * thin * (1.0 - smoothstep(4.2, 6.6, at.y)));
	float base = u_high * 0.335; float tall = u_high * 0.105; float y = (at.y - base) / tall; float count = 40.0; float along = way.x * count + u_turn * 0.32; float which = mod(floor(along), count); vec2 q = vec2((fract(along) - 0.5) * (far_ / count) / tall + 0.5, y);
	if (y > -0.42 && y < 1.42) {
		over(col, a, mix(vec3(0.16, 0.09, 0.03), vec3(0.2, 0.02, 0.03), u_foe), thin * 0.34);
		float trims = min(abs(y + 0.36), abs(y - 1.36)); over(col, a, u_line, thin * (1.0 - smoothstep(0.03, 0.09, trims)) * 0.9);
		if (!within) q.x = 1.0 - q.x;   // (read from without as from within)
		if (q.x > -0.02 && q.x < 1.02 && y > -0.1 && y < 1.1) { float near = rune(clamp(q, 0.0, 1.0), which); over(col, a, u_line, thin * (1.0 - smoothstep(0.05, 0.26, near)) * 0.6); over(col, a, mix(u_line, vec3(1.0, 0.97, 0.85), 0.65), thin * (1.0 - smoothstep(0.055, 0.1, near))); }
	}
	over(col, a, vec3(1.0, 0.97, 0.9), seam * 0.9); a = min(a * there * u_k, 0.93);
$SHOW
}
"""
## the circle in the sky
const SKY_GLSL := """
varying vec2 at;
void vertex() { at = VERTEX.xz; }
void fragment() {
	float gl = length(at); float gp = clamp(fwidth(gl), 0.0005, 0.08); float lw = max(0.008, 0.9 * gp); float t1 = u_turn * 0.35, t2 = -u_turn * 0.6; vec2 g1 = vec2(at.x * cos(t1) - at.y * sin(t1), at.x * sin(t1) + at.y * cos(t1)); vec2 g2 = vec2(at.x * cos(t2) - at.y * sin(t2), at.x * sin(t2) + at.y * cos(t2));
	float near = min(min(abs(gl - 0.97), abs(gl - 0.88)), min(star_of(g1, 0.88), min(star_of(g2, 0.5), abs(gl - 0.5)))); float lit = 1.0 - smoothstep(lw, lw + gp * 1.3, near); float halo = exp(-near * 26.0) * 0.5;
	float tick = step(0.88, gl) * step(gl, 0.97) * step(0.5, fract(atan(g1.y, g1.x) / ROUND * 40.0)); lit = max(lit, 0.75 * tick); float in_ = 1.0 - smoothstep(0.97, 0.985 + gp, gl);
	vec3 col = mix(u_line, mix(u_in, vec3(1.0), 0.55), clamp(lit + 0.4 * halo, 0.0, 1.0)); float a = in_ * clamp(0.20 + halo * 0.8 + lit * 0.95, 0.0, 0.97) * u_k;
$SHOW
}
"""
## an arrow: the light it leaves all the way down, going from the top. (It sets its own corners, turned to your eye: VERTEX, not
## POSITION, or Rehearsal would leave it out)
const ARROW := """
varying vec2 at; varying float age; varying float bright; varying float theirs;
void vertex() {
	vec3 top = MODEL_MATRIX[3].xyz; vec3 way = MODEL_MATRIX[0].xyz; vec3 eye = INV_VIEW_MATRIX[3].xyz; float w = INSTANCE_CUSTOM.z * max(1.0, distance(top + way, eye) / 16.0);
	vec3 dir = normalize(way + vec3(0.0, -0.00001, 0.0)); vec3 p = top + way * VERTEX.x; vec3 side = cross(dir, eye - p); side = length(side) > 0.0001 ? normalize(side) : vec3(1.0, 0.0, 0.0); p += side * VERTEX.y * w * mix(0.55, 1.0, VERTEX.x);
	float by = distance(top + way * clamp(dot(eye - top, way) / dot(way, way), 0.0, 1.0), eye);   // (one that passes right by your eye, or strikes you: no white sheet before it)
	at = VERTEX.xy; age = INSTANCE_CUSTOM.x; bright = INSTANCE_CUSTOM.y * smoothstep(0.9, 2.4, by); theirs = INSTANCE_CUSTOM.w; VERTEX = (VIEW_MATRIX * vec4(p, 1.0)).xyz;
}
void fragment() {
	float across = 1.0 - abs(at.y); float tail = age * 1.35 - 0.2; float along = smoothstep(tail - 0.22, tail + 0.12, at.x) * mix(0.45, 1.0, at.x); float core = smoothstep(0.52, 0.86, across); float halo = pow(across, 1.5);
	float a = bright * along * (1.0 - age * age) * max(core * 0.98, halo * 0.8); vec3 tint = theirs > 0.5 ? vec3(1.0, 0.24, 0.34) : vec3(0.50, 0.38, 1.0); vec3 col = mix(tint, vec3(1.0, 0.99, 1.0), core * (0.65 + 0.35 * at.x));
$SHOW
}
"""
## what an arrow leaves where it lands: a ring running out, and the flash of a star
const RING := """
varying vec2 at; varying float age; varying float bright; varying float theirs;
void vertex() { at = VERTEX.xz; age = INSTANCE_CUSTOM.x; bright = INSTANCE_CUSTOM.y; theirs = INSTANCE_CUSTOM.w; }
void fragment() {
	float gl = length(at); float gp = fwidth(gl); float out_ = mix(0.12, 0.9, 1.0 - (1.0 - age) * (1.0 - age)); float ring = 1.0 - smoothstep(0.05, 0.1 + gp, abs(gl - out_)); vec2 o = abs(at);
	float flash = pow(1.0 - age, 2.0) * (1.0 - smoothstep(0.0, 1.0, gl)) * (1.0 - smoothstep(0.0, 0.16 + gp, min(o.x, o.y) * (1.0 + 2.0 * gl))); float a = bright * max(ring * (1.0 - age) * 0.95, flash);
	vec3 tint = theirs > 0.5 ? vec3(1.0, 0.28, 0.36) : vec3(0.52, 0.40, 1.0); vec3 col = mix(tint, vec3(1.0), clamp(flash * 1.4 + 0.25 * ring, 0.0, 1.0));
$SHOW
}
"""
const COAT := """
uniform sampler2D u_noise : filter_linear_mipmap, repeat_enable;
varying vec2 way;
void vertex() { way = UV; }
void fragment() {
	float nv = abs(dot(normalize(NORMAL), VIEW)); float side = 0.30 + 0.70 * smoothstep(0.75, 0.15, nv); float lick = texture(u_noise, vec2(way.x * 2.0, way.y * 0.42 - u_clock * 0.95)).b; float slow = texture(u_noise, vec2(way.x + 0.4, way.y * 0.2 - u_clock * 0.5)).r;
	float tongue = 0.12 + 1.05 * lick * (0.5 + 0.8 * slow); float body = smoothstep(way.y - 0.08, way.y + 0.26, tongue); float hot = smoothstep(way.y, way.y + 0.7, tongue);
	float a = body * side * (0.9 - 0.3 * way.y) * smoothstep(0.0, 0.08, way.y) * u_k; vec3 col = mix(mix(vec3(0.34, 0.0, 0.02), vec3(0.93, 0.06, 0.07), smoothstep(0.0, 0.5, hot)), vec3(1.0, 0.62, 0.28), smoothstep(0.55, 1.0, hot) * (1.0 - 0.6 * u_foe));
$SHOW
}
"""
const WAVE := """
uniform float u_dark = 0.0;
varying vec2 way;
void vertex() { way = UV; }
void fragment() {
	float ends = 1.0 - pow(abs(way.x - 0.5) * 2.0, 5.0); float front = 1.0 - way.y; float edge = smoothstep(0.70, 0.90, front); float body = front * front; float a = ends * max(edge, 0.85 * body) * u_k;
	vec3 tint = u_foe > 0.5 ? vec3(1.0, 0.16, 0.24) : vec3(1.0, 0.10, 0.05); vec3 col = mix(tint * (0.6 + 0.4 * front), u_dark > 0.5 ? vec3(1.0, 0.62, 0.12) : vec3(1.0, 0.90, 0.70), edge); if (u_dark > 0.5) col = mix(vec3(0.05, 0.0, 0.02), col, max(edge, 0.25));
$SHOW
}
"""
