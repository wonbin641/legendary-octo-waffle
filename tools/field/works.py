"""기지의 나머지 건물과 시설: 생활관, 급수탑, 탄약고, 레이더, 엄체호, 관제탑, 유류고, 불탄 격납고, 울타리와 등.

저마다 제자리 좌표에서 짓습니다(앞이 +z). 어디에 세우는지는 places.py. 모두 지어낸 것입니다: 실제 시설의 도면이 아닙니다.
"""
import math
import numpy as np
from house import *           # noqa: F401,F403
from house import ALU, BAND, DARK, GREY, IVORY, PALE, STEEL, WHITE
from office import bags, ladder
from ruin import chunk, heap, jag, rebars
from stuff import CLOTH, GLASS, LAMP, LAYER, PAINT, SPAN, turn

PI = math.pi


# ---------------------------------------------------------------- 여러 곳에서 쓰는 것
def arc(w, h, p=.82, n=24, a0=0.0, a1=1.0):
    """둥근 지붕의 옆모습: 왼쪽에서 오른쪽으로 (x, y)."""
    t = PI * np.linspace(a0, a1, n + 1)
    return np.stack([-np.cos(t) * w, np.abs(np.sin(t)) ** p * h], 1)


def vault(S, rows, zs, m, inside=False, smooth=True):
    """옆모습들을 z를 따라 이은 면. rows: 저마다 (x, y)의 줄. inside: 안에서 보는 면."""
    r = np.array([[(x, y, z) for x, y in q] for q, z in zip(rows, zs)], float)
    f = np.cross(r[1:, 1:] - r[:-1, :-1], r[1:, :-1] - r[:-1, 1:])
    mid = (r[1:, 1:] + r[:-1, :-1]) / 2
    out = mid - [np.mean(r[..., 0]), 0, 0]
    out[..., 2] = 0
    S.skin(r, m, close=False, flip=((f * out).sum() < 0) != inside, smooth=smooth)


def round_solid(S, cx, cz, r, y0, y1, what, body=.36, gap=.12):
    """둥근 것의 부딪치는 상자들: 몸(반지름 body)이 벽에 붙어 서도 눈이 겉면보다 gap만큼 밖에 있게 여러 겹으로."""
    a, b = r + gap - body, 0.0
    while a > .8:
        b = math.sqrt(max(.04, (r + .2) ** 2 - a * a))
        S.solid(cx - a, y0, cz - b, cx + a, y1, cz + b, what)
        q = (r + gap) ** 2 - (b + body) ** 2
        if q <= body * body:
            break
        a = min(a - .1, math.sqrt(q) - body)


def mound(S, rows, zs, what, step=1.5, eye=1.62, body=.36, gap=.12):
    """흙언덕의 부딪치는 상자들: 겉면(rows, zs)을 층마다 따라가, 붙어 서도 눈이 흙 속으로 들어가지 않게."""
    z = np.arange(zs[0], zs[-1], -.25)
    R = [np.array(q, float) for q in rows]
    i = np.clip(np.searchsorted(-np.array(zs, float), -z, side='right') - 1, 0, len(zs) - 2)
    t = (z - np.array(zs)[i]) / (np.array(zs)[i + 1] - np.array(zs)[i])
    L = [R[k] * (1 - u) + R[k + 1] * u for k, u in zip(i, t)]
    peak = max(float(q[:, 1].max()) for q in L)

    def half(q, y):
        """그 높이에서 겉면의 반너비(왼쪽과 오른쪽 가운데 넓은 쪽)."""
        w = np.abs(q[:, 0][q[:, 1] >= y])
        if len(w) == 0:
            return 0.0
        k = int(np.argmax(np.where(q[:, 1] >= y, np.abs(q[:, 0]), -1)))
        o = k - 1 if q[k, 0] < 0 else k + 1
        if 0 <= o < len(q) and q[o, 1] < y:
            u = (y - q[o, 1]) / max(1e-6, q[k, 1] - q[o, 1])
            return float(abs(q[o, 0] + (q[k, 0] - q[o, 0]) * u))
        return float(w.max())
    y0 = 0.0
    while y0 < peak - .5:
        last = y0 + step + .5 > peak - .15
        y1 = peak - .15 if last else y0 + step
        need = min(y0 + eye, y1 - .35)
        W = np.array([half(q, need) for q in L]) + gap - body
        on = W > .3
        k = 0
        while k < len(z):
            if not on[k]:
                k += 1
                continue
            e = k
            while e + 1 < len(z) and on[e + 1] and e + 1 - k < 24 and abs(W[k:e + 2].max() - W[k:e + 2].min()) < .22:
                e += 1
            w = float(W[k:e + 1].max())
            end = z[e] - (.125 if e + 1 < len(z) and on[e + 1] else gap - body + .125)
            S.solid(-w, y0, min(end, z[k] - .1), w, y1, z[k] + (.125 if k else 0), what)
            k = e + 1
        y0 = y1


def switch_box(S, x, y, z):
    """벽에 건 전기함(겉이 z): 두 짝 문, 손잡이, 켜진 작은 등 둘, 위로 들어가는 관."""
    m, d = S.mat('metal', '8f9a8c', rough=.7, metal=.25), S.mat('metal', '5b635a', rough=.8, metal=.3)
    S.box(x - .38, y, z, x + .38, y + .80, z + .22, m, b=.015, skip='z')
    S.box(x - .41, y + .80, z, x + .41, y + .83, z + .27, d, b=.008, skip='z')
    with S.of(lod=1):
        for s in (-1, 1):
            a, b = sorted((x + s * .012, x + s * .355))
            S.box(a, y + .035, z + .22, b, y + .765, z + .236, m, b=.006, skip='z')
            S.box(x + s * .045 - .012, y + .33, z + .236, x + s * .045 + .012, y + .47, z + .262, d, b=.005, skip='z')
            for h in (.12, .66):
                S.cyl(x + s * .368, y + h - .04, z + .225, .012, y + h + .04, d, n=8)
        for i in range(5):                            # 바람 구멍
            S.box(x + .10, y + .10 + i * .032, z + .236, x + .29, y + .112 + i * .032, z + .243, d, skip='z')
        for i, c in enumerate(('7dff8a', 'ff5a3c')):
            S.lathe([(.020, 0), (.020, .010), (.012, .020), (.001, .022)], S.mat('metal', c, rough=1.0, kind=LAMP), n=12, c=(x - .25 + i * .07, y + .68, z + .236), ax='z')
        S.box(x - .30, y + .50, z + .236, x - .13, y + .62, z + .2385, S.mat('plaster', 'e2b437'), skip='z')      # 노란 딱지


def ring_face(S, out, inn, z, m, front=1):
    """두 옆모습 사이를 메운 앞면(front 1: +z를 봄)."""
    for i in range(len(out) - 1):
        q = [(*out[i], z), (*inn[i], z), (*inn[i + 1], z), (*out[i + 1], z)]
        S.poly(q if front > 0 else q[::-1], m)


def rail(S, pts, h=1.05, closed=False, m=None, r=.021):
    m = m or S.mat('metal', 'b3b2a8', rough=.7, metal=.3)
    p = [np.array(q, float) for q in pts]
    up = np.array([0, h, 0])
    with S.of(lod=1):
        for q in p:
            S.tube([q, q + up], r, m, n=6, caps=False)
        for i in range(len(p) if closed else len(p) - 1):
            a, b = p[i], p[(i + 1) % len(p)]
            S.tube([a + up, b + up], r * 1.1, m, n=6, caps=False)
            S.tube([a + up * .52, b + up * .52], r * .7, m, n=5, caps=False)


def steel_stair(S, x, y0, z0, y1, z1, w, m, tread=.24):
    """곧은 철계단: (y0, z0)에서 (y1, z1)로, 가운데가 x."""
    n = max(2, int(round((y1 - y0) / .19)))
    d = np.array([0, y1 - y0, z1 - z0])
    for s in (-1, 1):
        q = np.array([x + s * w / 2, y0, z0])
        S.prism([(z0, y0 - .02), (z1, y1 - .02), (z1, y1 - .22), (z0 + (z1 - z0) * .04, y0 - .02 - .0)], q[0] - .02, q[0] + .02, m, ax='x')
        rail(S, [q + d * t for t in np.linspace(0, 1, 5)], .95)
    g = math.copysign(1, z1 - z0)
    for i in range(n):
        y, z = y0 + (y1 - y0) * (i + 1) / n, z0 + (z1 - z0) * (i + .5) / n
        S.box(x - w / 2, y - .035, z - tread / 2, x + w / 2, y, z + tread / 2, m)
        S.solid(x - w / 2, y0, z - tread / 2 - .02, x + w / 2, y, z + tread / 2 + .02, 'steel')
    del g


def hiproof(S, X, Z, y, h, over, m, under=None):
    """모임지붕과 처마."""
    x, z, r = X + over, Z + over, X - Z * .72
    a = [(-x, y, z), (x, y, z), (x, y, -z), (-x, y, -z)]
    R0, R1 = (-r, y + h, 0), (r, y + h, 0)
    for q in ([a[0], a[1], R1, R0], [a[2], a[3], R0, R1], [a[1], a[2], R1], [a[3], a[0], R0]):
        S.poly(q, m)
    S.poly([a[3], a[2], a[1], a[0]], under or S.mat('plaster', 'c9c7bd'))
    g = S.mat('metal', '9da2a2', rough=.8)
    with S.of(lod=1):
        for p, q in zip(a, a[1:] + a[:1]):
            S.tube([np.array(p) + [0, -.05, 0], np.array(q) + [0, -.05, 0]], .055, g, n=6, caps=False)


