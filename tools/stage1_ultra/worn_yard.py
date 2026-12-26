#!/usr/bin/env python3
"""The docks' yellow cranes and wooden crates grown old as the containers are (1.107.0, C-ㅁ-13, the owner's "어" to:
"노란 크레인과 나무 상자는 아직 새것처럼 선명해서, 낡은 컨테이너 옆에서 전보다 더 튀어 보여요. 이것도 같은 느낌으로 낡게 만들까요?").

    python3 tools/stage1_ultra/worn_yard.py godot/art/stage1 [preview.jpg]
    godot --headless --path godot --import

Beside worn.py, which paints the containers, and with its brushes and its colours of rust, soot and mud:

  crane_worn     no picture to look at: three measures of 4 m of old painted steel that goes on over its edges, from which the
                 crane's shader (YardUltra.CRANE_SHADER) works out its rust, as it knows where each beam's edges, joints and foot
                 are. Red: where rust begins first (every value as common as every other: a threshold is a share of the steel);
                 green: the fine grain that tears its edges; blue: what ran down from the rust that is anywhere
  crate_worn     four sides of old crates, two by two: the file's crate still (a frame, a brace across it from the top left,
                 boards behind them, eight nails, two arrows up), its wood gone grey, shrunk, cracked along its grain and worn
                 round at the corners, rust under the nails, water stains; a board of one of them is broken. The shader
                 (YardUltra.CRATE_SHADER) lays one of the four on each face, either way about, and dirties its foot
  crate_worn_n   their shape as a normal map

Always the same pictures: every part draws from numbers of its own seed. Needs what worn.py needs.
"""
import sys
from concurrent import futures

import cv2
import numpy as np
from PIL import Image

import worn
from worn import RUN, RUST, SOOT, bump_at, even, fbm, flaked, hx, lin, run_down, save, scr, shape, sm, tiled

LOSSY = worn.LOSSY


# ---------------- the cranes' steel ----------------
def crane_worn(out):
    n = 512
    r = np.random.default_rng(301)
    big = even(tiled(n, n / 4.0, 6, r, 0.62))
    fine = even(tiled(n, n / 46.0, 4, r, 0.68))
    field = even(0.80 * big + 0.20 * fine)
    # what ran down from the rust that is there at the plainest spots: each column its own length, twice round so that it goes on
    col = even(np.tile(tiled(n, n / 60.0, 4, r, 0.9)[:1], (n, 1)))[0]
    length = 8.0 + 120.0 * even(np.tile(tiled(n, n / 26.0, 4, r)[:1], (n, 1)))[0] ** 1.7
    start = sm(0.0, 0.06, field - 0.93)
    run = run_down(np.vstack([start, start]), length, sm(0.20, 0.90, col))[n:]
    run = cv2.GaussianBlur(np.hstack([run] * 3), (0, 0), 0.8, sigmaY=0.1)[:, n:2 * n]
    save(out, "crane_worn.webp", np.dstack([field, fine, run]), LOSSY)


# ---------------- the crates' wood ----------------
F = 256.0              # the file's crate is 256 dots to 1.2 m: the places below are in its dots
FRAME = 20.0           # its frame's width
K = 6                  # painted 6 dots to one of the file's, and made half as large at the end
OUT = 768              # a side in the picture


