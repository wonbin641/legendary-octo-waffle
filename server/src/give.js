// Money and coins handed to a friend (1.120.0, the owner's C-41: "응 건네기를 계정 서버가 맡게 고쳐.")
//
// Friends hand each other money and coins between two stages (the owner's C-38: "내무반에서 팀원과 팀장끼리 자유롭게 코인과 돈을 교환할 수
// 있다"). Until 1.119.1 the two games settled that between themselves, and whoever wrote a number into his save, or into the letter,
// had as much to hand over: made-up coins went into honest players' accounts (the owner's C-40: "이문제는 심각한 문제야"). Now the giver's
// game asks here, and here it is moved, in one statement: gone from the one and come to the other, or neither. Both have to be signed
// in: it is accounts that give and get.
//
// What moves comes out of the giver's pockets, which are told apart, for not all of them can be counted here:
//   cash, buy (tcash, tbuy: bought in a test)   what was paid for. There is as much as the ledger says (shop.js) less what he has used.
//       It stays what it is, the friend's to use and to hand on, and has no limit
//   wgot, got   of the next two, what friends handed over to him: counted here as well, so there is as much as came less what he has used
//   free        the coins the game gives: five at first and one a day. The days are counted here, so there are no more than those
//   won         the money the game paid him. The fights run on the players' own computers, and nobody here can tell a sum won from one
//               made up: this pocket alone is taken at the game's word
// So of the last four there is only so much a day: from one account GIVE_DAY (the owner's: a million won and five coins), and to one
// TAKE_DAY, as much as three friends may give (a room has four; a hundred accounts made for it bring nobody more than that). To the
// friend they come as wgot and got. A day is Korea's, as the coins' are.
//
//   GET  /give?to=<id>   -> 200 {give: {won, coin}, take: {won, coin}, test}   what I may still hand over today of what has a limit, and
//                           what he may still be handed; test: whether what was bought in a test may go to him   404 who   400 self   429 wait
//   POST /give {id, to, won, free, wgot, got, cash, tcash, buy, tbuy, used, d0}   (what is nothing may be left out)
//                        -> 200 {id, from, to, won, ..., at, coin, give, take}   coin: his ledger as it stands after it
//                           id: the game's new name for it (GIVE_RE): asked again under the same one it answers as before and moves
//                           nothing twice. used: of each pocket but won, how much he has used, and d0, the day his coins began, both as
//                           his game counts them now
//                           400 bad, self   403 test   404 who   409 taken; day, full, short {give, take, coin}   429 wait
//   GET  /give/<id>      -> 200 {id, from, to, won, ..., at, coin}   404   (for the one who gave and the one who got: coin is the asker's own)
//   GET  /gives          -> 200 {gives: [{id, way, who, won, coin, test, at}], all: {to: {won, coin}, from: {won, coin}}}   what was handed
//                           over, by me (way "to") and to me ("from"), the newest LIST of them, all pockets added up; and the sums of all there are

import { shopMode, isTester, ledger, named, sumOf } from "./shop.js";

export const GIVE_DAY = { won: 1000000, coin: 5 };
export const TAKE_DAY = { won: 3000000, coin: 15 };
const COIN_START = 5, COIN_EPOCH = 20803;   // the free coins as the game counts them (store.gd): so many at first, one a day from no earlier than this day
const LIST = 100;
const GIVE_LIMIT = [40, 3600], GIVE_DAILY = [100, 86400], LOOK_LIMIT = [240, 3600];   // hand-overs an account asks for in an hour and in a day, and looks at what may go
const PARTS = ["won", "free", "wgot", "got", "cash", "tcash", "buy", "tbuy"];
const LIMITED = { won: ["won", "wgot"], coin: ["free", "got"] };
const USED = { free: "use", wgot: "wspent", got: "gspent", cash: "cspent", tcash: "tcspent", buy: "spent", tbuy: "tspent" };   // what of each pocket is used, as the coin record counts it
const CAME = { wgot: "won + wgot", got: "free + got", cash: "cash", tcash: "tcash", buy: "buy", tbuy: "tbuy" };   // ...and what a hand-over puts into it
const ID_RE = /^[a-z0-9_]{3,16}$/, MOST = 1e12;
export const GIVE_RE = /^y791fe[0-9a-f]{20}$/;   // (an order's name to the games before this one, which count what was bought by such; and told from an order's)

