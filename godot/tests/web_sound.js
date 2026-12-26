// The web build's sound mix (run after tools/build_godot.sh): node godot/tests/web_sound.js
// Godot's web build plays sounds as samples of the browser's own Web Audio, and its buses carry no effects there, so the
// game puts the browser game's own nodes into the mix (scripts/snd.gd, WEB_MIX). This plays sounds in the built game and
// listens to both ears at Godot's master output: a sound on the right is heard on the right as the browser game's
// StereoPanner pans it, a sound without a place is heard alike in both, and the master compressor is the browser game's.
// Then the music (scripts/music.gd): stage 1's theme (an ordinary song since 1.51.0: one sample looped by the browser from its
// opening's end, the music's filter open, neither a blast nor your health moving it); stage 2's (1.94.0: the night's set and the
// horde's, each begun at the one moment and looped by the browser, the one giving way to the other on its beat, one wind through both);
// stage 3's (1.96.0: one song in four files, its other bars reached on a second deck of the same four, on the beat; each file's data held
// once, one stage's music at a time);
// stage 5's (its bus, its layers looped by
// the browser itself and started together, the overtime's set taking over, the low-pass under the bed, the tape's sag after a
// blast); stage 5-3's waltz (1.90.0, 5-4's till the yard went in 1.92.0: its six layers begun together and looped by the browser, heard where the room's clock
// says; paused, kept going at 0.4 rather than held, and why); stage 4's drones (1.100.0: the hum of the nearest four, each
// its own loop gone round by the browser, on a bus and a panner of its own); and last stage 4-2's queen bee (1.102.0: her two ways' own songs, begun
// as she begins them, gone as the game is paused and going on from where she is). The sounds' own checks are made in stage 1 with its
// theme off ('music off').
const { chromium } = require('playwright');
const http = require('http'), fs = require('fs'), path = require('path');
const DIR = path.resolve(__dirname, '..', '..', 'build', 'godot-web');
const TYPES = { '.html': 'text/html', '.js': 'text/javascript', '.wasm': 'application/wasm', '.pck': 'application/octet-stream', '.png': 'image/png', '.svg': 'image/svg+xml' };
let fails = 0, told = 0;
const { Ledger } = require('./ledger.js');
const ledger = new Ledger('web_sound');   // the ledger of test runs (tests/ledger.js): each check told
// The final test's (since 1.108.0, when its first checks had run 50 times and never failed: tests/final/README.md): node godot/tests/web_sound.js --final
// tells the final checks and not the everyday ones; an everyday run leaves them out but does their work all the same, so every other check hears what it always heard
const FINAL = process.argv.includes('--final');
const tell = (name, ok, info) => { console.log((ok ? 'ok   ' : 'FAIL ') + name + (info !== undefined ? ' ' + JSON.stringify(info) : '')); told++; if (!ok) fails++; ledger.note(name, ok); };
const check = (name, ok, info) => { if (!FINAL) tell(name, ok, info); };
const final_check = (name, ok, info) => { if (FINAL) tell(name, ok, info); };

