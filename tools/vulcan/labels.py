"""글씨 조각: 겉면에서 1mm쯤 띄운 얇은 판에 decals.py의 그림을 붙입니다."""
import math
import numpy as np
from kit import *
import carriage
import decals
import radar
import turret as T
from carriage import polar

OFF = 0.0009


def patch(b, name, f, bone, nu=1, nv=1, mat='label'):
    """f(u, v): u 왼쪽 0..1, v 위 0..1 -> 점. 보는 사람 쪽으로 겉이 나옴."""
    u0, v0, u1, v1 = decals.uv(name)
    co, uv = [], []
    for j in range(nv + 1):
        for i in range(nu + 1):
            u, v = i / nu, j / nv
            co.append(f(u, v))
            uv.append((u0 + (u1 - u0) * u, v0 + (v1 - v0) * v))
    w = nu + 1
    fs = [(j * w + i, (j + 1) * w + i, (j + 1) * w + i + 1, j * w + i + 1) for j in range(nv) for i in range(nu)]
    b.add(Piece(np.array(co, float), fs, 60), mat, bone, None, 'label', np.array(uv, float))


def flat(b, name, c, n, bone, up=(0, 1, 0), k=1.0, mat='label'):
    """평평한 이름표. n은 겉이 보는 쪽."""
    w, h, _ = decals.SIZE[name]
    n = np.asarray(n, float) / np.linalg.norm(n)
    r = np.cross(up, n)
    r /= np.linalg.norm(r)
    up = np.cross(n, r)
    c = np.asarray(c, float) + n * OFF
    patch(b, name, lambda u, v: c + r * (u - 0.5) * w * k + up * (0.5 - v) * h * k, bone, mat=mat)


