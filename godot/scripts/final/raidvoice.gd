class_name RaidVoice
extends RefCounted
## What is heard at 최종장1 (1.110.0): your gun, what flies, what goes off and where (its takes: tools/airbase/sound.py; the big
## aircraft's: JetVoice). The field is a kilometre across, so a sound keeps to a field's own fall-off (JetVoice.level: a tenth of it at
## 850 m) and not to a room's, takes its time to arrive (a third of a second for every hundred metres, LATE at most, so that what
## is seen and what is heard stay one thing) and has lost its top once it has come from far off. The loops are asked for each frame
## (step) and stopped by hush: a pause, your fall, the film, the stage left. Drawn from no random numbers of the game's.

const SOUND := 340.0; const LATE := 1.1
const FAR := 330.0        # from here on a great explosion is the far one's take
const GUN := 0.62         # the gun is on nearly all the time: under what goes off, over what flies
const NEXT := 0.40        # another gun of the ridge, ten metres from you
const BUZZ := {"dart": ["f1_buzz", 0.75, 1.0], "cross": ["f1_buzz", 0.66, 1.26], "hexa": ["drone_hum", 0.90, 0.92]}   # each drone's loop, how loud, how high (four of them a hundred metres off: a little under your gun)
const DIVE := 1.4         # ...and one that comes down on you, as loud as the gun by the time it is there
const BIG := {"an2": "a2", "s9": "s9", "s4": "s4", "jet": "s4"}      # (jet: 최종장2's, (다음 버전): the same kind of engine, with f3_jet as it goes over)
var raid
var _late: Array = []     # [when, name, gain, at]: on their way
var bed := "f1_amb"; var more: Array = []      # what is heard all the time; what else is read in before the fight (NightRaid)
var _on := false; var _fired := 0.0; var _jet = null; var _who: Array = [null, null, null, null]; var _pit: Array = [1.0, 1.0, 1.0, 1.0]; var _low := 0; var t := 0.0

## a place to play it at that is as loud as it would be from there out here, and on the same side (Snd.place reckons in rooms)
static func ear(p: Vector3, near := 40.0, slope := 0.75) -> Vector3:
	var to := p - Snd.listener; var d := to.length(); if d < 0.5: return p
	var k := pow(minf(1.0, near / d), slope); return Snd.listener + to / d * minf(d, maxf(0.0, (1.6 / maxf(k, 0.041) - 1.0) / 0.09))

## everything of the fight's read in before it (on the web each sound is made the browser's own as well: the first of a kind would
## hold the picture up)
const FIGHT := ["f1_gun", "f1_gun_end", "f1_spin", "f1_belt", "f1_ready", "f1_hot", "f1_boom", "f1_far", "f1_burst", "f1_clank", "f1_theirs", "f1_launch", "f1_chute", "f1_radio", "f1_klaxon", "f1_siren", "f1_drop", "f1_gun2", "f1_work", "f1_sit", "f1_down", "f1_tarp"]
func warm() -> void:
	var loops: Array = ["f1_buzz", "drone_hum"]
	for k: String in BIG: loops.append_array(JetVoice.KINDS[BIG[k]].loops)
	Snd.rounds_ready(loops)
	for n: String in FIGHT + more:
		for st: AudioStream in Snd.takes(n):
			if OS.has_feature("web") and not AudioServer.is_stream_registered_as_sample(st): AudioServer.register_stream_as_sample(st)

## something out there: heard when its sound has come so far
func far(name: String, gain: float, at: Vector3) -> void:
	var wait := minf(at.distance_to(Snd.listener) / SOUND, LATE)
	if wait < 0.03: _now(name, gain, at)
	else: _late.push_back([t + wait, name, gain, at])
func _now(name: String, gain: float, at: Vector3) -> void:
	var d := at.distance_to(Snd.listener)
	if name == "f1_boom" and d > FAR: name = "f1_far"; gain *= 2.4
	if name == "f1_burst": Snd.play(name, gain, ear(at, 60.0, 0.5), true)      # (what you brought down: heard a good way over the gun)
	else: Snd.play(name, gain, ear(at), true)
## something at your elbow, or on the radio
func here(name: String, gain: float) -> void: Snd.play(name, gain, null, true)

