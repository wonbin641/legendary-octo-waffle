extends Node
## Stage 5's music (made by tools/make_music.py): "the toy soldiers' march", a march's grammar played on children's
## instruments. Six layers of one 16-bar loop go round together, and only their levels change with what is happening:
##   spawn   at your base, or down and waiting to come back: the music box and a light wood block, a clock far off
##   explore on the move: the xylophone and pizzicato over the wood block and castanets, the boomwhackers lightly
##   bed     under the bed: only the boomwhackers and the clock's tick-tock, through a low-pass (close, stuffy air)
##   battle  a big fight: everything, the kazoos and recorders, the tin drum, the toy piano's arpeggios
## The briefing plays the music box alone. Going in: a tin drum speeding up for two bars into the march, which comes in
## whole for its first four bars. The last 30 seconds of a timed mode: the same march 1.25 times as fast and a semitone up
## (rendered so, the layers as before), an alarm clock's second hand hurrying, the two sides' toy trumpets now and then.
## A blast close by: the tape stretches (the pitch sags and comes back over 1.5 s) instead of the ears ringing.
## The music keeps its own time by the audio's clock (the browser's on the web, where a slow page can draw few frames a
## second), and what has to meet a bar line is started early and silent, so it meets it in the audio itself: the march's
## layers start with the drum, two bars before their first bar; the overtime's set starts before the bar line it takes over at.
## On the web the layers started in one frame begin at one moment of the browser's audio clock, a little ahead (lead): the
## music reckons with it, so a set still meets its bar line.
##
## Stage 6's team battles have music of their own (tools/make_realm_music.py): two sets of four stems at 90 BPM, the elves'
## wood (rf) for the sanctum and the Archmage's tower (rt) for the siege. The four go round together and are heard one on
## another as the match heats up: 1 on its own exploring; 2 over it in a skirmish (back to 1 over six seconds once it stops);
## 3 with the fight for the objective (the sanctum resounded, the siege's second part); 4 at the climax (a gauge at 90%,
## overtime, the nucleus nearly broken). The sanctum's resonance: a bar's silence from the next bar line, then the drums at
## once. In overtime it climbs a semitone each time the hold shortens. An ultimate called near you: 6 dB under for 1.5 s.
##
## Stage 1 (the container docks) has its theme, "the steel maze" (tools/make_yard_music.py; 1.38.0, after the owner's design
## brief): since 1.51.0 (the owner's) an ordinary song, one track (y_song) that goes its own way whatever happens in the fight.
## The opening's 30 seconds once (the calm before them, then the ring closing), then 48 bars at 160 BPM (72 s) round and round:
## the loop twice, four bars of its breakdown (the air and a stopwatch's ticks), the loop's last twelve. Your shots and hurts,
## your health, the enemies left and the blasts about you do not move it (before 1.51.0 they did: the loop's stems went and
## came back with the fight, a filter followed your health and the enemies left, a hurt or a blast ducked it).
##
## Stage 2 (the burning village, 1.94.0, after the owner's guide) has "the night they knock" (tools/make_village_music.py), D
## Phrygian with the tritone D-Ab. The guide asks for 88 beats a minute walking about and 124 in a fight: two sets of 16 bars,
## z (a sub drone, a heartbeat on a muted kick and a palm-muted bass) and zh (the drone, the heartbeat, rusted iron, bowed
## strings), and one wind (z_cabin: gusts, boards, far crows), which has no beat and blows on through both. Four states:
##   idle    nobody after you: the drone and the wind
##   near    a woken one within 28 m, or one that has not noticed you within 12: the heartbeat too, louder the nearer it is
##   hunt    a fight (your shots, the woken ones within 12 m): zh, the iron and the strings louder the more of them there are
##   breach  the guide's broken barricade, in a village without one: infected or poisoned, one of them in the cabin with you,
##           eight within 8 m, or the giant raging near: every stem at its most, and the metal's screech as it begins
## Into the fight at the next beat (0.68 s at the most), out of it at the next even bar line: the other set is started silent
## where it will be there, as the overtime's is, and goes on from the four bars after those it left. Out of it the iron's last
## blow rings, the strings die away and the heart, slower, calms down over three seconds. A shot of yours: all of it down to
## 0.65 and back at once (the guide's numbers: 1 to 2 dB under a held trigger).
##
## Stage 3 and its two (the animals: the lab, the safari, the lab in turns; 1.96.0, after the owner's guide) have "the savanna's
## reluctant tamer" (tools/make_savanna_music.py): one song of 24 bars at 122 BPM, F major and D minor, in four files that go
## round together: the band (djembe, shaker, kalimba, string bass), the choir and its horns, the flute (in the bridge a whistle), and
## the fight's own band (dunduns, hands, low strings, the men's cries). The song is written as the guide has it: the dawn (bars 1
## to 4), the song (5 to 12), the fight (13 to 20), the tamer's whistle (21 to 24). The stage takes it where it is needed:
##   calm    nobody after you: the dawn, the song, the whistle, round and round (the fight's bars passed over); the flute and the
##           choir louder the nearer you are to an animal you could ride, or riding one
##   fight   an animal after you: from the next half bar (0.98 s at the most) the fight's bars, then the song over the fight's
##           band, and again, louder the more of them; with one or two only, now and then the whistle for a breath
##   tamed   one has let you on its back: a call on the last beat, the whistle's four bars from the next bar line, and the song
## Over, the whistle calms it down; won, the whistle plays over the last scene. Your shots do not move it. To go to another place
## the same files are started there on a second deck, silent, where they will be at the line, as the overtime's set is.
##
## Stage 5-3 (the living room at dusk, 1.90.0, the owner's guide §7) has its own: "the grandfather clock's waltz"
## (tools/make_living_music.py), G major in three at 180 beats a minute (a bar a second), 32 bars. Its six layers (the music
## box, the waltz's oom-pah-pah, the clock's tick, the tune, the strings, the war band) go round together as the march's do,
## their levels set by the state (L_MIX: the first seconds, walking about, under cover, a fight) and by the nearest ballerina
## (her music box louder as you near her, gone for good with the last of them). The matryoshka has a set of her own (lb_*,
## LB_MIX by her shell), taken over at a bar line after her entrance (the clock alone, its chime); each shell broken, the record
## skips a bar on the next beat; in the shell game the real doll hums the lullaby from where she stands (3D); fallen, the
## waltz comes back from where it was when she woke. At seven o'clock the clock strikes seven, a stroke a bar. Paused (and on
## the continue screen) the set is held where it is and the briefing's music box plays alone, low (on the web, where a held
## layer would start again out of step, it goes on at 0.4 instead: l_can_hold). Cleared: the record runs down to a quarter of
## its speed, the needle lifts (l_end). The room's enemies strike on its beats: WaltzClock reads l_time. So on the web each
## frame that starts its layers names the moment they begin at (Snd.music_moment: the frame's audio clock and the lead), as
## l_time counts them, however long the frame is that the browser gets to them after.

const DIR := "res://music/"
const BPM := 120.0; const OT_BPM := 150.0; const BARS := 16
const BAR := 240.0 / BPM; const OT_BAR := 240.0 / OT_BPM
const LOOP := BAR * BARS; const OT_LOOP := OT_BAR * BARS
const LAYERS := ["box", "xylo", "beat", "bass", "tick", "war"]
const MIX := {   # each state's level for each layer
	"spawn": {"box": 1.0, "tick": 0.45},
	"explore": {"xylo": 1.0, "beat": 0.85, "bass": 0.55},
	"bed": {"bass": 1.0, "tick": 1.0},
	"battle": {"war": 1.0, "xylo": 0.75, "beat": 1.0, "bass": 1.0},
}
const GAIN := 0.25           # the music under the sounds (stage 5's toys are quiet: the fight's mix about 7 dB under a toy's shot), 음량 and 음악 on top
const LOBBY := 2.0           # the briefing's music box, with nothing else to hear, louder
const LEADIN := 4.0          # the tin drum's two bars before the march
const KICKOFF := 4.0 * BAR   # the march's first four bars, whole
const EASE := 0.7            # a layer follows its level this quickly (seconds to 63%)
const XFADE := 0.06          # the change of set at a bar line
const LP_OPEN := 20000.0; const LP_BED := 900.0
const TAPE := 1.5; const TAPE_LOW := 0.62
const OT_AT := 30.0          # the last 30 seconds are the overtime
const HEAT_ON := 0.6; const HEAT_OFF := 0.3; const HEAT_T := 3.0
const SPAWN_T := 5.0         # back at your base: the spawn's music this long (unless a fight starts)

var volume := 0.7            # the 음악 setting
var what := ""               # "", "lobby", "leadin", "march"
var state := "spawn"
var ot := false              # the overtime's set is the one heard
var heat := 0.0; var battle := false
var level := {}              # layer -> its level now
var pitch := 1.0
var t := 0.0                 # where the set heard is: seconds into its loop
var kick := 0.0              # the kickoff's time left
var tape_t := TAPE
var lp := LP_OPEN
var fade := 0.0              # the whole march's level (in and out)
var lobby_fade := 0.0
var w_ot := 0.0              # how much of the overtime's set is heard (0 the march's, 1 the overtime's)
var switching := false; var switch_in := 0.0; var t_next := 0.0   # a change of set on its way: music-seconds to the bar line, where the other set will be
var started := 0.0           # where the other set was started (seconds into its loop)
var lead := 0.0              # the web: the layers begin this long after they are started, all at the one moment (Snd.music_together)
var since_spawn := 99.0
var horn_t := 6.0; var horn_us := true
var _shots := -1; var _hp := -1.0; var _out := false
var _n := {}; var _o := {}   # layer -> its player, the march's and the overtime's ("alarm" in the overtime only)
var _lobby: AudioStreamPlayer; var _leadin: AudioStreamPlayer; var _shot: Array[AudioStreamPlayer] = []; var _next_shot := 0
var queen := QueenMusic.new()   # 4-2's queen bee: her ways' own music (queenmusic.gd, 1.102.0)
var final := FinalMusic.new()   # 최종장's: its film's, its fight's three stems, its ends' (final/finalmusic.gd, 1.110.0)
var final2 := FinalMusic.new(2)   # ...and 최종장2's, the night's ((다음 버전))
var war := WarMusic.new()       # stage 8's war: the outbreak, the counter-attack, the end (warmusic.gd, 1.117.0)
var _streams := {}
var _db := {}                # player -> the volume last set (fewer calls into the web's audio)
var _pitch_set := 1.0
var _pending: Array = []     # the web: streams to register as samples, one at a time while nothing much is going on
var _warm_t := 0.0
var _clock := -1.0           # the audio's clock at the last frame
var keep_log := false; var log: Array = []
var off := false             # none at all (the tests, to listen to the sounds alone)

# stage 6's team battles
const R_SETS := ["rf", "rt", "rp"]   # the wood's, the tower's, 6-2's plain
const R_BAR := 240.0 / 90.0; const R_LOOP := R_BAR * 16.0   # (90 BPM, 16 bars: 42.67 s)
const R_GAIN := 0.32         # the battle's music under its sounds (음량 and 음악 on top)
const R_DUCK := 0.5          # an ultimate near you: 6 dB under
const R_UP := 0.8; const R_DOWN := 2.0; const R_OFF := 6.0   # a stem comes in this quickly; goes this quickly (the skirmish's over six seconds)
var r_set := ""              # the set heard ("rf", "rt", "rp"), or ""
var _r := {}                 # set -> its four players
var r_level := [0.0, 0.0, 0.0, 0.0]
var r_t := 0.0               # where the set is: seconds into its loop
var r_fade := 0.0
var r_breaks := 0            # the resonances heard so far (the match counts them: one more asks for a break)
var r_break_in := -1.0       # music-seconds to the bar line a break begins at (-1: none to come)
var r_break := 0.0           # seconds of the break left
var r_duck := 1.0
var r_semis := 0; var r_pitch := 1.0

# stage 1's theme
const Y_OPEN := 30.0         # the opening (20 bars at 160 BPM), once: the song goes round from its end
const Y_LEN := 102.0         # the whole song: the opening and the 48 bars (72 s) that go round
const Y_GAIN := 0.32         # the theme under the guns (음량 and 음악 on top)
var y_on := false            # the song is the music heard (or fading out)
var y_fade := 0.0
var _y_song: AudioStreamPlayer

