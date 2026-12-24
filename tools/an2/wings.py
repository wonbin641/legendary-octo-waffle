"""두 겹 날개: 쇠판 앞전과 천을 씌운 뒤쪽, 슬랫, 플랩과 에일러론, 날개 사이 기둥과 줄, 동체와 만나는 곳."""
import math
import numpy as np
import form
from form import UP, LO, TP, RIB, HINGE, FLAP, SPAR
from hold import *

GAP = 0.012                        # 조종면 앞의 틈


def sag(name, x, zeta, k=1.0):
    """갈비뼈 사이에서 천이 처진 깊이."""
    x, zeta = np.broadcast_arrays(np.asarray(x, float), np.asarray(zeta, float))
    H = HINGE[name]
    ctl = zeta > H
    p = np.where(ctl, RIB[name] / 2, RIB[name])
    f = np.mod((x - 1.20) / p, 1.0)
    d = (1 - (2 * f - 1) ** 2) * np.where(ctl, 0.0026, 0.0058)
    g = np.where(ctl, form.smooth(H + 0.05, H + 0.13, zeta), form.smooth(SPAR[name] + 0.01, SPAR[name] + 0.12, zeta) * form.smooth(H, H - 0.09, zeta))
    if name == 'UP':               # 기름통 자리는 쇠판
        g = g * np.where(ctl, 1.0, 1 - (form.smooth(1.40, 1.50, x) - form.smooth(4.50, 4.60, x)) * form.smooth(1.42, 1.32, zeta))
    return d * g * k


def stations(name, a, b):
    """갈비뼈마다, 그리고 그 사이를 넷으로 나눈 자리."""
    p = RIB[name]
    k0, k1 = math.floor((a - 1.20) / p) - 1, math.ceil((b - 1.20) / p) + 1
    x = [1.20 + p * (k + f) for k in range(k0, k1) for f in (0.0, 0.07, 0.28, 0.5, 0.72, 0.93)]
    return np.array([a] + [v for v in x if a + 0.012 < v < b - 0.012] + [b])


def meet(w, z, side):
    """뿌리의 첫 단면이 끝나는 x: 동체의 굽은 옆면보다 28 mm 안쪽(평평하게 자르면 동체 속으로 10 cm 넘게 들어와 열린 문으로 보임)."""
    x = np.full(len(z), w.x0)
    for _ in range(3):
        x = np.array([max(w.x0, form.half(Z, y) - 0.028) for _, y, Z in w.at(x, z, side)])
    return x


