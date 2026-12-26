"""건물의 조각: 구멍 난 벽, 창, 문, 지붕, 칸막이. 벽의 자리는 밖에서 보아 오른쪽이 +x, 위가 +y, 밖이 +z입니다."""
import math
import numpy as np
from stuff import GLASS, LAMP, PAINT, SPAN, LAYER

IVORY, PALE, BAND, GREY, DARK = 'cac3b1', 'c1bbac', '5e7387', 'a9a79f', '4a4c4b'
ALU, STEEL, WHITE = 'c9ccce', '7d8488', 'e4e3dc'


def glass(S, x0, y0, x1, y1, z, id_, two=False):
    """유리 한 장: 그림 자리는 0에서 1, 거칠기 자리에 창의 번호(블라인드가 어떻게 되어 있는지)."""
    m = S.mat('metal', '1b2226', rough=id_, kind=GLASS, scale=SPAN[LAYER['metal']])
    S.poly([(x0, y0, z), (x1, y0, z), (x1, y1, z), (x0, y1, z)], m, uv=[(0, 0), (1, 0), (1, 1), (0, 1)], two=two)


def shards(S, x0, y0, x1, y1, z, rng, k=9):
    """깨진 유리: 틀에 남은 조각들."""
    m = S.mat('metal', '9fb2b4', rough=0.25)
    w, h = x1 - x0, y1 - y0
    for _ in range(k):
        e = rng.integers(4)
        t = rng.uniform(0.02, 0.86)
        a, b, d = rng.uniform(.05, .22), rng.uniform(.03, .16), rng.uniform(.06, .30)
        P = {0: [(x0 + t * w, y0), (x0 + min(1, t + a) * w, y0), (x0 + (t + b) * w, y0 + d * h)],
             1: [(x1, y0 + t * h), (x1, y0 + min(1, t + a) * h), (x1 - d * w * .6, y0 + (t + b) * h)],
             2: [(x1 - t * w, y1), (x1 - min(1, t + a) * w, y1), (x1 - (t + b) * w, y1 - d * h)],
             3: [(x0, y1 - t * h), (x0, y1 - min(1, t + a) * h), (x0 + d * w * .6, y1 - (t + b) * h)]}[e]
        S.poly([(p[0], p[1], z) for p in P], m, two=True)


def window(S, x, y, w, h, z, rng, kind='slide', frame=ALU, sill=True, wall=None, two=False):
    """창 하나: (x, y)는 왼쪽 아래, z는 틀이 서는 자리(벽의 겉에서 안으로)."""
    f = S.mat('metal', frame, rough=.55, metal=.55)
    t, d = 0.045, 0.05
    id_ = float(rng.uniform(0.02, 0.98))
    with S.of(lod=1):
        for a in ((x, y, x + t, y + h), (x + w - t, y, x + w, y + h), (x + t, y, x + w - t, y + t), (x + t, y + h - t, x + w - t, y + h)):
            S.box(a[0], a[1], z - d, a[2], a[3], z, f, skip='' if two else 'z')
    X0, X1, Y0, Y1 = x + t, x + w - t, y + t, y + h - t
    if kind in ('slide', 'fixed'):
        n = max(1, int(round((X1 - X0) / 1.15))) if kind == 'slide' else 1
        for i in range(n):
            a, b = X0 + (X1 - X0) * i / n, X0 + (X1 - X0) * (i + 1) / n
            zz = z - (0.012 if i % 2 == 0 else 0.034)
            e = 0.032
            with S.of(lod=1):
                for q in ((a, Y0, a + e, Y1), (b - e, Y0, b, Y1), (a + e, Y0, b - e, Y0 + e * 1.3), (a + e, Y1 - e, b - e, Y1)):
                    S.box(q[0], q[1], zz - 0.022, q[2], q[3], zz, f, skip='' if two else 'z')
            glass(S, a + e, Y0 + e * 1.3, b - e, Y1 - e, zz - 0.012, id_, two)
    elif kind == 'broken':
        k = S.mat('burnt', '1c1b1a')
        D = 0.55
        S.poly([(X0, Y0, z - D), (X1, Y0, z - D), (X1, Y1, z - D), (X0, Y1, z - D)], k)
        for q in ([(X0, Y0, z), (X0, Y0, z - D), (X0, Y1, z - D), (X0, Y1, z)], [(X1, Y0, z - D), (X1, Y0, z), (X1, Y1, z), (X1, Y1, z - D)],
                  [(X0, Y0, z), (X1, Y0, z), (X1, Y0, z - D), (X0, Y0, z - D)], [(X0, Y1, z - D), (X1, Y1, z - D), (X1, Y1, z), (X0, Y1, z)]):
            S.poly(q, k)
        with S.of(lod=1):
            shards(S, X0, Y0, X1, Y1, z - 0.02, rng)
            c = X0 + (X1 - X0) * rng.uniform(.42, .58)
            S.box(c - .02, Y0, z - .04, c + .02, Y1, z - .015, f, skip='z')
    elif kind == 'open':          # 안이 들여다보이는 창(들어갈 수 있는 방): 깨진 유리만
        with S.of(lod=1):
            shards(S, X0, Y0, X1, Y1, z - 0.02, rng, 7)
    elif kind == 'board':
        p = S.mat('wood', 'a98c66')
        S.box(x - .06, y - .05, z + .01, x + w * .52, y + h + .06, z + .03, p)
        with S.at(x + w * .74, y + h / 2, z + .035, R=np.array([[math.cos(.05), -math.sin(.05), 0], [math.sin(.05), math.cos(.05), 0], [0, 0, 1]])):
            S.box(-w * .30, -h * .54, 0, w * .30, h * .54, .02, p)
    if sill:
        with S.of(lod=1):
            S.box(x - .07, y - .07, z - .02, x + w + .07, y, .055, S.mat('concrete', 'c4c0b4'), b=.008)


