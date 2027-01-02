"""궤도를 굴리는 것들: 겹바퀴 여섯 쌍, 바퀴 팔과 완충기, 앞의 톱니바퀴, 뒤의 유동륜과 당김 장치, 위의 받침 바퀴 셋."""
from hold import *
from form import *

HALF = 0.197                                                          # 바퀴의 바깥 면(TX에서)
GAP = 0.046                                                           # 겹바퀴 사이의 반
WPAINT = ['wheel_g', 'wheel_b', 'wheel_b', 'wheel_g', 'wheel_b', 'wheel_b']


def wheel():
    """바퀴 하나: [(조각, 재질)], 축은 x, 가운데가 원점, 바깥이 +x. 'paint'는 놓을 때 색을 고름."""
    R = WHEEL_R
    ps = []
    # 바깥 원판(x가 바깥): 밝은 테 -> 비스듬한 안벽 -> 리벳이 박힌 고리 -> 도넛처럼 볼록한 둥근 살 -> 볼트 여덟의 가운데 판
    H = HALF
    prof = [(R - 0.036, H - 0.140), (R - 0.036, H - 0.0040), (R - 0.0375, H - 0.0012), (R - 0.0410, H), (R - 0.0460, H - 0.0002), (R - 0.0495, H - 0.0022), (R - 0.0515, H - 0.0070), (R - 0.0530, H - 0.0180), (R - 0.0550, H - 0.0370), (R - 0.0580, H - 0.0445), (R - 0.0640, H - 0.0480),
            (0.2300, H - 0.0485), (0.2150, H - 0.0483), (0.2090, H - 0.0470), (0.2040, H - 0.0435), (0.1985, H - 0.0370), (0.1920, H - 0.0292), (0.1845, H - 0.0222), (0.1760, H - 0.0176), (0.1665, H - 0.0160), (0.1570, H - 0.0176), (0.1485, H - 0.0226), (0.1412, H - 0.0305),
            (0.1350, H - 0.0405), (0.1295, H - 0.0500), (0.1235, H - 0.0562), (0.1165, H - 0.0588), (0.1080, H - 0.0592), (0.066, H - 0.0592)]
    back = [(0.066, H - 0.1160), (0.135, H - 0.1000), (0.160, H - 0.0600), (0.182, H - 0.0620), (0.205, H - 0.0700), (R - 0.0640, H - 0.0700), (R - 0.0560, H - 0.0900), (R - 0.0540, H - 0.140)]
    ps.append((lathe(prof + back, 80, 'x', close=True, smooth=34), 'paint'))
    # 축받이: 작은 볼트 여덟을 두른 턱 위에 넓은 둥근 뚜껑, 꼭대기에 고리 자국
    cap = [(0.0760, H - 0.0600), (0.0760, H - 0.0560), (0.0735, H - 0.0540), (0.0725, H - 0.0520), (0.0722, H - 0.0375), (0.0700, H - 0.0352), (0.0530, H - 0.0348), (0.0505, H - 0.0325), (0.0498, H - 0.0190), (0.0480, H - 0.0105), (0.0435, H - 0.0045),
           (0.0360, H - 0.0010), (0.0250, H + 0.0006), (0.0160, H + 0.0008), (0.0148, H - 0.0008), (0.0125, H - 0.0008), (0.0112, H + 0.0010), (0.0060, H + 0.0012), (0.0050, H - 0.0010), (0, H - 0.0010)]
    ps.append((lathe(cap, 48, 'x', smooth=36), 'paint'))
    ps.append((join([hexbolt(0.0062, 0.0056, False).rot('y', 90).at(*v) for v in around(8, 0.0612, 'x', 22.5, (H - 0.0352, 0, 0))]), 'paint'))
    # 볼트 여덟과 둘레의 리벳 열둘(하나가 꼭대기에)
    nut = lathe([(0.0172, 0.0), (0.0170, 0.0022), (0.0140, 0.0032), (0.0128, 0.0100), (0.0100, 0.0142), (0.0050, 0.0160), (0, 0.0162)], 14, smooth=60)
    ps.append((join([nut.copy().rot('y', 90).at(*v) for v in around(8, 0.0945, 'x', 0, (H - 0.0594, 0, 0))]), 'paint'))
    ps.append((join([lathe([(0.0158, 0.0), (0.0156, 0.0018), (0.0128, 0.0026), (0.0118, 0.0070), (0.0080, 0.0104), (0, 0.0114)], 12, smooth=60).rot('y', 90).at(*v) for v in around(12, 0.2262, 'x', 0, (H - 0.0487, 0, 0))]), 'paint'))
    # 안쪽 원판
    inn = [(R - 0.036, -HALF), (R - 0.036, -HALF + 0.140), (R - 0.050, -HALF + 0.140), (R - 0.052, -HALF + 0.060), (0.200, -HALF + 0.075), (0.085, -HALF + 0.070), (0.085, -HALF + 0.020), (0.120, -HALF + 0.024), (0.190, -HALF + 0.034), (R - 0.060, -HALF + 0.030), (R - 0.050, -HALF + 0.004), (R - 0.044, -HALF)]
    ps.append((lathe(inn, 56, 'x', close=True, smooth=34), 'paint'))
    ps.append((cyl(0.086, 2 * HALF - 0.160, 'x', 0.003, 32).at(-0.030, 0, 0), 'low'))
    # 고무
    for a, c in ((GAP, HALF - 0.003), (-HALF + 0.003, -GAP)):
        t = [(R - 0.0365, a), (R - 0.010, a), (R - 0.003, a + 0.004), (R, a + 0.012), (R, c - 0.012), (R - 0.003, c - 0.004), (R - 0.010, c), (R - 0.028, c + 0.001), (R - 0.0365, c - 0.002)]
        ps.append((lathe(t, 72, 'x', close=True, smooth=38), 'tyre'))
    return ps


