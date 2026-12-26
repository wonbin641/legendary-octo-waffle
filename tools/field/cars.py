"""군용 차량과 낙하산: 천막 덮은 트럭, 유조차, 지프, 견인차. 멀쩡한 것과 불탄 것. 겉모습만, 눈대중으로 지은 것입니다.

앞이 +z, 가운데가 0, 바닥이 y = 0.
"""
import math
import numpy as np
from house import glass
from stuff import CLOTH, LAMP, turn

PI = math.pi
OLIVE = '4c5338'


def wheel(S, x, y, z, r, w, burnt=False, hub=OLIVE, a=0.0):
    """바퀴 하나(축이 x). 불탄 것은 휠만. 멀리서는 열두모 원기둥."""
    sg = 1 if x > 0 else -1
    with S.at(x, y, z, a), S.of(lod=4):
        k, h = S.mat('asphalt', '37363a', rough=1.05, scale=.4), S.mat('metal', '5a4034' if burnt else hub, rough=1.1)
        q = r * (.62 if burnt else .97)
        S.lathe([(q, -w * .42), (q, w * .42)], h if burnt else k, n=12, ax='x')
        o = sg * w * .42
        P = [(q, o), (r * .56, o), (.01, o - sg * .03)]
        S.lathe(P if sg > 0 else P[::-1], h if burnt else k, n=12, ax='x')
        if not burnt:
            P = [(r * .58, o + sg * .004), (.01, o - sg * .02)]
            S.lathe(P if sg > 0 else P[::-1], h, n=12, ax='x')
    with S.at(x, y, z, a), S.of(lod=3):
        if not burnt:
            t = S.mat('asphalt', '37363a', rough=1.05, scale=.4)
            k = r * .62
            S.lathe([(k, -w * .42), (r * .80, -w * .5), (r * .94, -w * .47), (r, -w * .36), (r, w * .36), (r * .94, w * .47), (r * .80, w * .5), (k, w * .42)], t, n=30, ax='x')
            with S.of(lod=3):                      # 바퀴의 홈
                for i in range(30):
                    b = 2 * PI * i / 30
                    for s in (-1, 1):
                        with S.at(s * w * .24, math.cos(b + s * .05) * r, math.sin(b + s * .05) * r, R=turn('x', b + s * .05) @ turn('y', s * .35)):
                            S.box(-w * .2, -.012, -.022, w * .2, .012, .022, t, skip='yxX')
        h = S.mat('metal', '5a4034' if burnt else hub, rough=1.1)
        o = sg * w * .40
        if burnt:                                      # (타이어가 타 없어진 바퀴는 테의 통이 드러남)
            S.lathe([(r * .635, -w * .40), (r * .60, -w * .34), (r * .56, 0), (r * .60, w * .34), (r * .635, w * .40)], h, n=24, ax='x')
        P = [(r * .64, o), (r * .60, o + sg * .012), (r * .52, o - sg * .02), (r * .46, o - sg * .10), (r * .30, o - sg * .11), (r * .27, o - sg * .03), (r * .16, o + sg * .01), (.01, o + sg * .015)]
        S.lathe(P if sg < 0 else P, h, n=24, ax='x') if sg > 0 else S.lathe(P[::-1], h, n=24, ax='x')
        S.lathe([(r * .63, -o), (r * .5, -o * .6), (.01, -o * .55)] if sg < 0 else [(.01, -o * .55), (r * .5, -o * .6), (r * .63, -o)], h, n=20, ax='x')
        if True:
            for i in range(8):
                b = 2 * PI * i / 8
                S.lathe([(.016, o - sg * .11), (.016, o - sg * .085), (.001, o - sg * .085)] if sg > 0 else [(.001, o - sg * .085), (.016, o - sg * .085), (.016, o - sg * .11)], h, n=6, c=(0, math.cos(b) * r * .38, math.sin(b) * r * .38), ax='x')


def lampface(S, x, y, z, r, lit='d9dccf'):
    m = S.mat('metal', '3f4534', rough=.8)
    S.lathe([(r * 1.25, 0), (r * 1.25, .06), (r * 1.02, .075), (r, .05)], m, n=16, c=(x, y, z), ax='z')
    S.lathe([(r * 1.0, .05), (r * .6, .066), (.005, .07)], S.mat('metal', lit, rough=.35, kind=LAMP), n=16, c=(x, y, z), ax='z')


