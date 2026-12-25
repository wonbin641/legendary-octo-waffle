"""기지를 짓는 연장: 벽, 상자, 관, 기둥 같은 면을 모으고, 몸이 부딪칠 상자도 함께 적습니다.

좌표는 게임과 같습니다: x는 활주로를 따라, z는 바다에서 멀어지는 쪽, y는 위, 단위는 미터.
면마다 재질(실물을 찍은 재질 열여섯 가운데 하나 + 칠한 색)과 크기 등급이 있습니다: 0 큰 것, 1 가까이서 보이는 것, 2 코앞에서만
보이는 것, 3 가까이서만 쓰는 고운 모양과 4 그것을 멀리서 대신하고 그늘을 드리우는 거친 모양(모래주머니).
"""
import math
import os
import sys
from contextlib import contextmanager
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
from surfaces import LIST
LAYER = {k: i for i, (k, *_) in enumerate(LIST)}
SPAN = [s for _, _, s, *_ in LIST]
MEAN = dict(plaster='aaa29f', old='827c70', concrete='8c856f', slab='76766f', asphalt='85817e', tiles='6e6049', grass='4d3c17', dry='a38c74',
            dirt='60503d', gravel='73684e', rubble='9b8d83', burnt='605447', corrugated='55554e', metal='3d4a32', wood='765c46', burlap='8c7759')
# 별난 것(셰이더가 알아보는 번호): 유리, 빛나는 것, 천(뒤에서도 보임), 살아 움직이는 물 없음
PLAIN, GLASS, LAMP, CLOTH, PAINT = 0, 1, 2, 3, 4


def rgb(h):
    h = h.lstrip('#')
    return tuple(int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))


def yaw(a):
    c, s = math.cos(a), math.sin(a)
    return np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]])


def turn(ax, a):
    c, s = math.cos(a), math.sin(a)
    return {'x': np.array([[1, 0, 0], [0, c, -s], [0, s, c]]), 'y': yaw(a), 'z': np.array([[c, -s, 0], [s, c, 0], [0, 0, 1]])}[ax]


