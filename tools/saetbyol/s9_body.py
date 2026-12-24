"""샛별-9의 몸통: 머리와 동체(허리의 모서리), 배 밑의 바퀴 자리, 흡입구와 흰 공, 배기구, 카메라 공, 프로펠러, 기수의 막대."""
import math
import numpy as np
import form
import s9_form as F
from s9_form import NOSE, CUT, LIP, END, TIP, AXIS, SPIN, PROP, RADIUS
from geo import pace
from hold import *
from parts import *
from foil import *
from scipy.interpolate import PchipInterpolator

H = form.HULLS
Z = lambda d: NOSE - np.asarray(d, float)
S = lambda px, py: (NOSE - (1925 - px) / 171.9, (604.5 - py) / 171.9)            # 주인의 옆 그림(px)을 (z, 높이)로
NOSEBAY = (0.137, 3.05, 5.06)                                                    # 앞바퀴 자리: 반폭, 앞뒤 d
SLOT = [(0.264, 5.72), (0.507, 5.72), (0.507, 6.05), (0.469, 6.12), (0.4545, 6.75), (0.436, 7.28), (0.412, 7.76), (0.424, 7.83), (0.520, 7.845), (0.539, 7.88), (0.536, 8.03),
        (0.372, 8.300), (0.340, 8.325), (0.306, 8.305), (0.2335, 7.90), (0.2325, 7.845), (0.252, 7.80), (0.296, 7.75), (0.320, 7.28), (0.318, 6.75), (0.308, 6.12), (0.264, 6.05)]      # 큰 다리의 홈(x, d)
BALL = np.array([0.0, -0.523, NOSE - 1.163])                                     # 카메라 공의 가운데
BR = 0.294
full = lambda p: np.vstack([p, p[::-1][1:-1] * [-1, 1, 1]])


def ring(h, d, n1, n2):
    """왼쪽 반 고리: 등에서 허리의 모서리까지 n1칸, 모서리에서 배까지 n2칸(모서리에는 언제나 점이 놓임)."""
    T, B = float(h.top(d)), float(h.bot(d))
    c = float(smooth(0.30, 0.0, d)) * 0.030 + float(smooth(9.3, END, d)) * AXIS * 0.6
    c = float(np.clip(c, B + 1e-5, T - 1e-5))
    out = []
    for a, b, n in ((T, c, n1), (c, B, n2)):
        q = np.linspace(0, 1, 900)
        q = (1 - np.cos(math.pi * q)) / 2 if a == T and b == B else (q ** 2 if a == T else 1 - (1 - q) ** 2)
        y = a + (b - a) * q
        x = np.maximum(h.half(y, d), 0)
        if a == T:
            x[0] = 0
        if b == B:
            x[-1] = 0
        t, L = pace(np.column_stack([x, y]), n + 1, 0.06 if a == T and b != B else 0.0)
        out.append(np.column_stack([np.interp(t, L, x), np.interp(t, L, y)])[0 if a == T else 1:])
    p = np.vstack(out)
    return np.column_stack([p, np.full(len(p), NOSE - d)])


def lobe(h, ds, n1, n2, caps=True, sm=26):
    p = weld(loft([full(ring(h, d, n1, n2)) for d in ds], caps=caps, smooth=sm), 1e-7)
    return solid(p) if caps else p


def slot(k=1.0, g=0.0):
    """큰 다리의 홈 다각형(왼쪽) (x, z). g만큼 안으로 줄임."""
    q = np.array(SLOT)
    q = np.array(round2([tuple(v) for v in q], [0.03, 0.03, 0.02, 0.05, 0.2, 0.2, 0.05, 0.03, 0.02, 0.02, 0.05, 0.04, 0.02, 0.02, 0.05, 0.02, 0.03, 0.05, 0.2, 0.2, 0.05, 0.02], 3))
    if g:
        t = np.roll(q, -1, 0) - np.roll(q, 1, 0)
        n = np.column_stack([-t[:, 1], t[:, 0]]) / np.linalg.norm(t, axis=1)[:, None]
        if ((q - q.mean(0)) * n).sum() > 0:
            n = -n
        q = q + n * g
    return np.column_stack([q[:, 0], NOSE - q[:, 1]])


