// The relay of 협동 at its real address, after it has been put there: a room is opened, two come in, words go both ways, and it ends.
// Run: node test/coop_live.mjs [https://coop.yarr07.workers.dev]   (in server/; about ten seconds; goes through HTTPS_PROXY where there is one)
import { WebSocket, EnvHttpProxyAgent, fetch } from "undici";

const site = (process.argv[2] || "https://coop.yarr07.workers.dev").replace(/\/$/, ""), dispatcher = new EnvHttpProxyAgent();
let fails = 0;
const check = (name, ok, info = "") => { console.log((ok ? "ok   " : "FAIL ") + name + (info !== "" ? " " + JSON.stringify(info) : "")); if (!ok) fails++; };
const wait = (ms) => new Promise((r) => setTimeout(r, ms)), eq = (a, b) => JSON.stringify(a) === JSON.stringify(b);
const until = async (f, ms = 8000) => { const t = Date.now(); while (!f() && Date.now() - t < ms) await wait(5); return !!f(); };
function call(code, as) {
  const ws = new WebSocket(`${site.replace(/^http/, "ws")}/r/${code}?as=${as}`, { dispatcher }); ws.binaryType = "arraybuffer";
  const e = { ws, in: [], closed: 0, say: (to, but, ...b) => ws.send(Uint8Array.from([to, but, b.length & 255, b.length >> 8, ...b])) };
  ws.onclose = (c) => { e.closed ||= c.code; }; ws.onerror = (x) => { e.closed ||= -1; e.why = String(x.message || x.error || ""); };
  ws.onmessage = (m) => { const b = typeof m.data === "string" ? m.data : [...new Uint8Array(m.data)]; if (b[0] === 5) e.closed = 4000 + b[1]; else e.in.push(b); };
  return e;
}

const r = await fetch(site, { dispatcher }), said = await r.json();
check("the relay is there", r.status === 200 && said.name === "yarr07-coop", said);
const code = String(100000 + Math.floor(Math.random() * 900000)), none = call(code, "guest"); await until(() => none.closed);
check("a room nobody has opened: 4004", none.closed === 4004, none.why || none.closed);
const h = call(code, "host"); await until(() => h.in.length || h.closed); check("a room opened: the host is number 1", eq(h.in[0], [4, 1]), h.why || h.closed || h.in);
const a = call(code, "guest"); await until(() => a.in.length && h.in.length > 1); const b = call(code, "guest"); await until(() => b.in.length && h.in.length > 2);
const [ia, ib] = [a, b].map((x) => x.in[0]?.[1]); check("two come in, and the host is told of each", eq(h.in.slice(1), [[2, ia], [2, ib]]) && ia !== ib, h.in);
h.in = []; a.in = []; b.in = []; a.say(1, 0, 7, 8, 9); await until(() => h.in.length); check("a guest's words reach the host alone", eq(h.in, [[1, ia, 1, 0, 3, 0, 7, 8, 9]]) && !b.in.length, h.in);
h.say(255, 0, 5); await until(() => a.in.length && b.in.length); check("the host's reach both", eq(a.in, [[1, 1, 255, 0, 1, 0, 5]]) && eq(b.in, a.in), a.in);
// thirty words a second for three seconds, as in a fight: none lost, and how long one takes there and back
const took = []; h.ws.addEventListener("message", (m) => { const w = new Uint8Array(m.data); if (w[0] === 1) h.say(w[1], 0, ...w.subarray(6)); });
a.in = []; const sent = []; for (let i = 0; i < 90; i++) { sent.push(performance.now()); a.say(1, 0, i, ...new Array(400).fill(i)); const n = a.in.length; await wait(33); for (let k = n; k < a.in.length; k++) took.push(performance.now()); }
await until(() => a.in.length >= 90); const back = a.in.map((w) => w[6]);
check("ninety words there and back at thirty a second: all of them, in their order", eq(back, [...Array(90).keys()]), back.length);
a.in = []; const t0 = performance.now(), trip = []; for (let i = 0; i < 12; i++) { const n = a.in.length, t = performance.now(); a.say(1, 0, i); await until(() => a.in.length > n); trip.push(performance.now() - t); }
trip.sort((x, y) => x - y); console.log(`     there and back: ${trip[6].toFixed(0)} ms (the quickest ${trip[0].toFixed(0)}, the slowest ${trip[11].toFixed(0)}), from here`);
h.ws.close(); await until(() => a.closed && b.closed); check("the host goes: the room is over for all, 4001", a.closed === 4001 && b.closed === 4001, [a.closed, b.closed]);
const again = call(code, "guest"); await until(() => again.closed); check("and nobody finds it any more", again.closed === 4004, again.closed);
console.log(fails ? `${fails} FAILED` : "ALL OK"); process.exit(fails ? 1 : 0);
