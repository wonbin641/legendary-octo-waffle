"""격투 순찰 로봇을 이루는 도형들. 모양을 "그 점이 겉에서 얼마나 떨어졌나"(밖은 +, 안은 -)로 적고, 그 0인 곳을 메시로 뽑아요.
단위는 사진의 화소(px, 1 px = 1.393 mm): +x 로봇의 왼쪽, +y 발바닥에서 위로, +z 앞. 한 점씩이 아니라 점 여럿(N × 3)을 한꺼번에 셈해요."""
import math
import numpy as np, numba as nb
from scipy.interpolate import PchipInterpolator
from scipy.ndimage import gaussian_filter1d

F = np.float32
def vec(*a): return np.array(a, np.float64)
def unit(v): v = np.asarray(v, np.float64); return v / np.linalg.norm(v)
def xyz(p): return p[:, 0], p[:, 1], p[:, 2]

# ---------------------------------------------------------------- joining and cutting ----------------------------------------------------------------
def both(a, b, k=0.0):
    """what is in both (a cut's edge rounded over by a radius of k)"""
    if k <= 0: return np.maximum(a, b)
    return np.minimum(-k, np.maximum(a, b)) + np.sqrt(np.maximum(a + k, 0) ** 2 + np.maximum(b + k, 0) ** 2)
def join(a, b, k=0.0):
    """a and b together (the corner between them filled by a radius of k)"""
    return np.minimum(a, b) if k <= 0 else -both(-a, -b, k)
def cut(a, b, k=0.0): return both(a, -b, k)
def melt(a, b, k):
    """a and b run into one another softly, as flesh does"""
    h = np.clip(0.5 + 0.5 * (b - a) / k, 0, 1); return b + (a - b) * h - k * h * (1 - h)
def ss(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)

# ---------------------------------------------------------------- bodies ----------------------------------------------------------------
def ball(p, c, r): return np.sqrt(((p - F(c)) ** 2).sum(1)) - F(r)
def egg(p, c, r):
    q = p - F(c); r = np.asarray(r, F); a = np.sqrt(((q / r) ** 2).sum(1)); b = np.sqrt(((q / (r * r)) ** 2).sum(1)) + 1e-9; return a * (a - 1) / b
def rod(p, a, b, ra, rb=None):
    """a rounded rod from a to b, ra thick at a and rb at b"""
    a = np.asarray(a, F); b = np.asarray(b, F); d = b - a; t = np.clip(((p - a) @ d) / (d @ d), 0, 1); r = ra if rb is None else ra + (rb - ra) * t
    return np.sqrt(((p - a - t[:, None] * d) ** 2).sum(1)) - r
def along(p, a, b):
    """how far along the line from a to b, and how far from it"""
    a = np.asarray(a, F); d = np.asarray(b, F) - a; l = F(np.linalg.norm(d)); u = d / l; q = p - a; h = q @ u; return h, np.sqrt(np.maximum((q * q).sum(1) - h * h, 0)), l
def drum(p, a, b, r, k=1.0):
    """a round bar with flat ends from a to b, its rims rounded over by k"""
    h, s, l = along(p, a, b); return both(s - r, np.abs(h - l / 2) - l / 2, k)
def pipe(p, a, b, r, r1, k=0.8): h, s, l = along(p, a, b); return both(both(s - r, r1 - s, 0), np.abs(h - l / 2) - l / 2, k)
def ring(p, c, n, R, r):
    n = np.asarray(unit(n), F); q = p - np.asarray(c, F); h = q @ n; s = np.sqrt(np.maximum((q * q).sum(1) - h * h, 0)); return np.sqrt((s - R) ** 2 + h * h) - r
def turned(p, a, b, prof, k=0.0):
    """a piece turned about the line from a to b: prof its outline, (how far along, how far out)"""
    h, s, l = along(p, a, b); q = [(x, r) for x, r in prof]; q = [(q[0][0], -5.0)] + q + [(q[-1][0], -5.0)]; return poly(h, s, q) - k
