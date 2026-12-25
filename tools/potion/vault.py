#!/usr/bin/env python3
"""거인의 약 보관소(5-2를 깬 뒤의 컷씬)에 걸린 칠판의 분필 그림과 선반의 이름표를 그립니다 ((다음 버전)).

    python3 tools/potion/vault.py        (pillow, numpy, scipy)

- 바탕: tools/potion/board/ 의 그림 셋(게임의 거인과 장난감 집을 흰 바탕에 찍은 것)에서 윤곽선만 뽑아 분필로 옮깁니다.
  화살표, 약병, 글씨, 할 일 목록은 여기서 그립니다. 글씨는 주아체(tools/fonts/Jua-Regular.ttf, SIL OFL 1.1).
- 결과: godot/art/potion/vault.webp (1536 × 1536: 위 60 %는 칠판 5:3, 61 ~ 80 %는 이름표 둘, 81 ~ 100 %의 왼쪽은 커지는 약의 이름표)
  godot/art/potion/past.webp (1024 × 614: 거인이 사람이던 때의 칠판, 부인이 그린 약 셋)
"""
import math, os, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy.ndimage import binary_fill_holes, gaussian_filter, zoom

HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(os.path.dirname(HERE))
OUT = os.path.join(ROOT, 'godot', 'art', 'potion', 'vault.webp')
N = 1536; BW, BH = N, int(N * 0.6); SS = 2
R = np.random.default_rng(77)
WHITE = np.array([0.90, 0.92, 0.89]); BLUE = np.array([0.52, 0.66, 1.0]); GOLD = np.array([1.0, 0.77, 0.36]); PINK = np.array([1.0, 0.62, 0.60]); RUBY = np.array([1.0, 0.44, 0.42])