def block(S, rng, X, Z, floors=2, fh=3.2, base=.45, wallc=IVORY, bandc=BAND, bay=3.6, win=(1.9, 1.35, 1.0), broken=.2, board=.05, doors=(), roof='flat', roofc='5d7a66', top=.6,
          noglass=(), pil=True, pipes=True, soot=.8):
    """네모난 건물. doors: (어느 쪽 'fblr', 가운데, 너비, 높이, 무엇, …). noglass: 창을 내지 않을 쪽."""
    wm, pale = S.mat('plaster', wallc), S.mat('plaster', PALE)
    conc, cope, band = S.mat('concrete', 'a9a598'), S.mat('concrete', 'bdb8aa'), S.mat('plaster', bandc)
    H = base + floors * fh
    tp = H + (top if roof == 'flat' else 0)
    S.box(-X - .05, -.3, -Z - .05, X + .05, base, Z + .05, conc, skip='y')
    for nm, hw, d, a in (('f', X, Z, 0), ('r', Z, X, PI / 2), ('b', X, Z, PI), ('l', Z, X, -PI / 2)):
        with S.at(0, 0, 0, a), S.at(0, 0, d):
            holes, burnt = [], []
            n = max(1, int(round(2 * hw / bay)))
            pt = 2 * hw / n
            for f in range(floors):
                for i in range(n):
                    c = -hw + pt * (i + .5)
                    if nm in noglass or any(q[0] == nm and f == 0 and abs(q[1] - c) < (q[2] + win[0]) / 2 + .15 for q in doors):
                        continue
                    r = rng.random()
                    k = 'broken' if r < broken else ('board' if r < broken + board else 'slide')
                    y = base + f * fh + win[2]
                    holes.append((c - win[0] / 2, y, win[0], win[1], k))
                    if k == 'broken' and rng.random() < soot:
                        burnt.append((c, y + win[1], min(tp - .02, y + win[1] + rng.uniform(.6, 1.5))))
            for q in doors:
                if q[0] == nm:
                    holes.append((q[1] - q[2] / 2, base, q[2], q[3], q[4], *q[5:]))
            wall(S, -hw, hw, base, tp, wm, holes, rng, rows=(base + .9,))
            for f in range(1, floors + 1):
                S.box(-hw, base + f * fh - .16, 0, hw, base + f * fh + .14, .04, band, skip='z', b=.008)
            if pil:
                for x in np.arange(-hw, hw + .1, pt):
                    if any(q[0] == nm and abs(q[1] - x) < q[2] / 2 + .2 for q in doors):
                        continue
                    S.box(max(-hw, x - .16), base, 0, min(hw, x + .16), tp, .07, pale, b=.01, skip='zy')
            if pipes:
                for x in (-hw + .42, hw - .42):
                    downpipe(S, x, base, H - .1, z=.13)
            for c, y, t in burnt:
                S.poly([(c - win[0] * .45, y, .004), (c + win[0] * .45, y, .004), (c + win[0] * .55, t, .004), (c - win[0] * .55, t, .004)], wm, soot=[.85, .85, 0, 0])
    if roof == 'flat':
        S.poly([(-X, H, Z), (X, H, Z), (X, H, -Z), (-X, H, -Z)], S.mat('asphalt', roofc, rough=.8))
        t = .2
        for a in ((-X, Z - t, X, Z - .004), (-X, -Z + .004, X, -Z + t), (-X + .004, -Z + t, -X + t, Z - t), (X - t, -Z + t, X - .004, Z - t)):
            S.box(a[0], H, a[1], a[2], tp, a[3], wm, skip='yY')
        e = .05
        for a in ((-X - e, Z - t - e, X + e, Z + e), (-X - e, -Z - e, X + e, -Z + t + e), (-X - e, -Z + t + e, -X + t + e, Z - t - e), (X - t - e, -Z + t + e, X + e, Z - t - e)):
            S.box(a[0], tp, a[1], a[2], tp + .09, a[3], cope, b=.012)
    elif roof == 'hip':
        hiproof(S, X, Z, H, Z * .52, .65, S.mat('corrugated', roofc))
    S.solid(-X, 0, -Z, X, tp, Z, 'concrete')
    return H


def lamp_post(S, x, z, a=0.0, h=7.2, on=False):
    m = S.mat('metal', '8f9694', rough=.7, metal=.4)
    with S.at(x, 0, z, a):
        S.cyl(0, 0, 0, .17, .5, m, n=10, r1=.13)
        S.tube([(0, .4, 0), (0, h - .5, 0), (0, h, .6), (0, h + .12, 1.7)], .065, m, n=8, bend=.6)
        S.box(-.15, h + .06, 1.5, .15, h + .2, 2.25, m, b=.03)
        with S.of(lod=1):
            S.box(-.11, h + .035, 1.62, .11, h + .06, 2.16, S.mat('metal', 'dfe2da', rough=1.0 if on else .3, kind=LAMP), skip='Y')
            S.box(-.13, .9, -.12, .13, 1.35, -.06, S.mat('metal', '6f7673', rough=.8), b=.01)
        S.solid(-.14, 0, -.14, .14, h, .14, 'steel')


def mast(S, x, z, h=22.0, a=0.0):
    """주기장의 높은 조명탑."""
    m = S.mat('metal', '9da2a3', rough=.6, metal=.5)
    with S.at(x, 0, z, a):
        def w(y):
            return .9 + (.35 - .9) * y / h
        C = [(-1, -1), (1, -1), (1, 1), (-1, 1)]
        for p, q in C:
            S.tube([(p * .9, 0, q * .9), (p * .35, h, q * .35)], .055, m, n=6, caps=False)
            S.box(p * .9 - .22, 0, q * .9 - .22, p * .9 + .22, .35, q * .9 + .22, S.mat('concrete', 'a9a598'), b=.03, skip='y')
        with S.of(lod=1):
            K = 11
            for i in range(K):
                a0, a1 = h * i / K, h * (i + 1) / K
                for j in range(4):
                    (p, q), (r, s) = C[j], C[(j + 1) % 4]
                    k = (i + j) % 2
                    u, v = ((p, q), (r, s)) if k else ((r, s), (p, q))
                    S.tube([(u[0] * w(a0), a0, u[1] * w(a0)), (v[0] * w(a1), a1, v[1] * w(a1))], .026, m, n=4, caps=False)
                    S.tube([(p * w(a0), a0, q * w(a0)), (r * w(a0), a0, s * w(a0))], .022, m, n=4, caps=False)
        S.box(-2.4, h, -.7, 2.4, h + .12, .7, m, b=.01)
        rail(S, [(-2.35, h + .1, -.65), (2.35, h + .1, -.65), (2.35, h + .1, .65), (-2.35, h + .1, .65)], .9, True, m)
        for i in range(4):
            with S.at(-1.8 + i * 1.2, h + .75, .72, R=turn('x', .38)):
                S.box(-.36, -.28, -.12, .36, .28, .10, m, b=.03)
                S.box(-.31, -.23, .10, .31, .23, .115, S.mat('metal', 'e3e6e0', rough=.35, kind=LAMP), skip='z')
        S.solid(-1.0, 0, -1.0, 1.0, 2.6, 1.0, 'steel')


def flagpole(S, x, z, h=11.0):
    m = S.mat('metal', 'd2d5d6', rough=.45, metal=.7)
    S.cyl(x, 0, z, .05, h, m, n=12, r1=.03)
    S.cyl(x, 0, z, .11, .5, m, n=12)
    with S.of(lod=1):
        S.lathe([(0, .09), (.06, .06), (.09, 0), (.06, -.06), (0, -.09)][::-1], S.mat('metal', 'c9a24a', rough=.4, metal=.9), n=12, c=(x, h + .07, z))
        S.tube([(x + .07, 1.2, z), (x + .055, h - .1, z)], .006, S.mat('burlap', 'cfcabc'), n=4, caps=False)
        S.box(x + .04, 1.15, z - .02, x + .09, 1.35, z + .02, m)
    S.solid(x - .08, 0, z - .08, x + .08, h, z + .08, 'steel')


def board(S, cell, x, z, a=0.0, w=1.6, h=1.0, y=1.1, posts=2, back='8f9490'):
    """기둥에 세운 글씨 판."""
    p = S.mat('metal', '8c9292', rough=.7, metal=.4)
    with S.at(x, 0, z, a):
        for s in ((-1, 1) if posts == 2 else (0,)):
            S.tube([(s * w * .36, 0, -.05), (s * w * .36, y + h + .05, -.05)], .03, p, n=8)
        S.box(-w / 2, y, -.025, w / 2, y + h, -.005, S.mat('metal', back, rough=.8), b=.004)
        S.sign(cell, 0, y + h / 2, .001, w - .02, h - .02)
        S.solid(-w * .4, 0, -.1, w * .4, y + h, 0, 'sign')


def fence(S, pts, h=2.3, arms=1, gap=(), solid=True, step=2.5):
    """철망 울타리: 기둥, 가로대, 철망, 기울어진 팔과 가시철사 세 가닥. gap: 비울 데(처음부터 잰 길이의 짝들). arms: 팔이 기우는 쪽."""
    m = S.mat('metal', '868d8a', rough=.7, metal=.4)
    c = S.mat('concrete', 'a29d90')
    b = S.mat('metal', '77706a', rough=.8, metal=.3)
    p = [np.array(q, float) for q in pts]
    s0 = 0.0
    for a, e in zip(p, p[1:]):
        L = float(np.linalg.norm(e - a))
        d = (e - a) / L
        n = np.array([d[1], -d[0]]) * arms
        cuts = [s0]
        for g0, g1 in gap:
            if g1 > s0 and g0 < s0 + L:
                cuts += [max(g0, s0), min(g1, s0 + L)]
        cuts.append(s0 + L)
        for t0, t1 in zip(cuts[::2], cuts[1::2]):
            if t1 - t0 < .2:
                continue
            k = max(1, int(round((t1 - t0) / step)))
            P = [a + d * (t0 - s0 + (t1 - t0) * i / k) for i in range(k + 1)]
            for i, q in enumerate(P):
                S.tube([(q[0], 0, q[1]), (q[0], h, q[1])] + ([(q[0] + n[0] * .32, h + .34, q[1] + n[1] * .32)] if arms else []), .03 if 0 < i < k else .042, m, n=6)
                with S.of(lod=1):
                    S.box(q[0] - .14, 0, q[1] - .14, q[0] + .14, .07, q[1] + .14, c, skip='y')
            A, B = P[0], P[-1]
            S.tube([(A[0], h - .03, A[1]), (B[0], h - .03, B[1])], .021, m, n=6, caps=False)
            for i in range(k):
                q, r = P[i], P[i + 1]
                S.wire((q[0], q[1]), (r[0], r[1]), .06, h - .03, t0 + (t1 - t0) * i / k)
            with S.of(lod=1):
                S.tube([(A[0], .1, A[1]), (B[0], .1, B[1])], .006, b, n=3, caps=False)
                if arms:
                    for u in (.35, .68, 1.0):
                        S.tube([(A[0] + n[0] * .32 * u, h + .34 * u, A[1] + n[1] * .32 * u), (B[0] + n[0] * .32 * u, h + .34 * u, B[1] + n[1] * .32 * u)], .005, b, n=3, caps=False)
            if solid:
                with S.at((A[0] + B[0]) / 2, 0, (A[1] + B[1]) / 2, math.atan2(-d[1], d[0])):
                    S.solid(-(t1 - t0) / 2, 0, -.05, (t1 - t0) / 2, h + .25, .05, 'grate')
        s0 += L