def frame(o, x=None, y=None, z=None):
    """axes at o: give two of them, the third follows (the first one given is kept as it is)"""
    if x is None: y = unit(y); z = unit(np.asarray(z, float) - y * (y @ np.asarray(z, float))); x = np.cross(y, z)
    elif y is None: x = unit(x); z = unit(np.asarray(z, float) - x * (x @ np.asarray(z, float))); y = np.cross(z, x)
    else: y = unit(y); x = unit(np.asarray(x, float) - y * (y @ np.asarray(x, float))); z = np.cross(x, y)
    return np.asarray(o, F), np.stack([x, y, z]).astype(F)
def into(p, f): return (p - f[0]) @ f[1].T
def out_of(q, f): return np.asarray(q, float) @ f[1] + f[0]
def box(q, h, r=0.0, c=(0, 0, 0)):
    """a box about c, h half as big as it is (q: places in its own axes), its edges rounded by r"""
    a = np.abs(q - np.asarray(c, F)) - (np.asarray(h, F) - F(r)); return np.sqrt((np.maximum(a, 0) ** 2).sum(1)) + np.minimum(a.max(1), 0) - r

# ---------------------------------------------------------------- outlines ----------------------------------------------------------------
@nb.njit(cache=True, parallel=True, fastmath=True)
def _poly(u, v, P):
    n = len(u); m = len(P); out = np.empty(n, np.float32)
    for i in nb.prange(n):
        x = u[i]; y = v[i]; d = 1e18; s = 1.0; j = m - 1
        for k in range(m):
            ex = P[j, 0] - P[k, 0]; ey = P[j, 1] - P[k, 1]; wx = x - P[k, 0]; wy = y - P[k, 1]; t = (wx * ex + wy * ey) / (ex * ex + ey * ey + 1e-12); t = min(1.0, max(0.0, t)); bx = wx - ex * t; by = wy - ey * t; d = min(d, bx * bx + by * by)
            c1 = y >= P[k, 1]; c2 = y < P[j, 1]; c3 = ex * wy > ey * wx
            if (c1 and c2 and c3) or (not c1 and not c2 and not c3): s = -s
            j = k
        out[i] = s * math.sqrt(d)
    return out
@nb.njit(cache=True, parallel=True, fastmath=True)
def _line(u, v, P):
    n = len(u); m = len(P); out = np.empty(n, np.float32)
    for i in nb.prange(n):
        d = 1e18
        for k in range(m - 1):
            ex = P[k + 1, 0] - P[k, 0]; ey = P[k + 1, 1] - P[k, 1]; wx = u[i] - P[k, 0]; wy = v[i] - P[k, 1]; t = min(1.0, max(0.0, (wx * ex + wy * ey) / (ex * ex + ey * ey + 1e-12))); bx = wx - ex * t; by = wy - ey * t; d = min(d, bx * bx + by * by)
        out[i] = math.sqrt(d)
    return out
def poly(u, v, pts):
    """how far outside a flat outline (below 0 inside)"""
    return _poly(np.ascontiguousarray(u, np.float32), np.ascontiguousarray(v, np.float32), np.asarray(pts, np.float64))
def line(u, v, pts):
    """how far from a line of points"""
    return _line(np.ascontiguousarray(u, np.float32), np.ascontiguousarray(v, np.float32), np.asarray(pts, np.float64))
def soft(pts, r, n=5):
    """an outline with its corners rounded by r (one for all, or one for each)"""
    P = [np.asarray(q, float) for q in pts]; k = len(P); rs = [r] * k if np.isscalar(r) else list(r); out = []
    for i in range(k):
        a, b, c = P[i - 1], P[i], P[(i + 1) % k]; u = a - b; v = c - b; lu, lv = np.linalg.norm(u), np.linalg.norm(v); u /= lu; v /= lv; g = math.acos(max(-1, min(1, u @ v)))
        if rs[i] <= 0 or g > math.pi - 0.03: out.append(b); continue
        t = min(rs[i] / math.tan(g / 2), lu * 0.48, lv * 0.48); q = t * math.tan(g / 2); p0 = b + u * t; p1 = b + v * t; o = b + unit(u + v) * (q / math.sin(g / 2)); a0 = math.atan2(*(p0 - o)[::-1]); a1 = math.atan2(*(p1 - o)[::-1]); d = (a1 - a0 + math.pi) % (2 * math.pi) - math.pi
        out += [o + q * np.array([math.cos(a0 + d * j / n), math.sin(a0 + d * j / n)]) for j in range(n + 1)]
    return np.array(out)
