// 협동의 시험 (1.112.0, the owner's C-36): copies of the game itself, two or four of them on this computer, joined over a real line and
// played by the auto-player (tests/coop.gd is one copy), and what they saw held against each other:
//   GODOT=godot node godot/tests/coop_check.js [--only=1,3-1,four] [--jobs=2]      (every story, two at once: about ten minutes)
//   --relay: the same over the internet's relay, run here (node server/test/coop.test.mjs; server/node_modules must be there)
//   --relay=wss://coop.yarr07.workers.dev: over the real one
// A story is a stage played for some seconds by all of them, with things done at set moments (coop.gd's --do), and won. What must hold in
// every one: no script error; the same enemy in the same place on each copy; as many of them dead; the host's game cleared, paid and
// recorded with everybody's name; the friends' own games as they were, their guns too (each brings his own, 1.119.0, and every copy knows how
// they look; what a chest held is the host's), but for the coins each used of his own and what was handed over in the 내무반 (give: by the
// host to each before the stage; back: by each to him after it). That goes from account to account (1.120.0): in such a story each copy signs
// up on the account server's own code (server/src), run here (server/node_modules must be there). The rules without a second copy: run.tscn
// (-- --only=coop).
// To look at one by hand: tests/coop.sh
'use strict';
const fs = require('fs'), os = require('os'), path = require('path'), { spawn } = require('child_process');
const { Ledger } = require('./ledger.js');
const HERE = __dirname, ROOT = path.join(HERE, '..'), G = process.env.GODOT || 'godot';
const opt = Object.fromEntries(process.argv.slice(2).map((a) => { const m = /^--([a-z]+)(?:=(.*))?$/.exec(a); return m ? [m[1], m[2] === undefined ? '1' : m[2]] : [a, '1']; }));

// ---- the stories: the stage (its inner number), how many copies, how long, what is done when (second:whose:what), and what comes of it
const NEAR = [0.3, 1.2, 2.5], RUN = [0.6, 1.2, 2.5], FARLINE = [0.5, 1.8, 3.0], SKY = [3.0, 6.0, 12.0], NIGHT = [3.0, 9.0, 15.0];   // metres: half of all looks, 95 of 100, 99 of 100 (NIGHT: 최종장2's jets make nine metres in the twentieth of a second that a word on its way takes; RUN: where nearly all of them run at 5 to 7 m a second, half a metre is less than a tenth of a second)
// stage 6: a friend's warrior does on the other copy what his own has him do: as many blows (within three, or 15 of 100), his ultimate on for as long
// (within a second), his giant turret standing on both
const HANDS = (D) => [0, 1].every((s) => { const see = (d) => d.track.filter((t) => t.own && t.own[0][s]).map((t) => t.own[0][s]), a = see(D[s]), b = see(D[1 - s]), on = (l, i) => l.filter((w) => w[i] > 0).length, last = (l) => l[l.length - 1];
  return last(a)[3] > 4 && Math.abs(last(a)[3] - last(b)[3]) <= Math.max(3, 0.15 * last(a)[3]) && on(a, 5) > 0 && Math.abs(on(a, 5) - on(b, 5)) <= 4 && (last(a)[0] !== 'dwarf' || (on(a, 6) > 0 && Math.abs(on(a, 6) - on(b, 6)) <= 4)); });
