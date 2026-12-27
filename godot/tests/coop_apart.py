#!/usr/bin/env python3
"""What two to four copies of the game saw of one fight in 협동, side by side (tests/coop.sh): coop_apart.py a-0.json a-1.json ..."""
import json, math, sys
L = []
for p in sys.argv[1:]:
    try: L.append(json.load(open(p)))
    except Exception as e: print("no log:", p, e)
if not L: sys.exit(1)
L.sort(key=lambda d: d["me"])
pc = lambda a, k: sorted(a)[min(len(a) - 1, int(len(a) * k))] if a else 0
for d in L:
    w = d.get("work", {})
    print("%d: %s %s after %.1f s, %d frames, work %s ms; sent %.1f KB/s in %s packets/s, got %.1f; kills %s of %s (mine %s), %s; crew %s" % (d["me"], d.get("state"), d.get("result"), d.get("secs", 0), d.get("frames", 0), json.dumps(w), d.get("up", 0), d.get("packs"), d.get("down", 0), d.get("kills"), d.get("goal"), d.get("stats", {}).get("own"), "earned %s" % d.get("stats", {}).get("earned"), json.dumps(d.get("crew"))))
    if d.get("errors"): print("   errors:", d["errors"][:3])
    print("   before %s | share %s | back %s | after %s" % (d.get("before"), d.get("share", d.get("lent")), {k: v for k, v in d.get("back", {}).items() if k != "seats"}, d.get("after")))
h = {t["q"]: t for t in L[0]["track"]}
for d in L[1:]:
    apart, near, hp, dead, whom, n, pal = [], [], 0, 0, 0, 0, []; heap = {}
    for t in d["track"]:
        a = h.get(t["q"])
        if a is None: continue
        me = str(d["me"])
        if me in a["pals"]: pal.append(math.hypot(a["pals"][me][0] - t["me"][0], a["pals"][me][1] - t["me"][1]))
        for k, f in t["foes"].items():
            g = a["foes"].get(k)
            if g is None: continue
            n += 1; x = math.hypot(f[0] - g[0], f[1] - g[1]); apart.append(x)
            if min(f[6], g[6]) < 30: near.append(x)
            if abs(f[2] - g[2]) > 1: hp += 1
            if f[3] != g[3]: whom += 1
            if len(f) > 7 and (str(f[4])[:3] == "mob" or str(g[4])[:3] == "mob"):   # (2-1's wall: what each is at there)
                x = math.hypot(x, f[7] - g[7]); k2 = (g[4], f[4]) if g[4] != f[4] else (g[4],); heap.setdefault(k2, []).append(x)
        dead += abs(t["left"] - a["left"])
    print("0 and %d: %d looks at the same enemy: apart by the middle %.2f m, 95%% %.2f, 99%% %.2f, most %.2f (within 30 m of one of them: %.2f, %.2f, %.2f, %.2f); health not the same %.1f%%, going for another %.1f%%; left alive differs by %.2f on the mean; the friend himself apart %.2f, 95%% %.2f" % (d["me"], n, pc(apart, .5), pc(apart, .95), pc(apart, .99), max(apart or [0]), pc(near, .5), pc(near, .95), pc(near, .99), max(near or [0]), 100.0 * hp / max(n, 1), 100.0 * whom / max(n, 1), dead / max(1, len(d["track"])), pc(pal, .5), pc(pal, .95)))
    if heap: print("   at the wall (his copy's word for it, or his and the other's): " + ", ".join("%s %d (%.2f, 95%% %.2f)" % ("/".join(k), len(v), pc(v, .5), pc(v, .95)) for k, v in sorted(heap.items(), key=lambda q: -len(q[1]))[:16]))
q0 = L[0]["track"][0]["q"] if L[0]["track"] else 0
for d in L:   # (what the stage has of its own, each time it changed: two copies' lines should tell the same story)
    was = None; line = []
    for t in d["track"]:
        o = t.get("own")
        if o and o != was: line.append("%.1f %s" % ((t["q"] - q0) / 4.0, json.dumps(o, separators=(",", ":")).replace("true", "T").replace("false", "F"))); was = o
    if line: print("   %d's own: %s" % (d["me"], " | ".join(line[::max(1, len(line) // 24)])))