const json = (status, body) => new Response(JSON.stringify(body), { status, headers: { "content-type": "application/json; charset=utf-8", "cache-control": "no-store" } });
const kstDay = (t) => Math.floor((t + 9 * 3600) / 86400);
const one = (env, id) => env.DB.prepare("SELECT * FROM gives WHERE id = ?1").bind(id).first();
const there = (env, id) => env.DB.prepare("SELECT id FROM users WHERE id = ?1").bind(id).first();
const testing = (env, a, b) => shopMode(env) === "test" && isTester(env, a) && isTester(env, b);
const told = (r) => ({ id: r.id, from: named(r.giver), to: named(r.taker), ...Object.fromEntries(PARTS.map((k) => [k, r[k]])), at: r.at });
const sum = (what, where) => `(SELECT COALESCE(SUM(${what}), 0) FROM gives WHERE ${where})`;
const number = (v, none) => (Number.isFinite(v) ? Math.floor(v) : none);

// tools: {who, take} from the accounts' own code (index.js), as the shop has them. null: not an address of this file's
export async function giveRoute(req, env, m, path, url, body, t, tools) {
  const look = m === "GET" && path === "/give", ask = m === "POST" && path === "/give", back = m === "GET" && path.startsWith("/give/"), list = m === "GET" && path === "/gives";
  if (!look && !ask && !back && !list) return null;
  const me = await tools.who(req, env, t);
  if (!me) return json(401, { error: "auth" });
  if (ask) return give(env, me, body, t, tools);
  if (list) return gives(env, me);
  if (back) {
    const r = GIVE_RE.test(path.slice(6)) ? await one(env, path.slice(6)) : null;
    return r && (r.giver === me.id || r.taker === me.id) ? json(200, { ...told(r), coin: await ledger(env, me.id) }) : json(404, { error: "nope" });
  }
  const to = (url.searchParams.get("to") || "").trim().toLowerCase();
  if (!ID_RE.test(to)) return json(400, { error: "bad" });
  if (to === me.id) return json(400, { error: "self" });
  const w = await tools.take(env, t, [["give-look:" + me.id, LOOK_LIMIT]]);
  if (w > 0) return json(429, { error: "wait", wait: w });
  if (!(await there(env, to))) return json(404, { error: "who" });
  return json(200, { ...(await rest(env, me.id, to, kstDay(t))), test: testing(env, me.id, to) });
}

// what may still go today of what has a limit: from the one, and to the other
async function rest(env, from, to, day) {
  const cols = [["giver", "?1"], ["taker", "?2"]].flatMap(([who, q]) => Object.keys(LIMITED).map((k) => `${sum(LIMITED[k].join(" + "), `${who} = ${q} AND day = ?3`)} AS ${who}_${k}`));
  const r = await env.DB.prepare("SELECT " + cols.join(", ")).bind(from, to, day).first();
  const left = (most, who) => Object.fromEntries(Object.keys(most).map((k) => [k, Math.max(0, most[k] - r[who + "_" + k])]));
  return { give: left(GIVE_DAY, "giver"), take: left(TAKE_DAY, "taker") };
}

