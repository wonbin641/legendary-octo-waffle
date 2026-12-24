"""샛별-9의 겉에 붙은 것들: 물방울 안테나, 뒤로 누운 T자 안테나, 단추, 배의 혹과 지느러미, 점검창, 이음매를 따라 박은 나사."""
import math
import numpy as np
import form
import s9_form as F
from s9_form import NOSE, CUT, LIP
from s9_body import S, Z, H, BALL, NOSEBAY
from s9_wings import blister
from hold import *
from parts import *
from foil import *

UP, BACK = np.array([0, 1.0, 0]), np.array([0, 0, -1.0])


def drop(b, c, l, r, ry, up, mat='skin_edge', bone='body', tail=0.0):
    """물방울: 앞이 둥글고 뒤가 뾰족함. c: 앞에서 40 % 자리의 가운데."""
    t = np.concatenate([(1 - np.cos(np.linspace(0, math.pi / 2, 12))) * 0.40, np.linspace(0.40, 1.0, 13)[1:]])
    w = np.where(t < 0.40, np.sqrt(np.maximum(1 - ((0.40 - t) / 0.40) ** 2, 0)), np.maximum(1 - np.maximum((t - 0.40) / 0.60, 0) ** 1.9, 0) ** 0.92)
    w[0] = 0
    w[-1] = 0.03
    a = np.linspace(0, 2 * math.pi, 33)[:-1]
    R = [np.array(c) + BACK * ((q - 0.40) * l) + np.outer(np.cos(a) * r * k, [1, 0, 0]) + np.outer(np.sin(a) * ry * k, UP) for q, k in zip(t, w)]
    b.add(solid(weld(loft(R, smooth=60), 1e-6)), mat, bone)
    if tail:
        e = np.array(c) + BACK * (0.60 * l - 0.01)
        b.add(lathe([(0.0, -0.02), (0.007, -0.02), (0.0055, tail), (0.0, tail + 0.002)], 12, smooth=40).mat3(look(BACK)).at(*e), 'steel', bone)


def flat(pts, h, b_=0.004, seg=1):
    """위에서 본 판(x, z)을 눕힘."""
    p = prism(pts, h, b=b_, seg=seg)
    p.co = np.stack([p.co[:, 0], p.co[:, 2], p.co[:, 1]], 1)
    p.faces = [f[::-1] for f in p.faces]
    return p


