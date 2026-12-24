"""샛별-9의 날개, V자 꼬리날개, 배 밑의 지느러미."""
import math
import numpy as np
import form
import s9_form as F
from s9_form import NOSE, HINGE, AIL, FLAPS
from hold import *
from parts import *
from foil import *
from scipy.interpolate import PchipInterpolator

W, T, V = form.WINGS['wing'], form.WINGS['tail'], form.WINGS['fin']
X0 = float(W.o[0])
Z = lambda d: NOSE - np.asarray(d, float)
of = lambda X: (X - X0) / W.X[0]                                                 # 가운데에서 잰 거리를 날개를 따라 간 길이로


def cuff(w, x, e0, fore, aft, n=28):
    """뿌리를 감싸는 턱받이의 고리: 날개 겉에서 e0만큼 띄우고, 앞전은 fore, 뒷전은 aft만큼 더 나감."""
    c = np.concatenate([front(n)[:-1], [0.97, 1.0]])
    up, nu = w.near(np.full(len(c), x), c, 1)
    lo, nl = w.near(np.full(len(c), x), c, -1)
    k = np.clip(1 - c / 0.35, 0, 1) ** 2
    up, lo = up + nu * e0 - np.outer(k * fore, w.B) * np.linspace(1, 1, len(c))[:, None], lo + nl * e0 - np.outer(k * fore, w.B)
    m = w.at(x, 1.0, 1) + w.B * (aft + 0.001)
    head = w.at(x, 0.0, 1) - w.B * (e0 + fore)
    up[0] = lo[0] = head
    h = np.linalg.norm(w.at(x, 0.97, 1) - w.at(x, 0.97, -1)) / 2 + e0 * 0.45
    return np.vstack([m + w.N * h * 0.35, up[-2:0:-1], head[None], lo[1:-1], m - w.N * h * 0.35])


def fairing(b, f, u, v0, v1, w0, w1, h, bone, both=True):
    """윗면의 길쭉한 덮개: 앞이 둥글고 뒤로 좁아짐. u: 날개를 따라, v0..v1: 코드 비율."""
    R = []
    for s, k, e in ((0.0, 0.55, 0.02), (0.015, 0.78, 0.45), (0.05, 0.94, 0.82), (0.12, 1.0, 1.0), (0.5, 1.0, 1.0), (0.9, 1.0, 0.92), (0.985, 0.97, 0.86), (1.0, 0.90, 0.72)):
        a = np.linspace(0, math.pi, 13)
        g = lambda t: np.sign(t) * np.abs(t) ** 0.42
        wd = (w0 + (w1 - w0) * s) * k / 2
        v = v0 + (v1 - v0) * s
        R.append(f(u + wd * g(np.cos(a)), np.full(13, v), -0.004 + (h * e + 0.004) * np.sin(a) ** 0.42))
    p = sheet(np.array(R), False, 40)
    n = normal(f, np.array([u]), np.array([(v0 + v1) / 2]))[0]
    face_to(p, n)
    end = [face_to(Piece(R[i], [tuple(range(13))], 30), d) for i, d in ((-1, (0, 0, -1)), (0, (0, 0, 1)))]
    put = b.both if both else b.add
    put(p, 'skin_edge', bone)
    for q in end:
        put(q, 'skin_edge', bone, tag='one')


def blister(b, f, u, v, hu, hv, h, bone, n=2.6, both=True, flange=0.030, screws=26, mat='skin_edge', pw=2.2):
    """겉면의 둥근 혹과 둘레의 나사 테."""
    k = 56
    R = []
    for s in (1.0, 0.985, 0.95, 0.89, 0.80, 0.68, 0.53, 0.36, 0.18):
        q = oval(u, v, hu * s, hv * s, n, k)
        R.append(f(q[:, 0], q[:, 1], h * (1 - s ** pw) ** 0.62))
    c = f(np.array([u]), np.array([v]), h)
    co = np.vstack(R + [c])
    m = len(R)
    fs = [(i * k + j, i * k + (j + 1) % k, (i + 1) * k + (j + 1) % k, (i + 1) * k + j) for i in range(m - 1) for j in range(k)] + [((m - 1) * k + j, (m - 1) * k + (j + 1) % k, m * k) for j in range(k)]
    p = face_to(Piece(co, fs, 50), normal(f, np.array([u]), np.array([v]))[0])
    put = b.both if both else b.add
    put(p, mat, bone)
    if flange:
        r = hv / hu
        o = lambda e: oval(u, v, hu + e, hv + e * r, n, k)
        A = [(flange + 0.0016, -0.001), (flange, 0.0026), (-0.004, 0.0026)]
        q = np.array([np.vstack([w_, w_[:1]]) for w_ in (f(o(e)[:, 0], o(e)[:, 1], z) for e, z in A)])
        put(face_to(sheet(q, False, 36), normal(f, np.array([u]), np.array([v]))[0]), mat, bone, tag='one')
        s = oval(u, v, hu + flange * 0.5, hv + flange * 0.5 * r, n, screws)
        P, N = f(s[:, 0], s[:, 1], 0.0024), normal(f, s[:, 0], s[:, 1])
        for sd in (1, -1) if both else (1,):
            b.rivets(list(P * [sd, 1, 1]), N * [sd, 1, 1], 0.0052, 0.0014, 'skin_rivet', bone)


