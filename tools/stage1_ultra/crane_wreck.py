#!/usr/bin/env python3
"""The yard's gantry cranes about to come down (1.121.0, C-ㅁ-15, the owner's "크레인은 곳곳이 심각하게 찌그러지고 휘어서 곧 쓰러질것처럼
보이게해"): four wrecks of the one crane the yard had, each bent, folded, dented and torn in its own way.

    PY=<python with numpy, scipy, embreex, meshoptimizer> GODOT=godot ./tools/stage1_ultra/crane.sh

This file makes the shapes (wreck_<k>.bin) and what the game has to know of them (wreck_<k>.json: where the legs stand at each height,
the beacon, where the title's ropes hang from); crane_pack.gd makes Godot's meshes of them, the numbers in them
(godot/art/stage1/crane_<k>.res; scripts/cranewreck.gd puts them up).

A crane is the browser game's: four legs 0.9 m square and 21 m high at x +-8.5, z +-6.6, girders 1.3 m deep over them, a brace on
either side at 12.2 m, a trolley, a cab. Each beam is a sheet of steel bent round into a box, laid out flat in metres and drawn
very fine (6 cm a step): it goes along a line with sharp turns in it (the hinges of a failing frame), and at each hinge the side
in the turn's inside folds in as deep as the steel left over there needs, the sides beside it swell out (Kecman's hinge of a box
section), the side outside is torn open; then dents, crushed corners, gashes, and the slow waves of sheet that was hit a hundred
times. What a place has gone through (how sharply it is bent, whether outward or in) goes along with each point for the shader:
there the paint is off. Then the flat parts are thinned out (meshoptimizer), and how much each point is shut in is counted with rays.

Everything here comes out the same each time (its own seeds). Lengths in metres, x and z as the yard has them, y up.
"""
import json, os, struct, sys, time
import numpy as np

STEP = 0.06        # (m, the fine sheet's step)
FOOT = 2.30        # (m, up to here a leg stands as it stood: what stops you there is the browser game's own box)
PAINT, ROPE, GLASS, BARE = 0, 1, 2, 3   # (what a part is of, for the shader)
CORNER = {"BL": (-1, -1), "FL": (-1, 1), "BR": (1, -1), "FR": (1, 1)}   # (back and front: -z and +z; left and right: -x and +x)


# ---------------------------------------------------------------- numbers
def norm(v):
    v = np.asarray(v, float); return v / np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-12)


def ease(a, b, x):
    t = np.clip((np.asarray(x, float) - a) / (b - a), 0.0, 1.0); return t * t * (3.0 - 2.0 * t)


def turn(axis, deg):
    """the rotation about an axis, a matrix"""
    x, y, z = norm(axis); a = np.radians(deg); c, s = np.cos(a), np.sin(a); C = 1.0 - c
    return np.array([[c + x * x * C, x * y * C - z * s, x * z * C + y * s], [y * x * C + z * s, c + y * y * C, y * z * C - x * s], [z * x * C - y * s, z * y * C + x * s, c + z * z * C]])


def _hash(ix, iy, iz, seed):
    h = (ix.astype(np.int64) * 374761393 + iy.astype(np.int64) * 668265263 + iz.astype(np.int64) * 2147483647 + seed * 1274126177) & 0xFFFFFFFF
    h = ((h ^ (h >> 13)) * 1274126177) & 0xFFFFFFFF; h = (h ^ (h >> 16)) & 0xFFFFFFFF
    return h.astype(float) / 4294967295.0


def noise(p, seed):
    """smooth noise at points (n, 3), -1 to 1"""
    i = np.floor(p).astype(np.int64); f = p - i; u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0); out = np.zeros(len(p))
    for a in (0, 1):
        for b in (0, 1):
            for c in (0, 1):
                w = (u[:, 0] if a else 1.0 - u[:, 0]) * (u[:, 1] if b else 1.0 - u[:, 1]) * (u[:, 2] if c else 1.0 - u[:, 2])
                out += w * (_hash(i[:, 0] + a, i[:, 1] + b, i[:, 2] + c, seed) * 2.0 - 1.0)
    return out


def ridges(p, seed): return 1.0 - 2.0 * np.abs(noise(p, seed))


# ---------------------------------------------------------------- what is made, piece by piece
class Bits:
    """points and triangles with all they carry: place, way out, along (the picture's x), where on the sheet (m), the sheet's size, upright
    or not, how torn it is there, how far it stands out (over 0.5) or in, how freely it hangs, what it is of, whose side it is (its beam x 8 +
    which side), and whether its back is seen (through a tear). A piece is thinned later as one, if it was drawn fine (budget: how many triangles for its near and its far part)"""
    KEYS = ("pos", "nrm", "tan", "uv", "size", "up", "torn", "bulge", "sway", "kind", "own", "see")

    def __init__(self): self.a = {k: [] for k in self.KEYS}; self.tri = []; self.of = []; self.n = 0; self.beam = -1; self.side = 0; self.budget = {}; self.thick = {}

    def open(self, budget=None, thick=9.0):
        """a new beam (its sides numbered from 0); budget: it is drawn fine, thin it to so many (near, far) triangles; thick: how thick it is"""
        self.beam += 1; self.side = 0; self.thick[self.beam] = thick
        if budget: self.budget[self.beam] = budget

    def add(self, pos, nrm, tan, uv, size, tri, torn=0.0, bulge=0.5, sway=0.0, kind=PAINT, see=0.0):
        n = len(pos)
        if len(tri) == 0: return
        assert self.side < 8; one = np.ones(n); nrm = np.asarray(nrm, float); up = 1.0 if abs(nrm[:, 1].mean()) < 0.6 else 0.0
        for k, v in dict(pos=pos, nrm=nrm, tan=tan, uv=uv, size=np.tile(np.asarray(size, float), (n, 1)), up=one * up, torn=one * torn, bulge=one * bulge, sway=one * sway, kind=one * kind, own=one * (self.beam * 8 + self.side % 8), see=one * see).items(): self.a[k].append(np.asarray(v, float))
        self.tri.append(np.asarray(tri, np.int64) + self.n); self.of.append(np.full(len(tri), self.beam)); self.n += n; self.side += 1

    def done(self):
        o = {k: np.concatenate(v) for k, v in self.a.items()}; o["tri"] = np.concatenate(self.tri); o["of"] = np.concatenate(self.of); return o


def grid_tris(nv, nu):
    i = (np.arange(nv - 1)[:, None] * nu + np.arange(nu - 1)[None, :]).ravel()
    return np.concatenate([np.stack([i, i + 1, i + nu], 1), np.stack([i + 1, i + nu + 1, i + nu], 1)])


def facing(P, tri, N):
    """the triangles turned so that their front looks the way N does (Godot's fronts turn clockwise: the edges' cross looks inward)"""
    if len(tri) == 0: return tri
    c = np.cross(P[tri[:, 1]] - P[tri[:, 0]], P[tri[:, 2]] - P[tri[:, 0]]); return tri[:, [0, 2, 1]] if (c * N[tri[:, 0]]).sum() > 0 else tri


class Line:
    """the middle line of a beam: from point to point, each turn between them drawn over a length of its own (r on either side)"""

    def __init__(self, pts, r=None):
        P = [np.asarray(p, float) for p in pts]; n = len(P); r = [0.5] * n if r is None else ([r] * n if np.isscalar(r) else list(r)); q = [P[0]]; self.hinge = []
        for i in range(1, n - 1):
            a, b = norm(P[i - 1] - P[i]), norm(P[i + 1] - P[i]); k = min(r[i], 0.48 * np.linalg.norm(P[i - 1] - P[i]), 0.48 * np.linalg.norm(P[i + 1] - P[i]))
            t = np.linspace(0.0, 1.0, 25)[:, None]; q.extend(((1 - t) ** 2 * (P[i] + a * k) + 2 * t * (1 - t) * P[i] + t ** 2 * (P[i] + b * k)))
            self.hinge.append((k, float(np.arccos(np.clip(np.dot(-a, b), -1, 1))), norm(a + b) if np.linalg.norm(a + b) > 1e-6 else np.zeros(3), P[i]))
        q.append(P[-1]); q = np.array(q); d = np.linalg.norm(np.diff(q, axis=0), axis=1); q = q[np.concatenate([[True], d > 1e-7])]
        self.s = np.concatenate([[0.0], np.cumsum(np.linalg.norm(np.diff(q, axis=0), axis=1))]); self.q = q; self.len = float(self.s[-1])

    def at(self, s): return np.stack([np.interp(s, self.s, self.q[:, k]) for k in range(3)], -1)

    def near(self, p): return float(self.s[int(np.argmin(np.linalg.norm(self.q - p, axis=1)))])

    def where(self, axis, v):
        """how far along it the line's x (0), y (1) or z (2) is v"""
        w = self.q[:, axis]; o = np.argsort(w, kind="stable"); return float(np.interp(v, w[o], self.s[o]))


def frames(C, a0):
    """a frame carried along the line C without turning about it: (along, a, b), a as near a0 as it goes; a, b, along are right-handed"""
    T = norm(np.gradient(C, axis=0)); A = np.zeros_like(C); a = norm(a0 - T[0] * np.dot(a0, T[0]))
    for i in range(len(C)):
        if i:
            v = np.cross(T[i - 1], T[i]); s = np.linalg.norm(v)
            if s > 1e-9: a = turn(v, np.degrees(np.arctan2(s, np.dot(T[i - 1], T[i])))) @ a
        a = norm(a - T[i] * np.dot(a, T[i])); A[i] = a
    return T, A, np.cross(T, A)