def roof(x, d):
    """큰 다리 홈의 천장 높이: 다리가 눕는 곳은 낮고 바퀴가 들어가는 곳은 높음. 동체의 등에는 닿지 않게."""
    y = np.interp(d, [5.7, 6.05, 6.10, 7.72, 7.80, 8.33], [0.06, 0.05, -0.02, -0.02, 0.290, 0.290])
    g = np.linspace(0, 0.5, 251)
    out = np.empty(len(x))
    for i, (a, e) in enumerate(zip(x, d)):
        w = F.BODY.half(g, np.full(len(g), e))
        out[i] = min(y[i], g[w > a + 0.030].max() if (w > a + 0.030).any() else 0.0)
    return out


def pits():
    """동체에서 파낼 자리들: 앞바퀴, 큰 다리 둘, 카메라."""
    w, d0, d1 = NOSEBAY
    n = prism_y([(x, z) for x, z in rrect(2 * w, d1 - d0, 0.060, 5) + np.array([0, Z((d0 + d1) / 2)])], -0.80, 0.335)
    q = slot()
    m = solid(loft([np.column_stack([q[:, 0], np.full(len(q), -0.80), q[:, 1]]), np.column_stack([q[:, 0], roof(q[:, 0], NOSE - q[:, 1]), q[:, 1]])], smooth=30))
    r = Piece(m.co * [-1, 1, 1], [q[::-1] for q in m.faces], m.smooth)
    c = cyl(0.335, 0.60, 'y', 0.0, 72).at(0, -0.50, BALL[2])
    return n, m, solid(r), solid(c)


def hull(b):
    ds = np.concatenate([0.62 * (1 - np.cos(np.linspace(0, math.pi / 2, 30))) ** 1.25, np.linspace(0.62, 3.0, 27)[1:], np.linspace(3.0, CUT, 42)[1:]])
    f = lobe(H['front'], ds, 40, 30)
    ps = pits()
    out, well = cut(f, *ps)
    b.add(out, 'skin', 'body', skin='front')
    b.add(well, 'well', 'body')
    r = lobe(H['rear'], np.concatenate([np.linspace(CUT, 9.0, 24), np.linspace(9.0, END, 30)[1:]]), 72, 30)
    out, way = cut(r, channel(), solid(ps[1].copy()), solid(ps[2].copy()))
    b.add(out, 'skin', 'body', skin='rear')
    k = way.co[[g[0] for g in way.faces]][:, 1] > 0.33                              # 위쪽 것은 배기구, 아래쪽 것은 바퀴 자리
    for m, mat in ((k, 'titan'), (~k, 'well')):
        fs = [g for g, v in zip(way.faces, m) if v]
        if fs:
            u = np.unique(np.concatenate([np.array(g) for g in fs]))
            j = np.full(len(way.co), -1)
            j[u] = np.arange(len(u))
            b.add(Piece(way.co[u], [tuple(int(j[i]) for i in g) for g in fs], 30), mat, 'body', tag='one')
    bays(b)
    return f


# ---------------------------------------------------------------- 바퀴 자리 속
def bays(b):
    w, d0, d1 = NOSEBAY
    for d in np.linspace(d0 + 0.22, d1 - 0.20, 7):
        b.both(box(0.012, 0.56, 0.028, 0.002).at(w - 0.006, -0.03, Z(d)), 'well', 'body', 'bayrib9')
        b.add(box(2 * w - 0.02, 0.020, 0.028, 0.002).at(0, 0.323, Z(d)), 'well', 'body', 'bayroof9')
    for y in (-0.02, -0.20):
        b.both(box(0.014, 0.024, d1 - d0 - 0.14, 0.002).at(w - 0.007, y, Z((d0 + d1) / 2)), 'well', 'body', 'baylong9')
    for x, y, r in ((0.095, 0.255, 0.008), (0.112, 0.235, 0.0055), (-0.100, 0.250, 0.0075)):
        b.add(tube([(x, y, Z(d0 + 0.06)), (x, y, Z(d0 + 0.7)), (x + 0.008, y - 0.01, Z(d0 + 1.2)), (x, y, Z(d1 - 0.06))], r, 8, 0.12), 'steel' if r < 0.007 else 'black', 'body')
    b.add(box(0.12, 0.07, 0.24, 0.006).at(-0.04, 0.255, Z(d0 + 0.45)), 'grey', 'body')
    for d in (6.35, 6.70, 7.05, 7.40):
        b.both(box(0.11, 0.018, 0.026, 0.002).at(0.395, -0.030, Z(d)), 'well', 'body', 'slotroof9')
    for d in (7.93, 8.10):
        b.both(box(0.17, 0.020, 0.028, 0.002).at(0.355, 0.262, Z(d)), 'well', 'body', 'wellroof9')
    b.both(tube([(0.41, -0.035, Z(6.0)), (0.40, -0.040, Z(6.8)), (0.375, -0.040, Z(7.6)), (0.37, 0.10, Z(7.86)), (0.40, 0.255, Z(8.02))], 0.007, 8, 0.10), 'black', 'body')
    b.both(tube([(0.37, -0.033, Z(6.0)), (0.375, -0.036, Z(7.0)), (0.355, -0.036, Z(7.7))], 0.005, 8, 0.10), 'steel', 'body')


