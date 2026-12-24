"""샛별-9의 날개 밑: 매다는 기둥 넷(한쪽에 둘)과 공대지 미사일 여덟 발(기둥마다 두 발). 모양은 주인의 그림을 보고 겉만 만든 것입니다."""
import math
import numpy as np
import form
import s9_form as F
from s9_form import NOSE, PYLON, MS, MSL, MSR
from hold import *
from parts import *
from foil import *

W = form.WINGS['wing']
Z = lambda d: NOSE - np.asarray(d, float)


def pylon(b, X):
    """앞으로 내민 기둥: 높이마다 앞이 둥글고 뒤가 뾰족한 단면."""
    x = (X - float(W.o[0])) / W.X[0]
    lo = lambda d: float(W.at(x, np.clip((d - (NOSE - float(W.at(x, 0.0, 1)[2]))) / float(W.c(x)), 0.02, 0.98), -1)[1])
    c = (1 - np.cos(np.linspace(0, math.pi, 23))) / 2
    R = []
    for y, d0, d1, w in ((0.03, 5.045, 6.02, 0.098), (-0.03, 5.035, 6.02, 0.106), (-0.055, 5.015, 6.02, 0.118), (-0.075, 4.990, 6.018, 0.124), (-0.16, 4.875, 6.010, 0.126), (-0.255, 4.735, 6.000, 0.126), (-0.300, 4.672, 5.995, 0.126), (-0.322, 4.652, 5.993, 0.126), (-0.345, 4.645, 5.992, 0.126), (-0.385, 4.645, 5.990, 0.126), (-0.397, 4.649, 5.988, 0.120), (-0.400, 4.660, 5.980, 0.106)):
        t = np.maximum(form.naca(c) / 0.5, 0) ** 0.80 * w / 2 + 0.004 * np.sqrt(np.clip(c / 0.02, 0, 1))
        z = d0 + (d1 - d0) * c
        R.append(np.vstack([np.column_stack([X + t, np.full(23, y), Z(z)]), np.column_stack([X - t, np.full(23, y), Z(z)])[::-1][1:-1]]))
    b.both(solid(loft(R, smooth=38)), 'skin_edge', 'wing_l')
    # 이음 줄과 나사, 날개에 붙는 자리의 테
    q = np.array([[X + s * e, 0, 0] for s, e in ((1, 0.0), (1, 0.0))])
    ds = np.linspace(4.98, 6.03, 16)
    for s in (1, -1):
        t = np.maximum(form.naca((ds - 5.0) / 1.02) / 0.5, 0.12) ** 0.80 * 0.118 / 2 + 0.008
        P = np.array([[X + s * e, lo(d) + 0.001, Z(d)] for d, e in zip(ds, t)])
        b.both(ribbon(P, np.tile([0, -1.0, 0], (len(P), 1)), 0.005, 0.0012, False), 'gap', 'wing_l', tag='flat')
        for y, n in ((-0.150, 7), (-0.370, 9)):
            d0 = float(np.interp(-y, [0.075, 0.300, 0.4], [4.990, 4.672, 4.65])) + 0.10
            d = np.linspace(d0, 5.86, n)
            k = (d - d0 + 0.10) / (6.0 - d0 + 0.10)
            t = np.maximum(form.naca(k) / 0.5, 0) ** 0.80 * 0.126 / 2 + 0.0036
            for m in (1, -1):
                b.rivets([np.array([(X + s * e) * m, y, Z(v)]) for v, e in zip(d, t)], np.array([s * m, 0, 0.0]), 0.0056, 0.0018, 'skin_rivet', 'wing_l' if m > 0 else 'wing_r')
        ln = np.linspace(4.80, 5.93, 14)
        k = (ln - 4.66) / 1.33
        t = np.maximum(form.naca(k) / 0.5, 0) ** 0.80 * 0.126 / 2 + 0.0040
        P = np.array([[X + s * e, -0.338, Z(d)] for d, e in zip(ln, t)])
        b.both(ribbon(P, np.tile([s, 0, 0.0], (len(P), 1)), 0.0036, 0.0006, False), 'gap', 'wing_l', tag='flat')
    # 받침대: 까만 들보, 팔 넷, 미사일이 걸리는 가로대 둘
    m = 'rack'
    b.both(prism(round2([(-0.040, 0.0), (0.040, 0.0), (0.050, -0.018), (0.044, -0.062), (-0.044, -0.062), (-0.050, -0.018)], 0.006, 2), 1.06, b=0.006).at(X, -0.398, Z(5.36)), m, 'wing_l')
    b.both(box(0.052, 0.040, 0.10, 0.010).at(X, -0.432, Z(4.835)), m, 'wing_l')
    b.both(cyl(0.011, 0.012, 'z', 0.002, 14).at(X, -0.430, Z(4.782)), 'steel', 'wing_l')
    for d in (5.02, 5.70):
        for s in (1, -1):
            P = [(X + s * 0.028, -0.424), (X + s * 0.120, -0.440), (X + s * 0.215, -0.492)]
            b.both(sweep([(x_, y_, Z(d)) for x_, y_ in P], rrect(0.066, 0.044, 0.008, 2), up=(0, 0, 1), smooth=30), m, 'wing_l')
            b.both(tube([(X + s * 0.046, -0.452, Z(d - 0.012)), (X + s * 0.165, -0.512, Z(d - 0.012))], 0.010, 10, 0.05), 'steel_dark', 'wing_l')
    for s in (1, -1):
        x_ = X + s * 0.215
        prof = [(-0.034, -0.490), (0.034, -0.490), (0.038, -0.500), (0.038, -0.536), (0.030, -0.545), (-0.030, -0.545), (-0.038, -0.536), (-0.038, -0.500)]
        b.both(prism(round2(prof, 0.003, 2), 1.12, b=0.005).at(x_, 0, Z(5.37)), m, 'wing_l')
        b.both(box(0.056, 0.050, 0.085, 0.006).at(x_, -0.512, Z(4.790)), m, 'wing_l', 'railhead')
        b.both(box(0.012, 0.020, 0.030, 0.002).at(x_, -0.483, Z(4.800)), 'steel', 'wing_l', 'railpin')
        for d in (5.06, 5.40, 5.74):
            for e in (1, -1):
                b.both(hexbolt(0.0065, 0.006, False).mat3(look((e, 0, 0))).at(x_ + e * 0.0375, -0.518, Z(d)), 'steel', 'wing_l', 'railbolt')
        b.both(tube([(X + s * 0.055, -0.415, Z(4.90)), (X + s * 0.115, -0.440, Z(4.875)), (X + s * 0.175, -0.480, Z(4.87)), (x_, -0.492, Z(4.90))], 0.005, 7, 0.02), 'black', 'wing_l')