// ...where the host's copy keeps the others (6-A, 6-2): what the realm wrote down of them, but for the falls of ours, which each copy says for itself, and the calling, which is the host's
// after the stage: in the 내무반 (8-2's barracks, 1.118.0), walking about, and so are all the others who are left
const HOME = (d) => { const h = d.back.home; return h[0] === 'playing' && h[1] === 29 && h[2] === '' && h[3] === h[4]; };
const BEFELL = (d) => d.notes.filter((n) => !(n[0] === 'down' && n[1] >= 0 && n[1] < 4) && n[0] !== 'watch' && n[0] !== 'summon').map((n) => n.slice(0, 2).join(' ')).sort().join(', ');
const UP = (d) => { const l = d.track.map((t) => t.own && t.own[0][d.me] ? t.own[0][d.me][1] : 1), down = l.indexOf(0); return down > 0 && l.indexOf(1, down) > 0; };
const S = [
  { key: '1', st: 1, n: 2, secs: 27, give: '30000,2', back: '10000,1', act: '4:1:die;6:1:coin;9:0:die;10.5:0:coin;12:1:pause;14:1:resume;17:0:slay;18.5:1:chest', coins: [1, 1], pays: 238000 },
  { key: '1-1', st: 6, n: 2, secs: 25, act: '14:0:slay;15.5:1:chest', pays: 238000 },
  { key: '1-2', st: 5, n: 2, secs: 25, act: '14:0:slay;15.5:0:chest', pays: 238000 },
  { key: '2', st: 2, n: 2, secs: 25, act: '14:0:slay;15.5:1:chest', pays: 238000, best: 2.25 },   // (a zombie's head hit before it ever got back up: the two half-as-much-agains multiply, alone too)
  { key: '2-1', st: 21, n: 2, secs: 34, act: '20:1:slay', pays: 400000, best: 2.25, bar: RUN },
  { key: '2-2', st: 22, n: 2, secs: 34, act: '20:0:slay;24:1:chest', pays: 200000, best: 2.25, bar: RUN },
  { key: '2-N', st: 23, n: 2, secs: 34, act: '6:0:wave;9:1:post:3;16:0:breach;18:0:coin;19:1:coin', endless: true, coins: [1, 1], bar: RUN },
  { key: '3', st: 3, n: 2, secs: 30, act: '3:0:ride:zebra;3.5:1:ride:zebra;8:0:off;9:0:open:0;10:0:open:9;17:0:slay;19:1:chest', pays: 308000 },
  { key: '3-1', st: 7, n: 2, secs: 28, act: '3:1:tower;9:0:stampede;16:0:slay', pays: 412800 },
  { key: '3-2', st: 8, n: 2, secs: 29, act: '9:0:open:all;16:0:slay;18:1:chest', pays: 458000 },
  { key: '4-1', st: 4, n: 2, secs: 27, act: '16:1:door', pays: 139600, some: true },   // (the first of them at the control room's door ends it: what is left stands there unpaid)
  { key: '4-2', st: 14, n: 2, secs: 33, act: '2:1:door;7:0:queen:wind;7:1:queen:wind;14:0:queen:call;14:1:queen:call;22:1:slay', pays: 58000 },   // (no chest: the queen bee is a boss on the way, she leaves the key of the main hall; to 1.118.0 somebody here went to look for one)
  { key: '4-3', st: 15, n: 2, secs: 51, act: '2:0:door;8:0:mite:spikes;8:1:mite:spikes;13:0:slay;14:1:hurt:40000;14.5:0:hurt:40000;25:1:die;25:0:hurt:40000;32:0:answer:spare', pays: 116000, some: true,
    has: ['응애, spared, goes to the host alone; and one who was down as its saucer broke stands again at the end', (own, D) => own[0][4] === true && own[1][4] === false && D[1].track[D[1].track.length - 1].me[2] === 1] },
  { key: '5', st: 9, n: 2, secs: 27, act: '3:0:by:rc,5;3:1:by:brick,6;10:0:by:brick,5;10:1:by:figure,6;17:1:slay', pays: 226800, own: true },
  { key: '5-1', st: 17, n: 2, secs: 34, act: '2:0:by:fruit,5;2:1:by:mugsaucer,6;9:0:by:hangul,6;9:1:by:panegg,5;15:0:by:cooker,9;15:1:by:cooker,10;24:1:slay', pays: 211600, own: true },
  { key: '5-2', st: 19, n: 2, secs: 27, act: '3:0:by:rc,5;3:1:by:figure,6;10:0:by:brick,5;10:1:by:soldier,6;17:0:slay', pays: 225200, own: true },
  { key: '5-3', st: 20, n: 2, secs: 38, act: '2:0:by:matryoshka,11;2:1:by:matryoshka,12;5:1:wake:origami;15:0:by:nutcracker,9;15:1:by:marionette,7;22:1:slay;25:1:slay;28:0:slay;31:1:slay;34:0:slay', pays: 245200, own: true },   // (the matryoshka's five shells, one after another)
  { key: 'f1', st: 25, n: 2, secs: 48, act: '1:0:crew;4:1:belt;7:0:wave:2;12:0:breach;14:0:coin;15:1:coin;19:0:wave:4;24:1:crew;26:1:seat;29:1:seat;34:0:last;34.5:1:slay;36:0:slay;38:1:slay', coins: [1, 1], pays: 383800, some: true, bar: SKY,
    has: ['the base falls for all of them at once and is held again when the first is up; what came down and how the base stands is the same on every copy, and each sits at a gun of his own', (own, D) => JSON.stringify(own[0][9]) === JSON.stringify(own[1][9]) && own[0][3] === own[1][3] && own[0][4] === own[1][4] && own[0][6] !== own[1][6] && D.every((d) => d.track.some((t) => t.st === 'cont') && Math.abs(d.track[d.track.length - 1].own[2] - own[0][2]) < 1.5)] },   // (최종장1: the first wave, then the third, the base fallen, the fifth)
  { key: 'f2', st: 30, n: 2, secs: 84, act: '1:1:flare;4:1:belt;6:0:flare;7:0:wave:1;12:0:breach;14:0:coin;15:1:coin;18:0:wave:2;26:1:crew;27:1:seat;30:1:seat;32:0:wave:4;38:1:flare;42:0:last', coins: [1, 1], pays: 377300, some: true, bar: NIGHT,
    has: ['every copy tells of the same parties, shows the flares each of us puts up and brings the 비호 in; the runway is lost for all of them at once and held again when the first is up; what came down and how the runway stands is the same, and each sits at a gun of his own', (own, D) => JSON.stringify(own[0][9]) === JSON.stringify(own[1][9]) && own[0][3] === own[1][3] && own[0][4] === own[1][4] && own[0][6] !== own[1][6] && own[0][10] === 3 && own[1][10] === 3 && own[0][11] === own[1][11] && own[0][11] > 4 && own.every((o) => o[5]) && own[0][12] && own[1][12] && D.every((d) => d.track.some((t) => t.st === 'cont') && Math.abs(d.track[d.track.length - 1].own[2] - own[0][2]) < 1.5)] },   // (최종장2's night, (다음 버전): the clock put on from part to part, to the end of the five minutes)
  { key: '6-1', st: 10, n: 2, secs: 40, race: 'dwarf', act: '2:0:by:archmage,8;2:1:by:archmage,10;5:0:ult;6:1:ult;18:1:men:1;19:1:fallen;24:0:hurt:9000;25:0:slay;28:0:slay;30:0:chest', pays: 243600,
    has: ["a friend's warrior does there what his own copy has him do, blows, turret and all; whoever has no warrior left looks on, and stands again for the end", (own, D) => HANDS(D) && D[1].track.some((t) => t.st === 'watch') && D[1].track[D[1].track.length - 1].me[2] === 1] },
  { key: '6-B', st: 16, n: 2, secs: 40, race: 'orc', act: '2:0:by:inquisitor,9;2:1:by:inquisitor,10;5:0:ult;6:1:ult;18:1:men:1;18.5:1:fallen;20:1:coin;24:0:hurt:9000;25:1:slay;28:0:slay;30:0:chest;31:1:slay', coins: [0, 1], pays: 208000,
    has: ["a friend's warrior does there what his own copy has him do; a coin of his raises his last one", (own, D) => HANDS(D) && D[1].track.some((t) => t.st === 'cont') && D[1].track[D[1].track.length - 1].me[2] === 1] },
  { key: '6-A', st: 13, n: 2, secs: 60, race: 'dwarf', act: '2:0:ult;3:1:ult;5:1:fallen;7:0:clear:1;8:0:clear:2;9:0:sec:3,8;9:1:sec:3,9;12:0:lord:karnok,wave_t,0;17:0:lord:karnok,hook_t,0;25:0:clear:3;28:0:sec:4,30;28:1:sec:4,30;32:0:lord:baal,bind_t,0;39:0:lord:baal,rift_t,0;44:0:lord:baal,hp,0.6;46:0:lord:baal,sun_t,0;52:0:clear:4', pays: 300000, best: 1,
    has: ["the demons are the host's: what befalls the party is the same on both copies; a fall takes one of the comebacks they share, and he is up again at the checkpoint", (own, D) => HANDS(D) && BEFELL(D[0]) === BEFELL(D[1]) && D[0].notes.some((n) => n[0] === 'raid' && n[1] === 'won') && own[0][2][1] > 0 && own.every((o) => o[1] === 15 - own[0][2][1] && o[2][1] === own[0][2][1]) && UP(D[1]), (D) => D.map((d) => BEFELL(d).slice(-300))] },
  { key: '6-2', st: 11, n: 2, secs: 52, race: 'elf', act: '14:0:by:orc,14;14.5:1:by:dwarf,14;16:0:ult;17:1:ult;22:1:fallen;33:0:hall:mine,0;35:1:fallen;42:0:hall:theirs,0;43:0:foes;44:0:foes', pays: 100000, best: 1,
    has: ["whom the landmarks call and what is left of these is the host's word, the same on both copies; the fallen is up again while ours stands, and looks on once it is down", (own, D) => HANDS(D) && BEFELL(D[0]) === BEFELL(D[1]) && JSON.stringify(own[0].slice(1, 3)) === JSON.stringify(own[1].slice(1, 3)) && UP(D[1]) && D[1].track.some((t) => t.own && t.own[6]), (D) => D.map((d) => BEFELL(d).slice(-300))] },
  { key: 'four', st: 1, n: 4, secs: 26, act: '5:3:die;5.5:3:giveup;8:2:leave;15:0:slay;17:1:chest', late: 60, lose: 2, pays: 238000, left: [2], bar: FARLINE,
    has: ['the line of itself lets none of what is sent go, however long the frames grow as the fight begins', (own, D) => D.every((d) => d.through === 32), (D) => D.map((d) => d.through)] },
  { key: 'lost', st: 1, n: 2, secs: 14, act: '4:0:die;4.5:0:giveup;7:1:die;7.5:1:giveup', lost: true },
];

