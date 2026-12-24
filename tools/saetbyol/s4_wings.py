"""샛별-4의 날개와 V자 꼬리날개: 고정된 상자, 에일러론, 플랩, 스포일러, 조종 꼬리날개, 뿌리의 턱받이, 큰 바퀴가 들어가는 주머니."""
import math
import numpy as np
import form
import s4_form as F
from s4_form import NOSE, HINGE, AIL, FLAPS, SPOIL
from hold import *
from parts import *
from foil import *
from scipy.interpolate import PchipInterpolator

W, T = form.WINGS['wing'], form.WINGS['tail']
X0 = 0.70                          # 날개 자리 x=0이 놓인 곳
far = lambda x: float(F.far(x))    # (그림에서 잰 자리를 넓힌 날개의 자리로)
Z = lambda d: NOSE - np.asarray(d, float)
# 큰 바퀴다리(자리는 s4_gear.py와 함께 씀): 위 축, 바퀴 축, 접는 방향은 안쪽
PIV = np.array([2.630, 0.0, NOSE - 7.500])
AXLE = np.array([2.630, -1.063, NOSE - 7.574])
WHEEL = np.array([2.866, -1.063, NOSE - 7.574])
HOLE = np.array([1.567, NOSE - 7.574])                       # 접힌 바퀴의 가운데(x, z)
ROUND = (0.408, 0.408)                                       # 바퀴 자리의 반폭(x, z)
SLOT = (1.885, 2.735, NOSE - 7.800, NOSE - 7.335)            # 다리 자리(x, z)


# ---------------------------------------------------------------- 주머니
_pd = [6.560, 6.590, 6.640, 6.720, 6.830, 6.970, 7.130, 7.330, 7.560, 7.800, 7.960, 8.100, 8.250, 8.400, 8.540, 8.650, 8.705, 8.722]
_pw = [0.030, 0.085, 0.145, 0.212, 0.278, 0.338, 0.385, 0.412, 0.418, 0.412, 0.392, 0.352, 0.292, 0.222, 0.150, 0.092, 0.058, 0.030]
_pb = [-0.150, -0.183, -0.218, -0.258, -0.297, -0.333, -0.360, -0.375, -0.379, -0.377, -0.371, -0.360, -0.344, -0.322, -0.296, -0.270, -0.250, -0.236]
_pt = [-0.090, -0.060, -0.040, -0.030, -0.020, -0.010, -0.010, -0.010, -0.010, -0.015, -0.030, -0.046, -0.078, -0.116, -0.154, -0.184, -0.200, -0.212]
_px = [1.625, 1.624, 1.620, 1.614, 1.605, 1.594, 1.582, 1.571, 1.567, 1.575, 1.592, 1.616, 1.650, 1.688, 1.722, 1.746, 1.757, 1.760]
_pf = [PchipInterpolator(_pd, v) for v in (_pw, _pb, _pt, _px)]


def pod_ring(d, n=60, a0=0.0, a1=360.0, off=0.0):
    """주머니의 고리(둥근 네모). 각 0은 위, 90은 바깥쪽(왼쪽), 180은 아래."""
    w, lo, hi, x = [float(f(d)) for f in _pf]
    e = float(np.interp(d, [6.56, 7.0, 7.9, 8.722], [2.2, 3.2, 3.2, 2.4]))
    t = np.radians(np.linspace(a0, a1, n + 1)[:-1] if a1 - a0 >= 360 else np.linspace(a0, a1, n))
    f = lambda v: np.sign(v) * np.abs(v) ** (2 / e)
    c, h = (lo + hi) / 2, (hi - lo) / 2
    return np.column_stack([x + (w + off) * f(np.sin(t)), c + (h + off) * f(np.cos(t)), np.full(len(t), NOSE - d)])


def cutters():
    r = prism_y(clip(oval(HOLE[0], HOLE[1], ROUND[0] - 0.004, ROUND[1], 4.5, 48), 0, SLOT[0] + 0.003, -1), -0.80, lambda z: np.interp(NOSE - z, [7.15, 7.60, 7.99], [0.020, -0.012, -0.078]))
    x0, x1, z0, z1 = SLOT
    s = prism_y([(x0 - 0.02, z0), (x1, z0), (x1, z1), (x0 - 0.02, z1)], -0.80, lambda z: np.interp(NOSE - z, [7.33, 7.60, 7.80], [0.056, 0.046, 0.012]))
    return r, s


