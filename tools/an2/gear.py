"""바퀴다리: 앞다리 둘(기름 완충 기둥과 V자 받침), 큰 바퀴, 꼬리바퀴."""
import math
import numpy as np
import form
from hold import *

WHEEL = np.array([1.68, -1.88, 1.22])
R, W = 0.400, 0.258
TOP = np.array([1.258, -0.800, 0.990])         # 완충 기둥의 위 축
LOW = np.array([1.462, -1.745, 1.190])         # 아래 축
PIV = (np.array([0.125, -0.872, 1.400]), np.array([0.125, -0.918, 0.520]))      # 배에 붙은 V 받침의 두 축
KNEE = np.array([1.430, -1.800, 1.205])
TAIL = np.array([0.0, -0.664, -6.70])
TR, TW = 0.235, 0.185
TTOP = np.array([0.0, -0.235, -6.440])
UPW = np.array([0.0, math.cos(math.radians(form.PARK)), math.sin(math.radians(form.PARK))])         # 땅에 섰을 때의 위쪽


def tyre(r, w, hub, n=72, grooves=6):
    """바퀴 고무: x축으로 도는 통. 옆은 둥글고 바닥에는 둘레 홈."""
    pr = []
    k = 30
    sec = []
    for i in range(k + 1):                                # 한쪽 테(안)에서 바닥을 지나 다른 쪽 테까지
        a = math.pi * i / k
        x = -math.cos(a)
        s = math.sin(a)
        sec.append((math.copysign(abs(x) ** 0.80, x) * w / 2, hub + (r - hub) * s ** 0.62))
    out = [(-w * 0.33, hub - 0.012), (-w * 0.42, hub - 0.004)] + [(x, q) for x, q in sec[1:-1]] + [(w * 0.42, hub - 0.004), (w * 0.33, hub - 0.012)]
    # 홈
    fin = []
    gs = [w * 0.62 * (i / (grooves - 1) - 0.5) for i in range(grooves)] if grooves else []
    xs = np.array([p[0] for p in out])
    ys = np.array([p[1] for p in out])
    top = [i for i in range(len(out)) if abs(xs[i]) < w * 0.40 and ys[i] > hub + (r - hub) * 0.7]
    f = lambda x: float(np.interp(x, xs[top], ys[top]))
    fin += out[:top[0]]
    marks = []
    for g in gs:
        marks += [(g - 0.0042, 0.0), (g - 0.0026, -0.0055), (g + 0.0026, -0.0055), (g + 0.0042, 0.0)]
    pts = marks + [(xs[i], 0.0) for i in top if all(abs(xs[i] - g) > 0.007 for g in gs)]
    fin += [(x, f(x) + d) for x, d in sorted(pts)]
    fin += out[top[-1] + 1:]
    p = lathe([(q, x) for x, q in fin], n, 'x', smooth=34)
    return p


def main_wheel(b, tag='wheel_l'):
    c = WHEEL
    b.both(tyre(R, W, 0.205).at(*c), 'tyre', tag)
    # 옆면의 고무 글자 대신 도드라진 줄 둘
    for x, r in ((W / 2 - 0.012, 0.318), (W / 2 - 0.004, 0.268)):
        for s in (1, -1):
            b.both(torus(r, 0.0035, 'x', 64, 6).at(*(c + [x * s, 0, 0])), 'tyre', tag, 'tyreline%d' % round(r * 1e3))
    # 바퀴: 바깥 테, 바람구멍이 난 원판, 둥근 뚜껑
    o = 0.082
    rim = lathe([(0.180, -0.115), (0.206, -0.112), (0.216, -0.100), (0.206, -0.090), (0.196, -0.080), (0.190, 0.0), (0.196, 0.080), (0.206, 0.092), (0.216, 0.102), (0.206, 0.114), (0.196, 0.116), (0.190, 0.108), (0.184, 0.094), (0.164, 0.088), (0.160, 0.090), (0.158, 0.080),
                 (0.152, 0.080), (0.152, 0.092), (0.149, 0.097), (0.128, 0.122), (0.092, 0.140), (0.050, 0.149), (0.044, 0.150), (0.043, 0.146), (0.028, 0.146), (0.027, 0.152), (0.012, 0.155), (0.0, 0.155)], 64, 'x', smooth=34)
    b.both(rim.at(*c), 'blue', tag)
    b.both(lathe([(0.0, -0.100), (0.182, -0.100), (0.182, -0.090)], 48, 'x').at(*c), 'dark', tag, tag='one')
    n = 36
    slot = box(0.006, 0.0125, 0.0165, 0.0012).at(0.0905, 0, 0.1735)
    for i in range(n):
        q = slot.copy()
        q.co = q.co @ rot('x', 360.0 * i / n).T + c
        b.both(q, 'dark', tag, 'vent')
    for i in range(8):
        v = np.array([0, math.sin(math.radians(45 * i + 11)), math.cos(math.radians(45 * i + 11))])
        b.many2(hexbolt(0.0075, 0.006), [(look((1, 0, 0)), c + v * 0.1425 + [0.099, 0, 0])], 'steel', tag, 'bolt75_60_1')
    # 안쪽: 브레이크 드럼
    b.both(lathe([(0.0, -0.125), (0.120, -0.125), (0.150, -0.118), (0.172, -0.108), (0.176, -0.095), (0.176, -0.060)], 48, 'x', smooth=30).at(*c), 'steel_dark', 'leg_l')
    for i in range(6):
        v = np.array([0, math.sin(math.radians(60 * i)), math.cos(math.radians(60 * i))])
        b.many2(hexbolt(0.008, 0.007), [(look((-1, 0, 0)), c + v * 0.105 + [-0.125, 0, 0])], 'steel', 'leg_l', 'bolt80_70_1')


