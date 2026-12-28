extends Node
## Sound effects. The browser game's own are made by its own WebAudio code (tools/render_sounds.js runs src/03_core.js's
## Sound in an offline context): the same recipes to the letter, four takes of each that the browser game would vary (its
## noise and a few pitches are drawn afresh every time), one of which plays each time, at its own pitch. A sound with a
## place is panned as the browser game's StereoPanner pans it and quietened with distance as there, and everything goes
## through the browser game's master compressor (as measured: +0.74 dB below about -8 dB, a little held back above).
## Stage 5's toys (tools/make_sounds.py) play as they always have. Stage 5's music (scripts/music.gd) has a bus of its own,
## straight to the master, with a low-pass for under the bed.
## The web build plays each sound as a sample of the browser's own Web Audio, where Godot's buses carry no effects: there
## the browser game's own nodes go into the mix instead (WEB_MIX), so the pan and the compressor are the browser game's to the letter.

const SCALE := 0.5   # the takes are stored at half level (tools/render_sounds.js)
var _streams := {}   # name: its takes
var _players: Array[AudioStreamPlayer] = []
var _panners: Array[AudioEffectPanner] = []
var _voice_bus: Array[int] = []
var _web: JavaScriptObject = null   # the web build's mix (WEB_MIX), when the sounds are the browser's samples there
var music_bus := -1
var _music_lp: AudioEffectLowPassFilter
var _lp_hz := -1.0
var _lp_res := -1.0
var _mix_bus := -1
var _mix_lp: AudioEffectLowPassFilter   # the sounds' own low-pass (1.90.0: shut in a frog's giant bubble, the room muffled)
var _mlp_hz := -1.0
var _next := 0
var volume := 0.7
var sfx := 1.0   # 효과음 (1.74.0): the sounds' own level under 음량 (volume); the music has 음악 (Music.volume) instead
var listener := Vector3.ZERO
var listener_yaw := 0.0   # the camera's turn, for the pan
var keep_log := false   # the tests listen in
var played: Array = []
var last_take := 0      # the take play last drew, and its pitch (stage 5's ruler wobbles in time with its swing's: RulerArt)
var last_pitch := 1.0

func _ready() -> void:
	# the mix and a bus for each voice, all made at once (the web build's own list of them, in the browser, keeps Godot's order so;
	# added one by one with add_bus() each new one goes in there before the last, the sends then join the wrong buses and the
	# sound feeds round on itself)
	var mix := AudioServer.bus_count; AudioServer.bus_count = mix + 14
	AudioServer.set_bus_name(mix, "Mix"); AudioServer.set_bus_send(mix, "Master")
	# the browser game's master compressor (threshold -14 dB, ratio 6, Web Audio's soft knee), fitted to what it measures
	var comp := AudioEffectCompressor.new(); comp.threshold = -5.6; comp.ratio = 1.3; comp.gain = 0.74; comp.attack_us = 3000.0; comp.release_ms = 250.0
	AudioServer.add_bus_effect(mix, comp)
	_mix_bus = mix; _mix_lp = AudioEffectLowPassFilter.new(); _mix_lp.cutoff_hz = 20000.0; _mix_lp.resonance = 0.5
	AudioServer.add_bus_effect(mix, _mix_lp); AudioServer.set_bus_effect_enabled(mix, 1, false)
	for i in 12:
		var b := mix + 1 + i; AudioServer.set_bus_name(b, "Voice%d" % i); AudioServer.set_bus_send(b, "Mix")
		var pn := AudioEffectPanner.new(); AudioServer.add_bus_effect(b, pn); _panners.push_back(pn); _voice_bus.push_back(b)
		var p := AudioStreamPlayer.new(); p.bus = "Voice%d" % i; add_child(p); _players.push_back(p)
	music_bus = mix + 13; AudioServer.set_bus_name(music_bus, "Music"); AudioServer.set_bus_send(music_bus, "Master")
	_music_lp = AudioEffectLowPassFilter.new(); _music_lp.cutoff_hz = 20000.0; _music_lp.resonance = 0.5
	AudioServer.add_bus_effect(music_bus, _music_lp); AudioServer.set_bus_effect_enabled(music_bus, 0, false)
	# the web build (single-threaded) plays sounds as samples ("audio/general/default_playback_type" 1 there), its buses bare
	if OS.has_feature("web") and int(ProjectSettings.get_setting_with_override("audio/general/default_playback_type")) == 1:
		JavaScriptBridge.eval(WEB_MIX, false)   # (in the engine's own context, where its audio is: GodotAudio)
		_web = JavaScriptBridge.get_interface("__yarrSnd")
		if _web != null: _web.setup(mix)
	if OS.has_feature("web"): JavaScriptBridge.eval(WEB_AWAY, false)   # (a hidden tab silent, 1.74.0)
	_jit.seed = 7400

