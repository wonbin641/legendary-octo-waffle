"""조각을 모으는 상자와, 겉면에서 조각을 떼어 내는 함수들. AN-2 때 만든 것(../an2/hold.py)에 두 드론의 동체와 날개를 더한 것."""
import importlib.util
import math
import os
import numpy as np
import form                                  # (AN-2의 hold가 부르는 form도 이것)
from kit import *

_s = importlib.util.spec_from_file_location('an2_hold', os.path.join(form.HERE, '..', 'an2', 'hold.py'))
_m = importlib.util.module_from_spec(_s)
_s.loader.exec_module(_m)
Hold, sheet, weld, shell, solid, ribbon, hermite, unit, bar, round_path, superpts, plate = (getattr(_m, n) for n in ('Hold', 'sheet', 'weld', 'shell', 'solid', 'ribbon', 'hermite', 'unit', 'bar', 'round_path', 'superpts', 'plate'))
smooth = form.smooth
EDGES = dict(skin_edge='skin_rivet', wing_edge='wing_rivet')          # 겉면의 색을 그대로 쓰는 판과 그 위의 나사


def oval(u, v, hu, hv, n=2.0, k=64):
    """가운데 (u, v), 반폭 (hu, hv)인 둥근 네모(초타원)의 둘레."""
    f = lambda a: np.sign(a) * np.abs(a) ** (2 / n)
    t = np.linspace(0, 2 * math.pi, 2001)
    x, y = hu * f(np.cos(t)), hv * f(np.sin(t))
    L = np.concatenate([[0], np.cumsum(np.hypot(np.diff(x), np.diff(y)))])
    w = np.arange(k) * L[-1] / k
    return np.column_stack([u + np.interp(w, L, x), v + np.interp(w, L, y)])


# ================================================================ 겉면의 자리: 모두 f(가로, 세로, 띄움) -> 점
def flank(h):
    """동체 옆면(왼쪽): 앞뒤 z, 높이 y."""
    g = h.grid()

    def t_of(z, y):
        i = np.clip(np.round(g['i'](np.clip(z, g['Z'][0], g['Z'][-1]))).astype(int), 0, h.nz - 1)
        out = np.empty(z.shape)
        for k in np.unique(i):
            m = i == k
            out[m] = np.interp(-y[m], -g['P'][k][:, 1], np.linspace(0, 1, h.ns))
        return out

    def f(z, y, o=0.0):
        z, y, o = np.broadcast_arrays(np.asarray(z, float), np.asarray(y, float), np.asarray(o, float))
        return h.near(z.ravel(), t_of(z.ravel(), y.ravel()), 1, o.ravel())[0].reshape(z.shape + (3,))
    return f


def crown(h, belly=False):
    """등(또는 배) 가운데를 따라: 앞뒤 z, 가운데에서 옆으로 간 길이 c(왼쪽이 +)."""
    def f(z, c, o=0.0):
        z, c, o = (a.astype(float) for a in np.broadcast_arrays(np.asarray(z, float), np.asarray(c, float), np.asarray(o, float)))
        def q(z, c):
            L = h.girth(z)[0]
            k = np.abs(c) / L
            return h.at(z, np.clip(1 - k if belly else k, 0, 1)) * np.stack([np.where(c < 0, -1.0, 1.0), np.ones_like(c), np.ones_like(c)], -1)
        n = unit(np.cross(q(z, c + 0.008) - q(z, c - 0.008), q(z + 0.01, c) - q(z - 0.01, c)))
        n = np.where((n[..., 1:2] < 0) != belly, -n, n)
        return q(z, c) + n * o[..., None]
    return f


def skin_of(w, side):
    """날개의 윗면(+1)이나 아랫면(-1): 날개를 따라 x, 코드 비율 c."""
    return lambda x, c, o=0.0: w.near(x, c, side, o)[0]


def normal(f, u, v):
    return unit(f(u, v, 0.01) - f(u, v, 0.0))


def _rim(poly, at, step):
    """둘레를 고르게 나눈 점, 바깥 방향, 판 안의 한 점."""
    q = np.array(poly, float)
    L = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(np.vstack([q, q[:1]]), axis=0), axis=1))])
    k = int(np.clip(round(L[-1] / step), 24, 220))
    s = np.unique(np.round(np.concatenate([np.arange(k) * L[-1] / k, L[:-1]]), 5))
    c2 = np.vstack([q, q[:1]])
    E = np.stack([np.interp(s, L, c2[:, i]) for i in (0, 1)], 1)
    keep = np.linalg.norm(E - np.roll(E, 1, 0), axis=1) > step * 0.22
    keep |= np.isin(s, np.round(L[:-1], 5))
    E = E[keep]
    C = q.mean(0) if at is None else np.array(at, float)
    T = np.roll(E, -1, 0) - np.roll(E, 1, 0)
    N = np.stack([T[:, 1], -T[:, 0]], 1)
    N /= np.maximum(np.linalg.norm(N, axis=1), 1e-9)[:, None]
    if ((E - C) * N).sum() < 0:
        N = -N
    return E, N, C