class Site:
    def __init__(self):
        self.R, self.o = np.eye(3), np.zeros(3)
        self.mats, self._mk = [], {}
        self.soup = []           # (삼각형의 점 n x 3 x 3, 법선 n x 3 x 3, 그림 자리 n x 3 x 2, 재질, 등급, 구역, 그을음 n x 3)
        self.boxes = []          # (x0, y0, z0, x1, y1, z1, 무엇)
        self.signs = []          # 글씨 판: (네 점, 그림의 칸)
        self.rooms = []          # 들어갈 수 있는 방: (x0, y0, z0, x1, y1, z1)
        self.lamps = []          # 켜진 등: (x, y, z, 세기, 색)
        self.props = []          # 받아 온 소품: (이름, 돌림 x 크기, 자리, 등급, 구역)
        self.wires = []          # 철망: (네 점, 그림 자리(미터))
        self.zone = 'field'
        self.lod = 0
        self.soot = 0.0

    # ---- 자리
    @contextmanager
    def at(self, x=0.0, y=0.0, z=0.0, a=0.0, R=None):
        r, o = self.R, self.o
        self.o = o + r @ np.array([x, y, z], float)
        self.R = r @ (yaw(a) if R is None else R)
        yield self
        self.R, self.o = r, o

    @contextmanager
    def of(self, lod=None, soot=None, zone=None):
        k = (self.lod, self.soot, self.zone)
        if lod is not None:
            self.lod = lod if lod >= 3 else max(self.lod, lod)
        if soot is not None:
            self.soot = soot
        if zone is not None:
            self.zone = zone
        yield self
        self.lod, self.soot, self.zone = k

    # ---- 재질
    def mat(self, surf, tint=None, rough=1.0, metal=0.0, kind=PLAIN, scale=1.0):
        k = (surf, tint or MEAN[surf], round(rough, 3), round(metal, 3), kind, round(scale, 4))
        if k not in self._mk:
            self._mk[k] = len(self.mats)
            self.mats.append(dict(layer=LAYER[surf], tint=rgb(k[1]), rough=rough, metal=metal, kind=kind, scale=scale / SPAN[LAYER[surf]]))
        return self._mk[k]

    # ---- 면
    def tris(self, v, n, uv, m, soot=None):
        """제자리 좌표의 삼각형들."""
        v = np.asarray(v, float).reshape(-1, 3, 3)
        n = np.asarray(n, float).reshape(-1, 3, 3)
        k = np.linalg.norm(np.cross(v[:, 1] - v[:, 0], v[:, 2] - v[:, 0]), axis=1) > 1e-9
        if not k.any():
            return
        s = np.full((k.sum(), 3), self.soot) if soot is None else np.asarray(soot, float).reshape(-1, 3)[k]
        self.soup.append((v[k] @ self.R.T + self.o, n[k] @ self.R.T, np.asarray(uv, float).reshape(-1, 3, 2)[k] * self.mats[m]['scale'], m, self.lod, self.zone, s))

    @staticmethod
    def lay(p, n):
        """면을 따라 잰 자리(가로, 세로): 벽은 세로가 위, 바닥은 x와 z."""
        p, n = np.asarray(p, float), np.asarray(n, float)
        t = np.array([1.0, 0, 0]) if abs(n[1]) > 0.94 else np.cross([0, 1.0, 0], n) / max(1e-9, np.linalg.norm(np.cross([0, 1.0, 0], n)))
        b = np.cross(n, t)
        return np.stack([p @ t, -(p @ b)], -1)

    def poly(self, pts, m, uv=None, two=False, soot=None):
        """볼록한 면 하나. 점은 밖에서 볼 때 시계 반대 방향."""
        p = np.asarray(pts, float)
        n = np.zeros(3)
        for i in range(1, len(p) - 1):
            n += np.cross(p[i] - p[0], p[i + 1] - p[0])
        l = np.linalg.norm(n)
        if l < 1e-9:
            return
        n /= l
        t = self.lay(p, n) if uv is None else np.asarray(uv, float) / (1.0 if uv is None else 1.0)
        ix = [(0, i, i + 1) for i in range(1, len(p) - 1)]
        v = np.array([[p[a], p[b], p[c]] for a, b, c in ix])
        tt = np.array([[t[a], t[b], t[c]] for a, b, c in ix])
        s = None if soot is None else np.array([[soot[a], soot[b], soot[c]] for a, b, c in ix])
        self.tris(v, np.broadcast_to(n, v.shape), tt, m, s)
        if two:
            self.tris(v[:, ::-1], np.broadcast_to(-n, v.shape), tt[:, ::-1], m, None if s is None else s[:, ::-1])

    def box(self, x0, y0, z0, x1, y1, z1, m, skip='', b=0.0, solid=None):
        """상자. skip: 그리지 않을 면(x X y Y z Z: 작은 쪽, 큰 쪽). b: 모서리를 깎는 너비. solid: 몸이 부딪치는 것의 이름."""
        x0, x1 = min(x0, x1), max(x0, x1)
        y0, y1 = min(y0, y1), max(y0, y1)
        z0, z1 = min(z0, z1), max(z0, z1)
        b = min(b, 0.49 * min(x1 - x0, y1 - y0, z1 - z0))
        a = [(x0, x1), (y0, y1), (z0, z1)]
        F = {}
        for ax in range(3):
            i, j = (ax + 1) % 3, (ax + 2) % 3
            for sd in (0, 1):
                nm = ('xyz' if sd == 0 else 'XYZ')[ax]
                c = []
                for p, q in ((0, 0), (1, 0), (1, 1), (0, 1)):
                    v = np.zeros(3)
                    v[ax] = a[ax][sd]
                    v[i] = a[i][p] + (b if p == 0 else -b)
                    v[j] = a[j][q] + (b if q == 0 else -b)
                    c.append(v)
                F[nm] = c if sd else c[::-1]
                if nm not in skip:
                    self.poly(F[nm], m)
        if b > 0:
            self._chamfer(a, b, m, skip)
        if solid:
            self.solid(x0, y0, z0, x1, y1, z1, solid)

    def _chamfer(self, a, b, m, skip):
        lo = [r[0] for r in a]
        hi = [r[1] for r in a]
        for ax in range(3):                       # 모서리 열둘
            i, j = (ax + 1) % 3, (ax + 2) % 3
            for p in (0, 1):
                for q in (0, 1):
                    if 'xyzXYZ'[i + 3 * p] in skip and 'xyzXYZ'[j + 3 * q] in skip:
                        continue
                    ni, nj = np.zeros(3), np.zeros(3)
                    ni[i], nj[j] = (1, -1)[p == 0], (1, -1)[q == 0]
                    A, B = np.zeros(3), np.zeros(3)
                    A[i], A[j] = (lo, hi)[p][i], (lo, hi)[q][j] - nj[j] * b
                    B[i], B[j] = (lo, hi)[p][i] - ni[i] * b, (lo, hi)[q][j]
                    v, n = [], []
                    for t in (lo[ax] + b, hi[ax] - b):
                        for P, N in ((A, ni), (B, nj)):
                            w = P.copy()
                            w[ax] = t
                            v.append(w)
                            n.append(N)
                    o = [0, 1, 3, 2]
                    v, n = [v[k] for k in o], [n[k] for k in o]
                    if np.dot(np.cross(v[1] - v[0], v[2] - v[0]), ni + nj) < 0:
                        v, n = v[::-1], n[::-1]
                    t = self.lay(v, (ni + nj) / math.sqrt(2))
                    self.tris([[v[0], v[1], v[2]], [v[0], v[2], v[3]]], [[n[0], n[1], n[2]], [n[0], n[2], n[3]]], [[t[0], t[1], t[2]], [t[0], t[2], t[3]]], m)
        for p in (0, 1):                          # 꼭짓점 여덟
            for q in (0, 1):
                for r in (0, 1):
                    c = np.array([(lo, hi)[p][0], (lo, hi)[q][1], (lo, hi)[r][2]])
                    s = np.array([(-1, 1)[p], (-1, 1)[q], (-1, 1)[r]], float)
                    v = [c - s * b * (1 - e) for e in np.eye(3)]
                    n = [e * s for e in np.eye(3)]
                    if np.dot(np.cross(v[1] - v[0], v[2] - v[0]), s) < 0:
                        v, n = v[::-1], n[::-1]
                    self.tris([v], [n], [self.lay(v, s / math.sqrt(3))], m)

    def prism(self, pts, h0, h1, m, ax='y', caps=True, side=None, smooth=False):
        """평면 도형(볼록하지 않아도 됨)을 한 축으로 뽑은 것. ax='y'면 (x, z), 'z'면 (x, y), 'x'면 (z, y)."""
        import bpy  # noqa: F401  (mathutils가 여기서 옴)
        from mathutils.geometry import tessellate_polygon
        p = np.asarray(pts, float)
        if 0.5 * np.sum(p[:, 0] * np.roll(p[:, 1], -1) - np.roll(p[:, 0], -1) * p[:, 1]) < 0:
            p = p[::-1]

        def up(q, h):
            q = np.atleast_2d(q)
            H = np.full(len(q), h, float)
            return np.stack({'y': [q[:, 0], H, q[:, 1]], 'z': [q[:, 0], q[:, 1], H], 'x': [H, q[:, 1], q[:, 0]]}[ax], -1)
        fl = ax in 'yx'            # (이 두 축은 도는 쪽이 뒤집힘)
        n = len(p)
        a, b = up(p, h0), up(p, h1)
        L = np.concatenate([[0], np.cumsum(np.linalg.norm(np.roll(p, -1, 0) - p, axis=1))])
        e = np.roll(p, -1, 0) - p
        en = np.stack([e[:, 1], -e[:, 0]], -1)
        en /= np.maximum(1e-9, np.linalg.norm(en, axis=1))[:, None]
        vn = en + np.roll(en, 1, 0)
        vn /= np.maximum(1e-9, np.linalg.norm(vn, axis=1))[:, None]
        for i in range(n):
            j = (i + 1) % n
            q = [a[i], a[j], b[j], b[i]]
            N0 = up(vn[i] if smooth else en[i], 0)[0]
            N1 = up(vn[j] if smooth else en[i], 0)[0]
            N = [N0, N1, N1, N0]
            t = [(L[i], -h0), (L[i + 1], -h0), (L[i + 1], -h1), (L[i], -h1)]
            if fl:
                q, N, t = q[::-1], N[::-1], t[::-1]
            self.tris([[q[0], q[1], q[2]], [q[0], q[2], q[3]]], [[N[0], N[1], N[2]], [N[0], N[2], N[3]]], [[t[0], t[1], t[2]], [t[0], t[2], t[3]]], m if side is None else side)
        if caps:
            f = np.array(tessellate_polygon([[(q[0], q[1], 0.0) for q in p]]), int).reshape(-1, 3)
            for w, h, s in ((a, h0, -1), (b, h1, 1)):
                nn = up(np.zeros(2), 1.0)[0] * s
                t = self.lay(w, nn)
                g = f
                c = np.cross(w[g[0, 1]] - w[g[0, 0]], w[g[0, 2]] - w[g[0, 0]])
                if np.dot(c, nn) < 0:
                    g = g[:, ::-1]
                self.tris(w[g], np.broadcast_to(nn, (len(g), 3, 3)), t[g], m)

    def skin(self, rings, m, close=True, uv=None, two=False, flip=False, smooth=True):
        """점 고리들을 이어 붙인 면(관, 둥근 지붕). rings: k x n x 3. 법선은 매끈하게."""
        r = np.asarray(rings, float)
        k, n = r.shape[:2]
        if uv is None:
            d = np.linalg.norm(np.diff(np.concatenate([r, r[:, :1]], 1) if close else r, axis=1), axis=2)
            w = np.concatenate([[0], np.cumsum(d.mean(0))])
            h = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(r, axis=0), axis=2).mean(1))])
        N = np.zeros_like(r)
        cols = n if close else n - 1
        T = []
        for i in range(k - 1):
            for j in range(cols):
                q = (j + 1) % n
                a, b, c, d2 = r[i, j], r[i, q], r[i + 1, q], r[i + 1, j]
                f = np.cross(c - a, d2 - b)
                for s, t in ((i, j), (i, q), (i + 1, q), (i + 1, j)):
                    N[s, t] += f
                T.append((i, j, q))
        l = np.linalg.norm(N, axis=2, keepdims=True)
        N = N / np.maximum(l, 1e-12) * (-1 if flip else 1)
        V, M, U = [], [], []
        for i, j, q in T:
            jj = j + 1
            ix = [(i, j, j), (i, q, jj), (i + 1, q, jj), (i + 1, j, j)]
            if flip:
                ix = ix[::-1]
            for tr in ((0, 1, 2), (0, 2, 3)):
                p3 = [r[ix[t][0], ix[t][1]] for t in tr]
                V.append(p3)
                if smooth:
                    M.append([N[ix[t][0], ix[t][1]] for t in tr])
                else:
                    f = np.cross(p3[1] - p3[0], p3[2] - p3[0])
                    M.append([f / max(1e-12, np.linalg.norm(f))] * 3)
                U.append([((w[ix[t][2]], h[ix[t][0]]) if uv is None else uv[ix[t][0]][ix[t][2]]) for t in tr])
        V, M, U = np.array(V), np.array(M), np.array(U)
        self.tris(V, M, U, m)
        if two:
            self.tris(V[:, ::-1], -M[:, ::-1], U[:, ::-1], m)

    def cyl(self, x, y0, z, r, y1, m, n=16, r1=None, caps='tb', solid=None):
        """서 있는 원기둥(위로 가늘어질 수 있음)."""
        r1 = r if r1 is None else r1
        a = -np.arange(n) * 2 * math.pi / n
        R = [[(x + q * math.cos(t), y, z + q * math.sin(t)) for t in a] for y, q in ((y0, r), (y1, r1))]
        self.skin(R, m)
        if 't' in caps:
            self.poly(R[1], m)
        if 'b' in caps:
            self.poly(R[0][::-1], m)
        if solid:
            q = max(r, r1) * 0.92
            self.solid(x - q, y0, z - q, x + q, y1, z + q, solid)

    def tube(self, path, r, m, n=8, caps=True, bend=0.0):
        """길을 따라가는 관."""
        p = [np.asarray(q, float) for q in path]
        if bend > 0:
            o = [p[0]]
            for a, b, c in zip(p, p[1:], p[2:]):
                u, w = (a - b), (c - b)
                lu, lw = np.linalg.norm(u), np.linalg.norm(w)
                k = min(bend, 0.45 * lu, 0.45 * lw)
                s, e = b + u / lu * k, b + w / lw * k
                o += [(1 - t) ** 2 * s + 2 * t * (1 - t) * b + t * t * e for t in np.linspace(0, 1, 5)]
            p = o + [p[-1]]
        p = np.array(p)
        d = np.gradient(p, axis=0)
        d /= np.maximum(1e-9, np.linalg.norm(d, axis=1))[:, None]
        u = np.cross(d[0], [0, 1.0, 0])
        if np.linalg.norm(u) < 0.05:
            u = np.cross(d[0], [1.0, 0, 0])
        rings = []
        for i in range(len(p)):
            u = u - d[i] * np.dot(u, d[i])
            u /= np.linalg.norm(u)
            w = np.cross(d[i], u)
            a = np.arange(n) * 2 * math.pi / n
            rings.append(p[i] + r * (np.cos(a)[:, None] * u + np.sin(a)[:, None] * w))
        self.skin(rings, m)
        if caps:
            self.poly(rings[-1], m)
            self.poly(rings[0][::-1], m)

    def lathe(self, prof, m, n=24, c=(0, 0, 0), ax='y', smooth=True):
        """(반지름, 높이)들을 축 둘레로 돌린 것."""
        a = -np.arange(n) * 2 * math.pi / n
        o = np.array(c, float)
        R = []
        for r, h in prof:
            q = np.stack([r * np.cos(a), np.full(n, h), r * np.sin(a)], -1)
            if ax == 'x':
                q = q[:, [1, 0, 2]] * [1, 1, -1]
            elif ax == 'z':
                q = q[:, [0, 2, 1]] * [1, -1, 1]
            R.append(q + o)
        self.skin(R, m, smooth=smooth)

    def piece(self, p, m, scale=None):
        """tools/vulcan/kit.py의 조각(깎은 모서리, 구멍 난 판 …)."""
        co = np.asarray(p.co, float)
        fs = [tuple(f) for f in p.faces]
        fn = []
        for f in fs:
            q = co[list(f)]
            n = np.zeros(3)
            for i in range(1, len(q) - 1):
                n += np.cross(q[i] - q[0], q[i + 1] - q[0])
            fn.append(n)
        fn = np.array(fn)
        A = np.linalg.norm(fn, axis=1)
        fu = fn / np.maximum(A, 1e-12)[:, None]
        by = {}
        for i, f in enumerate(fs):
            for v in f:
                by.setdefault(v, []).append(i)
        cs = math.cos(math.radians(p.smooth))
        V, N, U = [], [], []
        for i, f in enumerate(fs):
            t = self.lay(co[list(f)], fu[i])
            ns = []
            for v in f:
                n = sum((fn[j] for j in by[v] if fu[j] @ fu[i] > cs), np.zeros(3))
                ns.append(n / max(1e-12, np.linalg.norm(n)))
            for a in range(1, len(f) - 1):
                V.append([co[f[0]], co[f[a]], co[f[a + 1]]])
                N.append([ns[0], ns[a], ns[a + 1]])
                U.append([t[0], t[a], t[a + 1]])
        self.tris(V, N, U, m)

    # ---- 부딪치는 상자
    def solid(self, x0, y0, z0, x1, y1, z1, kind='concrete'):
        """지금 자리에서 돌려 놓은 상자를 세계의 축에 맞춘 상자(들)로. 비스듬하면 잘게 나눔."""
        c = np.array([[x, 0, z] for x in (x0, x1) for z in (z0, z1)]) @ self.R.T + self.o
        ya, yb = y0 + self.o[1], y1 + self.o[1]
        a = math.atan2(-self.R[2, 0], self.R[0, 0]) % (math.pi / 2)
        if min(a, math.pi / 2 - a) < 0.02:
            self.boxes.append((c[:, 0].min(), ya, c[:, 2].min(), c[:, 0].max(), yb, c[:, 2].max(), kind))
            return
        lx, lz = x1 - x0, z1 - z0
        w = max(0.3, min(lx, lz) * 0.55)
        nx, nz = max(1, int(math.ceil(lx / w))), max(1, int(math.ceil(lz / w)))
        for i in range(nx):
            for j in range(nz):
                if 0 < i < nx - 1 and 0 < j < nz - 1:
                    continue
                p = self.R @ np.array([x0 + lx * (i + .5) / nx, 0, z0 + lz * (j + .5) / nz]) + self.o
                h = 0.5 * (lx / nx * abs(self.R[0, 0]) + lz / nz * abs(self.R[0, 2])) * 0.93
                k = 0.5 * (lx / nx * abs(self.R[2, 0]) + lz / nz * abs(self.R[2, 2])) * 0.93
                self.boxes.append((p[0] - h, ya, p[2] - k, p[0] + h, yb, p[2] + k, kind))

    def room(self, x0, y0, z0, x1, y1, z1):
        """들어갈 수 있는 방: 그 안의 면은 따로 모으고 잘게 나눠 빛을 구움."""
        c = np.array([[x, 0, z] for x in (x0, x1) for z in (z0, z1)]) @ self.R.T + self.o
        self.rooms.append((c[:, 0].min(), y0 + self.o[1], c[:, 2].min(), c[:, 0].max(), y1 + self.o[1], c[:, 2].max()))

    def lamp(self, x, y, z, power=1.0, tint='fff1d6'):
        self.lamps.append((*(self.R @ np.array([x, y, z], float) + self.o), power, tint))

    def sign(self, cell, x, y, z, w, h, a=0.0, R=None):
        """글씨 판 한 장: 앞이 +z. 그림의 칸은 signs.py."""
        q = np.array([[-w / 2, -h / 2, 0], [w / 2, -h / 2, 0], [w / 2, h / 2, 0], [-w / 2, h / 2, 0]]) @ (yaw(a) if R is None else R).T + [x, y, z]
        self.signs.append((q @ self.R.T + self.o, cell))

    def wire(self, p0, p1, y0, y1, s=0.0, local=False):
        """철망 한 폭: 바닥의 두 점 사이(제자리의 (x, z)). 그물눈은 셰이더가 그림."""
        q = np.array([[p0[0], y0, p0[1]], [p1[0], y0, p1[1]], [p1[0], y1, p1[1]], [p0[0], y1, p0[1]]], float)
        l = math.hypot(p1[0] - p0[0], p1[1] - p0[1])
        self.wires.append((q @ self.R.T + self.o, np.array([[s, -y0], [s + l, -y0], [s + l, -y1], [s, -y1]])))

    def prop(self, name, x, y, z, a=0.0, scale=1.0, solid=None, R=None):
        """받아 온 소품 하나(props.py가 줄인 것). solid: 크기만큼의 상자로 막음."""
        r = (yaw(a) if R is None else R) * scale
        self.props.append((name, self.R @ r, self.R @ np.array([x, y, z], float) + self.o, self.lod, self.zone))
        if solid:
            lo, hi = SIZES[name]
            with self.at(x, y, z, a):
                self.solid(lo[0] * scale, lo[1] * scale, lo[2] * scale, hi[0] * scale, hi[1] * scale, hi[2] * scale, solid)


SIZES = {}         # 소품의 크기(props.py가 적음): 이름 -> (작은 쪽 구석, 큰 쪽 구석)


def merge(soup):
    v = np.concatenate([s[0] for s in soup])
    n = np.concatenate([s[1] for s in soup])
    t = np.concatenate([s[2] for s in soup])
    m = np.concatenate([np.full(len(s[0]), s[3]) for s in soup])
    l = np.concatenate([np.full(len(s[0]), s[4]) for s in soup])
    s = np.concatenate([s[6] for s in soup])
    return v, n, t, m, l, s
