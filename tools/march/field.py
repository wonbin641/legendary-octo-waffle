"""땅을 짓는 셈: 잡음, 빗물이 깎는 일, 길과 강의 자리, 해가 드는 정도. (land.py가 씀. numba가 있어야 함)"""
import math
import numba as nb
import numpy as np

U32 = 0xFFFFFFFF


@nb.njit(inline='always')
def scramble(i, j, s):
    """칸의 번호와 씨앗으로 32비트 수 하나. 게임(marchland.gd의 chance)도 똑같이 셈합니다: 나무가 같은 자리에 나야 하므로."""
    h = (i * 73856093 ^ j * 19349663 ^ s * 83492791) & U32
    h = ((h ^ (h >> 13)) * 1274126177) & U32
    h = ((h ^ (h >> 15)) * 2654435761) & U32
    return (h ^ (h >> 16)) & U32


@nb.njit(inline='always', fastmath=True)
def _g(i, j, s, x, z):
    a = scramble(i, j, s) * (2.0 * math.pi / 4294967296.0)
    return math.cos(a) * x + math.sin(a) * z


@nb.njit(inline='always', fastmath=True)
def noise1(x, z, s):
    i, j = math.floor(x), math.floor(z)
    fx, fz = x - i, z - j
    i, j = int(i), int(j)
    u, v = fx * fx * fx * (fx * (fx * 6 - 15) + 10), fz * fz * fz * (fz * (fz * 6 - 15) + 10)
    a, b = _g(i, j, s, fx, fz), _g(i + 1, j, s, fx - 1, fz)
    c, d = _g(i, j + 1, s, fx, fz - 1), _g(i + 1, j + 1, s, fx - 1, fz - 1)
    return 1.5 * ((a + (b - a) * u) * (1 - v) + (c + (d - c) * u) * v)


@nb.njit(parallel=True, fastmath=True)
def fbm(X, Z, wave, octaves, seed, gain=0.5, lac=2.03, ridged=False, warp=0.0):
    """여러 겹의 잡음. wave: 가장 큰 물결의 길이(m). ridged: 날 선 등성이. 나온 값은 대개 -1..1(ridged는 0..1)."""
    out = np.empty(X.shape, np.float64)
    x, z, o = X.ravel(), Z.ravel(), out.ravel()
    for k in nb.prange(x.size):
        px, pz = x[k] / wave, z[k] / wave
        if warp > 0:
            qx, qz = noise1(px * 1.3 + 5.2, pz * 1.3 + 1.3, seed + 71), noise1(px * 1.3 - 3.1, pz * 1.3 + 8.7, seed + 72)
            px += warp * qx
            pz += warp * qz
        a, t, v, w = 1.0, 0.0, 0.0, 1.0
        for i in range(octaves):
            n = noise1(px, pz, seed + i * 7)
            if ridged:
                n = 1.0 - abs(n)
                n = n * n * w
                w = min(1.0, max(0.0, n * 1.9))
            v += a * n
            t += a
            a *= gain
            px, pz = px * lac * 0.8 - pz * lac * 0.6 + 17.3, px * lac * 0.6 + pz * lac * 0.8 - 9.1
        o[k] = v / t
    return out


@nb.njit(inline='always', fastmath=True)
def _slope1(x, z, s):
    """잡음과 그 기울기."""
    i, j = math.floor(x), math.floor(z)
    fx, fz = x - i, z - j
    i, j = int(i), int(j)
    u, v = fx * fx * fx * (fx * (fx * 6 - 15) + 10), fz * fz * fz * (fz * (fz * 6 - 15) + 10)
    du, dv = 30 * fx * fx * (fx * (fx - 2) + 1), 30 * fz * fz * (fz * (fz - 2) + 1)
    k = 2.0 * math.pi / 4294967296.0
    p, q = scramble(i, j, s) * k, scramble(i + 1, j, s) * k
    r, t = scramble(i, j + 1, s) * k, scramble(i + 1, j + 1, s) * k
    ax, az, bx, bz = math.cos(p), math.sin(p), math.cos(q), math.sin(q)
    cx, cz, dx, dz = math.cos(r), math.sin(r), math.cos(t), math.sin(t)
    a, b = ax * fx + az * fz, bx * (fx - 1) + bz * fz
    c, d = cx * fx + cz * (fz - 1), dx * (fx - 1) + dz * (fz - 1)
    e = a - b - c + d
    n = a + (b - a) * u + (c - a) * v + e * u * v
    nx = ax + (bx - ax) * u + (cx - ax) * v + (ax - bx - cx + dx) * u * v + du * ((b - a) + e * v)
    nz = az + (bz - az) * u + (cz - az) * v + (az - bz - cz + dz) * u * v + dv * ((c - a) + e * u)
    return n * 1.5, nx * 1.5, nz * 1.5