# ---------------------------------------------------------------- 엔진실의 앞과 뒤
def channel():
    """배기가 나오는 길: 엔진실의 등에서 뒤로 트인 홈."""
    R = []
    for d, lo, w, up in ((9.120, 0.640, 0.150, 1.2), (9.300, 0.612, 0.158, 1.2), (9.480, 0.588, 0.163, 1.2), (9.640, 0.590, 0.165, 1.2), (9.780, 0.625, 0.165, 1.2), (9.900, 0.690, 0.165, 1.2)):
        c, h = (lo + up) / 2, (up - lo) / 2
        R.append(np.array([(x, c + y, Z(d)) for x, y in rrect(2 * w, 2 * h, 0.055, 5)]))
    return solid(loft(R, smooth=34))


def exhaust(b):
    """배기구의 그을린 덮개와 그 뒤로 이어진 달아오른 판."""
    cr = crown(H['rear'])
    # 홈의 앞을 덮는 쇠 덮개(뒤로 트임)
    ys = lambda d: float(H['rear'].top(d))
    R, I = [], []
    a = np.linspace(-1, 1, 25)
    for d, o in ((8.985, -0.002), (8.990, 0.006), (9.03, 0.010), (9.12, 0.013), (9.215, 0.015), (9.222, 0.012)):
        p = cr(np.full(25, Z(d)), a * 0.205, o)
        R.append(p)
    p = sheet(np.array(R), False, 40)
    b.add(face_to(p, (0, 1, 0)), 'titan', 'body')
    q = np.array([cr(np.full(25, Z(d)), a * 0.205, o) for d, o in ((9.222, 0.012), (9.219, -0.006), (9.13, -0.010))])
    b.add(face_to(sheet(q, False, 40), (0, -1, -0.2)), 'titan', 'body', tag='one')
    # 속의 어두운 두 갈래
    b.add(box(0.012, 0.22, 0.10, 0.002).at(0, 0.72, Z(9.185)), 'soot', 'body')
    b.add(face_to(Piece(np.array([(x, y, Z(9.136)) for x, y in ((-0.142, 0.655), (0.142, 0.655), (0.142, 0.84), (-0.142, 0.84))]), [(0, 1, 2, 3)], 20), (0, 0, -1)), 'soot', 'body', tag='flat')
    # 홈의 뒤에서 원뿔까지 이어진 판
    P = [(Z(9.915), -0.172), (Z(9.915), 0.172), (Z(END - 0.010), 0.128), (Z(END - 0.010), -0.128)]
    patch(b, cr, P, h=0.0022, mat='titan', both=False, screws=18, inset=0.016, rmat='steel_dark', step=0.02)
    for s in (1, -1):                                                              # 홈의 양옆 테
        d = np.linspace(9.235, 9.905, 14)
        c = s * np.interp(d, [9.235, 9.5, 9.905], [0.186, 0.184, 0.180])
        q = [cr(Z(d), c + s * e, o) for e, o in ((-0.013, -0.004), (-0.012, 0.004), (0.012, 0.004), (0.014, -0.001))]
        b.add(face_to(sheet(np.array(q), False, 35), (0, 1, 0)), 'titan', 'body')


