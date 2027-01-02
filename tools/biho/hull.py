"""차체의 큰 판과 앞, 옆, 배: 옆판, 앞판, 등 상자, 거울, 흙받이, 고무 치마, 들어 올리는 고리, 옆의 공구 받침, 밑면."""
from hold import *
from form import *

CS, SS = math.cos(SLOPE), math.sin(SLOPE)
LOWA = math.atan2(Y_NOSE - BELLY, Z_NOSE - Z_LOW)                      # 아랫앞판이 선 각
SIDE = Face((HX, 0, 0), (0, 0, -1), (0, 1, 0))                         # 왼쪽 옆면: 가로 = -z(뒤로), 세로 = 높이
DECKF = Face((0, DECK, 0), (1, 0, 0), (0, 0, -1))                      # 갑판: 가로 = x, 세로 = -z(뒤로)
GLACIS = Face((0, Y_NOSE, Z_NOSE), (1, 0, 0), (0, SS, -CS))            # 윗앞판: 가로 = x, 세로 = 코끝에서 비탈을 따라
LOWER = Face((0, BELLY, Z_LOW), (1, 0, 0), (0, math.sin(LOWA), math.cos(LOWA)))      # 아랫앞판: 세로 = 배에서 위로
REARA = math.atan2(Z_TAILB - Z_TAIL, DECK - BELLY)
REAR = Face((0, BELLY, Z_TAILB), (-1, 0, 0), (0, math.cos(REARA), -math.sin(REARA)))         # 뒷판: 가로 = 뒤에서 본 오른쪽(-x), 세로 = 배에서 위로
UNDER = Face((0, BELLY, 0), (1, 0, 0), (0, 0, 1))                      # 배: 가로 = x, 세로 = z


def sd(x, y):
    """옆 그림의 점 -> SIDE의 자리."""
    return (x - 974.0) / PX, (1058.0 - y) / PX


def tp(x, y):
    """위 그림의 점 -> (x, z). 갑판과 앞비탈의 배율이 조금 달라 따로 맞춤."""
    z = Z_DECK - (x - 523.0) / 235.9 if x > 523 else Z_DECK + (523.0 - x) / 219.0
    return (y - 560.0) / 235.9, z


def gl(x, y):
    """위 그림의 점 -> GLACIS의 자리."""
    u, z = tp(x, y)
    return u, (Z_NOSE - z) / CS


def bt(x, y):
    """밑 그림의 점 -> UNDER의 자리."""
    return (572.0 - y) / 260.0, (980.0 - x) / 260.0


def slope_v(y):
    """아랫앞판에서 높이 y인 자리의 세로."""
    return (y - BELLY) / math.sin(LOWA)


def inset(poly, ds):
    """볼록한 다각형(반시계)의 변마다 안으로 들인 것. ds: 변마다의 거리(변 i는 점 i에서 다음 점까지)."""
    n = len(poly)
    L = []
    for i in range(n):
        a, c = np.array(poly[i], float), np.array(poly[(i + 1) % n], float)
        d = (c - a) / np.linalg.norm(c - a)
        L.append((a + np.array([-d[1], d[0]]) * ds[i], d))
    out = []
    for i in range(n):
        (p, d), (q, e) = L[i - 1], L[i]
        t = ((q[0] - p[0]) * e[1] - (q[1] - p[1]) * e[0]) / (d[0] * e[1] - d[1] * e[0])
        out.append(tuple(p + d * t))
    return out


# ================================================================ 큰 판
IN = 0.012                                                             # 옆판은 이만큼 짧고, 그 위를 갑판과 앞뒤 판이 덮음(모서리는 용접 자국)
OV = 0.003