def pods(b, wing):
    """안쪽 날개(바퀴 자리를 파낸 것), 주머니, 문짝 셋."""
    r, s = cutters()
    a, i1 = cut(wing, r, s)
    b.both(a, 'wing', 'wing_l', skin='wing')
    n = 72
    p = solid(loft([pod_ring(d, n) for d in np.unique(np.concatenate([_pd, np.linspace(6.97, 8.25, 14)]))], smooth=50))
    q, i2 = cut(p, r, s)
    b.both(q, 'skin_edge', 'wing_l', skin=None)                      # (주머니와 문짝은 동체의 짙은 색: 옆·앞·뒤 그림과 영상대로. 아래 그림에서만 주머니가 날개처럼 옅음)
    for w in (i1, i2):
        if w is not None:
            b.both(w, 'well', 'wing_l')
    # 안쪽 문짝(두 번 접힘): 주머니의 바닥
    f = under([wing, p])
    o = np.array(oval(HOLE[0], HOLE[1], ROUND[0] - 0.008, ROUND[1] - 0.004, 4.5, 120))
    m = HOLE[0] - 0.03
    for k, bone in ((1, 'mdoor_l'), (-1, 'mfold_l')):
        e = clip(o, 0, m - 0.0016 * k, -k)
        if k < 0:
            e = clip(e, 0, SLOT[0] - 0.003, -1)
        leaf(b, f, e, 0.014, 'skin_edge', 'well', bone, None, (m - 0.18 * k, HOLE[1]))
        x = m - 0.19 * k
        for z in np.linspace(HOLE[1] - 0.30, HOLE[1] + 0.30, 4):
            P = f(np.array([x - 0.15, x + 0.15]), np.array([z, z]), -0.020)
            b.both(bar(P[0], P[1], (0, 1, 0), 0.022, 0.016, 0.2), 'well', bone, 'drib%d' % round(np.linalg.norm(P[1] - P[0]) * 1e4))
    # 바깥 문짝: 날개 밑면을 따라가다 주머니의 옆벽을 덮음
    ds = np.linspace(7.337, 7.798, 9)
    O, I = [], []
    for d in ds:
        ring = pod_ring(d, 60, 90, 172)
        ring = ring[ring[:, 0] > SLOT[0] + 0.001]
        g = under_line(wing, d, np.linspace(SLOT[1] - 0.004, 2.02, 12))
        top = ring[ring[:, 1] < g[-1, 1] - 0.012]
        path = np.vstack([g[g[:, 0] > top[0, 0] + 0.012], top])
        L = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(path, axis=0), axis=1))])
        t = np.concatenate([np.linspace(0, L[-1] * 0.74, 7), np.linspace(L[-1] * 0.74, L[-1], 13)[1:]])
        path = np.stack([np.interp(t, L, path[:, j]) for j in range(3)], 1)
        dd = np.gradient(path[:, :2], axis=0)
        n_ = unit(np.stack([-dd[:, 1], dd[:, 0]], 1))
        n_ = np.where(n_[:, 1:2] * 1 > 0.0, -n_, n_)
        n_[n_[:, 0] < -0.2] *= -1
        O.append(path)
        I.append(path - np.column_stack([n_, np.zeros(len(n_))]) * 0.013)
    O, I = np.array(O), np.array(I)
    k = sheet(O)
    b.both(face_to(k, (0.2, -1, 0)), 'skin_edge', 'odoor_l', tag='one')
    rim = np.vstack([O[0], O[1:-1, -1], O[-1][::-1], O[1:-1, 0][::-1]])
    rin = np.vstack([I[0], I[1:-1, -1], I[-1][::-1], I[1:-1, 0][::-1]])
    j = face_to(sheet(I), (-0.2, 1, 0))
    b.both(j, 'well', 'odoor_l', tag='one')
    m_ = len(rim)
    e = Piece(np.vstack([rim, rin]), [(i, (i + 1) % m_, m_ + (i + 1) % m_, m_ + i) for i in range(m_)], 30)
    b.both(out_from(e, rim.mean(0)), 'well', 'odoor_l', tag='one')
    for q in (2, 5, 8, 10):
        P = I[1:-1, q]
        b.both(bar(P[0], P[-1], (0, 1, 0), 0.022, 0.018, 0.1), 'well', 'odoor_l')
    # 자리 속의 뼈대와 관
    y = lambda z: float(np.interp(NOSE - z, [7.15, 7.60, 7.99], [0.020, -0.012, -0.078]))
    for x in np.linspace(HOLE[0] - 0.27, HOLE[0] + 0.24, 4):
        z = np.linspace(HOLE[1] - 0.36, HOLE[1] + 0.36, 2)
        b.both(bar((x, y(z[0]), z[0]), (x, y(z[1]), z[1]), (0, -1, 0), 0.020, 0.022, 0.1), 'well', 'wing_l')
    for z in (HOLE[1] - 0.22, HOLE[1] + 0.02, HOLE[1] + 0.25):
        b.both(bar((HOLE[0] - 0.39, y(z), z), (HOLE[0] + 0.36, y(z), z), (0, -1, 0), 0.016, 0.030, 0.1), 'well', 'wing_l')
    for x in (2.02, 2.20, 2.38):
        b.both(box(0.016, 0.10, 0.030, 0.002).at(x, -0.030, SLOT[2] + 0.012), 'well', 'wing_l', 'slotrib4')
        b.both(box(0.016, 0.10, 0.030, 0.002).at(x, -0.030, SLOT[3] - 0.012), 'well', 'wing_l', 'slotrib4')
    for dz, r_, m__ in ((0.045, 0.0085, 'steel'), (0.075, 0.0065, 'black'), (0.100, 0.0065, 'black')):
        z = SLOT[2] + dz
        b.both(tube([(2.70, 0.004, z), (2.30, 0.006, z + 0.01), (1.95, -0.002, z), (1.70, -0.055, z - 0.05), (1.38, -0.055, z - 0.06)], r_, 8, 0.10), m__, 'wing_l')
    b.both(box(0.12, 0.05, 0.10, 0.006).at(1.42, -0.055, HOLE[1] + 0.27), 'grey', 'wing_l')


