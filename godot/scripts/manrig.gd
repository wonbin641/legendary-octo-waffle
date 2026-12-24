class_name ManRig
extends RefCounted
## What the yard's sculpted men have in common ((다음 버전), the owner's: a hundred of them in a stage; ElderArt.Rig, SaberArt.Rig): when
## each is posed anew, and how he goes from one pose to the next. To work one pose out takes a good tenth of a millisecond, so:
## nobody is posed who can not be in the picture; close by he is posed each frame, farther off twenty or ten times a second,
## and in between the shader takes him evenly from the last pose to the newest one (`was`, `bones`, `mixed`), so that he goes as
## smoothly as if every frame had its own. (He is then that twentieth or tenth of a second behind what the fight says of him.)

const GAP := [0.0, 0.05, 0.1, 0.1]   # by how far off he looks (band): so long from one pose to the next (s); 0: every frame
const HID := 2.0                     # a wall between him and you: so many times as long
const DOZE := 0.25                   # not yet awake (Enemies.ACT_R): only breathing

var e = null; var mat: ShaderMaterial   # (his Enemies.Foe; his body's material)
var acc := 0.0; var every := 0.0; var span := 0.0; var fresh := true   # (how long since his last pose; from one to the next; how long the way between the last two is; nothing of him to go on from)
var here := Vector3.INF; var going := Vector3.ZERO   # (where he was a frame ago, how fast he goes, m/s: he may come into the picture at a run)
var before := PackedVector4Array(); var mixed := 1.0   # (the pose before the newest; how far on from it to that one he is drawn)

## how near he is seen, 0 the nearest (each body's own bands)
func band() -> int: return 0
## how long he may go from one pose to the next (s)
func _wait() -> float:
	if not e.awake: return DOZE
	var g: float = GAP[band()]; return g if e.los or g <= 0.0 else g * HID

## each frame he is drawn: whether he is to be posed now. seen: he can be in the picture
func due(dt: float, seen: bool) -> bool:
	acc += dt; var p: Vector3 = e.pos; going = (p - here) / maxf(dt, 0.001) if here.is_finite() else Vector3.ZERO; here = p
	if going.length_squared() > 400.0: going = Vector3.ZERO   # (put somewhere else in one go)
	if not seen:
		if acc > 0.3: fresh = true
		return false
	if fresh or acc + dt * 0.5 >= every: return true
	_mix(minf(1.0, acc / maxf(span, 0.001)), dt); return false

func _mix(k: float, dt: float) -> void:
	if k != mixed: mixed = k; mat.set_shader_parameter("mixed", k)
	_between(dt)
	if hat != null: hat.transform = hat1 if k >= 1.0 else hat0.interpolate_with(hat1, k)
## each frame he is seen, so far (mixed) on from his last pose to the newest: what his body's shader does not take along (what he holds)
func _between(_dt: float) -> void: pass

## a pose is worked out: its rows to the shader; at once close by, or to be reached by the time the next one is.
## real: how long since the one before
func send(rows: PackedVector4Array, real: float) -> void:
	var straight := fresh or every < 0.02 or before.size() != rows.size(); fresh = false
	if hat != null: _in_hat(rows)
	if not straight: mat.set_shader_parameter("was", before)
	mat.set_shader_parameter("bones", rows); before = rows; span = real; _mix(1.0 if straight else 0.0, real)
	every = move_toward(every, _wait(), 0.018)   # (little by little, so that how far behind he is never changes with a jerk)

# ---- a helmet on him (stage 1-1's men and their boss: the first shot to the head knocks it off) ----
const IN_HAT := 0.78   # (his head in it, of its own size: no hair, headband or glasses through the shell)
var hat: MeshInstance3D = null; var hat1 := Transform3D.IDENTITY; var hat0 := Transform3D.IDENTITY   # (where it is, and was a pose ago, his own space)
## what a helmet goes over, each body's own: [his head's middle at rest, the bones that are his head, those folded away in it]
func _skull() -> Array: return [Vector3(0.0, 1.69, 0.01), [4], []]
## (m: made round the middle of a head, +z its front: ArmsArt's)
func hat_on(m: Mesh, mt: Material) -> Node3D:
	hat = MeshInstance3D.new(); hat.name = "Helmet"; hat.mesh = m; hat.material_override = mt; (e.g as Node3D).add_child(hat)
	if not before.is_empty(): send(before, 0.0)
	fresh = true; return hat
func hat_off() -> void: hat = null; fresh = true
## his head's bones drawn in, so much smaller round his head's middle; the helmet where his head has it
func _in_hat(rows: PackedVector4Array) -> void:
	var S := _skull(); var h: int = (S[1][0] as int) * 3; var a := rows[h]; var b := rows[h + 1]; var c := rows[h + 2]
	var T := Transform3D(Basis(Vector3(a.x, b.x, c.x), Vector3(a.y, b.y, c.y), Vector3(a.z, b.z, c.z)), Vector3(a.w, b.w, c.w)); hat0 = hat1; hat1 = Transform3D(T.basis, T * (S[0] as Vector3)); var o := hat1.origin
	for g in 2:
		var k := IN_HAT if g == 0 else 0.002
		for n: int in S[g + 1]:
			for i in 3: var r := rows[n * 3 + i]; rows[n * 3 + i] = Vector4(r.x * k, r.y * k, r.z * k, r.w * k + o[i] * (1.0 - k))
