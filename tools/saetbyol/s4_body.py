"""샛별-4의 몸통: 머리와 동체, 턱(카메라 창과 앞바퀴 자리), 흡입구와 날개바퀴, 노즐, 꼬리."""
import math
import numpy as np
import form
import s4_form as F
from s4_form import NOSE, CUT, RIM, RIMY, RIMR, END
from hold import *
from parts import *
from scipy.interpolate import PchipInterpolator

H = form.HULLS
Z = lambda d: NOSE - np.asarray(d, float)
S = lambda px, py: (NOSE - (px - 88) / 134.6, (690 - py) / 134.6)                # 주인의 옆 그림(px)을 (z, 높이)로
NOSEBAY = (0.222, 1.632, 3.088)                                                  # 앞바퀴 자리: 반폭, 앞뒤 d


def full(p):
    """왼쪽 반 고리를 한 바퀴로."""
    return np.vstack([p, p[::-1][1:-1] * [-1, 1, 1]])


def lobe(h, ds, m, caps=True):
    p = weld(loft([full(h.ring(Z(d), m, bend=0.10)) for d in ds], caps=caps, smooth=40), 1e-7)
    return solid(p) if caps else p


def steps(d0, d1, R, n, step):
    """둥근 코는 각도로, 그 뒤는 간격으로 나눔."""
    a = d0 + R * (1 - np.cos(np.linspace(0, math.pi / 2, n + 1)))
    k = max(1, int(round((d1 - a[-1]) / step)))
    return np.concatenate([a, a[-1] + (d1 - a[-1]) * np.arange(1, k + 1) / k])


# ---------------------------------------------------------------- 턱
_ch = np.array([  # 위(d, y), 아래(d, y), 반폭
    (0.030, 0.022, 0.178, -0.335, 0.193), (0.085, 0.055, 0.215, -0.372, 0.206), (0.170, 0.070, 0.285, -0.436, 0.226), (0.300, 0.060, 0.392, -0.508, 0.250), (0.470, 0.010, 0.545, -0.581, 0.274), (0.680, -0.040, 0.722, -0.616, 0.289),
    (0.950, -0.050, 0.955, -0.6255, 0.297), (1.600, -0.050, 1.600, -0.632, 0.300), (2.400, -0.050, 2.400, -0.632, 0.300), (3.050, -0.050, 3.050, -0.632, 0.300), (3.340, -0.060, 3.340, -0.630, 0.296)])
_cu = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(_ch[:, 2:4], axis=0), axis=1))])
_cf = [PchipInterpolator(_cu, _ch[:, i]) for i in range(5)]


def chin(u, n=72, off=0.0, a0=0.0, a1=360.0):
    """턱의 고리: 아래 윤곽을 따라 간 길이 u. 각은 위에서부터(왼쪽으로)."""
    td, ty, bd, by, w = [float(f(np.clip(u, 0, _cu[-1]))) for f in _cf]
    c, a = np.array([(td + bd) / 2, (ty + by) / 2]), np.array([(td - bd) / 2, (ty - by) / 2])
    L = np.linalg.norm(a)
    t = np.radians(np.linspace(a0, a1, n + 1)[:-1] if a1 - a0 >= 360 else np.linspace(a0, a1, n))
    q = c + np.outer(np.cos(t), a * (L + off) / L)
    return np.column_stack([(w + off) * np.sin(t), q[:, 1], NOSE - q[:, 0]])


def chin_u(d):
    """아래 윤곽이 d인 곳의 u."""
    x = np.linspace(0, _cu[-1], 2001)
    return float(np.interp(d, _cf[2](x), x))