# ---------------------------------------------------------------- a beam of sheet steel
class Beam:
    """a box section w wide (along a) and h deep (along b) of sheet steel along a line, folded at the line's turns, dented, torn.
    a0: which way a looks at the line's start (a leg's line runs down, so b is +z for a = +x; for a beam that lies, b = along x a is the way
    up). twist: [(where along it, 0 to 1; degrees)]. dents: see dent(). rips: [(where along it, m; half as wide as it gapes, m; the middle of
    the torn side, degrees from a towards b; how far round it goes, 0 to 1)]. ends: "cut" (a plate over it), "torn" (jagged, its inside seen),
    "open" (hidden in another)"""

    def __init__(s, B, line, w, h, a0, rng, twist=(), dents=(), folds=1.0, wave=0.010, ends=("open", "open"), rips=(), press=(), crumple=1.0, step=STEP, budget=(600, 600), split=None, sway=None, kind=PAINT, draw=True):
        s.B, s.line, s.w, s.h, s.a, s.b, s.L, s.step, s.sway, s.kind, s.ends, s.rips, s.dents, s.crumple, s.wave = B, line, w, h, w / 2.0, h / 2.0, line.len, step, sway, kind, ends, list(rips), list(dents), crumple, wave
        s.ns = max(3, int(round(s.L / step)) + 1); s.s = np.linspace(0.0, s.L, s.ns); s.C = line.at(s.s); s.T, s.A, s.V = frames(s.C, np.asarray(a0, float)); s.seed = int(rng.integers(1 << 30))
        if twist:
            tw = np.radians(np.interp(s.s / s.L, [t[0] for t in twist], [t[1] for t in twist])); ca, sa = np.cos(tw)[:, None], np.sin(tw)[:, None]; s.A, s.V = s.A * ca + s.V * sa, s.V * ca - s.A * sa
        s.hs = []   # (the hinges: where, half as long as the fold is, how deep, which way in the section, how far the side is from the middle, its slant, how sharp)
        for (k, ang, inward, P) in line.hinge:
            s0 = line.near(P); j = int(np.clip(round(s0 / s.L * (s.ns - 1)), 0, s.ns - 1)); d = np.array([np.dot(inward, s.A[j]), np.dot(inward, s.V[j])])
            if ang < 0.03 or np.linalg.norm(d) < 0.3: continue
            d = d / np.linalg.norm(d); ext = abs(d[0]) * s.a + abs(d[1]) * s.b; hl = float(np.clip(k * 1.05, 0.22 * max(w, h) + 0.08, 0.62 * max(w, h) + 0.1)); s.hs.append((s0, hl, folds * min(np.sqrt(max(0.0, hl * ang * ext)) * 0.95, 0.62 * ext), d, ext, float(rng.uniform(-0.5, 0.5)), ang))
        for (at, hl, D, deg) in press:   # (a fold where the line does not turn: the sheet pressed in)
            d = np.array([np.cos(np.radians(deg)), np.sin(np.radians(deg))]); s.hs.append((at, hl, D, d, abs(d[0]) * s.a + abs(d[1]) * s.b, float(rng.uniform(-0.5, 0.5)), 0.2))
        if draw: B.open(budget); s.split = split; s._sides(); s._ends()

    def move(s, S, x, y):
        """how far the point (S, x, y) of the box as it was has gone, in (a, b, along), and how battered it is round there"""
        out = np.zeros((len(S), 3)); hit = np.zeros(len(S)); a, b = s.a, s.b
        for (s0, hl, D, d, ext, skew, ang) in s.hs:
            e = np.array([-d[1], d[0]]); xi = (x * d[0] + y * d[1]) / ext; eta = (x * e[0] + y * e[1]) / (abs(e[0]) * a + abs(e[1]) * b); t = (S - s0) + skew * hl * 0.6 * eta
            tri = np.clip(1.05 - np.sqrt((t / hl) ** 2 + 0.0025), 0.0, 1.0); inn = ease(-0.15, 0.95, xi)
            lip = np.exp(-((np.abs(t) - 1.22 * hl) / (0.27 * hl)) ** 2); two = np.clip(1.0 - np.abs(np.abs(t) - 1.95 * hl) / (0.42 * hl), 0.0, 1.0)
            push = -D * tri * inn + 0.17 * D * lip * inn - 0.24 * D * two * inn * (0.5 + 0.5 * np.sign(t) * np.sign(skew)) + 0.12 * D * np.clip(1.0 - np.abs(t) / (1.6 * hl), 0, 1) * ease(0.5, 1.0, -xi)
            swell = 0.55 * D * tri * np.clip(1.0 - (xi - 0.35) ** 2 / 1.1, 0.0, 1.0) * eta * np.abs(eta) ** 0.6
            out[:, 0] += push * d[0] + swell * e[0]; out[:, 1] += push * d[1] + swell * e[1]; hit = np.maximum(hit, np.exp(-(t / (1.5 * hl)) ** 2) * min(1.0, ang / 0.22 + 0.25))
        for q in s.dents:
            near = np.abs(S - q["s"]) < q["rs"] * 1.6
            if not near.any(): continue
            Sn, xn, yn = S[near], x[near], y[near]; r = np.sqrt(((Sn - q["s"]) / q["rs"]) ** 2 + ((xn - q["x"]) ** 2 + (yn - q["y"]) ** 2) / q["rq"] ** 2)
            if q["kind"] == "gash": f = np.clip(1.0 - r, 0.0, 1.0) ** 0.75
            else:   # (not round: creases run out from it like a star's)
                ph = np.arctan2((xn - q["x"]) * q["cr"][0] + (yn - q["y"]) * q["cr"][1], (Sn - q["s"]) / q["rs"] * q["rq"]); rr = r / (1.0 + q["star"] * np.cos(q["k"] * ph + q["ph"]) * np.clip(r * 2.2, 0, 1))
                f = np.where(rr < 1.0, (1.0 - np.clip(rr, 0, 1) ** 1.35) ** 1.15, 0.0) - 0.10 * np.exp(-((rr - 1.08) / 0.16) ** 2)
            out[near] += f[:, None] * np.asarray(q["dir"])[None, :] * q["d"]; hit[near] = np.maximum(hit[near], np.clip(1.25 - r, 0.0, 1.0) * min(1.0, q["d"] / 0.12))
        p = np.stack([S, x, y], 1); on = hit * s.crumple > 0.02
        if on.any():
            pp = p[on]; m = hit[on] * s.crumple * min(1.0, min(s.w, s.h) / 0.9 + 0.25); two = lambda f, k: ridges(pp * f, s.seed + k) * 0.65 + ridges(pp * f * 2.1 + 7.7, s.seed + k + 9) * 0.35
            out[on, 0] += m * 0.032 * two(2.3, 1); out[on, 1] += m * 0.032 * two(2.3, 2); out[on, 2] += m * 0.012 * two(2.1, 3)
        if s.wave > 0.0:
            f1, f2 = np.array([0.85, 0.7, 0.7]), np.array([2.1, 1.5, 1.5]); out[:, 0] += s.wave * (noise(p * f1, s.seed + 21) + 0.5 * noise(p * f2, s.seed + 22)); out[:, 1] += s.wave * (noise(p * f1 + 31.0, s.seed + 23) + 0.5 * noise(p * f2 + 31.0, s.seed + 24))
        return out, hit

    def _lerp(s, V, S): f = np.clip(S / s.L * (s.ns - 1), 0, s.ns - 1); i = np.minimum(f.astype(int), s.ns - 2); t = (f - i)[:, None]; return V[i] * (1 - t) + V[i + 1] * t

    def place(s, S, x, y, straight=False):
        """where the point (S, x, y) of the box as it was is now. straight: as if its sides were not dented (what is bolted on, a ladder)"""
        S, x, y = (np.atleast_1d(np.asarray(v, float)) for v in (S, x, y)); n = max(len(S), len(x), len(y)); S, x, y = (np.broadcast_to(v, (n,)).astype(float) for v in (S, x, y)); m, hit = (np.zeros((n, 3)), np.zeros(n)) if straight else s.move(S, x, y)
        return s._lerp(s.C, S) + s._lerp(s.A, S) * (x + m[:, 0])[:, None] + s._lerp(s.V, S) * (y + m[:, 1])[:, None] + s._lerp(s.T, S) * m[:, 2][:, None], hit

    def axes(s, S): S = np.atleast_1d(np.asarray(S, float)); return norm(s._lerp(s.A, S))[0], norm(s._lerp(s.V, S))[0], norm(s._lerp(s.T, S))[0]

    def _bite(s, S, x, y):
        """an end torn off: not all of its rim ends at one place"""
        for e in (0, 1):
            if s.ends[e] != "torn": continue
            far = S if e == 0 else s.L - S; k = min(1.0, max(s.w, s.h) / 0.9); p = np.stack([x / k * 5.0, y / k * 5.0, np.full(len(S), e * 9.0)], 1); bite = k * (0.42 * (0.5 + 0.5 * noise(p, s.seed + 41)) + 0.16 * (0.5 + 0.5 * noise(p * 2.7, s.seed + 42))); f = bite * np.clip(1.0 - far / (1.2 * k), 0.0, 1.0); S = S + (f if e == 0 else -f)
        return S

    def _gape(s, S, x, y):
        """how far inside a rip (over 0) or beside it a point is, m"""
        out = np.full(len(S), -9.0)
        for i, (s0, W, deg, reach) in enumerate(s.rips):
            d = np.array([np.cos(np.radians(deg)), np.sin(np.radians(deg))]); ext = abs(d[0]) * s.a + abs(d[1]) * s.b; e = np.array([-d[1], d[0]]); xi = (x * d[0] + y * d[1]) / ext; q = (x * e[0] + y * e[1]); p = np.stack([q * 4.0, xi * ext * 4.0, np.full(len(S), 3.0 * i)], 1)
            mid = s0 + 0.16 * noise(p * 0.8, s.seed + 61); half = W * ease(1.0 - 2.0 * reach, 1.0, xi) * (0.72 + 0.5 * noise(p * 1.7 + (S > mid)[:, None] * 5.0, s.seed + 62)) - 0.02; out = np.maximum(out, half - np.abs(S - mid))
        return out

    def _side(s, n2, r2):
        """one side of the box: n2 the way out, r2 across it (both in a, b)"""
        half = abs(n2[0]) * s.a + abs(n2[1]) * s.b; wide = abs(r2[0]) * s.a + abs(r2[1]) * s.b; nc = max(3, int(round(2 * wide / s.step)) + 1); c = np.linspace(-wide, wide, nc); rows = s.s
        SS, CC = (m.ravel() for m in np.meshgrid(rows, c, indexing="ij")); x = n2[0] * half + r2[0] * CC; y = n2[1] * half + r2[1] * CC; S1 = s._bite(SS, x, y); P, hit = s.place(S1, x, y); sh = (len(rows), nc); G = P.reshape(*sh, 3); hs = rows[1] - rows[0]; hc = c[1] - c[0]
        dS = np.gradient(G, axis=0) / hs; dC = np.gradient(G, axis=1) / hc; N = norm(np.cross(dC, dS)) * (1.0 if r2[1] * n2[0] - r2[0] * n2[1] > 0 else -1.0)
        nS = np.gradient(N, axis=0) / hs; nC = np.gradient(N, axis=1) / hc; sharp = np.sqrt((nS ** 2).sum(-1) + (nC ** 2).sum(-1)).ravel(); stands = ((nS * dS).sum(-1) + (nC * dC).sum(-1)).ravel(); torn = np.clip(ease(2.6, 9.0, sharp) * 0.85 + 0.30 * ease(0.35, 1.0, hit), 0, 1)
        for e in (0, 1):
            if s.ends[e] == "torn": torn = np.maximum(torn, np.clip(1.15 - (SS if e == 0 else s.L - SS) / 0.55, 0.0, 1.0))
        t = grid_tris(*sh)
        if s.rips:
            g = s._gape(SS, x, y); torn = np.maximum(torn, np.clip(1.1 + g / 0.28, 0.0, 1.0)); mid = lambda v: v[t].mean(1); t = t[s._gape(mid(SS), mid(x), mid(y)) < 0.0]
        bulge = np.clip(0.5 + stands / 14.0, 0.0, 1.0)
        # the picture's way: on a leg across from the left as you look at it and down; on a beam that lies along it and down from its top
        leg = abs(s.T[len(s.T) // 2][1]) > 0.75
        if leg: flip = n2[1] * r2[0] - n2[0] * r2[1] < 0; u = wide - CC if flip else wide + CC; v = SS; size = (2 * wide, s.L); tan = dC * (-1.0 if flip else 1.0)
        elif abs(n2[0]) > 0.5: flip = n2[0] > 0; u = s.L - SS if flip else SS; v = wide - CC * np.sign(r2[1]); size = (s.L, 2 * wide); tan = dS * (-1.0 if flip else 1.0)
        else: u = SS; v = wide - CC * np.sign(r2[0]) * np.sign(n2[1]); size = (s.L, 2 * wide); tan = dS
        deep = 1.5 * max(s.w, s.h); see = np.zeros(len(P))   # (how far in one sees through where it is torn)
        for e in (0, 1):
            if s.ends[e] == "torn": see = np.maximum(see, (SS if e == 0 else s.L - SS) < deep)
        for r in s.rips: see = np.maximum(see, np.abs(SS - r[0]) < 0.6 + r[1])
        N = N.reshape(-1, 3); tn = tan.reshape(-1, 3); s.B.add(P, N, norm(tn - N * (tn * N).sum(1, keepdims=True)), np.stack([u, v], 1), size, facing(P, t, N), torn, bulge, 0.0 if s.sway is None else s.sway(P), s.kind, see)

    FOUR = [(np.array(n), np.array(r)) for n, r in (((1.0, 0.0), (0.0, 1.0)), ((-1.0, 0.0), (0.0, 1.0)), ((0.0, 1.0), (1.0, 0.0)), ((0.0, -1.0), (1.0, 0.0)))]

    def _sides(s):
        for n2, r2 in s.FOUR: s._side(n2, r2)

    def _ends(s):
        for e in (0, 1):
            if s.ends[e] != "cut": continue
            nx, ny = (max(3, int(round(v / (s.step * 1.5))) + 1) for v in (s.w, s.h)); X, Y = (m.ravel() for m in np.meshgrid(np.linspace(-s.a, s.a, nx), np.linspace(-s.b, s.b, ny))); S = np.full(len(X), 0.0 if e == 0 else s.L); P, hit = s.place(S, X, Y); way = -s.T[0] if e == 0 else s.T[-1]; N = np.tile(way, (len(P), 1))
            s.B.add(P, N, np.tile(-s.A[0] if e == 0 else s.A[-1], (len(P), 1)), np.stack([s.a - X if e == 0 else X + s.a, s.b - Y], 1), (s.w, s.h), facing(P, grid_tris(ny, nx), N), 0.15, 0.5, 0.0 if s.sway is None else s.sway(P), s.kind)

    def patch(s, side, s0, s1, c0, c1, off, n=(5, 5), kind=GLASS, torn=0.0, own=True):
        """a pane or a plate lying on a side, off over it: from s0 to s1 along the beam, c0 to c1 across"""
        n2, r2 = s.FOUR[side]; half = abs(n2[0]) * s.a + abs(n2[1]) * s.b; SS, CC = (m.ravel() for m in np.meshgrid(np.linspace(s0, s1, n[0]), np.linspace(c0, c1, n[1]), indexing="ij")); x = n2[0] * half + r2[0] * CC; y = n2[1] * half + r2[1] * CC; P, _ = s.place(SS, x, y); G = P.reshape(n[0], n[1], 3)
        N = (norm(np.cross(np.gradient(G, axis=1), np.gradient(G, axis=0))) * (1.0 if r2[1] * n2[0] - r2[0] * n2[1] > 0 else -1.0)).reshape(-1, 3); P = P + N * off
        if own: s.B.open()
        across = s1 - s0; tall = c1 - c0; a0 = abs(n2[0]) > 0.5; u = (s1 - SS if n2[0] > 0 else SS - s0) if a0 else SS - s0; v = c1 - CC if (a0 or n2[1] > 0) else CC - c0; tn = np.gradient(G, axis=0).reshape(-1, 3) * (-1.0 if a0 and n2[0] > 0 else 1.0)
        s.B.add(P, N, norm(tn - N * (tn * N).sum(1, keepdims=True)), np.stack([u, v], 1), (across, tall), facing(P, grid_tris(n[0], n[1]), N), torn, 0.5, 0.0, kind)


def dent(rng, w, h, s, side, r=0.45, d=0.12, kind="dent", across=0.0, rs=None, slant=0.0):
    """a dent s along the beam on a side ("+a", "-a", "+b", "-b") or at a corner ("+a+b" ...: that corner crushed), r wide, d deep"""
    a, b = w / 2.0, h / 2.0; x = y = 0.0; n = np.zeros(2)
    for q in (side[i:i + 2] for i in range(0, len(side), 2)):
        g = 1.0 if q[0] == "+" else -1.0
        if q[1] == "a": n[0] += g; x = g * a
        else: n[1] += g; y = g * b
    if len(side) == 2:
        if side[1] == "a": y = across * b
        else: x = across * a
    n = n / np.linalg.norm(n); return dict(kind=kind, s=s, x=x, y=y, rs=rs or r * rng.uniform(0.85, 1.35), rq=r, d=d, dir=(-n[0], -n[1], slant), cr=np.array([-n[1], n[0]]), k=int(rng.integers(3, 6)), ph=rng.uniform(0, 6.28), star=rng.uniform(0.10, 0.26))


def battered(rng, w, h, n, lo, hi, big=1.0, most=9.0):
    """n dents, crushed corners and gashes strewn along a beam between lo and hi, none deeper than `most` (m)"""
    out = []; sides = ["+a", "-a", "+b", "-b"]; edges = ["+a+b", "+a-b", "-a+b", "-a-b"]; m = min(w, h)
    for s in np.sort(rng.uniform(lo, hi, n)):
        k = rng.random()
        if k < 0.44: out.append(dent(rng, w, h, s, sides[int(rng.integers(4))], r=m * rng.uniform(0.32, 0.52), d=min(most, big * m * rng.uniform(0.09, 0.20)), across=rng.uniform(-0.4, 0.4)))
        elif k < 0.88: out.append(dent(rng, w, h, s, edges[int(rng.integers(4))], r=m * rng.uniform(0.34, 0.58), d=min(most, big * m * rng.uniform(0.13, 0.28)), rs=m * rng.uniform(0.35, 0.75)))
        else: out.append(dent(rng, w, h, s, sides[int(rng.integers(4))], r=m * rng.uniform(0.07, 0.11), d=min(most, m * rng.uniform(0.07, 0.11)), kind="gash", across=rng.uniform(-0.5, 0.5), rs=m * rng.uniform(0.6, 1.3)))
    return out


# ---------------------------------------------------------------- what is not drawn fine
def block(B, at, R, size, kind=PAINT, sway=None, torn=0.0, own=True, warp=0.0):
    """a plain box at `at`, turned by R, size (x, y, z): six flat sides, each measured from its top left corner"""
    h = np.asarray(size, float) / 2.0; R = np.asarray(R, float); at = np.asarray(at, float)
    if own: B.open(thick=float(np.sort(size)[1]))
    for n, r, t in (((1, 0, 0), (0, 0, -1), (0, 1, 0)), ((-1, 0, 0), (0, 0, 1), (0, 1, 0)), ((0, 1, 0), (1, 0, 0), (0, 0, -1)), ((0, -1, 0), (1, 0, 0), (0, 0, 1)), ((0, 0, 1), (1, 0, 0), (0, 1, 0)), ((0, 0, -1), (-1, 0, 0), (0, 1, 0))):
        n, r, t = np.array(n, float), np.array(r, float), np.array(t, float); hn, hr, ht = abs(n @ h), abs(r @ h), abs(t @ h); P = np.array([n * hn - r * hr + t * ht, n * hn + r * hr + t * ht, n * hn - r * hr - t * ht, n * hn + r * hr - t * ht]); P[:, 1] += warp * (P[:, 0] / h[0]) * (P[:, 2] / h[2]); W = at + P @ R.T
        B.add(W, np.tile(R @ n, (4, 1)), np.tile(R @ r, (4, 1)), [[0, 0], [2 * hr, 0], [0, 2 * ht], [2 * hr, 2 * ht]], (2 * hr, 2 * ht), [[0, 1, 2], [1, 3, 2]], torn, 0.5, 0.0 if sway is None else sway(W), kind)


def strut(B, pts, w, h, a0, kind=PAINT, sway=None, torn=0.0, own=True):
    """a thin bar w x h through points, flat-sided (a hanger, a rail's post, an angle iron)"""
    P = np.asarray(pts, float); T, A, V = frames(P, np.asarray(a0, float)); L = np.concatenate([[0.0], np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))]); n = len(P)
    if own: B.open(thick=max(w, h))
    for N, R, wide, half in ((A, -V, h, w / 2), (-A, V, h, w / 2), (V, A, w, h / 2), (-V, -A, w, h / 2)):
        Q = np.stack([P + N * half - R * wide / 2, P + N * half + R * wide / 2], 1).reshape(-1, 3); nn = np.repeat(N, 2, 0); B.add(Q, nn, np.repeat(R, 2, 0), np.stack([np.tile([0.0, wide], n), np.repeat(L, 2)], 1), (wide, max(L[-1], 0.01)), facing(Q, grid_tris(n, 2), nn), torn, 0.5, 0.0 if sway is None else sway(Q), kind)