(async () => {
  if (!fs.existsSync(path.join(DIR, 'index.pck'))) { console.log('FAIL no web build in build/godot-web (run tools/build_godot.sh)'); process.exit(1); }
  const server = http.createServer((q, r) => {
    const f = path.join(DIR, decodeURIComponent(q.url.split('?')[0]).replace(/^\/+/, '') || 'index.html');
    if (!f.startsWith(DIR) || !fs.existsSync(f) || fs.statSync(f).isDirectory()) { r.writeHead(404); r.end(); return; }
    r.writeHead(200, { 'Content-Type': TYPES[path.extname(f)] || 'application/octet-stream' }); fs.createReadStream(f).pipe(r);
  });
  await new Promise((ok) => server.listen(0, '127.0.0.1', ok));
  const b = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist', '--autoplay-policy=no-user-gesture-required'] });
  const p = await (await b.newContext({ viewport: { width: 1280, height: 720 } })).newPage(); const errs = [];
  p.on('console', (m) => { if (m.type() === 'error') errs.push(m.text().slice(0, 300)); }); p.on('pageerror', (e) => errs.push('' + e));
  // the page as a player opens it: ready, and no door for the tests on it (1.76.1, the review's B-1: window.__yarr set developer
  // mode and 무적 without the password, the money and the progress, from anyone's console)
  await p.goto(`http://127.0.0.1:${server.address().port}/index.html`);
  await p.waitForFunction(() => window.__godotReady, null, { timeout: 240000 });
  const shut = await p.evaluate(() => [typeof window.__yarr, typeof window.__yarrCall, !document.getElementById('st')]);
  check('the page as a player opens it has no door for the tests (window.__yarr): only one opened with ?qa=1 does; its loading words gone as it is ready', JSON.stringify(shut) === JSON.stringify(['undefined', 'undefined', true]), shut);
  await p.goto(`http://127.0.0.1:${server.address().port}/index.html?qa=1`);   // (?qa=1: the page's door for tests, window.__yarr, is only there)
  await p.waitForFunction(() => window.__godotReady, null, { timeout: 240000 });
  const y = (c) => p.evaluate((c) => window.__yarr(c), c);
  // waiting is for a state the page or the game reports, not for a set time: until(what, test) polls it (a FAIL if it never comes)
  const until = async (what, test, ms = 30000) => {
    const t0 = Date.now();
    for (;;) { if (await test()) return true; if (Date.now() - t0 > ms) { check('waited for ' + what, false, { ms }); return false; } await p.waitForTimeout(100); }
  };
  // the page's errors, looked at after each part (and only the new ones: one error is told once, where it came)
  let seen = 0; const noErrors = (where) => { const fresh = errs.slice(seen); seen = errs.length; check('no page errors ' + where, fresh.length === 0, fresh.slice(0, 4)); };
  const playing = () => p.evaluate(() => window.__yarrSnd.A.sampleNodes.size);
  await p.mouse.click(640, 360);   // (a click wakes the page's audio, as a player's would)
  await until('the page\'s audio to wake on the click', () => p.evaluate(() => { const S = window.__yarrSnd; return !!(S && S.A && S.A.ctx && S.A.ctx.state === 'running'); }));
  await y('start 1'); await until('stage 1 to be under way', async () => (await y('state')).state === 'playing');
  await y('music off'); await until('stage 1\'s theme to be off (the sounds are listened to alone)', async () => (await playing()) === 0, 20000);
  const first = await y('sound coin'); await until('the coin to be heard to its end', async () => (await playing()) === 0);
  final_check('the web build plays sounds as samples, with the browser game\'s own nodes in its mix', first.web_mix === true && first.playback === 1, first);
  noErrors('starting a stage and playing a sound');
  await y('hold 1');   // (the game's clock stands still: nothing else makes a sound)
  // both ears at Godot's master output (after the voices' panners and the mix's compressor), summed on the audio thread
  await p.evaluate(async () => {
    const A = window.__yarrSnd.A, ctx = A.ctx;
    const code = 'class Ears extends AudioWorkletProcessor { constructor() { super(); this.e = [0, 0]; this.port.onmessage = () => { this.port.postMessage(this.e); this.e = [0, 0]; }; } ' +
      'process(ins) { const x = ins[0]; for (let k = 0; k < 2 && k < x.length; k++) for (const v of x[k]) this.e[k] += v * v; return true; } } registerProcessor("yarr-ears", Ears);';
    await ctx.audioWorklet.addModule(URL.createObjectURL(new Blob([code], { type: 'text/javascript' })));
    const n = new AudioWorkletNode(ctx, 'yarr-ears', { channelCount: 2, channelCountMode: 'explicit' }), hush = ctx.createGain(); hush.gain.value = 0;
    A.buses[0].getOutputNode().connect(n); n.connect(hush); hush.connect(ctx.destination);
    window.__ears = () => new Promise((ok) => { n.port.onmessage = (m) => ok(m.data); n.port.postMessage('get'); });
    window.__started = 0; const make = A.SampleNode.create;   // (counting the sounds Godot starts)
    A.SampleNode.create = function (...args) { window.__started++; return make.apply(this, args); };
  });
  const idle = async () => { for (let t = 0; t < 100 && (await playing()) > 0; t++) await p.waitForTimeout(100); };
  const hear = async (cmd) => {   // the energy reaching each ear from that one sound: from before it starts (on the game's next frame) to after it ends
    await idle(); const n0 = await p.evaluate(() => window.__started); await p.evaluate(() => window.__ears()); const out = await y(cmd);
    for (let t = 0; t < 150 && (await p.evaluate(() => window.__started)) === n0; t++) await p.waitForTimeout(100);
    await idle(); await p.waitForTimeout(300);
    const [left, right] = await p.evaluate(() => window.__ears()); return { out, left, right };
  };
  const routes = await p.evaluate(() => { const S = window.__yarrSnd, A = S.A; return { mix: S.mix, to: A.buses.map((b) => A.buses.indexOf(b._send)) }; });
  final_check('the web build\'s buses in Godot\'s order, each sending where Godot sends it (Master out, Mix to Master, the twelve voices to Mix, the music to Master)',
    routes.to.length === routes.mix + 14 && routes.to[0] === -1 && routes.to[routes.mix] === 0 && routes.to.slice(routes.mix + 1, routes.mix + 13).every((t) => t === routes.mix) && routes.to[routes.mix + 13] === 0, routes);
  const right = await hear('sound spawn 6 0'), left = await hear('sound spawn -6 0'), mid = await hear('sound coin');
  await idle(); await p.evaluate(() => window.__ears()); await p.waitForTimeout(1500); const [qL, qR] = await p.evaluate(() => window.__ears());
  const want = Math.pow(Math.tan(((0.75 + 1) / 2) * Math.PI / 2), 2);   // the browser game's pan at 6 m to the side: 6 / (6 + 2) = 0.75
  final_check('a sound 6 m to the right is heard on the right as the browser game pans it (equal power, pan 0.75)',
    right.right > 0 && Math.abs(right.right / right.left / want - 1) < 0.2 && Math.abs(right.out.pan - 0.75) < 1e-4, { ratio: right.right / right.left, want, pan: right.out.pan });
  final_check('and one 6 m to the left on the left', left.left > 0 && Math.abs(left.left / left.right / want - 1) < 0.2, { ratio: left.left / left.right, left: left.left, right: left.right, pan: left.out.pan });
  final_check('a sound without a place is heard alike in both ears', mid.left > 0 && Math.abs(mid.left / mid.right - 1) < 0.01, { ratio: mid.left / mid.right, left: mid.left, right: mid.right });
  final_check('and after them nothing: the mix does not feed round on itself', qL + qR < 1e-3, { left: qL, right: qR });
  // a sound that keeps going: the whole of it loops, and a new level while it plays reaches it (the jetpack eases between two)
  const loudness = async () => { await p.evaluate(() => window.__ears()); await p.waitForTimeout(1500); const [l, r] = await p.evaluate(() => window.__ears()); return l + r; };
  const n0 = await p.evaluate(() => window.__started); await y('loop rotor 0.6');
  for (let t = 0; t < 150 && (await p.evaluate(() => window.__started)) === n0; t++) await p.waitForTimeout(100);
  await p.waitForTimeout(500); const loud = await loudness(); await y('loop rotor 0.15'); await p.waitForTimeout(800); const soft = await loudness();
  const looped = await p.evaluate(() => { const A = window.__yarrSnd.A; for (const s of A.samples.values()) if (s.loopMode !== 'disabled' && Math.abs(s._audioBuffer.length / s.sampleRate - 6) < 0.05) return { mode: s.loopMode, begin: s.loopBegin, end: s.loopEnd, frames: s._audioBuffer.length, rate: s.sampleRate }; return null; });   // (the rotor's: stage 1's music, looping too, is in the list as well)
  await y('loop rotor 0'); await p.waitForTimeout(1200); const after = await loudness();
  final_check('a loop (the rotor) goes round all its 6 s, a lower level while it plays reaches it, and it stops',
    looped !== null && looped.mode === 'forward' && looped.begin === 0 && Math.abs(looped.end / looped.rate - 6) < 0.01 && loud > 0 && loud / soft > 6 && after < 1e-3, { looped, loud, soft, after });
  const mix = await p.evaluate(() => {
    const S = window.__yarrSnd, c = S.A.buses[S.mix].__yarr;
    return c instanceof DynamicsCompressorNode ? { threshold: c.threshold.value, ratio: c.ratio.value, knee: c.knee.value, attack: c.attack.value, release: c.release.value } : null;
  });
  final_check('the browser game\'s master compressor on the mix (threshold -14 dB, ratio 6, Web Audio\'s knee, attack and release)',
    mix !== null && mix.threshold === -14 && mix.ratio === 6 && mix.knee === 30 && Math.abs(mix.attack - 0.003) < 1e-6 && mix.release === 0.25, mix);
  noErrors('panning, looping and the compressor');
  // the music: stage 1's theme, then stage 5's
  await y('hold 0');
  const music = () => p.evaluate(() => { const S = window.__yarrSnd, A = S.A, out = []; for (const n of A.sampleNodes.values()) { if (!S.musicIds.has(String(n.streamObjectId))) continue;
    out.push({ dur: +n.getSample()._audioBuffer.duration.toFixed(2), loop: n._source.loop, at: n._sourceStartTime, rate: n._source.playbackRate.value, bus: [...n._sampleNodeBuses.keys()].map((b) => A.buses.indexOf(b)) }); } return out; });
  const mbus = routes.mix + 13;
  // stage 1's theme (an ordinary song since 1.51.0, the owner's): one sample, looped by the browser itself from its opening's end
  // (30 s) to its end, on the music's bus; nothing of the fight moves it (no filter coming down with your health, no ducking)
  await y('music on');
  const song = () => p.evaluate(() => { const S = window.__yarrSnd, A = S.A, out = []; for (const n of A.sampleNodes.values()) { if (!S.musicIds.has(String(n.streamObjectId))) continue;
    const s = n._source; out.push({ dur: +s.buffer.duration.toFixed(2), loop: s.loop, from: s.loopStart, to: +s.loopEnd.toFixed(2), bus: [...n._sampleNodeBuses.keys()].map((b) => A.buses.indexOf(b)) }); } return out; });
  await until('stage 1\'s theme', async () => (await song()).some((n) => Math.abs(n.dur - 102) < 0.02), 20000);
  const yd = await song(); const yLoud = await loudness(); const y0 = await y('music');
  final_check('stage 1\'s theme: one song (102 s) on the music\'s bus, looped by the browser itself from its opening\'s end (30 s) to its end, and nothing else of the music on',
    yd.length === 1 && yd[0].loop && Math.abs(yd[0].from - 30) < 1e-6 && Math.abs(yd[0].to - yd[0].dur) < 0.01 && yd[0].bus[0] === mbus && yLoud > 0 && y0.what === 'yard' && y0.playing.join() === 'y_song', { yd, yLoud, playing: y0.playing });
  const yf = () => p.evaluate((b) => { const f = window.__yarrSnd.A.buses[b].__yarr; return f instanceof BiquadFilterNode ? { type: f.type, q: f.Q.value, hz: f.frequency.value } : null; }, mbus);
  await until('the music\'s filter to be up', async () => (await yf()) !== null, 10000); const yq = await yf();
  final_check('the music\'s low-pass under it: open (20 kHz), with the filter\'s usual resonance (0.7 dB): the theme has none of its own now',
    yq !== null && yq.type === 'lowpass' && Math.abs(yq.q - 0.7) < 1e-3 && yq.hz > 19000, yq);
  const now = () => p.evaluate(() => window.__yarrSnd.now());
  const yb = await y('music blast'); let t1 = await now(); await until('half a second of the song after a blast', async () => (await now()) - t1 > 0.5, 10000); const yb2 = await y('music');
  final_check('a blast right by you: the song goes on as it was (nothing ducks it)', yb.what === 'yard' && Math.abs(yb.y_db - y0.y_db) < 0.01 && Math.abs(yb2.y_db - y0.y_db) < 0.01, { before: y0.y_db, blast: yb.y_db, after: yb2.y_db });
  await y('hurt 800'); t1 = await now(); await until('a second and a half of the song at 20% of your health', async () => (await now()) - t1 > 1.5, 10000);
  const yh = await y('music'); const yq2 = await yf();
  final_check('your health at 20%: the music\'s filter stays open and the song as loud as before', yq2 !== null && yq2.hz > 19000 && Math.abs(yh.y_db - y0.y_db) < 0.01 && yh.playing.includes('y_song'), { yq2, y_db: yh.y_db });
  noErrors('in stage 1\'s theme');
  await y('menu'); await until('the theme to stop at the menu', async () => (await music()).length === 0, 20000);
  // stage 2's music (1.94.0, the owner's guide), "the night they knock": the night's set (88 beats a minute) and the wind; bitten, the
  // horde's (124). Every sample by its player's name, each of its sources marked once
  const sources = (ids, pre) => p.evaluate(([ids, pre]) => {
    const A = window.__yarrSnd.A, name = new Map(Object.entries(ids).map(([k, v]) => [v, k])), out = [];
    for (const n of A.sampleNodes.values()) {
      const k = name.get(String(n.streamObjectId)), s = n._source;
      if (!k || !k.startsWith(pre) || !s) continue;
      if (!s.__yid) { window.__yids = (window.__yids || 0) + 1; s.__yid = window.__yids; }
      out.push({ k, dur: s.buffer ? s.buffer.duration : 0, loop: s.loop, from: s.loopStart, to: s.loopEnd, at: n._sourceStartTime, off: n.offset, rate: s.playbackRate.value,
        paused: n.isPaused, src: s.__yid, st: s.__yst || null, bus: [...n._sampleNodeBuses.keys()].map((b) => A.buses.indexOf(b)) });
    }
    return out.sort((a, b) => (a.k < b.k ? -1 : 1));
  }, [ids, pre]);
  const mod = (x, m) => ((x % m) + m) % m, toLine = (x, m) => Math.min(mod(x, m), m - mod(x, m));
  const placed = (n, c) => mod(n.off + (c - n.at) * n.rate, n.dur);   // (where a sample is heard at the audio clock's c)
  const gone = (ws, s) => ws.map((n) => { const d = mod(placed(n, s.clock) - s.z_time, n.dur); return +(d > n.dur / 2 ? d - n.dur : d).toFixed(4); });   // (from where the music reckons it, in seconds)
  const keys = (ws) => ws.map((n) => n.k).join(), ofSet = (ws, pre) => ws.filter((n) => n.k.startsWith(pre) && n.k !== 'z_cabin' && n.k !== 'z_screech');
  const nZ = 64 * 60 / 88, nH = 64 * 60 / 124; let g0 = null;
  const moment = () => p.evaluate(() => { const g = window.__yarrSnd.group; return { at: g.at, asked: g.asked, n: g.n, late: g.late }; });
  await y('dev 1 0'); await y('brief 2');
  let ready = []; await until('stage 2\'s eight samples to be ready in its briefing', async () => {
    ready = await p.evaluate(() => [...window.__yarrSnd.A.samples.values()].map((s) => +(s._audioBuffer ? s._audioBuffer.duration : 0).toFixed(2)));
    return ready.filter((d) => d === 43.64).length === 3 && ready.filter((d) => d === 30.97).length === 4 && ready.filter((d) => d === 3.9).length === 1; }, 60000);
  check('stage 2\'s briefing makes its music ready, nothing of it heard yet: the night\'s two, the wind, the horde\'s four and the metal\'s screech', ready.includes(3.9) && (await y('music')).z_on === false, ready);
  await y('start 2'); await y('hold 1');   // (the game\'s clock stands still: nobody comes of themselves)
  await until('stage 2\'s night to be up', async () => { const m = await y('music'); return m.z_on && m.z_fade === 1; }, 20000);
  let zs = await y('music'); let zw = await sources(zs.l_ids, 'z'); g0 = await moment(); const zLoud = await loudness(); const e0 = gone(zw, zs);
  check('stage 2 (1.94.0, the owner\'s guide): the night: its drone, its heartbeat and the wind begin at the one moment (0.05 s ahead on the browser\'s audio clock) and go round all their 16 bars at 88 by the browser itself, on the music\'s bus; heard where the music reckons they are (within 5 ms)',
    keys(zw) === 'z_cabin,z_drone,z_pulse' && zw.every((n) => n.loop && n.from === 0 && n.to === 0 && Math.abs(n.dur - nZ) < 1e-3 && n.bus[0] === mbus && n.at === g0.at && !n.paused) && g0.n === 3 && Math.abs(g0.at - g0.asked - 0.05) < 1e-9
    && e0.every((e) => Math.abs(e) < 0.005) && zs.z_set === 'z' && zs.z_state === 'idle' && zLoud > 0, { keys: keys(zw), at: zw.map((n) => n.at), g0, apart: e0, state: zs.z_state, zLoud });
  const wind = zw.find((n) => n.k === 'z_cabin'), night = zw.find((n) => n.k === 'z_drone');
  await y('bite'); await until('the horde\'s set', async () => { zs = await y('music'); return zs.z_set === 'zh'; }, 10000);
  let zq = await sources(zs.l_ids, 'z'); const horde = ofSet(zq, 'zh_'), g4 = await moment(), e2 = gone(horde, zs);
  // the clock's time at which the horde's set was at its first bar, and where the night's was then
  const h0 = horde.length ? horde[0].at + mod(-horde[0].off, nH) : 0, onBeat = night ? toLine(placed(night, h0), 60 / 88) : 9;
  let scream = null; await until('the screech', async () => { scream = (await sources(zs.l_ids, 'z_screech'))[0] || null; return scream !== null; }, 5000);
  check('stage 2: bitten: the horde\'s four begin at one moment of their own, silent, as far on as brings them to their first bar on the night\'s next beat (within 5 ms on the browser\'s clock), each going round its 16 bars at 124; with it the metal\'s screech, once',
    keys(horde) === 'zh_drone,zh_perc,zh_pulse,zh_strings' && horde.every((n) => n.loop && Math.abs(n.dur - nH) < 1e-3 && n.bus[0] === mbus && n.at === g4.at && n.off === horde[0].off) && g4.n === 4 && g4.at > g0.at && onBeat < 0.005 && e2.every((e) => Math.abs(e) < 0.005)
    && zs.z_state === 'breach' && scream !== null && !scream.loop && Math.abs(scream.dur - 3.9) < 0.01, { keys: keys(horde), at: horde.map((n) => n.at), off: horde.map((n) => n.off), g4, onBeat, apart: e2, state: zs.z_state, scream });
  await until('the night\'s two to stop', async () => { zq = await sources(zs.l_ids, 'z'); return ofSet(zq, 'z_').length === 0; }, 5000);
  const wind2 = zq.find((n) => n.k === 'z_cabin');
  await y('pause'); await p.waitForTimeout(1200); const zp = await y('music'), zpw = await sources(zp.l_ids, 'z'), e3 = gone(ofSet(zpw, 'zh_'), zp); await y('resume');
  check('stage 2: the night\'s two stopped, the wind the same source as before; paused, the horde\'s four and the wind go on as they were (the same sources, still where the music reckons they are)',
    wind && wind2 && wind2.src === wind.src && keys(ofSet(zpw, 'zh_')) === keys(horde) && ofSet(zpw, 'zh_').every((n, i) => n.src === horde[i].src && !n.paused) && zpw.some((n) => n.src === wind.src) && e3.every((e) => Math.abs(e) < 0.005) && zp.z_set === 'zh', { wind, wind2, apart: e3, set: zp.z_set });
  await y('dev 1 1'); await y('sim 5.5'); await y('killall');   // (무적: the bite, run out, leaves nothing; and nobody after you)
  await until('the night\'s set again', async () => { zs = await y('music'); return zs.z_set === 'z'; }, 20000);
  zq = await sources(zs.l_ids, 'z'); const back = ofSet(zq, 'z_'), g5 = await moment(), e4 = gone(back, zs), four = 16 * 60 / 88;
  // the clock's time at which the night's set came to its four bars, and where the horde's was then
  const n1 = back.length ? back[0].at + (Math.ceil(back[0].off / four - 1e-6) * four - back[0].off) : 0, onBar = horde.length ? toLine(placed(horde[0], n1), 8 * 60 / 124) : 9;
  check('stage 2: the fight over: the night\'s two begin at one moment of their own and are heard from the horde\'s even bar line (within 5 ms on the browser\'s clock), not from their first bar again but the next four; still the one wind',
    keys(back) === 'z_drone,z_pulse' && back.every((n) => n.at === g5.at) && g5.n === 2 && g5.at > g4.at && onBar < 0.005 && e4.every((e) => Math.abs(e) < 0.005) && zs.z_time > four - 0.5 && zq.some((n) => n.src === wind.src), { keys: keys(back), g5, onBar, apart: e4, z_time: zs.z_time });
  await until('the horde\'s four to stop', async () => ofSet(await sources(zs.l_ids, 'z'), 'zh_').length === 0, 5000);
  noErrors('in stage 2\'s music'); await y('hold 0');
  await y('menu'); await until('stage 2\'s music to stop at the menu', async () => (await music()).length === 0, 20000);
  check('back at the menu from stage 2: none of its music', (await music()).length === 0, await music());
  // stage 3's music (1.96.0, the owner's guide), "the savanna's reluctant tamer": one song in four files (24 bars at 122 beats a minute).
  // To go to other bars of it the same four are begun there on a second deck. decksTo: what the game plays till cond holds, a deck at a time,
  // from the one last heard in the look before (last: where the page's frames are long, as here since the rhinos of 1.98.0, that one can have
  // stopped before the first look)
  const LS = 96 * 60 / 122, beat = LS / 96; let ss = null, last = null;
  const song3 = async () => (await sources(ss.l_ids, 's_')).filter((n) => n.k !== 's_call');
  const goneS = (ws) => ws.map((n) => { const d = mod(placed(n, ss.clock) - ss.s_time, n.dur); return +(d > n.dur / 2 ? d - n.dur : d).toFixed(4); });
  const decksTo = async (what, cond, ms = 30000) => {
    const decks = last ? [last] : [], calls = [];
    await until(what, async () => {
      ss = await y('music'); const all = await sources(ss.l_ids, 's_');
      for (const n of all) if (n.k === 's_call' && !calls.some((c) => c.src === n.src)) calls.push(n);
      for (const n of all) if (n.k !== 's_call') { let d = decks.find((q) => q.at === n.at); if (!d) decks.push(d = { at: n.at, ws: [] }); if (!d.ws.some((w) => w.src === n.src)) d.ws.push(n); }
      return cond(ss) && ss.s_decks.filter(Boolean).length === 1;
    }, ms);
    decks.sort((a, b) => a.at - b.at); last = decks.at(-1); return { decks, calls };
  };
  // the audio clock's time at which a deck comes to a bar's line (0-based), and how far the deck before it was from a line of its own (every
  // `beats`) at that moment: 0, the song goes on in step
  const lineOf = (d, bar) => d.ws[0].at + mod(bar * 4 * beat - d.ws[0].off, LS), offLine = (a, b, bar, beats) => toLine(placed(a.ws[0], lineOf(b, bar)), beats * beat);
  const whole = (d) => d.ws.length === 4 && d.ws.map((n) => n.k).sort().join() === 's_band,s_choir,s_flute,s_war' && d.ws.every((n) => n.loop && n.from === 0 && n.to === 0 && Math.abs(n.dur - LS) < 1e-3 && n.off === d.ws[0].off && n.bus[0] === mbus);
  const oneCopy = () => p.evaluate(() => { const S = window.__yarrSnd, A = S.A; let own = 0, more = 0; for (const n of A.sampleNodes.values()) if (S.musicIds.has(String(n.streamObjectId)) && n._source) (n._source.buffer === A.samples.get(n.streamObjectId)._audioBuffer ? own++ : more++); return [own, more]; });
  const held = () => p.evaluate(() => [...window.__yarrSnd.A.samples.values()].map((s) => +(s._audioBuffer ? s._audioBuffer.duration : 0).toFixed(2)));
  const many = (r, d) => r.filter((x) => x === d).length;
  // (in a small window, 1.110.0: without a graphics card a frame of the savanna at 1280 x 720 takes 0.35 to 0.6 s on the test's computer, and what is
  // measured here begins at a moment the game tells the browser 0.35 s before it (Music.S_TELL): in a frame that long it is gone by. Here 0.11 to 0.25 s)
  await p.setViewportSize({ width: 480, height: 270 });
  await y('dev 1 1'); await y('brief 3');
  await until('stage 3\'s five samples to be ready in its briefing', async () => { ready = await held(); return many(ready, 47.21) === 4 && many(ready, 3.56) === 1 && many(ready, 43.64) === 0; }, 60000);
  check('stage 3\'s briefing (1.96.0) makes its music ready, nothing of it heard yet: the song\'s four files and the call; and the page holds stage 2\'s decoded no more', many(ready, 47.21) === 4 && many(ready, 3.56) === 1 && many(ready, 43.64) + many(ready, 30.97) + many(ready, 3.9) === 0 && (await y('music')).s_on === false, ready);
  await y('start 3'); await y('hold 1');   // (the game's clock stands still: nobody comes of themselves)
  await until('stage 3\'s song to be up', async () => { ss = await y('music'); return ss.s_on && ss.s_fade === 1; }, 60000);
  const s1 = { ws: await song3() }; last = s1.ws.length ? { at: s1.ws[0].at, ws: s1.ws } : null; const g6 = await moment(), sLoud = await loudness(); ss = await y('music'); const e6 = goneS(await song3()), c6 = await oneCopy();
  check('stage 3 (1.96.0, the owner\'s guide): the song\'s four files begin at the one moment (0.05 s ahead on the browser\'s audio clock) and go round all their 24 bars at 122 by the browser itself, on the music\'s bus; heard where the music reckons they are (within 5 ms); each played from the one copy of its data',
    whole(s1) && s1.ws.every((n) => n.at === g6.at && !n.paused) && g6.n === 4 && Math.abs(g6.at - g6.asked - 0.05) < 1e-9 && e6.every((e) => Math.abs(e) < 0.005) && ss.s_state === 'calm' && sLoud > 0 && c6[0] >= 4 && c6[1] === 0, { at: s1.ws.map((n) => n.at), g6, apart: e6, state: ss.s_state, sLoud, c6 });
  await y('at 0 49.5 0'); await y('bring tiger 6'); await y('sim 0.4'); const f1 = await decksTo('the fight\'s bars', (s) => s.s_state === 'fight' && s.s_part === 'fight'); const fd = f1.decks.at(-1), fp = f1.decks.at(-2), e7 = goneS(await song3()), c7 = await oneCopy();
  check('stage 3: an animal after you: the same four begun again at one moment of their own, silent, as far on as brings them to the fight\'s first bar on the song\'s next half bar (within 5 ms on the browser\'s clock); the first four stopped then; still the one copy of each file\'s data',
    f1.decks.length >= 2 && whole(fd) && whole(fp) && offLine(fp, fd, 12, 2) < 0.005 && e7.length === 4 && e7.every((e) => Math.abs(e) < 0.005) && ss.s_level.war > 0.5 && c7[0] === 4 && c7[1] === 0, { decks: f1.decks.length, off: fd.ws.map((n) => n.off), onHalf: f1.decks.length > 1 ? offLine(fp, fd, 12, 2) : null, apart: e7, level: ss.s_level, c7 });
  const b7 = await song3(); await y('pause'); await p.waitForTimeout(1200); ss = await y('music'); const p7 = await song3(), e8 = goneS(p7); await y('resume');
  check('stage 3: paused: the same four go on as they were, still where the music reckons they are', ss.s_deck === (await y('music')).s_deck && p7.length === 4 && p7.every((n) => !n.paused && b7.some((q) => q.src === n.src)) && e8.every((e) => Math.abs(e) < 0.005) && ss.s_state === 'fight', { src: [b7, p7].map((w) => w.map((n) => n.src)), apart: e8 });
  await y('at 0 -45 0'); await y('sim 0.1'); const f2 = await decksTo('the whistle, nothing after you any more', (s) => s.s_state === 'calm' && s.s_part === 'whistle'); const wd = f2.decks.at(-1), wq = f2.decks.at(-2);
  check('stage 3: nothing after you any more: the whistle\'s bars, from the song\'s next bar line (within 5 ms on the browser\'s clock)', f2.decks.length >= 2 && whole(wd) && offLine(wq, wd, 20, 4) < 0.005 && f2.calls.length === 0, { decks: f2.decks.length, onBar: f2.decks.length > 1 ? offLine(wq, wd, 20, 4) : null, calls: f2.calls.length });
  await decksTo('the dawn after it', (s) => s.s_part === 'dawn');
  await y('bring zebra 0.5'); await y('ride'); await y('sim 0.1'); const f3 = await decksTo('the whistle for a tamed one', (s) => s.s_part === 'whistle' && s.s_ride); const td = f3.decks.at(-1), tp = f3.decks.at(-2), cl = f3.calls[0];
  const note1 = cl ? lineOf(td, 20) - (cl.at + (0.06 - cl.off) / cl.rate) : 0;   // (its first note, 0.06 s into the file, before the whistle's line)
  check('stage 3: one lets you on its back: the call begun by the browser at its own moment, its first note on the last beat before a bar line, the whistle\'s bars from that line (each within 5 ms on the browser\'s clock)',
    f3.decks.length >= 2 && whole(td) && offLine(tp, td, 20, 4) < 0.005 && f3.calls.length === 1 && !cl.loop && Math.abs(cl.dur - 3.56) < 0.01 && Math.abs(note1 - beat) < 0.005, { onBar: f3.decks.length > 1 ? offLine(tp, td, 20, 4) : null, call: cl, note1, beat });
  noErrors('in stage 3\'s music'); await y('hold 0'); await p.setViewportSize({ width: 1280, height: 720 });
  await y('menu'); await until('stage 3\'s music to stop at the menu', async () => (await music()).length === 0, 20000);
  await y('brief 2'); await until('stage 2\'s samples to be ready again', async () => { ready = await held(); return many(ready, 43.64) === 3 && many(ready, 30.97) === 4 && many(ready, 3.9) === 1 && many(ready, 47.21) === 0; }, 60000);
  await y('start 2'); await until('stage 2\'s night to be up again', async () => { zs = await y('music'); return zs.z_on && zs.z_fade === 1; }, 20000); const zb = await sources(zs.l_ids, 'z'), zb1 = await loudness();
  check('back at the menu from stage 3: none of its music; stage 2\'s, let go of before, made ready again in its briefing and heard as the first time', many(ready, 47.21) + many(ready, 3.56) === 0 && many(ready, 43.64) === 3 && keys(zb) === 'z_cabin,z_drone,z_pulse' && zb.every((n) => n.loop && n.at === zb[0].at) && zb1 > 0, { ready, keys: keys(zb), zb1 });
  await y('menu'); await until('stage 2\'s music to stop at the menu again', async () => (await music()).length === 0, 20000);
  // stage 5's music
  await y('brief 9'); await until('the briefing\'s music box to play', async () => (await music()).some((n) => n.dur === 24)); const lob = await music(); const lobLoud = await loudness();
  final_check('stage 5\'s briefing: its music box plays on the music\'s bus, looped by the browser itself', lob.length === 1 && lob[0].loop && lob[0].dur === 24 && lob[0].bus[0] === mbus && lobLoud > 0, { lob, lobLoud });
  await y('toymode escort'); await y('dev 1 1'); await y('start 9');
  await until('the march (after the drum)', async () => (await y('music')).what === 'march' && (await music()).filter((n) => n.dur === 32).length === 6, 40000); await y('hold 1');
  const mar = (await music()).filter((n) => n.dur === 32); const spread = mar.length ? Math.max(...mar.map((n) => n.at)) - Math.min(...mar.map((n) => n.at)) : 99;
  const marLoud = await loudness(); const st = await y('music');
  final_check('the match: after the drum the march\'s six layers, started in the one moment and each looped by the browser (they go round together)',
    mar.length === 6 && mar.every((n) => n.loop && n.bus[0] === mbus) && spread < 0.003 && st.what === 'march' && marLoud > 0, { n: mar.length, spread, what: st.what, marLoud });
  // the layers are not started "now" one after another (the clock can tick between two of them on a busy page): the drum and
  // the six were given the one moment, a little ahead on the browser's audio clock
  const group = () => p.evaluate(() => { const g = window.__yarrSnd.group; return { at: g.at, asked: g.asked, n: g.n, late: g.late, lead: window.__yarrSnd.lead }; });
  const g1 = await group();
  final_check('the drum and the march\'s six layers were given the one moment to begin at, 0.05 s ahead on the browser\'s audio clock',
    g1.n === 7 && Math.abs(g1.lead - 0.05) < 1e-6 && Math.abs(g1.at - g1.asked - g1.lead) < 1e-9 && mar.length === 6 && mar.every((n) => n.at === g1.at), g1);
  const ms = await p.evaluate(() => { const f = window.__yarrSnd.musicStart; return [f(10, 10.05, 28, 1, 32), f(10.2, 10.05, 28, 1, 32), f(10.2, 10.05, 31.9, 1, 32), f(10.2, 10.05, 28, 0.62, 32), f(10.049, 10.05, 0, 1, 32)]; });
  const near = (a, b) => Math.abs(a - b) < 1e-9;
  final_check('a layer whose turn comes after the moment has gone by (a page held up that long) begins from as far on as the others have got to: in step all the same',
    ms[0][0] === 10.05 && ms[0][1] === 28 && ms[0][2] === false && near(ms[1][0], 10.203) && near(ms[1][1], 28.153) && ms[1][2] === true && near(ms[2][1], 0.053)
    && near(ms[3][1], 28 + 0.153 * 0.62) && near(ms[4][0], 10.052) && near(ms[4][1], 0.002) && ms[4][2] === true, ms);
  await y('at 30 0 0');
  const lpOf = () => p.evaluate((b) => { const f = window.__yarrSnd.A.buses[b].__yarr; return f instanceof BiquadFilterNode ? { type: f.type, hz: f.frequency.value } : null; }, mbus);
  await until('the music to settle under the bed', async () => { const l = await lpOf(); return (await y('music')).state === 'bed' && l !== null && Math.abs(l.hz - 900) < 30; }, 40000);
  const lp = await p.evaluate((b) => { const f = window.__yarrSnd.A.buses[b].__yarr; return f instanceof BiquadFilterNode ? { type: f.type, hz: f.frequency.value } : null; }, mbus);
  final_check('under the bed: the music\'s bus through the browser\'s own low-pass, at 900 Hz', lp !== null && lp.type === 'lowpass' && Math.abs(lp.hz - 900) < 30 && (await y('music')).state === 'bed', lp);
  await y('music blast'); let sag = [];
  await until('the tape to sag after the blast', async () => { sag = (await music()).map((n) => n.rate); return sag.length >= 6 && sag.every((r) => r < 0.8); }, 5000);
  let up = []; await until('the tape to come back', async () => { up = (await music()).map((n) => n.rate); return up.length >= 6 && up.every((r) => r === 1); }, 10000);
  final_check('a blast by you: the music\'s tape sags (its layers slower together) and comes back', sag.length >= 6 && sag.every((r) => r < 0.8 && Math.abs(r - sag[0]) < 1e-6) && up.every((r) => r === 1), { sag, up });
  await y('tmc time 25');
  await until('the overtime\'s set to take over', async () => { const m = await music(); return m.filter((n) => n.dur === 25.6).length === 7 && m.every((n) => n.dur !== 32); }, 20000);
  const ot = await music(); const ots = ot.filter((n) => n.dur === 25.6); const ospread = ots.length ? Math.max(...ots.map((n) => n.at)) - Math.min(...ots.map((n) => n.at)) : 99;
  final_check('the last 30 seconds: the overtime\'s seven layers take over, started together and looped by the browser, the march\'s stopped',
    ots.length === 7 && ots.every((n) => n.loop) && ospread < 0.003 && ot.every((n) => n.dur !== 32) && (await y('music')).ot === true, { n: ots.length, ospread, all: ot.length });
  const g2 = await group();
  final_check('the overtime\'s seven were given one moment of their own', g2.n === 7 && g2.at > g1.at && ots.length === 7 && ots.every((n) => n.at === g2.at), g2);
  noErrors('in stage 5\'s music');
  await y('menu'); await until('the music to stop at the menu', async () => (await music()).length === 0, 20000);
  final_check('back at the menu: no music', (await music()).length === 0, await music());
  noErrors('back at the menu');
  // stage 5-3's waltz (1.90.0, the owner's guide 7.5 and 11.5: W-01, W-02): its six layers begun at the one moment and looped by
  // the browser itself, heard where the room's clock says they are (Music's l_time: the beat its toys keep, WaltzClock.now());
  // paused, the web's way (7.5's web rule): the set goes on at 0.4 of its level and is never held. Why: held with
  // stream_paused and let go, Godot's web runtime starts each layer again from where it began plus all the time since its
  // first start, and the next time from a whole hold further on still (measured last)
  await y('toymode sweep'); await y('dev 1 1'); await y('start 20');
  let ls = null;
  await until('stage 5-3\'s waltz under way, past its first seconds (walking about)', async () => { ls = await y('music'); return ls.what === 'living' && ls.l_on && ls.l_state === 'explore'; }, 120000);
  const waltz = (ids) => sources(ids, 'l_');   // the waltz's six (l_*) as the browser plays them, each source marked once
  // where a layer is heard at the audio clock's c: from the moment it was given (Snd's togetherMusic), or, started again, from
  // where it was started again (an offset past a looping buffer's end as this browser takes it: rule, measured below)
  let rule = null;
  const heard = (n, c) => {
    if (!n.st) return ((n.off + (c - n.at) * n.rate) % n.dur + n.dur) % n.dur;
    const from = n.st.off < n.dur ? n.st.off : (rule.wraps ? n.st.off % n.dur : rule.v * n.dur);
    return ((from + (c - Math.max(n.st.when, n.st.now)) * n.rate) % n.dur + n.dur) % n.dur;
  };
  const circ = (d, len) => { const m = ((d % len) + len) % len; return m > len / 2 ? m - len : m; };
  const apart = (ws, s) => ws.map((n) => +circ(heard(n, s.clock) - s.l_time, n.dur).toFixed(4));   // (each layer from the room's clock, in seconds)
  const w1 = await waltz(ls.l_ids), g3 = await group(), e1 = apart(w1, ls);
  check('stage 5-3 (1.90.0, the owner\'s guide): W-01 its waltz\'s six layers begin at the one moment (one group with the needle\'s lead-in, 0.05 s ahead on the browser\'s audio clock) and each goes round all its 32 s by the browser itself, on the music\'s bus; heard where the room\'s clock says they are (Music\'s l_time, the beat its toys keep: within 5 ms)',
    w1.length === 6 && w1.every((n) => n.loop && n.from === 0 && n.to === 0 && Math.abs(n.dur - 32) < 0.01 && n.bus[0] === mbus && n.at === g3.at && !n.st && !n.paused) && g3.n === 7
    && Math.abs(g3.at - g3.asked - 0.05) < 1e-9 && e1.every((e) => Math.abs(e) < 0.005), { n: w1.length, keys: w1.map((n) => n.k), at: w1.map((n) => n.at), g3, apart: e1 });
  await p.waitForTimeout(1500);   // (its walking-about mix eased in)
  const b0 = await y('music'), w0 = await waltz(b0.l_ids);
  await y('pause');
  let pz = null; await until('the paused set at 0.4', async () => { pz = await y('music'); return Math.abs(pz.l_hold - 0.4) < 1e-6; }, 10000);
  await p.waitForTimeout(1200); pz = await y('music'); const wp = await waltz(pz.l_ids), ep = apart(wp, pz);
  await y('resume');
  let rz = null; await until('the set back up after the pause', async () => { rz = await y('music'); return rz.l_hold === 1; }, 10000);
  await p.waitForTimeout(300); rz = await y('music'); const wr = await waltz(rz.l_ids), er = apart(wr, rz);
  const tk = (s) => (s.l_level.tick > 0 ? Math.pow(10, s.l_db / 20) / s.l_level.tick : 0);   // (the tick's player's level for its level in the mix)
  const same = (a, b) => a.length === b.length && a.every((n, i) => n.k === b[i].k && n.src === b[i].src && !b[i].st);
  check('stage 5-3 (1.90.0, the owner\'s guide): W-02 paused on the web (7.5\'s web rule): the set is never held (the same six sources going on, none paused or started again) but goes on at 0.4 of its level, heard where the room\'s clock says (within 5 ms); let go, back up, the same six, still with the clock',
    w0.length === 6 && !pz.l_held && pz.l_can_hold === false && Math.abs(pz.l_hold - 0.4) < 1e-6 && tk(b0) > 0 && Math.abs(tk(pz) / tk(b0) - 0.4) < 0.01 && same(w0, wp) && wp.every((n) => !n.paused)
    && ep.every((e) => Math.abs(e) < 0.005) && !rz.l_held && rz.l_hold === 1 && same(w0, wr) && wr.every((n) => !n.paused) && er.every((e) => Math.abs(e) < 0.005),
    { held: pz.l_held, can: pz.l_can_hold, hold: pz.l_hold, level: tk(b0) > 0 ? +(tk(pz) / tk(b0)).toFixed(4) : null, paused: ep, back: er, src: [w0, wp, wr].map((w) => w.map((n) => n.src)) });
  // the reason, measured: held with stream_paused as the desktop holds it ('music hold 1') and let go, twice
  rule = await p.evaluate(async () => {   // (this browser's way with an offset past a looping buffer's end: a ramp of its own, 1 s, started 1.25 s in)
    const sr = 8000, oc = new OfflineAudioContext(1, 256, sr), b = oc.createBuffer(1, sr, sr), d = b.getChannelData(0);
    for (let i = 0; i < sr; i++) d[i] = i / sr;
    const s = oc.createBufferSource(); s.buffer = b; s.loop = true; s.connect(oc.destination); s.start(0, 1.25);
    const v = (await oc.startRendering()).getChannelData(0)[0]; return { v: +v.toFixed(4), wraps: Math.abs(v - 0.25) < 0.01 };
  });
  await p.evaluate(() => {   // (each source started from here on keeps when and from where it was asked to begin)
    const P = AudioBufferSourceNode.prototype; if (P.__yarrSt) return;
    const st = P.start; P.start = function (when = 0, off = 0, ...more) { this.__yst = { when, off, now: this.context.currentTime }; return st.call(this, when, off, ...more); }; P.__yarrSt = true;
  });
  await y('music hold 1');
  const cycle = async () => {
    await y('pause'); let h = null; await until('the set held (stream_paused)', async () => { h = await y('music'); return h.l_held; }, 10000);
    await p.waitForTimeout(1200); await y('resume');
    let r = null; await until('the held set let go and back up', async () => { r = await y('music'); return !r.l_held && r.l_hold === 1; }, 10000);
    await p.waitForTimeout(300); r = await y('music'); const w = await waltz(r.l_ids);
    return { again: w.filter((n) => n.st).length, from: w.map((n) => (n.st ? +n.st.off.toFixed(3) : null)), held_at: +h.l_time.toFixed(3), apart: apart(w, r) };
  };
  const c1 = await cycle(), c2 = await cycle(); await y('music hold 0');
  const off = (c) => c.apart.length === 0 || c.apart.some((e) => Math.abs(e) >= 0.005);
  check('stage 5-3 (1.90.0, the owner\'s guide): W-02 why the web never holds its set: held with stream_paused as the desktop holds it and let go, twice, Godot\'s web runtime starts each layer again from where it began plus all the time since its first start (past its 32 s, the browser\'s way with that: rule), the second time a whole hold further on: no longer where the room\'s clock is (were this ever to fail, the web could hold its set as the desktop does: Music.l_can_hold)',
    w0.length === 6 && (off(c1) || off(c2)), { rule, c1, c2 });
  noErrors('in stage 5-3\'s waltz');
  await y('menu'); await until('the waltz to stop at the menu', async () => (await music()).length === 0, 20000);
  check('stage 5-3 (1.90.0, the owner\'s guide): back at the menu from the living room: none of its music', (await music()).length === 0, await music());
  noErrors('back at the menu from the living room');
  // stage 4's drones (1.100.0, the owner's "윙윙거리는 소리"): you stood four metres from one, and the clock let go again (held since
  // stage 5's march): they hum as they fly
  await y('hold 0'); await y('dev 1 1'); await y('start 4'); await until('stage 4 to be under way', async () => (await y('state')).state === 'playing', 120000); await y('music off');
  const at4 = (await y('state')).pos, near4 = (await y('where droneA')).at.map((d) => [Math.hypot(d[0] - at4[0], d[2] - at4[2]), d]).sort((a, c) => a[0] - c[0])[0][1]; await y(`at ${near4[0]} ${near4[2] + 4} 0 0`);
  const hums = () => p.evaluate(() => { const S = window.__yarrSnd, A = S.A, out = [];
    for (const n of A.sampleNodes.values()) { const s = n._source, x = s && s.loop && s.buffer ? s.buffer.getChannelData(0) : null; if (!x || Math.abs(s.buffer.duration - 4) > 0.01) continue; let step = 0; for (let i = 1; i < x.length; i++) step += Math.abs(x[i] - x[i - 1]);
      const bus = [...n._sampleNodeBuses.keys()][0]; step /= x.length; out.push({ from: s.loopStart, to: s.loopEnd, pitch: +s.playbackRate.value.toFixed(3), seam: +([-3, -2, -1, 0, 1, 2, 3].map((i) => Math.abs(x[(i + x.length) % x.length] - x[(i + 1 + x.length) % x.length])).reduce((a, c) => Math.max(a, c)) / step).toFixed(2), bus: A.buses.indexOf(bus), to_mix: A.buses.indexOf(bus._send) === S.mix, pan: bus.__yarr ? +bus.__yarr.pan.value.toFixed(3) : null }); }
    return { v: out.sort((a, c) => a.bus - c.bus), mix: S.mix }; });
  await until('the drones to hum', async () => (await hums()).v.length === 4, 30000); const h4 = await hums(), hL = await loudness();
  check('stage 4\'s drones (1.100.0, the owner\'s "윙윙거리는 소리"): the four nearest hum, each its 4 s loop gone round by the browser itself and no louder a step where it comes round than anywhere (its seam, in mean steps), on a bus and a panner of its own after all the rest, through the same mix; heard',
    h4.v.length === 4 && h4.v.every((n, i) => n.from === 0 && n.to === 0 && n.bus === h4.mix + 14 + i && n.to_mix && n.pan !== null && n.pitch > 0.8 && n.pitch < 1.4 && n.seam < 4) && hL > 0, { ...h4, heard: hL });
  await y('pause'); await until('the hums to stop as the game is paused', async () => (await hums()).v.length === 0, 10000); const off4 = (await hums()).v.length; await y('resume'); await until('the hums to go on with it', async () => (await hums()).v.length > 0, 20000);
  check('stage 4\'s drones (1.100.0): paused, their hum stops; it goes on with the game', off4 === 0 && (await hums()).v.length > 0, { off4, on: (await hums()).v.length });
  noErrors('by stage 4\'s drones'); await y('menu');
  // stage 4-2's queen bee (1.102.0, the owner's "스킬쓸때 bgm도 동영상처럼 나오게해"): the ship has no music of its own; as she charges and as she drinks
  // her honey, that way's song. The page drawn small and your back to her: frames short enough for the fight to keep up with the songs
  {
  await p.evaluate((b) => { const A = window.__yarrSnd.A, ctx = A.ctx, n = new AudioWorkletNode(ctx, 'yarr-ears', { channelCount: 2, channelCountMode: 'explicit' }), hush = ctx.createGain(); hush.gain.value = 0;
    A.buses[b].getOutputNode().connect(n); n.connect(hush); hush.connect(ctx.destination); window.__musicEars = () => new Promise((ok) => { n.port.onmessage = (m) => ok(m.data); n.port.postMessage('get'); }); }, mbus);
  const musicHeard = async (ms = 700) => { await p.evaluate(() => window.__musicEars()); await p.waitForTimeout(ms); const [l, r] = await p.evaluate(() => window.__musicEars()); return l + r; };
  await p.setViewportSize({ width: 480, height: 270 }); await y('dev 1 1'); await y('brief 14');
  await until('the queen\'s two songs to be ready in her briefing', async () => { ready = await held(); return many(ready, 7.6) === 1 && many(ready, 8.4) === 1; }, 60000);
  await y('start 14'); await until('stage 4-2 to be under way', async () => { const st = (await y('state')).state; if (st === 'cutscene') await y('skip'); return st === 'playing'; }, 120000);
  const onBus = async () => (await music()).filter((n) => n.bus[0] === mbus);   // (on the music's bus only: her drones' hums, whose loops the browser goes round with as it does with the music's, are no music)
  await y('music on'); await y('at 62 -65 1.5708'); await p.waitForTimeout(500); const q0 = [await onBus(), await musicHeard()];
  // how she stands and her songs' sources, the newest first, looked at between two of the page's frames; apart: how far what is heard is
  // from where the music reckons it (a song begins as the frame that asks for it is done: later by that much)
  const her = async () => {
    const [q, w] = await p.evaluate(() => { const q = window.__yarr('queen'), w = [], ids = new Map(Object.entries(q.music ? q.music.ids : {}).map(([k, v]) => [v, k])), A = window.__yarrSnd.A;
      for (const n of A.sampleNodes.values()) { const k = ids.get(String(n.streamObjectId)), s = n._source; if (k && s) w.push({ k, dur: s.buffer ? s.buffer.duration : 0, loop: s.loop, at: n._sourceStartTime, off: n.offset, rate: s.playbackRate.value, bus: [...n._sampleNodeBuses.keys()].map((b) => A.buses.indexOf(b)) }); }
      return [q, w.sort((c, d) => d.at - c.at)]; });
    return { mode: q.mode, t: q.t, way: q.music ? q.music.way : '', w, apart: w.length && q.music.way ? +(w[0].off + (q.clock - w[0].at) * w[0].rate - q.music.at).toFixed(3) : null };
  };
  const song4 = (h, k, dur) => h.w.length > 0 && h.w[0].k === k && !h.w[0].loop && Math.abs(h.w[0].dur - dur) < 0.02 && h.w[0].rate === 1 && h.w[0].bus[0] === mbus && Math.abs(h.apart) < 0.15;
  const herWay = async (w, k) => {   // (as soon as she flies free: that way of hers, and the first look in which its song is on)
    await until(`the queen to fly free before her ${w}`, async () => (await y('queen')).mode === 'move', 90000); await y(`queen ${w}`); let h = null;
    await until(`her ${w}'s song`, async () => { h = await her(); return h.way === w && h.w.some((n) => n.k === k); }, 60000); return h;
  };
  const c1 = await herWay('charge', 'q_charge'), cLoud = await musicHeard(), c2 = await her();
  check('stage 4-2\'s queen bee (1.102.0, the owner\'s "스킬쓸때 bgm도 동영상처럼 나오게해"): no music in the ship till she does one of her ways; as she charges, that way\'s song: begun with her from its first note (within a tenth of a second), once through, at its own speed, on the music\'s bus, heard where the music reckons it is',
    q0[0].length === 0 && q0[1] < 1e-6 && song4(c1, 'q_charge', 7.6) && c1.w[0].off < 0.1 && song4(c2, 'q_charge', 7.6) && cLoud > 0, { before: q0, c1, c2, cLoud });
  await y('pause'); const p1 = await her(); await until('her song to be gone as the game is paused', async () => (await her()).w.length === 0, 10000); const p2 = [await her(), await musicHeard()];
  await y('resume'); let c3 = null; await until('her song to go on with the game', async () => { c3 = await her(); return c3.w.length > 0; }, 30000);
  check('...paused, it is gone; the game going on, it goes on from where she is in her way, not from its beginning', p2[0].w.length === 0 && p2[1] < 1e-6 && song4(c3, 'q_charge', 7.6) && c3.w[0].off > 0.3 && Math.abs(c3.w[0].off - p1.t) < 0.4, { p1, p2, c3 });
  const h1 = await herWay('honey', 'q_honey'), hLoud = await musicHeard(), h2 = await her();
  check('...as she drinks her honey, the other song, the same way', song4(h1, 'q_honey', 8.4) && h1.w[0].off < 0.1 && song4(h2, 'q_honey', 8.4) && hLoud > 0, { h1, h2, hLoud });
  await y('menu'); await until('her song to be gone at the menu', async () => (await music()).length === 0, 20000);
  check('...and none of it at the menu', (await music()).length === 0, await music()); noErrors('by stage 4-2\'s queen bee'); await y('dev 0');
  }
  // the game's name on the page, and where the browser keeps the save and the settings (1.108.0): under the keys they have had from the first, or every save would seem gone
  const stored = (await p.evaluate(() => Object.keys(localStorage))).sort(), called = await p.title();
  check('the page is called 국방온라인: 야르07 (1.108.0, the owner\'s), and the browser keeps the save and the settings under the keys they have always had', called === '국방온라인: 야르07' && ['yarr07.godot.save', 'yarr07.godot.settings'].every((k) => stored.includes(k)), { called, stored });
  await b.close(); server.close();
  console.log(`${told} ${FINAL ? 'final' : 'everyday'} checks told`); ledger.save(FINAL); console.log(fails ? fails + ' FAILED' : 'ALL OK'); process.exitCode = fails ? 1 : 0;
})();