## On the web: the browser game's master DynamicsCompressor (threshold -14 dB, ratio 6, the rest Web Audio's defaults) on the
## mix's bus, and a StereoPanner on each voice's bus, taking the sound as one channel (equal power) as the browser game's
## panners take its mono sounds, or passing it whole for a sound without a place. Each goes in right after its bus's own
## volume (the sends and the solo come after), the first time a sound needs it, and again should Godot make that bus anew.
const WEB_MIX := """window.__yarrSnd = (function (A) {
	const o = { A: A, mix: -1 };
	const put = (bus, nodes) => { bus._gainNode.disconnect(); let at = bus._gainNode; for (const n of nodes) { at.connect(n); at = n; } at.connect(bus._soloNode); bus.__yarr = nodes[nodes.length - 1]; return bus.__yarr; };
	o.setup = (mix) => { o.mix = mix; };
	o.ready = () => {   // the mix's compressor in place
		const m = A.ctx && A.buses ? A.buses[o.mix] : null;
		if (!m) return false;
		if (!m.__yarr) { const c = put(m, [A.ctx.createDynamicsCompressor()]); c.threshold.value = -14; c.ratio.value = 6; }
		return true;
	};
	o.pan = (bus, pan, placed) => {
		const b = o.ready() ? A.buses[bus] : null;
		if (!b) return false;
		let p = b.__yarr;
		if (!p) {   // the bus carries Godot's six channels: down to the two first, to one for a sound with a place, then the panner
			const two = A.ctx.createGain(); two.channelCount = 2; two.channelCountMode = 'explicit';
			const one = A.ctx.createGain(); one.channelCountMode = 'explicit';
			p = put(b, [two, one, A.ctx.createStereoPanner()]); p.__one = one;   // (the panner keeps its own channel settings, as every browser takes them)
		}
		p.__one.channelCount = placed ? 1 : 2; p.pan.value = placed ? pan : 0;
		return true;
	};
	o.now = () => (A.ctx ? A.ctx.currentTime : 0);   // the browser's audio clock
	o.musicIds = new Map();   // a music sample's id -> where it goes round from (seconds; 0 its start)
	o.loopMusic = (ids) => {   // the music's samples loop in the browser's own audio, to the sample (Godot's web runtime starts a loop
		for (const e of String(ids).split(',')) {   // over from its start when it hears it has ended: the layers would drift apart, and a
			if (!e) continue;                         // song with an opening would play the opening again). "id@30": round from 30 s
			const [id, at] = e.split('@'); o.musicIds.set(id, +at || 0);
		}
		// (1.96.0) Godot's web runtime gives every playing of a sample a copy of all its data, made as it starts: a minute of music in
		// layers was some 80 MB copied at each start, and held twice over with two sets of them. A music loop's playings share the one
		const S = A.Sample && A.Sample.prototype;
		if (S && !S.__yarrShare && typeof S.getAudioBuffer === 'function') {
			const copy = S.getAudioBuffer;
			S.getAudioBuffer = function () { return o.musicIds.has(String(this.id)) && this._audioBuffer ? this._audioBuffer : copy.call(this); };
			S.__yarrShare = true;
		}
		const P = A.SampleNode && A.SampleNode.prototype;
		if (!P) return false;
		if (!P.__yarrLoop) {
			const add = P._addEndedListener;
			P._addEndedListener = function () {   // (as a source is made for it: its buffer is on it by then)
				add.call(this);
				const id = String(this.streamObjectId);
				if (this._source && o.musicIds.has(id)) {
					const from = o.musicIds.get(id), buf = this._source.buffer;
					this._source.loop = true; this._source.loopStart = from; this._source.loopEnd = from > 0 && buf ? buf.duration : 0;
				}
			};
			P.__yarrLoop = true;
		}
		return true;
	};
	o.letGo = (ids) => {   // (1.96.0) samples forgotten, but for one still heard (it asks for its sample as it goes); asked for again, one is made again
		const heard = new Set(); for (const n of A.sampleNodes ? A.sampleNodes.values() : []) heard.add(String(n.streamObjectId));
		let n = 0;
		for (const id of String(ids).split(',')) { const s = id && !heard.has(id) && A.Sample ? A.Sample.getSampleOrNull(id) : null; if (s) { s.clear(); n++; } }
		return n;
	};
	// the music's layers that go round together begin at one moment of the audio's clock. Godot's web runtime starts each sample
	// "now", one after another as the frame ends: on a busy page the clock ticks between two of them, and those layers go round
	// a few thousandths of a second apart for good. So the first of a frame's starts names a moment a little ahead (lead) and
	// the rest of that frame's begin on it too
	o.syncIds = new Set(); o.lead = 0; o.musicAt = 0; o.group = { at: 0, asked: 0, n: 0, late: 0 };
	o.musicStart = (now, at, off, rate, dur) => {   // when a layer begins and from where: [when, from, late]
		if (at >= now + 0.003) return [at, off, false];
		const when = now + 0.003;   // (its moment gone by, or all but: a little ahead of now, from as far on as the others have got)
		let from = off + (when - at) * rate;
		if (dur > 0) from = ((from % dur) + dur) % dur;
		return [when, from, true];
	};
	o.togetherMusic = (ids, lead) => {
		for (const id of String(ids).split(',')) if (id) o.syncIds.add(id);
		const P = A.SampleNode && A.SampleNode.prototype;
		if (!P || typeof P.start !== 'function' || typeof P._pause !== 'function') return false;
		o.lead = lead;
		if (!P.__yarrTogether) {
			const start = P.start, pause = P._pause;
			P.start = function () {
				if (this.isStarted || !this._source || !o.syncIds.has(String(this.streamObjectId))) return start.call(this);
				const now = A.ctx.currentTime;
				if (!o.musicAt) {   // the first of this frame's: the moment for them all (the frame's starts done, the next ones name a new one)
					o.musicAt = now + o.lead; o.group = { at: o.musicAt, asked: now, n: 0, late: 0 };
					queueMicrotask(() => { o.musicAt = 0; });
				} else if (o.named) { o.named = false; queueMicrotask(() => { o.musicAt = 0; }); }   // (the game named it: the same, once this frame's starts are done)
				const buf = this._source.buffer;   // (one that does not loop is not gone round: begun after its end, nothing is left of it)
				const s = o.musicStart(now, o.musicAt, this.offset, this._source.playbackRate.value, buf && this._source.loop ? buf.duration : 0);
				o.group.n++; if (s[2]) o.group.late++;
				this._sourceStartTime = o.musicAt;   // (where it is counts from the moment, for one begun late too: it began further on)
				this._source.start(s[0], s[1]);
				this.isStarted = true;
			};
			P._pause = function () { pause.call(this); if (this.pauseTime < 0) this.pauseTime = 0; };   // (paused before its moment came)
			P.__yarrTogether = true;
		}
		return true;
	};
	// (1.90.0) the moment this frame's starts begin at, named by the game: its audio clock as the frame began, and the lead. Godot's
	// web runtime gets to them only once the frame is done (each start waits a turn of the page's promises), and after a long
	// frame (a room's first) "now" and the lead would be well after where the game's music counts them from: begun after it,
	// they begin as far on as they would have got (musicStart), so where the music is heard is where the game says it is. The
	// first of them lets it go once the frame's starts are done; if none comes, it goes before the next frame
	o.named = false;
	o.musicMoment = (t) => {
		if (o.musicAt === t) return true;   // (named already this frame)
		o.musicAt = t; o.named = true; o.group = { at: t, asked: t - o.lead, n: 0, late: 0 };
		setTimeout(() => { if (o.named && o.musicAt === t) { o.musicAt = 0; o.named = false; } }, 0);
		return true;
	};
	o.mixLow = (hz) => {   // the sounds' own low-pass, after the mix's compressor (1.90.0: shut in a frog's bubble)
		if (!o.ready()) return false;
		const m = A.buses[o.mix]; let f = m.__low;
		if (!f) { f = A.ctx.createBiquadFilter(); f.type = 'lowpass'; f.Q.value = 0.7; f.frequency.value = 20000; const c = m.__yarr; c.disconnect(); c.connect(f); f.connect(m._soloNode); m.__low = f; }
		f.frequency.setTargetAtTime(Math.min(hz, 20000), A.ctx.currentTime, 0.05);
		return true;
	};
	o.lowpass = (bus, hz, q) => {   // the music's bus: a low-pass, gliding to its new frequency; q its resonance (in dB, as Web Audio takes it)
		const b = A.ctx && A.buses ? A.buses[bus] : null;
		if (!b) return false;
		let f = b.__yarr;
		if (!f) { f = put(b, [A.ctx.createBiquadFilter()]); f.type = 'lowpass'; f.Q.value = 0.7; f.frequency.value = hz; }
		if (typeof q === 'number' && f.Q.value !== q) f.Q.value = q;
		f.frequency.setTargetAtTime(hz, A.ctx.currentTime, 0.05);
		return true;
	};
	return o;
})(GodotAudio);"""

