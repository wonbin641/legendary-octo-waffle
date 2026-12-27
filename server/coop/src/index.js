// 국방온라인: 야르07: the relay of 협동 (the owner's C-36, 1.112.0). Friends in different homes cannot reach each other's computers
// straight away (their routers let nobody in), so each calls this one, by the room's six digits, and it hands on what they say:
// a guest's words to the host, the host's to one guest or to all of them. It reads none of it, writes nothing down, and forgets
// the room as its host hangs up. The game's end of it: godot/scripts/coop/wire.gd (Far)
//
// GET /r/482913?as=host    a room opened under that number      (closed with 4009 if somebody has it)
// GET /r/482913?as=guest   ...and gone to                       (4004: nobody there; 4003: four there already)
// both a WebSocket. What is said on it (binary):
//   to the relay      parts one after another, each [to, but, length (2, little end first), bytes]: a host's to is a guest's
//                     number or 255, everybody but `but`; a guest's all go to the host. to 250: that guest (but) shown out
//   from the relay    [1, from, parts...]   what was said        [2, id] somebody has come      [3, id] somebody has gone
//                     [4, id]               you are in, as this number (the host is 1)
//                     [5, why]              the last word before the line is closed (why + 4000: its close code)
//   "p" is answered with "q" (without waking anything): is the line still there
import { DurableObject } from "cloudflare:workers";

const MOST = 3;               // guests (the owner's: four at the most, the host one of them)
const BIG = 128 * 1024;       // bytes in one message
const FAST = 60;              // messages a second from one of them (the game: 15)
const SAID = 1, COME = 2, GONE = 3, IN = 4, OFF = 5, ALL = 255, OUT = 250;
const WHY = { 4001: "the host is gone", 4003: "full", 4004: "no such room", 4005: "shown out", 4008: "too much", 4009: "taken" };

export default {
  async fetch(req, env) {
    const url = new URL(req.url);
    if (url.pathname === "/") return Response.json({ ok: true, name: "yarr07-coop", v: 1 });
    const room = /^\/r\/(\d{6})$/.exec(url.pathname);
    if (!room) return new Response("not here", { status: 404 });
    if ((req.headers.get("upgrade") || "").toLowerCase() !== "websocket") return new Response("a WebSocket is wanted here", { status: 426 });
    if (env.DOOR) {
      const { success } = await env.DOOR.limit({ key: req.headers.get("cf-connecting-ip") || "?" });
      if (!success) return new Response("slower, please", { status: 429 });
    }
    return env.ROOM.get(env.ROOM.idFromName(room[1])).fetch(req);
  },
};

const open = (ws) => ws.readyState === WebSocket.OPEN;
const who = (ws) => ws.deserializeAttachment() || {};
// a line closed from here: said first in a word of its own (a close alone may reach the other end only when the line itself ends)
const end = (ws, code) => { try { ws.send(new Uint8Array([OFF, code - 4000])); ws.close(code, WHY[code]); } catch {} };

export class Room extends DurableObject {
  constructor(ctx, env) {
    super(ctx, env);
    this.beat = new Map();   // how much each has said this second
    ctx.setWebSocketAutoResponse(new WebSocketRequestResponsePair("p", "q"));
  }
  host() { return this.ctx.getWebSockets("host").find(open); }
  guests() { return this.ctx.getWebSockets("guest").filter(open); }

  async fetch(req) {
    const as = new URL(req.url).searchParams.get("as") === "host" ? "host" : "guest";
    const [theirs, mine] = Object.values(new WebSocketPair());
    const h = this.host(), g = this.guests();
    const no = as === "host" ? (h ? 4009 : 0) : !h ? 4004 : g.length >= MOST ? 4003 : 0;
    if (no) {
      mine.accept(); end(mine, no);
      return new Response(null, { status: 101, webSocket: theirs });
    }
    let id = 1;
    if (as === "guest") {   // a number nobody has had for a long while: the last one's words may still be on their way
      const kept = who(h), used = g.map((w) => who(w).id);
      id = kept.last || 1;
      do { id = id >= 249 ? 2 : id + 1; } while (used.includes(id));
      h.serializeAttachment({ ...kept, last: id });
    } else for (const w of g) end(w, 4001);   // (left over from a host before: none of this one's)
    this.ctx.acceptWebSocket(mine, [as]);
    mine.serializeAttachment({ id, as });
    mine.send(new Uint8Array([IN, id]));
    if (as === "guest") h.send(new Uint8Array([COME, id]));
    return new Response(null, { status: 101, webSocket: theirs });
  }

  webSocketMessage(ws, msg) {
    if (typeof msg === "string") return;
    const now = Math.floor(Date.now() / 1000), b = this.beat.get(ws);
    if (!b || b[0] !== now) this.beat.set(ws, [now, 1]);
    else if (++b[1] > FAST) return this.show(ws, 4008);
    if (msg.byteLength > BIG) return this.show(ws, 4008);
    const me = who(ws), said = new Uint8Array(msg);
    if (me.as !== "host") {
      const h = this.host();
      if (h) h.send(join([new Uint8Array([SAID, me.id]), said]));
      return;
    }
    const g = this.guests(), out = g.map(() => []);
    for (let i = 0; i + 4 <= said.length;) {
      const to = said[i], but = said[i + 1], end = i + 4 + (said[i + 2] | (said[i + 3] << 8));
      if (end > said.length) break;
      if (to === OUT) { const w = g.find((x) => who(x).id === but); if (w) this.show(w, 4005); }
      else g.forEach((w, k) => { const id = who(w).id; if (to === id || (to === ALL && but !== id)) out[k].push(said.subarray(i, end)); });
      i = end;
    }
    g.forEach((w, k) => { if (out[k].length && open(w)) w.send(join([new Uint8Array([SAID, 1]), ...out[k]])); });
  }

  // one of them shown out; the host hears of it as of any other who goes
  show(ws, code) { end(ws, code); this.gone(ws); }
  gone(ws) {
    this.beat.delete(ws);
    const me = who(ws);
    if (me.gone) return;
    ws.serializeAttachment({ ...me, gone: true });
    if (me.as === "host") { for (const w of this.guests()) end(w, 4001); return; }
    const h = this.host();
    if (h) h.send(new Uint8Array([GONE, me.id]));
  }
  webSocketClose(ws, code) { try { ws.close(code === 1005 || code === 1006 ? 1000 : code); } catch {} this.gone(ws); }
  webSocketError(ws) { this.gone(ws); }
}

function join(a) {
  let n = 0;
  for (const x of a) n += x.length;
  const out = new Uint8Array(n);
  n = 0;
  for (const x of a) { out.set(x, n); n += x.length; }
  return out;
}
