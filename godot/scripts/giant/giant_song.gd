class_name GiantSong
extends AudioStreamPlayer
## The boss fight's own song, stage 5-2 ((다음 버전); tools/make_giant_song.py makes it: music/g_song.ogg). It begins as you jump, so its
## brass comes in as he roars at your landing, goes round without a seam for as long as the fight lasts, is held low while you
## are paused or on the continue screen as every stage's music is, and is gone soon after he falls or you do. The toy
## soldiers' march (music.gd) keeps still meanwhile: Main.music_ctx asks here first.

const PATH := "res://music/g_song.ogg"
const GAIN := 0.46                           # under his blows and your guns, about as loud as stage 1's song (음량 and 음악 on top)
const IN := 0.35; const OUT := 1.4; const LOW := 0.4
static var me: GiantSong = null
var fade := 0.0

## is the music the giant's: all through the stage, film and all (nothing else sounds then)
static func his(main: Node) -> bool:
	return main.game != null and main.game.stage == Store.ST_TOY_BATH and main.game.tm == null and main.world.toy is ToyBathroom and main.state in ["cutscene", "playing", "paused", "cont", "down"]
## once a frame, whatever is on the screen (Main._process)
static func follow(main: Node, dt: float) -> void:
	var mine := his(main)
	if me == null or not is_instance_valid(me):
		me = null
		if not mine: return
		var s := load(PATH) as AudioStreamOggVorbis; s.loop = true; me = GiantSong.new(); me.stream = s; me.bus = "Music"; me.volume_db = -80.0; main.add_child(me); Snd.music_loops([s])
		if OS.has_feature("web") and not AudioServer.is_stream_registered_as_sample(s): AudioServer.register_stream_as_sample(s)   # (made ready behind the film's first black, not as the fight begins)
	var b := GiantBoss.me; var on: bool = mine and main.state != "cutscene" and b != null and not b.dead and not Music.off and not (main.game.ended and not main.game.cont_on)
	me.fade = move_toward(me.fade, 1.0 if on else 0.0, minf(dt, 0.1) / (IN if on else OUT))
	if on and not me.playing: me.play()
	me.volume_db = linear_to_db(maxf(GAIN * Music.volume * Snd.volume * me.fade * (1.0 if main.state == "playing" else LOW), 0.00001))
	if me.fade <= 0.0 and me.playing: me.stop()
	if not mine and not me.playing: Snd.music_let_go([me.stream]); me.queue_free(); me = null   # (on the web a minute of music is some 30 MB of the page's memory)
