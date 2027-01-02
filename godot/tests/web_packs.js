// The packs that the web build fetches by themselves (run after tools/build_godot.sh): node godot/tests/web_packs.js [--only=desk|phone] [--st=8,2-2] [--shots=DIR]
// What the final chapter, stage 8 and stage 2-2 have of their own is not in index.pck (scripts/packlist.gd, scripts/stagepack.gd: 1.110.0,
// 1.117.0). Here the built game is opened as a computer and as a phone, and stages 8, 8-1, 8-2 and 2-2 are begun in it: each pack comes once,
// when the first stage that needs it is begun and not before, the stage is under way after it, and nothing in it is missing. The final chapter's
// own (57 MB) is begun on the computer, both its parts. --st: only these; --shots: a picture of each stage and of the window half way, to be looked at.
// (No graphics card here: the page draws a frame in a second or more, so it takes five minutes; the two halves can go side by side.)
const { chromium } = require('playwright');
const http = require('http'), fs = require('fs'), path = require('path');
const DIR = path.resolve(__dirname, '..', '..', 'build', 'godot-web');
const TYPES = { '.html': 'text/html', '.js': 'text/javascript', '.wasm': 'application/wasm', '.pck': 'application/octet-stream', '.png': 'image/png', '.svg': 'image/svg+xml' };
const arg = (k) => { const a = process.argv.find((q) => q.startsWith('--' + k + '=')); return a ? a.slice(k.length + 3) : ''; };
const ONLY = arg('only'), SHOTS = arg('shots'), ST = arg('st').split(',').filter((q) => q); let fails = 0;
const { Ledger } = require('./ledger.js');
const ledger = new Ledger('web_packs');   // the ledger of test runs (tests/ledger.js): each check told
const check = (name, ok, info) => { console.log((ok ? 'ok   ' : 'FAIL ') + name + (info !== undefined ? ' ' + JSON.stringify(info) : '')); if (!ok) fails++; ledger.note(name, ok); };

(async () => {
  if (!fs.existsSync(path.join(DIR, 'index.pck'))) { console.log('FAIL no web build in build/godot-web (run tools/build_godot.sh)'); process.exit(1); }
  const asked = []; let hold = null;   // every pack the page asks for, as it does; what the second half of one waits for (its window's picture)
  const server = http.createServer(async (q, r) => {
    const f = path.join(DIR, decodeURIComponent(q.url.split('?')[0]).replace(/^\/+/, '') || 'index.html');
    if (!f.startsWith(DIR) || !fs.existsSync(f) || fs.statSync(f).isDirectory()) { r.writeHead(404); r.end(); return; }
    if (f.endsWith('.pck')) asked.push(path.basename(f));
    r.writeHead(200, { 'Content-Type': TYPES[path.extname(f)] || 'application/octet-stream', 'Content-Length': fs.statSync(f).size });
    if (!f.endsWith('.pck') || f.endsWith('index.pck')) { fs.createReadStream(f).pipe(r); return; }
    const all = fs.readFileSync(f), half = all.length >> 1; r.write(all.subarray(0, half)); if (hold) await hold; r.end(all.subarray(half));
  });
  await new Promise((ok) => server.listen(0, '127.0.0.1', ok));
  const b = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist', '--autoplay-policy=no-user-gesture-required'] });
  const go = async (who, opts, stages) => {
    const ctx = await b.newContext(opts), p = await ctx.newPage(), errs = []; asked.length = 0;
    p.on('console', (m) => { if (m.type() === 'error') errs.push(m.text().slice(0, 400)); }); p.on('pageerror', (e) => errs.push('' + e));
    await p.goto(`http://127.0.0.1:${server.address().port}/index.html?qa=1`);
    await p.waitForFunction(() => window.__godotReady, null, { timeout: 240000, polling: 250 });
    const y = (c) => p.evaluate((c) => window.__yarr(c), c); const shot = async (n) => { if (SHOTS) { fs.mkdirSync(SHOTS, { recursive: true }); try { await p.screenshot({ path: path.join(SHOTS, `${who}_${n}.png`), timeout: 90000 }); } catch (e) { console.log(`     (no picture of ${who}_${n}: the page is too slow here)`); } } };
    const until = async (test, ms) => { const t0 = Date.now(); for (;;) { const s = await y('state'); if (test(s)) return s; if (Date.now() - t0 > ms) return { ...s, late: true }; await p.waitForTimeout(150); } };
    check(`the page opened as a ${who}'s: nothing but the game's own pack is fetched`, JSON.stringify(asked) === '["index.pck"]', asked);
    if (!opts.isMobile) await p.mouse.click(4, 4);   // (a player's first click: without one the browser does not give the game the mouse)
    for (const [n, tag, pack, state] of stages.filter((q) => !ST.length || ST.includes(q[1]))) {
      const before = asked.length, t0 = Date.now(), first = pack !== '' && !asked.includes(pack); let windowed = '';
      let on; hold = new Promise((ok) => { on = ok; });
      const said = await y('start ' + n); if (said.getting) { windowed = (await y('state')).screen; if (SHOTS) { await p.waitForTimeout(2500); await shot('getting_' + tag); } }
      on();
      const s = await until((q) => q.state === state, 180000), sec = ((Date.now() - t0) / 1000).toFixed(1); await p.waitForTimeout(4000); await shot(tag);
      const later = await y('state'), more = asked.slice(before), fresh = errs.splice(0);
      check(`${who}: stage ${tag} ${first ? 'fetches ' + pack + ', once, behind its window, and' : 'fetches nothing and'} is under way, nothing missing`,
        !s.late && !!said.getting === first && (windowed === 'getting') === first && JSON.stringify(more) === JSON.stringify(first ? [pack] : []) && later.state === state && fresh.length === 0,
        { said: !!said.getting, windowed, more, state: s.state, later: later.state, sec: +sec, errors: fresh.slice(0, 4) });
    }
    await ctx.close();
  };
  // [the stage's inner number, its name, its pack ('': none), the state it is in once begun]
  const EIGHT = [[27, '8', 'korea.pck', 'war'], [28, '8-1', 'korea.pck', 'playing'], [29, '8-2', '', 'playing'], [22, '2-2', 'giant.pck', 'playing'], [27, '8', 'korea.pck', 'war']];
  if (ONLY !== 'phone') await go('computer', { viewport: { width: 1280, height: 720 } }, [[1, '1', '', 'playing'], ...EIGHT, [25, '최종장1', 'final.pck', 'playing'], [30, '최종장2', 'final.pck', 'playing']]);
  if (ONLY !== 'desk') await go('phone', { viewport: { width: 915, height: 412 }, deviceScaleFactor: 1, hasTouch: true, isMobile: true }, EIGHT);
  await b.close(); server.close();
  ledger.save(); console.log(fails === 0 ? 'ALL OK' : fails + ' FAILED');
  process.exit(fails === 0 ? 0 : 1);
})();
