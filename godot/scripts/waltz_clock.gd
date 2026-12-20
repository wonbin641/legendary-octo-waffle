class_name WaltzClock
extends RefCounted
## Stage 5-4's clock (1.90.0, the owner's guide §6.1.3): the living room's waltz, three beats a bar at 180 beats a minute (a bar
## a second, so "bars" and "seconds" read the same here). Every attack in the room falls on a beat of it, most on a bar's first
## (its downbeat): the music sets where the beats are (Music.l_time while the living set plays: the room hears what it sees),
## play time how long things take (game_t). Store an attack's time as strike_at() and compare it with game_t, never now() plus
## something (now() goes round at LOOP and jumps whole bars at the music's cues and the needle's skips).

const BPM := 180.0
const BEATS := 3
const BEAT := 60.0 / BPM              # 0.3333 s
const BAR := BEAT * BEATS             # 1.0 s
const BARS := 32
const LOOP := BAR * BARS              # 32 s: the living set's loop
static var game_t := 0.0              # play time in this stage (paused time does not count)

static func reset() -> void: game_t = 0.0
static func tick(dt: float) -> void: game_t += dt
## the stage's clock: the music's own place while the living set plays, else play time
static func now() -> float:
	return Music.l_time if Music.l_on else game_t
static func beat_f() -> float: return now() / BEAT                 # beats since the start (a float)
static func beat_in_bar() -> int: return posmod(int(floor(beat_f())), BEATS)   # 0: the downbeat
## how far into its bar the clock is (0 at the downbeat, up to 1 at the next)
static func bar_f() -> float: return fposmod(now() / BAR, 1.0)
## seconds from music time t to the next beat k (0, 1 or 2 of a bar; -1: any beat) at least `at_least` away
static func until_beat_from(t: float, k: int, at_least: float) -> float:
	var b := t / BEAT; var n := ceilf(b)
	for i in 64:
		if (k < 0 or posmod(int(n), BEATS) == k) and (n - b) * BEAT >= at_least - 0.0001: return (n - b) * BEAT
		n += 1.0
	return at_least
## seconds to the next beat k at least `at_least` away (never under 0.75 bar for a warning)
static func until_beat(k: int, at_least := 0.75 * BAR) -> float: return until_beat_from(now(), k, at_least)
static func until_downbeat(at_least := 0.75 * BAR) -> float: return until_beat(0, at_least)
## the play time (game_t) of that beat: when an attack strikes
static func strike_at(k: int, at_least := 0.75 * BAR) -> float: return game_t + until_beat(k, at_least)
