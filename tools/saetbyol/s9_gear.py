"""샛별-9의 바퀴다리: 앞으로 기운 앞다리(뒤로 접힘), 납작한 회색 큰 다리 둘(뒤로 접히며 바퀴가 동체의 홈으로), 홈을 덮는 문짝."""
import math
import numpy as np
import form
import s9_form as F
from s9_form import NOSE
from s9_body import NOSEBAY, slot, lobe, H
from hold import *
from parts import *
from foil import *

Z = lambda d: NOSE - np.asarray(d, float)
P0 = np.array([0.385, -0.105, NOSE - 5.920])                  # 큰 다리의 위 축
K0 = np.array([1.460, -1.345, NOSE - 6.060])                  # 다리 끝
W0 = np.array([1.800, -1.445, NOSE - 6.120])                  # 바퀴 가운데
R, WD = 0.235, 0.165
K1 = np.array([0.366, -0.118, NOSE - 7.555])                  # 접힌 다리 끝(방향만 씀)
W1 = np.array([0.352, 0.030, NOSE - 8.055])                   # 접힌 바퀴의 가운데
NP = np.array([0.0, -0.240, NOSE - 3.407])                    # 앞다리의 위 축
NQ = np.array([0.0, -1.175, NOSE - 2.678])                    # 기운 기둥의 끝
NC = np.array([0.0, -1.120, NOSE - 2.558])                    # 조향 축(세로)
NW = np.array([0.0, -1.493, NOSE - 2.616])                    # 앞바퀴 축
NR, NWD = 0.187, 0.120
FOLD = 136.0                                                  # 앞다리가 접히는 각


def frame(u, e):
    """(길이 방향, 앞뒤 폭 방향, 두께 방향)."""
    u = unit(u)
    e = unit(np.asarray(e, float) - u * (np.asarray(e, float) @ u))
    return np.stack([u, e, np.cross(u, e)], 1)


def swing():
    """큰 다리가 접히는 회전: (축, 각). 편 자세에서 폭이 앞뒤인 다리가 접히면 세로로 서서 홈에 들어감."""
    M = frame(K1 - P0, (0, 1, 0)) @ frame(K0 - P0, (0, 0, -1)).T
    a = math.acos(np.clip((np.trace(M) - 1) / 2, -1, 1))
    v = np.array([M[2, 1] - M[1, 2], M[0, 2] - M[2, 0], M[1, 0] - M[0, 1]])
    return unit(v), math.degrees(a)


