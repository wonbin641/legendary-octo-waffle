"""꼬리: 세로 꼬리날개와 방향타(앞으로 내민 뿔), 가로 꼬리날개와 승강타, 받침대, 뿌리의 이음."""
import math
import numpy as np
import form
import wings
from form import TP, HINGE, RIB, FLAP
from hold import *

HORN = (1.91, 3.03)                # 방향타가 앞으로 내민 높이
REACH = 0.32
G = 0.012
RIBY = 0.285                       # 방향타의 갈비뼈 사이


def rear(y, horn=False):
    """꼬리날개가 끝나는 선."""
    return np.maximum(form.gap(y) + (REACH if horn else 0.0), form._zr(y))


def fin_part(ys, horn):
    R = []
    for y in ys:
        f, r = float(form._zf(y)), float(rear(y, horn))
        t = np.linspace(0, 1, 21) ** 1.9
        z = f + (r - f) * t
        x = form.fin_half(y, z)
        x[0] = 0
        if r <= form._zr(y) + 1e-6:
            x[-1] = 0.0006
        L = np.column_stack([x, np.full(21, y), z])
        R.append(np.vstack([L[::-1], L[1:] * [-1, 1, 1]]))
    return loft(R, smooth=32)


def rud_sag(y, z, h):
    f = np.mod((y - 0.12) / RIBY, 1.0)
    k = form.smooth(-0.04, -0.16, z - (form.gap(y) + (REACH if h else 0)))
    return (1 - (2 * f - 1) ** 2) * 0.0030 * k


def rud_part(ys, horn):
    R = []
    for y in ys:
        z0 = float(form.gap(y)) + (REACH if horn else 0.0) - G
        e = float(form._zr(y))
        h = float(form.fin_half(y, z0))
        q = h * 0.95
        a = np.linspace(0, math.pi / 2, 6)
        nose = [(h * math.sin(v), z0 - q + q * math.cos(v)) for v in a]          # 가운데 앞 -> 옆
        t = np.linspace(0, 1, 13)[1:]
        z = z0 - q + (e - z0 + q) * t
        x = np.maximum(form.fin_half(y, z) - rud_sag(y, z, horn), 0.0012)
        half = np.array(nose + list(zip(x, z)))
        half[5, 0] = float(form.fin_half(y, z0 - q))
        L = np.column_stack([half[:, 0], np.full(len(half), y), half[:, 1]])
        R.append(np.vstack([L[::-1], L[1:] * [-1, 1, 1]]))
    return loft(R, smooth=32)


def ribs_y(a, b):
    k0, k1 = math.floor((a - 0.12) / RIBY) - 1, math.ceil((b - 0.12) / RIBY) + 1
    y = [0.12 + RIBY * (k + f) for k in range(k0, k1) for f in (0.0, 0.08, 0.30, 0.5, 0.70, 0.92)]
    return np.array([a] + [v for v in y if a + 0.012 < v < b - 0.012] + [b])