def intake(b):
    """흡입구: 둥근 입술, 안쪽의 어두운 길, 가운데를 막은 흰 공, 그 위의 세모 구멍."""
    h = H['cowl']
    n = 72

    def loop(d, o=0.0, k=None):
        T, B, w, m = (float(t(d)) for t in (F.NAC.top, F.NAC.bot, F.NAC.w, F.NAC.yw))
        t = np.linspace(0, 2 * math.pi, n + 1)[:-1]
        nt, nb = float(F.NAC.nt(d)), float(F.NAC.nb(d))
        s, c = np.sin(t), np.cos(t)
        e = np.where(c >= 0, 2 / nt, 2 / nb)
        return np.column_stack([np.sign(s) * np.abs(s) ** e * (w + o), m + np.where(c >= 0, T - m + o, m - B + o) * np.sign(c) * np.abs(c) ** e, np.full(n, Z(d))])
    ds = np.concatenate([[LIP, LIP + 0.004, LIP + 0.012, LIP + 0.022, LIP + 0.035, 7.570], np.linspace(7.60, CUT, 14)])
    o = [loop(d) for d in ds]
    b.add(loft(o, False, 40), 'skin', 'body', skin='cowl')
    c = lambda d: float(F.NAC.yw(max(d, LIP)))
    R = [o[0]] + [np.array([0, F.NAC.yw(LIP), 0]) + (loop(LIP, k) - [0, F.NAC.yw(LIP), 0]) - [0, 0, e] for k, e in ((-0.006, 0.0008), (-0.013, 0.006), (-0.018, 0.018), (-0.020, 0.040), (-0.020, 0.060))]
    b.add(loft(R, False, 45), 'lip', 'body')
    R = [loop(LIP, k) - [0, y, e] for k, y, e in ((-0.020, 0.0, 0.060), (-0.022, 0.0, 0.16), (-0.030, 0.02, 0.32), (-0.060, 0.05, 0.42))]
    b.add(loft(R, False, 50), 'dark', 'body')
    b.add(face_to(Piece(R[-1], [tuple(range(n))], 30), (0, 0, 1)), 'dark', 'body', tag='flat')
    m = np.array([0, float(F.NAC.yw(LIP)) - 0.004, Z(LIP) - 0.075])
    p = ball(0.158, 44, 26)
    p.co[:, 1] *= 0.70
    b.add(p.at(*m), 'white', 'body')
    for a in (30, 150, 270):
        b.add(box(0.010, 0.075, 0.09, 0.002).at(0, 0.128, 0).mat3(rot('z', a)).at(m[0], m[1], m[2] - 0.04), 'grey', 'body', 'strut9')
    # 위의 작은 세모 구멍
    cr = crown(H['cowl'])
    q = [(Z(7.690), -0.055), (Z(7.690), 0.055), (Z(7.870), 0.004), (Z(7.870), -0.004)]
    patch(b, cr, q, h=0.0008, mat='dark', both=False, gap=0.0, step=0.012)
    q = [(Z(7.684), -0.068), (Z(7.684), 0.068), (Z(7.672), 0.070), (Z(7.672), -0.070)]
    p = np.array([cr(np.full(9, Z(d)), np.linspace(-0.066, 0.066, 9), o) for d, o in ((7.655, 0.0), (7.662, 0.008), (7.690, 0.014), (7.694, 0.012), (7.692, 0.002))])
    b.add(face_to(sheet(p, False, 40), (0, 1, 0)), 'skin_edge', 'body')