def wing(b):
    H, (a0, a1) = HINGE['wing'], AIL
    (f0, f1), (f2, f3) = FLAPS
    st = 0.44
    put = lambda p, bone='wing_l': b.both(p, 'skin', bone, skin='wing')
    put(box_(W, spread(0.0, f0, 0.2), 1.0, 1.0, 38))
    put(box_(W, spread(f0, f3, st), H, H, 32))
    put(box_(W, spread(f3, a0, 0.1), 1.0, 1.0, 32))
    put(box_(W, spread(a0, a1, st), H, H, 32))
    put(box_(W, tipx(W, a1, 0.25), 1.0, 1.0, 34))
    put(rear(W, spread(f0 + 0.004, f1 - 0.001, st), H), 'flap_l')
    put(rear(W, spread(f2 + 0.001, f3 - 0.004, st), H), 'flap_l')
    put(rear(W, spread(a0 + 0.004, a1 - 0.004, st), H), 'ail_l')
    for p, q in ((f0, f3), (a0, a1)):
        for sd in (1, -1):
            lip(b, W, spread(p + 0.002, q - 0.002, st), H - 0.004, 0.018, sd, 'wing', 'skin', 'wing_l')
    # 뿌리의 턱받이
    xs = np.array([0.136, 0.135, 0.120, 0.100, 0.078, 0.055, 0.030, 0.005, -0.020])
    k = np.maximum(0.0, 0.135 - xs) / 0.155
    R = [cuff(W, x, 0.0004 if i == 0 else 0.0060 + 0.085 * t ** 2.0, 0.40 * t ** 2.4, 0.004 + 0.20 * t ** 2.4) for i, (x, t) in enumerate(zip(xs, k))]
    b.both(solid(loft(R, smooth=42)), 'skin_edge', 'body')
    trim(b)