def flowing(pts, step=2.0, closed=False, s=0.0):
    """a smooth line through the points, its own points `step` apart"""
    P = np.asarray(pts, float); k = len(P); out = []
    for i in range(k if closed else k - 1):
        p1 = P[i]; p2 = P[(i + 1) % k]; p0 = P[i - 1] if (i > 0 or closed) else 2 * p1 - p2; p3 = P[(i + 2) % k] if (i + 2 < k or closed) else 2 * p2 - p1; m = max(1, int(math.ceil(np.linalg.norm(p2 - p1) / step)))
        # (centripetal: no loops where points stand unevenly)
        d1 = max(np.linalg.norm(p1 - p0) ** 0.5, 1e-6); d2 = max(np.linalg.norm(p2 - p1) ** 0.5, 1e-6); d3 = max(np.linalg.norm(p3 - p2) ** 0.5, 1e-6)
        m1 = (p2 - p1) / d2 + ((p1 - p0) / d1 - (p2 - p0) / (d1 + d2)); m2 = (p2 - p1) / d2 + ((p3 - p2) / d3 - (p3 - p1) / (d2 + d3)); m1 = m1 * d2; m2 = m2 * d2
        for j in range(m): t = j / m; t2 = t * t; t3 = t2 * t; out.append((2 * t3 - 3 * t2 + 1) * p1 + (t3 - 2 * t2 + t) * m1 + (3 * t2 - 2 * t3) * p2 + (t3 - t2) * m2)
    if not closed: out.append(P[-1])
    return np.array(out)

class Curve:
    """a smooth curve through given (where, how much): no bump that is not in the points, no kink (smoothed over s)"""
    def __init__(self, pts, s=7.0, step=0.5):
        q = np.asarray(pts, float); q = q[np.argsort(q[:, 0])]; self.a = q[0, 0]; self.step = step; pad = 3 * s; t = np.arange(q[0, 0] - pad, q[-1, 0] + pad + step, step); f = PchipInterpolator(q[:, 0], q[:, 1], extrapolate=False); v = f(np.clip(t, q[0, 0], q[-1, 0]))
        e0 = float(f.derivative()(q[0, 0])); e1 = float(f.derivative()(q[-1, 0])); v = v + np.minimum(t - q[0, 0], 0) * e0 + np.maximum(t - q[-1, 0], 0) * e1; self.t = t; self.v = gaussian_filter1d(v, s / step) if s > 0 else v
    def __call__(self, x): return np.interp(x, self.t, self.v).astype(F)
def curves(rows, s=7.0):
    """rows of (where, a, b, c ...): a curve for each column"""
    r = np.array(rows, float); return [Curve(np.stack([r[:, 0], r[:, i]], 1), s) for i in range(1, r.shape[1])]

def loft(u, v, l, r, b, f, n=2.0, nb_=None):
    """how far outside a rounded outline about (0, 0) reaching l to -u, r to +u, b to -v, f to +v; n: 2 round, more: squarer (nb_: behind)"""
    a = np.where(u > 0, r, l); c = np.where(v > 0, f, b); m = n if nb_ is None else np.where(v > 0, n, nb_); x = np.abs(u) / a + 1e-6; y = np.abs(v) / c + 1e-6; g = (x ** m + y ** m) ** (1.0 / m)
    gx = (x / g) ** (m - 1) / a; gy = (y / g) ** (m - 1) / c; return ((g - 1) / np.sqrt(gx * gx + gy * gy)).astype(F)

# ---------------------------------------------------------------- the mesh of it ----------------------------------------------------------------
def slope(f, p, e=0.3):
    g = np.empty_like(p)
    for i in range(3): d = np.zeros(3, F); d[i] = e; g[:, i] = (f(p + d) - f(p - d)) / (2 * e)
    return g
