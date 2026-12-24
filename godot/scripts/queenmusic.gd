class_name QueenMusic
extends RefCounted
## 4-2's queen bee drone's music (1.102.0, the owner's: "스킬쓸때 bgm도 동영상처럼 나오게해"). Stage 4 has no music of its own: as she charges
## and as she drinks her honey, what plays in the owner's film of it is heard, played anew (tools/make_queen_music.py) and laid on her
## own clock: the charge's climbs as she gathers and opens out as she flies (3.0 s), the honey's comes home as she sighs (4.5 s).
## Music keeps it (step, each frame, whatever the game is at); she asks for it (hold: QueenFx, each frame of the fight, on to its last
## note though her way is over before that). Not asked for (paused, she shot down, you fallen, the stage left) it is gone in a third
## of a second; asked for again it goes on from where she is, so that it opens as she flies however long the pause was

const SONGS := {"charge": "q_charge", "honey": "q_honey"}
const LONG := {"charge": 7.5, "honey": 8.3}        # all of each, seconds
const GAIN := {"charge": 0.56, "honey": 0.64}      # a little over the other stages' music, which it has to itself here; her voice well over it, as in the films (음량 and 음악 on top)
const OUT := 0.35        # not asked for any more: gone in this
const OVER := 0.08       # one into the other
const OFF_BY := 0.2      # this far from where she is (a frame that took long, a blow that held her): put right
const AGAIN := 1.2       # ...but no sooner than this after the last time: where the frames are so long that the fight goes on slower than the song (main.gd's twentieth of a second a frame), a song put right at every fifth of a second would only stutter

class Deck:
	var p: AudioStreamPlayer; var way := ""; var at := 0.0; var k := 0.0; var on := false; var sec := OVER   # (where it is, how much of it is heard, whether it is to be, how quickly it comes and goes)
var decks: Array[Deck] = []      # two for each, so that one can go over into itself
var cur: Deck = null; var last_t := -1.0; var asked := -1; var righted := AGAIN   # (since it was last put right)

func make() -> void:
	for way: String in SONGS:
		for i in 2: var d := Deck.new(); d.p = Music._player(SONGS[way], false); d.way = way; decks.push_back(d)
## the web's samples of them made one a frame as the stage begins, should its briefing not have been (Music.WARM)
var warming := false
func warm() -> void: warming = true; Music._warm(players())
func players() -> Array: return decks.map(func(d: Deck) -> AudioStreamPlayer: return d.p)
## what is heard now (the tests, Music.status)
func heard() -> Array: return decks.filter(func(d: Deck) -> bool: return d.p.playing).map(func(d: Deck) -> String: return SONGS[d.way])

## where her music is, and its two songs' streams as the web's samples know them (the browser's checks)
func state() -> Dictionary: return {"way": cur.way if cur != null else "", "at": cur.at if cur != null else -1.0, "ids": {"q_charge": str(decks[0].p.stream.get_instance_id()), "q_honey": str(decks[2].p.stream.get_instance_id())}}

## she is t seconds into this way of hers (or as far past its end)
func hold(way: String, t: float) -> void:
	asked = 2; var moved := t > last_t + 0.0001; last_t = t
	if t >= float(LONG[way]): return
	if cur == null or cur.way != way: righted = AGAIN; _start(way, t)
	elif absf(cur.at - t) > OFF_BY and moved and righted >= AGAIN: righted = 0.0; _start(way, t)
	else: cur.on = true; cur.sec = OVER
func _start(way: String, t: float) -> void:
	var free: Deck = null
	for d in decks:
		if d.way == way and d != cur and (free == null or d.k < free.k): free = d
	if cur != null:
		cur.on = false; cur.sec = OVER if cur.way == way else OUT
		if cur.k <= 0.0: cur.p.stop()   # (not heard yet: nothing to let out, and step would pass it by)
	free.at = t; free.on = true; free.sec = OVER; free.k = 1.0 if t < 0.06 else 0.0   # (from its first note whole; from anywhere else let in)
	cur = free; last_t = t; _level(free); free.p.play(t); Music._say("queen %s %.2f" % [way, t])
func _level(d: Deck) -> void: Music._vol(d.p, float(GAIN[d.way]) * d.k * Music.volume * Snd.volume)

## each frame: dt: the audio since the last one (Music._elapsed), env: at most a second of it
func step(dt: float, env: float) -> void:
	righted += dt
	if warming: Music._warm_step(); warming = not Music._pending.is_empty()
	if asked >= 0: asked -= 1
	if asked < 0 and cur != null: cur.on = false; cur.sec = OUT
	for d in decks:
		if not d.on and d.k <= 0.0: continue
		d.at += dt; d.k = move_toward(d.k, 1.0 if d.on else 0.0, env / d.sec); _level(d)
		if (d.k <= 0.0 and not d.on) or d.at >= float(LONG[d.way]) + 0.3: d.p.stop(); d.k = 0.0; d.on = false; if d == cur: cur = null