def trim(b):
    up, lo = skin_of(W, 1), skin_of(W, -1)
    H = HINGE['wing']
    cw = lambda X: float(W.c(of(X)))
    # 앞전의 어두운 네모
    x = of(2.115)
    for bone, X in (('wing_l', 2.115),):
        x = of(X)
        c = np.array([0.034, 0.022, 0.013, 0.006, 0.0018, 0.0002])
        R = np.vstack([np.array([W.near(x + e, q, 1, 0.0018)[0] for q in c])[None] for e in (-0.065, 0.065)])
        L = np.vstack([np.array([W.near(x + e, q, -1, 0.0018)[0] for q in c[::-1]])[None] for e in (-0.065, 0.065)])
        p = sheet(np.concatenate([R, L], 1), False, 60)
        b.both(face_to(p, (0, 0, 1)), 'panel', bone, tag='one')
    # 날개 끝의 등: 앞 귀퉁이와 뒤 귀퉁이
    x = W.L - 0.055
    for sd, m in ((1, 'navred'), (-1, 'navgreen')):
        q = ball(1.0, 24, 14)
        q.co = q.co * [0.050, 0.026, 0.085]
        c = (W.at(x, 0.085, 1) + W.at(x, 0.085, -1)) / 2
        b.add(q.at(*(c * [sd, 1, 1])), m, 'wing_l' if sd > 0 else 'wing_r')
        q = ball(1.0, 16, 10)
        q.co = q.co * [0.012, 0.012, 0.026]
        c = (W.at(W.L - 0.004, 0.84, 1) + W.at(W.L - 0.004, 0.84, -1)) / 2
        b.add(q.at(*(c * [sd, 1, 1])), 'navred' if sd > 0 else 'lampwhite', 'wing_l' if sd > 0 else 'wing_r')
    for X, bone in ((9.10, 'ail_l'), (8.10, 'ail_l'), (6.60, 'ail_l'), (10.22, 'wing_l')):
        x = of(X)
        wick(b, (W.at(x, 0.995, 1) + W.at(x, 0.995, -1)) / 2, (0.0, -0.06, -1), 0.17, bone)
    # 윗면의 덮개 둘과 점검창
    for X in (1.92, 4.66):
        x = of(X)
        patch(b, up, oval(x, 0.625, 0.112, 0.105, 7, 40), h=0.0028, bone='wing_l', screws=14, inset=0.012, step=0.02)
        fairing(b, up, x, 0.545, 0.915, 0.110, 0.080, 0.060, 'wing_l')
    for X, c, hx, hz, n in ((3.16, 0.40, 0.110, 0.095, 4), (1.10, 0.37, 0.190, 0.115, 8)):
        patch(b, up, oval(of(X), c, hx, hz / cw(X), n, 60), bone='wing_l', screws=14, step=0.02, inset=0.013)
    # 에일러론의 경첩 판(윗면)
    for X in (6.35, 7.62, 8.83):
        x = of(X)
        patch(b, up, [(x - 0.030, H - 0.055), (x + 0.030, H - 0.055), (x + 0.030, H + 0.018), (x - 0.030, H + 0.018)], h=0.0042, bone='wing_l', gap=0.0028, step=0.02)
    # 아랫면: 경첩을 덮는 지느러미 셋, 점검창, 뿌리의 혹
    for X, k in ((5.02, 1.10), (6.83, 1.0), (8.74, 0.92)):
        x = of(X)
        r = W.at(x, 0.42, -1) + [0, 0.020, 0]
        b.both(blade(r, (0, -1, 0), (0, 0, -1), 0.47 * k, 0.27 * k, 0.165 * k, 0.075, 0.135, 26, 6, 0.30), 'skin_edge', 'wing_l')
        patch(b, lo, oval(x, 0.60, 0.052, 0.265 * k / cw(X), 3, 40), h=0.0024, bone='wing_l', gap=0.0032, step=0.02)
    for X, c, hx, hz, n, sc in ((7.73, 0.38, 0.180, 0.083, 3.2, 14), (6.29, 0.38, 0.355, 0.145, 3.4, 22)):
        patch(b, lo, oval(of(X), c, hx, hz / cw(X), n, 72), bone='wing_l', screws=sc, step=0.025, inset=0.018)
    blister(b, lo, of(0.835), 0.365, 0.185, 0.330 / cw(0.84), 0.082, 'wing_l', 3.0)
    for X in (4.35, 3.55, 3.05):
        x = of(X)
        patch(b, lo, oval(x, H - 0.052, 0.040, 0.034, 6, 30), h=0.003, bone='wing_l', gap=0.0030, screws=4, inset=0.010, step=0.02)


def seam(h, w, side, cs, lo=-0.1, hi=0.7):
    """날개의 겉이 동체 h의 겉과 만나는 점들(코드 비율 cs마다)."""
    out = []
    xs = np.linspace(max(lo, 0.0), hi, 141)
    for c in cs:
        P = w.at(xs, np.full(len(xs), c), side)
        ins = h.half(P[:, 1], NOSE - P[:, 2]) - np.abs(P[:, 0]) if w.o[0] else h.bot(NOSE - P[:, 2]) * -1 + P[:, 1]
        k = int(np.argmax(ins < 0))
        if ins[k] >= 0:
            k = 1
        k = max(k, 1)
        t = ins[k - 1] / (ins[k - 1] - ins[k]) if ins[k - 1] > 0 else 0.0
        out.append(P[k - 1] + (P[k] - P[k - 1]) * t)
    return np.array(out)


def bead(b, w, both, r=0.0075, c1=0.985):
    """날개 뿌리와 동체 사이를 메운 고무 줄."""
    h = form.HULLS['rear'] if NOSE - w.o[2] > F.CUT else form.HULLS['front']
    c = np.concatenate([[0.0004], front(24)[2:]]) * c1
    P = np.vstack([seam(h, w, 1, c[::-1]), seam(h, w, -1, c[1:])])
    p = sweep(P, circle(r, 7), closed=True, up=(0, 1, 0.01), smooth=70)
    (b.both if both else b.add)(p, 'gap', 'body')