def foil(P, wd, th, n=20, up=(1, 0, 0), smooth_=60):
    """길 P를 따라 폭 wd, 두께 th(자리마다)인 물방울 단면의 받침대. up: 폭의 방향에 가까운 벡터."""
    P = np.asarray(P, float)
    T = unit(np.gradient(P, axis=0))
    a = np.linspace(0, 2 * math.pi, n + 1)[:-1]
    rings = []
    for i, (p, t) in enumerate(zip(P, T)):
        u = unit(np.array(up, float) - t * (np.array(up, float) @ t))
        v = np.cross(t, u)
        k = (1 - np.cos(a)) / 2
        y = np.sign(np.sin(a)) * (form.naca(k) * 0.55 + np.sqrt(np.maximum(k * (1 - k), 0)) * 0.45 * 1.0) * th[i]
        rings.append(p + np.outer((0.5 - k) * wd[i], u) + np.outer(y, v))
    return loft(rings, smooth=smooth_)


def main_leg(b):
    # 완충 기둥: 물방울 단면의 겉통(위), 은빛 피스톤(아래)
    d = unit(LOW - TOP)
    L = np.linalg.norm(LOW - TOP)
    fwd = (0, 0, 1)
    P = [TOP + d * t for t in (-0.10, 0.02, 0.10, 0.30, 0.50, 0.64)]
    b.both(foil(P, [0.262, 0.262, 0.255, 0.238, 0.226, 0.220], [0.168, 0.168, 0.164, 0.156, 0.150, 0.146], 28, fwd), 'blue', 'oleo_l')
    for t, k, h in ((0.075, 1.12, 0.060), (0.625, 1.06, 0.034)):
        q = [TOP + d * (t - h / 2), TOP + d * (t - h / 2 + 0.006), TOP + d * (t + h / 2 - 0.006), TOP + d * (t + h / 2)]
        w = np.interp(t, [0, 0.1, 0.64], [0.262, 0.255, 0.220])
        v = np.interp(t, [0, 0.1, 0.64], [0.168, 0.164, 0.146])
        b.both(foil(q, [w * (k - 0.03), w * k, w * k, w * (k - 0.03)], [v * (k - 0.03), v * k * 1.03, v * k * 1.03, v * (k - 0.03)], 28, fwd, 32), 'blue', 'oleo_l')
    F = look(d, fwd)
    b.both(lathe([(0.0, 0.60), (0.064, 0.60), (0.064, 0.690), (0.058, 0.700), (0.050, 0.702), (0.0, 0.702)], 28, smooth=32).mat3(F).at(*TOP), 'blue', 'oleo_l')
    b.both(cyl(0.040, L - 0.30, 'z', 0.0, 28).at(0, 0, 0.30 + (L - 0.30) / 2 - 0.03).mat3(F).at(*TOP), 'chrome', 'rod_l')
    b.both(lathe([(0.0, L - 0.115), (0.053, L - 0.115), (0.058, L - 0.108), (0.058, L - 0.055), (0.050, L - 0.045), (0.048, L + 0.03), (0.0, L + 0.03)], 26, smooth=32).mat3(F).at(*TOP), 'blue', 'rod_l')
    # 기름관과 브레이크 관
    a = np.array([0.0, 0.0, 1.0])
    s = np.cross(d, a)
    p0, p1, p2 = TOP + d * 0.08 - a * 0.150, TOP + d * 0.60 - a * 0.130, TOP + d * 0.82 - a * 0.10
    b.both(tube([p0, p0 + (p1 - p0) * 0.5 - a * 0.004, p1], 0.0065, 8, 0.05), 'black', 'oleo_l')
    for t in (0.18, 0.36, 0.54):
        c = p0 + (p1 - p0) * ((t - 0.08) / 0.52)
        b.both(box(0.018, 0.022, 0.030, 0.003).mat3(F).at(*(c + a * 0.006)), 'steel', 'oleo_l', 'pipeclip')
    # 위의 덮개: 다리가 날개 뿌리의 앞전으로 들어가는 곳(물방울 모양)
    k = (1 - np.cos(np.linspace(0, 2 * math.pi, 37)[:-1])) / 2
    sg = np.sign(np.sin(np.linspace(0, 2 * math.pi, 37)[:-1]))
    rings = []
    for y, zf, zr, h in ((-1.034, 1.108, 0.868, 0.074), (-1.040, 1.118, 0.856, 0.084), (-1.030, 1.124, 0.846, 0.089), (-0.960, 1.130, 0.760, 0.096), (-0.880, 1.128, 0.620, 0.102), (-0.800, 1.112, 0.470, 0.105), (-0.740, 1.080, 0.400, 0.102), (-0.695, 1.020, 0.400, 0.090), (-0.664, 0.930, 0.430, 0.066), (-0.650, 0.830, 0.480, 0.030)):
        x = TOP[0] + (y - TOP[1]) * (LOW[0] - TOP[0]) / (LOW[1] - TOP[1])
        rings.append(np.column_stack([x + sg * form.naca(k) * 2 * h, np.full(36, y), zf + (zr - zf) * k]))
    b.both(loft(rings, smooth=45), 'blue', 'body')
    # 동체 옆구리에서 덮개로 내려오는 초록 관(둥근 턱)
    p, n = on_body(0.98, -0.52)
    q = np.array([1.212, -0.672, 0.90])
    b.both(tube([p - n * 0.02, p + n * 0.055, (p + n * 0.055 + q) / 2 + [0.025, 0.030, 0.0], q, q + [0.012, -0.05, 0.0]], 0.019, 16, 0.05), 'skin_green', 'body')
    b.both(lathe([(0.0, -0.004), (0.044, -0.004), (0.044, 0.007), (0.037, 0.011), (0.0, 0.011)], 24, 'z', smooth=30).mat3(look(n)).at(*p), 'skin_green', 'body')
    # V자 받침 둘
    for i, (p, w, t) in enumerate(((PIV[0], 0.112, 0.070), (PIV[1], 0.132, 0.078))):
        q = KNEE + [0.0, 0.030, 0.060 - 0.10 * i]
        v = q - p
        k = np.array([0.0, 0.035, 0.10, 0.22, 0.5, 0.78, 0.90, 0.965, 1.0])
        u = np.array([0.55, 0.62, 0.84, 1.0, 1.0, 1.0, 0.86, 0.66, 0.60])
        b.both(foil([p + v * s_ for s_ in k], u * w, u ** 0.6 * t, 22, fwd), 'blue', 'leg_l')
        dv = unit(v)
        b.both(lathe([(0.0, -0.024), (0.030, -0.024), (0.036, -0.018), (0.036, 0.018), (0.030, 0.024), (0.0, 0.024)], 20, 'z', smooth=32).at(*p), 'steel_dark', 'leg_l', 'vjoint')
        b.both(box(0.055, 0.075, 0.014, 0.005).at(p[0], p[1] + 0.030, p[2] + 0.034), 'black', 'body', 'vlug')
        b.both(box(0.055, 0.075, 0.014, 0.005).at(p[0], p[1] + 0.030, p[2] - 0.034), 'black', 'body', 'vlug')
        b.both(cyl(0.012, 0.100, 'z', 0.002, 14).at(*p), 'steel', 'body', 'vpin')
        y = form.ring(p[2], 193)
        yb = float(np.interp(p[0], y[::-1, 0][:96], y[::-1, 1][:96]))
        b.both(prism(slot2(0.115, 0.235), 0.014, b=0.004, axis='y').at(p[0], yb - 0.003, p[2]), 'skin_dark', 'body', 'vfoot')
    # 무릎: 두 받침과 피스톤과 바퀴 축이 만나는 쇳덩이
    b.both(loft([[(KNEE[0] + x, KNEE[1] + y * s_, KNEE[2] + z * s_) for z, y in rrect(0.20, 0.115, 0.035, 4)] for x, s_ in ((-0.045, 0.70), (-0.035, 0.92), (0.0, 1.0), (0.045, 1.0), (0.070, 0.80), (0.085, 0.60))], smooth=36), 'blue', 'leg_l')
    b.both(cyl(0.052, 0.24, 'x', 0.006, 28).at(1.530, WHEEL[1], WHEEL[2]), 'blue', 'leg_l')
    b.both(loft([[(1.455 + x, KNEE[1] - 0.030 + y, KNEE[2] + 0.006 + z) for z, y in rrect(w, h, 0.02, 3)] for x, w, h in ((-0.030, 0.10, 0.10), (0.050, 0.13, 0.15), (0.075, 0.13, 0.15))], smooth=36), 'blue', 'leg_l')
    b.both(cyl(0.016, 0.175, 'z', 0.003, 16).at(*LOW), 'steel', 'leg_l')
    for z in (0.066, -0.066):
        b.both(box(0.060, 0.095, 0.016, 0.006).at(LOW[0], LOW[1] - 0.018, LOW[2] + z), 'blue', 'leg_l', 'knee_ear')


