"""샛별-4의 겉에 붙은 것들: 머리 옆의 검은 창, 배의 둥근 레이더 덮개, 안테나, 점검창, 공기 구멍 상자, 옆의 작은 지느러미."""
import math
import numpy as np
import form
import s4_form as F
from s4_form import NOSE, CUT
from s4_body import S, Z, H
from hold import *
from parts import *
from foil import *
from scipy.interpolate import PchipInterpolator


def side_panels(b):
    """옆면의 판과 창(주인의 옆 그림의 px 자리)."""
    f, r = flank(H['front']), flank(H['rear'])
    q = lambda pts: [S(*p) for p in pts]
    # 머리 옆의 어두운 물방울 창
    P = [(160, 649), (163, 632), (172, 621), (186, 613), (205, 609), (227, 608), (252, 609), (290, 613), (340, 619), (385, 624.5), (394, 626), (398.5, 631), (398.5, 659), (394, 664.5), (385, 667), (330, 677), (285, 684), (255, 688.5), (227, 691), (200, 688), (178, 679), (165, 665)]
    c = spline(np.array(P)[:10], 5)
    e = spline(np.array(P)[14:] , 5)
    poly = np.vstack([c, np.array(P)[10:14], e])
    patch(b, f, q(poly), q([(270, 650)])[0], h=0.0045, mat='panel', bone='body', screws=38, inset=0.030, r=0.0070, rmat='steel_dark', step=0.035, gap=0.0055)
    # 동체 뒤의 점검창 셋
    patch(b, r, q([(1312.5, 610.5), (1392, 621), (1392, 691), (1312.5, 691)]), q([(1350, 655)])[0], screws=26, inset=0.022, step=0.03, skin='rear')
    patch(b, r, q(round2([(1326, 645), (1337, 643), (1342, 648), (1345, 669), (1326, 669)], 3, 3)), h=0.0050, skin='rear', step=0.015, gap=0.004)
    patch(b, r, q(oval(1440.5, 654.5, 32.5, 27, 5.5, 60)), screws=20, inset=0.022, step=0.03, skin='rear')
    # 옆의 공기 구멍 상자 둘(앞이 낮고 뒤가 높음)
    for px0, px1, py0, py1, g in ((1192, 1220, 535, 564, flank(H['cowl'])), (1488, 1514, 552, 580, r)):
        (z1, y1), (z0, y0) = S(px0, py0), S(px1, py1)
        vent(b, g, z0, z1, y0, y1)
    # 얇은 지느러미(사분원)
    y = 1.255
    n = 14
    t = np.linspace(0, math.pi / 2, n)
    z0, z1 = Z(8.80), Z(9.20)
    P = [(0.70, z0), (0.795, z0)] + [(0.795 + 0.142 * math.sin(a), z1 + 0.10 + 0.30 * math.cos(a)) for a in t] + [(0.937, z1), (0.70, z1)]
    p = prism(P, 0.012, b=0.004, seg=1)
    p.co = np.stack([p.co[:, 0], p.co[:, 2] + y, p.co[:, 1]], 1)
    p.faces = [q_[::-1] for q_ in p.faces]
    b.both(p, 'skin_edge', 'body')
    # 어깨의 어두운 홈과 그 속의 쇠붙이
    g = flank(H['rear'])
    y = 1.66
    zs = np.linspace(Z(8.66), Z(9.40), 16)
    line(b, g, [(z, y) for z in zs], 0.026, mat='dark')
    for d in (8.74, 8.86, 9.05, 9.28):
        c = g(np.array([Z(d)]), np.array([y]), 0.004)[0]
        b.both(box(0.012, 0.016, 0.050, 0.003).at(*c), 'steel', 'body', 'slotbit')
    # 옆면의 작은 단추 넷(국기 아래)과 접지 구멍
    for px in (1288.5, 1336.5, 1384, 1432):
        z, y = S(px, 586)
        c, n_ = g(np.array([z]), np.array([y]))[0], normal(g, np.array([z]), np.array([y]))[0]
        b.both(lathe([(0.017, -0.001), (0.017, 0.0022), (0.0145, 0.0034), (0.0085, 0.0034), (0.0070, 0.0014), (0.0, 0.0014)], 20, smooth=36).mat3(look(n_)).at(*c), 'steel_dark', 'body', 'button4')


