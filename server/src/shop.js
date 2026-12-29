// The coin shop (1.86.0, the owner's: "과금상점 만들어. 코인하나는 원화 500원이고 3개에1달러야.1개,3개,10개,30개,100개 이렇게 팔아.")
//
// Payments go through Toss Payments (토스페이먼츠): its payment window on a page of this server (/pay), confirmed from here with the
// secret key, never from the game or the browser. The coins bought are the account's: kept here as orders (the truth), and put
// into the save's coin record as buy {order: coins} for the game to count (tbuy for test payments), by the server on every read and
// every write (never taken from the game). The game counts the bought coins it has used in the same record (spent and tspent
// {device: coins}); a game that knows nothing of them (the Android app 1.81.0, a computer still on 1.85) sends its save without,
// and then the server keeps the ones it had.
//
// Since 1.118.0 (the owner's C-38) the game's own money is sold too, and either can be a gift: "이제 게임내 원화도 실제 돈으로 살수 있다.
// 비율은 100대1이고 달러는 코인과 똑같이 1달러에 1500원으로치니까 인게임 15만원이다. … 그리고 결제할 때선물하기 기능도있다. 가격은 같다." Money
// bought is the account's as coins are: orders of kind 'cash' (coins and kept then in the game's won), in the save's coin record as
// cash {order: won} (tcash for test payments), what is used of it counted by the game (cspent, tcspent). It is money of the game's
// only, never paid out. A gift: the order's user is who gets it, payer who paid.
//
//   GET  /shop                                -> 200 {open, test, why, packs, cash}   (the token optional: a tester's shop opens in test mode)
//   POST /shop/order {o, n, cur, kind, to}    -> 201 {o, url}   403 shut / test   404 who   409 taken   429 wait   400 bad   (signed in; o: the
//                                                game's new id; kind "coin" (or none) or "cash", n its coins or won; to: a gift, for this id)
//   GET  /shop/order/<o>                      -> 200 {state, n, kind, to, buy, tbuy, cash, tcash, ...}   404   (signed in, who gets it or who
//                                                pays; the maps are the asker's own ledger, below)
//   GET  /shop/orders                         -> 200 {orders: [{o, n, kept, cur, amount, test, state, paid, back}]}   (signed in: the coin
//                                                history's purchases, 1.91.0, the newest first: the coins this account holds)
//   GET  /shop/orders?v=2                     -> the same with {kind, gift, who}: money too, gifts given ("to") and got ("from"; 1.118.0)
//   GET  /pay?o=<o>                           -> the payment page: what is bought, for how much, who sells, and Toss's window
//   GET  /pay/done?paymentKey&orderId&amount  -> confirmed here; the page says how it went
//   GET  /pay/fail?code&message&orderId       -> the page says why
//   POST /shop/hook                           -> Toss's webhook (a payment's status changed): looked up again at Toss, never believed
//
// The shop is shut until the owner gives the server Toss's keys (TOSS_CLIENT_KEY, TOSS_SECRET_KEY: the "API 개별 연동 키", ck and sk).
// Test keys (test_...): open only to the accounts in SHOP_TESTERS, and their coins count only while the keys are test keys. Live keys
// (live_...): open to every signed-in player, and only with SELLER_INFO set (who sells, on the payment page, as the law asks).

export const PACKS = [
  { n: 1, krw: 500, usd: "0.33" },
  { n: 3, krw: 1500, usd: "1.00" },     // the owner's: 500 won a coin, 3 coins a dollar
  { n: 10, krw: 5000, usd: "3.33" },
  { n: 30, krw: 15000, usd: "10.00" },
  { n: 100, krw: 50000, usd: "33.33" },
];
const PACK = Object.fromEntries(PACKS.map((p) => [p.n, p]));
// the game's money (1.118.0, the owner's C-38: 100 won in the game a won, and a dollar 1,500 won as with the coins, so 150,000)
export const CASH = [
  { w: 50000, krw: 500, usd: "0.33" },
  { w: 150000, krw: 1500, usd: "1.00" },
  { w: 500000, krw: 5000, usd: "3.33" },
  { w: 1500000, krw: 15000, usd: "10.00" },
  { w: 5000000, krw: 50000, usd: "33.33" },
];
const CASH_PACK = Object.fromEntries(CASH.map((p) => [p.w, p]));
export const ORDER_RE = /^y7[0-9a-f]{24}$/;   // the game makes it: y7 and 12 random bytes
const PKEY_RE = /^[A-Za-z0-9_-]{8,200}$/;
const ORDER_TTL = 3600;            // an order is paid within an hour of being made, or not at all
const BUY_KEEP = 64;               // orders a save lists one by one; the older ones added up under "_"
const CASH_KEEP = 16;              // the same of the game's money (1.118.0)
const ORDERS_SHOWN = 500;          // orders the coin history is sent (1.91.0), the newest
const ORDER_LIMIT = [20, 3600];    // orders an account makes in an hour
const TOSS = "https://api.tosspayments.com";
const SDK = "https://js.tosspayments.com/v2/standard";

function json(status, body) {
  return new Response(JSON.stringify(body), { status, headers: { "content-type": "application/json; charset=utf-8", "cache-control": "no-store" } });
}