def plates(b):
    # 윗차체의 옆판
    vf = Z_NOSE - (Y_NOSE - FLOOR) / math.tan(LOWA)
    vk = Z_TAILB - (FLOOR - BELLY) * math.tan(REARA)
    side = [(-Z_NOSE, Y_NOSE), (-vf, FLOOR), (-vk, FLOOR), (-Z_TAIL, DECK), (-Z_DECK, DECK)]
    s = On(b, SIDE, both=True, mat='skin')
    s.add(slab(inset(side, [IN, 0, IN, IN, IN]), 0.030, [disc2(0.029, 20, *sd(540, 619.5))], b=0.004))
    s.add(cyl(0.031, 0.004, b=0, n=20), *sd(540, 619.5), -0.016, mat='dark')
    # 윗차체의 밑판(궤도 위)
    b.both(prism([(-3.33, 1.000), (3.16, 1.000), (3.16, HX - 0.01), (-3.33, HX - 0.01)], 0.020, axis='y').at(0, FLOOR + 0.010, 0), 'under', tag='one')
    # 아랫차체의 옆판
    lo = [(-Z_LOW, BELLY), (-Z_TAILB, BELLY), (-vk, FLOOR + 0.02), (-vf, FLOOR + 0.02)]
    f = Face((LX, 0, 0), (0, 0, -1), (0, 1, 0))
    On(b, f, both=True, mat='low').add(slab(inset(lo, [IN, IN, 0, IN]), 0.030, b=0.004))
    # 갑판
    g1, g2 = GRILLE_R, GRILLE_C
    ring = disc2(RING - 0.08, 64, 0.0, -TZ)
    d = On(b, DECKF, mat='grip')
    hole = lambda q: [(q[0], q[1]), (q[2], q[1]), (q[2], q[3]), (q[0], q[3])]
    w = HX - OV
    d.add(slab([(-w, -Z_DECK), (w, -Z_DECK), (w, -Z_TAIL - OV), (-w, -Z_TAIL - OV)], 0.030, [hole(g1), hole(g2), ring], b=0.004))
    d.add(prism(disc2(RING - 0.02, 64, 0.0, -TZ), 0.02), 0, 0, -0.050, mat='dark', tag='one')
    # 윗앞판, 아랫앞판
    top = (Z_NOSE - Z_DECK) / CS
    GL = On(b, GLACIS, mat='grip')
    v1, v2 = slope_v(FLOOR), slope_v(Y_NOSE)
    l = LX - OV
    nose = prism(LAMPHOLE, 0.46, b=0, axis='z').at(0, 0, 3.184 + 0.23)                            # 등 상자의 속만큼 두 판을 파냄
    for f, q, m in ((GLACIS, [(-w, 0.0), (w, 0.0), (w, top + 0.001), (-w, top + 0.001)], 'grip'), (LOWER, [(-l, OV), (l, OV), (l, v1), (w, v1), (w, v2 - OV), (-w, v2 - OV), (-w, v1), (-l, v1)], 'skin')):
        p = f.put(slab(q, 0.030, b=0.004))
        b.add(boolean(boolean(p, nose), nose.copy().mirror()), m)
    # 코끝의 둥근 이음(두 판이 만나는 앞 모서리의 얇은 띠)
    b.add(prism([(Y_NOSE - 0.020, Z_NOSE - 0.020), (Y_NOSE - 0.020, Z_NOSE - 0.010), (Y_NOSE - 0.004, Z_NOSE + 0.006), (Y_NOSE + 0.010, Z_NOSE + 0.004), (Y_NOSE + 0.014, Z_NOSE - 0.024)], 2.20, b=0.003, axis='x'), 'skin')
    # 뒷판
    h = (DECK - BELLY) / math.cos(REARA)
    v3 = (FLOOR - BELLY) / math.cos(REARA)
    On(b, REAR, mat='skin').add(slab([(-l, OV), (l, OV), (l, v3), (w, v3), (w, h - OV * 2), (-w, h - OV * 2), (-w, v3), (-l, v3)], 0.030, b=0.004))
    # 배
    On(b, UNDER, mat='belly').add(slab([(-l, Z_TAILB + OV), (l, Z_TAILB + OV), (l, Z_LOW - OV), (-l, Z_LOW - OV)], 0.020, b=0.004))
    # 모서리마다의 용접 자국
    e = 0.004
    for q in ([(HX - e, DECK - e, Z_TAIL + e), (HX - e, DECK - e, Z_DECK), (HX - e, Y_NOSE + 0.01, Z_NOSE - 0.03)], [(HX - e, FLOOR + 0.30, Z_TAIL + 0.045), (HX - e, DECK, Z_TAIL + e)]):
        b.both(bead(q, 0.0055, up=(1, 1, 0)), 'weld', tag='bead')
    d.bead([(-HX + 0.01, -Z_DECK + 0.004), (HX - 0.01, -Z_DECK + 0.004)], 0.0065)
    d.bead([(-HX + 0.02, -Z_TAIL - 0.018), (HX - 0.02, -Z_TAIL - 0.018)], 0.006)
    On(b, LOWER).bead([(-LX + 0.02, 0.012), (LX - 0.02, 0.012)], 0.010)
    On(b, REAR).bead([(-LX + 0.02, 0.085), (LX - 0.02, 0.085)], 0.0075)


GRILLE_R = (-1.540, -tp(540, 0)[1], tp(0, 292)[0], -tp(760, 0)[1])       # (x0, 세로0, x1, 세로1)
GRILLE_C = (tp(0, 407)[0], -tp(541, 0)[1], tp(0, 640)[0], -tp(713, 0)[1])