def sprocket():
    """톱니바퀴: 두 겹의 톱니 고리(신장 모양 구멍 여섯, 볼트 두 바퀴)와 축통. 이가 마디의 이음쇠 사이로 들어감."""
    n = TEETH
    r0, tip = 0.2445, 0.3190                                           # 골과 이끝. 이는 두 핀 통 사이(5.5 cm)의 창으로 드나듦
    pts = []
    for i in range(n):
        a = 2 * math.pi * i / n
        w = math.pi / n
        half = [(1.0, r0), (0.62, r0 + 0.001), (0.46, r0 + 0.010), (0.34, r0 + 0.026), (0.25, tip - 0.016), (0.15, tip - 0.003)]
        for da, r in [(-u * w, r) for u, r in half] + [(u * w, r) for u, r in half[::-1]][:-1]:
            pts.append((r * math.cos(a + da), r * math.sin(a + da)))
    holes = []
    for i in range(6):                                                 # 신장 모양의 구멍
        a = np.linspace(math.radians(60 * i - 17), math.radians(60 * i + 17), 9)
        ro, ri = 0.206, 0.168
        c = lambda q, r, sg: [(r * math.cos(q) + 0.019 * math.cos(q + sg * t), r * math.sin(q) + 0.019 * math.sin(q + sg * t)) for t in (math.pi / 4, math.pi / 2, 3 * math.pi / 4)]
        rm = (ro + ri) / 2
        holes.append([(ro * math.cos(q), ro * math.sin(q)) for q in a] + c(a[-1], rm, 1) + [(ri * math.cos(q), ri * math.sin(q)) for q in a[::-1]] + c(a[0], rm, -1)[::-1])
    ps = []
    for s in (1, -1):
        ps.append((prism(pts, 0.026, holes, b=0.004, axis='x').at(s * 0.1525, 0, 0), 'tooth'))
    hub = [(0.0, HALF + 0.018), (0.055, HALF + 0.018), (0.062, HALF + 0.013), (0.066, HALF + 0.004), (0.112, HALF + 0.001), (0.117, HALF - 0.004), (0.119, HALF - 0.012), (0.150, HALF - 0.012), (0.154, HALF - 0.016), (0.154, -HALF + 0.018), (0.0, -HALF + 0.018)]
    ps.append((lathe(hub, 56, 'x', smooth=34), 'fit'))
    ps.append((join([hexbolt(0.0100, 0.010).rot('y', 90).at(*v) for v in around(12, 0.1355, 'x', 0, (HALF - 0.013, 0, 0))]), 'fit'))
    ps.append((join([hexbolt(0.0090, 0.009).rot('y', 90).at(*v) for v in around(10, 0.0890, 'x', 12, (HALF + 0.0020, 0, 0))]), 'fit'))
    ps.append((hexbolt(0.0135, 0.010).rot('y', 90).at(HALF + 0.0175, 0, 0), 'fit'))
    return ps


def egg(a, r0, w0, r1, w1, k=7):
    """바깥으로 넓어지는 둥근 창(2차원): 반지름 w0의 원(가운데 r0)과 w1의 원(r1)을 감싼 둘레를 a만큼 돌린 것."""
    t = math.asin((w1 - w0) / (r1 - r0))
    q = [(r1 + w1 * math.cos(u), w1 * math.sin(u)) for u in np.linspace(-math.pi / 2 - t, math.pi / 2 + t, k + 3)] + [(r0 + w0 * math.cos(u), w0 * math.sin(u)) for u in np.linspace(math.pi / 2 + t, 3 * math.pi / 2 - t, k)]
    return [(x * math.cos(a) - y * math.sin(a), x * math.sin(a) + y * math.cos(a)) for x, y in q]