def gate_leaf(S, x, z, a, w=3.4, h=2.1):
    """울타리의 문짝 하나(돌쩌귀가 x, z)."""
    m = S.mat('metal', '6f7a62', rough=.7, metal=.3)
    with S.at(x, 0, z, a):
        for q in ([(0, .1, 0), (0, h, 0)], [(w, .1, 0), (w, h, 0)], [(0, h, 0), (w, h, 0)], [(0, .12, 0), (w, .12, 0)], [(0, h * .52, 0), (w, h * .52, 0)], [(0, .12, 0), (w, h, 0)]):
            S.tube(q, .026, m, n=6)
        S.wire((0, 0), (w, 0), .12, h, 0, local=True)
        S.solid(0, 0, -.05, w, h, .05, 'grate')


def barrier_arm(S, x, z, a, w=6.4, up=.0):
    """들어 올리는 차단봉."""
    y = S.mat('metal', 'c9a62c', rough=.7)
    r, t = S.mat('metal', 'b03427', rough=.6), S.mat('metal', 'dcdad0', rough=.6)
    with S.at(x, 0, z, a):
        S.box(-.2, 0, -.18, .2, 1.05, .18, y, b=.02)
        S.solid(-.2, 0, -.18, .2, 1.05, .18, 'metal')
        with S.at(0, .95, .24, R=turn('z', up)):
            k = 10
            for i in range(k):
                S.box(-.5 + (w + .5) * i / k, -.05, -.03, -.5 + (w + .5) * (i + 1) / k, .05, .03, r if i % 2 else t, skip='xX' if 0 < i < k - 1 else '')
            S.box(-1.0, -.14, -.08, -.5, .14, .08, S.mat('metal', '4d5150', rough=.8), b=.02)
        S.box(w - .1, 0, .18, w + .1, .88, .30, y, b=.01)


def guard_box(S, rng, x, z, a=0.0):
    """위병 초소: 네모난 작은 방, 큰 창, 납작한 지붕."""
    w, d, h = 1.25, 1.25, 2.55
    m, b = S.mat('plaster', 'd9d6ca'), S.mat('plaster', BAND)
    with S.at(x, 0, z, a):
        S.box(-w - .12, 0, -d - .12, w + .12, .14, d + .12, S.mat('concrete', 'a9a598'), b=.02, skip='y')
        for nm, q in (('f', 0), ('r', PI / 2), ('b', PI), ('l', -PI / 2)):
            with S.at(0, 0, 0, q), S.at(0, 0, d):
                hs = [(-.8, 1.05, 1.6, 1.05, 'slide' if rng.random() > .35 else 'broken')] if nm != 'b' else [(-.45, .14, .9, 2.0, 'steel')]
                wall(S, -w, w, .14, h, m, hs, rng, reveal=.08)
                S.box(-w, .14, 0, w, .5, .02, b, skip='z', b=.004)
        S.box(-w - .45, h, -d - .45, w + .45, h + .16, d + .75, S.mat('concrete', 'c4c0b4'), b=.03)
        S.solid(-w, 0, -d, w, h + .16, d, 'concrete')
        lamp_box(S, 0, h - .22, d, w=.3)


# ---------------------------------------------------------------- 생활관, 급수탑, 차고
def barracks(S, rng, X=18.0, Z=5.6, roofc='4c6a86', sign='barrack', broken=.22):
    block(S, rng, X, Z, 2, 3.2, .5, bay=3.6, broken=broken, roof='hip', roofc=roofc, doors=[('f', 0, 2.6, 2.55, 'glassdoor'), ('r', 0, 1.1, 2.15, 'steel'), ('l', 0, 1.1, 2.15, 'steel'), ('b', 7.2, 1.1, 2.15, 'steel')])
    conc, cope = S.mat('concrete', 'a9a598'), S.mat('concrete', 'bdb8aa')
    k = S.mat('burnt', '1c1b1a')
    S.poly([(-1.3, .5, Z - .5), (1.3, .5, Z - .5), (1.3, 3.05, Z - .5), (-1.3, 3.05, Z - .5)], k)
    S.box(-2.6, 3.18, Z, 2.6, 3.42, Z + 2.2, cope, b=.02, skip='z')
    S.solid(-2.6, 3.18, Z, 2.6, 3.42, Z + 2.2, 'concrete')
    for x in (-2.35, 2.35):
        S.box(x - .13, 0, Z + 1.85, x + .13, 3.18, Z + 2.1, S.mat('plaster', PALE), b=.012, skip='yY')
        S.solid(x - .13, 0, Z + 1.85, x + .13, 3.18, Z + 2.1, 'concrete')
    if sign:
        S.sign(sign, 0, 3.72, Z + .06, 2.4, .54)
    S.box(-2.6, 0, Z, 2.6, .5, Z + 1.6, conc, skip='yz', b=.02)
    S.solid(-2.6, 0, Z, 2.6, .5, Z + 1.6, 'concrete')
    with S.at(0, 0, Z + 1.6):
        stairs(S, -2.6, 2.6, 0, 2, .167, .32, conc)
    # 바깥 철계단(2층의 비상문)
    st = S.mat('metal', '7b8a84', rough=.8, metal=.3)
    with S.at(X, 0, 0, PI / 2):
        S.box(-1.4, 3.55, .0, 2.6, 3.62, 1.2, st)
        S.solid(-1.4, 3.5, 0, 2.6, 3.62, 1.2, 'steel')
        rail(S, [(-1.35, 3.62, 1.15), (.6, 3.62, 1.15), (2.55, 3.62, 1.15), (2.55, 3.62, .1)], 1.0)
        for x in (-1.3, 2.5):
            S.box(x - .05, 0, 1.05, x + .05, 3.55, 1.15, st, skip='yY')
        with S.at(0, 0, .62, -PI / 2):
            steel_stair(S, 0, 0, 6.2, 3.62, 1.42, 1.05, st)
        S.poly([(-.5, 3.7, .012), (.5, 3.7, .012), (.5, 5.75, .012), (-.5, 5.75, .012)], S.mat('metal', '6d7f86', rough=.8))
    for x in (-14.2, -7.0, 6.6, 13.6):
        S.prop('exterior_aircon_unit', x, .02, Z + .42, 0, solid='metal')
        S.prop('exterior_aircon_unit', x + 1.3, .02, -Z - .42, PI, solid='metal')
    S.prop('utility_box_02', X - 1.6, 0, -Z - .34, PI, solid='metal')
    S.prop('small_lpg_tank', -X + 1.2, 0, -Z - .35, .3)
    S.prop('small_lpg_tank', -X + 1.75, 0, -Z - .33, 1.3)
    S.sign('pock2', -9.6, 2.4, Z + .075, 1.6, 1.6)
    S.sign('pock1', 4.0, 1.4, Z + .075, 1.3, 1.3)


def water_tower(S, rng):
    m = S.mat('metal', '8d9396', rough=.7, metal=.4)
    t = S.mat('metal', 'c6c8c0', rough=.7, metal=.1)
    c = S.mat('concrete', 'a9a598')
    n = 6
    A = [2 * PI * i / n for i in range(n)]

    def P(a, y):
        r = 4.0 + (2.9 - 4.0) * y / 18
        return np.array([r * math.cos(a), y, r * math.sin(a)])
    for a in A:
        S.tube([P(a, 0), P(a, 18.2)], .15, m, n=10, caps=False)
        p = P(a, 0)
        S.box(p[0] - .5, 0, p[2] - .5, p[0] + .5, .45, p[2] + .5, c, b=.04, skip='y')
        S.solid(p[0] - .5, 0, p[2] - .5, p[0] + .5, .45, p[2] + .5, 'concrete')
        S.solid(p[0] - .2, 0, p[2] - .2, p[0] + .2, 5, p[2] + .2, 'steel')
    for i, y in enumerate((4.5, 9.0, 13.5)):
        for j in range(n):
            a, b = A[j], A[(j + 1) % n]
            S.tube([P(a, y), P(b, y)], .07, m, n=6, caps=False)
            with S.of(lod=1):
                S.tube([P(a, y - 4.5 + .4), P(b, y)], .028, m, n=5, caps=False)
                S.tube([P(b, y - 4.5 + .4), P(a, y)], .028, m, n=5, caps=False)
    S.cyl(0, 0, 0, .5, 18.2, m, n=16, caps='')
    S.solid(-.5, 0, -.5, .5, 18, .5, 'steel')
    S.lathe([(.5, 17.4), (3.4, 18.2), (4.5, 19.6), (4.6, 20.4), (4.6, 23.2), (4.4, 23.9), (3.2, 24.7), (0.02, 25.3)], t, n=36)
    S.lathe([(4.64, 21.3), (4.64, 22.2)], S.mat('metal', '3d5f88', rough=.8), n=36)
    R = [(5.4 * math.cos(q), 19.5, 5.4 * math.sin(q)) for q in np.linspace(0, 2 * PI, 25)[:-1]]
    S.lathe([(4.3, 19.42), (5.5, 19.42), (5.5, 19.5), (4.3, 19.5)], m, n=36, smooth=False)
    rail(S, R, 1.0, True)
    with S.at(4.1, 0, 0, PI / 2):
        ladder(S, 0, .5, 19.6, .1)
    with S.of(lod=1):
        S.lathe([(0, .12), (.1, .08), (.13, 0)][::-1], S.mat('metal', 'c03a2c', rough=.9, kind=LAMP), n=10, c=(0, 25.35, 0))