def under_line(p, d, xs):
    """날개 덩어리를 아래에서 본 점들(자리 d, x마다)."""
    global _UL
    if _UL is None:
        _UL = under([p])
    return _UL(np.asarray(xs), np.full(len(xs), NOSE - d))


_UL = None


# ---------------------------------------------------------------- 날개
def wing(b):
    H, (a0, a1), (f0, f1) = HINGE['wing'], AIL, (FLAPS[0][0], FLAPS[1][1])
    F0 = f0 + 0.56                                        # 플랩이 시작되는 자리(그 안쪽은 고정)
    st = 0.42
    pods(b, box_(W, spread(0.10, f0, 0.20), 1.0, 1.0, 40))
    lo, hi = SPOIL
    dip = (np.array([lo, lo + 0.0002, lo + 0.03, 0.5 * (lo + hi), hi - 0.03, hi - 0.0002, hi]), lambda c: np.where((c > lo + 0.0001) & (c < hi - 0.0001), 0.016, 0.0))
    put = lambda p, bone='wing_l': b.both(p, 'wing', bone, skin='wing')
    put(box_(W, spread(f0, F0, st), 1.0, 1.0, 34, dip))
    put(box_(W, spread(F0, f1, st), lo, 0.700))
    put(box_(W, spread(f1, a0, st), 1.0, 1.0, 34))
    put(box_(W, spread(a0, a1, st), H, H))
    put(box_(W, tipx(W, a1, 0.36), 1.0, 1.0, 34))
    # 스포일러 둘과 그 사이, 플랩, 에일러론
    c = np.linspace(0, 1, 7)
    for (p, q), bone, e in (((FLAPS[0][0], FLAPS[0][1]), 'spoil_l', 0.003), ((FLAPS[1][0], FLAPS[1][1]), 'spoil_l', 0.003), ((FLAPS[0][1], FLAPS[1][0]), 'wing_l', 0.0)):
        xs = spread(p + e, q - e, st)
        k = [lo + (0.0036 / W.c(x) if e else 0) + c * (hi - lo - (0.0036 / W.c(x) if e else 0)) for x in xs]
        put(shell(np.array([W.at(x, q_, 1, 0.0) for x, q_ in zip(xs, k)]), np.array([W.at(x, q_, 1, -0.011 + 0.009 * c ** 4) for x, q_ in zip(xs, k)]), 30), bone)
    put(rear(W, spread(F0 + 0.004, f1 - 0.004, st), 0.700, (hi, 0.013)), 'flap_l')
    put(rear(W, spread(a0 + 0.004, a1 - 0.004, st), H), 'ail_l')
    lip(b, W, spread(a0 + 0.002, a1 - 0.002, st), H - 0.004, 0.026, 1, 'wing', 'wing', 'wing_l')
    lip(b, W, spread(F0 + 0.002, f1 - 0.002, st), 0.696, 0.022, -1, 'wing', 'wing', 'wing_l')
    root(b)
    trim(b)