def vent(b, f, z0, z1, y0, y1, out=0.080):
    """옆으로 튀어나온 상자: 앞은 비스듬하고 아래가 트임."""
    zc, yc, a, c = (z0 + z1) / 2, (y0 + y1) / 2, abs(z1 - z0) / 2, (y1 - y0) / 2
    base = f(np.array([zc]), np.array([yc]))[0]
    n = normal(f, np.array([zc]), np.array([yc]))[0]
    n = unit(n * [1, 0.2, 1])
    u = np.array([0, 0, 1.0])
    u = unit(u - n * (u @ n))
    v = np.cross(n, u)
    v = v if v[1] > 0 else -v
    R = []
    for h, ka, kc, dz in ((-0.05, 1.0, 1.0, 0.0), (out * 0.62, 1.0, 1.0, 0.0), (out * 0.86, 0.96, 0.97, -0.004), (out, 0.84, 0.90, -0.012)):
        R.append([base + n * (h - 0.030 * (x > 0) * (h > 0)) + u * (x + dz) + v * y for x, y in rrect(2 * a * ka, 2 * c * kc, 0.028, 4)])
    p = solid(loft(R, smooth=36))
    hole = box(2 * a - 0.052, 0.10, out * 0.46, 0.0)
    hole.co = np.array([base + n * (out * 0.24) - v * c - u * 0.012]) + hole.co[:, :1] * u + hole.co[:, 1:2] * v + hole.co[:, 2:] * n
    q, i = cut(p, solid(hole))
    b.both(q, 'skin_edge', 'body')
    if i is not None:
        b.both(i, 'dark', 'body')
    P = [base + n * 0.0015 + u * x + v * y for x, y in rrect(2 * a + 0.006, 2 * c + 0.006, 0.030, 4)]
    b.both(ribbon(P, np.tile(n, (len(P), 1)), 0.006, 0.0005), 'gap', 'body', tag='flat')


def radome(b):
    """배의 둥근 덮개: 앞은 가파르고 뒤로 갈수록 좁아지는 달걀 모양, 둘레의 나사 테."""
    cr = crown(H['rear'], True)
    d0, d1 = 9.395, 10.445
    s = np.linspace(0, 1, 27)
    t = (1 - np.cos(math.pi * s)) / 2
    d = d0 + (d1 - d0) * t
    w = _egg(d0, d1, 0.362, np.pi * s)[:, 1]
    y = PchipInterpolator([9.395, 9.43, 9.48, 9.56, 9.66, 9.80, 9.95, 10.12, 10.28, 10.39, 10.445], [0, 0.150, 0.235, 0.314, 0.362, 0.386, 0.371, 0.302, 0.187, 0.082, 0])(d)      # 배 겉에서 내려온 깊이
    R = []
    n = 33
    for i in range(1, len(s) - 1):
        a = np.linspace(0, math.pi, n)
        x = w[i] * np.cos(a)
        yy = np.sin(a) ** 0.92
        c = cr(np.full(n, Z(d[i])), x, 0.0)
        R.append(c + np.stack([np.zeros(n), -yy * y[i] - 0.004, np.zeros(n)], 1))
    a = cr(np.array([Z(d0)]), np.array([0.0]), 0.0)[0]
    e = cr(np.array([Z(d1)]), np.array([0.0]), 0.0)[0]
    P = np.array([np.tile(a, (n, 1))] + R + [np.tile(e, (n, 1))])
    b.add(sheet(P, False, 60), 'radome', 'body')
    # 이음매
    k = int(np.argmin(np.abs(d - 9.74)))
    q = P[k]
    nn = unit(np.cross(np.gradient(q, axis=0), P[k + 1] - P[k - 1]))
    nn = np.where((nn[:, 1:2] > 0), -nn, nn)
    b.add(ribbon(q, nn, 0.004, 0.0012, closed=False), 'gap', 'body', tag='flat')
    # 나사 테: 달걀 둘레를 6 cm 두른 납작한 판
    t2 = np.linspace(0, 2 * math.pi, 73)[:-1]
    ring = lambda o: np.array([(Z(dd), ww) for dd, ww in _egg(d0 - o, d1 + o, 0.362 + o, t2)])
    A, B, C_ = ring(0.062), ring(0.056), ring(-0.02)
    pts = [cr(A[:, 0], A[:, 1], -0.001), cr(B[:, 0], B[:, 1], 0.0062), cr(C_[:, 0], C_[:, 1], 0.0062)]
    p = sheet(np.array([np.vstack([v, v[:1]]) for v in pts]), False, 36)
    if np.cross(p.co[p.faces[-1][1]] - p.co[p.faces[-1][0]], p.co[p.faces[-1][2]] - p.co[p.faces[-1][0]])[1] > 0:
        p.faces = [f[::-1] for f in p.faces]
    b.add(p, 'skin_edge', 'body')
    M = ring(0.034)
    L = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(np.vstack([M, M[:1]]), axis=0), axis=1))])
    v = (np.arange(36) + 0.5) * L[-1] / 36
    M = np.stack([np.interp(v, L, np.append(M[:, i], M[0, i])) for i in (0, 1)], 1)
    b.rivets(list(cr(M[:, 0], M[:, 1], 0.0060)), normal(cr, M[:, 0], M[:, 1]), 0.0065, 0.0022, 'steel_dark', 'body')