def garage(S, rng):
    """수송대 차고: 세 칸, 문이 셋 다 올라가 있고 안은 얕은 어둠. 12 x 7 m."""
    X, Z, H = 6.6, 3.8, 3.9
    m, c = S.mat('plaster', 'cbc7b6'), S.mat('concrete', 'a9a598')
    k, sh = S.mat('plaster', '8f8d84'), S.mat('corrugated', '7d8a86')
    S.box(-X, -.2, -Z, X, .13, Z + .7, S.mat('concrete', '9b978b'), skip='y', b=.02)            # 시멘트 바닥(0.12보다 높아야 풀이 나지 않음)
    S.solid(-X, 0, -Z, X, .13, Z + .7, 'floor')
    for a, hw, d in ((PI / 2, Z, X), (PI, X, Z), (-PI / 2, Z, X)):
        with S.at(0, 0, 0, a), S.at(0, 0, d):
            hs = [(-1.0, 1.7, 2.0, .9, 'open')] if a != PI else [(-5.2, 2.2, 1.6, .8, 'slide'), (-.8, 2.2, 1.6, .8, 'open'), (3.6, 2.2, 1.6, .8, 'slide')]
            wall(S, -hw, hw, 0, H, m, hs, rng, back=k, two=True)
            wall_solid(S, -hw, hw, 0, H, hs)
            S.box(-hw, 0, 0, hw, .5, .04, c, skip='z', b=.01)
    with S.at(0, 0, Z):
        for x in (-6.5, -2.2, 2.2, 6.5):
            S.box(max(-X, x - .24), 0, -.34, min(X, x + .24), H, 0, m, b=.02, skip='y')
            S.solid(max(-X, x - .24), 0, -.34, min(X, x + .24), H, 0, 'concrete')
        S.box(-X, 3.2, -.26, X, H, .02, m, skip='Y')
        for x in (-4.35, 0, 4.35):
            S.box(x - 1.95, 2.86, -.24, x + 1.95, 3.24, -.08, sh, b=.05)
    S.box(-X - .35, H, -Z - .35, X + .35, H + .22, Z + .75, S.mat('concrete', 'bdb8aa'), b=.03)
    S.solid(-X - .3, H, -Z - .3, X + .3, H + .22, Z + .7, 'concrete')
    S.poly([(-X, H - .01, -Z), (X, H - .01, -Z), (X, H - .01, Z), (-X, H - .01, Z)], k)
    S.sign('motor', 0, H - .32, Z + .03, 1.9, .5)
    S.room(-X + .1, -.05, -Z + .1, X - .1, H, Z - .3)
    for x in (-4.35, 4.35):
        striplight(S, x, H - .01, -.6)
    # 공구와 드럼통
    b = S.mat('wood', '7a6248')
    S.box(-5.9, .82, -3.4, -2.7, .9, -2.7, b, b=.01)
    for x in (-5.8, -2.9):
        S.box(x, 0, -3.35, x + .1, .82, -2.75, b, skip='yY')
    S.solid(-5.9, 0, -3.4, -2.7, .9, -2.7, 'wood')
    S.prop('metal_tool_chest', -4.9, .9, -3.05, 0)
    S.prop('metal_tool_chest', -.9, 0, -3.2, 0, solid='metal')
    S.prop('Barrel_01', 1.0, 0, -3.1, .3, solid='metal')
    S.prop('Barrel_01', 1.65, 0, -3.2, 1.3, solid='metal')
    S.prop('old_military_compressor', 4.9, 0, -2.2, .5, solid='metal')
    for i in range(4):
        S.prop('old_tyre', 2.7, .09 + i * .165, -3.05, i * .7, R=turn('y', i * .7) @ turn('x', PI / 2))
    S.solid(2.38, 0, -3.36, 3.02, .72, -2.74, 'rubber')
    S.prop('hand_truck', -1.9, 0, -3.0, .2)


# ---------------------------------------------------------------- 탄약고
def magazine(S, rng, n, W=9.6, H=5.4, D=17.0):
    """흙을 덮은 탄약고 하나: 앞의 콘크리트 벽과 두 짝 철문, 뒤로 풀 덮인 언덕. 벽의 겉이 z = 0."""
    conc, dark = S.mat('concrete', 'a8a294'), S.mat('concrete', '98938a')
    # 앞벽: 가운데가 높고 옆이 비스듬히 내려감
    pr = [(-W - 1.4, 0), (W + 1.4, 0), (W + 1.4, 1.1), (W * .62, H + .7), (-W * .62, H + .7), (-W - 1.4, 1.1)]
    dw, dh = 1.75, 3.35
    # 문 자리를 비우려고 셋으로 나눔
    S.prism([(-W - 1.4, 0), (-dw, 0), (-dw, H + .7), (-W * .62, H + .7), (-W - 1.4, 1.1)], -.55, 0, conc, ax='z')
    S.prism([(dw, 0), (W + 1.4, 0), (W + 1.4, 1.1), (W * .62, H + .7), (dw, H + .7)], -.55, 0, conc, ax='z')
    S.box(-dw, dh, -.55, dw, H + .7, 0, conc, skip='xX')
    del pr
    # 갓돌
    cope = S.mat('concrete', 'bbb5a6')
    q = [(-W - 1.45, 1.1), (-W * .62, H + .7), (W * .62, H + .7), (W + 1.45, 1.1)]
    for (x0, y0), (x1, y1) in zip(q, q[1:]):
        S.prism([(x0, y0 - .02), (x1, y1 - .02), (x1, y1 + .16), (x0, y0 + .16)], -.62, .09, cope, ax='z')
    # 문틀과 문
    fr = S.mat('concrete', 'b9b3a4')
    for s in (-1, 1):
        S.box(s * dw, 0, 0, s * (dw + .32), dh + .32, .16, fr, b=.02, skip='yz')
    S.box(-dw, dh, 0, dw, dh + .32, .16, fr, b=.02, skip='zxX')
    d = S.mat('metal', '56604a', rough=.85, metal=.15)
    f = S.mat('metal', '474f3c', rough=.85, metal=.15)
    for s in (-1, 1):
        x0, x1 = sorted((s * .012, s * (dw - .01)))
        S.box(x0, .04, -.30, x1, dh - .02, -.16, d, b=.012)
        with S.of(lod=1):
            for y in (.35, 1.2, 2.1, 3.0):
                S.box(x0 + .08, y - .05, -.16, x1 - .08, y + .05, -.10, f, skip='z', b=.01)
            for x in (x0 + .12, x1 - .12):
                S.box(x - .05, .12, -.16, x + .05, dh - .1, -.105, f, skip='z', b=.01)
            for y in (.7, 2.6):
                S.cyl(s * (dw - .03), y - .13, -.12, .05, y + .13, f, n=10)
    with S.of(lod=1):
        S.tube([(-.55, 1.42, -.09), (.55, 1.42, -.09)], .028, f, n=8)
        S.box(-.09, 1.30, -.13, .09, 1.52, -.05, S.mat('metal', 'a58f4c', rough=.5, metal=.8), b=.015)
    S.poly([(-dw, 0, -.4), (dw, 0, -.4), (dw, dh, -.4), (-dw, dh, -.4)], S.mat('burnt', '171615'))
    S.solid(-W - 1.4, 0, -.55, -dw, H * .8, 0, 'concrete')
    S.solid(dw, 0, -.55, W + 1.4, H * .8, 0, 'concrete')
    S.solid(-dw, 0, -.55, dw, H + .7, -.16, 'steel')
    S.solid(-W * .62, H * .8, -.55, W * .62, H + .7, 0, 'concrete')
    S.sign(f'store{n}', 0, dh + 1.3, .012, 1.15, 1.15)
    S.sign('ammo', -dw - 1.6, 1.9, .012, 1.5, 1.0)
    S.sign('smoke', dw + 1.1, 2.1, .012, .6, .6)
    S.sign('fire', dw + 1.9, 2.1, .012, .6, .6)
    S.sign('stain', 4.6, 3.2, .014, 3.0, 2.6)
    S.sign('pock1', -4.2, 3.6, .014, 1.4, 1.4)
    S.sign('pock3', 3.1, 1.2, .014, 1.3, .95)
    lamp_box(S, 0, dh + .42, .0)
    S.prop('korean_fire_extinguisher_01', dw + .6, 0, .3, .2)
    S.prop('korean_fire_extinguisher_01', dw + .95, 0, .3, -.2)
    # 흙언덕
    g = S.mat('grass', '55572a')
    zs = [-.5, -3, -6, -9, -12, D * -.86, -D - 1.6]
    rows = []
    for i, z in enumerate(zs):
        k = 1 - max(0, (-z - 9) / (D + 1.6 - 9)) ** 2.1
        q = arc(W + 1.25 - .4 * (1 - k), H + .45, .9, 22) * [1, 1]
        q = np.stack([q[:, 0] * (.86 + .14 * k), q[:, 1] * max(k, 0) + rng.normal(0, .05, len(q)) * (q[:, 1] > .5)], 1)
        rows.append(q * [1, .9 if i == 0 else 1] - [0, .05])          # (맨 앞은 앞벽의 비스듬한 어깨 뒤로 숨게 낮춤)
    vault(S, rows, zs, g)
    mound(S, rows, zs, 'dirt')
    # 환기통
    v = S.mat('metal', '8f9690', rough=.7, metal=.4)
    for z in (-6.0, -12.0):
        S.cyl(0, H - .4 if z > -9 else H - 1.4, z, .22, H + 1.05 if z > -9 else H + .2, v, n=14)
        y = H + 1.05 if z > -9 else H + .2
        S.lathe([(.22, 0), (.42, .02), (.42, .16), (.05, .34)], v, n=16, c=(0, y, z))
    S.cyl(W * .5, H + .7, -.3, .03, H + 4.6, v, n=8, r1=.012)


def blast_wall(S, rng, L=12.0, h=3.0):
    """탄약고 앞의 방폭벽: 흙을 비스듬히 기댄 콘크리트 벽. 벽이 -z 쪽, 흙이 +z 쪽."""
    c = S.mat('concrete', 'aca698')
    S.box(-L / 2, 0, -.2, L / 2, h, .2, c, b=.03, skip='y')
    S.box(-L / 2 - .05, h, -.27, L / 2 + .05, h + .12, .27, S.mat('concrete', 'bdb7a8'), b=.02)
    for x in np.arange(-L / 2 + 1.5, L / 2, 3.0):
        S.box(x - .18, 0, -.52, x + .18, h * .82, -.2, c, b=.03, skip='yZ')
    g = S.mat('grass', '5a5a2c')
    rows = []                              # (흙은 양 끝으로도 비스듬히 흘러내림)
    xs = np.r_[-L / 2 - 2.1, -L / 2 - 1.4, -L / 2 - .6, np.linspace(-L / 2 + .3, L / 2 - .3, 7), L / 2 + .6, L / 2 + 1.4, L / 2 + 2.1]
    for t in np.linspace(0, 1, 7):
        row = []
        for x in xs:
            e = np.clip((L / 2 + 2.1 - abs(x)) / 2.4, 0, 1)                    # 끝에서 0
            e = 1 - (1 - e) ** 1.6
            row.append((x + rng.normal(0, .04) * (0 < t < 1), max(-.06, (h - .45) * (1 - t) ** 1.15 * e + rng.normal(0, .03) * (0 < t < 1) - .06 * (t == 1 or e == 0)), .2 + t * 3.2 * (.35 + .65 * e)))
        rows.append(row)
    S.skin(rows, g, close=False, flip=True)
    top = rows[0]                          # (벽의 끝보다 밖으로 흘러내린 흙의 등)
    for a, b in zip(top, top[1:]):
        if max(abs(a[0]), abs(b[0])) > L / 2 - .3:
            S.poly([(b[0], -.06, .2), (a[0], -.06, .2), (a[0], max(-.06, a[1]), .2), (b[0], max(-.06, b[1]), .2)], g)
    S.solid(-L / 2, 0, -.2, L / 2, h, .2, 'concrete')
    for y0, y1, z in ((0, .8, 2.5), (.8, 1.7, 1.6), (1.7, h - .5, .8)):
        S.solid(-L / 2, y0, .2, L / 2, y1, z, 'dirt')
    for s in (-1, 1):                      # (양 끝으로 흘러내린 흙)
        S.solid(*sorted((s * L / 2, s * (L / 2 + .95)))[:1], 0, .05, sorted((s * L / 2, s * (L / 2 + .95)))[1], 1.5, 1.2, 'dirt')
    S.sign('noentry', -L / 2 + 1.5, 1.7, -.214, 1.3, .87, PI)
    S.sign('pock2', 1.8, 1.5, -.214, 1.5, 1.5, PI)
    S.sign('scorch2', L / 2 - 2.2, 1.0, -.213, 3.4, 2.6, PI)