# ================================================================ 앞
def front(b):
    g = On(b, GLACIS)
    # 엔진 문: 둥근 모서리의 틈과 네 귀의 걸쇠
    x0, v0 = gl(250, 375)
    x1, v1 = gl(487, 785)
    cx, cv, w, h = (x0 + x1) / 2, (v0 + v1) / 2, x1 - x0, v1 - v0
    g.line(rrect(w, h, 0.13, 8), cx, cv, 0.0065)
    for px, py in ((487, 448), (487, 630), (248, 450), (248, 692)):
        g.set(tab(0.052, 0.070, 2, 0.012), *gl(px, py), share='tabA')
    g.domes([gl(492, 536), gl(300, 380), gl(255, 560)], 0.012)
    # 문의 굴대 둘: 비탈을 따라 놓인 관과 두 끝의 쐐기 받침
    for sx, u in ((1, x0 + 0.045), (-1, x1 - 0.045)):
        a, c = gl(446, 0)[1], gl(316, 0)[1]
        g.add(cyl(0.0215, abs(a - c), 'y', 0.004, 20), u, (a + c) / 2, 0.062)
        for v in (a, c):
            wd = prism([(-0.075, 0.0), (0.185, 0.0), (0.185, 0.014), (0.020, 0.094), (-0.020, 0.094), (-0.038, 0.080), (-0.038, 0.030), (-0.075, 0.026)], 0.034, b=0.004)      # (x, 높이)
            wd.co = wd.co[:, [0, 2, 1]] * [sx, -1, 1]
            g.add(solid(wd), u, v)
            g.add(cyl(0.020, 0.052, 'y', 0.004, 18), u, v, 0.064)
            g.add(cyl(0.012, 0.064, 'y', 0.002, 12), u, v, 0.064)
            g.add(box(0.060, 0.062, 0.010, 0.002), u - sx * 0.040, v, 0.004)
        g.set(eyebolt(0.017, 0.0055), u - sx * 0.052, c - 0.010, 0.060)
    # 손잡이와 가운데의 걸이, 아래쪽 걸쇠 둘
    u, v = gl(292, 575)
    g.set(handle(0.190, 0.038, 0.0075), u, v)
    u, v = gl(355, 575)
    g.add(box(0.070, 0.190, 0.010, 0.002), u, v, 0.004)
    for s in (1, -1):
        g.add(prism([(-0.03, 0.0), (0.03, 0.0), (0.022, 0.040), (0.0, 0.052), (-0.022, 0.040)], 0.010, [disc2(0.010, 12, 0, 0.030)], b=0.002).rot('x', 90).rot('z', 90), u + s * 0.018, v - 0.035, 0.008)
    g.add(cyl(0.008, 0.075, 'x', 0.0015, 12), u, v - 0.035, 0.037)
    g.add(box(0.030, 0.080, 0.022, 0.004), u, v + 0.050, 0.016)
    for q in ((0.115 + (-0.62), 0.135), (0.115 + 0.62, 0.135)):
        g.set(latch(0.052, 0.090), cx + q[0] - 0.115, q[1] + 0.02, turn=180)
    # 작은 고리들
    for px, py, t in ((395, 372, 90), (330, 372, 90), (392, 790, 90), (330, 790, 90)):
        u, v = gl(px, py)
        g.set(loop(0.024, 0.0065, (0.060, 0.026)), u + (-0.13 if py < 560 else 0.13), v, turn=t, share='loopS')
    # 양옆 가장자리: 쐐기 받침과 들어 올리는 고리
    G2 = On(b, GLACIS, both=True)
    for v in (0.60, 0.93):
        wd = prism([(-0.040, 0.0), (0.150, 0.0), (0.150, 0.010), (0.030, 0.074), (-0.012, 0.080), (-0.040, 0.066)], 0.046, b=0.004)
        wd.co = wd.co[:, [0, 2, 1]] * [-1, -1, 1]
        G2.add(solid(wd), HX - 0.055, v)
        G2.add(cyl(0.017, 0.064, 'y', 0.003, 16), HX - 0.055, v, 0.052)
        G2.set([(hexbolt(0.012, 0.009), None)], HX - 0.055 + 0.0, v - 0.032, 0.052)
    G2.set(loop(0.043, 0.0135, (0.120, 0.045)), 1.445, 1.30, turn=90)
    # 미끄럼을 막는 까끌한 판(가는 테두리)
    for x_, v_, w_, h_ in ((-1.215, 0.72, 0.40, 0.66), (-1.24, 1.30, 0.42, 0.30), (1.255, 1.02, 0.44, 0.66)):
        g.add(prism(rrect(w_, h_, 0.012), 0.0030, b=0.001), x_, v_, 0.0010, mat='grip2')
        g.line(rrect(w_ + 0.010, h_ + 0.010, 0.014), x_, v_, 0.003, mat='gap')
    lamps(b)
    mirrors(b)
    # 끄는 고리 둘, 앞쪽의 굴림대 집
    L = On(b, LOWER)
    for s in (1, -1):
        x, y = s * 0.500, slope_v(0.735)
        L.add(prism(rrect(0.150, 0.150, 0.016), 0.020, b=0.004), x, y, 0.010)
        L.bolts([(x + i * 0.052, y + j * 0.052) for i in (1, -1) for j in (1, -1)], 0.0125, 0.0290)
        a = np.linspace(-math.pi / 2, math.pi / 2, 13)
        lug = [(0.0, 0.062), (0.0, -0.062)] + [(0.085 + 0.056 * math.cos(q), 0.056 * math.sin(q) - 0.006) for q in a]
        p = prism(lug, 0.040, [disc2(0.024, 18, 0.088, -0.006)], b=0.006, seg=1)
        p.co = p.co[:, [2, 1, 0]]
        L.add(solid(p), x, y, 0.012)
        # 굴림대 집: 누운 통, 바깥쪽 볼트 테, 앞판으로 이어지는 쐐기
        c = (0, SPROCKET[1], SPROCKET[0])
        q = lathe([(0.0, 0.640), (0.120, 0.640), (0.185, 0.655), (0.212, 0.690), (0.216, 0.720), (0.216, 0.985), (0.0, 0.985)], 44, 'x', smooth=50).at(*c)
        fl = lathe([(0.150, 0.955), (0.246, 0.955), (0.250, 0.960), (0.250, 0.992), (0.246, 0.997), (0.232, 0.997), (0.228, 1.030), (0.170, 1.034), (0.150, 1.034)], 44, 'x', smooth=34).at(*c)
        if s > 0:
            b.both(q, 'skin')
            b.both(fl, 'low')
            for v in around(16, 0.238, 'x', 5, (0.996, c[1], c[2])):
                b.both(hexbolt(0.0105, 0.009).rot('y', 90).at(*v), 'low', share='driveb')
            # 쐐기 모양의 이음판
            z = lambda y: Z_LOW + (y - BELLY) / math.tan(LOWA)
            ring_ = [(c[1] + 0.214 * math.sin(t), c[2] + 0.214 * math.cos(t)) for t in np.linspace(math.radians(-62), math.radians(58), 12)]
            b.both(prism([(BELLY + 0.004, z(BELLY) - 0.01)] + ring_ + [(1.02, z(1.02) - 0.02)], 0.030, b=0.003, axis='x').at(0.680, 0, 0), 'skin')
            b.both(bead([(0.66, c[1] + 0.216 * math.sin(t), c[2] + 0.216 * math.cos(t)) for t in np.linspace(math.radians(-55), math.radians(50), 12)], 0.007, up=(-1, 0, 0)), 'weld', tag='bead')
    # 흙받이: 비스듬한 판, 볼트 띠, 앞으로 휜 고무
    x0, x1 = 0.985, 1.630
    A, B_ = np.array([1.245, 3.318]), np.array([1.015, 3.110])                   # (y, z)
    d = (B_ - A) / np.linalg.norm(B_ - A)
    F = Face(((x0 + x1) / 2, *A), (1, 0, 0), (0, *(-d)))
    M = On(b, F, both=True)
    L_, W = np.linalg.norm(B_ - A), x1 - x0
    M.add(slab([(-W / 2, -L_), (W / 2, -L_), (W / 2, 0.012), (-W / 2, 0.012)], 0.007, b=0.002), 0, 0, 0.014, mat='skin')
    M.domes([(-W / 2 + 0.065 + i * (W - 0.13) / 3, -0.030) for i in range(4)], 0.0115)
    M.add(slab([(-W / 2, -0.024), (W / 2, -0.024), (W / 2, 0.024), (-W / 2, 0.024)], 0.008, b=0.002).rot('x', 14), 0, -L_ + 0.010, 0.022, mat='skin')
    for i in range(5):
        M.add(lathe([(0.0135, 0.0), (0.013, 0.0016), (0.0112, 0.0020), (0.0100, 0.0055), (0.0065, 0.0082), (0, 0.0088)], 12, smooth=60).rot('x', 14), -W / 2 + 0.055 + i * (W - 0.11) / 4, -L_ + 0.010, 0.022, share='mudb')
    flap = [(1.030, 3.128), (0.985, 3.100), (0.930, 3.112), (0.880, 3.146), (0.835, 3.194), (0.812, 3.238)]
    prof = spline([(0, y, z) for y, z in flap], 0.025)
    n = np.gradient(prof, axis=0)
    n = unit(np.stack([n[:, 0], n[:, 2], -n[:, 1]], 1)) * 0.0055
    xs = np.linspace(x0 + 0.004, x1 - 0.004, 9)
    wave = lambda x, t: 0.004 * math.sin(x * 9.0 + 1.0) * t
    for_ = lambda s: np.array([[(x, p[1] + s * m[1], p[2] + s * m[2] + wave(x, i / (len(prof) - 1))) for x in xs] for i, (p, m) in enumerate(zip(prof, n))])
    b.both(shell(for_(1), for_(-1), 50), 'skirt')
    # 흙받이 안쪽의 막음판
    b.both(prism([(1.23, 3.300), (1.02, 3.105), (1.02, 3.020), (1.165, 3.020), (1.165, 3.17)], 0.008, b=0.002, axis='x').at(x0 + 0.006, 0, 0), 'skin')


