// Stage 1's Ultra textures, baked from the owner's file (1.82.0): the textures stage1-map-ultra.html paints on its canvases
// at load, saved as PNG files the game takes in (pack.py turns them into godot/art/stage1/).
//
//   node tools/stage1_ultra/bake.js [out_dir]          (out_dir: build/stage1_ultra/png by default)
//
// The page runs as it is in headless Chromium, with two changes made on the way in and nothing else:
//   - its system fonts (Segoe UI, Consolas, sans-serif: whatever the computer has) become the game's own bundled fonts
//     (Black Han Sans for the heavy owner keys and the "07", IBM Plex Mono for the codes, IBM Plex Sans KR for the small
//     print), loaded before any canvas is painted;
//   - at its end it hands its textures out (window.__bake).
// three.js r128 comes from the browser game's own copy (src/three.min.js); every other request is refused. The canvases
// draw from the page's own seeded generator (mulberry32, 20261217), so every bake gives the same pictures.
const fs = require('fs');
const path = require('path');
const { chromium } = require('playwright');

const REPO = path.resolve(__dirname, '../..');
const SRC = path.join(__dirname, 'stage1-map-ultra.html');
const OUT = path.resolve(process.argv[2] || path.join(REPO, 'build/stage1_ultra/png'));

const FONTS = {
  '/local/heavy.ttf': 'godot/fonts/blackhansans_BlackHanSans-Regular.ttf',
  '/local/mono.ttf': 'godot/fonts/ibmplexmono_IBMPlexMono-SemiBold.ttf',
  '/local/sans.ttf': 'godot/fonts/ibmplexsanskr_IBMPlexSansKR-Bold.ttf',
};
const FONT_CSS = `<style>
@font-face { font-family: "YardHeavy"; src: url(http://viewer.test/local/heavy.ttf); font-weight: 100 900; }
@font-face { font-family: "YardMono"; src: url(http://viewer.test/local/mono.ttf); font-weight: 100 900; }
@font-face { font-family: "YardSans"; src: url(http://viewer.test/local/sans.ttf); font-weight: 100 900; }
</style>`;

function page_source() {
  let s = fs.readFileSync(SRC, 'utf8');
  const swap = (a, b) => {
    const n = s.split(a).length - 1;
    if (n === 0) throw new Error('not in the page: ' + a);
    s = s.split(a).join(b);
    return n;
  };
  // the fonts: every family list the canvases ask for, mapped to the game's own
  swap('system-ui, "Segoe UI", sans-serif', '"YardHeavy"');
  swap('ui-monospace, SFMono-Regular, Menlo, Consolas, monospace', '"YardMono"');
  swap('ui-monospace, monospace', '"YardMono"');
  swap("'bold 20px sans-serif'", "'bold 20px \"YardSans\"'");
  swap("'bold 13px sans-serif'", "'bold 13px \"YardSans\"'");
  swap('</head>', FONT_CSS + '\n</head>');
  // the page's code starts once the three fonts are in (a canvas painted before that draws in a fallback font)
  swap('<script>\n(function () {', '<script>\nPromise.all(["900 94px YardHeavy", "700 22px YardMono", "bold 13px YardSans"].map((f) => document.fonts.load(f))).then(function () {');
  swap('})();\n</script>', '});\n</script>');
  // and hands its textures out once the yard is built
  swap('const built = buildStage();', 'const built = buildStage();\nwindow.__bake = { asphaltMaps, snowAsphaltMaps, concreteMaps, crateMaps, sideBumpCache, sideRoughCache, roofTexCache, roofBumpTex, doorBumpTex, doorRoughTex, poolTex, bulbHaloTex, redHaloTex, flakeTex, scene, CONT_COLORS, OWNERS, built };');
  // and says how far its own generator (FX) had gone when the night round the yard drew from it: the game draws the
  // city, the stars, the ship's deck and its bridge windows from the same numbers (YardUltra.FX_AT)
  swap('const FX = mulberry(20261217);', 'const FX = (function () { const f = mulberry(20261217); const g = function () { g.n++; return f(); }; g.n = 0; return g; })();');
  swap('(function buildBackdrop() {', '(function buildBackdrop() {\n  window.__fx = { city: FX.n };');
  swap('  /* Moon sprite */', '  window.__fx.moon = FX.n;\n  /* Moon sprite */');
  swap('  let n = 0;\n  for (let z = -100;', '  let n = 0;\n  window.__fx.deck = FX.n;\n  for (let z = -100;');
  swap('  const bridgeWin = [];', '  window.__fx.bridge = FX.n;\n  const bridgeWin = [];');
  swap('  const bw = new THREE.BufferGeometry();', '  window.__fx.end = FX.n;\n  const bw = new THREE.BufferGeometry();');
  // (1.83.0) and where its mist motes began and ended (1-1 and 1-2 draw them: YardUltra.motes)
  swap('const moteCount = 340;', 'window.__fx.motes = FX.n;\nconst moteCount = 340;');
  swap('const motes = new THREE.Points(moteGeo, moteMat);', 'window.__fx.motesEnd = FX.n; window.__motes = { pos: motePos.slice(), vel: moteVel.slice() };   // (copies: the page moves its motes every frame)\nconst motes = new THREE.Points(moteGeo, moteMat);');
  return s;
}