def tail_wheel(b):
    c = TAIL
    # 배의 받침(뿔 모양)과 기둥
    F = look(-UPW, (0, 0, 1))
    y0 = TTOP
    b.add(lathe([(0.125, -0.030), (0.118, 0.000), (0.092, 0.030), (0.064, 0.052), (0.058, 0.060), (0.0, 0.060)], 30, smooth=34).scale(0.78, 1.15, 1).mat3(F).at(*y0), 'blue', 'body')
    b.add(lathe([(0.0, 0.03), (0.046, 0.03), (0.046, 0.105), (0.056, 0.110), (0.056, 0.128), (0.046, 0.133), (0.046, 0.165), (0.0, 0.165)], 26, smooth=34).mat3(F).at(*y0), 'steel_dark', 'body')
    b.add(cyl(0.036, 0.20, 'z', 0.0, 24).at(0, 0, 0.16).mat3(F).at(*y0), 'chrome', 'tfork')
    b.add(lathe([(0.0, 0.172), (0.052, 0.172), (0.060, 0.180), (0.060, 0.222), (0.050, 0.232), (0.0, 0.232)], 26, smooth=34).mat3(F).at(*y0), 'blue', 'tfork')
    # 굽은 팔 둘
    q = y0 - UPW * 0.205
    ax = c
    R_ = []
    for k in np.linspace(0, 1, 11):
        # 가운데 덩이에서 바깥으로 벌어지며 축까지
        x = 0.030 + 0.092 * float(form.smooth(0.0, 0.42, k))
        p = q + (ax - q) * k + UPW * 0.035 * math.sin(math.pi * k)
        w = 0.125 - 0.050 * k
        t = 0.040 - 0.012 * k
        R_.append((np.array([x, p[1], p[2]]), w, t))
    P = np.array([r[0] for r in R_])
    T = unit(np.gradient(P, axis=0))
    rings = []
    for (p, w, t), d in zip(R_, T):
        xa = unit(np.array([1.0, 0, 0]) - d * d[0])
        ya = np.cross(d, xa)
        rings.append([p + xa * u + ya * v for u, v in rrect(t, w, 0.013, 3)])
    b.both(loft(rings, smooth=40), 'blue', 'tfork')
    b.both(cyl(0.046, 0.034, 'x', 0.005, 24).at(0.122, *c[1:]), 'blue', 'tfork')
    b.both(cyl(0.022, 0.018, 'x', 0.003, 6).at(0.146, *c[1:]), 'steel', 'tfork')
    b.add(cyl(0.020, 0.26, 'x', 0.0, 18).at(*c), 'steel', 'tfork')
    # 바퀴
    b.add(tyre(TR, TW, 0.108, 60, 4).at(*c), 'tyre', 'twheel')
    for x, r in ((TW / 2 - 0.008, 0.178),):
        b.both(torus(r, 0.003, 'x', 52, 6).at(x, *c[1:]), 'tyre', 'twheel', 'tyreline_t')
    b.both(lathe([(0.100, 0.0), (0.100, 0.050), (0.108, 0.056), (0.112, 0.064), (0.106, 0.070), (0.098, 0.066), (0.090, 0.050), (0.072, 0.042), (0.052, 0.044), (0.046, 0.062), (0.030, 0.064), (0.0, 0.064)], 40, 'x', smooth=34).at(*c), 'blue', 'twheel')
    for i in range(6):
        v = np.array([0, math.sin(math.radians(60 * i)), math.cos(math.radians(60 * i))])
        b.many2(hexbolt(0.007, 0.006), [(look((1, 0, 0)), np.array([0, *c[1:]]) + v * 0.081 + [0.0455, 0, 0])], 'steel', 'twheel', 'bolt70_60_1')


def build(b):
    main_wheel(b)
    main_leg(b)
    tail_wheel(b)