def fender(S, x0, x1, z, y, r, m, a0=.10, a1=.92, t=.04):
    """바퀴 위의 둥근 흙받이."""
    n = 9
    o = [(z + r * math.cos(PI * u), y + r * math.sin(PI * u)) for u in np.linspace(a0, a1, n)]
    i = [(z + (r - t) * math.cos(PI * u), y + (r - t) * math.sin(PI * u)) for u in np.linspace(a0, a1, n)]
    for a in range(n - 1):
        S.prism([o[a], o[a + 1], i[a + 1], i[a]], x0, x1, m, ax='x')


def cab_glass(S, pts, burnt, id_=.4):
    if burnt:
        return
    from stuff import GLASS, LAYER, SPAN
    m = S.mat('metal', '1b2226', rough=id_, kind=GLASS, scale=SPAN[LAYER['metal']])
    S.poly(pts, m, uv=[(0, 0), (1, 0), (1, 1), (0, 1)], two=True)


def truck(S, rng, burnt=False, body='canvas', plate='plate1', tint=OLIVE):
    """바퀴 여섯 자리의 트럭: 6.9 x 2.4 m. body: canvas(천막), open(짐칸만), tank(유조차)."""
    y0 = -.17 if burnt else 0.0
    with S.at(0, y0, 0), S.of(soot=(.62 if burnt else S.soot)):
        g = S.mat('metal', '5f4a3c' if burnt else tint, rough=1.15 if burnt else .95)
        d = S.mat('metal', '43352c' if burnt else '3b4030', rough=1.1)
        k = S.mat('metal', '2f2f2d', rough=1.0)
        # 틀과 바퀴
        for s in (-1, 1):
            S.box(s * .42 - .05, .72, -3.35, s * .42 + .05, .92, 3.05, k)
        for z in (2.25, -1.25, -2.45):
            S.tube([(-.95, .53, z), (.95, .53, z)], .06, k, n=8)
            S.lathe([(.0, -.19), (.15, -.12), (.19, 0), (.15, .12), (.0, .19)], k, n=12, c=(0, .53, z), ax='z')
        for s in (-1, 1):
            wheel(S, s * .98, .53, 2.25, .53, .27, burnt, tint, 0.0)
            for z in (-1.25, -2.45):
                wheel(S, s * 1.02, .53, z, .53, .27, burnt, tint)
                wheel(S, s * .70, .53, z, .53, .25, burnt, tint)
        # 보닛, 흡기 창살, 범퍼, 등
        S.box(-.66, .92, 1.55, .66, 1.70, 3.12, g, b=.07)
        S.box(-.60, .95, 3.10, .60, 1.62, 3.19, d, b=.02)
        with S.of(lod=1):
            for i in range(9):
                S.box(-.50 + i * .125 - .02, 1.0, 3.19, -.50 + i * .125 + .02, 1.56, 3.215, g, skip='z', b=.008)
            for s in (-1, 1):
                for i in range(5):
                    S.box(s * .66 - .008, 1.25, 1.95 + i * .17, s * .66 + .008, 1.50, 2.03 + i * .17, d)
                S.tube([(s * .30, 1.71, 1.75), (s * .30, 1.73, 2.0)], .02, d, n=6)
        S.box(-1.14, .58, 3.26, 1.14, .84, 3.36, g, b=.025)
        for s in (-1, 1):
            S.box(s * .42 - .05, .66, 3.0, s * .42 + .05, .80, 3.28, k)
            S.tube([(s * .62, .72, 3.36), (s * .62, .72, 3.45), (s * .50, .72, 3.45), (s * .50, .72, 3.36)], .018, k, n=6)
            fender(S, *sorted((s * .66, s * 1.15)), 2.25, .60, .68, g)
            S.box(*sorted((s * .70, s * 1.12))[:1], 1.02, 2.86, sorted((s * .70, s * 1.12))[1], 1.32, 2.96, g, b=.03)
            lampface(S, s * .91, 1.17, 2.94, .10, '3b3a36' if burnt else 'd9dccf')
            with S.of(lod=1):
                lampface(S, s * 1.08, 1.36, 2.70, .035, 'b06a2a')
        # 운전칸
        S.box(-1.05, .92, .55, 1.05, 1.62, 1.62, g, b=.03)
        S.box(-1.06, 2.36, .50, 1.06, 2.48, 1.50, g, b=.05)
        for s in (-1, 1):
            S.box(*sorted((s * 1.05, s * .99))[:1], 1.62, .52, sorted((s * 1.05, s * .99))[1], 2.38, .62, g)
            S.prism([(1.60, 1.60), (1.52, 1.60), (1.34, 2.38), (1.42, 2.38)], *sorted((s * .99, s * 1.05)), g, ax='x')
            with S.of(lod=1):
                S.box(*sorted((s * 1.052, s * 1.066))[:1], .98, .66, sorted((s * 1.052, s * 1.066))[1], 1.58, 1.50, g, b=.004)
                S.tube([(s * 1.07, 1.45, .74), (s * 1.09, 1.45, .74), (s * 1.09, 1.45, .88), (s * 1.07, 1.45, .88)], .011, d, n=5)
                S.box(s * .82 - .2, .55, .78, s * .82 + .2, .59, 1.28, k)
                if not burnt:
                    S.tube([(s * 1.05, 1.75, 1.55), (s * 1.30, 1.85, 1.66), (s * 1.30, 2.1, 1.66)], .012, k, n=5)
                    S.box(s * 1.30 - .08, 1.85, 1.65, s * 1.30 + .08, 2.15, 1.68, k, b=.01)
            cab_glass(S, [(s * 1.02, 1.64, .64), (s * 1.02, 1.64, 1.50), (s * 1.02, 2.36, 1.36), (s * 1.02, 2.36, .64)], burnt, .23)
        S.box(-.03, 1.62, 1.50, .03, 2.38, 1.52, g) if burnt else None
        for a, b in ((-.97, -.03), (.03, .97)):
            cab_glass(S, [(a, 1.64, 1.55), (b, 1.64, 1.55), (b, 2.36, 1.38), (a, 2.36, 1.38)], burnt, .52)
        S.box(-1.0, 1.62, .50, 1.0, 2.38, .55, g)
        S.box(-.95, 1.55, .62, .95, 1.62, 1.55, k)
        with S.of(lod=1):
            sx = -.45
            S.lathe([(.20, 0), (.215, .012), (.20, .024), (.185, .012), (.20, 0)][::-1], k, n=18, c=(sx, 1.78, 1.28), ax='z')
            for q in (-.5, .5):
                S.box(q - .28, 1.55, .66, q + .28, 1.95, .80, S.mat('burlap', '3a3a30'), b=.03)
        # 짐칸
        if body in ('canvas', 'open'):
            w = S.mat('wood', '4f5238' if not burnt else '3a2c22')
            S.box(-1.16, 1.02, -3.42, 1.16, 1.14, .42, g, b=.01)
            for z in (-3.1, -2.2, -1.3, -.4, .2):
                S.box(-1.1, .92, z - .05, 1.1, 1.02, z + .05, k)
            for s in (-1, 1):
                if not burnt or s > 0:
                    S.box(s * 1.16 - .03, 1.14, -3.42, s * 1.16 + .03, 1.78, .42, w)
                for z in (-3.36, -2.4, -1.45, -.5, .36):
                    S.box(s * 1.19 - .025, 1.0, z - .045, s * 1.19 + .025, 1.86, z + .045, g)
            S.box(-1.16, 1.14, .38, 1.16, 1.95, .44, w)
            S.box(-1.16, 1.14, -3.45, 1.16, 1.74, -3.39, w) if not burnt else None
            hoop = lambda z, o=0.0, sag=0.0: [(-1.13 - o, 1.80, z), (-1.10 - o, 2.42, z), (-.82, 2.78 + o - sag * .5, z), (0, 2.92 + o - sag, z), (.82, 2.78 + o - sag * .5, z), (1.10 + o, 2.42, z), (1.13 + o, 1.80, z)]
            for z in (-3.35, -2.4, -1.45, -.5, .36):
                S.tube(hoop(z), .018, d, n=6, bend=.25)
            if body == 'canvas' and not burnt:
                c = S.mat('burlap', '565b3c', rough=1.15, kind=CLOTH, scale=1.2)
                rows = []
                for i, z in enumerate(np.linspace(-3.42, .42, 17)):
                    u = (i % 4) / 4
                    sag = .07 * math.sin(PI * u)
                    q = np.array(hoop(z, .02, sag))
                    f = np.concatenate([[q[0] - [0, .62, 0]], [q[0] - [0, .25, 0]], q, [q[-1] - [0, .25, 0]], [q[-1] - [0, .62, 0]]])
                    f[:3, 0] += rng.normal(0, .012, 3)
                    f[-3:, 0] += rng.normal(0, .012, 3)
                    # 고르게 나눠 둥글게
                    t = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(f, axis=0), axis=1))])
                    s = np.linspace(0, t[-1], 21)
                    rows.append(np.stack([np.interp(s, t, f[:, j]) for j in range(3)], 1))
                S.skin(rows, c, close=False, flip=True, two=True)
                r = np.array(rows[-1])
                S.skin([r, r * [0, 0, 1] + [0, 1.9, 0]], c, close=False, flip=True, two=True)
                r = np.array(rows[0])                       # 뒤의 걷어 올린 자락
                S.skin([r[5:-5], r[5:-5] * [.98, 1, 1] + [0, -.34, .05]], c, close=False, two=True)
            for z in (-2.6, -.6):
                S.box(-1.02, 1.42, z - .9, -.72, 1.48, z + .9, w)
                S.box(.72, 1.42, z - .9, 1.02, 1.48, z + .9, w)
        else:
            n = 26
            rows = []
            for z, q in ((-3.38, .0), (-3.36, .80), (-3.28, .96), (-3.1, 1.0), (-2.2, 1.0), (-1.2, 1.0), (-.2, 1.0), (.22, 1.0), (.36, .96), (.42, .80), (.44, .0)):
                a = -np.arange(n) * 2 * PI / n
                rows.append(np.stack([np.cos(a) * 1.13 * max(q, .02), 1.86 + np.sin(a) * .74 * max(q, .02), np.full(n, z)], 1))
            S.skin(rows, g, flip=True)
            for z in (-2.7, -1.3, .0):
                a = -np.arange(n) * 2 * PI / n
                S.skin([np.stack([np.cos(a) * 1.145, 1.86 + np.sin(a) * .755, np.full(n, z + o)], 1) for o in (-.035, .035)], d, flip=True)
            for z in (-2.9, -1.6, -.3):
                S.box(-.7, .92, z - .1, .7, 1.24, z + .1, k)
            S.box(-.35, 2.58, -2.6, .35, 2.66, .1, d, b=.02)
            for z in (-2.1, -.5):
                S.cyl(0, 2.6, z, .26, 2.80, g, n=18)
            S.box(-1.12, 1.0, -3.5, 1.12, 1.4, -3.32, g, b=.02)
            with S.of(lod=1):
                S.box(-1.15, 1.80, -3.0, 1.15, 1.92, .1, S.mat('metal', 'a8382a' if not burnt else '5a3a2e', rough=.9), skip='yY')
                ladder_(S, .75, 1.0, 2.6, -3.42, d)
        # 뒤의 등과 번호판, 연료통, 예비 바퀴, 흙받이
        with S.of(lod=1):
            for s in (-1, 1):
                S.box(s * .92 - .09, .80, -3.50, s * .92 + .09, .92, -3.42, d, b=.01)
                S.box(s * .92 - .07, .82, -3.515, s * .92 + .07, .90, -3.50, S.mat('metal', '8c2a22', rough=.4, kind=LAMP), skip='Z')
                S.box(s * .86 - .28, .34, -3.12, s * .86 + .28, .92, -3.10, k)
            if not burnt:
                S.sign(plate, 0, .71, 3.372, .62, .155)
                S.sign(plate, 0, .82, -3.47, .62, .155, PI)
        S.lathe([(.0, -.42), (.24, -.41), (.26, -.38), (.26, .38), (.24, .41), (.0, .42)], d, n=18, c=(-.86, .74, .02), ax='z')
        S.box(.62, .56, -.36, 1.08, .92, .36, d, b=.02)
        # 부딪치는 상자
        S.solid(-1.1, -y0 * 0, 1.55, 1.1, 1.7, 3.36, 'metal')
        S.solid(-1.06, .45, .5, 1.06, 2.48, 1.6, 'metal')
        S.solid(-1.2, .5, -3.45, 1.2, 1.8 if body == 'open' or burnt else 2.9, .45, 'metal')
        for z in (2.25, -1.25, -2.45):
            for s in (-1, 1):
                S.solid(s * .95 - .2, 0, z - .45, s * .95 + .2, .6, z + .45, 'rubber')
    if burnt:
        S.sign('scorch2', 0, .02, -.6, 7.5, 9.5, R=turn('x', -PI / 2))