# ---------------------------------------------------------------- 레이더
def ico(sub):
    t = (1 + 5 ** .5) / 2
    v = [np.array(q, float) / np.linalg.norm(q) for q in ((-1, t, 0), (1, t, 0), (-1, -t, 0), (1, -t, 0), (0, -1, t), (0, 1, t), (0, -1, -t), (0, 1, -t), (t, 0, -1), (t, 0, 1), (-t, 0, -1), (-t, 0, 1))]
    f = [(0, 11, 5), (0, 5, 1), (0, 1, 7), (0, 7, 10), (0, 10, 11), (1, 5, 9), (5, 11, 4), (11, 10, 2), (10, 7, 6), (7, 1, 8), (3, 9, 4), (3, 4, 2), (3, 2, 6), (3, 6, 8), (3, 8, 9), (4, 9, 5), (2, 4, 11), (6, 2, 10), (8, 6, 7), (9, 8, 1)]
    for _ in range(sub):
        g, mid = [], {}

        def m(a, b):
            k = (min(a, b), max(a, b))
            if k not in mid:
                mid[k] = len(v)
                q = v[a] + v[b]
                v.append(q / np.linalg.norm(q))
            return mid[k]
        for a, b, c in f:
            x, y, z = m(a, b), m(b, c), m(c, a)
            g += [(a, x, z), (b, y, x), (c, z, y), (x, y, z)]
        f = g
    return np.array(v), f


def radome(S, rng, c, r):
    """돔: 세모난 판을 이어 붙인 하얀 공."""
    v, F = ico(2)
    w = [S.mat('plaster', q, rough=.62) for q in ('dcdcd4', 'd3d4cc', 'e2e1d8', 'cfcfc6')]
    seam = S.mat('metal', '9da19a', rough=.8)
    c = np.array(c, float)
    edges = set()
    for a, b, d in F:
        n = v[a] + v[b] + v[d]
        n /= np.linalg.norm(n)
        if n[1] < -.86:
            continue
        p = [c + v[i] * r for i in (a, b, d)]
        if np.dot(np.cross(p[1] - p[0], p[2] - p[0]), n) < 0:
            p = p[::-1]
            a, d = d, a
        S.tris([p], [[v[a], v[b], v[d]]], [S.lay(p, n)], w[rng.integers(4)])
        for e in ((a, b), (b, d), (d, a)):
            edges.add((min(e), max(e)))
    with S.of(lod=1):
        for a, b in edges:
            if v[a][1] > -.86 and v[b][1] > -.86:
                S.tube([c + v[a] * (r + .005), c + (v[a] + v[b]) / np.linalg.norm(v[a] + v[b]) * (r + .012), c + v[b] * (r + .005)], .035, seam, n=4, caps=False)


def radar(S, rng):
    """레이더 건물: 3층 높이의 네모난 받침, 바깥 계단, 그 위의 둥근 돔(가운데 y 15.4, 반지름 5.6)."""
    X, H = 6.0, 9.4
    wm, conc, cope = S.mat('plaster', 'd0cdc0'), S.mat('concrete', 'a9a598'), S.mat('concrete', 'bdb8aa')
    band = S.mat('plaster', BAND)
    for nm, a in (('f', 0), ('r', PI / 2), ('b', PI), ('l', -PI / 2)):
        with S.at(0, 0, 0, a), S.at(0, 0, X):
            hs = [(-4.4, 1.5, 1.7, 1.2, 'slide'), (2.6, 1.5, 1.7, 1.2, 'broken' if nm == 'l' else 'slide'), (-4.4, 4.6, 1.7, 1.2, 'slide'), (-.85, 4.6, 1.7, 1.2, 'broken' if nm == 'f' else 'slide'), (2.6, 4.6, 1.7, 1.2, 'slide')]
            if nm == 'f':
                hs.append((-1.0, .35, 2.0, 2.4, 'steel', '5d7078', 2))
            elif nm == 'b':
                hs = [(-1.2, 1.5, 2.4, .8, 'slide')]
            wall(S, -X, X, .35, H, wm, hs, rng, rows=(.9, 6.4))
            for y in (3.35, 6.35):
                S.box(-X, y, 0, X, y + .28, .045, band, skip='z', b=.008)
            for x in (-X, X - .3):
                S.box(x, .35, 0, x + .3, H, .08, conc, b=.01, skip='zy')
            S.box(-X - .05, -.2, 0, X + .05, .8, .06, conc, skip='zy', b=.01)
    S.box(-X - .95, H, -X - .95, X + .95, H + .42, X + .95, cope, b=.03)
    S.solid(-X, 0, -X, X, H, X, 'concrete')
    S.solid(-X - .95, H, -X - .95, X + .95, H + .42, X + .95, 'concrete')
    y = H + .42
    e = X + .8
    P = [(-e, y, -e), (0, y, -e), (e, y, -e), (e, y, 0), (e, y, e), (0, y, e), (-e, y, e), (-e, y, 2.2)]
    rail(S, P)
    S.cyl(0, y, 0, 4.25, y + 1.2, S.mat('metal', '8d9290', rough=.8, metal=.1), n=36, caps='')
    S.solid(-3.6, y, -3.6, 3.6, y + 6, 3.6, 'plaster')
    radome(S, rng, (0, 15.4, 0), 5.6)
    # 바깥 계단: 옆벽을 따라 두 번 꺾임
    st = S.mat('metal', '77857f', rough=.8, metal=.3)
    with S.at(-X - .95, 0, 0):
        steel_stair(S, -.15, 0, 5.4, 4.7, -1.6, 1.0, st)
        S.box(-.7, 4.62, -3.0, 1.0, 4.7, -1.6, st)
        S.solid(-.7, 4.5, -3.0, 1.0, 4.7, -1.6, 'steel')
        rail(S, [(-.65, 4.7, -1.6), (-.65, 4.7, -2.95), (.9, 4.7, -2.95)])
        for z in (-1.7, -2.9):
            S.tube([(-.6, 0, z), (-.6, 4.62, z)], .05, st, n=8, caps=False)
    ladder(S, -4.2, 0, y + 1.0, X + .95 - .12)
    S.sign('radar', 0, 3.0, X + .11, 2.6, 1.0)
    lamp_box(S, 0, 3.72, X)                          # (간판을 비추는 등은 간판 위에)
    with S.of(lod=1):
        for x in (-2.6, -2.45, -2.3):
            S.tube([(x, 1.72, X + .05), (x, 9.3, X + .05)], .03, S.mat('metal', '8b908c', rough=.8), n=6)
    switch_box(S, -2.45, .92, X)                     # 통신병이 레이더를 다시 켜는 전기함(mates.gd의 BOX가 그 앞자리)
    S.sign('pock2', 3.6, 3.9, X + .06, 1.7, 1.7)
    S.sign('scorch1', -3.4, 6.3, X + .055, 3.6, 2.4)
    with S.at(0, 0, X):
        stairs(S, -1.3, 1.3, 0, 2, .175, .3, conc)


def cabin(S, rng, tint='6a7354'):
    """레이더 옆의 궤짝 방(컨테이너) 하나: 6 x 2.4 x 2.6 m, 받침 위."""
    m = S.mat('corrugated', tint, scale=.7)
    f = S.mat('metal', tint, rough=.9)
    X, Z, y0, y1 = 3.0, 1.2, .35, 2.95
    S.box(-X, y0, -Z, X, y1, Z, m, b=.02)
    for x in (-X, X):
        for z in (-Z, Z):
            S.box(x - .07, y0 - .02, z - .07, x + .07, y1 + .02, z + .07, f, b=.012)
    for y in (y0, y1):
        for z in (-Z, Z):
            S.box(-X, y - .06, z - .05, X, y + .06, z + .05, f, b=.01, skip='xX')
        for x in (-X, X):
            S.box(x - .05, y - .06, -Z, x + .05, y + .06, Z, f, b=.01, skip='zZ')
    c = S.mat('concrete', 'a29d90')
    for x in (-2.5, 0, 2.5):
        for z in (-.9, .9):
            S.box(x - .22, 0, z - .22, x + .22, y0 - .02, z + .22, c, b=.02, skip='y')
    with S.at(0, 0, Z + .02):
        steel_door(S, 1.1, y0 + .05, .95, 2.05, .06, tint='59624a')
        S.box(.9, 0, .02, 2.25, y0, .8, S.mat('metal', '6d736c', rough=.8, metal=.3), b=.01, skip='y')
        S.solid(.9, 0, .02, 2.25, y0, .8, 'steel')
        with S.of(lod=1):
            S.box(-2.3, 1.6, .0, -1.0, 2.3, .05, S.mat('metal', '4f5746', rough=.9), b=.01, skip='z')
            for i in range(7):
                S.box(-2.25, 1.66 + i * .09, .05, -1.05, 1.70 + i * .09, .075, f, skip='z')
    S.prop('exterior_aircon_unit', -X - .25, y0, .1, -PI / 2)
    S.solid(-X, 0, -Z, X, y1, Z, 'metal')
    S.sign('noentry', -.1, 1.9, Z + .035, .9, .6)