def skin(f, lo, hi, h=1.0, block=8, reach=2.0):
    """the skin of a body as triangles: only the small blocks its skin runs through are looked at closely"""
    from skimage.measure import marching_cubes
    lo = np.floor(np.asarray(lo, float) / h) * h; n = (np.ceil((np.asarray(hi, float) - lo) / h / block).astype(int)) * block; H = h * block; nb3 = n // block
    c = np.stack(np.meshgrid(*[lo[i] + (np.arange(nb3[i]) + 0.5) * H for i in range(3)], indexing='ij'), -1).reshape(-1, 3).astype(F); fc = np.concatenate([f(q) for q in np.array_split(c, max(1, len(c) // 200000))])
    near = np.abs(fc) < H * 0.87 * reach; vol = np.repeat(np.repeat(np.repeat(np.where(fc < 0, F(-9), F(9)).reshape(nb3), block, 0), block, 1), block, 2); seen = np.repeat(np.repeat(np.repeat(near.reshape(nb3), block, 0), block, 1), block, 2)
    ids = np.nonzero(near)[0]; o = np.stack(np.meshgrid(*[np.arange(block)] * 3, indexing='ij'), -1).reshape(-1, 3); at = np.stack(np.unravel_index(ids, nb3), 1) * block
    for k in range(0, len(ids), 400):
        q = at[k:k + 400]; g = (q[:, None] + o[None]).reshape(-1, 3); v = f((lo + g * h).astype(F)); vol[g[:, 0], g[:, 1], g[:, 2]] = v
    V, T, _, _ = marching_cubes(np.pad(vol, 1, constant_values=9), 0.0, mask=np.pad(seen, 1, constant_values=True)); V = (V - 1) * h + lo; V = V.astype(F)
    for _ in range(2): g = slope(f, V); d = f(V); l2 = np.maximum((g * g).sum(1), 0.05); s = np.clip(d / l2, -h, h); V = V - g * s[:, None]
    g = slope(f, V); N = g / (np.linalg.norm(g, axis=1)[:, None] + 1e-9); q = V[T]; fn = np.cross(q[:, 1] - q[:, 0], q[:, 2] - q[:, 0])
    if (fn * N[T].sum(1)).sum() < 0: T = T[:, ::-1]
    return V, N.astype(F), T.astype(np.uint32)
def fewer(V, N, T, err, wn=0.0, extra=None, we=None, lock=False):
    """the same skin with fewer triangles, nowhere further than err from where it was"""
    import ctypes as C, meshoptimizer as mo
    from meshoptimizer.simplifier import lib
    P = np.ascontiguousarray(V, F); A = np.ascontiguousarray(N if extra is None else np.concatenate([N, extra], 1), F); I = np.ascontiguousarray(T.reshape(-1), np.uint32); out = np.empty(len(I), np.uint32); e = np.zeros(1, F); ext = float(np.ptp(P, axis=0).max()); k = A.shape[1]
    w = np.array([wn * ext * 0.02] * 3 + ([] if extra is None else list(we)), F); fp, up = C.POINTER(C.c_float), C.POINTER(C.c_uint); g = lib.meshopt_simplifyWithAttributes; g.restype = C.c_size_t
    g.argtypes = [up, up, C.c_size_t, fp, C.c_size_t, C.c_size_t, fp, C.c_size_t, fp, C.c_size_t, C.c_void_p, C.c_size_t, C.c_float, C.c_uint, fp]; flags = int(mo.SIMPLIFY_ERROR_ABSOLUTE) | int(mo.SIMPLIFY_PRUNE) | (int(mo.SIMPLIFY_LOCK_BORDER) if lock else 0)
    n = g(out.ctypes.data_as(up), I.ctypes.data_as(up), len(I), P.ctypes.data_as(fp), len(P), 12, A.ctypes.data_as(fp), 4 * k, w.ctypes.data_as(fp), k, None, 3, err, flags, e.ctypes.data_as(fp)); T2 = out[:n].reshape(-1, 3); u, i = np.unique(T2, return_inverse=True); return V[u], N[u], i.reshape(-1, 3).astype(np.uint32), (None if extra is None else extra[u])