def ladder_(S, x, y0, y1, z, m):
    for s in (-.17, .17):
        S.tube([(x + s, y0, z), (x + s, y1, z)], .016, m, n=5)
    for y in np.arange(y0 + .2, y1, .28):
        S.tube([(x - .17, y, z), (x + .17, y, z)], .011, m, n=5, caps=False)


def jeep(S, rng, burnt=False, top=True, tint=OLIVE, plate='plate2'):
    """작은 지프: 3.8 x 1.65 m."""
    y0 = -.13 if burnt else 0.0
    with S.at(0, y0, 0), S.of(soot=(.62 if burnt else S.soot)):
        g = S.mat('metal', '5f4a3c' if burnt else tint, rough=1.15 if burnt else .95)
        d = S.mat('metal', '43352c' if burnt else '3b4030', rough=1.1)
        k = S.mat('metal', '2f2f2d', rough=1.0)
        for s in (-1, 1):
            S.box(s * .36 - .04, .45, -1.75, s * .36 + .04, .58, 1.85, k)
            for z in (1.16, -1.10):
                wheel(S, s * .69, .37, z, .37, .20, burnt, tint)
        for z in (1.16, -1.10):
            S.tube([(-.65, .37, z), (.65, .37, z)], .045, k, n=8)
        # 몸통
        S.box(-.74, .56, -1.78, .74, .66, .62, g, b=.01)
        for s in (-1, 1):
            S.prism([(-1.78, .60), (.62, .60), (.62, 1.18), (.40, 1.18), (.28, .84), (-.38, .84), (-.52, 1.18), (-1.78, 1.18)], *sorted((s * .74, s * .79)), g, ax='x')
            S.box(*sorted((s * .42, s * .74))[:1], .66, -1.75, sorted((s * .42, s * .74))[1], .92, -.62, g, b=.02)
            fender(S, *sorted((s * .55, s * .82)), 1.16, .42, .48, g, .05, .95)
            S.box(*sorted((s * .55, s * .82))[:1], .82, .60, sorted((s * .55, s * .82))[1], .87, 1.02, g, b=.01)
        S.box(-.79, .60, -1.82, .79, 1.18, -1.77, g, b=.01)
        # 보닛, 앞
        S.prism([(.58, .62), (1.70, .62), (1.70, 1.02), (.58, 1.14)], -.56, .56, g, ax='x')
        S.box(-.62, .60, 1.68, .62, 1.06, 1.75, g, b=.02)
        with S.of(lod=1):
            for i in range(7):
                S.box(-.24 + i * .08 - .016, .70, 1.745, -.24 + i * .08 + .016, .98, 1.76, k, skip='z')
            for s in (-1, 1):
                S.box(s * .56 - .008, .9, .8, s * .56 + .008, .98, 1.3, d)
                S.box(s * .66 - .06, .68, -1.86, s * .66 + .06, .78, -1.82, S.mat('metal', '8c2a22', rough=.4, kind=LAMP))
        for s in (-1, 1):
            lampface(S, s * .44, .88, 1.74, .085, '3b3a36' if burnt else 'd9dccf')
        S.box(-.80, .46, 1.88, .80, .60, 1.97, g, b=.02)
        for s in (-1, 1):
            S.box(s * .36 - .03, .47, 1.8, s * .36 + .03, .57, 1.9, k)
        # 앞유리 틀
        for a in ((-.70, 1.12, -.64, 1.66), (.64, 1.12, .70, 1.66), (-.70, 1.61, .70, 1.67), (-.70, 1.12, .70, 1.17), (-.02, 1.12, .02, 1.66)):
            with S.at(0, 1.12, .56, R=turn('x', -.16)):
                S.box(a[0], a[1] - 1.12, -.02, a[2], a[3] - 1.12, .02, g, b=.004)
        for a, b in ((-.64, -.02), (.02, .64)):
            with S.at(0, 1.12, .56, R=turn('x', -.16)):
                cab_glass(S, [(a, .05, 0), (b, .05, 0), (b, .49, 0), (a, .49, 0)], burnt, .61)
        # 자리와 운전대
        c = S.mat('burlap', '3d3e30', scale=1.2)
        if not burnt:
            for x in (-.36, .36):
                S.box(x - .22, .72, -.50, x + .22, .84, -.06, c, b=.04)
                S.box(x - .22, .84, -.58, x + .22, 1.28, -.48, c, b=.04)
            S.box(-.60, .92, -1.55, .60, 1.02, -1.15, c, b=.04)
        with S.of(lod=1):
            with S.at(-.36, 1.08, .30, R=turn('x', .5)):
                S.lathe([(.18, 0), (.193, .01), (.18, .02), (.167, .01), (.18, 0)][::-1], k, n=18, ax='z')
            S.box(-.70, .95, .50, .70, 1.12, .56, d)
        # 천막과 살
        for z, h in ((-.62, 1.78), (-1.72, 1.72)):
            S.tube([(-.74, 1.15, z), (-.70, h - .1, z), (-.58, h, z), (.58, h, z), (.70, h - .1, z), (.74, 1.15, z)], .016, d, n=6, bend=.1)
        if top and not burnt:
            t = S.mat('burlap', '5a5f40', rough=1.15, kind=CLOTH, scale=1.2)
            R = []
            for z, h in ((.50, 1.68), (.2, 1.72), (-.2, 1.77), (-.62, 1.81), (-1.15, 1.77), (-1.74, 1.74)):
                R.append([(-.76, h - .30, z), (-.73, h - .10, z), (-.60, h, z), (-.2, h + .02, z), (.2, h + .02, z), (.60, h, z), (.73, h - .10, z), (.76, h - .30, z)])
            S.skin(R, t, close=False, two=True)
            S.skin([[(x, 1.74 - abs(x) ** 4 * .5, -1.76) for x in np.linspace(-.7, .7, 6)], [(x * 1.06, 1.16, -1.80) for x in np.linspace(-.7, .7, 6)]], t, close=False, two=True)
        wheel(S, .30, .98, -1.95, .36, .19, burnt, tint, PI / 2)
        if not burnt:
            S.prop('metal_jerrycan_green', -.42, .72, -1.94, 0)
            S.sign(plate, 0, .53, 1.982, .5, .125)
        S.solid(-.82, 0, -2.0, .82, 1.15, 1.95, 'metal')
        S.solid(-.72, 1.15, -1.75, .72, 1.75, .55, 'grate' if burnt else 'metal')
    if burnt:
        S.sign('scorch1', 0, .02, 0, 5.4, 4.6, R=turn('x', -PI / 2))