LAMPHOLE = [(1.116, 1.478), (1.570, 1.478), (1.570, 1.342), (1.485, 1.262), (1.205, 1.262), (1.116, 1.300)]


def lamps(b):
    """코 양쪽의 등 상자: 앞이 트인 상자 속에 등들."""
    z0 = Z_NOSE - (1.512 - Y_NOSE) / math.tan(SLOPE)
    x0, x1 = 1.062, HX + 0.004
    zl = lambda y: Z_LOW + (y - BELLY) / math.tan(LOWA) + 0.006
    prof = [(1.512, z0 - 0.05), (1.512, 3.387), (1.375, 3.387), (1.238, zl(1.238)), (1.238, 3.02), (1.35, z0 - 0.05)]
    shape = prism(prof, x1 - x0, b=0.004, axis='x').at((x0 + x1) / 2, 0, 0)
    # 안쪽 벽은 아래로 갈수록 가운데로 벌어짐
    k = shape.co[:, 0] < (x0 + x1) / 2
    shape.co[k, 0] -= np.clip(1.512 - shape.co[k, 1], 0, 0.13) * 0.42
    hole = LAMPHOLE
    cut = prism(hole, 0.60, b=0, axis='z').at(0, 0, 3.180 + 0.30)
    b.both(bevel(boolean(shape, cut), 0.0025, angle=40), 'skin')
    # 속: 어두운 안벽
    q = prism([(x, y) for x, y in hole], 0.006, axis='z').at(0, 0, 3.184)
    b.both(q, 'lampin', tag='one')
    for x in (1.255, 1.415):
        b.both(box(0.010, 0.215, 0.012, 0.002).at(x, 1.370, 3.200), 'lampin')
    for sx in (1, -1):
        m = lambda p: p if sx > 0 else p.mirror()
        add = lambda p, mat='fit', bone='hull', share=None: b.add(m(p), mat, bone, share)
        cx, cy, cz = 1.307, 1.374, 3.275
        # 큰 등: 몸통, 테, 나사 넷, 유리
        add(lathe([(0, -0.09), (0.040, -0.085), (0.056, -0.055), (0.058, 0.0), (0.066, 0.002), (0.068, 0.006), (0.068, 0.016), (0.064, 0.020), (0.050, 0.021), (0.047, 0.018)], 40, smooth=38).at(cx, cy, cz))
        add(lathe([(0.047, 0.013), (0.036, 0.0175), (0.018, 0.0205), (0, 0.0212)], 32, smooth=70).at(cx, cy, cz), 'headlamp')
        for v in around(4, 0.0675, 'z', 45, (cx, cy, cz + 0.010)):
            add(cyl(0.0085, 0.018, 'z', 0.002, 10).at(*v), share='lampear')
        # 곁의 물방울 받침과 네모난 작은 등
        pear = [(cx - 0.046, cy + 0.050)] + [(cx - 0.137 + 0.030 * math.cos(t), cy + 0.030 * math.sin(t)) for t in np.linspace(math.pi / 2, 3 * math.pi / 2, 9)] + [(cx - 0.046, cy - 0.050)]
        add(prism(pear, 0.012, b=0.003).at(0, 0, cz - 0.002))
        add(prism(rrect(0.030, 0.024, 0.006), 0.010, b=0.002).at(cx - 0.133, cy, cz + 0.006))
        add(prism(rrect(0.021, 0.015, 0.003), 0.004, b=0.001).at(cx - 0.133, cy, cz + 0.0105), 'lampred')
        # 주황 등
        ax, ay, az = 1.512, 1.432, 3.300
        add(lathe([(0, -0.05), (0.036, -0.045), (0.041, 0.0), (0.043, 0.004), (0.043, 0.012), (0.038, 0.014)], 28, smooth=40).at(ax, ay, az))
        add(ball(0.037, 28, 6, 'z', 0, 90).scale(1, 1, 0.42).at(ax, ay, az + 0.010), 'amber')
        add(box(0.080, 0.004, 0.006, 0.001).at(ax, ay - 0.008, az + 0.022), 'lampin')
        add(box(0.060, 0.062, 0.050, 0.004).at(1.548, 1.350, 3.230))
        # 작은 등: 오른쪽은 둥근 것, 왼쪽은 갓을 쓴 것
        sxc, sy = 1.432, 1.345
        add(lathe([(0, -0.05), (0.034, -0.045), (0.040, 0.0), (0.040, 0.010), (0.034, 0.014), (0.030, 0.011), (0.020, 0.012), (0.018, 0.020), (0, 0.021)], 28, smooth=36).at(sxc, sy, 3.262), 'lampin' if sx < 0 else 'fit')
        if sx > 0:
            hood = prism([(0, 0.0), (0.055, 0.0), (0.060, 0.006), (0.055, 0.012), (0, 0.012)], 0.082, b=0.002, axis='x')          # (y, z) -> 앞으로 나온 갓
            hood.co = hood.co[:, [0, 2, 1]]
            add(solid(hood).at(sxc, sy + 0.004, 3.262))
        # 상자의 옆에 달린 주황 표지등
        F = Face((HX, 0, 0), (0, 0, -1), (0, 1, 0))
        x, y = sd(211.5, 731.5)
        t = -18.0 * 0
        for p, mt in ((prism(rrect(0.162, 0.056, 0.006), 0.012, b=0.002).at(0, 0, 0.006), 'fit'), (prism(rrect(0.100, 0.036, 0.005), 0.016, b=0.005, seg=1).at(0, 0, 0.012), 'amber'), (hexbolt(0.006, 0.004).at(0.066, 0, 0.011), 'fit'), (hexbolt(0.006, 0.004).at(-0.066, 0, 0.011), 'fit')):
            add(F.put(p, x, y, 0, t), mt)
    # 오른쪽 등 상자 위에 젖혀 둔 덮개
    c = box(0.292, 0.250, 0.016, 0.004).at(-1.240, 1.645, 3.352)
    b.add(c, 'fit')
    gus = prism([(1.516, 3.352), (1.770, 3.352), (1.770, 3.180), (1.690, 3.150), (1.516, 3.060)], 0.012, b=0.003, axis='x')
    for x in (-1.103, -1.378):
        b.add(gus.copy().at(x, 0, 0), 'fit')
    b.add(prism([(-1.384, 3.180), (-1.097, 3.180), (-1.097, 3.352), (-1.384, 3.352)], 0.012, b=0.003).rot('x', 90).at(0, 1.765, 0), 'fit')
    b.add(box(0.275, 0.21, 0.010, 0.002).rot('x', 12).at(-1.240, 1.665, 3.170), 'fit')
    for x in (-1.160, -1.320):
        b.add(cyl(0.010, 0.060, 'x', 0.002, 12).at(x, 1.520, 3.366), 'fit')
        b.add(box(0.055, 0.030, 0.006, 0.0015).at(x, 1.527, 3.362), 'fit')