// ---------- the keys ----------
// "off", "test" or "live": the keys given, both of one kind, and for live ones who sells
export function shopMode(env) {
  const ck = /^(test|live)_ck_[A-Za-z0-9_]{8,}$/.exec(String(env.TOSS_CLIENT_KEY || ""));
  const sk = /^(test|live)_sk_[A-Za-z0-9_]{8,}$/.exec(String(env.TOSS_SECRET_KEY || ""));
  if (!ck || !sk || ck[1] !== sk[1]) return "off";
  if (ck[1] === "live" && sellerLines(env).length === 0) return "off";
  return ck[1];
}
const testers = (env) => String(env.SHOP_TESTERS || "").split(",").map((s) => s.trim().toLowerCase()).filter(Boolean);
export const isTester = (env, id) => testers(env).includes(id);
function openFor(env, mode, id) {
  if (!id) return false;
  return mode === "live" || (mode === "test" && testers(env).includes(id));
}
// who sells (the owner's words in SELLER_INFO, a line each: 상호, 대표자, 사업자등록번호, 통신판매업 신고번호, 주소, 연락처)
function sellerLines(env) {
  return String(env.SELLER_INFO || "").split(/\r?\n|\|/).map((s) => s.trim()).filter(Boolean).slice(0, 12).map((s) => s.slice(0, 200));
}

// Toss's API, with the secret key (Basic, the key and a colon). {status, j}: status 0 when Toss was not reached
async function toss(env, method, path, body, idem) {
  const base = /^http:\/\/127\.0\.0\.1:\d{2,5}$/.test(String(env.TOSS_API || "")) ? env.TOSS_API : TOSS;   // (the checks' stand-in, on this machine only)
  const headers = { authorization: "Basic " + btoa(String(env.TOSS_SECRET_KEY) + ":") };
  if (body !== undefined) headers["content-type"] = "application/json";
  if (idem) headers["idempotency-key"] = idem;
  try {
    const r = await fetch(base + path, { method, headers, body: body !== undefined ? JSON.stringify(body) : undefined, signal: AbortSignal.timeout(15000) });
    let j = null;
    try { j = await r.json(); } catch {}
    return { status: r.status, j: j && typeof j === "object" ? j : {} };
  } catch (e) {
    console.error("toss", path, String(e));
    return { status: 0, j: {} };
  }
}

const amountOf = (p, cur) => (cur === "USD" ? p.usd : String(p.krw));
function sameAmount(a, b, cur) {
  const x = Number(a), y = Number(b);
  if (!Number.isFinite(x) || !Number.isFinite(y)) return false;
  return cur === "USD" ? Math.round(x * 100) === Math.round(y * 100) : x === y;
}
const one = (env, id) => env.DB.prepare("SELECT * FROM orders WHERE id = ?1").bind(id).first();