def tug(S, rng, tint='b8942e'):
    """비행기를 끄는 납작한 차: 3.4 x 1.8 x 1.2 m."""
    g, k = S.mat('metal', tint, rough=.9), S.mat('metal', '30302e', rough=1.0)
    S.prism([(-1.7, .34), (1.7, .34), (1.7, .84), (1.45, 1.02), (.35, 1.04), (.30, .72), (-.55, .72), (-.60, .98), (-1.6, .98), (-1.7, .86)], -.86, .86, g, ax='x')
    for s in (-1, 1):
        for z in (1.08, -1.06):
            wheel(S, s * .80, .36, z, .36, .24, False, '6d6e66')
        lampface(S, s * .62, .66, 1.70, .08)
    S.box(-.9, .30, 1.68, .9, .50, 1.80, k, b=.03)
    S.box(-.9, .30, -1.80, .9, .50, -1.68, k, b=.03)
    c = S.mat('burlap', '33332c', scale=1.2)
    S.box(-.62, .72, -.52, -.12, .82, -.12, c, b=.03)
    S.box(-.62, .82, -.60, -.12, 1.22, -.50, c, b=.03)
    with S.of(lod=1):
        with S.at(-.36, 1.12, .22, R=turn('x', .6)):
            S.lathe([(.17, 0), (.183, .01), (.17, .02), (.157, .01), (.17, 0)][::-1], k, n=16, ax='z')
        for i in range(6):
            S.box(-.5 + i * .18, .5, 1.70, -.42 + i * .18, .76, 1.715, k, skip='z')
        S.tube([(0, .42, -1.8), (0, .42, -2.05)], .04, k, n=8)
        S.sign('number', 0, .80, -1.712, .9, .24, PI)
    S.solid(-.9, 0, -1.8, .9, 1.02, 1.8, 'metal')


