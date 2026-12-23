"""동체: 껍데기와 둥근 창, 승객문과 화물문, 조종석 유리틀, 객실 안, 등과 배에 달린 것들."""
import math
import numpy as np
import form
from hold import *

WIN_Z = (0.28, -0.19, -0.66, -1.13)      # 둥근 창의 자리(마지막 것은 기관총 자리)
WIN_Y, WIN_R = 0.385, 0.158
GUN_Z = WIN_Z[3]
DOOR = (-2.10, -2.92, -0.60, 0.75)       # 승객문: 앞, 뒤, 아래, 위
FLOOR = -0.612                           # 객실 바닥: 문턱보다 조금 아래(문이 안쪽으로 열림)
CARGO = (-1.755, -3.185, -0.680, 0.790)  # 그 둘레의 화물문
SKIN = 0.030
REAR = 0.62                              # 조종석이 끝나고 고리가 온전해지는 곳

# 조종석 아래 틀이 동체에 닿는 선: (Z, x 또는 y)
_base = [(2.285, 'x', 0.0), (2.276, 'x', 0.16), (2.255, 'x', 0.30), (2.20, 'x', 0.47), (2.13, 'x', 0.61), (2.02, 'y', 0.665), (1.88, 'y', 0.600), (1.72, 'y', 0.565), (1.33, 'y', 0.580), (0.96, 'y', 0.602), (0.78, 'y', 0.690), (REAR, 'y', 0.790)]


def base_s():
    z, s = [], []
    for Z, k, v in _base:
        r = form.ring(Z, 385)
        t = np.linspace(0, 1, 385)
        j = int(np.argmax(r[:, 0]))
        s.append(np.interp(v, r[:j, 0], t[:j]) if k == 'x' else np.interp(-v, -r[:, 1], t))
        z.append(Z)
    return form.PchipInterpolator(z[::-1], s[::-1])


BASE = base_s()


def skin_of(Zs, s0, n, side, th=SKIN):
    """껍데기 한 조각: Zs마다 s0(Z)부터 배까지. 두께가 있는 닫힌 판."""
    O, I = [], []
    for z in Zs:
        a = s0(z)
        t = a + (1 - a) * np.linspace(0, 1, n)
        t[-1] = 1.0
        o = form.ring(z, 385)
        i = form.ring(z, 385, th if z > -5.0 else th + (0.006 - th) * float(form.smooth(-5.0, -6.6, z)))     # (가는 꼬리에서는 얇게: 안쪽이 뚫고 나오지 않게)
        S = np.linspace(0, 1, 385)
        O.append(np.stack([np.interp(t, S, o[:, k]) for k in range(3)], 1))
        I.append(np.stack([np.interp(t, S, i[:, k]) for k in range(3)], 1))
    p = shell(np.array(O), np.array(I), 32)
    return p if side > 0 else p.mirror()


def slab(w, h, r):
    """옆면을 뚫는 둥근 네모 기둥(z로 w, y로 h)."""
    p = prism(rrect(w, h, r, 7), 0.9, b=0)
    p.co = np.stack([p.co[:, 2], p.co[:, 1], p.co[:, 0]], 1)
    return solid(p)


