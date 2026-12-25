// Not run since 1.104.1: the Myzak version is not made any more (the owner's, December 25: "이제 마이작판은 아에 만들지도 말고"). Kept for the day it is.
// The Myzak (마이작) build (run after tools/build_godot.sh and tools/build_myzak.sh): node godot/tests/web_myzak.js [folder for pictures]
// The ZIP as it is uploaded (build/Yarr07-myzak.zip; GitHub's releases held the same file from 1.100.1 to 1.104.1): within Myzak's limits (a ZIP up to 100 MB, 300 MB unpacked,
// 2,000 files, no installers), index.html at its top and nothing called by a path from a site's root. Then unpacked and
// served as a site would, from a folder under its root on an origin of its own (.wasm as plain bytes, no special
// headers), and started in a frame on another site's page: it starts with no page errors and asks for nothing outside
// its folder; it fills the frame and follows it as it grows and shrinks; the wheel and the keys in it leave the page
// round it where it was (checked at its loading line); on a phone (touch, no mouse) it is played by touch, a swipe turning you, upright too; in a
// frame without an origin of its own (sandbox without allow-same-origin) it starts too where the site sends its files
// with CORS, and where it does not, it says it could not; opened from the disk, it says where to open it.
const { chromium } = require('playwright');
const http = require('http'), fs = require('fs'), path = require('path'), os = require('os'), cp = require('child_process');
const ROOT = path.resolve(__dirname, '..', '..');
const ZIP = path.join(ROOT, 'build', 'Yarr07-myzak.zip');
const SHOTS = process.argv[2] || '';
let fails = 0;
const { Ledger } = require('./ledger.js');
const ledger = new Ledger('web_myzak');   // the ledger of test runs (tests/ledger.js): each check told
const check = (name, ok, info) => { console.log((ok ? 'ok   ' : 'FAIL ') + name + (info !== undefined ? ' ' + JSON.stringify(info) : '')); if (!ok) fails++; ledger.note(name, ok); };

