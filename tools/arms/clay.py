"""Clay: solids kept as distances (inside less than nothing) and pressed into one another with soft seams, then skinned.
   mesh_grid(V, F, h, band)  a closed mesh as a grid of distances
   egg, rod, tell            shapes told step by step, done to a grid
   noise, cells              noise in space: smooth, and as cells
   Nets                      the skin of any field, block by block (surface nets)"""
import numpy as np, numba as nb
from scipy import ndimage as ndi
from collections import namedtuple
Grid = namedtuple('Grid', 'a o h')                # (values [z, y, x], the first one's place (x, y, z), how far apart)

@nb.njit(cache=True, fastmath=True)
def _pseudo(V, F):
    n = np.zeros((len(F), 3)); vn = np.zeros((len(V), 3))
    for t in range(len(F)):
        a, b, c = V[F[t, 0]], V[F[t, 1]], V[F[t, 2]]; m = np.cross(b - a, c - a); l = np.sqrt((m * m).sum())
        if l < 1e-14: continue
        m = m / l; n[t] = m
        for k in range(3):
            p, q, r = V[F[t, k]], V[F[t, (k + 1) % 3]], V[F[t, (k + 2) % 3]]; u = q - p; v = r - p; lu = np.sqrt((u * u).sum()); lv = np.sqrt((v * v).sum())
            if lu < 1e-12 or lv < 1e-12: continue
            vn[F[t, k]] += m * np.arccos(max(-1., min(1., (u * v).sum() / (lu * lv))))
    return n, vn

@nb.njit(fastmath=True, inline='always')
def _near(px, py, pz, a, b, c):
    """the nearest point of a triangle to p, as weights of its corners"""
    abx, aby, abz = b[0] - a[0], b[1] - a[1], b[2] - a[2]; acx, acy, acz = c[0] - a[0], c[1] - a[1], c[2] - a[2]; apx, apy, apz = px - a[0], py - a[1], pz - a[2]
    d1 = abx * apx + aby * apy + abz * apz; d2 = acx * apx + acy * apy + acz * apz
    if d1 <= 0 and d2 <= 0: return 1., 0., 0.
    bpx, bpy_, bpz = px - b[0], py - b[1], pz - b[2]; d3 = abx * bpx + aby * bpy_ + abz * bpz; d4 = acx * bpx + acy * bpy_ + acz * bpz
    if d3 >= 0 and d4 <= d3: return 0., 1., 0.
    vc = d1 * d4 - d3 * d2
    if vc <= 0 and d1 >= 0 and d3 <= 0: v = d1 / (d1 - d3); return 1 - v, v, 0.
    cpx, cpy, cpz = px - c[0], py - c[1], pz - c[2]; d5 = abx * cpx + aby * cpy + abz * cpz; d6 = acx * cpx + acy * cpy + acz * cpz
    if d6 >= 0 and d5 <= d6: return 0., 0., 1.
    vb = d5 * d2 - d1 * d6
    if vb <= 0 and d2 >= 0 and d6 <= 0: w = d2 / (d2 - d6); return 1 - w, 0., w
    va = d3 * d6 - d5 * d4
    if va <= 0 and (d4 - d3) >= 0 and (d5 - d6) >= 0: w = (d4 - d3) / ((d4 - d3) + (d5 - d6)); return 0., 1 - w, w
    d = 1. / (va + vb + vc); return 1 - vb * d - vc * d, vb * d, vc * d