# stage 2's music (1.94.0, the owner's guide): the cabins at night (z, 88 BPM) and the horde (zh, 124 BPM)
const Z_SETS := {"z": ["drone", "pulse"], "zh": ["drone", "pulse", "perc", "strings"]}   # (and the wind, z_cabin: no beat, one for both)
const Z_BEAT := {"z": 60.0 / 88.0, "zh": 60.0 / 124.0}; const Z_BEATS := 64.0   # a loop: 16 bars
const Z_MIX := {   # each state's level for each stem, at the least threat in it and at the most; make_village_music.py's, number for number
	"idle": {"drone": [0.75, 0.75], "cabin": [0.8, 0.8]},
	"near": {"drone": [0.75, 0.75], "cabin": [0.8, 0.5], "pulse": [0.35, 0.85]},
	"hunt": {"drone": [0.75, 0.75], "pulse": [0.85, 0.85], "perc": [0.6, 0.9], "strings": [0.5, 0.75]},
	"breach": {"drone": [0.85, 0.85], "cabin": [0.25, 0.25], "pulse": [1.0, 1.0], "perc": [1.0, 1.0], "strings": [1.0, 1.0]},
}
const Z_GAIN := 0.5          # the cabins' night as loud as stage 1's opening, the whole band as its song (음량 and 음악 on top)
const Z_UP := {"drone": 2.0, "cabin": 0.6, "pulse": 2.0, "perc": 2.0, "strings": 0.6}   # a stem's level comes up this much a second (2: the guide's fadeSpeed; the wind and the strings swell)
const Z_DOWN := 1.0; const Z_CALM := 0.25   # it goes this much a second; the heartbeat, the fight over, so much
const Z_DUCK := 0.65; const Z_BACK := 4.0   # a shot of yours: all of it to this, and back this much a second (the guide's)
const Z_FAR := 28.0; const Z_NEAR := 8.0; const Z_MANY := 10.0   # the threat in a state: how near the nearest is (none of it at Z_FAR, all at Z_NEAR), how many are close (the guide's zombies / 10)
const Z_HOLD := 4.0; const Z_LET := 2.5     # a breach lasts this long at least, and this long after the last of what made it one
const Z_STING := 25.0        # the screech: no sooner than this after the last
const Z_OPEN := 0.04         # the horde's drums let in this long before their beat (its blow whole)
var z_on := false            # stage 2's music is the one heard (or fading out)
var z_set := "z"; var z_time := 0.0   # the set heard; seconds into its loop
var z_state := "idle"; var z_x := 0.0 # the state, and the threat in it (0..1, eased)
var z_level := {}            # stem -> its level now (cabin: the wind)
var z_fade := 0.0; var z_duck := 1.0
var _z := {"z": {}, "zh": {}}         # set -> stem -> its player
var _z_wind: AudioStreamPlayer; var _z_sting: AudioStreamPlayer
var _z_w := {"z": {}, "zh": {}}       # set -> stem -> how much of it is heard: [now, going to, after so long, over so long]
var _z_cue := {}             # a change of set on its way: {"to", "t" (where it will be), "left" (music-seconds to the line), "open", "from" (where it was started)}
var _z_from := {"z": 0, "zh": 0}      # the four bars each set begins with the next time (0..3)
var _z_breach := false; var _z_breach_t := 0.0; var _z_quiet := 0.0   # a breach on, since when; since when nothing makes it one
var _z_stings := false; var _z_sting_t := INF   # the screech waits for its beat; since the last one
var _z_hit := 1.0; var _z_fresh := false

# stage 3's music (1.96.0, the owner's guide): the savanna's reluctant tamer, one song in four files that go round together
const S_STEMS := ["band", "choir", "flute", "war"]
const S_LOOP := 2266230.0 / 48000.0   # 24 bars at 122 BPM, to the sample (47.213 s)
const S_BAR := S_LOOP / 24.0; const S_BEAT := S_LOOP / 96.0
const S_PARTS := {"dawn": [0, 4], "song": [4, 12], "fight": [12, 20], "whistle": [20, 24]}   # (bars; make_savanna_music.py's)
const S_MIX := {   # each state's level for each stem, at the least of it and at the most; make_savanna_music.py's, number for number
	"calm": {"band": [0.8, 0.9], "choir": [0.55, 0.8], "flute": [0.6, 1.0]},                      # x: how near an animal you could ride is
	"fight": {"band": [1.0, 1.0], "choir": [0.85, 1.0], "flute": [1.0, 1.0], "war": [0.55, 1.0]}, # x: how many are after you
}
const S_GAIN := 0.38         # the calm as loud as stage 2's, a fight with many as stage 1's song (음량 and 음악 on top)
const S_UP := 0.6; const S_DOWN := 0.35      # a stem's level comes up, goes down this much a second
const S_LET := 3.5           # a fight lasts this long after the last animal that was after you
const S_MANY := 6.0          # this many of them within 12 m: the most of it
const S_FAR := 30.0; const S_NEAR := 8.0     # an animal you could ride: this far, the least of the calm; this near, the most
const S_OPEN := 0.04; const S_SHUT := 0.045  # another place let in this long before its line (its blow whole), the one left out within this
const S_CALL_PRE := 0.06     # the silence before the call's first note (make_savanna_music.py's CALL_PRE)
const S_TELL := 0.35         # the web: the call is handed to the browser this long before it begins
const S_AGAIN := 20.0        # tamed again sooner than this after the last whistle for one: the call alone
const S_BREATH := 40.0; const S_FEW := 0.35  # a fight goes through the whistle this long after the last, with x under this
var s_on := false            # it is the music heard (or fading out)
var s_time := 0.0            # seconds into the song, the heard deck's
var s_part := "dawn"; var s_state := "calm"; var s_x := 0.0; var s_fade := 0.0; var s_deck := 0
var _s := [{}, {}]           # deck -> stem -> its player
var _s_call: AudioStreamPlayer
var _s_lv := [{}, {}]        # deck -> stem -> its level now
var _s_w := [[0.0, 0.0, 0.0, 0.01], [0.0, 0.0, 0.0, 0.01]]   # deck -> how much of it is heard: [now, going to, after so long, over so long]
var _s_cue := {}             # on its way to another place: {"to" (the bar), "left" (music-seconds to the line), "open", "from" (where the deck was started)}
var _s_rush := false         # a fight has just begun: into its bars at the next half bar
var _s_tame_in := INF        # one tamed: music-seconds to the bar line the whistle begins at; the call's begin (INF: none to come)
var _s_ring := INF
var _s_ride := false         # the whistle heard was for one tamed (or for the stage won): the song after it, not the dawn
var _s_quiet := INF; var _s_since := INF; var _s_breath := INF   # since the last animal after you, the last whistle for one tamed, the last whistle
var _s_count := -1; var _s_won := false; var _s_wait := false    # how many the stage has as tamed; won; one tamed as the song turns (heard after it)
var _s_fresh := false
var _s_near := 0.0           # just turned: music-seconds yet to its line

# stage 5-3's waltz (1.90.0, the owner's guide §7): the living room's set (WaltzClock reads its place)
const L_LAYERS := ["box", "waltz", "tick", "melody", "strings", "war"]
const L_BAR := 1.0; const L_BEAT := 1.0 / 3.0; const L_LOOP := 32.0   # = WaltzClock.BAR, BEAT, LOOP (180 BPM in three, 32 bars)
const L_MIX := {   # the waltz: each state's level for each layer (a layer not named: 0); make_living_music.py's, number for number
	"spawn": {"box": 0.8, "waltz": 0.35, "tick": 0.9, "strings": 0.3},                   # the first 5 s: the music box says hello
	"explore": {"waltz": 0.75, "tick": 0.7, "melody": 0.9, "strings": 0.45},              # walking about: the tune
	"hide": {"waltz": 0.5, "tick": 1.0, "strings": 0.8},                                  # under cover: the clock and the strings, low-passed
	"battle": {"waltz": 1.0, "tick": 0.5, "melody": 1.0, "strings": 0.85, "war": 1.0},    # a fight: the whole band
}
const LB_MIX := [   # the matryoshka's set, by her shell (index 0 = shell 1)
	{"waltz": 1.0, "tick": 0.5, "melody": 1.0, "strings": 0.85, "war": 1.0},    # 1: the whole theme from its first bar
	{"waltz": 1.0, "tick": 0.5, "melody": 1.0, "strings": 1.0, "war": 0.6},     # 2: her flowers: the strings up, the drums back
	{"waltz": 0.8, "tick": 1.0, "melody": 0.6, "strings": 0.9, "war": 1.0},     # 3: she spins: the clock and the drums
	{"box": 1.0, "waltz": 0.35, "tick": 1.0, "strings": 0.5},                   # 4: the shell game: the lullaby (3D, from the real doll)
	{"waltz": 0.6, "tick": 1.0, "melody": 0.5},                                 # 5: the gold baby runs: light and quick
]
const L_GAIN := 0.28         # the waltz under the toys' sounds (the march's GAIN is 0.25: the gramophone is the room's own, 1 dB up)
const L_LOBBY := 1.6         # the briefing's music box alone (l_lobby); 0.4 of it while the set is held
const L_LEADIN := 3.0        # three bars before bar 1: the needle lands, tick, tock (l_leadin)
const L_BOX_NEAR := 6.0; const L_BOX_FAR := 30.0   # a ballerina's music box: all of it this near her, none this far
const L_HOLD := 0.15         # paused: the set fades out over this and is held where it is; the music box alone plays, low
const L_SLOW := 1.8; const L_SLOW_TO := 0.25   # cleared: the record slows to a quarter speed over 1.8 s, then l_end
const L_QUICK := 0.1         # "the clock alone": the other layers gone this quickly
const L_DUCK := 0.6          # the matryoshka's set under seven o'clock's strokes
const L_SHELL_WAIT := 6.0    # her shell changed and no skip came (none should not): her set's layers follow it this much later
var l_on := false            # the living set is the stage's music (WaltzClock.now() reads l_time while this is true)
var l_time := 0.0            # seconds into the heard set's loop (0..32): only its phase is to be trusted (it goes round, and
                             # jumps whole bars at a change of set and at a skip; how long things take is WaltzClock.game_t's)
var l_set := "l"             # the set heard: "l" (the waltz) or "lb" (the matryoshka's)
var l_state := "spawn"; var l_level := {}; var l_box_gone := false; var l_shell := 0   # (l_shell 0: no boss set; 1..5: her shell)
var l_can_hold := not OS.has_feature("web")   # held with stream_paused. Not on the web (W-02): Godot's web runtime starts a held layer again from where
                             # it began plus all the time since (past its end; the next time a whole hold further on), out of step: kept going there, 0.4 as loud
var w_boss := 0.0            # how much of the boss set is heard (0 the waltz, 1 hers): across in 0.06 s at the bar line
var _l := {"l": {}, "lb": {}}            # set -> layer -> its player (bus "Music"; twelve, made in _ready)
var _l_lead: AudioStreamPlayer          # l_leadin
var _l_one: Array[AudioStreamPlayer] = []   # 4 for the chime, the strokes and the end (a stroke rings 4 s: four can overlap)
var _l_one_g: Array[float] = [1.0, 1.0, 1.0, 1.0]
var _l_hum: AudioStreamPlayer3D         # shell 4: lb_box from the real doll (bus "Music"; unit_size 8, max_distance 60)
var _l_cue := {}             # a change of set on its way: {"to", "t" (where it will be), "left" (music-seconds to the bar line), "untick"}
var _l_steps: Array = []     # bar-line steps to come (her entrance, her fall, seven o'clock): [{"left": music-seconds, "do": String}]
var _l_woke := 0.0           # the waltz's bar when she woke (it comes back there when she falls)
var _l_held := false; var _l_slow := -1.0; var _l_since := 0.0; var _l_skips := 0; var _l_skip_in := INF   # (INF: no skip to come)
var _l_box_seen := false; var _l_boss := ""; var _l_seven := false; var _l_rr := 0   # (_l_rr: the next of _l_one, in turn)
var _l_in := false           # past the lead-in: bar 1 has come
var _l_fresh := false        # begun this frame: where the music is moves from the next one (the frame's time was before them)
var _l_snap := false         # the levels straight to what they should be this frame (bar 1, a change of set, a skip, the clock alone let go)
var _l_tick_only := false    # a step's "the clock alone": the tick at full, the rest out
var _l_seven_tick := false   # seven o'clock after her fall: the clock alone through the strokes, till the next phrase
var _l_ducked := false; var _l_duck := 1.0
var _l_shell_to := 0; var _l_shell_wait := 0.0   # her shell as the stage tells it (heard from the skip that follows it)
var _l_hold_k := 1.0         # the set heard (1), faded out to be held (0); the web, paused: 0.4
var _l_pitch := 1.0          # the record running down (cleared)
var _l_end_left := 0.0       # l_end still ringing: the results' strokes and music box wait for it
var _l_res: Array = []       # the results screen's chime and seven strokes to come (won before seven): [{"left", "do"}]
var _l_res_asked := false
var _l_box_wait := false     # the results' music box waits (the end, the strokes)

