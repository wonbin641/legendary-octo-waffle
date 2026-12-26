// The ledger of test runs, tests/final/ledger.json, for the tests written for node (the web pages' and the server's), as
// tests/ledger.gd is for the Godot tests: every check a test tells goes in, as "suite|its name, every number in it written #":
// [runs that told it, runs that told it FAIL, the game's version when it was last told]. A FAIL goes in at once (a run
// that breaks off still leaves it), the rest when the test ends (save). The owner's rule (after 1.74.0, and from then on):
// a check that has run 50 times or more and never failed goes to the final test (tests/final/README.md); python3
// tools/final_tests.py tells which checks have earned it. Keep the file's format in step with tools/final_tests.py and
// tests/ledger.gd.
// Use: const { Ledger } = require('./ledger.js'); const ledger = new Ledger('web_sound'); ledger.note(name, ok) in check;
// ledger.save() at the end (save(true) in a final run). (From an ES module: createRequire(import.meta.url) to require it.)
'use strict';
const fs = require('fs'), path = require('path');

const BAR = 50;
const FILE = path.join(__dirname, 'final', 'ledger.json');
const LOCK = path.join(__dirname, 'final', '.ledger.lock');

const norm = (name) => String(name).replace(/[0-9]+(?:\.[0-9]+)*/g, '#');
const enc = (s) => '"' + String(s).replace(/[\\"\u0000-\u001f]/g, (c) => c === '\\' ? '\\\\' : c === '"' ? '\\"' : '\\u' + c.charCodeAt(0).toString(16).padStart(4, '0')) + '"';
const points = (s) => Array.from(s, (c) => c.codePointAt(0));
function byPoints(a, b) {   // (the order of the letters' code points, as Python and Godot sort, not of UTF-16 units)
  for (let i = 0; i < Math.min(a.length, b.length); i++) if (a[i] !== b[i]) return a[i] - b[i];
  return a.length - b.length;
}
function dump(data) {
  const keys = Object.keys(data).map((k) => [k, points(k)]).sort((x, y) => byPoints(x[1], y[1])).map((x) => x[0]);
  return '{\n' + keys.map((k) => `${enc(k)}: [${data[k][0]}, ${data[k][1]}, ${enc(data[k][2])}]`).join(',\n') + '\n}\n';
}
function version() {
  try { return /config\/version="([^"]*)"/.exec(fs.readFileSync(path.join(__dirname, '..', 'project.godot'), 'utf8'))[1]; } catch (e) { return ''; }
}
const nap = (ms) => Atomics.wait(new Int32Array(new SharedArrayBuffer(4)), 0, 0, ms);
function lock() {   // a directory, made by one at a time
  for (let i = 0; i < 500; i++) {
    try { fs.mkdirSync(LOCK); return; } catch (e) { if (e.code !== 'EEXIST') break; }
    try { if (Date.now() - fs.statSync(LOCK).mtimeMs > 30000) { fs.rmdirSync(LOCK); continue; } } catch (e) { /* gone meanwhile */ }
    nap(20);
  }
  fs.mkdirSync(LOCK, { recursive: true });
}
function unlock() { try { fs.rmdirSync(LOCK); } catch (e) { /* already gone */ } }
function load() {
  let text;
  try { text = fs.readFileSync(FILE, 'utf8'); } catch (e) { return {}; }
  let d;
  try { d = JSON.parse(text); } catch (e) { return null; }
  if (!d || typeof d !== 'object' || Array.isArray(d)) return null;
  const out = {};
  for (const [k, e] of Object.entries(d)) if (Array.isArray(e) && e.length >= 2) out[k] = [Math.trunc(e[0]), Math.trunc(e[1]), e.length > 2 ? String(e[2]) : ''];
  return out;
}
function add(entries) {   // key -> whether it failed in this run; the keys that have earned the final test now
  const keys = Object.keys(entries), earned = [];
  if (!keys.length) return earned;
  const v = version();
  lock();
  try {
    const data = load();
    if (data === null) { console.log(`the ledger ${FILE} does not read as JSON: nothing written to it (mend it, or take it back from git)`); return earned; }
    for (const k of keys) {
      const e = data[k] || [0, 0, v];
      data[k] = [e[0] + 1, e[1] + (entries[k] ? 1 : 0), v];
      if (data[k][0] >= BAR && data[k][1] === 0) earned.push(k);
    }
    const tmp = FILE + '.' + process.pid + '.tmp';
    fs.writeFileSync(tmp, dump(data));
    fs.renameSync(tmp, FILE);
  } finally { unlock(); }
  return earned;
}

class Ledger {
  constructor(suite) { this.suite = suite; this.told = new Map(); }
  note(name, ok) {
    const k = this.suite + '|' + norm(name);
    if (!ok && this.told.get(k) !== true) { this.told.set(k, true); add({ [k]: true }); }
    else if (!this.told.has(k)) this.told.set(k, false);
  }
  save(final = false) {
    const ok = {}, failed = [];
    for (const [k, f] of this.told) if (f) failed.push(k); else ok[k] = false;
    const earned = add(ok);
    if (final) {
      if (failed.length) console.log(`${failed.length} final checks failed: by the rule they go back to the everyday tests (python3 tools/final_tests.py)`);
      return failed;
    }
    if (earned.length) console.log(`${earned.length} checks have run ${BAR} times or more and never failed: they go to the final test (python3 tools/final_tests.py)`);
    return earned;
  }
}

module.exports = { Ledger, norm, dump, BAR, FILE };