def timber(h, w, r, knots=0):
    """old bare wood, its grain along x: how light it is (0 to 1), how high it stands (0 to 1; the hard rings stand out, the soft
    ones have gone), and its knots"""
    x, y = np.meshgrid(np.arange(w, dtype=np.float32), np.arange(h, dtype=np.float32))
    warp = 26.0 * fbm(h, w, 900.0, 3, r, 0.5, tall=0.35)
    dark = np.zeros((h, w), np.float32)
    for i in range(knots):
        kx, ky, s = r.uniform(0.08, 0.92) * w, r.uniform(0.15, 0.85) * h, r.uniform(9.0, 19.0)
        dx, dy = (x - kx) / (s * 5.5), (y - ky) / s
        warp += -np.sign(dy) * s * 1.05 * np.exp(-dx * dx) * np.exp(-np.abs(dy) / 2.2) * (1.0 - np.exp(-np.abs(dy) * 1.4))
        d = np.hypot((x - kx) / (s * 1.15), (y - ky) / s)
        dark = np.maximum(dark, (1.0 - sm(0.55, 1.05, d)) * (0.74 + 0.26 * np.cos(d * 17.0)))
    yy = y + warp
    fibre = np.zeros((h, w), np.float32)
    for size, weight in ((3.2, 0.34), (7.0, 0.30), (17.0, 0.26), (52.0, 0.30)):     # (across; along it fifty times as long)
        g = fbm(h + 80, w, size * 46.0, 1, r, tall=1.0 / 46.0)
        fibre += weight * cv2.remap(g, x, yy + 40.0, cv2.INTER_LINEAR, borderMode=cv2.BORDER_REFLECT) * 2.0
    # the year's rings where the saw cut them, closer here and wider there
    far = np.cumsum(1.0 / (9.0 + 15.0 * even(fbm(h, 1, 160.0, 2, r)))[:, 0])
    ring = np.interp(yy, np.arange(h), far).astype(np.float32)
    ring = 0.5 + 0.5 * np.cos(2.0 * np.pi * ring + 2.6 * fbm(h, w, 500.0, 2, r, tall=0.2))
    tone = even(0.62 * fibre + 0.30 * (ring - 0.5) * (0.4 + 0.6 * even(fbm(h, w, 700.0, 2, r, tall=0.3))))
    high = np.clip(0.55 * ring + 0.45 * tone, 0, 1)
    return tone * (1.0 - 0.80 * dark), high * (1.0 - 0.15 * dark), dark


def checks(h, w, r, n, ends):
    """cracks along the grain (x): how open the wood is, 0 to 1. The more at the ends of a board, where it dried first"""
    a = np.zeros((h, w), np.float32)
    for i in range(n):
        ln = r.uniform(0.05, 0.42) * w * (0.4 if r.random() < 0.5 else 1.0)
        x0 = r.uniform(-0.1, 1.0) * w if r.random() > ends else (r.choice([0.0, 1.0]) * w - ln * r.uniform(0.0, 0.9))
        y0 = r.uniform(0.04, 0.96) * h
        k = int(max(ln / 26.0, 3))
        t = np.linspace(0.0, 1.0, k)
        yy = y0 + np.cumsum(r.normal(0.0, 0.55, k)) + r.uniform(-0.012, 0.012) * ln * t
        wide = r.uniform(0.7, 3.4) * (0.6 + ln / w)
        for q in range(k - 1):
            th = wide * np.sin(np.pi * min(max((q + 0.5) / (k - 1), 0.06), 0.94)) ** 0.6
            cv2.line(a, (int((x0 + ln * t[q]) * 8), int(yy[q] * 8)), (int((x0 + ln * t[q + 1]) * 8), int(yy[q + 1] * 8)), float(min(1.0, 0.35 + th * 0.35)), max(int(round(th)), 1), cv2.LINE_AA, 3)
    return np.clip(a, 0, 1)


GREY = (hx("5a5042"), hx("bfb19a"))        # old wood, dark and light: gone silver
BROWN = (hx("5c452f"), hx("b39169"))       # and where the weather had less of it
RAW = hx("b59a75")                         # where it was knocked and broke
GAP = hx("14110e")


