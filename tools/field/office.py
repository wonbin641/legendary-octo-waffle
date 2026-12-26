"""작전본부: 두 층짜리 건물. 1층의 로비와 복도, 상황실에는 들어갈 수 있고, 동쪽 끝은 폭격으로 무너졌습니다.

제자리 좌표: 가운데가 0, 앞(정문)이 +z. 가로 44 m, 세로 16 m.
"""
import math
import numpy as np
from house import *           # noqa: F401,F403
from house import ALU, BAND, DARK, GREY, IVORY, PALE, STEEL, WHITE
from ruin import chunk, heap, jag, rebars
from stuff import LAMP, turn

X, Z = 22.0, 8.0
P, C1, F2, RF, TOP = .30, 3.20, 3.60, 6.95, 7.80        # 바닥, 1층 천장, 2층 바닥, 지붕, 난간 위
CUT = -14.2                                              # 여기서 왼쪽(동쪽)은 위층이 무너짐


def build(S, rng):
    ivory, pale = S.mat('plaster', IVORY), S.mat('plaster', PALE)
    band = S.mat('plaster', BAND)
    conc, cope = S.mat('concrete', 'a9a598'), S.mat('concrete', 'bdb8aa')
    back = S.mat('plaster', 'd6d3c4')
    # ---- 바닥
    S.box(-X - .02, -.3, -Z - .02, X + .02, P, Z + .02, conc, skip='yY')
    S.solid(-X, 0, -Z, X, P, Z, 'floor')
    # ---- 앞벽
    up = [-11.0, -6.6, -2.2, 2.2, 6.6, 11.0, 15.4, 19.8]
    kinds = ['broken', 'slide', 'slide', 'slide', 'broken', 'slide', 'broken', 'slide']
    H2 = [(c - 1.3, 4.5, 2.6, 1.45, k) for c, k in zip(up, kinds)]
    G = [(-19.8, 'broken'), (-15.4, 'broken'), (-11.0, 'board'), (-6.6, 'slide'), (6.6, 'open'), (11.0, 'open'), (15.4, 'open'), (19.8, 'open')]
    H1 = [(c - 1.3, 1.2, 2.6, 1.5, k) for c, k in G]
    door = (-1.6, P, 3.2, 2.62, 'glassdoor')
    with S.at(0, 0, Z):
        wall(S, -X, X, P, 3.40, ivory, H1 + [door], rng, back=back, rows=(.9,), two=True)
        wall(S, CUT, X, 3.40, TOP, ivory, H2, rng, rows=(3.95, 6.2))
        wall_solid(S, -X, X, P, C1, H1 + [door])
        S.solid(CUT, C1, -Z * 2, X, TOP, 0, 'concrete')                       # 위층은 통째로 하나
        for x in np.arange(-22.0, 22.1, 4.4):
            if abs(x) < 1:
                continue
            top = TOP if x > CUT + .1 else 3.3 + rng.uniform(-.6, .2)
            S.box(max(-X, x - .2), P, 0, min(X, x + .2), top, .09, pale, b=.012, skip='zy')
        for a, b in ((-X, -1.62), (1.62, X)):                                 # 걸레받이(문은 비움)
            S.box(a, .3, 0, b, .86, .05, S.mat('concrete', '8f8f88'), skip='z', b=.01)
        S.box(CUT, 3.36, 0, X, 3.94, .045, band, skip='z', b=.008)
        S.box(CUT, 6.62, 0, X, 6.74, .07, cope, skip='z', b=.01)
        for x in (-4.4, 8.8, 21.72):
            downpipe(S, x + .32, P, 6.6)
        # 그을음이 올라간 창
        for c, k in zip(up, kinds):
            if k == 'broken':
                for i in range(5):
                    a, b = c - 1.15 + i * .46, c - 1.15 + (i + 1) * .46
                    hh = 1.2 + rng.uniform(0, .5)
                    S.poly([(a, 5.96, .004), (b, 5.96, .004), (b, 5.96 + hh * .5, .004), (a, 5.96 + hh * .5, .004)], ivory, soot=[.9, .9, .45, .45])
                    S.poly([(a, 5.96 + hh * .5, .004), (b, 5.96 + hh * .5, .004), (b + .05, min(7.75, 5.96 + hh), .004), (a - .05, min(7.75, 5.96 + hh), .004)], ivory, soot=[.45, .45, 0, 0])
    # ---- 뒷벽
    B1 = [(-c - 1.2, 1.35, 2.4, 1.3, k) for c, k in ((-19.8, 'slide'), (-15.4, 'broken'), (-11.0, 'slide'), (-4.4, 'slide'), (0.4, 'slide'), (8.4, 'open'), (13.4, 'open'), (17.8, 'open'))]
    B2 = [(-c - 1.2, 4.55, 2.4, 1.35, k) for c, k in ((-11, 'slide'), (-6.6, 'slide'), (-2.2, 'broken'), (2.2, 'slide'), (6.6, 'slide'), (11, 'slide'), (15.4, 'slide'), (19.8, 'slide'))]
    with S.at(0, 0, -Z, math.pi):
        wall(S, -X, X, P, 3.40, pale, B1, rng, back=back, two=True)
        wall(S, -X, -CUT, 3.40, TOP, pale, B2, rng)
        wall_solid(S, -X, X, P, C1, B1)
        S.box(-X, 3.40, 0, -CUT, 3.70, .04, band, skip='z', b=.008)
        for x in (-21.6, -9.0, 4.8, 13.4):
            downpipe(S, x, P, 6.6)
        for x, w in ((-11.0, 5.2), (3.0, 4.2)):           # 뒷벽을 따라가는 전선관
            with S.of(lod=1):
                S.tube([(x, 3.1, .05), (x + w, 3.1, .05), (x + w, 1.0, .05)], .02, S.mat('metal', '8d908e', rough=.8), n=6, bend=.08)
    # ---- 옆벽(서쪽 끝에는 복도로 드는 문)
    W1 = [(-.65, P, 1.3, 2.25, 'opening')]
    W2 = [(3.0, 4.55, 2.0, 1.35, 'slide'), (-5.0, 4.55, 2.0, 1.35, 'slide'), (-.6, 4.8, 1.2, 1.1, 'slide')]
    with S.at(X, 0, 0, math.pi / 2):
        wall(S, -Z, Z, P, 3.40, ivory, W1, rng, back=back)
        wall(S, -Z, Z, 3.40, TOP, ivory, W2, rng)
        wall_solid(S, -Z, Z, P, C1, W1)
        S.box(-Z, 3.36, 0, Z, 3.94, .045, band, skip='z', b=.008)
        f = S.mat('metal', '8b9296', rough=.7, metal=.2)
        for a in ((-.70, P, -.62, 2.6), (.62, P, .70, 2.6), (-.62, 2.52, .62, 2.6)):
            S.box(a[0], a[1], -.2, a[2], a[3], .012, f, b=.004)
        stairs(S, -.95, .95, 0, 2, .15, .32, conc)
        S.box(-1.05, 2.86, 0, 1.05, 2.96, .95, cope, b=.02, skip='z')
        lamp_box(S, 0, 2.62, 0)
        with S.at(.70, P, .02, R=np.array([[0, 0, 1], [0, 1, 0], [-1, 0, 0]])):      # 열어젖힌 문짝
            S.box(-1.20, .01, -.03, 0, 2.2, .02, S.mat('metal', '6d7f86', rough=.8, metal=.1), b=.005)
        ladder(S, -6.6, P + 1.6, TOP + .8, .0)
    # 동쪽 끝: 아래층만, 위가 부러져 나감
    with S.at(-X, 0, 0, -math.pi / 2):
        top = jag(rng, -Z, Z, 3.1, 3.3, 15, .5)
        S.prism([(-Z, P), (Z, P)] + top[::-1], -.24, 0, ivory, ax='z', side=conc)
        S.solid(-Z, P, -.24, Z, 2.9, 0, 'concrete')
        S.sign('scorch2', 1.0, 2.3, .012, 5.0, 4.0)
    # ---- 2층 바닥판과 지붕
    S.box(-X + .02, C1, -Z + .02, X - .02, F2 - .16, Z - .02, S.mat('plaster', 'd4d3cb'), skip='xXzZY')
    edge = jag(rng, CUT - .3, CUT - .3, -Z + .1, Z - .1, 17, 0)
    ex = [(-X + rng.uniform(.0, 1.7) * (0 < i < 16), z) for i, (_, z) in enumerate(edge)]
    S.prism(ex + [(CUT + .2, Z - .1), (CUT + .2, -Z + .1)], C1 + .02, F2, conc, side=S.mat('concrete', '9a958a', scale=1.5))
    rebars(S, rng, [(x, 3.42, z) for x, z in ex[1:-1:1]], (-1, .1, 0))
    S.solid(-X + .8, C1, -Z, CUT, F2, Z, 'concrete')
    roofm = S.mat('asphalt', '5d7a66', rough=.8)
    S.poly([(CUT, RF, Z - .2), (X - .2, RF, Z - .2), (X - .2, RF, -Z + .2), (CUT, RF, -Z + .2)], roofm)
    for a in ((CUT, Z - .22, X, Z), (CUT, -Z, X, -Z + .22), (X - .22, -Z + .22, X, Z - .22)):
        S.box(a[0], RF, a[1], a[2], TOP, a[3], ivory, skip='yY' + ('zZ' if a[2] - a[0] < 1 else ''))
        S.box(a[0] - .05, TOP, a[1] - .05, a[2] + .05, TOP + .09, a[3] + .05, cope, b=.012)
    # 위층이 부러진 자리: 칸막이벽과 매달린 지붕판
    with S.at(CUT, 0, 0, -math.pi / 2):
        w = jag(rng, -Z, Z, TOP - .1, TOP - .3, 19, .45)
        S.prism([(-Z, F2), (Z, F2)] + w[::-1], -.18, 0, S.mat('plaster', 'c9cfc2'), ax='z', side=conc)
        S.sign('scorch1', -2.0, 5.4, .012, 7.0, 3.6)
        d = S.mat('wood', '6c5844')
        S.box(2.1, F2, .0, 3.0, F2 + 2.05, .03, d, skip='z')
        rebars(S, rng, [(x, 6.9, -.05) for x in np.arange(-7, 7.1, .8)], (0, -.15, 1), l=.9)
    q = jag(rng, 0, 4.6, 0, .8, 9, .5)
    with S.at(CUT - .1, 6.7, 2.2, R=turn('z', .92) @ turn('x', .1)):
        S.prism([(0, -5.0), (0, 4.6)] + [(-x - 3.4, 4.6 - 9.6 * i / 8) for i, (x, y) in enumerate(jag(rng, 0, 1.4, 0, 0, 9, .2))], -.09, .09, conc, side=S.mat('concrete', '9a958a', scale=1.5))
    # ---- 무너진 더미
    heap(S, rng, -X - 2.2, 4.0, 4.2, 5.0, 1.5, 34)
    heap(S, rng, -X - 1.6, -4.6, 3.4, 3.6, 1.1, 22)
    with S.at(0, F2, 0):
        heap(S, rng, -18.4, 2.5, 3.0, 3.8, .9, 26, solid=False)
        heap(S, rng, -17.6, -4.6, 2.6, 2.6, .6, 16, solid=False)
    # ---- 현관
    canopy(S, rng, conc, cope, ivory, band)
    roof(S, rng)
    inside(S, rng)
    # 벽에 붙은 것
    for x, y in ((8.8, 0), (13.2, 0), (17.6, 0), (-8.8, 0)):
        S.prop('exterior_aircon_unit', x + rng.uniform(-.3, .3), 0.02, Z + .42, 0, solid='metal')
        with S.of(lod=1):
            S.tube([(x + .5, .5, Z + .2), (x + .62, .5, Z + .06), (x + .62, 3.15, Z + .06)], .03, S.mat('metal', 'd4d2c8', rough=1), n=6, bend=.08)
    S.prop('utility_box_01', -12.9, 0, -Z - .35, math.pi, solid='metal')
    S.prop('power_box_01', 3.4, 1.0, -Z - .02, math.pi)
    for i, x in enumerate((-13.2, -6.6, 6.6, 10.9)):
        S.prop('exterior_aircon_unit', x, .02, -Z - .42, math.pi, solid='metal')