def main(b):
    g = 'mleg_l'
    u = unit(K0 - P0)
    L = float(np.linalg.norm(K0 - P0))
    A = frame(u, (0, 0, -1))
    # 납작한 다리: 앞이 둥근 판
    Q = []
    for s, w, t, o in ((0.100, 0.120, 0.040, 0.012), (0.108, 0.130, 0.050, 0.012), (0.20, 0.168, 0.060, 0.010), (0.34, 0.176, 0.062, 0.006), (0.9, 0.164, 0.058, 0.0), (1.43, 0.138, 0.054, 0.0), (1.462, 0.134, 0.052, 0.0), (1.468, 0.122, 0.042, 0.0)):
        a = np.linspace(0, 2 * math.pi, 33)[:-1]
        f = lambda v, n: np.sign(v) * np.abs(v) ** (2 / n)
        Q.append(P0 + u * s + np.outer(f(np.cos(a), 3.0) * w / 2 + o, A[:, 1]) + np.outer(f(np.sin(a), 3.0) * t / 2, A[:, 2]))
    b.both(solid(loft(Q, smooth=36)), 'skin_edge', g)
    for s in (0.30, 0.88, 1.40):                                                     # 이음 줄과 나사
        w, t = np.interp(s, [0.2, 0.34, 0.9, 1.43], [0.168, 0.176, 0.164, 0.138]), np.interp(s, [0.2, 0.34, 0.9, 1.43], [0.060, 0.062, 0.058, 0.054])
        o = float(np.interp(s, [0.2, 0.34, 0.9], [0.010, 0.006, 0.0]))
        for k in (1, -1):
            b.rivets([P0 + u * s + A[:, 1] * (o + e) + A[:, 2] * k * (t / 2 - 0.0004) for e in (-0.055, -0.018, 0.018, 0.055)], A[:, 2] * k, 0.0056, 0.0016, 'steel_dark', g)
            b.rivets([(P0 + u * s + A[:, 1] * (o + e) + A[:, 2] * k * (t / 2 - 0.0004)) * [-1, 1, 1] for e in (-0.055, -0.018, 0.018, 0.055)], A[:, 2] * k * [-1, 1, 1], 0.0056, 0.0016, 'steel_dark', 'mleg_r')
    # 위: 축, 귀, 옆 받침 둘
    b.both(lathe([(0.0, -0.075), (0.036, -0.075), (0.040, -0.070), (0.040, 0.070), (0.036, 0.075), (0.0, 0.075)], 26, smooth=34).mat3(look(A[:, 2])).at(*P0), 'steel_dark', g)
    b.both(along(P0, K0, [(0.0, 0.0), (0.034, 0.0), (0.034, 0.12), (0.0, 0.12)], 20), 'black', g)
    for e, s, y in ((-0.110, 0.36, 0.055), (0.105, 0.30, 0.040)):
        q0, q1 = P0 + A[:, 1] * e + np.array([-0.02, y, 0]), P0 + u * s + A[:, 1] * e * 0.62 + A[:, 2] * 0.030
        b.both(along(q0, q1, [(0.0, -0.012), (0.013, -0.012), (0.016, -0.004), (0.016, 0.03), (0.0115, 0.040), (0.0115, float(np.linalg.norm(q1 - q0)) - 0.03), (0.016, float(np.linalg.norm(q1 - q0)) - 0.02), (0.016, float(np.linalg.norm(q1 - q0)) + 0.012), (0.0, float(np.linalg.norm(q1 - q0)) + 0.012)], 14), 'skin_edge', g)
        b.both(cyl(0.0085, 0.050, 'z', 0.001, 12).mat3(look(A[:, 2])).at(*q1), 'steel', g)
    b.both(box(0.10, 0.09, 0.05, 0.006).at(P0[0] + 0.005, P0[1] + 0.07, P0[2] + 0.115), 'grey', 'body', 'mlug9')
    b.both(box(0.10, 0.09, 0.05, 0.006).at(P0[0] + 0.005, P0[1] + 0.07, P0[2] - 0.115), 'grey', 'body', 'mlug9')
    # 발: 까만 소켓, 팔, 축, 브레이크
    f = 'mfoot_l'
    b.both(along(K0 - u * 0.150, K0, [(0.0, 0.0), (0.040, 0.0), (0.045, 0.006), (0.045, 0.110), (0.052, 0.118), (0.052, 0.168), (0.046, 0.176), (0.0, 0.176)], 28), 'black', f)
    c = np.array([W0[0] - 0.180, W0[1] + 0.006, W0[2]])
    p = [K0 - u * 0.02, K0 + (c - K0) * 0.45 + [0.0, 0.016, 0.0], c]
    b.both(tube(p, 0.034, 20, 0.02), 'black', f)
    b.both(cyl(0.044, 0.105, 'x', 0.006, 28).at(c[0] - 0.012, *c[1:]), 'black', f)
    b.both(cyl(0.028, 0.050, 'x', 0.004, 20).at(c[0] - 0.085, *c[1:]), 'steel_dark', f)
    b.both(cyl(0.021, 0.250, 'x', 0.003, 20).at(W0[0] - 0.090, *W0[1:]), 'steel', f)
    b.both(lathe([(0.0, -0.100), (0.050, -0.100), (0.084, -0.094), (0.108, -0.082), (0.112, -0.074), (0.112, -0.050), (0.0, -0.050)], 40, 'x', smooth=34).at(*W0), 'steel_dark', f)
    for i in range(4):
        a = math.radians(45 + 90 * i)
        b.both(cyl(0.016, 0.040, 'x', 0.003, 14).at(W0[0] - 0.106, W0[1] + 0.078 * math.sin(a), W0[2] + 0.078 * math.cos(a)), 'steel', f, 'piston9')
    b.both(box(0.090, 0.055, 0.024, 0.005).mat3(rot('z', -38)).at(K0[0] + 0.055, K0[1] + 0.020, K0[2] + 0.052), 'black', f)
    for r, z in ((0.0055, 0.050), (0.0045, -0.052)):
        q = [P0 + u * 1.20 + A[:, 1] * (-0.02 if z > 0 else 0.03) + A[:, 2] * 0.034, K0 - u * 0.10 + A[:, 2] * 0.056, K0 + [0.045, 0.020, z * 1.1], [W0[0] - 0.150, W0[1] + 0.085, W0[2] + z * 0.6], [W0[0] - 0.118, W0[1] + 0.070, W0[2] + z * 0.4]]
        b.both(tube(q, r, 8, 0.02), 'black', f)
    wheel(b, W0, R, WD, 0.122, 'mwheel_l', True, 8)


