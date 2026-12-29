// Checks the coin shop (1.86.0, src/shop.js) in the same runtime as server.test.mjs, against a stand-in for Toss Payments on
// this machine (the TOSS_API binding: a test never asks Toss's own servers). Run with the rest: npm test (in server/).
import http from "node:http";
import { randomBytes } from "node:crypto";

// (keys made up for the checks, plainly so: no payment reaches Toss, whose part here is a fake server on this machine; only their
// prefixes matter to the server, test_ or live_, and the client key's tail differs from the secret one's for the check that the secret is never on a page)
const CK = "test_ck_madeUpForTheChecks01", SK = "test_sk_madeUpForTheChecks02";
const LIVE_CK = "live_ck_madeUpForTheChecks03", LIVE_SK = "live_sk_madeUpForTheChecks04";
const newOrder = () => "y7" + randomBytes(12).toString("hex");
const now = () => Math.floor(Date.now() / 1000);

// Toss as the shop meets it: the confirmation, and a payment looked up by its key or by its order. how: per payment key, what
// the confirmation does ({reject: code} turned down, {down} paid but the answer lost, {already} paid before, {odd} another
// amount, {cur} the currency)
function standIn() {
  const pays = new Map(), how = new Map(), log = [];
  const server = http.createServer(async (req, res) => {
    let raw = "";
    for await (const c of req) raw += c;
    let body = null;
    try { body = raw ? JSON.parse(raw) : null; } catch {}
    log.push({ method: req.method, url: req.url, auth: req.headers.authorization || "", idem: req.headers["idempotency-key"] || "", body });
    const send = (status, o) => { res.writeHead(status, { "content-type": "application/json" }); res.end(JSON.stringify(o)); };
    if (req.method === "POST" && req.url === "/v1/payments/confirm" && body) {
      const h = how.get(body.paymentKey) || {};
      if (h.reject) return send(400, { code: h.reject, message: "<b>카드사 거절</b>" });
      const cur = h.cur || "KRW";
      const p = { paymentKey: body.paymentKey, orderId: body.orderId, status: "DONE", totalAmount: body.amount + (h.odd ? 100 : 0), balanceAmount: body.amount, currency: cur, method: cur === "USD" ? "해외간편결제" : "카드" };
      pays.set(body.paymentKey, p);
      if (h.down) return send(500, { code: "FAILED_INTERNAL_SYSTEM_PROCESSING", message: "내부 오류" });
      if (h.already) return send(400, { code: "ALREADY_PROCESSED_PAYMENT", message: "이미 처리된 결제 입니다." });
      return send(200, p);
    }
    let m = /^\/v1\/payments\/orders\/([A-Za-z0-9_-]+)$/.exec(req.url);
    if (req.method === "GET" && m) {
      const p = [...pays.values()].find((x) => x.orderId === m[1]);
      return p ? send(200, p) : send(404, { code: "NOT_FOUND_PAYMENT", message: "없음" });
    }
    m = /^\/v1\/payments\/([A-Za-z0-9_%-]+)$/.exec(req.url);
    if (req.method === "GET" && m) {
      const p = pays.get(decodeURIComponent(m[1]));
      return p ? send(200, p) : send(404, { code: "NOT_FOUND_PAYMENT", message: "없음" });
    }
    send(404, { code: "NOT_FOUND", message: "없음" });
  });
  return new Promise((ok) => server.listen(0, "127.0.0.1", () => ok({
    url: "http://127.0.0.1:" + server.address().port, pays, how, log, close: () => new Promise((done) => server.close(done)),
  })));
}

function caller(mf) {
  let n = 0;
  return async (method, p, body, token, headers = {}) => {
    const r = await mf.dispatchFetch("https://api.example" + p, {
      method, redirect: "manual",
      headers: { "cf-connecting-ip": "198.51.100." + (1 + (n++ % 200)), ...(body !== undefined ? { "content-type": "application/json" } : {}), ...(token ? { authorization: "Bearer " + token } : {}), ...headers },
      body: body !== undefined ? JSON.stringify(body) : undefined,
    });
    const text = await r.text();
    let j = null;
    try { j = JSON.parse(text); } catch {}
    return { status: r.status, j, headers: r.headers, text };
  };
}