def idler():
    """유동륜: 둥근 창 열둘이 뚫리고 창 사이마다 갈비가 선 두 겹 바퀴와, 볼트를 두른 두툼한 축통."""
    R, H, n = IDLER_R, HALF, 12
    turn = [2 * math.pi * (i + 0.5) / n for i in range(n)]
    ps = []
    # 테: 바깥 입술, 안으로 비스듬한 벽, 판이 물리는 턱, 궤도가 닿는 겉
    rim = [(R, H - 0.004), (R - 0.004, H), (R - 0.016, H), (R - 0.020, H - 0.004), (R - 0.025, H - 0.022), (R - 0.034, H - 0.034), (R - 0.050, H - 0.038), (R - 0.050, H - 0.054), (R - 0.034, H - 0.058), (R - 0.022, H - 0.084), (R - 0.022, GAP), (R - 0.003, GAP), (R, GAP + 0.003)]
    web = prism(disc2(R - 0.046, 72), 0.0135, [egg(a, 0.1665, 0.0215, 0.2025, 0.0335) for a in turn], b=0.0035, seg=1, axis='x').at(H - 0.0460, 0, 0)
    for s in (1, -1):
        ps.append((lathe(rim if s > 0 else [(r, -x) for r, x in rim][::-1], 72 if s > 0 else 60, 'x', close=True, smooth=34), 'fit'))
        ps.append((web.copy() if s > 0 else web.copy().mirror(), 'fit'))
    ps.append((lathe([(R - 0.024, GAP + 0.002), (R - 0.018, GAP + 0.002), (R - 0.018, -GAP - 0.002), (R - 0.024, -GAP - 0.002)], 48, 'x', close=True), 'fit'))
    # 갈비: 축통에서 테까지, 가운데가 조금 낮고 두 끝이 판에 부드럽게 붙음
    ribs = []
    for i in range(n):
        f = lambda r, w, h: [(H - 0.0420, r, -w * 1.7), (H - 0.0420 + h, r, -w), (H - 0.0420 + h, r, w), (H - 0.0420, r, w * 1.7)]
        q = loft([f(0.128, 0.0062, 0.0270), f(0.150, 0.0054, 0.0235), f(0.190, 0.0050, 0.0215), f(0.232, 0.0054, 0.0245), f(R - 0.0230, 0.0064, 0.0320)], smooth=30)
        ribs.append(solid(bevel(q, 0.0022, angle=40)).rot('x', 360.0 * i / n))
    ps.append((join(ribs), 'fit'))
    # 축통: 볼트를 두른 턱, 한 단 솟은 고리, 둥근 뚜껑
    hub = [(0.0, H + 0.0125), (0.020, H + 0.0120), (0.044, H + 0.0085), (0.056, H + 0.0020), (0.0625, H - 0.0060), (0.0650, H - 0.0120), (0.0870, H - 0.0130), (0.0900, H - 0.0160), (0.0905, H - 0.0220), (0.0940, H - 0.0250), (0.1370, H - 0.0260), (0.1420, H - 0.0300), (0.1440, H - 0.0420), (0.1440, H - 0.0600), (0.110, H - 0.080), (0.095, -H + 0.080),
           (0.140, -H + 0.060), (0.140, -H + 0.032), (0.090, -H + 0.022), (0.0, -H + 0.022)]
    ps.append((lathe(hub, 56, 'x', smooth=34), 'fit'))
    ps.append((join([hexbolt(0.0092, 0.0085).rot('y', 90).at(*v) for v in around(12, 0.1150, 'x', 0, (H - 0.0258, 0, 0))]), 'fit'))
    ps.append((join([hexbolt(0.0062, 0.0055, False).rot('y', 90).at(*v) for v in around(8, 0.0765, 'x', 22.5, (H - 0.0128, 0, 0))]), 'fit'))
    ps.append((hexbolt(0.0095, 0.0060).rot('y', 90).at(H + 0.0120, 0, 0), 'fit'))
    return ps