@nb.njit(parallel=True, cache=True, fastmath=True)
def _splat(V, F, n, vn, en, o, h, D, S, band):
    nz, ny, nx = D.shape; T = 32
    for s in nb.prange(T):
        z0, z1 = nz * s // T, nz * (s + 1) // T
        for t in range(len(F)):
            a, b, c = V[F[t, 0]], V[F[t, 1]], V[F[t, 2]]
            if n[t, 0] == 0 and n[t, 1] == 0 and n[t, 2] == 0: continue
            k0 = max(z0, int(np.ceil((min(a[2], b[2], c[2]) - band - o[2]) / h))); k1 = min(z1 - 1, int((max(a[2], b[2], c[2]) + band - o[2]) / h))
            if k0 > k1: continue
            j0 = max(0, int(np.ceil((min(a[1], b[1], c[1]) - band - o[1]) / h))); j1 = min(ny - 1, int((max(a[1], b[1], c[1]) + band - o[1]) / h)); i0 = max(0, int(np.ceil((min(a[0], b[0], c[0]) - band - o[0]) / h))); i1 = min(nx - 1, int((max(a[0], b[0], c[0]) + band - o[0]) / h))
            for k in range(k0, k1 + 1):
                pz = o[2] + k * h
                for j in range(j0, j1 + 1):
                    py = o[1] + j * h
                    for i in range(i0, i1 + 1):
                        px = o[0] + i * h; u, v, w = _near(px, py, pz, a, b, c); qx = px - (u * a[0] + v * b[0] + w * c[0]); qy = py - (u * a[1] + v * b[1] + w * c[1]); qz = pz - (u * a[2] + v * b[2] + w * c[2]); d = qx * qx + qy * qy + qz * qz
                        if d < D[k, j, i]:
                            D[k, j, i] = d; m = n[t]
                            if u > .9999: m = vn[F[t, 0]]
                            elif v > .9999: m = vn[F[t, 1]]
                            elif w > .9999: m = vn[F[t, 2]]
                            elif w < 1e-4: m = en[t, 0]
                            elif u < 1e-4: m = en[t, 1]
                            elif v < 1e-4: m = en[t, 2]
                            S[k, j, i] = 1 if qx * m[0] + qy * m[1] + qz * m[2] >= 0 else -1

def _edges(F, n):
    """each edge's way out: the two triangles' together"""
    m = int(F.max()) + 1; k = np.stack([np.minimum(F, np.roll(F, -1, 1)) * m + np.maximum(F, np.roll(F, -1, 1))], 0)[0].ravel(); u, inv = np.unique(k, return_inverse=True); s = np.zeros((len(u), 3)); np.add.at(s, inv.ravel(), np.repeat(n, 3, 0)); return s[inv.ravel()].reshape(-1, 3, 3)
def mesh_grid(V, F, h, band, pad=None):
    V = np.asarray(V, float); F = np.asarray(F, np.int64); pad = band + h if pad is None else pad; o = V[np.unique(F)].min(0) - pad; n = np.ceil((V[np.unique(F)].max(0) + pad - o) / h).astype(int) + 1
    D = np.full(n[::-1], band * band, np.float32); S = np.zeros(n[::-1], np.int8); fn, vn = _pseudo(V, F); _splat(V, F, fn, vn, _edges(F, fn), o, h, D, S, band); D = np.sqrt(D)
    # what is not near the skin: outside if air from the corner reaches it, inside if not
    L, _ = ndi.label(S >= 0); out = L == L[0, 0, 0]; near = S != 0; inside = np.where(near & out, False, ~out) | (S < 0); return Grid(np.where(inside, -D, D).astype(np.float32), o, h)

@nb.njit(fastmath=True, inline='always')
def smin(a, b, k):
    if k <= 0: return min(a, b)
    q = max(k - abs(a - b), 0.) / k; return min(a, b) - q * q * k * .25

@nb.njit(fastmath=True, inline='always')
def tap(A, x, y, z, far):
    nz, ny, nx = A.shape
    if x < 0 or y < 0 or z < 0 or x >= nx - 1 or y >= ny - 1 or z >= nz - 1: return far
    i, j, k = int(x), int(y), int(z); u, v, w = x - i, y - j, z - k
    return ((A[k, j, i] * (1 - u) + A[k, j, i + 1] * u) * (1 - v) + (A[k, j + 1, i] * (1 - u) + A[k, j + 1, i + 1] * u) * v) * (1 - w) + ((A[k + 1, j, i] * (1 - u) + A[k + 1, j, i + 1] * u) * (1 - v) + (A[k + 1, j + 1, i] * (1 - u) + A[k + 1, j + 1, i + 1] * u) * v) * w