func _ready() -> void:
	for k in LAYERS: _n[k] = _player("m_" + k, true)
	for k in LAYERS + ["alarm"]: _o[k] = _player("o_" + k, true)
	_lobby = _player("lobby", true); _leadin = _player("leadin", false)
	for s: String in R_SETS:
		_r[s] = []
		for i in 4: (_r[s] as Array).push_back(_player("%s_%d" % [s, i + 1], true))
	_y_song = _player("y_song", true)
	if _y_song.stream is AudioStreamOggVorbis: (_y_song.stream as AudioStreamOggVorbis).loop_offset = Y_OPEN   # (round from the opening's end)
	for s: String in Z_SETS:
		for k: String in Z_SETS[s]: _z[s][k] = _player("%s_%s" % [s, k], true); _z_w[s][k] = [0.0, 0.0, 0.0, 0.01]
	_z_wind = _player("z_cabin", true); _z_sting = _player("z_screech", false)
	for d in 2:   # (two decks of the one song: both of a stem's players are on the one stream, on the web decoded once)
		for k: String in S_STEMS: _s[d][k] = _player("s_" + k, true)
	_s_call = _player("s_call", false)
	for i in 2:
		var p := AudioStreamPlayer.new(); p.bus = "Music"; add_child(p); _shot.push_back(p)
	queen.make()
	for k in LAYERS: level[k] = 0.0
	# stage 5-3's waltz: its two sets' twelve layers, its lead-in, four for its one-offs, the doll's hum (her set's music box)
	for s: String in _l:
		for k: String in L_LAYERS: _l[s][k] = _player("%s_%s" % [s, k], true)
	_l_lead = _player("l_leadin", false)
	for i in 4:
		var p := AudioStreamPlayer.new(); p.bus = "Music"; add_child(p); _l_one.push_back(p)
	_l_hum = AudioStreamPlayer3D.new(); _l_hum.stream = _stream("lb_box", true); _l_hum.bus = "Music"; _l_hum.unit_size = 8.0; _l_hum.max_distance = 60.0
	_l_hum.volume_db = -80.0; add_child(_l_hum)
	for k: String in L_LAYERS: l_level[k] = 0.0
	var living: Array = _l.l.values() + _l.lb.values()
	var loops := []
	var realm: Array = []
	for s: String in R_SETS: realm.append_array(_r[s])
	var village: Array = _z.z.values() + _z.zh.values() + [_z_wind]
	var savanna: Array = _s[0].values()
	for p: AudioStreamPlayer in _n.values() + _o.values() + [_lobby] + realm + [_y_song] + living + village + savanna:
		if p.stream != null: loops.push_back(p.stream)
	if _stream("l_lobby", true) != null: loops.push_back(_stream("l_lobby", true))   # (the living room's briefing: the same player, its own box)
	Snd.music_loops(loops)
	var together := []
	for p: AudioStreamPlayer in _n.values() + _o.values() + [_leadin] + realm + living + [_l_lead] + village + savanna + [_s_call]:
		if p.stream != null: together.push_back(p.stream)
	lead = Snd.music_together(together)

func _stream(name: String, loop: bool) -> AudioStream:
	if not _streams.has(name):
		var path := DIR + name + ".ogg"
		var s: AudioStream = load(path) if ResourceLoader.exists(path) else null
		if s is AudioStreamOggVorbis: (s as AudioStreamOggVorbis).loop = loop
		_streams[name] = s
	return _streams[name]

func _player(name: String, loop: bool) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new(); p.stream = _stream(name, loop); p.bus = "Music"; p.volume_db = -80.0; add_child(p)
	return p

func _vol(p: AudioStreamPlayer, lin: float) -> void:
	var db := linear_to_db(maxf(0.00001, lin))
	if absf(float(_db.get(p, 999.0)) - db) > 0.05: p.volume_db = db; _db[p] = db

func _say(s: String) -> void:
	if keep_log: log.push_back(s)

## a set's layers begun together (1.96.0): {player: from where}. A computer's mixer takes in what has been started at its next step,
## every 10 ms or so, and a step that came between two of a frame's starts left the later layers that far behind the others for
## good (more than half of the marches and waltzes began so): it is held for the few thousandths of a second the starts take, and
## takes them all in at the one step. there: from as far on as they will be by then. -> how far off that step is
## (The web's layers begin at the one moment they are given: Snd.music_together)
var exact := true   # (the tests, whose frames take no real time: off, a step at once)
func _begin(starts: Dictionary, there := false) -> float:
	AudioServer.lock()
	var off := clampf(AudioServer.get_time_to_next_mix(), -0.1, 0.1) if exact and lead <= 0.0 else 0.0
	for p: AudioStreamPlayer in starts: p.play(maxf(0.0, float(starts[p]) + (off if there else 0.0)))
	AudioServer.unlock()
	return off

## the web build plays everything as the browser's own samples, each made from its file the first time it plays: made one by
## one beforehand instead (in the briefing, early in a match), so no frame has to wait for six at once
func _warm(list: Array) -> void:   # players, or the names of one-offs
	if not OS.has_feature("web"): return
	for x in list:
		var s: AudioStream = (x as AudioStreamPlayer).stream if x is AudioStreamPlayer else _stream(str(x), false)
		if s != null and not _pending.has(s) and not AudioServer.is_stream_registered_as_sample(s): _pending.push_back(s)

func _warm_step() -> void:
	if _pending.is_empty(): return
	var s: AudioStream = _pending.pop_front()
	if not AudioServer.is_stream_registered_as_sample(s): AudioServer.register_stream_as_sample(s)

## a stage's set made ready while its briefing is open, a file a frame; the sets of the stages played before it let go of
## first (1.96.0): decoded, one is 40 to 150 MB of the page's memory, and they were all kept until the page was closed
const WARM := ["rf", "rt", "rp", "yard", "village", "savanna", "living", "march", "queen", "final", "final2", "war"]
var _warm_is := ""; var _letting: Array = []
func _set_of(wm: String) -> Array:
	match wm:
		"yard": return [_y_song]
		"village": return _z.z.values() + [_z_wind] + _z.zh.values() + [_z_sting]
		"savanna": return _s[0].values() + [_s_call]
		"living": return _l.l.values() + _l.lb.values() + [_l_lead, "l_chime", "l_strike", "l_end"]
		"march": return [_leadin] + _n.values() + _o.values()
		"queen": return queen.players()
		"final": return final.players(_warm_is == "final")
		"final2": return final2.players(_warm_is == "final2")
		"war": return war.players(_warm_is == "war")
	return _r.get(wm, [])
func _warm_set(wm: String, list := []) -> void:   # (list: only these of it, for now)
	if _warm_is != wm:
		_warm_is = wm; _pending = []; _warm(_set_of(wm) if list.is_empty() else list); _letting = WARM.filter(func(k: String) -> bool: return k != wm)
	_let_go(); _warm_step()
func _let_go() -> void:
	if not OS.has_feature("web"): _letting = []; return
	while not _letting.is_empty():
		var set_ := _set_of(str(_letting.back()))
		if (set_ + (_s[1].values() if _letting.back() == "savanna" else [])).any(func(x) -> bool: return x is AudioStreamPlayer and x.playing): return   # (its last notes are still dying away)
		_letting.pop_back()
		if Snd.music_let_go(set_.map(func(x) -> AudioStream: return (x as AudioStreamPlayer).stream if x is AudioStreamPlayer else _stream(str(x), false))) > 0: return   # (a set a frame)

## seconds of audio since the last frame: the browser's own audio clock on the web (it stands still while the page's audio
## is put to sleep), the wall clock elsewhere. All of it: the players went on through a long frame, so where the music is
## follows (the envelopes, fades and the like, take at most a second of it: update's env_dt)
func _elapsed() -> float:
	var now := Snd.audio_clock()
	var d := 0.0 if _clock < 0.0 else maxf(0.0, now - _clock)
	_clock = now
	return d

# ---------------- what to play ----------------
## once a frame. ctx (from Main): {} for silence; {"what": "lobby"}; or the march's: what = "march", paused, spawn (waiting
## to come back), bed (under the bed), near (enemies about you), shots and hp (yours, to feel a fight), ot (the overtime is
## on), teams (a team mode: the trumpets); or stage 5-3's waltz's: what = "living" (main.gd's living_for: see _living), and
## on its briefing and results "lobby" names its own music box (l_lobby), "strike" its clock's seven strokes there. dt, when
## given, stands in for the audio's clock (the tests). Stage 2's: what = "village" (main.gd's _village_music: see _village);
## stage 3's: what = "savanna" (main.gd's _savanna_music: see _savanna). "warm": the set a briefing makes ready (WARM)
func update(_frame_dt: float, ctx: Dictionary, dt := -1.0) -> void:
	if dt < 0.0: dt = _elapsed()
	var env_dt := minf(dt, 1.0)   # (levels, fades, the filter, the tape: at most a second at once; where the music is: all of dt)
	var want: String = "" if off else ctx.get("what", "")
	if want == "march" and what != "march" and what != "leadin": _start_match()
	elif want == "lobby" and what != "lobby": _start_lobby(ctx)
	elif want == "realm" and (what != "realm" or r_set != str(ctx.get("set", "rf"))): _start_realm(str(ctx.get("set", "rf")))
	elif want == "yard" and what != "yard": _start_yard()
	elif want == "village" and what != "village": _start_village()
	elif want == "savanna" and what != "savanna": _start_savanna()
	elif want == "living" and what != "living": _start_living()
	elif (want == "final" or want == "final2") and what != want: _say(want); what = want   # (1.110.0: FinalMusic takes it from there)
	elif want == "war" and what != "war": _say("war"); what = "war"
	elif want == "" and what != "": _say("stop"); what = ""
	if what == "lobby": _lobby_to(str(ctx.get("lobby", "lobby")))
	_l_after(dt, ctx)
	var master := GAIN * volume * Snd.volume
	# the lobby's music box (stage 5-3's own, low, while its set is held; on its results once the record's end and the clock's
	# strokes are done)
	var lob := (what == "lobby" and not _l_box_wait) or (what == "living" and _l_held)
	lobby_fade = move_toward(lobby_fade, (0.4 if what == "living" else 1.0) if lob else 0.0, env_dt / (1.0 if lob else (0.75 if what == "living" else 0.4)))   # (let go: out in 0.3 s)
	if lob and not _lobby.playing: _vol(_lobby, 0.0); _lobby.play()
	var lob_k := L_LOBBY * L_GAIN * volume * Snd.volume if _lobby.stream != null and _lobby.stream == _streams.get("l_lobby") else LOBBY * master
	_vol(_lobby, lob_k * lobby_fade)
	if lobby_fade <= 0.0 and _lobby.playing: _lobby.stop()
	if what == "lobby" or what == "leadin": _let_go(); _warm_step()
	# the march: silent under the drum, heard from its first bar. Where it is moves at the pitch the players played at since the
	# last frame (_pitch_set: what they were given at the end of it), so a tape stretch adds nothing up wrong
	if what == "leadin":
		t += dt * _pitch_set
		if t >= LOOP - 0.5 * dt: t = fposmod(t - LOOP, LOOP) if t - LOOP > 0.0 else 0.0; _begin_march()
	elif what == "march": _march(dt, env_dt, ctx)
	if what != "march" and what != "leadin":
		if what != "living": lp = LP_OPEN   # (the waltz keeps its own: under cover, _living)
		fade = move_toward(fade, 0.0, env_dt / 2.0)
		if fade <= 0.0: _stop_march()
	# stage 5-3's waltz: its frame; cleared, the record running down on into the results; anywhere else, gone
	if what == "living": _living(dt, env_dt, ctx)
	elif _l_slow >= 0.0 and what == "lobby": _l_finish(dt)
	elif l_on or _l_slow >= 0.0: _stop_living()
	var paused: bool = ctx.get("paused", false)
	var wm: String = ctx.get("warm", "")
	if wm in WARM: _warm_set(wm)   # (the stage's set, made ready on the web while its briefing is open)
	# stage 6's battles: the set's four stems
	if what == "realm": _realm(dt, env_dt, ctx)
	else:
		r_fade = move_toward(r_fade, 0.0, env_dt / 1.5)
		if r_fade <= 0.0 and r_set != "": _stop_realm()
	var rm2 := R_GAIN * volume * Snd.volume * r_fade * r_duck * (0.4 if paused else 1.0)
	for s: String in _r:
		for i in 4: _vol(_r[s][i], r_level[i] * rm2 if s == r_set else 0.0)
	# stage 1's theme: the song as it was written, at the one level (quieter while paused, as all the music is; gone over two
	# seconds once the stage is won)
	if what != "yard":
		y_fade = move_toward(y_fade, 0.0, env_dt / 2.0)
		if y_fade <= 0.0 and y_on: _stop_yard()
	_vol(_y_song, Y_GAIN * volume * Snd.volume * y_fade * (0.4 if paused else 1.0))
	# stage 2's: its frame; anywhere else (won, fallen, left) gone over two seconds
	if what == "village": _village(dt, env_dt, ctx)
	elif z_on:
		z_fade = move_toward(z_fade, 0.0, env_dt / 2.0)
		if z_fade <= 0.0: _stop_village()
	if z_on: _z_mix(Z_GAIN * volume * Snd.volume * z_fade * z_duck * (0.4 if paused else 1.0))
	# stage 3's: the same way
	if what == "savanna": _savanna(dt, env_dt, ctx)
	elif s_on:
		s_fade = move_toward(s_fade, 0.0, env_dt / 2.0)
		if s_fade <= 0.0: _stop_savanna()
	if s_on: _s_mix(S_GAIN * volume * Snd.volume * s_fade * (0.4 if paused else 1.0))
	if not off: queen.step(dt, env_dt)
	final.step(dt, env_dt, ctx if what == "final" else {}); final2.step(dt, env_dt, ctx if what == "final2" else {});
	war.step(dt, env_dt, ctx if what == "war" else {})
	var m2 := master * fade * (0.4 if paused else 1.0)
	_tape(env_dt)
	for k in LAYERS:
		_vol(_n[k], level[k] * m2 * (1.0 - w_ot)); _vol(_o[k], level[k] * m2 * w_ot)
	_vol(_o.alarm, 0.8 * m2 * w_ot)
	_vol(_leadin, master * (0.4 if paused else 1.0) * (1.0 if (what == "leadin" or what == "march") else 0.0))
	if pitch != _pitch_set and (absf(pitch - _pitch_set) > 0.0005 or pitch == 1.0):   # (the last step home exactly)
		_pitch_set = pitch
		for p in _all(): p.pitch_scale = pitch
	Snd.music_lowpass(lp)

