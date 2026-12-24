"""샛별-4의 바퀴다리: 앞바퀴(앞으로 접힘)와 큰 바퀴 둘(안쪽으로 접힘), 앞바퀴 문짝."""
import math
import numpy as np
import form
import s4_form as F
from s4_form import NOSE
from s4_wings import PIV, AXLE, WHEEL
from s4_body import NOSEBAY
from hold import *
from parts import *
from foil import *

R, WD = 0.386, 0.200                                          # 큰 바퀴
NR, NW = 0.238, 0.145                                         # 앞바퀴
NPIV = np.array([0.0, -0.285, NOSE - 2.820])                  # 앞다리의 위 축
NAX = np.array([0.0, -1.211, NOSE - 2.930])                   # 앞바퀴 축
NYAW = np.array([0.0, -0.800, NOSE - 2.812])                  # 조향 축이 지나는 점
KNEE = np.array([2.598, -0.420, NOSE - 7.520])                # 옆 받침이 다리에 붙는 곳
ANCH = np.array([1.862, -0.080, NOSE - 7.262])                # 옆 받침이 날개에 붙는 곳
NKNEE = np.array([0.0, -0.640, NOSE - 2.890])                 # 뒤 받침이 앞다리에 붙는 곳
NANCH = np.array([0.0, -0.135, NOSE - 3.030])


def main(b):
    c = WHEEL
    wheel(b, c, R, WD, 0.232, 'mwheel_l', True, 14)
    d = unit(AXLE - PIV)
    L = np.linalg.norm(AXLE - PIV)
    g = 'mleg_l'
    # 굵은 겉통, 붉은 줄, 은빛 피스톤, 아래 덩이
    b.both(along(PIV, AXLE, [(0.0, 0.0), (0.048, 0.0), (0.050, 0.006), (0.050, 0.050), (0.056, 0.056), (0.056, 0.090), (0.050, 0.098), (0.0485, 0.34), (0.060, 0.352), (0.060, 0.420), (0.0485, 0.432), (0.0485, 0.640), (0.054, 0.648), (0.054, 0.676), (0.0475, 0.684),
                              (0.0475, 0.735), (0.054, 0.742), (0.054, 0.790), (0.047, 0.797), (0.040, 0.800), (0.0, 0.800)], 36), 'gear', g)
    b.both(along(PIV, AXLE, [(0.0500, 0.612), (0.0506, 0.613), (0.0506, 0.628), (0.0500, 0.629)], 36), 'red', g)
    b.both(along(PIV, AXLE, [(0.0, 0.79), (0.034, 0.79), (0.034, L - 0.05), (0.0, L - 0.05)], 32), 'chrome', g)
    b.both(along(PIV, AXLE, [(0.0, L - 0.150), (0.041, L - 0.150), (0.046, L - 0.142), (0.046, L - 0.055), (0.052, L - 0.045), (0.052, L + 0.040), (0.045, L + 0.050), (0.0, L + 0.050)], 32), 'gear', g)
    # 위 축과 귀
    b.both(cyl(0.030, 0.200, 'z', 0.004, 26).at(*PIV), 'steel_dark', g)
    for s in (1, -1):
        b.both(box(0.085, 0.080, 0.026, 0.008).at(*(PIV + [0, 0.004, s * 0.082])), 'gear', 'wing_l', 'lug')
    # 바퀴 축, 브레이크, 호스
    b.both(cyl(0.030, 0.30, 'x', 0.004, 24).at(AXLE[0] + 0.115, *AXLE[1:]), 'steel', g)
    b.both(lathe([(0.0, -0.118), (0.070, -0.118), (0.120, -0.110), (0.158, -0.098), (0.172, -0.086), (0.174, -0.060), (0.0, -0.060)], 44, 'x', smooth=34).at(*c), 'steel_dark', g)
    for i in range(5):
        a = math.radians(36 + 72 * i)
        b.both(cyl(0.021, 0.050, 'x', 0.004, 16).at(c[0] - 0.128, c[1] + 0.118 * math.sin(a), c[2] + 0.118 * math.cos(a)), 'gear', g, 'piston5')
    b.both(box(0.060, 0.120, 0.150, 0.012).at(AXLE[0] + 0.058, AXLE[1] + 0.006, AXLE[2]), 'gear', g)
    q = lambda t, x, z: PIV + d * t + [x, 0, z]
    for x, z, m, r in ((-0.038, -0.046, 'black', 0.0070), (0.012, -0.062, 'black', 0.0070), (0.046, 0.034, 'steel', 0.0048)):
        b.both(tube([q(0.06, x * 0.6, z), q(0.24, x, z * 1.05), q(0.46, x, z), q(0.68, x, z * 1.12), q(0.80, x * 1.2, z * 1.9), q(0.93, x + 0.05, z * 1.8), q(1.02, 0.082, z * 1.2)], r, 8, 0.03), m, g)
    for t in (0.16, 0.30, 0.52, 0.70):
        b.both(box(0.070, 0.014, 0.018, 0.003).at(*q(t, -0.012, -0.052)), 'steel', g, 'hoseclip')
    # 가위 고리(뒤쪽)
    n = np.array([0, 0, -1.0])
    a, m, e = PIV + d * 0.765 + n * 0.055, PIV + d * 0.880 + n * 0.165, PIV + d * (L - 0.030) + n * 0.055
    scissor(b, a, m, 0.085, 0.040, 0.016, 'gear', g, True)
    scissor(b, e, m, 0.085, 0.048, 0.016, 'gear', g, True)
    # 옆 받침: 겉통(날개 쪽)과 가는 막대(다리 쪽)
    b.both(along(ANCH, KNEE, [(0.0, -0.022), (0.020, -0.022), (0.026, -0.010), (0.026, 0.030), (0.034, 0.042), (0.034, 0.330), (0.040, 0.338), (0.040, 0.365), (0.034, 0.372), (0.034, 0.400), (0.026, 0.408), (0.0, 0.408)], 24), 'gear', 'mbrace_l')
    b.both(along(ANCH, KNEE, [(0.0345, 0.292), (0.0352, 0.293), (0.0352, 0.318), (0.0345, 0.319)], 24), 'red', 'mbrace_l')
    b.both(along(KNEE, ANCH, [(0.0, -0.026), (0.018, -0.026), (0.024, -0.016), (0.024, 0.022), (0.015, 0.034), (0.0145, 0.425), (0.0, 0.425)], 20), 'chrome', 'mrod_l')
    b.both(cyl(0.013, 0.085, 'z', 0.002, 14).at(*KNEE), 'steel', g)
    b.both(box(0.050, 0.055, 0.070, 0.006).at(*(ANCH + [-0.030, 0.012, 0])), 'gear', 'wing_l')
    # 바깥 문짝과 다리를 잇는 가는 막대
    b.both(along([2.712, -0.128, NOSE - 7.52], PIV + d * 0.60 + [0.05, 0, 0], [(0.0, 0.0), (0.0085, 0.0), (0.0085, 0.02), (0.0, 0.02)], 10), 'steel', 'wing_l')