# ---------------------------------------------------------------- 엄체호
def shelter(S, rng, n, stuff=0):
    """비행기 한 대가 드는 콘크리트 굴: 앞(+z)이 트이고 뒤에 작은 철문. 안너비 18.4, 안높이 7.8, 길이 31."""
    conc, din = S.mat('concrete', 'a7a193'), S.mat('concrete', 'b4afa2')
    rib = S.mat('concrete', 'a19c8f')
    g = S.mat('grass', '53552a')
    dirt = S.mat('dirt', '6b5b46')
    I = arc(9.2, 7.8, .82, 26)
    zf, zb = 15.0, -15.0
    # 앞의 두꺼운 테
    O = arc(11.0, 9.0, .82, 26)
    zs = [zf, zf - 1.6, zf - 3.2]
    vault(S, [O, O, O], zs, conc)
    ring_face(S, O, I, zf, conc, 1)
    O2 = arc(11.5, 9.5, .82, 26)
    vault(S, [O2, O2], [zf - .5, zf - 1.1], conc)
    ring_face(S, O2, O, zf - .5, conc, 1)
    ring_face(S, O2, O, zf - 1.1, conc, -1)
    # 흙과 풀로 덮은 등
    rows, zz = [], [zf - 3.0, 9, 5, 1, -3, -7, -11, zb - .6]
    for i, z in enumerate(zz):
        k = 1 + .10 * min(1, i / 3)
        q = arc(11.4 * k, 9.4, .84, 26)
        q[:, 1] += rng.normal(0, .06, len(q)) * (q[:, 1] > 1)
        rows.append(q - [0, .06])
    vault(S, rows, zz, g)
    ring_face(S, rows[0], O, zf - 3.0, dirt, 1)
    # 뒷벽: 콘크리트, 가운데에 배기 창살, 옆에 사람 문
    B = arc(12.75, 9.55, .84, 26)          # (흙등의 끝을 가리게 조금 크게)
    dx, dw, dh = 6.5, 1.3, 2.25
    for sg, z, mm, W_ in ((-1, zb - .8, conc, B), (1, zb, din, I)):
        top = lambda x, W_=W_: float(np.interp(x, W_[:, 0], W_[:, 1]))
        xs = sorted({float(x) for x in W_[:, 0]} | {dx - dw / 2, dx + dw / 2})
        for a, b in zip(xs, xs[1:]):
            y0 = dh if dx - dw / 2 <= (a + b) / 2 <= dx + dw / 2 else 0
            q = [(a, y0, z), (b, y0, z), (b, max(y0, top(b)), z), (a, max(y0, top(a)), z)]
            S.poly(q if sg > 0 else q[::-1], mm)
    vault(S, [B, B], [zb - .5, zb - .8], conc)
    ring_face(S, B, arc(12.3, 9.1, .84, 26), zb - .5, conc, 1)
    for q in ([(dx - dw / 2, 0, zb), (dx - dw / 2, 0, zb - .8), (dx - dw / 2, dh, zb - .8), (dx - dw / 2, dh, zb)], [(dx + dw / 2, 0, zb - .8), (dx + dw / 2, 0, zb), (dx + dw / 2, dh, zb), (dx + dw / 2, dh, zb - .8)],
              [(dx - dw / 2, dh, zb - .8), (dx + dw / 2, dh, zb - .8), (dx + dw / 2, dh, zb), (dx - dw / 2, dh, zb)]):
        S.poly(q, conc)
    f = S.mat('metal', '6d776a', rough=.8, metal=.2)
    for a in ((dx - dw / 2, 0, dx - dw / 2 + .07, dh), (dx + dw / 2 - .07, 0, dx + dw / 2, dh), (dx - dw / 2, dh - .07, dx + dw / 2, dh)):
        S.box(a[0], a[1], zb - .5, a[2], a[3], zb - .38, f)
    with S.at(dx + dw / 2 - .05, 0, zb - .82, PI + 1.25):          # 밖으로 열어 둔 문짝
        S.box(-1.15, .02, -.03, 0, dh - .06, .03, f, b=.006)
    dk = S.mat('metal', '3a3e3a', rough=.9)
    S.box(-4.2, 1.6, zb, .6, 5.0, zb + .1, dk, skip='z', b=.02)
    with S.of(lod=1):
        for i in range(12):
            with S.at(-1.8, 1.8 + i * .27, zb + .12, R=turn('x', -.6)):
                S.box(-2.3, -.1, -.012, 2.3, .1, .012, S.mat('metal', '666c66', rough=.8))
    # 안벽과 갈비뼈
    zi = [zf, 14.3, 13.6, 12.9, 12.2, 11.5, 10.8, 10, 9.2, 8.4, 7.5, 6.5, 5, 3, -1, -5, -9, -12.5, zb]          # (해가 드는 앞쪽은 촘촘히: 빛의 가장자리가 톱니가 되지 않게)
    vault(S, [I] * len(zi), zi, din, inside=True)
    J = arc(8.98, 7.58, .82, 26)
    for z in (11.5, 7.5, 3.5, -.5, -4.5, -8.5, -12.5):
        vault(S, [J, J], [z + .22, z - .22], rib, inside=True)
        ring_face(S, I, J, z + .22, rib, 1)
        ring_face(S, I, J, z - .22, rib, -1)
    S.room(-9.4, -.05, zb, 9.4, 8.0, zf - 1.0)
    for z in (9.5, 1.5, -6.5):
        for s in (-1, 1):
            on = 1.0 if rng.random() < .62 else 0.0
            with S.at(s * 5.6, 6.05, z, R=turn('z', -s * .55)):
                S.box(-.12, -.02, -.8, .12, .06, .8, S.mat('metal', 'd5d6d2', rough=.7))
                S.tube([(0, -.045, -.75), (0, -.045, .75)], .02, S.mat('metal', 'f2f3ea' if on > .5 else 'b9bab4', rough=on, kind=LAMP), n=8)
            if on:
                S.lamp(s * 5.4, 5.85, z, 3.4)
    # 벽을 따라가는 관과 전선
    with S.of(lod=1):
        for y, c, r in ((2.3, '8f4038', .05), (2.55, '8c918c', .035), (2.7, '8c918c', .035)):
            x = -float(np.interp(y, I[:13, 1], -I[:13, 0])) + .12
            S.tube([(x, y, zf - 2), (x, y, zb + .1)], r, S.mat('metal', c, rough=.8), n=8, caps=False)
    # 밀어 여는 두 짝 철문
    d, d2 = S.mat('metal', '5c6552', rough=.85, metal=.15), S.mat('metal', '4e5645', rough=.85, metal=.15)
    for s in (-1, 1):
        a, b = sorted((s * 5.6, s * 14.4))
        S.box(a, .1, zf + .95, b, 7.6, zf + 1.3, d, b=.02)
        for i in range(5):
            x = s * (6.1 + i * 1.95)
            S.box(x - .1, .1, zf + 1.3, x + .1, 7.6, zf + 1.46, d2, skip='z', b=.02)
        for y in (.5, 2.8, 5.1, 7.3):
            S.box(a, y - .09, zf + 1.3, b, y + .09, zf + 1.42, d2, skip='zxX', b=.02)
        S.solid(a, 0, zf + .95, b, 7.6, zf + 1.46, 'steel')
        S.sign(f'shelter{n}', s * 9.0, 4.4, zf + 1.47, 2.6, 1.56)
        S.sign('scorch1' if s > 0 else 'pock2', s * 11.6, 2.2, zf + 1.312, 3.0 if s > 0 else 1.6, 2.6 if s > 0 else 1.6)
    S.box(-15, 0, zf + .7, 15, .06, zf + 1.6, S.mat('concrete', '8d897e'), skip='y')
    with S.of(lod=1):
        for z in (zf + 1.05, zf + 1.22):
            S.box(-14.8, .06, z - .025, 14.8, .10, z + .025, S.mat('metal', '6b6f70', rough=.5, metal=.8), skip='y')
    S.box(-14.6, 7.6, zf + .9, 14.6, 7.95, zf + 1.5, d2, b=.03)
    for s in (-1, 1):
        S.box(*sorted((s * 14.5, s * 14.9))[:1], 0, zf + .8, sorted((s * 14.5, s * 14.9))[1], 7.95, zf + 1.6, conc, b=.03, skip='y')
    # 부딪치는 상자: 굽은 벽을 계단처럼
    def half(y, q):
        return float(np.interp(y, q[:14, 1], -q[:14, 0]))
    for y0, y1 in ((0, 1.6), (1.6, 3.4), (3.4, 5.0), (5.0, 6.3)):
        a = half(min(7.7, y0 + (y1 - y0) * .6), I)
        for z0, z1, w in ((zf - 3, zf, 11.5), (4, zf - 3, 12.1), (zb, 4, 12.55)):          # (흙등은 뒤로 갈수록 벌어짐)
            b = min(w - .24, max(11.0, w * math.cos(math.asin(min(1, (y0 + 1.62) / 9.4) ** (1 / .84))) + .12))
            for s in (-1, 1):
                S.solid(*((s * a, y0, z0, s * b, y1, z1) if s > 0 else (-b, y0, z0, -a, y1, z1)), 'concrete')
    for y0, y1, w in ((6.3, 7.5, 9.6), (7.5, 8.5, 7.6), (8.5, 9.25, 4.6)):
        S.solid(-w, y0, zb, w, y1, zf, 'concrete')
    S.solid(-12.5, 0, zb - .8, dx - dw / 2, 7, zb, 'concrete')
    S.solid(dx + dw / 2, 0, zb - .8, 12.5, 7, zb, 'concrete')
    S.solid(dx - dw / 2, dh, zb - .8, dx + dw / 2, 7, zb, 'concrete')
    # 안의 것들
    for i, (nm, x, z, a, sd) in enumerate((('metal_tool_chest', -7.4, 6.0, PI / 2, 1), ('Barrel_01', -7.5, -11.0, .4, 1), ('Barrel_01', -7.6, -11.8, 1.4, 1), ('old_military_compressor', 7.0, 4.2, .1, 1), ('korean_fire_extinguisher_01', -8.1, 11.2, 1.4, 0),
                                           ('korean_fire_extinguisher_01', 8.1, 11.2, -1.4, 0), ('industrial_storage_cart', 7.0, -3.4, 1.5, 1), ('portable_generator', -7.2, 1.0, .3, 1), ('metal_jerrycan_green', -6.6, 1.9, .5, 0),
                                           ('hand_truck', 7.6, -8.6, -1.2, 0), ('wooden_military_crate', -7.0, -6.6, 1.6, 1), ('wooden_military_crate', -7.05, -6.5, 1.5, 0))):
        S.prop(nm, x, .46 if i == 11 else 0, z, a, solid='metal' if sd else None)
    S.solid(-7.6, .4, -7.2, -6.5, .92, -5.9, 'wood')


# ---------------------------------------------------------------- 관제탑
def octo(r, y, z=0.0, n=8, a0=None):
    a0 = PI / 8 if a0 is None else a0
    return [(r * math.cos(a0 - 2 * PI * i / n), y, z + r * math.sin(a0 - 2 * PI * i / n)) for i in range(n)]