def mirrors(b):
    """코 양쪽의 거울: 굽은 쇠막대와 둥근 네모 거울. 거울 면은 뒤를 봄."""
    p = [(HX + 0.012, 1.385, 3.180), (HX + 0.060, 1.385, 3.180), (HX + 0.060, 1.730, 3.165), (HX + 0.135, 1.745, 3.120)]
    b.both(tube(p, 0.0095, 12, bend=0.045), 'fit', tag='rod')
    b.both(cyl(0.0125, 0.060, 'y', 0.002, 14).at(HX + 0.060, 1.445, 3.178), 'fit')
    b.both(cyl(0.022, 0.016, 'x', 0.003, 16).at(HX + 0.010, 1.385, 3.180), 'fit')
    b.both(box(0.020, 0.090, 0.045, 0.003).at(HX + 0.008, 1.405, 3.180), 'fit')
    F = Face((HX + 0.150, 1.742, 3.100), unit((1, 0, 0.16)), (0, 1, 0))                             # 앞을 보는 등판
    k = 6
    rings = [[(x, y, z) for x, y in rrect(w, h, r, k)] for w, h, r, z in ((0.146, 0.182, 0.024, -0.012), (0.152, 0.188, 0.026, -0.006), (0.150, 0.186, 0.025, 0.004), (0.060, 0.078, 0.018, 0.026), (0.050, 0.066, 0.014, 0.028))]
    b.both(F.put(loft(rings, smooth=40)), 'fit')
    b.both(F.put(prism(rrect(0.136, 0.172, 0.020, k), 0.003, b=0.001), 0, 0, -0.0125), 'mirror')
    b.both(F.put(cyl(0.013, 0.024, 'z', 0.003, 14), 0.0, 0, 0.030), 'fit')


