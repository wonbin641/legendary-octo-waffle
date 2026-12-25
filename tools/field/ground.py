"""땅: 높낮이(언덕과 폭탄 구덩이), 무엇이 깔렸는지(아스팔트·콘크리트·흙·보도블록)의 지도, 땅에 드리운 빛의 지도.

지도는 가운데가 0, 한 변 360 m인 네모이고 2048 x 2048칸(한 칸 0.176 m)입니다.
cover.webp: R 아스팔트, G 콘크리트, B 흙과 자갈, A 보도블록. 값은 가장자리까지의 거리(1 m에 0.5): 가까이서도 가장자리가 또렷합니다.
light.webp: R 하늘빛(0.5가 트인 곳), G 해, B 그을음, A 파헤쳐진 흙.
"""
import math
import numpy as np

BOX, N = 180.0, 2048
HILL, TOP_R, FOOT_R, RIDGE = 15.0, 8.5, 42.0, 21.0
NOOK = (-11.0, -10.6, 3.4, 13.1)
RUNV, RUNW, TAXIV = -210.0, 22.5, -145.0


def ramp(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


class Ground:
    def __init__(self):
        self.shapes = {k: [] for k in 'RGBA'}
        self.craters = []         # (x, z, 반지름)
        self.burnt, self.earth = [], []     # (x, z, 반지름, 세기)

    # ---- 깔린 것
    def rect(self, ch, x0, z0, x1, z1, r=0.0):
        self.shapes[ch].append(('rect', min(x0, x1), min(z0, z1), max(x0, x1), max(z0, z1), r))

    def line(self, ch, pts, w):
        for a, b in zip(pts, pts[1:]):
            self.shapes[ch].append(('line', *a, *b, w / 2, 0))

    def disc(self, ch, x, z, r):
        self.shapes[ch].append(('line', x, z, x, z, r, 0))

    def crater(self, x, z, r):
        self.craters.append((x, z, r))
        self.burnt.append((x, z, r * 1.35, .85))
        self.earth.append((x, z, r * 2.2, 1.0))

    # ---- 높이(게임의 field.gd와 같은 식)
    def height(self, x, z):
        x, z = np.asarray(x, float), np.asarray(z, float)
        r = np.hypot(np.maximum(0, np.abs(x) - RIDGE), z)
        t = np.clip((r - TOP_R) / (FOOT_R - TOP_R), 0, 1)
        h = np.where(r < FOOT_R, HILL * (1 - (.45 * t + .55 * t * t * (3 - 2 * t))), 0.0)
        k = ramp(NOOK[2] + 1.1, NOOK[2], np.hypot(x - NOOK[0], z - NOOK[1]))
        h = np.where(r < FOOT_R, h + (NOOK[3] - h) * k, h)
        for cx, cz, R in self.craters:
            d = np.hypot(x - cx, z - cz) / R
            i = -.27 * R * np.clip(1 - d * d, 0, 1) ** 2 + .10 * R * ramp(.5, 1.0, d)
            o = .10 * R * np.clip(1 - (d - 1) / .75, 0, 1) ** 2
            h = h + np.where(d < 1, i, o)
        return h

    def normal(self, x, z, e=.05):
        gx = (self.height(x + e, z) - self.height(x - e, z)) / (2 * e)
        gz = (self.height(x, z + e) - self.height(x, z - e)) / (2 * e)
        n = np.stack([-gx, np.ones_like(gx), -gz], -1)
        return n / np.linalg.norm(n, axis=-1, keepdims=True)

    def mesh(self):
        """점과 삼각형: 평평한 데는 성기게, 언덕과 구덩이는 촘촘하게(들로네)."""
        from scipy.spatial import Delaunay
        P = []
        g = np.linspace(-BOX, BOX, 37)
        X, Z = np.meshgrid(g, g)
        P.append(np.stack([X.ravel(), Z.ravel()], 1))
        q = P[0]
        r = np.hypot(np.maximum(0, np.abs(q[:, 0]) - RIDGE), q[:, 1])
        keep = r > FOOT_R + 2
        for cx, cz, R in self.craters:
            keep &= np.hypot(q[:, 0] - cx, q[:, 1] - cz) > R * 1.9
        P = [q[keep]]
        # 언덕: 등고선을 따라 고리로
        for i, r in enumerate(np.concatenate([[0], np.linspace(3, TOP_R, 4), np.linspace(TOP_R + 1.2, FOOT_R, 27)])):
            if r == 0:
                xs = np.linspace(-RIDGE, RIDGE, 22)
                P.append(np.stack([xs, xs * 0], 1))
                continue
            L = 4 * RIDGE + 2 * math.pi * r
            n = int(L / (1.5 if r < 26 else 2.0))
            s = (np.arange(n) + .5 * (i % 2)) / n * L
            o = []
            for t in s:
                if t < 2 * RIDGE:
                    o.append((-RIDGE + t, r))
                elif t < 2 * RIDGE + math.pi * r:
                    a = math.pi / 2 - (t - 2 * RIDGE) / r
                    o.append((RIDGE + r * math.cos(a), r * math.sin(a)))
                elif t < 4 * RIDGE + math.pi * r:
                    o.append((RIDGE - (t - 2 * RIDGE - math.pi * r), -r))
                else:
                    a = -math.pi / 2 - (t - 4 * RIDGE - math.pi * r) / r
                    o.append((-RIDGE + r * math.cos(a), r * math.sin(a)))
            P.append(np.array(o))
        a = np.arange(14) * 2 * math.pi / 14
        for r in (.9, 1.8, 2.7, 3.4, 4.0, 4.5, 5.2):
            P.append(np.stack([NOOK[0] + r * np.cos(a + r), NOOK[1] + r * np.sin(a + r)], 1))
        for cx, cz, R in self.craters:
            for i, f in enumerate((0, .16, .3, .43, .55, .67, .78, .89, 1.0, 1.12, 1.28, 1.5, 1.75)):
                n = 1 if f == 0 else max(10, int(2 * math.pi * f * R / .62))
                b = (np.arange(n) + .5 * (i % 2)) * 2 * math.pi / n
                P.append(np.stack([cx + f * R * np.cos(b), cz + f * R * np.sin(b)], 1))
        P = np.concatenate(P)
        P = P[(np.abs(P) <= BOX).all(1)]
        _, i = np.unique(np.round(P / .05).astype(int), axis=0, return_index=True)
        P = P[np.sort(i)]
        T = Delaunay(P).simplices
        c = np.cross(P[T[:, 1]] - P[T[:, 0]], P[T[:, 2]] - P[T[:, 0]])
        T = T[np.abs(c) > 1e-6]
        c = c[np.abs(c) > 1e-6]
        T[c > 0] = T[c > 0][:, ::-1]           # (위에서 볼 때 시계 반대 방향: x, z에서는 반대)
        v = np.stack([P[:, 0], self.height(P[:, 0], P[:, 1]), P[:, 1]], 1)
        return v, T, self.normal(P[:, 0], P[:, 1])

    # ---- 지도
    def cover(self):
        g = (np.arange(N) + .5) / N * 2 * BOX - BOX
        out = np.full((N, N, 4), -1.0, np.float32)
        for c, k in enumerate('RGBA'):
            for s in self.shapes[k]:
                if s[0] == 'rect':
                    _, x0, z0, x1, z1, r = s
                    b = (x0 - 1.1, z0 - 1.1, x1 + 1.1, z1 + 1.1)
                else:
                    _, x0, z0, x1, z1, w, _r = s
                    b = (min(x0, x1) - w - 1.1, min(z0, z1) - w - 1.1, max(x0, x1) + w + 1.1, max(z0, z1) + w + 1.1)
                i0, i1 = np.searchsorted(g, [b[0], b[2]])
                j0, j1 = np.searchsorted(g, [b[1], b[3]])
                if i1 <= i0 or j1 <= j0:
                    continue
                X, Z = np.meshgrid(g[i0:i1], g[j0:j1])
                if s[0] == 'rect':
                    qx, qz = np.abs(X - (x0 + x1) / 2) - (x1 - x0) / 2 + r, np.abs(Z - (z0 + z1) / 2) - (z1 - z0) / 2 + r
                    d = r - np.hypot(np.maximum(qx, 0), np.maximum(qz, 0)) - np.minimum(np.maximum(qx, qz), 0)
                else:
                    dx, dz = x1 - x0, z1 - z0
                    l = max(dx * dx + dz * dz, 1e-9)
                    t = np.clip(((X - x0) * dx + (Z - z0) * dz) / l, 0, 1)
                    d = w - np.hypot(X - x0 - t * dx, Z - z0 - t * dz)
                out[j0:j1, i0:i1, c] = np.maximum(out[j0:j1, i0:i1, c], np.clip(d, -1, 1))
        return out

    def marks(self):
        g = (np.arange(N) + .5) / N * 2 * BOX - BOX
        o = np.zeros((N, N, 2), np.float32)
        for c, L in enumerate((self.burnt, self.earth)):
            for x, z, r, k in L:
                i0, i1 = np.searchsorted(g, [x - r, x + r])
                j0, j1 = np.searchsorted(g, [z - r, z + r])
                if i1 <= i0 or j1 <= j0:
                    continue
                X, Z = np.meshgrid(g[i0:i1], g[j0:j1])
                a = np.arctan2(Z - z, X - x)
                d = np.hypot(X - x, Z - z) / r * (1 + .10 * np.sin(5 * a + x) + .07 * np.sin(9 * a + z) + .05 * np.sin(17 * a))
                o[j0:j1, i0:i1, c] = np.maximum(o[j0:j1, i0:i1, c], k * np.clip(1.25 * (1 - d), 0, 1))
        return o

    # ---- 무엇이 깔렸는지에 따른 색(빛을 되비칠 때)
    def albedo(self, x, z, cov):
        i = np.clip(((np.asarray(x) + BOX) / (2 * BOX) * N).astype(int), 0, N - 1)
        j = np.clip(((np.asarray(z) + BOX) / (2 * BOX) * N).astype(int), 0, N - 1)
        c = cov[j, i]
        g = np.array([.115, .130, .048])
        out = np.broadcast_to(g, (len(i), 3)).copy()
        for k, col in ((2, (.21, .16, .10)), (0, (.105, .105, .10)), (1, (.31, .30, .26)), (3, (.27, .24, .20))):
            out[c[:, k] > 0] = col
        ax, z = np.abs(np.asarray(x)), np.asarray(z)
        pav = ((z > -135) & (z < np.where(ax < 56, -101, -69))) | ((z > -66) & (z < -3) & (ax > 62)) | (np.abs(z - TAXIV) < 10)
        out[pav] = (.30, .29, .26)
        out[np.abs(z - 66) < 3.4] = (.10, .10, .10)
        return out
