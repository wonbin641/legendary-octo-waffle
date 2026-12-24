"""기수: 엔진 덮개와 여닫이판, 9기통 별 모양 엔진, 네 날 프로펠러, 공기 흡입구와 배기관."""
import math
import numpy as np
import form
from hold import *

FLAPS = [(28, 56), (56, 84), (114, 137), (137, 160)]      # 여닫이판의 각(위에서 왼쪽으로)
HINGE = 2.935                                              # 여닫이판이 시작되는 곳
BACK = 2.752                                               # 덮개의 뒤 끝


def cowling(b):
    zo = np.concatenate([[BACK, 2.80, 2.87, HINGE], np.linspace(3.00, 3.40, 6), [3.45, 3.50, 3.54, 3.568, 3.588, 3.600]])
    def full(a):
        a = a % 360
        a = a if a <= 180 else 360 - a
        return not any(p < a < q for p, q in FLAPS)
    A = np.unique(np.concatenate([np.arange(0, 361, 5.0), [v for p in FLAPS for v in p], [360 - v for p in FLAPS for v in p]]))
    P = np.array([form.cowl(A, z) for z in zo])
    # 앞 테두리는 안으로 말려 들어감
    inner = [(0.612, 3.596), (0.597, 3.575), (0.590, 3.54), (0.592, 3.48), (0.604, 3.40), (0.628, 3.25), (0.660, 3.05)]
    I = []
    for r, z in inner:
        a = np.radians(A)
        y = r * np.cos(a) + 0.015
        I.append(np.stack([r * np.sin(a), y, z - 0.075 * y * form.smooth(2.8, 3.5, z)], -1))
    P = np.concatenate([P, np.array(I)])
    fs, m = [], len(A)
    for i in range(len(P) - 1):
        for j in range(m - 1):
            if i < 3 and not full((A[j] + A[j + 1]) / 2):
                continue
            fs.append((i * m + j, i * m + j + 1, (i + 1) * m + j + 1, (i + 1) * m + j))
    p = weld(Piece(P.reshape(-1, 3), fs, 40))
    b.add(p, 'skin', 'body', skin='cowl', tag='cowl')
    # 덮개의 뒤 가장자리와 여닫이판 자리의 안쪽 두께
    z = np.array([BACK, HINGE + 0.03])
    P2 = np.array([form.cowl(A, v, -0.012) for v in (BACK, 2.86, HINGE + 0.05)])
    b.add(sheet(P2, True, 50), 'dark', 'body', tag='one')
    # 여닫이판: 앞은 붙고 뒤는 벌어짐
    for a0, a1 in FLAPS:
        a = np.linspace(a0 + 0.5, a1 - 0.5, 9)
        O = []
        for t in np.linspace(0, 1, 5):
            z = HINGE - 0.003 - t * 0.275
            O.append(form.cowl(a, max(z, 2.71), 0.004 + 0.110 * t ** 1.15) + [0, 0, min(z - 2.71, 0) * 1.0])
        O = np.array(O)
        N = unit(np.stack([O[..., 0], O[..., 1] - 0.015, np.full(O.shape[:2], 0.3)], -1))
        q = shell(O, O - N * 0.007, 30)
        b.both(bevel(q, 0.0015, 1, 60), 'skin', 'body', skin='cowl', tag='gill')
        for k in (0.2, 0.8):                                  # 여닫는 막대
            am = a0 + (a1 - a0) * k
            p0, p1 = form.cowl(am, 2.80, 0.045), form.cowl(am, 2.86, -0.06)
            b.both(tube([p0, p1], 0.007, 8), 'steel', 'body')
    # 안쪽 통과 방화벽(틈으로 들여다보이는 어두운 곳)
    b.add(lathe([(0.705, 2.70), (0.700, 2.98), (0.62, 3.02), (0.30, 3.04), (0, 3.04)], 48, smooth=40), 'dark', 'body', tag='one')
    b.add(lathe([(0.762, 2.712), (0.70, 2.716), (0.40, 2.72)], 48).at(0, 0.015, 0), 'dark', 'body', tag='one')
    # 덮개를 잠그는 띠와 고리, 가로 이음
    for z, w in ((3.27, 0.0045),):
        P = form.cowl(np.arange(0, 360, 5.0), z)
        N = unit(P - np.array([0, 0.015, 0]) - np.array([0, 0, 1.0]) * P[:, 2:3])
        b.add(ribbon(P, N, w), 'gap', 'body', tag='flat')
    for a in (90, 0.0, 180):
        zs = np.linspace(HINGE + 0.01 if a == 90 else BACK, 3.47, 14)
        P = np.array([form.cowl(a, z) for z in zs])
        N = np.tile(unit(form.cowl(a, 3.0) - [0, 0.015, form.cowl(a, 3.0)[2]]), (14, 1))
        r = ribbon(P, N, 0.0045, closed=False)
        (b.both if a == 90 else b.add)(r, 'gap', 'body', tag='flat')
    for a in (86, 94, 60, 120, 150):
        for z in (3.02, 3.36):
            c = form.cowl(a, z)
            n = unit(c - [0, 0.015, c[2]])
            b.both((box(0.022, 0.070, 0.008, 0.002) + box(0.012, 0.030, 0.014, 0.003).at(0, 0.012, 0.004)).mat3(look(n, (0, 0, 1))).at(*(c + n * 0.003)), 'skin_dark', 'body', 'clasp')