func _all() -> Array:
	var a: Array = [_leadin]
	for k in _n: a.push_back(_n[k])
	for k in _o: a.push_back(_o[k])
	return a + _shot

func _start_lobby(ctx := {}) -> void:
	_say("lobby"); what = "lobby"
	var box := str(ctx.get("lobby", "lobby")); _lobby_to(box)   # (update plays it: on the results of stage 5-3 once its end is done)
	if box == "lobby": _warm_set("march", [_leadin] + _n.values())   # (the march's, under stage 5's briefing; stage 5-3's are its own: "warm")

## the briefing's and the results' music box: stage 5's (lobby), or stage 5-3's own (l_lobby, 1.90.0), on the one player
func _lobby_to(box: String) -> void:
	var s := _stream(box, true)
	if s == null or _lobby.stream == s: return
	if _lobby.playing: _lobby.stop()
	_lobby.stream = s; _db.erase(_lobby); _vol(_lobby, 0.0)

## the drum, and with it (silent) the march's layers two bars before their first bar: they reach it as the drum ends
func _start_match() -> void:
	_say("leadin"); what = "leadin"; ot = false; w_ot = 0.0; switching = false; heat = 0.0; battle = false; kick = KICKOFF; since_spawn = 0.0
	_shots = -1; _hp = -1.0; _out = false; horn_t = 6.0; tape_t = TAPE; pitch = 1.0; _warm_t = 0.0; fade = 0.0
	_pitch_set = 1.0
	for p in _all(): p.pitch_scale = 1.0   # (a match ended in the middle of a tape stretch: this one starts true)
	for k in LAYERS: level[k] = 0.0
	_stop_march(); _leadin.stop()
	_db.clear(); _vol(_leadin, 0.0)
	for k in LAYERS: _vol(_n[k], 0.0)
	t = LOOP - LEADIN; var starts := {_leadin: 0.0}
	for k in LAYERS: starts[_n[k]] = t
	_begin(starts)                   # (all in the one frame: they go round together, and with the drum)
	t -= lead                        # (the web: the drum and they begin that much later)
	_warm(_n.values() + ["ot_bell", "trumpet_us", "trumpet_them"])   # (the one-offs too, under the drum: none waits when it comes)

func _begin_march() -> void:
	_say("march"); what = "march"; fade = 1.0; state = "battle"
	for k in LAYERS: level[k] = float(MIX.battle.get(k, 0.0))

func _stop_march() -> void:
	for p in _n.values() + _o.values() + [_leadin] + _shot:
		if p.playing: p.stop()

## the march's frame: where it is, the state and the layers' levels, the overtime's change of set at a bar line
func _march(adt: float, dt: float, ctx: Dictionary) -> void:   # adt: all the audio since the last frame (where the music is); dt: at most a second of it
	var lp_len := OT_LOOP if ot else LOOP
	t = fposmod(t + adt * _pitch_set, lp_len)
	kick = maxf(0.0, kick - adt)
	# a fight: your shots, your hurts, enemies about you
	var shots: int = ctx.get("shots", 0); var hp: float = ctx.get("hp", 0.0)
	if _shots >= 0 and shots > _shots and shots - _shots < 60: heat += 0.06 * (shots - _shots)
	if _hp >= 0.0 and hp < _hp - 0.5: heat += 0.3
	_shots = shots; _hp = hp
	heat = minf(1.5, maxf(heat, 0.25 * float(ctx.get("near", 0)))) * exp(-dt / HEAT_T)
	battle = heat >= HEAT_ON or (battle and heat > HEAT_OFF)
	var out: bool = ctx.get("spawn", false)
	if _out and not out: since_spawn = 0.0   # (back at your base)
	_out = out; since_spawn += dt
	var st := "explore"
	if kick > 0.0: st = "battle"
	elif out or (since_spawn < SPAWN_T and not battle): st = "spawn"
	elif ctx.get("bed", false): st = "bed"
	elif battle: st = "battle"
	if st != state: _say("state " + st); state = st
	var k := 1.0 - exp(-dt / EASE)
	for l in LAYERS: level[l] += (float(MIX[state].get(l, 0.0)) - level[l]) * k
	lp = exp(lerpf(log(lp), log(LP_BED if state == "bed" else LP_OPEN), 1.0 - exp(-dt / 0.25)))
	# the overtime: the other set, started silent where it will be at the next bar line, and heard from that bar line
	var want_ot: bool = ctx.get("ot", false)
	if want_ot != ot and not switching: _prepare(want_ot)
	if switching:
		switch_in -= adt * _pitch_set
		if switch_in <= 0.5 * adt * _pitch_set: _switch()
	w_ot = move_toward(w_ot, 1.0 if ot else 0.0, dt / XFADE)
	if w_ot <= 0.0 or w_ot >= 1.0: _quiet_other()
	# (the web: the overtime's layers made ready a while into a timed match, one every second and a half)
	if ctx.get("teams", false) and OS.has_feature("web"):
		if _warm_t == 0.0: _warm(_o.values())
		_warm_t += dt
		if _warm_t > 3.0: _warm_t = 1.5; _warm_step()
	# the overtime's trumpets, one side and then the other
	if ot and ctx.get("teams", false):
		horn_t -= dt
		if horn_t <= 0.0:
			horn_t = randf_range(6.0, 10.0); horn_us = not horn_us
			shot("trumpet_us" if horn_us else "trumpet_them", 0.8)

func _prepare(to_ot: bool) -> void:
	var bar := OT_BAR if ot else BAR
	var b := int(floorf(t / bar + 0.0001)) + 1               # the next bar line
	if b * bar - t < 0.05 + lead: b += 1                      # (too close to start the other set in time, maybe right at its end: the one after)
	switch_in = b * bar - t                                   # (in music: both sets keep the one pitch, so they meet in it)
	var nb := BAR if ot else OT_BAR; var nl := LOOP if ot else OT_LOOP
	t_next = b % BARS * nb
	started = fposmod(t_next - switch_in + lead * _pitch_set, nl)   # (the web: it begins lead later, so from that much further on)
	var to: Dictionary = _n if ot else _o; var starts := {}
	for k in to: _vol(to[k], 0.0); starts[to[k]] = started
	_begin(starts)
	switching = true; _say("prepare " + ("overtime" if to_ot else "march"))

func _switch() -> void:
	switching = false; ot = not ot; t = fposmod(t_next - switch_in, OT_LOOP if ot else LOOP)   # (the other set, playing all along, is just there)
	_say("overtime" if ot else "overtime off")
	if ot: shot("ot_bell", 0.9)

func _quiet_other() -> void:
	var other: Dictionary = _n if ot else _o
	if switching: return
	for k in other:
		if other[k].playing: other[k].stop()

# ---------------- stage 6's team battles ----------------
## the set's four stems, started in the one frame from their start: they go round together
func _start_realm(s: String) -> void:
	if not _r.has(s): s = "rf"
	_stop_realm(); _say("realm " + s)
	what = "realm"; r_set = s; r_fade = 1.0; r_breaks = 0; r_break_in = -1.0; r_break = 0.0; r_duck = 1.0; r_semis = 0; r_pitch = 1.0; r_level = [0.0, 0.0, 0.0, 0.0]
	var starts := {}
	for p: AudioStreamPlayer in _r[s]: p.pitch_scale = 1.0; _vol(p, 0.0); starts[p] = 0.0
	_begin(starts); r_t = -lead   # (the web: they begin that much later)

func _stop_realm() -> void:
	for s: String in _r:
		for p: AudioStreamPlayer in _r[s]:
			if p.playing: p.stop()
	r_set = ""

## a frame of it. ctx: stage (1..4: how far the match has come), fight (a fight about you: the skirmish's stem), breaks (the
## resonances so far), duck (an ultimate near you), semis (the overtime's climb)
func _realm(adt: float, dt: float, ctx: Dictionary) -> void:
	r_t = fposmod(r_t + adt * r_pitch, R_LOOP)
	var stage := clampi(int(ctx.get("stage", 1)), 1, 4); var fight: bool = ctx.get("fight", false)
	var want := [1.0, 1.0 if (fight or stage >= 3) else 0.0, 1.0 if stage >= 3 else 0.0, 1.0 if stage >= 4 else 0.0]
	# the resonance: a bar's silence from the next bar line, then the drums come in at once (counted down from the next frame)
	if r_break_in >= 0.0:
		r_break_in -= adt * r_pitch
		if r_break_in <= 0.0: r_break = R_BAR + r_break_in; r_break_in = -1.0
	var br := int(ctx.get("breaks", 0))
	if br > r_breaks:
		r_breaks = br
		var b := floorf(r_t / R_BAR + 0.0001) + 1.0; r_break_in = b * R_BAR - r_t
		if r_break_in < 0.08: r_break_in += R_BAR
		_say("break")
	var was := r_break > 0.0
	if r_break > 0.0: r_break -= adt * r_pitch
	for i in 4:
		var w: float = want[i]
		if r_break > 0.0: r_level[i] = move_toward(r_level[i], 0.0, dt / 0.06)
		elif was: r_level[i] = w   # (out of the break: all at once)
		elif r_break_in >= 0.0 and w > r_level[i]: pass   # (a break to come: what is new waits for it)
		elif w > r_level[i]: r_level[i] = move_toward(r_level[i], w, dt / R_UP)
		else: r_level[i] = move_toward(r_level[i], w, dt / (R_OFF if i == 1 else R_DOWN))
	r_duck = move_toward(r_duck, R_DUCK if ctx.get("duck", false) else 1.0, dt / 0.15)
	var semis := clampi(int(ctx.get("semis", 0)), 0, 4)
	if semis != r_semis:
		r_semis = semis; r_pitch = pow(2.0, semis / 12.0); _say("semis %d" % semis)
		for p: AudioStreamPlayer in _r[r_set]: p.pitch_scale = r_pitch

# ---------------- stage 1's theme ----------------
## the song from its start (the opening), heard at once
func _start_yard() -> void:
	_stop_yard(); _say("yard")
	what = "yard"; y_on = true; y_fade = 1.0
	_y_song.pitch_scale = 1.0; _vol(_y_song, 0.0); _y_song.play(0.0)

func _stop_yard() -> void:
	if _y_song.playing: _y_song.stop()
	y_on = false