class Crate:
    """a side of a crate put together board by board: colour (in light), height in millimetres"""

    def __init__(self, seed):
        self.r = np.random.default_rng(seed)
        self.n = int(F) * K
        self.c = np.zeros((self.n, self.n, 3), np.float32)
        self.h = np.zeros((self.n, self.n), np.float32)
        p = (np.arange(self.n, dtype=np.float32) + 0.5) / K
        self.x, self.y = np.meshgrid(p, p)

    def surface(self, w, h, knots, brown, light, cracks, ends=0.6):
        """a board's own surface, w along its grain by h (dots of the file's): colour and height"""
        r = self.r
        wd, ht = int(np.ceil(w * K)), int(np.ceil(h * K))
        tone, high, knot = timber(ht, wd, r, knots)
        blotch = even(fbm(ht, wd, 420.0, 4, r, tall=0.6))
        b = np.clip(brown + 0.7 * (blotch - 0.5), 0, 1)[..., None]
        lo, hi = GREY[0] * (1 - b) + BROWN[0] * b, GREY[1] * (1 - b) + BROWN[1] * b
        t = np.clip(0.10 + 0.86 * tone, 0, 1)[..., None]
        c = (lo * (1 - t) + hi * t) * light * (0.86 + 0.28 * even(fbm(ht, wd, 300.0, 4, r, tall=0.4))[..., None])
        c = c * (1 - 0.55 * knot[..., None]) + BROWN[0] * 0.55 * knot[..., None]
        o = checks(ht, wd, r, cracks, ends)
        c = c * (1 - 0.86 * o[..., None]) + GAP * 0.86 * o[..., None]
        return c, 0.9 * high - 2.6 * o

    def put(self, m, c, h):
        self.c = self.c * (1 - m[..., None]) + c * m[..., None]
        self.h = self.h * (1 - m) + h * m

    def dim(self, k):
        self.c = self.c * np.clip(k, 0, 1.4)[..., None]

    def lay(self, colour, cover):
        cover = np.clip(cover, 0, 1)[..., None]
        self.c = self.c * (1 - cover) + colour * cover


