class_name WarMusic
extends RefCounted
## Stage 8's music (1.117.0, the owner's pick: "개전, 총반격, 점령에 맞춰 곡이 바뀌면"), made by tools/make_war_music.py: three songs on one
## tune, 120 beats a minute, 32 bars (64 s) each, round and round:
##   open  the war begins, till the South's counter-attack; its second layer comes up with how much of the two armies is fighting
##   turn  the counter-attack; its second layer once Pyongyang is taken
##   win   all of the North is taken: a hymn and a march, a step of the parade's to a beat (WarWin.beat)
## One gives way to the next at a bar line (2 s at the most), the new one from its first bar. A great bomb: all of it nearly gone at once,
## and slowly back. It goes by real time, as the camera does: slow motion does not slow it. Music keeps it (step, each frame); what it is
## told is WarUi.music's

const SONGS := {"open": ["w_open", "w_open2"], "turn": ["w_turn", "w_turn2"], "win": ["w_win"]}
const BAR := 2.0; const LONG := 64.0
const FREE := 1.6             # the last song has no guns over it: louder by this
const GAIN := 0.34           # under the guns, as the other stages' (음량 and 음악 on top)
const OUT := 0.6             # the last song gone in this, once the next has begun
const LEFT := 2.0            # ...and once the stage is left
const HUSH := 0.06; const HUSH_FOR := 5.0; const HUSH_BACK := 6.0   # a great bomb: down to this, so long, and back over so long

var on := false; var cue := ""; var at := 0.0   # (the song heard, and where it is: seconds, of LONG)
var k := {"open": 0.0, "turn": 0.0, "win": 0.0} # how much of each is heard
var more := 0.0                                 # how much of the second layer
var hush := 99.0; var fade := 0.0
var _p := {}; var _bombs := -1

## made when they are first wanted, not as the game starts: on the web they are not there till stage 8's pack has come (StagePack, 1.117.0)
func have() -> bool:
	if not _p.is_empty(): return true
	if not ResourceLoader.exists(Music.DIR + "w_open.ogg"): return false
	for c: String in SONGS: _p[c] = (SONGS[c] as Array).map(func(s: String) -> AudioStreamPlayer: return Music._player(s, true))
	var st := players().map(func(q: AudioStreamPlayer) -> AudioStream: return q.stream); Snd.music_loops(st); Snd.music_together(st); return true
func players(make := false) -> Array:
	if make: have()
	return [] if _p.is_empty() else _p.open + _p.turn + _p.win
func heard() -> Array:
	var l := []; for c: String in _p: for i in SONGS[c].size(): if _p[c][i].playing: l.push_back(SONGS[c][i])
	return l
func state() -> Dictionary: return {"on": on, "cue": cue, "at": at, "k": k.duplicate(), "more": more, "fade": fade, "hush": quiet()}

func _start(c: String, from: float) -> void:
	cue = c; k[c] = 1.0; more = 0.0; at = from; var starts := {}; for p: AudioStreamPlayer in _p[c]: p.stop(); starts[p] = from
	_level(c, 0.0); Music._begin(starts); at -= Music.lead; Music._say("war %s" % c)
func quiet() -> float: return HUSH if hush < HUSH_FOR else lerpf(HUSH, 1.0, smoothstep(0.0, 1.0, clampf((hush - HUSH_FOR) / HUSH_BACK, 0.0, 1.0)))
func _level(c: String, g: float) -> void:
	for i in _p[c].size(): Music._vol(_p[c][i], g * float(k[c]) * (1.0 if i == 0 else more))
func stop() -> void:
	on = false; cue = ""; at = 0.0; fade = 0.0; _bombs = -1; hush = 99.0
	for c: String in k: k[c] = 0.0
	for p: AudioStreamPlayer in players(): p.stop()

## each frame. dt: the audio since the last one, env: at most a second of it; ctx: {cue ("": none), more (0..1), bombs, paused}, or {}: not in the stage
func step(dt: float, env: float, ctx: Dictionary) -> void:
	var want: String = ctx.get("cue", "")
	if want == "":
		if not on: return
		fade = move_toward(fade, 0.0, env / LEFT); if fade <= 0.0: stop(); return
	elif not have(): return
	elif not on: on = true; fade = 1.0; _bombs = int(ctx.get("bombs", 0)); _start(want, 0.0)
	else: fade = move_toward(fade, 1.0, env / LEFT)
	var was := at; at += dt
	if want != "" and want != cue and floorf(at / BAR) > floorf(was / BAR): _start(want, fposmod(at, BAR))
	at = at if at < LONG else fposmod(at, LONG)
	for c: String in k:
		if c == cue or k[c] <= 0.0: continue
		k[c] = move_toward(k[c], 0.0, env / OUT); if k[c] <= 0.0: for p: AudioStreamPlayer in _p[c]: p.stop()
	if want != "":
		more = move_toward(more, clampf(float(ctx.get("more", 0.0)), 0.0, 1.0), env / 3.0); var b := int(ctx.get("bombs", 0))
		if b > _bombs: hush = 0.0
		_bombs = b
	hush += env; var g := GAIN * Music.volume * Snd.volume * fade * quiet() * (0.4 if ctx.get("paused", false) else 1.0)
	for c: String in k: if k[c] > 0.0: _level(c, g * (FREE if c == "win" else 1.0))