# ---------------- stage 2's cabins and the horde ----------------
## the night's set and the wind from their start, heard over two and a half seconds
func _start_village() -> void:
	_stop_village(); _say("village")
	what = "village"; z_on = true; z_set = "z"; z_state = "idle"; z_x = 0.0; z_fade = 0.0; z_duck = 1.0; _z_hit = 1.0; _z_fresh = true
	_z_cue = {}; _z_from = {"z": 0, "zh": 0}; _z_breach = false; _z_breach_t = 0.0; _z_quiet = 0.0; _z_stings = false; _z_sting_t = INF
	heat = 0.0; battle = false; _shots = -1
	z_level = {"drone": 0.75, "cabin": 0.8, "pulse": 0.0, "perc": 0.0, "strings": 0.0}
	for s: String in _z_w:
		for k: String in _z_w[s]: _z_w[s][k] = [1.0, 1.0, 0.0, 0.01] if s == "z" else [0.0, 0.0, 0.0, 0.01]
	_l_moment(); var starts := {}
	for p: AudioStreamPlayer in _z.z.values() + [_z_wind]: p.pitch_scale = 1.0; _vol(p, 0.0); starts[p] = 0.0
	_begin(starts)
	z_time = -lead   # (the web: they begin that much later)

func _stop_village() -> void:
	for p: AudioStreamPlayer in _z.z.values() + _z.zh.values() + [_z_wind, _z_sting]:
		if p.playing: p.stop()
	z_on = false; _z_cue = {}; _z_stings = false

## music-seconds to the next line at least `ahead` away, one every `beats` of the set heard
func _z_line(beats: int, ahead := 0.05) -> float:
	var u := beats * float(Z_BEAT[z_set]); var b := floorf(z_time / u + 0.0001) + 1.0
	while b * u - z_time < ahead + lead: b += 1.0
	return b * u - z_time

## how it stands, from what the village tells (main.gd's _village_music)
func _z_next(dt: float, ctx: Dictionary) -> String:
	var close := int(ctx.get("close", 0))
	heat = minf(1.5, maxf(heat, 0.25 * close)) * exp(-dt / HEAT_T)   # (the march's heat, your shots in it already)
	battle = heat >= HEAT_ON or (battle and heat > HEAT_OFF)
	var now := bool(ctx.get("breach", false))
	_z_quiet = 0.0 if now else _z_quiet + dt; _z_breach_t += dt
	if now and not _z_breach: _z_breach = true; _z_breach_t = 0.0
	elif _z_breach and _z_breach_t >= Z_HOLD and _z_quiet >= Z_LET: _z_breach = false
	if _z_breach: return "breach"
	if battle: return "hunt"
	return "near" if float(ctx.get("dist", INF)) < Z_FAR or close > 0 else "idle"

## a frame of it. ctx: paused, close (the woken ones within 12 m), dist (metres to the nearest that counts: one woken, or one
## within 12 m that has not noticed you; INF: none), breach, shots (yours). adt: all the audio since the last frame (where the
## music is); dt: at most a second of it. Paused (and on the continue screen) it goes on as it stood, low
func _village(adt: float, dt: float, ctx: Dictionary) -> void:
	if _z_fresh: _z_fresh = false; adt = 0.0   # (begun this frame, where z_time says: the time since the last frame was before it)
	var beat: float = Z_BEAT[z_set]
	z_time += adt
	if z_time >= Z_BEATS * beat: z_time = fposmod(z_time, Z_BEATS * beat)
	if not _z_cue.is_empty(): _z_cue.left = float(_z_cue.left) - adt
	z_fade = move_toward(z_fade, 1.0, dt / 2.5); _z_sting_t += dt
	# your shots: the fight's heat, and the music out of their way (the guide's: down at once, the level after it)
	var shots: int = ctx.get("shots", 0)
	if _shots >= 0 and shots > _shots and shots - _shots < 60: heat += 0.06 * (shots - _shots); _z_hit = Z_DUCK
	else: _z_hit = move_toward(_z_hit, 1.0, dt * Z_BACK)
	_shots = shots; z_duck = move_toward(z_duck, _z_hit, dt * 2.0)
	if not bool(ctx.get("paused", false)):
		var st := _z_next(dt, ctx)
		if st != z_state:
			_say("village " + st)
			if st == "breach" and _z_sting_t >= Z_STING: _z_stings = true
			z_state = st
		var x := clampf(float(ctx.get("close", 0)) / Z_MANY, 0.0, 1.0)
		if st == "near": x = maxf(x, clampf((Z_FAR - float(ctx.get("dist", INF))) / (Z_FAR - Z_NEAR), 0.0, 1.0))
		z_x += (x - z_x) * (1.0 - exp(-dt / 1.0))
	# the set: into the horde's at the next beat; back at the next even bar line, made ready only as it comes (a fight that
	# flares up again before it goes on as it was)
	var to := "zh" if z_state == "hunt" or z_state == "breach" else "z"
	if not _z_cue.is_empty() and to == z_set and not bool(_z_cue.open): _z_cue = {}; _say("cue off")
	if _z_cue.is_empty() and to != z_set:
		var into := _z_line(1 if to == "zh" else 8)
		if into <= 0.7: _z_cue_set(to, into)
	var turned := false
	if not _z_cue.is_empty():
		if not bool(_z_cue.open) and float(_z_cue.left) <= Z_OPEN + 0.5 * adt: _z_open()
		if float(_z_cue.left) <= 0.5 * adt: _z_switch(); turned = true
	# the levels: the state's, as far as the set heard can play them (the other's not here yet: the most of a zombie near, or the
	# least of a hunt); the iron and the strings of a fight just left stay as they were, going out by their own way (_z_w)
	var ms := z_state; var mx := z_x
	if z_set == "z" and to == "zh": ms = "near"; mx = 1.0
	elif z_set == "zh" and to == "z": ms = "hunt"; mx = 0.0
	for k: String in z_level:
		if z_set == "z" and (k == "perc" or k == "strings"): continue
		if z_set == "zh" and k == "pulse" and bool(_z_cue.get("open", false)): continue   # (the slower heart's by now, _z_open)
		var r: Array = (Z_MIX[ms] as Dictionary).get(k, [0.0, 0.0]); var want := lerpf(float(r[0]), float(r[1]), mx); var now: float = z_level[k]
		if turned and z_set == "zh" and (k == "perc" or k == "pulse"): z_level[k] = want; continue   # (the horde's drums: whole from their first beat)
		var v: float = (2.0 if ms == "breach" else float(Z_UP[k])) if want > now else (Z_CALM if k == "pulse" and z_set == "z" else Z_DOWN)
		z_level[k] = move_toward(now, want, dt * v)
	for s: String in _z_w:
		for k: String in _z_w[s]:
			var w: Array = _z_w[s][k]
			if float(w[2]) > 0.0: w[2] = float(w[2]) - dt
			else: w[0] = move_toward(float(w[0]), float(w[1]), dt / float(w[3]))
	if _z_cue.is_empty(): _z_quiet_other()
	# the screech: on a beat of the horde's (the first, when the breach is what brings them)
	if _z_stings and z_set == "zh" and (turned or fposmod(z_time + 0.5 * adt, beat) < adt):
		_z_stings = false; _z_sting_t = 0.0; _vol(_z_sting, 0.0); _z_sting.play(); _say("screech")

## the other set made ready: silent, started now where it will be at the line (`into` music-seconds away), at the head of its
## next four bars. Its last notes still dying away from a moment ago: hushed first, and this asked again
func _z_cue_set(to: String, into: float) -> void:
	for k: String in Z_SETS[to]:
		var w: Array = _z_w[to][k]
		if float(w[0]) > 0.0:
			for j: String in Z_SETS[to]: _z_w[to][j] = [_z_w[to][j][0], 0.0, 0.0, 0.04]
			return
	var bar4 := 16.0 * float(Z_BEAT[to]); var at := int(_z_from[to]) * bar4
	_l_moment()
	var from := fposmod(at - into + lead, 4.0 * bar4); var starts := {}   # (the web: they begin `lead` later, so from that much further on)
	for k: String in Z_SETS[to]:
		var p: AudioStreamPlayer = _z[to][k]
		_z_w[to][k] = [0.0, 0.0, 0.0, 0.01]; p.pitch_scale = 1.0; _vol(p, 0.0); starts[p] = from
	_begin(starts)
	_z_cue = {"to": to, "t": at, "left": into, "open": false, "from": from}; _say("cue %s bar %d" % [to, int(_z_from[to]) * 4 + 1])

## just before the line: what strikes on it let in whole, and the other set's kick out of its way
func _z_open() -> void:
	_z_cue.open = true
	for k: String in (["pulse", "perc"] if _z_cue.to == "zh" else ["pulse"]): _z_w[_z_cue.to][k] = [1.0, 1.0, 0.0, 0.01]
	_z_w[z_set].pulse = [_z_w[z_set].pulse[0], 0.0, 0.0, 0.03]
	if _z_cue.to == "zh": z_level.perc = float(Z_MIX.hunt.perc[0])
	else: z_level.pulse = minf(float(z_level.pulse), 0.7)   # (the heart, slower, calming down from here)

## at the line: the other set is heard from here (it has been going round, silent, since the cue)
func _z_switch() -> void:
	var to := str(_z_cue.to); var left := float(_z_cue.left)
	_z_from[z_set] = int(ceilf((z_time + left) / (16.0 * float(Z_BEAT[z_set])) - 0.01)) % 4   # (the four bars after those it leaves in the middle of)
	if to == "zh":
		z_level.strings = 0.0
		_z_w.zh.strings = [1.0, 1.0, 0.0, 0.01]; _z_w.zh.drone = [0.0, 1.0, 0.0, 0.5]
		_z_w.z.drone = [_z_w.z.drone[0], 0.0, 0.0, 0.8]
	else:
		_z_w.z.drone = [0.0, 1.0, 0.0, 0.8]; _z_w.zh.drone = [_z_w.zh.drone[0], 0.0, 0.0, 0.8]
		_z_w.zh.perc = [1.0, 0.0, 0.25, 0.45]; _z_w.zh.strings = [1.0, 0.0, 0.0, 1.4]   # (the last blow rings; the bows lift)
	z_set = to; z_time = fposmod(float(_z_cue.t) - left, Z_BEATS * float(Z_BEAT[to])); _z_cue = {}
	_say("village set " + to)

## the set not heard stops once its last notes are gone
func _z_quiet_other() -> void:
	var other := "z" if z_set == "zh" else "zh"
	for k: String in Z_SETS[other]:
		if float(_z_w[other][k][0]) > 0.0 or float(_z_w[other][k][1]) > 0.0: return
	for p: AudioStreamPlayer in _z[other].values():
		if p.playing: p.stop()

func _z_mix(m: float) -> void:
	for s: String in _z:
		for k: String in _z[s]: _vol(_z[s][k], float(z_level[k]) * float(_z_w[s][k][0]) * m)
	_vol(_z_wind, float(z_level.cabin) * m); _vol(_z_sting, m)

# ---------------- stage 3's savanna ----------------
## from the first bar: the dawn, as you come down (or in)
func _start_savanna() -> void:
	_stop_savanna(); _say("savanna")
	what = "savanna"; s_on = true; s_deck = 0; s_part = "dawn"; s_state = "calm"; s_x = 0.0; s_fade = 1.0; _s_fresh = true
	_s_rush = false; _s_tame_in = INF; _s_ring = INF; _s_ride = false; _s_won = false; _s_wait = false; _s_count = -1
	_s_quiet = INF; _s_since = INF; _s_breath = 0.0; _s_near = 0.0
	for d in 2:
		for k: String in S_STEMS: _s_lv[d][k] = _s_want(k)
	_s_w = [[1.0, 1.0, 0.0, 0.01], [0.0, 0.0, 0.0, 0.01]]
	s_time = -lead - _s_play(0, 0.0, false)   # (it begins that much later: the web's moment, a computer's next mixer step)

func _stop_savanna() -> void:
	for p: AudioStreamPlayer in _s[0].values() + _s[1].values() + [_s_call]:
		if p.playing: p.stop()
	s_on = false; _s_cue = {}; _s_ring = INF; _s_tame_in = INF

func _s_play(d: int, from: float, there := true) -> float:
	var starts := {}
	for p: AudioStreamPlayer in _s[d].values(): p.pitch_scale = 1.0; _vol(p, 0.0); starts[p] = from
	_l_moment(); return _begin(starts, there)

## a stem's level as things stand
func _s_want(k: String) -> float:
	var r: Array = (S_MIX[s_state] as Dictionary).get(k, [0.0, 0.0]); return lerpf(float(r[0]), float(r[1]), s_x)

## the part of the song a time is in
static func s_part_at(at: float) -> String:
	var bar := fposmod(at, S_LOOP) / S_BAR + 0.0001
	for n: String in S_PARTS:
		if bar >= S_PARTS[n][0] and bar < S_PARTS[n][1]: return n
	return "dawn"

## music-seconds to the next line at least `ahead` away, one every `beats`
func _s_line(beats: float, ahead: float) -> float:
	var u := beats * S_BEAT; var b := floorf(s_time / u + 0.0001) + 1.0
	while b * u - s_time < ahead: b += 1.0
	return b * u - s_time