def ladder(S, x, y0, y1, z):
    m = S.mat('metal', '9aa0a2', rough=.7, metal=.3)
    with S.of(lod=1):
        for s in (-.2, .2):
            S.tube([(x + s, y0, z + .16), (x + s, y1, z + .16), (x + s, y1 + .1, z - .1)], .02, m, n=6, bend=.08)
        for y in np.arange(y0 + .2, y1, .3):
            S.tube([(x - .2, y, z + .16), (x + .2, y, z + .16)], .012, m, n=5, caps=False)


def canopy(S, rng, conc, cope, ivory, band):
    z1 = Z + 3.6
    S.box(-4.4, 3.02, Z, 4.4, 3.62, z1, band, b=.02, skip='z')
    S.box(-4.5, 3.62, Z, 4.5, 3.72, z1 + .1, cope, b=.015, skip='z')
    S.box(-4.2, 2.98, Z, 4.2, 3.03, z1 - .2, S.mat('plaster', WHITE), skip='zY')
    S.solid(-4.4, 3.02, Z, 4.4, 3.72, z1, 'concrete')
    for x in (-3.85, 3.85):
        S.cyl(x, P, z1 - .55, .21, 3.02, S.mat('plaster', 'd9d6cb'), n=20, caps='', solid='concrete')
        S.cyl(x, P, z1 - .55, .29, P + .16, conc, n=20, caps='t')
    S.box(-4.6, 0, Z, 4.6, P, z1 + .1, conc, skip='yz', b=.02)
    S.poly([(-4.55, P + .003, z1 + .05), (4.55, P + .003, z1 + .05), (4.55, P + .003, Z), (-4.55, P + .003, Z)], S.mat('tiles', '8f8a80'))
    S.solid(-4.6, 0, Z, 4.6, P, z1 + .1, 'floor')
    with S.at(0, 0, z1 + .1):
        stairs(S, -4.6, 4.6, 0, 1, .15, .36, conc)
    S.sign('office', 0, 3.32, z1 + .012, 3.6, .45)
    S.sign('wing', 0, 5.25, Z + .10, 1.3, 1.3)
    for x in (-2.4, 0, 2.4):
        with S.of(lod=1):
            S.cyl(x, 2.93, Z + 1.8, .16, 2.985, S.mat('metal', 'f0efe2', rough=1, kind=LAMP), n=16, caps='b')
    S.sign('board', 2.95, 1.75, Z + .03, 1.5, 1.05)
    S.prop('korean_fire_extinguisher_01', -2.2, P, Z + .35, .3)
    # 문 옆 모래주머니
    bags(S, rng, [(-4.9, z1 + 1.5), (-1.9, z1 + 1.9)], 7)
    bags(S, rng, [(1.9, z1 + 1.9), (4.9, z1 + 1.5), (5.2, z1 - .4)], 7)


