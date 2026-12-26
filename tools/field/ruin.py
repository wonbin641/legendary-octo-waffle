"""부서진 것들: 돌무더기, 부러진 판, 철근, 들쭉날쭉한 벽 끝, 구덩이 둘레의 흙덩이."""
import math
import numpy as np
from stuff import turn


def chunk(S, rng, x, y, z, r, m, flat=.45, R=None):
    """부서진 콘크리트 덩이 하나."""
    n = rng.integers(5, 8)
    a = np.sort(rng.uniform(0, 2 * math.pi, n))
    a = a + np.linspace(0, .01, n)
    if np.max(np.diff(np.concatenate([a, a[:1] + 2 * math.pi]))) > 2.4:
        a = np.arange(n) * 2 * math.pi / n + rng.uniform(-.25, .25, n)
    q = rng.uniform(.65, 1.0, n) * r
    p = np.stack([q * np.cos(a), q * np.sin(a)], -1)
    h = r * flat * rng.uniform(.6, 1.2)
    if R is None:
        R = turn('y', rng.uniform(0, 6.28)) @ turn('x', rng.normal(0, .35)) @ turn('z', rng.normal(0, .35))
    with S.at(x, y, z, R=R):
        S.prism(p, -h / 2, h / 2, m)


def heap(S, rng, x, z, rx, rz, h, n=26, tint='a39a8c', solid=True, y=0.0, bars=5, a=0.0, layer='rubble'):
    """돌무더기: 낮은 언덕 하나와 그 위에 얹힌 덩이들."""
    m = S.mat(layer, tint)
    c = S.mat('concrete', 'a8a296')
    d = S.mat('concrete', '8f8a80', scale=1.4)
    b = S.mat('plaster', 'c3bba9')
    with S.at(x, y, z, a):
        gh = getattr(S, 'ground', None) if abs(S.o[1]) < .3 else None          # (위층에 쌓인 것은 그대로)

        def low(px, pz):
            """그 자리의 땅이 더미의 바닥보다 얼마나 낮은지(구덩이 가장자리에 걸친 더미가 떠 있지 않게)."""
            if gh is None:
                return 0.0
            w = S.R @ np.array([px, 0.0, pz]) + S.o
            return float(gh(w[0], w[2])) - float(w[1])
        K, N = 7, 22
        ph = rng.uniform(0, 6.28, 4)
        rings = []
        for i in range(K + 1):
            t = i / K
            row = []
            for j in range(N):
                w = -2 * math.pi * j / N
                e = 1 + .10 * math.sin(3 * w + ph[0]) + .07 * math.sin(5 * w + ph[1])
                H = h * (1 - t) ** 1.25 * (1 + .22 * math.sin(4 * w + 5 * t + ph[2]) * t * 2 + rng.normal(0, .05) * (0 < i < K))
                px, pz = rx * e * max(t, .02) * math.cos(w), rz * e * max(t, .02) * math.sin(w)
                row.append((px, max(H, 0) - (.06 if i == K else 0) + low(px, pz), pz))
            rings.append(row)
        S.skin(rings, m, flip=True)            # (고리가 꼭대기에서 밖으로 나감)
        for i in range(n):
            w, t = rng.uniform(0, 6.28), rng.uniform(.05, 1.08)
            r = rng.uniform(.14, .52) * (1.15 - .5 * t) * min(1.6, max(.5, h))
            yy = h * max(0, 1 - t) ** 1.25
            with S.of(lod=0 if r > .42 else (1 if r > .2 else 2)):
                chunk(S, rng, rx * t * math.cos(w), yy + r * .12 + low(rx * t * math.cos(w), rz * t * math.sin(w)), rz * t * math.sin(w), r, [c, d, b][rng.integers(3)])
        with S.of(lod=1):
            f = S.mat('metal', '5a3b2a', rough=1.2)
            for i in range(bars):
                w, t = rng.uniform(0, 6.28), rng.uniform(.1, .7)
                p = np.array([rx * t * math.cos(w), h * (1 - t) ** 1.25 + low(rx * t * math.cos(w), rz * t * math.sin(w)), rz * t * math.sin(w)])
                v = np.array([rng.normal(0, .5), rng.uniform(.5, 1.0), rng.normal(0, .5)])
                S.tube([p, p + v * .5, p + v * .8 + [rng.normal(0, .25), 0, rng.normal(0, .25)]], .009, f, n=6, bend=.2)
        if solid:
            if h > .55:
                S.solid(-rx * .62, 0, -rz * .62, rx * .62, h * .52, rz * .62, 'concrete')
                S.solid(-rx * .36, 0, -rz * .36, rx * .36, h * .86, rz * .36, 'concrete')


def jag(rng, x0, x1, y0, y1, n, amp):
    """들쭉날쭉한 선: (x0, y0)에서 (x1, y1)까지."""
    t = np.linspace(0, 1, n)
    x = x0 + (x1 - x0) * t
    y = y0 + (y1 - y0) * t
    j = rng.uniform(-amp, amp, n)
    j[0] = j[-1] = 0
    return [(float(a + rng.uniform(-.12, .12) * (0 < i < n - 1)), float(b + c)) for i, (a, b, c) in enumerate(zip(x, y, j))]


def rebars(S, rng, pts, d, l=.55, r=.008):
    f = S.mat('metal', '5a3b2a', rough=1.2)
    with S.of(lod=1):
        for p in pts:
            p = np.asarray(p, float)
            v = np.asarray(d, float) + rng.normal(0, .28, 3)
            S.tube([p - np.asarray(d) * .1, p + v * l * .5, p + v * l + [0, -rng.uniform(0, .18), 0]], r, f, n=6, bend=.15)