def crate_side(seed, broken):
    C = Crate(seed)
    r, x, y, n = C.r, C.x, C.y, C.n
    a, z = FRAME, F - FRAME
    ragged = lambda size, much: much * (even(fbm(n, n, size * K, 4, r, 0.62)) - 0.5)      # an edge that is not straight any more
    # ---- the boards across, shrunk apart from each other, each as light and as grey as it likes
    C.c[:] = GAP
    C.h[:] = -16.0
    cuts = np.array([a - 3.0] + [a + (z - a) * i / 6.0 + r.normal(0, 1.5) for i in range(1, 6)] + [z + 3.0])
    for i in range(6):
        y0, y1 = cuts[i], cuts[i + 1]
        c, h = C.surface(z - a + 8, y1 - y0 + 2, int(r.integers(0, 3)), r.uniform(0.12, 0.78), r.uniform(0.84, 1.08), int(r.integers(9, 19)))
        g0, g1 = r.uniform(0.5, 1.5), r.uniform(0.4, 1.3)
        lean = r.normal(0, 0.9)
        e0 = y0 + g0 + lean * (x / F - 0.5) + ragged(26, 1.3)
        e1 = y1 - g1 + lean * (x / F - 0.5) + ragged(26, 1.3)
        m = np.clip((y - e0) * K * 0.5 + 0.5, 0, 1) * np.clip((e1 - y) * K * 0.5 + 0.5, 0, 1)
        if broken == i:          # its end gone: a hole with splinters along the grain, the dark of the crate behind it
            tear = 52.0 * even(fbm(n, n, 150.0 * K, 6, r, 0.86, tall=0.012)) + 5.0 * even(fbm(n, n, 9 * K, 3, r))
            hole = np.clip((x - (z - 40.0 + tear - 12.0)) * K * 0.4 + 0.5, 0, 1) * np.clip((y - (y0 + 5.0 + ragged(8, 5.0))) * K * 0.4 + 0.5, 0, 1)
            fresh = np.clip(1.0 - (z - 40.0 + tear - 12.0 - x) / 9.0, 0, 1) * (x < z)
            c_ = np.zeros_like(C.c)
        px, py = int((a - 4) * K), int((y0 - 1) * K)
        full_c, full_h = np.zeros_like(C.c), np.zeros_like(C.h)
        hh, ww = min(h.shape[0], n - py), min(h.shape[1], n - px)
        full_c[py:py + hh, px:px + ww] = c[:hh, :ww]
        round_ = 1.2 * (np.exp(-np.maximum(y - e0, 0) / 1.1) + np.exp(-np.maximum(e1 - y, 0) / 1.1))       # its edges worn round
        full_h[py:py + hh, px:px + ww] = h[:hh, :ww]
        full_c *= (1.0 - 0.30 * np.exp(-np.maximum(e1 - y, 0) / 2.2) - 0.10 * np.exp(-np.maximum(y - e0, 0) / 1.4))[..., None]
        if broken == i:
            f = (0.55 * fresh * (0.5 + 0.5 * even(fbm(n, n, 60 * K, 3, r, tall=0.02))))[..., None]
            full_c = full_c * (1 - f) + RAW * f
            m = m * (1 - hole)
        C.put(m, full_c, -9.0 + full_h - round_ + r.normal(0, 0.6))
    # ---- the brace, from the top left to the bottom right, its grain along it
    s = np.sqrt(0.5)
    d = (y - x) * s                       # across it (down to the left)
    t = (x + y) * s                       # along it
    L = F / s
    c, h = C.surface(L, 26, 2, r.uniform(0.25, 0.70), r.uniform(0.82, 0.96), 16)
    mx, my = (t * K).astype(np.float32), ((d + 13.0) * K).astype(np.float32)
    c = cv2.remap(c.astype(np.float32), mx, my, cv2.INTER_LINEAR, borderMode=cv2.BORDER_REFLECT)
    h = cv2.remap(h.astype(np.float32), mx, my, cv2.INTER_LINEAR, borderMode=cv2.BORDER_REFLECT)
    w0 = 11.0 + ragged(30, 1.1)
    m = np.clip((w0 - np.abs(d)) * K * 0.5 + 0.5, 0, 1)
    C.dim(1.0 - 0.52 * np.exp(-np.maximum(d - w0, 0) / 3.6) * (d > 0) - 0.30 * np.exp(-np.maximum(-d - w0, 0) / 2.2) * (d < 0))        # its shadow on the boards
    C.put(m, c * (1.0 - 0.26 * np.exp(-np.maximum(w0 - np.abs(d), 0) / 1.3))[..., None], -4.0 + h - 1.4 * np.exp(-np.maximum(w0 - np.abs(d), 0) / 1.0))
    # ---- the frame: two uprights from top to bottom, two rails between them, throwing their shadow on what is behind
    ins = 1.0 - np.exp(-np.maximum(y - a, 0) / 6.0) * 0.62
    ins *= 1.0 - np.exp(-np.maximum(x - a, 0) / 3.0) * 0.40
    ins *= 1.0 - np.exp(-np.maximum(z - x, 0) / 3.0) * 0.40
    ins *= 1.0 - np.exp(-np.maximum(z - y, 0) / 2.4) * 0.34
    C.dim(ins)
    for side in range(4):
        up = side >= 2
        ln = F if up else z - a + 2
        c, h = C.surface(ln, FRAME + 2, int(r.integers(0, 3)), r.uniform(0.20, 0.75), r.uniform(0.80, 0.98), 13, 0.75)
        if up:
            c, h = np.transpose(c, (1, 0, 2)), h.T
        x0, y0 = (0.0 if side == 2 else z - 1.0, 0.0) if up else (a - 1.0, 0.0 if side == 0 else z - 1.0)
        px, py = int(x0 * K), int(y0 * K)
        full_c, full_h = np.zeros_like(C.c), np.zeros_like(C.h)
        hh, ww = min(h.shape[0], n - py), min(h.shape[1], n - px)
        full_c[py:py + hh, px:px + ww] = c[:hh, :ww]
        full_h[py:py + hh, px:px + ww] = h[:hh, :ww]
        j = ragged(24, 1.0)
        if up:
            m = np.clip((a + j - x) * K * 0.5 + 0.5, 0, 1) if side == 2 else np.clip((x - z - j) * K * 0.5 + 0.5, 0, 1)
            e = np.abs((a + j - x) if side == 2 else (x - z - j))
        else:
            m = np.clip((a + j - y) * K * 0.5 + 0.5, 0, 1) if side == 0 else np.clip((y - z - j) * K * 0.5 + 0.5, 0, 1)
            m = m * np.clip((x - a - 0.4) * K * 0.5 + 0.5, 0, 1) * np.clip((z - 0.4 - x) * K * 0.5 + 0.5, 0, 1)      # (the joint with the uprights: a dark line)
            e = np.minimum(np.abs((a + j - y) if side == 0 else (y - z - j)), np.minimum(np.abs(x - a), np.abs(x - z)))
        if up:
            gap = np.exp(-(np.minimum(np.abs(x - a), np.abs(x - z)) / 0.7) ** 2) * ((y < a) | (y > z))
            C.lay(GAP, 0.75 * gap)
        C.put(m, full_c * (1.0 - 0.26 * np.exp(-e / 1.2))[..., None], full_h - 1.6 * np.exp(-e / 1.1))
    # ---- the outside edges: worn round and pale, chips gone from them, the most at the corners
    e = np.minimum(np.minimum(x, F - x), np.minimum(y, F - y))
    corner = np.exp(-(np.minimum(x, F - x) + np.minimum(y, F - y)) / 16.0)
    chip = even(fbm(n, n, 13 * K, 5, r, 0.66))
    bite = sm(0.0, 0.05, (chip - 0.66) + 0.55 * corner - e / 9.5)
    C.lay(RAW * 0.80, 0.55 * bite * (0.5 + 0.5 * even(fbm(n, n, 4 * K, 3, r))))
    C.dim(1.0 - 0.45 * bump_at(chip - 0.66 + 0.55 * corner - e / 9.5, 0.0, 0.016) * (e < 12))
    C.lay(GREY[1] * 0.94, 0.34 * np.exp(-e / 1.6) * (0.4 + 0.6 * chip))
    C.h -= 3.2 * np.exp(-e / 1.5) + 3.0 * bite
    # ---- the arrows, what is left of them
    arrows = [[(cx, 38.0), (cx - 4.6, 44.4), (cx - 3.4, 45.5), (cx - 0.9, 42.2), (cx - 0.9, 52.0), (cx + 0.9, 52.0), (cx + 0.9, 42.2), (cx + 3.4, 45.5), (cx + 4.6, 44.4)] for cx in (207.0, 225.0)]
    C.lay(hx("241e19"), 0.62 * shape(int(F), int(F), K, arrows) * flaked(n, n, K * 0.45, r, 0.18, 0.80))
    # ---- weather: blotches where water stood in the wood, streaks from under the top rail and from the brace
    wet = even(fbm(n, n, 74 * K, 6, r, 0.62))
    C.dim(1.0 - 0.24 * sm(0.60, 0.80, wet) - 0.14 * bump_at(wet, 0.60, 0.010))
    col = even(np.tile(fbm(1, n, 14 * K, 5, r, 0.8), (n, 1)))[0]
    st = np.exp(-np.maximum(y - a, 0) / (18.0 + 90.0 * even(np.tile(fbm(1, n, 22 * K, 3, r), (n, 1))))) * sm(0.52, 0.96, col)[None, :]
    C.lay(SOOT * 0.9, 0.34 * st * (y > a - 1.0) * (0.35 + 0.65 * even(fbm(n, n, 30 * K, 4, r))))
    # ---- the nails, two in each corner and at the brace's ends, their rust gone into the wood and down it
    spots = [(cx, cy) for cy in (10.0, F - 10.0) for cx in (10.0, 32.0, F - 32.0, F - 10.0)] + [(31.0, 27.0), (27.0, 31.0), (F - 31.0, F - 27.0), (F - 27.0, F - 31.0)]
    start = np.zeros((n, n), np.float32)
    for cx, cy in spots:
        cx, cy = cx + r.normal(0, 0.8), cy + r.normal(0, 0.8)
        dd = np.hypot(x - cx, y - cy)
        C.lay(RUN * 0.86, 0.62 * np.exp(-(dd / r.uniform(3.0, 6.0)) ** 2) * (0.45 + 0.55 * chip))
        start = np.maximum(start, np.clip((2.4 - dd) * K * 0.5, 0, 1) * r.uniform(0.35, 1.0))
    run = run_down(start, np.full(n, r.uniform(9, 16) * K, np.float32) * (0.5 + 1.0 * even(np.tile(fbm(1, n, 5 * K, 2, r), (n, 1)))[0]), np.ones(n, np.float32))
    C.lay(RUN * 0.80, 0.55 * cv2.GaussianBlur(run, (0, 0), 0.35 * K, sigmaY=0.1))
    for cx, cy in spots:
        dd = np.hypot(x - cx, y - cy)
        m = np.clip((2.2 - dd) * K * 0.5 + 0.5, 0, 1)
        C.c *= (1.0 - 0.55 * np.clip((3.3 - dd) * 0.8, 0, 1) * (1 - m))[..., None]
        C.put(m, RUST[1] * (0.70 + 0.7 * even(fbm(n, n, 2.2 * K, 2, r)))[..., None] * (1.15 - 0.35 * dd / 2.2)[..., None], C.h * 0 + 0.8)
    # ---- knocks: dents that broke the grey skin, scratches over the grain
    for i in range(int(r.integers(5, 11))):
        cx, cy, w_, h_ = r.uniform(12, F - 12), r.uniform(12, F - 12), r.uniform(1.5, 6.0), r.uniform(1.0, 3.0)
        q = np.hypot((x - cx) / w_, (y - cy) / h_) + 0.9 * (chip - 0.5)
        C.lay(RAW * 0.72, 0.55 * (1 - sm(0.5, 1.0, q)))
        C.h -= 1.6 * (1 - sm(0.2, 1.0, q))
    sc = np.zeros((n, n), np.float32)
    for i in range(int(r.integers(8, 16))):
        cx, cy, ln, an = r.uniform(0, n), r.uniform(0, n), r.uniform(20, 90) * K, r.uniform(0, np.pi)
        cv2.line(sc, (int(cx * 8), int(cy * 8)), (int((cx + ln * np.cos(an)) * 8), int((cy + ln * np.sin(an)) * 8)), float(r.uniform(0.3, 0.9)), max(int(r.uniform(0.8, 2.6)), 1), cv2.LINE_AA, 3)
    C.lay(GREY[1] * 0.90, 0.38 * sc * sm(0.30, 0.60, even(fbm(n, n, 20 * K, 4, r))))
    C.c *= (0.93 + 0.14 * even(fbm(n, n, 1.1 * K, 2, r)))[..., None]
    return np.clip(C.c, 0, 1), C.h