## the audio's clock, in seconds: the browser's own on the web (it runs whatever the frame rate, and stands still while the
## page's audio sleeps), the wall clock elsewhere
func audio_clock() -> float:
	if _web != null: return float(_web.now())
	return Time.get_ticks_usec() / 1000000.0

## the music's loops, on the web: looped by the browser itself (see WEB_MIX), so the layers stay together; one that goes round
## from further in (an Ogg's loop_offset: stage 1's song, from its opening's end) does so there too
func music_loops(streams: Array) -> void:
	if _web == null: return
	var ids := PackedStringArray()
	for st: AudioStream in streams:
		var from := (st as AudioStreamOggVorbis).loop_offset if st is AudioStreamOggVorbis else 0.0
		ids.push_back(str(st.get_instance_id()) + ("@%s" % from if from > 0.0 else ""))
	_web.loopMusic(",".join(ids))

## the music's layers that go round together, on the web: all that are started in one frame begin at the one moment of the
## browser's audio clock, MUSIC_LEAD ahead (see WEB_MIX). Returns the lead the music has to reckon with: none anywhere else
const MUSIC_LEAD := 0.05
func music_together(streams: Array) -> float:
	if _web == null: return 0.0
	var ids := PackedStringArray()
	for st: AudioStream in streams: ids.push_back(str(st.get_instance_id()))
	return MUSIC_LEAD if _web.togetherMusic(",".join(ids), MUSIC_LEAD) else 0.0