// ---------- the account's ledger, in its save ----------
// What the server alone says of an account, each a map of numbers (null: it could not be read; the save is then left as it is, the
// game's copy standing):
//   buy, tbuy     the coins it bought, {order: coins}: what is kept of its paid orders. buy: with live keys (real money), always. tbuy:
//                 with test keys, only while the keys are test keys; counted and used apart (tspent), so that when the shop goes live
//                 the test coins simply go, and the ones a tester used never eat into coins bought with money
//   cash, tcash   the same of the game's money (1.118.0). What somebody else paid for is in it as well: it is the account's that got it
//                 All four since 1.120.0 with what friends handed over of theirs (src/give.js), under the hand-over's own name, and
//                 without what this account handed over of its own, taken off the oldest of them; the oldest past BUY_KEEP
//                 (CASH_KEEP) added up under "_"
//   got, wgot     {ONE: n}: the coins, and the money, that friends handed over of what a game gives for nothing, less what was handed on
//                 of it (1.120.0; until then the game said it, and could say anything)
//   gave, wgave   {ONE: n}: of the free coins and of the money a game paid out, how much this account handed over, all in all. In a save
//                 gave stands among the free coins used (use), as if a device of that name had used them, so that every game since 1.80.0
//                 counts them as gone; the money the game takes off what it has earned itself (wdone: how much of it is off already)
const PAID = ["buy", "tbuy", "cash", "tcash"], LEDGER = [...PAID, "got", "wgot", "wgave"];
export const ONE = "ace";   // (a device's name to the games, which know such maps by devices: letters and digits of a hexadecimal number)
export async function ledger(env, id) {
  try {
    const q = (sql) => env.DB.prepare(sql).bind(id);
    const [orders, came, sums, went] = (await env.DB.batch([
      q("SELECT id, kept, mode, kind, created FROM orders WHERE user = ?1 AND kept > 0"),
      q("SELECT id, cash, tcash, buy, tbuy, at FROM gives WHERE taker = ?1 AND cash + tcash + buy + tbuy > 0"),
      q("SELECT COALESCE(SUM(won + wgot), 0) AS wgot, COALESCE(SUM(free + got), 0) AS got FROM gives WHERE taker = ?1"),
      q("SELECT " + ["won", "free", "wgot", "got", ...PAID].map((k) => `COALESCE(SUM(${k}), 0) AS ${k}`).join(", ") + " FROM gives WHERE giver = ?1"),
    ])).map((r) => r.results);
    const test = shopMode(env) === "test", out = {}, all = (n) => (n > 0 ? { [ONE]: n } : {});
    for (const k of PAID) {
      const cash = k.endsWith("cash"), mode = k[0] === "t" ? "test" : "live";
      const rows = orders.filter((r) => r.mode === mode && (r.kind === "cash") === cash).map((r) => ({ id: r.id, n: r.kept, at: r.created * 1000 }))
        .concat(came.filter((r) => r[k] > 0).map((r) => ({ id: r.id, n: r[k], at: r.at }))).sort((a, b) => a.at - b.at || (a.id < b.id ? -1 : 1));
      out[k] = mode === "test" && !test ? {} : fold(rows, went[0][k], cash ? CASH_KEEP : BUY_KEEP);
    }
    for (const k of ["got", "wgot"]) out[k] = all(sums[0][k] - went[0][k]);
    out.gave = all(went[0].free);
    out.wgave = all(went[0].won);
    return out;
  } catch (e) {
    console.error("ledger", String(e));
    return null;
  }
}
// what is left of the rows once so many are gone, the oldest first; and of those the oldest past keep added up. (More gone than there
// are, as after a refund of what was handed over: none left, and what is short comes off whatever is bought next)
function fold(rows, gone, keep) {
  const left = [];
  for (const r of rows) {
    const x = Math.min(r.n, gone);
    gone -= x;
    if (r.n > x) left.push([r.id, r.n - x]);
  }
  const out = {};
  let old = 0;
  const cut = left.length > keep ? left.length - (keep - 1) : 0;
  left.forEach(([id, n], i) => { if (i < cut) old += n; else out[id] = (out[id] || 0) + n; });
  if (old > 0) out._ = old;
  return out;
}
const isObj = (v) => v !== null && typeof v === "object" && !Array.isArray(v);
// a map's numbers added up, as the game does it (what is no number counts nothing), but the server's own (ONE)
export const sumOf = (m) => (isObj(m) ? Object.keys(m).reduce((s, k) => s + (k !== ONE && Number.isFinite(m[k]) && m[k] > 0 ? Math.floor(m[k]) : 0), 0) : 0);
// a save as it goes to a device: the account's ledger in its coin record. With nothing in it the save stays as it was (a "buy" the
// game sent is taken out: only the server says what was bought, and what friends handed over)
export function putLedger(data, led) {
  if (led === null || !isObj(data)) return data;
  const rec = (k) => (isObj(data[k]) ? data[k] : (data[k] = {}));
  for (const k of LEDGER) {
    if (Object.keys(led[k]).length > 0) rec("coin")[k] = led[k];
    else if (isObj(data.coin)) delete data.coin[k];
  }
  if (ONE in led.gave) {
    const c = rec("coin");
    if (!isObj(c.use)) c.use = {};
    c.use[ONE] = led.gave[ONE];
  } else if (isObj(data.coin) && isObj(data.coin.use)) delete data.coin.use[ONE];
  return data;
}
// a save as it is written: the ledger the server's (whatever the game sent), and what an earlier game does not know, and so drops, kept
// from the save before: how many are used of the bought ones (1.86.0), of the money bought and of what friends handed over (1.118.0,
// 1.120.0: wspent); how much of the money handed over is off what this progress earned (wdone); and the coin history's own: log, when
// coins were used and where, and t0, when the coins began (1.91.0), and gifts, the list the games of 1.118 and 1.119 kept of what they
// handed over between themselves (since then it is here: GET /gives)
const COUNTS = ["spent", "tspent", "cspent", "tcspent", "gspent", "wspent"], LISTS = ["log", "gifts"], KEEP = [...COUNTS, ...LISTS, "t0", "wdone"];
export function asKept(data, before, led) {
  if (!isObj(data)) return data;
  putLedger(data, led);
  const was = before && isObj(before.coin) ? before.coin : {};
  for (const k of KEEP) {
    const v = was[k], some = LISTS.includes(k) ? Array.isArray(v) && v.length > 0 : COUNTS.includes(k) ? isObj(v) && Object.keys(v).length > 0 : Number.isFinite(v);
    if (!some || (isObj(data.coin) && k in data.coin)) continue;
    if (!isObj(data.coin)) data.coin = {};
    data.coin[k] = v;
  }
  // what is used is used (1.120.0): a save that says fewer than the one before has, by each device, the more of the two. (A game joins
  // the account's record to its own before it writes, so none of them ever says fewer; a save mended by hand does)
  if (isObj(data.coin)) for (const k of ["use", ...COUNTS]) {
    if (sumOf(was[k]) <= sumOf(data.coin[k])) continue;
    const m = isObj(data.coin[k]) ? data.coin[k] : (data.coin[k] = {});
    for (const d in was[k]) if (d !== ONE && Number.isFinite(was[k][d]) && !(m[d] >= was[k][d])) m[d] = was[k][d];
  }
  return data;
}

// ---------- the requests ----------
// tools: {who, take} from the accounts' own code (index.js). Returns a Response, or null for a path that is not the shop's
export async function shopRoute(req, env, m, path, url, body, t, tools) {
  if (m === "GET" && path === "/shop") return info(env, await tools.who(req, env, t));
  if (m === "POST" && path === "/shop/order") {
    const me = await tools.who(req, env, t);
    return me ? makeOrder(req, env, me, body, t, tools) : json(401, { error: "auth" });
  }
  if (m === "GET" && path === "/shop/orders") {
    const me = await tools.who(req, env, t);
    return me ? orderList(env, me, url.searchParams.get("v") === "2") : json(401, { error: "auth" });
  }
  if (m === "GET" && path.startsWith("/shop/order/")) {
    const me = await tools.who(req, env, t);
    return me ? orderState(env, me, path.slice("/shop/order/".length), t) : json(401, { error: "auth" });
  }
  if (m === "POST" && path === "/shop/hook") return hook(env, body, t);
  if (m === "GET" && path === "/pay") return payPage(req, env, url, t);
  if (m === "GET" && path === "/pay/done") return payDone(req, env, url, t);
  if (m === "GET" && path === "/pay/fail") return payFail(req, env, url, t);
  return null;
}