@nb.njit(fastmath=True, inline='always')
def btap(A, x, y, z, far):
    """the same, but as smooth as a spline (27 of them): no facets where the grid is coarse"""
    nz, ny, nx = A.shape; i, j, k = int(np.floor(x + .5)), int(np.floor(y + .5)), int(np.floor(z + .5))
    if i < 1 or j < 1 or k < 1 or i >= nx - 1 or j >= ny - 1 or k >= nz - 1: return far
    u, v, w = x - i, y - j, z - k; s = 0.; wx = (.5 * (.5 - u) ** 2, .75 - u * u, .5 * (.5 + u) ** 2); wy = (.5 * (.5 - v) ** 2, .75 - v * v, .5 * (.5 + v) ** 2); wz = (.5 * (.5 - w) ** 2, .75 - w * w, .5 * (.5 + w) ** 2)
    for c in range(3):
        for b in range(3):
            q = wz[c] * wy[b]; s += q * (wx[0] * A[k + c - 1, j + b - 1, i - 1] + wx[1] * A[k + c - 1, j + b - 1, i] + wx[2] * A[k + c - 1, j + b - 1, i + 1])
    return s

@nb.njit(parallel=True, cache=True)
def sample(A, o, h, P, far):
    r = np.empty(len(P), np.float32)
    for i in nb.prange(len(P)): r[i] = btap(A, (P[i, 0] - o[0]) / h, (P[i, 1] - o[1]) / h, (P[i, 2] - o[2]) / h, far)
    return r
def slope(g, P, e=None):
    e = g.h if e is None else e; P = np.asarray(P, float); d = [sample(g.a, g.o, g.h, P + np.eye(3)[k] * e, 9.) - sample(g.a, g.o, g.h, P - np.eye(3)[k] * e, 9.) for k in range(3)]; n = np.stack(d, 1).astype(float); return n / np.maximum(np.linalg.norm(n, axis=1, keepdims=True), 1e-9)

@nb.njit(fastmath=True, inline='always')
def cone(px, py, pz, c):
    """a round cone: c = ax ay az ra bx by bz rb"""
    bx, by, bz = c[4] - c[0], c[5] - c[1], c[6] - c[2]; qx, qy, qz = px - c[0], py - c[1], pz - c[2]; l2 = bx * bx + by * by + bz * bz
    t = 0. if l2 < 1e-12 else max(0., min(1., (qx * bx + qy * by + qz * bz) / l2)); dx, dy, dz = qx - t * bx, qy - t * by, qz - t * bz; return np.sqrt(dx * dx + dy * dy + dz * dz) - (c[3] + (c[7] - c[3]) * t)

def bins(lo, hi, o, size, n):
    """which blocks each box touches -> (start of each block's list, the lists)"""
    a = np.clip(np.floor((lo - o) / size).astype(int), 0, n - 1); b = np.clip(np.floor((hi - o) / size).astype(int), 0, n - 1); keys = []; ids = []
    for t in range(len(lo)):
        g = np.stack(np.meshgrid(np.arange(a[t, 0], b[t, 0] + 1), np.arange(a[t, 1], b[t, 1] + 1), np.arange(a[t, 2], b[t, 2] + 1), indexing='ij'), -1).reshape(-1, 3); keys.append((g[:, 2] * n[1] + g[:, 1]) * n[0] + g[:, 0]); ids.append(np.full(len(g), t))
    m = int(n[0] * n[1] * n[2])
    if not keys: return np.zeros(m + 1, np.int64), np.zeros(0, np.int64)
    keys = np.concatenate(keys); ids = np.concatenate(ids); s = np.argsort(keys, kind='stable'); return np.r_[0, np.cumsum(np.bincount(keys, minlength=m))].astype(np.int64), ids[s].astype(np.int64)