## music the page need not hold decoded any more (1.96.0): the web's samples of these streams forgotten; how many there were.
## (Godot can make a stream a sample, not forget it: AudioServer has no such call)
func music_let_go(streams: Array) -> int:
	if _web == null: return 0
	var ids := PackedStringArray()
	for st: AudioStream in streams:
		if st != null: ids.push_back(str(st.get_instance_id()))
	return int(_web.letGo(",".join(ids)))

## the moment this frame's music layers begin at on the web (WEB_MIX's musicMoment): the audio clock the game's music read
## as the frame began, and its lead (1.90.0: stage 5-3's waltz, whose clock the room's toys keep)
func music_moment(at: float) -> void:
	if _web != null: _web.musicMoment(at)

## the music's low-pass (under the toy room's bed): Godot's filter on the bus, the browser's own on the web (where the bus
## carries none). res: its resonance, Godot's (the filter's Q; the browser's filter takes the same Q in dB); -1 the bed's as it
## has always been (0.5 here, 0.7 dB there). (Stage 1's theme had one of its own, with its resonance, until 1.51.0)
func music_lowpass(hz: float, res := -1.0) -> void:
	if absf(hz - _lp_hz) < maxf(1.0, _lp_hz * 0.01) and res == _lp_res: return
	_lp_hz = hz; _lp_res = res
	if _web != null:
		if not _web.lowpass(music_bus, hz, 0.7 if res < 0.0 else 20.0 * log(res) / log(10.0)): _lp_hz = -1.0   # (the browser's audio not up yet: again next time)
		return
	_music_lp.resonance = 0.5 if res < 0.0 else res
	_music_lp.cutoff_hz = hz; AudioServer.set_bus_effect_enabled(music_bus, 0, hz < 18000.0)

