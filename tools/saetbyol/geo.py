"""두 드론이 함께 쓰는 모양의 틀: 덩어리를 매끈하게 이은 동체(Lobe, Hull), 끝으로 좁아지는 날개(Wing), 겉면 지도의 자리(Chart).

좌표(단위 m): y가 위, +z가 기수 쪽, +x가 드론의 왼쪽. 동체의 표는 기수 끝에서 뒤로 잰 거리 d로 적습니다(z = 기수 - d).
"""
import math
import os
import sys
import numpy as np
from scipy.interpolate import PchipInterpolator
from scipy.ndimage import map_coordinates

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(1, os.path.join(HERE, '..', 'vulcan'))         # kit, mesh, bake, noise: 발칸 때 만든 도구를 함께 씀


def smooth(a, b, x):
    t = np.clip((np.asarray(x, float) - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def naca(c):
    """NACA 네 자리 두께(한쪽, 두께 1일 때 가장 두꺼운 곳이 0.5). 뒷전은 닫힘."""
    c = np.clip(c, 0, 1)
    return 5 * (0.2969 * np.sqrt(c) - 0.1260 * c - 0.3516 * c ** 2 + 0.2843 * c ** 3 - 0.1036 * c ** 4)


def unit(v):
    v = np.asarray(v, float)
    return v / np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-12)


class Table:
    """(d, 값) 목록을 매끈하게 이은 것. root면 앞 끝이 뭉툭한 것(둥근 코)이라 d의 제곱근을 따라 이음."""

    def __init__(s, pts, root=True):
        p = np.array(pts, float)
        s.d0, s.d1, s.root = p[0, 0], p[-1, 0], root
        s.f = PchipInterpolator(s._t(p[:, 0]), p[:, 1])

    def _t(s, d):
        return np.sqrt(np.maximum(d - s.d0, 0)) if s.root else d

    def __call__(s, d):
        return s.f(s._t(np.clip(d, s.d0, s.d1)))


class Lobe:
    """동체를 이루는 덩어리 하나: d마다 위, 아래, 반폭, 가장 넓은 높이, 모난 정도(위와 아래: 2면 타원, 크면 네모)."""

    def __init__(s, top, bot, w, yw, nt, nb, root=True):
        s.top, s.bot, s.w, s.yw, s.nt, s.nb = (Table(t, root) if isinstance(t, (list, tuple)) else (lambda d, v=t: np.full(np.shape(d), float(v))) for t in (top, bot, w, yw, nt, nb))

    def half(s, y, d):
        """높이 y에서의 반폭. 덩어리 밖이면 음수(멀수록 작음)."""
        y, d = np.broadcast_arrays(np.asarray(y, float), np.asarray(d, float))
        T, B, w, m = s.top(d), s.bot(d), s.w(d), s.yw(d)
        m = np.clip(m, B + 1e-4, T - 1e-4)
        up = y >= m
        h, n = np.where(up, T - m, m - B), np.where(up, s.nt(d), s.nb(d))
        a = np.abs(y - m)
        q = np.clip(a / np.maximum(h, 1e-6), 0, 1)
        return np.where(a < h, w * np.maximum(1 - q ** n, 0) ** (1 / n), -(a - h) * 1.6)


def pace(P, n, bend=0.0):
    """꺾은선 P(…, 2 또는 3)를 나눌 자리 n개(시작부터 잰 길이)와 점마다의 길이. bend가 0이면 고르게, 아니면 굽은 곳일수록 촘촘히: 1 rad 꺾이는 것을 bend(m)만큼의 길이로 쳐서 나눔.
    고리마다 꺾인 자리에 점이 같은 차례로 놓여, 이은 면의 모서리가 톱니가 되지 않음."""
    L = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))])
    if not bend:
        return np.linspace(0, max(L[-1], 1e-9), n), L
    u = np.linspace(0, L[-1], 1201)                                     # 고르게 놓은 뒤 방향이 바뀌는 만큼
    D = np.gradient(np.stack([np.interp(u, L, P[:, 0]), np.interp(u, L, P[:, 1])], 1), axis=0)
    k = np.abs(np.gradient(np.unwrap(np.arctan2(D[:, 1], D[:, 0]))))
    w = np.hanning(15)[1:-1]
    k = np.convolve(np.pad(k, 6, 'edge'), w / w.sum(), 'valid')
    c = np.concatenate([[0], np.cumsum(np.diff(u) + bend * (k[1:] + k[:-1]) / 2)])
    return np.interp(np.linspace(0, c[-1], n), c, u), L


