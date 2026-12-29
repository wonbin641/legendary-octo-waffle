// Checks what friends hand each other (1.120.0, src/give.js) in the same runtime as server.test.mjs: that it moves once and whole,
// that nothing made up can go beyond what can be counted and the day's limits, and that what was bought never grows. Run with the
// rest: npm test (in server/)
import { randomBytes } from "node:crypto";

const newId = () => "y791fe" + randomBytes(10).toString("hex"), newOrder = () => "y7" + randomBytes(12).toString("hex");
const js = JSON.stringify, sum = (m) => Object.values(m || {}).reduce((a, b) => a + b, 0);
const today = () => Math.floor((Date.now() / 1000 + 9 * 3600) / 86400);

export async function giveChecks({ check, final_check, startServer, keyOf }) {
  const { mf, db } = await startServer();
  let n = 0;
  const call = async (method, p, body, token) => {
    const r = await mf.dispatchFetch("https://api.example" + p, {
      method, headers: { "cf-connecting-ip": "198.51.100." + (1 + (n++ % 200)), ...(body !== undefined ? { "content-type": "application/json" } : {}), ...(token ? { authorization: "Bearer " + token } : {}) },
      body: body !== undefined ? js(body) : undefined,
    });
    let j = null;
    try { j = JSON.parse(await r.text()); } catch {}
    return { status: r.status, j };
  };
  const PW = "hand it over", tok = {}, rev = {};
  const join = async (...ids) => { for (const id of ids) { tok[id] = (await call("POST", "/register", { id, key: keyOf(id, PW) })).j.token; rev[id] = 0; } };
  const give = (from, to, what, more = {}) => call("POST", "/give", { id: newId(), to, ...what, ...more }, tok[from]);
  const word = (r) => r.status + (r.j.error || "");
  const look = async (from, to) => (await call("GET", "/give?to=" + to, undefined, tok[from])).j;
  const coin = async (id) => (await call("GET", "/save", undefined, tok[id])).j.save.data.coin || {};
  const put = async (id, data) => { const r = await call("PUT", "/save", { data, base: rev[id] }, tok[id]); rev[id] = r.j.rev; return r.j; };
  const rec = (more = {}) => ({ money: 5, coin: { d0: 20803, use: {}, ...more } });
  const bought = async (id, user, kind, kept, created, mode = "live") => db.prepare("INSERT INTO orders (id, user, coins, kept, cur, amount, mode, state, created, updated, kind, paid) VALUES (?1, ?2, ?3, ?3, 'KRW', '1', ?6, 'paid', ?5, ?5, ?4, ?5)").bind(id, user, kept, kind, created, mode).run();
  await join("host_1", "pal_2", "pal_3", "pal_4", "far_5");
  for (const id of ["host_1", "pal_2", "pal_3", "pal_4"]) await put(id, rec());

  // ---- who may, and what is a hand-over at all
  const no = [(await call("GET", "/give?to=pal_2")).status, (await call("POST", "/give", { id: newId(), to: "pal_2", won: 1 })).status, (await call("GET", "/give/" + newId())).status, (await call("GET", "/gives")).status];
  const bad = [];
  for (const b of [{}, { id: "abc", to: "pal_2", won: 1 }, { id: newOrder().replace(/^y7..../, "y70000"), to: "pal_2", won: 1 }, { id: newId(), to: "x", won: 1 }, { id: newId(), to: "pal_2" }, { id: newId(), to: "pal_2", won: 0, free: 0 },
    { id: newId(), to: "pal_2", won: -5 }, { id: newId(), to: "pal_2", won: 1.5 }, { id: newId(), to: "pal_2", free: "3" }, { id: newId(), to: "pal_2", won: 1e15 }, { id: newId(), to: "pal_2", won: -5, free: 5 }])
    bad.push((await call("POST", "/give", b, tok.host_1)).status);
  const self = await give("host_1", "Host_1 ", { won: 1 }), nobody = await give("host_1", "nobody_x", { won: 1 }), who = await call("GET", "/give?to=nobody_x", undefined, tok.host_1), me = await call("GET", "/give?to=host_1", undefined, tok.host_1);
  check("1.120.0: handing over is between two accounts that are there, both of them signed in, in whole numbers above nothing",
    no.join() === "401,401,401,401" && bad.every((x) => x === 400) && word(self) === "400self" && word(nobody) === "404who" && word(who) === "404who" && word(me) === "400self", [no, bad, self, nobody, who, me]);

  // ---- once and whole
  const l0 = await look("host_1", "pal_2"), g1 = newId(), what = { id: g1, to: "Pal_2", won: 300000, free: 2 };
  const a1 = await call("POST", "/give", what, tok.host_1), a2 = await call("POST", "/give", what, tok.host_1), l1 = await look("host_1", "pal_2");
  const c1 = await coin("host_1"), c2 = await coin("pal_2");
  check("1.120.0: what is handed over is the other's at once, by the server's word in both saves (the free coins gone as if used, which every earlier game counts), and what may still go today is less by it",
    js(l0) === js({ give: { won: 1000000, coin: 5 }, take: { won: 3000000, coin: 15 }, test: false }) && a1.status === 200 && a1.j.from === "host_1" && a1.j.to === "pal_2" && a1.j.won === 300000 && a1.j.free === 2 && a1.j.at > 1.7e12
      && js(a1.j.coin.wgave) === js({ ace: 300000 }) && js(a1.j.coin.gave) === js({ ace: 2 }) && js(c1.use) === js({ ace: 2 }) && js(c1.wgave) === js({ ace: 300000 }) && !("gave" in c1) && !("got" in c1)
      && js(c2.got) === js({ ace: 2 }) && js(c2.wgot) === js({ ace: 300000 }) && js(c2.use) === "{}" && !("wgave" in c2) && js(l1) === js({ give: { won: 700000, coin: 3 }, take: { won: 2700000, coin: 13 }, test: false }), [l0, a1, c1, c2, l1]);
  const other = await call("POST", "/give", { ...what, free: 3 }, tok.host_1), stolen = await call("POST", "/give", { ...what, to: "pal_3" }, tok.pal_2);
  const his = await call("GET", "/give/" + g1, undefined, tok.pal_2), mine = await call("GET", "/give/" + g1, undefined, tok.host_1), none = await call("GET", "/give/" + g1, undefined, tok.far_5);
  check("1.120.0: asked twice under one name (the answer not heard) it is done once and answered the same; the name is no use for anything else, and only the two hear of it",
    a2.status === 200 && js(a2.j) === js(a1.j) && word(other) === "409taken" && word(stolen) === "409taken" && his.status === 200 && js(his.j.coin.got) === js({ ace: 2 }) && his.j.from === "host_1" && mine.status === 200
      && js(mine.j.coin.gave) === js({ ace: 2 }) && none.status === 404, [a2.status, other, stolen, his.j, none.status]);
  const L1 = (await call("GET", "/gives", undefined, tok.host_1)).j, L2 = (await call("GET", "/gives", undefined, tok.pal_2)).j;
  check("1.120.0: each of the two can ask for the list of what changed hands: with whom, how much, when, and the sums of it all",
    js(L1) === js({ gives: [{ id: g1, way: "to", who: "pal_2", won: 300000, coin: 2, test: false, at: a1.j.at }], all: { to: { won: 300000, coin: 2 }, from: { won: 0, coin: 0 } } })
      && js(L2) === js({ gives: [{ id: g1, way: "from", who: "host_1", won: 300000, coin: 2, test: false, at: a1.j.at }], all: { to: { won: 0, coin: 0 }, from: { won: 300000, coin: 2 } } }), [L1, L2]);

  // ---- handed on: out of what came, no more than that
  const on = [];
  for (const [w, used] of [[{ got: 3 }, {}], [{ got: 2 }, { got: 1 }], [{ got: 1, wgot: 300001 }, {}], [{ got: 1, wgot: 100000 }, { got: 1, wgot: 200000 }], [{ got: 1 }, { got: 1 }], [{ wgot: 1 }, { wgot: 200000 }]]) on.push(word(await give("pal_2", "far_5", w, { used })));
  await put("far_5", rec());
  const p2 = await coin("pal_2"), p5 = await coin("far_5"), l2 = await look("pal_2", "far_5");
  check("1.120.0: what a friend handed over can be handed on, as much as is left of it unused and no more, and it counts in the day's limit",
    on.join() === "409short,409short,409short,200,409short,409short" && js(p2.got) === js({ ace: 1 }) && js(p2.wgot) === js({ ace: 200000 }) && !("ace" in p2.use) && js(p5.got) === js({ ace: 1 }) && js(p5.wgot) === js({ ace: 100000 }) && js(l2.give) === js({ won: 900000, coin: 4 }), [on, p2, p5, l2]);

  // ---- nothing made up
  await put("pal_3", rec({ use: { ace: -500, a: 1 }, got: { x: 99999, ace: 99999 }, wgot: { x: 9e9 }, wgave: {}, buy: { [newOrder()]: 500 }, cash: { [newOrder()]: 5e6 }, tbuy: { [newOrder()]: 5 } }));
  const forged = await coin("pal_3"), lie = [];
  for (const w of [{ buy: 1 }, { cash: 1 }, { got: 1 }, { wgot: 1 }, { tbuy: 1 }, { tcash: 1 }]) lie.push(word(await give("pal_3", "pal_4", w, { used: { buy: -500, cash: -1e9, got: -7, wgot: -7e9 } })));
  check("1.120.0: coins and money written into a save by hand are nothing to the server: they are in no save it keeps, and none of them can be handed over",
    js(forged) === js({ d0: 20803, use: { a: 1 } }) && lie.join() === "409short,409short,409short,409short,403test,403test", [forged, lie]);
  await join("free_1", "free_2", "free_3");
  const D = today(), days = [];
  await put("free_1", { money: 5, coin: { d0: D - 2, use: { a: 5 } } });   // (five at first, two days since, five used: two left)
  for (const [w, more] of [[{ free: 3 }, {}], [{ free: 3 }, { d0: D - 2, used: { free: 0 } }], [{ free: 2 }, { d0: D, used: { free: 6 } }], [{ free: 1 }, { used: { free: 6 } }], [{ free: 1 }, { used: { free: 5 } }], [{ free: 1 }, {}]]) days.push(word(await give("free_1", "free_2", w, more)));
  await put("free_2", { money: 5, coin: { d0: 1, use: {} } });
  for (let i = 0; i < 40; i++) await db.prepare("INSERT INTO gives (id, giver, taker, day, at, won, free, wgot, got, cash, tcash, buy, tbuy) VALUES (?1, 'free_2', 'free_3', 1, 1, 0, 1, 0, 0, 0, 0, 0, 0)").bind(newId()).run();
  const most = 5 + D - 20803, ever = word(await give("free_2", "free_3", { free: 1 }, { d0: -1e9 }));
  check("1.120.0: nor free coins: no account hands over more of them in all than the five at first and one for each day since there have been coins, less those used",
    days.join() === "409short,409short,409short,200,200,409short" && (await coin("free_1")).use.ace === 2 && ever === (most > 40 ? "200" : "409short"), [days, await coin("free_1"), most, ever]);
  const day = [];
  for (const w of [{ free: 6 }, { won: 1000001 }, { won: 1000000, free: 5 }, { free: 1 }, { won: 1 }]) day.push(word(await give("pal_3", "pal_4", w)));
  const l3 = await look("pal_3", "host_1");
  check("1.120.0: of what a game gives for nothing no account hands over more than a million won and five coins a day, whatever its save says",
    day.join() === "409day,409day,200,409day,409day" && js(l3.give) === js({ won: 0, coin: 0 }), [day, l3]);
  await join("quick_1", "quick_2");
  const rush = (await Promise.all(Array.from({ length: 12 }, () => give("quick_1", "quick_2", { free: 1, won: 200000 }, { d0: 20803 })))).map((r) => r.status);
  check("1.120.0: a dozen sent at once are no way round it: five coins go and no more", rush.filter((s) => s === 200).length === 5 && rush.filter((s) => s === 409).length === 7 && sum((await look("quick_1", "quick_2")).give) === 0, rush);
  await join("mule_1", "mule_2", "mule_3", "mule_4", "rich_1");
  const mules = [];
  for (const m of ["mule_1", "mule_2", "mule_3", "mule_4"]) mules.push(word(await give(m, "rich_1", { free: 5, won: 1000000 })));
  const spare = await give("mule_4", "pal_2", { free: 5 });
  check("1.120.0: and to one account no more than three friends may give a day, however many accounts there are", mules.join() === "200,200,200,409full" && spare.status === 200, [mules, spare.status]);
  await db.prepare("UPDATE gives SET day = day - 1 WHERE taker = 'rich_1'").run();
  const next = await give("mule_4", "rich_1", { won: 1000000 }), next1 = await give("mule_1", "rich_1", { won: 5 });
  check("1.120.0: the next day in Korea there is as much again", next.status === 200 && next1.status === 200 && (await db.prepare("SELECT day FROM gives WHERE id = ?1").bind(next.j.id).first()).day === D, [next.status, next1.status]);

  // ---- what was bought
  await join("buyer_1", "buyer_2", "buyer_3");
  const A = newOrder(), B = newOrder(), M = newOrder();
  await bought(A, "buyer_1", "coin", 10, 1000); await bought(B, "buyer_1", "coin", 30, 2000); await bought(M, "buyer_1", "cash", 5000000, 3000);
  await put("buyer_1", rec()); await put("buyer_2", rec()); await put("buyer_3", rec());
  const b1 = await give("buyer_1", "buyer_2", { buy: 12, cash: 4900000 }), k1 = await coin("buyer_1"), k2 = await coin("buyer_2");
  check("1.120.0: coins and money bought go over out of the server's own ledger, the oldest first, without a day's limit, and stay bought ones",
    b1.status === 200 && js(k1.buy) === js({ [B]: 28 }) && js(k1.cash) === js({ [M]: 100000 }) && js(k2.buy) === js({ [b1.j.id]: 12 }) && js(k2.cash) === js({ [b1.j.id]: 4900000 }) && !("got" in k2) && js(k1.use) === "{}" && js(b1.j.give) === js({ won: 1000000, coin: 5 }), [b1, k1, k2]);
  const more = [];
  for (const [w, used] of [[{ buy: 13 }, {}], [{ buy: 12 }, { buy: 5 }], [{ buy: 7 }, { buy: 5 }], [{ buy: 1 }, { buy: 5 }]]) more.push(word(await give("buyer_2", "buyer_3", w, { used })));
  await put("buyer_1", rec({ spent: { a: 20 } }));
  for (const [w, used] of [[{ buy: 9 }, { buy: 0 }], [{ buy: 8 }, {}], [{ buy: 1 }, {}]]) more.push(word(await give("buyer_1", "buyer_3", w, { used })));
  const all = [await coin("buyer_1"), await coin("buyer_2"), await coin("buyer_3")].reduce((s, c) => s + sum(c.buy), 0);
  check("1.120.0: no more of them goes over than is left unused, by what the game says or by what the save last said, and all of them together are as many as were bought",
    more.join() === "409short,409short,200,409short,409short,200,409short" && all === 40, [more, all]);
  await join("fast_1", "fast_2");
  await bought(newOrder(), "fast_1", "coin", 28, 1000);
  const race = (await Promise.all(Array.from({ length: 6 }, () => give("fast_1", "fast_2", { buy: 10 })))).map((r) => r.status);
  await put("fast_1", rec()); await put("fast_2", rec());
  check("1.120.0: nor when they are all sent at once", race.filter((s) => s === 200).length === 2 && sum((await coin("fast_1")).buy) === 8 && sum((await coin("fast_2")).buy) === 20, race);
  await db.prepare("UPDATE orders SET state = 'refunded', kept = 0 WHERE user = 'fast_1'").run();
  const owes = await coin("fast_1");
  await bought(newOrder(), "fast_1", "coin", 30, 5000);
  check("1.120.0: a purchase refunded after its coins were handed over leaves its buyer short of them, and the next he buys makes up for it first", !("buy" in owes) && sum((await coin("fast_1")).buy) === 10 && sum((await coin("fast_2")).buy) === 20, [owes, await coin("fast_1")]);

  // ---- the save: what is used stays used, and what an earlier game does not know is kept
  await put("pal_4", rec({ use: { a: 3, b: 2 }, spent: { a: 4 }, gspent: { a: 1 }, wspent: { a: 2000 }, wdone: 500 }));
  await put("pal_4", rec({ use: { b: 1 }, spent: {}, gspent: {}, wspent: { a: 1 }, wdone: 0 }));
  const less = await coin("pal_4");
  await put("pal_4", rec({ use: { b: 1 }, wdone: 700 }));
  await put("pal_4", { money: 1, coin: { d0: 20803, use: { a: 4, b: 2 } } });   // (a game that knows only the free ones: 1.80.0 to 1.85, the app 1.81.0)
  const old = await coin("pal_4");
  await put("pal_4", rec({ use: { a: 4, c: 9 }, spent: { a: 4, c: 1 }, gspent: { a: 1 }, wspent: { a: 2000 } }));
  const up = await coin("pal_4");
  check("1.120.0: a save that says fewer were used than the one before has the more of the two on each device; an earlier game loses nothing it does not know; and one that says more stands as it is",
    js(less.use) === js({ b: 2, a: 3 }) && js([less.spent, less.gspent, less.wspent, less.wdone]) === js([{ a: 4 }, { a: 1 }, { a: 2000 }, 0]) && js(old.use) === js({ a: 4, b: 2 })
      && js([old.spent, old.gspent, old.wspent, old.wdone]) === js([{ a: 4 }, { a: 1 }, { a: 2000 }, 700]) && js(old.got) === js({ ace: 5 }) && js(up.use) === js({ a: 4, c: 9 }), [less, old, up]);

  // ---- many hand-overs
  await join("many_1", "many_2");
  const row = db.prepare("INSERT INTO gives (id, giver, taker, day, at, won, free, wgot, got, cash, tcash, buy, tbuy) VALUES (?1, 'many_1', 'many_2', 1, ?2, 10, 0, 0, 0, 0, 0, 1, 0)");
  await bought(newOrder(), "many_1", "coin", 200, 1);
  for (let i = 0; i < 130; i++) await row.bind(newId(), 2000 + i).run();
  await put("many_1", rec()); await put("many_2", rec());
  const d1 = await coin("many_1"), d2 = await coin("many_2"), L = (await call("GET", "/gives", undefined, tok.many_2)).j;
  check("1.120.0: a save tells sixty-four purchases apart and a list has the newest hundred, the rest added up: the sums stay whole",
    js(d1.wgave) === js({ ace: 1300 }) && sum(d1.buy) === 70 && Object.keys(d2.buy).length === 64 && sum(d2.buy) === 130 && L.gives.length === 100 && L.gives[0].at === 2129 && js(L.all.from) === js({ won: 1300, coin: 130 }), [d1, Object.keys(d2.buy).length, sum(d2.buy), L.gives.length, L.all]);

  // ---- too many, and an account gone
  const waits = [];
  for (const [k, id] of [["give:", "pal_2"], ["give-day:", "pal_3"]]) {
    await db.prepare("INSERT INTO tries (k, n, until) VALUES (?1, 100, ?2) ON CONFLICT(k) DO UPDATE SET n = 100, until = ?2").bind(k + id, Math.floor(Date.now() / 1000) + 600).run();
    const r = await give(id, "far_5", { won: 1 });
    waits.push(word(r), r.j.wait > 0);
  }
  await call("POST", "/delete", { key: keyOf("pal_2", PW) }, tok.pal_2);
  await join("pal_2"); await put("pal_2", rec());
  const clean = await coin("pal_2"), kept = await call("GET", "/give/" + g1, undefined, tok.host_1), listed = (await call("GET", "/gives", undefined, tok.host_1)).j.gives[0];
  check("1.120.0: so many hand-overs an hour and a day and no more; an account deleted takes with it what it was handed, one made anew under its id has none of it, and the giver's stays gone",
    waits.join() === "429wait,true,429wait,true" && js(clean) === js({ d0: 20803, use: {} }) && kept.status === 200 && kept.j.to === "" && listed.who === "" && (await coin("host_1")).use.ace === 2, [waits, clean, kept.j, listed]);
  await join("gone_1", "gone_2", "stay_3");
  await give("gone_1", "gone_2", { won: 10 }); await give("gone_2", "gone_1", { won: 20 }); await give("gone_1", "stay_3", { won: 40 }); await give("stay_3", "gone_2", { won: 80 });
  const rows = async () => (await db.prepare("SELECT won FROM gives WHERE giver LIKE '%gone\\__%' ESCAPE '\\' OR taker LIKE '%gone\\__%' ESCAPE '\\' ORDER BY won").all()).results.map((r) => r.won), left = [await rows()];
  for (const id of ["gone_1", "gone_2"]) { await call("POST", "/delete", { key: keyOf(id, PW) }, tok[id]); left.push(await rows()); }
  await put("stay_3", rec());
  check("1.120.0: with both of the two gone what went between them is wiped as well; what one who is there gave or got stays his",
    js(left) === js([[10, 20, 40, 80], [10, 20, 40, 80], [40, 80]]) && js((await coin("stay_3")).wgot) === js({ ace: 40 }) && js((await coin("stay_3")).wgave) === js({ ace: 80 }), left);
  await mf.dispose();

  // ---- bought in a test: between the testers alone, and gone once the shop is open
  {
    const keys = { TOSS_CLIENT_KEY: "test_ck_madeUpForTheChecks01", TOSS_SECRET_KEY: "test_sk_madeUpForTheChecks02", SHOP_TESTERS: "tester_1, tester_2" };
    const { mf: m2, db: d } = await startServer({ bindings: keys });
    const c = async (method, p, body, token) => {
      const r = await m2.dispatchFetch("https://api.example" + p, { method, headers: { "cf-connecting-ip": "198.51.100.7", ...(body !== undefined ? { "content-type": "application/json" } : {}), ...(token ? { authorization: "Bearer " + token } : {}) }, body: body !== undefined ? js(body) : undefined });
      return { status: r.status, j: await r.json() };
    };
    const t = {};
    for (const id of ["tester_1", "tester_2", "anyone_3"]) t[id] = (await c("POST", "/register", { id, key: keyOf(id, PW) })).j.token;
    await d.prepare("INSERT INTO orders (id, user, coins, kept, cur, amount, mode, state, created, updated, kind) VALUES (?1, 'tester_1', 10, 10, 'KRW', '1', 'test', 'paid', 1, 1, 'coin')").bind(newOrder()).run();
    const l = [(await c("GET", "/give?to=tester_2", undefined, t.tester_1)).j.test, (await c("GET", "/give?to=anyone_3", undefined, t.tester_1)).j.test];
    const out = await c("POST", "/give", { id: newId(), to: "anyone_3", tbuy: 3 }, t.tester_1), ok = await c("POST", "/give", { id: newId(), to: "tester_2", tbuy: 3 }, t.tester_1), live = await c("POST", "/give", { id: newId(), to: "tester_2", buy: 1 }, t.tester_1);
    await c("PUT", "/save", { data: rec(), base: 0 }, t.tester_2);
    const got = (await c("GET", "/save", undefined, t.tester_2)).j.save.data.coin, list = (await c("GET", "/gives", undefined, t.tester_2)).j.gives;
    check("1.120.0: coins bought in a test go from tester to tester and to nobody else, and never count as coins paid for",
      js(l) === "[true,false]" && word(out) === "403test" && ok.status === 200 && js(got.tbuy) === js({ [ok.j.id]: 3 }) && !("buy" in got) && word(live) === "409short" && list.length === 1 && list[0].test === true, [l, out, ok.status, got, live, list]);
    await m2.dispose();
  }
}
