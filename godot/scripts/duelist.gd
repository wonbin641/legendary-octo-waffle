class_name Duelist
extends SaberArt.Rig
## The boss of stage 1-3 (1.107.0, the owner's: "양손 광선검은 1-2에서 빼고1-3보스로 넣어"): the man with a blue blade in each hand,
## in a body that can do more than run up and cut. His mind is Duel: it says when which blade is to land (strike), how he stands
## meanwhile (hold_as) and how his feet go while it throws him about (glide); this makes one movement of it all.
## His cuts are the recorded ones (SaberArt), raised at once as a warning begins and held up there until it is time. What was
## never recorded, his blades crossed before him, the crouch before his rush, the whirl, thrown open by a parry, the challenge,
## is a few numbers each here (STANDS). They are come to and left as everything else he does: the way he was moving goes on and
## dies away into the next thing (SaberArt.Rig._settle), so nothing jumps and nothing stops dead.

const RAISED := Vector2(-0.38, -0.29)     # (a cut held up ready, s before its blow in the recording: as it gets there, and as he has waited a while)
const LIFT := 1.5                         # (how much faster than recorded he raises it)

## how he stands: "hip" his hips' height and how far ahead (m); "hips", "chest": how they lean, turn and tip (rad); "r": the right
## wrist from the middle of his chest (m, x to his left), the way its blade points, where the elbow goes; "l": the left one's
## (without it: the right one's in a mirror); "half": how soon half of the way there is made (s); "feet": where they stand (m)
const STANDS := {
	"cross": {"hip": Vector2(0.90, -0.02), "chest": Vector3(0.10, 0.0, 0.0), "r": [Vector3(-0.255, -0.05, 0.37), Vector3(0.60, 0.76, 0.24), Vector3(-0.75, -0.65, -0.1)], "l": [Vector3(0.255, -0.05, 0.33), Vector3(-0.60, 0.76, 0.20), Vector3(0.75, -0.65, -0.1)], "half": 0.045},
	"shove": {"hip": Vector2(0.895, 0.055), "hips": Vector3(0.05, 0.0, 0.0), "chest": Vector3(0.20, 0.0, 0.0), "r": [Vector3(-0.235, 0.01, 0.46), Vector3(0.44, 0.80, 0.41), Vector3(-0.80, -0.58, -0.12)], "l": [Vector3(0.235, 0.01, 0.42), Vector3(-0.44, 0.80, 0.37), Vector3(0.80, -0.58, -0.12)], "half": 0.026},
	"coil": {"hip": Vector2(0.68, -0.02), "hips": Vector3(0.25, 0.0, 0.0), "chest": Vector3(0.62, 0.0, 0.0), "r": [Vector3(-0.50, 0.0, -0.11), Vector3(-0.42, 0.26, -0.87), Vector3(-0.58, -0.75, -0.33)], "half": 0.12, "feet": [Vector2(0.17, 0.33), Vector2(-0.19, -0.37)]},
	"dash": {"hip": Vector2(0.67, 0.02), "hips": Vector3(0.30, 0.0, 0.0), "chest": Vector3(0.80, 0.0, 0.0), "r": [Vector3(-0.53, -0.04, -0.09), Vector3(-0.61, 0.20, -0.77), Vector3(-0.17, -0.89, -0.42)], "half": 0.05},
	"wind": {"hip": Vector2(0.78, 0.0), "hips": Vector3(0.05, -0.45, 0.0), "chest": Vector3(0.20, -1.00, 0.0), "r": [Vector3(-0.56, -0.02, -0.10), Vector3(-0.62, 0.16, -0.77), Vector3(-0.5, -0.6, -0.6)], "l": [Vector3(-0.02, -0.04, 0.42), Vector3(-0.93, 0.10, 0.34), Vector3(0.7, -0.55, 0.1)], "half": 0.14, "feet": [Vector2(0.33, 0.10), Vector2(-0.33, -0.10)]},
	"whirl": {"hip": Vector2(0.88, 0.0), "chest": Vector3(0.03, 0.12, 0.05), "r": [Vector3(-0.64, 0.10, -0.02), Vector3(-0.93, 0.02, -0.36), Vector3(-0.3, -0.7, -0.6)], "l": [Vector3(0.61, 0.02, 0.16), Vector3(0.91, -0.09, 0.40), Vector3(0.99, -0.13, 0.02)], "half": 0.06},
	"open": {"hip": Vector2(0.87, -0.09), "chest": Vector3(-0.34, 0.12, 0.06), "r": [Vector3(-0.53, 0.24, 0.02), Vector3(-0.52, 0.72, -0.46), Vector3(-0.7, -0.5, -0.5)], "l": [Vector3(0.50, -0.02, 0.10), Vector3(0.78, 0.20, -0.59), Vector3(0.7, -0.6, -0.4)], "half": 0.06},
	"tired": {"hip": Vector2(0.80, -0.02), "hips": Vector3(0.18, 0.0, 0.0), "chest": Vector3(0.46, 0.10, 0.0), "r": [Vector3(-0.33, -0.36, 0.20), Vector3(-0.30, -0.62, 0.72), Vector3(-0.8, 0.0, -0.5)], "l": [Vector3(0.36, -0.33, 0.12), Vector3(0.42, -0.66, 0.62), Vector3(0.8, 0.0, -0.5)], "half": 0.17},
	"point": {"hip": Vector2(0.925, 0.0), "chest": Vector3(-0.02, 0.42, 0.0), "r": [Vector3(-0.42, 0.17, 0.44), Vector3(-0.55, 0.45, 0.70), Vector3(-0.6, -0.75, -0.2)], "l": [Vector3(0.34, -0.26, -0.02), Vector3(0.25, -0.88, 0.41), Vector3(0.99, -0.08, 0.07)], "half": 0.16},
	"calm": {"hip": Vector2(0.93, 0.0), "chest": Vector3(-0.03, 0.0, 0.0), "r": [Vector3(-0.33, -0.28, 0.01), Vector3(-0.19, -0.87, 0.45), Vector3(-0.94, -0.34, 0.07)], "half": 0.2},
	"flare": {"hip": Vector2(0.88, 0.0), "chest": Vector3(-0.24, 0.0, 0.0), "r": [Vector3(-0.53, -0.16, 0.06), Vector3(-0.74, 0.12, 0.66), Vector3(-0.6, -0.5, -0.6)], "half": 0.10, "feet": [Vector2(0.34, 0.08), Vector2(-0.34, -0.08)]},
}
## where his feet are while he is thrown about (his own space, the left one first): across, ahead (m), how high, its heel up (rad), turned out (rad)
const WAYS := {
	"dash": [[0.10, 0.44, 0.05, -0.12, 0.05], [-0.11, -0.60, 0.13, 1.05, 0.10]],
	"slide": [[0.24, 0.34, 0.0, 0.0, 0.15], [-0.26, -0.36, 0.0, 0.30, 0.45]],
	"land": [[0.14, 0.42, 0.0, 0.0, 0.10], [-0.18, -0.50, 0.02, 0.75, 0.25]],
	"back": [[0.22, 0.20, 0.02, 0.25, 0.10], [-0.24, -0.34, 0.03, 0.35, 0.25]],
	"spin": [[0.02, 0.02, 0.0, 0.55, 0.1], [-0.17, -0.06, 0.27, 0.75, 0.5]],
}

