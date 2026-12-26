class_name JetVoice
extends RefCounted
## What is heard of an aircraft that flies by: the final chapter's 샛별-4 (1.102.0, the owner's: "비행하는 소리도 만들어. 초장거리 정찰용이야."), and
## since (1.110.0) the 샛별-9 (the owner's "넣어.") and the AN-2, whose sounds are made and mixed as a propeller's (KINDS; what follows is the jet's).
## Three loops made by tools/saetbyol/sound.py go round on the voices Snd keeps for what hums as it flies (Snd.hum), mixed as a jet is
## heard: the whine of its fan from before it, the roar of its exhaust from behind it, and from far off only the low of it, the high
## eaten by the air on the way. Sound takes its time: what is heard now left it where it was then, so a jet high overhead is heard to
## come from behind where it is seen, it comes at you high and goes away low, and its roar arrives once it has gone by.
## One to a jet: made with the first of the three voices it may have (Snd.HUM has four), and told each frame where the jet is:
##   var v := JetVoice.new(0)  ...  v.fly(dt, rig.root.global_transform, rig.power)        (JetVoice.new(0, "s9"): the 샛별-9's; "a2": the AN-2's)
## Not told, it is gone in a tenth of a second (a pause, the fight's end, the jet shot down): nothing has to be stopped.

const SPEED := 340.0          # of sound (m/s)
const STEP := 0.05            # how often where the jet was is kept (s), and for how long: 8 s are 2.7 km
const KEPT := 160
const LOOPS := ["s4_whine", "s4_roar", "s4_far"]
const LOUD := [0.50, 0.85, 0.95]      # each as loud as it gets, close by
## what each kind is heard by: its loops (from before it, its own roar or buzz, from far off), how loud each gets, whether a propeller makes it, and how low its
## note is once its engine no more than turns (a jet's hardly falls; a propeller winds down with it, as when it is shot dead)
const KINDS := {
	"s4": {"loops": LOOPS, "loud": LOUD, "prop": false, "low": 0.86},
	"s9": {"loops": ["s9_whine", "s9_buzz", "s9_far"], "loud": [0.36, 0.72, 0.85], "prop": true, "low": 0.45},
	"a2": {"loops": ["a2_engine", "a2_prop", "a2_far"], "loud": [0.66, 0.70, 0.95], "prop": true, "low": 0.40}}
var kind := "s4"; var first := 0
var _p := PackedVector3Array(); var _f := PackedVector3Array(); var _w := PackedFloat32Array()   # where it was, which way its nose pointed, how hard its engine burned: a ring, STEP apart to the dot (else its speed, and so its note, would tremble with the frames), the last at _n
var _n := -1; var _new := true; var _since := 0.0; var _at := Vector3.ZERO; var _nose := Vector3.BACK; var _power := 0.0     # (how long ago the last was kept; where it is now)
var _late := 0.0              # how long ago what is heard now left it
var heard := {}               # what hear() found last (the tests and the show read it)

func _init(voice := 0, what := "s4") -> void: first = voice; kind = what

## how loud a jet is from so far off (the game's own fall-off is for things in a room or a street): a tenth of it at 850 m, a hum at 3 km
static func level(d: float) -> float: return pow(minf(1.0, 40.0 / maxf(d, 1.0)), 0.75)
## how much of each loop, from the way it is looked at (c: 1 from straight before it, -1 from straight behind) and how far off
static func mix(c: float, d: float, power: float) -> Vector3:
	var fore := lerpf(0.10, 1.0, smoothstep(-0.35, 0.75, c)); var a := acos(clampf(c, -1.0, 1.0)); var aft := 0.24 + 0.76 * exp(-pow((a - 2.45) / 0.80, 2.0))   # (a jet's roar is loudest some forty degrees off its wake)
	return Vector3(fore * exp(-d / 320.0) * (0.55 + 0.45 * power), aft * exp(-d / 850.0) * (0.30 + 0.70 * power * power), (0.45 + 0.55 * aft) * (1.0 - exp(-d / 380.0)) * (0.40 + 0.60 * power))