def jaw(b, cutter):
    us = np.concatenate([np.linspace(0, chin_u(0.72), 24), np.linspace(chin_u(0.72), _cu[-1], 30)[1:]])
    p = solid(loft([chin(u) for u in us], smooth=45))
    out, well = cut(p, cutter)
    b.add(out, 'skin_edge', 'body', skin='front')
    b.add(well, 'well', 'body')
    # 카메라 창: 턱의 앞 끝에 비스듬히 앞아래를 봄
    r0 = chin(0.0)
    c = r0.mean(0)
    n = unit(np.array([0.0, -(_ch[0, 2] - _ch[0, 0]), (_ch[0, 1] - _ch[0, 3])]))
    f = look(n)
    b.add(lathe([(0.196, -0.012), (0.203, -0.006), (0.203, 0.012), (0.197, 0.018), (0.184, 0.019), (0.180, 0.023), (0.180, 0.041), (0.174, 0.047), (0.158, 0.048), (0.154, 0.051), (0.153, 0.060), (0.147, 0.065), (0.128, 0.0665), (0.122, 0.064), (0.119, 0.056),
                 (0.112, 0.054), (0.092, 0.0545), (0.088, 0.058), (0.087, 0.071), (0.082, 0.076), (0.068, 0.0765), (0.064, 0.073), (0.062, 0.060), (0.061, 0.046)], 72, smooth=32).mat3(f).at(*c), 'skin_edge', 'body')
    b.add(lathe([(0.0615, 0.050), (0.050, 0.057), (0.030, 0.063), (0.0, 0.066)], 40, smooth=70).mat3(f).at(*c), 'lens', 'body')
    b.add(lathe([(0.0275, 0.0637), (0.0240, 0.0665), (0.0, 0.0672)], 28, smooth=50).mat3(f).at(*c), 'black', 'body')
    b.rivets([c + f @ [0.166 * math.cos(a), 0.166 * math.sin(a), 0.0475] for a in np.arange(12) * math.pi / 6 + 0.2], n, 0.0058, 0.0022, 'steel_dark', 'body')
    b.rivets([c + f @ [0.103 * math.cos(a), 0.103 * math.sin(a), 0.0543] for a in np.arange(8) * math.pi / 4], n, 0.0042, 0.0018, 'steel_dark', 'body')
    # 밝은 띠 둘: 턱을 두르고 배까지 이어짐
    fl = flank(H['front'])
    cr = crown(H['front'], True)
    for d in (0.92, 1.575):
        R = [chin(chin_u(d + e), 44, o, 92.0, 268.0) for e, o in ((-0.0225, -0.002), (-0.0215, 0.0045), (-0.019, 0.0055), (0.019, 0.0055), (0.0215, 0.0045), (0.0225, -0.002))]
        b.add(loft(R, False, 35, closed=False), 'white', 'body')
        for a in (100, 118, 136, 154, 180, 206, 224, 242, 260):
            p = [chin(chin_u(d + e), 2, 0.0052, a, a + 1)[0] for e in (-0.012, 0.012)]
            c_ = chin(chin_u(d), 72).mean(0)
            b.rivets(p, unit((p[0] - c_) * [1, 1, 0]), 0.0040, 0.0010, 'steel_dark', 'body')
        x = np.linspace(0.24, 0.47, 8)
        P = np.array([cr(np.full(8, Z(d + e)), x, o) for e, o in ((-0.0225, -0.001), (-0.0210, 0.0030), (0.0210, 0.0030), (0.0225, -0.001))])
        b.both(sheet(P), 'white', 'body')
    # 배 밑의 작은 물 빼는 꼭지, 옆의 대기 자료 막대(ㄱ자), 사각 창 둘
    y = lambda d: chin(chin_u(d), 72)[36]
    b.add(blade(y(0.80) + [0, 0.006, 0], (0, -1, 0), (0, 0, -1), 0.070, 0.045, 0.050, 0.018, 0.30), 'steel_dark', 'body')
    z, h = S(338, 734)
    p, n = [q[0] for q in H['front'].near(np.array([z]), np.array([H['front'].side_t(z, h)]))]
    for sd in (1, -1):
        m = np.array([sd, 1, 1])
        b.add(cyl(0.024, 0.006, 'z', 0.0015, 20).mat3(look(n * m)).at(*(p * m)), 'white', 'body', 'probe')
        q = p + n * 0.070 + [0, -0.052, 0]
        b.add(tube([p, p + n * 0.030, p + n * 0.055 + [0, -0.020, 0.004], q, q + [0, -0.012, 0.040], q + [0, -0.013, 0.105]], 0.0062, 10, 0.012).scale(sd, 1, 1), 'steel', 'body')
    patch(b, cr, oval(Z(1.735), 0.415, 0.055, 0.050, 6.0, 24), h=0.004, mat='steel_dark', screws=4, inset=0.010, rmat='steel')
    b.many2(box(0.016, 0.020, 0.052, 0.004), [(np.eye(3), cr(np.array([Z(1.73)]), np.array([0.41]), 0.010)[0])], 'white', 'body', 'vent4')