var stance := ""; var stance_n := 0                           # what he stands as ("": as the others do), and the how manieth of them
var todo: Array = [[], []]                                    # each arm's blows to come: [when, on his own clock, which recording]
var born: Array[float] = [0.0, 0.0]                           # (when each arm's cut began to go up)
var glide := ""; var _was := ""                               # how his feet go now, and did a moment ago
var even := false                                             # his mind moves him evenly itself (a rush): his body need not take up his speed little by little
var flow := 1.0                                               # (how fast time goes for him: as good as still for a moment as blades meet, Duel)
var flare := 0.0; var _beat := 1.0                            # how much brighter his blades burn (their colour stays)
var forms := {}

func setup() -> void:
	super.setup()
	for nm: String in STANDS: forms[nm] = _form(STANDS[nm])

## a stance's few numbers as what a pose is made of (SaberArt.Rig's V and Q), its hands turned from how they hold on his guard
func _form(d: Dictionary) -> Array:
	var gd: Array = st[1]; var v: Array = []; var q: Array = []; var hip: Vector2 = d.hip
	for i in 5: v.push_back(gd[0][i])
	for i in 6: q.push_back(gd[1][i])
	v[0] = Vector3(0.0, hip.x, hip.y); q[0] = Basis.from_euler(d.get("hips", Vector3.ZERO), EULER_ORDER_YXZ).get_rotation_quaternion(); q[1] = Basis.from_euler(d.chest, EULER_ORDER_YXZ).get_rotation_quaternion()
	for k in 2:
		var w: Array = d.r if k == 0 or not d.has("l") else d.l; var m := Vector3(-1, 1, 1) if k == 1 and not d.has("l") else Vector3.ONE
		v[k * 2 + 1] = (w[0] as Vector3) * m; v[k * 2 + 2] = (w[2] as Vector3) * m
		var o: Quaternion = gd[1][k * 2 + 3]; var y := (Basis(o) * grip0[k].basis).y; q[k * 2 + 3] = (Quaternion(y.normalized(), ((w[1] as Vector3) * m).normalized()) * o).normalized()
	return [v, q]