## where the song leaves its own way next: [music-seconds to the line it goes at, the bar it goes on from]; [] on as it is written
func _s_plan() -> Array:
	if _s_tame_in < INF: return [_s_tame_in, 20]
	var ahead := 0.05 + lead if _s_cue.is_empty() else 0.0   # (one on its way keeps its line to the end)
	var fight := s_state == "fight"; var bar := s_time / S_BAR
	if _s_rush and s_part != "fight" and not (_s_ride and bar < 22.0): return [_s_line(2.0, ahead), 12]   # (a whistle for one tamed: two bars of it at least)
	match s_part:
		"song": return [] if fight else [12.0 * S_BAR - s_time, 20]
		"fight":
			if not fight: return [_s_line(4.0, ahead), 20]
			return [] if s_x < S_FEW and _s_breath > S_BREATH else [20.0 * S_BAR - s_time, 4]
		"whistle": return [S_LOOP - s_time, 4] if fight or _s_ride else []
	return []

## a frame of it. ctx: paused, threat (an animal is after you), close (how many of those are within 12 m), boss (the great one is
## awake and near), siege (the safari's stampede), gentle (metres to the nearest you could ride; INF: none), riding, tamed (how many
## so far), won (the stage's last scene). adt: all the audio since the last frame; dt: at most a second of it. Paused (and on the
## continue screen) it goes on as it stood, low
func _savanna(adt: float, dt: float, ctx: Dictionary) -> void:
	if _s_fresh: _s_fresh = false; adt = 0.0   # (begun this frame, where s_time says: the time since the last frame was before it)
	s_time += adt
	if s_time >= S_LOOP: s_time = fposmod(s_time, S_LOOP)
	if not _s_cue.is_empty(): _s_cue.left = float(_s_cue.left) - adt
	if _s_tame_in < INF: _s_tame_in -= adt
	if _s_ring < INF: _s_ring -= adt
	# a turn that is due: let in just before its line, whatever has come since (a long frame may have gone right over it)
	var turned := false
	if not _s_cue.is_empty():
		if not bool(_s_cue.open) and float(_s_cue.left) <= S_OPEN + 0.5 * adt: _s_open()
		if float(_s_cue.left) <= 0.5 * adt: _s_switch(); turned = true
	if _s_tame_in < 0.04 + lead and _s_cue.is_empty(): _s_tame_in = _s_line(4.0, 0.05 + lead)   # (its line gone by before it was made ready: the next one)
	_s_since += dt; _s_breath += dt; s_fade = move_toward(s_fade, 1.0, dt / 1.0)
	if not turned: _s_near -= adt
	if not turned and _s_near <= 0.0 and (_s_cue.is_empty() or not bool(_s_cue.open)): _s_enter(s_part_at(maxf(s_time, 0.0)))   # (turning: it is in the part it goes to, _s_switch)
	if not bool(ctx.get("paused", false)): _s_look(dt, ctx)
	# another place: made ready only as its line comes (what was wanted may have changed by then)
	var plan := _s_plan()
	if not plan.is_empty() and absf(wrapf(s_time + float(plan[0]) - float(plan[1]) * S_BAR, -0.5 * S_LOOP, 0.5 * S_LOOP)) < 0.02: plan = []   # (it comes there by itself)
	if not _s_cue.is_empty() and not bool(_s_cue.open) and (plan.is_empty() or int(plan[1]) != int(_s_cue.to) or absf(float(plan[0]) - float(_s_cue.left)) > 0.1):
		_s_cue = {}; _s_quiet_deck(1 - s_deck); _say("savanna cue off")
	var cued := _s_cue.is_empty() and not plan.is_empty() and float(plan[0]) <= 0.7 and float(plan[0]) >= 0.04 + lead
	if cued: _s_cue_to(int(plan[1]), float(plan[0]))
	# the call, on its beat to the sample's ear: begun up to its silence late, it begins that much further on. The web is told a little
	# before when it is to begin (never in a frame that starts a deck: a frame's starts have the one moment between them)
	if lead > 0.0 and _clock >= 0.0 and _s_ring <= S_TELL and not cued:
		_vol(_s_call, 0.0); Snd.music_moment(_clock + _s_ring); _s_call.play(); _s_ring = INF; _say("savanna call")
	elif _s_ring <= 0.0: _vol(_s_call, 0.0); _s_call.play(minf(-_s_ring, S_CALL_PRE)); _s_ring = INF; _say("savanna call")
	for k: String in S_STEMS:
		var now: float = _s_lv[s_deck][k]; var want := _s_want(k); _s_lv[s_deck][k] = move_toward(now, want, dt * (S_UP if want > now else S_DOWN))
	for d in 2:
		var w: Array = _s_w[d]
		if float(w[2]) > 0.0: w[2] = float(w[2]) - dt
		else: w[0] = move_toward(float(w[0]), float(w[1]), dt / float(w[3]))
		if d != s_deck and _s_cue.is_empty() and float(w[0]) <= 0.0: _s_quiet_deck(d)

## how it stands: what is after you, and what could be ridden
func _s_look(dt: float, ctx: Dictionary) -> void:
	var won := bool(ctx.get("won", false)); var threat := bool(ctx.get("threat", false)) and not won
	_s_quiet = 0.0 if threat else _s_quiet + dt
	var st := "fight" if threat or (s_state == "fight" and _s_quiet < S_LET and not won) else "calm"
	var x := clampf((S_FAR - float(ctx.get("gentle", INF))) / (S_FAR - S_NEAR), 0.0, 1.0)
	if st == "fight": x = 1.0 if bool(ctx.get("siege", false)) else maxf(clampf(float(ctx.get("close", 0)) / S_MANY, 0.0, 1.0), 0.8 if bool(ctx.get("boss", false)) else 0.0)
	elif won or bool(ctx.get("riding", false)): x = 1.0
	if st != s_state:
		s_state = st; _say("savanna " + st)
		if st == "fight": s_x = x
		_s_rush = st == "fight" and s_part != "fight"
	s_x += (x - s_x) * (1.0 - exp(-dt / 1.0))
	var n := int(ctx.get("tamed", 0))
	if (_s_count >= 0 and n > _s_count) or _s_wait: _s_tamed()
	_s_count = n
	if won and not _s_won: _s_won = true; _s_since = INF; _s_tamed()

## one has let you on its back (or the stage is won): the call on the last beat before the next bar line that leaves room for it,
## the whistle from that line. Whistled for a moment ago, or whistling now: the call alone, on the next beat
func _s_tamed() -> void:
	_s_wait = not _s_cue.is_empty() and bool(_s_cue.open)   # (the song is just turning: once it has)
	if _s_wait or _s_tame_in < INF: return
	_say("savanna tamed")
	if s_part == "whistle" or _s_since < S_AGAIN:
		_s_ring = _s_line(1.0, S_CALL_PRE + 0.02) - S_CALL_PRE; _s_ride = _s_ride or s_part == "whistle"; return
	_s_tame_in = _s_line(4.0, S_BEAT + S_CALL_PRE + 0.05); _s_ring = _s_tame_in - S_BEAT - S_CALL_PRE

## into another part of the song
func _s_enter(part: String) -> void:
	if part == s_part: return
	s_part = part; _say("savanna: " + part)
	if part == "fight":
		if _s_rush: _s_lv[s_deck].war = _s_want("war")   # (come to by itself: its band whole on the first blow all the same)
		_s_rush = false
	_s_ride = part == "whistle" and _s_tame_in < INF
	if part == "whistle": _s_breath = 0.0
	if _s_ride: _s_since = 0.0
	if part == "whistle": _s_tame_in = INF

## the other deck made ready: silent, started now where it will be as the line comes (`into` music-seconds away)
func _s_cue_to(to: int, into: float) -> void:
	var d := 1 - s_deck
	if float(_s_w[d][0]) > 0.0: return   # (still going out: asked again)
	var from := fposmod(to * S_BAR - into + lead, S_LOOP)   # (the web: it begins `lead` later, so from that much further on)
	_s_w[d] = [0.0, 0.0, 0.0, 0.01]; _s_play(d, from)
	_s_cue = {"to": to, "left": into, "open": false, "from": from}; _say("savanna cue bar %d" % (to + 1))

## just before the line: the other place let in, at the levels things stand at; the one left out of its way. The fight over, its
## band's heart calms down under the whistle
func _s_open() -> void:
	var d := 1 - s_deck; _s_cue.open = true
	for k: String in S_STEMS: _s_lv[d][k] = _s_want(k)
	if s_state == "calm": _s_lv[d].war = minf(0.8, float(_s_lv[s_deck].war))
	_s_w[d] = [1.0, 1.0, 0.0, 0.01]; _s_w[s_deck] = [_s_w[s_deck][0], 0.0, 0.0, S_SHUT]

## at the line: the song goes on from there (the deck has been going round, silent, since the cue)
func _s_switch() -> void:
	s_deck = 1 - s_deck; s_time = int(_s_cue.to) * S_BAR - float(_s_cue.left); _s_near = maxf(float(_s_cue.left), 0.0)
	_s_cue = {}; _say("savanna bar %d" % (floori(s_time / S_BAR + 0.5) + 1))
	_s_enter(s_part_at(s_time + _s_near + 0.02))   # (up to half a frame before the line: a slow page's is long)

func _s_quiet_deck(d: int) -> void:
	for p: AudioStreamPlayer in _s[d].values():
		if p.playing: p.stop()

func _s_mix(m: float) -> void:
	for d in 2:
		for k: String in S_STEMS: _vol(_s[d][k], float(_s_lv[d][k]) * float(_s_w[d][0]) * m)
	_vol(_s_call, m)

# ---------------- stage 5-3's waltz ----------------
## the lead-in, and with it (silent) the waltz's six layers three bars before bar 1: they reach it as the lead-in's tock ends
## (as _start_match starts the march's under its drum)
func _start_living() -> void:
	_stop_living(); _say("living")
	what = "living"; l_on = true; l_set = "l"; l_state = "spawn"; l_shell = 0; l_box_gone = false
	_l_cue = {}; _l_steps = []; _l_held = false; _l_slow = -1.0; _l_since = -L_LEADIN; _l_skips = 0; _l_skip_in = INF
	w_boss = 0.0; _l_box_seen = false; _l_boss = ""; _l_seven = false; _l_in = false; _l_snap = false; _l_tick_only = false; _l_fresh = true
	_l_seven_tick = false; _l_ducked = false; _l_duck = 1.0; _l_shell_to = 0; _l_shell_wait = 0.0; _l_hold_k = 1.0; _l_pitch = 1.0
	_l_woke = 0.0; _l_res = []; _l_res_asked = false; _l_box_wait = false; _l_end_left = 0.0
	heat = 0.0; battle = false; _shots = -1; _hp = -1.0
	for k: String in L_LAYERS: l_level[k] = 0.0; _vol(_l.l[k], 0.0); _l.l[k].pitch_scale = 1.0
	_l_moment(); _vol(_l_lead, 0.0)
	l_time = L_LOOP - L_LEADIN; var starts := {_l_lead: 0.0}
	for k: String in L_LAYERS: starts[_l.l[k]] = l_time
	_begin(starts)                            # (all in the one frame: they go round together, and with the lead-in)
	l_time -= lead                            # (the web: they begin that much later)
	_warm(_l.lb.values() + ["l_chime", "l_strike", "l_end"])   # (the web: her set and the one-offs made ready under the lead-in)

## all of it stopped (another stage, the menu, a new start): the twelve layers, the lead-in, the one-offs, the doll's hum
func _stop_living() -> void:
	if l_on or _l_slow >= 0.0 or _l_end_left > 0.0 or not _l_res.is_empty(): _say("living stop")
	for p: AudioStreamPlayer in _l.l.values() + _l.lb.values() + [_l_lead] + _l_one:
		p.stream_paused = false; p.pitch_scale = 1.0
		if p.playing: p.stop()
	_l_hum.stream_paused = false
	if _l_hum.playing: _l_hum.stop()
	l_on = false; _l_held = false; _l_slow = -1.0; _l_pitch = 1.0; _l_end_left = 0.0; _l_res = []; _l_box_wait = false
	_l_cue = {}; _l_steps = []; _l_skip_in = INF

## the web: the layers started this frame begin `lead` after the audio clock this frame began at, as l_time counts them, not
## after Godot's web runtime gets to them once the frame is done (a long frame: the room's first, a sample made ready)
func _l_moment() -> void:
	if lead > 0.0 and _clock >= 0.0: Snd.music_moment(_clock + lead)

