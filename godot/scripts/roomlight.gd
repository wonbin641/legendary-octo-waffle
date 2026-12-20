class_name RoomLight
extends Resource
## (1.81.0) the toy room's light from the room itself (B-66, the owner's "스테이지5를 2단계인 그래픽100% 달성해": the second of
## the three steps the owner set for stage 5, its graphics whole, after the owner's video of the room). How shut in each place
## of the room is, worked out once from the room's own shape (tests/room_light_bake.tscn) and kept here: under the bunk bed, the
## desk and the bridge, inside the bookcase, in the corners and between the blanket's folds the light that comes from all
## round (the room's ambient light) is mostly kept off, as in the owner's video ("침대 밑 어둠 구역"). Not the sun's own
## light: its shadow is the sun's.
##
## A grid over the whole room, CELL apart (2 m across, 1 m up; N cells), each cell seeing how far the room lets it look in 48
## directions (up to REACH), and keeping how open it is towards each of six ways (+x, +y, +z in 'pos', -x, -y, -z in 'neg';
## each the open directions near that way counted most, as light falls on a face that looks that way). A face of the room
## reads the cell a little out in front of it (RoomArt's LIT shader: AO, the ambient light only, and a little of the
## sun's). 1 is as open as the floor in the open room, 0 shut in. Only what every way of playing shares (RoomArt's kept
## meshes and the desk lamp): the team modes' own things are not in it.
const LO := Vector3(-70.0, 0.0, -70.0)
const CELL := Vector3(2.0, 1.0, 2.0)
const N := Vector3i(70, 46, 70)
const REACH := 16.0
const PATH := "res://data/room_light.res"
const KITCHEN_PATH := "res://data/kitchen_light.res"   # (1.87.0: 5-1's kitchen, on the same grid)
const YARD_PATH := "res://data/yard_light.res"         # (1.88.0: 5-2's yard, on the same grid: under the open sky)
const BATH_PATH := "res://data/bath_light.res"         # (1.89.0: 5-3's bathroom, on the same grid)
const LIVING_PATH := "res://data/living_light.res"     # (1.90.0: 5-4's living room, on the same grid)
## the map whose light is read (RoomArt.use sets it): "room", "kitchen", "yard", "bathroom" or "living"
static var map := "room"
static func path_of(m: String) -> String:
	match m:
		"kitchen": return KITCHEN_PATH
		"yard": return YARD_PATH
		"bathroom": return BATH_PATH
		"living": return LIVING_PATH
	return PATH

## the cells' openness, 0 to 255: a cell at x, y, z (counted from LO) at (y * N.z + z) * N.x + x, three bytes each (+x, +y, +z;
## and -x, -y, -z): the rows of a picture by z, its layers by y
@export var pos := PackedByteArray()
@export var neg := PackedByteArray()
## the shape it was worked out from (signature): if the room's shape has changed since, it is worked out again (a test says so)
@export var sig := ""

## the layers side by side in one picture, TILES across and down (y = 0 top left, then along): a 2D picture every renderer
## reads alike (the web's and the phones' too), two layers of it mixed in the shader for the height between them
const TILES := Vector2i(8, 6)

static var _texs := {}   # each map's [pos, neg] as ImageTexture, once read (empty: not there)

## the two pictures the shader reads for the map in use ([] if there are none)
static func textures() -> Array:
	if _texs.has(map): return _texs[map]
	var _tex := []; _texs[map] = _tex
	var path := path_of(map)
	if not ResourceLoader.exists(path): return _tex
	var d := load(path) as RoomLight
	if d == null or d.pos.size() != N.x * N.y * N.z * 3 or d.neg.size() != d.pos.size(): return _tex
	var row := N.x * 3; var blank := PackedByteArray(); blank.resize(row)
	for bytes: PackedByteArray in [d.pos, d.neg]:
		var a := PackedByteArray()
		for r in TILES.y * N.z:
			var z := r % N.z
			for c in TILES.x:
				var y := (r / N.z) * TILES.x + c
				if y < N.y: var at := (y * N.z + z) * row; a.append_array(bytes.slice(at, at + row))
				else: a.append_array(blank)
		_tex.push_back(ImageTexture.create_from_image(Image.create_from_data(N.x * TILES.x, N.z * TILES.y, false, Image.FORMAT_RGB8, a)))
	return _tex

## the shader's part that reads it: room_ao(the point, its normal), 1 in the open, less shut in ('ao_amt' 0: always 1)
static func shader_code() -> String:
	return """uniform sampler2D ao_p : filter_linear, repeat_disable, hint_default_white;
uniform sampler2D ao_n : filter_linear, repeat_disable, hint_default_white;
uniform float ao_amt = 0.0;
uniform float ao_light = 0.8;
vec2 ao_at(vec2 c, float l) {
	vec2 t = vec2(mod(l, %.1f), floor(l / %.1f));
	return (t * vec2(%.1f, %.1f) + clamp(c, vec2(0.5), vec2(%.1f, %.1f))) / vec2(%.1f, %.1f);
}
float room_ao(vec3 p, vec3 n) {
	vec3 q = (p + n * 0.9 - vec3(%.1f, %.1f, %.1f)) / vec3(%.1f, %.1f, %.1f);
	float ly = clamp(q.y - 0.5, 0.0, %.1f);
	float l0 = floor(ly);
	float l1 = min(l0 + 1.0, %.1f);
	float f = ly - l0;
	vec2 u0 = ao_at(q.xz, l0);
	vec2 u1 = ao_at(q.xz, l1);
	vec3 a = mix(texture(ao_p, u0).rgb, texture(ao_p, u1).rgb, f);
	vec3 b = mix(texture(ao_n, u0).rgb, texture(ao_n, u1).rgb, f);
	vec3 n2 = n * n;
	float v = n2.x * (n.x > 0.0 ? a.x : b.x) + n2.y * (n.y > 0.0 ? a.y : b.y) + n2.z * (n.z > 0.0 ? a.z : b.z);
	return mix(1.0, v, ao_amt);
}
""" % [TILES.x, TILES.x, N.x, N.z, N.x - 0.5, N.z - 0.5, N.x * TILES.x, N.z * TILES.y, LO.x, LO.y, LO.z, CELL.x, CELL.y, CELL.z, N.y - 1, N.y - 1]

## a room material's parameters for it: the pictures, if there are any
static func apply(m: ShaderMaterial) -> void:
	var t := textures()
	if t.is_empty(): m.set_shader_parameter("ao_amt", 0.0); return
	m.set_shader_parameter("ao_p", t[0]); m.set_shader_parameter("ao_n", t[1]); m.set_shader_parameter("ao_amt", 1.0)

## what the light is worked out from: every face of the map's kept meshes (RoomArt._kept: the map in use), and in the room
## the desk lamp's, where they stand
static func faces() -> PackedVector3Array:
	var f := PackedVector3Array()
	for e: Dictionary in RoomArt._kept: f.append_array((e.mesh as ArrayMesh).get_faces())
	if map != "room": return f
	var lf := LampArt.mesh("main").get_faces()
	for i in lf.size(): lf[i] += LampArt.AT
	f.append_array(lf)
	return f

## the shape's signature: an MD5 of all its faces' corners
static func signature(f: PackedVector3Array) -> String:
	var h := HashingContext.new(); h.start(HashingContext.HASH_MD5); h.update(f.to_byte_array()); return h.finish().hex_encode()