def bags(S, rng, path, rows=4, solid=True, tint='a08d68', w=.34):
    """모래주머니 벽: 길을 따라 rows단. 주머니 하나는 0.58 x 0.17 x 0.34."""
    ms = [S.mat('burlap', t, rough=1.1) for t in (tint, '94835f', 'ab9a77')]
    pts = [np.array(p, float) for p in path]
    L = [np.linalg.norm(b - a) for a, b in zip(pts, pts[1:])]
    tot = sum(L)

    def where(s):
        for a, b, l in zip(pts, pts[1:], L):
            if s <= l or b is pts[-1]:
                d = (b - a) / l
                return a + d * s, math.atan2(-d[1], d[0])
            s -= l
    for r in range(rows):
        n = max(1, int((tot + .1) / .56))
        off = .28 * (r % 2)
        for i in range(n + (0 if r % 2 == 0 else -1)):
            s = min(tot, max(0, (i + .5) * tot / n + off * tot / (n * .56)))
            p, a = where(s)
            with S.at(p[0] + rng.normal(0, .015), r * .158, p[1] + rng.normal(0, .015), a + rng.normal(0, .06)):
                bag(S, ms[rng.integers(3)], rng, w)
    if solid:
        s = 0
        for a, b, l in zip(pts, pts[1:], L):
            d = (b - a) / l
            with S.at(a[0], 0, a[1], math.atan2(-d[1], d[0])):
                S.solid(-.1, 0, -w * .5, l + .1, rows * .158 + .02, w * .5, 'sandbag')