// what the shop sells and whether this player may buy: why "" (open), "soon" (no keys yet; test keys and not a tester), "sign"
function info(env, me) {
  const mode = shopMode(env), open = openFor(env, mode, me && me.id);
  return json(200, { open, test: open && mode === "test", why: open ? "" : (mode === "live" ? "sign" : "soon"), packs: PACKS, cash: CASH });
}

async function makeOrder(req, env, me, body, t, tools) {
  const mode = shopMode(env);
  if (!openFor(env, mode, me.id)) return json(403, { error: "shut" });
  const kind = body.kind === undefined || body.kind === "coin" ? "coin" : body.kind === "cash" ? "cash" : "";
  const o = typeof body.o === "string" ? body.o : "", p = (kind === "cash" ? CASH_PACK : PACK)[body.n], cur = body.cur === "USD" || body.cur === "KRW" ? body.cur : "";
  if (!ORDER_RE.test(o) || !kind || !p || !Number.isInteger(body.n) || !cur || !(body.to === undefined || typeof body.to === "string")) return json(400, { error: "bad" });
  const w = await tools.take(env, t, [["order:" + me.id, ORDER_LIMIT]]);   // (each look for an account to give to is counted with it)
  if (w > 0) return json(429, { error: "wait", wait: w });
  // a gift (1.118.0): for another account that is there. (With test keys for a tester's only: nobody else is to have test coins)
  const to = body.to === undefined ? "" : body.to.trim().toLowerCase(), gift = to !== "" && to !== me.id;
  if (gift) {
    if (!(await env.DB.prepare("SELECT id FROM users WHERE id = ?1").bind(to).first())) return json(404, { error: "who" });
    if (!openFor(env, mode, to)) return json(403, { error: "test" });
  }
  const r = await env.DB.prepare("INSERT INTO orders (id, user, coins, kept, cur, amount, mode, state, created, updated, kind, payer) VALUES (?1, ?2, ?3, 0, ?4, ?5, ?6, 'new', ?7, ?7, ?8, ?9) ON CONFLICT(id) DO NOTHING")
    .bind(o, gift ? to : me.id, body.n, cur, amountOf(p, cur), mode, t, kind, gift ? me.id : null).run();
  if (r.meta.changes !== 1) return json(409, { error: "taken" });
  return json(201, { o, url: new URL(req.url).origin + "/pay?o=" + o });
}

async function orderState(env, me, o, t) {
  if (!ORDER_RE.test(o)) return json(404, { error: "nope" });
  let r = await env.DB.prepare("SELECT * FROM orders WHERE id = ?1 AND (user = ?2 OR payer = ?2)").bind(o, me.id).first();
  if (!r) return json(404, { error: "nope" });
  if (r.state === "paying" && r.updated < t - 20 && shopMode(env) !== "off") r = await settle(env, r, t);   // (a confirmation not heard back: asked again)
  const led = await ledger(env, me.id);
  return json(200, { state: r.state, n: r.coins, kind: r.kind, to: r.payer === me.id ? named(r.user) : "", ...(led || Object.fromEntries([...LEDGER, "gave"].map((k) => [k, null]))) });
}

// the coin history's purchases (1.91.0, the owner's B-86: "언제 몇시 몇분 몇초에 코인을 샀고"): the account's orders ever paid, the
// newest first, as many as ORDERS_SHOWN; those bought in a test only while the keys are test keys (as the ledger counts them). paid:
// when it was paid (an order paid before 1.91.0 has only updated, its time then unless refunded since: then when it was made);
// back: when it was refunded, kept the coins it still holds.
// all (v=2, 1.118.0): the game's money too, and the gifts: gift "to" for one this account paid for (who: whose it is), "from" for one it
// got (who: who paid; what it cost and how it was paid is theirs to see). A game before 1.118.0 is told of the coins it holds alone
async function orderList(env, me, all) {
  const test = shopMode(env) === "test";
  const rows = (await env.DB.prepare(`SELECT id, user, payer, kind, coins, kept, cur, amount, mode, state, method, created, updated, paid FROM orders WHERE ${all ? "(user = ?1 OR payer = ?1)" : "user = ?1 AND kind = 'coin'"} AND state IN ('paid', 'refunded') ORDER BY COALESCE(paid, updated) DESC, id LIMIT ?2`)
    .bind(me.id, ORDERS_SHOWN).all()).results;
  const orders = rows.filter((r) => r.mode === "live" || test).map((r) => {
    const gift = !r.payer ? "" : r.payer === me.id ? "to" : "from", x = {
      o: r.id, n: r.coins, kept: r.kept, cur: r.cur, amount: r.amount, test: r.mode === "test", state: r.state, method: r.method || "",
      paid: Number.isInteger(r.paid) ? r.paid : (r.state === "paid" ? r.updated : r.created), back: r.state === "refunded" ? r.updated : null,
    };
    if (!all) return x;
    if (gift === "from") { x.amount = ""; x.method = ""; }
    return { ...x, kind: r.kind, gift, who: gift === "to" ? named(r.user) : gift === "from" ? named(r.payer) : "" };
  });
  return json(200, { orders });
}
// an account's id as it is told to another ("" once the account is deleted: forgetOrders)
export const named = (id) => (String(id).startsWith("-") ? "" : String(id));

