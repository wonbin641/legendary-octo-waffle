"""두 모형(발칸, AN-2)이 함께 쓰는 것: 자리마다의 부드러운 잡음, 겉면을 따라 흘러내린 자국."""
import numpy as np
from numba import njit, prange


def sm(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


@njit(parallel=True, cache=True, fastmath=True)
def _noise(p, v, f, oct):
    n = v.shape[0]
    o = np.empty(len(p), np.float32)
    for m in prange(len(p)):
        s = 0.0
        a = 1.0
        w = 0.0
        for k in range(oct):
            x, y, z = (p[m, 0] + 7.3 * k) * f * 2 ** k, (p[m, 1] + 7.3 * k) * f * 2 ** k, (p[m, 2] + 7.3 * k) * f * 2 ** k
            i, j, l = int(np.floor(x)), int(np.floor(y)), int(np.floor(z))
            x, y, z = x - i, y - j, z - l
            x, y, z = x * x * (3 - 2 * x), y * y * (3 - 2 * y), z * z * (3 - 2 * z)
            q = 0.0
            for c in range(8):
                a1, b1, c1 = c & 1, c >> 1 & 1, c >> 2 & 1
                q += (x if a1 else 1 - x) * (y if b1 else 1 - y) * (z if c1 else 1 - z) * v[(i + a1) % n, (j + b1) % n, (l + c1) % n]
            s += a * q
            w += a
            a *= 0.55
        o[m] = min(1.0, max(0.0, (s / w - 0.5) * 1.9 + 0.5))
    return o


class Noise:
    """자리마다의 부드러운 잡음(0..1, 평균 0.5쯤)."""

    def __init__(self, seed, n=64):
        self.v = np.random.default_rng(seed).random((n, n, n)).astype(np.float32)

    def rough(self, p, f, oct=4):
        return _noise(np.asarray(p, np.float64), self.v, float(f), oct)


NZ = Noise(5)


def ball(p, c, r):
    """점 c 둘레 r m: 가운데 1, 밖 0."""
    return np.exp(-(((p - np.asarray(c)) / r) ** 2).sum(1))


@njit(cache=True)
def _most(out, k, y, x, v):
    for i in range(len(k)):
        if v[i] > out[k[i], y[i], x[i]]:
            out[k[i], y[i], x[i]] = v[i]


def streaks(co, tri, corner, seeds, sn, S, seed=3, step=0.003, scale=1.0, g=(0.0, -1.0, 0.0), thin=0.35):
    """빗물이 흘러내린 자국을 그림에: seeds에서 겉면을 따라 g 쪽으로(길이는 scale배). (연한 자국, 어두운 자국) 두 장.

    corner: 삼각형마다 그림 자리(픽셀, S 기준), 없으면 nan.
    """
    import mesh
    rng = np.random.default_rng(seed)
    s = mesh.scene(co, tri)
    fn = np.cross(co[tri[:, 1]] - co[tri[:, 0]], co[tri[:, 2]] - co[tri[:, 0]])
    fn /= np.maximum(np.linalg.norm(fn, axis=1), 1e-20)[:, None]
    n = len(seeds)
    p, nn = seeds.copy(), sn.copy()
    life = np.clip(rng.gamma(2.0, 0.045, n), 0.03, 0.42) * scale
    dark = rng.random(n) < 0.22
    k = rng.uniform(0.35, 1.0, n)
    drift = rng.normal(0, 0.05, n)
    out = np.zeros((2, S, S), np.float32)
    gone = np.zeros(n)
    live = np.arange(n)
    g = np.asarray(g, float)
    for it in range(int(0.42 * scale / step)):
        if not len(live):
            break
        N = nn[live]
        t = g - N * (N @ g)[:, None]
        l = np.linalg.norm(t, axis=1)
        side = np.cross(N, g)
        drift[live] = drift[live] * 0.96 + rng.normal(0, 0.035, len(live))
        q = p[live] + t / np.maximum(l, 1e-6)[:, None] * step + side * (drift[live] * step)[:, None]
        r = s.run((q + N * 0.004).astype(np.float32), (-N).astype(np.float32), np.full(len(q), 0.011, np.float32), query='INTERSECT', output=True)
        hit, u, v, tf = r['primID'], r['u'], r['v'], r['tfar']
        ok = (hit >= 0) & (l > thin)
        ok[ok] &= (fn[hit[ok]] * N[ok]).sum(1) > 0.55
        gone[live] += step
        ok &= gone[live] < life[live]
        L, h = live[ok], hit[ok]
        p[L] = q[ok] + N[ok] * (0.004 - tf[ok])[:, None]
        nn[L] = fn[h]
        c = corner[h]
        good = np.isfinite(c[:, 0, 0])
        uu, vv = u[ok][good, None], v[ok][good, None]
        c = c[good]
        x = c[:, 0] * (1 - uu - vv) + c[:, 1] * uu + c[:, 2] * vv
        a = (k[L] * (1 - gone[L] / life[L]) ** 0.7 * np.minimum(1, gone[L] / 0.012))[good]
        x = x - 0.5
        i = np.floor(x).astype(int)
        f = x - i
        for dx in (0, 1):
            for dy in (0, 1):
                w = np.abs(1 - dx - f[:, 0]) * np.abs(1 - dy - f[:, 1])
                X, Y = np.clip(i[:, 0] + dx, 0, S - 1), np.clip(i[:, 1] + dy, 0, S - 1)
                _most(out, dark[L][good].astype(np.int64), Y, X, (a * w * 1.6).astype(np.float32))
        live = L
    return np.clip(out, 0, 1)