def bag(S, m, rng, w=.34):
    """주머니 하나(x로 누움)."""
    # 쌓인 주머니는 위아래로 눌려 네모에 가깝고, 끝은 둥글게 접혀 들어감: (자리, 두께, 너비, 처짐)
    n = 12
    L = .30 + rng.uniform(-.015, .015)
    P = [(-1.0, .20, .34), (-.965, .62, .72), (-.86, .88, .90), (-.45, .99, 1.0), (.10, 1.0, .98), (.55, .98, 1.0), (.87, .87, .89), (.965, .60, .70), (1.0, .20, .32)]
    rings = []
    sg = rng.uniform(-.012, .012)
    b = rng.uniform(-1, 1, 3)
    for t, hy, hz in P:
        row = []
        for j in range(n):
            a = -2 * math.pi * j / n
            c, s = math.cos(a), math.sin(a)
            y = math.copysign(abs(s) ** .50, s) * .087 * hy * (1 + .05 * b[0] * math.sin(3 * t + b[1] * 3))
            z = math.copysign(abs(c) ** .62, c) * w * .5 * hz * (1 + .05 * b[2] * math.sin(4 * t + b[0] * 3))
            row.append((t * L, y + .084 + sg * t, z + .012 * b[1] * t))
        rings.append(row)
    with S.of(lod=3):
        S.skin(rings, m)
        S.poly(rings[-1], m)
        S.poly(rings[0][::-1], m)
    with S.of(lod=4):                      # 멀리서: 네모난 덩이
        S.box(-L * .97, .012, -w * .46, L * .97, .165, w * .46, m, skip='y')