def blend(a, b, k):
    """둘 가운데 큰 것. 만나는 곳은 k만큼 둥글게 메움."""
    h = np.maximum(k - np.abs(a - b), 0) / np.maximum(k, 1e-6)
    return np.maximum(a, b) + h * h * k / 4


class Hull:
    """반폭 half(y, d)로 정한 동체 한 토막. s는 고리를 따라 0(등) .. 1(배), v는 허리(belt)에서 아래로 잰 길이(m)."""

    def __init__(s, half, top, bot, d0, d1, nose, belt, slant=None, nz=700, ns=257, root=True, warp=None):
        s.half, s.top, s.bot, s.d0, s.d1, s.nose, s.belt, s.slant, s.root = half, top, bot, d0, d1, nose, belt, slant, root
        s.nz, s.ns, s._g, s.own, s.warp = nz, ns, None, False, warp

    def span(s, n):
        """토막을 고르게 나눈 z들(뭉툭한 코는 촘촘히)."""
        t = np.linspace(0, 1, n)
        return s.nose - (s.d0 + (s.d1 - s.d0) * (t * t * 0.55 + t * 0.45 if s.root else t))

    def tilt(s, d, y):
        return np.zeros(np.shape(y)) if s.slant is None else s.slant(d, y)

    def _ring(s, d):
        """자리 d의 왼쪽 반 고리를 촘촘히: 이웃한 점이 2 mm보다 멀지 않게(어깨처럼 거의 누운 곳은 높이를 더 잘게 나눔)."""
        T, B = float(s.top(d)), float(s.bot(d))
        for _ in range(3 if s.slant and not s.own else 0):              # (기운 고리: 등과 배의 자리도 함께 옮겨 감)
            T, B = float(s.top(d + s.tilt(d, T))), float(s.bot(d + s.tilt(d, B)))
        q = (1 - np.cos(np.linspace(0, math.pi, 1601))) / 2
        for more in range(4):
            y = T + (B - T) * q
            e = s.tilt(d, y)
            x = np.maximum(s.half(y, d if s.own else d + e), 0)
            x[0] = x[-1] = 0
            k = np.ceil(np.hypot(np.diff(x), np.diff(y)) / 0.002).astype(int)
            if more == 3 or k.max() <= 1:
                break
            k = np.clip(k, 1, 40)
            i = np.repeat(np.arange(len(k)), k)
            q = np.append(q[i] + np.diff(q)[i] * (np.arange(len(i)) - np.repeat(np.cumsum(k) - k, k)) / k[i], 1.0)
        if s.warp:                                                      # (반폭으로 적을 수 없는 골: 점을 옮김)
            y = y + s.warp(x, y, d + e)
        return np.stack([x, y, s.nose - d - e], 1)

    def ring(s, Z, n=193, off=0.0, bend=0.0):
        """자리 Z의 왼쪽 반 고리: 등에서 배까지 나눈 점 n개(x, y, z). off만큼 안쪽으로. bend: 굽은 곳을 촘촘히(pace)."""
        P = s._ring(float(np.clip(s.nose - Z, s.d0, s.d1)))
        t, L = pace(P, n, bend)
        P = np.stack([np.interp(t, L, P[:, k]) for k in range(3)], 1)
        if off:
            T_ = unit(np.gradient(P[:, :2], axis=0))
            P[:, :2] += np.stack([T_[:, 1], -T_[:, 0]], 1) * off
            P[:, 0] = np.maximum(P[:, 0], 0)
        return P

    def grid(s):
        if s._g is None:
            Z = s.span(s.nz)[::-1]
            P = np.stack([s.ring(z, s.ns) for z in Z])
            L = np.linalg.norm(np.diff(P[..., :2], axis=1), axis=2).sum(1)
            b = np.array([np.interp(-float(s.belt(s.nose - z)), -p[:, 1], np.linspace(0, 1, s.ns)) for z, p in zip(Z, P)])
            from scipy.spatial import cKDTree
            s._g = dict(Z=Z, P=P, L=L, b=b, i=PchipInterpolator(Z, np.arange(s.nz)), T=cKDTree(P.reshape(-1, 3)))
        return s._g

    def at(s, Z, t):
        """점(왼쪽): t는 0(등) .. 1(배)."""
        g = s.grid()
        Z, t = np.broadcast_arrays(np.asarray(Z, float), np.asarray(t, float))
        i = g['i'](np.clip(Z, g['Z'][0], g['Z'][-1]))
        return np.stack([map_coordinates(g['P'][..., k], [i.ravel(), t.ravel() * (s.ns - 1)], order=1, mode='nearest').reshape(Z.shape) for k in range(3)], -1)

    def _slide(s, p, a, b):
        """점마다 시작한 자리(a, b: 격자의 칸)에서, 칸 하나(네 점 사이)의 면 위를 미끄러지며 다가감. 꺾인 자리에서도 정확함."""
        P, n = s.grid()['P'], s.ns
        best, A, B = np.full(len(p), 9e9), a.copy(), b.copy()
        for _ in range(9):
            i, j = np.clip(a.astype(int), 0, s.nz - 2), np.clip(b.astype(int), 0, n - 2)
            u, v = (a - i)[:, None], (b - j)[:, None]
            q0, q1, q2, q3 = P[i, j], P[i + 1, j], P[i, j + 1], P[i + 1, j + 1]
            r = p - ((q0 * (1 - u) + q1 * u) * (1 - v) + (q2 * (1 - u) + q3 * u) * v)
            f = np.linalg.norm(r, axis=1)
            m = f < best
            best[m], A[m], B[m] = f[m], a[m], b[m]
            dz, ds = (q1 - q0) * (1 - v) + (q3 - q2) * v, (q2 - q0) * (1 - u) + (q3 - q1) * u
            aa, bb, cc = (dz * dz).sum(1), (dz * ds).sum(1), (ds * ds).sum(1)
            e, h = (r * dz).sum(1), (r * ds).sum(1)
            det = np.maximum(aa * cc - bb * bb, 1e-18)
            a = np.clip(a + np.clip((e * cc - h * bb) / det, -1, 1), 0, s.nz - 1)
            b = np.clip(b + np.clip((h * aa - e * bb) / det, -1, 1), 0, n - 1)
        return A, B, best

    def find(s, p):
        """점들(왼쪽으로 접어서)에 가장 가까운 자리 (Z, t, 그 점에서 겉까지의 거리)."""
        g = s.grid()
        p = np.asarray(p, float).reshape(-1, 3)
        p = np.column_stack([np.abs(p[:, 0]), p[:, 1:]])
        _, k = g['T'].query(p)
        n = s.ns
        A, B, best = s._slide(p, (k // n).astype(float), (k % n).astype(float))
        far = np.nonzero(best > 2e-4)[0]                                # (못 다가간 것과 겉에서 떨어진 것: 둘레의 네 칸에서 다시)
        for da, db in ((-0.5, -0.5), (0.5, -0.5), (-0.5, 0.5), (0.5, 0.5)):
            a, b, f = s._slide(p[far], np.clip((k[far] // n) + da, 0, s.nz - 1), np.clip((k[far] % n) + db, 0, n - 1))
            m = f < best[far] - 1e-7
            A[far[m]], B[far[m]], best[far[m]] = a[m], b[m], f[m]
        return np.interp(A, np.arange(s.nz), g['Z']), B / (n - 1), best

    def girth(s, Z):
        """고리의 반 둘레(m)와 허리의 t."""
        g = s.grid()
        return np.interp(Z, g['Z'], g['L']), np.interp(Z, g['Z'], g['b'])

    def v(s, Z, t):
        """지도의 세로 자리: 허리에서 아래로(m)."""
        L, b = s.girth(Z)
        return (np.asarray(t, float) - b) * L

    def t(s, Z, v):
        L, b = s.girth(Z)
        return np.clip(np.asarray(v, float) / L + b, 0, 1)

    def side_t(s, Z, y):
        """자리 Z에서 높이가 y인 곳의 t."""
        r = s.ring(float(Z), 385)
        return float(np.interp(-y, -r[:, 1], np.linspace(0, 1, 385)))

    def on(s, Z, y, side=1, off=0.0):
        """옆면의 점과 법선: 자리 Z, 높이 y."""
        return s.near(Z, s.side_t(Z, y), side, off)

    def near(s, Z, t, side=1, off=0.0):
        p = s.at(Z, t)
        e, h = 0.008, 0.004
        dz = s.at(np.minimum(Z + e, s.nose - s.d0), t) - s.at(np.maximum(Z - e, s.nose - s.d1), t)
        ds = s.at(Z, np.minimum(np.asarray(t) + h, 1)) - s.at(Z, np.maximum(np.asarray(t) - h, 0))
        n = unit(np.cross(dz, ds))
        m = np.array([side, 1, 1])
        return (p + n * np.asarray(off, float)[..., None]) * m, n * m


class Wing:
    """끝으로 좁아지는 날개 반쪽(왼쪽). x는 뿌리에서 날개를 따라 간 길이(m), c는 앞전에서 뒷전까지의 비율.

    o: 뿌리(x=0)의 앞전, up: 날개가 솟은 각(상반각, 도), sweep: 1 m 갈 때 앞전이 뒤로 물러나는 길이, chord: 뿌리와 끝의 코드,
    thick: 뿌리와 끝의 두께(코드에 대한 비율), tip: 끝의 앞과 뒤 귀퉁이가 둥근 정도 ((폭, 깊이), (폭, 깊이)), tipe: 끝이 둥글게 얇아지는 폭"""

    def __init__(s, o, length, up, sweep, chord, thick, camber=0.0, inc=0.0, tip=((0.2, 0.2), (0.1, 0.1)), tipe=0.10, crest=0.0):
        s.o, s.L, s.sweep, s.chord, s.thick, s.m = np.array(o, float), length, sweep, chord, thick, camber
        s.tip, s.tipe, s.p = tip, tipe, 0.40
        a, i = math.radians(up), math.radians(inc)
        s.X = np.array([math.cos(a), math.sin(a), 0.0])                 # 날개를 따라
        n = np.array([-math.sin(a), math.cos(a), 0.0])
        b = np.array([0, 0, -1.0])
        s.B, s.N = b * math.cos(i) - n * math.sin(i), n * math.cos(i) + b * math.sin(i)     # 뒤로, 위로
        s.crest = crest

    @staticmethod
    def _round(e, r):
        q = 1 - np.clip(e / r[0], 0, 1)
        return r[1] * (1 - np.sqrt(np.clip(1 - q * q, 0, 1)))

    def c(s, x):
        return s.chord[0] + (s.chord[1] - s.chord[0]) * np.asarray(x, float) / s.L

    def edges(s, x):
        """앞전과 뒷전: 뿌리의 앞전에서 뒤로 잰 길이(m)."""
        x = np.asarray(x, float)
        e = s.L - x
        return s.sweep * x + s._round(e, s.tip[0]), s.sweep * x + s.c(x) - s._round(e, s.tip[1])

    def eta(s, x, c, side):
        """코드 선에서의 높이. side: +1 윗면, -1 아랫면."""
        x, c = np.broadcast_arrays(np.asarray(x, float), np.asarray(c, float))
        a, b = s.edges(x)
        L = b - a
        q = 1 - np.clip((s.L - x) / s.tipe, 0, 1)
        k = np.sqrt(np.clip(1 - q * q, 0, 1))
        t = s.thick[0] + (s.thick[1] - s.thick[0]) * x / s.L
        m = np.where(c < s.p, s.m / s.p ** 2 * (2 * s.p * c - c * c), s.m / (1 - s.p) ** 2 * ((1 - 2 * s.p) + 2 * s.p * c - c * c)) if s.m else 0.0
        return L * m * k ** 0.5 + side * L * (t * naca(c) + 0.0011 * np.sqrt(np.clip(c / 0.02, 0, 1))) * k

    def place(s, x, zeta, eta):
        """날개 틀의 (x, 앞전 선에서 뒤로 zeta, 높이 eta)를 드론의 좌표로."""
        x, zeta, eta = np.broadcast_arrays(np.asarray(x, float), np.asarray(zeta, float), np.asarray(eta, float))
        return s.o + x[..., None] * s.X + zeta[..., None] * s.B + eta[..., None] * s.N

    def at(s, x, c, side, out=0.0):
        """겉면의 점. out만큼 밖으로."""
        a, b = s.edges(x)
        return s.place(x, a + (b - a) * np.asarray(c, float), s.eta(x, c, side) + side * np.asarray(out, float))

    def near(s, x, c, side, out=0.0):
        """겉면의 점과 법선."""
        f = lambda x, c: s.at(np.clip(x, 0, s.L), np.clip(c, 0.0005, 1), side)
        n = unit(np.cross(f(x, np.asarray(c) + 0.004) - f(x, np.asarray(c) - 0.004), f(np.asarray(x) + 0.01, c) - f(np.asarray(x) - 0.01, c)))
        n = np.where((n @ s.N * side < 0)[..., None], -n, n)
        return s.at(x, c, side) + n * np.asarray(out, float)[..., None], n

    def back(s, p):
        """드론의 좌표(왼쪽으로 접어서)를 날개 틀의 (x, 코드 비율, 높이)로."""
        p = np.asarray(p, float).reshape(-1, 3)
        q = np.column_stack([np.abs(p[:, 0]), p[:, 1:]]) - s.o
        x = q @ s.X
        a = s.sweep * x
        return x, (q @ s.B - a) / np.maximum(s.c(np.clip(x, -0.5, s.L)), 1e-6), q @ s.N


class Chart:
    """겉면 지도: 구역마다 왼쪽 위(m), 너비와 높이, 가로와 세로 자리의 시작. 줄(이음매, 리벳)과 표식이 함께 쓰는 자리.

    동체의 구역은 (앞뒤 z, 허리에서 아래로 잰 길이), 날개의 구역은 (날개를 따라 간 길이, 앞전에서 뒤로 간 비율 x 뿌리 코드).
    좌우가 따로이고(_l, _r), 날개는 위아래도 따로입니다(_tl, _tr, _bl, _br; 하나뿐인 지느러미는 왼쪽 면이 _tl, 오른쪽 면이 _bl)."""
    CELL = 0.015

    def __init__(s, size, hulls, wings, names=None, extra=None):
        s.size = size                                                   # 칸 수(가로, 세로)
        R = []
        for n, h in hulls.items():
            g = h.grid()
            v0, v1 = float((-g['b'] * g['L']).min()), float(((1 - g['b']) * g['L']).max())
            z0, z1 = float(g['Z'][0]), float(g['Z'][-1])
            R += [(n + e, z1 - z0 + 0.03, v1 - v0 + 0.03, z0 - 0.015, v0 - 0.015) for e in ('_l', '_r')]
        for n, w in wings.items():
            k = max(float(w.c(0)), float(w.c(w.L)))
            R += [((names or {}).get(n, n) + e, w.L + 0.03, k + 0.03, -0.015, -0.015) for e in (('_tl', '_bl') if w.o[0] == 0 else ('_tl', '_tr', '_bl', '_br'))]
        R += [(n,) + tuple(v) for n, v in (extra or {}).items()]
        # 큰 것부터 가장 낮은 자리에 놓음
        s.areas, W, top = {}, size[0], np.zeros(size[0], int)
        for n, w, h, u0, v0 in sorted(R, key=lambda r: (-round(r[1], 4), -round(r[2], 4), r[0])):
            a, b = int(math.ceil(w / s.CELL)) + 3, int(math.ceil(h / s.CELL)) + 3
            m = np.lib.stride_tricks.sliding_window_view(top, a).max(1)
            x = int(np.argmin(m))
            y = int(m[x])
            assert y + b <= size[1], ('겉면 지도가 모자람', n)
            top[x:x + a] = y + b
            s.areas[n] = (((x + 1.5) * s.CELL, (y + 1.5) * s.CELL), w, h, u0, v0)
        s.used = int(top.max())

    def spot(s, area, u, v):
        (x, y), w, h, u0, v0 = s.areas[area]
        return np.stack([x + np.clip(np.asarray(u, float) - u0, 0, w), y + np.clip(np.asarray(v, float) - v0, 0, h)], -1)