// ---------- the payment and its answer ----------
// confirmed with Toss: the order taken first (two pages at once cannot both confirm it), the amount Toss is asked for the order's own
async function confirm(env, r, pk, t) {
  const got = await env.DB.prepare("UPDATE orders SET state = 'paying', pkey = ?2, note = NULL, updated = ?3 WHERE id = ?1 AND state IN ('new', 'failed') RETURNING *").bind(r.id, pk, t).first();
  if (!got) return (await one(env, r.id)) || r;   // (another page is on it, or it is done)
  const res = await toss(env, "POST", "/v1/payments/confirm", { paymentKey: pk, orderId: r.id, amount: Number(r.amount) }, "confirm-" + r.id + "-" + pk.slice(-24));
  if (res.status === 200) return finish(env, got, res.j, t);
  if (res.status === 0 || res.status >= 500) return got;   // (not known how it went: looked up again later, settle)
  if (res.j.code === "ALREADY_PROCESSED_PAYMENT") return settle(env, got, t);
  return fail(env, got, String(res.j.code || res.status), t);
}
// the payment as Toss tells it, for this order: paid (the coins the account's), or not
async function finish(env, r, p, t) {
  if (p.status !== "DONE") return p.status === "CANCELED" || p.status === "PARTIAL_CANCELED" ? refund(env, r, p, t) : r;
  if (p.orderId !== r.id || !sameAmount(p.totalAmount, r.amount, r.cur) || (p.currency && p.currency !== r.cur)) {
    console.error("order check", r.id, p.orderId, p.totalAmount, p.currency);   // (cannot happen: Toss confirms only the amount it was asked for. The owner looks)
    return (await env.DB.prepare("UPDATE orders SET state = 'check', note = 'amount', updated = ?2 WHERE id = ?1 RETURNING *").bind(r.id, t).first()) || r;
  }
  const method = typeof p.method === "string" ? p.method.slice(0, 40) : null;
  return (await env.DB.prepare("UPDATE orders SET state = 'paid', kept = coins, pkey = ?2, method = ?3, note = NULL, updated = ?4, paid = COALESCE(paid, ?4) WHERE id = ?1 AND state IN ('new', 'paying', 'failed') RETURNING *")
    .bind(r.id, typeof p.paymentKey === "string" ? p.paymentKey : r.pkey, method, t).first()) || (await one(env, r.id)) || r;
}
// cancelled at Toss (the owner refunds there): the coins go with it, or the part of them still paid for after a partial refund
async function refund(env, r, p, t) {
  const total = Number(p.totalAmount), left = Number(p.balanceAmount);
  const kept = p.status === "PARTIAL_CANCELED" && total > 0 && Number.isFinite(left) ? Math.max(0, Math.min(r.coins, Math.floor((r.coins * left) / total + 1e-9))) : 0;
  return (await env.DB.prepare("UPDATE orders SET state = 'refunded', kept = ?2, updated = ?3 WHERE id = ?1 RETURNING *").bind(r.id, kept, t).first()) || r;
}
async function fail(env, r, code, t) {
  return (await env.DB.prepare("UPDATE orders SET state = 'failed', note = ?2, updated = ?3 WHERE id = ?1 AND state IN ('new', 'paying') RETURNING *").bind(r.id, String(code).slice(0, 60), t).first()) || (await one(env, r.id)) || r;
}
// the order's payment looked up at Toss (a confirmation not heard back, the webhook, the daily sweep)
async function settle(env, r, t) {
  const res = r.pkey ? await toss(env, "GET", "/v1/payments/" + encodeURIComponent(r.pkey)) : await toss(env, "GET", "/v1/payments/orders/" + r.id);
  if (res.status === 200) {
    const p = res.j;
    if (p.orderId !== r.id) return r;
    if (p.status === "DONE" || p.status === "CANCELED" || p.status === "PARTIAL_CANCELED") return finish(env, r, p, t);
    if ((p.status === "ABORTED" || p.status === "EXPIRED") && r.state === "paying") return fail(env, r, p.status, t);
    return r;   // (READY, IN_PROGRESS: not yet)
  }
  if (res.status === 404 && r.state === "paying" && r.updated < t - 900) return fail(env, r, "NOT_FOUND_PAYMENT", t);
  return r;
}

async function hook(env, body, t) {
  // {eventType: "PAYMENT_STATUS_CHANGED", createdAt, data: {paymentKey, orderId, status, ...}}: only which order it is, is taken from it
  if (shopMode(env) === "off" || body.eventType !== "PAYMENT_STATUS_CHANGED" || !isObj(body.data)) return json(200, { ok: true });
  const o = String(body.data.orderId || "");
  if (!ORDER_RE.test(o)) return json(200, { ok: true });
  const r = await one(env, o);
  if (r && (r.state === "paying" || r.state === "paid" || r.state === "refunded")) await settle(env, r, t);
  return json(200, { ok: true });
}

// once a day (index.js, sweep): orders never paid let go; confirmations never heard back asked again
export async function shopSweep(env) {
  const t = Math.floor(Date.now() / 1000);
  await env.DB.prepare("UPDATE orders SET state = 'expired', updated = ?1 WHERE state = 'new' AND created < ?2").bind(t, t - 86400).run();
  if (shopMode(env) === "off") return;
  const stuck = (await env.DB.prepare("SELECT * FROM orders WHERE state = 'paying' AND updated < ?1 ORDER BY updated LIMIT 20").bind(t - 600).all()).results;
  for (const r of stuck) await settle(env, r, t);
}

// what an account deleted leaves: its orders kept (the payments' record), under a name no new account can take; so too the gifts it paid for
export function forgetOrders(env, id, t) {
  return env.DB.prepare("UPDATE orders SET user = CASE WHEN user = ?1 THEN '-' || user || '-' || ?2 ELSE user END, payer = CASE WHEN payer = ?1 THEN '-' || payer || '-' || ?2 ELSE payer END WHERE user = ?1 OR payer = ?1").bind(id, t);
}