def fin(b):
    c = form.CUT
    b.add(fin_part(np.linspace(c, HORN[0], 5), False), 'skin', 'body', skin='fin')
    b.add(fin_part(np.linspace(HORN[0], HORN[1], 13), True), 'skin', 'body', skin='fin')
    top = form.FINTOP
    b.add(fin_part(np.concatenate([np.linspace(HORN[1], 3.36, 6), top - (top - 3.36) * (1 - np.sin(np.linspace(0, math.pi / 2, 14)[1:]))]), False), 'skin', 'body', skin='fin')
    ylow = np.concatenate([0.150 + 0.13 * (1 - np.cos(np.linspace(0.1, math.pi / 2, 7))), ribs_y(0.30, HORN[0] + G)])
    b.add(rud_part(ylow, False), 'skin', 'rudder', skin='fin')
    b.add(rud_part(ribs_y(HORN[0] + G, HORN[1] - G), True), 'skin', 'rudder', skin='fin')
    b.add(rud_part(np.concatenate([ribs_y(HORN[1] - G, 3.36)[:-1], np.linspace(3.36, 3.462, 6)]), False), 'skin', 'rudder', skin='fin')
    # 틈을 덮는 겉판의 끝(양옆)
    for ys, h in ((np.linspace(0.20, HORN[0] - 0.006, 9), 0.0), (np.linspace(HORN[0] + G, HORN[1] - G, 7), REACH), (np.linspace(HORN[1] + 0.004, 3.40, 5), 0.0)):
        O, I = [], []
        for y in ys:
            z = float(form.gap(y)) + h + np.array([0.006, -0.004, -0.017])
            x = form.fin_half(y, z)
            O.append(np.column_stack([x + 0.0005, np.full(3, y), z]))
            I.append(np.column_stack([x - 0.0012, np.full(3, y), z]))
        b.both(shell(np.array(O), np.array(I), 30), 'skin', 'body', skin='fin')
    # 방향타의 조절판(뒤 가장자리)과 뒤 등
    for sd in (1, -1):
        q = [(0.24, 0.0), (0.24, 0.115), (1.07, 0.115), (1.07, 0.0)]
        P, N = [], []
        for (y0, d0), (y1, d1) in zip(q[:-1], q[1:]):
            for t in np.linspace(0, 1, 9)[:-1]:
                y, d = y0 + (y1 - y0) * t, d0 + (d1 - d0) * t
                z = float(form._zr(y)) + max(d, 0.004)
                x = float(form.fin_half(y, z))
                P.append([(x + 0.0006) * sd, y, z])
                N.append(unit([sd, 0, -0.10]))
        b.add(ribbon(np.array(P), np.array(N), 0.004, closed=False), 'gap', 'rudder', tag='flat')
    for y in (0.36, 0.95):
        z = float(form._zr(y)) + 0.115
        b.add(cyl(0.007, 0.10, 'y', 0.002, 10).at(float(form.fin_half(y, z)) + 0.008, y, z), 'steel', 'rudder', 'tabhinge')
    y = 0.165
    z = float(form._zr(0.20))
    b.add(ball(1.0, 16, 8).scale(0.022, 0.026, 0.040).at(0, 0.235, float(form._zr(0.235)) - 0.006), 'lampglass', 'rudder')
    b.add(box(0.034, 0.066, 0.040, 0.008, 2).at(0, 0.235, float(form._zr(0.235)) + 0.016), 'skin_dark', 'rudder')
    # 경첩: 틈에 보이는 쇠
    for y in (0.62, 1.36, 1.93, 3.012, 3.30):
        z = float(form.gap(y))
        b.add(cyl(0.014, 0.05, 'y', 0.003, 12).at(0, y, z - 0.004) + box(0.022, 0.036, 0.05, 0.004).at(0, y, z + 0.010), 'steel', 'body', 'rudhinge')
    for y, s in ((HORN[0] + 0.006, 1), (HORN[1] - 0.006, -1)):
        for sd in (1, -1):
            x = float(form.fin_half(y, form.gap(y) + 0.02))
            b.add(box(0.012, 0.030, 0.052, 0.003).at((x + 0.002) * sd, y - s * 0.014, float(form.gap(y)) + 0.028), 'black', 'body', 'hornstop')


def slant(x, z):
    """승강타 안쪽 끝을 비스듬히 자름(방향타가 돌 자리)."""
    H, c = HINGE['TP'], TP.chord
    return x + 0.36 * (1 - form.smooth(0.17, 0.62, x)) * np.clip((z - H) / (c - H), 0, 1)


def elevator():
    H = HINGE['TP'] + G
    R = []
    a, _, e = FLAP['TP']
    xs = np.concatenate([wings.stations('TP', a, TP.x1 - 0.34), TP.x1 - 0.34 * (1 - np.sin(np.linspace(0, math.pi / 2, 11)[1:])) - 0.0004])
    for x in xs:
        _, end = TP.edges(x)
        if end - H < 0.07:
            break
        t, u = float(TP.flat(x, H, 1)), float(TP.flat(x, H, -1))
        r = (t - u) / 2
        q = r * 0.95
        th = np.linspace(math.pi / 2, -math.pi / 2, 9)
        nose = TP.place(x, H + q - q * np.cos(th), (t + u) / 2 + r * np.sin(th))
        z = H + q + (end - H - q) * np.linspace(0, 1, 9)[1:]
        X = slant(x, z)
        up = TP.at(X, z, 1, -wings.sag('TP', X, z))
        lo = TP.at(X, z, -1, -wings.sag('TP', X, z))
        for i in (0, 8):
            nose[i] = TP.at(x, H + q, 1 if i == 0 else -1)
        R.append(np.vstack([up[::-1], nose, lo]))
    return loft(R, smooth=32)