def wall(S, x0, x1, y0, y1, m, holes=(), rng=None, reveal=.14, back=None, thick=.24, rows=(), frame=ALU, two=False):
    """구멍 난 벽 한 면(겉은 z = 0). holes: (왼쪽, 아래, 너비, 높이, 무엇, …). back: 안쪽 면의 재질(들어갈 수 있는 방). two: 닫힌 창도 안에서 보임."""
    xs = sorted({x0, x1, *[h[0] for h in holes], *[h[0] + h[2] for h in holes]})
    ys = sorted({y0, y1, *rows, *[h[1] for h in holes], *[h[1] + h[3] for h in holes]})
    xs = [x for x in xs if x0 <= x <= x1]
    ys = [y for y in ys if y0 <= y <= y1]

    def empty(cx, cy):
        return any(h[0] < cx < h[0] + h[2] and h[1] < cy < h[1] + h[3] for h in holes)
    for z, mm, s in ((0.0, m, 1), (-thick, back, -1)):
        if mm is None:
            continue
        for j in range(len(ys) - 1):
            i = 0
            while i < len(xs) - 1:
                cy = (ys[j] + ys[j + 1]) / 2
                if empty((xs[i] + xs[i + 1]) / 2, cy):
                    i += 1
                    continue
                q = [(xs[i], ys[j], z), (xs[i + 1], ys[j], z), (xs[i + 1], ys[j + 1], z), (xs[i], ys[j + 1], z)]
                S.poly(q if s > 0 else q[::-1], mm)
                i += 1
    for h in holes:
        x, y, w, hh, kind = h[:5]
        d = thick if back is not None else reveal
        r = m
        for q in ([(x, y, 0), (x, y, -d), (x, y + hh, -d), (x, y + hh, 0)], [(x + w, y, -d), (x + w, y, 0), (x + w, y + hh, 0), (x + w, y + hh, -d)],
                  [(x, y, 0), (x + w, y, 0), (x + w, y, -d), (x, y, -d)], [(x, y + hh, -d), (x + w, y + hh, -d), (x + w, y + hh, 0), (x, y + hh, 0)]):
            S.poly(q, r)
        if kind in ('slide', 'fixed', 'broken', 'open', 'board'):
            window(S, x, y, w, hh, -reveal * .75, rng, kind, frame=frame, two=two)
        elif kind == 'steel':
            steel_door(S, x, y, w, hh, -reveal * .8, *h[5:])
        elif kind == 'glassdoor':
            glass_door(S, x, y, w, hh, -reveal * .6)