def chute(S, rng, x, z, a=0.0, r=3.4, tint='7e7d5e', h=.62, G=None):
    """땅에 내려앉은 낙하산: 주름진 천, 줄, 벗어 놓은 멜빵. 천의 색은 하늘에 떠 있는 것(raidart.gd의 canopy)의 두 색 가운데."""
    m = S.mat('burlap', tint, rough=1.1, kind=CLOTH, scale=2.2)
    K, N = 10, 84
    ph = rng.uniform(0, 6.28, 6)
    rows = []
    # 땅의 높이(자기 좌표에서)
    ca, sa = math.cos(a), math.sin(a)
    gy = (lambda px, pz: float(G.height(x + px * ca + pz * sa, z - px * sa + pz * ca))) if G is not None else (lambda px, pz: 0.0)
    for i in range(K + 1):
        t = i / K
        row = []
        for j in range(N):
            w = -2 * PI * j / N
            e = 1 + .16 * math.sin(2 * w + ph[0]) + .10 * math.sin(3 * w + ph[1]) + .05 * abs(math.sin(14 * w)) * t ** 4 + .03 * math.sin(9 * w + ph[4]) * t
            pl = abs(math.sin(7 * w + 1.6 * math.sin(2 * w + ph[2]) + t * 1.2)) ** .7 * (.75 + .25 * math.sin(19 * w + ph[5] + 5 * t))
            y = h * (1 - t ** 1.6) * (.45 + .35 * math.sin(w + ph[3] + 2 * t)) * (t > 0) + (.05 + .22 * pl * (1 - .55 * t)) * min(1, t * 3) * (1 - .8 * (i == K))
            px, pz = r * e * max(t, .01) * math.cos(w) * 1.15, r * e * max(t, .01) * math.sin(w) * .86
            row.append((px, gy(px, pz) + max(.05 if t < .99 else -.03, y + .05), pz))
        rows.append(row)
    if hasattr(S, 'bare'):
        S.bare.append([x, z, r * .98])
    with S.at(x, 0, z, a):
        S.skin(rows, m, flip=np.cross(np.subtract(rows[4][3], rows[3][2]), np.subtract(rows[4][2], rows[3][3]))[1] < 0)
        with S.of(lod=1):
            c = S.mat('burlap', 'c9c4ae', scale=2)
            h0 = np.array([r * 2.2, .10 + gy(r * 2.2, .4), .4])
            for i in range(14):
                w = -1.1 + 2.2 * i / 13
                p = np.array([r * 1.14 * math.cos(w), .08, r * .9 * math.sin(w)])
                p[1] += gy(p[0], p[2])
                q = (p + h0) / 2 + [0, 0, rng.normal(0, .30)]
                q[1] = .02 + gy(q[0], q[2])
                S.tube([p, q, h0], .005, c, n=3, caps=False, bend=.8)
            b = S.mat('burlap', '4b4d36')
            with S.at(*h0, rng.uniform(0, 3)):
                S.box(-.24, -.09, -.17, .24, .10, .17, b, b=.05)
                for s in (-1, 1):
                    S.tube([(.1 * s, .02, .15), (.22 * s, -.06, .42), (.05 * s, -.08, .62), (-.1 * s, -.06, .40)], .018, b, n=5, bend=.2)