(async () => {
  fs.mkdirSync(OUT, { recursive: true });
  const html = page_source();
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: 320, height: 200 }, deviceScaleFactor: 1 });
  const errors = [];
  page.on('pageerror', (e) => errors.push(String(e)));
  await page.route('**/*', (route) => {
    const u = route.request().url();
    if (u === 'http://viewer.test/') return route.fulfill({ contentType: 'text/html', body: html });
    if (u.includes('/three') && u.endsWith('three.min.js')) return route.fulfill({ contentType: 'text/javascript', body: fs.readFileSync(path.join(REPO, 'src/three.min.js')) });
    for (const k in FONTS) if (u === 'http://viewer.test' + k) return route.fulfill({ contentType: 'font/ttf', body: fs.readFileSync(path.join(REPO, FONTS[k])) });
    return route.abort();
  });
  await page.goto('http://viewer.test/');
  await page.waitForFunction(() => !!window.__bake, null, { timeout: 120000 });
  if (errors.length) throw new Error('the page failed: ' + errors.join('\n'));
  const fonts = await page.evaluate(() => ['900 94px YardHeavy', '700 22px YardMono', 'bold 13px YardSans'].map((f) => document.fonts.check(f)));
  if (fonts.includes(false)) throw new Error('a font did not load: ' + JSON.stringify(fonts));

  const got = await page.evaluate(() => {
    const B = window.__bake, out = {}, info = { batches: [] };
    const png = (img) => img.toDataURL('image/png');
    const put = (name, tex) => { out[name] = png(tex.image); };
    put('asphalt_color', B.asphaltMaps.map); put('asphalt_rough', B.asphaltMaps.roughnessMap); put('asphalt_bump', B.asphaltMaps.bumpMap);
    put('snow_color', B.snowAsphaltMaps.map); put('snow_rough', B.snowAsphaltMaps.roughnessMap); put('snow_bump', B.snowAsphaltMaps.bumpMap);
    put('concrete_color', B.concreteMaps.map); put('concrete_bump', B.concreteMaps.bumpMap);
    put('crate_color', B.crateMaps.map); put('crate_bump', B.crateMaps.bumpMap);
    put('side_bump_long', B.sideBumpCache.L); put('side_bump_short', B.sideBumpCache.S);
    put('side_rough_long', B.sideRoughCache.L); put('side_rough_short', B.sideRoughCache.S);
    put('roof_bump', B.roofBumpTex); put('door_bump', B.doorBumpTex); put('door_rough', B.doorRoughTex);
    put('glow_pool', B.poolTex); put('glow_bulb', B.bulbHaloTex); put('glow_red', B.redHaloTex); put('glow_flake', B.flakeTex);
    const roofColor = (tex) => Object.keys(B.roofTexCache).find((c) => B.roofTexCache[c] === tex);
    B.scene.traverse((o) => {
      if (o.isInstancedMesh && Array.isArray(o.material) && o.material.length === 6) {   // a batch of containers: [door, door, top, top, side, side]
        const long = o.geometry.parameters.width > 10 ? 1 : 0, ci = B.CONT_COLORS.indexOf(roofColor(o.material[2].map));
        const key = ci + '_' + long;
        out['side_' + key] = png(o.material[4].map.image);
        if (!out['door_' + ci]) out['door_' + ci] = png(o.material[0].map.image);
        if (!out['roof_' + ci]) out['roof_' + ci] = png(o.material[2].map.image);
        info.batches.push({ key, count: o.count });
      }
      if (o.isMesh && o.geometry && o.geometry.parameters && o.geometry.parameters.width === 10 && o.geometry.parameters.height === 5 && o.material.map) out.stencil_07 = png(o.material.map.image);
      if (o.isSprite && o.scale.x === 68) out.moon = png(o.material.map.image);
    });
    info.built = B.built;
    // the night as the file drew it, to hold the game's to (run.gd: "ultra night"): the generator's counts, the lit
    // windows, the stars in their three colours, the ship's deck boxes and its bridge windows
    const night = { fx: window.__fx };
    const p3 = (a, i) => [a[i * 3], a[i * 3 + 1], a[i * 3 + 2]].map((v) => Math.round(v * 1000) / 1000);
    B.scene.traverse((o) => {
      if (o.isPoints && o.material.color && !o.material.vertexColors) {
        const hex = o.material.color.getHexString(), a = o.geometry.attributes.position.array, n = a.length / 3;
        if (hex === 'ffc67d' || hex === 'bcd8ff' || hex === 'fff1c9') night[hex] = { count: n, first: p3(a, 0), last: p3(a, n - 1) };
      }
      if (o.isPoints && o.material.vertexColors && o.geometry.attributes.position.count === 1100) {
        const c = o.geometry.attributes.color.array, k = [0, 0, 0];
        for (let i = 0; i < 1100; i++) k[c[i * 3] < 0.8 ? 0 : (c[i * 3 + 1] > 0.9 ? 1 : 2)]++;
        night.stars = { blue: k[0], white: k[1], warm: k[2], first: p3(o.geometry.attributes.position.array, 0) };
      }
      if (o.isInstancedMesh && o.geometry.parameters && o.geometry.parameters.depth === 12.19) {
        const m = o.instanceMatrix.array, c = o.instanceColor.array, at = (i) => [m[i * 16 + 12], m[i * 16 + 13], m[i * 16 + 14]].map((v) => Math.round(v * 1000) / 1000);
        const col = (i) => Math.round(c[i * 3] / 0.82 * 255).toString(16).padStart(2, '0') + Math.round(c[i * 3 + 1] / 0.82 * 255).toString(16).padStart(2, '0') + Math.round(c[i * 3 + 2] / 0.82 * 255).toString(16).padStart(2, '0');
        night.deck = { count: o.count, first: at(0), last: at(o.count - 1), colours: Array.from({ length: 8 }, (_, i) => col(i)) };
      }
      if (o.isMesh && !o.isInstancedMesh && o.material && o.material.isMeshBasicMaterial && o.material.fog === false && o.material.color.r < 0.02 && o.material.color.b < 0.04 && o.geometry.attributes.position.count > 100) {
        o.geometry.computeBoundingBox();
        const bb = o.geometry.boundingBox;
        night['city_' + (o.material.color.r < 0.008 ? 'a' : 'b')] = { vertices: o.geometry.attributes.position.count, min: [bb.min.x, bb.min.y, bb.min.z].map((v) => Math.round(v * 1000) / 1000), max: [bb.max.x, bb.max.y, bb.max.z].map((v) => Math.round(v * 1000) / 1000) };
      }
    });
    // (1.83.0) the mist motes as the file starts them: the first and the last, where and how fast
    const mp = window.__motes.pos, mv = window.__motes.vel, mn = mp.length / 3;
    night.motes = { count: mn, first: [p3(mp, 0), p3(mv, 0)], last: [p3(mp, mn - 1), p3(mv, mn - 1)] };
    info.night = night;
    return { out, info };
  });
  for (const [name, url] of Object.entries(got.out)) fs.writeFileSync(path.join(OUT, name + '.png'), Buffer.from(url.split(',')[1], 'base64'));
  fs.writeFileSync(path.join(OUT, 'bake.json'), JSON.stringify(got.info, null, 1));
  console.log(Object.keys(got.out).length + ' pictures to ' + OUT);
  console.log(JSON.stringify(got.info));
  await browser.close();
})().catch((e) => { console.error(e); process.exit(1); });