## the sounds' own low-pass (not the music's: music_lowpass), 20000 for none: Godot's filter after the mix's compressor, the
## browser's own on the web (1.90.0: inside a frog's giant bubble the room is muffled)
func sfx_lowpass(hz: float) -> void:
	if absf(hz - _mlp_hz) < maxf(1.0, _mlp_hz * 0.01): return
	_mlp_hz = hz
	if _web != null:
		if not _web.mixLow(hz): _mlp_hz = -1.0   # (the browser's audio not up yet: again next time)
		return
	if _mix_lp == null or _mix_bus < 0: return
	_mix_lp.cutoff_hz = minf(hz, 20000.0); AudioServer.set_bus_effect_enabled(_mix_bus, 1, hz < 18000.0)

## a sound's takes: name.wav and name__1..3.wav
func takes(name: String) -> Array:
	if not _streams.has(name):
		var t := []
		for k in 4:
			var path := "res://sounds/%s.wav" % (name if k == 0 else "%s__%d" % [name, k])
			if ResourceLoader.exists(path): t.push_back(load(path))
		_streams[name] = t
	return _streams[name]

## the browser game's spatial(): quieter with distance, and panned by where it is beside the camera (at most 0.8 either way)
func place(at: Vector3) -> Vector2:
	var d := at - listener; var dist := d.length()
	var k := clampf(1.6 / (1.0 + dist * 0.09), 0.04, 1.0)
	var rx := cos(listener_yaw) * d.x - sin(listener_yaw) * d.z
	return Vector2(k, clampf(rx / (dist + 2.0), -0.8, 0.8))

## a voice for a new sound: the first one free from where the last went, or (all twelve playing) the next in turn
func _free_voice() -> int:
	var n := _players.size(); var i := _next
	for j in n:
		var c := (_next + j) % n
		if not _players[c].playing: i = c; break
	_next = (i + 1) % n
	return i

## how many voices are free (1.98.0: a herd's footfalls play only while there are plenty, so they never cut a shot's sound short)
func spare() -> int:
	var n := 0
	for p in _players:
		if not p.playing: n += 1
	return n

## WebAudio's StereoPanner on one channel (equal power) as Godot's panner (left 1 - p, right 1 + p) and a level: [p, level]
static func pan_as_web(pan: float) -> Vector2:
	var x := (pan + 1.0) * 0.5; var gl := cos(x * PI * 0.5); var gr := sin(x * PI * 0.5)
	return Vector2((gr - gl) / (gr + gl), (gl + gr) * 0.5)

## 1.74.0 (the skill game-detail-bar, 3): the mix's discipline. No more than PER_FRAME of one sound start in one frame (a
## blast that fells ten makes three kills heard, not ten on top of each other: louder, phasing, every voice taken); and every
## sound but the tunes (NO_JIT) a little higher or lower each time it plays (JITTER), from a generator of its own, so that a
## repeat is never the same and the game's random numbers (the fights', the browser game's order) are not touched. What is
## left out is still drawn for as it was (its take) and logged
const PER_FRAME := 3
const JITTER := 0.03
const NO_JIT := ["clear", "reward_fanfare", "horn", "siren", "wall_siren", "alarm", "laser_siren1", "laser_siren2", "laser_siren3", "heart", "ring", "rotor", "jet_hi", "jet_lo", "saber_hum",
	"queen_shimmer", "queen_star", "queen_twirl", "queen_heal",   # (the queen bee's: in tune with her music, 1.102.0)
	"wave_tick", "wave_horn", "wave_clear", "gate_bell",   # (2-N's: in tune with stage 2's music, 1.107.0)
	"f1_siren", "f1_klaxon"]   # (최종장1's, 1.110.0)