# ---- what his mind tells him (Duel) ----
## to stand so ("": on his guard, as the others)
func hold_as(nm: String) -> void:
	if nm == stance: return
	stance = nm; stance_n += 1
## a blade to land in `lead` seconds: the right one (0), the left one (1) or both at once (2), as this recording has it
func strike(arm: int, lead: float, kind: String) -> void:
	for k in 2:
		if arm == k or arm == 2: (todo[k] as Array).push_back([clock + lead, kind])
## whatever he was about to strike left undone
func leave() -> void:
	todo = [[], []]
	for q in cut:
		if q.on: q.on = false; q.rest = 0.0

## a cut's glow on him, as on every other man, but dimmer: it comes some fifty times in a duel, an arm's length from your eyes
func glow(kind: String) -> void:
	var f := kind == "flash"
	if f != flash_on: flash_on = f; mat.set_shader_parameter("flash", 0.28 if f else 0.0); hmat.set_shader_parameter("flash", 0.28 if f else 0.0)

func sync(dt: float, cam: Transform3D, seen := true) -> void:
	super.sync(dt * flow, cam, seen); var b := 1.0 + flare * (0.75 + 0.25 * sin(clock * 38.0))
	if absf(b - _beat) > 0.004: _beat = b; bmat.set_shader_parameter("beat", b)

## his cuts, as his mind has set them: each goes up at once, waits raised, and comes down so that it lands in its time
## (the arm whose turn is the later one stays where it is until its own time to go up: both blades up at once is another warning)
func _cuts(dt: float) -> void:
	var soon := INF
	for L: Array in todo:
		if not L.is_empty(): soon = minf(soon, float(L[0][0]) - clock)
	for k in 2:
		var q := cut[k]; var L: Array = todo[k]
		if not L.is_empty() and (not q.on or q.c > 0.12):
			var lead: float = float(L[0][0]) - clock
			if lead < 0.62 or not q.on and lead < soon + 0.03: _start(q, str(L[0][1]), lead); born[k] = clock
		if q.on and q.c < 0.0:
			if L.is_empty(): q.on = false; q.rest = 0.0; continue
			var lead: float = float(L[0][0]) - clock; var up := q.t0 + (clock - born[k]) * LIFT; var top := lerpf(RAISED.x, RAISED.y, smoothstep(0.2, 1.0, clock - born[k]))
			_clock(q, maxf(-lead, minf(up, top)), dt)
			if lead <= 0.0: q.c = maxf(q.c, -0.02)
			if q.c >= 0.0 or lead < -0.04: q.c = maxf(q.c, 0.0); L.pop_front()
		elif q.on:
			q.r = lerpf(1.0, 0.55, smoothstep(0.14, q.t1, q.c)); q.c += dt * q.r
			if q.c >= q.t1: q.on = false; q.rest = 0.0
		else: q.rest += dt
	var k3 := _to(al, al_v, 1.0 if e.alert or cut[0].on or cut[1].on else 0.0, 0.11, dt); al = clampf(k3.x, 0.0, 1.0); al_v = k3.y