def tail(b):
    H = HINGE['tail']
    put = lambda p, bone='body': b.both(p, 'skin', bone, skin='tailw')
    a, m, e = 0.20, 2.03, 3.145
    put(box_(T, spread(0.0, a, 0.3), 1.0, 1.0, 26))
    put(box_(T, spread(a, e, 0.36), H, H, 26))
    put(box_(T, tipx(T, e, 0.2), 1.0, 1.0, 26))
    put(rear(T, spread(a + 0.004, m - 0.002, 0.40), H), 'rud_l')
    put(rear(T, spread(m + 0.002, e - 0.004, 0.40), H), 'rud_l')
    for sd in (1, -1):
        lip(b, T, spread(a + 0.002, e - 0.002, 0.36), H - 0.004, 0.018, sd, 'tailw', 'skin', 'body')
    lo, up = skin_of(T, -1), skin_of(T, 1)
    for x in (0.70, 2.15):
        k = float(T.c(x))
        q = ball(1.0, 26, 16)
        q.co = q.co * [0.030, 0.036, 0.180]
        q.co[:, 0] *= 1 - 0.45 * np.clip(-q.co[:, 2] / 0.18, 0, 1)
        A = np.stack([T.X, -T.N, -T.B], 1)
        c = T.at(x, H - 0.045 / k, -1)
        b.both(q.mat3(A).at(*(c - T.N * 0.030)), 'skin_edge', 'body')
        b.both(solid(loft([(c + T.X * u + T.N * 0.02 + T.B * (v * 0.11)) for u, v in ()] or [np.array([c + T.X * u * s + T.B * v * 0.115 + T.N * o for u, v in circle(1.0, 16)]) for s, o in ((0.010, 0.02), (0.011, -0.03))], smooth=40)), 'skin_edge', 'body')
    for x, w in ((1.32, 0.030), (2.02, 0.026), (2.72, 0.024)):
        for f in (up, lo):
            patch(b, f, [(x - w, H - 0.050), (x + w, H - 0.050), (x + w, H + 0.020), (x - w, H + 0.020)], h=0.0036, gap=0.0028, step=0.02)
    patch(b, up, oval(0.62, 0.36, 0.11, 0.085, 6, 40), screws=10, inset=0.012, step=0.02)
    for x, bone in ((3.32, 'body'), (2.90, 'rud_l'), (2.35, 'rud_l')):
        wick(b, (T.at(x, 0.993, 1) + T.at(x, 0.993, -1)) / 2, (0.0, 0.0, -1), 0.17, bone)
    q = ball(1.0, 16, 10)
    q.co = q.co * [0.012, 0.014, 0.028]
    b.both(q.at(*((T.at(T.L - 0.006, 0.60, 1) + T.at(T.L - 0.006, 0.60, -1)) / 2)), 'lampwhite', 'body')
    bead(b, T, True)


def fin(b):
    """배 밑의 지느러미와 방향타."""
    H = HINGE['fin']
    put = lambda p, bone='body': b.add(p, 'skin', bone, skin='fin')
    a, e = 0.150, 0.80
    put(box_(V, spread(0.0, a, 0.2), 1.0, 1.0, 26))
    put(box_(V, spread(a, e, 0.2), H, H, 26))
    put(box_(V, tipx(V, e, 0.1), 0.9999, 0.9999, 26))
    put(rear(V, spread(a + 0.004, e - 0.004, 0.2), H), 'vrud')
    for sd in (1, -1):
        c = np.linspace(0, 1, 4)
        xs = spread(a + 0.002, e - 0.002, 0.2)
        O = np.array([V.at(x, H - 0.004 + 0.018 / V.c(x) * c, sd, 0.0004) for x in xs])
        I = np.array([V.at(x, H - 0.004 + 0.018 / V.c(x) * c, sd, -0.0016) for x in xs])
        b.add(shell(O, I, 30), 'skin', 'body', skin='fin')
    for sd in (1, -1):
        q = ball(1.0, 26, 16)
        q.co = q.co * [0.030, 0.036, 0.185]
        x = 0.490
        c = V.at(x, H - 0.03, sd)
        b.add(q.at(*(c + [sd * 0.012, 0, 0])), 'skin_edge', 'body')
        f = skin_of(V, sd)
        patch(b, f, [(0.655, H - 0.055), (0.715, H - 0.055), (0.715, H + 0.03), (0.655, H + 0.03)], h=0.0036, both=False, gap=0.0030, step=0.02)
        patch(b, f, [(0.165, H - 0.055), (0.205, H - 0.055), (0.205, H + 0.03), (0.165, H + 0.03)], h=0.0036, both=False, gap=0.0030, step=0.02)
    b.add(blade(V.at(V.L - 0.012, 0.36, 1) * [0, 1, 1], (0, -1, 0), (0, 0, -1), 0.13, 0.05, 0.058, 0.03, 0.22, 20, 4, 0.3), 'steel_dark', 'body')
    for x in (0.60, 0.72):
        wick(b, (V.at(x, 0.993, 1) + V.at(x, 0.993, -1)) / 2, (0.0, 0.0, -1), 0.13, 'vrud', both=False)
    bead(b, V, False)


def build(b):
    wing(b)
    tail(b)
    fin(b)
