class_name ManRig
extends RefCounted
## What the yard's sculpted men have in common ((다음 버전), the owner's: a hundred of them in a stage; ElderArt.Rig, SaberArt.Rig): when
## each is posed anew, and how he goes from one pose to the next. To work one pose out takes a good tenth of a millisecond, so:
## nobody is posed who can not be in the picture; close by he is posed each frame, farther off twenty or ten times a second,
## and in between the shader takes him evenly from the last pose to the newest one (`was`, `bones`, `mixed`), so that he goes as
## smoothly as if every frame had its own. He is then shown that twentieth or tenth of a second late (`lag`); as he comes nearer
## he is shown a little faster than he goes till he has caught up, and slower as he goes away: he never leaps from one to the other.

const GAP := [0.0, 0.05, 0.1, 0.1]   # by how far off he looks (band): so long from one pose to the next (s); 0: every frame
const HID := 2.0                     # a wall between him and you: so many times as long
const DOZE := 0.25                   # not yet awake (Enemies.ACT_R): only breathing
const MOST := 16                     # about so many are posed in one frame. With more of them to pose than that the FIRST of them beside you
const FIRST := 8                     # (within BESIDE metres, or less if there are more) are still posed each frame, and the rest all wait
const BESIDE := 3.0                  # longer for their turns: nobody can watch so many at once
const CATCH := 8.0                   # (so much of what he is too late, or not late enough, is made up for in a second; at most
const SLOWER := 0.35                 # so much slower, or twice as fast, than he goes; HASTE: how fast that changes, 1/s)
const HASTE := 6.0
static var asked := 0.0; static var near_ := 0; static var by := BESIDE; static var slow := 1.0; static var done := 0; static var turn := 0   # (in this frame, so far: poses asked for, men beside you; how near that is now; how much longer each waits; poses done; whose turn it is to start sooner or later)
## a new frame begins (Enemies.update)
static func tally() -> void:
	by = clampf(by * (0.96 if near_ > FIRST else 1.04), 0.5, BESIDE); slow = clampf(asked / (MOST - mini(near_, FIRST)), 1.0, 12.0)
	asked = 0.0; near_ = 0; done = 0

var e = null; var mat: ShaderMaterial   # (his Enemies.Foe; his body's material)
var acc := 0.0; var span := 0.0; var fresh := true   # (how long since his last pose; from the one before it to that one, 0: there was none; nothing of him to go on from)
var lag := 0.0; var want := 0.0; var rate := 1.0   # (how late he is shown, s, and how late he is to be; how fast he is shown to go: 1 as fast as he does)
var here := Vector3.INF; var going := Vector3.ZERO   # (where he was a frame ago, how fast he goes, m/s: he may come into the picture at a run)
var before := PackedVector4Array(); var mixed := 1.0   # (the pose before the newest; how far on from it to that one he is drawn)
var away := 1e9   # (how far off you are, m. Enemies looks at that only now and then (e.dist), too seldom to see a man come running)

## each body's own: each frame he is drawn, posed when it is time for it
func sync(_dt: float, _cam: Transform3D, _seen := true) -> void: pass
## struck down before he was ever in the picture: he has no pose to fall from yet, so he gets one
func _never_seen() -> void:
	if before.is_empty(): fresh = true; sync(0.0, e.g.get_parent()._cam_xf())
## how near he is seen, 0 the nearest (each body's own bands)
func band() -> int: return 0
## how long he may go from one pose to the next (s), were there not so many of them
func _gap() -> float:
	if not e.awake: return DOZE
	var g: float = GAP[band()]; return g if e.los or g <= 0.0 else g * HID
func _beside() -> bool: return e.awake and far_off() < by * float(e.scale)
func far_off() -> float: return minf(float(e.dist), away)
## how far off he looks, for what is only drawn from near by: as far as he is, or in the elf's scope as much nearer as it brings him
func _away() -> float: return far_off() * float(e.lens)

## each frame he is drawn: whether he is to be posed now. seen: he can be in the picture
func due(dt: float, seen: bool) -> bool:
	var y: Vector3 = e.g.get_parent().player.pos; away = Vector2(y.x - e.pos.x, y.z - e.pos.z).length()   # (Enemies not by its name here: it names these men's bodies itself)
	acc += dt; var p: Vector3 = e.pos; going = (p - here) / maxf(dt, 0.001) if here.is_finite() else Vector3.ZERO; here = p
	if going.length_squared() > 400.0: going = Vector3.ZERO   # (put somewhere else in one go)
	if not seen:
		if acc > 0.3: fresh = true
		return false
	var g := _gap(); want = g
	if _beside(): near_ += 1
	else: asked += minf(1.0, dt / maxf(g, 0.001)); want = g if slow <= 1.0 else maxf(g, dt) * slow
	rate = move_toward(rate, 1.0 + clampf((lag - want) * CATCH, -SLOWER, 1.0), HASTE * dt); lag = maxf(0.0, lag - (rate - 1.0) * dt)
	if want < 0.001 and lag < 0.004: lag = 0.0; rate = 1.0
	var now := acc > lag - 0.002   # (he has been shown all there is)
	if fresh: now = done < MOST * 1.5 or band() == 0 or before.is_empty()   # (a whole crowd come into the picture at one turn of your head: the far ones a frame or two later, till then each as he last was)
	if now: done += 1; return true
	_mix(_so_far(), dt); return false
## how far he is shown on his way from the pose before the newest to that one
func _so_far() -> float: return 1.0 if span <= 0.0 else clampf(1.0 - (lag - acc) / span, 0.0, 1.0)

func _mix(k: float, dt: float) -> void:
	if k != mixed: mixed = k; mat.set_shader_parameter("mixed", k)
	_between(dt)
	if hat != null: hat.transform = hat1 if k >= 1.0 else hat0.interpolate_with(hat1, k)
## each frame he is seen, so far (mixed) on from his last pose to the newest: what his body's shader does not take along (what he holds)
func _between(_dt: float) -> void: pass

## a pose is worked out, the way he is now (acc 0): its rows to the shader, which has him on his way there from the one before.
## real: how long since that one
func send(rows: PackedVector4Array, real: float) -> void:
	var first := fresh or before.size() != rows.size(); fresh = false
	if hat != null: _in_hat(rows)
	if first: turn += 1; lag = want * (0.5 + 0.5 * fmod(turn * 0.618, 1.0)); rate = 1.0   # (those who come into the picture together do not all take their turns together)
	span = 0.0 if first else real; var k := _so_far()
	if k < 1.0: mat.set_shader_parameter("was", before)
	mat.set_shader_parameter("bones", rows); before = rows.duplicate(); _mix(k, real)   # (a copy: his rows are written over by the next pose, and the shader's `was` with them)

# ---- a helmet on him (stage 1-1's men and their boss: the first shot to the head knocks it off) ----
const IN_HAT := 0.78   # (his head in it, of its own size: no hair, headband or glasses through the shell)
var hat: MeshInstance3D = null; var hat1 := Transform3D.IDENTITY; var hat0 := Transform3D.IDENTITY   # (where it is, and was a pose ago, his own space)
## what a helmet goes over, each body's own: [his head's middle at rest, the bones that are his head, those folded away in it]
func _skull() -> Array: return [Vector3(0.0, 1.69, 0.01), [4], []]
## (m: made round the middle of a head, +z its front: WieldArt's)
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