async function give(env, me, body, t, tools) {
  const id = typeof body.id === "string" ? body.id : "", to = typeof body.to === "string" ? body.to.trim().toLowerCase() : "";
  const n = Object.fromEntries(PARTS.map((k) => [k, body[k] === undefined ? 0 : body[k]]));
  if (!GIVE_RE.test(id) || !ID_RE.test(to) || !PARTS.every((k) => Number.isInteger(n[k]) && n[k] >= 0 && n[k] <= MOST) || PARTS.every((k) => n[k] === 0)) return json(400, { error: "bad" });
  if (to === me.id) return json(400, { error: "self" });
  const day = kstDay(t), done = async (r) => json(200, { ...told(r), coin: await ledger(env, me.id), ...(await rest(env, me.id, to, day)) });
  // asked again, the answer not heard: as it was done the first time
  const again = (r) => (r.giver === me.id && r.taker === to && PARTS.every((k) => r[k] === n[k]) ? done(r) : json(409, { error: "taken" }));
  let r = await one(env, id);
  if (r) return again(r);
  const w = await tools.take(env, t, [["give:" + me.id, GIVE_LIMIT], ["give-day:" + me.id, GIVE_DAILY]]);
  if (w > 0) return json(429, { error: "wait", wait: w });
  if (!(await there(env, to))) return json(404, { error: "who" });
  if (n.tcash + n.tbuy > 0 && !testing(env, me.id, to)) return json(403, { error: "test" });   // (nobody but the testers is to have any)
  // how much of each pocket he has used: as his save last said or as his game says now, the more; and since when he has free coins, the
  // earlier. (A game that says too little hands over what it has used itself: never more in all than came into that pocket)
  const s = await env.DB.prepare("SELECT data FROM saves WHERE user = ?1").bind(me.id).first(), rec = (s && JSON.parse(s.data).coin) || {}, says = body.used && typeof body.used === "object" ? body.used : {};
  const used = (k) => Math.max(sumOf(rec[USED[k]]), number(says[k], 0)), d0 = Math.max(COIN_EPOCH, Math.min(number(rec.d0, day), number(body.d0, day)));
  // written if, as it is written, there is as much: the day's limits and what is in each pocket are asked in the one statement
  const args = [id, me.id, to, day, Date.now()], at = (v) => "?" + args.push(v), q = Object.fromEntries(PARTS.map((k) => [k, at(n[k])])), where = ["EXISTS (SELECT 1 FROM users WHERE id = ?2)", "EXISTS (SELECT 1 FROM users WHERE id = ?3)"];
  for (const k in LIMITED) for (const [most, who, p] of [[GIVE_DAY, "giver", "?2"], [TAKE_DAY, "taker", "?3"]])
    where.push(`(${LIMITED[k].map((x) => q[x]).join(" + ")} = 0 OR ${LIMITED[k].map((x) => q[x]).join(" + ")} + ${sum(LIMITED[k].join(" + "), `${who} = ${p} AND day = ?4`)} <= ${at(most[k])})`);
  for (const k in USED) {
    const orders = `(SELECT COALESCE(SUM(kept), 0) FROM orders WHERE user = ?2 AND kind = '${k.endsWith("cash") ? "cash" : "coin"}' AND mode = '${k[0] === "t" ? "test" : "live"}')`;
    const there_ = k === "free" ? at(COIN_START + Math.max(0, day - d0)) : sum(CAME[k], "taker = ?2") + (CAME[k] === k ? " + " + orders : "");
    where.push(`(${q[k]} = 0 OR ${q[k]} + ${at(used(k))} + ${sum(k, "giver = ?2")} <= ${there_})`);
  }
  r = await env.DB.prepare(`INSERT INTO gives (id, giver, taker, day, at, ${PARTS.join(", ")}) SELECT ?1, ?2, ?3, ?4, ?5, ${PARTS.map((k) => q[k]).join(", ")} WHERE ${where.join(" AND ")} ON CONFLICT(id) DO NOTHING RETURNING *`).bind(...args).first();
  if (r) return done(r);
  r = await one(env, id);
  if (r) return again(r);   // (the same one, sent twice at once)
  if (!(await there(env, to))) return json(404, { error: "who" });
  const now = await rest(env, me.id, to, day), over = (left) => Object.keys(LIMITED).some((k) => LIMITED[k].reduce((a, x) => a + n[x], 0) > left[k]);
  return json(409, { error: over(now.give) ? "day" : over(now.take) ? "full" : "short", ...now, coin: await ledger(env, me.id) });
}

async function gives(env, me) {
  const won = "won + wgot + cash + tcash", coin = "free + got + buy + tbuy";
  const [rows, to, from] = (await env.DB.batch([
    env.DB.prepare(`SELECT id, giver, taker, ${won} AS won, ${coin} AS coin, tcash + tbuy AS test, at FROM gives WHERE giver = ?1 OR taker = ?1 ORDER BY at DESC, id LIMIT ?2`).bind(me.id, LIST),
    env.DB.prepare(`SELECT COALESCE(SUM(${won}), 0) AS won, COALESCE(SUM(${coin}), 0) AS coin FROM gives WHERE giver = ?1`).bind(me.id),
    env.DB.prepare(`SELECT COALESCE(SUM(${won}), 0) AS won, COALESCE(SUM(${coin}), 0) AS coin FROM gives WHERE taker = ?1`).bind(me.id),
  ])).map((x) => x.results);
  return json(200, { gives: rows.map((r) => ({ id: r.id, way: r.giver === me.id ? "to" : "from", who: named(r.giver === me.id ? r.taker : r.giver), won: r.won, coin: r.coin, test: r.test > 0, at: r.at })), all: { to: to[0], from: from[0] } });
}

// an account deleted: what it gave and got stays, for what others have hangs on it, under a name no new account can take (as its orders).
// Once both of the two are gone nothing hangs on it any more, and it goes. (Two statements, for the one batch that deletes an account)
export function forgetGives(env, id, t) {
  return [
    env.DB.prepare("UPDATE gives SET giver = CASE WHEN giver = ?1 THEN '-' || giver || '-' || ?2 ELSE giver END, taker = CASE WHEN taker = ?1 THEN '-' || taker || '-' || ?2 ELSE taker END WHERE giver = ?1 OR taker = ?1").bind(id, t),
    env.DB.prepare("DELETE FROM gives WHERE (giver = '-' || ?1 || '-' || ?2 AND taker LIKE '-%') OR (taker = '-' || ?1 || '-' || ?2 AND giver LIKE '-%')").bind(id, t),
  ];
}