def cuff(w, X, e0, n=26):
    """뿌리를 감싸는 동체색 턱받이의 고리: 자리 X에서 날개 겉에서 e0만큼 띄움(뒷전은 뒤로 늘림)."""
    c = front(n)
    c = np.concatenate([c[:-1], [0.97, 1.0]])
    up, nu = w.near(np.full(len(c), X), c, 1)
    lo, nl = w.near(np.full(len(c), X), c, -1)
    up, lo = up + nu * e0, lo + nl * e0
    k = w.at(X, 1.0, 1) + w.B * e0 * 1.3
    head = w.at(X, 0.0, 1) - w.B * e0
    up[0] = lo[0] = head
    h = np.linalg.norm(w.at(X, 0.97, 1) - w.at(X, 0.97, -1)) / 2 + e0 * 0.55
    return np.vstack([k + w.N * h * 0.35, up[-2:0:-1], head[None], lo[1:-1], k - w.N * h * 0.35])


def root(b):
    xs = [0.275, 0.274, 0.262, 0.240, 0.210, 0.180, 0.150, 0.125, 0.105, 0.085]
    R = [cuff(W, x, 0.0004 if i == 0 else 0.012 + 0.115 * (max(0.0, 0.274 - x) / 0.19) ** 2.2) for i, x in enumerate(xs)]
    b.both(solid(loft(R, smooth=42)), 'skin_edge', 'body', skin=None)
    P = cuff(W, 0.2745, 0.0060)
    b.both(sweep(P, circle(0.0065, 6), closed=True, up=(1, 0, 0), smooth=60), 'gap', 'body')           # 고무 테


def trim(b):
    """날개의 작은 것들: 끝의 등과 방전침, 점검창, 경첩 덮개, 아래의 흰 지느러미."""
    up, lo = skin_of(W, 1), skin_of(W, -1)
    c = lambda x, m: m / float(W.c(x))
    # 끝: 붉은 등과 푸른 등, 작은 흰 등
    x = W.L - 0.020
    for sd, m in ((1, 'navred'), (-1, 'navgreen')):
        q = ball(1.0, 22, 12)
        q.co = q.co * [0.020, 0.024, 0.052]
        b.add(q.at(*(W.at(x, 0.10, 1) * [sd, 1, 1] * [1, 0.5, 1] + W.at(x, 0.10, -1) * [0, 0.5, 0])), m, 'wing_l' if sd > 0 else 'wing_r')
    b.both(box(0.012, 0.016, 0.075, 0.004).at(*((W.at(x + 0.012, 0.52, 1) + W.at(x + 0.012, 0.52, -1)) / 2)), 'white', 'wing_l')
    for x in (far(13.42), far(13.06)):
        wick(b, (W.at(x, 0.995, 1) + W.at(x, 0.995, -1)) / 2, (0.0, -0.05, -1), 0.24)
    for x in (far(10.95), far(9.6), far(8.2)):
        wick(b, (W.at(x, 0.995, 1) + W.at(x, 0.995, -1)) / 2, (0.0, -0.05, -1), 0.15, 'ail_l')
    # 윗면의 점검창(뿌리 판 속의 둘, 플랩 안쪽의 하나, 바깥의 하나)
    for X, cc, hx, hc, n, sc in ((2.30, 0.37, 0.090, 0.060, 5, 8), (1.20, 0.355, 0.090, 0.060, 5, 8), (1.70, 0.775, 0.150, 0.118, 6, 16), (11.95, 0.42, 0.11, 0.11, 5, 12)):
        patch(b, up, oval(far(X - X0), cc, hx, hc * 1.0, n, 60), mat='wing_edge', bone='wing_l', screws=sc, step=0.02, inset=0.018 / 1.9)
    # 아랫면의 점검창
    for X, c0, c1, x0, x1, sc in ((11.90, 0.34, 0.61, 11.70, 12.10, 16), (8.32, 0.35, 0.54, 8.12, 8.53, 14), (3.00, 0.28, 0.50, 2.81, 3.19, 16), (2.33, 0.25, 0.51, 1.94, 2.72, 22)):
        patch(b, lo, oval(far(X - X0), (c0 + c1) / 2, (x1 - x0) / 2, (c1 - c0) / 2, 7, 60), mat='wing_edge', bone='wing_l', screws=sc, step=0.02, inset=0.012)
    # 경첩 자리의 덮개: 스포일러의 앞(위), 플랩과 에일러론(아래)
    for X in (3.25, 4.45, 5.45, 6.70):
        x = far(X - X0)
        patch(b, up, [(x - 0.045, SPOIL[0] - 0.003), (x + 0.045, SPOIL[0] - 0.003), (x + 0.028, SPOIL[0] + 0.021), (x - 0.028, SPOIL[0] + 0.021)], h=0.0045, mat='wing_edge', bone='wing_l', gap=0.0030, step=0.02)
    for X, bone in ((3.55, 'wing_l'), (4.85, 'wing_l'), (6.05, 'wing_l'), (7.00, 'wing_l'), (8.30, 'wing_l'), (9.75, 'wing_l'), (11.35, 'wing_l')):
        x = far(X - X0)
        h = HINGE['wing'] if X > 7.5 else 0.700
        k = float(W.c(x))
        q = ball(1.0, 24, 14)
        q.co = q.co * [0.036, 0.030, 0.165 if X < 7.5 else 0.115]
        q.co[:, 0] *= 1 - 0.55 * np.clip(-q.co[:, 2] / 0.165, 0, 1)
        b.both(q.at(*W.at(x, h - 0.030, -1, -0.004)), 'wing_edge', bone)
    # 아래의 흰 지느러미
    r = W.at(far(5.15), 0.62, -1) + [0, 0.01, 0]
    b.both(blade(r + [0, 0, 0.42], (0, -1, 0), (0, 0, -1), 0.37, 0.20, 0.36, 0.215, 0.075, 26, 5, 0.18), 'white', 'wing_l')
    b.both(prism(slot2(0.055, 0.47), 0.008, b=0.0025).mat3(rot('x', 90)).at(*(r + [0, -0.012, 0.235])), 'white', 'wing_l')