def _egg(d0, d1, w, a):
    """달걀의 둘레 (d, 옆으로 간 거리)."""
    t = (1 - np.cos(a)) / 2
    q = w * np.sqrt(np.clip(1 - np.where(t < 0.38, np.maximum(1 - t / 0.38, 0) ** 2.3, np.maximum((t - 0.38) / 0.62, 0) ** 2.5), 0, 1))
    return np.stack([d0 + (d1 - d0) * t, np.where(np.sin(a) >= 0, q, -q)], 1)


def aerials(b):
    up, back = np.array([0, 1.0, 0]), np.array([0, 0, -1.0])
    tr, bl = crown(H['rear']), crown(H['rear'], True)
    tc = crown(H['cowl'])
    at = lambda f, d, c=0.0, o=0.0: f(np.array([Z(d)]), np.array([c]), o)[0]
    # 등의 흰 T자 안테나, 그 받침
    c = at(tr, 8.660)
    b.add(blade(c + [0, -0.01, 0], up, back, 0.305, 0.235, 0.215, -0.045, 0.085, 26, 4, 0.02), 'white', 'body')
    p = prism(round2([(-0.045, 0.185), (0.045, 0.185), (0.062, 0.150), (0.062, -0.185), (0.040, -0.205), (-0.040, -0.205), (-0.062, -0.185), (-0.062, 0.150)], 0.012, 3), 0.018, b=0.006, seg=2)
    p.co = np.stack([p.co[:, 0], p.co[:, 2], p.co[:, 1]], 1)
    p.faces = [f[::-1] for f in p.faces]
    b.add(p.at(0, c[1] + 0.208, Z(8.785)), 'white', 'body')
    p = prism(rrect(0.115, 0.40, 0.045, 5), 0.012, b=0.004)
    p.co = np.stack([p.co[:, 0], p.co[:, 2], p.co[:, 1]], 1)
    p.faces = [f[::-1] for f in p.faces]
    b.add(p.at(0, c[1] + 0.003, Z(8.815)), 'white', 'body')
    # 흡입구 덮개 위: 작은 공기 주걱과 두 단짜리 단추
    c = at(tc, 7.50 - F.LIP + F.LIP)
    R = []
    for d, w, h in ((7.850, 0.060, 0.062), (7.860, 0.066, 0.068), (7.930, 0.062, 0.060), (8.010, 0.046, 0.036), (8.085, 0.018, 0.006)):
        c = at(tc, d)
        a = np.linspace(0, math.pi, 17)
        R.append(np.column_stack([w * np.cos(a), c[1] - 0.004 + h * np.sin(a) ** 0.8, np.full(17, Z(d))]))
    q = sheet(np.array(R), False, 40)
    b.add(face_to(q, (0, 1, 0)), 'skin_edge', 'body')
    r = [np.column_stack([v[:, 0] * k, c_ + (v[:, 1] - c_) * k, v[:, 2] - e]) for v, k, e, c_ in ((R[0], 1.0, 0.0, at(tc, 7.85)[1]), (R[0], 0.86, 0.0, at(tc, 7.85)[1]), (R[0], 0.80, 0.012, at(tc, 7.85)[1]), (R[0], 0.55, 0.10, at(tc, 7.85)[1]))]
    b.add(face_to(sheet(np.array(r[:2]), False, 30), (0, 0, 1)), 'skin_edge', 'body')
    b.add(face_to(sheet(np.array(r[1:]), False, 40), (0, -1, 0.2)), 'dark', 'body', tag='one')
    b.add(Piece(np.vstack([r[3]]), [tuple(range(17))], 30) if False else face_to(Piece(r[3], [tuple(range(17))], 30), (0, 0, 1)), 'dark', 'body', tag='one')
    u, v = np.array([Z(7.42)]), np.array([0.0])
    c, n = tc(u, v)[0], normal(tc, u, v)[0]
    b.add(lathe([(0.052, -0.002), (0.052, 0.004), (0.048, 0.007), (0.030, 0.008), (0.026, 0.010), (0.026, 0.020), (0.022, 0.024), (0.010, 0.0245), (0.008, 0.021), (0.0, 0.021)], 32, smooth=34).mat3(look(n)).at(*c), 'skin_edge', 'body')
    b.rivets([c + look(n) @ [0.040 * math.cos(a), 0.040 * math.sin(a), 0.0072] for a in np.arange(6) * math.pi / 3], n, 0.0040, 0.0014, 'steel_dark', 'body')
    # 등의 둥근 안테나 둘, 작은 것들
    c = at(tr, 10.03)
    p = ball(1.0, 32, 16)
    p.co = p.co * [0.070, 0.048, 0.098]
    b.add(p.at(*(c + [0, -0.004, 0])), 'tan', 'body')
    dome(b, tr, Z(10.36), 0.0, 0.030, 0.036)
    patch(b, tr, [(Z(10.325), -0.055), (Z(10.415), -0.062), (Z(10.415), 0.062), (Z(10.325), 0.055)], h=0.004, both=False, screws=4, inset=0.012, step=0.02, skin='rear')
    for d in (10.50, 10.60, 10.66):
        c = at(tr, d)
        b.add(lathe([(0.013, -0.002), (0.013, 0.006), (0.010, 0.010), (0.0, 0.010)], 14, smooth=36).mat3(look(up)).at(*c), 'white', 'body', 'tick')
    # 배의 안테나: 흰 T자, 검은 칼날, 꼬리 밑의 작은 것
    c = at(crown(H['front'], True), 8.265)
    b.add(blade(c + [0, 0.012, 0], (0, -1, 0), back, 0.250, 0.125, 0.232, 0.090, 0.085, 24, 4, 0.02), 'white', 'body')
    p = prism(rrect(0.105, 0.42, 0.040, 5), 0.013, b=0.005, seg=1)
    p.co = np.stack([p.co[:, 0], p.co[:, 2], p.co[:, 1]], 1)
    p.faces = [f[::-1] for f in p.faces]
    p.co = p.co @ rot('x', -4.0).T
    b.add(p.at(0, c[1] - 0.224, Z(8.425)), 'white', 'body')
    c = at(bl, 10.900)
    b.add(blade(c + [0, 0.012, 0], (0, -1, 0), back, 0.170, 0.095, 0.242, 0.070, 0.12, 24, 4, 0.05), 'black', 'body')
    p = prism(rrect(0.075, 0.215, 0.030, 5), 0.010, b=0.003)
    p.co = np.stack([p.co[:, 0], p.co[:, 2], p.co[:, 1]], 1)
    p.faces = [f[::-1] for f in p.faces]
    b.add(p.at(0, c[1] - 0.001, Z(10.985)), 'steel_dark', 'body')
    bt = crown(H['tail'], True)
    c = at(bt, 12.93)
    b.add(blade(c + [0, 0.010, 0], (0, -1, 0), back, 0.11, 0.07, 0.095, 0.030, 0.12, 20, 4, 0.2), 'skin_edge', 'body')
    # 등과 배의 점검창
    for d0, d1, w, n, sc in ((8.93, 9.32, 0.155, 7, 18), (9.52, 9.82, 0.098, 7, 12)):
        patch(b, tr, oval(Z((d0 + d1) / 2), 0.0, (d1 - d0) / 2, w, n, 60), screws=sc, both=False, inset=0.020, skin='rear')
    tf = crown(H['front'])
    patch(b, tf, oval(Z(4.97), 0.0, 0.115, 0.095, 6, 40), both=False, screws=8, skin='front', step=0.02)
    for d0, d1, x, w, n, sc, h in ((8.62, 9.27, 0.500, 0.150, 9, 16, bl), (11.10, 11.40, 0.0, 0.0, 9, 0, None), ):
        if h is not None:
            patch(b, h, oval(Z((d0 + d1) / 2), x, (d1 - d0) / 2, w, n, 60), screws=sc, inset=0.020, skin='rear')
    for d, x, a, w, n, sc in ((10.86 - 0.02, 0.29, 0.090, 0.145, 7, 10), (11.10, -0.27, 0.135, 0.165, 3.0, 12), (12.22 - 0.35, -0.30, 0.30, 0.140, 9, 14)):
        patch(b, bl, oval(Z(d), x, a, w, n, 60), screws=sc, both=False, inset=0.018, skin='rear')
    patch(b, bt, oval(Z(12.88), 0.27, 0.23, 0.135, 7, 60), screws=12, both=False, inset=0.018, skin='tail')
    patch(b, bl, oval(Z(8.56), 0.0, 0.070, 0.070, 8, 32), screws=0, both=False, skin='rear')
    # 앞 등의 작은 막대
    c = at(tf, 5.62, 0.36)
    b.add(cyl(0.011, 0.060, 'y', 0.003, 14).at(*(c + [0, 0.026, 0])), 'white', 'body')