# ---------------------------------------------------------------- 흡입구와 노즐
def mouth(e, w, top, bot, yw, nt, nb, m=73):
    """흡입구 안쪽의 고리(앞 입술과 같은 기울기로 비스듬함). e는 앞 입술에서 뒤로."""
    q = (1 - np.cos(np.linspace(0, math.pi, 1201))) / 2
    y = top + (bot - top) * q
    up = y >= yw
    h, n = np.where(up, top - yw, yw - bot), np.where(up, nt, nb)
    x = w * np.maximum(1 - np.clip(np.abs(y - yw) / h, 0, 1) ** n, 0) ** (1 / n)
    x[0] = x[-1] = 0
    P = np.stack([x, y, NOSE - F.LIP - e - F._rake(e, y)], 1)
    L = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(P[:, :2], axis=0), axis=1))])
    t = np.linspace(0, L[-1], m)
    return full(np.stack([np.interp(t, L, P[:, k]) for k in range(3)], 1))


def intake(b):
    h = H['cowl']
    es = np.concatenate([[0, 0.004, 0.011, 0.021, 0.034, 0.050, 0.070, 0.095, 0.125, 0.165, 0.215, 0.28, 0.36], np.linspace(0.46, F.LEN, 15)])
    m = 73
    o = [full(h.ring(NOSE - F.LIP - e, m)) for e in es]
    b.add(loft(o, False, 45), 'skin', 'body', skin='cowl')
    # 입술의 안쪽(겉과 같은 색)과 연두색 길
    lip = [(0.0, 0.565, 1.985, 1.245, 1.62), (0.002, 0.5555, 1.980, 1.2525, 1.62), (0.007, 0.5455, 1.974, 1.2610, 1.62), (0.016, 0.5360, 1.9685, 1.2690, 1.62), (0.030, 0.5275, 1.9635, 1.2760, 1.62), (0.052, 0.5210, 1.9595, 1.2815, 1.62)]
    R = [mouth(e, w, t, u, y, 2.15, 2.2, m) for e, w, t, u, y in lip]
    R[0] = o[0]
    b.add(loft(R, False, 45), 'lip', 'body')
    k = PchipInterpolator([0.052, 0.20, 0.45, 0.80, 1.10, 1.30, 1.42, 1.52], [(0.5210, 1.9595, 1.2815, 1.620), (0.512, 1.952, 1.288, 1.620), (0.500, 1.928, 1.255, 1.590), (0.478, 1.870, 1.125, 1.498), (0.450, 1.812, 0.992, 1.402), (0.4345, 1.793, 0.932, 1.3625), (0.430, 1.790, 0.930, 1.360), (0.430, 1.790, 0.930, 1.360)])
    n = PchipInterpolator([0.052, 1.2, 1.52], [2.18, 2.0, 2.0])
    e = np.linspace(0.052, 1.52, 26)
    b.add(loft([mouth(x, *k(x)[[0, 1, 2, 3]], n(x), n(x), m) for x in e], False, 60), 'duct', 'body')
    # 날개바퀴: 뾰족한 중심과 비틀린 날 24장
    zf, yf, rf = F.FAN
    c = np.array([0, yf, zf])
    b.add(lathe([(0.0, 0.175), (0.018, 0.165), (0.045, 0.132), (0.075, 0.086), (0.100, 0.040), (0.116, 0.0), (0.122, -0.03), (0.122, -0.06), (0.0, -0.06)], 40, smooth=45).at(*c), 'fan', 'fan')
    n = 24
    R = []
    for r in np.linspace(0.112, rf - 0.004, 7):
        s = (r - 0.112) / (rf - 0.116)
        ch, tw = 0.092 + 0.030 * s, math.radians(28 + 32 * s)
        q = np.linspace(-0.5, 0.5, 7)
        cam = 0.10 * ch * (1 - (2 * q) ** 2)
        a, z = q * ch * math.sin(tw) + cam * math.cos(tw), q * ch * math.cos(tw) - cam * math.sin(tw)
        th = (0.0050 - 0.0028 * s) * np.sqrt(np.maximum(1 - (2 * q) ** 2, 0.04))
        top = np.stack([r * np.cos((a + th) / r), r * np.sin((a + th) / r), -z], 1)
        bot = np.stack([r * np.cos((a - th) / r), r * np.sin((a - th) / r), -z], 1)
        R.append(np.vstack([top, bot[::-1]]))
    bl = loft(R, smooth=50)
    b.many(bl, [(rot('z', 360.0 * i / n), c) for i in range(n)], 'fanblade', 'fan', 'fan4')
    b.add(lathe([(0.0, -0.075), (rf + 0.004, -0.075)], 48).at(*c), 'dark', 'body', tag='flat')
    b.add(lathe([(rf + 0.004, 0.070), (rf - 0.004, 0.068), (rf - 0.004, 0.050), (rf + 0.004, 0.048)], 60, smooth=40).at(*c), 'steel_dark', 'body')


