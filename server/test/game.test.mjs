// The game itself against the real account server: starts the server on this machine (Cloudflare's runtime, through
// Miniflare) and runs godot/tests/cloud.tscn, where the game's own account code signs up, saves, signs in, meets
// another device's save, uses the recovery code and deletes the account, over real HTTP.
// Run: GODOT=/path/to/godot node test/game.test.mjs   (in server/)
import { spawn } from "node:child_process";
import { readFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import path from "node:path";
import { startServer } from "./server.test.mjs";

const here = path.dirname(fileURLToPath(import.meta.url));
const godot = process.env.GODOT;
if (!godot) { console.log("FAIL set GODOT to the Godot 4.7 binary"); process.exit(1); }

const { mf, db } = await startServer({ options: { host: "127.0.0.1", port: 0 } });
const url = await mf.ready;
const base = `http://127.0.0.1:${url.port}`;
let out = "";
const code = await new Promise((done) => {
  const p = spawn(godot, ["--headless", "--path", path.join(here, "../../godot"), "res://tests/cloud.tscn"], { env: { ...process.env, YARR07_ACCOUNTS: base } });
  p.stdout.on("data", (d) => { out += d; });
  p.stderr.on("data", (d) => { out += d; });
  p.on("close", done);
});
const lines = out.split("\n").filter((l) => /^(ok   |FAIL |ALL OK|\d+ FAILED|SCRIPT ERROR|ERROR)/.test(l));
console.log(lines.join("\n"));
let fails = lines.filter((l) => /^(FAIL |SCRIPT ERROR|ERROR)/.test(l)).length + (code === 0 ? 0 : 1);
const oks = lines.filter((l) => l.startsWith("ok   ")).length;
// and from the server's side: the accounts the game made are gone again, nothing left behind (what they handed each other neither, 1.120.0)
const left = await db.prepare("SELECT (SELECT COUNT(*) FROM users) AS u, (SELECT COUNT(*) FROM saves) AS s, (SELECT COUNT(*) FROM sessions) AS t, (SELECT COUNT(*) FROM gives) AS g").first();
const clean = left.u === 0 && left.s === 0 && left.t === 0 && left.g === 0;
console.log((clean ? "ok   " : "FAIL ") + "on the server afterwards: no account, no save and no sign-in left " + JSON.stringify(left));
if (!clean) fails++;
// every check the game's test has, each said ok (1.76.1, the code review's G-1: "at least 10" let one of its 11 go missing
// unseen). Its checks are written one after another, never in a loop, so its own source says how many there are
const want = (readFileSync(path.join(here, "../../godot/tests/cloud.gd"), "utf8").match(/^\s*check\(/gm) || []).length;
if (want < 11 || oks !== want) { console.log("FAIL the game's checks all ran and said ok (" + oks + " of the " + want + " in tests/cloud.gd)"); fails++; }
await mf.dispose();
console.log(fails === 0 ? `ALL OK (${oks + 1})` : `${fails} FAILED`);
process.exit(fails === 0 ? 0 : 1);
