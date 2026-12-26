class_name Rehearsal
extends Node3D
## What is drawn for the first time holds the whole game up while its shaders are made: a tenth of a second to a second on a
## weak computer, and in a fight that is the first shot, the first bar over an enemy hit, the first thing dropped. So as a
## stage begins, behind its briefing, one of every look in it is drawn far under the ground, too small to see: what is there,
## in sight or not, what is there but hidden, and what only comes with something that happens (each class's first()). A few
## looks a frame, so that the briefing answers meanwhile. The computer's own game only (1.105.0, the owner's C-23: "렉이
## 안걸리고 낮은 사양에서도 원활하게 돌아가도록"); the browser's, and the rest, keep what they had (Fx.unseen).
##
## A look is a material by what its shaders are made by: a shader of our own, or a ready-made material's switches (not its
## colours, numbers and pictures); drawn one at a time or many at once. The light renderer (OpenGL) makes one more for what a
## lamp reaches, so there each is drawn twice, within a lamp's reach and out of every lamp's. The fine one (Forward+) makes
## one for each way a mesh keeps its corners (its format), so there that is a part of the look.

const FRAMES := 3      # each is drawn this many frames
const A_FRAME := 5     # so many looks are begun a frame, fewer while the frames are long (count())
const DEPTH := -600.0
const SMALL := 0.001
const EVERYWHERE := AABB(Vector3(-16384000, -16384000, -16384000), Vector3(32768000, 32768000, 32768000))   # (16 km either way, at that size)

static var kept := {}  # look: a ready-made material like it, never let go: its shaders go with the last material made like it, and the next would have to make them again
static var _names := PackedStringArray()
static var _box := BoxMesh.new()
static var _tris := {}
# what a corner is told of, in the ways that are met with (tri()): what has no shape yet as a stage begins gets one of the first four
const LINE := Mesh.ARRAY_FORMAT_VERTEX | Mesh.ARRAY_FORMAT_COLOR | Mesh.ARRAY_FORMAT_TEX_UV   # a beam, a trail, a fire
const FLAT := Mesh.ARRAY_FORMAT_VERTEX | Mesh.ARRAY_FORMAT_TEX_UV                              # the holes shots leave
const STREAK := Mesh.ARRAY_FORMAT_VERTEX | Mesh.ARRAY_FORMAT_COLOR                             # a toy dart's streak
const BODY := Mesh.ARRAY_FORMAT_VERTEX | Mesh.ARRAY_FORMAT_NORMAL | Mesh.ARRAY_FORMAT_COLOR    # the darts and the tacks themselves
const PATCH := BODY | Mesh.ARRAY_FORMAT_TEX_UV                                                 # merged boxes; a puddle
const ART := PATCH | Mesh.ARRAY_FORMAT_TEX_UV2                                                 # an ArtKit's
const PUFF := LINE | Mesh.ARRAY_FORMAT_TEX_UV2                                                 # the chalk's cloud
const BAND := BODY | Mesh.ARRAY_FORMAT_CUSTOM0 | Mesh.ARRAY_CUSTOM_RGB_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT   # a rubber band

var left: Array = []   # still to be drawn: [mesh, material, layers, shadow, many], or [a number or a word in the scene]
var out: Array = []    # being drawn: [node, frames left]
var told := {}         # the looks this stage has had
var shown := 0         # (for the checks)
var lamp: OmniLight3D = null   # a lamp before your eye that lights nothing: what is drawn "within a lamp's reach" is in its

## a stage has begun (root: what everything in it hangs from): gone through with the first step, when it all stands there
func begin(root: Node, g) -> void:
	clear(); _root = root; _game = g; _at = Time.get_ticks_msec()   # (the first frame is one to go by too: a stage's own first picture, 1.106.0)
	if root.get("v3") != null: root.v3.ready_body()   # (you as 3인칭 shows you: made here, not as the fight begins)
	if lamp == null and not Gfx.fplus:
		lamp = OmniLight3D.new(); lamp.omni_range = 0.01; lamp.light_energy = 0.001; lamp.position = Vector3(0, 0, -1.0)
		(root.cam if root.get("cam") != null else self).add_child(lamp)
var _root: Node = null; var _game = null

