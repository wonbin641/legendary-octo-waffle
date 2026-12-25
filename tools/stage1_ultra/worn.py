#!/usr/bin/env python3
"""The docks' containers grown old ((다음 버전), the owner's: "스테이지 1,1-1,1-2 모두 컨테이너 박스가 너무 새것같고
반짝거리고 채도가 너무 높아. 고쳐").

    python3 tools/stage1_ultra/worn.py godot/art/stage1 [preview.png]
    godot --headless --path godot --import

Paints the pictures a container is drawn with (YardUltra.container and its shader CONT_SHADER put them together). What
stands where is the owner's file's (stage1-map-ultra.html: the ribs' width, the rails and posts, the vents, the forklift
pockets, the owners' names, the codes, the door's lock rods and words); how it looks is years at sea and on a quay:

  cont_side_long, cont_side_short   the steel itself, one picture for all eight colours: how light the paint is at each
  cont_door, cont_roof              spot (the shader gives it its colour where alpha is high), and in their own colours
                                    (alpha low) the castings, lock rods, stickers and plates
  cont_*_n                          its shape as normal maps: ribs, rails, weld seams, the dents of being knocked about
  cont_name_<colour>_<long>         the owner's mark and the code of each batch, flaking off
  cont_wear_long, _short, _door     what the years left on it, two of each, one under the other: rust where the paint is
  cont_wear_roof                    gone, the brown it ran down, soot and rain streaks, mud, scrapes, patches painted
                                    over. Colour and cover; the shader lays it on each container differently
  cont_grain                        the fine grain of flaking paint, for standing close to it (Forward+ only)

Always the same pictures: every part draws from numbers of its own seed. Needs numpy, scipy, opencv and Pillow.
"""
import os
import sys
from concurrent import futures

import cv2
import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
FONTS = os.path.join(ROOT, "godot", "fonts")
HEAVY = os.path.join(FONTS, "blackhansans_BlackHanSans-Regular.ttf")
MONO = os.path.join(FONTS, "ibmplexmono_IBMPlexMono-SemiBold.ttf")
SANS = os.path.join(FONTS, "ibmplexsanskr_IBMPlexSansKR-Bold.ttf")

# the file's owners (its OWNER_BRAND: the mark's colour and the words under it), and each batch's code as the file painted
# it (its OWNERS[(colour * 3 + long) % 8] and serials in stage 1's order: the pictures of 1.82.0)
BRAND = {"YRD": ("f5b951", "YARD LINE"), "KJT": ("5cc8ff", "KAIJET"), "HWS": ("ff784f", "HAEWON"), "SLV": ("a8e06c", "SILVERSEA"),
         "PRC": ("ffd166", "PACIFIC"), "DGN": ("7ce8d8", "DONGAN"), "TRV": ("f28c8c", "TRANSVAL"), "BNK": ("d2b4ff", "BANKPORT")}
CODES = {(0, 1): "KJTU 608794 5", (1, 1): "PRCU 262859 1", (2, 1): "BNKU 890499 3", (3, 1): "HWSU 936499 9",
         (4, 1): "DGNU 234794 8", (5, 1): "YRDU 841314 5", (6, 1): "SLVU 372499 9", (7, 1): "TRVU 644859 8",
         (0, 0): "YRDU 382794 4", (1, 0): "SLVU 898859 3", (2, 0): "TRVU 556794 6", (3, 0): "KJTU 515314 8",
         (4, 0): "PRCU 680859 1", (5, 0): "BNKU 767314 3", (6, 0): "HWSU 054499 0", (7, 0): "DGNU 293314 7"}

H = 384              # the file's side is 384 high (2.59 m), 1536 or 768 long (12.19 or 6.06 m): every place below is in its dots
RIBS = {1536: 75, 768: 36}   # (the file's ribs are 20 wide; here a whole number of them, each the same both ways, so that
                             # what lies on them may be turned about)
PLAIN = 0.80         # how light the paint is where nothing happened to it, as a screen value (the shader: the paint's own colour)
OWN = 26             # the alpha of what has its own colour (not 0: what WebP and Godot make of the colour under an alpha of 0 is theirs)


def hx(s):
    return np.array([int(s[i:i + 2], 16) for i in (0, 2, 4)], np.float32) / 255.0


def lin(c):
    c = np.asarray(c, np.float32)
    return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)


def scr(c):
    c = np.clip(np.asarray(c, np.float32), 0.0, None)
    return np.where(c <= 0.0031308, c * 12.92, 1.055 * c ** (1 / 2.4) - 0.055)