def plane(b):
    H = HINGE['TP']
    xs = np.concatenate([wings.stations('TP', TP.x0, TP.x1 - 0.34), TP.x1 - 0.34 * (1 - np.sin(np.linspace(0, math.pi / 2, 12)[1:])) - 0.0004])
    b.both(wings.panel('TP', np.unique(np.round(xs, 5)), None, H), 'skin', 'body', skin='TP')
    b.both(elevator(), 'skin', 'elev_l', skin='TP')
    wings.lips(b, 'TP', wings.stations('TP', FLAP['TP'][0] + 0.004, 3.36), 1)
    # 조절판
    c = TP.chord
    P = [TP.at(x, z, 1, 0.0008) for x, z in ((0.80, c - 0.004), (0.80, c - 0.11), (1.05, c - 0.11), (1.30, c - 0.11), (1.62, c - 0.11), (1.62, c - 0.004))]
    b.both(ribbon(np.array(P), np.tile([0, 1.0, -0.05], (6, 1)), 0.004, closed=False), 'gap', 'elev_l', tag='flat')
    for x in (0.95, 1.47):
        b.both(cyl(0.007, 0.09, 'x', 0.002, 10).at(*TP.at(x, c - 0.11, 1, 0.006)), 'steel', 'elev_l', 'tabhinge2')
    # 경첩
    for x in (0.55, 1.75, 2.95):
        p, q = TP.at(x, H - 0.05, -1), TP.at(x, H + 0.03, -1)
        b.both(box(0.012, 0.050, 0.16, 0.004).at(*((p + q) / 2 + [0, -0.018, 0])), 'blue', 'body', 'elevhinge')
        b.both(cyl(0.011, 0.03, 'x', 0.002, 12).at(*(q + [0, -0.026, -0.01])), 'steel', 'body', 'elevpin')


def strut(b):
    """가로 꼬리날개를 받치는 납작한 기둥."""
    A, B = np.array([1.54, 1.455, -7.13]), np.array([0.262, 0.40, -7.13])
    L = np.linalg.norm(B - A)
    d = (B - A) / L
    n = np.array([d[1], -d[0], 0.0])
    R = []
    m = 32
    for k in np.unique(np.concatenate([np.linspace(0, 0.34, 15), np.linspace(0.34, 0.86, 7), np.linspace(0.86, 1, 7)])):
        t, u = k * L, (1 - k) * L
        f = lambda v, r, a: a * (1 - math.sqrt(max(0.0, 1 - (1 - min(max(v, 0) / r, 1)) ** 2)))
        zf = 0.105 + f(t, 0.40, 0.275) + f(u, 0.14, 0.055)
        zr = 0.110 + f(t, 0.40, 0.290) + f(u, 0.14, 0.055)
        th = 0.052 - 0.016 * float(form.smooth(0.22, 0.0, t))
        a = np.linspace(0, 2 * math.pi, m + 1)[:-1]
        c = (1 - np.cos(a)) / 2
        o = A + d * t
        w = np.sign(np.sin(a)) * form.naca(c) * th
        R.append(o + np.outer(w, n) + np.outer(zf - (zf + zr) * c, [0, 0, 1.0]))
    b.both(loft(R, smooth=50), 'tstrut', 'body')
    for z in (-6.86, -7.40):
        q = np.array([1.50, 1.415, z])
        b.both(box(0.09, 0.05, 0.075, 0.010, 2).at(*q), 'blue', 'body', 'tsfoot')
        b.both(cyl(0.011, 0.075, 'z', 0.002, 12).at(*(q + [0, -0.018, 0])), 'steel', 'body', 'tspin')
    b.both(ball(1.0, 24, 12).scale(0.030, 0.065, 0.150).at(0.262, 0.395, -7.13), 'skin_green', 'body')
    b.both(cyl(0.013, 0.09, 'z', 0.002, 12).at(0.285, 0.425, -7.13), 'steel', 'body')


def wall(z, y):
    """가로 꼬리날개가 붙는 벽: 동체 꼬리와 세로 꼬리날개를 함께 본 반폭."""
    f = float(form.fin_half(y, z))
    if y >= form.CUT - 0.004:
        return f
    r = form.ring(float(np.clip(z - 0.110 * (y - 0.65) * float(form.smooth(-6.5, -7.6, z)), -7.79, 2.7)), 193)
    return max(f, float(np.interp(-y, -r[:, 1], r[:, 0])) if y < r[0, 1] else 0.0)


def build(b):
    fin(b)
    plane(b)
    strut(b)
    wings.fairing(b, 'TP', 0.085, 0.090, 0.085, wall, 0.62, 0.06)