const ledger = new Ledger('coop'); let fails = 0, told = 0;
function check(name, ok, info) { ledger.note(name, ok); told++; if (!ok) fails++; console.log((ok ? 'ok   ' : 'FAIL ') + name + (info !== undefined ? ' ' + JSON.stringify(info).slice(0, ok ? 420 : 2400) : '')); }
const nth = (a, k) => a.length ? a[Math.min(a.length - 1, Math.floor(a.length * k))] : 0;

let accounts = null;   // {url, db}: the account server, once a story needs it
const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'yarr07-coop-')); let port = 26100 + (process.pid % 300) * 8;
function copy(s, p, m, more) {
  const log = path.join(dir, `${s.key}-${m}.json`), out = path.join(dir, `${s.key}-${m}.txt`), home = path.join(dir, `home-${s.key}-${m}`); fs.mkdirSync(home, { recursive: true });
  const a = ['--headless', '--path', ROOT, 'res://tests/coop.tscn', '--', `--me=${m}`, `--n=${s.n}`, `--stage=${s.st}`, `--secs=${s.secs}`, `--port=${p}`, `--log=${log}`, '--immortal', `--do=${s.act}`].concat(s.give ? [`--accounts=${accounts.url}`, `--give=${s.give}`, `--back=${s.back}`] : [], s.race ? [`--race=${s.race}`] : [], s.late ? [`--late=${s.late}`, `--lose=${s.lose}`] : [], more);
  return new Promise((done) => {
    const f = fs.openSync(out, 'w'), c = spawn(G, a, { stdio: ['ignore', f, f], env: { ...process.env, XDG_DATA_HOME: home } }), t = setTimeout(() => c.kill('SIGKILL'), (s.secs + 160) * 1000);   // (what it takes to load and to walk home besides the fight itself; 80 to 1.118.0: beside another heavy test 2-1 and 2-2 had not begun by then)
    c.on('exit', (code) => { clearTimeout(t); fs.closeSync(f); let d = null; try { d = JSON.parse(fs.readFileSync(log, 'utf8')); } catch (e) { /* none: told below */ } done({ m, code, d, text: fs.readFileSync(out, 'utf8') }); });
  });
}

