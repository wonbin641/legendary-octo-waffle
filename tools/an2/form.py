"""AN-2의 겉모양을 정하는 함수들: 동체, 날개, 꼬리의 면. 조각을 짓는 코드도, 위장과 판 이음매의 지도도 모두 이것을 씁니다.

좌표(단위 m): y가 위, +z가 기수 쪽, +x가 비행기의 왼쪽. 원점은 프로펠러 축 높이에서 무게중심쯤(프로펠러 면이 z = 3.90).
땅에 서면 이 틀이 9.8도 들려(기수가 위로) 있습니다.
비율은 주인의 옆모습 그림에서 재고, 공개된 크기(윗날개 18.18 m, 아랫날개 14.24 m, 길이 12.7 m, 프로펠러 3.6 m)에 맞췄습니다.
"""
import math
import os
import sys
import numpy as np
from scipy.interpolate import PchipInterpolator

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(1, os.path.join(HERE, '..', 'vulcan'))         # kit, mesh, bake: 발칸 때 만든 도구를 함께 씀

PROP = 3.90                        # 프로펠러 면
PARK = 9.8                         # 땅에 서 있을 때 들린 각(도)


def smooth(a, b, x):
    t = np.clip((np.asarray(x, float) - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def naca(c):
    """NACA 네 자리 두께(한쪽, 두께 1일 때 가장 두꺼운 곳이 0.5). 뒷전은 닫힘."""
    c = np.clip(c, 0, 1)
    return 5 * (0.2969 * np.sqrt(c) - 0.1260 * c - 0.3516 * c ** 2 + 0.2843 * c ** 3 - 0.1036 * c ** 4)


# ================================================================ 꼬리날개(세로): y마다 앞전, 뒷전, 두께
_zf = PchipInterpolator([0.6, 1.0, 1.271, 1.300, 1.40, 1.515, 1.62, 2.00, 2.37, 2.72, 3.03, 3.30, 3.446, 3.500, 3.526, 3.534],
                        [-4.7, -4.95, -5.20, -5.33, -5.50, -5.62, -5.70, -5.838, -5.980, -6.140, -6.310, -6.500, -6.660, -6.775, -6.890, -6.980])
_zr = PchipInterpolator([0.134, 0.150, 0.190, 0.276, 0.50, 0.889, 1.25, 1.65, 2.10, 2.50, 2.86, 3.157, 3.330, 3.430, 3.490, 3.522, 3.534],
                        [-7.86, -7.96, -8.05, -8.17, -8.38, -8.53, -8.515, -8.44, -8.335, -8.20, -8.025, -7.82, -7.655, -7.520, -7.375, -7.190, -7.010])
_tf = PchipInterpolator([0.0, 1.2, 1.5, 2.5, 3.2, 3.46, 3.534], [0.26, 0.255, 0.240, 0.170, 0.108, 0.070, 0.012])
FINTOP = 3.534
CUT = 1.62                         # 이 높이까지는 동체가 꼬리날개의 밑동을 함께 이룸


def gap(y):
    """방향타의 틈(동체와 꼬리날개가 끝나는 선)."""
    return -7.81 + 0.110 * np.asarray(y, float)


def fin_half(y, z):
    """높이 y, 자리 z에서 세로 꼬리날개의 반 두께(밖이면 0)."""
    y, z = np.broadcast_arrays(np.asarray(y, float), np.asarray(z, float))
    f, r = _zf(y), _zr(y)
    c = (f - z) / np.maximum(f - r, 1e-6)
    return np.where((c > 0) & (c < 1), _tf(y) * naca(c), 0.0)


# ================================================================ 동체
#  z       위     아래     반폭    가장 넓은 높이, 모난 정도(위, 아래: 2면 타원)
TAB = np.array([
    [2.76, 0.765, -0.735, 0.752, 0.015, 2.00, 2.00],
    [2.50, 0.785, -0.755, 0.795, 0.020, 2.05, 2.10],
    [2.26, 0.820, -0.778, 0.848, 0.030, 2.20, 2.35],
    [1.90, 0.960, -0.812, 0.902, 0.050, 2.35, 2.60],
    [1.40, 1.160, -0.852, 0.944, 0.080, 2.60, 3.00],
    [0.90, 1.310, -0.885, 0.956, 0.100, 2.80, 3.40],
    [0.40, 1.362, -0.902, 0.960, 0.120, 3.00, 3.60],
    [-0.60, 1.366, -0.915, 0.960, 0.120, 3.00, 3.60],
    [-1.65, 1.354, -0.902, 0.960, 0.120, 3.00, 3.50],
    [-2.50, 1.341, -0.866, 0.954, 0.140, 2.90, 3.30],
    [-3.40, 1.322, -0.786, 0.922, 0.180, 2.70, 3.00],
    [-4.20, 1.300, -0.690, 0.852, 0.240, 2.50, 2.70],
    [-5.00, 1.275, -0.568, 0.740, 0.300, 2.35, 2.50],
    [-5.83, 1.250, -0.400, 0.566, 0.380, 2.20, 2.30],
    [-6.60, 1.225, -0.212, 0.380, 0.460, 2.10, 2.20],
    [-7.20, 1.200, -0.038, 0.238, 0.540, 2.00, 2.10],
    [-7.80, 1.180, 0.140, 0.128, 0.620, 2.00, 2.00]])[::-1]
_tab = PchipInterpolator(TAB[:, 0], TAB[:, 1:])
_rise = PchipInterpolator([-7.9, -5.70, -5.62, -5.50, -5.33, -5.20, -5.0], [CUT, CUT, 1.515, 1.40, 1.300, 1.271, 1.275])
GIRTH = 3.10                       # 지도에서 쓰는 반 둘레(m): 몸통이 가장 굵은 곳과 같음


def shear(Z, y):
    """꼬리 끝에서 고리를 방향타의 틈에 맞춰 기울임."""
    return Z + 0.110 * (np.asarray(y) - 0.65) * smooth(-6.5, -7.6, Z)


def ring(Z, n=193, off=0.0):
    """자리 Z의 왼쪽 반 고리: 위 가운데에서 아래 가운데까지 둘레 길이로 고르게 나눈 점 n개(x, y, z). off만큼 안쪽으로(안벽)."""
    top, bot, w, yw, nt, nb = _tab(Z)
    a = np.linspace(0, math.pi, 1201)
    c, s = np.cos(a), np.sin(a)
    up = c >= 0
    p = np.where(up, 2 / nt, 2 / nb)
    x = w * np.abs(s) ** p
    y = yw + np.where(up, (top - yw), (yw - bot)) * np.sign(c) * np.abs(c) ** p
    if Z < -5.0:
        yt = float(_rise(Z))
        q = np.linspace(0, 1, 1601)
        q = np.where(q < 0.7, q, 0.7 + 0.3 * np.sin((q - 0.7) / 0.3 * math.pi / 2))        # (바닥은 촘촘히)
        y2 = yt + (bot - yt) * q
        e = np.interp(-y2, -y, x)                      # 타원의 반폭
        e = np.where(y2 > top, -(y2 - top) * 1.6, e)
        t = np.clip((y2 - bot) / 0.13, 0, 1)
        q = np.sqrt(np.clip(t * (2 - t), 0, 1))        # (꼬리날개의 밑동도 배에서는 둥글게 오므라듦)
        f = fin_half(y2, shear(Z, y2)) * q
        k = 0.17 * float(smooth(-5.0, -5.7, Z))
        if k > 1e-3:
            h = np.maximum(k - np.abs(e - f), 0) / k
            m = np.maximum(e, f) + h * h * k / 4 * q
            m = np.where(y2 > top + 0.25, f, m)
        else:
            m = np.maximum(e, f)
        x, y = np.maximum(m, 0), y2
        if yt < CUT - 1e-6:                            # 등이 솟는 곳: 맨 위는 한 점으로
            t = np.clip((yt - y) / 0.05, 0, 1)
            x = x * np.sqrt(np.clip(t * (2 - t), 0, 1))
        x[-1] = 0
    P = np.stack([x, y], 1)
    L = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))])
    t = np.linspace(0, L[-1], n)
    P = np.stack([np.interp(t, L, P[:, 0]), np.interp(t, L, P[:, 1])], 1)
    if off:
        T = np.gradient(P, axis=0)
        T /= np.maximum(np.linalg.norm(T, axis=1), 1e-9)[:, None]
        P = P + np.stack([T[:, 1], -T[:, 0]], 1) * off
        P[:, 0] = np.maximum(P[:, 0], 0)
    return np.column_stack([P, shear(Z, P[:, 1])])


