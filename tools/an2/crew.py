"""조종석 안(계기판, 조종간, 의자)과 사람 넷(조종사 둘, 기관총 사수 둘), 양옆의 기관총.

기관총은 특정한 총을 옮긴 것이 아니라, 멀리서 기관총으로 보이는 단순한 모양입니다(겉모습만).
"""
import math
import numpy as np
import form
from hold import *
from body import GUN_Z, WIN_Y, WIN_R, FLOOR, on_body, BASE

PX, PY, PZ = 0.415, 0.300, 1.060             # 조종사 엉덩이 자리
WALL = 0.952                                 # 기관총이 걸린 창의 자리


def limb(pts, rs, n=14, sx=1.0, smooth_=70):
    """자리마다 굵기가 다른 팔다리."""
    P = spline(pts, 0.035)
    L = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))])
    k = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(np.array(pts, float), axis=0), axis=1))])
    r = np.interp(L / L[-1], k / k[-1], rs)
    return sweep(P, [(a * sx, c) for a, c in circle(1.0, n)], smooth=smooth_, scale=r)


def torso(hip, neck, w, d, lean=(0, 0, 1)):
    """엉덩이에서 목까지의 몸통. w 어깨의 반폭, d 앞뒤 반폭."""
    hip, neck = np.array(hip, float), np.array(neck, float)
    ax = unit(neck - hip)
    f = unit(np.array(lean, float) - ax * (np.array(lean, float) @ ax))
    s = np.cross(ax, f)
    H = np.linalg.norm(neck - hip)
    rings = []
    for k, a, c, o in ((0.0, 0.78, 0.92, 0), (0.12, 0.84, 1.02, 0), (0.30, 0.80, 0.98, 0.01), (0.52, 0.90, 1.08, 0.015), (0.70, 1.00, 1.08, 0.01), (0.82, 0.98, 0.94, 0), (0.90, 0.80, 0.74, -0.01), (0.96, 0.46, 0.60, -0.005), (1.0, 0.33, 0.56, 0)):
        c0 = hip + ax * H * k + f * o
        rings.append([c0 + s * w * a * math.copysign(abs(math.cos(t)) ** 0.85, math.cos(t)) + f * d * c * math.copysign(abs(math.sin(t)) ** 0.85, math.sin(t)) for t in np.linspace(0, 2 * math.pi, 25)[:-1]])
    return loft(rings, smooth=70)


def skull():
    """얼굴: 눈·코·입 둘레를 촘촘히 나눈 공을 눌러 빚음. (점, 면, 입술인 면)"""
    g = lambda x, m, s: np.exp(-((x - m) / s) ** 2)
    la = np.radians(np.concatenate([[-90, -78, -66, -56, -48, -42, -38], np.arange(-35, -15, 1.5), np.arange(-15, 16, 2.5), [19, 25, 32, 41, 52, 64, 77, 90]]))
    lo = np.radians(np.concatenate([np.arange(-60, 61, 3.0), np.arange(68, 300, 14.0)]))
    A, O = np.meshgrid(la, lo, indexing='ij')
    cx, cy, cz = np.cos(A) * np.sin(O), np.sin(A), np.cos(A) * np.cos(O)
    fr = np.clip(cz, 0, 1) ** 0.5
    low = np.clip(-cy, 0, 1)
    ax = np.abs(cx)
    x = cx * 0.077 * (1 - 0.27 * low ** 1.7)
    y = cy * 0.114
    z = cz * 0.097 * (1 - 0.05 * low)
    w = 0.120 + 0.075 * g(cy, -0.150, 0.055)
    nose = np.interp(cy, [-0.235, -0.205, -0.150, -0.10, 0.06, 0.20], [0.0, 0.010, 0.0235, 0.0215, 0.0085, 0.0]) * np.exp(-np.abs(cx / w) ** 2.4)
    wing = 0.0055 * g(ax, 0.155, 0.050) * g(cy, -0.165, 0.045)
    brow = 0.0055 * g(cy, 0.21, 0.075) * (ax < 0.75)
    sock = -0.0085 * g(ax, 0.40, 0.17) * g(cy, 0.075, 0.105)
    bone = 0.0045 * g(ax, 0.60, 0.17) * g(cy, -0.09, 0.13)
    chin = 0.0085 * g(cy, -0.72, 0.15) * g(cx, 0, 0.30) - 0.0030 * g(cy, -0.535, 0.055) * g(cx, 0, 0.30)
    up, dn = g(cx, 0, 0.27) * g(cy, -0.345, 0.030), g(cx, 0, 0.24) * g(cy, -0.420, 0.034)
    lips = 0.0060 * up + 0.0068 * dn - 0.0050 * g(cy, -0.384, 0.012) * g(cx, 0, 0.30) - 0.0012 * g(cx, 0, 0.035) * g(cy, -0.29, 0.05)
    z = z + (nose + wing + brow + sock + bone + chin + lips) * fr
    x = x + np.sign(cx) * (bone * 0.8 + wing * 0.6) * fr
    P = np.stack([x, y, z], -1)
    n = P.shape[1]
    fs, red = [], []
    for i in range(P.shape[0] - 1):
        for j in range(n):
            k = (j + 1) % n
            fs.append((i * n + j, i * n + k, (i + 1) * n + k, (i + 1) * n + j))
            q = max(up[i, j], up[i + 1, k]), max(dn[i, j], dn[i + 1, k])
            red.append(cz[i, j] > 0.3 and max(q) > 0.42)
    return P.reshape(-1, 3), fs, red