def scoops(b):
    # 위쪽 공기 흡입구(기화기): 앞이 뚫린 낮은 지붕
    st = [(3.505, 0.190, 0.090), (3.44, 0.200, 0.097), (3.30, 0.205, 0.103), (3.12, 0.205, 0.103), (2.95, 0.198, 0.088), (2.80, 0.186, 0.060), (2.62, 0.170, 0.022), (2.50, 0.155, -0.012)]
    R, Q = [], []
    for z, w, h in st:
        y0 = float(form.cowl(0, max(z, 2.71))[1]) - 0.035
        zz = float(form.cowl(0, max(z, 2.71))[2]) + min(z - 2.71, 0)
        sec = [(math.copysign(abs(math.sin(a)) ** 0.55, math.sin(a)) * w, y0 + (h + 0.035) * abs(math.cos(a)) ** 0.5) for a in np.linspace(-math.pi / 2, math.pi / 2, 23)]
        R.append([(x, y, zz) for x, y in sec])
        Q.append([(x * 0.90, y0 + (y - y0) * 0.86, zz) for x, y in sec])
    b.add(loft(R, caps=False, smooth=40, closed=False), 'skin_dark', 'body')
    lip = loft([R[0], [(x * 0.955, y * 1.0 - 0.006, z + 0.006) for x, y, z in R[0]], Q[0], [(x, y, z - 0.10) for x, y, z in Q[0]], [(x * 0.8, y, z - 0.35) for x, y, z in Q[0]]], caps=False, smooth=50, closed=False)
    b.add(lip, 'skin_dark', 'body')
    y0, zz = Q[0][0][1], Q[0][0][2]
    b.add(prism([(p[0] * 0.8, p[1]) for p in Q[0]], 0.004).at(0, 0, zz - 0.33), 'dark', 'body')
    for x in (-0.06, 0.06):
        b.add(box(0.006, 0.075, 0.20, 0.002).at(x, y0 + 0.055, zz - 0.13), 'dark', 'body')
    # 아래쪽 기름 식히개: 둥근 입, 뒤는 넓은 출구
    st = [(2.925, 0.196, 0.168, -0.862), (2.905, 0.212, 0.184, -0.860), (2.86, 0.222, 0.194, -0.858), (2.70, 0.228, 0.198, -0.862), (2.50, 0.228, 0.192, -0.872), (2.32, 0.222, 0.172, -0.888), (2.195, 0.212, 0.142, -0.905)]
    sup = lambda a, w, h, n: (w * math.copysign(abs(math.cos(a)) ** (2 / n), math.cos(a)), h * math.copysign(abs(math.sin(a)) ** (2 / n), math.sin(a)))
    ang = np.linspace(0, 2 * math.pi, 49)[:-1]
    R = [[(sup(a, w, h, 2.2 + 1.4 * i / 6)[0], y + sup(a, w, h, 2.2 + 1.4 * i / 6)[1], z) for a in ang] for i, (z, w, h, y) in enumerate(st)]
    IN = [[(x * k, -0.862 + (y + 0.862) * k, z) for x, y, _ in R[0]] for k, z in ((0.93, 2.930), (0.86, 2.915), (0.84, 2.88), (0.86, 2.78))]
    b.add(loft(IN[::-1] + R + [[(x * 0.95, -0.905 + (y + 0.905) * 0.93, z + 0.0) for x, y, z in R[-1]], [(x * 0.95, -0.905 + (y + 0.905) * 0.93, z + 0.12) for x, y, z in R[-1]]], caps=False, smooth=40), 'blue', 'body')
    b.add(Piece(IN[-1], [tuple(range(48))], 30), 'dark', 'body')
    b.add(prism([(x * 0.94, y) for x, y, _ in R[-1]], 0.004).at(0, 0, 2.31), 'dark', 'body')
    for i in range(7):                                    # 입 안의 살
        y = -0.862 + (i - 3) * 0.040
        w = 0.160 * math.sqrt(max(0.05, 1 - ((i - 3) * 0.040 / 0.145) ** 2))
        b.add(box(2 * w, 0.004, 0.045, 0.0015).rot('x', -28).at(0, y, 2.825), 'black', 'body')
    b.add(box(0.36, 0.008, 0.13, 0.002).rot('x', 20).at(0, -1.036, 2.165), 'blue', 'body')
    # 오른쪽: 데운 공기 통과 배기관
    st = [(2.62, 0.105, 0.125, -0.845), (2.58, 0.118, 0.140, -0.850), (2.45, 0.122, 0.146, -0.858), (2.25, 0.112, 0.135, -0.868), (2.02, 0.078, 0.095, -0.868), (1.86, 0.040, 0.050, -0.850)]
    R = [[(x0 + sup(a, w, h, 2.8)[0], 0.005 + sup(a, w, h, 2.8)[1] - 0.05 * (2.62 - z), z) for a in ang] for z, w, h, x0 in st]
    b.add(loft(R, caps=True, smooth=40), 'skin_green', 'body')
    b.add(lathe([(0.070, -0.06), (0.070, 0.05), (0.078, 0.058), (0.086, 0.05), (0.088, -0.02), (0.088, -0.06)], 32, smooth=40).at(-0.872, 0.012, 2.655), 'skin_green', 'body')
    b.add(cyl(0.071, 0.004, 'z', 0).at(-0.872, 0.012, 2.612), 'dark', 'body')
    for k in range(4):
        b.add(box(0.13, 0.004, 0.03, 0.001).at(-0.872, -0.030 + 0.028 * k, 2.640), 'dark', 'body')
    P = [(-0.72, -0.285, 2.52), (-0.835, -0.300, 2.30), (-0.945, -0.325, 2.06), (-1.090, -0.375, 1.80)]
    b.add(sweep(spline(P, 0.03), circle(0.082, 24), caps=False, smooth=60), 'exhaust', 'body')
    q = spline(P, 0.03)
    b.add(sweep(q[::-1], [(a, -c) for a, c in circle(0.074, 24)][::1], caps=False, smooth=60, up=(0, 1, 0)).scale(1, 1, 1), 'soot', 'body', tag='pipein')
    d = unit(q[-1] - q[-2])
    b.add(ring(0.0855, 0.073, 0.014, 'z', 0.003, 28).mat3(look(d)).at(*q[-1]), 'exhaust', 'body')
    b.add(ring(0.094, 0.080, 0.030, 'z', 0.004, 28).mat3(look(unit(q[len(q) // 2] - q[len(q) // 2 - 1]))).at(*q[len(q) // 2]), 'exhaust', 'body')
    b.add(prism(rrect(0.30, 0.24, 0.05, 5), 0.006, b=0.002).mat3(look((-0.96, -0.15, 0.22))).at(-0.815, -0.292, 2.33), 'exhaust', 'body')
    # 기수의 작은 덮개들: 옆의 돌기(왼쪽 그림), 점검 뚜껑
    for z, y, l in ((1.86, -0.02, 0.17),):
        c, n = on_body(z, y)
        p = ball(1.0, 20, 10).scale(0.026, 0.040, l / 2)
        b.both(p.at(*c), 'skin_dark', 'body')
    for z, y, w, h, sd in ((1.18, -0.16, 0.12, 0.070, 1), (0.86, -0.10, 0.27, 0.095, 1), (1.42, -0.52, 0.19, 0.17, 1), (1.30, -0.10, 0.20, 0.14, -1), (0.92, -0.48, 0.17, 0.15, -1)):
        P, N = body_path(round_path(z + w / 2, z - w / 2, y - h / 2, y + h / 2, 0.022, 4, 0.05), sd)
        b.add(ribbon(P, N, 0.0032), 'gap', 'body', tag='flat')
        c, n = on_body(z, y, sd)
        b.add(lathe([(0, 0.003), (0.009, 0.003), (0.011, 0)], 12).mat3(look(n)).at(*on_body(z - w / 2 + 0.02, y, sd)[0]), 'steel', 'body', 'latch3')


def engine(b):
    Z = 3.17                                              # 기통이 놓인 면
    # 앞 덮개: 감속기 집과 크랭크 집
    b.add(lathe([(0.285, 3.02), (0.292, 3.06), (0.292, 3.27), (0.300, 3.275), (0.300, 3.295), (0.286, 3.300), (0.272, 3.335), (0.262, 3.40), (0.268, 3.405), (0.268, 3.425), (0.245, 3.430), (0.205, 3.50), (0.165, 3.575), (0.135, 3.635),
                 (0.140, 3.640), (0.140, 3.662), (0.112, 3.668), (0.100, 3.71), (0.082, 3.715), (0.082, 3.80), (0, 3.80)], 54, smooth=32), 'enblue', 'body')
    b.bolts(around(18, 0.284, 'z', 5, (0, 0, 3.300)), (0, 0, 1), 0.0085, 0.010, 'steel', 'body')
    b.bolts(around(18, 0.256, 'z', 0, (0, 0, 3.426)), (0, 0, 1), 0.0075, 0.009, 'steel', 'body')
    b.bolts(around(10, 0.127, 'z', 0, (0, 0, 3.663)), (0, 0, 1), 0.0070, 0.008, 'steel', 'body')
    # 기통 하나: 바깥(반지름 방향)을 z축으로 두고 만든 뒤 아홉 번 돌림
    pr = [(0.0, 0.265), (0.118, 0.265), (0.118, 0.283), (0.092, 0.288)]
    h = 0.292
    for i in range(11):
        r = 0.112 + 0.004 * min(i, 6)
        pr += [(0.092, h), (r, h + 0.0045), (r, h + 0.0075), (0.092, h + 0.012)]
        h += 0.0165
    pr += [(0.100, h + 0.002), (0.120, h + 0.004)]
    h += 0.008
    for i in range(8):
        r = 0.140 - 0.0012 * i * i
        pr += [(0.112 - 0.004 * i, h), (r, h + 0.0045), (r, h + 0.0080), (0.110 - 0.004 * i, h + 0.0125)]
        h += 0.0170
    pr += [(0.060, h + 0.008), (0.0, h + 0.010)]
    cy = lathe(pr, 26, smooth=30)
    # 밸브 덮개 둘, 밀대 관 둘, 점화 플러그와 전선, 흡기관
    cap = bevel(prism(round2([(-0.040, -0.036), (0.040, -0.036), (0.046, 0.030), (-0.046, 0.030)], 0.012, 3), 0.060, b=0.006, axis='z'), 0, 0)
    ex = []
    for s in (1, -1):
        ex.append((cap.copy().rot('x', -12).at(s * 0.066, -0.060, h - 0.012), 'engine'))
        ex.append((tube([(s * 0.052, -0.200, 0.235), (s * 0.075, -0.115, 0.585)], 0.0125, 12), 'pipe'))
        ex.append((lathe([(0.017, -0.012), (0.017, 0.012)], 12).aim((s * 0.0545, -0.190, 0.275), (s * 0.075, -0.115, 0.585)), 'steel'))
        ex.append((tube([(s * 0.120, 0.030, 0.555), (s * 0.155, 0.0, 0.560), (s * 0.150, -0.110, 0.470), (s * 0.085, -0.185, 0.330)], 0.0050, 8, 0.02), 'wire'))
        ex.append((cyl(0.012, 0.055, 'x', 0.003, 10).at(s * 0.118, 0.030, 0.555), 'brass'))
        ex.append((hexbolt(0.006, 0.006).rot('x', 90).at(s * 0.066, -0.098, h + 0.004), 'steel'))
    ex.append((tube([(0.070, 0.165, 0.29), (0.095, 0.150, 0.45), (0.080, 0.105, 0.58)], 0.026, 14, 0.03), 'engine'))
    ex.append((box(0.070, 0.012, 0.150, 0.004).at(0.0, -0.128, 0.42), 'engine'))
    B = np.stack([np.array([1.0, 0, 0]), np.array([0, 0, -1.0]), np.array([0, 1.0, 0])], 1)        # 기통의 z(바깥)를 y로, 그 -y를 앞(+z)으로
    for i in range(9):
        R = rot('z', i * 40.0) @ B
        T = np.array([0, 0, Z])
        q = cy.copy()
        q.co = q.co @ R.T + T
        b.add(q, 'engine', 'body', 'cyl')
        for j, (p, m) in enumerate(ex):
            q = p.copy()
            q.co = q.co @ R.T + T
            b.add(q, m, 'body', 'cylx%d' % j)
        # 기통 사이의 바람막이
        q = prism([(-0.052, 0.30), (0.052, 0.30), (0.118, 0.61), (-0.118, 0.61)], 0.005, b=0.001).at(0, 0, 3.075)
        q.co = q.co @ rot('z', i * 40.0 + 20.0).T
        b.add(q, 'dark', 'body', 'baffle')
    # 점화선 고리(푸른 관)와 나사 이음
    b.add(torus(0.318, 0.0165, 'z', 72, 12).at(0, 0, 3.352), 'enblue', 'body')
    for a in range(18):
        c = np.array([0.318 * math.sin(math.radians(a * 20 + 10)), 0.318 * math.cos(math.radians(a * 20 + 10)), 3.352])
        b.add(cyl(0.0215, 0.022, 'z', 0.003, 10).mat3(look(np.cross([0, 0, 1], c - [0, 0, 3.352]))).at(*c), 'steel', 'body', 'nut')
    # 감속기 집 위의 작은 부품: 조속기와 그 관
    b.add(cyl(0.050, 0.10, 'y', 0.006, 24).at(0.0, 0.225, 3.52) + box(0.085, 0.06, 0.07, 0.010, 2).at(0, 0.300, 3.52), 'enblue', 'body')
    b.add(tube([(0.03, 0.315, 3.50), (0.10, 0.345, 3.44), (0.17, 0.32, 3.36)], 0.008, 10, 0.02), 'brass', 'body')
    b.add(box(0.12, 0.05, 0.12, 0.012, 2).at(0, -0.262, 3.40), 'enblue', 'body')


# ================================================================ 프로펠러
RP = 1.80


def blade():
    """위(+y)로 뻗은 날 하나. 앞전은 -x쪽이면서 앞(+z)."""
    from form import PchipInterpolator as I
    ch = I([0.16, 0.26, 0.36, 0.50, 0.70, 0.95, 1.20, 1.42, 1.58, 1.68, 1.745, 1.782, 1.80], [0.104, 0.106, 0.124, 0.178, 0.232, 0.262, 0.268, 0.256, 0.232, 0.202, 0.158, 0.105, 0.040])
    th = I([0.16, 0.26, 0.36, 0.50, 0.70, 0.95, 1.20, 1.50, 1.80], [1.0, 0.98, 0.70, 0.33, 0.175, 0.118, 0.090, 0.072, 0.060])
    tw = I([0.16, 0.36, 0.60, 0.90, 1.20, 1.50, 1.80], [52, 50, 42, 33, 26.5, 21.5, 18])
    R = np.concatenate([np.linspace(0.16, 0.36, 7), np.linspace(0.40, 1.60, 25), np.linspace(1.63, 1.74, 6), [1.762, 1.780, 1.792, 1.80]])
    rings = []
    n = 26
    for r in R:
        c, t, b = float(ch(r)), float(th(r)), math.radians(float(tw(r)))
        k = float(form.smooth(0.26, 0.52, r))                 # 0: 둥근 자루, 1: 날개꼴
        u = np.array([-math.cos(b), 0, math.sin(b)])           # 뒷전 -> 앞전
        v = np.array([math.sin(b), 0, math.cos(b)])            # 볼록한 쪽
        pts = []
        for i in range(n):
            a = 2 * math.pi * i / n
            x0, y0 = 0.5 * c * math.cos(a), 0.5 * c * t * math.sin(a)
            s = (1 + math.cos(a)) / 2                          # 0 뒷전 .. 1 앞전
            y1 = c * t * (float(form.naca(1 - s)) * (1.55 if math.sin(a) >= 0 else -0.45)) + (0.0009 if math.sin(a) >= 0 else -0.0009)
            x1 = c * (s - 0.5 - 0.0)
            pts.append(np.array([0, r, 0]) + u * (x0 + (x1 - x0) * k - 0.02 * k * c) + v * (y0 + (y1 - y0) * k))
        rings.append(pts)
    return rings, R


def prop(b):
    rings, R = blade()
    i = int(np.searchsorted(R, 1.655))
    body, tip = loft(rings[:i + 1], smooth=40), loft(rings[i:], smooth=40)
    shank = lathe([(0.060, 0.0), (0.078, 0.004), (0.080, 0.060), (0.074, 0.066), (0.070, 0.090), (0.062, 0.096), (0.0, 0.098)], 32, 'y', smooth=32).at(0, 0.105, 0)
    clamp = ring(0.0665, 0.050, 0.030, 'y', 0.004, 28).at(0, 0.232, 0) + box(0.034, 0.028, 0.040, 0.004).at(0.0, 0.232, 0.078) + box(0.034, 0.028, 0.040, 0.004).at(0.0, 0.232, -0.078)
    wt = bevel(prism(round2([(-0.030, -0.045), (0.030, -0.045), (0.042, 0.035), (0.0, 0.060), (-0.042, 0.035)], 0.010, 3), 0.050, b=0.006, axis='x'), 0, 0)
    for k in range(4):
        q = rot('z', 45 + 90 * k)
        T = (0, 0, form.PROP)
        for p, m, s in ((body, 'propeller', 'blade'), (tip, 'yellow', 'bladetip'), (shank, 'chrome', 'shank'), (clamp, 'steel', 'clamp')):
            c = p.copy()
            c.mat3(q).at(*T)
            b.add(c, m, 'prop', s)
        c = wt.copy().at(0.0, 0.178, -0.095)
        b.add(c.mat3(q).at(*T), 'steel', 'prop', 'weight')
        b.bolts([q @ np.array([x, 0.120 + 0.020, z]) + T for x, z in ((0.074, 0.052), (-0.074, 0.052))], q @ np.array([0, 0, 1.0]), 0.008, 0.012, 'steel', 'prop')
    # 가운데 통과 둥근 앞 뚜껑
    b.add(lathe([(0.0, -0.125), (0.088, -0.125), (0.100, -0.115), (0.112, -0.085), (0.118, -0.040), (0.118, 0.040), (0.110, 0.070), (0.092, 0.082), (0.092, 0.094), (0, 0.094)], 40, smooth=32).at(0, 0, form.PROP), 'chrome', 'prop')
    b.add(lathe([(0.104, 0.080), (0.108, 0.086), (0.108, 0.100), (0.102, 0.106), (0.101, 0.128), (0.096, 0.160), (0.084, 0.195), (0.064, 0.226), (0.036, 0.248), (0.018, 0.255), (0.017, 0.266), (0.010, 0.272), (0, 0.273)], 40, smooth=40).at(0, 0, form.PROP), 'propeller', 'prop')
    b.bolts(around(12, 0.0985, 'z', 0, (0, 0, form.PROP + 0.0995)), (0, 0, 1), 0.0045, 0.004, 'steel', 'prop')


def build(b):
    cowling(b)
    scoops(b)
    engine(b)
    prop(b)