def noise(w, h, cell, seed):
    r = np.random.default_rng(seed); a = r.random((max(2, h // cell + 3), max(2, w // cell + 3)))
    return np.clip(zoom(a, (h / (a.shape[0] - 1) + 0.001, w / (a.shape[1] - 1) + 0.001), order=3)[:h, :w], 0, 1)


GRAIN = 0.62 * R.random((BH, BW)) + 0.38 * noise(BW, BH, 3, 5)
GRAIN = gaussian_filter(GRAIN, 0.55); GRAIN = np.clip((GRAIN - np.percentile(GRAIN, 1)) / (np.percentile(GRAIN, 99) - np.percentile(GRAIN, 1)), 0, 1)
WORN = noise(BW, BH, 26, 8)   # (pressed harder here, lighter there)


def chalk(board, mask, col, press=1.0):
    """a drawn mask (0..1) laid on as chalk: it catches on the board's grain, and leaves a little dust beside it"""
    m = np.clip(mask, 0, 1); a = m * np.clip((0.66 + 0.34 * WORN - GRAIN) * 2.6 + 0.42, 0.10, 1.0) * press
    a = np.clip(a + gaussian_filter(m, 5.0) * 0.07 * press, 0, 1)[..., None]
    return board * (1 - a) + col[None, None] * a


def canvas(): return Image.new('L', (BW * SS, BH * SS), 0)
def done(im): return np.asarray(im.resize((BW, BH), Image.LANCZOS)).astype(float) / 255.0


def wob(pts, amp, seed):
    """a hand's own unsteadiness along a line"""
    r = np.random.default_rng(seed); n = len(pts); k = r.normal(0, amp, (max(3, n // 8 + 3), 2)); x = np.linspace(0, len(k) - 1, n)
    return [(p[0] + np.interp(x[i], range(len(k)), k[:, 0]), p[1] + np.interp(x[i], range(len(k)), k[:, 1])) for i, p in enumerate(pts)]


def line(d, pts, w):
    P = [(x * SS, y * SS) for x, y in pts]; d.line(P, fill=255, width=max(1, int(w * SS)), joint='curve')
    r = w * SS / 2
    for x, y in (P[0], P[-1]): d.ellipse([x - r, y - r, x + r, y + r], fill=255)


def curve(p0, p1, p2, p3, n=48):
    o = []
    for i in range(n + 1):
        t = i / n; a = (1 - t) ** 3; b = 3 * (1 - t) ** 2 * t; c = 3 * (1 - t) * t * t; e = t ** 3
        o.append((a * p0[0] + b * p1[0] + c * p2[0] + e * p3[0], a * p0[1] + b * p1[1] + c * p2[1] + e * p3[1]))
    return o


def arrow(d, pts, w, seed):
    q = wob(pts, 1.4, seed); line(d, q, w); a = math.atan2(pts[-1][1] - pts[-5][1], pts[-1][0] - pts[-5][0])
    for s in (-1, 1): line(d, [q[-1], (q[-1][0] - math.cos(a + s * 0.5) * 30, q[-1][1] - math.sin(a + s * 0.5) * 30)], w)


def seen(p, n=1100):
    """where a point of the house (its own metres) is in its picture: the camera it was taken with"""
    e = np.array([-46.0, 26.0, 150.0]); f = np.array([0.6, 9.8, 0.0]) - e; f /= np.linalg.norm(f); x = np.cross(f, [0, 1, 0]); x /= np.linalg.norm(x); u = np.cross(x, f); q = np.asarray(p, float) - e
    k = n * 0.5 / math.tan(math.radians(13.5) / 2) / (q @ f); return (n * 0.5 + (q @ x) * k, n * 0.5 - (q @ u) * k)


def lines_of(name, height, extra=()):
    """only the lines of a picture (a difference of two blurs, cut off softly), as tall as asked; extra: more of them, drawn on it"""
    im = Image.open(os.path.join(HERE, 'board', name + '.webp')).convert('L'); a = np.asarray(im).astype(float) / 255.0; ys, xs = np.where(a < 0.93); d = ImageDraw.Draw(im)
    for i, q in enumerate(extra): d.line(wob([tuple(np.array(q[0]) + (np.array(q[1]) - np.array(q[0])) * t) for t in np.linspace(0, 1, 18)], 0.7, 100 + i), fill=0, width=5, joint='curve')
    im = im.crop((xs.min() - 6, ys.min() - 6, xs.max() + 7, ys.max() + 7)); w = int(im.width * height / im.height); im = im.resize((w, height), Image.LANCZOS)
    a = np.pad(np.asarray(im).astype(float) / 255.0, 8, constant_values=1.0); a = np.clip((a - 0.05) / 0.90, 0, 1) ** 0.75; body = binary_fill_holes(a < 0.95).astype(float); a = np.minimum(a, 0.80 if name != "house" else 1.0)
    g1 = gaussian_filter(a, 0.9); g2 = gaussian_filter(a, 1.75); x = (g1 - g2) * 11.0; m = np.clip(-x - 0.13, 0, 1); m = np.clip(m * 1.9, 0, 1)
    edge = np.clip(np.abs(gaussian_filter(body, 1.1) - 0.5) * -5.0 + 1.9, 0, 1); m = np.maximum(np.clip(gaussian_filter(m, 0.6) * 1.5, 0, 1), edge)   # (and its outline)
    return m


def put(m, x, y):
    o = np.zeros((BH, BW)); h, w = m.shape; x = int(x); y = int(y); x0 = max(x, 0); y0 = max(y, 0); x1 = min(x + w, BW); y1 = min(y + h, BH); o[y0:y1, x0:x1] = m[y0 - y:y1 - y, x0 - x:x1 - x]; return o


FONT = os.path.join(ROOT, 'tools', 'fonts', 'Jua-Regular.ttf')
def text(d, xy, s, size, anchor='lm'): d.text((xy[0] * SS, xy[1] * SS), s, fill=255, font=ImageFont.truetype(FONT, size * SS), anchor=anchor)


def sign(d, x, y, div):   # (÷ and ×: the font has neither)
    if div: line(d, [(x - 13, y), (x + 13, y)], 5); [d.ellipse([(x - 3.4) * SS, (y + e - 3.4) * SS, (x + 3.4) * SS, (y + e + 3.4) * SS], fill=255) for e in (-11, 11)]
    else: line(d, [(x - 11, y - 11), (x + 11, y + 11)], 5); line(d, [(x - 11, y + 11), (x + 11, y - 11)], 5)


def flask(d, f, cx, cy, r, tilt=0.0):
    """작아지는 약: a round flask, its cork, what is in it hatched on f"""
    c, s = math.cos(tilt), math.sin(tilt); T = lambda x, y: (cx + (x * c - y * s) * r, cy + (x * s + y * c) * r)
    line(d, wob([T(math.sin(a) * 1.0, -math.cos(a) * 1.0) for a in np.linspace(0.32, 2 * math.pi - 0.32, 50)], 0.8, 3), 4.5)
    for x in (-0.31, 0.31): line(d, [T(x, -0.95), T(x, -1.75)], 4.5)
    line(d, [T(-0.42, -1.78), T(0.42, -1.78)], 5); line(d, [T(-0.27, -1.85), T(-0.32, -2.2), T(0.32, -2.2), T(0.27, -1.85)], 4)
    for i in range(13):
        y = -0.25 + i * 0.09; w = math.sqrt(max(0.0, 0.88 ** 2 - y * y))
        if w > 0.1: line(f, wob([T(-w, y), T(0, y + 0.03), T(w, y)], 1.0, 20 + i), 4.6)
    for q in ((-0.35, 0.1), (0.3, 0.35), (0.1, -0.05), (-0.1, 0.55)):
        for a in range(3): e = a * math.pi / 3; line(d, [T(q[0] - math.cos(e) * 0.10, q[1] - math.sin(e) * 0.10), T(q[0] + math.cos(e) * 0.10, q[1] + math.sin(e) * 0.10)], 2.4)


def bottle(d, f, cx, cy, h):
    """돌아오는 약: a square one"""
    w = h * 0.30; T = lambda x, y: (cx + x * w, cy + y * h)
    line(d, wob([T(-0.45, -0.52), T(-0.45, -0.30), T(-0.95, -0.18), T(-1.0, -0.08), T(-1.0, 0.48), T(-0.9, 0.52), T(0.9, 0.52), T(1.0, 0.48), T(1.0, -0.08), T(0.95, -0.18), T(0.45, -0.30), T(0.45, -0.52)], 0.7, 8), 4.5)
    line(d, [T(-0.62, -0.54), T(0.62, -0.54)], 5); line(d, [T(-0.38, -0.57), T(-0.45, -0.70), T(0.45, -0.70), T(0.38, -0.57)], 4)
    for i in range(11): y = -0.04 + i * 0.047; line(f, wob([T(-0.88, y), T(0, y + 0.01), T(0.88, y)], 0.9, 50 + i), 4.6)


def tall(d, f, cx, cy, h):
    """커지는 약: a bottle that widens upward, cut like a stone"""
    w = h * 0.30; T = lambda x, y: (cx + x * w, cy + y * h)
    line(d, wob([T(-0.36, -0.34), T(-0.36, -0.24), T(-1.0, -0.10), T(-0.58, 0.50), T(0.58, 0.50), T(1.0, -0.10), T(0.36, -0.24), T(0.36, -0.34)], 0.7, 18), 4.5)
    line(d, [T(-0.52, -0.36), T(0.52, -0.36)], 5); line(d, [T(-0.30, -0.39), T(-0.37, -0.53), T(0.37, -0.53), T(0.30, -0.39)], 4)
    for a, b in ((-0.42, -0.25), (0.42, 0.25)): line(d, [T(a, -0.12), T(b, 0.49)], 2.6)
    for i in range(11): y = -0.05 + i * 0.049; k = 0.90 - 0.40 * (i / 10); line(f, wob([T(-k, y), T(0, y + 0.01), T(k, y)], 0.9, 70 + i), 4.6)


def person(d, x, y, h, w=4.5, seed=1):
    """somebody, as one draws a person in a sum: h tall, standing at (x, y)"""
    r = h * 0.072; line(d, wob([(x + math.cos(a) * r, y - h + r + math.sin(a) * r * 1.12) for a in np.linspace(-1.5, 4.85, 30)], h * 0.0012, seed), w)
    q = [(0.030, 0.846), (0.040, 0.822), (0.105, 0.800), (0.145, 0.745), (0.168, 0.620), (0.190, 0.475), (0.176, 0.440), (0.152, 0.452), (0.135, 0.580), (0.108, 0.690), (0.092, 0.560), (0.104, 0.470), (0.098, 0.260), (0.086, 0.050), (0.126, 0.012), (0.110, 0.0), (0.036, 0.0), (0.034, 0.050), (0.026, 0.250), (0.010, 0.420)]
    P = np.array(q + [(-a, b) for a, b in q[::-1]]); u = np.linspace(0, len(P) - 1, 160); i = np.clip(u.astype(int), 0, len(P) - 2); t = (u - i)[:, None]; A, B, C, D = (P[np.clip(i + k, 0, len(P) - 1)] for k in (-1, 0, 1, 2)); c = .5 * (2 * B + (C - A) * t + (2 * A - 5 * B + 4 * C - D) * t ** 2 + (3 * B - A - 3 * C + D) * t ** 3)
    line(d, wob([(x + e[0] * h, y - e[1] * h) for e in c], h * 0.0012, seed + 3), w)


def slate():
    """an empty board"""
    y, x = np.mgrid[0:BH, 0:BW]; smear = noise(BW, BH, 190, 1) * 0.6 + gaussian_filter(R.random((BH, BW)), (2.0, 46.0)) * 9.0 - 4.2; smear = np.clip(smear, 0, 1)
    vig = 1.0 - 0.30 * (np.abs(x / BW - 0.5) * 2) ** 3 - 0.24 * (np.abs(y / BH - 0.5) * 2) ** 3
    b = np.array([0.120, 0.190, 0.172])[None, None] * vig[..., None] + np.array([0.070, 0.082, 0.078])[None, None] * smear[..., None]
    return b


def past():
    """the board as it was when he was a man: her sum of three potions"""
    b = slate(); w_ = canvas(); d = ImageDraw.Draw(w_); rd = canvas(); r = ImageDraw.Draw(rd); bl = canvas(); f = ImageDraw.Draw(bl); go = canvas(); o = ImageDraw.Draw(go); g = 846
    old = canvas(); text(ImageDraw.Draw(old), (900, 250), '키 × 5 ?   × 10 ?', 72); b = chalk(b, gaussian_filter(done(old), 5.0) * 0.85, WHITE, 0.16)
    line(d, wob([(x, g + 4) for x in range(60, BW - 60, 18)], 1.5, 4), 4.6); text(d, (84, 92), '키를 바꾸는 약', 78); line(d, wob([(x, 144) for x in range(80, 560, 14)], 1.3, 31), 5)
    person(d, 664, g, 300, 5.6, 5); person(d, 1300, g, 770, 7.0, 9); person(d, 176, g, 66, 3.4, 13); text(d, (664, g - 340), '사람', 52, 'mm')
    arrow(r, curve((740, g - 236), (870, 420), (980, 330), (1100, 300)), 7.0, 12); tall(d, r, 900, 640, 196); text(r, (770, 226), '커지는 약', 72)
    arrow(f, curve((596, g - 180), (500, 440), (270, 440), (188, g - 96)), 6.4, 11); flask(d, f, 448, 392, 60, -0.12); text(f, (96, 392), '작아지는 약', 58)
    arrow(o, curve((226, g - 34), (330, g - 58), (470, g - 58), (586, g - 44)), 6.4, 14); bottle(d, o, 404, 702, 112); text(o, (404, 606), '돌아오는 약', 46, 'mm')
    for m, c in ((w_, WHITE), (rd, RUBY), (bl, BLUE), (go, GOLD)): b = chalk(b, done(m), c, 1.0)
    im = Image.fromarray((np.clip(b, 0, 1) * 255 + 0.5).astype(np.uint8)).resize((1024, 614), Image.LANCZOS); p = OUT.replace('vault', 'past'); im.save(p, quality=84, method=6); print('%s: %d bytes' % (os.path.relpath(p, ROOT), os.path.getsize(p)))
    if len(sys.argv) > 1: im.save(sys.argv[1].replace('.png', '_past.png'))


def main():
    b = slate()
    # what was there before, wiped away
    old = canvas(); d = ImageDraw.Draw(old); text(d, (640, 520), '1/2 ?   1/5 ?', 74); text(d, (1010, 330), '3초? 4초?', 60); b = chalk(b, gaussian_filter(done(old), 5.0) * 0.85, WHITE, 0.16)
    ground = 868; tall = 744
    g = lines_of('drink', tall); b = chalk(b, put(g, 150, ground - tall - 8), WHITE, 0.98)
    D = 6.4; P = [[(x, 0.8, D), (x, 11.4, D)] for x in (-15, 0, 15)] + [[(-15, y, D), (15, y, D)] for y in (0.8, 6.1, 11.2)] + [[(-15.4, 0.8, -D), (-15.4, 11.4, -D)], [(-15.4, 0.8, D), (-15.4, 0.8, -D)]]
    hh = int(tall * 22.2 / 43.36); h = lines_of('house', hh, [(seen(q[0]), seen(q[1])) for q in P]); hx = BW - h.shape[1] - 46; b = chalk(b, put(h, hx, ground - hh - 8), WHITE, 0.92)
    s = lines_of('grow', int(tall * 0.118)); sx = 878; b = chalk(b, put(np.clip(s * 1.25, 0, 1), sx - s.shape[1] // 2, ground - s.shape[0] + 9), WHITE, 1.0)
    w_ = canvas(); d = ImageDraw.Draw(w_); bl = canvas(); f = ImageDraw.Draw(bl); go = canvas(); o = ImageDraw.Draw(go); pk = canvas(); p = ImageDraw.Draw(pk)
    line(d, wob([(x, ground + 4) for x in range(44, BW - 40, 18)], 1.5, 4), 4.0)
    # how tall: him, and a tenth of him
    top = ground - tall; line(d, wob([(96, y) for y in np.linspace(top, ground, 24)], 0.6, 9), 3.4)
    for i in range(11): yy = top + tall * i / 10; k = 15 if i % 5 == 0 else 9; line(d, [(96 - k, yy), (96 + k, yy)], 3.2)
    text(d, (96, top - 40), '키 10', 46, 'mm'); text(d, (838, 762), '키 1', 40, 'rm')
    # there, by the blue one; and back, by the gold one
    arrow(f, curve((585, 236), (660, 16), (884, 40), (880, 762)), 6.0, 11); flask(d, f, 700, 278, 56, -0.12); text(f, (590, 398), '작아지는 약', 54); text(f, (618, 458), '키', 46); sign(f, 690, 458, True); text(f, (716, 458), '10', 46)
    arrow(o, curve((836, ground - 36), (770, ground - 44), (690, ground - 40), (606, ground - 50)), 6.0, 12); bottle(d, o, 660, 690, 124); text(o, (604, 574), '돌아오는 약', 50); text(o, (716, 694), '키', 44); sign(o, 780, 694, False); text(o, (800, 694), '10', 44)
    cl = (792, 338); line(d, wob([(cl[0] + math.cos(a) * 30, cl[1] + math.sin(a) * 30) for a in np.linspace(0, 2 * math.pi, 40)], 0.5, 6), 4); line(d, [cl, (cl[0], cl[1] - 21)], 4); line(d, [cl, (cl[0] + 15, cl[1] + 8)], 4)
    line(p, [(cl[0] + math.cos(a) * 40, cl[1] + math.sin(a) * 40) for a in np.linspace(-1.57, -1.05, 12)], 6); text(p, (cl[0] + 2, cl[1] - 62), '5초', 40, 'mm')
    # what he means to do there
    text(d, (1010, 78), '작아지면 할 일', 60); line(d, wob([(x, 118) for x in range(1006, 1400, 14)], 1.3, 31), 4)
    for i, t in enumerate(('블록 쌓기', '거품 목욕', '소파에서 쉬기', '기차 놀이')):
        yy = 168 + i * 66; line(d, wob([(1018, yy - 20), (1058, yy - 20), (1058, yy + 20), (1018, yy + 20), (1018, yy - 20)], 1.0, 40 + i), 4); text(d, (1082, yy), t, 50); line(o, wob([(1024, yy - 4), (1038, yy + 14), (1070, yy - 32)], 0.8, 60 + i), 7)
    for i in range(9): a = R.uniform(0, 6.28); q = [(620, 320), (770, 196), (560, 130), (1440, 330), (1470, 90), (1330, 440), (430, 76), (500, 180), (1040, 470)][i]; [line(o if i % 2 else f, [(q[0] - math.cos(a + e) * 12, q[1] - math.sin(a + e) * 12), (q[0] + math.cos(a + e) * 12, q[1] + math.sin(a + e) * 12)], 3.4) for e in (0, 1.05, 2.09)]
    for m, c in ((w_, WHITE), (bl, BLUE), (go, GOLD), (pk, PINK)): b = chalk(b, done(m), c, 1.0)
    out = np.zeros((N, N, 3)); out[:BH] = b
    # the labels
    y0, y1 = int(N * 0.61), int(N * 0.80); lw = N // 2; lh = y1 - y0
    for i, (t, c) in enumerate((('작아지는 약', (62, 58, 158)), ('돌아오는 약', (150, 84, 14)), ('커지는 약', (150, 22, 34)))):
        im = Image.new('RGB', (lw * SS, lh * SS), (233, 220, 190)); d = ImageDraw.Draw(im); k = SS
        d.rectangle([14 * k, 14 * k, (lw - 14) * k, (lh - 14) * k], outline=(120, 92, 58), width=5 * k); d.rectangle([24 * k, 24 * k, (lw - 24) * k, (lh - 24) * k], outline=(120, 92, 58), width=2 * k)
        F = ImageFont.truetype(FONT, 128 * k); d.text(((lw * 0.5 + 58) * k, lh * 0.5 * k), t, fill=(58, 40, 26), font=F, anchor='mm'); cx, cy = 96 * k, lh * 0.55 * k
        if i == 0: d.ellipse([cx - 40 * k, cy - 34 * k, cx + 40 * k, cy + 46 * k], fill=c); d.rectangle([cx - 13 * k, cy - 74 * k, cx + 13 * k, cy - 24 * k], fill=c); d.rectangle([cx - 18 * k, cy - 82 * k, cx + 18 * k, cy - 72 * k], fill=(140, 100, 60))
        elif i == 2: d.polygon([(cx - 36 * k, cy - 26 * k), (cx + 36 * k, cy - 26 * k), (cx + 22 * k, cy + 48 * k), (cx - 22 * k, cy + 48 * k)], fill=c); d.polygon([(cx - 36 * k, cy - 26 * k), (cx - 13 * k, cy - 46 * k), (cx + 13 * k, cy - 46 * k), (cx + 36 * k, cy - 26 * k)], fill=c); d.rectangle([cx - 13 * k, cy - 70 * k, cx + 13 * k, cy - 44 * k], fill=c); d.rectangle([cx - 17 * k, cy - 82 * k, cx + 17 * k, cy - 68 * k], fill=(140, 100, 60))
        else: d.rounded_rectangle([cx - 32 * k, cy - 40 * k, cx + 32 * k, cy + 48 * k], 9 * k, fill=c); d.rectangle([cx - 15 * k, cy - 72 * k, cx + 15 * k, cy - 34 * k], fill=c); d.rectangle([cx - 18 * k, cy - 82 * k, cx + 18 * k, cy - 70 * k], fill=(140, 100, 60))
        a = np.asarray(im.resize((lw, lh), Image.LANCZOS)).astype(float) / 255.0; a *= (0.90 + 0.14 * noise(lw, lh, 40, 90 + i))[..., None]; yy = y0 + (int(N * 0.20) if i == 2 else 0); xx = lw * (i % 2); out[yy:yy + lh, xx:xx + lw] = a
    im = Image.fromarray((np.clip(out, 0, 1) * 255 + 0.5).astype(np.uint8)); im.save(OUT, quality=86, method=6); print('%s: %d bytes' % (os.path.relpath(OUT, ROOT), os.path.getsize(OUT)))
    if len(sys.argv) > 1: im.save(sys.argv[1])


if __name__ == '__main__':
    main(); past()