func _start(q: SaberArt.Swing, kind: String, lead: float) -> void:
	var m: Array = SaberArt._t[kind]; q.kind = kind; q.o = m[0]; q.n = m[1]; q.t0 = m[2]; q.t1 = q.t0 + (q.n - 1) / SaberArt.HZ
	q.c = maxf(q.t0, -maxf(lead, 0.12)); q.r = 0.0 if q.c <= q.t0 else 1.0; q.to = q.c; q.on = true; q.swung = false; q.id += 1; q.half = clampf(0.05 + 0.16 * (lead - SaberArt.BLOW), 0.05, 0.11)

func _doing(g: int) -> int:
	if stance == "" or cut[0].on or cut[1].on:
		if stance == "" or g == 0 or cut[g - 1].on: return super._doing(g)
	half = float(STANDS[stance].half); return 1 << 30 | stance_n

func _stands(g: int, ago: float) -> void:
	if stance == "": super._stands(g, ago); return
	var F: Array = forms[stance]
	match g:
		0: sV[0] = F[0][0]; sQ[0] = F[1][0]; sQ[1] = F[1][1]
		1: sV[1] = F[0][1]; sV[2] = F[0][2]; sQ[2] = F[1][2]; sQ[3] = F[1][3]
		2: sV[3] = F[0][3]; sV[4] = F[0][4]; sQ[4] = F[1][4]; sQ[5] = F[1][5]

func _stance(i: int) -> Vector3:
	if stance != "" and STANDS[stance].has("feet"): var p: Vector2 = STANDS[stance].feet[i]; return Vector3(p.x, 0.0, p.y)
	return super._stance(i)

var anew := false
func _afresh() -> void: super._afresh(); anew = true
## his feet while his mind throws him about faster than anybody runs: as WAYS has them, under him; at its end a step down each
func _feet(dt: float, real: float) -> void:
	if glide == "":
		if _was != "":
			_was = ""; moving = false
			for i in 2: from[i] = at[i]; fturn[i] = turned[i]; ftilt[i] = tilt[i]; flift[i] = lift[i]; own[i] = 0.0; on[i] = false
		super._feet(dt, real); return
	if even: var g: Vector3 = e.g.position; went_v = Vector3(g.x - last.x, 0.0, g.z - last.z) / maxf(real, 0.001)
	anew = false; var ok := _after(real)
	if anew or not ok:   # (come back into your sight in the midst of it: as he goes now, not up from standing)
		_was = glide; moving = false; run_k = 0.0; run_v = 0.0; hip_y = 0.0; stood = e.yaw
		for i in 2:
			var w: Array = WAYS[glide][i]; var p := _world(Vector3(w[0], 0.0, w[1])); at[i] = Vector3(p.x, e.pos.y, p.z); lift[i] = w[2]; tilt[i] = w[3]; foot[i] = Vector4(p.x, p.z, w[2], w[3]); on[i] = false; own[i] = 0.5; turned[i] = float(e.yaw) + float(w[4]) * (1.0 if i == 0 else -1.0)
		return
	var new := _was != glide; _was = glide; moving = false; pace = 0.0; stood = e.yaw; hip_y = lerpf(hip_y, 0.0, 1.0 - exp(-dt * 14.0))
	var k2 := _to(run_k, run_v, 0.0, 0.06, dt); run_k = clampf(k2.x, 0.0, 1.0); run_v = k2.y
	var go := went_v if even else vel
	for i in 2:
		var w: Array = WAYS[glide][i]; var p := _world(Vector3(w[0], 0.0, w[1])) + ro; var D := Vector4(p.x, p.z, w[2], w[3])
		if new and on[i]: own[i] = 1.0; tilt[i] += heel[i]; foot[i].w = tilt[i]   # (off the ground: his leg comes to its full length, and he up from it, in a tenth of a second)
		_air(i, D, D + Vector4(go.x, go.z, 0.0, 0.0) * dt, new, dt); at[i].y = e.pos.y; on[i] = false; own[i] = move_toward(own[i], 0.5, dt * 4.5); heel[i] = 0.0
		turned[i] = lerp_angle(turned[i], float(e.yaw) + float(w[4]) * (1.0 if i == 0 else -1.0), 1.0 - exp(-dt * 40.0))