def steel_door(S, x, y, w, h, z, tint='6d7f86', leaves=1, open_=0.0):
    f = S.mat('metal', '8b9296', rough=.7, metal=.2)
    m = S.mat('metal', tint, rough=.8, metal=.1)
    t = .06
    for a in ((x, y, x + t, y + h), (x + w - t, y, x + w, y + h), (x + t, y + h - t, x + w - t, y + h)):
        S.box(a[0], a[1], z - .10, a[2], a[3], z + .012, f, b=.004)
    lw = (w - 2 * t) / leaves
    for i in range(leaves):
        a = x + t + lw * i
        S.box(a + .004, y + .01, z - .05, a + lw - .004, y + h - t - .004, z - .008, m, b=.005)
        with S.of(lod=1):
            S.box(a + .02, y + .02, z - .008, a + lw - .02, y + .26, z - .004, S.mat('metal', 'a9adae', rough=.5, metal=.6), skip='z')
            hx = a + lw - .10 if i == 0 else a + .10
            S.box(hx - .022, y + .98, z - .008, hx + .022, y + 1.14, z, f, skip='z')
        with S.of(lod=2):
            S.tube([(hx, y + 1.07, z), (hx, y + 1.07, z + .045), (hx + (-.11 if i == 0 else .11), y + 1.07, z + .045)], .009, f, n=8, bend=.02)
            S.cyl(hx, y + 1.0, z + .004, .012, y + 1.012, f, n=8)
            for k in (.3, 1.05, h - .35):
                q = a + .01 if i == 0 else a + lw - .01
                S.cyl(q, y + k - .05, z - .006, .011, y + k + .05, f, n=8)


def glass_door(S, x, y, w, h, z):
    f = S.mat('metal', 'b9bdc0', rough=.45, metal=.7)
    t = .07
    for a in ((x, y, x + t, y + h), (x + w - t, y, x + w, y + h), (x + t, y + h - t, x + w - t, y + h), (x + t, y + h * .82, x + w - t, y + h * .82 + t)):
        S.box(a[0], a[1], z - .09, a[2], a[3], z, f, b=.004)


def slab(S, x0, z0, x1, z1, y0, y1, m, top=None, b=.02):
    S.box(x0, y0, z0, x1, y1, z1, m, b=b, skip='Y' if top is not None else '')
    if top is not None:
        S.poly([(x0, y1, z0), (x0, y1, z1), (x1, y1, z1), (x1, y1, z0)], top)


def partition(S, x0, z0, x1, z1, y0, y1, m, doors=(), solid=True, m2=None, skip=''):
    """방을 나누는 벽(축에 나란한 상자). doors: (벽을 따라 잰 자리, 너비, 높이)."""
    along = 'x' if abs(x1 - x0) > abs(z1 - z0) else 'z'
    L = (x1 - x0) if along == 'x' else (z1 - z0)
    cuts = [(0, 0, 0)] + sorted(doors) + [(L, 0, 0)]

    def bx(a, b, ya, yb):
        if b - a < 1e-3 or yb - ya < 1e-3:
            return
        q = (x0 + a, ya, z0, x0 + b, yb, z1) if along == 'x' else (x0, ya, z0 + a, x1, yb, z0 + b)
        S.box(*q, m, skip=skip)
        if solid:
            S.solid(*q, 'plaster')
    for (a, wa, _), (b, _, _) in zip(cuts, cuts[1:]):
        bx(a + wa, b, y0, y1)
    for a, w, h in doors:
        skip = skip.replace('y', '')      # (문 위의 벽은 아래에서 보임)
        bx(a, a + w, y0 + h, y1)


def downpipe(S, x, y0, y1, z=.09, tint='b7b6ae', r=.045):
    m = S.mat('metal', tint, rough=.8)
    with S.of(lod=1):
        S.tube([(x, y1, z - .02), (x, y1 - .25, z), (x, y0 + .28, z), (x, y0 + .10, z + .13)], r, m, n=10, bend=.12)
    with S.of(lod=2):
        for y in np.arange(y0 + .9, y1 - .4, 1.6):
            S.box(x - r - .012, y, .0, x + r + .012, y + .035, z + r + .008, S.mat('metal', '8f9190', rough=.7))