// ---- the same enemy at the same moment, on the host's copy and on another
function apart(a, b) {
  const at = new Map(a.track.map((t) => [t.q, t])), d = [], left = [];
  for (const t of b.track) {
    const o = at.get(t.q); if (!o) continue;
    left.push(Math.abs(t.left - o.left));
    for (const k in t.foes) { const f = t.foes[k], g = o.foes[k]; if (g) d.push(Math.hypot(f[0] - g[0], f[1] - g[1])); }
  }
  d.sort((x, y) => x - y); left.sort((x, y) => x - y);
  return { looks: d.length, mid: +nth(d, 0.5).toFixed(2), p95: +nth(d, 0.95).toFixed(2), p99: +nth(d, 0.99).toFixed(2), most: +(d[d.length - 1] || 0).toFixed(1), left: nth(left, 0.9) };
}

// ...and what a stage has of its own (coop.gd's _own: the walls they build, the king, the clouds, how many of a kind are at what): in how many of
// the looks some of it had been at odds for a whole second on end (four looks: a word on its way takes a tenth of that), and what
function odds(a, b) {
  const at = new Map(a.track.filter((t) => t.own).map((t) => [t.q, t])), run = {}, which = {}; let n = 0, long = 0;
  const flat = (l) => Object.assign({}, ...l.slice(1).map((v, i) => (v && typeof v === 'object' && !Array.isArray(v) ? v : { [i + 1]: v })));
  const same = (u, v) => (typeof u === 'number' && typeof v === 'number' && (Math.min(u, v) > 200 || u % 1 || v % 1) ? Math.abs(u - v) <= Math.max(0.15, 0.05 * Math.max(u, v)) : JSON.stringify(u) === JSON.stringify(v));   // (a health that goes down all the time)
  for (const t of b.track) {
    const o = at.get(t.q); if (!o || !t.own || t.st !== 'playing' || o.st !== 'playing') continue;
    const x = flat(o.own), y = flat(t.own); let late = false; n++;
    for (const k of new Set([...Object.keys(x), ...Object.keys(y), ...Object.keys(run)])) { run[k] = same(x[k], y[k]) ? 0 : (run[k] || 0) + 1; if (run[k] >= 4) { late = true; which[k] = Math.max(which[k] || 0, run[k]); } }
    long += late;
  }
  return [n, +(long / Math.max(1, n)).toFixed(2), which];
}