## the same of what a propeller drives: its buzz is loudest abeam, in the plane it turns in, and thinnest straight before it, where its engine is heard best
static func mix_prop(c: float, d: float, power: float) -> Vector3:
	var fore := lerpf(0.22, 1.0, smoothstep(-0.5, 0.85, c)); var beam := 0.34 + 0.66 * (1.0 - c * c) + 0.10 * maxf(0.0, -c)
	return Vector3(fore * exp(-d / 420.0) * (0.25 + 0.75 * power), beam * exp(-d / 700.0) * power * (0.35 + 0.65 * power), (0.40 + 0.60 * beam) * (1.0 - exp(-d / 420.0)) * power)

## where it is now, and where it was at each STEP on the way since the last time
func tell(dt: float, at: Vector3, nose: Vector3, power: float) -> void:
	if _n < 0: _p.resize(KEPT); _f.resize(KEPT); _w.resize(KEPT); _p.fill(at); _f.fill(nose); _w.fill(power); _n = 0; _since = 0.0; _new = true
	else:
		if _new: _new = false; var v := (at - _at) / maxf(dt, 1e-4); for i in KEPT: _p[(KEPT - i) % KEPT] = _at - v * (i * STEP)   # (before it was first told of it had been coming the same way: else it would be heard to stand still till that sound had passed)
		var k := int((_since + dt) / STEP)
		for i in range(maxi(1, k - KEPT + 1), k + 1): var u := clampf((i * STEP - _since) / dt, 0.0, 1.0); _n = (_n + 1) % KEPT; _p[_n] = _at.lerp(at, u); _f[_n] = _nose.lerp(nose, u); _w[_n] = lerpf(_power, power, u)
		_since += dt - k * STEP
	_at = at; _nose = nose; _power = power

func _was(ago: float) -> Array:   # where it was so long ago (s)
	if ago <= _since: var q := ago / maxf(_since, 1e-6); return [_at.lerp(_p[_n], q), _nose.lerp(_f[_n], q), lerpf(_power, _w[_n], q)]
	var k := minf((ago - _since) / STEP, KEPT - 1.001); var i := int(k); var u := k - i; var b := (_n - i + KEPT) % KEPT; var c := (b - 1 + KEPT) % KEPT
	return [_p[b].lerp(_p[c], u), _f[b].lerp(_f[c], u), lerpf(_w[b], _w[c], u)]

## what reaches an ear there now: from where, how long it was on its way, how high (1 as it was made), how much of each loop
func hear(ear: Vector3) -> Dictionary:
	for i in 12:   # (what is heard now left it when it was as far off as sound has come since: closed in on, from the last frame's)
		var s: float = (_was(_late)[0] as Vector3).distance_to(ear) / SPEED
		if absf(s - _late) < 0.0005: break
		_late = minf(s, (KEPT - 2) * STEP)
	var w := _was(_late); var from: Vector3 = w[0]; var d := from.distance_to(ear); var way := (ear - from) / maxf(d, 0.01)
	var v := (from - (_was(_late + STEP * 2.0)[0] as Vector3)) / (STEP * 2.0); var pitch := 1.0 / clampf(1.0 - v.dot(way) / SPEED, 0.45, 2.2)
	var c := way.dot((w[1] as Vector3).normalized()); var K: Dictionary = KINDS[kind]
	heard = {"from": from, "late": _late, "far": d, "pitch": pitch * lerpf(K.low, 1.0, w[2]), "loud": level(d), "mix": mix_prop(c, d, w[2]) if K.prop else mix(c, d, w[2])}
	return heard

## the aircraft there now (its nose to +z), its engine burning or turning so hard (0 .. 1): heard. gain: how loud among everything else
func fly(dt: float, where: Transform3D, power := 0.8, gain := 1.0) -> void:
	tell(dt, where.origin, where.basis.z, power); var h := hear(Snd.listener); var m: Vector3 = h.mix; var K: Dictionary = KINDS[kind]
	for i in 3: Snd.hum(first + i, K.loops[i], gain * float(K.loud[i]) * float(h.loud) * m[i], h.from, h.pitch)