# ================================================================ 옆
def sides(b):
    s = On(b, SIDE, both=True)
    s.set(lifting(), *sd(453.5, 638))
    s.set(lifting(up=0.166), *sd(1543, 609))                            # (뒤의 것은 그 위로 도는 짐칸에 닿지 않게 조금 낮음)
    # 치마 위의 볼트 띠: 치마처럼 두 장, 위아래 가장자리가 도드라지고 볼트가 줄지어 박힘
    for a, c, at in ((324, 1007.0, (336.5, 467, 598, 734, 864, 994)), (1008.0, 1684.5, (1021, 1150, 1282, 1411.7, 1542, 1672))):
        x0, x1 = sd(a, 0)[0], sd(c, 0)[0]
        s.add(prism(rrect(x1 - x0, 0.0680, 0.003), 0.012, b=0.002), (x0 + x1) / 2, 1.2135, 0.0058, mat='skin')
        for y, h in ((1.2410, 0.0130), (1.1855, 0.0120)):
            s.add(prism(rrect(x1 - x0, h, 0.003), 0.0110, b=0.0035, seg=1), (x0 + x1) / 2, y, 0.0110, mat='skin')
        s.domes([(sd(q, 0)[0], 1.2135) for q in at], 0.0125, 0.0080, up=0.0114)
    # 고무 치마 두 장: 위는 말려 있고 아래로 조금 벌어짐
    for a, c in ((334.5, 1007), (1009, 1672)):
        u0, u1 = sd(a, 0)[0], sd(c, 0)[0]
        m = max(4, int((u1 - u0) / 0.16))
        P = [(1.184, 0.002), (1.1825, 0.011), (1.177, 0.020), (1.167, 0.0275), (1.153, 0.0335), (1.134, 0.0375), (1.108, 0.0395), (1.060, 0.0405), (0.980, 0.0420), (0.900, 0.0445), (0.888, 0.0445)]
        Q = [(1.184, 0.000), (1.174, 0.003), (1.164, 0.008), (1.153, 0.0145), (1.140, 0.0195), (1.124, 0.0235), (1.104, 0.0255), (1.060, 0.0265), (0.980, 0.0280), (0.900, 0.0305), (0.888, 0.0315)]
        us = np.linspace(u0, u1, m + 1)
        wave = lambda u, t: 0.0035 * math.sin(u * 4.3 + 0.7) * t + 0.002 * math.sin(u * 11.0) * t
        G = lambda K, e: np.array([[SIDE.pt(u, y, h + wave(u, (i / (len(K) - 1.0)) ** 2)) for u in us] for i, (y, h) in enumerate(K)])
        b.both(shell(G(P, 0), G(Q, 0), 50), 'skirt')
    # 앞뒤의 끝 판
    q = lambda pts: [sd(x, y) for x, y in pts]
    arc = lambda cx, cy, r, a0, a1, n: [(cx + r * math.cos(math.radians(a)), cy + r * math.sin(math.radians(a))) for a in np.linspace(a0, a1, n)]
    half = lambda cx, cy, r: [sd(*p) for p in arc(cx, cy, r, 180, 360, 13)]
    s.add(prism(q([(207, 794), (222, 781), (240, 771), (258, 764.5), (276, 761), (321, 760), (321, 783), (334, 783), (334, 856), (266, 856)]), 0.016, [half(292.5, 847, 21)], b=0.003), 0, 0, 0.012, mat='skin')
    s.add(prism(q([(1691, 760), (1745, 760.5), (1765, 770), (1781, 786), (1795, 803), (1811, 843), (1672, 843), (1672, 780), (1691, 780)]), 0.016, [half(1741.5, 833, 22)], b=0.003), 0, 0, 0.012, mat='skin')
    e = On(b, Face((HX + 0.020, 0, 0), (0, 0, -1), (0, 1, 0)), both=True)
    e.domes([sd(x, y) for x, y in ((226, 796), (262, 776), (308, 769), (310, 0) if 0 else (303, 792))][:3], 0.0125)
    e.domes([sd(x, y) for x, y in ((1699, 766.5), (1744, 773), (1777.5, 795), (1796, 833.5))], 0.0125)
    for x_ in (326.5, 1682.5):
        e.add(prism(rrect(0.072, 0.290, 0.006), 0.012, b=0.003), *sd(x_, 819), 0.004, mat='skin')
        e.b, e2 = e.b, On(b, Face((HX + 0.029, 0, 0), (0, 0, -1), (0, 1, 0)), both=True)
        e2.domes([sd(x_, y) for y in (793, 815, 837)], 0.0120)
    # 끝 판 안쪽: 궤도를 덮는 앞뒤의 둥근 판
    for pts in ([(1.165, 3.17), (1.165, 2.70), (1.155, 2.70), (1.155, 3.165)], ):
        b.both(prism([(y, z) for y, z in pts], 0.55, b=0.001, axis='x').at(1.315, 0, 0), 'under', tag='one')
    # 옆면의 작은 것들
    for px, py in ((627, 658), (627, 735.5)):                                  # 걸쇠 상자
        x, y = sd(px, py)
        s.add(box(0.100, 0.086, 0.030, 0.004), x, y, 0.014)
        s.bolts([(x + i * 0.038, y + j * 0.032) for i in (1, -1) for j in (1, -1)], 0.0052, 0.034)
        s.add(box(0.092, 0.034, 0.010, 0.002), x + 0.092, y, 0.005)
        s.add(cyl(0.010, 0.050, 'y', 0.002, 14), x + 0.056, y, 0.012)
        s.add(cyl(0.007, 0.018, b=0.001, n=12), x + 0.118, y, 0.012)
        s.add(box(0.026, 0.044, 0.016, 0.003), x + 0.082, y, 0.012)
    x, y = sd(776, 690)
    s.add(prism(rrect(0.070, 0.150, 0.010), 0.014, b=0.003), x, y, 0.006)
    s.add(prism(rrect(0.044, 0.118, 0.008), 0.016, b=0.004, seg=1), x, y, 0.016)
    for px, py, t, l in ((394.5, 749.5, 0, 0.130), (1624.5, 748.5, 0, 0.122), (1629.5, 690.5, 90, 0.115)):           # 홈이 있는 긴 손잡이
        x, y = sd(px, py)
        s.add(prism(rrect(l, 0.038, 0.004), 0.012, [rrect(l * 0.66, 0.017, 0.003)], b=0.002), x, y, 0.005, t)
        s.add(box(l * 0.7, 0.018, 0.003, 0), x, y, 0.001, t, mat='dark')
        s.set([(cyl(0.006, l * 0.62, 'x', 0.001, 10), None)], x, y, 0.013, t)
    x, y = sd(1214.5, 734)
    s.add(prism(rrect(0.205, 0.034, 0.004), 0.013, b=0.003), x, y, 0.006)
    s.add(cyl(0.010, 0.030, 'x', 0.002, 12), x, y, 0.014)
    s.bolts([(x - 0.082, y), (x + 0.082, y)], 0.0062, 0.018, washer=False)
    # 공구를 묶는 자리: 덧판 둘, 고리, 토막들
    x, y = sd(1411, 677.5)
    s.plate(0.372, 0.180, x, y, 0.008, 0.014, bolts=None, gap=0)
    s.domes([(x - 0.152, y + 0.066), (x + 0.152, y + 0.066)], 0.0110, up=0.0073)
    s.set(latch(0.050, 0.105), x, y - 0.045, 0.007)
    for sg in (1, -1):
        s.set([(tube([(0, 0.032, 0.006), (sg * 0.020, 0.032, 0.012), (sg * 0.050, 0.020, 0.014), (sg * 0.058, 0, 0.014), (sg * 0.050, -0.020, 0.014), (sg * 0.020, -0.032, 0.012), (0, -0.032, 0.006)], 0.0058, 8, step=0.012), None), (box(0.030, 0.086, 0.012, 0.002).at(0, 0, 0.005), None)], x + sg * 0.200, y)
    for px, py in ((1369, 641), (1452.5, 641), (1369, 717.5), (1452.5, 717.5)):
        s.set(tab(0.082, 0.032, 2, 0.014, 0.0058), *sd(px, py), share='tabS')
    x, y = sd(1493.5, 722.5)
    s.plate(0.312, 0.146, x, y, 0.008, 0.010, bolts=None, gap=0)
    s.set(latch(0.036, 0.085), x - 0.005, y - 0.055, 0.002)
    s.add(prism(rrect(0.064, 0.026, 0.004), 0.010, [rrect(0.044, 0.012, 0.003)], b=0.002), x - 0.10, y - 0.062, 0.010)
    s.add(box(0.110, 0.056, 0.012, 0.002), x + 0.210, y + 0.004, 0.006)
    s.add(prism(rrect(0.028, 0.142, 0.004), 0.018, b=0.003), x + 0.278, y + 0.002, 0.008)
    s.bolts([(x + 0.19, y + 0.018), (x + 0.19, y - 0.012), (x + 0.236, y + 0.018), (x + 0.236, y - 0.012)], 0.0050, 0.014, washer=False)
    # 뒤쪽 모퉁이의 공구 판과 줄걸이 쇠
    q = [sd(x_, y_) for x_, y_ in ((1707.5, 676.5), (1746, 676.5), (1753, 731), (1723, 731))]
    s.add(prism(q, 0.010, b=0.003), 0, 0, 0.005)
    s.bolts([sd(x_, y_) for x_, y_ in ((1713.5, 683), (1722, 701), (1727, 723.5))], 0.0095, 0.0165)
    s.add(box(0.062, 0.050, 0.030, 0.004), *sd(1757, 685.5), 0.014)
    s.set([(hexbolt(0.009, 0.008), None)], *sd(1757, 685.5), 0.029)
    for a, c in (((1723, 723.5), (1711.5, 737)), ((1749, 731), (1753, 740))):
        p0, p1 = SIDE.pt(*sd(*a), 0.024), SIDE.pt(*sd(*c), 0.060)
        b.both(tube([p0, (p0 + p1) / 2 + [0.012, 0, 0], p1], 0.0085, 10), 'fit')
        b.both(cyl(0.019, 0.016, 'x', 0.003, 16).at(*p1), 'fit')
        b.both(cyl(0.014, 0.020, 'x', 0.002, 14).at(*p0), 'fit')
    # 오른쪽 위에만 있는 긴 덮개 띠
    r = On(b, Face((-HX, 0, 0), (0, 0, 1), (0, 1, 0)), mat='skin')
    za, zb = (1225 - 1036) / PX, (1497 - 1036) / PX
    r.add(prism(rrect(zb - za, 0.150, 0.004), 0.016, b=0.004), (za + zb) / 2, (1058 - 615) / PX, 0.008)
    r.bolts([(z, y) for z in (za + 0.025, zb - 0.025) for y in (1.812, 1.872)], 0.0085, 0.023)
    # 앞 모퉁이: 전선이 지나는 관
    s2 = On(b, GLACIS, both=True)
    s2.add(cable([(HX - 0.135, 0.38, 0.03), (HX - 0.11, 0.55, 0.055), (HX - 0.10, 0.75, 0.045), (HX - 0.105, 0.98, 0.05), (HX - 0.12, 1.16, 0.03)], 0.0080, 8), mat='cable')