(async () => {
  if (!fs.existsSync(ZIP)) { console.log('FAIL no ' + ZIP + ' (run tools/build_godot.sh and tools/build_myzak.sh)'); process.exit(1); }
  // ---- the ZIP itself
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'myzak-'));
  cp.execFileSync('python3', ['-m', 'zipfile', '-e', ZIP, dir]);
  const files = []; const walk = (d) => { for (const n of fs.readdirSync(d)) { const f = path.join(d, n); if (fs.statSync(f).isDirectory()) walk(f); else files.push(path.relative(dir, f)); } }; walk(dir);
  const total = files.reduce((s, f) => s + fs.statSync(path.join(dir, f)).size, 0), zipSize = fs.statSync(ZIP).size;
  const page = fs.readFileSync(path.join(dir, 'index.html'), 'utf8');
  check('the ZIP is within Myzak\'s limits: under 100 MB, under 300 MB unpacked, at most 2,000 files, no installers (MB zipped, MB unpacked, files)',
    zipSize < 100e6 && total < 300e6 && files.length <= 2000 && !files.some((f) => /\.(exe|apk|msi|dmg|ipa|aab|deb)$/i.test(f)), [+(zipSize / 1e6).toFixed(1), +(total / 1e6).toFixed(1), files.length]);
  const asked = [...page.matchAll(/<script[^>]*\ssrc="([^"]+)"/g)].map((m) => m[1]).concat(JSON.parse(page.match(/const PARTS = (\[.*\]);/)[1].replace(/'/g, '"')), ['engine.wasm', 'index.audio.worklet.js', 'index.audio.position.worklet.js']);
  check('index.html is at the ZIP\'s top, calls nothing by a path from a site\'s root or from another site, and every file it asks for is beside it',
    files.includes('index.html') && !/(src|href)\s*=\s*["']\s*\/|fetch\(\s*['"`]\/|url\(\s*['"]?\//.test(page) && !/(src|href)\s*=\s*["']\s*(https?:)?\/\//.test(page) && asked.every((f) => files.includes(f)), asked);
  // ---- a site that serves the folder (under /works/yarr07/; with CORS under /cors/yarr07/), and a page that frames it
  const TYPES = { '.html': 'text/html; charset=utf-8', '.js': 'text/javascript' };   // (.wasm as plain bytes: the page must not care)
  const reqs = [], missing = [], held = [];
  const site = http.createServer((q, r) => {
    const u = decodeURIComponent(q.url.split('?')[0]); reqs.push(u);
    const m = u.match(/^\/(works|cors|slow)\/yarr07\/(.+)$/), f = m && path.join(dir, m[2]);
    if (!m || !f.startsWith(dir) || !fs.existsSync(f)) { missing.push(u); r.writeHead(404); r.end(); return; }
    if (m[1] === 'slow' && f.endsWith('.wasm')) { held.push(r); return; }   // (under /slow/ the engine and the data never come)
    r.writeHead(200, Object.assign({ 'Content-Type': TYPES[path.extname(f)] || 'application/octet-stream' }, m[1] === 'cors' ? { 'Access-Control-Allow-Origin': '*' } : {}));
    fs.createReadStream(f).pipe(r);
  });
  await new Promise((ok) => site.listen(0, '127.0.0.1', ok));
  const SITE = `http://127.0.0.1:${site.address().port}`;
  const host = http.createServer((q, r) => {   // another site's page, the game in a frame of it, the page longer than the window
    const a = new URL(q.url, 'http://x').searchParams;
    const frame = a.get('phone') ? 'position:fixed;left:0;top:0;width:100vw;height:100vh' : 'width:960px;height:540px;display:block;margin:0 auto';
    const sandbox = a.get('sandbox') !== null ? ` sandbox="${a.get('sandbox')}"` : '';
    r.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8' });
    r.end(`<!doctype html><meta charset=utf-8><meta name="viewport" content="width=device-width, initial-scale=1"><body style="margin:0;font:16px sans-serif;background:#f4f1ea">
<div id="top" style="height:160px;padding:16px">마이작 같은 사이트의 작품 페이지</div>
<iframe id="f" src="${SITE}/${a.get('folder') || 'works'}/yarr07/index.html?qa=1" style="border:0;${frame}" allow="autoplay; fullscreen; gamepad; pointer-lock"${sandbox}></iframe>
<div id="below" style="height:2400px;padding:16px">아래 내용</div></body>`);
  });
  await new Promise((ok) => host.listen(0, 'localhost', ok));
  const HOST = `http://localhost:${host.address().port}`;
  const b = await chromium.launch({ args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist', '--autoplay-policy=no-user-gesture-required'] });
  const open = async (ctxOpts, query) => {
    const ctx = await b.newContext(ctxOpts), p = await ctx.newPage(), errs = [];
    p.on('console', (m) => { if (m.type() === 'error') errs.push(m.text().slice(0, 300)); }); p.on('pageerror', (e) => errs.push('' + e));
    await p.goto(`${HOST}/?${query}`);
    const f = await (await p.$('#f')).contentFrame();
    return { ctx, p, f, errs };
  };
  const ready = async (f, ms = 240000) => {
    try { await f.waitForFunction(() => window.__godotReady || (window.__yarrPage && window.__yarrPage.failed), null, { timeout: ms, polling: 500 }); } catch (e) { return false; }
    return f.evaluate(() => !!window.__godotReady);
  };
  const y = (f, c) => f.evaluate((c) => window.__yarr(c), c);
  const until = async (test, ms = 30000) => { const t0 = Date.now(); for (;;) { if (await test()) return true; if (Date.now() - t0 > ms) return false; await new Promise((ok) => setTimeout(ok, 100)); } };
  const fills = (f) => f.evaluate(() => { const c = document.getElementById('canvas').getBoundingClientRect(); return [Math.round(c.width), Math.round(c.height), innerWidth, innerHeight, document.getElementById('canvas').width, document.getElementById('canvas').height, devicePixelRatio]; });
  const fit = (s) => s[0] === s[2] && s[1] === s[3] && Math.abs(s[4] - s[2] * s[6]) <= 1 && Math.abs(s[5] - s[3] * s[6]) <= 1;

  // ---- a computer: the frame 960 x 540 on a longer page
  {
    const { ctx, p, f, errs } = await open({ viewport: { width: 1280, height: 800 } }, 'sandbox=allow-scripts%20allow-same-origin%20allow-pointer-lock%20allow-popups%20allow-forms');
    const t0 = Date.now(), ok = await ready(f);
    check('in a frame on another site\'s page (sandbox with allow-same-origin) the game starts: its loading line gone, nothing failed (seconds)', ok && await f.evaluate(() => !document.getElementById('st') && !window.__yarrPage.failed), [Math.round((Date.now() - t0) / 1000), await f.evaluate(() => window.__yarrPage.failed)]);
    check('it asked only for its own files, by paths under its folder, and found them all', missing.length === 0 && reqs.length > 0 && reqs.every((u) => u.startsWith('/works/yarr07/')), { asked: [...new Set(reqs)], missing });
    let s = await fills(f);
    check('the game fills its frame (CSS width, height; the frame\'s; the canvas in pixels; the pixel ratio)', fit(s) && s[2] === 960 && s[3] === 540, s);
    const sizes = [];
    for (const [w, h] of [[640, 900], [1200, 600]]) {
      await p.evaluate(([w, h]) => { const e = document.getElementById('f'); e.style.width = w + 'px'; e.style.height = h + 'px'; }, [w, h]);
      await until(async () => { s = await fills(f); return fit(s) && s[2] === w && s[3] === h; }, 15000); sizes.push(s);
    }
    check('and follows the frame as it grows and shrinks: upright 640 x 900, then 1200 x 600', sizes.every((s, i) => fit(s) && s[2] === [640, 1200][i] && s[3] === [900, 600][i]), sizes);
    await y(f, 'start 1'); await until(async () => (await y(f, 'state')).state === 'playing');
    check('a stage starts in it (the menu\'s way with the mouse: aimed by moving it, as where the pointer cannot be held)', (await y(f, 'state')).state === 'playing', await y(f, 'state').then((st) => [st.state, st.look]));
    if (SHOTS) { await p.waitForTimeout(1500); await p.screenshot({ path: path.join(SHOTS, 'myzak_computer.png') }); }
    check('no page errors on a computer', errs.length === 0, errs.slice(0, 4));
    await ctx.close();
  }
  // ---- the wheel and the keys, the game held at its loading line (the site keeping back its engine and data: here a
  // software GPU drawing the game leaves the page round it too few frames to finish a scroll by its keys in, and nothing
  // could be seen either way; what keeps them in the frame is the page's own and there from the start). Over the page
  // they scroll it, and how long that takes to show sets how long to wait for a scroll that should not come; over the
  // game they do not, the game or its page holding the keys
  {
    const { ctx, p, f, errs } = await open({ viewport: { width: 1280, height: 800 } }, 'folder=slow');
    await f.waitForFunction(() => typeof Engine === 'function' && !!document.getElementById('st'), null, { timeout: 60000 });
    const sy = () => p.evaluate(() => scrollY);
    const still = async () => { let last = -1, same = 0; for (let n = 0; same < 3 && n < 100; n++) { const v = await sy(); same = v === last ? same + 1 : 0; last = v; await p.waitForTimeout(200); } };
    const top = async () => { for (let n = 0; n < 10; n++) { await still(); if ((await sy()) === 0) return; await p.evaluate(() => scrollTo(0, 0)); } };   // (a scroll run out, then the page back at its top)
    const KEYS = ['Space', 'ArrowDown', 'PageDown', 'End'];
    await top(); await p.mouse.click(12, 100); let t1 = Date.now(); await p.keyboard.press('PageDown');   // (the page has the keys)
    const keysScroll = await until(async () => (await sy()) > 0, 20000), keyLag = Date.now() - t1;
    await top(); await p.mouse.move(12, 400); t1 = Date.now(); await p.mouse.wheel(0, 300);   // (left of the frame)
    const wheelScrolls = await until(async () => (await sy()) > 0, 20000), lag = Date.now() - t1, wait = Math.max(2000, 3 * Math.max(lag, keyLag));
    await top();
    const fr = await p.evaluate(() => { const r = document.getElementById('f').getBoundingClientRect(); return [r.left + r.width / 2, r.top + r.height / 2]; });
    await p.mouse.move(fr[0], fr[1]); await p.mouse.wheel(0, 600); await p.waitForTimeout(wait);
    const afterWheel = await sy();
    await p.mouse.click(fr[0], fr[1]); const inGame = await f.evaluate(() => document.hasFocus() && document.activeElement.id);
    for (const k of KEYS) await p.keyboard.press(k); await p.waitForTimeout(wait);
    const afterKeys = await sy();
    await f.evaluate(() => document.activeElement.blur()); const inPage = await f.evaluate(() => document.hasFocus() && document.activeElement === document.body);
    for (const k of KEYS) await p.keyboard.press(k); await p.waitForTimeout(wait);
    const afterPageKeys = await sy();
    check('the wheel over the game and the keys in it (space, arrows, page down, end; the game, then its page holding them) leave the page round it where it was, where over the page they scroll it (ms for the page\'s keys and wheel to show; after the wheel, the keys, the keys again)',
      keysScroll && wheelScrolls && afterWheel === 0 && inGame === 'canvas' && afterKeys === 0 && inPage && afterPageKeys === 0, [keyLag, lag, afterWheel, afterKeys, afterPageKeys]);
    check('no page errors there', errs.length === 0, errs.slice(0, 4));
    for (const r of held.splice(0)) r.destroy();
    await ctx.close();
  }
  // ---- a phone on its side, then upright: the frame fills the screen
  {
    const { ctx, p, f, errs } = await open({ viewport: { width: 915, height: 412 }, deviceScaleFactor: 2, isMobile: true, hasTouch: true }, 'phone=1');
    const ok = await ready(f), st0 = ok ? await y(f, 'state') : {};
    check('on a phone it starts and plays by touch (no mouse look)', ok && st0.look === 'touch', [ok, st0.look]);
    let s = await fills(f);
    check('on its side, the game fills the screen (CSS width, height; the frame\'s; the canvas in pixels; the pixel ratio)', fit(s) && s[2] === 915 && s[3] === 412 && s[6] === 2, s);
    await y(f, 'start 1'); await until(async () => (await y(f, 'state')).state === 'playing');
    // a swipe where no control is, all the way (the controls' places at this size: [x, y, w, h] in the UI's units, here
    // turned into the page's)
    const lay = await y(f, 'touchlayout'), k = [915 / lay.size[0], 412 / lay.size[1]], SW = 12 * 14;
    const rects = Object.entries(lay).filter(([n, r]) => n !== 'size' && Array.isArray(r) && r.length === 4).map(([, r]) => [r[0] * k[0], r[1] * k[1], r[2] * k[0], r[3] * k[1]]);
    const free = [[0.52, 0.32], [0.45, 0.22], [0.55, 0.5], [0.4, 0.4]].map(([a, c]) => [915 * a, 412 * c]).find(([x, yy]) => !rects.some((r) => x + SW > r[0] - 30 && x < r[0] + r[2] + 30 && yy > r[1] - 30 && yy < r[1] + r[3] + 30));
    const yaw0 = (await y(f, 'state')).yaw, cdp = await ctx.newCDPSession(p);
    const [sx, sy] = free || [915 * 0.62, 412 * 0.32];
    await cdp.send('Input.dispatchTouchEvent', { type: 'touchStart', touchPoints: [{ x: sx, y: sy, id: 1 }] });
    for (let i = 1; i <= 12; i++) { await cdp.send('Input.dispatchTouchEvent', { type: 'touchMove', touchPoints: [{ x: sx + i * 14, y: sy, id: 1 }] }); await p.waitForTimeout(16); }
    await cdp.send('Input.dispatchTouchEvent', { type: 'touchEnd', touchPoints: [] }); await p.waitForTimeout(300);
    const yaw1 = (await y(f, 'state')).yaw;
    check('a finger swiped across the game (where none of its controls is) turns you', rects.length >= 6 && free !== undefined && Math.abs(yaw1 - yaw0) > 0.05, { controls: rects.length, at: free && free.map(Math.round), yaw: [+yaw0.toFixed(3), +yaw1.toFixed(3)] });
    if (SHOTS) { await p.waitForTimeout(1000); await p.screenshot({ path: path.join(SHOTS, 'myzak_phone.png') }); }
    await p.setViewportSize({ width: 412, height: 915 });
    await until(async () => { s = await fills(f); return fit(s) && s[2] === 412 && s[3] === 915; }, 15000);
    check('held upright, the game follows the screen', fit(s) && s[2] === 412 && s[3] === 915, s);
    check('no page errors on a phone', errs.length === 0, errs.slice(0, 4));
    await ctx.close();
  }
  // ---- a frame without an origin of its own: with CORS it starts; without, it says it could not
  {
    reqs.length = 0; missing.length = 0;
    const { ctx, f } = await open({ viewport: { width: 1280, height: 800 } }, 'sandbox=allow-scripts&folder=cors');
    const ok = await ready(f);
    check('in a frame sandboxed without allow-same-origin, from a site that sends its files with CORS, it starts too', ok, await f.evaluate(() => window.__yarrPage.failed));
    await ctx.close();
  }
  {
    const { ctx, f } = await open({ viewport: { width: 1280, height: 800 } }, 'sandbox=allow-scripts');
    const ok = await ready(f, 60000), said = await f.evaluate(() => window.__yarrPage.failed);
    check('there without CORS it cannot have its files, and says so instead of loading for ever', !ok && said.startsWith('시작하지 못했어요'), said);
    await ctx.close();
  }
  // ---- opened from the disk
  {
    const ctx = await b.newContext(), p = await ctx.newPage();
    await p.goto('file://' + path.join(dir, 'index.html'));
    await p.waitForFunction(() => window.__yarrPage && window.__yarrPage.failed, null, { timeout: 30000 }).catch(() => {});
    const said = await p.evaluate(() => window.__yarrPage.failed);
    check('opened from the disk (index.html double-clicked), it says to open it from the site instead', said.startsWith('이 게임은 웹 주소로'), said);
    await ctx.close();
  }
  await b.close(); site.close(); host.close(); fs.rmSync(dir, { recursive: true, force: true });
  ledger.save(); console.log(fails ? `${fails} FAILED` : 'ALL OK'); process.exit(fails ? 1 : 0);
})().catch((e) => { console.log('FAIL ' + (e && e.stack || e)); process.exit(1); });