## the next bar line at least `ahead` away, in music-seconds from now (the heard set's bars)
func _l_next_bar(ahead := 0.05) -> float:
	var b := floorf(l_time / L_BAR + 0.0001) + 1.0
	while b * L_BAR - l_time < ahead + lead: b += 1.0
	return b * L_BAR - l_time

## the other set (or this one, after a while silent) from `bar` (0-based), heard from the next bar line: started silent now
## where it will be there, as _prepare() starts the overtime's set
func _l_cue_set(to: String, bar: float) -> void:
	var into := _l_next_bar()
	var from := fposmod(bar * L_BAR - into + lead, L_LOOP)   # (the web: it begins `lead` later, so from that much further on)
	_l_moment(); var starts := {}
	for k: String in L_LAYERS:
		var p: AudioStreamPlayer = _l[to][k]
		_vol(p, 0.0); p.pitch_scale = 1.0; p.stream_paused = false; starts[p] = from
	_begin(starts)
	_l_cue = {"to": to, "t": bar * L_BAR, "left": into, "untick": false}; _say("cue %s bar %d" % [to, int(bar) + 1])

## a frame of the living set. ctx (main.gd's living_for): hold (paused, the continue screen), clear (the room cleared), near,
## shots, hp (the march's heat), cover (under the console or the coffee table), box_d and box_n (the ballerinas), boss (""
## asleep, "wake", "1".."5" her shell, "dead"), wake_in (music-seconds to the downbeat her entrance starts on, from where the
## music stood at the last frame), retry, seven (the clock has struck seven), skip (her shells broken so far), doll (where the
## one that hums stands). adt: all the audio since the last frame (where the music is); dt: at most a second of it
func _living(adt: float, dt: float, ctx: Dictionary) -> void:
	var hold := bool(ctx.get("hold", false))
	if _l_held:
		if hold: return            # (held: the players stand still, and so does where they are)
		_l_pause(false); adt = 0.0   # (let go: they go on from where they stood; the time since the last frame was not theirs)
	if _l_fresh: _l_fresh = false; adt = 0.0   # (begun this frame, where l_time says: the time since the last frame was before them)
	if bool(ctx.get("clear", false)) or _l_slow >= 0.0: _l_finish(adt); return
	l_time = fposmod(l_time + adt, L_LOOP); _l_since += adt
	if not _l_in and _l_since >= -0.5 * adt: _l_in = true; _l_snap = true; _say("living bar 1")
	if _l_since < 0.0: _warm_step()
	# what was to come is that much nearer (each was counted from where the music stood at the last frame)
	for st: Dictionary in _l_steps: st.left = float(st.left) - adt
	if not _l_cue.is_empty(): _l_cue.left = float(_l_cue.left) - adt
	_l_skip_in -= adt   # (INF stays INF)
	# the matryoshka (6.11, 7.6): her entrance once (the stage picks its downbeat), her shells, her fall
	var boss := str(ctx.get("boss", ""))
	if boss == "wake" and _l_boss == "": _l_entrance(float(ctx.get("wake_in", 0.0)) - adt, bool(ctx.get("retry", false)))
	elif boss.is_valid_int(): _l_shell_to = clampi(int(boss), 1, LB_MIX.size())
	elif boss == "dead" and _l_boss != "dead": _l_fell()
	if boss != "wake" or _l_boss == "": _l_boss = boss
	# seven o'clock (4.8), once: what it does depends on her (7.6's table)
	if bool(ctx.get("seven", false)) and not _l_seven: _l_seven = true; _l_seven_o_clock()
	# the bar-line steps and the change of set
	while not _l_steps.is_empty() and float(_l_steps[0].left) <= 0.5 * adt: _l_do(str(_l_steps.pop_front().do))
	if not _l_cue.is_empty() and float(_l_cue.left) <= 0.5 * adt: _l_switch()
	w_boss = move_toward(w_boss, 1.0 if l_set == "lb" else 0.0, dt / XFADE)
	if (w_boss <= 0.0 or w_boss >= 1.0) and _l_cue.is_empty(): _l_quiet_other()   # (the set not heard stops: six streams fewer)
	# a shell broken (the next doll climbing out): the record skips a bar on the next beat, her layers changing with it
	var sk := int(ctx.get("skip", 0))
	if sk > _l_skips and l_set == "lb" and _l_cue.is_empty(): _l_skip_in = WaltzClock.until_beat_from(l_time, -1, 0.05)
	_l_skips = sk   # (out of her set a count is only noted: a stage's old count is no skip)
	if _l_skip_in <= 0.5 * adt: _l_skip_in = INF; _l_skip()
	if l_set == "lb" and _l_cue.is_empty() and _l_skip_in == INF and _l_shell_to != l_shell:
		_l_shell_wait += adt
		if _l_shell_wait >= L_SHELL_WAIT: l_shell = _l_shell_to; _l_snap = true; _say("shell %d" % l_shell)
	else: _l_shell_wait = 0.0
	# the state (the march's heat, reckoned as _march() does) and the layers' levels
	var shots: int = ctx.get("shots", 0); var hp: float = ctx.get("hp", 0.0)
	if _shots >= 0 and shots > _shots and shots - _shots < 60: heat += 0.06 * (shots - _shots)
	if _hp >= 0.0 and hp < _hp - 0.5: heat += 0.3
	_shots = shots; _hp = hp
	heat = minf(1.5, maxf(heat, 0.25 * float(ctx.get("near", 0)))) * exp(-dt / HEAT_T)
	battle = heat >= HEAT_ON or (battle and heat > HEAT_OFF)
	var ns := "explore"
	if _l_since < SPAWN_T and not battle: ns = "spawn"
	elif battle: ns = "battle"
	elif bool(ctx.get("cover", false)): ns = "hide"
	if ns != l_state: _say("living " + ns); l_state = ns
	var bn := int(ctx.get("box_n", 0))
	if bn > 0: _l_box_seen = true
	elif _l_box_seen and not l_box_gone: l_box_gone = true; _say("box gone")   # (the last ballerina down: the box is gone for good, 6.9)
	var want := _l_want(float(ctx.get("box_d", INF))) if _l_in else {}   # (under the lead-in the six go round silent)
	var k := 1.0 - exp(-dt / EASE)
	for l: String in L_LAYERS:
		var to := float(want.get(l, 0.0))
		if _l_snap: l_level[l] = to
		elif _l_tick_only and to < l_level[l]: l_level[l] = move_toward(l_level[l], to, dt / L_QUICK)
		else: l_level[l] += (to - l_level[l]) * k
	_l_snap = false
	lp = exp(lerpf(log(lp), log(LP_BED if l_state == "hide" else LP_OPEN), 1.0 - exp(-dt / 0.25)))
	_l_duck = move_toward(_l_duck, L_DUCK if _l_ducked else 1.0, dt / L_HOLD)
	# held (paused, the continue screen): out over L_HOLD, then every player stands still in the one frame
	_l_hold_k = move_toward(_l_hold_k, (0.0 if l_can_hold else 0.4) if hold else 1.0, dt / L_HOLD)
	var m := L_GAIN * volume * Snd.volume * _l_hold_k
	for l: String in L_LAYERS:
		_vol(_l.l[l], l_level[l] * m * (1.0 - w_boss)); _vol(_l.lb[l], l_level[l] * m * w_boss * _l_duck)
	_vol(_l_lead, m)
	for i in _l_one.size():
		if _l_one[i].playing: _vol(_l_one[i], _l_one_g[i] * m)
	_l_hum_step(ctx, m)
	if hold and l_can_hold and _l_hold_k <= 0.0: _l_pause(true)

## held or let go: the twelve layers, the lead-in, the one-offs and the hum, all in the one frame (they go on together)
func _l_pause(on: bool) -> void:
	_l_held = on; _say("living held" if on else "living goes on")
	if on: _lobby_to("l_lobby")
	AudioServer.lock()   # (all in the mixer's one step, as _begin does: a step between two of them would part the layers for good)
	for p: AudioStreamPlayer in _l.l.values() + _l.lb.values() + [_l_lead] + _l_one: p.stream_paused = on
	_l_hum.stream_paused = on
	AudioServer.unlock()

## what each layer should be at now: the state's mix (L_MIX) and the ballerinas' box, or her shell's (LB_MIX; the shell game's
## lullaby comes from the real doll instead, _l_hum); a step's "the clock alone": the tick and nothing else
func _l_want(box_d: float) -> Dictionary:
	if _l_tick_only: return {"tick": 1.0}
	if l_set == "lb":
		var w: Dictionary = (LB_MIX[clampi(l_shell, 1, LB_MIX.size()) - 1] as Dictionary).duplicate()
		if l_shell == 4: w.box = 0.0
		return w
	var want: Dictionary = (L_MIX[l_state] as Dictionary).duplicate()
	var near := clampf((L_BOX_FAR - box_d) / (L_BOX_FAR - L_BOX_NEAR), 0.0, 1.0)   # 1 within 6 m, 0 beyond 30 m, straight between
	want.box = 0.0 if l_box_gone else maxf(float(want.get("box", 0.0)), near)
	return want

## a list of [music-seconds from now, step] into the steps to come, in their order
func _l_add(list: Array) -> void:
	for it: Array in list: _l_steps.push_back({"left": float(it[0]), "do": str(it[1])})
	_l_steps.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a.left) < float(b.left))

## her entrance (6.11's ENTRANCE): from the downbeat the stage picked (b0 music-seconds from now: her eyelids keep the same bar)
## the clock alone; the first time two bars of it, the chime's two, and her set from its first bar at the fourth bar line;
## on a retry one bar of the clock, and her set
func _l_entrance(b0: float, retry: bool) -> void:
	_say("entrance" + (" again" if retry else ""))
	b0 = maxf(b0, 0.0)
	if retry: _l_add([[b0, "tick_only"], [b0 + 0.5 * L_BAR, "cue_boss"]])
	else: _l_add([[b0, "tick_only"], [b0 + 2.0 * L_BAR, "chime"], [b0 + 3.5 * L_BAR, "cue_boss"]])

## she has fallen (the gold baby broken): a bar of the clock alone from the next bar line, then the waltz from the bar it was
## at when she woke (_l_woke)
func _l_fell() -> void:
	_say("she fell")
	var n := _l_next_bar(0.25)
	_l_add([[n, "tick_only"], [n + 0.5 * L_BAR, "cue_back"]])

## seven o'clock (4.8's SEVEN_AT; 7.6's table). Asleep, she wakes: her entrance is the clock's chime (nothing more here, and
## nothing if her entrance is already on its way). Fighting: seven strokes from the next downbeat, a bar apart, her set at 0.6
## meanwhile. Fallen: a bar of the clock alone, two of the chime, the seven strokes over the tick, and the waltz back at the
## first bar of the next 8-bar phrase (bars 1, 9, 17, 25)
func _l_seven_o_clock() -> void:
	_say("seven o'clock")
	var entering := _l_steps.any(func(s: Dictionary) -> bool: return str(s.do) == "cue_boss") or (not _l_cue.is_empty() and str(_l_cue.to) == "lb")
	if _l_boss == "" or _l_boss == "wake" or entering: return
	var list := []
	if _l_boss == "dead":
		var n := _l_next_bar(0.25)
		list = [[n, "tick_only"], [n + L_BAR, "chime"]]
		for i in 7: list.push_back([n + (3.0 + i) * L_BAR, "strike"])
		list.push_back([n + 10.0 * L_BAR, "phrase"])
		_l_seven_tick = true
		if not _l_cue.is_empty(): _l_cue.untick = false   # (her fall's way back to the waltz still to come: the clock alone stays)
	else:
		var d := _l_next_bar(0.05)
		list = [[d, "duck_boss"]]
		for i in 7: list.push_back([d + i * L_BAR, "strike"])
		list.push_back([d + 7.0 * L_BAR, "unduck_boss"])
	_l_add(list)

## a bar-line step
func _l_do(step: String) -> void:
	_say("step " + step)
	match step:
		"tick_only": _l_tick_only = true
		"tick_off": _l_tick_only = false; _l_snap = true
		"chime": _l_shot("l_chime")
		"strike": _l_shot("l_strike")
		"cue_boss": _l_cue_set("lb", 0.0); _l_cue.untick = true
		"cue_back": _l_cue_set("l", _l_woke); _l_cue.untick = not _l_seven_tick
		"duck_boss": _l_ducked = true
		"unduck_boss": _l_ducked = false
		"phrase":   # (the first bar of an 8-bar phrase: this one, or a step for the next)
			var b := roundi(l_time)
			if b % 8 == 0: _l_seven_tick = false; _l_tick_only = false; _l_snap = true
			else: _l_add([[float(b + 8 - b % 8) * L_BAR - l_time, "phrase"]])