// ---------- the pages ----------
const esc = (s) => String(s).replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[c]);
const won = (n) => Number(n).toLocaleString("ko-KR") + "원";
const priceText = (r) => (r.cur === "USD" ? "$" + Number(r.amount).toFixed(2) : won(r.amount));
const goods = (r) => (r.kind === "cash" ? `게임 돈 ${won(r.coins)}` : `코인 ${r.coins}개`);
const nameOf = (r) => `국방온라인: 야르07 ${goods(r)}`;   // (the game's name since 1.108.0; 야르 07 before)

function page(env, status, title, inner, opts = {}) {
  const seller = sellerLines(env);
  const html = `<!DOCTYPE html>
<html lang="ko"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="robots" content="noindex">${opts.refresh ? `<meta http-equiv="refresh" content="${esc(opts.refresh)}">` : ""}
<title>${esc(title)} · 국방온라인: 야르07 코인 상점</title>
<style>
:root{color-scheme:dark}
*{box-sizing:border-box}
body{margin:0;min-height:100vh;background:#0d1220;color:#ece6d8;font:16px/1.6 system-ui,-apple-system,"Apple SD Gothic Neo","Malgun Gothic","Noto Sans KR",sans-serif;display:flex;flex-direction:column;align-items:center}
main{width:min(520px,100% - 32px);margin:40px 0 24px}
.brand{font-weight:800;font-size:15px;letter-spacing:.04em;color:#8f9bb0}.brand b{color:#f2a33a}
h1{font-size:26px;line-height:1.3;margin:10px 0 18px}
.card{border:1px solid rgba(143,155,176,.35);background:rgba(255,255,255,.03);padding:18px 20px;margin:0 0 16px}
.row{display:flex;justify-content:space-between;align-items:baseline;gap:12px;margin:4px 0}
.row .k{color:#8f9bb0;font-size:14px}.row .v{font-weight:700;font-size:18px}
.big{font-size:30px;font-weight:800;color:#ece6d8}
.test{border:1px solid #5ed6b0;color:#5ed6b0;padding:8px 12px;margin:0 0 16px;font-size:14px}
button,.btn{display:block;width:100%;min-height:52px;border:0;background:#f2a33a;color:#0d1220;font:800 18px/1 inherit;cursor:pointer;text-align:center;text-decoration:none;padding:17px 12px}
button:hover,.btn:hover{background:#f6b65c}button:active,.btn:active{transform:scale(.98)}button:disabled{opacity:.55;cursor:wait}
.ghost{background:transparent;color:#ece6d8;border:1px solid rgba(143,155,176,.5)}
.ghost:hover{background:rgba(236,230,216,.08)}
#msg{min-height:1.6em;color:#ff5260;margin:10px 0 0;font-size:15px}
p{margin:8px 0}.small{font-size:13px;color:#8f9bb0}
.ok{color:#5ed6b0}.bad{color:#ff5260}
footer{width:min(520px,100% - 32px);border-top:1px solid rgba(143,155,176,.35);padding:14px 0 28px;font-size:12px;color:#8f9bb0}
footer p{margin:3px 0}
</style></head><body><main>
<div class="brand">국방온라인: 야르<b>07</b> · 코인 상점</div>
<h1>${esc(title)}</h1>
${inner}
</main>
<footer>
<p>결제는 토스페이먼츠가 처리해요. 이 페이지는 카드 번호 같은 결제 정보를 받지도 저장하지도 않아요.</p>
<p>코인과 게임 돈은 결제가 끝나면 바로 계정에 들어가요. 쓰지 않은 것은 결제한 날부터 7일 안에 환불을 요청할 수 있어요(일부를 썼으면 남은 만큼, 선물은 받은 사람이 쓰지 않은 만큼). 협동에서 친구에게 건넨 것은 쓴 것과 같아서 환불되지 않아요. 환불은 아래 연락처로 결제한 계정의 아이디와 주문번호를 알려 주세요.</p>
<p>코인과 게임 돈은 게임 안에서만 쓰고, 진짜 돈으로 바꿀 수 없어요.</p>
${seller.map((s) => `<p>${esc(s)}</p>`).join("")}
</footer></body></html>`;
  return new Response(html, {
    status,
    headers: {
      "content-type": "text/html; charset=utf-8", "cache-control": "no-store", "x-content-type-options": "nosniff",
      "content-security-policy": "frame-ancestors 'none'; base-uri 'none'; form-action 'self'",
    },
  });
}

function orderCard(r) {
  return `<div class="card">
<div class="row"><span class="k">상품</span><span class="v">${esc(nameOf(r))}</span></div>${r.payer ? `
<div class="row"><span class="k">받는 사람</span><span class="v">${esc(named(r.user) || "지운 계정")}</span></div>` : ""}
<div class="row"><span class="k">결제 금액</span><span class="big">${esc(priceText(r))}</span></div>
<div class="row"><span class="k">결제 수단</span><span class="v">${r.cur === "USD" ? "PayPal (미국 달러)" : "카드 · 간편결제 (원화)"}</span></div>
<div class="row"><span class="k">주문번호</span><span class="small">${esc(r.id)}</span></div>
</div>`;
}