def head(b, at, bone, R=np.eye(3), helmet='leather', tag='one', name='p'):
    """머리: 얼굴에 바람막이 안경, 가죽 비행모(귀덮개, 송수화기) 또는 철모. at은 머리 가운데, 얼굴은 +z."""
    at = np.array(at, float)

    def put(p, m, nm):
        p.co = p.co @ np.asarray(R).T + at
        b.add(p, m, bone, 'hd_%s_%s' % (helmet, nm), tag)
    co, fs, red = skull()
    for m, want in (('face', False), ('lip', True)):
        put(weld(Piece(co.copy(), [f for f, r in zip(fs, red) if r == want], 70)), m, m)
    put(limb([(0, -0.055, -0.012), (0, -0.150, -0.020)], [0.052, 0.058]), 'face', 'neck')
    # 바람막이 안경: 얼굴에 붙는 고무 테, 쇠 테, 어두운 유리
    for s in (1, -1):
        def cup(k, z, o=0.0):
            return [(c * 0.0335 * k, a * 0.0265 * k, z + o) for c, a in superpts(1.0, 1.0, 2.7, 30)]
        def seat(p):
            return p.rot('y', 15 * s).at(0.0345 * s, 0.012, 0.0)
        put(seat(loft([cup(1.16, 0.066), cup(1.18, 0.082), cup(1.10, 0.0965), cup(0.98, 0.0975), cup(0.96, 0.090)], caps=False, smooth=60)), 'black', 'gog%d' % s)
        put(seat(sweep(np.array(cup(1.03, 0.0975)), circle(0.0024, 8), closed=True, up=(0, 0, 1), smooth=70)), 'steel_dark', 'gogr%d' % s)
        put(seat(solid(loft([cup(1.0, 0.0955), cup(0.66, 0.0975), cup(0.30, 0.0985)], smooth=70))), 'dial', 'gogl%d' % s)
    put(cyl(0.0055, 0.022, 'x', 0.001, 10).at(0, 0.018, 0.1035), 'black', 'gogb')
    r = (0.0985, 0.119) if helmet == 'leather' else (0.0835, 0.104)
    a = np.radians(np.linspace(28, 332, 33))
    band = [(r[0] * math.sin(t), 0.014 + 0.012 * (1 - math.cos(t)) / 2, r[1] * math.cos(t) - 0.006) for t in a]
    put(sweep(np.array(band), rrect(0.0030, 0.020, 0.001, 1), up=(0, 1, 0), smooth=60), 'rubber', 'gogs')
    if helmet == 'leather':
        # 가죽 비행모: 얼굴 둘레를 매끈하게 도려낸 껍데기와 말아 박은 가장자리, 가운데 솔기
        ph = np.linspace(0, 2 * math.pi, 49)[:-1]
        u = np.sin(ph)
        op = np.radians(np.where(u > 0, 63 - 21 * u, 63 + 50 * np.abs(u) ** 1.6))
        G = []
        for t in np.linspace(0.0, 1.0, 15):
            th = (math.pi - op) * t
            d = np.stack([np.sin(th) * np.cos(ph), np.sin(th) * np.sin(ph), -np.cos(th)], 1)
            G.append(d * [0.0945, 0.123, 0.113] + [0, 0.007, -0.005])
        G = np.array(G)
        q = sheet(np.concatenate([G, G[:, :1]], 1), False, 70)
        f = q.faces[len(q.faces) // 2]
        if np.cross(q.co[f[1]] - q.co[f[0]], q.co[f[2]] - q.co[f[0]]) @ (q.co[f[0]] - [0, 0.007, -0.005]) < 0:
            q.faces = [f[::-1] for f in q.faces]
        put(q, 'leather', 'cap')
        put(sweep(G[-1], circle(0.0042, 8), closed=True, up=(0, 0, 1), smooth=70), 'leather', 'hem')
        k = np.radians(np.linspace(48, 200, 27))
        put(sweep(np.array([(0, 0.007 + 0.1240 * math.sin(t), -0.005 + 0.1140 * math.cos(t)) for t in k]), rrect(0.0120, 0.0030, 0.001, 1), up=(1, 0, 0), smooth=60), 'leather', 'seam')
        for s in (1, -1):
            put(lathe([(0, 0.034), (0.024, 0.033), (0.034, 0.027), (0.039, 0.014), (0.043, 0.004), (0.043, -0.012)], 28, 'x', smooth=50).scale(1, 1.12, 0.96).at(0.0, 0, 0).mat3(np.diag([1.0, 1, 1]) if s > 0 else np.diag([-1.0, 1, 1])).at(0.0850 * s, -0.012, -0.004), 'black', 'ear%d' % s)
            put(limb([(0.082 * s, -0.045, 0.012), (0.062 * s, -0.088, 0.040), (0.020 * s, -0.119, 0.055), (0, -0.1215, 0.056)], [0.010, 0.010, 0.010, 0.010], 10, 0.35), 'leather', 'chin%d' % s)
        put(tube([(0.100, -0.030, 0.012), (0.082, -0.060, 0.070), (0.036, -0.060, 0.108)], 0.0032, 8), 'black', 'mic')
        put(ball(1.0, 14, 10).scale(0.011, 0.0085, 0.008).at(0.026, -0.058, 0.111), 'black', 'mic2')
        put(tube([(a_, 0.007 + 0.1290 * math.sin(t), -0.003) for a_, t in ((0.0995 * math.cos(v), v) for v in np.radians(np.linspace(6, 174, 21)))], 0.0045, 8), 'steel_dark', 'band')
    else:
        q = ball(1.0, 36, 14, 'y', 2, 90)
        c = q.co
        q.co = np.column_stack([c[:, 0] * 0.118, c[:, 1] * 0.110 + 0.034, c[:, 2] * 0.138 - 0.004])
        put(q, 'helmet', 'helm')
        put(lathe([(1.0, 0.0), (1.10, -0.10), (1.12, -0.13), (1.09, -0.12), (0.97, 0.0)], 36, 'y', smooth=50).scale(0.118, 0.110, 0.138).at(0, 0.036, -0.004), 'helmet', 'brim')
        for s in (1, -1):
            put(ball(1.0, 16, 10).scale(0.010, 0.031, 0.019).rot('y', -18 * s).at(0.0785 * s, -0.004, -0.010), 'face', 'lug%d' % s)
            put(tube([(0.098 * s, 0.03, 0.0), (0.078 * s, -0.05, 0.030), (0.0, -0.121, 0.060)], 0.0045, 6), 'strap', 'chin%d' % s)


def pilot(b, sd):
    bone = 'head_l' if sd > 0 else 'head_r'
    x = PX * sd
    add = lambda p, m, n: b.add(p.at(x, 0, 0), m, 'body', 'pl_' + n, 'one')
    # 의자
    add(box(0.42, 0.055, 0.42, 0.016, 2).at(0, PY - 0.115, PZ + 0.05), 'leather', 'seat')
    add(box(0.42, 0.62, 0.050, 0.018, 2).rot('x', -10).at(0, PY + 0.190, PZ - 0.215), 'leather', 'back')
    add(box(0.24, 0.15, 0.045, 0.018, 2).rot('x', -8).at(0, PY + 0.590, PZ - 0.275), 'leather', 'rest')
    add(box(0.36, 0.42, 0.34, 0.010).at(0, PY - 0.35, PZ + 0.05), 'steel_dark', 'pan')
    # 사람
    add(torso((0, PY - 0.06, PZ - 0.02), (0, PY + 0.500, PZ - 0.085), 0.205, 0.118), 'leather', 'body')
    add(torus(0.075, 0.034, 'y', 26, 10).rot('x', 8).scale(1.05, 1, 1.0).at(0, PY + 0.505, PZ - 0.080), 'fur', 'collar')
    for s in (1, -1):
        sh = np.array([0.195 * s, PY + 0.405, PZ - 0.060])
        el = np.array([0.255 * s, PY + 0.165, PZ + 0.135])
        ha = np.array([0.128 * s, PY + 0.245, PZ + 0.415])
        add(limb([sh, el, ha], [0.068, 0.054, 0.040], 14), 'leather', 'arm%d' % s)
        add(ball(0.069, 16, 10).at(*sh), 'leather', 'shoulder')
        add(ball(1.0, 14, 8).scale(0.040, 0.048, 0.050).at(*(ha + [0, 0.004, 0.022])), 'glove', 'hand')
        add(limb([(0.095 * s, PY - 0.03, PZ + 0.02), (0.135 * s, PY + 0.055, PZ + 0.420), (0.125 * s, PY - 0.36, PZ + 0.62)], [0.088, 0.066, 0.050], 14), 'cloth', 'leg%d' % s)
        add(box(0.095, 0.080, 0.24, 0.024, 3).rot('x', 12).at(0.125 * s, PY - 0.405, PZ + 0.675), 'black', 'boot')
        add(limb([(0.075 * s, PY + 0.43, PZ + 0.020), (0.085 * s, PY + 0.20, PZ + 0.118), (0.10 * s, PY - 0.02, PZ + 0.110)], [0.016, 0.016, 0.016], 8, 0.3), 'strap', 'belt%d' % s)
    head(b, (x, PY + 0.680, PZ - 0.050), bone)
    # 조종간
    add(tube([(0, -0.46, PZ + 0.62), (0, 0.18, PZ + 0.555), (0, PY + 0.245, PZ + 0.475)], 0.020, 14, 0.06), 'black', 'column')
    add(cyl(0.030, 0.07, 'z', 0.006, 18).at(0, PY + 0.245, PZ + 0.455), 'black', 'hub')
    a = np.radians(np.linspace(-25, 205, 25))
    add(tube([(0.128 * math.cos(t), PY + 0.245 + 0.120 * math.sin(t) * (-1), PZ + 0.440) for t in a], 0.0135, 10, 0.03), 'black', 'yoke')
    add(tube([(-0.122, PY + 0.245, PZ + 0.440), (0.122, PY + 0.245, PZ + 0.440)], 0.011, 10), 'black', 'bar')


def cockpit(b):
    # 계기판: 앞유리 아래의 검은 판과 둥근 계기들
    z = 2.000
    w = 0.60
    poly = [(-w, 0.30), (w, 0.30), (w, 0.545), (0.50, 0.700), (0.26, 0.775), (-0.26, 0.775), (-0.50, 0.700), (-w, 0.545)]
    b.add(prism(round2(poly, 0.04, 4), 0.022).at(0, 0, z), 'panel', 'body', tag='one')
    dial = lathe([(0.0, 0.004), (0.036, 0.004), (0.037, 0.010), (0.043, 0.010), (0.045, 0.0)], 26, smooth=30)
    pts = []
    for sx in (1, -1):
        for i in range(3):
            for j in range(2):
                pts.append((sx * (0.22 + 0.105 * i), 0.605 - 0.105 * j))
    pts += [(0.10, 0.70), (0.0, 0.70), (-0.10, 0.70), (0.052, 0.60), (-0.052, 0.60), (0.052, 0.495), (-0.052, 0.495)]
    for x, y in pts:
        b.add(dial.copy().rot('y', 180).at(x, y, z - 0.011), 'dial', 'body', 'dial', 'one')
        b.add(box(0.0022, 0.026, 0.001, 0).rot('z', (x * 977 + y * 331) % 300 - 150).at(x, y, z - 0.0165), 'white', 'body', 'needle', 'one')
    # 차양과 가운데 상자, 레버
    P = []
    for zz, y0, w in ((1.935, 0.780, 0.585), (2.02, 0.808, 0.560), (2.12, 0.806, 0.490), (2.20, 0.790, 0.395), (2.245, 0.782, 0.290)):
        P.append([(w * k, y0 - 0.30 * max(0.0, abs(w * k) - 0.24) * (1.0 if zz > 2 else 1.15), zz) for k in np.linspace(-1, 1, 13)])
    P = np.array(P)
    b.add(sheet(P, True), 'black', 'body', tag='one')
    b.add(box(0.20, 0.42, 0.36, 0.02, 2).at(0, 0.20, 1.80), 'panel', 'body', tag='one')
    for x, h, m in ((-0.05, 0.10, 'black'), (0.0, 0.12, 'navred'), (0.05, 0.09, 'yellow')):
        b.add(tube([(x, 0.40, 1.76), (x, 0.40 + h, 1.72)], 0.006, 8), 'steel', 'body', tag='one')
        b.add(ball(0.017, 14, 8).at(x, 0.405 + h, 1.718), m, 'body', 'knob', 'one')
    # 조종석 바닥과 옆 상자
    b.add(box(1.50, 0.03, 1.56, 0.004).at(0, -0.475, 1.42), 'floor', 'body', tag='one')
    b.both(box(0.12, 0.26, 0.80, 0.02, 2).at(0.79, 0.36, 1.32), 'panel', 'body', tag='one')
    b.add(box(0.26, 0.030, 0.22, 0.010, 2).at(0, 1.300, 1.16), 'panel', 'body', tag='one')


def gun(b):
    """양옆 창의 기관총. 왼쪽 것을 +x로 짓고 뒤집음. 축: 창 가운데."""
    c = np.array([WALL, WIN_Y, GUN_Z])
    R = np.stack([[0, 0, -1.0], [0, 1.0, 0], [1.0, 0, 0]], 1)                    # 조각의 z(총구 쪽)를 +x로

    def put(p, m, bone, sh=None):
        p.co = p.co @ R.T + c
        b.both(p, m, bone, sh, 'far')
    # 창을 막은 둥근 판과 공 모양 걸이
    put(lathe([(0.104, 0.012), (0.112, 0.018), (0.150, 0.012), (0.176, 0.006), (0.180, 0.0), (0.180, -0.010), (0.108, -0.014)], 44, smooth=32), 'gunring', 'body')
    for i in range(10):
        a = 2 * math.pi * (i + 0.5) / 10
        q = c + R @ np.array([0.162 * math.cos(a), 0.162 * math.sin(a), 0.0095])
        b.many2(hexbolt(0.0085, 0.007), [(look((1, 0, 0)), q)], 'steel', 'body', 'bolt85_70_1')
    put(ball(0.106, 36, 20), 'steel_dark', 'guny_l')
    put(torus(0.040, 0.010, 'z', 26, 8).at(0, 0, 0.098), 'steel_dark', 'gunp_l')
    # 총: 몸통 상자, 총열, 끝의 불꽃 가리개, 손잡이, 탄통
    put(lathe([(0.0, 0.05), (0.024, 0.05), (0.024, 0.36), (0.018, 0.375), (0.017, 0.80), (0.023, 0.81), (0.027, 0.90), (0.021, 0.902), (0.012, 0.84), (0.0, 0.84)], 24, smooth=34), 'black', 'gunp_l')
    for i in range(7):
        put(ring(0.0285, 0.023, 0.010, 'z', 0.002, 20).at(0, 0, 0.13 + 0.032 * i), 'black', 'gunp_l', 'gunfin')
    put(box(0.026, 0.040, 0.030, 0.006).at(0, 0.026, 0.70), 'black', 'gunp_l')
    put(box(0.082, 0.112, 0.36, 0.010, 2).at(0, -0.004, -0.235), 'black', 'gunp_l')
    put(box(0.092, 0.030, 0.20, 0.008, 2).at(0, 0.064, -0.215), 'black', 'gunp_l')
    for s in (1, -1):
        put(tube([(0.052 * s, 0.045, -0.405), (0.060 * s, 0.040, -0.470), (0.060 * s, -0.055, -0.480), (0.052 * s, -0.050, -0.410)], 0.011, 10, bend=0.02), 'black', 'gunp_l')
    put(box(0.115, 0.165, 0.235, 0.010, 2).at(-0.125, -0.085, -0.225), 'olive', 'gunp_l')
    for i in range(6):
        a = i / 5
        put(cyl(0.0075, 0.085, 'z', 0.002, 10).at(-0.052 - 0.062 * a, 0.045 + 0.030 * math.sin(math.pi * a) - 0.030 * a, -0.190), 'brass', 'gunp_l', 'round')


def gunner(b):
    """창가에 무릎을 꿇은 사수. 총과 함께 돎."""
    c = np.array([WALL, WIN_Y, GUN_Z])
    fl = FLOOR
    ad = lambda p, m, n: b.both(p, m, 'guny_l', None, 'one')
    ad(torso((0.150, -0.05, GUN_Z), (0.315, 0.490, GUN_Z + 0.01), 0.205, 0.120, (1, 0, 0)), 'cloth', 'body')
    for s in (1, -1):
        z = GUN_Z + s * 0.195
        sh = np.array([0.275, 0.395, z])
        ha = np.array([0.470, 0.385, GUN_Z + s * 0.062])
        el = np.array([0.300, 0.175, GUN_Z + s * 0.250])
        ad(limb([sh, el, ha], [0.066, 0.052, 0.038]), 'cloth', 'arm')
        ad(ball(0.068, 16, 10).at(*sh), 'cloth', 'sh')
        ad(ball(1.0, 14, 8).scale(0.048, 0.050, 0.038).at(*ha), 'face', 'hand')
        k = np.array([0.420 if s > 0 else 0.385, -0.115 if s > 0 else fl + 0.075, GUN_Z + s * 0.130])
        f = np.array([0.350, fl + 0.05, GUN_Z + s * 0.150]) if s > 0 else np.array([-0.020, fl + 0.055, GUN_Z + s * 0.120])
        ad(limb([(0.140, -0.05, GUN_Z + s * 0.09), k, f], [0.092, 0.070, 0.052]), 'cloth', 'leg')
        ad(box(0.25, 0.085, 0.095, 0.026, 3).at(f[0] + (0.06 if s > 0 else -0.05), fl + 0.045, f[2]), 'black', 'boot')
        ad(limb([(0.385, 0.42, GUN_Z + s * 0.09), (0.340, 0.20, GUN_Z + s * 0.10), (0.262, 0.0, GUN_Z + s * 0.11)], [0.020, 0.020, 0.020], 8, 0.4), 'strap', 'belt')
    for z in (-0.13, 0.0, 0.13):
        ad(box(0.055, 0.105, 0.080, 0.014, 2).at(0.345, 0.10, GUN_Z + z), 'strap', 'pouch')
    ad(torus(0.078, 0.026, 'y', 24, 8).at(0.322, 0.495, GUN_Z), 'cloth', 'collar')
    for sd in (1, -1):
        Q = np.stack([[0, 0, -1.0 * sd], [0, 1.0, 0], [1.0 * sd, 0, 0]], 1)
        head(b, (0.365 * sd, 0.660, GUN_Z), 'guny_l' if sd > 0 else 'guny_r', Q, 'steel', 'one', 'g')


def build(b):
    cockpit(b)
    pilot(b, 1)
    pilot(b, -1)
    gun(b)
    gunner(b)