def hull(b):
    zf = np.unique(np.round(np.concatenate([np.linspace(REAR, 2.0, 24), np.linspace(2.0, 2.29, 16), np.linspace(2.29, 2.72, 9), [2.285, 2.276]]), 4))
    zr = np.unique(np.round(np.concatenate([np.linspace(REAR, -3.4, 68), np.linspace(-3.4, -5.0, 24), np.linspace(-5.0, -5.8, 25), np.linspace(-5.8, -7.728, 36)]), 4))
    for sd in (1, -1):
        b.add(skin_of(zf, lambda z: float(BASE(z)) if z < 2.285 else 0.0, 49, sd), 'skin', 'body', skin='body')
        p = skin_of(zr, lambda z: 0.0, 81, sd)
        n0 = len(p.faces)
        for z in WIN_Z:
            p = boolean(p, cyl(WIN_R, 0.8, 'x', 0, 40).at(0.95 * sd, WIN_Y, z))
        if sd > 0:
            p = boolean(p, slab(DOOR[0] - DOOR[1], DOOR[3] - DOOR[2], 0.105).at(0.95, (DOOR[2] + DOOR[3]) / 2, (DOOR[0] + DOOR[1]) / 2))
        assert len(p.faces) != n0
        p.smooth = 50
        b.add(p, 'skin', 'body', skin='body')
    # 조종석 뒤: 고리가 비는 앞 가장자리(날개 밑)는 유리틀이 덮음
    # 꼬리 끝: 방향타 앞을 막는 벽(방향타의 둥근 앞을 따라 가운데가 조금 파임)
    r = form.ring(-7.728, 81, 0.003)                                  # (테두리는 겉판의 두께 속에)
    P = np.array([np.column_stack([r[:, 0] * s, r[:, 1], r[:, 2] + 0.002 + 0.030 * (1 - s * s) * np.minimum(1.0, r[:, 0] / 0.05)]) for s in np.linspace(-1, 1, 7)])
    q = sheet(P, False, 60)
    f = q.co[list(q.faces[len(q.faces) // 2])]
    if np.cross(f[1] - f[0], f[2] - f[0])[2] > 0:
        q = sheet(P, True, 60)
    b.add(q, 'skin_dark', 'body')


def window(b, z, y, side, r=WIN_R, bone='body', glass=True, rows=True):
    c, n = on_body(z, y, side)
    R = look(n)
    ringp = lathe([(r + 0.022, 0.0015), (r + 0.020, 0.005), (r + 0.002, 0.006), (r - 0.006, 0.002), (r - 0.007, -0.030), (r + 0.004, -0.032), (r + 0.004, 0.0)], 48, smooth=30, close=True)
    b.add(ringp.mat3(R).at(*c), 'rubber', bone, 'winring')
    if glass:
        b.add(lathe([(0, 0.0), (r - 0.004, 0.0)], 40).mat3(R).at(*(c - n * 0.016)), 'glass', bone, 'winglass', 'glass')
    if rows:
        b.rivets([c + R @ np.array([(r + 0.040) * math.cos(a), (r + 0.040) * math.sin(a), 0.0015]) for a in np.linspace(0, 2 * math.pi, 25)[:-1]], [n] * 24, 0.0045, 0.002, 'skin_green', bone)


def doors(b):
    z0, z1, y0, y1 = DOOR
    g = 0.0045
    zs = np.linspace(z0 + 0.06, z1 - 0.06, 21)
    p = skin_of(zs, lambda z: 0.0, 81, 1)
    cut = slab(z0 - z1 - 2 * g, y1 - y0 - 2 * g, 0.100).at(0.95, (y0 + y1) / 2, (z0 + z1) / 2)
    p = boolean(p, cut, 'INTERSECT')
    zc, yc = (z0 + z1) / 2, 0.355
    p = boolean(p, cyl(0.160, 0.8, 'x', 0, 40).at(0.95, yc, zc))
    p.smooth = 32
    b.add(p, 'skin', 'door', skin='body', tag='door')
    # 문 안쪽 판과 뼈대
    P, N = body_path(round_path(z0 - 0.05, z1 + 0.05, y0 + 0.05, y1 - 0.05, 0.07, 5, 0.06), 1, -0.034)
    b.add(sweep(P, rrect(0.05, 0.022, 0.004, 1), closed=True, up=(1, 0, 0), smooth=30), 'lining', 'door', tag='door')
    window(b, zc, yc, 1, 0.160, 'door')
    # 손잡이(앞쪽), 경첩(뒤쪽)
    c, n = on_body(z0 - 0.105, 0.12)
    b.add(lathe([(0.026, 0), (0.026, 0.004), (0.012, 0.007), (0.010, 0.030), (0, 0.032)], 20).mat3(look(n)).at(*c), 'steel', 'door', tag='door')
    b.add(tube([c + n * 0.028, c + n * 0.034 + [0, -0.004, -0.03], c + n * 0.030 + [0, -0.016, -0.115]], 0.0075, 10, 0.01), 'steel', 'door', tag='door')
    for y in (-0.38, 0.08, 0.54):
        c, n = on_body(z1 + 0.008, y)
        b.add(cyl(0.009, 0.11, 'y', 0.002, 12).at(*(c + n * 0.006)), 'skin_green', 'body')
        for dz in (0.028, -0.030):
            d, m = on_body(z1 + dz, y)
            b.add(box(0.004, 0.095, 0.046, 0.001).mat3(np.stack([m, [0, 1, 0], np.cross(m, [0, 1, 0])], 1)).at(*(d + m * 0.002)), 'skin_green', 'door' if dz > 0 else 'body')
    # 문턱과 문틀(밖에서 문이 열렸을 때 보임)
    P, N = body_path(round_path(z0 + 0.012, z1 - 0.012, y0 - 0.012, y1 + 0.012, 0.115, 6, 0.06), 1, -0.040)
    b.add(sweep(P, rrect(0.045, 0.030, 0.004, 1), closed=True, up=(1, 0, 0), smooth=30), 'lining', 'body')
    # 화물문의 둘레 틈과 위쪽 경첩, 잠금쇠
    P, N = body_path(round_path(*CARGO[:2], *CARGO[2:], 0.20, 9, 0.05))
    b.add(ribbon(P, N, 0.0055, 0.0024), 'gap', 'body', tag='flat')
    for off, sp in ((0.030, 0.045),):
        Q = round_path(CARGO[0] + off, CARGO[1] - off, CARGO[2] - off, CARGO[3] + off, 0.225, 9, 0.02)
        L = np.cumsum([0] + [math.hypot(a[0] - c[0], a[1] - c[1]) for a, c in zip(Q[1:], Q[:-1])])
        q = np.arange(0, L[-1], sp)
        P, N = body_path([(np.interp(t, L, [v[0] for v in Q]), np.interp(t, L, [v[1] for v in Q])) for t in q])
        b.rivets(list(P + N * 0.0005), list(N), 0.0045, 0.002, 'skin_green')
    for z in (-2.02, -2.90):
        c, n = on_body(z, CARGO[3] + 0.004)
        R = np.stack([n, unit(np.cross([0, 0, 1], n)), [0, 0, 1]], 1)
        b.add((box(0.012, 0.085, 0.030, 0.002) + cyl(0.010, 0.05, 'z', 0.002, 12).at(0.004, 0, 0)).mat3(R).at(*(c + n * 0.004)), 'skin_green', 'body', 'hinge')
    for z, y in ((CARGO[0] - 0.05, -0.32), (CARGO[0] - 0.05, 0.42), (CARGO[1] + 0.05, -0.32), (CARGO[1] + 0.05, 0.42)):
        c, n = on_body(z, y)
        b.add((lathe([(0, 0.0045), (0.021, 0.0045), (0.024, 0.0)], 20) + box(0.030, 0.007, 0.004, 0.001).at(0, 0, 0.0055)).mat3(look(n)).at(*c), 'steel', 'body', 'latch')
    # 발판(주황)과 문 위의 빗물받이
    P = [on_body(z, -0.665, 1, o)[0] + [0, d, 0] for z, o, d in ((-2.27, -0.005, 0.0), (-2.27, 0.045, -0.085), (-2.62, 0.045, -0.085), (-2.62, -0.005, 0.0))]
    b.add(tube(P, 0.0085, 10, bend=0.025), 'ochre', 'body')
    P, N = body_path([(z, 1.02) for z in np.linspace(-1.85, -3.05, 13)], 1, 0.004)
    b.add(sweep(P, [(0.012, -0.004), (0.010, 0.012), (-0.004, 0.014), (-0.012, 0.0)], up=(0, 1, 0), smooth=40), 'skin_green', 'body')
    # 오른쪽: 비상문의 틈과 주황 손잡이(영상의 오른쪽 면)
    P, N = body_path(round_path(-1.86, -2.86, -0.62, 0.74, 0.16, 8, 0.05), -1)
    b.add(ribbon(P, N, 0.0050, 0.0024), 'gap', 'body', tag='flat')
    for z, y in ((-1.90, 0.66), (-2.82, 0.66), (-1.90, -0.52), (-2.82, -0.52), (-2.36, 0.10)):
        c, n = on_body(z, y, -1)
        b.add((box(0.018, 0.080, 0.005, 0.0015) + lathe([(0, 0.009), (0.011, 0.009), (0.013, 0.0)], 14)).mat3(look(n)).at(*(c + n * 0.002)), 'ochre', 'body', 'latch2')


# ================================================================ 조종석 유리틀
A0, A1 = (0.24, 0.835, 2.268), (0.24, 1.180, 2.045)
B0, B1 = (0.62, 0.748, 2.125), (0.560, 1.135, 1.915)
C0, C1 = (0.955, 0.770, 1.735), (0.745, 1.128, 1.640)
D0, D1 = (0.995, 0.790, 1.345), (0.775, 1.140, 1.340)
E0, E1 = (0.995, 0.800, 0.985), (0.780, 1.142, 0.985)
F0, F1 = (0.930, 0.792, REAR + 0.02), (0.745, 1.120, REAR + 0.02)
R2, R3, R4, R5 = (0.24, 1.268, 1.770), (0.24, 1.322, 1.440), (0.24, 1.366, 0.960), (0.24, 1.378, REAR + 0.02)


def _sill(z):
    return tuple(form.body(z, float(BASE(z))))


def canopy(b):
    S0, S1, S2, S3 = _sill(1.98), _sill(1.72), _sill(1.345), _sill(0.965)
    m = lambda p: (-p[0], p[1], p[2])
    # 유리: (네 귀 또는 세 귀)
    side = [(A0, B0, B1, A1), (B0, C0, C1, B1), (C0, D0, D1, C1), (D0, E0, E1, D1), (E0, F0, F1, E1), (S1, S2, D0, C0), (S2, S3, E0, D0), (S0, S1, C0, B0), (S3, F0, E0),
            (A1, B1, C1, R2), (C1, D1, R3, R2), (D1, E1, R4, R3)]
    mid = [(m(A0), A0, A1, m(A1)), (m(A1), A1, R2, m(R2)), (m(R2), R2, R3, m(R3)), (m(R3), R3, R4, m(R4))]
    cen = np.array([0, 0.75, 1.3])

    def pane(q):
        q = np.array(q, float)
        n = unit(np.cross(q[1] - q[0], q[-1] - q[0]))
        if n @ (q.mean(0) - cen) < 0:
            q, n = q[::-1], -n
        return q, n
    for q in side:
        q, n = pane(q)
        b.both(Piece(q, [tuple(range(len(q)))], 20), 'glass', 'body', tag='glass')
    for q in mid:
        q, n = pane(q)
        b.add(Piece(q, [tuple(range(len(q)))], 20), 'glass', 'body', tag='glass')
    # 유리 뒤의 지붕(쇠판)
    top = lambda x, z: form.ring(z, 385)[:, 1].max() + 0.012 - 0.0
    P = []
    for z, e, r in ((0.985, E1, R4), (0.80, None, None), (REAR - 0.04, F1, R5)):
        t = (0.985 - z) / (0.985 - REAR - 0.02)
        e, r = np.array(E1) + (np.array(F1) - E1) * t, np.array(R4) + (np.array(R5) - R4) * t
        row = [e + (r - e) * k + np.array([0, 0.045 * math.sin(math.pi * k * 0.75), 0]) * (1 - k * 0.6) * t for k in np.linspace(0, 1, 7)] + [r + (np.array([0, r[1] + 0.012 * t, r[2]]) - r) * k for k in (0.5, 1.0)]
        P.append(row)
    P = np.array(P)
    b.both(sheet(P, True, 40), 'skin', 'body', skin='body')
    # 틀: 두 유리가 만나는 모서리마다 막대
    def nrm(a, c):
        """모서리의 법선: 조종석 가운데에서 밖으로."""
        q = (np.array(a) + c) / 2
        v = q - np.array([0, 0.72, min(max(q[2], 0.8), 1.75)])
        return unit(v)
    E = [(A0, A1, 0.034), (B0, B1, 0.038), (C0, C1, 0.036), (D0, D1, 0.034), (E0, E1, 0.040), (F0, F1, 0.036), (A1, B1, 0.036), (B1, C1, 0.036), (C1, D1, 0.040), (D1, E1, 0.040), (E1, F1, 0.036),
         (B0, C0, 0.034), (C0, D0, 0.034), (D0, E0, 0.034), (E0, F0, 0.034), (S1, C0, 0.030), (S2, D0, 0.028), (S3, E0, 0.030), (A1, R2, 0.034), (R2, R3, 0.032), (R3, R4, 0.032), (R2, C1, 0.034), (R3, D1, 0.034), (R4, E1, 0.040), (S0, B0, 0.028)]
    for a, c, w in E:
        n = nrm(a, c)
        b.both(bar(a, c, n, w, 0.020, 0.42, 0.006), 'frame', 'body')
        k = max(2, int(np.linalg.norm(np.subtract(c, a)) / 0.062))
        z = unit(np.subtract(c, a))
        x = np.cross(unit(n - z * (n @ z)), z)
        y = unit(n - z * (n @ z))
        pts = [np.array(a) + (np.array(c) - a) * (i + 0.5) / k + y * 0.0118 + x * w * 0.0 for i in range(k)]
        for sx in (1, -1):
            b.rivets([p * [sx, 1, 1] for p in pts], [y * [sx, 1, 1]] * k, 0.0042, 0.0018, 'frame')
    for p, w in ((A0, 0.034), (A1, 0.036), (R2, 0.034), (R3, 0.034), (R4, 0.042)):
        b.add(bar(p, m(p), nrm(p, m(p)) if p is not A0 else unit([0, 0.8, 0.6]), w, 0.020, 0.42), 'frame', 'body')
    # 동체에 닿는 아래 틀
    zs = np.concatenate([np.linspace(REAR + 0.01, 2.0, 30), np.linspace(2.02, 2.284, 22)])
    P = np.array([form.body(z, float(BASE(z))) for z in zs] + [form.body(2.285, 0.0)])
    P = np.vstack([P, (P[:-1] * [-1, 1, 1])[::-1]])
    P[:, 1] += 0.004
    b.add(sweep(P, rrect(0.036, 0.026, 0.005, 1), up=(1, 0, 0), smooth=40), 'frame', 'body')
    # 미닫이 창의 손잡이와 레일, 앞유리 닦이
    for y0, y1 in ((D0, E0), (D1, E1)):
        n = nrm(y0, y1)
        b.both(bar(np.array(y0) + n * 0.014, np.array(y1) + n * 0.014, n, 0.012, 0.008), 'steel', 'body')
    c = (np.array(D0) + E0) / 2 * 0.62 + (np.array(D1) + E1) / 2 * 0.38
    b.both(box(0.012, 0.030, 0.070, 0.003).at(*(c + [0.012, 0, 0.12])), 'black', 'body')
    for x in (0.13, -0.40):
        a = np.array([x, 0.838 if abs(x) < 0.2 else 0.800, 2.275 if abs(x) < 0.2 else 2.215])
        d = np.array([x + 0.12, 1.06, 2.125 if abs(x) < 0.2 else 2.105])
        b.add(cyl(0.014, 0.03, 'y', 0.003, 12).at(*(a + [0, 0.004, 0.006])), 'black', 'body', 'wiper0')
        b.add(tube([a + [0, 0.012, 0.012], (a + d) / 2 + [0, 0.012, 0.018], d + [0, 0.004, 0.012]], 0.0045, 8, 0.03), 'black', 'body')
        b.add(bar(d + [-0.05, -0.115, 0.075], d + [0.02, 0.085, -0.050], (0, 0.5, 0.85), 0.012, 0.010), 'rubber', 'body')


# ================================================================ 조종석과 객실 안
def cabin(b):
    # 안벽: 앞은 조종석 아래, 뒤는 객실
    for Zs, s0, s1 in ((np.linspace(REAR - 0.02, -3.62, 15), lambda z: 0.0, 0.86), (np.linspace(2.20, REAR + 0.01, 9), lambda z: min(float(BASE(z)) + 0.02, 0.9), 0.90)):
        P = []
        for z in Zs:
            r = form.ring(z, 385, 0.055)
            t = np.linspace(s0(z), s1, 19)
            P.append(np.stack([np.interp(t, np.linspace(0, 1, 385), r[:, k]) for k in range(3)], 1))
        P = np.array(P)
        for sd in (1, -1):
            q = sheet(P, False, 60)
            if sd < 0:
                q.mirror()
            # 창과 문 자리는 비움
            keep = []
            for f in q.faces:
                c = q.co[list(f)].mean(0)
                w = min(math.hypot(c[2] - z, c[1] - WIN_Y) for z in WIN_Z) < 0.24
                d = sd > 0 and DOOR[1] - 0.10 < c[2] < DOOR[0] + 0.10 and DOOR[2] - 0.1 < c[1] < DOOR[3] + 0.10
                if not w and not d:
                    keep.append(f)
            q.faces = keep
            b.add(q, 'lining', 'body', tag='one')
    # 뼈대 고리, 바닥, 뒷벽, 조종석 뒷벽
    for z in (0.50, 0.045, -0.425, -0.895, -1.50, -1.98, -3.05, -3.50):
        r = form.ring(z, 97, 0.060)[2:84]
        P = np.vstack([(r * [-1, 1, 1])[::-1], r])
        b.add(sweep(P, rrect(0.026, 0.050, 0.004, 1), up=(0, 0, 1), smooth=30), 'lining', 'body', tag='one')
    # 문 맞은편의 고리 둘(왼쪽은 문 위에서 끝남)과, 고리들을 잇는 세로 보강재
    wall = lambda z, y, d: float(np.interp(-y, -form.ring(z, 193, d)[:, 1], form.ring(z, 193, d)[:, 0]))
    for z in (-2.34, -2.70):
        r = form.ring(z, 97, 0.060)[:84]
        P = np.vstack([(r[1:] * [-1, 1, 1])[::-1], r[r[:, 1] > 0.88]])
        b.add(sweep(P, rrect(0.026, 0.050, 0.004, 1), up=(0, 0, 1), smooth=30), 'lining', 'body', tag='one')
    for y in (1.16, 1.02, 0.88, 0.30, -0.36):
        for sd in (1, -1):
            for za, zb in ((0.52, -3.56),) if y > 0.8 else ((-1.45, -3.56),) if y > 0 and sd < 0 else ((0.52, -3.56),) if sd < 0 else ((0.52, DOOR[0] + 0.12), (DOOR[1] - 0.12, -3.56)) if y < 0 else ():
                P = [(sd * wall(z, y, 0.064), y, z) for z in np.linspace(za, zb, max(3, int((za - zb) / 0.25)))]
                b.add(sweep(P, rrect(0.020, 0.018, 0.003, 1), up=(0, 1, 0), smooth=30), 'lining', 'body', tag='one')
    F = [(form.half(z, FLOOR - 0.015) - 0.062, z) for z in np.linspace(REAR - 0.04, -3.60, 14)]
    P = np.array([[(x * s, FLOOR, z) for s in (1, 0.5, 0, -0.5, -1)] for x, z in F])
    b.add(sheet(P, True), 'floor', 'body', tag='one')
    for x, z in F[1:-1]:
        b.add(box(2 * x - 0.06, 0.004, 0.020, 0.001).at(0, FLOOR + 0.0015, z), 'steel', 'body', None, 'one')
    r = form.ring(-3.62, 65, 0.05)
    P = np.vstack([r, (r[1:-1] * [-1, 1, 1])[::-1]])
    b.add(Piece(P, [tuple(range(len(P)))], 30), 'lining', 'body', tag='one')
    b.add(prism(rrect(0.62, 1.30, 0.12, 5), 0.02).at(0, 0.12, -3.60), 'lining', 'body', tag='one')
    r = form.ring(REAR - 0.03, 65, 0.05)
    P = np.vstack([r, (r[1:-1] * [-1, 1, 1])[::-1]])
    hole = rrect(0.62, 1.55, 0.10, 5, 0, 0.26)
    b.add(prism([(p[0], p[1]) for p in P], 0.03, [hole[::-1]], 0.002).at(0, 0, REAR - 0.03), 'lining', 'body', tag='one')
    # 접는 긴 의자(천)와 다리, 낙하산 줄을 거는 쇠줄
    for sd in (1, -1):
        for z0, z1 in (((0.35, -0.72),) if sd > 0 else ((0.35, -0.72), (-1.62, -3.30))):
            L = z0 - z1
            x = 0.64 * sd
            b.add(box(0.36, 0.030, L, 0.010, 2).at(x, -0.13, (z0 + z1) / 2), 'strap', 'body', tag='one')
            b.add(box(0.030, 0.34, L, 0.008).at(0.825 * sd, 0.07, (z0 + z1) / 2), 'strap', 'body', tag='one')
            for z in np.linspace(z0 - 0.10, z1 + 0.10, 4):
                b.add(tube([(x - 0.15 * sd, -0.145, z), (x - 0.15 * sd, FLOOR, z)], 0.011, 8), 'steel', 'body', 'benchleg', 'one')
    b.add(tube([(0.30, 1.10, 0.45), (0.30, 1.085, -1.5), (0.30, 1.07, -3.45)], 0.005, 6, 0.4), 'steel', 'body', tag='one')
    b.add(box(0.12, 0.05, 0.30, 0.02, 2).at(0, 1.18, -1.2), 'lamp', 'body', tag='one')


def outside(b):
    """등과 배에 달린 것들: 안테나들, 검은 기둥, 배의 둥근 덮개, 손잡이."""
    top = lambda z: form.ring(z, 65)[0, 1]
    # 조종석 뒤의 안테나 기둥
    def mast(z0, y0, z1, y1, c0, c1, t0, t1, mat):
        rings = []
        for k in np.linspace(0, 1, 9):
            c, t = c0 + (c1 - c0) * k, t0 + (t1 - t0) * k
            rings.append([(t / 2 * math.sin(a) * (1 if math.cos(a) > 0 else 1 - 0.35 * (-math.cos(a))), y0 + (y1 - y0) * k, z0 + (z1 - z0) * k + c / 2 * math.cos(a)) for a in np.linspace(0, 2 * math.pi, 17)[:-1]])
        return loft(rings, smooth=60)
    b.add(mast(0.97, 1.36, 0.95, 2.36, 0.085, 0.036, 0.034, 0.016, 'olive'), 'olive', 'body')
    b.add(box(0.075, 0.012, 0.16, 0.004).at(0, 1.396, 0.97), 'olive', 'body')
    b.add(ball(0.014, 12, 8).at(0, 2.365, 0.95), 'white', 'body')
    b.add(mast(-3.36, top(-3.36) - 0.01, -3.64, 1.765, 0.095, 0.026, 0.030, 0.012, 'olive'), 'olive', 'body')
    b.add(box(0.070, 0.010, 0.17, 0.003).rot('x', -1.5).at(0, top(-3.36) + 0.003, -3.37), 'olive', 'body')
    # 날개 가운데에 선 넓적한 큰 안테나(주인의 사진과 앞모습 그림)
    r = form.ring(-0.10, 385)
    x0, z0 = 0.205, -0.10
    y = float(np.interp(x0, r[:60, 0], r[:60, 1]))
    def plan(k, w, h, yy, lean=0.0):
        return [(x0 + sx, yy, z0 + lean + sz) for sz, sx in superpts(w, h, 2.6, 40)]
    rings = [plan(0, 0.232, 0.112, y - 0.05), plan(0, 0.232, 0.112, y + 0.012), plan(0, 0.222, 0.102, y + 0.016), plan(0, 0.219, 0.096, y + 0.030)]
    for t in np.linspace(0.0, 1.0, 5):
        rings.append(plan(0, 0.216 - 0.024 * t, 0.094 - 0.008 * t, y + 0.05 + 0.95 * t, -0.02 * t))
    for a in np.linspace(0, math.pi / 2, 8)[1:]:
        q = math.cos(a) ** 0.6 if a < 1.55 else 0.12
        rings.append(plan(0, 0.192 * (0.25 + 0.75 * q), 0.086 * q, y + 1.0 + 0.092 * math.sin(a), -0.02))
    b.add(loft(rings, smooth=40), 'mast', 'body')
    b.bolts([np.array(p) + [0, 0.0135, 0] for p in plan(0, 0.2265, 0.1065, y)[::4]], (0, 1, 0), 0.0055, 0.005, 'steel', 'body')
    b.add(sweep(np.array(plan(0, 0.1925, 0.0865, y + 0.985, -0.02)), rrect(0.012, 0.006, 0.002, 1), closed=True, up=(0, 1, 0), smooth=40), 'steel_dark', 'body')
    # 안테나 줄: 기둥 꼭대기에서 꼬리날개로
    a, c = np.array([0, 2.352, 0.95]), np.array([0, 3.18, -6.42])
    P = [a + (c - a) * t - np.array([0, 0.10 * 4 * t * (1 - t), 0]) for t in np.linspace(0, 1, 15)]
    b.add(tube(P, 0.0022, 5, 1.0), 'wire', 'body')
    for t in (0.045, 0.955):
        q = a + (c - a) * t - np.array([0, 0.10 * 4 * t * (1 - t), 0])
        b.add(lathe([(0, -0.032), (0.009, -0.026), (0.012, 0), (0.009, 0.026), (0, 0.032)], 12, smooth=60).aim(q, q + c - a), 'white', 'body', 'insul')
    q = np.array([0.0, 2.30, 0.93])
    b.add(tube([q + [0, 0.01, 0], (-0.05, 1.85, 0.68), (-0.10, 1.40, 0.42)], 0.0022, 5, 0.15), 'wire', 'body')
    # 배의 둥근 덮개(사진과 영상)
    z, w = -3.95, 0.27
    y = -0.745
    rings = []
    for h, k in ((0.0, 0.45), (-0.035, 0.45), (-0.055, 0.80), (-0.075, 0.94), (-0.105, 1.0), (-0.145, 0.97), (-0.175, 0.86), (-0.192, 0.62), (-0.200, 0.30)):
        rings.append([(w * k * math.copysign(abs(math.sin(a)) ** 0.8, math.sin(a)), y + h, z + 0.50 * k * math.copysign(abs(math.cos(a)) ** 0.8, math.cos(a))) for a in np.linspace(0, 2 * math.pi, 41)[:-1]])
    b.add(loft(rings, smooth=45), 'pod', 'body')
    P = np.array(rings[4])
    b.add(sweep(P, rrect(0.012, 0.006, 0.002, 1), closed=True, up=(0, 1, 0), smooth=40), 'pod', 'body')
    b.bolts([np.array(rings[4][i]) + [0, 0.012, 0] for i in range(0, 40, 4)], (0, 1, 0), 0.006, 0.004, 'steel', 'body')
    # 배의 T자 안테나 둘
    for z in (-3.20, -5.55):
        y = form.ring(z, 65)[-1, 1]
        b.add(mast(z, y + 0.02, z - 0.01, y - 0.125, 0.075, 0.055, 0.022, 0.018, 'grey'), 'grey', 'body')
        b.add(prism(slot2(0.055, 0.27), 0.012, b=0.004, axis='y').at(0, y - 0.128, z - 0.01), 'grey', 'body')
    # 등의 손잡이(주황)와 이음 고리
    for z in (-4.93,):
        y = top(z)
        b.add(tube([(0.055, y - 0.03, z), (0.055, y + 0.055, z), (-0.055, y + 0.055, z), (-0.055, y - 0.03, z)], 0.008, 10, bend=0.022), 'ochre', 'body')
    c, n = on_body(-4.13, 1.17)
    b.add(torus(0.046, 0.006, 'z', 28, 8).mat3(look(n) @ np.diag([1.3, 0.7, 1])).at(*(c + n * 0.004)), 'black', 'body')
    # 옆구리의 덮개판(옆 그림): 붉은 표지가 놓인 긴 판과 작은 판 셋, 둥근 뚜껑과 꼭지
    for z, y, hz, hy, s in ((-4.888, 0.930, 0.078, 0.232, 14), (-4.660, 0.308, 0.077, 0.139, 8), (-5.062, 0.312, 0.073, 0.139, 8), (-4.898, -0.266, 0.073, 0.137, 8)):
        plate(b, flank, z, y, hz, hy, 14.0, 'body', s, 0.0022, inset=0.011)
    plate(b, flank, -4.090, -0.116, 0.074, 0.074, 2.0, 'body', 0, 0.0055)
    plate(b, flank, -4.090, -0.116, 0.056, 0.056, 2.0, 'body', 8, 0.0085)
    plate(b, flank, -3.324, 0.474, 0.045, 0.045, 2.0, 'body', 6, 0.0060)
    # 등과 배의 점검창(위와 아래에서 본 그림): 날개 가운데의 긴 것, 등의 나사 박은 상자, 배의 것 다섯
    plate(b, top_of(0.02), 0.02, -0.275, 0.275, 0.115, 2.6, 'body', 18, both=False)
    f = top_of(-2.67)
    t = [(z, c) for z, c in rrect(0.90, 0.33, 0.018, 3)]
    b.add(solid(loft([f(np.array([-2.67 + z * k for z, _ in t]), np.array([0.335 + c * k for _, c in t]), o) for o, k in ((-0.03, 1.0), (0.022, 1.0), (0.028, 0.985))], smooth=30)), 'skin_edge', 'body', skin='body')
    for z in (0.415, 0.0, -0.415):
        for c in (0.135, -0.135):
            q, m = f(-2.67 + z, 0.335 + c, 0.0277), unit(f(-2.67 + z, 0.335 + c, 0.04) - f(-2.67 + z, 0.335 + c, 0.0))
            b.rivets([q], m, 0.0085, 0.0030, 'skin_rivet')
    for z, c, hz, hc, k, s in ((0.31, 0.0, 0.17, 0.18, 7, 14), (-0.06, -0.37, 0.15, 0.15, 3.2, 14), (-0.36, 0.36, 0.115, 0.150, 5, 12), (-0.72, -0.70, 0.130, 0.110, 5, 10), (-2.04, 0.0, 0.215, 0.110, 2.6, 16)):
        plate(b, top_of(z, True), z, c, hz, hc, k, 'body', s, both=False)
    f = top_of(-0.63, True)
    R = [[f(-0.63 + a * 0.185 * k, 0.70 + c * 0.120 * k, o) for a, c in superpts(1.0, 1.0, 3.0, 32)] for o, k in ((-0.006, 1.0), (0.012, 0.99), (0.026, 0.94), (0.034, 0.84), (0.038, 0.60), (0.039, 0.25))]
    b.add(solid(loft(R, smooth=50)), 'skin_edge', 'body', skin='body')
    y = form.ring(-0.81, 65)[-1, 1]
    b.add(mast(-0.81, y + 0.02, -0.85, y - 0.170, 0.110, 0.060, 0.018, 0.010, 'blue'), 'blue', 'body')
    y = form.ring(-2.25, 65)[-1, 1] + 0.012
    b.add(tube([(-0.36, y + 0.03, -2.22), (-0.36, y - 0.050, -2.22), (-0.36, y - 0.062, -2.44)], 0.016, 14, bend=0.03), 'blue', 'body')
    # 날개 앞 등의 작은 덮개와 병 모양 덮개(위에서 본 그림)
    b.add(lathe([(0.075, -0.01), (0.070, 0.020), (0.050, 0.038), (0.020, 0.046), (0, 0.047)], 24, 'y', smooth=60).scale(0.62, 1, 1.5).at(-0.33, 1.345, 0.36), 'skin_green', 'body')
    b.add(lathe([(0.050, -0.01), (0.044, 0.030), (0.020, 0.046), (0, 0.048)], 20, 'y', smooth=60).scale(0.7, 1, 1.4).at(-0.02, 1.36, 0.42), 'skin_green', 'body')


def build(b):
    hull(b)
    for sd in (1, -1):
        for z in WIN_Z[:3]:
            window(b, z, WIN_Y, sd)
    doors(b)
    canopy(b)
    cabin(b)
    outside(b)
