class_name DuelRing
extends RefCounted
## Stage 1-3's ground (1.107.0, the owner's: "1-3 에 보스 스테이지로 하고 … 보스가 정정당당하게 검으로 싸우자고해서"): the same
## docks at night as 1-1 and 1-2, and in the middle of them a square shut in with long containers for two people to fight in.
## It is World's yard with this much put in or left out: the fence, the lamps in its corners, the ring painted on the ground.
## Nothing stands inside to hide behind or to stumble over. The row behind him is one container high and the blocks past it are
## gone, so that the city and the moon are seen over it; behind you and at the sides the walls are two and three high.

const IN := 12.6          # from the middle to the containers, m
const OUT := 15.04        # ... and to their far side
const ROUND := 9.0        # the ring's radius
## the containers round it (12.19 m long ones): [x, z, along which way, how many high]
const FENCE := [
	[-6.245, -13.82, "x", 1], [6.245, -13.82, "x", 1],
	[-6.245, 13.82, "x", 3], [6.245, 13.82, "x", 3],
	[-13.82, -6.245, "z", 2], [-13.82, 6.245, "z", 3],
	[13.82, -6.245, "z", 3], [13.82, 6.245, "z", 2]]
## the lamp towers, close in the corners (nobody gets behind one): [x, z, how far its lamp hangs out, to x]
const LAMPS := [[-12.05, -12.05, 0.6], [12.05, -12.05, -0.6], [-12.05, 12.05, 0.6], [12.05, 12.05, -0.6]]
const YOU := Vector3(0.0, 0.0, 6.0)      # where you stand as it begins, and where he does
const HIM := Vector3(0.0, 0.0, -6.0)

## the blocks of containers that would shut out the view behind him
static func gone(x: float, z: float) -> bool: return x == 0.0 and z < 0.0
## whether a place is in the square or in its fence (m: that much round it as well)
static func inside(x: float, z: float, m := 0.0) -> bool: return maxf(absf(x), absf(z)) < OUT + m
## a place kept inside the fence, r from it
static func kept(p: Vector3, r := 0.6) -> Vector3: return Vector3(clampf(p.x, -IN + r, IN - r), p.y, clampf(p.z, -IN + r, IN - r))

## the ring on the ground: a line of white paint, walked over for years
static func paint(G: Node3D) -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var n := 300; var N := FastNoiseLite.new(); N.seed = 7; N.frequency = 0.9
	for i in n:
		var a := TAU * i / n; var b := TAU * (i + 1) / n; var at := Vector2(cos(a), sin(a)) * ROUND; var w := N.get_noise_2d(at.x * 1.7, at.y * 1.7)
		if w > 0.34: continue   # (worn away there)
		var r0 := ROUND - 0.075 - 0.02 * N.get_noise_2d(at.x * 5.0, at.y * 5.0); var r1 := ROUND + 0.075 * clampf(1.0 - w, 0.4, 1.0)
		var p0 := Vector3(cos(a), 0.0, sin(a)); var p1 := Vector3(cos(b), 0.0, sin(b))
		for v: Vector3 in [p0 * r0, p0 * r1, p1 * r1, p0 * r0, p1 * r1, p1 * r0]: st.set_normal(Vector3.UP); st.add_vertex(v)
	var m := MeshInstance3D.new(); m.name = "Ring"; m.mesh = st.commit(); m.material_override = Gfx.std(World.lin("c4c8cc"), 0.78, 0.02); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	(m.material_override as StandardMaterial3D).cull_mode = BaseMaterial3D.CULL_DISABLED; m.position.y = 0.012; G.add_child(m)