def tower(S, rng):
    """관제탑: 두 층 건물 위로 선 여덟모 기둥, 둘레 난간, 비스듬한 유리방. 앞(+z)이 활주로 쪽."""
    wm, white, conc, cope = S.mat('plaster', IVORY), S.mat('plaster', 'dcd9ce'), S.mat('concrete', 'a9a598'), S.mat('concrete', 'bdb8aa')
    band = S.mat('plaster', BAND)
    steel = S.mat('metal', '8b9094', rough=.6, metal=.5)
    X, Z = 11.0, 5.8
    H = block(S, rng, X, Z, 2, 3.4, .5, bay=3.66, broken=.35, doors=[('f', -5.5, 2.6, 2.6, 'glassdoor'), ('b', 5.5, 1.1, 2.15, 'steel'), ('r', 0, 1.1, 2.15, 'steel')], top=.7)
    k = S.mat('burnt', '1c1b1a')
    S.poly([(-6.8, .5, Z - .5), (-4.2, .5, Z - .5), (-4.2, 3.1, Z - .5), (-6.8, 3.1, Z - .5)], k)
    S.box(-7.7, 3.22, Z, -3.3, 3.5, Z + 2.4, cope, b=.02, skip='z')
    S.solid(-7.7, 3.22, Z, -3.3, 3.5, Z + 2.4, 'concrete')
    for x in (-7.4, -3.6):
        S.cyl(x, 0, Z + 2.1, .13, 3.22, S.mat('plaster', PALE), n=14, caps='', solid='concrete')
    S.box(-7.7, 0, Z, -3.3, .5, Z + 1.7, conc, skip='yz', b=.02)
    S.solid(-7.7, 0, Z, -3.3, .5, Z + 1.7, 'concrete')
    with S.at(0, 0, Z + 1.7):
        stairs(S, -7.7, -3.3, 0, 2, .167, .32, conc)
    S.sign('tower', -5.5, 3.86, Z + .06, 2.6, .84)
    # 기둥
    c = -.5
    R = [octo(r, y, c) for r, y in ((3.5, H), (3.5, 14.0), (3.5, 20.4), (4.4, 21.2), (6.1, 22.6), (6.1, 23.3))]
    S.skin(R, white, smooth=False)
    S.poly(R[-1], S.mat('asphalt', '7d7f78'))
    for q, y in ((3.56, 10.6), (3.56, 14.0), (3.56, 17.4)):
        S.skin([octo(q, y - .15, c), octo(q, y + .15, c)], band, smooth=False)
        S.poly(octo(q, y + .15, c), band)
        S.poly(octo(q, y - .15, c)[::-1], band)
    S.solid(-3.3, H, c - 3.3, 3.3, 22.0, c + 3.3, 'concrete')
    S.solid(-5.6, 22.2, c - 5.6, 5.6, 23.3, c + 5.6, 'concrete')
    ap = 3.5 * math.cos(PI / 8)
    for a in (0, PI):
        with S.at(0, 0, c, a), S.at(0, 0, ap):
            S.box(-.9, H + .7, 0, .9, 20.2, .07, S.mat('plaster', '3f5f86'), skip='z', b=.01)
            for i in range(5):
                window(S, -.45, 8.9 + i * 2.35, .9, 1.3, .12, rng, 'fixed', sill=False)
    # 둘레 난간과 유리방
    rail(S, octo(5.9, 23.3, c, 16, PI / 16), 1.1, True)
    S.skin([octo(4.3, 23.3, c), octo(4.34, 24.2, c)], white, smooth=False)
    a, b = octo(4.36, 24.2, c), octo(5.08, 27.3, c)
    gl = S.mat('metal', '1b2226', rough=.31, kind=GLASS, scale=SPAN[LAYER['metal']])
    fr = S.mat('metal', 'd2d3cc', rough=.6, metal=.3)
    for i in range(8):
        j = (i + 1) % 8
        A, B, C, D = map(np.array, (a[i], a[j], b[j], b[i]))
        for t0, t1 in ((0, .5), (.5, 1)):
            q = [A + (B - A) * t0, A + (B - A) * t1, D + (C - D) * t1, D + (C - D) * t0]
            if i == 1 and t0 == 0 or i == 6:              # 깨져 나간 두 자리
                continue
            S.poly(q, gl, uv=[(0, 0), (1, 0), (1, 1), (0, 1)])
        S.tube([A, D], .09, fr, n=8, caps=False)
        S.tube([(A + B) / 2, (C + D) / 2], .045, fr, n=6, caps=False)
        S.tube([A, B], .07, fr, n=8, caps=False)
    S.poly(octo(4.3, 23.36, c), S.mat('tiles', '6c6a62'))
    S.poly(octo(5.0, 27.28, c)[::-1], S.mat('plaster', 'b9b7ae'))
    S.solid(-3.7, 23.3, c - 3.7, 3.7, 24.2, c + 3.7, 'concrete')
    S.solid(-4.4, 27.3, c - 4.4, 4.4, 28.5, c + 4.4, 'concrete')
    S.skin([octo(5.0, 27.3, c), octo(6.0, 27.5, c), octo(6.0, 28.1, c), octo(5.3, 28.5, c)], white, smooth=False)
    S.poly(octo(5.95, 27.5, c)[::-1], white)
    S.poly(octo(5.3, 28.5, c), S.mat('asphalt', '7d7f78'))
    # 방 안의 책상과 화면(밖에서 비쳐 보임)
    con = S.mat('metal', '4c5458', rough=.8)
    with S.of(lod=1):
        for i in (0, 2, 3, 5):
            an = PI / 8 - 2 * PI * (i + .5) / 8
            with S.at(3.2 * math.cos(an), 23.36, c + 3.2 * math.sin(an), PI / 2 - an):
                S.box(-1.1, 0, -.35, 1.1, .85, .35, con, b=.03)
                for x in (-.55, .45):
                    S.box(x - .28, .9, .02, x + .28, 1.3, .07, con, b=.01)
    # 지붕의 안테나, 접시, 빨간 등
    y = 28.5
    for q in ((2.4, 4.6, .55), (-2.9, 3.4, .5), (.4, 6.2, -1.5), (-1.2, 2.6, 3.3), (3.4, 2.2, -1.7)):
        S.tube([(q[0], y, q[2] + c), (q[0], y + q[1], q[2] + c)], .035, steel, n=6)
    for p, l in ((5.6, 1.4), (5.0, 1.0), (4.4, 1.6)):
        with S.of(lod=1):
            S.tube([(.4 - l / 2, y + p, -1.5 + c), (.4 + l / 2, y + p, -1.5 + c)], .012, steel, n=5)
    S.lathe([(1.0, 0), (1.05, .5), (.8, 1.1), (.4, 1.45), (0.02, 1.55)], S.mat('plaster', 'dcdcd4', rough=.6), n=20, c=(-1.6, y, c - 1.4))
    with S.at(1.7, y + 1.2, c + 1.8, R=turn('y', .5) @ turn('x', -.6)):
        S.lathe([(.02, 0), (.55, .10), (.95, .34)], S.mat('metal', 'd9dad6', rough=.8), n=22, ax='z')
        S.lathe([(.02, -.02), (.55, .08), (.95, .34)][::-1], S.mat('metal', 'c2c4c0', rough=.8), n=22, ax='z')
    S.tube([(1.7, y, c + 1.8), (1.7, y + 1.2, c + 1.8)], .05, steel, n=8)
    S.lathe([(.12, 0), (.14, .1), (.1, .2), (0.02, .24)], S.mat('metal', 'd0392a', rough=1, kind=LAMP), n=12, c=(.4, y + 6.2, c - 1.5))
    rail(S, octo(5.0, 28.5, c), .8, True)
    # 옥상의 실외기와 계단방
    S.box(4.4, H, -3.6, 8.2, H + 2.5, -.6, S.mat('plaster', PALE), skip='y')
    S.box(4.25, H + 2.5, -3.75, 8.35, H + 2.66, -.45, conc, b=.02)
    for x in (5.6, 7.4):
        S.box(x - .7, H + .1, 1.6, x + .7, H + 1.4, 2.7, S.mat('metal', 'c8c9c4', rough=.8), b=.02)
        with S.of(lod=1):
            S.cyl(x, H + 1.4, 2.15, .4, H + 1.45, S.mat('metal', '3c4144', rough=.8), n=18, caps='t')
    ladder(S, 2.0, H, 23.3, c + ap + .02)
    for x in (-9.2, 1.8, 9.2):
        S.prop('exterior_aircon_unit', x, .02, Z + .42, 0, solid='metal')
    for x in (-6.5, 1.0):
        S.prop('exterior_aircon_unit', x, .02, -Z - .42, PI, solid='metal')
    S.sign('pock2', 1.8, 2.8, Z + .075, 1.6, 1.6)
    S.sign('pock1', 7.4, 4.0, Z + .075, 1.4, 1.4)
    S.sign('scorch1', 7.6, 5.6, Z + .072, 5.0, 3.0)