## everything in the stage that has a look of its own, those first that a fight begins with. Each material as this game makes it
## once the thing it is on stands in the scene (World._flush_fresh: three.js's rules, and who casts and takes the moon's shadow)
func _gather() -> void:
	var root := _root; var g = _game; _root = null; _game = null
	var firsts: Array = []; var on := MeshInstance3D.new()
	for who in [g.fx, g.proj, g.loot, g.enemies, g.guns] + ([g.rm.look] if g.rm != null else []) + ([g.world.ruins] if g.world.ruins != null else []): firsts.push_back([who in g.world.caster_roots, who.first()])
	g.world._flush_fresh()   # (what they put into the scene for it, too)
	for f: Array in firsts:
		for q: Array in f[1]:
			on.material_override = q[1]; Gfx.three_like(on)
			if f[0]: MoonShadow.no_receive(on)
			for l: int in [1, 1 | 1 << (MoonShadow.CASTER - 1)]: _add(q[0], q[1], l, GeometryInstance3D.SHADOW_CASTING_SETTING_ON, 0 if q.size() < 3 else (int(q[2]) if Gfx.fplus else 1))
	on.free()
	var num := HpBar.number(); num.text = "0"; _word(num); num.free()
	var go: Array[Node] = [root]
	while not go.is_empty():
		var n: Node = go.pop_back()
		if n == self or (n is SubViewport and (n as SubViewport).own_world_3d): continue
		go.append_array(n.get_children(true))
		if n is Label3D: _word(n)
		elif n is GeometryInstance3D: _of(n)

func clear() -> void:
	for q: Array in out: (q[0] as Node).queue_free()
	for q: Array in left:
		if q.size() == 1: (q[0] as Node).free()
	out.clear(); left.clear(); told.clear(); shown = 0; _at = 0; _long = 0; _root = null; _game = null
	if lamp != null: lamp.visible = false
func _exit_tree() -> void: clear()

func busy() -> bool: return _root != null or not left.is_empty() or not out.is_empty()

## how many looks to begin in a frame when the last one took so long (ms): the first time after the game is installed every one
## of them has its shaders made, and the briefing should still answer
static func count(ms: int) -> int: return A_FRAME if ms < 50 else (2 if ms < LONG else 1)
var _at := 0
## how far it is, 0 to 1, for the briefing to tell (Ui.making, 1.106.0): only where the shaders are being made, which a few
## frames that long show; made before, all of it is over in a second, and nothing is told. Below 0: nothing to tell
const LONG := 150      # ms
var _long := 0         # frames that long so far
func share() -> float: return -1.0 if _long < 2 or left.is_empty() else shown / float(shown + left.size())

## each frame, whatever the game is doing
func step() -> void:
	if not busy(): return
	if _root != null: _gather()
	for i in range(out.size() - 1, -1, -1):
		out[i][1] -= 1
		if out[i][1] < 0: (out[i][0] as Node).queue_free(); out.remove_at(i)
	var now := Time.get_ticks_msec(); var n := count(now - _at) if _at > 0 else A_FRAME
	if _at > 0 and now - _at >= LONG: _long += 1
	_at = now
	for i in mini(n, left.size()):
		var q: Array = left.pop_front(); shown += 1
		for lit: bool in ([true, false] if not Gfx.fplus else [false]):
			var m: GeometryInstance3D
			if q.size() == 1: m = q[0] if not lit else (q[0] as Node).duplicate()
			elif q[4] > 0:
				var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = q[4] & 2 > 0; mm.use_custom_data = q[4] & 4 > 0; mm.mesh = q[0]; mm.instance_count = 1; mm.set_instance_transform(0, Transform3D.IDENTITY)
				m = MultiMeshInstance3D.new(); (m as MultiMeshInstance3D).multimesh = mm
			else: m = MeshInstance3D.new(); (m as MeshInstance3D).mesh = q[0]
			if q.size() > 1: m.material_override = q[1]; m.layers = q[2]; m.cast_shadow = q[3]
			m.scale = Vector3.ONE * SMALL; m.position.y = DEPTH; add_child(m); out.push_back([m, FRAMES])
			if lit: m.custom_aabb = EVERYWHERE   # (in sight wherever you look, and in reach of every lamp)
			else: RenderingServer.instance_set_ignore_culling(m.get_instance(), true)
	if lamp != null: lamp.visible = busy()

