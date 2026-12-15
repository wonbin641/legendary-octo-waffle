// Who the web build takes for a touch screen (run after tools/build_godot.sh): node godot/tests/web_touch.js
// Since 1.71.0 (the owner's: "마우스를 주로 쓰는 기기는 컴퓨터로") only a page whose main pointer is a finger (CSS `pointer: coarse`:
// a phone, a tablet) is touch (Store.web_touch). A laptop whose main pointer is its touchpad is a computer even with a touch
// screen: here one is made by giving a plain computer's page a touch screen's marks ('ontouchstart', navigator.maxTouchPoints),
// which until 1.70.0 made it touch, and so a tablet's 이지모드 alone. It opens as a computer (the 초기화면's three boxes, no
// touch, both modes); a tablet (a finger, 1280 x 800) opens as touch with 이지모드 alone; a phone (a finger, 915 x 412) as touch
// with both modes. The expression itself is read from scripts/store.gd and asked in each.
const { chromium } = require('playwright');
const http = require('http'), fs = require('fs'), path = require('path');
const DIR = path.resolve(__dirname, '..', '..', 'build', 'godot-web');
const TYPES = { '.html': 'text/html', '.js': 'text/javascript', '.wasm': 'application/wasm', '.pck': 'application/octet-stream', '.png': 'image/png', '.svg': 'image/svg+xml' };
let fails = 0;
const { Ledger } = require('./ledger.js');
const ledger = new Ledger('web_touch');   // the ledger of test runs (tests/ledger.js): each check told
const check = (name, ok, info) => { console.log((ok ? 'ok   ' : 'FAIL ') + name + (info !== undefined ? ' ' + JSON.stringify(info) : '')); if (!ok) fails++; ledger.note(name, ok); };

(async () => {
  if (!fs.existsSync(path.join(DIR, 'index.pck'))) { console.log('FAIL no web build in build/godot-web (run tools/build_godot.sh)'); process.exit(1); }
  const src = fs.readFileSync(path.resolve(__dirname, '..', 'scripts', 'store.gd'), 'utf8');
  const m = src.match(/^const WEB_TOUCH := "(.*)"$/m);
  check('scripts/store.gd says who is touch in one place (Store.WEB_TOUCH), by the main pointer alone', !!m && /pointer: coarse/.test(m[1]) && !/ontouchstart|maxTouchPoints/.test(m[1]), m && m[1]);
  const WEB_TOUCH = m ? m[1].replace(/\\"/g, '"') : 'false';
  const server = http.createServer((q, r) => {
    const f = path.join(DIR, decodeURIComponent(q.url.split('?')[0]).replace(/^\/+/, '') || 'index.html');
    if (!f.startsWith(DIR) || !fs.existsSync(f) || fs.statSync(f).isDirectory()) { r.writeHead(404); r.end(); return; }
    r.writeHead(200, { 'Content-Type': TYPES[path.extname(f)] || 'application/octet-stream' }); fs.createReadStream(f).pipe(r);
  });
  await new Promise((ok) => server.listen(0, '127.0.0.1', ok));
  const b = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'] });
  const open = async (name, opts, init) => {
    const ctx = await b.newContext(opts), p = await ctx.newPage(), errs = [];
    if (init) await p.addInitScript(init);
    p.on('pageerror', (e) => errs.push('' + e));
    await p.goto(`http://127.0.0.1:${server.address().port}/index.html?qa=1`);   // (?qa=1: window.__yarr is only there)
    let ok = true;
    try { await p.waitForFunction(() => window.__godotReady, null, { timeout: 240000, polling: 500 }); } catch (e) { ok = false; }
    const marks = await p.evaluate((e) => ({ coarse: matchMedia('(pointer: coarse)').matches, old: ('ontouchstart' in window && navigator.maxTouchPoints > 0), expr: eval(e), side: Math.min(screen.width, screen.height) }), WEB_TOUCH);
    const mode = ok ? await p.evaluate(() => window.__yarr('mode')) : {};
    const state = ok ? await p.evaluate(() => window.__yarr('state')) : {};
    await ctx.close();
    return { name, ok, marks, mode, look: state.look, errs };
  };
  // a laptop: its touchpad the main pointer, with a touch screen too (what until 1.70.0 counted as touch)
  const lap = await open('laptop', { viewport: { width: 1280, height: 800 } }, () => {
    Object.defineProperty(Navigator.prototype, 'maxTouchPoints', { get: () => 10 }); window.ontouchstart = null;
  });
  check('a laptop with a touch screen, its touchpad the main pointer (touch until 1.70.0), opens as a computer: the 초기화면 with both modes, the mouse\'s aim',
    lap.ok && lap.marks.old && !lap.marks.coarse && lap.marks.expr === false && lap.mode.touch === false && lap.mode.easy_only === false && lap.mode.screen === 'title' && lap.look !== 'touch' && lap.errs.length === 0, lap);
  const tab = await open('tablet', { viewport: { width: 1280, height: 800 }, hasTouch: true, isMobile: true });
  check('a tablet (a finger the main pointer, its short side 800) opens as touch with 이지모드 alone',
    tab.ok && tab.marks.coarse && tab.marks.expr === true && tab.mode.touch === true && tab.mode.easy_only === true && tab.mode.screen === 'title' && tab.look === 'touch' && tab.errs.length === 0, tab);
  const ph = await open('phone', { viewport: { width: 915, height: 412 }, deviceScaleFactor: 2, hasTouch: true, isMobile: true });
  check('a phone (a finger, 915 x 412) opens as touch with both modes',
    ph.ok && ph.marks.coarse && ph.marks.expr === true && ph.mode.touch === true && ph.mode.easy_only === false && ph.mode.screen === 'title' && ph.look === 'touch' && ph.errs.length === 0, ph);
  await b.close(); server.close();
  ledger.save(); console.log(fails === 0 ? 'ALL OK' : fails + ' FAILED');
  process.exit(fails === 0 ? 0 : 1);
})();