def _fan(f, E, C, rows_, h, dense=0.045):
    """둘레의 고리들(rows_: 점들)에서 가운데로 모이는 면."""
    k = len(E)
    m = max(3, int(round(np.linalg.norm(E - C, axis=1).max() / dense)))
    R = list(rows_) + [f(*(C + (E - C) * a).T, h) for a in 1 - np.arange(1, m) / m]
    co = np.vstack(R + [f(C[:1], C[1:], h)])
    fs = [(i * k + j, i * k + (j + 1) % k, (i + 1) * k + (j + 1) % k, (i + 1) * k + j) for i in range(len(R) - 1) for j in range(k)]
    return co, fs + [((len(R) - 1) * k + j, (len(R) - 1) * k + (j + 1) % k, len(co) - 1) for j in range(k)]


def _face(co, fs, n):
    """마지막 면이 n 쪽을 보게."""
    g = fs[-1]
    return [x[::-1] for x in fs] if np.cross(co[g[1]] - co[g[0]], co[g[2]] - co[g[0]]) @ n < 0 else fs


def patch(b, f, poly, at=None, h=0.0028, mat='skin_edge', bone='body', skin=None, screws=0, inset=0.018, gap=0.0046, both=True, r=0.0052, step=0.03, rmat=None, bev=0.0012, tag=''):
    """겉면 f 위에 놓인 판: 둘레가 poly(가로, 세로 목록)인 얇은 판, 둘레의 틈, 나사. at: 판 안의 한 점(어느 쪽으로도 둘레가 보이는 곳)."""
    E, N, C = _rim(poly, at, step)
    at_ = lambda P, o: f(P[:, 0], P[:, 1], o)
    co, fs = _fan(f, E, C, [at_(E, -0.0010), at_(E, h - bev * 0.5), at_(E - N * bev, h)], h)
    fs = _face(co, fs, normal(f, C[:1], C[1:])[0])
    put = b.both if both else (lambda p, m_, bo, sh, tg, sk: b.add(p, m_, bo, sh, tg, None, sk))
    p = put(Piece(co, fs, 40), mat, bone, None, tag, skin if mat in EDGES else None)
    if gap:
        G = E + N * gap * 0.48
        put(ribbon(at_(G, 0.0), unit(at_(G, 0.01) - at_(G, 0.0)), gap, 0.0020), 'gap', bone, None, 'flat', None)
    if screws:
        I = E - N * inset
        a = np.vstack([I, I[:1]])
        L = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(a, axis=0), axis=1))])
        w = (np.arange(screws) + 0.5) * L[-1] / screws
        S = np.stack([np.interp(w, L, a[:, i]) for i in (0, 1)], 1)
        P, M = at_(S, h - 0.0002), unit(at_(S, 0.01) - at_(S, 0.0))
        for sd in (1, -1) if both else (1,):
            b.rivets(list(P * [sd, 1, 1]), M * [sd, 1, 1], r, 0.0014, rmat or EDGES.get(mat, mat), bone)
    return p


def leaf(b, f, poly, th, mat, inner, bone, skin=None, at=None, both=True, step=0.03, out=0.0, dense=0.06):
    """겉면 f를 따라 굽은 문짝: 겉은 mat, 두께 th의 옆과 안쪽 면은 inner."""
    E, N, C = _rim(poly, at, step)
    at_ = lambda P, o: f(P[:, 0], P[:, 1], o)
    n = normal(f, C[:1], C[1:])[0]
    put = b.both if both else (lambda p, m_, bo, sh, tg, sk: b.add(p, m_, bo, sh, tg, None, sk))
    e = 0.0015
    co, fs = _fan(f, E, C, [at_(E, out - e), at_(E - N * e, out)], out, dense)
    put(Piece(co, _face(co, fs, n), 40), mat, bone, None, 'one', skin)
    co, fs = _fan(f, E, C, [at_(E, out - e), at_(E, out - th)], out - th, dense)
    put(Piece(co, _face(co, fs, -n), 30), inner, bone, None, 'one', None)


def rays(ps):
    """조각들의 삼각형을 담은 광선 그릇."""
    import mesh
    co, tri, n = [], [], 0
    for p in ps:
        co.append(p.co)
        tri += [[f[0] + n, f[i] + n, f[i + 1] + n] for f in p.faces for i in range(1, len(f) - 1)]
        n += len(p.co)
    return mesh.scene(np.vstack(co), np.array(tri, np.int32))


