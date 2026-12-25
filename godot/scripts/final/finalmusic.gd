class_name FinalMusic
extends RefCounted
## 최종장's music ((다음 버전)): "마지막 하늘", made for it (tools/airbase/music.py; D minor, 126 BPM). Its fight goes round in 24 bars, in
## three stems begun together: the drum and the deep strings (always), the chase over them (as the raid comes on), the tune (as it
## swarms, in the last wave, with the base nearly gone); how pressed the base is, AirRaid.mood says. The film before it has a piece of
## its own, laid on the film's cuts (FinalFilm.CUTS), which runs into the fight's first beat; and there is one for each end. 최종장2's
## (FinalMusic.new(2)) is a set of the same make, "내려가는 길" (tools/airbase/music2.py; D minor, 108 BPM, a march on foot): its deep part is
## breath held before they have seen you, the march over it once they have, the tune for the clock's last minute, the radar's last wave
## and their commander (Assault.mood); its ending is laid on the ending's own film (FieldFilm.CUTS). Lost, both have the one song. Music
## keeps it (step, each frame, with what the stage says: Main.final_for) and it is gone in a third of a second when the stage has no
## more to say. Its players are made the first time it is asked for: the final chapter's files can come after the game itself.

const SONGS := {"low": "f1_low", "mid": "f1_mid", "high": "f1_high", "film": "f1_film", "won": "f1_won", "lost": "f1_lost"}
const SONGS2 := {"low": "f2_low", "mid": "f2_mid", "high": "f2_high", "film": "f2_film", "won": "f2_won", "lost": "f1_lost"}      # 최종장2's
const STEMS := ["low", "mid", "high"]
const LOOP := 24.0 * 240.0 / 126.0; const LOOP2 := 24.0 * 240.0 / 108.0      # the stems' way round, s
const SEAT := 30.0; const SEAT2 := 21.0      # where in the film's piece the fight's first beat falls
const LONG := {"film": 32.0, "won": 11.5, "lost": 9.5}; const LONG2 := {"film": 23.0, "won": 22.0, "lost": 9.5}
const GAIN := 0.36; const GAINS := {"film": 0.52, "won": 0.62, "lost": 0.62}      # (the fight's under the gun; the film's has less over it)
const UP := 1.1; const HOLD := 3.0; const DOWN := 4.5      # the mood: how quickly a stem comes in, how long it stays, how slowly it goes (s)
const OUT := 0.35; const OFF_BY := 0.2; const AGAIN := 1.2      # gone in; the film's piece put right when this far off, no sooner than this again (as QueenMusic's)

var p := {}                  # name -> its player
var songs: Dictionary = SONGS; var loop := LOOP; var seat := SEAT; var long: Dictionary = LONG      # which of the two sets it is
func _init(part := 1) -> void:
	if part == 2: songs = SONGS2; loop = LOOP2; seat = SEAT2; long = LONG2

var on := false; var at := 0.0; var k := 0.0            # the stems: going round, where, how much of them
var mood := 0.0; var _held := 0.0
var one := ""; var one_at := 0.0; var one_k := 0.0; var _right := AGAIN; var _said := ""      # the film's piece or an end's: which, where, how much of it; the end already told

func have() -> bool:
	if not p.is_empty(): return true
	if not ResourceLoader.exists(Music.DIR + str(songs.low) + ".ogg"): return false
	for n: String in songs: p[n] = Music._player(songs[n], STEMS.has(n))
	var st: Array = STEMS.map(func(n: String) -> AudioStream: return p[n].stream); Snd.music_loops(st); Snd.music_together(st); return true
## the web's samples of them: made ready in the briefing, let go of with another stage's (Music.WARM)
func players(make: bool) -> Array:
	if make: have()
	return p.values()
func heard() -> Array: return p.keys().filter(func(n: String) -> bool: return p[n].playing).map(func(n: String) -> String: return songs[n])
func state() -> Dictionary: return {"on": on, "at": at, "mood": mood, "one": one, "one_at": one_at, "ids": p.keys().map(func(n: String) -> Array: return [songs[n], str(p[n].stream.get_instance_id())])}

## each frame: dt: the audio since the last one (Music._elapsed), env: at most a second of it; c: {} for none of it, else film (its
## clock, or under 0), mood, paused, end ("", "won", "lost"; "wait": over, and its song still to come)
func step(dt: float, env: float, c: Dictionary) -> void:
	if (c.is_empty() and p.is_empty()) or not have(): return
	var film: float = c.get("film", -1.0); var end: String = c.get("end", ""); var g := Music.volume * Snd.volume * (0.4 if c.get("paused", false) else 1.0); _right += dt
	# the film's own piece where the film is, or what the end has to say, once
	if one != "":
		one_at += dt
		if one_at >= float(long[one]): _drop()
	if film >= 0.0 and film < seat:
		if one != "film" or (absf(one_at - film) > OFF_BY and _right >= AGAIN): _play("film", film)
	elif p.has(end) and _said != end: _said = end; _play(end, 0.0)
	if end == "": _said = ""
	var keep := one != "" and ((one == "film" and (film >= 0.0 or (one_at > seat - 0.4 and not c.is_empty()))) or one == end)
	if one != "":
		one_k = move_toward(one_k, 1.0 if keep else 0.0, env / (0.06 if keep else OUT)); Music._vol(p[one], float(GAINS[one]) * one_k * g)
		if one_k <= 0.0 and not keep: _drop()
	# the fight's three, from where the film's piece has run to (its last bar is theirs), else from their first beat
	var fight := not c.is_empty() and film < 0.0 and end == ""
	if fight and not on: _begin(one_at - seat if one == "film" and one_at > seat - 0.4 else 0.0)
	elif on: at = fposmod(at + dt, loop)
	if not on: return
	k = move_toward(k, 1.0 if fight else 0.0, env / (0.03 if fight else (0.5 if end != "" else OUT)))
	if k <= 0.0 and not fight: _stop(); return
	var m: float = clampf(c.get("mood", 0.0), 0.0, 2.0) if fight else mood
	if m >= mood: mood = move_toward(mood, m, env / UP); _held = HOLD
	else:
		_held -= env
		if _held <= 0.0: mood = move_toward(mood, m, env / DOWN)
	Music._vol(p.low, GAIN * g * k * lerpf(0.82, 1.0, minf(1.0, mood))); Music._vol(p.mid, GAIN * g * k * minf(1.0, mood)); Music._vol(p.high, GAIN * g * k * clampf(mood - 1.0, 0.0, 1.0))

func _begin(from: float) -> void:
	on = true; mood = 0.0; _held = 0.0; at = fposmod(from, loop); k = 1.0 if from == 0.0 else 0.0; var starts := {}
	for n: String in STEMS: p[n].pitch_scale = 1.0; Music._vol(p[n], 0.0); starts[p[n]] = at
	Music._begin(starts); at -= Music.lead; Music._say("final fight %.2f" % from)
func _stop() -> void:
	on = false; k = 0.0; mood = 0.0
	for n: String in STEMS: p[n].stop()
func _play(n: String, t: float) -> void:
	if one != "" and one != n: p[one].stop()
	one = n; one_at = t; _right = 0.0; one_k = 1.0 if t < 0.06 else 0.0; Music._vol(p[n], float(GAINS[n]) * one_k * Music.volume * Snd.volume); p[n].play(t); Music._say("final %s %.2f" % [n, t])
func _drop() -> void: p[one].stop(); one = ""; one_k = 0.0