async function story(s, more) {
  const p = port; port += 8; const L = await Promise.all(Array.from({ length: s.n }, (_, m) => copy(s, p, m, more)));
  const who = `협동 · ${s.key}${more.length ? ' over the relay' : ''}: `, bad = [];
  for (const c of L) {
    for (const l of c.text.split('\n')) if (/SCRIPT ERROR|Parse Error|never met/.test(l)) bad.push([c.m, l.slice(0, 200)]);
    if (!c.d) bad.push([c.m, 'wrote nothing', c.code]);
  }
  check(who + `${s.n} copies of the game meet, play it together and end, with no script error on any`, bad.length === 0, bad.length ? bad.slice(0, 6) : L.map((c) => [c.d.state, c.d.result, c.d.work.mean]));
  if (L.some((c) => !c.d || !c.d.track.length)) return;
  L.sort((x, y) => x.d.me - y.d.me); const D = L.map((c) => c.d), h = D[0], gone = new Set(L.filter((c) => (s.left || []).includes(c.m)).map((c) => c.d.me));   // (by the seats they came to have: the others may have got to the door in another order)
  const A = D.slice(1).filter((d) => !gone.has(d.me)).map((d) => apart(h, d)), bar = s.bar || NEAR;
  check(who + 'the same enemy stands in the same place on every copy' + (s.late ? ` on a line ${s.late} ms late with ${s.lose} of 100 lost` : '') + ` (half of all looks within ${bar[0]} m, 95 of 100 within ${bar[1]}, 99 within ${bar[2]}), and as many of them are left`, A.every((a) => a.looks > 200 && a.mid <= bar[0] && a.p95 <= bar[1] && a.p99 <= bar[2] && a.left <= 2), A);
  const own = D.map((d) => { const o = d.track.filter((t) => t.own); return o.length ? o[o.length - 1].own : null; }), two = (t) => (t || '0,0').split(',').map(Number), given = two(s.give), back = two(s.back), used = s.lost ? Array(s.n).fill(0) : s.coins || Array(s.n).fill(0);
  const mine = D.slice(1).map((d) => [d.after.money - d.before.money === given[0] - back[0], d.after.cleared.length, d.before.coins - d.after.coins === (used[d.me] || 0) - given[1] + back[1], Object.keys(d.after.rec).length, d.after.away, JSON.stringify(d.before.guns) === JSON.stringify(d.after.guns)]);   // (his own money and coins: what the host gave him there and he gave back, less the coins he used)
  const host = [h.after.money - h.before.money + (s.n - 1) * (given[0] - back[0]), h.before.coins - h.after.coins === used[0] + (s.n - 1) * (given[1] - back[1])];
  const untouched = mine.every((m) => m[0] && m[1] === 0 && m[2] && m[3] === 0 && m[4] === false && m[5]);
  if (s.give) {   // (and by the server's own books: who, to whom, how much)
    const rows = (await accounts.db.prepare('SELECT giver, taker, won + wgot AS won, free + got AS coin, cash + tcash + buy + tbuy AS bought FROM gives WHERE giver LIKE ?1 ORDER BY at').bind(`copy_${p}_%`).all()).results.map((r) => [r.giver, r.taker, r.won, r.coin, r.bought]), want = [...D.slice(1).map((d) => [h.id, d.id, given[0], given[1], 0]), ...D.slice(1).map((d) => [d.id, h.id, back[0], back[1], 0])];
    check(who + 'what one handed another in the 내무반 went from account to account, by the server: as much, once, and nothing else (1.120.0)', h.id === `copy_${p}_0` && JSON.stringify(rows.sort()) === JSON.stringify(want.sort()), [rows, want]);
  }
  const chest = /:chest\b/.test(s.act), looks = D.every((d) => D.every((o) => !d.back.seats[o.me] || gone.has(o.me) || gone.has(d.me) || JSON.stringify(d.back.seats[o.me].look) === JSON.stringify(o.look))), fits = h.after.guns[0].length === h.before.guns[0].length + (chest && !s.lost ? 1 : 0);
  if (s.lost) {
    check(who + 'everybody down and out of coins or of heart: lost for all of them at once, nothing cleared, and all of them stand in the 내무반 together', D.every((d) => d.result !== 'clear' && d.back.state === 'room' && HOME(d)) && h.after.cleared.length === 0 && untouched, [D.map((d) => [d.state, d.result, d.back.state, d.back.home]), mine]); return;
  }
  const spent = used.reduce((x, y) => x + y, 0), paid = host[0], names = Object.entries(h.after.crew).filter(([k]) => k !== 'who').map(([, v]) => v);
  if (s.own) { const K = D.slice(1).map((d) => odds(h, d)); check(who + 'what the toys are at, the walls they build and all else of the room is the same on every copy: none of it is at odds for a second on end (but for one look of twenty at most)', K.every((k) => k[0] > 60 && k[1] <= 0.05), K); }
  if (s.has) check(who + s.has[0], s.has[1](own, D), s.has[2] ? s.has[2](D) : [own, D.map((d) => d.track[d.track.length - 1].me)]);
  if (s.endless) {
    check(who + 'the wall falls for all of them at once, and stands again when the first is up; each wave is the same one on every copy, and each has the coins he used himself fewer', D.every((d) => d.conts === spent || d.me > 0) && host[1] && JSON.stringify(own[0].slice(4, 6)) === JSON.stringify(own[1].slice(4, 6)) && own[0][4] > 0 && untouched, [own.map((o) => o.slice(0, 7)), h.before.coins, h.after.coins, h.conts, mine]); return;
  }
  check(who + `won for all of them, and the host's game alone has it: cleared, paid (no more than one alone could have had, ${s.some ? 'something of ' : ''}${s.pays} to ${s.best || 1.5} times that with every head hit), the record with everybody's name and coins; the others' own games are as they were${chest ? " (what the chest held is the host's)" : ''}, but for the coins each used of his own${s.give ? ' and what was handed over in the 내무반, before it and after' : ''}; and all of them stand in the 내무반 together`,
    D.filter((d) => !gone.has(d.me)).every((d) => d.result === 'clear' && HOME(d)) && h.after.cleared.includes(s.st) && paid >= (s.some ? 1 : s.pays * 0.97) && paid <= s.pays * (s.best || 1.5) && host[1] && Object.keys(h.after.rec).length === 1 && names.length === 1 && untouched && looks && fits,
    [D.map((d) => [d.state, d.result, d.back.home]), paid, h.before.coins, h.after.coins, h.after.crew, mine, looks, h.after.guns[0]]);
}