func step(dt: float) -> void:
	come(dt); Snd.loop(bed, 0.6); var s: Flak = raid.seat; var on: bool = s.on and s.firing and s.spun > 0.55
	if on: _fired += dt; Snd.loop("f1_gun", GUN, 1.0 - 0.03 * s.heat)
	elif _on: Snd.loop("f1_gun", 0.0); if _fired > 0.06: here("f1_gun_end", 0.42); _fired = 0.0
	_on = on; var w := maxf(s.spun * 0.45, minf(1.0, absf(s.turn_v) / Flak.SLEW) * 0.32) if s.on else 0.0; Snd.loop("f1_spin", w if w > 0.02 else 0.0, 0.62 + 0.45 * s.spun + 0.10 * minf(1.0, absf(s.turn_v)))
	_ridge(dt); _sky(dt); var g: float = raid.guard; var low := 0 if g > 50.0 else (1 if g > 25.0 else 2)
	if low > _low and g > 0.0: _low = low; here("f1_klaxon", 0.6)
	elif g > 60.0: _low = 0
## the other guns of the ridge: those a man fires, and now and then a clatter from one whose belt is being changed
var _seen: Array = [false, false, false, false, false]; var _busy: Array = [0.0, 0.0, 0.0, 0.0, 0.0]
func _ridge(dt: float) -> void:
	var loud := 0.0
	for m: Mount in raid.ab.posts:
		var own_: bool = raid.seat.on and m == raid.seat.gun; var fires: bool = not own_ and m.firing and m.spun > 0.55; var d := m.at.distance_to(Snd.listener)
		if fires: loud += pow(10.5 / maxf(d, 6.0), 2.0)
		elif _seen[m.i] and not own_: _now("f1_gun_end", 0.24, m.at + Vector3(0, 1.2, 0))
		_seen[m.i] = fires; if m.reload_t <= 3.0 or m.reload_t > Flak.RELOAD - 4.8: _busy[m.i] = 0.4; continue
		_busy[m.i] -= dt; if _busy[m.i] <= 0.0: _busy[m.i] = randf_range(2.2, 4.6); Snd.play("f1_work", 0.40 if d < 4.0 else 0.30, null if own_ else m.at + Vector3(0, 1.0, 0), true)
	Snd.loop("f1_gun2", NEXT * minf(1.25, sqrt(loud)), 0.985)
## what was on its way: arrived
func come(dt: float) -> void:
	t += dt
	for q: Array in _late.duplicate(): if t >= float(q[0]): _late.erase(q); _now(q[1], q[2], q[3])

## the big aircraft nearest you on the first three of the voices that hum (JetVoice), the nearest drones on what is left of the four
func _sky(dt: float) -> void:
	var e := Snd.listener; var near = null; var best := 2400.0; var small: Array = []
	for f in raid.list:
		if f.gone: continue
		var d: float = f.at.distance_to(e)
		if f.heavy:
			if d * (0.75 if f == _jet else 1.0) < best: best = d; near = f
		elif f.live and BUZZ.has(f.kind) and d < 700.0: small.push_back([d * (0.55 if f.at_you and f.state == "dive" else 1.0) * (0.7 if _who.has(f) else 1.0), f])
	_jet = near
	for f in raid.list:
		if not f.heavy or f.gone: continue
		if f.voice == null: f.voice = JetVoice.new(0, BIG[f.kind])
		var power := 0.75 if f.live else maxf(0.12, 0.7 - f.st * 0.3)
		if f == near: f.voice.fly(dt, Transform3D(f.b, f.at), power)
		else: f.voice.tell(dt, f.at, f.b.z, power)
	small.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0]); var first := 3 if near != null else 0; var want: Array = small.slice(0, 4 - first).map(func(q: Array): return q[1])
	for i in 4: if i < first or not want.has(_who[i]): _who[i] = null
	for f in want:
		if _who.has(f): continue
		for i in range(first, 4): if _who[i] == null: _who[i] = f; _pit[i] = 1.0; break
	for i in range(first, 4):
		var f = _who[i]; if f == null: continue
		var to: Vector3 = e - f.at; var d := maxf(to.length(), 1.0); var B: Array = BUZZ[f.kind]; _pit[i] = lerpf(_pit[i], 1.22 if f.state == "dive" else 1.0, 1.0 - exp(-dt * 4.0))
		Snd.hum(i, B[0], float(B[1]) * JetVoice.level(d) * (DIVE if f.at_you and f.state == "dive" else 1.0), f.at, float(B[2]) * _pit[i] / clampf(1.0 - f.vel.dot(to / d) / SOUND, 0.6, 1.7))

## nothing goes on: a pause, the fall, the screen after it (what hums stops by itself when it is not asked for)
func hush() -> void:
	for n: String in ["f1_gun", "f1_gun2", "f1_spin", bed]: Snd.loop(n, 0.0)
	_seen.fill(false)
	_on = false; _fired = 0.0
func gone() -> void: hush(); _late.clear(); _who = [null, null, null, null]; _jet = null; Snd.hush("f1_"); Snd.hush("f3_"); raid = null
func begin() -> void: _late.clear(); _on = false; _fired = 0.0; _jet = null; _who = [null, null, null, null]; _low = 0; Snd.hum_ready()