@nb.njit(parallel=True, fastmath=True)
def peaks(X, Z, wave, octaves, seed, gain=0.5, worn=1.0):
    """산: 가파른 데는 잔 굴곡이 줄고 등성이와 골이 갈라지는 높이(0..1쯤). worn: 얼마나 닳았는지."""
    out = np.empty(X.shape, np.float64)
    x, z, o = X.ravel(), Z.ravel(), out.ravel()
    for k in nb.prange(x.size):
        px, pz, a, t, v, dx, dz = x[k] / wave, z[k] / wave, 1.0, 0.0, 0.0, 0.0, 0.0
        for i in range(octaves):
            n, nx, nz = _slope1(px, pz, seed + i * 7)
            dx += nx
            dz += nz
            v += a * n / (1 + worn * (dx * dx + dz * dz))
            t += a
            a *= gain
            px, pz = (px * 0.8 - pz * 0.6) * 2.0 + 13.7, (px * 0.6 + pz * 0.8) * 2.0 - 7.9
            dx, dz = dx * 0.8 - dz * 0.6, dx * 0.6 + dz * 0.8
        o[k] = v / t * 1.25 + 0.5
    return out


@nb.njit(fastmath=True)
def rain(h, drops, seed, cell, life=48, inertia=0.06, cap=5.0, least=0.01, eat=0.30, drop=0.30, dry=0.018, pull=5.0, hard=None, rad=2, deep=45.0, most_up=12.0):
    """빗방울을 흘려 골짜기를 냄(높이 h는 m). hard: 그 자리가 얼마나 무른지 0..1(0은 깎이지 않음: 길 둘레)."""
    n, m = h.shape
    g = h / cell
    R = rad
    W = np.zeros((2 * R + 1, 2 * R + 1))
    for i in range(-R, R + 1):
        for j in range(-R, R + 1):
            W[i + R, j + R] = max(0.0, R + 0.5 - math.sqrt(i * i + j * j))
    W /= W.sum()
    rs = np.random
    rs.seed(seed)
    for _ in range(drops):
        x, z = rs.random() * (m - 3) + 1, rs.random() * (n - 3) + 1
        dx, dz, v, w, c = 0.0, 0.0, 1.0, 1.0, 0.0
        for _ in range(life):
            i, j = int(z), int(x)
            fx, fz = x - j, z - i
            a, b, d, e = g[i, j], g[i, j + 1], g[i + 1, j], g[i + 1, j + 1]
            gx, gz = (b - a) * (1 - fz) + (e - d) * fz, (d - a) * (1 - fx) + (e - b) * fx
            y = a * (1 - fx) * (1 - fz) + b * fx * (1 - fz) + d * (1 - fx) * fz + e * fx * fz
            dx, dz = dx * inertia - gx * (1 - inertia), dz * inertia - gz * (1 - inertia)
            l = math.sqrt(dx * dx + dz * dz)
            if l < 1e-9:
                break
            dx, dz = dx / l, dz / l
            x, z = x + dx, z + dz
            if x < 1 or z < 1 or x >= m - 2 or z >= n - 2:
                break
            i2, j2 = int(z), int(x)
            ux, uz = x - j2, z - i2
            y2 = g[i2, j2] * (1 - ux) * (1 - uz) + g[i2, j2 + 1] * ux * (1 - uz) + g[i2 + 1, j2] * (1 - ux) * uz + g[i2 + 1, j2 + 1] * ux * uz
            dh = y2 - y
            most = max(-dh * v * w * cap, least)
            if c > most or dh > 0:
                q = min(dh, c) if dh > 0 else (c - most) * drop
                c -= q
                g[i, j] += q * (1 - fx) * (1 - fz)
                g[i, j + 1] += q * fx * (1 - fz)
                g[i + 1, j] += q * (1 - fx) * fz
                g[i + 1, j + 1] += q * fx * fz
            else:
                q = min((most - c) * eat, -dh)
                if hard is not None:
                    q *= hard[i, j]
                for p in range(-R, R + 1):
                    for o in range(-R, R + 1):
                        if 0 <= i + p < n and 0 <= j + o < m:
                            g[i + p, j + o] -= q * W[p + R, o + R]
                c += q
            v = math.sqrt(max(0.0, v * v - dh * pull))
            w *= 1 - dry
    for i in range(n):                       # 한곳에 구멍이 나지 않게: 깎이고 쌓이는 깊이에 한계를 둠
        for j in range(m):
            g[i, j] = min(h[i, j] + most_up, max(h[i, j] - deep, g[i, j] * cell))
    return g