def rod(B, pts, r, sides=5, kind=ROPE, sway=None, cap=False, own=True, torn=0.0):
    """a rope, a rung, a rail: a round bar through points (as they are: give enough of them for a curve)"""
    P = np.asarray(pts, float); T, A, V = frames(P, norm(np.cross(P[1] - P[0], [0.31, 0.2, 0.93]))); L = np.concatenate([[0.0], np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))]); n = len(P); th = np.linspace(0.0, 2 * np.pi, sides + 1)
    if own: B.open(thick=2 * float(np.max(r)))
    N = A[:, None, :] * np.cos(th)[None, :, None] + V[:, None, :] * np.sin(th)[None, :, None]; D = A[:, None, :] * np.sin(th)[None, :, None] - V[:, None, :] * np.cos(th)[None, :, None]; Q = P[:, None, :] + N * (r[:, None, None] if isinstance(r, np.ndarray) else r); q = Q.reshape(-1, 3); nn = N.reshape(-1, 3); wide = 2 * np.pi * float(np.max(r))
    B.add(q, nn, D.reshape(-1, 3), np.stack([np.tile((1.0 - th / (2 * np.pi)) * wide, n), np.repeat(L, sides + 1)], 1), (wide, max(L[-1], 0.01)), facing(q, grid_tris(n, sides + 1), nn), torn, 0.5, 0.0 if sway is None else sway(q), kind)
    if cap:   # ("both": its two ends; else the far one alone)
        for e in ((0, -1) if cap == "both" else (-1,)):
            way = -T[0] if e == 0 else T[-1]; pp = np.vstack([P[e], Q[e][:-1]]); N1 = np.tile(way, (len(pp), 1)); rr = float(np.max(r)); d = pp - P[e]; right = A[e] if e else -A[e]
            B.add(pp, N1, np.tile(right, (len(pp), 1)), np.stack([rr + d @ right, rr - d @ V[e]], 1), (2 * rr, 2 * rr), facing(pp, np.array([[0, 1 + i, 1 + (i + 1) % sides] for i in range(sides)]), N1), torn, 0.5, 0.0 if sway is None else sway(pp), kind)