def top(b):
    cr = crown(H['front'])
    rr = crown(H['rear'])
    y = lambda d: float(H['front'].top(d))
    # 기둥 위의 물방울
    b.add(blade((0, y(3.72) - 0.012, Z(3.700)), UP, BACK, 0.245, 0.200, 0.205, 0.030, 0.20, 26, 4, 0.02), 'skin_edge', 'body')
    drop(b, (0, y(3.72) + 0.318, Z(3.865)), 0.505, 0.115, 0.132, UP)
    b.add(flat(rrect(0.110, 0.300, 0.052, 6), 0.008, 0.003).at(0, y(3.8) + 0.002, Z(3.825)), 'skin_edge', 'body')
    patch(b, lambda u, v, o=0.0: np.stack([0.0235 + np.asarray(o, float) + 0 * u, y(3.72) + 0.02 + v, Z(3.72) - u], -1), oval(0.12, 0.075, 0.038, 0.045, 7, 30), h=0.0015, both=True, step=0.01, gap=0.003)
    # 뒤로 누운 T자 안테나
    b.add(blade((0, y(4.4) - 0.012, Z(4.348)), UP, BACK, 0.310, 0.215, 0.535, 0.310, 0.13, 28, 6, 0.02), 'skin_edge', 'body')
    b.add(flat(round2([(-0.030, 0.38), (0.030, 0.38), (0.052, 0.33), (0.058, -0.30), (0.040, -0.38), (-0.040, -0.38), (-0.058, -0.30), (-0.052, 0.33)], 0.012, 3), 0.020, 0.007, 2).at(0, y(4.4) + 0.532, Z(4.935)), 'skin_edge', 'body')
    b.add(flat(rrect(0.090, 0.36, 0.040, 6), 0.009, 0.003).at(0, y(4.5) + 0.002, Z(4.505)), 'skin_edge', 'body')
    # 흰 단추 셋, 붉은 갈색 단추, 둥근 마개, 작은 지느러미
    for d, x, r, m in ((4.905, 0.135, 0.040, 'white'), (4.905, -0.135, 0.040, 'white'), (5.075, 0.160, 0.034, 'white'), (6.80, 0.095, 0.036, 'tan')):
        u, v = np.array([Z(d)]), np.array([x])
        p, n = cr(u, v)[0], normal(cr, u, v)[0]
        b.add(lathe([(r * 1.15, -0.003), (r * 1.15, 0.004), (r * 1.05, 0.007), (r * 0.98, 0.012), (r * 0.85, 0.019), (r * 0.5, 0.0245), (0.0, 0.026)], 30, smooth=44).mat3(look(n)).at(*p), m, 'body')
    u, v = np.array([Z(6.05)]), np.array([0.0])
    p = cr(u, v)[0]
    b.add(lathe([(0.066, -0.002), (0.066, 0.003), (0.060, 0.005), (0.0, 0.005)], 40, smooth=30).mat3(look(UP)).at(*p), 'white', 'body')
    for a in (0, 90):
        b.add(box(0.100, 0.003, 0.010, 0.0008).mat3(rot('y', a + 45)).at(p[0], p[1] + 0.006, p[2]), 'steel', 'body')
    b.add(blade((0, y(6.5) - 0.008, Z(6.420)), UP, BACK, 0.290, 0.210, 0.072, 0.040, 0.17, 24, 4, 0.30), 'skin_edge', 'body')
    # 등의 점검창
    for d, x, hz, hx, n, sc, h, k in ((5.38, -0.085, 0.108, 0.090, 8, 8, cr, 'front'), (5.70, 0.020, 0.090, 0.100, 6, 10, cr, 'front'), (7.18, 0.0, 0.150, 0.115, 8, 12, cr, 'front')):
        patch(b, h, oval(Z(d), x, hz, hx, n, 56), screws=sc, both=False, inset=0.016, skin=k, step=0.025)
    patch(b, cr, oval(Z(4.05), 0.0, 0.48, 0.185, 14, 70), screws=26, both=False, inset=0.018, skin='front', step=0.04)
    # 양옆: 허리 위의 작은 검은 홈과 아래의 세모 흡입구
    f = flank(H['front'])
    q = [S(1257, 617), S(1257, 630), S(1282, 622.5), S(1282, 621.5)]
    patch(b, f, q, h=0.0008, mat='dark', gap=0.0, step=0.008)
    z, y0, y1 = q[0][0], S(0, 631)[1], S(0, 616)[1]
    P = f(np.full(2, z - 0.004), np.array([y0, y1]), 0.0025)
    b.both(bar(P[0], P[1], (0, 0, 1), 0.007, 0.005, 0.2), 'skin_edge', 'body')
    r = flank(H['rear'])
    patch(b, r, [S(364, 612), S(424, 612), S(430, 644), S(368, 641)], screws=16, inset=0.018, step=0.03, skin='rear')
    patch(b, r, oval(*S(462, 640.5), 0.135, 0.044, 7, 50), screws=0, step=0.03, skin='rear')