# a shape told step by step: each row (what: 0 an egg, 1 a round cone; how: 0 added, 1 taken away; how soft; then its eight numbers)
def egg(c, r, k=0., cut=0): return (0., float(cut), k, *map(float, c), *map(float, r), 0., 0.)
def rod(a, b, ra, rb, k=0., cut=0): return (1., float(cut), k, *map(float, a), float(ra), *map(float, b), float(rb))
@nb.njit(fastmath=True, inline='always')
def told(d, x, y, z, R):
    for i in range(len(R)):
        r = R[i]
        if r[0] == 0:
            u, v, w = x - r[3], y - r[4], z - r[5]; a = np.sqrt((u / r[6]) ** 2 + (v / r[7]) ** 2 + (w / r[8]) ** 2); b = np.sqrt((u / r[6] ** 2) ** 2 + (v / r[7] ** 2) ** 2 + (w / r[8] ** 2) ** 2); e = a * (a - 1) / b if b > 1e-9 else -min(r[6], r[7], r[8])
        else: e = cone(x, y, z, r[3:11])
        d = smin(d, e, r[2]) if r[1] == 0 else -smin(-d, e, r[2])
    return d
@nb.njit(parallel=True, cache=True, fastmath=True)
def tell(D, o, h, R):
    """the steps R done to a whole grid"""
    nz, ny, nx = D.shape
    for k in nb.prange(nz):
        for j in range(ny):
            for i in range(nx): D[k, j, i] = told(D[k, j, i], o[0] + i * h, o[1] + j * h, o[2] + k * h, R)

# noise in space
@nb.njit(fastmath=True, inline='always')
def _hash(i, j, k, s):
    n = (i * 73856093) ^ (j * 19349663) ^ (k * 83492791) ^ (s * 49979687); n = (n ^ (n >> 15)) * 2246822519 & 0xffffffff; n = (n ^ (n >> 13)) * 3266489917 & 0xffffffff; return (n ^ (n >> 16)) & 0xffffffff
@nb.njit(fastmath=True, inline='always')
def _grad(h, x, y, z):
    q = h & 15; u = x if q < 8 else y; v = y if q < 4 else (x if q == 12 or q == 14 else z); return (u if q & 1 == 0 else -u) + (v if q & 2 == 0 else -v)
@nb.njit(fastmath=True, inline='always')
def noise(x, y, z, s):
    """about -1 .. 1"""
    i, j, k = int(np.floor(x)), int(np.floor(y)), int(np.floor(z)); u, v, w = x - i, y - j, z - k; a, b, c = u * u * u * (u * (u * 6 - 15) + 10), v * v * v * (v * (v * 6 - 15) + 10), w * w * w * (w * (w * 6 - 15) + 10); r = 0.
    for q in range(8):
        e, f, g = q & 1, (q >> 1) & 1, q >> 2; r += (a if e else 1 - a) * (b if f else 1 - b) * (c if g else 1 - c) * _grad(_hash(i + e, j + f, k + g, s), u - e, v - f, w - g)
    return r
@nb.njit(fastmath=True, inline='always')
def cells(x, y, z, s):
    """the nearest and the second nearest of points strewn one to a cell, and which it was"""
    i, j, k = int(np.floor(x)), int(np.floor(y)), int(np.floor(z)); a = b = 9.; w = 0
    for r in range(-1, 2):
        for q in range(-1, 2):
            for p in range(-1, 2):
                h = _hash(i + p, j + q, k + r, s); dx = i + p + (h & 1023) / 1023. - x; dy = j + q + ((h >> 10) & 1023) / 1023. - y; dz = k + r + ((h >> 20) & 1023) / 1023. - z; d = dx * dx + dy * dy + dz * dz
                if d < a: b = a; a = d; w = h
                elif d < b: b = d
    return np.sqrt(a), np.sqrt(b), w
@nb.njit(parallel=True, cache=True, fastmath=True)
def cloud(P, f, octaves, s, gain=.5):
    """noise of several sizes at points"""
    r = np.empty(len(P), np.float32)
    for i in nb.prange(len(P)):
        a = 1.; q = f; t = 0.
        for o in range(octaves): t += a * noise(P[i, 0] * q, P[i, 1] * q, P[i, 2] * q, s + o * 7); a *= gain; q *= 2.03
        r[i] = t
    return r