def plate(B, pts, thick, kind=PAINT, torn=0.2, own=True):
    """a flat plate with these corners (in one plane, in order), thick: a gusset, a torn-off sheet"""
    P = np.asarray(pts, float); n = len(P); N = norm(np.cross(P[1] - P[0], P[2] - P[0])); X = norm(P[1] - P[0]); Y = np.cross(N, X); t = np.array([[0, i, i + 1] for i in range(1, n - 1)]); uv = np.stack([(P - P[0]) @ X, (P - P[0]) @ Y], 1); uv -= uv.min(0); size = uv.max(0)
    if own: B.open(thick=0.3)
    for g in (1.0, -1.0): Q = P + N * thick / 2 * g; u = np.stack([uv[:, 0] if g > 0 else size[0] - uv[:, 0], size[1] - uv[:, 1]], 1); NN = np.tile(N * g, (n, 1)); B.add(Q, NN, np.tile(X * g, (n, 1)), u, size, facing(Q, t, NN), torn, 0.5, 0.0, kind)
    E, F = [], []
    for i in range(n):
        a, b = P[i], P[(i + 1) % n]; d = norm(b - a); o = np.cross(d, N); o = o if o @ (a - P.mean(0)) > 0 else -o; E += [a + N * thick / 2, b + N * thick / 2, a - N * thick / 2, b - N * thick / 2]; F += [o] * 4
    E, F = np.array(E), np.array(F); t = np.concatenate([facing(E, np.array([[4 * i, 4 * i + 1, 4 * i + 2], [4 * i + 1, 4 * i + 3, 4 * i + 2]]), F) for i in range(n)]); B.add(E, F, np.tile(N, (4 * n, 1)), np.tile([[0, 0], [0.3, 0], [0, thick], [0.3, thick]], (n, 1)), (0.3, thick), t, 0.6, 0.5, 0.0, kind)


# ---------------------------------------------------------------- a crane
def curve(pts, n=8):
    """a smooth way through points (Catmull-Rom), n steps between two"""
    P = np.asarray(pts, float); Q = np.vstack([2 * P[0] - P[1], P, 2 * P[-1] - P[-2]]); out = []
    for i in range(1, len(Q) - 2):
        t = np.linspace(0, 1, n, endpoint=False)[:, None]; a, b, c, d = Q[i - 1], Q[i], Q[i + 1], Q[i + 2]; out.append(0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t ** 2 + (3 * b - a - 3 * c + d) * t ** 3))
    return np.vstack(out + [P[-1:]])