## a number or a word that stands in the scene (Label3D makes its own material): one like it, its figures ready too
func _word(l: Label3D) -> void:
	var k := hash([l.billboard, l.shaded, l.double_sided, l.no_depth_test, l.fixed_size, l.alpha_cut, l.texture_filter, l.outline_size, l.font_size, l.font])
	if told.has(k): return
	told[k] = true
	var c := Label3D.new()
	for p: String in ["billboard", "shaded", "double_sided", "no_depth_test", "fixed_size", "alpha_cut", "texture_filter", "render_priority", "outline_render_priority", "font", "font_size", "outline_size"]: c.set(p, l.get(p))
	c.text = l.text + "0123456789,./ "; c.pixel_size = 0.000001; c.modulate = Color(1, 1, 1, 0.01); c.outline_modulate = Color(0, 0, 0, 0.01); c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	left.push_back([c])

func _of(g: GeometryInstance3D) -> void:
	var many := many_of(g); var mesh: Mesh = null
	if g is MeshInstance3D: mesh = (g as MeshInstance3D).mesh
	elif many > 0 and (g as MultiMeshInstance3D).multimesh != null: mesh = (g as MultiMeshInstance3D).multimesh.mesh
	if g.material_override != null and (mesh == null or mesh.get_surface_count() == 0) and (many > 0 or g is MeshInstance3D):   # (no shape yet: it gets one as something happens)
		if Gfx.fplus:
			for f: int in [LINE, FLAT, STREAK, BODY]: _add(tri(f), g.material_override, g.layers, g.cast_shadow, many)
		mesh = _box
	if mesh == null: return
	if g.material_override != null: _add(mesh, g.material_override, g.layers, g.cast_shadow, many)
	else:
		for i in mesh.get_surface_count():
			var m := (g as MeshInstance3D).get_active_material(i) if many == 0 else mesh.surface_get_material(i)
			if m != null: _add(mesh, m, g.layers, g.cast_shadow, many, i)
	if g.material_overlay != null: _add(mesh, g.material_overlay, g.layers, g.cast_shadow, many)

## one more look, on this mesh (surface: the one of its parts that wears it; below 0: all of them)
func _add(mesh: Mesh, m: Material, layers: int, shadow: int, many := 0, surface := -1) -> void:
	if mesh == null or m == null or mesh.get_surface_count() == 0: return
	var fresh := false
	for i in (range(mesh.get_surface_count()) if surface < 0 and Gfx.fplus else [maxi(surface, 0)]):
		var k := key(m, many, layers, shape(mesh, i))
		if not told.has(k): told[k] = true; fresh = true
	if not fresh: return
	if m is ShaderMaterial:
		var sh := (m as ShaderMaterial).shader
		if sh == null or _covers(sh): return
		if _strays(sh): mesh = nothing(mesh, maxi(surface, 0))
	elif m is BaseMaterial3D: m = _like(m)
	left.push_back([mesh, m, layers, shadow, many])

## a shader that lays its mesh over the whole screen itself (fog, shade): always there, and not to be laid twice
static var _over := {}
static func _covers(sh: Shader) -> bool: return _way(sh) == 1
## a shader that puts its corners where it likes in the world, wherever its mesh is (rain about you, sparks): 2-2's rain fell
## twice as thick while it was made ready. Such a one is drawn as a corner three times over: nothing to be seen
static func _strays(sh: Shader) -> bool: return _way(sh) == 2
static func _way(sh: Shader) -> int:
	var id := sh.get_instance_id()
	if not _over.has(id):
		var c := sh.code
		_over[id] = 1 if c.contains("POSITION =") else (2 if (c.contains("skip_vertex_transform") or c.contains("world_vertex_coords")) and not c.contains("MODEL") else 0)
	return _over[id]
## a mesh of one corner three times over, its corners kept as this one keeps them
static func nothing(mesh: Mesh, i: int) -> ArrayMesh:
	var art := mesh is ArrayMesh
	return _three(int((mesh as ArrayMesh).surface_get_format(i)) if art else SHAPES, PackedVector3Array([Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]), (mesh as ArrayMesh).surface_get_primitive_type(i) if art else Mesh.PRIMITIVE_TRIANGLES)