def roof(S, rng):
    conc = S.mat('concrete', 'a9a598')
    w = S.mat('plaster', PALE)
    S.box(9.0, RF, -5.6, 13.4, RF + 2.5, -2.0, w, skip='y')
    S.box(8.85, RF + 2.5, -5.75, 13.55, RF + 2.66, -1.85, conc, b=.02)
    with S.at(11.2, RF, -2.0):
        steel_door(S, -.5, .15, 1.0, 2.05, .06)
    t = S.mat('metal', 'b9a24a', rough=.9)
    S.lathe([(0.02, 3.35), (.55, 3.25), (1.1, 3.0), (1.18, 2.8), (1.18, 1.0), (1.12, .8), (0.0, .8)][::-1], t, n=28, c=(17.0, RF, -4.4))
    for a in (0.4, 2.0, 3.5, 5.1):
        S.box(17 + math.cos(a) * .9 - .05, RF, -4.4 + math.sin(a) * .9 - .05, 17 + math.cos(a) * .9 + .05, RF + .82, -4.4 + math.sin(a) * .9 + .05, S.mat('metal', '80868a', rough=.8), skip='yY')
    for x in (-9.5, -7.6, -5.7):
        S.box(x - .75, RF + .12, -3.0, x + .75, RF + 1.5, -1.9, S.mat('metal', 'c8c9c4', rough=.8), b=.02)
        with S.of(lod=1):
            S.cyl(x, RF + 1.5, -2.45, .42, RF + 1.55, S.mat('metal', '3c4144', rough=.8), n=20, caps='t')
            S.box(x - .7, RF, -2.9, x + .7, RF + .12, -2.0, conc, skip='yY')
    m = S.mat('metal', 'a9adac', rough=.7, metal=.3)
    S.tube([(3.0, RF, 3.0), (3.0, RF + 7.5, 3.0)], .05, m, n=8)
    with S.of(lod=1):
        for y, l in ((7.2, 1.2), (6.6, .9), (5.6, 1.5)):
            S.tube([(3.0 - l / 2, RF + y, 3), (3 + l / 2, RF + y, 3)], .012, m, n=5)
        for a in (.5, 2.6, 4.7):
            S.tube([(3, RF + 5.4, 3), (3 + 3.2 * math.cos(a), RF, 3 + 3.2 * math.sin(a))], .006, S.mat('metal', '5a5d5e'), n=4, caps=False)
    for x, z in ((-1.8, 5.2), (20.5, 5.5)):
        with S.at(x, RF + 1.1, z, .5):
            S.lathe([(0.02, 0.0), (.3, .04), (.55, .15), (.72, .30)], S.mat('metal', 'd9dad6', rough=.8), n=24, ax='z')
            S.lathe([(0.02, -.02), (.3, .02), (.55, .13), (.72, .30)][::-1], S.mat('metal', 'c2c4c0', rough=.8), n=24, ax='z')
        S.tube([(x, RF, z), (x, RF + 1.1, z)], .04, m, n=8)