def build(b):
    # 탄약통 바깥쪽
    x = T.AX1 - 0.013 + 0.0016
    bay = (T.AZ1 - T.AZ0) / 7
    z = lambda i: T.AZ0 + (i + 0.5) * bay
    flat(b, 'diagram', (x, 1.075, z(0)), (1, 0, 0), 'turn')
    flat(b, 'paper1', (x, 1.105, z(2)), (1, 0, 0), 'turn')
    flat(b, 'paper2', (x, 1.105, z(3)), (1, 0, 0), 'turn')
    flat(b, 'warn', (x, 1.150, z(6)), (1, 0, 0), 'turn')
    # 앞 반원통의 앞면
    y0, z0 = T.DC
    R = T.DRAD + 0.0012
    w, h, _ = decals.SIZE['drum']
    cx = (T.AX0 + T.AX1) / 2
    patch(b, 'drum', lambda u, v: (cx + (u - 0.5) * w, y0 + R * math.sin(math.radians(22) + (0.5 - v) * h / R), z0 + R * math.cos(math.radians(22) + (0.5 - v) * h / R)), 'front', 1, 8)
    # 뒷덮개의 위
    flat(b, 'door', (T.AX0 + 0.090, T.AY1 - 0.0475, T.AZ0 - 0.0195), (0, 0, -1), 'door', k=0.62)
    # 사격통제계산기의 오른쪽 옆면
    xc, zc = 0.205, -0.525
    flat(b, 'comp_name', (xc, 1.1755, -0.735), (-1, 0, 0), 'turn', k=0.80)
    for n, y in zip(('plug1', 'plug2', 'plug3'), (1.186 - 0.135, 1.186 - 0.205, 1.186 - 0.275)):
        flat(b, n, (xc - 0.005, y + 0.0315, zc), (-1, 0, 0), 'turn')
    flat(b, 'comp_strip', (xc - 0.005, 1.186 - 0.078, zc), (-1, 0, 0), 'turn')
    # 송수신기의 바깥 옆면과 뒷면
    flat(b, 'tx_name', (-0.785, 1.1335, -0.690), (-1, 0, 0), 'turn', k=0.62)
    flat(b, 'tx_plate', (-0.785 - 0.0035, 0.786 + 0.290, -0.540), (-1, 0, 0), 'turn', k=0.95)
    # 조종판과 눈금판
    c, Rp = T.PANEL_C, T.PANEL_R
    w, h, _ = decals.SIZE['panel']
    patch(b, 'panel', lambda u, v: c + Rp @ np.array([(u - 0.5) * w, (0.5 - v) * h, 0.0004]), 'turn', mat='label_panel')
    c2, R2 = T.DIAL_C, T.DIAL_R
    u0, v0, u1, v1 = decals.uv('dial')
    n = 40
    co = [(0, 0, 0.0046)] + [(0.0868 * math.cos(2 * math.pi * i / n), 0.0868 * math.sin(2 * math.pi * i / n), 0.0046) for i in range(n)]
    uv = [((u0 + u1) / 2 + q[0] / 0.175 * (u1 - u0), (v0 + v1) / 2 - q[1] / 0.175 * (v1 - v0)) for q in co]
    b.add(Piece(np.array(co) @ R2.T + c2, [(0, i + 1, (i + 1) % n + 1) for i in range(n)], 60), 'label_panel', 'turn', None, 'label', np.array(uv))
    # 오른쪽 앞의 세운 판, 총 뒤쪽의 가로 틀
    flat(b, 'warn', (-0.46025, 0.9295, 0.245), (-1, 0, 0), 'turn', k=0.99)
    flat(b, 'arm', (-0.155, 1.056, -0.2080), (0, 0, -1), 'cradle', k=0.98)
    # 레이더 접시의 앞(위아래)과 받침 팔
    hh = radar.DISH_H
    rs = (radar.RD ** 2 + hh * hh) / (2 * hh)
    w, h, _ = decals.SIZE['dish']
    for v0_ in (-0.150, 0.185):
        def f(u, v, m=v0_):
            q, r = (u - 0.5) * w * 0.86 - (0.03 if m < 0 else 0.0), m + (0.5 - v) * h * 0.86
            return radar.X + q, radar.DY + r, radar.DZ + 0.0078 + math.sqrt(rs * rs - q * q - r * r) - (rs - hh)
        patch(b, 'dish', f, 'radar', 6, 3)
    flat(b, 'arm', (radar.X - 0.050, 1.2712, -0.2550), (0, math.cos(0.29), math.sin(0.29)), 'turn', up=(0, 0.29, -0.96))
    # 드럼: 번호, 무게중심, 인양 고리, 명판
    Rd = 0.6215
    def wrap(name, az, y, k=1.0, nu=6):
        w, h, _ = decals.SIZE[name]
        # 밖에서 보면 오른쪽이 방위가 커지는 쪽(+z에서 +x로)
        patch(b, name, lambda u, v: polar(Rd, az + math.degrees((u - 0.5) * w * k / Rd), y + (0.5 - v) * h * k), 'base', nu, 1)
    for az in (72, -72):               # (덧댄 판과 이음매 사이)
        wrap('num', az, 0.440)
    for az in (38, -38):
        wrap('balance', az, 0.505)
    wrap('maker', 157, 0.470)
    wrap('lift', 196, 0.262, 0.72)
    # 유압통과 망원조준기, 조준경
    c = T.OIL
    flat(b, 'oil', (c[0] - 0.0850, c[1] + 0.045, c[2] - 0.020), (-1, 0, 0), 'turn')
    from sight import CO
    flat(b, 'scope', (0.148 + 0.061, CO[0] + 0.036, CO[1] - 0.075), (1, 0, 0), 'sight', k=0.95)
    flat(b, 'sight_plate', (0.0, CO[0] - 0.0905, CO[1] - 0.0175), (0, 0.14, -1), 'sight', k=0.9)
    # 끄는 틀 왼쪽 보의 명판 둘
    for name, y, zz in (('beam_red', 0.205, 0.80), ('beam_plate', 0.215, 0.42)):
        x0, z0_, x1, z1 = 0.592, 0.26, 0.176, 3.00
        ang = math.atan2(x1 - x0, z1 - z0_)
        c = np.array([0.0465 + 0.0015, y, zz]) @ rot('y', ang / RAD).T + np.array([x0, 0, z0_])
        flat(b, name, c, rot('y', ang / RAD) @ np.array([1.0, 0, 0]), 'base')
    # 타이어 옆면의 돋은 글씨
    prof = [(0.280, 0.0975), (0.305, 0.0985), (0.328, 0.0955)]
    w, h, _ = decals.SIZE['tyre']
    for s, bn in ((1, 'wheel_l'), (-1, 'wheel_r')):
        for a0 in (0.0, math.pi):
            def f(u, v, s=s, a0=a0):
                r = 0.2915 + (0.5 - v) * h * 0.80
                a = a0 + (u - 0.5) * w * 0.80 / 0.2915
                xx = 1.185 + np.interp(r, [q[0] for q in prof], [q[1] for q in prof]) * 0.97 + 0.0012
                return s * xx, carriage.HUB[1] + r * carriage.TY * math.cos(a), carriage.HUB[2] - s * r * carriage.TY * math.sin(a)
            patch(b, 'tyre', f, bn, 14, 1, 'label_tyre')