def small(a, n):
    return cv2.resize(a, (n, n), interpolation=cv2.INTER_AREA)


def crate_job(i):
    c, h = crate_side([411, 422, 433, 444][i], [-1, 3, -1, -1][i])
    c = scr(small(lin(c).astype(np.float32), OUT))
    # its slopes: millimetres over the millimetres of a dot, at half the size
    m = OUT // 2
    h = small(cv2.GaussianBlur(h.astype(np.float32), (0, 0), 1.6), m)
    k = m / 1200.0
    dx, dy = np.gradient(h, axis=1) * k, np.gradient(h, axis=0) * k
    v = np.stack([-dx, dy, np.ones_like(h)], axis=-1)
    v /= np.linalg.norm(v, axis=-1, keepdims=True)
    v[..., 2] = 1.0
    return np.clip(np.round(c * 255.0), 0, 255).astype(np.uint8), np.clip(np.round((v * 0.5 + 0.5) * 255.0), 0, 255).astype(np.uint8)


def two_by_two(q):
    return np.vstack([np.hstack(q[:2]), np.hstack(q[2:])])


def main():
    out = sys.argv[1]
    with futures.ProcessPoolExecutor(4) as p:
        steel = p.submit(crane_worn, out)
        sides = list(p.map(crate_job, range(4)))
        steel.result()
    save(out, "crate_worn.webp", two_by_two([s[0] for s in sides]), LOSSY)
    save(out, "crate_worn_n.webp", two_by_two([s[1] for s in sides]), LOSSY)
    if len(sys.argv) > 2:
        Image.fromarray(two_by_two([s[0] for s in sides])).save(sys.argv[2], quality=92)


if __name__ == "__main__":
    main()