def nozzle(b):
    """꼬리의 노즐: 갈색으로 그을린 테, 안쪽의 밝은 고리와 어두운 날개, 가운데 뿔."""
    c = np.array([0, RIMY, NOSE - RIM])
    tilt = lambda y, k: 0.23 * np.clip(1.83 - y, -0.05, 0.98) * k

    def add(prof, mat, n=72, sm=32, both=None):
        p = lathe([(r, z) for r, z, _ in prof], n, smooth=sm)
        k = np.repeat([q[2] for q in prof], n) if all(q[0] > 0 for q in prof) else np.concatenate([[q[2]] * (n if q[0] > 0 else 1) for q in prof])
        p.co = p.co + c
        p.co[:, 2] -= tilt(p.co[:, 1], k)
        b.add(p, mat, 'body')
    o = RIMR
    add([(o - 0.004, 0.030, 1), (o + 0.0015, 0.0275, 1), (o + 0.0015, 0.002, 1), (o - 0.003, -0.002, 1)], 'gap', 84)
    add([(o - 0.005, 0.012, 1), (o - 0.004, -0.018, 1), (o - 0.007, -0.030, 1), (o - 0.013, -0.034, 1), (o - 0.020, -0.031, 1), (o - 0.026, -0.018, 1), (o - 0.030, 0.03, 1), (o - 0.036, 0.12, 0.85), (o - 0.050, 0.30, 0.5), (o - 0.062, 0.50, 0.2)], 'hot', 84, 40)
    n = 12                                                                       # 테의 이음매
    for i in range(n):
        a = 2 * math.pi * (i + 0.5) / n
        d = np.array([math.cos(a), math.sin(a), 0])
        p = box(0.006, 0.0030, 0.055, 0.0008).at(0, o - 0.0040, -0.005).mat3(rot('z', math.degrees(a) - 90)).at(*c)
        p.co[:, 2] -= tilt(p.co[:, 1], 1)
        b.add(p, 'steel_dark', 'body')
    # 안쪽 깊이: 밝은 고리, 부챗살, 날, 뿔
    z0 = 0.16
    s = lambda y: 0.0
    e = np.array([0, 0, 0.0])
    q = c - [0, 0, 0.23 * 0.5]
    b.add(lathe([(0.430, z0 + 0.12), (0.424, z0 + 0.02), (0.417, z0), (0.350, z0 - 0.022), (0.338, z0 - 0.020), (0.332, z0 - 0.010), (0.332, z0 + 0.10)], 84, smooth=30).at(*q), 'titan', 'body')
    for i in range(24):
        a = 360.0 * i / 24
        b.many(box(0.0035, 0.066, 0.006, 0.001).at(0, 0.383, z0 - 0.0125), [(rot('z', a), q)], 'steel_dark', 'body', 'noz4')
    b.add(lathe([(0.0, z0 + 0.135), (0.336, z0 + 0.135)], 48).at(*q), 'soot', 'body', tag='flat')
    m = 36
    for i in range(m):
        t = np.linspace(0, 1, 4)
        r = 0.120 + 0.216 * t
        R = []
        for k_, r_ in enumerate(r):
            w = 0.085
            tw = math.radians(35 + 12 * t[k_])
            q_ = np.array([(-0.5, -0.0016), (0.0, -0.006), (0.5, -0.0016), (0.5, 0.0016), (0.0, 0.004), (-0.5, 0.0016)]) * [w, 1]
            x = q_[:, 0] * math.sin(tw) + q_[:, 1] * math.cos(tw)
            z = q_[:, 0] * math.cos(tw) - q_[:, 1] * math.sin(tw)
            R.append(np.stack([x, np.full(6, r_), z + z0 + 0.07], 1))
        if i == 0:
            bl = loft(R, smooth=50)
        b.many(bl, [(rot('z', 360.0 * i / m), q)], 'steel_dark', 'body', 'stator4')
    b.add(lathe([(0.0, z0 - 0.150), (0.012, z0 - 0.146), (0.040, z0 - 0.112), (0.085, z0 - 0.045), (0.122, z0 + 0.010), (0.142, z0 + 0.055), (0.146, z0 + 0.12)], 48, smooth=40).at(*q), 'titan', 'body')