(async () => {
  const only = opt.only ? opt.only.split(',') : null, todo = S.filter((s) => !only || only.includes(s.key)); let more = [], relay = null;
  if (/^wss?:/.test(opt.relay || '')) more = [`--relay=${opt.relay}`];
  else if (opt.relay) {
    const at = 8790 + (process.pid % 100); relay = spawn('node', [path.join(ROOT, '..', 'server', 'test', 'coop.test.mjs'), `--serve=${at}`], { stdio: 'ignore' }); more = [`--relay=ws://127.0.0.1:${at}`];
    for (let i = 0; i < 60; i++) { await new Promise((r) => setTimeout(r, 500)); try { if ((await fetch(`http://127.0.0.1:${at}/`)).ok) break; } catch (e) { /* not up yet */ } }
  }
  if (todo.some((s) => s.give)) {
    const { startServer } = await import(require('url').pathToFileURL(path.join(ROOT, '..', 'server', 'test', 'server.test.mjs')).href), { mf, db } = await startServer({ options: { host: '127.0.0.1', port: 0 } });
    accounts = { mf, db, url: `http://127.0.0.1:${(await mf.ready).port}` };
  }
  let room = Math.max(2, 2 * parseInt(opt.jobs || '2', 10)); const wait = []; const t0 = Date.now();   // (copies at once: as many as the computer has cores for)
  const take = async (k) => { while (room < k) await new Promise((r) => wait.push(r)); room -= k; }, give = (k) => { room += k; wait.splice(0).forEach((r) => r()); };
  await Promise.all(todo.map(async (s) => { const k = Math.min(s.n, Math.max(2, 2 * parseInt(opt.jobs || '2', 10))); await take(k); try { await story(s, more); } finally { give(k); } }));
  if (relay) relay.kill();
  if (accounts) await accounts.mf.dispose();
  ledger.save(); console.log(`${todo.length} stories, ${told} checks in ${Math.round((Date.now() - t0) / 1000)} s: ${fails === 0 && told > 0 ? 'COOP: ALL OK' : `COOP: ${fails} FAILED (logs in ${dir})`}`);
  if (fails === 0) fs.rmSync(dir, { recursive: true, force: true });
  process.exit(fails === 0 && told > 0 ? 0 : 1);
})();