def belly(b):
    bl = crown(H['front'], True)
    rb = crown(H['rear'], True)
    at = lambda f, d, x=0.0, o=0.0: f(np.array([Z(d)]), np.array([x]), o)[0]
    # 기둥에 매달린 물방울(왼쪽으로 치우침)
    c = at(bl, 3.72, 0.330)
    b.add(blade(c + [0, 0.02, 0.02], -UP, BACK, 0.260, 0.205, 0.225, 0.028, 0.19, 26, 4, 0.02), 'skin_edge', 'body')
    drop(b, (c[0], c[1] - 0.305, Z(3.840)), 0.470, 0.112, 0.128, UP, tail=0.10)
    patch(b, bl, oval(Z(3.80), 0.330, 0.200, 0.150, 8, 40), screws=12, both=False, inset=0.016, skin='front', step=0.03)
    # 배 가운데의 혹과 막대
    blister(b, bl, Z(6.92), 0.0, 0.280, 0.108, 0.076, 'body', 2.0, both=False, screws=22, flange=0.028)
    e = at(bl, 7.20)
    b.add(lathe([(0.0, -0.02), (0.0085, -0.02), (0.0065, 0.13), (0.0, 0.132)], 12, smooth=40).mat3(look((0, -0.10, -1))).at(e[0], e[1] - 0.012, e[2]), 'steel', 'body')
    for s in (1, -1):                                                              # 작은 덮개 둘
        R = []
        for d, h, w in ((6.045, 0.004, 0.010), (6.060, 0.020, 0.024), (6.10, 0.030, 0.031), (6.18, 0.034, 0.034), (6.235, 0.034, 0.034)):
            a = np.linspace(0, math.pi, 13)
            R.append(bl(np.full(13, Z(d)), 0.185 * s + w * np.cos(a), -0.002 + h * np.sin(a) ** 0.6))
        b.add(face_to(sheet(np.array(R), False, 44), (0, -1, 0)), 'skin_edge', 'body')
        b.add(face_to(Piece(R[-1], [tuple(range(13))], 30), (0, 0, -1)), 'dark', 'body', tag='one')
    # 지느러미와 단추들
    c = at(bl, 6.44)
    b.add(blade(c + [0, 0.008, 0], -UP, BACK, 0.120, 0.045, 0.115, 0.020, 0.16, 20, 4, 0.2), 'steel_dark', 'body')
    c = at(rb, 9.66)
    b.add(blade(c + [0, 0.010, 0], -UP, BACK, 0.150, 0.045, 0.060, 0.050, 0.12, 20, 4, 0.2), 'skin_edge', 'body')
    for d, x, r in ((2.05, 0.0, 0.034), (1.74, 0.0, 0.030), (2.52, 0.0, 0.018), (7.65, 0.10, 0.020), (8.05, 0.0, 0.018)):
        f = bl if d < CUT - 0.05 else rb
        u, v = np.array([Z(d)]), np.array([x])
        p, n = f(u, v)[0], normal(f, u, v)[0]
        b.add(lathe([(r * 1.2, -0.002), (r * 1.2, 0.004), (r, 0.007), (r * 0.96, 0.014), (r * 0.7, 0.020), (0.0, 0.022)], 26, smooth=44).mat3(look(n)).at(*p), 'skin_edge', 'body')
    # 배의 점검창
    for d, x, hz, hx, n, sc in ((2.03, 0.0, 0.240, 0.220, 9, 18), (2.71, -0.245, 0.170, 0.080, 9, 10), (2.71, 0.295, 0.180, 0.125, 9, 12), (5.42, 0.0, 0.210, 0.185, 10, 18), (7.77, 0.0, 0.205, 0.160, 10, 16)):
        patch(b, bl, oval(Z(d), x, hz, hx, n, 60), screws=sc, both=False, inset=0.020, skin='front', step=0.03)
    for d, x, hz, hx, sc in ((8.335, 0.42, 0.140, 0.120, 12),):
        patch(b, rb, oval(Z(d), -x, hz, hx, 8, 56), screws=sc, both=False, inset=0.018, skin='rear', step=0.03)
    # 카메라 둘레의 판
    c = np.array([Z(1.163), 0.0])
    t = np.linspace(0, 2 * math.pi, 49)[:-1]
    rr = np.linspace(0, 2 * math.pi, 29)[:-1]
    P = bl(c[0] + 0.385 * np.cos(rr), 0.385 * np.sin(rr), -0.0001)
    N = normal(bl, c[0] + 0.385 * np.cos(rr), 0.385 * np.sin(rr))
    b.rivets(list(P), N, 0.0056, 0.0014, 'skin_rivet', 'body')
    line(b, bl, [(c[0] + 0.415 * math.cos(a), 0.415 * math.sin(a)) for a in t], 0.0036, both=False, closed=True)


def seams(b):
    """지도의 축과 나란하지 않은 이음매: 기수 위 덮개의 둥근 가장자리와 배 가운데의 긴 판."""
    from skin import side
    h = H['front']
    cr, bl = crown(h), crown(h, True)
    # 덮개: 옆에서 보면 높이 .238의 수평 줄, 뒤에서는 둥글게 등으로 넘어감
    q = []
    for d in np.concatenate([np.linspace(0.170, 0.40, 9), np.linspace(0.50, 1.90, 12)]):
        L, k = h.girth(Z(d))
        top = float(h.at(np.array([Z(d)]), np.array([0.0]))[0][1])
        q.append((Z(d), k * L + float(side(h, Z(d), 0.238)) if top > 0.2385 else 0.0))
    c = q[-1][1]
    q = [(q[0][0] if q[0][1] else q[max(i for i, v in enumerate(q) if v[1] == 0)][0], 0.0)] + [v for v in q if v[1] > 0]
    a = np.linspace(0, math.pi / 2, 16)[1:]
    q += [(Z(1.90 + 0.78 * math.sin(t) ** 0.62), c * math.cos(t) ** 0.62) for t in a[:-1]] + [(Z(2.68), 0.0)]
    line(b, cr, q, 0.0042)
    w = [(z - 0.018 * (z < Z(1.9)), x + 0.020 * (x > 0.05)) for z, x in q[3:]]
    rows(b, cr, w, pitch=0.105, r=0.0050)
    # 배 가운데
    line(b, bl, [(Z(7.50), 0.190), (Z(6.03), 0.190)], 0.0034)
    rows(b, bl, [(Z(7.48), 0.172), (Z(6.05), 0.172)], pitch=0.065)
    line(b, bl, [(Z(6.03), -0.300), (Z(6.03), 0.300)], 0.0034, both=False)
    line(b, bl, [(Z(5.66), 0.060), (Z(6.03), 0.060)], 0.0030)
    line(b, bl, [(Z(5.72), -0.060), (Z(5.72), 0.060)], 0.0030, both=False)


def build(b):
    top(b)
    belly(b)
    seams(b)