## at the bar line: the other set is heard from here (it has been going round, silent, since the cue); to hers, the waltz's
## bar is kept (_l_woke) and her first shell's layers come in whole (the theme from its first bar); the levels go straight
## to what they should be, the two sets crossing in 0.06 s (w_boss)
func _l_switch() -> void:
	var to := str(_l_cue.to); var left := float(_l_cue.left)
	if to == "lb" and l_set == "l": _l_woke = fposmod(roundf(l_time + left), L_LOOP); l_shell = maxi(1, _l_shell_to)
	elif to == "l": l_shell = 0
	if bool(_l_cue.get("untick", false)) and not _l_seven_tick: _l_tick_only = false
	l_set = to; l_time = fposmod(float(_l_cue.t) - left, L_LOOP); _l_cue = {}; _l_snap = true
	_say("switch " + to)

## the set not heard stops (as the march's _quiet_other): the next cue starts it again
func _l_quiet_other() -> void:
	var other: Dictionary = _l.l if l_set == "lb" else _l.lb
	for k: String in L_LAYERS:
		if other[k].playing: other[k].stop()

## the needle skips (a shell broken): her set's six layers a bar on in the one frame; where the beats are does not move (a
## bar is three beats); her next shell's layers with it
func _l_skip() -> void:
	var from := fposmod(l_time + L_BAR + lead, L_LOOP)   # (the web: they begin `lead` later, so from that much further on)
	_l_moment(); var starts := {}
	for k: String in L_LAYERS: starts[_l.lb[k]] = from
	_begin(starts)
	l_time = fposmod(l_time + L_BAR, L_LOOP)
	LivingFx.sfx("toy_lv_skip", 0.9)
	if _l_shell_to != l_shell: l_shell = _l_shell_to; _l_snap = true
	_say("skip, shell %d" % l_shell)

## the shell game (her fourth shell): the lullaby (lb_box) from the real doll, where she stands, in step with her set
func _l_hum_step(ctx: Dictionary, m: float) -> void:
	var doll = ctx.get("doll", null); var at = null
	if doll is Vector3: at = doll
	elif is_instance_valid(doll) and doll is Node3D: at = (doll as Node3D).global_position
	if l_set == "lb" and l_shell == 4 and at != null and _l_cue.is_empty():
		_l_hum.position = at
		if not _l_hum.playing: _l_hum.stream_paused = false; _l_moment(); _l_hum.play(fposmod(l_time + lead, L_LOOP)); _say("hum")
		var db := linear_to_db(maxf(0.00001, float((LB_MIX[3] as Dictionary).box) * m * w_boss * _l_duck))
		if absf(_l_hum.volume_db - db) > 0.05: _l_hum.volume_db = db
	elif _l_hum.playing: _l_hum.stop()

## a one-off of the living set (the chime, a stroke, the end): the next of its four players, in turn
func _l_shot(name: String, gain := 1.0) -> void:
	var s := _stream(name, false)
	if s == null: return
	var i := _l_rr; _l_rr = (_l_rr + 1) % _l_one.size(); var p := _l_one[i]
	p.stream = s; p.pitch_scale = 1.0; p.stream_paused = false; _l_one_g[i] = gain
	_vol(p, gain * L_GAIN * volume * Snd.volume * _l_hold_k); p.play(); _say("shot " + name)

## cleared (7.6): the record runs down, the heard set's pitch from 1 to a quarter over L_SLOW, straight (a turntable's motor
## switched off), its last 0.3 s fading too; then all of it stops and the needle lifts (l_end: the music box's last two bars
## at 90 BPM). It goes on through the results screen if that comes first
func _l_finish(adt: float) -> void:
	if _l_slow < 0.0:
		_l_slow = 0.0; _say("living slows")
		_l_steps = []; _l_cue = {}; _l_skip_in = INF; w_boss = 1.0 if l_set == "lb" else 0.0; _l_quiet_other()
		if _l_hum.playing: _l_hum.stop()
		if _l_held: _l_pause(false)
	l_time = fposmod(l_time + adt * _l_pitch, L_LOOP)   # (where the record is: at the speed it went since the last frame)
	_l_slow += adt
	_l_pitch = lerpf(1.0, L_SLOW_TO, minf(_l_slow / L_SLOW, 1.0))
	var m := L_GAIN * volume * Snd.volume * clampf((L_SLOW - _l_slow) / 0.3, 0.0, 1.0)
	for k: String in L_LAYERS:
		var p: AudioStreamPlayer = _l[l_set][k]
		p.pitch_scale = _l_pitch; _vol(p, l_level[k] * m * (_l_duck if l_set == "lb" else 1.0))
	if _l_slow >= L_SLOW:
		for p: AudioStreamPlayer in _l.l.values() + _l.lb.values() + [_l_lead]:
			if p.playing: p.stop()
			p.pitch_scale = 1.0
		_l_shot("l_end"); var e := _stream("l_end", false); _l_end_left = e.get_length() if e != null else 0.0
		l_on = false; _l_slow = -1.0; _l_pitch = 1.0; _say("living ends")

## after the set: l_end ringing out; on the results, won before seven, the clock's chime and its seven strokes a bar apart
## (4.8: the clock strikes all the same), then the music box. Anywhere but the living room's results it all stops
func _l_after(adt: float, ctx: Dictionary) -> void:
	if what != "lobby":
		if what != "living" and (_l_end_left > 0.0 or not _l_res.is_empty()): _stop_living()
		_l_box_wait = false; return
	if not ctx.has("strike"): _l_res = []   # (not its results: the briefing after them, another room's)
	elif bool(ctx.strike) and not _l_res_asked:
		_l_res_asked = true; _l_res = [{"left": 0.0, "do": "l_chime"}]
		for i in 7: _l_res.push_back({"left": (2.0 + i) * L_BAR, "do": "l_strike"})
		_l_res.push_back({"left": 9.0 * L_BAR, "do": ""})   # (the music box a bar after the last stroke)
	var ending := _l_slow >= 0.0 or _l_end_left > 0.0
	_l_end_left = maxf(0.0, _l_end_left - adt) if _l_slow < 0.0 else _l_end_left
	if not ending and not _l_res.is_empty():
		for st: Dictionary in _l_res: st.left = float(st.left) - adt
		while not _l_res.is_empty() and float(_l_res[0].left) <= 0.5 * adt:
			var one := str(_l_res.pop_front().do)
			if one != "": _l_shot(one)
	_l_box_wait = ending or not _l_res.is_empty()

## a one-off on the music: the overtime's bell, a toy trumpet (base: the set's gain)
func shot(name: String, gain: float, base := GAIN) -> void:
	var s := _stream(name, false)
	if s == null: return
	var p := _shot[_next_shot]; _next_shot = (_next_shot + 1) % _shot.size()
	p.stream = s; p.pitch_scale = pitch; _vol(p, base * volume * Snd.volume * gain); p.play(); _say("shot " + name)

## how it stands (for the tests and the command line)
func status() -> Dictionary:
	var on := []
	for k in _n:
		if _n[k].playing: on.push_back("m_" + k)
	for k in _o:
		if _o[k].playing: on.push_back("o_" + k)
	if _lobby.playing: on.push_back("lobby")
	if _y_song.playing: on.push_back("y_song")
	if _leadin.playing: on.push_back("leadin")
	for s: String in _r:
		for i in 4:
			if _r[s][i].playing: on.push_back("%s_%d" % [s, i + 1])
	var ids := {}   # (stage 5-3's and stage 2's: each layer's stream as the web's samples know it, for the browser checks)
	for s: String in _l:
		for k: String in L_LAYERS:
			var p: AudioStreamPlayer = _l[s][k]
			if p.playing: on.push_back("%s_%s" % [s, k])
			if p.stream != null: ids["%s_%s" % [s, k]] = str(p.stream.get_instance_id())
	for s: String in _z:
		for k: String in _z[s]:
			var p: AudioStreamPlayer = _z[s][k]
			if p.playing: on.push_back("%s_%s" % [s, k])
			if p.stream != null: ids["%s_%s" % [s, k]] = str(p.stream.get_instance_id())
	for d in 2:
		for k: String in S_STEMS:
			var p: AudioStreamPlayer = _s[d][k]
			if p.playing and not on.has("s_" + k): on.push_back("s_" + k)
			if d == 0: ids["s_" + k] = str(p.stream.get_instance_id())
	for q: Array in [["z_cabin", _z_wind], ["z_screech", _z_sting], ["s_call", _s_call]]:
		if q[1].playing: on.push_back(q[0])
		if q[1].stream != null: ids[q[0]] = str(q[1].stream.get_instance_id())
	if _l_lead.playing: on.push_back("l_leadin")
	on.append_array(queen.heard()); on.append_array(final.heard()); on.append_array(final2.heard()); on.append_array(war.heard())
	if _l_hum.playing: on.push_back("l_hum")
	for p: AudioStreamPlayer in _l_one:
		if p.playing and p.stream != null: on.push_back(p.stream.resource_path.get_file().get_basename())
	var lv := {}
	for k in level: lv[k] = snappedf(level[k], 0.001)
	var llv := {}
	for k in l_level: llv[k] = snappedf(l_level[k], 0.001)
	var zlv := {}; var zw := {}
	for k in z_level: zlv[k] = snappedf(z_level[k], 0.001)
	for s: String in _z_w:
		for k: String in _z_w[s]: zw["%s_%s" % [s, k]] = snappedf(float(_z_w[s][k][0]), 0.001)
	var slv := {}
	for k: String in S_STEMS: slv[k] = snappedf(float(_s_lv[s_deck].get(k, 0.0)), 0.001)
	return {"what": what, "state": state, "ot": ot, "w_ot": w_ot, "heat": heat, "battle": battle, "pitch": pitch, "lp": lp, "t": t, "fade": fade, "level": lv,
		"playing": on, "bus": Snd.music_bus, "log": log.slice(-12),
		"y_on": y_on, "y_fade": y_fade, "y_db": _y_song.volume_db, "y_at": _y_song.get_playback_position() if _y_song.playing else -1.0,
		"r_set": r_set, "r_level": r_level.map(func(v): return snappedf(v, 0.001)), "r_t": r_t, "r_break": r_break, "r_break_in": r_break_in, "r_duck": r_duck, "r_pitch": r_pitch, "r_fade": r_fade,
		"z_on": z_on, "z_set": z_set, "z_time": z_time, "z_state": z_state, "z_x": z_x, "z_level": zlv, "z_w": zw, "z_fade": z_fade, "z_duck": z_duck, "z_cue": _z_cue.duplicate(), "z_from": _z_from.duplicate(),
		"s_on": s_on, "s_time": s_time, "s_part": s_part, "s_state": s_state, "s_x": s_x, "s_level": slv, "s_deck": s_deck, "s_w": [_s_w[0][0], _s_w[1][0]], "s_fade": s_fade, "s_cue": _s_cue.duplicate(),
		"s_ride": _s_ride, "s_tame_in": _s_tame_in, "s_decks": [_s[0].band.playing, _s[1].band.playing],
		"l_on": l_on, "l_time": l_time, "l_set": l_set, "l_state": l_state, "l_level": llv, "l_shell": l_shell, "l_box_gone": l_box_gone, "l_held": _l_held,
		"l_cue": _l_cue.duplicate(), "l_steps": _l_steps.duplicate(true), "w_boss": w_boss, "l_tick_only": _l_tick_only, "l_hold": _l_hold_k, "l_can_hold": l_can_hold,
		"l_pitch": _l_pitch, "l_slow": _l_slow, "l_end_left": _l_end_left, "l_res": _l_res.size(), "l_box_wait": _l_box_wait, "l_woke": _l_woke,
		"l_db": _l.l.tick.volume_db, "l_ids": ids, "lobby_box": _lobby.stream.resource_path.get_file().get_basename() if _lobby.stream != null else "", "clock": _clock}

# ---------------- the tape ----------------
## a blast: close by (6 m) in a match, the music's tape stretches (stage 1's theme, an ordinary song, goes on as it was)
func blast(at: Vector3) -> void:
	if what != "march" and what != "leadin": return
	if at.distance_to(Snd.listener) > 6.0: return
	tape_t = 0.0; _say("tape")

static func tape_pitch(tt: float) -> float:
	if tt >= TAPE: return 1.0
	if tt < 0.3: return lerpf(1.0, TAPE_LOW, smoothstep(0.0, 0.3, tt))
	if tt < 0.75: return TAPE_LOW
	return lerpf(TAPE_LOW, 1.0, smoothstep(0.75, TAPE, tt))

func _tape(dt: float) -> void:
	tape_t = minf(TAPE, tape_t + dt); pitch = tape_pitch(tape_t)