def nose(b):
    g = 'nleg'
    c = NAX
    a = unit(NYAW - NPIV)
    Lc = np.linalg.norm(NYAW - NPIV)
    b.add(along(NPIV, NYAW, [(0.0, -0.030), (0.036, -0.030), (0.040, -0.024), (0.040, 0.030), (0.035, 0.040), (0.034, 0.255), (0.043, 0.264), (0.043, 0.318), (0.036, 0.326), (0.030, 0.330), (0.0, 0.330)], 30), 'gear', g)
    b.add(along(NPIV, NYAW, [(0.0, 0.32), (0.024, 0.32), (0.024, Lc + 0.01), (0.0, Lc + 0.01)], 26), 'chrome', g)
    b.add(cyl(0.022, 0.300, 'x', 0.003, 20).at(*NPIV), 'steel_dark', g)
    for s in (1, -1):
        b.add(box(0.030, 0.090, 0.110, 0.008).at(s * 0.130, NPIV[1] + 0.012, NPIV[2]), 'gear', 'body', 'nlug')
    b.add(cyl(0.012, 0.110, 'x', 0.002, 14).at(*NKNEE), 'steel', g)
    b.add(loft([[(x, NKNEE[1] + y, NKNEE[2] + 0.034 + z) for z, y in rrect(0.075, 0.060, 0.012, 3)] for x in (-0.030, -0.026, 0.026, 0.030)], smooth=34), 'gear', g)
    # 갈래(조향되는 쪽)
    f = 'nfork'
    y0 = NYAW
    b.add(along(NYAW - a * 0.075, NYAW, [(0.0, 0.0), (0.034, 0.0), (0.040, 0.006), (0.040, 0.075), (0.036, 0.084), (0.0, 0.084)], 28), 'gear', f)
    top, ax = y0 + [0, -0.005, 0.004], c
    for s in (1, -1):
        P, W_, T_ = [], [], []
        for k in np.linspace(0, 1, 12):
            x = s * (0.022 + 0.082 * float(smooth(0.0, 0.34, k)))
            p = top + (ax - top) * k + [0, 0.012 * math.sin(math.pi * k), 0.018 * math.sin(math.pi * k)]
            P.append([x, p[1], p[2]])
            W_.append(0.074 - 0.022 * k)
            T_.append(0.030 - 0.010 * k)
        P = np.array(P)
        D = unit(np.gradient(P, axis=0))
        R_ = []
        for p, w, t, e in zip(P, W_, T_, D):
            xa = unit(np.array([1.0, 0, 0]) - e * e[0])
            ya = np.cross(e, xa)
            R_.append([p + xa * u + ya * v for u, v in rrect(t, w, 0.009, 3)])
        b.add(loft(R_, smooth=40), 'gear', f, 'nfork%d' % s)
        b.add(cyl(0.032, 0.022, 'x', 0.004, 24).at(s * 0.106, *c[1:]), 'gear', f)
        b.add(cyl(0.016, 0.014, 'x', 0.003, 6).at(s * 0.122, *c[1:]), 'steel', f)
    b.add(loft([[(x, y0[1] - 0.020 + y, y0[2] + 0.002 + z) for z, y in rrect(0.080, 0.050, 0.014, 3)] for x in (-0.046, -0.040, 0.040, 0.046)], smooth=34), 'gear', f)
    b.add(cyl(0.014, 0.23, 'x', 0.0, 16).at(*c), 'steel', f)
    b.add(along(c + [0.118, 0, 0], c + [0.118, -0.045, -0.125], [(0.0, 0.0), (0.008, 0.0), (0.008, 0.115), (0.0, 0.118)], 10), 'steel', f)
    scissor(b, y0 + [0, 0.105, -0.034], y0 + [0, 0.062, -0.135], 0.060, 0.030, 0.012, 'gear', g, False, eye=0.015)
    scissor(b, y0 + [0, -0.020, -0.036], y0 + [0, 0.062, -0.135], 0.060, 0.036, 0.012, 'gear', f, False, eye=0.015)
    # 바퀴
    b.add(tyre(NR, NW, 0.128, 64, 3).at(*c), 'tyre', 'nwheel')
    for x, q in ((NW / 2 - 0.004, 0.166), (NW / 2 - 0.010, 0.198)):
        b.both(torus(q, 0.0020, 'x', 60, 6).at(c[0] + x, *c[1:]), 'tyre', 'nwheel', 'ntl%d' % round(q * 1e4))
    b.both(lathe([(0.118, 0.0), (0.118, 0.052), (0.126, 0.058), (0.132, 0.066), (0.126, 0.072), (0.114, 0.072), (0.106, 0.062), (0.100, 0.044), (0.072, 0.040), (0.052, 0.044), (0.046, 0.054), (0.040, 0.058), (0.0, 0.058)], 56, 'x', smooth=34).at(*c), 'gear', 'nwheel')
    ring_holes(b, c, 0.077, 9, (0.034, 0.018), 0.0430, 'dark', 'nwheel', True)
    for i in range(6):
        v = 2 * math.pi * i / 6
        b.both(hexbolt(0.0055, 0.004, False).mat3(look((1, 0, 0))).at(c[0] + 0.0575, c[1] + 0.030 * math.sin(v), c[2] + 0.030 * math.cos(v)), 'steel', 'nwheel', 'nhb')
    # 뒤 받침
    b.add(along(NANCH, NKNEE, [(0.0, -0.018), (0.016, -0.018), (0.021, -0.008), (0.021, 0.026), (0.027, 0.034), (0.027, 0.285), (0.021, 0.292), (0.0, 0.292)], 22), 'gear', 'nbrace')
    b.add(along(NKNEE, NANCH, [(0.0, -0.020), (0.014, -0.020), (0.018, -0.012), (0.018, 0.018), (0.0125, 0.028), (0.0120, 0.330), (0.0, 0.330)], 18), 'chrome', 'nrod')
    b.add(box(0.060, 0.050, 0.060, 0.006).at(*(NANCH + [0, 0.030, 0])), 'gear', 'body')
    q = lambda t, x, z: NPIV + a * t + [x, 0, z]
    b.add(tube([q(0.0, 0.040, 0.030), q(0.15, 0.036, 0.034), q(0.30, 0.040, 0.044), q(0.42, 0.034, 0.055), q(0.50, 0.026, 0.045)], 0.0055, 8, 0.02), 'black', g)
    doors(b)


def doors(b):
    """앞바퀴 문짝 둘: 턱과 배의 겉을 그대로 따라감(닫힌 모양이 제자리)."""
    import s4_body as B
    w, d0, d1 = NOSEBAY
    ps = [loft([B.chin(u, 96) for u in np.linspace(B.chin_u(1.4), B.chin_u(3.33), 26)], smooth=45), B.lobe(form.HULLS['front'], np.linspace(1.4, 3.4, 26), 97)]
    f = under(ps)
    e = 0.004
    z0, z1 = NOSE - d1 + e, NOSE - d0 - e
    leaf(b, f, [(0.0018, z0), (w - e, z0), (w - e, z1), (0.0018, z1)], 0.013, 'skin_edge', 'well', 'ndoor_l', None, (0.10, (z0 + z1) / 2), step=0.035)
    for z in np.linspace(z0 + 0.12, z1 - 0.12, 6):
        x = np.linspace(0.03, w - 0.03, 7)
        P = f(x, np.full(7, z), -0.022)
        b.both(sweep(P, rrect(0.020, 0.018, 0.004, 1), up=(0, 0, 1), smooth=40), 'well', 'ndoor_l', 'nrib%d' % round((z - z0) * 1e3))


def build(b):
    main(b)
    nose(b)