# ---------------------------------------------------------------- 꼬리날개
def tail(b):
    H = HINGE['tail']
    put = lambda p, bone='body': b.both(p, 'skin', bone, skin='tailw')
    a, m, e = 0.30, 1.72, 3.66
    put(box_(T, spread(0.0, a, 0.3), 1.0, 1.0, 26))
    put(box_(T, spread(a, e, 0.34), H, H, 26))
    put(box_(T, tipx(T, e, 0.2), 1.0, 1.0, 26))
    put(rear(T, spread(a + 0.004, m - 0.002, 0.36), H), 'rud_l')
    put(rear(T, spread(m + 0.002, e - 0.004, 0.36), H + 0.010), 'rud_l')
    lip(b, T, spread(a + 0.002, e - 0.002, 0.36), H - 0.004, 0.022, 1, 'tailw', 'skin', 'body')
    lip(b, T, spread(a + 0.002, e - 0.002, 0.36), H - 0.004, 0.022, -1, 'tailw', 'skin', 'body')
    up, lo = skin_of(T, 1), skin_of(T, -1)
    for x in (0.90, 1.55, 2.35, 3.15):
        for f in (up, lo):
            patch(b, f, [(x - 0.028, H - 0.052), (x + 0.028, H - 0.052), (x + 0.028, H + 0.004), (x - 0.028, H + 0.004)], h=0.004, mat='skin_edge', gap=0.0028, step=0.02)
            q = Piece(np.array([f(x + s * 0.011, H + 0.030 * k, 0.0012) for s, k in ((-1, 0), (1, 0), (1, 1), (-1, 1))]), [(0, 1, 2, 3)], 20)
            b.both(face_to(q, normal(f, np.array([x]), np.array([H]))[0]), 'gap', 'body', tag='flat')
    patch(b, lo, oval(1.60, 0.43, 0.115, 0.085, 7, 40), screws=10, inset=0.012, step=0.02)
    # 끝: 앞으로 뻗은 막대, 방전침 둘, 등
    x = 3.42
    p = (T.at(x, 0.02, 1) + T.at(x, 0.02, -1)) / 2
    b.both(lathe([(0.0, -0.06), (0.011, -0.06), (0.011, 0.24), (0.0075, 0.26), (0.0070, 0.27)], 14, smooth=40).mat3(look((0, 0, 1))).at(*p), 'steel_dark', 'body')
    b.both(lathe([(0.0070, 0.27), (0.0070, 0.49), (0.0035, 0.505), (0.0, 0.507)], 14, smooth=40).mat3(look((0, 0, 1))).at(*p), 'white', 'body')
    for x, bone in ((3.72, 'body'), (3.40, 'rud_l')):
        wick(b, (T.at(x, 0.993, 1) + T.at(x, 0.993, -1)) / 2, (0.0, -0.02, -1), 0.27, bone, 'steel')
    q = ball(1.0, 18, 10)
    q.co = q.co * [0.014, 0.014, 0.030]
    b.both(q.at(*((T.at(T.L - 0.006, 0.66, 1) + T.at(T.L - 0.006, 0.66, -1)) / 2)), 'lampwhite', 'body')
    boat(b)
    strakes(b)