# ---------------------------------------------------------------- 카메라
def camera(b):
    """기수 밑의 카메라: 목(좌우로 돎), 공(위아래로 끄덕임), 앞을 보는 창들."""
    c = BALL
    b.add(lathe([(0.0, 0.275), (0.324, 0.275), (0.324, 0.168), (0.318, 0.160), (0.300, 0.150), (0.292, 0.120), (0.284, 0.060), (0.0, 0.060)], 72, 'y', smooth=34).at(*c), 'skin_edge', 'cam')
    # 볼 둘: 옆에서 보면 아래가 둥근 판
    w = 0.188
    P = [(-w, 0.16)] + [(-w * math.cos(a), -0.012 - w * math.sin(a)) for a in np.linspace(0, math.pi, 25)] + [(w, 0.16)]
    P = np.array(P)
    lay = [(0.214, 1.0), (0.268, 1.0), (0.279, 0.965), (0.285, 0.90)]
    m = np.array([0.0, 0.02])
    R = [np.column_stack([np.full(len(P), x - (0.018 * np.clip(-(m + (P - m) * k)[:, 1] / 0.2, 0, 1) ** 2 if x > 0.25 else 0)), (m + (P - m) * k)[:, 1], (m + (P - m) * k)[:, 0]]) for x, k in lay]
    p = solid(loft(R, smooth=30))
    b.both(p.at(*c), 'skin_edge', 'cam')
    for z, y in [(s * 0.160, v) for s in (1, -1) for v in (0.115, 0.035, -0.045)] + [(0.105, -0.135), (-0.105, -0.135), (0.0, -0.172)]:
        x = 0.2842 - 0.018 * max(0.0, -y / 0.2) ** 2
        b.rivets([c + [x, y, z], c + [-x, y, z]], np.array([[1.0, 0, 0], [-1.0, 0, 0]]), 0.0058, 0.0020, 'steel_dark', 'cam')
    # 공: 옆은 잘리고 앞은 평평함
    n = unit(np.array([0, -0.12, 1.0]))
    q = ball(BR, 64, 40, 'x')
    flat = box(1.2, 1.2, 0.2, 0.0).at(0, 0, 0.234 + 0.10).mat3(look(n))
    s1, s2 = box(0.2, 1.0, 1.0, 0.0).at(0.210 + 0.1, 0, 0), box(0.2, 1.0, 1.0, 0.0).at(-0.210 - 0.1, 0, 0)
    e = boolean(boolean(boolean(solid(q), solid(flat)), solid(s1)), solid(s2))
    e.smooth = 30
    b.add(e.at(*c), 'skin_edge', 'eye')
    G = look(n)
    if G[1, 1] < 0:                                                                  # (창의 위쪽이 위를 보게)
        G = G @ np.diag([-1, -1, 1])
    at = lambda x, y, z=0.0: c + G @ np.array([x, y, 0.234 + z])
    sx = 1.0 if G[0, 0] > 0 else -1.0
    for x, y, r, g in ((-0.078, 0.055, 0.071, 'lens'), (0.056, -0.068, 0.087, 'lensgrey'), (-0.096, -0.074, 0.038, 'lens')):
        o = at(sx * x, y)
        b.add(lathe([(r, -0.004), (r, 0.0035), (r - 0.004, 0.0055), (r - 0.009, 0.0050), (r - 0.011, 0.001), (r - 0.012, -0.010)], 48, smooth=32).mat3(G).at(*o), 'steel_dark', 'eye')
        b.add(lathe([(r - 0.0112, 0.0008), (r * 0.6, 0.0024), (r * 0.3, 0.0034), (0.0, 0.0038)], 48, smooth=70).mat3(G).at(*o), g, 'eye')   # (유리는 판보다 위에: 낮으면 판에 묻혀 톱니처럼 잘림)
        if g == 'lens':
            b.add(lathe([(r * 0.40, 0.0034), (r * 0.36, 0.0052), (r * 0.30, 0.0056), (r * 0.27, 0.0046), (0.0, 0.0058)], 36, smooth=40).mat3(G).at(*o), 'black', 'eye')
    for x, y, a, h, g in ((0.040, 0.076, 0.038, 0.038, 'black'), (0.107, 0.074, 0.024, 0.030, 'lampwhite')):
        o = at(sx * x, y)
        b.add(prism(rrect(2 * a, 2 * h, 0.010, 3), 0.010, b=0.0025).mat3(G).at(*o), 'steel_dark', 'eye')
        b.add(prism(rrect(2 * a - 0.014, 2 * h - 0.014, 0.006, 3), 0.012, b=0.001).mat3(G).at(*o), g, 'eye')
    b.add(lathe([(0.021, 0.004), (0.021, 0.0068), (0.0, 0.0085)], 24, smooth=60).mat3(G).at(*at(sx * 0.040, 0.076)), 'lens', 'eye')
    b.rivets([at(0.160 * math.cos(a), 0.160 * math.sin(a), 0.0) for a in np.radians([-12, 20, 62, 95, 128, 165, 250, 285])], n, 0.0048, 0.0018, 'steel_dark', 'eye')
    # 기수 끝의 창 둘
    cr = crown(H['front'])
    bl = crown(H['front'], True)
    for f, d, r in ((cr, 0.052, 0.040), (bl, 0.085, 0.040)):
        u, v = np.array([Z(d)]), np.array([0.0])
        p, m = f(u, v)[0], normal(f, u, v)[0]
        b.add(lathe([(r + 0.008, -0.010), (r + 0.008, 0.003), (r + 0.004, 0.0055), (r - 0.002, 0.005), (r - 0.004, 0.0)], 36, smooth=34).mat3(look(m)).at(*p), 'skin_edge', 'body')
        b.add(lathe([(r - 0.0035, 0.001), (r * 0.6, 0.0050), (0.0, 0.0085)], 32, smooth=70).mat3(look(m)).at(*p), 'lens', 'body')