## three corners there, told of so much (f: a surface's format) and no more
static func _three(f: int, at: PackedVector3Array, kind_of := Mesh.PRIMITIVE_TRIANGLES) -> ArrayMesh:
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = at
	if f & Mesh.ARRAY_FORMAT_NORMAL: a[Mesh.ARRAY_NORMAL] = PackedVector3Array([Vector3.UP, Vector3.UP, Vector3.UP])
	if f & Mesh.ARRAY_FORMAT_TANGENT: a[Mesh.ARRAY_TANGENT] = PackedFloat32Array([1, 0, 0, 1, 1, 0, 0, 1, 1, 0, 0, 1])
	if f & Mesh.ARRAY_FORMAT_COLOR: a[Mesh.ARRAY_COLOR] = PackedColorArray([Color.WHITE, Color.WHITE, Color.WHITE])
	if f & Mesh.ARRAY_FORMAT_TEX_UV: a[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])
	if f & Mesh.ARRAY_FORMAT_TEX_UV2: a[Mesh.ARRAY_TEX_UV2] = PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])
	for c in 4:   # (its own numbers: four bytes or two halves, or as many floats as it says)
		if not f & (Mesh.ARRAY_FORMAT_CUSTOM0 << c): continue
		var kind := (f >> (Mesh.ARRAY_FORMAT_CUSTOM_BASE + c * Mesh.ARRAY_FORMAT_CUSTOM_BITS)) & Mesh.ARRAY_FORMAT_CUSTOM_MASK
		var z: Variant = PackedByteArray(); var n: int = [12, 12, 12, 24, 3, 6, 9, 12][kind]
		if kind >= Mesh.ARRAY_CUSTOM_R_FLOAT: z = PackedFloat32Array()
		z.resize(n); a[Mesh.ARRAY_CUSTOM0 + c] = z
	var m := ArrayMesh.new(); m.add_surface_from_arrays(kind_of, a, [], {}, f & ~((1 << Mesh.ARRAY_MAX) - 1))
	return m

## one look of a stage: the material's, one at a time or many at once, casting the moon's shadow or not (drawn in its picture
## too), and how the mesh keeps its corners where that matters
static func key(m: Material, many: int, layers: int, form := 0) -> int:
	var k := look(m) * 16 + many * 2 + int(layers & (1 << (MoonShadow.CASTER - 1)) != 0)
	return k if form == 0 else hash([k, form])
## one at a time (0), or many at once: the fine way makes one more for what each of the many brings of its own (a colour, 2;
## four numbers, 4), and MANY is both, where that is not known yet
const MANY := 7
static func many_of(g: GeometryInstance3D) -> int:
	if not g is MultiMeshInstance3D: return 0
	var mm := (g as MultiMeshInstance3D).multimesh
	return 1 if not Gfx.fplus else (MANY if mm == null else 1 + int(mm.use_colors) * 2 + int(mm.use_custom_data) * 4)
## how a mesh keeps its corners (Forward+; 0 where it does not matter): the ready-made shapes all alike
const SHAPES := Mesh.ARRAY_FORMAT_VERTEX | Mesh.ARRAY_FORMAT_NORMAL | Mesh.ARRAY_FORMAT_TANGENT | Mesh.ARRAY_FORMAT_TEX_UV
static func shape(mesh: Mesh, i: int) -> int:
	if not Gfx.fplus: return 0
	if not (mesh is ArrayMesh): return SHAPES
	return (int((mesh as ArrayMesh).surface_get_format(i)) & ~Mesh.ARRAY_FORMAT_INDEX) | (int((mesh as ArrayMesh).surface_get_primitive_type(i)) << 48)
## three corners told of so much (LINE...) and no more: in place of what is made anew as it happens
static func tri(form := LINE) -> ArrayMesh:
	if not _tris.has(form): _tris[form] = _three(form, PackedVector3Array([Vector3.ZERO, Vector3.RIGHT, Vector3.UP]))
	return _tris[form]

## what a material's shaders are made by, as a number
static func look(m: Material) -> int:
	if m is ShaderMaterial: return ((m as ShaderMaterial).shader.get_instance_id() if (m as ShaderMaterial).shader != null else 0) & 0xffffffffffff
	if _names.is_empty():
		for p: Dictionary in StandardMaterial3D.new().get_property_list():
			if (int(p.type) == TYPE_BOOL or int(p.type) == TYPE_INT) and int(p.usage) & PROPERTY_USAGE_STORAGE and str(p.name) not in ["render_priority", "resource_local_to_scene"]: _names.push_back(p.name)
	var h := 17
	if m is StandardMaterial3D:
		for n in _names: h = (h * 31 + int(m.get(n))) & 0xffffffffffff
	return h
static func _like(m: Material) -> Material:
	if not (m is StandardMaterial3D): return m
	var k := look(m)
	if not kept.has(k):
		var q := StandardMaterial3D.new()
		for n in _names: q.set(n, m.get(n))
		kept[k] = q
	return kept[k]