def sm(a, b, x):
    t = np.clip((x - a) / (b - a), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def bump_at(x, c, w):
    return np.exp(-((x - c) / w) ** 2)


# ---------------- noise ----------------
def cells(h, w, cy, cx, r):
    """smooth noise, cy by cx cells over the picture"""
    ny, nx = max(int(np.ceil(cy)), 1), max(int(np.ceil(cx)), 1)
    g = r.random((ny + 4, nx + 4)).astype(np.float32)
    x = (np.arange(w, dtype=np.float32) + 0.5) / w * cx + 1.0
    y = (np.arange(h, dtype=np.float32) + 0.5) / h * cy + 1.0
    return cv2.remap(g, np.tile(x, (h, 1)), np.tile(y[:, None], (1, w)), cv2.INTER_CUBIC, borderMode=cv2.BORDER_REFLECT)


def fbm(h, w, size, octaves, r, gain=0.55, tall=1.0):
    """noise of many sizes, the largest `size` dots across (and `tall` times that high)"""
    out = np.zeros((h, w), np.float32)
    a = 1.0
    for i in range(octaves):
        s = size / 2 ** i
        if s < 1.2:
            break
        out += a * (cells(h, w, h / (s * tall), w / s, r) - 0.5)
        a *= gain
    return out


def even(x):
    """the same picture with every value as common as every other, 0 to 1 (so that a threshold is a share of the picture)"""
    o = np.argsort(x, axis=None, kind="stable")
    r = np.empty(x.size, np.float32)
    r[o] = np.linspace(0.0, 1.0, x.size, dtype=np.float32)
    return r.reshape(x.shape)


def tiled(n, size, octaves, r, gain=0.55):
    """noise that goes on over its edges"""
    out = np.zeros((n, n), np.float32)
    a = 1.0
    for i in range(octaves):
        c = int(round(n / (size / 2 ** i)))
        if c > n // 2:
            break
        g = r.random((c, c)).astype(np.float32)
        g = np.pad(g, 2, mode="wrap")
        p = (np.arange(n, dtype=np.float32) + 0.5) / n * c + 1.5
        out += a * (cv2.remap(g, np.tile(p, (n, 1)), np.tile(p[:, None], (1, n)), cv2.INTER_CUBIC) - 0.5)
        a *= gain
    return out


def run_down(src, length, strength):
    """what runs down from where it starts: each column its own length (dots) and strength"""
    keep = np.exp(-1.0 / np.maximum(length, 1.0)).astype(np.float32)
    acc = np.zeros(src.shape[1], np.float32)
    out = np.empty_like(src)
    s = src * strength
    for y in range(src.shape[0]):
        acc = np.maximum(acc * keep, s[y])
        out[y] = acc
    return out


# ---------------- layers of colour, one over the other ----------------
class Over:
    """colour and cover, each layer laid over those before it (in light, as the shader mixes them)"""

    def __init__(self, h, w):
        self.c = np.zeros((h, w, 3), np.float32)
        self.a = np.zeros((h, w), np.float32)

    def lay(self, colour, cover):
        cover = np.clip(cover, 0.0, 1.0).astype(np.float32)
        c = lin(colour)
        if c.ndim == 1:
            c = c[None, None, :]
        self.c = c * cover[..., None] + self.c * (1.0 - cover[..., None])
        self.a = cover + self.a * (1.0 - cover)

    def shade(self, k):
        """darker where the steel under it stands back (a share of its light)"""
        self.c = self.c * k[..., None]

    def straight(self):
        """its colour by itself: where there is next to no cover, the colour of what is round it (for the smaller pictures)"""
        c, a = self.c.copy(), self.a.copy()
        big_c, big_a = c, a
        for k in (3, 9, 27, 81):
            bc = cv2.GaussianBlur(big_c, (0, 0), k)
            ba = cv2.GaussianBlur(big_a, (0, 0), k)
            m = np.clip(1.0 - a / 0.08, 0.0, 1.0) * 1e-2
            c = c + bc * m[..., None]
            a = a + ba * m
        return scr(c / np.maximum(a, 1e-6)[..., None]), self.a


def two(a, b, k):
    """a colour between two, by the picture k"""
    return a[None, None, :] * (1.0 - k[..., None]) + b[None, None, :] * k[..., None]


# ---------------- the side's shape ----------------
def rib(w, x):
    """how far out the corrugated sheet stands at x (0 in a valley, 1 on a rib), and how near the edge of a rib x is"""
    p = (w - 44.0) / RIBS[w]
    d = np.abs(((x - 22.0) / p) % 1.0 - 0.5)       # 0 in the middle of a rib, 0.5 in the middle of a valley
    return 1.0 - sm(0.19, 0.345, d), bump_at(d, 0.20, 0.035)


def side_grid(w, k):
    """the places of the dots of a picture k times the file's"""
    x = (np.arange(int(w * k), dtype=np.float32) + 0.5) / k
    y = (np.arange(int(H * k), dtype=np.float32) + 0.5) / k
    return np.meshgrid(x, y)


def boxed(x, y, x0, y0, x1, y1, soft=0.6):
    """1 inside a box, 0 outside, its edges soft"""
    return np.clip((x - x0) / soft + 0.5, 0, 1) * np.clip((x1 - x) / soft + 0.5, 0, 1) * np.clip((y - y0) / soft + 0.5, 0, 1) * np.clip((y1 - y) / soft + 0.5, 0, 1)


def side_dents(w, seed):
    """the knocks a side has had: [x, y, how wide, how high, how deep (of a rib's depth)]"""
    r = np.random.default_rng(seed)
    out = []
    for i in range(7 if w > 1000 else 4):
        out.append([r.uniform(70, w - 70), r.uniform(120, 330), r.uniform(26, 90), r.uniform(18, 60), r.uniform(0.16, 0.42)])
    return out


def side_height(w, k, seed):
    """a side's height, 0 to 1 as in the file (ribs 0.21 to 0.88, the frame 0.95), dented"""
    x, y = side_grid(w, k)
    r = np.random.default_rng(seed)
    up, _ = rib(w, x)
    frame = 1.0 - boxed(x, y, 22, 22, w - 22, H - 26, 1.2)
    h = 0.21 + 0.67 * up
    # the sheets it is welded together from, every 7th or 8th valley: a bead of weld down it
    p = (w - 44.0) / RIBS[w]
    for i in range(1, int(RIBS[w] / 7.5)):
        cx = 22.0 + p * round(i * 7.5)
        h += 0.10 * bump_at(x, cx, 1.3)
    # knocked in here and there: pushed back, the ribs flattened with it
    for cx, cy, rx, ry, deep in side_dents(w, seed):
        d = np.sqrt(((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2)
        k_ = 1.0 - sm(0.0, 1.0, d)
        h = h - deep * k_ * (0.45 + 0.55 * up)
    h += 0.035 * (even(fbm(*x.shape, 90 * k, 3, r)) - 0.5) * up    # (never quite flat)
    h = h * (1.0 - frame) + (0.95 + 0.012 * (even(fbm(*x.shape, 40 * k, 3, r)) - 0.5)) * frame
    for cx in (w * 0.36, w * 0.64):     # the forklift pockets
        h = h * (1 - boxed(x, y, cx - 27, H - 19, cx + 27, H - 5)) + 0.25 * boxed(x, y, cx - 27, H - 19, cx + 27, H - 5)
    for vx in (48.0, w - 76.0):         # the vents
        b = boxed(x, y, vx, 34, vx + 28, 72)
        slats = 0.72 - 0.30 * (boxed((y - 40) % 6.0, y * 0 + 1, -0.1, 0, 3.0, 2, 0.8) * boxed(x, y, vx + 4, 38, vx + 24, 68))
        h = h * (1 - b) + slats * b
    return h.astype(np.float32)


def normals(h, s):
    """a normal map of a height (0 to 1), s: the bump's scale per dot (YardUltra.normal's: the file's bumpScale over a dot's
    metres). Red along the picture, green up it"""
    dx = np.gradient(h, axis=1) * s
    dy = np.gradient(h, axis=0) * s
    n = np.stack([-dx, dy, np.ones_like(h)], axis=-1)
    n /= np.linalg.norm(n, axis=-1, keepdims=True)
    n[..., 2] = 1.0       # (Godot works the third out from the other two: left the same everywhere it weighs nothing)
    return np.clip(np.round((n * 0.5 + 0.5) * 255.0), 0, 255).astype(np.uint8)


# ---------------- words ----------------
def words(w, h, k, draws):
    """how far the words cover each dot: draws [(text, x, baseline, anchor, font, size)] in the file's dots, k dots to one"""
    q = 3
    im = Image.new("L", (int(w * k * q), int(h * k * q)), 0)
    d = ImageDraw.Draw(im)
    for t, x, y, a, f, s in draws:
        d.text((x * k * q, y * k * q), t, fill=255, font=ImageFont.truetype(f, s * k * q), anchor=a)
    return np.asarray(im.resize((int(w * k), int(h * k)), Image.BOX), np.float32) / 255.0


def shape(w, h, k, polys):
    """polygons, as words()"""
    q = 3
    im = Image.new("L", (int(w * k * q), int(h * k * q)), 0)
    d = ImageDraw.Draw(im)
    for p in polys:
        d.polygon([(x * k * q, y * k * q) for x, y in p], fill=255)
    return np.asarray(im.resize((int(w * k), int(h * k)), Image.BOX), np.float32) / 255.0


def flaked(h, w, k, r, least, most):
    """where paint or a sticker is still on: gone in flakes, from `least` to `most` of it, more in some places than others"""
    n = even(fbm(h, w, 15 * k, 5, r, 0.62))
    t = least + (most - least) * even(fbm(h, w, 130 * k, 3, r)) ** 2.0
    return sm(t - 0.03, t + 0.035, n)


# ---------------- a side ----------------
def side_steel(w, k, seed):
    """one side of a container: how light its paint is (screen value; PLAIN is its own colour), and what is not paint"""
    r = np.random.default_rng(seed)
    x, y = side_grid(w, k)
    h_, w_ = x.shape
    up, edge = rib(w, x)
    held = even(fbm(h_, w_, 120 * k, 5, r)); rubbed = even(fbm(h_, w_, 46 * k, 4, r))
    v = 0.81 - (0.13 + 0.15 * held) * (1 - up) + 0.09 * edge * sm(0.35, 0.95, rubbed)      # valleys hold the dirt of years, the ribs' edges are rubbed light
    v *= 1.0 + 0.05 * (0.5 - y / H)                   # (bleached a little more towards the top)
    p = (w - 44.0) / RIBS[w]
    sheet = np.floor((x - 22.0) / (p * 7.5))
    tone = r.uniform(-0.028, 0.028, 32)
    v += tone[np.clip(sheet.astype(int) + 4, 0, 31)]   # each sheet of steel its own shade
    v += 0.10 * (even(fbm(h_, w_, 260 * k, 5, r)) - 0.5) + 0.05 * (even(fbm(h_, w_, 9 * k, 3, r, tall=9.0)) - 0.5)
    v += 0.030 * (even(fbm(h_, w_, 5 * k, 2, r)) - 0.5)
    for i in range(1, int(RIBS[w] / 7.5)):
        v -= 0.09 * bump_at(x, 22.0 + p * round(i * 7.5), 1.4)
    c = np.repeat(v[..., None], 3, axis=-1) * np.array([1.004, 1.0, 0.992], np.float32)
    own = np.zeros_like(v)

    def put(colour, m):
        nonlocal c, own
        c = c * (1 - m[..., None]) + np.asarray(colour, np.float32) * m[..., None]
        own = np.maximum(own * (1 - m), m)

    # the frame: rails along the top and the bottom, a post at each end; darker, its edges worn
    inner = boxed(x, y, 20, 20, w - 20, H - 24, 0.8)
    f = 0.545 + 0.07 * (even(fbm(h_, w_, 70 * k, 5, r)) - 0.5) + 0.05 * (bump_at(y, 19, 1.4) + bump_at(y, H - 23.4, 1.2)) * (even(fbm(h_, w_, 24 * k, 3, r)) > 0.35)
    f -= 0.10 * (bump_at(y, 21.6, 1.1) + bump_at(y, H - 25.6, 1.1) + bump_at(x, 21.4, 1.1) + bump_at(x, w - 21.4, 1.1))
    c = c * inner[..., None] + f[..., None] * (1 - inner[..., None])
    # the vents under the top rail
    for vx in (48.0, w - 76.0):
        b = boxed(x, y, vx, 34, vx + 28, 72)
        c = c * (1 - b[..., None]) + 0.60 * b[..., None]
        put(hx("17161a"), 0.80 * boxed((y - 40) % 6.0, y * 0 + 1, -0.1, 0, 3.0, 2, 0.6) * boxed(x, y, vx + 4, 39, vx + 24, 69))
    # cast corners: bare steel gone brown, a hole in each for the crane's lock
    n1 = even(fbm(h_, w_, 12 * k, 4, r))
    cast = two(hx("2c2623"), hx("4c3a30"), n1)
    for cx, cy in ((0, 0), (w - 26, 0), (0, H - 26), (w - 26, H - 26)):
        m = boxed(x, y, cx - 2, cy - 2, cx + 26, cy + 26, 0.8)
        put(cast, m)
        put(hx("0d0c0c"), 1.0 - sm(4.4, 5.6, np.hypot(x - cx - 13, y - cy - 13)))
    # the forklift's pockets, what is left of the paint round them
    for cx in (w * 0.36, w * 0.64):
        ring = boxed(x, y, cx - 30, H - 22, cx + 30, H - 2) - boxed(x, y, cx - 27, H - 19, cx + 27, H - 5)
        put(hx("5f5744"), 0.75 * np.clip(ring, 0, 1) * (n1 > 0.52))
        put(hx("131212"), boxed(x, y, cx - 27, H - 19, cx + 27, H - 5))
    # stickers and plates: the height, the stripes at the bottom corners, the safety plate
    on = flaked(h_, w_, k, r, 0.08, 0.42)
    b = boxed(x, y, w - 102, 130, w - 46, 160)
    put(two(hx("645b45"), hx("776d52"), n1), 0.92 * b * on)
    put(hx("262523"), 0.85 * words(w, H, k, [("2.9m", w - 74, 150, "ms", MONO, 14)]) * on)
    for sx in (34.0, w - 98.0):
        put(two(hx("5c533e"), hx("6f654b"), n1), 0.85 * boxed(x, y, sx, H - 42, sx + 64, H - 30) * on)
        put(hx("2a2929"), 0.85 * shape(w, H, k, [[(sx + q, H - 42), (sx + q + 8, H - 42), (sx + q + 3, H - 30), (sx + q - 5, H - 30)] for q in range(0, 64, 16)]) * on)
    bx = (w - 134, H - 86, w - 48, H - 50)
    put(two(hx("33342f"), hx("46453f"), n1), 0.94 * boxed(x, y, *bx))
    ring = boxed(x, y, *bx) - boxed(x, y, bx[0] + 2, bx[1] + 2, bx[2] - 2, bx[3] - 2)
    put(hx("5f5d56"), 0.65 * np.clip(ring, 0, 1))
    put(hx("716e67"), 0.75 * words(w, H, k, [("CSC SAFE", w - 91, H - 64, "ms", MONO, 11)]) * flaked(h_, w_, k, r, 0.05, 0.3))
    return c, own


def side_name(ci, long, k, seed):
    """a batch's own words: [left: the owner's mark, key and line; right: the code and the size]. 341.33 by 128 of the file's
    dots each, side by side (YardUltra.CONT_SHADER's `names` knows where they go). Colour and cover"""
    r = np.random.default_rng(seed)
    code = CODES[(ci, long)]
    key = code[:3]
    accent, line = BRAND[key]
    a = hx(accent)
    grey = float(np.dot(a, [0.30, 0.59, 0.11]))
    a = (a * 0.40 + grey * 0.60) * 0.66             # the colour the sun has left of it
    bw, bh = 1024 // 2, 192
    out = np.zeros((bh, bw * 2, 4), np.float32)
    white = hx("9e998e")
    for half in (0, 1):
        O = Over(bh, bw)
        O.lay(white, np.zeros((bh, bw)))
        on = flaked(bh, bw, k, r, 0.02, 0.27) * (0.74 + 0.26 * even(fbm(bh, bw, 60 * k, 4, r)))
        if half == 0:       # (its corner at 26, 104)
            ox, oy = 26.0, 104.0
            lx, ly = 52 - ox, 136 - oy
            O.lay(a, 0.86 * on * shape(bw / k, bh / k, k, [[(lx, ly), (lx + 44, ly), (lx + 30, ly + 42), (lx - 14, ly + 42)]]))
            O.lay(hx("24262a"), 0.80 * on * shape(bw / k, bh / k, k, [[(lx + 10, ly + 10), (lx + 30, ly + 10), (lx + 22, ly + 32), (lx + 2, ly + 32)]]))
            O.lay(white, 0.84 * on * words(bw / k, bh / k, k, [(key, lx + 64, ly + 52, "ls", HEAVY, 94)]))
            O.lay(a, 0.80 * on * words(bw / k, bh / k, k, [(line, lx + 66, ly + 82, "ls", MONO, 22)]))
        else:               # (its corner at the side's length less 374, 34)
            wx = 374.0 - 42.0
            O.lay(white, 0.84 * on * words(bw / k, bh / k, k, [(code, wx, 78 - 34, "rs", MONO, 42)]))
            O.lay(white, 0.76 * on * words(bw / k, bh / k, k, [("42G1" if long else "22G1", wx, 118 - 34, "rs", MONO, 30)]))
        c, al = O.straight()
        out[:, half * bw:(half + 1) * bw, :3] = c
        out[:, half * bw:(half + 1) * bw, 3] = steps(al, 12.0)
    return out


# ---------------- what the years left ----------------
RUST = [hx("33281f"), hx("4a3a2e"), hx("5b4a3c")]   # deep, plain, thin (the edges)
RUN = hx("55412f")
SOOT = hx("201f1d")
MUD = hx("383129")
CHALK = hx("74716c")
PRIMER = hx("504e4b")


def rust_on(O, field, fine, k):
    """rust where `field` is over 0 (how deep: 0 to 0.3), its edge torn by the fine noise: thin and light at the rim, dark in
    the middle, and a stain in the paint round it"""
    f = field + 0.16 * (fine - 0.5)
    m = sm(0.0, 0.045, f)
    stain = 0.5 * cv2.GaussianBlur(m, (0, 0), 2.2 * k) + 0.5 * cv2.GaussianBlur(m, (0, 0), 7.0 * k, sigmaY=11.0 * k)
    O.lay(RUN, 0.50 * np.clip(stain * 1.4, 0, 1) * (0.45 + 0.55 * fine))
    deep = sm(0.03, 0.26, f + 0.10 * (fine - 0.5))
    c = two(RUST[2], RUST[1], sm(0.0, 0.35, deep))
    c = c * (1 - sm(0.35, 1.0, deep)[..., None]) + RUST[0] * sm(0.35, 1.0, deep)[..., None]
    c = c * (0.74 + 0.52 * fine[..., None])
    O.lay(np.clip(c, 0, 1), m * (0.78 + 0.18 * sm(0.0, 0.4, deep)))
    return m


def scrapes(h, w, k, r, n, y0, y1, on):
    """long scratches: [where the paint is scraped light, where it has rusted since]; on: only where something sticks out"""
    a = np.zeros((h, w), np.float32)
    b = np.zeros((h, w), np.float32)
    for i in range(n):
        x = r.uniform(0.02, 0.92) * w
        y = r.uniform(y0, y1) * k
        ln = r.uniform(40, 330) * k
        sl = r.uniform(-0.05, 0.05)
        t = a if r.random() < 0.55 else b
        for q in range(int(r.integers(1, 6))):
            o = r.normal(0, 2.6) * k
            s = r.uniform(0.0, 0.35) * ln
            e = ln * r.uniform(0.6, 1.0)
            cv2.line(t, (int((x + s) * 8), int((y + o + sl * s) * 8)), (int((x + e) * 8), int((y + o + sl * e) * 8)), float(r.uniform(0.45, 1.0)), max(int(round(r.uniform(0.6, 2.2) * k)), 1), cv2.LINE_AA, 3)
    gone = even(fbm(h, w, 30 * k, 4, r))
    m = on * sm(0.16, 0.42, gone)
    return np.clip(a, 0, 1) * m, np.clip(b, 0, 1) * m


def side_wear(w, k, seed, much):
    """what the years left on a side: rust along the rails, the posts, the bottom and at every knock, with what ran down from
    it; streaks of soot and rain from the top rail; mud thrown up at the bottom; bleached patches; scrapes on the ribs"""
    r = np.random.default_rng(seed)
    x, y = side_grid(w, k)
    h_, w_ = x.shape
    up, edge = rib(w, x)
    O = Over(h_, w_)
    inner = boxed(x, y, 22, 22, w - 22, H - 26, 1.0)
    big = even(fbm(h_, w_, 150 * k, 6, r, 0.60))
    fine = even(fbm(h_, w_, 11 * k, 4, r, 0.66))
    col = even(np.tile(fbm(1, w_, 26 * k, 5, r, 0.8), (h_, 1)))[0]
    # bleached: chalky where sun and rain had it longest
    O.lay(CHALK, 0.26 * sm(0.50, 0.95, even(fbm(h_, w_, 210 * k, 5, r))) * (1.0 - 0.55 * y / H) * (0.45 + 0.55 * up) * (0.7 + 0.3 * fine) * inner)
    # a mark painted over with whatever was at hand (never where the words are, either way about)
    for i in range(1 if w > 1000 else 0):
        pw, ph = r.uniform(120, 230), r.uniform(56, 96)
        px, py = r.uniform(430, w - 430 - pw), r.uniform(60, 250)
        roll = even(fbm(h_, w_, 34 * k, 3, r, tall=0.35))
        m = boxed(x + 9.0 * (roll - 0.5), y + 7.0 * (roll - 0.5), px, py, px + pw, py + ph, 2.0)
        O.lay(PRIMER * r.uniform(0.80, 1.0), 0.62 * m * (0.70 + 0.30 * roll))
    # soot and rain from under the top rail, narrow and long, thicker in the valleys
    st = sm(0.36, 0.92, col) * (0.35 + 0.65 * even(cells(1, w_, 1, w_ / (2.2 * k), r))[0])
    ln = (40 + 230 * even(np.tile(fbm(1, w_, 40 * k, 4, r), (h_, 1)))[0]) * k
    src = np.zeros_like(x)
    src[int(21 * k):int(25 * k)] = 1.0
    g = run_down(src, ln, st)
    g = cv2.GaussianBlur(g, (0, 0), 0.8 * k, sigmaY=0.1)
    O.lay(SOOT, 0.66 * g * (0.55 + 0.45 * (1 - up)) * (0.65 + 0.35 * fine) * inner)
    # mud and spray at the bottom
    m = sm(210, 384, y + 90 * (big - 0.5)) ** 1.5
    O.lay(MUD, 0.52 * m * (0.6 + 0.4 * fine) * (1.0 - 0.35 * up * inner))
    # scrapes along the ribs
    lit, old = scrapes(h_, w_, k, r, int((13 if w > 1000 else 7) * (0.7 + 0.6 * much)), 70, 340, np.maximum(sm(0.55, 0.95, up) * inner, 0.8 * (1 - inner)))
    O.lay(CHALK, 0.62 * lit)
    # where rust begins: the frame, the welds, the bottom, the knocks, the odd chip anywhere
    b = np.full_like(x, -0.985 + 0.10 * much)
    b += (0.14 + 0.12 * much) * sm(235, 356, y) + 0.27 * bump_at(y, H - 27, 5.0) + 0.09 * (1 - inner) * (y > H / 2) + 0.25 * bump_at(y, 22, 3.0) + 0.09 * (1 - inner)
    b += 0.20 * (bump_at(x, 23, 4.0) + bump_at(x, w - 23, 4.0)) * sm(60, 330, y)
    for vx in (62.0, w - 62.0):
        b += 0.24 * bump_at(x, vx, 17) * bump_at(y, 73, 7)
    for cx in (w * 0.36, w * 0.64):
        b += 0.20 * bump_at(x, cx, 34) * (y > H - 30)
    b += 0.05 * edge * inner
    for i in range(int((9 if w > 1000 else 5) * (0.6 + 0.8 * much))):     # knocks
        cx, cy = r.uniform(40, w - 40), r.uniform(70, 330)
        b += r.uniform(0.18, 0.44) * bump_at(x, cx, r.uniform(9, 46)) * bump_at(y, cy, r.uniform(6, 26)) * (0.55 + 0.45 * up)
    spots = even(fbm(h_, w_, 7 * k, 3, r, 0.7))
    field = 0.80 * big + 0.20 * fine + b
    field = np.maximum(field, 5.0 * (spots - (0.993 - 0.006 * much)) + 0.06 - 0.5 * (1.0 - sm(0.45, 0.80, big)))      # a scatter of small chips
    field = np.where(old > 0.05, np.maximum(field, 0.26 * old - 0.02), field)
    # what ran down from it first (under it), narrow, each column its own way
    start = sm(0.0, 0.10, field)
    amt = sm(0.22, 0.90, even(np.tile(fbm(1, w_, 9 * k, 4, r, 0.9), (h_, 1)))[0])
    ln = (18 + 190 * even(np.tile(fbm(1, w_, 20 * k, 4, r), (h_, 1)))[0] ** 1.7) * k
    g = run_down(start, ln, amt)
    g = cv2.GaussianBlur(g, (0, 0), 0.7 * k, sigmaY=0.1)
    O.lay(RUN, 0.86 * g * (0.66 + 0.34 * (1 - up)) * (0.7 + 0.3 * fine))
    rust_on(O, field, fine, k)
    O.shade(1.0 - inner * (0.38 * (1 - up)) * (0.65 + 0.35 * even(fbm(h_, w_, 80 * k, 4, r))))
    return O


# ---------------- the doors ----------------
RODS = (76, 184, 328, 436)
CLAMPS = (96, 200, 312, 416)
HINGES = (82, 196, 316, 430)


def door_grid(k):
    p = (np.arange(int(512 * k), dtype=np.float32) + 0.5) / k
    return np.meshgrid(p, p)


def door_height(k, seed):
    """the doors' shape: a frame, two leaves set back in it, four round lock rods with their clamps and handles, hinges"""
    x, y = door_grid(k)
    r = np.random.default_rng(seed)
    h = np.full_like(x, 0.42) + 0.05 * (even(fbm(*x.shape, 120 * k, 3, r)) - 0.5)
    for cx, cy, rx, ry, deep in [(130, 340, 60, 46, 0.20), (392, 392, 44, 60, 0.16), (250, 120, 40, 30, 0.10)]:
        h -= deep * (1.0 - sm(0.0, 1.0, np.hypot((x - cx) / rx, (y - cy) / ry)))
    for px in (32.0, 268.0):       # a fold round each leaf
        e = np.minimum(np.minimum(x - px, px + 212 - x), np.minimum(y - 28, 484 - y))
        h += 0.10 * bump_at(e, 3.0, 2.4)
    h = np.where((x < 24) | (x > 488) | (y < 24) | (y > 488), 0.92, h)
    h = np.where((np.abs(x - 256) < 7) & (y > 24) & (y < 488), 0.20, h)
    for hy in HINGES:
        for hx0 in (14, 472):
            h = np.maximum(h, 0.96 * boxed(x, y, hx0, hy - 8, hx0 + 26, hy + 8, 2.0))
    for rx in RODS:
        rod = np.sqrt(np.clip(1.0 - ((x - rx) / 6.4) ** 2, 0, 1)) * (y > 26) * (y < 486)
        h = np.maximum(h, (0.44 + 0.46 * rod) * (rod > 0))
        for by in CLAMPS:
            h = np.maximum(h, 0.97 * boxed(x, y, rx - 12, by - 6, rx + 12, by + 6, 2.5))
        h = np.maximum(h, 1.02 * boxed(x, y, rx - 18, 344, rx + 18, 358, 3.0))
        h = np.maximum(h, 0.98 * boxed(x, y, rx - 10, 356, rx + 10, 362, 2.0))
    return cv2.GaussianBlur(h.astype(np.float32), (0, 0), 0.45 * k)


def door_steel(k, seed):
    r = np.random.default_rng(seed)
    x, y = door_grid(k)
    n = x.shape[0]
    v = 0.765 + 0.10 * (even(fbm(n, n, 200 * k, 5, r)) - 0.5) + 0.05 * (even(fbm(n, n, 9 * k, 3, r, tall=9.0)) - 0.5) + 0.03 * (even(fbm(n, n, 5 * k, 2, r)) - 0.5)
    v += 0.03 * (0.5 - y / 512)
    for px in (32.0, 268.0):
        e = np.minimum(np.minimum(x - px, px + 212 - x), np.minimum(y - 28, 484 - y))
        v -= 0.17 * bump_at(e, 1.0, 1.8) - 0.05 * bump_at(e, 5.0, 1.6)
    c = np.repeat(v[..., None], 3, axis=-1) * np.array([1.004, 1.0, 0.992], np.float32)
    own = np.zeros_like(v)

    def put(colour, m):
        nonlocal c, own
        c = c * (1 - m[..., None]) + np.asarray(colour, np.float32) * m[..., None]
        own = np.maximum(own * (1 - m), m)

    n1 = even(fbm(n, n, 12 * k, 4, r))
    frame = 1.0 - boxed(x, y, 24, 24, 488, 488, 0.8)
    f = 0.545 + 0.08 * (even(fbm(n, n, 60 * k, 5, r)) - 0.5)
    c = c * (1 - frame[..., None]) + f[..., None] * frame[..., None]
    v2 = 0.12 * (bump_at(x, 25, 1.5) + bump_at(x, 487, 1.5) + bump_at(y, 25, 1.5) + bump_at(y, 487, 1.5))
    c -= v2[..., None] * (own < 0.5)[..., None]
    for cx, cy in ((0, 0), (484, 0), (0, 484), (484, 484)):
        put(two(hx("2c2623"), hx("4c3a30"), n1), boxed(x, y, cx - 2, cy - 2, cx + 28, cy + 28, 0.8))
        put(hx("0d0c0c"), 1.0 - sm(5.0, 6.2, np.hypot(x - cx - 14, y - cy - 14)))
    gasket = boxed(x, y, 249, 24, 263, 488)
    put(two(hx("1b1a1a"), hx("33302d"), n1), gasket)
    # the words on the right leaf, and the height sticker (under the rods, which came first: the painter went round them)
    on = flaked(n, n, k, r, 0.08, 0.40)
    t = words(512, 512, k, [("MAX.GROSS 32,500 KG", 274, 128, "ls", MONO, 16), ("TARE       3,820 KG", 274, 154, "ls", MONO, 16), ("NET       28,680 KG", 274, 180, "ls", MONO, 16), ("CU.CAP      76.4 M3", 274, 206, "ls", MONO, 16)])
    put(hx("8b877c"), 0.80 * t * on)
    put(two(hx("645b45"), hx("776d52"), n1), 0.90 * boxed(x, y, 274, 232, 392, 254) * on)
    put(hx("262523"), 0.85 * words(512, 512, k, [("CAUTION 9'6\"", 282, 248, "ls", SANS, 13)]) * on)
    # hinges, rods, clamps, handles: galvanised once, dull now, brown at every joint
    for hy in HINGES:
        for hx0 in (14, 472):
            put(two(hx("3a3735"), hx("554d46"), n1), boxed(x, y, hx0, hy - 8, hx0 + 26, hy + 8, 0.8))
            put(hx("2a2422"), 0.7 * boxed(x, y, hx0, hy - 1, hx0 + 26, hy + 1, 0.8))
    zinc = even(fbm(n, n, 26 * k, 5, r))
    for rx in RODS:
        d = (x - rx) / 7.0
        sh = 0.60 + 0.40 * np.clip(1.0 - (d + 0.18) ** 2, 0, 1)
        cz = two(hx("4a4642"), hx("646260"), zinc) * sh[..., None]
        put(np.clip(cz, 0, 1), boxed(x, y, rx - 7, 26, rx + 7, 486, 0.8))
        for by in CLAMPS:
            put(two(hx("3b3634"), hx("565049"), n1), boxed(x, y, rx - 12, by - 6, rx + 12, by + 6, 0.8))
        put(two(hx("302d2c"), hx("4a4440"), n1), boxed(x, y, rx - 18, 344, rx + 18, 358, 0.8))
        put(two(hx("565149"), hx("6f6d68"), zinc), boxed(x, y, rx - 10, 356, rx + 10, 362, 0.8))
    return c, own


def door_wear(k, seed, much):
    """the doors' years: rust from the hinges, clamps and handles with what ran down from them, the bottom of the leaves and
    the frame; soot, mud, scratches"""
    r = np.random.default_rng(seed)
    x, y = door_grid(k)
    n = x.shape[0]
    O = Over(n, n)
    big = even(fbm(n, n, 130 * k, 6, r, 0.60))
    fine = even(fbm(n, n, 11 * k, 4, r, 0.66))
    inner = boxed(x, y, 24, 24, 488, 488, 1.0)
    rods = np.zeros_like(x)
    for rx in RODS:
        rods = np.maximum(rods, boxed(x, y, rx - 8, 20, rx + 8, 490))
    O.lay(CHALK, 0.24 * sm(0.52, 0.95, even(fbm(n, n, 170 * k, 5, r))) * (1 - 0.5 * y / 512) * inner * (1 - rods))
    col = even(np.tile(fbm(1, n, 22 * k, 5, r, 0.8), (n, 1)))[0]
    src = np.zeros_like(x)
    src[int(25 * k):int(29 * k)] = 1.0
    g = run_down(src, (50 + 260 * even(np.tile(fbm(1, n, 40 * k, 4, r), (n, 1)))[0]) * k, sm(0.5, 0.98, col) * (0.4 + 0.6 * r.random(n).astype(np.float32)))
    O.lay(SOOT, 0.52 * cv2.GaussianBlur(g, (0, 0), 0.8 * k, sigmaY=0.1) * (0.65 + 0.35 * fine) * inner)
    O.lay(MUD, 0.52 * sm(300, 512, y + 110 * (big - 0.5)) ** 1.5 * (0.6 + 0.4 * fine))
    lit, old = scrapes(n, n, k, r, int(8 + 6 * much), 60, 470, 1.0 - 0.8 * rods)
    O.lay(CHALK, 0.52 * lit)
    b = np.full_like(x, -0.985 + 0.10 * much)
    b += 0.26 * sm(330, 486, y) + 0.34 * bump_at(y, 485, 8) + 0.16 * (1 - inner) + 0.20 * (1 - inner) * (y > 300) + 0.16 * bump_at(y, 26, 4)
    b += 0.22 * (bump_at(x, 26, 5) + bump_at(x, 486, 5)) * sm(80, 420, y)
    for hy in HINGES:
        for cx in (30, 482):
            b += 0.30 * bump_at(x, cx, 13) * bump_at(y, hy + 7, 8)
    for rx in RODS:
        for by in CLAMPS:
            b += 0.30 * bump_at(x, rx, 12) * bump_at(y, by + 5, 6)
        b += 0.34 * bump_at(x, rx, 17) * bump_at(y, 359, 6)
        b += 0.10 * boxed(x, y, rx - 8, 26, rx + 8, 486)
    for i in range(int(3 + 4 * much)):
        b += r.uniform(0.18, 0.40) * bump_at(x, r.uniform(40, 470), r.uniform(8, 36)) * bump_at(y, r.uniform(90, 460), r.uniform(6, 24))
    spots = even(fbm(n, n, 7 * k, 3, r, 0.7))
    field = 0.80 * big + 0.20 * fine + b
    field = np.maximum(field, 5.0 * (spots - (0.994 - 0.006 * much)) + 0.06 - 0.5 * (1.0 - sm(0.45, 0.80, big)))
    field = np.where(old > 0.05, np.maximum(field, 0.24 * old - 0.02), field)
    start = sm(0.0, 0.10, field)
    amt = sm(0.28, 0.95, even(np.tile(fbm(1, n, 8 * k, 4, r, 0.9), (n, 1)))[0])
    ln = (18 + 190 * even(np.tile(fbm(1, n, 18 * k, 4, r), (n, 1)))[0] ** 1.7) * k
    g = cv2.GaussianBlur(run_down(start, ln, amt), (0, 0), 0.7 * k, sigmaY=0.1)
    O.lay(RUN, 0.80 * g * (0.7 + 0.3 * fine))
    rust_on(O, field, fine, k)
    return O


# ---------------- the roof (and the floor under it) ----------------
def roof_grid(k):
    return np.meshgrid((np.arange(int(512 * k), dtype=np.float32) + 0.5) / k, (np.arange(int(128 * k), dtype=np.float32) + 0.5) / k)


def roof_rib(x):
    d = np.abs(((x - 14.0) / 14.0) % 1.0 - 0.5)     # (the file's: a rib every 14)
    return 1.0 - sm(0.20, 0.42, d)


def roof_height(k, seed):
    x, y = roof_grid(k)
    r = np.random.default_rng(seed)
    h = 0.23 + 0.62 * roof_rib(x)
    for i in range(6):
        h -= r.uniform(0.10, 0.30) * (1.0 - sm(0.0, 1.0, np.hypot((x - r.uniform(40, 470)) / r.uniform(18, 50), (y - r.uniform(24, 104)) / r.uniform(12, 30)))) * (0.4 + 0.6 * roof_rib(x))
    inner = boxed(x, y, 12, 10, 500, 118, 1.0)
    return (h * inner + 0.93 * (1 - inner)).astype(np.float32)


def roof_steel(k, seed):
    r = np.random.default_rng(seed)
    x, y = roof_grid(k)
    h_, w_ = x.shape
    v = 0.52 + 0.17 * roof_rib(x) + 0.10 * (even(fbm(h_, w_, 110 * k, 5, r)) - 0.5) + 0.04 * (even(fbm(h_, w_, 6 * k, 3, r)) - 0.5)
    inner = boxed(x, y, 12, 10, 500, 118, 0.8)
    f = 0.50 + 0.07 * (even(fbm(h_, w_, 40 * k, 4, r)) - 0.5)
    v = v * inner + f * (1 - inner)
    c = np.repeat(v[..., None], 3, axis=-1)
    own = np.zeros_like(v)
    n1 = even(fbm(h_, w_, 8 * k, 4, r))
    for cx, cy in ((0, 0), (496, 0), (0, 112), (496, 112)):
        m = boxed(x, y, cx - 2, cy - 2, cx + 16, cy + 16, 0.8)
        c = c * (1 - m[..., None]) + two(hx("2c2623"), hx("4c3a30"), n1) * m[..., None]
        own = np.maximum(own, m)
    return c, own


def roof_wear(k, seed):
    r = np.random.default_rng(seed)
    x, y = roof_grid(k)
    h_, w_ = x.shape
    O = Over(h_, w_)
    big = even(fbm(h_, w_, 70 * k, 6, r, 0.60))
    fine = even(fbm(h_, w_, 6 * k, 4, r, 0.66))
    O.lay(CHALK, 0.22 * sm(0.55, 0.95, even(fbm(h_, w_, 90 * k, 5, r))))
    # where water stood: a dark flat with a pale rim
    pool = even(fbm(h_, w_, 60 * k, 4, r))
    O.lay(SOOT, 0.42 * sm(0.66, 0.80, pool) * (0.6 + 0.4 * fine))
    O.lay(CHALK, 0.30 * bump_at(pool, 0.655, 0.012))
    b = -0.80 + 0.22 * (bump_at(y, 11, 4) + bump_at(y, 117, 4) + bump_at(x, 13, 4) + bump_at(x, 499, 4))
    for i in range(7):
        b = b + r.uniform(0.12, 0.34) * bump_at(x, r.uniform(20, 490), r.uniform(8, 30)) * bump_at(y, r.uniform(14, 114), r.uniform(6, 20))
    rust_on(O, 0.80 * big + 0.20 * fine + b, fine, k)
    return O


# ---------------- close to it ----------------
def grain(n, seed):
    """flaking, pitted paint, 0.4 m of it, going on over its edges: how light it is (red; it tears the rust's edges as well)
    and its small hollows as slopes (green: along, blue: up)"""
    r = np.random.default_rng(seed)
    a = tiled(n, n / 4, 6, r, 0.62)
    b = tiled(n, n / 10, 5, r, 0.70)
    a = (a - a.mean()) / a.std()
    b = (b - b.mean()) / b.std()
    pits = np.clip(tiled(n, n / 40, 3, r, 0.7) * 6.0 - 2.5, 0, 1)
    light = 0.5 + 0.085 * a + 0.05 * b - 0.22 * pits
    for i in range(26):       # hairlines
        x, y, t, ln = r.uniform(0, n), r.uniform(0, n), r.normal(0, 0.5), r.uniform(0.06, 0.4) * n
        l = np.zeros((n * 3, n * 3), np.float32)
        cv2.line(l, (int(n + x), int(n + y)), (int(n + x + ln * np.cos(t)), int(n + y + ln * np.sin(t))), 1.0, 1, cv2.LINE_AA)
        light += r.choice([0.16, -0.12]) * sum(l[j * n:(j + 1) * n, i_ * n:(i_ + 1) * n] for j in range(3) for i_ in range(3))
    h = 0.5 * b + 0.25 * a - 1.4 * pits
    sx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * 0.5
    sy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * 0.5
    out = np.stack([light, 0.5 - 0.42 * sx, 0.5 + 0.42 * sy], axis=-1)
    return np.clip(np.round(out * 255.0), 0, 255).astype(np.uint8)


# ---------------- into files ----------------
HEAD = '[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[params]\n\n'
TAIL = "mipmaps/generate=true\nprocess/fix_alpha_border=false\ncompress/normal_map=2\ndetect_3d/compress_to=0\n"
LOSSY = HEAD + "compress/mode=1\ncompress/lossy_quality=0.85\n" + TAIL
EXACT = HEAD + "compress/mode=0\n" + TAIL


def save(out, name, a, how):
    a = np.asarray(a)
    if a.dtype != np.uint8:
        a = np.clip(np.round(a * 255.0), 0, 255).astype(np.uint8)
    p = os.path.join(out, name)
    im = Image.fromarray(a)
    if name.endswith(".webp"):
        im.save(p, lossless=True, method=6, exact=True)
    else:
        im.save(p, optimize=True)
    if not os.path.exists(p + ".import"):     # (one already there keeps its uid and the rest Godot wrote into it)
        with open(p + ".import", "w", encoding="utf-8") as f:
            f.write(how)
    print("%-26s %4d x %-4d %7d bytes" % (name, a.shape[1], a.shape[0], os.path.getsize(p)))


def steel_picture(c, own):
    a = 1.0 - own * (1.0 - OWN / 255.0)
    return np.dstack([np.clip(c, 0, 1), a])


def steps(a, n):
    """a picture's cover in steps of n of its 255 (WebP keeps the cover exact, and most of the weight was in it; nothing to see)"""
    return np.minimum(np.round(a * 255.0 / n) * n, 255.0) / 255.0


def wear_picture(layers):
    """the pictures one under the other"""
    rows = []
    for o in layers:
        c, a = o.straight()
        rows.append(np.dstack([np.clip(c, 0, 1), steps(a, 8.0)]))
    return np.vstack(rows)


def side(out, w, nm, sd):
    k = 4.0 / 3.0
    save(out, "cont_side_%s.webp" % nm, steel_picture(*side_steel(w, k, sd)), LOSSY)
    per_m = ((w * k) / (12.19 if w > 1000 else 6.06) + H * k / 2.59) / 2.0
    save(out, "cont_side_%s_n.png" % nm, normals(side_height(w, k, sd + 1), 0.075 * per_m), EXACT)


def side_worn(out, w, nm, sd):
    save(out, "cont_wear_%s.webp" % nm, wear_picture([side_wear(w, 1.0, sd + 2, 0.35), side_wear(w, 1.0, sd + 3, 1.0)]), LOSSY)


def names(out):
    for ci in range(8):
        for long in (1, 0):
            save(out, "cont_name_%d_%d.webp" % (ci, long), side_name(ci, long, 1.5, 100 + ci * 2 + long), LOSSY)


def door(out):
    save(out, "cont_door.webp", steel_picture(*door_steel(2.0, 51)), LOSSY)
    save(out, "cont_door_n.png", normals(door_height(2.0, 52), 0.07 * 1024.0 / 2.5), EXACT)


def door_worn(out):
    save(out, "cont_wear_door.webp", wear_picture([door_wear(1.0, 53, 0.4), door_wear(1.0, 54, 1.0)]), LOSSY)


def roof(out):
    save(out, "cont_roof.webp", steel_picture(*roof_steel(2.0, 71)), LOSSY)
    save(out, "cont_roof_n.png", normals(roof_height(2.0, 72), 0.055 * (1024.0 / 12.19 + 256.0 / 2.44) / 2.0), EXACT)
    save(out, "cont_wear_roof.webp", wear_picture([roof_wear(2.0, 73)]), LOSSY)
    save(out, "cont_grain.webp", grain(256, 91), LOSSY)


def main():
    out = sys.argv[1]
    os.makedirs(out, exist_ok=True)
    jobs = [(side, out, 1536, "long", 11), (side_worn, out, 1536, "long", 11), (door, out), (side_worn, out, 768, "short", 31),
            (side, out, 768, "short", 31), (door_worn, out), (names, out), (roof, out)]
    with futures.ProcessPoolExecutor(4) as p:     # (each from its own seed: the same pictures whichever is done first)
        for q in [p.submit(*j) for j in jobs]:
            q.result()
    if len(sys.argv) > 2:
        preview(sys.argv[2], out)


# ---------------- a look at them without the game ----------------
def preview(path, out):
    pics = {n: np.asarray(Image.open(os.path.join(out, "cont_%s.webp" % n)).convert("RGBA"), np.float32) / 255.0
            for n in ["side_long", "wear_long"] + ["name_%d_1" % i for i in range(8)]}
    paint = ["6c5753", "535b66", "525f55", "7f6b5b", "6c6e71", "546466", "5d4b4e", "8d887f"]     # (YardUltra.PAINT)
    rows = []
    for ci in range(8):
        for long in (1,):
            b = pics["side_long"]
            h_, w_ = b.shape[:2]
            t = np.clip((b[..., 3:] - 0.12) / 0.88, 0, 1)
            lay = lin(b[..., :3]) / lin(PLAIN)
            c = lin(b[..., :3]) * (1 - t) + lin(hx(paint[ci]))[None, None, :] * lay * t
            nm = pics["name_%d_1" % ci]
            K = 4 / 3
            for half, x0, y0 in ((0, 26, 104), (1, 1536 - 374, 34)):
                q = cv2.resize(nm[:, half * 512:(half + 1) * 512], (int(341.33 * K), int(128 * K)), interpolation=cv2.INTER_AREA)
                yy, xx = int(y0 * K), int(x0 * K)
                s = c[yy:yy + q.shape[0], xx:xx + q.shape[1]]
                l_ = lay[yy:yy + q.shape[0], xx:xx + q.shape[1]]
                s[:] = s * (1 - q[..., 3:]) + lin(q[..., :3]) * l_ * q[..., 3:]
            wr = pics["wear_long"][(ci % 2) * 384:(ci % 2 + 1) * 384]
            if ci % 4 > 1:
                wr = wr[:, ::-1]
            wr = cv2.resize(wr, (w_, h_), interpolation=cv2.INTER_CUBIC)
            a = np.clip(wr[..., 3:], 0, 1) * 0.95
            c = c * (1 - a) + lin(np.clip(wr[..., :3], 0, 1)) * a
            rows.append(scr(c))
    im = np.clip(np.vstack(rows) * 255, 0, 255).astype(np.uint8)
    Image.fromarray(im).save(path, quality=92)


if __name__ == "__main__":
    main()