# ---------------------------------------------------------------- 동체
def hull(b):
    w, d0, d1 = NOSEBAY
    c = box(2 * w, 0.80, d1 - d0, 0.0).at(0, -0.42, Z((d0 + d1) / 2))
    f = lobe(H['front'], steps(0.0, CUT, 0.55, 26, 0.105), 73)
    out, well = cut(f, c)
    b.add(out, 'skin', 'body', skin='front')
    b.add(well, 'well', 'body')
    b.add(lobe(H['rear'], np.concatenate([np.linspace(CUT, 10.6, 29), np.linspace(10.6, RIM, 62)[1:]]), 121, False), 'skin', 'body', skin='rear')
    t = lobe(H['tail'], np.concatenate([np.linspace(RIM, 13.20, 44), np.linspace(13.20, END, 13)[1:]]), 161)
    out, way = cut(t, cyl(RIMR - 0.030, 1.9, 'z', 0.0, 120).at(0, RIMY, Z(13.05)))       # 배기가 지나는 길
    b.add(out, 'skin', 'body', skin='tail')
    b.add(way, 'hot', 'body')
    # 꼬리 끝의 둥근 모서리와 작은 꽁무니
    r = H['tail'].ring(Z(END), 81)
    m = r[:, 1].mean()
    R = [full(np.column_stack([r[:, 0] - k * (r[:, 0] > 0), m + (r[:, 1] - m) * s, r[:, 2] - e])) for e, s, k in ((0.0, 1.0, 0.0), (0.008, 0.90, 0.002), (0.015, 0.62, 0.006), (0.019, 0.22, 0.012))]
    b.add(solid(loft(R, smooth=60)), 'skin_edge', 'body', skin='tail')
    b.add(lathe([(0.0, -0.02), (0.030, -0.02), (0.030, 0.012), (0.024, 0.030), (0.017, 0.036), (0.017, 0.058), (0.011, 0.066), (0.0, 0.068)], 20, smooth=36).mat3(look((0, 0.05, -1))).at(0, m, Z(END) - 0.012), 'white', 'body')
    jaw(b, c)
    bay(b)


def bay(b):
    """앞바퀴 자리의 뼈대와 관들."""
    w, d0, d1 = NOSEBAY
    y1 = -0.02
    for d in np.linspace(d0 + 0.18, d1 - 0.16, 6):
        b.both(box(0.012, 0.44, 0.030, 0.002).at(w - 0.006, -0.25, Z(d)), 'well', 'body', 'bayrib4')
        b.add(box(2 * w - 0.02, 0.022, 0.030, 0.002).at(0, y1 - 0.012, Z(d)), 'well', 'body', 'bayroof4')
    for y in (-0.14, -0.33):
        b.both(box(0.016, 0.026, d1 - d0 - 0.02, 0.002).at(w - 0.008, y, Z((d0 + d1) / 2)), 'well', 'body', 'baylong4')
    for x, y, r in ((0.150, -0.050, 0.009), (0.172, -0.062, 0.006), (-0.140, -0.052, 0.008)):
        b.add(tube([(x, y, Z(d0 + 0.02)), (x, y, Z(d0 + 0.5)), (x + 0.012, y - 0.01, Z(d0 + 0.8)), (x, y, Z(d1 - 0.02))], r, 8, 0.10), 'steel' if r < 0.007 else 'black', 'body')
    b.add(box(0.12, 0.09, 0.22, 0.008).at(-0.135, -0.090, Z(d0 + 0.34)), 'grey', 'body')
    b.add(box(0.10, 0.07, 0.16, 0.006).at(0.120, -0.075, Z(d1 - 0.30)), 'grey', 'body')


def build(b):
    hull(b)
    intake(b)
    nozzle(b)