export async function shopChecks({ check, final_check, startServer, keyOf }) {
  const toss = await standIn();
  const PW = "pay pay pay pay";
  const signUp = async (call, id) => (await call("POST", "/register", { id, key: keyOf(id, PW) })).j.token;
  const confirms = (o) => toss.log.filter((x) => x.url === "/v1/payments/confirm" && x.body && x.body.orderId === o);

  // ---- no keys: shut
  {
    const { mf } = await startServer({ bindings: { TOSS_API: toss.url } });
    const call = caller(mf);
    const tok = await signUp(call, "shut_one");
    let r = await call("GET", "/shop", undefined, tok);
    const says = r.status === 200 && r.j.open === false && r.j.why === "soon" && r.j.test === false;
    const packs = r.j.packs || [];
    r = await call("POST", "/shop/order", { o: newOrder(), n: 3, cur: "KRW" }, tok);
    check("the coin shop is shut until the server has Toss's keys: it says so and takes no order", says && r.status === 403 && r.j.error === "shut", [says, r.status]);
    check("the shop sells 1, 3, 10, 30 and 100 coins at 500 won a coin, and 3 coins a dollar",
      packs.map((p) => p.n).join() === "1,3,10,30,100" && packs.map((p) => p.krw).join() === "500,1500,5000,15000,50000"
        && packs.map((p) => p.usd).join() === "0.33,1.00,3.33,10.00,33.33", packs);
    await mf.dispose();
  }

  // ---- test keys
  const { mf, db } = await startServer({ bindings: { TOSS_CLIENT_KEY: CK, TOSS_SECRET_KEY: SK, SHOP_TESTERS: "Mina_07, tester_2", TOSS_API: toss.url } });
  const call = caller(mf);
  let tok = await signUp(call, "mina_07");
  const tokOther = await signUp(call, "nobody_1");
  let r = await call("GET", "/shop");
  const anon = r.j.open === false && r.j.why === "soon";
  r = await call("GET", "/shop", undefined, tok);
  const tester = r.j.open === true && r.j.test === true && r.j.why === "";
  r = await call("GET", "/shop", undefined, tokOther);
  const other = r.j.open === false && r.j.why === "soon";
  r = await call("POST", "/shop/order", { o: newOrder(), n: 3, cur: "KRW" }, tokOther);
  check("with test keys the shop opens only to the testers named (SHOP_TESTERS), and says it is a test", anon && tester && other && r.status === 403, [anon, tester, other, r.status]);

  const bads = [];
  for (const b of [{ o: "abc", n: 3, cur: "KRW" }, { o: newOrder(), n: 2, cur: "KRW" }, { o: newOrder(), n: "3", cur: "KRW" }, { o: newOrder(), n: 3, cur: "EUR" }, { o: newOrder().toUpperCase(), n: 3, cur: "KRW" }])
    bads.push((await call("POST", "/shop/order", b, tok)).status);
  r = await call("POST", "/shop/order", { o: newOrder(), n: 3, cur: "KRW" });
  check("an order needs the game's new id, a pack the shop sells, won or dollars, and a signed-in player", bads.join() === "400,400,400,400,400" && r.status === 401, [bads, r.status]);

  const o1 = newOrder();
  r = await call("POST", "/shop/order", { o: o1, n: 3, cur: "KRW" }, tok);
  const made = r.status === 201 && r.j.o === o1 && r.j.url === "https://api.example/pay?o=" + o1;
  const again = (await call("POST", "/shop/order", { o: o1, n: 3, cur: "KRW" }, tok)).status;
  const theirs = (await call("GET", "/shop/order/" + o1, undefined, tokOther)).status;
  r = await call("GET", "/shop/order/" + o1, undefined, tok);
  check("an order is made once, for the account that made it, and its payment page is on this server",
    made && again === 409 && theirs === 404 && r.j.state === "new" && r.j.n === 3, [made, again, theirs, r.j]);

  const ghost = newOrder();
  r = await call("GET", "/pay?o=" + ghost);
  const waits = r.status === 200 && r.text.includes('http-equiv="refresh"') && r.text.includes(`url=/pay?o=${ghost}&amp;try=1`);
  r = await call("GET", "/pay?o=" + ghost + "&try=12");
  check("the payment page waits a moment for an order the game is still sending, then gives up", waits && r.status === 404 && !r.text.includes("refresh"), [waits, r.status]);

  r = await call("GET", "/pay?o=" + o1);
  const csp = r.headers.get("content-security-policy") || "";
  check("the payment page shows what is bought and for how much, with Toss's window, and cannot be framed",
    r.status === 200 && r.text.includes("국방온라인: 야르07 코인 3개") && r.text.includes("1,500원") && r.text.includes("시험 결제예요")
      && r.text.includes('src="https://js.tosspayments.com/v2/standard"') && r.text.includes(CK) && r.text.includes('"method"') === false
      && csp.includes("frame-ancestors 'none'") && r.headers.get("x-content-type-options") === "nosniff", [r.status, csp]);
  check("the secret key is never on a page", !r.text.includes(SK) && !r.text.includes(SK.slice(8)), "");

  const oUsd = newOrder();
  await call("POST", "/shop/order", { o: oUsd, n: 3, cur: "USD" }, tok);
  r = await call("GET", "/pay?o=" + oUsd);
  check("in dollars the page asks PayPal for 1.00 dollar for 3 coins", r.status === 200 && r.text.includes("$1.00") && r.text.includes("PayPal") && r.text.includes("FOREIGN_EASY_PAY") && r.text.includes('"amount":"1.00"'), r.status);

  // paid
  r = await call("GET", `/pay/done?paymentKey=pk_ok_000001&orderId=${o1}&amount=1500`);
  const c1 = confirms(o1);
  const asked = c1.length === 1 && c1[0].auth === "Basic " + Buffer.from(SK + ":").toString("base64") && c1[0].idem.startsWith("confirm-" + o1 + "-")
    && JSON.stringify(c1[0].body) === JSON.stringify({ paymentKey: "pk_ok_000001", orderId: o1, amount: 1500 });
  check("a payment is confirmed with Toss from the server, with the secret key, for the order's own amount", r.status === 200 && r.text.includes("결제가 끝났어요") && asked, [r.status, c1]);
  const p1 = await db.prepare("SELECT paid, updated FROM orders WHERE id = ?1").bind(o1).first();
  check("1.91.0: the server keeps when an order was paid, to the second (the coin history's purchases)", Number.isInteger(p1.paid) && p1.paid === p1.updated && Math.abs(p1.paid - now()) <= 5, p1);
  r = await call("GET", "/shop/order/" + o1, undefined, tok);
  const state = r.j.state === "paid" && r.j.tbuy && r.j.tbuy[o1] === 3 && Object.keys(r.j.buy).length === 0;
  await call("PUT", "/save", { data: { money: 5, coin: { d0: 20803, use: {}, spent: {}, tspent: {} } }, base: 0 }, tok);
  r = await call("GET", "/save", undefined, tok);
  const read = r.j.save && r.j.save.data.coin.tbuy && r.j.save.data.coin.tbuy[o1] === 3 && !("buy" in r.j.save.data.coin);
  r = await call("PUT", "/save", { data: { money: 6, coin: { d0: 20803, use: {}, spent: {}, tspent: {}, buy: { y7forged: 99 }, tbuy: { y7forged: 99 } } }, base: 1 }, tok);
  const written = r.status === 200 && r.j.coin && JSON.stringify(r.j.coin.tbuy) === JSON.stringify({ [o1]: 3 }) && !("buy" in r.j.coin);
  check("the coins bought are the account's at once, as the server says: in the order, in the save handed out and in the save written (whatever the game sent)",
    state && read && written, [state, read, written]);
  r = await call("GET", `/pay/done?paymentKey=pk_ok_000001&orderId=${o1}&amount=1500`);
  const kept1 = (await db.prepare("SELECT kept FROM orders WHERE id = ?1").bind(o1).first()).kept;
  check("the page coming back again (a reload) asks Toss nothing more and pays nothing twice", r.text.includes("결제가 끝났어요") && confirms(o1).length === 1 && kept1 === 3, [confirms(o1).length, kept1]);

  // not paid
  const o2 = newOrder();
  await call("POST", "/shop/order", { o: o2, n: 10, cur: "KRW" }, tok);
  r = await call("GET", `/pay/done?paymentKey=pk_ok_000002&orderId=${o2}&amount=500`);
  const st2 = (await db.prepare("SELECT state FROM orders WHERE id = ?1").bind(o2).first()).state;
  check("a payment coming back with another amount than the order's is not confirmed", r.status === 400 && r.text.includes("금액이 주문과 달라요") && confirms(o2).length === 0 && st2 === "new", [r.status, st2]);

  const o3 = newOrder();
  await call("POST", "/shop/order", { o: o3, n: 10, cur: "KRW" }, tok);
  toss.how.set("pk_reject_0003", { reject: "REJECT_CARD_PAYMENT" });
  r = await call("GET", `/pay/done?paymentKey=pk_reject_0003&orderId=${o3}&amount=5000`);
  const turned = r.status === 402 && r.text.includes("카드사에서 결제를 거절했어요") && !r.text.includes("<b>카드사");
  const st3 = (await db.prepare("SELECT state, kept FROM orders WHERE id = ?1").bind(o3).first());
  const page3 = await call("GET", "/pay?o=" + o3);
  r = await call("GET", `/pay/done?paymentKey=pk_ok_000003&orderId=${o3}&amount=5000`);
  const st3b = (await db.prepare("SELECT state, kept FROM orders WHERE id = ?1").bind(o3).first());
  check("a card the card company turns down gives no coins, says so in the shop's words, and the order can be paid again",
    turned && st3.state === "failed" && st3.kept === 0 && page3.status === 200 && page3.text.includes("결제하기") && st3b.state === "paid" && st3b.kept === 10,
    [turned, st3, page3.status, st3b]);

  const o4 = newOrder();
  await call("POST", "/shop/order", { o: o4, n: 1, cur: "KRW" }, tok);
  toss.how.set("pk_down_0004", { down: true });
  r = await call("GET", `/pay/done?paymentKey=pk_down_0004&orderId=${o4}&amount=500`);
  const waiting = r.status === 202 && r.text.includes("확인하는 중");
  const st4 = (await db.prepare("SELECT state FROM orders WHERE id = ?1").bind(o4).first()).state;
  r = await call("GET", "/shop/order/" + o4, undefined, tok);
  const soon = r.j.state === "paying";   // (asked again only after 20 seconds)
  await db.prepare("UPDATE orders SET updated = ?2 WHERE id = ?1").bind(o4, now() - 30).run();
  r = await call("GET", "/shop/order/" + o4, undefined, tok);
  check("when Toss's answer is lost the order waits, and is looked up again: paid once Toss says so",
    waiting && st4 === "paying" && soon && r.j.state === "paid" && r.j.tbuy[o4] === 1, [waiting, st4, soon, r.j]);

  const o5 = newOrder();
  await call("POST", "/shop/order", { o: o5, n: 30, cur: "KRW" }, tok);
  toss.how.set("pk_already_0005", { already: true });
  r = await call("GET", `/pay/done?paymentKey=pk_already_0005&orderId=${o5}&amount=15000`);
  const st5 = (await db.prepare("SELECT state, kept FROM orders WHERE id = ?1").bind(o5).first());
  check("a payment Toss says was already done is looked up, not lost", r.text.includes("결제가 끝났어요") && st5.state === "paid" && st5.kept === 30, st5);

  const o6 = newOrder();
  await call("POST", "/shop/order", { o: o6, n: 1, cur: "KRW" }, tok);
  toss.how.set("pk_odd_0006", { odd: true });
  r = await call("GET", `/pay/done?paymentKey=pk_odd_0006&orderId=${o6}&amount=500`);
  const st6 = (await db.prepare("SELECT state, kept FROM orders WHERE id = ?1").bind(o6).first());
  check("a payment Toss tells with another amount gives no coins and is left for the owner to look at", r.text.includes("결제를 확인하고 있어요") && st6.state === "check" && st6.kept === 0, st6);

  const o7 = newOrder();
  await call("POST", "/shop/order", { o: o7, n: 1, cur: "KRW" }, tok);
  r = await call("GET", `/pay/fail?code=REJECT_CARD_COMPANY&message=${encodeURIComponent("<script>alert(1)</script>")}&orderId=${o7}`);
  const own = r.text.includes("카드사에서 결제를 거절했어요") && !r.text.includes("alert(1)") && r.text.includes("다시 결제하기");
  r = await call("GET", `/pay/fail?code=${encodeURIComponent('<img src=x onerror="alert(2)">')}&orderId=${o7}`);
  check("the fail page says why in its own words, never what the address says", own && !r.text.includes("<img") && !r.text.includes("alert(2)") && r.text.includes("돈은 나가지 않았어요"), own);

  // the webhook (o1's payment set 100 seconds back first: its refund's own time told apart from it)
  const tb = now();
  await db.prepare("UPDATE orders SET paid = ?2, updated = ?2 WHERE id = ?1").bind(o1, tb - 100).run();
  const hook = (o, status) => call("POST", "/shop/hook", { eventType: "PAYMENT_STATUS_CHANGED", createdAt: "2026-12-19T10:00:00", data: { orderId: o, status } });
  await hook(o2, "DONE");   // (o2 was never paid: a forged hook)
  const st2b = (await db.prepare("SELECT state, kept FROM orders WHERE id = ?1").bind(o2).first());
  await hook(o5, "CANCELED");   // (Toss says it is still DONE)
  const st5b = (await db.prepare("SELECT state, kept FROM orders WHERE id = ?1").bind(o5).first());
  toss.pays.get("pk_ok_000001").status = "CANCELED";
  await hook(o1, "CANCELED");
  Object.assign(toss.pays.get("pk_ok_000003"), { status: "PARTIAL_CANCELED", totalAmount: 5000, balanceAmount: 2500 });
  await hook(o3, "PARTIAL_CANCELED");
  const st1 = (await db.prepare("SELECT state, kept FROM orders WHERE id = ?1").bind(o1).first());
  const st3c = (await db.prepare("SELECT state, kept FROM orders WHERE id = ?1").bind(o3).first());
  r = await call("GET", "/shop/order/" + o3, undefined, tok);
  check("Toss's webhook is never believed, only looked up: a refund takes the coins away, a part refunded the part",
    st2b.state === "new" && st2b.kept === 0 && st5b.state === "paid" && st5b.kept === 30 && st1.state === "refunded" && st1.kept === 0
      && st3c.state === "refunded" && st3c.kept === 5 && !(o1 in r.j.tbuy) && r.j.tbuy[o3] === 5, [st2b, st5b, st1, st3c]);

  // the coin history's purchases (1.91.0, the owner's B-86: "언제 몇시 몇분 몇초에 코인을 샀고")
  const r1 = await db.prepare("SELECT paid, updated FROM orders WHERE id = ?1").bind(o1).first();
  await db.prepare("UPDATE orders SET paid = ?2 WHERE id = ?1").bind(o5, tb - 10).run();
  await db.prepare("UPDATE orders SET paid = ?2 WHERE id = ?1").bind(o4, tb - 20).run();
  await db.prepare("UPDATE orders SET paid = ?2 WHERE id = ?1").bind(o3, tb - 30).run();
  const noAuth = (await call("GET", "/shop/orders")).status;
  const otherList = (await call("GET", "/shop/orders", undefined, tokOther)).j;
  r = await call("GET", "/shop/orders", undefined, tok);
  const L = r.j && r.j.orders, byId = Object.fromEntries((L || []).map((x) => [x.o, x]));
  check("1.91.0: a refund keeps when the order was paid, and has its own time", r1.paid === tb - 100 && r1.updated >= tb - 5, [r1, tb]);
  check("1.91.0: the coin history's purchases, for a signed-in account alone: the orders ever paid, the newest first, each with when it was paid and refunded, the coins it was and still holds, its money and whether it was a test (never one not paid, nor another account's)",
    noAuth === 401 && Array.isArray(otherList.orders) && otherList.orders.length === 0 && r.status === 200 && Array.isArray(L)
      && L.map((x) => x.o).join() === [o5, o4, o3, o1].join()
      && JSON.stringify(byId[o5]) === JSON.stringify({ o: o5, n: 30, kept: 30, cur: "KRW", amount: "15000", test: true, state: "paid", method: "카드", paid: tb - 10, back: null })
      && byId[o3].kept === 5 && byId[o3].n === 10 && byId[o3].state === "refunded" && byId[o3].paid === tb - 30 && Number.isInteger(byId[o3].back)
      && byId[o1].kept === 0 && byId[o1].state === "refunded" && byId[o1].paid === tb - 100 && byId[o1].back === r1.updated
      && byId[o4].n === 1 && byId[o4].back === null && !(o2 in byId) && !(o6 in byId) && !(o7 in byId) && !(oUsd in byId),
    [noAuth, otherList, r.status, L]);

  // an earlier game
  await call("PUT", "/save", { data: { money: 7, coin: { d0: 20803, use: { a: 1 }, spent: { a: 2 }, tspent: { a: 4 }, log: [[1766300000, 20, "fe"], [1766300100, 2, "bh"]], t0: 1766200000 } }, base: 2 }, tok);
  await call("PUT", "/save", { data: { money: 8, coin: { d0: 20803, use: { a: 1 } } }, base: 3 }, tok);
  r = await call("GET", "/save", undefined, tok);
  const c = r.j.save.data.coin;
  const keptUsed = c.spent && c.spent.a === 2 && c.tspent && c.tspent.a === 4 && c.tbuy[o5] === 30;
  await call("PUT", "/save", { data: { money: 9 }, base: 4 }, tok);
  r = await call("GET", "/save", undefined, tok);
  const c2 = r.j.save.data.coin || {};
  check("a game that knows nothing of bought coins (the app 1.81.0) loses neither them nor the count of those used",
    keptUsed && c2.tspent && c2.tspent.a === 4 && c2.tbuy && c2.tbuy[o5] === 30, [c, c2]);
  check("1.91.0: nor the coin history's own, when and where coins were used (log) and when the coins began (t0)",
    JSON.stringify(c.log) === JSON.stringify([[1766300000, 20, "fe"], [1766300100, 2, "bh"]]) && c.t0 === 1766200000
      && JSON.stringify(c2.log) === JSON.stringify(c.log) && c2.t0 === 1766200000, [c.log, c.t0, c2.log, c2.t0]);

  // too many, too old
  let made2 = 0, last = 0;
  for (let i = 0; i < 25 && last !== 429; i++) {
    last = (await call("POST", "/shop/order", { o: newOrder(), n: 1, cur: "KRW" }, tok)).status;
    if (last === 201) made2++;
  }
  const inHour = (await db.prepare("SELECT COUNT(*) AS n FROM orders WHERE user = 'mina_07'").first()).n;
  check("an account tries at most 20 orders an hour (the try with an id already taken counted too)", last === 429 && made2 === 11 && inHour === 19, [made2, last, inHour]);

  const t = now(), oOld = newOrder(), oStuck = newOrder(), oLate = newOrder();
  await db.prepare("INSERT INTO orders (id, user, coins, kept, cur, amount, mode, state, created, updated) VALUES (?1, 'mina_07', 1, 0, 'KRW', '500', 'test', 'new', ?2, ?2), (?3, 'mina_07', 3, 0, 'KRW', '1500', 'test', 'new', ?4, ?4)")
    .bind(oOld, t - 90000, oLate, t - 4000).run();
  toss.pays.set("pk_stuck_0008", { paymentKey: "pk_stuck_0008", orderId: oStuck, status: "DONE", totalAmount: 1500, balanceAmount: 1500, currency: "KRW", method: "카드" });
  await db.prepare("INSERT INTO orders (id, user, coins, kept, cur, amount, mode, state, pkey, created, updated) VALUES (?1, 'mina_07', 3, 0, 'KRW', '1500', 'test', 'paying', 'pk_stuck_0008', ?2, ?2)").bind(oStuck, t - 700).run();
  r = await call("GET", "/pay?o=" + oLate);
  const late = r.status === 410 && r.text.includes("주문 시간이 지났어요");
  await (await mf.getWorker()).scheduled({ cron: "17 19 * * *" });
  const sOld = (await db.prepare("SELECT state FROM orders WHERE id = ?1").bind(oOld).first()).state;
  const sStuck = (await db.prepare("SELECT state, kept FROM orders WHERE id = ?1").bind(oStuck).first());
  check("an order is paid within the hour it was made, or not at all", late, r.status);
  check("once a day the server lets go of orders never paid, and asks again about payments never heard back", sOld === "expired" && sStuck.state === "paid" && sStuck.kept === 3, [sOld, sStuck]);

  // the account deleted
  r = await call("POST", "/delete", { key: keyOf("mina_07", PW) }, tok);
  const gone = r.status === 200;
  const left = (await db.prepare("SELECT COUNT(*) AS n FROM orders WHERE user LIKE '-mina_07-%'").first()).n;
  tok = await signUp(call, "mina_07");
  const theirOrder = (await call("GET", "/shop/order/" + o5, undefined, tok)).status;
  r = await call("PUT", "/save", { data: { money: 1 }, base: 0 }, tok);
  check("an account deleted leaves its orders as the payments' record, and a new account of the same id gets none of its coins",
    gone && left === 22 && theirOrder === 404 && r.status === 200 && r.j.coin === null, [gone, left, theirOrder, r.j]);
  await mf.dispose();

  // ---- live keys
  {
    const bare = await startServer({ bindings: { TOSS_CLIENT_KEY: LIVE_CK, TOSS_SECRET_KEY: LIVE_SK, TOSS_API: toss.url } });
    const callB = caller(bare.mf);
    const tb = await signUp(callB, "live_one");
    const shut = (await callB("GET", "/shop", undefined, tb)).j;
    await bare.mf.dispose();
    const live = await startServer({ bindings: { TOSS_CLIENT_KEY: LIVE_CK, TOSS_SECRET_KEY: LIVE_SK, TOSS_API: toss.url, SELLER_INFO: "상호: 야르 공방|대표자: 김<b>철수</b>" } });
    const callL = caller(live.mf);
    const tl = await signUp(callL, "live_one");
    const open = (await callL("GET", "/shop", undefined, tl)).j;
    const anonL = (await callL("GET", "/shop")).j;
    check("live keys open the shop only with who sells (SELLER_INFO), and then to every signed-in player",
      shut.open === false && open.open === true && open.test === false && anonL.open === false && anonL.why === "sign", [shut, open, anonL]);
    const oL = newOrder();
    await callL("POST", "/shop/order", { o: oL, n: 100, cur: "KRW" }, tl);
    r = await callL("GET", "/pay?o=" + oL);
    check("the payment page names who sells, and is no test", r.status === 200 && r.text.includes("상호: 야르 공방") && r.text.includes("김&lt;b&gt;철수&lt;/b&gt;") && !r.text.includes("<b>철수") && !r.text.includes("시험 결제") && r.text.includes("50,000원"), r.status);
    const tt = now(), oT = newOrder(), oM = newOrder();
    await live.db.prepare("INSERT INTO orders (id, user, coins, kept, cur, amount, mode, state, created, updated) VALUES (?1, 'live_one', 10, 10, 'KRW', '5000', 'test', 'paid', ?3, ?3), (?2, 'live_one', 3, 3, 'KRW', '1500', 'live', 'paid', ?3, ?3)")
      .bind(oT, oM, tt).run();
    r = await callL("PUT", "/save", { data: { coin: { d0: 20803, use: {}, spent: {}, tspent: { a: 7 } } }, base: 0 }, tl);
    const w = r.j.coin;
    r = await callL("GET", "/save", undefined, tl);
    const g = r.j.save.data.coin;
    check("once live, coins bought in a test go, and only coins bought with money count", JSON.stringify(w.buy) === JSON.stringify({ [oM]: 3 }) && !("tbuy" in w) && JSON.stringify(g.buy) === JSON.stringify({ [oM]: 3 }) && !("tbuy" in g), [w, g]);
    const hl = (await callL("GET", "/shop/orders", undefined, tl)).j.orders;
    check("1.91.0: once live the coin history lists no test purchase, and an order paid before 1.91.0 (no time of payment kept) at its last change",
      hl.length === 1 && hl[0].o === oM && hl[0].paid === tt && hl[0].test === false && hl[0].n === 3, hl);
    const many = [];
    for (let i = 0; i < 70; i++) many.push(live.db.prepare("INSERT INTO orders (id, user, coins, kept, cur, amount, mode, state, created, updated) VALUES (?1, 'live_one', 1, 1, 'KRW', '500', 'live', 'paid', ?2, ?2)").bind(newOrder(), tt + 1 + i));
    await live.db.batch(many);
    r = await callL("GET", "/save", undefined, tl);
    const b = r.j.save.data.coin.buy, sum = Object.values(b).reduce((a, x) => a + x, 0);
    check("an account's orders are listed one by one up to 64, the oldest added up", Object.keys(b).length === 64 && b._ === 10 && sum === 73 && !(oM in b), [Object.keys(b).length, b._, sum]);
    await live.mf.dispose();
  }

  // ---- the game's money, and gifts (1.118.0, the owner's C-38: "이제 게임내 원화도 실제 돈으로 살수 있다. 비율은 100대1이고 달러는 코인과
  // 똑같이 1달러에 1500원으로치니까 인게임 15만원이다. … 그리고 결제할 때선물하기 기능도있다. 가격은 같다.")
  {
    const s = await startServer({ bindings: { TOSS_CLIENT_KEY: CK, TOSS_SECRET_KEY: SK, SHOP_TESTERS: "giver_1,taker_1,gone_one", TOSS_API: toss.url } });
    const c = caller(s.mf), db2 = s.db;
    const giver = await signUp(c, "giver_1"), taker = await signUp(c, "taker_1"), gone = await signUp(c, "gone_one");
    await signUp(c, "no_tester");
    const order = async (body, tok) => { const o = newOrder(), q = await c("POST", "/shop/order", { o, cur: "KRW", ...body }, tok); return { o, status: q.status, j: q.j }; };
    const pay = (o, pk, amount) => c("GET", `/pay/done?paymentKey=${pk}&orderId=${o}&amount=${amount}`);
    let q = await c("GET", "/shop", undefined, giver);
    const cash = q.j.cash || [];
    check("1.118.0: the shop sells the game's money too, at 100 won in the game for a won and 150,000 for a dollar, in the coins' five prices",
      cash.map((x) => x.w).join() === "50000,150000,500000,1500000,5000000" && cash.every((x) => x.w === x.krw * 100) && cash.find((x) => x.usd === "1.00").w === 150000
        && cash.map((x) => x.krw + x.usd).join() === q.j.packs.map((x) => x.krw + x.usd).join(), cash);

    const wrong = [];
    for (const b of [{ n: 3, kind: "cash" }, { n: 150000 }, { n: 150000, kind: "gold" }, { n: 3, to: 7 }]) wrong.push((await order(b, giver)).status);
    const m1 = await order({ n: 150000, kind: "cash" }, giver);
    q = await c("GET", "/pay?o=" + m1.o);
    const usd = await order({ n: 150000, kind: "cash", cur: "USD" }, giver), qu = await c("GET", "/pay?o=" + usd.o);
    check("1.118.0: money is ordered by its own packs, and its page says what it is, what it costs, and that it is money of the game's only",
      wrong.join() === "400,400,400,400" && m1.status === 201 && q.status === 200 && q.text.includes("국방온라인: 야르07 게임 돈 150,000원") && q.text.includes(">1,500원<") && q.text.includes("게임 안에서만 쓰고, 진짜 돈으로 바꿀 수 없어요")
        && !q.text.includes("받는 사람</span>") && qu.text.includes("$1.00") && qu.text.includes("In-game money 150,000") && !qu.text.includes("Coins x"), [wrong, m1.status, q.status]);
    q = await pay(m1.o, "pk_cash_0001", 1500);
    const said = q.status === 200 && q.text.includes("게임 돈 150,000원이 계정에 들어갔어요");
    q = await c("GET", "/shop/order/" + m1.o, undefined, giver);
    const st = q.j;
    await c("PUT", "/save", { data: { money: 5, coin: { d0: 20803, use: {}, spent: {}, tspent: {}, cspent: { a: 40000 }, tcspent: { a: 20000 }, got: { a: 2 }, gspent: { a: 1 }, log: [], gifts: [[1766300000000, "c+", 2, "미나"]], cash: { y7forged: 9e9 }, tcash: { y7forged: 9e9 } } }, base: 0 }, giver);
    q = await c("GET", "/save", undefined, giver);
    const sv = q.j.save.data;
    check("1.118.0: money bought is the account's as the server says, apart from the coins and from what the game earned: in the order, and in the save whatever the game sent",
      said && st.state === "paid" && st.kind === "cash" && st.n === 150000 && st.to === "" && JSON.stringify(st.tcash) === JSON.stringify({ [m1.o]: 150000 }) && Object.keys(st.tbuy).length === 0 && Object.keys(st.cash).length === 0
        && sv.money === 5 && JSON.stringify(sv.coin.tcash) === JSON.stringify({ [m1.o]: 150000 }) && !("cash" in sv.coin) && !("tbuy" in sv.coin), [said, st, sv]);
    await c("PUT", "/save", { data: { money: 6, coin: { d0: 20803, use: { a: 1 }, spent: {}, tspent: {}, log: [[1766300000, 20, "fe"]] } }, base: 1 }, giver);   // (a game of 1.86 to 1.117)
    await c("PUT", "/save", { data: { money: 7 }, base: 2 }, giver);   // (the app 1.81.0)
    q = await c("GET", "/save", undefined, giver);
    const kept = q.j.save.data.coin;
    check("1.118.0: an earlier game loses none of it: how much of the money bought was used, how many of the coins friends handed over, and the list of it (how many they handed over is the server's to say: 1.120.0)",
      kept.cspent.a === 40000 && kept.tcspent.a === 20000 && !("got" in kept) && kept.gspent.a === 1 && JSON.stringify(kept.gifts) === JSON.stringify([[1766300000000, "c+", 2, "미나"]]) && kept.tcash[m1.o] === 150000 && kept.log.length === 1, kept);

    // a gift
    const nobody = await order({ n: 3, to: "nobody_there" }, giver), noTester = await order({ n: 3, to: "no_tester" }, giver), self = await order({ n: 3, to: " Giver_1 " }, giver);
    const g1 = await order({ n: 3, to: "Taker_1" }, giver), g2 = await order({ n: 500000, kind: "cash", to: "taker_1" }, giver);
    const selfRow = await db2.prepare("SELECT user, payer FROM orders WHERE id = ?1").bind(self.o).first();
    q = await c("GET", "/pay?o=" + g1.o);
    const names = q.text.includes("받는 사람") && q.text.includes("taker_1") && q.text.includes("1,500원");
    check("1.118.0: a gift is for an account that is there (in a test, a tester's), at the same price, and its page names who gets it; to yourself is no gift",
      nobody.status === 404 && nobody.j.error === "who" && noTester.status === 403 && noTester.j.error === "test" && self.status === 201 && selfRow.user === "giver_1" && selfRow.payer === null && g1.status === 201 && g2.status === 201 && names,
      [nobody, noTester, self.status, selfRow, g1.status, g2.status, names]);
    const strangers = (await c("GET", "/shop/order/" + g1.o, undefined, gone)).status;
    const p1 = await pay(g1.o, "pk_gift_0001", 1500), p2 = await pay(g2.o, "pk_gift_0002", 5000);
    const his = (await c("GET", "/shop/order/" + g1.o, undefined, giver)).j, hers = (await c("GET", "/shop/order/" + g2.o, undefined, taker)).j;
    await c("PUT", "/save", { data: { money: 1, coin: { d0: 20803, use: {} } }, base: 0 }, taker);
    const got = (await c("GET", "/save", undefined, taker)).j.save.data.coin, mine = (await c("GET", "/save", undefined, giver)).j.save.data.coin;
    check("1.118.0: a gift paid for is the other's alone: in her save, not in his; his game hears that it is paid, a stranger's nothing",
      strangers === 404 && p1.text.includes("선물했어요") && p1.text.includes("코인 3개가 taker_1 계정에 들어갔어요") && p2.text.includes("게임 돈 500,000원이 taker_1 계정에 들어갔어요")
        && his.state === "paid" && his.to === "taker_1" && !(g1.o in his.tbuy) && !(g2.o in his.tcash) && hers.state === "paid" && hers.to === "" && hers.tbuy[g1.o] === 3 && hers.tcash[g2.o] === 500000
        && got.tbuy[g1.o] === 3 && got.tcash[g2.o] === 500000 && !("tbuy" in mine) && !(g2.o in mine.tcash), [strangers, his, hers, got, mine]);
    const oldHis = (await c("GET", "/shop/orders", undefined, giver)).j.orders, oldHers = (await c("GET", "/shop/orders", undefined, taker)).j.orders;
    const newHis = (await c("GET", "/shop/orders?v=2", undefined, giver)).j.orders, newHers = (await c("GET", "/shop/orders?v=2", undefined, taker)).j.orders;
    const at = (L, o) => L.find((x) => x.o === o) || {};
    check("1.118.0: the history tells who gave what to whom (what it cost and how it was paid only to who paid); an earlier game hears of the coins its account holds and nothing else",
      oldHis.length === 0 && oldHers.map((x) => x.o).join() === g1.o && !("kind" in oldHers[0])
        && newHis.length === 3 && at(newHis, m1.o).kind === "cash" && at(newHis, m1.o).gift === "" && at(newHis, m1.o).who === "" && at(newHis, g1.o).gift === "to" && at(newHis, g1.o).who === "taker_1" && at(newHis, g1.o).amount === "1500"
        && newHers.length === 2 && at(newHers, g2.o).kind === "cash" && at(newHers, g2.o).gift === "from" && at(newHers, g2.o).who === "giver_1" && at(newHers, g2.o).amount === "" && at(newHers, g2.o).method === "", [oldHis, oldHers, newHis, newHers]);
    Object.assign(toss.pays.get("pk_gift_0002"), { status: "PARTIAL_CANCELED", totalAmount: 5000, balanceAmount: 2000 });
    await c("POST", "/shop/hook", { eventType: "PAYMENT_STATUS_CHANGED", data: { orderId: g2.o, status: "PARTIAL_CANCELED" } });
    q = await c("GET", "/shop/order/" + g2.o, undefined, taker);
    check("1.118.0: money refunded in part goes in the same part, from whoever holds it", q.j.state === "refunded" && q.j.tcash[g2.o] === 200000, q.j);

    // who it is for has left
    const g3 = await order({ n: 1, to: "gone_one" }, giver), asks = toss.log.length;
    const g4 = await order({ n: 1, to: "taker_1" }, gone);
    await pay(g4.o, "pk_gift_0004", 500);
    const bye = (await c("POST", "/delete", { key: keyOf("gone_one", PW) }, gone)).status;
    const asked2 = toss.log.length;
    const page3 = await c("GET", "/pay?o=" + g3.o), done3 = await pay(g3.o, "pk_gift_0003", 500);
    const r3 = await db2.prepare("SELECT state, kept, user FROM orders WHERE id = ?1").bind(g3.o).first(), from = at((await c("GET", "/shop/orders?v=2", undefined, taker)).j.orders, g4.o);
    check("1.118.0: once the account a gift is for is deleted nothing is paid for it; what a deleted account gave stays, its giver no longer named",
      bye === 200 && page3.status === 410 && done3.status === 410 && page3.text.includes("돈은 나가지 않았어요") && toss.log.length === asked2 && asks < asked2 && r3.state === "new" && r3.kept === 0 && r3.user.startsWith("-gone_one-")
        && from.gift === "from" && from.who === "" && from.kept === 1, [bye, page3.status, done3.status, toss.log.length - asked2, r3, from]);
    const many = [];
    for (let i = 0; i < 20; i++) many.push(db2.prepare("INSERT INTO orders (id, user, coins, kept, cur, amount, mode, state, created, updated, kind) VALUES (?1, 'taker_1', 50000, 50000, 'KRW', '500', 'test', 'paid', ?2, ?2, 'cash')").bind(newOrder(), now() + 1 + i));
    await db2.batch(many);
    const full = (await c("GET", "/save", undefined, taker)).j.save.data.coin.tcash, sum = Object.values(full).reduce((a, x) => a + x, 0);
    check("1.118.0: of the money bought a save names sixteen orders, the older ones added up", Object.keys(full).length === 16 && sum === 200000 + 20 * 50000 && full._ === 200000 + 5 * 50000, [Object.keys(full).length, sum, full._]);
    await s.mf.dispose();
  }
  await toss.close();
}