## a family of sounds (the beginning of their names) that keep their pitch too but for a few of them, as whoever has them says:
## somebody speaking, a bed under all ((다음 버전), 최종장2's: NightRaid)
var _held := {}
func hold(family: String, but: Array) -> void: _held[family] = but
var _jit := RandomNumberGenerator.new()
var _frame_of := {}; var _frame_n := {}
func _crowded(name: String) -> bool:
	var f := Engine.get_process_frames()
	if int(_frame_of.get(name, -1)) != f: _frame_of[name] = f; _frame_n[name] = 0
	_frame_n[name] = int(_frame_n[name]) + 1
	return int(_frame_n[name]) > PER_FRAME
func _pitch(name: String) -> float:
	for k: String in _held: if name.begins_with(k) and not _held[k].has(name): return 1.0
	return 1.0 if (name.begins_with("ui_") or NO_JIT.has(name)) else _jit.randf_range(1.0 - JITTER, 1.0 + JITTER)

## own: a sound that came with 1.74.0 where none played before (the screens' ui_* always; low health's heartbeat did, until
## the owner had it taken out in 1.78.1): its take drawn from the sounds' own generator, nothing from the game's,
## so that adding it left the fights' random numbers as they were (the skill's 11: cosmetic randomness apart). Every other
## sound draws its take from the game's, as it always has
func play(name: String, gain := 1.0, at = null, own := false) -> void:
	if keep_log: played.push_back(name)
	last_take = 0; last_pitch = 1.0
	var t := takes(name)
	if t.is_empty() or volume <= 0.0: return
	own = own or name.begins_with("ui_")
	if _crowded(name):   # (its take still drawn, as before: the random numbers after it the same)
		if own: return
		randi()
		if name.begins_with("toy_"): randf()
		return
	var i := _free_voice(); var p := _players[i]
	last_take = (_jit.randi() if own else randi()) % t.size(); p.stream = t[last_take]
	if name.begins_with("toy_"):   # stage 5's own sounds: as they always were (stored at half level as the rest: tools/make_sounds.py)
		if at != null: gain *= clampf(1.6 / (1.0 + (at as Vector3).distance_to(listener) * 0.09), 0.04, 1.0)
		last_pitch = randf_range(0.96, 1.04)
		p.bus = "Master"; p.volume_db = linear_to_db(maxf(0.0001, gain * volume * sfx / SCALE)); p.pitch_scale = last_pitch; p.play(); return
	var level := gain * volume * sfx / SCALE; var pn := 0.0; var kp := place(at) if at != null else Vector2(1.0, 0.0)
	# a sound with a place goes through the panner (a sound without one reaches both ears whole, as there)
	if _web != null and _web.pan(_voice_bus[i], kp.y, at != null): level *= kp.x   # (the browser's own panner, on the web)
	elif at != null: var w := pan_as_web(kp.y); level *= kp.x * w.y; pn = w.x
	_panners[i].pan = pn; p.bus = "Voice%d" % i
	last_pitch = _pitch(name); p.volume_db = linear_to_db(maxf(0.0001, level)); p.pitch_scale = last_pitch; p.play()

## a family of sounds stopped at once, whichever of them are still heard (1.102.0: the film of the giant, left in the middle of a blow)
func hush(family: String) -> void:
	for p in _players: if p.playing and p.stream != null and p.stream.resource_path.get_file().begins_with(family): p.stop()
	for h in _hums: if h.name.begins_with(family): h.want = 0.0
## a sound that you make yourself, your feet and your guns: heard as ever (play), but for 바람걸음, while which there is none of it
## ("발,총기 소리0이 됨", 1.107.0: WindWalk sets quiet). Nothing is played then, nor drawn from any random numbers
var quiet := false
func mine(name: String, gain := 1.0) -> void:
	if quiet: last_take = 0; last_pitch = 1.0; return
	play(name, gain)