def pitot(b):
    """기수의 긴 대기 자료 막대: 받침, 가는 막대, 작은 십자 날개."""
    y = 0.131
    z = Z(0.045)
    b.add(loft([[(x * w, y + v * w * 0.8, z + e) for x, v in circle(1.0, 22)] for e, w in ((-0.05, 0.050), (0.0, 0.040), (0.03, 0.026), (0.07, 0.0165), (0.11, 0.0125))], smooth=60), 'skin_edge', 'body')
    b.add(lathe([(0.0125, 0.105), (0.0110, 0.22), (0.0085, 0.235), (0.0078, 0.30), (0.0060, 0.315), (0.0055, 0.375), (0.0, 0.377)], 16, smooth=40).at(0, y, z), 'steel', 'body')
    b.add(lathe([(0.0056, 0.33), (0.0060, 0.332), (0.0060, 0.374), (0.0, 0.378)], 14, smooth=40).at(0, y, z), 'steel_dark', 'body')
    b.add(torus(0.030, 0.0020, 'z', 30, 6).at(0, y, z + 0.262), 'steel_dark', 'body')
    for a in (0, 90):
        b.add(box(0.060, 0.0022, 0.016, 0.0005).mat3(rot('z', a)).at(0, y, z + 0.262), 'steel_dark', 'body')
    b.add(box(0.0025, 0.030, 0.012, 0.0005).mat3(rot('x', 25)).at(0, y + 0.024, z + 0.246), 'steel_dark', 'body')