def roller():
    """위의 받침 바퀴: 고무 테를 두른 작은 겹바퀴."""
    r = ROLLER_R
    ps = []
    for s in (1, -1):
        ps.append((lathe([(r - 0.019, s * 0.050), (r - 0.003, s * 0.050), (r, s * 0.054), (r, s * 0.116), (r - 0.003, s * 0.120), (r - 0.019, s * 0.120)][::s], 40, 'x', close=True, smooth=38), 'tyre'))
        ps.append((lathe([(r - 0.018, s * 0.048), (r - 0.018, s * 0.122), (r - 0.024, s * 0.124), (r - 0.030, s * 0.110), (0.052, s * 0.100), (0.052, s * 0.075), (r - 0.032, s * 0.070), (r - 0.026, s * 0.048)][::s], 36, 'x', close=True, smooth=34), 'fit'))
    ps.append((lathe([(0, 0.140), (0.030, 0.140), (0.036, 0.135), (0.040, 0.122), (0.054, 0.112), (0.054, -0.126), (0, -0.126)], 32, 'x', smooth=34), 'fit'))
    ps.append((join([hexbolt(0.0065, 0.006).rot('y', 90).at(*v) for v in around(5, 0.062, 'x', 0, (0.100, 0, 0))]), 'fit'))
    return ps


def arm():
    """바퀴 팔(왼쪽, 뒤로 끌리는 것): 굴대 자리에서 바퀴 축까지. 차의 좌표에서 바퀴 0의 자리."""
    A, W = np.array([ARM_Y, WHEEL_Z[0] + ARM]), np.array([WHEEL_Y, WHEEL_Z[0]])
    d = (W - A) / np.linalg.norm(W - A)
    n = np.array([-d[1], d[0]])
    x0, x1 = LX + 0.012, LX + 0.090
    prof = []
    ra, rw = 0.086, 0.066
    for c, r, t0 in ((A, ra, 1), (W, rw, -1)):
        for t in np.linspace(-80, 80, 9):
            t = math.radians(t)
            prof.append(c + (-d * t0) * r * math.cos(t) + n * r * math.sin(t) * (-t0))
    # 단면을 앞뒤로 조금 다르게: 가운데는 가늘고 얇음
    body = prism([tuple(p) for p in prof], x1 - x0, b=0.010, seg=2, axis='x').at((x0 + x1) / 2, 0, 0)
    ps = [(solid(body), 'low')]
    ps.append((cyl(0.092, 0.046, 'x', 0.006, 40).at(LX + 0.021, *A), 'low'))
    # 굴대 쪽의 둥근 끝: 가운데에 고리 자국 둘
    ps.append((lathe([(0, 0.0010), (0.0165, 0.0010), (0.0185, -0.0015), (0.0215, -0.0015), (0.0235, 0.0005), (0.0375, 0.0005), (0.0395, -0.0020), (0.0430, -0.0020), (0.0450, 0.0), (0.0790, 0.0), (0.0850, -0.0050), (0.0860, -0.0120), (0, -0.0120)], 40, 'x', smooth=34).at(x1 + 0.0050, *A), 'low'))
    ps.append((cyl(0.052, 0.10, 'x', 0.004, 28).at(x1 + 0.04, *W), 'low'))
    return ps