def missile(b, i, c):
    """미사일 하나(왼쪽, 거울로 오른쪽도): 코끝이 c. 유리 코, 띠를 두른 몸통, 앞의 작은 날개 넷, 뒤의 긴 날개 넷."""
    g = 'ms%d_l' % i
    c = np.array(c, float)
    P = lambda pr, n=44, sm=34: lathe([(r, -z) for r, z in pr], n, smooth=sm).at(*c)
    put = lambda p, m, t='', sk=None: b.both(p, m, g, 'ms9' + t, '', sk)
    r = MSR
    put(P([(0.0, 0.0), (0.014, 0.0012), (0.030, 0.0060), (0.044, 0.0150), (0.055, 0.0290), (0.0615, 0.046), (0.0640, 0.062)], 40, 60), 'seeker', 'glass')
    put(P([(0.0640, 0.058), (0.0665, 0.060), (0.0680, 0.066), (0.0680, 0.088), (0.0690, 0.092)]), 'steel_dark', 'ring')
    put(P([(0.0690, 0.091), (0.0745, 0.125), (0.0815, 0.180), (0.0875, 0.245), (0.0910, 0.310), (r, 0.365), (r, 0.560)]), 'missile', 'body0', 'ms')
    put(P([(r, 0.5595), (r + 0.0006, 0.5600), (r + 0.0006, 0.5820), (r, 0.5825)]), 'band', 'band0')
    put(P([(r, 0.582), (r, 1.190)]), 'missile', 'body1', 'ms')
    put(P([(r, 1.1895), (r + 0.0006, 1.1900), (r + 0.0006, 1.2120), (r, 1.2125)]), 'band', 'band1')
    put(P([(r, 1.212), (r, 1.690), (r - 0.003, 1.698), (r - 0.003, 1.706), (r + 0.001, 1.712), (r + 0.001, 1.772), (r - 0.004, MSL), (r - 0.014, MSL), (r - 0.018, MSL - 0.010), (r - 0.022, MSL - 0.060)]), 'missile', 'body2', 'ms')
    put(P([(r - 0.021, MSL - 0.052), (0.052, MSL - 0.056), (0.040, MSL - 0.050), (0.034, MSL - 0.062), (0.0, MSL - 0.070)]), 'soot', 'tail')
    for z in (0.330, 0.705, 1.085, 1.330):                                           # 이음매
        put(P([(r + 0.0004 - (0.0008 if z < 0.35 else 0), z), (r + 0.0004 - (0.0008 if z < 0.35 else 0), z + 0.0032)], 44), 'gap', 'seam%d' % round(z * 1e3))
    # 날개: X자로 넷씩
    for k, a in enumerate((45, 135, 225, 315)):
        f = prism(round2([(0.082, -0.405), (0.082, -0.590), (0.132, -0.570), (0.138, -0.556), (0.138, -0.500)], 0.004, 2), 0.0075, b=0.0025)
        w = prism(round2([(0.084, -1.205), (0.084, -1.765), (0.164, -1.765), (0.170, -1.755), (0.170, -1.330)], 0.005, 2), 0.0090, b=0.0030)
        for q, t in ((f, 'fin'), (w, 'wing')):
            q = Piece(np.column_stack([q.co[:, 0], q.co[:, 2], q.co[:, 1]]), [h[::-1] for h in q.faces], q.smooth)
            put(q.mat3(rot('z', a)).at(*c), 'missile', t)
        q = box(0.010, 0.016, 0.30, 0.003).at(0, 0.0965, -1.56).mat3(rot('z', a - 90)).at(*c)
        put(q, 'missile', 'root')
    # 위의 걸쇠와 배의 작은 덮개
    for z in (0.62, 1.05):
        put(box(0.034, 0.020, 0.060, 0.004).at(0, r + 0.0125, -z).at(*c), 'steel_dark', 'hook')
    put(box(0.030, 0.008, 0.50, 0.003).at(0, -r - 0.0018, -0.88).at(*c), 'missile', 'keel')


def build(b):
    for X in PYLON:
        pylon(b, X)
    for i, c in enumerate(MS):
        missile(b, i + 1, c)