def panel(name, xs, z0, z1, n=17, k=1.0, root=False):
    """날개 한 구간의 닫힌 덩어리: 자리 x마다 zeta z0(None이면 앞전)부터 z1(None이면 뒷전)까지. root: 첫 단면은 동체의 옆면을 따라 끝남."""
    w = form.WINGS[name]
    R = []
    if root:
        xs = np.concatenate([xs[:1], xs[xs > 0.97]])
    for i, x in enumerate(xs):
        a, e = w.edges(x)
        a = a if z0 is None else z0
        e = e if z1 is None else min(z1, e)
        if z0 is None:
            t = np.linspace(0, 1, n) ** 1.9
        else:
            t = np.linspace(0, 1, max(4, n // 2))
        z = a + (e - a) * t
        if root and i == 0:
            up, lo = w.at(meet(w, z, 1), z, 1), w.at(meet(w, z, -1), z, -1)
            if z0 is None:
                up[0] = lo[0]                                         # (앞전의 한 점)
        else:
            up = w.at(x, z, 1, -sag(name, x, z, k))
            lo = w.at(x, z, -1, -sag(name, x, z, k))
        R.append(np.vstack([up[::-1], lo[1:] if z0 is None else lo]))
    return loft(R, smooth=32)


def control(name, xs, k=1.0):
    """둥근 코가 달린 조종면(닫힌 덩어리)."""
    w = form.WINGS[name]
    H = HINGE[name] + GAP
    R = []
    for x in xs:
        _, e = w.edges(x)
        t, u = float(w.flat(x, H, 1)), float(w.flat(x, H, -1))
        r, m = (t - u) / 2, (t + u) / 2
        q = r * 0.95
        th = np.linspace(math.pi / 2, -math.pi / 2, 9)
        nz, ne = H + q - q * np.cos(th), m + r * np.sin(th)
        nose = w.place(x, nz, ne)
        s = np.linspace(0, 1, 9)[1:]
        z = H + q + (e - H - q) * s
        up = w.at(x, z, 1, -sag(name, x, z, k))
        lo = w.at(x, z, -1, -sag(name, x, z, k))
        # (코의 양 끝이 겉면과 이어지게 겉면 높이로 옮김)
        for i in (0, 8):
            nose[i] = w.at(x, H + q, 1 if i == 0 else -1)
        R.append(np.vstack([up[::-1], nose, lo]))
    return loft(R, smooth=32)


def outline(w, x, zs, out):
    """앞전을 도는 단면의 점과 바깥으로 out만큼 띄운 점. zs: (면, zeta) 목록."""
    q = np.array([(z, float(w.flat(x, z, s))) for s, z in zs])
    t = np.gradient(q, axis=0)
    n = np.stack([-t[:, 1], t[:, 0]], 1)
    n /= np.maximum(np.linalg.norm(n, axis=1), 1e-9)[:, None]
    if n[len(n) // 2] @ [-1, 0] < 0:
        n = -n
    o = np.asarray(out, float).reshape(-1, 1) if np.ndim(out) else out
    q = q + n * o
    return w.place(x, q[:, 0], q[:, 1])


def slats(b):
    zs = [(-1, z) for z in (0.050, 0.030, 0.014, 0.005)] + [(1, 0.0)] + [(1, z) for z in (0.004, 0.012, 0.026, 0.048, 0.080, 0.120, 0.170, 0.225, 0.285)]
    for x0, x1 in ((1.215, 4.505), (4.535, 8.48)):
        xs = np.linspace(x0, x1, 12)
        th = np.interp(np.arange(14), [0, 2, 9, 13], [0.0045, 0.0085, 0.0085, 0.0040])
        O = np.array([outline(UP, x, zs, th) for x in xs])
        I = np.array([outline(UP, x, zs, 0.0015) for x in xs])
        b.both(shell(O, I, 30), 'skin', 'slat_l', skin='UP', tag='slat')


def surfaces(b):
    for name, w in (('UP', UP), ('LO', LO)):
        a, m, e = FLAP[name]
        H = HINGE[name]
        b.both(panel(name, stations(name, w.x0, e), None, H, root=True), 'skin', 'body', skin=name)
        b.both(panel(name, stations(name, w.x0, a), H, None, 12, 0.0, root=True), 'skin', 'body', skin=name)
        tip = np.concatenate([stations(name, e, w.x1 - 0.40), w.x1 - 0.40 * (1 - np.sin(np.linspace(0, math.pi / 2, 13)[1:])) - 0.0004])
        b.both(panel(name, np.unique(np.round(tip, 5)), None, None, 24, 0.0), 'skin', 'body', skin=name)
        lips(b, name, stations(name, a + 0.002, e - 0.002), 1)
        for (p, q), bone in (((a, m), 'flapu_l' if name == 'UP' else 'flapl_l'), ((m, e), 'ail_l' if name == 'UP' else 'flapl_l')):
            b.both(control(name, stations(name, p + 0.004, q - 0.004)), 'skin', bone, skin=name)
    # 에일러론과 플랩의 조절판
    for w, name, x0, x1, bone in ((UP, 'UP', 5.55, 6.30, 'ail_l'), (UP, 'UP', 7.75, 8.35, 'ail_l')):
        c = w.chord
        P = [w.at(x, c - z, 1, 0.0008) for x, z in ((x0, 0.0), (x0, 0.085), (x1, 0.085), (x1, 0.0))]
        N = [unit(w.at(x0, c - 0.05, 1, 0.01) - w.at(x0, c - 0.05, 1))] * 4
        b.both(ribbon(np.array(P), np.array(N), 0.004, closed=False), 'gap', bone, tag='flat')


def brackets(b):
    """플랩과 에일러론을 매다는 갈고리(아랫면)."""
    for name, w, xs in (('UP', UP, (1.66, 2.88, 4.08, 5.30, 6.75, 8.20)), ('LO', LO, (1.86, 3.06, 4.10, 5.46, 6.50))):
        H = HINGE[name]
        for x in xs:
            y = float(w.flat(x, H - 0.03, -1))
            pts = [(H - 0.235, y + 0.012), (H - 0.185, y - 0.030), (H - 0.105, y - 0.078), (H - 0.010, y - 0.098), (H + 0.075, y - 0.078), (H + 0.135, y - 0.030), (H + 0.160, y + 0.018)]
            P = spline([w.place(x, z, e) for z, e in pts], 0.02)
            b.both(sweep(P, rrect(0.012, 0.034, 0.003, 1), up=(1, 0, 0), smooth=40), 'blue', 'body', 'hook' + name)
            b.both(prism(slot2(0.150, 0.030), 0.006, b=0.0015, axis='y').mat3(rot('y', 90)).at(*w.at(x, H - 0.215, -1, 0.002)), 'blue', 'body', 'hookfoot')
            b.both(cyl(0.013, 0.032, 'x', 0.003, 14).at(*w.place(x, H + 0.075, y - 0.078)), 'steel', 'body', 'hookpin')
            for s in (0.62, -0.62):
                pass


def lips(b, name, xs, side, d=0.017):
    """조종면의 틈을 위에서 덮는 겉판의 끝: 틈으로 빛이 새지 않게."""
    w, H = form.WINGS[name], HINGE[name]
    z = H + np.array([-0.006, 0.004, d])
    O, I = (np.array([w.at(x, z, side, o) for x in xs]) for o in (0.0005, -0.0012))
    b.both(shell(O, I, 30), 'skin', 'body', skin=name)


def covers(b):
    """점검창과 작은 덮개들(주인의 위·아래 그림의 자리)."""
    on = lambda name, s: lambda x, z, o: form.WINGS[name].at(x, z, s, np.asarray(o, float) - sag(name, x, z))
    for x, z in ((1.75, 0.66), (3.98, 0.70), (4.33, 0.70)):
        plate(b, on('UP', 1), x, z, 0.106, 0.106, 2.0, 'UP', 12)
    for x, z in ((8.63, 0.63), (8.60, 1.36), (1.95, 1.38), (1.58, 1.38)):
        plate(b, on('UP', -1), x, z, 0.100, 0.130, 3.4, 'UP', 14)
    plate(b, on('LO', -1), 4.49, 0.53, 0.140, 0.140, 2.0, 'LO', 14)
    plate(b, on('LO', -1), 1.31, 0.886, 0.125, 0.420, 3.6, 'LO', 24)
    # 기름 빼는 꼭지, 에일러론 경첩의 물방울 덮개, 플랩 앞의 경첩 자리
    p = ball(1.0, 26, 12).scale(0.080, 0.030, 0.105)
    c = UP.at(1.99, 0.30, -1)
    b.both(p.at(*c), 'skin_edge', 'body', skin='UP')
    b.both(cyl(0.016, 0.012, 'y', 0.002, 16).at(*(c + [0, -0.030, -0.030])), 'dark', 'body')
    p = ball(1.0, 24, 14)
    p.co = p.co * [0.036, 0.030, 0.210]
    p.co[:, 0] *= 1 - 0.55 * np.clip(-p.co[:, 2] / 0.21, 0, 1)
    b.both(p.at(*UP.at(8.37, 1.735, 1, 0.004)), 'skin_edge', 'body', skin='UP')
    for name, xs, bone in (('UP', (2.77,), 'flapu_l'), ('UP', (6.40,), 'ail_l'), ('TP', (1.75,), 'elev_l')):
        w, H = form.WINGS[name], HINGE[name]
        for x in xs:
            P = np.array([w.at(x + a, H + z, 1, 0.0010) for a, z in ((-0.024, 0.050), (0.024, 0.050), (0.024, 0.098), (-0.024, 0.098))])
            q = Piece(P, [(0, 1, 2, 3)], 20)
            if np.cross(P[1] - P[0], P[2] - P[0])[1] < 0:
                q.faces = [(3, 2, 1, 0)]
            b.both(q, 'gap', bone, tag='flat')
            b.both(box(0.014, 0.010, 0.085, 0.003).at(*w.at(x, H + 0.052, 1, 0.001)), 'steel_dark', 'body', 'notch')


def lamps(b):
    """아랫날개 앞전의 착륙등(왼쪽 둘, 오른쪽 하나), 날개 끝의 붉은 등과 푸른 등."""
    zs = [(-1, z) for z in (0.105, 0.060, 0.028, 0.008)] + [(1, 0.0)] + [(1, z) for z in (0.006, 0.022, 0.048, 0.085)]
    for x0, sd in ((5.28, 1), (5.90, 1), (5.28, -1)):
        xs = np.linspace(x0, x0 + 0.27, 7)
        for o, mat, cut in ((0.0015, 'lampback', 0.0), (0.0060, 'glass', 0.0)):
            p = sheet(np.array([outline(LO, x, zs, o) for x in xs]), False, 70)
            c = p.co.mean(0)
            f = p.faces[len(p.faces) // 2]
            if np.cross(p.co[f[1]] - p.co[f[0]], p.co[f[2]] - p.co[f[0]]) @ [0, 0, 1] < 0:
                p.faces = [f[::-1] for f in p.faces]
            b.add(p if sd > 0 else p.mirror(), mat, 'body', tag='glass' if mat == 'glass' else 'one')
        # 등: 반사갓과 유리알
        c = LO.at(x0 + 0.135, 0.0, 1)
        q = lathe([(0.0, 0.004), (0.030, 0.0045), (0.052, 0.0055), (0.066, 0.0035), (0.070, 0.0005)], 28, smooth=60)
        q.co[:, 2] = q.co[:, 2] - (q.co[:, 1] / 0.075) ** 2 * 0.021 - 0.0010
        b.add(q.at(*(c * [sd, 1, 1] + [0, -0.004, 0.0035])), 'lampglass', 'body', 'landing')
        e = [outline(LO, x, zs, 0.0065) for x in xs]
        P = np.vstack([e[0], np.array(e)[1:-1, -1], e[-1][::-1], np.array(e)[1:-1, 0][::-1]]) * [sd, 1, 1]
        cc = P.mean(0) - [0, 0, 0.09]
        b.add(sweep(P, rrect(0.012, 0.004, 0.001, 1), closed=True, up=(0, 0, 1), smooth=40), 'skin_green', 'body')
    c = UP.at(UP.x1 - 0.004, 0.62, 1)
    for sd, m in ((1, 'navred'), (-1, 'navgreen')):
        p = ball(1.0, 20, 12)
        p.co = p.co * [0.030, 0.026, 0.060]
        b.add(p.at(c[0] * sd, c[1] - 0.004, c[2]), m, 'body', 'nav')
        p = ball(1.0, 16, 8)
        p.co = p.co * [0.030, 0.030, 0.085]
        b.add(p.at((c[0] - 0.016) * sd, c[1] - 0.004, c[2] - 0.012), 'skin_green', 'body', 'navbase')


# ---------------------------------------------------------------- 날개 사이의 기둥과 줄
XT, XB = 5.57, 5.22                                      # 기둥의 위와 아래


def struts(b):
    yt, yb = float(UP.at(XT, 0.95, -1)[1]), float(LO.at(XB, 0.92, 1)[1])
    n = 40
    R = []
    ks = np.unique(np.concatenate([np.linspace(0, 0.18, 12), np.linspace(0.18, 0.76, 7), np.linspace(0.76, 1, 14)]))
    for k in ks:
        y = yb - 0.03 + (yt + 0.035 - yb + 0.03) * k
        dt, db = yt - y, y - yb
        f = lambda d, r, a: a * (1 - math.sqrt(max(0.0, 1 - (1 - min(max(d, 0) / r, 1)) ** 2)))
        zf = -0.245 + 0.150 + f(dt, 0.31, 0.385) + f(db, 0.24, 0.255)
        zr = -0.245 - 0.160 - f(dt, 0.31, 0.430) - f(db, 0.24, 0.300)
        t = 0.076 - 0.026 * float(form.smooth(0.30, 0.0, dt)) - 0.022 * float(form.smooth(0.22, 0.0, db))
        a = np.linspace(0, 2 * math.pi, n + 1)[:-1]
        c = (1 - np.cos(a)) / 2                         # 0 앞 .. 1 뒤
        h = np.where(c < 0.5, np.sqrt(np.maximum(0, 1 - (1 - c / 0.38) ** 2)) * (c < 0.38) + (c >= 0.38), 1.0) * np.where(c > 0.38, 1 - ((c - 0.38) / 0.62) ** 2.2, 1.0) if False else form.naca(c) * 2
        x = XB + (XT - XB) * k
        R.append(np.column_stack([x + np.sign(np.sin(a)) * h * t / 2 * 1.0, np.full(n, y), zf + (zr - zf) * c]))
    b.both(loft(R, smooth=50), 'olive_green', 'body')
    # 위아래의 받침판과 볼트
    for w, x, z0, z1, s in ((UP, XT, 0.36, 1.55, -1), (LO, XB, 0.45, 1.39, 1)):
        for zc in (z0 + 0.09, z1 - 0.12):
            c = w.at(x, zc, s)
            e = w.at(x, zc + 0.05, s) - w.at(x, zc - 0.05, s)
            N = unit(w.at(x, zc, s, 0.01) - c)
            M = np.stack([np.cross(N, unit(e)), N, unit(e)], 1)
            b.both(prism(slot2(0.105, 0.21), 0.009, b=0.003, axis='y').mat3(M @ rot('y', 0)).at(*(c + N * 0.003)), 'blue' if s < 0 else 'skin_green', 'body', 'shoe')
            for dx in (0.034, -0.034):
                for dz in (0.055, -0.055):
                    q = c + M @ np.array([dx, 0.007, dz])
                    b.many2(hexbolt(0.007, 0.006), [(look(N), q)], 'steel', 'body', 'bolt70_60_1')
    return yt, yb


def wire(b, p, q, two=0.0):
    """양 끝에 조임쇠가 달린 날개 줄(왼쪽과 오른쪽). two: 나란한 두 줄의 간격."""
    p, q = np.array(p, float), np.array(q, float)
    d = unit(q - p)
    for o in ((two / 2, -two / 2) if two else (0.0,)):
        a, c = p + [0, 0, o], q + [0, 0, o]
        t = np.linspace(0, 1, 9)
        P = a + (c - a) * t[:, None]
        b.both(sweep(P, [(0.0052 * math.cos(v), 0.0052 * math.sin(v)) for v in np.linspace(0, 2 * math.pi, 7)[:-1]], smooth=80), 'wire', 'body', tag='wire')
        for e, s in ((a, 1), (c, -1)):
            r = d * s
            b.both(lathe([(0, 0), (0.007, 0.0), (0.010, 0.012), (0.010, 0.095), (0.006, 0.112), (0.0055, 0.150), (0, 0.152)], 12, smooth=50).aim(e + r * 0.045, e + r), 'steel', 'body', 'turnb')
            b.both(prism(slot2(0.030, 0.085), 0.012, b=0.003, axis='x').at(0, 0, 0).aim(e + r * 0.012, e + r, (1, 0, 0)), 'steel', 'body', 'lug')


def wires(b):
    at = lambda w, x, z, s: w.at(x, z, s, 0.004)
    f0, f1 = at(UP, 5.49, 0.600, -1), at(LO, 1.03, 0.500, 1)
    l0, l1 = at(LO, 5.14, 0.870, 1), at(UP, 1.03, 0.640, -1)
    wire(b, f0, f1, 0.105)
    wire(b, at(UP, 5.49, 1.420, -1), at(LO, 1.03, 1.320, 1))
    wire(b, l0, l1)
    wire(b, at(LO, 5.14, 1.290, 1), at(UP, 1.03, 1.300, -1))
    # 줄이 엇갈리는 곳의 가로 막대
    def cross(p, q, r, s):
        A = np.array([[q[0] - p[0], r[0] - s[0]], [q[1] - p[1], r[1] - s[1]]])
        t = np.linalg.solve(A, [r[0] - p[0], r[1] - p[1]])
        return p + (q - p) * t[0]
    c = cross(f0, f1, l0, l1)
    prof = [(0, -0.62), (0.007, -0.60), (0.011, -0.45), (0.015, -0.15), (0.0155, 0.10), (0.012, 0.42), (0.008, 0.58), (0, 0.61)]
    b.both(lathe(prof, 12, smooth=60).at(c[0], c[1], -0.36), 'black', 'body')
    for z in (0.06, -0.07, -0.74):
        b.both(box(0.034, 0.040, 0.026, 0.005).at(c[0], c[1], z), 'steel', 'body', 'clip')
    # 왼쪽 기둥의 속도계 대롱
    yt, yb = float(UP.at(XT, 0.95, -1)[1]), float(LO.at(XB, 0.92, 1)[1])
    k = 0.60
    x, y = XB + (XT - XB) * k, yb + (yt - yb) * k
    b.add(tube([(x, y, -0.12), (x, y, 0.10), (x, y - 0.018, 0.17), (x, y - 0.030, 0.22), (x, y - 0.030, 0.52)], 0.0085, 12, 0.03), 'grey', 'body')
    b.add(lathe([(0.012, 0), (0.0125, 0.16), (0.008, 0.18), (0.005, 0.182), (0.0045, 0.10)], 14, smooth=40).at(x, y - 0.030, 0.36), 'grey', 'body')


# ---------------------------------------------------------------- 동체와 만나는 곳
def fairing(b, name, rt, rl, rb, wall=None, far=1.35, near=0.60):
    """날개 뿌리의 오목한 이음: 위 반지름 rt, 앞전 rl, 아래 rb. wall(z, y): 붙는 벽의 반폭(없으면 동체)."""
    w = form.WINGS[name]
    zs = [(1, z) for z in (w.chord - 0.002, 2.1 * w.chord / 2.4, 1.8 * w.chord / 2.4, 1.5 * w.chord / 2.4, 1.2 * w.chord / 2.4, 0.95 * w.chord / 2.4, 0.72 * w.chord / 2.4, 0.52, 0.36, 0.24, 0.15, 0.085, 0.040, 0.012)] + [(1, 0.0)] + \
         [(-1, z) for z in (0.012, 0.040, 0.085, 0.15, 0.25, 0.40, 0.62, 0.90, 1.20 * w.chord / 2.4 + 0.1, 1.6 * w.chord / 2.4, 2.0 * w.chord / 2.4, w.chord - 0.002)]
    ring_ = {}
    def half(z, y):
        r = form.ring(float(np.clip(z, -7.8, 2.76)), 193)
        return float(np.interp(-y, -r[:, 1], r[:, 0])) if y < r[0, 1] else 0.0
    half = wall or half
    q = np.array([(z, float(w.flat(0.9, z, s))) for s, z in zs])
    t = np.gradient(q, axis=0)
    N2 = np.stack([-t[:, 1], t[:, 0]], 1)
    N2 /= np.maximum(np.linalg.norm(N2, axis=1), 1e-9)[:, None]
    if N2[14] @ [-1, 0] < 0:
        N2 = -N2
    rows = []
    for (s, z), n in zip(zs, N2):
        up, fr = n[1], max(0.0, -n[0])                    # 위쪽 성분, 앞쪽 성분
        r = (rt if up > 0 else rb) * (1 - fr) + rl * fr
        S = lambda x: w.at(x, z, s)
        xs = np.linspace(far, near * 0.5, 85)
        xi = None
        for x in xs:
            p = S(x)
            if x <= half(p[2], p[1]):
                xi = x
                break
        if xi is None or xi < near:
            xi = near
        I = S(xi)
        if wall:
            B = lambda k: np.array([wall(I[2] + r * fr * k, I[1] + r * up * k), I[1] + r * up * k, I[2] + r * fr * k])
        else:
            Z, sb = form.body_at(np.array([[xi, I[1], I[2]]]))
            Z, sb = float(Z[0]), float(sb[0])
            L = np.linalg.norm(np.diff(form.ring(Z, 193), axis=0), axis=1).sum()
            B = lambda k: form.body(np.clip(Z + r * fr * k, -7.7, 2.7), np.clip(sb - r * up * k / L, 0.02, 0.985))
        p1 = B(1.0)
        t1 = unit(B(0.9) - p1)
        A = S(xi + r)
        ta = unit(A - S(xi + r - 0.02))
        d = np.linalg.norm(A - p1)
        c = hermite(p1, t1 * d * 1.25, A, ta * d * 1.25, 9)
        rows.append(c)
    P = np.array(rows)
    # 겹쳐 댄 판: 아래 겉면에서 조금 떠 있고, 두 가장자리는 아래로 꺾임(같은 자리에 두 면이 놓여 얼룩지지 않게)
    G = np.cross(np.gradient(P, axis=0), np.gradient(P, axis=1))
    G = unit(G)
    cc = np.array([0, w.y0, w.z0 - w.chord * 0.4])
    out = P - cc * [0, 1, 1] - P * [1, 0, 0]
    if (G * out).sum() < 0:
        G = -G
    P = P + G * 0.0024
    x_, ze, et = w.back(P)
    fl = np.stack([w.flat(np.maximum(x_, w.x0), np.clip(ze, 0, w.chord), s) for s in (1, -1)], 1)
    d = np.where(np.repeat([s for s, _ in zs], P.shape[1]) > 0, et - fl[:, 0], fl[:, 1] - et).reshape(P.shape[:2])
    P = P + G * np.where(x_.reshape(d.shape) > w.x0, np.clip(0.0022 - d, 0, 0.03), 0)[..., None]
    p = sheet(np.concatenate([P[:, :1] - G[:, :1] * 0.0050, P, P[:, -1:] - G[:, -1:] * 0.0050], 1), False, 50)
    f = p.faces[10 * 5 + 6]
    if np.cross(p.co[f[1]] - p.co[f[0]], p.co[f[2]] - p.co[f[0]])[1] < 0:
        p.faces = [f[::-1] for f in p.faces]
    b.both(p, 'skin', 'body', skin=name, tag='fair')
    # 이음의 가장자리: 못 줄
    for k, o in ((0, 0.018), (-1, -0.018)):
        E = P[:, k] if k == 0 else P[:, k]
        pts, nn = [], []
        G = np.gradient(P[:, k], axis=0)
        L = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(P[:, k], axis=0), axis=1))])
        In = unit(P[:, 1] - P[:, 0]) if k == 0 else unit(P[:, -1] - P[:, -2])
        for s in np.arange(0.03, L[-1] - 0.02, 0.055):
            c = np.array([np.interp(s, L, P[:, k, j]) for j in range(3)])
            i = np.array([np.interp(s, L, In[:, j]) for j in range(3)])
            g = np.array([np.interp(s, L, G[:, j]) for j in range(3)])
            n = unit(np.cross(i, g))
            pts.append(c + i * (0.016 if k == 0 else -0.016))
            nn.append(n)
        nn = np.array(nn)
        for i in range(len(nn)):
            v = pts[i] - np.array([pts[i][0], w.y0, w.z0 - w.chord * 0.4])
            if nn[i] @ v < 0:
                nn[i] = -nn[i]
        for sd in (1, -1):
            b.rivets([c * [sd, 1, 1] for c in pts], nn * [sd, 1, 1], 0.0050, 0.0022, 'skin_rivet')


def build(b):
    surfaces(b)
    slats(b)
    brackets(b)
    lamps(b)
    covers(b)
    struts(b)
    wires(b)
    fairing(b, 'UP', 0.26, 0.16, 0.10)
    fairing(b, 'LO', 0.17, 0.20, 0.08)