def build(b):
    ends = [(1, False), (-1, True)]
    # 바퀴 열둘
    ps = wheel()
    for c in ('wheel_g', 'wheel_b'):
        at = [(s, i) for s in (1, -1) for i in range(6) if WPAINT[i if s > 0 else 5 - i] == c]
        b.same([(p, c if m == 'paint' else m) for p, m in ps], [((s * TX, WHEEL_Y, WHEEL_Z[i]), s < 0) for s, i in at], ['wheel%d_%s' % (i, 'l' if s > 0 else 'r') for s, i in at], c)
    ps = arm()
    b.same(ps, [((0, 0, WHEEL_Z[i] - WHEEL_Z[0]), s < 0) for s in (1, -1) for i in range(6)], ['arm%d_%s' % (i, k) for k in 'lr' for i in range(6)], 'arm')
    b.same(sprocket(), [((s * TX, SPROCKET[1], SPROCKET[0]), s < 0) for s in (1, -1)], ['spr_l', 'spr_r'], 'spr')
    b.same(idler(), [((s * TX, IDLER[1], IDLER[0]), s < 0) for s in (1, -1)], ['idl_l', 'idl_r'], 'idl')
    b.same(roller(), [((s * TX, ROLLERS[i][1], ROLLERS[i][0]), s < 0) for s in (1, -1) for i in range(3)], ['rol%d_%s' % (i, k) for k in 'lr' for i in range(3)], 'rol')
    # 차체에 붙는 것: 팔의 받침 판, 받침 바퀴의 굴대, 완충기, 멈춤턱, 유동륜의 당김 장치
    S_ = On(b, Face((LX, 0, 0), (0, 0, -1), (0, 1, 0)), both=True, mat='low')
    for i in range(6):
        z = WHEEL_Z[i] + ARM
        S_.add(prism(rrect(0.250, 0.230, 0.020), 0.018, b=0.004), -z, ARM_Y, 0.006)
        S_.bolts([(-z + a * 0.098, ARM_Y + c * 0.088) for a in (1, -1) for c in (1, -1)], 0.0135, 0.022)
        S_.add(lathe([(0.1120, 0.0), (0.1120, 0.0080), (0.1090, 0.0110), (0.0940, 0.0110), (0.0920, 0.0)], 44, close=True, smooth=34), -z, ARM_Y, 0.0140)
        S_.domes([(-z + a, ARM_Y + c) for a, c in ringbolts(8, 0.1020, 22.5)], 0.0052, 0.0050, up=0.0248)
        # 멈춤턱: 팔이 닿는 고무
        S_.add(prism([(0, 0), (0.115, 0), (0.090, 0.060), (0.025, 0.060)], 0.060, b=0.006).at(0, 0, 0.030), -(WHEEL_Z[i] + 0.055), 0.735)
        S_.add(prism([(0.030, 0), (0.085, 0), (0.075, -0.028), (0.040, -0.028)], 0.048, b=0.006).at(0, 0, 0.030), -(WHEEL_Z[i] + 0.055), 0.737, mat='tyre')
    for i in (0, 1, 4, 5):                                             # 완충기: 비스듬한 두 토막 관
        up, dn = np.array([LX + 0.052, 0.985, WHEEL_Z[i] - 0.300]), np.array([LX + 0.052, WHEEL_Y + 0.060, WHEEL_Z[i] - 0.010])
        k = dn - up
        L = np.linalg.norm(k)
        f = lambda t: up + k * t
        b.both(tube([f(0.02), f(0.60)], 0.043, 26), 'low')
        for t in (0.13, 0.50):
            b.both(tube([f(t), f(t + 0.035)], 0.0475, 26), 'low')
        b.both(tube([f(0.58), f(0.63)], 0.047, 26), 'low')
        b.both(tube([f(0.62), f(0.97)], 0.024, 18), 'steel')
        for t, r in ((0.0, 0.040), (1.0, 0.034)):
            b.both(cyl(r, 0.056, 'x', 0.004, 24).at(*f(t)), 'low')
        b.both(cyl(0.022, 0.10, 'x', 0.003, 18).at(*(up + [-0.01, 0, 0])), 'low')
        b.both(hexbolt(0.016, 0.012).rot('y', 90).at(*(up + [0.038, 0, 0])), 'low')
    for z, y in ROLLERS:
        S_.add(prism(rrect(0.150, 0.130, 0.018), 0.016, b=0.004), -z, y, 0.006)
        S_.bolts([(-z + a * 0.055, y + c * 0.046) for a in (1, -1) for c in (1, -1)], 0.0095, 0.018)
        b.both(cyl(0.034, 0.200, 'x', 0.004, 24).at(LX + 0.100, y, z), 'low')
    # 유동륜의 굴대와 당김 장치(나사 막대와 통)
    z, y = IDLER
    b.both(lathe([(0, LX - 0.02), (0.125, LX - 0.02), (0.125, LX + 0.050), (0.118, LX + 0.058), (0.070, LX + 0.066), (0.060, LX + 0.130), (0, LX + 0.130)], 40, 'x', smooth=34).at(0, y, z), 'low')
    S_.add(prism(rrect(0.330, 0.270, 0.030), 0.022, b=0.005), -z, y, 0.008)
    S_.bolts([(-z + a, y + c) for a, c in ((-0.13, 0.10), (0.13, 0.10), (-0.13, -0.10), (0.13, -0.10), (-0.13, 0), (0.13, 0))], 0.0125, 0.022)
    p, q = np.array([LX + 0.060, y + 0.060, z + 0.130]), np.array([LX + 0.055, 0.985, z + 0.560])
    f = lambda t: p + (q - p) * t
    b.both(tube([f(0.0), f(0.52)], 0.030, 20), 'low')
    b.both(tube([f(0.50), f(0.98)], 0.018, 16, rib=(0.011, 0.0025)), 'steel')
    b.both(tube([f(0.52), f(0.58)], 0.036, 6), 'low')
    for t in (0.0, 1.0):
        b.both(cyl(0.040, 0.058, 'x', 0.004, 24).at(*f(t)), 'low')
    b.both(box(0.09, 0.10, 0.13, 0.008).at(LX + 0.03, 0.995, z + 0.565), 'low')