def parapet(S, w, d, y0, y1, m, cope, t=.22):
    """지붕 둘레의 낮은 벽과 그 갓돌(가운데가 자리의 가운데)."""
    X, Z = w / 2, d / 2
    for a in ((-X, Z - t, X, Z), (-X, -Z, X, -Z + t), (-X, -Z + t, -X + t, Z - t), (X - t, -Z + t, X, Z - t)):
        S.box(a[0], y0, a[1], a[2], y1, a[3], m, skip='yY')
    e = .05
    for a in ((-X - e, Z - t - e, X + e, Z + e), (-X - e, -Z - e, X + e, -Z + t + e), (-X - e, -Z + t + e, -X + t + e, Z - t - e), (X - t - e, -Z + t + e, X + e, Z - t - e)):
        S.box(a[0], y1, a[1], a[2], y1 + .09, a[3], cope, b=.012)


def stairs(S, x0, x1, z, n, rise, run, m, out=1):
    """현관 계단: z에서 밖(out)으로 n칸 내려감."""
    for i in range(n):
        y = rise * (n - i)
        a, b = z + out * run * i, z + out * run * (i + 1)
        S.box(x0 - (.0), 0, min(a, b), x1, y, max(a, b), m, skip='y', b=.012)
        S.solid(x0, 0, min(a, b), x1, y, max(a, b), 'concrete')


def lamp_box(S, x, y, z, w=.34, h=.16, d=.14, tint='eae6d2'):
    with S.of(lod=1):
        S.box(x - w / 2, y, z, x + w / 2, y + h, z + d, S.mat('metal', '7f8484', rough=.6), b=.01, skip='z')
        S.box(x - w / 2 + .03, y + .02, z + d, x + w / 2 - .03, y + h - .03, z + d + .012, S.mat('metal', tint, rough=.4, kind=LAMP), skip='z')


def striplight(S, x, y, z, l=1.2, a=0.0, on=1.0):
    """천장의 형광등(y는 천장)."""
    with S.at(x, y, z, a):
        S.box(-l / 2, -.05, -.09, l / 2, 0, .09, S.mat('metal', 'd5d6d2', rough=.7), skip='Y')
        S.tube([(-l / 2 + .03, -.075, 0), (l / 2 - .03, -.075, 0)], .017, S.mat('metal', 'f2f3ea' if on > .5 else 'b9bab4', rough=on, kind=LAMP), n=8)
        if on > .5:
            S.lamp(0, -.12, 0, l)


def line(S, x0, z0, x1, z1, w=.12, tint='d6d3c6', y=.012):
    """바닥에 칠한 줄(땅에서 살짝 띄움: 셰이더가 멀리서는 더 띄움)."""
    d = np.array([x1 - x0, z1 - z0], float)
    l = np.linalg.norm(d)
    d /= l
    n = np.array([-d[1], d[0]]) * w / 2
    a, b = np.array([x0, z0]), np.array([x1, z1])
    flat(S, [a - n, a + n, b + n, b - n], y, S.mat('asphalt', tint, kind=PAINT))


def flat(S, pts, y, m):
    """위를 보는 판(점은 (x, z), 도는 쪽은 알아서)."""
    p = np.asarray(pts, float)
    if np.sum(p[:, 0] * np.roll(p[:, 1], -1) - np.roll(p[:, 0], -1) * p[:, 1]) > 0:
        p = p[::-1]
    S.poly([(q[0], y, q[1]) for q in p], m)


def wall_solid(S, x0, x1, y0, y1, holes=(), thick=.24, kind='concrete', shut=('slide', 'fixed', 'broken', 'board', 'steel')):
    """구멍 난 벽의 부딪치는 상자: 지나갈 수 있는 구멍(문, 뚫린 창)만 비움."""
    hs = sorted([h for h in holes if h[4] not in shut], key=lambda h: h[0])
    x = x0
    for h in hs:
        if h[0] > x:
            S.solid(x, y0, -thick, h[0], y1, 0, kind)
        if h[1] - y0 > .02:
            S.solid(h[0], y0, -thick, h[0] + h[2], h[1], 0, kind)
        if y1 - h[1] - h[3] > .02:
            S.solid(h[0], h[1] + h[3], -thick, h[0] + h[2], y1, 0, kind)
        x = h[0] + h[2]
    if x1 > x:
        S.solid(x, y0, -thick, x1, y1, 0, kind)