# ---------------------------------------------------------------- 유류고
def fuel(S, rng):
    """기름통 셋(지름 14.4 m)과 둑: 하나는 터지고 둘은 그을렸음. 불과 연기는 게임이 그림."""
    conc = S.mat('concrete', 'a19e94')
    for s in (-1, 1):
        S.box(-22, 0, s * 21 - .2, 20, 1.25, s * 21 + .2, conc, b=.03, skip='y')
        S.solid(-22, 0, s * 21 - .2, 20, 1.25, s * 21 + .2, 'concrete')
        x = -22 if s < 0 else 20
        for a, b in ((-21, -3), (3, 21)):
            S.box(x - .2, 0, a, x + .2, 1.25, b, conc, b=.03, skip='y')
            S.solid(x - .2, 0, a, x + .2, 1.25, b, 'concrete')
    for j, (cx, cz) in enumerate(((-11, 0), (8, -8), (8, 11))):
        ph = rng.uniform(0, 2 * PI)
        n, K = 44, 9
        rings = []
        for i in range(K + 1):
            t = i / K
            row = []
            for q in range(n):
                a = -2 * PI * q / n
                cr = (.5 + .5 * math.cos(a - ph)) ** 3 * (1.0 if j == 0 else .35)
                top = 9.4 * (1 - .62 * cr) - (1.1 if j == 0 else .25) * abs(math.sin(a * 4 + ph))
                r = 7.2 - (1.7 * cr + (.5 if j == 0 else .16) * math.sin(a * 6 + t * 3)) * t * t * 1.4
                row.append((cx + r * math.cos(a), top * t, cz + r * math.sin(a)))
            rings.append(row)
        k0 = len(S.soup)
        S.skin(rings, S.mat('metal', 'b9aca0' if j else '8a7466', rough=1.1))
        # 그을음: 터진 쪽과 위에서 짙고, 혀처럼 아래로 내려옴
        c = S.o + S.R @ np.array([cx, 0, cz])
        v, nn, uv, mt, l, zn, _ = S.soup[k0]
        w = np.arctan2(*np.moveaxis((v - c) @ S.R, -1, 0)[[2, 0]])
        tongue = .5 + .5 * np.sin(w * 5 + ph) * np.sin(w * 11 + ph * 3)
        up = np.clip(v[..., 1] / 9.0, 0, 1)
        near = (.5 + .5 * np.cos(w - ph)) ** 2
        S.soup[k0] = (v, nn, uv, mt, l, zn, np.clip((.55 + .5 * up if j == 0 else -.10 + 1.15 * up ** 1.4 * (.45 + .55 * tongue)) + .45 * near * (.3 + .7 * up), 0, 1))
        inn = [[(cx + (x - cx) * .988, y, cz + (z - cz) * .988) for x, y, z in r][::-1] for r in rings]
        with S.of(soot=.95):
            S.skin(inn, S.mat('metal', '4a3a30', rough=1.2))
            S.skin([rings[-1], inn[-1][::-1]], S.mat('metal', '4a3a30', rough=1.2))       # 찢긴 가장자리의 두께
        if j:                                 # 주저앉은 지붕
            with S.of(soot=.6):
                a = -np.arange(n) * 2 * PI / n
                R = [[(cx + r * math.cos(w) * 7.0, h + .3 * math.sin(5 * w + r * 4), cz + r * math.sin(w) * 7.0) for w in a] for r, h in ((1.0, 8.2), (.75, 7.0), (.4, 6.1), (.04, 5.9))]
                S.skin(R, S.mat('metal', '8f8378', rough=1.1), two=True)
        round_solid(S, cx, cz, 7.2, 0, 7, 'steel')
        with S.of(lod=1):
            st = S.mat('metal', '6f6a66', rough=.9, metal=.3)
            for i in range(24):
                a = .4 + i * .075
                with S.at(cx + math.cos(a) * 7.65, .35 + i * .3, cz + math.sin(a) * 7.65, -a):
                    S.box(-.4, -.02, -.14, .4, .02, .14, st)
    p = S.mat('metal', 'a9a89f', rough=.7, metal=.3)
    for y in (.6, 1.1):
        S.tube([(-11, y, -8), (-11, y, -14.5), (-2, y, -16.5), (8, y, -16.5)], .16, p, n=10, bend=.6)
    for x in (-8, -3, 3):
        S.box(x - .14, 0, -16.2 if x > -4 else -15.4, x + .14, .45, -15.8 if x > -4 else -15.0, conc, skip='y')
    with S.at(-15, 0, -27.5, PI):
        block(S, rng, 4.0, 2.5, 1, 3.0, .2, wallc='c9c5b6', bay=2.6, win=(1.2, 1.0, 1.1), broken=.8, doors=[('f', 0, 1.8, 2.3, 'steel', '5d6f78', 2)], top=.4)
        S.sign('fuel', 0, 2.75, 2.56, 1.4, .62)
    for x in (-4, -2):
        S.box(x, .2, -27, x + .9, 1.7, -26.4, S.mat('metal', 'a83c2c', rough=.7), b=.03, solid='metal')
        with S.of(lod=1):
            S.box(x + .1, 1.05, -26.4, x + .8, 1.5, -26.37, S.mat('plaster', 'dedcd2'), skip='z')
    heap(S, rng, -20.5, 9, 3.2, 3.0, .9, 18)


# ---------------------------------------------------------------- 불탄 격납고
def hangar_ruin(S, rng):
    """타고 남은 격납고: 52 x 44 m의 쇠 뼈대, 찢긴 골함석, 무너진 벽. 앞이 +z(활주로 쪽)."""
    def vy(x):
        return 8.6 + 6.4 * math.sqrt(max(0, 1 - abs(x / 26) ** 2.2))
    st = S.mat('metal', '6b4a38', rough=1.2, metal=.2)
    sheet = [S.mat('corrugated', c, rough=1.1) for c in ('7d8a8e', '6a6f6f', '7a5f4c')]
    zs = np.linspace(-21, 21, 9)
    down = [1, 1, .55, .35, .6, .45, 1, .8, 1]

    def rib(i):
        z, k = zs[i], down[i]
        lean = rng.uniform(-.05, .05) + (0 if k == 1 else rng.uniform(-.2, .2))
        o = []
        for x in np.linspace(-26, 26, 19):
            sg = (1 - k) * (lambda t: t * t * (3 - 2 * t))(1 - abs(x) / 26)
            o.append((x, vy(x) * (1 - sg * .85), z + lean * vy(x) * (1 - sg)))
        return np.array(o)
    P = [rib(i) for i in range(9)]
    with S.of(soot=.35):
        for i, p in enumerate(P):
            cut = len(p) if down[i] > .5 else rng.integers(8, 13)
            for w in (.0, .55):                      # 위아래 현재
                q = p[:cut] - [0, w, 0]
                S.tube(q, .09, st, n=6)
                if down[i] <= .5:
                    S.tube(p[cut + 1:] - [0, w, 0], .09, st, n=6)
            with S.of(lod=1):
                for j in range(cut - 1):
                    a, b = p[j] - [0, .55 * (j % 2), 0], p[j + 1] - [0, .55 * ((j + 1) % 2), 0]
                    S.tube([a, b], .035, st, n=4, caps=False)
            for s in (0, -1):
                a = p[s]
                S.box(a[0] - .2, 0, a[2] - .2, a[0] + .2, a[1], a[2] + .2, st, skip='yY')
                S.solid(a[0] - .25, 0, a[2] - .25, a[0] + .25, a[1], a[2] + .25, 'steel')
        for j in range(1, 18, 2):                      # 도리
            for i in range(8):
                if rng.random() < .62:
                    S.tube([P[i][j] + [0, .12, 0], P[i + 1][j] + [0, .12, 0]], .05, st, n=5, caps=False)
        for i in range(8):                             # 남은 지붕 판
            for j in range(18):
                if rng.random() > .27:
                    continue
                a, b, c, d = P[i][j], P[i][j + 1], P[i + 1][j + 1], P[i + 1][j]
                t = rng.uniform(.4, 1.0)
                c, d = b + (c - b) * t, a + (d - a) * t
                sag = np.array([0, -rng.uniform(0, 1.6) * (t < .8), 0])
                g = [a, b, c + sag, d + sag * rng.uniform(.4, 1)]
                S.poly([q + [0, .2, 0] for q in g], sheet[rng.integers(3)], two=True)
    with S.of(soot=.5):
        for s in (-1, 1):                              # 옆벽의 남은 판
            for i in range(8):
                h = rng.uniform(1.0, 7.6)
                z0, z1 = zs[i] + .2, zs[i + 1] - .2
                y = jag(rng, z0, z1, h, h * rng.uniform(.5, 1.1), 7, .7)
                S.prism([(z0, 0), (z1, 0)] + [(a, max(.3, b)) for a, b in y[::-1]], s * 26 - .06, s * 26 + .06, sheet[rng.integers(3)], ax='x')
                S.solid(s * 26 - .1, 0, z0, s * 26 + .1, min(h, 3), z1, 'metal')
        for x0, x1, z in ((-26, -19.5, 21.6), (19.5, 26, 21.6), (-26, -12, -21.6), (-6, 8, -21.6), (13, 26, -21.6)):
            y = jag(rng, x0, x1, rng.uniform(3, 8), rng.uniform(2, 7), 9, 1.0)
            S.prism([(x0, 0), (x1, 0)] + [(a, max(.4, b)) for a, b in y[::-1]], z - .1, z + .1, sheet[0], ax='z')
            S.solid(x0, 0, z - .15, x1, 2.4, z + .15, 'metal')
        for i in range(16):                            # 바닥에 떨어진 판
            x, z = rng.uniform(-23, 23), rng.uniform(-19, 26)
            with S.at(x, .12, z, R=turn('y', rng.uniform(0, 6.28)) @ turn('x', rng.normal(0, .12))):
                w = rng.uniform(.8, 1.6)
                S.skin([[(-w, .1 * math.sin(t * 5 + i), t * 3.4) for t in (0, .33, .66, 1)], [(w, .14 * math.sin(t * 4 + i * 2), t * 3.4) for t in (0, .33, .66, 1)]], sheet[rng.integers(3)], close=False, two=True)
        with S.at(-13, 0, 23.4, R=turn('x', 1.36)):     # 쓰러진 큰 문짝
            S.box(-2.6, 0, -.09, 2.6, 10.2, .09, S.mat('corrugated', '5f6a6e'), b=.02)
    S.solid(-15.6, 0, 22.4, -10.4, 1.2, 33, 'metal')
    heap(S, rng, -9, -2, 11, 10, 2.1, 46, tint='5f564c')
    heap(S, rng, 13, 5, 9, 8, 1.7, 34, tint='5f564c')
    heap(S, rng, 6, -13, 10, 6.5, 2.4, 34, tint='5f564c')


# ---------------------------------------------------------------- 정문
def main_gate(S, rng):
    """기지의 정문: 기둥 둘, 이름 판, 초소와 차단봉."""
    c, st = S.mat('concrete', 'b7b1a2'), S.mat('plaster', '7f96a8')
    for z in (-6.6, 6.6):
        S.box(-.6, 0, z - .6, .6, 5.0, z + .6, c, b=.04, skip='y')
        S.solid(-.6, 0, z - .6, .6, 5, z + .6, 'concrete')
        S.box(-.66, 1.2, z - .66, .66, 1.6, z + .66, st, b=.02)
    S.box(-.5, 5.0, -7.2, .5, 6.3, 7.2, c, b=.04)
    S.solid(-.5, 5, -7.2, .5, 6.3, 7.2, 'concrete')
    for s in (-1, 1):
        S.sign('gate', s * .513, 5.65, 0, 4.9, 1.15, s * PI / 2)
    guard_box(S, rng, 3.2, -8.6, 0)
    barrier_arm(S, 2.4, -5.8, -PI / 2, 5.6, .0)
    barrier_arm(S, 2.4, 5.8, PI / 2, 5.6, 1.1)


def nest(S, rng, r=2.6, rows=6):
    """모래주머니를 둥글게 쌓은 진지: 앞(+z)이 트인 총구멍, 뒤가 드나드는 곳."""
    A = np.linspace(.35, PI - .35, 8)
    bags(S, rng, [(-r * math.cos(a), -r * .15 + r * math.sin(a)) for a in A], rows - 1)
    for s in (-1, 1):
        P = [(s * r * math.cos(a), -r * .15 + r * math.sin(a)) for a in np.linspace(.35, -.75, 5)]
        bags(S, rng, P, rows)
    S.prop('old_military_crate', -1.5, 0, -.3, .3)
    S.prop('old_military_crate', -1.5, .3, -.28, .1)
    S.prop('ammo_box', -.9, 0, .5, .7)
    S.prop('ammo_box', -.7, 0, .75, .2)
    S.prop('old_military_crate_open', 1.4, 0, -.1, -.4)