def inside(S, rng):
    S.room(-6.78, P - .05, -Z + .2, X - .2, C1 + .03, Z - .2)
    wl, ceil = S.mat('plaster', 'd3d1bf'), S.mat('plaster', 'dbdad2')
    wood = S.mat('wood', '7a5a3c')
    tile = S.mat('tiles', 'a39c8c', rough=.55)
    y0, y1 = P, C1
    iz, ix = Z - .24, X - .24
    S.poly([(-7.0, P + .002, iz), (ix, P + .002, iz), (ix, P + .002, -iz), (-7.0, P + .002, -iz)], tile)
    t = .12
    # 복도의 두 벽
    partition(S, -5.12, 1.2, ix, 1.2 + t, y0, y1, wl, doors=[(5.12 - 1.5, 3.0, 2.6), (5.12 + 7.0, 1.0, 2.1), (5.12 + 15.0, 1.0, 2.1)], skip='yY')
    partition(S, -5.12, -1.2 - t, ix, -1.2, y0, y1, wl, doors=[(5.12 + 9.0, 1.7, 2.15), (5.12 + 18.0, 1.0, 2.1)], skip='yY')
    # 방 사이
    partition(S, 5.0, 1.2 + t, 5.0 + t, iz, y0, y1, wl, skip='yY')
    partition(S, 13.0, 1.2 + t, 13.0 + t, iz, y0, y1, wl, doors=[(3.18, 1.0, 2.1)], skip='yY')
    partition(S, 5.9, -iz, 5.9 + t, -1.2 - t, y0, y1, wl, skip='yY')
    partition(S, -5.12, 1.2 + t, -5.0, iz, y0, y1, wl, skip='yY')
    partition(S, -6.9, -1.2, -6.78, 1.2, y0, y1, wl, skip='yY')              # 동쪽 복도 끝(무너진 쪽)
    heap(S, rng, -5.6, 0, 1.2, 1.15, 1.3, 18, y=P, bars=3)
    # 허리까지 칠한 띠와 걸레받이
    gr = S.mat('plaster', '74867a')
    sk = S.mat('wood', '4c3c2e')
    for a, b, z, s in ((-5.12, -1.5, 1.2, -1), (1.5, 7.0, 1.2, -1), (8.0, 15.0, 1.2, -1), (16.0, ix, 1.2, -1), (-5.12, 9.0, -1.2, 1), (10.7, 18.0, -1.2, 1), (19.0, ix, -1.2, 1)):
        S.box(a, y0, z, b, y0 + 1.25, z + s * .008, gr, skip='yxX')
        S.box(a, y0, z, b, y0 + .10, z + s * .016, sk, skip='yxX')
        with S.of(lod=1):
            S.box(a, y0 + 1.25, z, b, y0 + 1.31, z + s * .02, wood, skip='xX')
    # 문짝: 활짝 열린 것과 떨어진 것
    for x, z, a, w in ((7.0, 1.32, 1.45, .96), (16.0, 1.32, math.pi - 1.2, .96), (9.0, -1.32, -1.5, .82), (10.7, -1.32, math.pi + 1.35, .82), (18.0, -1.32, -1.25, .96)):
        with S.at(x, P, z, a):
            S.box(0, .02, -.02, w, 2.06, .02, wood, b=.003)
            with S.of(lod=1):
                S.cyl(w - .08, 1.0, .05, .018, 1.03, S.mat('metal', 'b5b0a0', rough=.4, metal=.8), n=8)
    # 천장의 등
    for x in np.arange(-3.6, 21, 3.4):
        striplight(S, x, C1, 0, on=1.0 if rng.random() > .35 else 0.0)
    for x, z in ((-2.6, 4.5), (2.6, 4.5), (9.0, 4.5), (17.4, 4.5), (9.0, -4.6), (13.6, -4.6), (18.6, -4.6)):
        striplight(S, x, C1, z, on=1.0 if rng.random() > .4 else 0.0)
    # ---- 상황실(상황판, 책상들, 무전기)
    S.sign('map', 13.9, P + 1.75, -iz + .03, 4.4, 1.9)
    S.sign('screen', 20.0 + .0, P + 1.8, -iz + .03, 1.7, 1.05)
    S.box(11.55, P + .75, -iz, 16.25, P + 2.75, -iz + .025, S.mat('wood', '5d4a38'))      # (뒤의 창을 막은 판: 밖에서도 보임)
    for i, (x, z, a) in enumerate(((9.4, -5.6, 0), (12.1, -4.9, 0), (14.8, -4.9, 0), (17.5, -5.2, .12), (12.1, -2.9, math.pi), (15.2, -3.0, math.pi - .1))):
        S.prop('metal_office_desk', x, P, z, a, solid='metal')
        S.prop('SchoolChair_01', x + rng.uniform(-.4, .4), P, z + (.85 if abs(a) < 1 else -.85), a + math.pi + rng.uniform(-.7, .7))
        if i in (1, 2, 4):
            S.prop('classic_laptop', x + rng.uniform(-.3, .3), P + .755, z, a + rng.uniform(-.2, .2))
    S.prop('vintage_radio_transceiver', 9.4, P + .755, -5.6, 0, scale=.8)
    S.prop('projector_screen', 7.2, P, -6.4, .7)
    S.prop('metal_tool_chest', 20.9, P, -2.2, -1.57)
    # ---- 앞쪽 방 둘과 로비
    for x, z, a in ((7.6, 5.6, 0), (10.6, 5.4, .05), (15.2, 5.8, 0), (18.6, 5.5, -.1)):
        S.prop('metal_office_desk', x, P, z, a, solid='metal')
        S.prop('SchoolChair_01', x + .2, P, z - .9, a + rng.uniform(-.6, .6))
    S.prop('cardboard_box_01', 12.2, P, 2.2, .4)
    S.prop('cardboard_box_01', 12.0, P + .0, 3.1, 1.2)
    S.prop('industrial_storage_cart', 20.6, P, 2.4, 1.57, solid='metal')
    S.box(-4.6, P, 3.4, -3.7, P + 1.08, 6.8, wood, b=.02, solid='wood')            # 안내 데스크
    S.box(-4.7, P + 1.08, 3.3, -3.6, P + 1.13, 6.9, S.mat('concrete', '6f6a62', rough=.5), b=.01)
    S.sign('board', -4.98, P + 1.7, 2.4, 1.3, .9, math.pi / 2)
    S.prop('korean_fire_extinguisher_01', 5.4 - .8, P, 1.55, .2)
    for i in range(26):          # 바닥에 흩어진 종이
        x, z = rng.uniform(-4, 21), rng.uniform(-7.2, 7.2)
        with S.of(lod=1), S.at(x, P + .006, z, rng.uniform(0, 6.28)):
            S.poly([(-.105, 0, .148), (.105, 0, .148), (.105, 0, -.148), (-.105, 0, -.148)], S.mat('plaster', 'e6e4da'))