# ---------------------------------------------------------------- 프로펠러
def prop(b):
    c = np.array([0, AXIS, Z(END)])
    g = lambda d: END - d
    b.add(lathe([(SPIN - 0.004, 0.012), (SPIN - 0.004, -0.004), (SPIN - 0.020, -0.006), (0.0, -0.006)], 84, smooth=30).at(*c), 'gap', 'body')
    pr = [(0.0, -0.0075), (SPIN - 0.006, -0.0075), (SPIN - 0.001, -0.0095), (SPIN - 0.0005, -0.014), (SPIN - 0.006, -0.070), (0.309, -0.140), (0.291, -0.220), (0.266, -0.310), (0.235, -0.400), (0.201, -0.476), (0.193, -0.490),
          (0.190, -0.4935), (0.187, -0.4970), (0.158, -0.533), (0.105, -0.590), (0.052, -0.642), (0.022, -0.6665), (0.009, -0.6715), (0.0, -0.6725)]
    b.add(lathe(pr, 96, smooth=30).at(*c), 'spinner', 'prop')
    for i in range(24):
        a = 2 * math.pi * i / 24
        n = np.array([math.cos(a), math.sin(a), 0.02])
        b.rivets([c + [SPIN * math.cos(a) * 0.9985, SPIN * math.sin(a) * 0.9985, -0.030]], n, 0.0050, 0.0012, 'steel_dark', 'prop')
    z0 = Z(PROP) - c[2]

    def sec(r, ch, tw, t, sweep, k=18):
        """날의 단면: 도는 방향 +x(왼쪽 위에서 오른쪽으로), 앞면은 -z 쪽으로 볼록."""
        u = (1 - np.cos(np.linspace(0, math.pi, k))) / 2
        y = form.naca(u) * t
        m = 0.045 * 4 * u * (1 - u)
        q = np.vstack([np.column_stack([u, m + y]), np.column_stack([u, m - y])[::-1][1:-1]]) - [0.38, 0]
        q = q * ch
        a = math.radians(tw)
        x = q[:, 0] * math.cos(a) - q[:, 1] * math.sin(a) + sweep
        z = -q[:, 0] * math.sin(a) - q[:, 1] * math.cos(a)
        return np.column_stack([-x, np.full(len(x), r), z])
    kr = [0.235, 0.300, 0.360, 0.430, 0.520, 0.640, 0.780, 0.920, 1.060, 1.169, 1.237, 1.305, 1.380, 1.425, 1.443, RADIUS]
    kc = [0.092, 0.094, 0.108, 0.138, 0.170, 0.196, 0.208, 0.205, 0.193, 0.178, 0.166, 0.150, 0.121, 0.086, 0.058, 0.020]
    kt = [66, 63, 60, 56, 50, 43.5, 37.5, 32.5, 28.5, 26, 24.6, 23.3, 22, 21.2, 20.9, 20.8]
    kh = [0.80, 0.62, 0.44, 0.30, 0.20, 0.145, 0.118, 0.100, 0.088, 0.080, 0.076, 0.073, 0.071, 0.072, 0.075, 0.10]
    ks = [0, 0, 0, 0.004, 0.010, 0.014, 0.010, 0.0, -0.014, -0.030, -0.042, -0.057, -0.080, -0.101, -0.114, -0.128]
    f = [PchipInterpolator(kr, v) for v in (kc, kt, kh, ks)]
    at = lambda r: sec(r, *[float(q(r)) for q in (f[0], f[1], f[2], f[3])])
    cuts = [(0.235, 1.169, 'propeller', 22), (1.169, 1.237, 'yellow', 3), (1.237, 1.305, 'propeller', 3), (1.305, RADIUS, 'yellow', 12)]
    M = [(rot('z', 120.0 * i), c + [0, 0, z0]) for i in range(3)]
    for r0, r1, mat, n in cuts:
        rs = np.linspace(r0, r1, n) if r1 < RADIUS else r0 + (r1 - r0) * np.sin(np.linspace(0, math.pi / 2, n))
        b.many(loft([at(r) for r in rs], caps=True, smooth=50), M, mat, 'prop', 'blade%d' % round(r0 * 1e3))
    # 날이 나오는 자리의 둥근 구멍
    k = float(np.interp(-z0, [0.070, 0.140], [SPIN - 0.006, 0.309]))
    t = np.linspace(0, 2 * math.pi, 41)[:-1]
    q = np.column_stack([0.064 * np.cos(t), 0.064 * np.sin(t)])
    rr = lambda z: np.interp(-(z0 + z), [0.0095, 0.014, 0.070, 0.140, 0.220, 0.310], [SPIN - 0.001, SPIN - 0.0005, SPIN - 0.006, 0.309, 0.291, 0.266])
    on = lambda s, o: np.column_stack([q[:, 0] * s, np.sqrt((rr(q[:, 1] * s) + o) ** 2 - (q[:, 0] * s) ** 2), q[:, 1] * s])
    p = face_to(sheet(np.array([np.vstack([v, v[:1]]) for v in (on(1.0, 0.0006), on(0.93, 0.0036), on(0.86, 0.0036), on(0.80, 0.0008))]), False, 40), (0, 1, 0))
    b.many(p, M, 'steel_dark', 'prop', 'collar9')
    v = on(0.82, 0.0012)
    b.many(face_to(Piece(np.vstack([v, v.mean(0)[None] + [0, 0.004, 0]]), [(i, (i + 1) % 40, 40) for i in range(40)], 50), (0, 1, 0)), M, 'dark', 'prop', 'pit9')


def build(b):
    hull(b)
    intake(b)
    exhaust(b)
    camera(b)
    pitot(b)
    prop(b)