_G = {}


def grid():
    """동체 면을 촘촘히 재 둔 것(찾기용)."""
    if not _G:
        Z = np.linspace(-7.80, 2.76, 1057)
        S = np.linspace(0, 1, 385)
        _G['Z'], _G['S'] = Z, S
        _G['P'] = np.stack([ring(z, len(S)) for z in Z])
        from scipy.spatial import cKDTree
        _G['T'] = cKDTree(_G['P'].reshape(-1, 3))
    return _G


def body(Z, s):
    """동체의 점(왼쪽): s는 0(등) .. 1(배)."""
    g = grid()
    from scipy.ndimage import map_coordinates
    Z, s = np.broadcast_arrays(np.asarray(Z, float), np.asarray(s, float))
    i = (Z - g['Z'][0]) / (g['Z'][1] - g['Z'][0])
    j = s * (len(g['S']) - 1)
    return np.stack([map_coordinates(g['P'][..., k], [i.ravel(), j.ravel()], order=1, mode='nearest').reshape(Z.shape) for k in range(3)], -1)


def body_at(p):
    """점 p(왼쪽으로 접어서)에 가장 가까운 동체 면의 (Z, s)."""
    g = grid()
    p = np.asarray(p, float).reshape(-1, 3) * [1, 1, 1]
    p = np.column_stack([np.abs(p[:, 0]), p[:, 1:]])
    _, k = g['T'].query(p)
    n = len(g['S'])
    i, j = np.clip(k // n, 1, len(g['Z']) - 2), np.clip(k % n, 1, n - 2)
    P = g['P']
    dz, ds = (P[i + 1, j] - P[i - 1, j]) / 2, (P[i, j + 1] - P[i, j - 1]) / 2
    r = p - P[i, j]
    a, b, c = (dz * dz).sum(1), (dz * ds).sum(1), (ds * ds).sum(1)
    u, v = (r * dz).sum(1), (r * ds).sum(1)
    det = np.maximum(a * c - b * b, 1e-18)
    x, y = np.clip((u * c - v * b) / det, -3, 3), np.clip((v * a - u * b) / det, -3, 3)
    return g['Z'][0] + (i + x) * (g['Z'][1] - g['Z'][0]), np.clip((j + y) / (n - 1), 0, 1)


def side_s(Z, y):
    """자리 Z에서 높이가 y인 곳의 s(옆면에서만 믿을 만함)."""
    r = ring(float(Z), 385)
    return float(np.interp(-y, -r[:, 1], np.linspace(0, 1, 385)))


def half(Z, y):
    """동체의 반폭: 자리 Z, 높이 y."""
    r = ring(float(Z), 385)
    return float(np.interp(-y, -r[:, 1], r[:, 0]))


# ================================================================ 날개
class Wing:
    """곧은 날개 반쪽(왼쪽). x는 가운데에서의 거리, zeta는 앞전 선에서 뒤로 간 거리."""

    def __init__(s, x0, x1, chord, z0, y0, xr, dihedral, inc, thick, camber, tipf, tipr, tipe, thin=1.0):
        s.x0, s.x1, s.chord, s.z0, s.y0, s.xr = x0, x1, chord, z0, y0, xr
        s.g, s.i = math.tan(math.radians(dihedral)), math.radians(inc)
        s.t, s.m, s.p = thick, camber, 0.35
        s.tipf, s.tipr, s.tipe, s.thin = tipf, tipr, tipe, thin

    @staticmethod
    def _round(e, r):
        q = 1 - np.clip(e / r[0], 0, 1)
        return r[1] * (1 - np.sqrt(np.clip(1 - q * q, 0, 1)))

    def edges(s, x):
        """앞전과 뒷전의 zeta."""
        e = s.x1 - np.asarray(x, float)
        return s._round(e, s.tipf), s.chord - s._round(e, s.tipr)

    def camber(s, c):
        if not s.m:
            return np.zeros_like(np.asarray(c, float))
        return np.where(c < s.p, s.m / s.p ** 2 * (2 * s.p * c - c * c), s.m / (1 - s.p) ** 2 * ((1 - 2 * s.p) + 2 * s.p * c - c * c))

    def flat(s, x, zeta, side):
        """날개 틀 안의 높이(코드 선에서). side: +1 윗면, -1 아랫면."""
        x, zeta = np.broadcast_arrays(np.asarray(x, float), np.asarray(zeta, float))
        a, b = s.edges(x)
        L = np.maximum(b - a, 1e-6)
        c = np.clip((zeta - a) / L, 0, 1)
        q = 1 - np.clip((s.x1 - x) / s.tipe, 0, 1)
        k = np.sqrt(np.clip(1 - q * q, 0, 1)) * (L / s.chord) ** 0.5
        k = k * (1 + (s.thin - 1) * np.clip((x - s.x0) / (s.x1 - s.x0), 0, 1))
        return L * s.camber(c) * k ** 0.5 + side * s.chord * (s.t * naca(c) + 0.0010) * k

    def place(s, x, zeta, eta):
        """날개 틀의 (x, zeta, 높이)를 비행기 좌표로."""
        x, zeta, eta = np.broadcast_arrays(np.asarray(x, float), np.asarray(zeta, float), np.asarray(eta, float))
        c, n = math.cos(s.i), math.sin(s.i)
        return np.stack([x, s.y0 + (x - s.xr) * s.g + eta * c - zeta * n, s.z0 - zeta * c - eta * n], -1)

    def at(s, x, zeta, side, out=0.0):
        """겉면의 점. out만큼 밖으로."""
        return s.place(x, zeta, s.flat(x, zeta, side) + side * out)

    def back(s, p):
        """비행기 좌표(왼쪽으로 접어서)를 날개 틀의 (x, zeta, 높이)로."""
        p = np.asarray(p, float).reshape(-1, 3)
        x = np.abs(p[:, 0])
        y, z = p[:, 1] - s.y0 - (x - s.xr) * s.g, s.z0 - p[:, 2]
        c, n = math.cos(s.i), math.sin(s.i)
        return x, z * c - y * n, z * n + y * c


UP = Wing(0.62, 9.09, 2.40, 0.72, 1.215, 0.80, 3.0, 3.0, 0.140, 0.040, (0.55, 0.46), (0.95, 0.72), 0.34)
LO = Wing(0.55, 7.12, 2.00, 0.66, -0.790, 0.80, 4.2, 1.5, 0.140, 0.040, (0.50, 0.40), (0.80, 0.60), 0.30)
TP = Wing(0.10, 3.60, 1.72, -6.13, 1.500, 0.10, 0.0, -1.0, 0.125, 0.0, (0.46, 0.40), (0.62, 0.46), 0.26, 0.72)
RIB = dict(UP=0.330, LO=0.300, TP=0.290)         # 갈비뼈 사이
HINGE = dict(UP=1.920, LO=1.580, TP=1.010)       # 조종면이 시작되는 zeta
FLAP = dict(UP=(1.20, 4.52, 8.60), LO=(1.20, 4.27, 6.62), TP=(0.17, 3.60, 3.60))       # 조종면의 안쪽 끝, 나뉘는 곳, 바깥 끝
SPAR = dict(UP=0.385, LO=0.330, TP=0.300)        # 앞 날개보: 여기까지는 쇠판, 뒤는 천
WINGS = dict(UP=UP, LO=LO, TP=TP)

# ================================================================ 엔진 덮개
CR = PchipInterpolator([2.70, 2.76, 2.95, 3.20, 3.40, 3.50, 3.565, 3.600], [0.768, 0.768, 0.764, 0.752, 0.728, 0.703, 0.672, 0.640])


def cowl(a, z, off=0.0):
    """엔진 덮개의 겉: a는 위에서 왼쪽으로 도는 각(도). 앞 테두리는 아래가 조금 더 나옴."""
    a = np.radians(np.asarray(a, float))
    r = CR(z) + off
    y = r * np.cos(a) + 0.015
    return np.stack([r * np.sin(a) * np.ones_like(y), y, np.asarray(z) - 0.075 * y * smooth(2.8, 3.5, z)], -1)


# ================================================================ 겉면 지도(위장과 판 이음매가 함께 쓰는 자리)
CELL = 0.015                       # 한 칸(m)
MAP = (2048, 1024)
#        왼쪽 위(m)      너비    높이   u의 시작    v의 시작
AREA = dict(
    up_t=((0.06, 0.06), 18.36, 2.52, -9.18, -0.06), up_b=((0.06, 2.70), 18.36, 2.52, -9.18, -0.06),
    lo_t=((0.06, 5.34), 14.40, 2.13, -7.20, -0.06), lo_b=((0.06, 7.59), 14.40, 2.13, -7.20, -0.06),
    tp_t=((0.06, 9.84), 7.32, 1.86, -3.66, -0.06), tp_b=((7.50, 9.84), 7.32, 1.86, -3.66, -0.06),
    body=((18.54, 0.06), 10.80, 6.30, -7.95, -3.15), cowl=((18.54, 6.54), 4.92, 1.20, -2.46, 2.55),
    fin_l=((23.70, 6.54), 3.12, 3.66, -8.64, 0.03), fin_r=((26.94, 6.54), 3.12, 3.66, -8.64, 0.03))


FIN0 = float(gap(1.65))


def fin_u(y, z):
    """세로 꼬리날개 지도의 가로 자리: 방향타의 틈과 나란한 줄이 곧은 줄이 되게 기울임."""
    return np.asarray(z, float) - (gap(y) - FIN0)


def spot(area, u, v):
    """지도에서의 자리(m)."""
    (x, y), w, h, u0, v0 = AREA[area]
    return np.stack([x + np.clip(np.asarray(u, float) - u0, 0, w), y + np.clip(np.asarray(v, float) - v0, 0, h)], -1)


def lay(skin, p, n):
    """겉면 조각의 점 p(법선 n)가 지도의 어디인지(m). skin: body, UP, LO, TP, fin, cowl."""
    p, n = np.asarray(p, float).reshape(-1, 3), np.asarray(n, float).reshape(-1, 3)
    sg = np.where(p[:, 0] >= 0, 1.0, -1.0)
    out = np.zeros((len(p), 2))
    if skin == 'body':
        Z, s = body_at(p)
        return spot('body', Z, sg * s * GIRTH)
    if skin == 'cowl':
        a = np.arctan2(p[:, 0], p[:, 1] - 0.015)
        return spot('cowl', a * 0.768, p[:, 2] + 0.075 * p[:, 1] * smooth(2.8, 3.5, p[:, 2]))
    if skin == 'fin':
        for k, m in (('fin_l', sg > 0), ('fin_r', sg < 0)):
            out[m] = spot(k, fin_u(p[m, 1], p[m, 2]), p[m, 1])
        return out
    w = WINGS[skin]
    x, zeta, eta = w.back(p)
    mid = w.camber(np.clip(zeta / w.chord, 0, 1)) * w.chord
    up = np.where(np.abs(n[:, 1]) > 0.35, n[:, 1] > 0, eta - mid > -0.10 * w.t * w.chord * (zeta < 0.10))
    for k, m in (('_t', up), ('_b', ~up)):
        out[m] = spot(skin.lower() + k, x[m] * sg[m], zeta[m])
    return out