## one of stage 5's sounds at a pitch the caller picks, its first take: nothing is drawn from the game's random numbers
## (the breakages' sounds: ToyBreak, which keeps the fights as they were)
func toy(name: String, gain := 1.0, at = null, pitch := 1.0) -> void:
	if keep_log: played.push_back(name)
	var t := takes(name)
	if t.is_empty() or volume <= 0.0: return
	if _crowded(name): return
	var p := _players[_free_voice()]; p.stream = t[0]
	if at != null: gain *= clampf(1.6 / (1.0 + (at as Vector3).distance_to(listener) * 0.09), 0.04, 1.0)
	p.bus = "Master"; p.volume_db = linear_to_db(maxf(0.0001, gain * volume * sfx / SCALE)); p.pitch_scale = pitch; p.play()

## a sound that keeps going (the helicopter's rotor, the jetpack): started at a level (and a pitch), held there while it is called
## again, stopped at 0
var _loops := {}
func loop(name: String, gain: float, pitch := 1.0) -> void:
	var p: AudioStreamPlayer = _loops.get(name)
	if gain <= 0.0 or volume <= 0.0 or sfx <= 0.0:
		if p != null and p.playing: p.stop()
		return
	if p == null:
		var path := "res://sounds/%s.wav" % name
		if not ResourceLoader.exists(path): return
		var w := (load(path) as AudioStreamWAV).duplicate() as AudioStreamWAV
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD; w.loop_begin = 0; w.loop_end = roundi(w.get_length() * w.mix_rate)   # all of it (in frames, whatever it is stored as: QOA here)
		p = AudioStreamPlayer.new(); p.stream = w; p.bus = "Mix"; add_child(p); _loops[name] = p
	p.volume_db = linear_to_db(maxf(0.0001, gain * volume * sfx / SCALE)); p.pitch_scale = clampf(pitch, 0.25, 4.0)   # (its pitch: a spinning top's whine rising with its spin, 1.90.0)
	if not p.playing:
		if _web != null: _web.ready()   # (through the browser game's compressor on the web too, even before any other sound)
		p.play()
		if keep_log: played.push_back(name)

## (1.100.0) what hums as it flies (stage 4's drones: Robots asks for the nearest of them, DroneArt.Rig.voice): HUM voices of their
## own, so that the twelve of play are never taken, each with a bus and a panner after all the rest (made as the stage begins:
## hum_ready). A voice keeps going round at a level, a pitch and a place for as long as it is asked for each frame, and is gone in
## a tenth of a second once it is not: a pause, the fight's end or a drone's needs nothing to stop it
const HUM := 4
class Hum:
	var p: AudioStreamPlayer; var pan: AudioEffectPanner; var bus := -1; var name := ""; var k := 0.0; var want := 0.0; var out := 1.0; var frame := -9
var _hums: Array[Hum] = []
var _rounds := {}   # a loop's takes, going round
func hum_ready() -> void:
	if not _hums.is_empty(): return
	var b := AudioServer.bus_count; AudioServer.bus_count = b + HUM   # (all at once, after the last: see _ready)
	for i in HUM:
		var h := Hum.new(); h.bus = b + i; AudioServer.set_bus_name(h.bus, "Hum%d" % i); AudioServer.set_bus_send(h.bus, "Mix"); h.pan = AudioEffectPanner.new(); AudioServer.add_bus_effect(h.bus, h.pan)
		h.p = AudioStreamPlayer.new(); h.p.bus = "Hum%d" % i; add_child(h.p); _hums.push_back(h)
## loops that a fight will want, made ready before it (1.110.0): read in, and on the web made the browser's own (the first of
## each would hold the picture up as it came)
func rounds_ready(names: Array) -> void:
	hum_ready()
	for n: String in names:
		for s: AudioStream in _round(n):
			if OS.has_feature("web") and not AudioServer.is_stream_registered_as_sample(s): AudioServer.register_stream_as_sample(s)
func _round(name: String) -> Array:
	if not _rounds.has(name):
		_rounds[name] = takes(name).map(func(s: AudioStreamWAV) -> AudioStreamWAV: var w := s.duplicate() as AudioStreamWAV; w.loop_mode = AudioStreamWAV.LOOP_FORWARD; w.loop_begin = 0; w.loop_end = roundi(w.get_length() * w.mix_rate) - 1; return w)   # (less one: the engine plays the sample at loop_end too, in place of the first, and past the end of a packed file that is one from elsewhere in it: a tick each time round)
		music_loops(_rounds[name])   # (the browser goes round them itself, without a gap)
	return _rounds[name]