def seams(b):
    """지도의 축과 나란하지 않은 이음매: 옆구리의 비스듬한 줄, 배 가운데의 긴 판과 그 뒤를 두르는 U자 줄."""
    f, bl = flank(H['front']), crown(H['front'], True)
    P = np.array([S(455, 622), S(687, 588)])
    line(b, f, P, 0.0034)
    for k in (-0.020, 0.020):
        rows(b, f, P + [0, k], pitch=0.050)
    q = round2([(Z(7.46), 0.270), (Z(3.46), 0.270), (Z(3.46), -0.270), (Z(7.46), -0.270)], 0.045, 5)
    line(b, bl, q, 0.0038, both=False, closed=True)
    line(b, bl, [(Z(5.36), -0.268), (Z(5.36), 0.268)], 0.0034, both=False)
    rows(b, bl, [(Z(3.52), 0.250), (Z(7.40), 0.250)], pitch=0.075)
    for d in (3.485, 7.435):
        rows(b, bl, [(Z(d), -0.225), (Z(d), 0.225)], pitch=0.065, both=False)
    a = np.linspace(0, math.pi / 2, 14)
    u = [(Z(6.10), 0.715)] + [(Z(6.98 + 0.60 * math.sin(t) ** 0.72), 0.715 * math.cos(t) ** 0.72) for t in a[:-1]] + [(Z(7.58), 0.0)]
    line(b, bl, u, 0.0060)
    rows(b, bl, [(z + 0.022, x * 0.968) for z, x in u], pitch=0.060)


def build(b):
    side_panels(b)
    radome(b)
    aerials(b)
    seams(b)