def under(ps, up=False):
    """조각들을 아래(up이면 위)에서 본 겉면: f(x, z, 띄움)."""
    s = rays(ps)
    d = -1.0 if up else 1.0

    def g(x, z):
        o = np.stack([x, np.full(len(x), -9.0 * d), z], 1).astype(np.float32)
        t = np.asarray(s.run(o, np.tile(np.array([0, d, 0], np.float32), (len(x), 1)), query='DISTANCE'), float)
        return np.stack([x, np.where(t < 1e3, d * (t - 9.0), np.nan), z], 1)

    def f(x, z, o=0.0):
        x, z, o = (np.array(a, float) for a in np.broadcast_arrays(np.asarray(x, float), np.asarray(z, float), np.asarray(o, float)))
        k = x.shape
        x, z, o = x.ravel(), z.ravel(), o.ravel()
        p, e = g(x, z), 0.012
        n = np.cross(g(x, z + e) - g(x, z - e), g(x + e, z) - g(x - e, z))
        n = unit(np.where(n[:, 1:2] * d > 0, -n, n))
        n = np.where(np.isfinite(n), n, np.array([0, -d, 0]))
        return (p + n * o[:, None]).reshape(k + (3,))
    return f


def rows(b, f, pts, pitch=0.045, r=0.0046, h=0.0012, bone='body', both=True, mat='skin_rivet'):
    """겉면의 길 pts(가로, 세로)를 따라 박은 리벳 줄."""
    q = np.array(pts, float)
    L = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(q, axis=0), axis=1))])
    n = max(2, int(L[-1] / pitch))
    w = (np.arange(n) + 0.5) * L[-1] / n
    u, v = np.interp(w, L, q[:, 0]), np.interp(w, L, q[:, 1])
    P, N = f(u, v, -0.0001), normal(f, u, v)
    for sd in (1, -1) if both else (1,):
        b.rivets(list(P * [sd, 1, 1]), N * [sd, 1, 1], r, h, mat, bone)


def line(b, f, pts, w=0.0036, bone='body', both=True, closed=False, h=0.0012, mat='gap', step=0.05):
    """겉면의 길을 따라 그은 가는 틈(지도의 축과 나란하지 않은 이음매)."""
    q = np.array(pts, float)
    if closed:
        q = np.vstack([q, q[:1]])
    L = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(q, axis=0), axis=1))])
    s = np.unique(np.round(np.concatenate([np.linspace(0, L[-1], max(2, int(L[-1] / step) + 1)), L]), 5))
    if closed:
        s = s[:-1]
    u, v = np.interp(s, L, q[:, 0]), np.interp(s, L, q[:, 1])
    p = ribbon(f(u, v, 0.0), normal(f, u, v), w, h, closed)
    (b.both if both else b.add)(p, mat, bone, tag='flat')


def cut(p, *cs):
    """덩어리 p에서 cs를 모두 파내고 (겉의 면들, 파인 속의 면들)로 나눔."""
    q = p
    for c in cs:
        q = boolean(q, c)
    cen = np.array([q.co[list(f)].mean(0) for f in q.faces])
    fn = np.array([np.cross(q.co[f[1]] - q.co[f[0]], q.co[f[2]] - q.co[f[0]]) for f in q.faces])
    fn /= np.maximum(np.linalg.norm(fn, axis=1), 1e-20)[:, None]
    ins = np.zeros(len(cen), bool)
    for c in cs:                                                        # 속의 면: 파낸 덩어리의 겉에 놓인 것
        T = c.co[np.array([[f[0], f[i], f[i + 1]] for f in c.faces for i in range(1, len(f) - 1)])]
        e0, e1 = T[:, 1] - T[:, 0], T[:, 2] - T[:, 0]
        n = np.cross(e0, e1)
        n /= np.maximum(np.linalg.norm(n, axis=1), 1e-20)[:, None]
        a, b_, c_ = (e0 * e0).sum(1), (e0 * e1).sum(1), (e1 * e1).sum(1)
        det = np.maximum(a * c_ - b_ * b_, 1e-20)
        for k in range(0, len(cen), 2000):
            v = cen[k:k + 2000, None] - T[None, :, 0]
            u, w = np.einsum('ptc,tc->pt', v, e0), np.einsum('ptc,tc->pt', v, e1)
            x, y = (u * c_ - w * b_) / det, (w * a - u * b_) / det
            ok = (x > -0.02) & (y > -0.02) & (x + y < 1.02) & (np.abs(np.einsum('pc,tc->pt', fn[k:k + 2000], n)) > 0.98)
            ins[k:k + 2000] |= (ok & (np.abs(np.einsum('ptc,tc->pt', v, n)) < 1e-4)).any(1)

    def part(m):
        fs = [f for f, z in zip(q.faces, m) if z]
        if not fs:
            return None
        u = np.unique(np.concatenate([np.array(f) for f in fs]))
        r = np.full(len(q.co), -1)
        r[u] = np.arange(len(u))
        return Piece(q.co[u], [tuple(int(r[i]) for i in f) for f in fs], q.smooth)
    return part(~ins), part(ins)