## voice i: name at this level (gain: with how far off it is already in it), from there, at this pitch
func hum(i: int, name: String, gain: float, at: Vector3, pitch := 1.0) -> void:
	hum_ready(); var h := _hums[i]; h.frame = Engine.get_process_frames(); h.want = gain if volume > 0.0 and sfx > 0.0 else 0.0
	if h.want <= 0.0 and not h.p.playing: return
	if h.name != name or not h.p.playing:
		var t := _round(name)
		if t.is_empty(): return
		if not h.p.playing: h.k = 0.0
		h.name = name; h.p.stream = t[i % t.size()]; h.p.volume_db = -80.0 if h.k <= 0.0 else h.p.volume_db
		if _web != null: _web.ready()
		h.p.play(h.p.stream.get_length() * fmod(0.37 * i, 1.0))   # (each from a place of its own in the loop: two of them are never one, louder)
		if keep_log: played.push_back(name)
	var pn := place(at).y
	if _web != null and _web.pan(h.bus, pn, true): h.out = 1.0
	else: var w := pan_as_web(pn); h.pan.pan = w.x; h.out = w.y
	h.p.pitch_scale = clampf(pitch, 0.25, 4.0)
func _process(dt: float) -> void:
	for h in _hums:
		if not h.p.playing: continue
		var w := h.want if Engine.get_process_frames() - h.frame <= 2 else 0.0; h.k += (w - h.k) * (1.0 - exp(-dt / 0.045))
		if w <= 0.0 and h.k < 0.002: h.p.stop(); h.k = 0.0
		else: h.p.volume_db = linear_to_db(maxf(0.0001, h.k * h.out * volume * sfx / SCALE))

## the jetpack (the browser game's jet: band-passed noise, louder and brighter with thrust: 0.8 as it lights, 0.45 hovering,
## 0.85 climbing, 0 off), made of its two takes at those levels and eased as there (a tenth of a second). Between 0.45 and 0.65
## (only 4-3's flight without gravity asks for those, 1.57.0) the one take fades into the other, never louder than either
var _jet := Vector2.ZERO
func jet(level: float, dt := 0.0) -> void:
	var want := Vector2.ZERO
	if level >= 0.65: want = Vector2(0.0, level / 0.85)
	elif level > 0.45: var u := (level - 0.45) / 0.2; want = Vector2(1.0 - u, u * 0.65 / 0.85)
	elif level > 0.0: want = Vector2(level / 0.45, 0.0)
	_jet = want if (level <= 0.0 or dt <= 0.0) else _jet + (want - _jet) * (1.0 - exp(-dt / 0.08))
	loop("jet_lo", _jet.x); loop("jet_hi", _jet.y)

## the game in the background (Main._notification: another window in front, the phone app sent home): every sound and the
## music silent (the master bus muted) until it is back, as the skill asks (1.74.0). The web's hidden tab is the browser's own
## to tell: WEB_AWAY suspends the audio there and wakes it as the tab comes back (iOS's Safari needs the waking too)
var is_away := false
func away(on: bool) -> void:
	is_away = on; AudioServer.set_bus_mute(0, on and not OS.has_feature("movie"))   # (a film being written keeps its sound when another window is clicked: 1.117.0)
const WEB_AWAY := """(function () {
	if (typeof GodotAudio === 'undefined' || window.__yarrAway) return;
	window.__yarrAway = true;
	document.addEventListener('visibilitychange', function () {
		try { const c = GodotAudio.ctx; if (!c) return; if (document.hidden) c.suspend(); else c.resume(); } catch (e) {}
	});
})();"""

## a short buzz of the phone, where the browser game has one (only with the touch controls; nothing elsewhere)
var touch := false
var pad := -1   # the game pad in use (Main._pad_turn): it rumbles where the phone buzzes, 1.71.0
func buzz(ms: int) -> void:
	if touch: Input.vibrate_handheld(ms)
	if pad >= 0:   # (the skill's "rumble on big events")
		var r := Pad.rumble(ms); Input.start_joy_vibration(pad, r.x, r.y, ms / 1000.0 + 0.05)