async function payPage(req, env, url, t) {
  const o = url.searchParams.get("o") || "", tries = Math.min(30, Math.max(0, Number(url.searchParams.get("try")) | 0));
  if (!ORDER_RE.test(o)) return page(env, 404, "주문을 찾지 못했어요", `<p>게임의 코인 상점에서 다시 눌러 주세요.</p>`);
  const r = await one(env, o);
  if (!r) {   // (the game opens this page as it sends the order: a moment, and it is here)
    if (tries < 12) return page(env, 200, "주문을 준비하는 중이에요", `<p>잠시만 기다려 주세요.</p>`, { refresh: `1;url=/pay?o=${o}&try=${tries + 1}` });
    return page(env, 404, "주문을 찾지 못했어요", `<p>게임에서 로그인했는지 확인하고, 코인 상점에서 다시 눌러 주세요.</p>`);
  }
  if (r.state === "paid" || r.state === "refunded" || r.state === "check") return donePage(env, r);
  if (r.state === "paying") return page(env, 202, "결제를 확인하는 중이에요", `${orderCard(r)}<p>잠시 뒤 게임에서 들어왔는지 확인해 주세요. 이 창은 닫아도 돼요.</p>`);
  if (!named(r.user)) return gonePage(env, r);
  if (r.state === "expired" || r.created < t - ORDER_TTL) return page(env, 410, "주문 시간이 지났어요", `<p>결제는 주문하고 한 시간 안에 할 수 있어요. 게임의 코인 상점에서 다시 눌러 주세요.</p>`);
  const mode = shopMode(env);
  if (mode !== r.mode) return page(env, 503, "지금은 결제할 수 없어요", `<p>상점이 잠시 닫혔어요. 나중에 게임의 코인 상점에서 다시 해 주세요.</p>`);
  const origin = url.origin;
  const cf = req.cf && typeof req.cf.country === "string" && /^[A-Z]{2}$/.test(req.cf.country) ? req.cf.country : "KR";
  const order = {
    o: r.id, n: r.coins, cur: r.cur, amount: r.amount, key: String(env.TOSS_CLIENT_KEY), name: nameOf(r),
    en: r.kind === "cash" ? `Military Service Online: Yarr07 In-game money ${Number(r.coins).toLocaleString("en-US")}` : `Military Service Online: Yarr07 Coins x${r.coins}`,
    what: r.kind === "cash" ? "In-game money (used in the game only) for Military Service Online: Yarr07" : "In-game coins for Military Service Online: Yarr07",
    country: cf, success: origin + "/pay/done", fail: origin + "/pay/fail",
  };
  const lead = r.cur === "USD"
    ? `<p>PayPal로 미국 달러로 결제해요.</p><p class="small">Pay ${esc(priceText(r))} (USD) with PayPal for ${esc(order.en)}. ${r.kind === "cash" ? "The in-game money goes" : "The coins go"} to ${r.payer ? `the account ${esc(r.user)}` : "your Military Service Online: Yarr07 account"} as soon as it is paid.</p>`
    : `<p>카드나 토스페이·카카오페이·네이버페이 같은 간편결제로 원화로 결제해요.</p>`;
  return page(env, 200, nameOf(r), `${mode === "test" ? `<div class="test">시험 결제예요. 실제로 돈이 나가지 않아요.</div>` : ""}
${orderCard(r)}
${lead}
<button id="pay" type="button">${esc(priceText(r))} 결제하기</button>
<div id="msg" role="status"></div>
<p class="small">결제 창을 닫으면 결제되지 않아요. 결제가 끝나면 이 창을 닫고 게임으로 돌아가세요.</p>
<script src="${SDK}"></script>
<script>
(function(){
  var O = ${JSON.stringify(order).replace(/</g, "\\u003c")};
  var b = document.getElementById("pay"), m = document.getElementById("msg");
  b.addEventListener("click", function(){
    m.textContent = "";
    if (typeof TossPayments !== "function") { m.textContent = "결제 모듈을 불러오지 못했어요. 인터넷 연결을 확인하고 새로고침해 주세요."; return; }
    b.disabled = true;
    var p = TossPayments(O.key).payment({ customerKey: TossPayments.ANONYMOUS });
    var ask = { orderId: O.o, orderName: O.name, successUrl: O.success, failUrl: O.fail };
    if (O.cur === "USD") {
      ask.method = "FOREIGN_EASY_PAY"; ask.amount = { currency: "USD", value: Number(O.amount) };
      ask.foreignEasyPay = { provider: "PAYPAL", country: O.country, products: [{ name: O.en, quantity: 1, unitAmount: Number(O.amount), currency: "USD", description: O.what }] };
    } else {
      ask.method = "CARD"; ask.amount = { currency: "KRW", value: Number(O.amount) }; ask.card = { flowMode: "DEFAULT", useEscrow: false };
    }
    Promise.resolve().then(function(){ return p.requestPayment(ask); }).catch(function(e){
      b.disabled = false;
      var c = e && (e.code || e.name) || "";
      m.textContent = /CANCEL/i.test(c) ? "결제를 그만두었어요. 다시 누르면 처음부터 할 수 있어요." : ((e && e.message) || "결제 창을 열지 못했어요. 다시 눌러 주세요.");
    });
  });
})();
</script>`);
}

