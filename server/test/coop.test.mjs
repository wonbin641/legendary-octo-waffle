// Checks the relay of 협동 (server/coop) in Cloudflare's own runtime (workerd, through Miniflare).
// Run: node test/coop.test.mjs   (in server/)      --serve=8787: only the relay itself, for copies of the game to meet on
//   (godot/tests/coop.sh ... --relay=ws://127.0.0.1:8787)
import * as MF from "miniflare";
import { fileURLToPath } from "node:url";
import path from "node:path";
import { createRequire } from "node:module";
const { Ledger } = createRequire(import.meta.url)("../../godot/tests/ledger.js");
const here = path.dirname(fileURLToPath(import.meta.url));

export async function startRelay(port = 0, extra = {}) {
  const opts = {
    modules: [{ type: "ESModule", path: path.join(here, "../coop/src/index.js") }], modulesRoot: path.join(here, "../coop"),
    compatibilityDate: "2026-11-01", cf: false, port, host: "127.0.0.1",
    durableObjects: { ROOM: { className: "Room", useSQLite: true } }, ...extra,
  };
  const mf = new MF.Miniflare(MF.convertV4MiniflareOptions ? MF.convertV4MiniflareOptions(opts) : opts);
  return { mf, url: (await mf.ready).href.replace(/^http/, "ws") };
}

let fails = 0, oks = 0; const ledger = new Ledger("coop_relay");
function check(name, ok, info = "") {
  console.log((ok ? "ok   " : "FAIL ") + name + (info !== "" ? " " + JSON.stringify(info) : "")); if (ok) oks++; else fails++; ledger.note(name, ok);
}
const wait = (ms) => new Promise((r) => setTimeout(r, ms));
// one end of a line: what came in, and how it was closed
function call(url, code, as) {
  const ws = new WebSocket(`${url}r/${code}?as=${as}`); ws.binaryType = "arraybuffer";
  const e = { ws, in: [], closed: 0, open: false };
  // (closed: the relay's own last word, or else the line's end. Node tells the latter only when the line itself is down)
  ws.onopen = () => { e.open = true; }; ws.onclose = (c) => { e.closed ||= c.code; };
  ws.onmessage = (m) => { const b = typeof m.data === "string" ? m.data : [...new Uint8Array(m.data)]; if (b[0] === 5) e.closed = 4000 + b[1]; else e.in.push(b); };
  e.say = (...parts) => ws.send(Uint8Array.from(parts.flatMap(([to, but, ...b]) => [to, but, b.length & 255, b.length >> 8, ...b])));
  return e;
}
const until = async (f, ms = 3000) => { const t = Date.now(); while (!f() && Date.now() - t < ms) await wait(10); return !!f(); };
const eq = (a, b) => JSON.stringify(a) === JSON.stringify(b);

async function main() {
  const { mf, url } = await startRelay();
  const http = url.replace(/^ws/, "http");
  let r = await (await fetch(http)).json(); check("the relay says it is there", r.ok === true && r.name === "yarr07-coop", r);
  check("nothing else is served", (await fetch(http + "r/12345")).status === 404 && (await fetch(http + "r/123456")).status === 426);
  let g = call(url, "111222", "guest"); await until(() => g.closed); check("a room nobody has opened: 4004", g.closed === 4004, g.closed);
  const h = call(url, "111222", "host"); await until(() => h.in.length); check("a room opened: the host is number 1", eq(h.in[0], [4, 1]), h.in);
  const two = call(url, "111222", "host"); await until(() => two.closed); check("the same number again: 4009, the first one's room as it was", two.closed === 4009 && !h.closed, two.closed);
  const a = call(url, "111222", "guest"); await until(() => a.in.length && h.in.length > 1); const b = call(url, "111222", "guest"); await until(() => b.in.length && h.in.length > 2); const c = call(url, "111222", "guest"); await until(() => c.in.length && h.in.length > 3);
  const [ia, ib, ic] = [a, b, c].map((x) => x.in[0][1]);
  check("three guests, each a number of their own, and the host told of each", new Set([1, ia, ib, ic]).size === 4 && eq(h.in.slice(1), [[2, ia], [2, ib], [2, ic]]), h.in);
  g = call(url, "111222", "guest"); await until(() => g.closed); check("a fifth of us: 4003", g.closed === 4003, g.closed);
  h.in = []; a.in = []; b.in = []; c.in = [];
  a.say([1, 0, 7, 8, 9]); await until(() => h.in.length); check("a guest's words go to the host alone, with who says them", eq(h.in, [[1, ia, 1, 0, 3, 0, 7, 8, 9]]) && !b.in.length && !c.in.length, h.in);
  h.say([255, 0, 1], [ib, 0, 2, 2], [255, ia, 3]); await until(() => a.in.length && b.in.length && c.in.length);
  check("the host's: to all of them, to one, to all but one, in one message each", eq(a.in, [[1, 1, 255, 0, 1, 0, 1]]) && eq(b.in, [[1, 1, 255, 0, 1, 0, 1, ib, 0, 2, 0, 2, 2, 255, ia, 1, 0, 3]]) && eq(c.in, [[1, 1, 255, 0, 1, 0, 1, 255, ia, 1, 0, 3]]), [a.in, b.in, c.in]);
  const big = new Uint8Array(4 + 60000); big[0] = 255; big[2] = 60000 & 255; big[3] = 60000 >> 8; b.in = []; h.ws.send(big); await until(() => b.in.length); check("sixty thousand bytes at once arrive whole", b.in[0]?.length === 60006, b.in[0]?.length);
  h.in = []; a.ws.send("p"); a.in = []; await until(() => a.in.length); check("a line asked after answers by itself, the host not bothered", eq(a.in, ["q"]) && !h.in.length, a.in);
  h.ws.send(Uint8Array.from([255, 0, 9, 0, 1])); await wait(60); check("a part that claims more than there is: dropped, the line stays", !h.closed && !a.closed);
  h.say([250, ib]); await until(() => b.closed && h.in.length); check("one shown out: 4005, and the host hears that they are gone", b.closed === 4005 && b.ws.readyState > 1 && eq(h.in, [[3, ib]]), [b.closed, h.in]);
  h.in = []; const d = call(url, "111222", "guest"); await until(() => d.in.length && h.in.length); const id = d.in[0][1]; check("their place taken by another, under a new number", ![1, ia, ib, ic].includes(id), id);
  h.in = []; c.ws.close(); await until(() => h.in.length); check("one hangs up: the host hears of it", eq(h.in, [[3, ic]]), h.in);
  h.in = []; for (let i = 0; i < 90; i++) a.say([1, 0, 1]); await until(() => a.closed); check("far too much from one of them: shown out (4008), the rest of the room as it was", a.closed === 4008 && !h.closed && !d.closed, a.closed);
  h.ws.close(); await until(() => d.closed); check("the host hangs up: everybody is told (4001)", d.closed === 4001, d.closed);
  g = call(url, "111222", "guest"); await until(() => g.closed); check("...and the room is no more", g.closed === 4004, g.closed);
  const again = call(url, "111222", "host"); await until(() => again.in.length); check("its number free again", eq(again.in[0], [4, 1]), again.in); again.ws.close();
  await mf.dispose(); ledger.save?.();
  console.log(fails ? `${fails} FAILED` : `ALL OK (${oks})`); process.exit(fails ? 1 : 0);
}
const serve = process.argv.find((x) => x.startsWith("--serve="));
if (process.argv[1] === fileURLToPath(import.meta.url)) {
  if (serve) { const { url } = await startRelay(Number(serve.slice(8))); console.log("relay at " + url); } else await main();
}