class Crane:
    def __init__(s, k, seed): s.k = k; s.B = Bits(); s.rng = np.random.default_rng(seed); s.leg, s.gird, s.foot = {}, {}, {}; s.stands = []; s.beacon = None; s.hook = None

    # -- its legs: from the top down to the ground
    def legs(s, pts, r=None, twist=None, dents=None, rips=None, hits=9, big=1.2):
        """pts: corner -> its line, (x, y, z) from the top down; dents and rips by height: (height, side, r, d) and (height, W, deg, reach)"""
        for c, P in pts.items():
            line = Line(P, (r or {}).get(c, 0.55)); L = line.len; down = lambda y: line.where(1, y); low = down(FOOT)
            D = battered(s.rng, 0.9, 0.9, hits, 1.0, low - 0.5, big) + battered(s.rng, 0.9, 0.9, 6, low - 0.2, L - 0.35, 1.0, 0.17) + [dent(s.rng, 0.9, 0.9, down(q[0]), q[1], r=q[2], d=q[3], rs=q[4] if len(q) > 4 else None, across=q[5] if len(q) > 5 else 0.0) for q in (dents or {}).get(c, [])]
            R = [(down(q[0]), q[1], q[2], q[3]) for q in (rips or {}).get(c, [])]
            s.leg[c] = Beam(s.B, line, 0.9, 0.9, (1, 0, 0), s.rng, twist=[(0, (twist or {}).get(c, 0.0)), (0.55, 0.45 * (twist or {}).get(c, 0.0)), (low / L, 0.0), (1, 0.0)], dents=D, rips=R, budget=(1500, 850), split=9.0); s.stands.append(s.B.beam)
            s._foot(c)

    def _foot(s, c, lift=None):
        """its plate on the ground, eight bolts through it, four stiffeners; lift: (how high, a tilt's axis, degrees): torn off its bolts"""
        x, z = 8.5 * CORNER[c][0], 6.6 * CORNER[c][1]; lift = s.foot.get(c); R = np.eye(3) if lift is None else turn(lift[1], lift[2]); at = np.array([x, 0.035 + (lift[0] if lift else 0.0), z])
        block(s.B, at, R, (1.5, 0.05, 1.5), torn=0.35)
        for ux, uz in ((-1, -1), (1, -1), (-1, 1), (1, 1), (0, -1), (0, 1), (-1, 0), (1, 0)):
            g = s.rng.uniform(-1, 1, 3); p = np.array([x + ux * 0.62, 0.0, z + uz * 0.62]); up = norm(np.array([0.0, 1.0, 0.0]) + g * (0.28 if lift else 0.02)); high = s.rng.uniform(0.20, 0.34) if lift else 0.12
            if lift is None: rod(s.B, [p + up * 0.1, p + up * high], 0.030, 5, BARE, cap=True, torn=0.6); q = at + R @ np.array([ux * 0.62, 0.045, uz * 0.62]); rod(s.B, [q - R[:, 1] * 0.02, q + R[:, 1] * 0.025], 0.055, 6, PAINT, cap=True, torn=0.5)
            else: rod(s.B, [p, p + up * high * 0.5, p + up * high + g * 0.04], 0.030, 5, BARE, cap=True, torn=0.9)
        for ux, uz in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            for w in (-0.24, 0.24):
                o = np.array([ux, 0.0, uz], float); q = np.array([uz, 0.0, ux], float) * w; f = lambda a, b: at + R @ (o * a + q + np.array([0.0, b, 0.0])); plate(s.B, [f(0.44, 0.02), f(0.72, 0.02), f(0.72, 0.09), f(0.44, 0.52)], 0.025)

    # -- its girders and braces
    def girder(s, name, pts, r=0.7, ends=("cut", "cut"), hits=7, big=1.0, w=1.3, h=1.3, budget=(10, 1000), over=0.75, dents=(), **kw):
        """a girder from corner to corner; over: how far it goes on past them"""
        P = [np.asarray(p, float) for p in pts]; P[0] = P[0] - norm(P[1] - P[0]) * (over if np.isscalar(over) else over[0]); P[-1] = P[-1] + norm(P[-1] - P[-2]) * (over if np.isscalar(over) else over[1]); line = Line(P, r); d = norm(P[-1] - P[0]); a0 = np.cross([0.0, 1.0, 0.0], d)
        s.gird[name] = Beam(s.B, line, w, h, a0, s.rng, dents=battered(s.rng, w, h, hits, 0.8, line.len - 0.8, big) + list(dents), ends=ends, budget=budget, split=0.0, **kw); return s.gird[name]

    def brace(s, pts, r=0.35, ends=("open", "torn"), hits=3, sway=None, budget=(10, 330), **kw):
        line = Line(pts, r); d = norm(np.asarray(pts[-1], float) - pts[0]); a0 = np.cross([0.0, 1.0, 0.0], d) if abs(d[1]) < 0.9 else np.array([0.0, 0.0, 1.0]); at = np.asarray(pts[0], float)
        return Beam(s.B, line, 0.45, 0.45, a0, s.rng, dents=battered(s.rng, 0.45, 0.45, hits, 0.4, line.len - 0.4, 1.2), ends=ends, budget=budget, split=0.0, step=0.05, sway=None if sway is None else (lambda q: np.clip(np.linalg.norm(q - at, axis=1) * sway, 0, 1)), **kw)

    # -- what runs on them
    def trolley(s, front, back, x, along=0.5, skew=0.0, slip=0.0, roll=0.0):
        """two beams from girder to girder at x +- 1.5 (x: on the front and on the back girder) and the trolley on them, `along` of the way
        from the back to the front, `slip` m to the right, turned by `skew` degrees; roll: tipped further about its own way"""
        g, h = s.gird[front], s.gird[back]; xf, xb = (x, x) if np.isscalar(x) else x; ends = []
        for o in (-1.5, 1.5):
            f = g.line.at(g.line.where(0, xf + o)); b = h.line.at(h.line.where(0, xb + o)); ends.append((b, f)); L = Line([b, (b + f) / 2 + np.array([0.0, s.rng.uniform(-0.22, -0.08), 0.0]), f], 1.2); d = norm(f - b); Beam(s.B, L, 0.5, 0.9, np.cross([0.0, 1.0, 0.0], d), s.rng, dents=battered(s.rng, 0.5, 0.9, 4, 1.0, L.len - 1.0, 1.0), budget=(10, 240), split=0.0, step=0.07)
        (b0, f0), (b1, f1) = ends; Z = norm((f0 + f1) - (b0 + b1)); p0, p1 = b0 + (f0 - b0) * along, b1 + (f1 - b1) * along; X = norm(p1 - p0); X = norm(X - Z * (X @ Z)); Y = np.cross(Z, X); R = np.stack([X, Y, Z], 1) @ turn((0, 1, 0), skew) @ turn((0, 0, 1), roll); at = (p0 + p1) / 2 + Y * (0.42 + abs(np.sin(np.radians(roll))) * 1.2) + X * slip; s.tr = (R, at)
        P = lambda v: at + R @ np.asarray(v, float); body = lambda c, z, n, bud, ends: Beam(s.B, Line([P([c[0], c[1], c[2] - z[2] / 2]), P([c[0], c[1], c[2] + z[2] / 2])]), z[0], z[1], R[:, 0], s.rng, dents=battered(s.rng, z[0], z[1], n, 0.2, z[2] - 0.2, 0.55), ends=ends, budget=(10, bud), split=0.0, step=0.10, wave=0.014)
        s.car = body((0, 0.36, 0), (4.0, 0.72, 4.0), 6, 420, ("cut", "cut")); body((-0.75, 0.72 + 0.62, -0.75), (2.3, 1.24, 2.1), 5, 320, ("cut", "cut"))
        rod(s.B, [P([-0.9, 1.20, 1.15]), P([1.1, 1.20, 1.15])], 0.40, 14, PAINT, torn=0.35)
        for q in (-0.98, 1.10): rod(s.B, [P([q, 1.20, 1.15]), P([q + 0.09, 1.20, 1.15])], 0.56, 14, PAINT, cap="both", torn=0.25)
        rod(s.B, [P([1.25, 1.12, 1.15]), P([1.92, 1.12, 1.15])], 0.27, 10, PAINT, cap=True); block(s.B, P([1.3, 1.02, -0.9]), R @ turn((0, 1, 0), 7), (0.9, 0.6, 1.3)); block(s.B, P([0.1, 0.86, 1.15]), R, (2.6, 0.28, 0.5))
        for qx in (-1.75, 1.75):
            for qz in (-1.45, 1.45): rod(s.B, [P([qx - 0.09, -0.06, qz]), P([qx + 0.09, -0.06, qz])], 0.26, 10, BARE, cap="both", torn=0.6)
        for qx in (-0.53, -0.2, 0.2, 0.53): block(s.B, P([qx, -0.10, -1.72]), R, (0.10, 0.34, 0.42), torn=0.5)   # (what its ropes come down from)
        s.hook = [P([q, 0.0, -2.0]) for q in (-1.0, 0.0, 1.0)]   # (its underside's far edge, left, middle and right: what a camera before it and below sees lowest)

    def cab(s, girder, z, R, drop=2.35, broken=(1,), hit=()):
        """the driver's cab under a girder at z, turned by R, on what is left of its four hangers"""
        g = s.gird[girder]; G = g.line.at(g.line.where(2, z)); C = G + R @ np.array([0.0, -(0.65 + drop), 0.0]); P = lambda v: C + R @ np.asarray(v, float)
        b = Beam(s.B, Line([P([0, 0, -1.1]), P([0, 0, 1.1])]), 2.2, 2.2, R[:, 0], s.rng, dents=battered(s.rng, 2.2, 2.2, 5, 0.3, 1.9, 0.45) + [dent(s.rng, 2.2, 2.2, *q) for q in hit], ends=("cut", "cut"), budget=(10, 560), split=0.0, step=0.10, wave=0.016)
        inner = 1 if G[0] > 0 else 0
        b.patch(inner, 0.22, 1.98, -0.25, 0.78, 0.022, (7, 5)); b.patch(1 - inner, 0.22, 1.98, -0.10, 0.70, 0.022, (7, 5)); b.patch(3, 0.35, 1.85, -0.7, 0.7, 0.022, (5, 5))
        for e, n in ((-1, 5), (1, 5)):   # (front and back panes)
            for x0, x1 in ((-0.92, -0.05), (0.05, 0.92)):
                Q = np.array([P([x0 if e > 0 else x1, 0.78, e * 1.125]), P([x1 if e > 0 else x0, 0.78, e * 1.125]), P([x0 if e > 0 else x1, -0.25, e * 1.125]), P([x1 if e > 0 else x0, -0.25, e * 1.125])]); s.B.open(); s.B.add(Q, np.tile(R[:, 2] * e, (4, 1)), np.tile(norm(Q[1] - Q[0]), (4, 1)), [[0, 0], [x1 - x0, 0], [0, 1.03], [x1 - x0, 1.03]], (x1 - x0, 1.03), [[0, 1, 2], [1, 3, 2]], 0.0, 0.5, 0.0, GLASS)
        for i, (hx, hz) in enumerate(((-0.45, -0.95), (0.45, -0.95), (-0.45, 0.95), (0.45, 0.95))):
            top = G + np.array([hx, -0.6, hz * 1.02]); foot = P([hx * 2.0, 1.08, hz])
            if i in broken: m = (top + foot) / 2; strut(s.B, curve([top, top + (m - top) * 0.6, m + s.rng.uniform(-0.3, 0.3, 3)], 4), 0.12, 0.12, (1, 0, 0), torn=0.5); strut(s.B, curve([foot, foot + R[:, 1] * 0.4, foot + R[:, 1] * 0.7 + s.rng.uniform(-0.35, 0.35, 3)], 4), 0.12, 0.12, (1, 0, 0), torn=0.5)
            else: strut(s.B, curve([top, (top + foot) / 2 + s.rng.uniform(-0.14, 0.14, 3), foot], 4), 0.12, 0.12, (1, 0, 0), torn=0.3)

    # -- what hangs on it and off it
    def ladder(s, c, side, low, high, gone=(), loose=0.0):
        """a ladder up a leg's side from `low` to `high` m, some rungs gone; loose: how far its foot has come away"""
        b = s.leg[c]; n2, r2 = Beam.FOUR[side]; S0, S1 = b.line.where(1, high), b.line.where(1, low); S = np.linspace(S0, S1, max(4, int((S1 - S0) / 0.45))); away = 0.17 + loose * np.clip((S - (S1 - 2.6)) / 2.6, 0, 1) ** 2; half = 0.45 + away
        rail = [b.place(S, n2[0] * half + r2[0] * w, n2[1] * half + r2[1] * w, True)[0] for w in (-0.22, 0.22)]
        for q in rail: strut(s.B, q, 0.05, 0.05, b.axes(S0)[0], torn=0.25)
        s.B.open(thick=0.035); m = int((S1 - S0) / 0.31)
        for i in range(m):
            t = (i + 0.5) / m
            if any(lo < t < hi for lo, hi in gone) or s.rng.random() < 0.10: continue
            p, q = (np.array([np.interp(S0 + t * (S1 - S0), S, r[:, k]) for k in range(3)]) for r in rail); q = q + (s.rng.uniform(-0.09, 0.04, 3) if s.rng.random() < 0.25 else 0.0); s.B.side = 0; strut(s.B, [p, q], 0.035, 0.035, (0, 1, 0), torn=0.45, own=False)
        for t in np.linspace(0.05, 0.93, max(2, int((S1 - S0) / 2.4))):
            for w, r in ((-0.22, rail[0]), (0.22, rail[1])): S_ = S0 + t * (S1 - S0); q = np.array([np.interp(S_, S, r[:, k]) for k in range(3)]); p = b.place(S_, n2[0] * 0.43 + r2[0] * w, n2[1] * 0.43 + r2[1] * w)[0][0]; strut(s.B, [p, q], 0.05, 0.02, (0, 1, 0), torn=0.4)

    def rails(s, name, side, gap=(), lean=0.12):
        """a walk along a girder's top edge: posts 1.6 m apart and two rails, some of them down; gap: where along it (0 to 1) they are gone"""
        g = s.gird[name]; x = side * (g.a - 0.05); n = int(g.L / 1.6); at = [0.5 + i * (g.L - 1.0) / n for i in range(n + 1)]; tops, mids = [], []
        for S in at:
            A, V, T = g.axes(S); foot = g.place(S, x, g.b - 0.02)[0][0]; o = A * s.rng.normal(0, lean) + T * s.rng.normal(0, lean); gone = any(a < S / g.L < b for a, b in gap); tops.append(None if gone else foot + norm(V + o) * 1.05); mids.append(None if gone else foot + norm(V + o * 0.7) * 0.55)
            if not gone: strut(s.B, [foot, mids[-1], tops[-1]], 0.05, 0.05, T, torn=0.3)
        for row in (tops, mids):
            run = []
            for p in row + [None]:
                if p is not None and not (len(run) > 1 and s.rng.random() < 0.08): run.append(p); continue
                if len(run) > 1: e = norm(run[-1] - run[-2]); tail = [run[-1] + e * 0.5 + np.array([0, -0.12, 0]), run[-1] + e * 0.9 + np.array([0, -0.55, 0])] if s.rng.random() < 0.6 else []; strut(s.B, curve(run + tail, 2), 0.045, 0.045, (0, 1, 0), torn=0.25)
                run = [p] if p is not None else []

    def dangle(s, p, long, r=0.018, lean=(0.0, 0.0), curl=0.35, n=9, sway=0.55):
        """a rope or a cable hanging free from p"""
        p = np.asarray(p, float); t = np.linspace(0, 1, n); g = s.rng.uniform(-1, 1, 2); w = s.rng.uniform(0, 6.28); q = p + np.stack([lean[0] * t + curl * 0.22 * long ** 0.5 * np.sin(3.1 * t + w) * t * g[0], -long * t, lean[1] * t + curl * 0.22 * long ** 0.5 * np.sin(2.7 * t + w * 1.7) * t * g[1]], 1); q[-1] += np.array([g[1] * 0.12, 0.08, g[0] * 0.12]) * curl
        rod(s.B, q, r, 5, ROPE, sway=lambda v: np.clip((p[1] - v[:, 1]) / 6.0, 0, 1) ** 1.3 * sway)

    def loops(s, name, y, every=1.9, deep=0.75, cut=None, x=0.0, long=6.0):
        """the trolley's cable in loops under a girder, torn at `cut` (0 to 1), one end of it hanging down"""
        g = s.gird[name]; n = int((g.L - 1.4) / every); at = np.linspace(0.7, g.L - 0.7, n + 1); P = [g.place(S, x, y, True)[0][0] for S in at]; s.B.open(thick=0.056)
        for i in range(n):
            if cut is not None and i == int(cut * n): s.dangle(P[i], long, 0.028, curl=0.8, n=12); s.dangle(P[i + 1], long * 0.35, 0.028, curl=0.9); continue
            d = deep * s.rng.uniform(0.6, 1.5); t = np.linspace(0, 1, 8)[:, None]; q = P[i] * (1 - t) + P[i + 1] * t; q[:, 1] -= d * 4 * (t * (1 - t))[:, 0]; a, b = P[i], P[i + 1]; s.B.side = 0; rod(s.B, q, 0.028, 5, ROPE, own=False, sway=lambda v, a=a: np.clip((a[1] - v[:, 1]) / 6.0, 0, 1) * 0.6)

    def gusset(s, name, S, leg_dir, size=0.95, torn=0.4, side=0):
        """the stiffener in the corner between a girder and what comes up under it, on both of its sides"""
        g = s.gird[name]; A, V, T = g.axes(S); C = g.place(S, 0.0, -g.b, True)[0][0]
        for w in (-1, 1):
            o = C + A * w * (g.a - 0.03); plate(s.B, [o + V * 0.05, o + T * leg_dir * (size + 0.45) + V * 0.05, o + T * leg_dir * 0.45 - V * size, o - V * size], 0.03, torn=torn)

    def lamp(s, p, up=(0, 1, 0)):
        """what its beacon stands on; the beacon itself is the game's (it blinks)"""
        p = np.asarray(p, float); u = norm(up); rod(s.B, [p, p + u * 0.5], 0.10, 8, PAINT, cap=True, torn=0.3); s.beacon = p + u * 0.75