def nose(b):
    g = 'nleg'
    L = float(np.linalg.norm(NQ - NP))
    b.add(along(NP, NQ, [(0.0, -0.036), (0.036, -0.036), (0.042, -0.028), (0.042, 0.30), (0.047, 0.308), (0.047, 0.345), (0.042, 0.352), (0.042, 0.585), (0.050, 0.594), (0.050, 0.655), (0.044, 0.664), (0.036, 0.668), (0.0, 0.668)], 32), 'black', g)
    b.add(along(NP, NQ, [(0.0, 0.66), (0.030, 0.66), (0.030, 0.84), (0.0, 0.84)], 28), 'chrome', g)
    b.add(along(NP, NQ, [(0.0, 0.822), (0.040, 0.822), (0.046, 0.830), (0.046, 0.900), (0.041, 0.908), (0.041, L), (0.034, L + 0.012), (0.0, L + 0.012)], 30), 'black', g)
    b.add(cyl(0.026, 0.230, 'x', 0.003, 22).at(*NP), 'steel_dark', g)
    for s in (1, -1):
        b.add(box(0.024, 0.10, 0.10, 0.006).at(s * 0.112, NP[1] + 0.028, NP[2]), 'grey', 'body', 'nlug9')
    b.add(tube([NQ - unit(NQ - NP) * 0.06, NQ + [0, -0.006, 0.02], [0, NQ[1] + 0.010, NC[2] - 0.02]], 0.036, 20, 0.02), 'black', g)
    b.add(lathe([(0.0, -0.160), (0.044, -0.160), (0.050, -0.154), (0.050, -0.095), (0.046, -0.088), (0.046, 0.085), (0.051, 0.092), (0.051, 0.140), (0.045, 0.147), (0.022, 0.150), (0.022, 0.168), (0.017, 0.174), (0.0, 0.174)], 32, 'y', smooth=34).at(NC[0], NC[1], NC[2]), 'black', g)
    b.add(box(0.050, 0.060, 0.070, 0.008).at(0, NC[1] + 0.075, NC[2] - 0.055), 'black', g)
    # 가위 고리와 짧은 받침
    u = unit(NQ - NP)
    n = unit(np.cross((1, 0, 0), u))
    n = n if n[2] > 0 else -n
    a, m, e = NP + u * 0.640 + n * 0.046, NP + u * 0.735 + n * 0.132, NP + u * 0.890 + n * 0.044
    scissor(b, a, m, 0.070, 0.036, 0.014, 'black', g, False, eye=0.016)
    scissor(b, e, m, 0.070, 0.044, 0.014, 'black', g, False, eye=0.016)
    q0, q1 = NP + n * 0.066 + u * 0.05, NP + u * 0.345 + n * 0.038
    b.both(along(q0 + [0.026, 0, 0], q1 + [0.030, 0, 0], [(0.0, -0.01), (0.012, -0.01), (0.012, float(np.linalg.norm(q1 - q0)) + 0.01), (0.0, float(np.linalg.norm(q1 - q0)) + 0.01)], 12), 'black', g)
    b.add(tube([NP + u * 0.10 - n * 0.044, NP + u * 0.45 - n * 0.047, NP + u * 0.75 - n * 0.054, NQ - n * 0.055, [0.012, NC[1] - 0.05, NC[2] - 0.058]], 0.0055, 8, 0.03), 'steel_dark', g)
    # 갈래(누르스름한 쇠)
    f = 'nfork'
    b.add(lathe([(0.0, -0.212), (0.040, -0.212), (0.048, -0.205), (0.048, -0.170), (0.042, -0.162), (0.0, -0.162)], 30, 'y', smooth=34).at(*NC), 'bronze', f)
    b.add(loft([[(x, NC[1] - 0.206 + y - abs(x) * 0.10, NC[2] - 0.004 + z) for z, y in rrect(0.098, 0.052, 0.014, 3)] for x in (-0.096, -0.090, -0.05, 0.05, 0.090, 0.096)], smooth=34), 'bronze', f)
    for s in (1, -1):
        Q = []
        for k in np.linspace(0, 1, 9):
            p = np.array([s * (0.084 + 0.004 * k), NC[1] - 0.200 + (NW[1] - NC[1] + 0.200) * k, NC[2] - 0.004 + (NW[2] - NC[2] + 0.004) * k])
            w = 0.096 - 0.046 * float(smooth(0.0, 0.9, k))
            Q.append([p + [x, 0, z] for x, z in rrect(0.018, w, 0.007, 3)])
        Q.append([p + [x, -0.024, z * 0.72] for x, z in rrect(0.018, w, 0.007, 3)])
        b.add(face_out(loft(Q, smooth=36)), 'bronze', f, 'fork9%d' % s)
        b.add(cyl(0.021, 0.014, 'x', 0.003, 20).at(s * 0.101, *NW[1:]), 'steel', f)
        b.add(hexbolt(0.012, 0.010, False).mat3(look((s, 0, 0))).at(s * 0.107, *NW[1:]), 'steel_dark', f)
    b.add(cyl(0.011, 0.190, 'x', 0.0, 14).at(*NW), 'steel', f)
    # 바퀴
    b.add(tyre(NR, NWD, 0.098, 60, 3).at(*NW), 'tyre', 'nwheel')
    for x, q in ((NWD / 2 - 0.004, 0.128), (NWD / 2 - 0.009, 0.155)):
        b.both(torus(q, 0.0017, 'x', 56, 6).at(x, *NW[1:]), 'tyre', 'nwheel', 'ntl9%d' % round(q * 1e4))
    b.both(lathe([(0.090, 0.0), (0.090, 0.043), (0.097, 0.048), (0.102, 0.055), (0.097, 0.060), (0.087, 0.060), (0.080, 0.051), (0.076, 0.036), (0.054, 0.033), (0.040, 0.037), (0.035, 0.046), (0.030, 0.049), (0.0, 0.049)], 52, 'x', smooth=34).at(*NW), 'hub', 'nwheel')
    ring_holes(b, NW, 0.063, 8, (0.017, 0.012), 0.0355, 'dark', 'nwheel', True)