# ================================================================ 배
def belly(b):
    u = On(b, UNDER, mat='low')
    for s in (1, -1):
        m = lambda y: 572.0 + (y - 572.0) * -s                                 # (그림의 위쪽 것 = 왼쪽)
        P = lambda x, y: (lambda q: (q[0] * s, q[1]))(bt(x, y))
        x, z = P(418, 455)
        u.plate(0.385, 0.690, x, z, 0.007, 0.030, bolts=(3, 4), br=0.011)
        x, z = P(922, 429)
        u.plate(0.330, 0.280, x, z, 0.007, 0.020, bolts=(3, 2), br=0.011)
        x, z = P(1720, 401)
        u.plate(0.540, 0.490, x, z, 0.007, 0.012, bolts=(3, 3), br=0.011)
        for px in (451, 677, 1355):
            x, z = P(px, 360)
            u.plate(0.185, 0.195, x, z, 0.012, 0.020, bolts=(2, 2), br=0.012)
            u.add(lathe([(0.052, 0.0), (0.050, 0.020), (0.042, 0.028), (0, 0.030)], 28, smooth=40), x, z, 0.010)
        for px in (565, 1150, 1583):
            x, z = P(px, 427)
            u.add(lathe([(0.068, 0), (0.067, 0.010), (0.062, 0.014), (0.036, 0.014), (0.034, 0.004), (0, 0.004)], 30, smooth=35), x, z)
            u.bolts([(x + a, z + c) for a, c in ringbolts(6, 0.050, 15)], 0.0060, 0.017, washer=False)
        for px in (686, 1149):
            x, z = P(px, 477)
            u.add(box(0.135, 0.042, 0.050, 0.006), x, z, 0.022)
        x, z = P(1258, 497)
        u.add(box(0.060, 0.240, 0.040, 0.005), x, z, 0.018)
        x, z = P(1677, 493)
        u.add(box(0.095, 0.800, 0.050, 0.006), x, z, 0.022)
        # 옆에서 배로 감아 내려온 갈비 셋
        for px in (743, 1198, 1424):
            z = bt(px, 0)[1]
            rib = [(0.350, BELLY - 0.004), (0.350, BELLY - 0.030), (0.560, BELLY - 0.050), (LX + 0.030, BELLY - 0.050), (LX + 0.034, BELLY + 0.10), (LX - 0.02, BELLY + 0.10), (LX - 0.02, BELLY - 0.004)]
            p = prism(rib, 0.172, b=0.006, seg=1).at(0, 0, z)
            b.add(p if s > 0 else p.mirror(), 'low')
        # 바퀴 팔의 받침(볼트 두 줄)
    for i in range(6):
        z = WHEEL_Z[i] + ARM
        bt_ = On(b, UNDER, both=True, mat='low')
        bt_.add(prism(rrect(0.250, 0.285, 0.020), 0.020, b=0.004), LX - 0.125, z, 0.008)
        for s in (1, -1):
            bt_.bolts([(LX - 0.225 + 0.052 * j, z + s * 0.112) for j in range(4)], 0.0135, 0.027)
        b.both(cyl(0.084, 0.290, 'x', 0.012, 28).at(LX - 0.135, BELLY + 0.012, z), 'low')
        b.both(cyl(0.070, 0.020, 'x', 0.004, 24).at(LX - 0.285, BELLY + 0.012, z), 'low')
        for v in around(6, 0.052, 'x', 10, (LX - 0.296, BELLY + 0.012, z)):
            b.both(hexbolt(0.0085, 0.008, False).rot('y', -90).at(*v), 'low', share='capb')
    u.line([(-LX + 0.02, 2.44), (LX - 0.02, 2.44)], w=0.006, closed=False)


def build(b):
    plates(b)
    front(b)
    sides(b)
    belly(b)