# ---------------------------------------------------------------- thinned, shut in, written
def thin(o, budget):
    """the finely drawn beams thinned out to so many triangles, bends and dents kept; the rest as it is"""
    import ctypes as C, meshoptimizer as mo; from meshoptimizer._loader import lib
    f, u, z = C.POINTER(C.c_float), C.POINTER(C.c_uint), C.c_size_t; lib.meshopt_simplifyWithAttributes.argtypes = [u, u, z, f, z, z, f, z, f, z, C.POINTER(C.c_ubyte), z, C.c_float, C.c_uint, f]; lib.meshopt_simplifyWithAttributes.restype = z   # (the binding does not say)
    out, said = [o["tri"][~np.isin(o["of"], list(budget))]], []
    for b, (near, far) in budget.items():
        T = o["tri"][o["of"] == b]
        if len(T) == 0: continue
        use, inv = np.unique(T, return_inverse=True); T = inv.reshape(-1, 3); P = o["pos"][use]; high = P[T][:, :, 1].mean(1); parts = [(high < 9.0, near), (high >= 9.0, far)] if near > 20 else [(np.ones(len(T), bool), far)]
        lock = np.zeros(len(P), np.uint8)
        if len(parts) == 2: a, c = np.zeros(len(P), bool), np.zeros(len(P), bool); a[T[parts[0][0]].ravel()] = True; c[T[parts[1][0]].ravel()] = True; same = {}; both = a & c; lock[both] = 1
        ext = float((P.max(0) - P.min(0)).max()); at = np.concatenate([o["nrm"][use], o["torn"][use, None], o["bulge"][use, None]], 1).astype(np.float32); w = np.array([0.030, 0.030, 0.030, 0.012, 0.006], np.float32) / ext
        for m, n in parts:
            idx = np.ascontiguousarray(T[m].astype(np.uint32).ravel()); dst = np.empty_like(idx); err = np.zeros(1, np.float32)
            if len(idx) == 0: continue
            k = mo.simplify_with_attributes(dst, idx, np.ascontiguousarray(P.astype(np.float32)), np.ascontiguousarray(at), w, target_index_count=int(n) * 3, target_error=0.25, vertex_lock=lock, options=mo.SIMPLIFY_ERROR_ABSOLUTE, result_error=err); out.append(use[dst[:k].reshape(-1, 3).astype(np.int64)]); said.append((b, len(idx) // 3, k // 3, round(float(err[0]), 4)))
    T = np.concatenate(out); use, inv = np.unique(T, return_inverse=True); q = {k: v[use] for k, v in o.items() if k not in ("tri", "of")}; q["tri"] = inv.reshape(-1, 3); return q, said


LEVELS = (0.030, 0.080)   # (m: how far off the finer one a plainer level may be; the engine takes it where that is less than a dot on the screen)


def levels(q, B, stands):
    """the finest level and the plainer ones, each a list of triangles of the same points; and the torn parts' insides (the same sheet seen from
    behind, 4 mm in: never through itself). The finest begins with the legs (stands: which beams they are): what a shot is stopped by"""
    import meshoptimizer as mo
    T = q["tri"]; of = (q["own"][T[:, 0]] // 8).astype(int); all_ = [T]
    for e in LEVELS:
        out = []
        for b in np.unique(of):
            t = T[of == b]
            if b not in B.budget:
                if B.thick.get(b, 9.0) > e * 0.8: out.append(t)
                continue
            use, inv = np.unique(t, return_inverse=True); P = np.ascontiguousarray(q["pos"][use].astype(np.float32)); ext = float((P.max(0) - P.min(0)).max()); at = np.ascontiguousarray(np.concatenate([q["nrm"][use], q["torn"][use, None]], 1).astype(np.float32)); idx = np.ascontiguousarray(inv.astype(np.uint32).ravel()); dst = np.empty_like(idx)
            k = mo.simplify_with_attributes(dst, idx, P, at, np.array([0.02, 0.02, 0.02, 0.01], np.float32) / ext, target_index_count=36, target_error=e, options=mo.SIMPLIFY_ERROR_ABSOLUTE); out.append(use[dst[:k].reshape(-1, 3).astype(np.int64)])
        all_.append(np.concatenate(out))
    n = len(q["pos"]); need = np.unique(np.concatenate([t[(q["see"][t] > 0.5).any(1)].ravel() for t in all_])); twin = np.full(n, -1, np.int64); twin[need] = n + np.arange(len(need)); back = {k: v[need].copy() for k, v in q.items() if k != "tri"}
    back["pos"] -= back["nrm"] * 0.004; back["nrm"] *= -1.0; back["uv"][:, 0] = back["size"][:, 0] - back["uv"][:, 0]; back["tan"] *= -1.0; back["kind"][:] = BARE; back["torn"][:] = 0.95; back["bulge"][:] = 0.35; r = {k: np.concatenate([v, back[k]]) for k, v in q.items() if k != "tri"}
    full = []; leg = np.isin(of, stands)
    def in_turn(u):
        d = np.empty(u.size, np.uint32); mo.optimize_vertex_cache(d, np.ascontiguousarray(u.astype(np.uint32).ravel()), vertex_count=len(r["pos"])); return d.reshape(-1, 3).astype(np.int64)
    for k, t in enumerate(all_):
        i = twin[t[(q["see"][t] > 0.5).any(1)]][:, [0, 2, 1]]; full.append(np.concatenate([in_turn(t[leg]), in_turn(np.concatenate([t[~leg], i]))]) if k == 0 else in_turn(np.concatenate([t, i])))
    u, first = np.unique(np.concatenate([t.ravel() for t in full]), return_index=True); rank = u[np.argsort(first)]; order = np.full(len(r["pos"]), -1, np.int64); order[rank] = np.arange(len(rank)); r = {k: v[rank] for k, v in r.items()}; r["tri"] = order[full[0]]; plain = [order[t] for t in full[1:]]
    assert all((t >= 0).all() for t in plain); return r, plain, int(leg.sum())


def scene(P, tri):
    from embreex import rtcore_scene as rs; from embreex.mesh_construction import TriangleMesh
    sc = rs.EmbreeScene(); TriangleMesh(sc, P[tri].astype(np.float32)); return sc


def shut_in(q, rays=192, far=1.6):
    """how much of what is before each point is open (1) or steel close by (0): rays over its half of the sky, near things counting most"""
    P, N = q["pos"], q["nrm"]; sc = scene(P, q["tri"]); n = len(P); rng = np.random.default_rng(5); acc = np.zeros(n); X = norm(np.cross(N, np.where(np.abs(N[:, 1:2]) < 0.9, [[0.0, 1.0, 0.0]], [[1.0, 0.0, 0.0]]))); Y = np.cross(N, X); go = (P + N * 0.012).astype(np.float32); spin = rng.uniform(0, 6.283, n)
    for i in range(rays):
        u = (i + 0.5) / rays; ph = i * 2.399963 + spin; r = np.sqrt(u); d = X * (r * np.cos(ph))[:, None] + Y * (r * np.sin(ph))[:, None] + N * np.sqrt(1 - u); t = sc.run(go, d.astype(np.float32), query="DISTANCE"); acc += np.clip(np.where(t < 1e8, t, far) / far, 0, 1) ** 0.6
    ground = np.clip((P[:, 1] - 0.0) / 0.5, 0, 1) * 0.5 + 0.5; return acc / rays * np.where(N[:, 1] < -0.3, ground, 1.0)


def write(q, plain, legs, path):
    """what crane_pack.gd reads: how many points, how many levels, how many of the finest one's first triangles are the legs; then place, way
    out, along, where on the sheet (two), and the side it is of with its size, what it is of and whether it stands (two), as floats; then open,
    torn, out and sway as bytes; then each level: how far off it is (m), how many triangles, the triangles"""
    n = len(q["pos"]); two = np.stack([q["own"] * 8.0 + q["size"][:, 0], (q["kind"] * 64.0 + q["size"][:, 1]) * np.where(q["up"] > 0.5, 1.0, -1.0)], 1); f = np.concatenate([q["pos"], q["nrm"], q["tan"], q["uv"], two], 1).astype("<f4"); by = np.round(np.clip(np.stack([q["open"], q["torn"], q["bulge"], q["sway"]], 1), 0, 1) * 255).astype(np.uint8)
    with open(path, "wb") as F:
        F.write(struct.pack("<III", n, 1 + len(plain), legs)); F.write(b"".join(f[:, a:b].tobytes() for a, b in ((0, 3), (3, 6), (6, 9), (9, 11), (11, 13)))); F.write(by.tobytes())
        for e, t in zip((0.0,) + LEVELS, [q["tri"]] + plain): F.write(struct.pack("<fI", e, len(t))); F.write(t.astype("<u4").tobytes())


def spec(cr):
    """what the game asks of it: the room each leg takes up over its foot, piece by piece (what stops you there; a shot is stopped by the steel itself),
    the beacon, the hook"""
    out = {"legs": {}, "beacon": [round(float(v), 3) for v in cr.beacon], "hook": [[round(float(v), 3) for v in p] for p in cr.hook]}
    for c, b in cr.leg.items():
        top = float(b.line.q[0][1]); ys = np.linspace(FOOT, top, int(np.ceil((top - FOOT) / 1.9)) + 1); boxes = []
        for y0, y1 in zip(ys[:-1], ys[1:]):
            S = np.linspace(b.line.where(1, y1), b.line.where(1, y0), 24); P = np.concatenate([b.place(S, x, y)[0] for x in np.linspace(-0.45, 0.45, 5) for y in (-0.45, 0.45)] + [b.place(S, x, y)[0] for y in np.linspace(-0.45, 0.45, 5) for x in (-0.45, 0.45)])
            lo, hi = P.min(0), P.max(0)
            if y0 == FOOT: foot = np.array([8.5 * CORNER[c][0], 0.0, 6.6 * CORNER[c][1]]); lo, hi = np.minimum(lo, foot - 0.45), np.maximum(hi, foot + 0.45)   # (no ledge between the two)
            boxes.append([round(float(v), 3) for v in (lo[0], y0, lo[2], hi[0], y1, hi[2])])
        out["legs"][c] = boxes
    return out


# ---------------------------------------------------------------- the four of them
F_, B_, IN_L, IN_R = "+b", "-b", "+a", "-a"   # (a leg's sides: the front one (+z), the back one, and the side a left and a right leg turns to the middle)


def wreck_a():
    """stage 1's back left one: the whole frame racked over to the right, its front right leg folded like a rule, the corner over it come
    down a metre and a half, the front girder broken in the middle under the trolley"""
    c = Crane("a", 1101)
    c.legs({"BL": [(-5.6, 21.0, -6.7), (-5.9, 18.2, -6.6), (-7.5, 10.6, -7.2), (-8.45, 2.75, -6.6), (-8.5, 0, -6.6)],
            "FL": [(-5.5, 20.8, 6.7), (-5.9, 17.9, 6.7), (-7.0, 11.4, 7.2), (-8.4, 2.9, 6.65), (-8.5, 0, 6.6)],
            "BR": [(11.4, 20.7, -6.4), (11.5, 17.5, -6.6), (11.2, 11.0, -7.3), (8.6, 2.6, -6.6), (8.5, 0, -6.6)],
            "FR": [(11.3, 19.3, 6.3), (10.2, 14.9, 5.9), (12.2, 10.2, 7.5), (8.6, 2.6, 6.6), (8.5, 0, 6.6)]},
           r={"FR": [0, 0.5, 0.5, 0.5, 0]}, twist={"FR": 16, "BR": -7, "BL": 5, "FL": -4},
           dents={"FR": [(4.6, "-a+b", 0.60, 0.30, 0.7), (6.6, F_, 0.44, 0.17), (12.6, "+a+b", 0.5, 0.26, 0.6)], "FL": [(3.8, F_, 0.46, 0.20), (5.6, "+a+b", 0.55, 0.28, 0.6)], "BR": [(5.0, "-a+b", 0.6, 0.28)], "BL": [(4.4, "+a+b", 0.55, 0.24)]},
           rips={"FR": [(10.25, 0.15, 10, 0.62), (14.9, 0.10, 180, 0.5)], "BR": [(11.0, 0.07, -25, 0.45)]})
    c.girder("F", [(-5.5, 20.8, 6.7), (4.2, 18.7, 7.0), (11.3, 19.3, 6.3)], r=0.75, rips=[(10.7, 0.24, -90, 0.72)], twist=[(0, 0), (0.55, 7), (1, -4)], dents=[dent(c.rng, 1.3, 1.3, 6.0, "-a-b", 0.75, 0.34)])
    c.girder("K", [(-5.6, 21.0, -6.7), (4.4, 19.9, -6.8), (11.4, 20.7, -6.4)], r=0.8, twist=[(0, 0), (0.55, -4), (1, 3)])
    c.girder("L", [(-5.6, 21.0, -6.7), (-5.9, 20.7, 0.4), (-5.5, 20.8, 6.7)], hits=4, budget=(10, 700)); c.girder("R", [(11.4, 20.7, -6.4), (11.75, 19.7, 1.4), (11.3, 19.3, 6.3)], hits=5, budget=(10, 900), rips=[(8.6, 0.08, 0, 0.4)])
    c.brace([(-6.9, 12.1, 7.1), (-5.4, 11.7, 7.3), (-0.6, 8.9, 7.9)], sway=0.035); c.brace([(11.5, 12.0, 6.9), (9.6, 11.0, 7.1), (4.9, 6.9, 7.5)], sway=0.035); c.brace([(11.3, 12.3, -7.2), (2.2, 10.1, -7.9), (-7.2, 9.4, -7.85)], r=0.6, ends=("open", "torn"), hits=5, budget=(10, 700))
    c.trolley("F", "K", 4.1, along=0.52, skew=6, roll=2.0); c.cab("R", -3.9, turn((1, 0, 0), -11) @ turn((0, 0, 1), 19), broken=(0, 2), hit=((1.1, "-a-b", 0.9, 0.35),))
    c.ladder("FR", 2, 3.1, 18.6, gone=((0.42, 0.50), (0.86, 0.93)), loose=0.55); c.rails("F", -1, gap=((0.50, 0.66),)); c.rails("K", 1, gap=((0.2, 0.32),))
    c.loops("F", -0.72, cut=0.45, x=0.3, long=8.5)
    for q, l in (((4.6, 18.0, 7.3), 5.2), ((3.7, 18.0, 6.6), 3.4), ((11.7, 12.0, 7.6), 4.8), ((-5.4, 20.2, 7.2), 6.0)): c.dangle(q, l)
    c.gusset("F", 1.2, 1, torn=0.5); c.gusset("K", 1.2, 1); c.gusset("K", c.gird["K"].L - 1.2, -1); c.lamp(c.gird["K"].place(6.4, 0.1, 0.62)[0][0], (0.1, 1, 0.06)); return c


def wreck_b():
    """stage 1's front right one, which the title looks at: its front right leg has buckled outward, the brace before the title is broken in two,
    the top leans to the right; the trolley still rides (the title's name hangs from it)"""
    c = Crane("b", 2207)
    c.legs({"BL": [(-6.4, 21.1, -6.6), (-6.9, 16.6, -6.9), (-8.3, 3.4, -6.6), (-8.5, 0, -6.6)],
            "FL": [(-6.5, 21.1, 6.5), (-6.8, 18.4, 6.5), (-7.1, 12.4, 7.0), (-8.4, 2.8, 6.65), (-8.5, 0, 6.6)],
            "BR": [(10.4, 20.8, -6.6), (10.4, 17.6, -6.5), (8.7, 12.0, -6.0), (9.7, 7.0, -7.0), (8.6, 2.6, -6.6), (8.5, 0, -6.6)],
            "FR": [(10.3, 20.4, 6.4), (9.9, 16.9, 6.2), (11.4, 9.3, 7.1), (8.6, 2.6, 6.6), (8.5, 0, 6.6)]},
           r={"FR": [0, 0.5, 0.45, 0.5, 0]}, twist={"FR": -13, "BR": 6, "FL": 5, "BL": -4},
           dents={"FR": [(4.4, "-a+b", 0.62, 0.31, 0.7), (6.2, F_, 0.46, 0.20), (12.4, "-a+b", 0.55, 0.28, 0.6), (14.2, F_, 0.4, 0.15)], "FL": [(4.2, F_, 0.48, 0.22), (6.3, "+a+b", 0.58, 0.30, 0.65), (9.6, F_, 0.42, 0.18), (11.0, "-a+b", 0.5, 0.25)], "BR": [(4.6, "-a+b", 0.55, 0.26)], "BL": [(5.0, "+a+b", 0.6, 0.27)]},
           rips={"FR": [(9.35, 0.15, 12, 0.62)], "FL": [(12.4, 0.06, 190, 0.4)], "BR": [(12.0, 0.08, 180, 0.45)]})
    c.girder("F", [(-6.5, 21.1, 6.5), (1.6, 21.15, 6.7), (6.2, 20.0, 6.7), (10.3, 20.4, 6.4)], r=0.7, rips=[(13.1, 0.15, -90, 0.6)], twist=[(0, 0), (0.7, -8), (1, 3)], dents=[dent(c.rng, 1.3, 1.3, 9.4, "-a-b", 0.7, 0.30)])
    c.girder("K", [(-6.4, 21.1, -6.6), (-2.4, 20.3, -6.8), (1.8, 21.0, -6.7), (10.4, 20.8, -6.6)], r=0.7, twist=[(0, 0), (0.3, 6), (1, -2)])
    c.girder("L", [(-6.4, 21.1, -6.6), (-6.8, 20.9, 0.0), (-6.5, 21.1, 6.5)], hits=4, budget=(10, 700)); c.girder("R", [(10.4, 20.8, -6.6), (10.8, 20.0, 1.0), (10.3, 20.4, 6.4)], hits=5, budget=(10, 900))
    c.brace([(-7.0, 12.2, 7.0), (-5.7, 12.0, 7.15), (-4.4, 10.7, 7.3), (-2.6, 6.6, 7.6)], r=0.3, sway=0.04, hits=4); c.brace([(10.6, 12.3, 6.7), (8.9, 12.0, 6.8), (6.0, 10.2, 7.2), (3.9, 9.3, 7.6)], r=0.35, sway=0.035, hits=4); c.brace([(-7.6, 12.2, -6.8), (0.4, 11.2, -7.2), (8.6, 12.0, -6.1)], r=0.6, ends=("open", "open"), hits=5, budget=(10, 600))
    c.trolley("F", "K", 0.99, along=0.5, skew=-3, roll=-1.5); c.cab("R", -4.6, turn((1, 0, 0), 9) @ turn((0, 0, 1), -16), broken=(1, 3), hit=((0.8, "-a-b", 0.9, 0.32),))
    c.ladder("FL", 2, 3.0, 20.0, gone=((0.30, 0.38), (0.72, 0.76)), loose=0.5); c.rails("F", -1, gap=((0.62, 0.80),)); c.rails("K", 1, gap=((0.12, 0.30),)); c.loops("K", -0.72, cut=0.7, x=-0.3, long=7.5)
    for q, l in (((6.4, 19.3, 7.2), 5.5), ((10.9, 12.2, 7.2), 5.0), ((-7.0, 20.3, 7.2), 4.2), ((9.8, 20.1, -7.0), 7.0)): c.dangle(q, l)
    c.gusset("F", 1.2, 1); c.gusset("F", c.gird["F"].L - 1.2, -1, torn=0.6); c.gusset("K", 1.2, 1); c.gusset("K", c.gird["K"].L - 1.2, -1); c.lamp(c.gird["K"].place(9.4, 0.1, 0.62)[0][0], (0.05, 1, 0.1)); return c


def wreck_c():
    """stage 1's front left one: its top wrung round against its feet, the front girder torn off at one end and come down on the leg, the
    trolley run down after it"""
    c = Crane("c", 3301); c.foot["BR"] = (0.17, (0.4, 0, 1), 7.0)
    c.legs({"FL": [(-9.9, 20.9, 4.9), (-9.7, 17.8, 5.2), (-8.6, 9.0, 6.9), (-8.55, 2.7, 6.6), (-8.5, 0, 6.6)],
            "FR": [(7.0, 20.5, 7.9), (7.2, 17.4, 7.8), (7.6, 14.6, 7.0), (9.2, 9.2, 7.6), (8.55, 2.6, 6.6), (8.5, 0, 6.6)],
            "BR": [(9.3, 21.1, -5.4), (9.1, 17.0, -5.6), (7.9, 10.4, -7.0), (8.5, 2.9, -6.6), (8.5, 0.17, -6.6)],
            "BL": [(-7.9, 20.7, -8.2), (-8.0, 17.6, -8.0), (-9.3, 9.6, -7.8), (-8.6, 2.8, -6.6), (-8.5, 0, -6.6)]},
           twist={"FL": -18, "FR": -20, "BR": -17, "BL": -19},
           dents={"FL": [(4.4, "+a+b", 0.6, 0.29, 0.65), (6.4, IN_L, 0.45, 0.19)], "FR": [(4.0, IN_R, 0.46, 0.20), (5.8, "-a+b", 0.6, 0.30, 0.6), (14.2, F_, 0.55, 0.30)], "BR": [(4.2, "-a+b", 0.58, 0.27), (6.0, "+a-b", 0.5, 0.24)], "BL": [(4.8, "+a+b", 0.55, 0.27), (3.6, F_, 0.42, 0.16)]},
           rips={"FR": [(14.5, 0.10, -60, 0.5)], "BL": [(9.6, 0.09, 200, 0.5)], "BR": [(2.9, 0.05, 90, 0.4)]})
    c.girder("F", [(-9.9, 20.9, 4.9), (-8.6, 20.5, 5.2), (0.6, 17.2, 7.3), (6.7, 14.0, 8.75)], r=0.6, ends=("cut", "torn"), over=(0.75, 0.0), rips=[(2.0, 0.17, 90, 0.7)], twist=[(0, 0), (0.12, 4), (1, 24)], hits=8)
    c.girder("K", [(-7.9, 20.7, -8.2), (1.2, 20.1, -7.2), (9.3, 21.1, -5.4)], r=0.9, twist=[(0, 0), (0.5, 5), (1, -3)])
    c.girder("L", [(-7.9, 20.7, -8.2), (-9.2, 20.4, -1.6), (-9.9, 20.9, 4.9)], hits=5, budget=(10, 800)); c.girder("R", [(9.3, 21.1, -5.4), (8.4, 20.5, 1.2), (7.0, 20.5, 7.9)], hits=5, budget=(10, 900), rips=[(7.0, 0.07, -90, 0.4)])
    c.brace([(-8.8, 12.2, 6.4), (-7.4, 11.9, 6.6), (-3.2, 9.4, 7.4), (-1.7, 9.3, 7.7)], r=0.3, sway=0.035, hits=4); c.brace([(8.2, 12.0, 7.4), (7.4, 11.0, 7.5), (6.9, 6.2, 7.8)], r=0.3, sway=0.04, hits=3); c.brace([(-8.9, 12.2, -7.95), (-0.6, 12.9, -7.4), (8.2, 12.1, -6.6)], r=0.7, ends=("open", "open"), hits=5, budget=(10, 600))
    c.trolley("F", "K", (1.2, 1.9), along=0.70, skew=9, roll=-2.0); c.cab("R", -3.4, turn((1, 0, 0), 8) @ turn((0, 0, 1), 22), broken=(0, 1), hit=((1.5, "+a-b", 0.9, 0.36),))
    c.ladder("FL", 0, 2.9, 19.4, gone=((0.20, 0.27), (0.60, 0.69)), loose=0.6); c.rails("F", -1, gap=((0.0, 0.12), (0.44, 0.6), (0.86, 1.0))); c.rails("K", 1, gap=((0.7, 0.84),)); c.loops("F", -0.72, cut=0.6, x=0.3, long=7.0)
    a, b = np.array([7.3, 20.0, 8.5]), np.array([6.3, 14.6, 8.9])   # (what still holds the girder's torn end: two ropes from the corner it came off)
    for o in (-0.25, 0.3): rod(c.B, [a + [o, 0, 0], (a + b) / 2 + [o * 0.6, 0, 0.05], b + [o, 0, 0]], 0.024, 5, ROPE)
    for q, l in (((6.6, 13.6, 9.2), 4.6), ((6.2, 13.7, 8.4), 2.8), ((7.4, 20.0, 8.6), 5.5), ((-9.4, 20.2, 5.6), 6.4), ((8.4, 11.8, 7.9), 4.4)): c.dangle(q, l)
    c.gusset("K", 1.2, 1); c.gusset("K", c.gird["K"].L - 1.2, -1); c.gusset("L", 1.2, 1); c.lamp(c.gird["K"].place(8.0, 0.1, 0.62)[0][0], (-0.08, 1, 0.14)); return c


def wreck_d():
    """stage 1's back right one: both long girders broken in the middle, the trolley down in the bend, the legs' tops drawn in and their middles
    pushed out"""
    c = Crane("d", 4409)
    c.legs({"BL": [(-7.6, 20.5, -6.5), (-8.2, 16.9, -6.7), (-9.6, 10.2, -6.9), (-8.6, 2.6, -6.6), (-8.5, 0, -6.6)],
            "FL": [(-7.7, 20.6, 6.6), (-8.0, 17.4, 6.5), (-10.1, 9.0, 7.1), (-8.6, 2.7, 6.6), (-8.5, 0, 6.6)],
            "BR": [(7.8, 20.3, -6.7), (8.5, 15.8, -6.6), (9.7, 8.8, -7.1), (8.6, 2.6, -6.6), (8.5, 0, -6.6)],
            "FR": [(7.6, 20.2, 6.4), (8.0, 17.2, 6.5), (10.6, 11.4, 7.1), (9.3, 6.4, 6.3), (8.6, 2.6, 6.6), (8.5, 0, 6.6)]},
           r={"FL": [0, 0.5, 0.45, 0.5, 0]}, twist={"FL": 12, "FR": -11, "BL": -6, "BR": 8},
           dents={"FL": [(4.3, "+a+b", 0.62, 0.31, 0.7), (6.3, F_, 0.46, 0.20), (12.0, "+a+b", 0.55, 0.27)], "FR": [(4.4, "-a+b", 0.58, 0.29, 0.65), (8.6, F_, 0.44, 0.19)], "BR": [(5.2, "-a+b", 0.55, 0.26)], "BL": [(4.0, "+a+b", 0.6, 0.28), (6.8, F_, 0.42, 0.17)]},
           rips={"FL": [(9.05, 0.15, 172, 0.62)], "FR": [(11.4, 0.13, 5, 0.6)], "BL": [(10.2, 0.08, 180, 0.45)], "BR": [(8.8, 0.09, -10, 0.5)]})
    c.girder("F", [(-7.7, 20.6, 6.6), (2.4, 17.1, 7.0), (7.6, 20.2, 6.4)], r=0.7, rips=[(11.45, 0.36, -90, 0.80)], twist=[(0, 0), (0.62, 8), (1, -5)], hits=8, dents=[dent(c.rng, 1.3, 1.3, 7.0, "-a-b", 0.75, 0.33)])
    c.girder("K", [(-7.6, 20.5, -6.5), (2.8, 17.6, -6.9), (7.8, 20.3, -6.7)], r=0.7, rips=[(11.55, 0.30, -90, 0.75)], twist=[(0, 0), (0.62, -7), (1, 4)], hits=8)
    c.girder("L", [(-7.6, 20.5, -6.5), (-7.9, 20.2, 0.6), (-7.7, 20.6, 6.6)], hits=5, budget=(10, 700)); c.girder("R", [(7.8, 20.3, -6.7), (8.1, 19.7, -0.8), (7.6, 20.2, 6.4)], hits=5, budget=(10, 800))
    c.brace([(-9.2, 12.1, 6.9), (-6.6, 13.0, 7.2), (2.0, 10.2, 8.3), (3.4, 9.0, 8.5)], r=0.4, sway=0.02, hits=6, budget=(10, 560)); c.brace([(10.4, 12.0, 7.0), (9.4, 11.2, 7.2), (8.2, 7.6, 7.8)], r=0.3, sway=0.04, hits=2); c.brace([(-9.1, 12.2, -6.85), (-1.2, 10.7, -7.7), (9.1, 12.1, -6.85)], r=0.6, ends=("open", "open"), hits=5, budget=(10, 600))
    c.trolley("F", "K", (2.4, 2.8), along=0.46, skew=-8, roll=11.0); c.cab("R", -4.2, turn((1, 0, 0), -7) @ turn((0, 0, 1), -24), broken=(2, 3), hit=((0.7, "-a-b", 0.9, 0.36),))
    c.ladder("FL", 2, 3.0, 19.0, gone=((0.44, 0.56),), loose=0.5); c.rails("F", -1, gap=((0.52, 0.74),)); c.rails("K", 1, gap=((0.5, 0.75),)); c.loops("F", -0.72, cut=0.5, x=0.3, long=9.0)
    for q, l in (((2.7, 16.3, 7.4), 4.6), ((2.0, 16.4, 6.7), 6.4), ((2.9, 16.9, -7.2), 5.0), ((-7.4, 19.9, 7.2), 5.0), ((10.5, 11.8, 7.6), 4.0)): c.dangle(q, l)
    c.gusset("F", 1.2, 1, torn=0.5); c.gusset("F", c.gird["F"].L - 1.2, -1, torn=0.5); c.gusset("K", 1.2, 1); c.gusset("K", c.gird["K"].L - 1.2, -1); c.lamp(c.gird["K"].place(5.0, 0.1, 0.62)[0][0], (0.22, 1, 0.08)); return c


WRECKS = {"a": wreck_a, "b": wreck_b, "c": wreck_c, "d": wreck_d}


def make(k, out):
    t = time.time(); cr = WRECKS[k](); o = cr.B.done(); t1 = time.time(); q, said = thin(o, cr.B.budget); q, plain, legs = levels(q, cr.B, cr.stands); q["open"] = shut_in(q); write(q, plain, legs, os.path.join(out, "wreck_%s.bin" % k)); json.dump(spec(cr), open(os.path.join(out, "wreck_%s.json" % k), "w")); np.savez(os.path.join(out, "wreck_%s.npz" % k), **q)
    print("%s: %d drawn, %s triangles (%d of them its legs), %d points, %d beams; %.0f + %.0f s; the furthest off: %s" % (k, len(o["tri"]), " / ".join(str(len(t)) for t in [q["tri"]] + plain), legs, len(q["pos"]), cr.B.beam + 1, t1 - t, time.time() - t1, sorted(said, key=lambda s: -s[3])[:3])); sys.stdout.flush()


if __name__ == "__main__":
    out = sys.argv[1]; os.makedirs(out, exist_ok=True); which = sys.argv[2] if len(sys.argv) > 2 else "abcd"
    if len(which) == 1: make(which, out)
    else:   # (each on its own, all at once)
        import subprocess; run = [subprocess.Popen([sys.executable, __file__, out, k]) for k in which]; sys.exit(max(p.wait() for p in run))