def boat(b):
    """꼬리날개 뿌리를 감싸는 배 모양 덮개: 앞은 둥글고 뒤는 뾰족하며 끝이 흼."""
    d = np.array([11.800, 11.808, 11.835, 11.885, 11.96, 12.08, 12.25, 12.50, 12.80, 13.05, 13.25, 13.38, 13.455, 13.485])
    r = np.array([0.000, 0.034, 0.066, 0.100, 0.128, 0.150, 0.165, 0.171, 0.161, 0.137, 0.106, 0.076, 0.049, 0.036])
    X = np.interp(d, [11.8, 12.3, 13.1, 13.5], [0.722, 0.725, 0.680, 0.655])
    Y = np.interp(d, [11.8, 12.3, 12.9, 13.5], [0.375, 0.362, 0.362, 0.372])
    a = np.linspace(0, 2 * math.pi, 41)[:-1]
    u, v = np.array([math.cos(math.radians(48)), math.sin(math.radians(48)), 0]), np.array([-math.sin(math.radians(48)), math.cos(math.radians(48)), 0])
    R = [np.array([x, y, NOSE - q]) + np.outer(np.cos(a) * k * 1.05, u) + np.outer(np.sin(a) * k * 0.92, v) for q, k, x, y in zip(d, r, X, Y)]
    b.both(solid(weld(loft(R, smooth=50), 1e-6)), 'skin_edge', 'body')
    c = np.array([X[-1], Y[-1], NOSE - d[-1]])
    b.both(lathe([(0.0, -0.01), (0.034, -0.01), (0.034, 0.004), (0.028, 0.020), (0.014, 0.034), (0.0, 0.038)], 22, smooth=60).mat3(look((0, 0, -1))).at(*c), 'white', 'body')


def strakes(b):
    """꼬리 밑의 벌어진 지느러미 둘."""
    P = [(11.560, -0.130), (12.965, 0.165), (12.955, -0.100), (12.900, -0.160), (11.930, -0.450), (11.880, -0.445)]
    a = math.radians(28)
    q = round2([(-x, y) for x, y in P], [0, 0, 0.05, 0.04, 0.03, 0.03], 5)
    p = prism(q, 0.026, b=0.0075, seg=2)
    # (판은 z가 두께: 앞뒤를 z로, 높이는 벌어진 방향으로)
    k = np.column_stack([p.co[:, 2], p.co[:, 1], p.co[:, 0]])
    y0 = np.interp(-k[:, 2], [11.56, 12.965], [-0.130, 0.165])
    h = k[:, 1] - y0
    x0 = np.interp(-k[:, 2], [11.56, 12.965], [0.560, 0.545])
    co = np.column_stack([x0 - h * math.sin(a) / math.cos(a) + k[:, 0] * math.cos(a), y0 + h + k[:, 0] * math.sin(a), k[:, 2] + NOSE])
    b.both(solid(Piece(co, p.faces, 30)), 'skin_edge', 'body')
    L = [(np.interp(d, [11.56, 12.965], [0.560, 0.545]), np.interp(d, [11.56, 12.965], [-0.130, 0.165]) + 0.004, NOSE - d) for d in np.linspace(11.66, 12.93, 8)]
    b.both(sweep(L, rrect(0.075, 0.020, 0.006, 2), up=(math.sin(a), 1, 0), smooth=40), 'skin_edge', 'body')


def build(b):
    wing(b)
    tail(b)
