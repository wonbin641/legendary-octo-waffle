class_name GiantDry
extends MultiMeshInstance3D
## The bath sponges on the bathroom's floor while the giant of lightning is there ((다음 버전), GiantBoss): when the bath's water is
## over the floor with the current in it, they are the dry places a few steps away (none is under the vanity: whoever hides there is
## washed out), and no shock runs through them. You step onto one without a jump, and it gives under you; he treads them flat; they
## come up again. They are the fight's own, not the room's, whose light is baked without them.

const SIZE := Vector3(5.2, 0.72, 3.8)
const SUNK := 0.48                            # how high you stand on one: it gives that much under you
const AT := [[6, 62], [-34, 50], [-4, 16], [24, 36], [-42, -10], [-12, -34], [-16, 2], [-22, -26], [-32, 22], [-24, 66], [-60, 40], [20, 14], [32, 58], [-4, 40], [-60, -10], [-56, 64], [54, 36], [20, -30], [12, -12], [62, 60]]   # (x, z): from no open floor is the nearest more than fifteen metres' walk
const COLS := ["f3c64f", "f29bb0", "8fd0c8"]
var boxes: Array = []; var pos: Array[Vector3] = []; var flat_ := PackedFloat32Array()
static var _mesh: ArrayMesh = null

func _init() -> void:
	name = "GiantDry"
	if _mesh == null: var k := RoomKit.new(); k.cushion(Vector3(-SIZE.x * 0.5, 0, -SIZE.z * 0.5), Vector3(SIZE.x * 0.5, SIZE.y, SIZE.z * 0.5), Color.WHITE, 0.22, 0.35, 0.06, 8); _mesh = k.mesh()
	multimesh = MultiMesh.new(); multimesh.transform_format = MultiMesh.TRANSFORM_3D; multimesh.use_colors = true; multimesh.mesh = _mesh; multimesh.instance_count = AT.size(); material_override = RoomArt.mat("sponge")
	for i in AT.size():
		var p := Vector3(AT[i][0], 0, AT[i][1]); p.y = Phys.ground_at(p.x, 1.0, p.z, 0.3); pos.push_back(p); flat_.push_back(0.0); multimesh.set_instance_color(i, Color(COLS[i % COLS.size()])); _lay(i)
		boxes.push_back(Phys.add_collider(p.x - SIZE.x * 0.5 + 0.1, p.y, p.z - SIZE.z * 0.5 + 0.1, p.x + SIZE.x * 0.5 - 0.1, p.y + SUNK, p.z + SIZE.z * 0.5 - 0.1, "cloth"))
func how(i: int) -> Transform3D: var k := flat_[i]; k = k * k * (3.0 - 2.0 * k); return Transform3D(Basis.from_scale(Vector3(1.0 + 0.10 * k, 1.0 - 0.62 * k, 1.0 + 0.10 * k)), pos[i])
func _lay(i: int) -> void: multimesh.set_instance_transform(i, how(i))
func clear() -> void:
	for b in boxes: Phys.remove_collider(b)
	boxes.clear()
## which of them a place is on, seen from above (-1: none)
static func on(p: Vector3, more := 0.0) -> int:
	for i in AT.size(): if absf(p.x - AT[i][0]) < SIZE.x * 0.5 + more and absf(p.z - AT[i][1]) < SIZE.z * 0.5 + more: return i
	return -1
## a foot of his comes down there: the sponge under it goes flat
func press(at: Vector3) -> void: var i := on(at, 2.6); if i >= 0: flat_[i] = 1.0
func frame(dt: float, you: Vector3) -> void:
	var u := on(you, 0.3) if you.y > 0.3 and you.y < SIZE.y + 0.1 else -1
	for i in flat_.size():
		var to := 0.525 if i == u else 0.0   # (as flat as brings its top to your feet: _lay)
		if flat_[i] != to: flat_[i] = minf(flat_[i] + dt * 5.0, to) if flat_[i] < to else maxf(flat_[i] - dt * 0.8, to); _lay(i)