function donePage(env, r) {
  const cash = r.kind === "cash";
  if (r.state === "refunded") return page(env, 200, "환불된 주문이에요", `${orderCard(r)}<p>이 주문은 취소되어 ${cash ? "게임 돈" : "코인"}${r.kept > 0 ? ` ${cash ? won(r.kept) : r.kept + "개"}만 남아` : "이 빠졌어"}요.</p>`);
  if (r.state === "check") return page(env, 200, "결제를 확인하고 있어요", `${orderCard(r)}<p>결제 내용이 주문과 달라 상점 주인이 확인하고 있어요. 아래 연락처로 주문번호를 알려 주세요.</p>`);
  if (r.payer) return page(env, 200, "선물했어요", `${orderCard(r)}
<p class="ok">${esc(goods(r))}${cash ? "이" : "가"} ${esc(named(r.user) || "지운")} 계정에 들어갔어요.</p>
<p>이 창을 닫고 게임으로 돌아가세요. 받는 사람의 게임에는 다음에 계정과 맞출 때 들어가요.</p>`);
  return page(env, 200, "결제가 끝났어요", `${orderCard(r)}
<p class="ok">${esc(goods(r))}${cash ? "이" : "가"} 계정에 들어갔어요.</p>
<p>이 창을 닫고 게임으로 돌아가세요. 게임의 코인 상점이 열려 있으면 바로 들어오고, 아니면 다음에 계정과 맞출 때 들어와요.</p>`);
}
// the account it is for has been deleted since the order was made: nothing is taken for it (1.118.0)
const gonePage = (env, r) => page(env, 410, "받을 계정이 없어졌어요", `${orderCard(r)}<p>${r.payer ? "받는 사람이" : "주문한 뒤에"} 계정을 지웠어요. 결제하지 않았고, 돈은 나가지 않았어요.</p>`);

async function payDone(req, env, url, t) {
  const pk = url.searchParams.get("paymentKey") || "", o = url.searchParams.get("orderId") || "", amt = url.searchParams.get("amount") || "";
  if (!ORDER_RE.test(o) || !PKEY_RE.test(pk)) return page(env, 400, "결제 정보가 맞지 않아요", `<p>게임의 코인 상점에서 다시 해 주세요. 돈은 나가지 않았어요.</p>`);
  let r = await one(env, o);
  if (!r) return page(env, 404, "주문을 찾지 못했어요", `<p>돈은 나가지 않았어요. 게임의 코인 상점에서 다시 해 주세요.</p>`);
  if (r.state === "paid" || r.state === "refunded" || r.state === "check") return donePage(env, r);
  if (!sameAmount(amt, r.amount, r.cur)) return page(env, 400, "금액이 주문과 달라요", `${orderCard(r)}<p>결제하지 않았어요. 돈은 나가지 않았어요.</p>`);
  if (shopMode(env) !== r.mode) return page(env, 503, "지금은 결제할 수 없어요", `<p>상점이 잠시 닫혀 결제를 마치지 않았어요. 돈은 나가지 않았어요.</p>`);
  if (r.state !== "new" && r.state !== "failed" && r.state !== "paying") return page(env, 410, "주문 시간이 지났어요", `<p>돈은 나가지 않았어요. 게임의 코인 상점에서 다시 해 주세요.</p>`);
  if (!named(r.user)) return gonePage(env, r);
  r = await confirm(env, r, pk, t);
  if (r.state === "paid" || r.state === "refunded" || r.state === "check") return donePage(env, r);
  if (r.state === "paying") return page(env, 202, "결제를 확인하는 중이에요", `${orderCard(r)}<p>토스페이먼츠의 답을 아직 받지 못했어요. 잠시 뒤 게임에서 들어왔는지 확인해 주세요. 결제가 되지 않았으면 돈은 나가지 않아요.</p>`);
  return page(env, 402, "결제하지 못했어요", `${orderCard(r)}<p class="bad">${esc(failText(r.note))}</p><p><a class="btn" href="/pay?o=${esc(r.id)}">다시 결제하기</a></p>`);
}

function failText(code) {
  if (code === "PAY_PROCESS_CANCELED" || code === "USER_CANCEL") return "결제를 그만두었어요. 돈은 나가지 않았어요.";
  if (code === "REJECT_CARD_COMPANY" || code === "REJECT_CARD_PAYMENT" || code === "INVALID_CARD_NUMBER") return "카드사에서 결제를 거절했어요. 다른 카드나 결제 수단으로 해 주세요.";
  if (code === "EXCEED_MAX_DAILY_PAYMENT_COUNT" || code === "EXCEED_MAX_PAYMENT_AMOUNT" || code === "EXCEED_MAX_ONE_DAY_AMOUNT" || code === "EXCEED_MAX_AMOUNT")
    return "결제 한도를 넘었어요. 더 작은 묶음이나 다른 결제 수단으로 해 주세요.";
  if (code === "NOT_FOUND_PAYMENT_SESSION") return "결제 시간이 지났어요. 다시 결제해 주세요. 돈은 나가지 않았어요.";
  return "결제를 마치지 못했어요" + (code ? ` (${code})` : "") + ". 돈은 나가지 않았어요.";
}

async function payFail(req, env, url, t) {
  const code = (url.searchParams.get("code") || "").replace(/[^A-Z_]/g, "").slice(0, 60), o = url.searchParams.get("orderId") || "";
  const r = ORDER_RE.test(o) ? await one(env, o) : null;
  if (r && r.state === "new") await env.DB.prepare("UPDATE orders SET note = ?2, updated = ?3 WHERE id = ?1 AND state = 'new'").bind(r.id, code, t).run();
  const again = r && (r.state === "new" || r.state === "failed") && r.created >= t - ORDER_TTL;
  return page(env, 200, code === "PAY_PROCESS_CANCELED" ? "결제를 그만두었어요" : "결제하지 못했어요",
    `${r ? orderCard(r) : ""}<p>${esc(failText(code))}</p>${again ? `<p><a class="btn" href="/pay?o=${esc(r.id)}">다시 결제하기</a></p>` : `<p>게임의 코인 상점에서 다시 해 주세요.</p>`}`);
}