@nb.njit(parallel=True, fastmath=True)
def settle(h, cell, slope, times, hard):
    """너무 가파른 비탈이 무너져 내림(모래는 33도쯤). slope: 그 자리에서 버티는 기울기, hard: 0이면 그대로."""
    n, m = h.shape
    a = h.copy()
    for _ in range(times):
        b = a.copy()
        for i in nb.prange(1, n - 1):
            for j in range(1, m - 1):
                s = 0.0
                for p, o, l in ((0, 1, 1.0), (0, -1, 1.0), (1, 0, 1.0), (-1, 0, 1.0), (1, 1, 1.41421), (-1, -1, 1.41421), (1, -1, 1.41421), (-1, 1, 1.41421)):
                    d = a[i + p, j + o] - a[i, j]
                    k = slope[i, j] * cell * l
                    if d > k:
                        s += (d - k)
                    elif d < -k:
                        s += (d + k)
                b[i, j] = a[i, j] + s * 0.11 * hard[i, j]
        a = b
    return a


def smoothstep(a, b, x):
    t = np.clip((np.asarray(x, float) - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def line(points, step=1.0, soft=400):
    """점들을 지나는 매끈한 길: step(m)마다의 자리와 나아가는 쪽."""
    p = np.asarray(points, float)
    q = np.vstack([p[0] * 2 - p[1], p, p[-1] * 2 - p[-2]])
    out = []
    for i in range(1, len(q) - 2):
        t = np.linspace(0, 1, 80, endpoint=False)[:, None]
        a, b, c, d = q[i - 1], q[i], q[i + 1], q[i + 2]
        out.append(.5 * ((2 * b) + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t ** 2 + (3 * b - a - 3 * c + d) * t ** 3))
    f = np.vstack(out + [p[-1:]])
    for _ in range(3):
        l = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(f, axis=0), axis=1))])
        n = int(l[-1] / step)
        s = np.arange(n + 1) * step
        f = np.stack([np.interp(s, l, f[:, 0]), np.interp(s, l, f[:, 1])], 1)
        for _ in range(soft // 3):
            f[1:-1] = f[1:-1] * .5 + (f[:-2] + f[2:]) * .25
    d = np.gradient(f, axis=0)
    d /= np.linalg.norm(d, axis=1)[:, None]
    return f, d


def beside(P, D, X, Z, step=1.0):
    """자리마다 길에서 오른쪽으로 얼마(u), 길을 따라 얼마(s), 그리고 가장 가까운 길까지의 거리."""
    from scipy.spatial import cKDTree
    q = np.stack([X.ravel(), Z.ravel()], 1)
    far, k = cKDTree(P).query(q, workers=-1)
    r = q - P[k]
    d = D[k]
    al = np.clip((r * d).sum(1), -step * 400, step * 400)
    s = k * step + np.where((k == 0) | (k == len(P) - 1), al, np.clip(al, -step, step))
    u = r[:, 1] * d[:, 0] - r[:, 0] * d[:, 1]          # (x 동쪽, z 남쪽: 북으로 갈 때 오른쪽이 +)
    u = np.where(np.abs(u) < 1e-9, 1e-9, u)
    return (np.sign(u) * np.maximum(far, np.abs(u))).reshape(X.shape), s.reshape(X.shape)


@nb.njit(parallel=True, fastmath=True)
def sunlit(h, cell, dx, dz, tan, soft, reach):
    """땅의 높낮이만 보고: 해가 얼마나 드는지 0..1. (dx, dz)는 해 쪽, tan은 해 높이의 기울기, soft는 그림자 끝이 번지는 정도."""
    n, m = h.shape
    out = np.empty((n, m), np.float32)
    for i in nb.prange(n):
        for j in range(m):
            y, most, t = h[i, j], -1e9, cell * 1.5
            while t < reach:
                x, z = j + dx * t / cell, i + dz * t / cell
                if x < 0 or z < 0 or x >= m - 1 or z >= n - 1:
                    break
                a, b = int(z), int(x)
                fx, fz = x - b, z - a
                g = (h[a, b] * (1 - fx) + h[a, b + 1] * fx) * (1 - fz) + (h[a + 1, b] * (1 - fx) + h[a + 1, b + 1] * fx) * fz
                most = max(most, (g - y) / t)
                t *= 1.06
                t += cell * 0.35
            v = (tan - most) / soft + 0.5
            v = min(1.0, max(0.0, v))
            out[i, j] = v * v * (3 - 2 * v)
    return out


@nb.njit(parallel=True, fastmath=True)
def sunlit2(h, cell, w, wcell, dx, dz, tan, soft):
    """가까운 땅에 드는 해: 가까운 땅 안에서는 그 높이로, 밖으로 나가면 먼 땅의 높이로 봄."""
    n, m = h.shape[0], w.shape[0]
    out = np.empty((n, n), np.float32)
    hb, wb = n * cell * .5, m * wcell * .5
    for i in nb.prange(n):
        for j in range(n):
            y, most, t = h[i, j], -1e9, cell * 1.5
            px, pz = (j + .5) * cell - hb, (i + .5) * cell - hb
            while t < 7000.0:
                x, z = px + dx * t, pz + dz * t
                if abs(x) < hb - cell and abs(z) < hb - cell:
                    g_, c_, b_, st = h, cell, hb, cell
                elif abs(x) < wb - wcell and abs(z) < wb - wcell:
                    g_, c_, b_, st = w, wcell, wb, wcell
                else:
                    break
                x, z = (x + b_) / c_ - .5, (z + b_) / c_ - .5
                a, b = int(z), int(x)
                fx, fz = x - b, z - a
                g = (g_[a, b] * (1 - fx) + g_[a, b + 1] * fx) * (1 - fz) + (g_[a + 1, b] * (1 - fx) + g_[a + 1, b + 1] * fx) * fz
                most = max(most, (g - y) / t)
                t += max(st * 0.7, t * 0.05)
            v = min(1.0, max(0.0, (tan - most) / soft + 0.5))
            out[i, j] = v * v * (3 - 2 * v)
    return out


@nb.njit(parallel=True, fastmath=True)
def through(leaf, h, cell, dx, dz, tan, low, top, thick):
    """나무 사이로 해가 얼마나 드는지 0..1. leaf: 그 자리를 잎이 덮은 정도, 잎은 땅 위 low~top(m)에 있음, thick: 1 m마다 가리는 정도."""
    n, m = leaf.shape
    out = np.empty((n, m), np.float32)
    st = cell * 0.8
    for i in nb.prange(n):
        for j in range(m):
            y, t, s = h[i, j], st * 0.5, 0.0
            while True:
                x, z = j + dx * t / cell, i + dz * t / cell
                if x < 0 or z < 0 or x >= m - 1 or z >= n - 1:
                    break
                a, b = int(z), int(x)
                fx, fz = x - b, z - a
                up = y + tan * t - ((h[a, b] * (1 - fx) + h[a, b + 1] * fx) * (1 - fz) + (h[a + 1, b] * (1 - fx) + h[a + 1, b + 1] * fx) * fz)
                if up > top * 1.25 or t > 260.0:
                    break
                if up > low * 0.6:
                    w = min(1.0, (up - low * 0.6) / (low * 0.5 + 0.5)) * min(1.0, max(0.0, (top * 1.25 - up) / (top * 0.4)))
                    s += w * ((leaf[a, b] * (1 - fx) + leaf[a, b + 1] * fx) * (1 - fz) + (leaf[a + 1, b] * (1 - fx) + leaf[a + 1, b + 1] * fx) * fz)
                t += st
            out[i, j] = math.exp(-s * st * math.sqrt(1 + tan * tan) * thick)
    return out


@nb.njit(fastmath=True)
def splat(n, cell, box, x, z, r, k):
    """나무마다 잎이 덮는 넓이를 바둑판에 얹음."""
    a = np.zeros((n, n), np.float32)
    for t in range(x.size):
        cx, cz, R = (x[t] + box) / cell - .5, (z[t] + box) / cell - .5, r[t] / cell
        for i in range(max(0, int(cz - R - 1)), min(n, int(cz + R + 2))):
            for j in range(max(0, int(cx - R - 1)), min(n, int(cx + R + 2))):
                d = math.sqrt((i - cz) ** 2 + (j - cx) ** 2)
                v = min(1.0, max(0.0, R + .5 - d)) * k[t]
                a[i, j] = 1 - (1 - a[i, j]) * (1 - v)
    return a