def face_out(p):
    return out_from(p, p.co.mean(0))


def doors(b):
    """홈을 덮는 문짝: 닫힌 모양이 제자리(열리면 안쪽 벽으로 올라가 숨음)."""
    w, d0, d1 = NOSEBAY
    f = under([lobe(H['front'], np.linspace(2.9, F.CUT, 60), 40, 30), lobe(H['rear'], np.linspace(F.CUT, 8.6, 9), 60, 30)])
    o = [(x, z) for x, z in rrect(2 * w - 0.008, d1 - d0 - 0.008, 0.057, 5) + np.array([0, Z((d0 + d1) / 2)])]
    leaf(b, f, clip(o, 0, 0.0016, 1), 0.012, 'skin_edge', 'well', 'ndoor_l', None, (0.07, Z((d0 + d1) / 2)), step=0.04)
    q = slot(g=0.004)
    a, e = Z(6.085), Z(7.790)
    for p, at in ((clip(q, 1, a, 1), (0.38, Z(5.90))), (clip(clip(q, 1, a - 0.003, -1), 1, e, 1), (0.392, Z(6.95))), (clip(q, 1, e - 0.003, -1), (0.385, Z(7.98)))):
        leaf(b, f, p, 0.012, 'skin_edge', 'well', 'mdoor_l', None, at, step=0.03)


def build(b):
    main(b)
    nose(b)
    doors(b)
