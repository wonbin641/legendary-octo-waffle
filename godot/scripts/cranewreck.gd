class_name CraneWreck
extends RefCounted
## One of the docks' rubber-tyred gantry cranes, about to come down (1.121.0, C-ㅁ-15, the owner's "크레인은 곳곳이 심각하게 찌그러지고 휘어서
## 곧 쓰러질것처럼 보이게해"). Until then they were the browser game's: a frame of plain boxes, straight as new. There are four wrecks of that one
## crane, each failed in its own way (tools/stage1_ultra/crane_wreck.py makes them; crane_pack.gd, crane.sh), put where the cranes stood:
##   a  the whole frame racked over to one side, a leg folded like a rule, the corner over it come down
##   b  the one the title looks at: a leg buckled outward, a brace broken in two, the trolley still up there with the title's name on it
##   c  its top wrung round, the front girder torn off at one end and lodged on the leg, the trolley run down after it, a foot off its bolts
##   d  both long girders broken in the middle, the trolley down in the bend
## Up to FOOT a leg stands as it stood and stops you as it did, so nothing on the ground is changed: where you walk, where the enemies find
## their way, where the lamps, the crates and the lines on the ground are put. Over that what stops you goes along with the bent leg, in
## pieces (its mesh's "legs"). A shot and a look are stopped by the steel itself (meet), not by the room round it: they go past a leg's
## bend as they do past everything else, and what a shot leaves lies on the dent it hit. Only 3인칭's camera keeps out of all that room (it would
## stand in a dent of a foot). The girders, the trolley, the cab and what hangs from
## them stop nothing, as before; none of it hangs lower than 6 m, but for the torn plates of c's loose leg (close by it) and a ladder's end (2.9 m).
const FOOT := 2.3   # (m; crane_wreck.py's)
## which of the four stands where, and whether it is turned half round (the docks' stages after the first have three, stage 1 four)
static func which(x: float, z: float) -> Array: return ["a" if x < 0.0 else "d", false] if z < 0.0 else (["c", false] if x < 0.0 else (["c", true] if x > 36.0 else ["b", false]))

var xf: Transform3D
var mesh: Mesh
var node: MeshInstance3D
var _steel: TriangleMesh   # (its legs, as they are drawn)
var _into: Transform3D

func _init(x: float, z: float) -> void:
	var w := which(x, z); xf = Transform3D(Basis(Vector3.UP, PI if w[1] else 0.0), Vector3(x, 0, z)); _into = xf.affine_inverse(); mesh = load(YardUltra.DIR + "crane_%s.res" % w[0])
	node = MeshInstance3D.new(); node.name = "Crane_" + str(w[0]); node.mesh = mesh; node.material_override = YardUltra.crane(); node.transform = xf; MoonShadow.caster(node)
	var a := mesh.surface_get_arrays(0); var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var t: PackedInt32Array = a[Mesh.ARRAY_INDEX]; var f := PackedVector3Array(); f.resize(int(mesh.get_meta("solid")) * 3)
	for i in f.size(): f[i] = v[t[i]]
	_steel = TriangleMesh.new(); _steel.create_from_faces(f)
## its beacon, and the lowest edge under its trolley (the middle of it), where a rope would hang from
func beacon() -> Vector3: return xf * (mesh.get_meta("beacon") as Vector3)
func hook() -> Vector3: return xf * (mesh.get_meta("hook") as PackedVector3Array)[1]
## how closely it is drawn: at 낮음 its lighter shapes from half as far (it has three: 23,000 triangles, 11,000 and 4,000)
func grade(level: int) -> void: if is_instance_valid(node): node.lod_bias = 0.5 if level == 0 else 1.0
## what stops you over its feet: the room its legs take up, piece by piece
func stand() -> void:
	var b: PackedFloat32Array = mesh.get_meta("legs")
	for i in range(0, b.size(), 6):
		var p := xf * Vector3(b[i], b[i + 1], b[i + 2]); var q := xf * Vector3(b[i + 3], b[i + 4], b[i + 5])
		Phys.add_collider(minf(p.x, q.x), p.y, minf(p.z, q.z), maxf(p.x, q.x), q.y, maxf(p.z, q.z), "metal").fine = self
## a line from o along d between t0 and t1 on it, inside one of those (Phys.raycast_static): where on it the steel is, and the way out of it; or nothing
func meet(o: Vector3, d: Vector3, t0: float, t1: float) -> Array:
	var h := _steel.intersect_segment(_into * (o + d * (t0 - 0.002)), _into * (o + d * (t1 + 0.002)))
	if h.is_empty(): return []
	var n: Vector3 = (xf.basis * (h.normal as Vector3)).normalized(); return [maxf(0.0, (xf * (h.position as Vector3) - o).dot(d)), n if n.dot(d) < 0.0 else -n]
