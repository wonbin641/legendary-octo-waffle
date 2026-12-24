"""군복: 쉬는 자세의 몸을 헐렁하게 두른 옷감을 재단하고, 몸이 일하는 자세로 가는 동안 옷감을 흔들어 주름을 잡습니다.

  재단: 몸의 겉까지의 거리를 격자에 재고(field) 흐리게 한 뒤, 자리마다의 여유만큼 떨어진 겉면을 떠서(cut) 고른 세모로 나눔
  주름: 세모의 변 길이를 지키는 옷감(XPBD, numba). 몸(그리고 먼저 만든 바지)에 닿으면 밀려나고, 옷감끼리도 밀어냄
"""
import os
import sys
import time
import numpy as np
from numba import njit
from scipy.ndimage import gaussian_filter
from scipy.sparse import coo_matrix
from scipy.spatial import cKDTree
import form
import hands
import man
import poses

unit = poses.unit


def tris(F):
    F = np.asarray(F)
    T = np.concatenate([F[:, [0, 1, 2]], F[:, [0, 2, 3]]])
    return T[(T[:, 0] != T[:, 1]) & (T[:, 1] != T[:, 2]) & (T[:, 0] != T[:, 2])]


def vnormals(V, T):
    n = np.cross(V[T[:, 1]] - V[T[:, 0]], V[T[:, 2]] - V[T[:, 0]])
    o = np.stack([np.bincount(T.ravel(), np.repeat(n[:, k], 3), len(V)) for k in range(3)], 1)
    return o / np.maximum(np.linalg.norm(o, axis=1, keepdims=True), 1e-12)


class Skin:
    """몸의 겉에 고르게 놓은 표본: 점, 모서리 가운데, 면 가운데. 자세가 바뀌면 함께 옮겨 감."""

    def __init__(s, m, drop=()):
        s.m = m
        F = man.read()[2][man.read()[4]['body']]
        s.T = tris(F)
        E = np.unique(np.sort(np.concatenate([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 3]], F[:, [3, 0]]]), 1), axis=0)
        E = E[E[:, 0] != E[:, 1]]
        n = man.NB
        k = len(E)
        i = np.concatenate([np.arange(n), np.repeat(np.arange(k), 2) + n, np.repeat(np.arange(len(F)), 4) + n + k])
        j = np.concatenate([np.arange(n), E.ravel(), F.ravel()])
        w = np.concatenate([np.ones(n), np.full(2 * k, .5), np.full(4 * len(F), .25)])
        s.M = coo_matrix((w, (i, j)), (n + k + len(F), n)).tocsr()

    def at(s, G):
        V = s.m.skin(G, s.m.V[:man.NB], s.m.X[:man.NB])
        N = vnormals(V, s.T)
        P = s.M @ V
        Q = s.M @ N
        return P, Q / np.maximum(np.linalg.norm(Q, axis=1, keepdims=True), 1e-9)


# ================================================================ 재단
def field(P, N, ease, lo, hi, step, blur):
    """격자마다 (겉까지의 거리 - 여유). P, N: 몸의 표본, ease: 표본마다의 여유(m)."""
    ax = [np.arange(lo[k], hi[k] + step, step) for k in range(3)]
    g = np.stack(np.meshgrid(*ax, indexing='ij'), -1).reshape(-1, 3)
    d, i = cKDTree(P).query(g, k=1, workers=4, distance_upper_bound=0.09)
    ok = np.isfinite(d)
    i = np.where(ok, i, 0)
    sg = np.sign(((g - P[i]) * N[i]).sum(1))
    # (먼 점: 안인지 밖인지는 흐리기 전에 가까운 값에서 번지게 함)
    D = np.where(ok, d * np.where(sg == 0, 1, sg), 0.09).reshape([len(a) for a in ax])
    e = np.where(ok, ease[i], np.nan).reshape(D.shape)
    w = np.isfinite(e).astype(float)
    e = gaussian_filter(np.nan_to_num(e), 4) / np.maximum(gaussian_filter(w, 4), 1e-6)
    return gaussian_filter(D, blur / step) - e, ax


def surface(D, ax, h, keep=None):
    from skimage.measure import marching_cubes
    import gpytoolbox as gt
    st = ax[0][1] - ax[0][0]
    V, F, _, _ = marching_cubes(D, 0.0, spacing=(st,) * 3)
    V = V + np.array([a[0] for a in ax])
    F = F[:, [0, 1, 2]]
    V, F = big(V, F)
    n = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]])
    if (n * (V[F].mean(1) - V.mean(0))).sum() < 0:
        F = F[:, ::-1]
    V, F = gt.remesh_botsch(V.astype(np.float64), F.astype(np.int32), 8, h, True)
    return V, F


def big(V, F):
    """가장 큰 덩어리만."""
    from scipy.sparse.csgraph import connected_components
    n, l = connected_components(coo_matrix((np.ones(len(F) * 2), (np.r_[F[:, 0], F[:, 1]], np.r_[F[:, 1], F[:, 2]])), (len(V),) * 2), False)
    c = np.bincount(l[F[:, 0]], minlength=n).argmax()
    return pack(V, F[l[F[:, 0]] == c])


def pack(V, F, *more):
    u, i = np.unique(F, return_inverse=True)
    o = (V[u], i.reshape(-1, 3))
    return o + tuple(a[u] for a in more) if more else o


def clip(V, F, c, h):
    """c(p) > 0인 쪽을 잘라 냄. 자르는 선 가까이의 점은 선 위로 옮겨 세모가 잘게 부서지지 않게 함."""
    f = c(V)
    e = 1e-4
    for _ in range(3):
        g = np.stack([(c(V + np.eye(3)[k] * e) - c(V - np.eye(3)[k] * e)) / (2 * e) for k in range(3)], 1)
        near = np.abs(f) < 0.42 * h
        V = np.where(near[:, None], V - g * (f / np.maximum((g * g).sum(1), 1e-6))[:, None], V)
        f = c(V)
        near2 = np.abs(f) < 0.05 * h
        f = np.where(near2, 0.0, f)
    out, new, V = [], {}, list(V)
    s = np.sign(f)
    def mid(a, b):
        k = (min(a, b), max(a, b))
        if k not in new:
            t = f[k[0]] / (f[k[0]] - f[k[1]])
            V.append(V[k[0]] * (1 - t) + V[k[1]] * t)
            new[k] = len(V) - 1
        return new[k]
    for t in F:
        q = s[t]
        if (q <= 0).all():
            if (q < 0).any():
                out.append(tuple(t))
            continue
        if (q >= 0).all():
            continue
        r = []
        for k in range(3):
            a, b = t[k], t[(k + 1) % 3]
            if s[a] <= 0:
                r.append(a)
            if s[a] * s[b] < 0:
                r.append(mid(a, b))
        for k in range(1, len(r) - 1):
            out.append((r[0], r[k], r[k + 1]))
    return pack(np.array(V), np.array(out))


# ================================================================ 옷감
@njit(cache=True, fastmath=True)
def run(x, v, w, E, L, kc, B, LB, kb, q, n, qv, on, thick, tgt, kt, S, sub, dt, grav, damp, mu, hs, floor):
    """한 걸음(sub번으로 잘게). q, n: 점마다 가장 가까운 몸의 자리와 바깥쪽, qv: 그 자리가 한 번에 움직이는 만큼. tgt, kt: 붙들린 점의 자리와 세기."""
    N = len(x)
    p = np.empty_like(x)
    for s in range(sub):
        for i in range(N):
            for k in range(3):
                p[i, k] = x[i, k]
            if w[i] > 0:
                v[i, 1] -= grav * dt
            for k in range(3):
                v[i, k] *= damp
                x[i, k] += v[i, k] * dt * (w[i] > 0)
        for it in range(2):
            for e in range(len(E)):
                a, b = E[e]
                dx, dy, dz = x[a, 0] - x[b, 0], x[a, 1] - x[b, 1], x[a, 2] - x[b, 2]
                l = (dx * dx + dy * dy + dz * dz) ** 0.5 + 1e-12
                c = (l - L[e]) / l / (w[a] + w[b] + 1e-9)
                if l < L[e]:
                    c *= kc
                ca, cb = c * w[a], c * w[b]
                x[a, 0] -= ca * dx; x[a, 1] -= ca * dy; x[a, 2] -= ca * dz
                x[b, 0] += cb * dx; x[b, 1] += cb * dy; x[b, 2] += cb * dz
        for e in range(len(B)):
            a, b = B[e]
            dx, dy, dz = x[a, 0] - x[b, 0], x[a, 1] - x[b, 1], x[a, 2] - x[b, 2]
            l = (dx * dx + dy * dy + dz * dz) ** 0.5 + 1e-12
            c = kb[e] * (l - LB[e]) / l / (w[a] + w[b] + 1e-9)
            ca, cb = c * w[a], c * w[b]
            x[a, 0] -= ca * dx; x[a, 1] -= ca * dy; x[a, 2] -= ca * dz
            x[b, 0] += cb * dx; x[b, 1] += cb * dy; x[b, 2] += cb * dz
        if s % 2 == 0:
            for e in range(len(S)):          # 옷감끼리
                a, b = S[e]
                dx, dy, dz = x[a, 0] - x[b, 0], x[a, 1] - x[b, 1], x[a, 2] - x[b, 2]
                l2 = dx * dx + dy * dy + dz * dz
                if l2 < hs * hs and l2 > 1e-14:
                    l = l2 ** 0.5
                    c = 0.5 * (l - hs) / l / (w[a] + w[b] + 1e-9)
                    ca, cb = c * w[a], c * w[b]
                    x[a, 0] -= ca * dx; x[a, 1] -= ca * dy; x[a, 2] -= ca * dz
                    x[b, 0] += cb * dx; x[b, 1] += cb * dy; x[b, 2] += cb * dz
        f = (s + 1.0) / sub
        for i in range(N):
            if w[i] == 0:
                continue
            if on[i]:
                d = 0.0
                for k in range(3):
                    d += (x[i, k] - q[i, k] - qv[i, k] * f) * n[i, k]
                d -= thick[i]
                if d < 0:
                    if d < -0.004:
                        d = -0.004
                    m = 0.0
                    r0 = x[i, 0] - p[i, 0] - qv[i, 0] / sub
                    r1 = x[i, 1] - p[i, 1] - qv[i, 1] / sub
                    r2 = x[i, 2] - p[i, 2] - qv[i, 2] / sub
                    m = r0 * n[i, 0] + r1 * n[i, 1] + r2 * n[i, 2]
                    t0, t1, t2 = r0 - m * n[i, 0], r1 - m * n[i, 1], r2 - m * n[i, 2]
                    tl = (t0 * t0 + t1 * t1 + t2 * t2) ** 0.5 + 1e-12
                    g = min(1.0, mu * -d / tl)
                    x[i, 0] -= d * n[i, 0] + g * t0
                    x[i, 1] -= d * n[i, 1] + g * t1
                    x[i, 2] -= d * n[i, 2] + g * t2
            if kt[i] > 0:
                for k in range(3):
                    x[i, k] += (tgt[i, k] - x[i, k]) * kt[i]
            if x[i, 1] < floor:
                x[i, 1] = floor
        for i in range(N):
            for k in range(3):
                v[i, k] = (x[i, k] - p[i, k]) / dt


class Cloth:
    def __init__(s, V, T, bend=0.10, comp=0.9):
        s.V, s.T = V, T
        a = np.sort(np.concatenate([T[:, [0, 1]], T[:, [1, 2]], T[:, [2, 0]]]), 1)
        o = np.concatenate([T[:, 2], T[:, 0], T[:, 1]])
        k = np.lexsort((a[:, 1], a[:, 0]))
        a, o = a[k], o[k]
        same = (a[1:] == a[:-1]).all(1)
        E = np.unique(a, axis=0)
        i = np.nonzero(same)[0]
        B = np.stack([o[i], o[i + 1]], 1)
        r = np.random.default_rng(1)
        s.E = E[r.permutation(len(E))].astype(np.int64)
        j = r.permutation(len(B))
        s.B = B[j].astype(np.int64)
        s.L = np.linalg.norm(V[s.E[:, 0]] - V[s.E[:, 1]], axis=1)
        s.LB = np.linalg.norm(V[s.B[:, 0]] - V[s.B[:, 1]], axis=1)
        s.comp = comp
        s.kb = np.full(len(s.B), bend)
        s.A = coo_matrix((np.ones(len(E) * 2), (np.r_[E[:, 0], E[:, 1]], np.r_[E[:, 1], E[:, 0]])), (len(V),) * 2).tocsr()
        s.deg = np.asarray(s.A.sum(1)).ravel()
        n = np.bincount(np.searchsorted(E[:, 0] * len(V) + E[:, 1], a[:, 0] * len(V) + a[:, 1]), minlength=len(E))
        s.edge = np.unique(E[n == 1])           # 가장자리의 점

    def smooth(s, a, n=1, k=0.5):
        for _ in range(n):
            a = a * (1 - k) + (s.A @ a) / (s.deg[:, None] if a.ndim > 1 else s.deg) * k
        return a

    def near(s, x, r):
        """서로 가까운 점의 짝(변으로 이어졌거나 한 다리 건넌 것은 뺌)."""
        P = cKDTree(x).query_pairs(r, output_type='ndarray')
        d = np.linalg.norm(s.V[P[:, 0]] - s.V[P[:, 1]], axis=1)
        return P[d > r * 1.35].astype(np.int64)


def drape(c, weights, skin, ps, turns_at, move_at, pins=None, inner=(), frames=36, settle=30, sub=16, thick=0.003, grav=9.8, mu=0.5, hs=0.0065, floor=0.004, start=None, limit=None, log=None, final=None):
    """옷감 c를 몸이 turns_at(0) -> turns_at(1)로 가는 동안 흔듦. pins: 점마다의 붙드는 세기(0이면 놓음; 자리는 몸을 따라간 재단 그대로).
    inner: 먼저 만든 옷 [(점, 바깥쪽)]처럼 끝까지 가는 동안의 자리를 주는 함수 목록. start: (x, 어느 자세에서)."""
    m = ps.m
    G0 = m.pose(turns_at(0.0), move_at(0.0))
    M0 = m.skin(G0, c.V, weights)
    x = M0.copy() if start is None else start.copy()
    v = np.zeros_like(x)
    w = np.ones(len(x))
    kt = np.zeros(len(x)) if pins is None else pins.copy()
    w[kt >= 0.999] = 0.0
    P0, _ = skin.at(G0)
    prev = M0
    th = np.full(len(x), thick) if np.isscalar(thick) else thick
    t0 = time.time()
    for f in range(1, frames + settle + 1):
        t = min(1.0, f / frames)
        t = t * t * (3 - 2 * t)
        G = m.pose(turns_at(t), move_at(t))
        S = m.skin(G, c.V, weights)
        if final is not None:
            S = S + final(t)
        P, N = skin.at(G)
        if f <= frames:                     # 몸과 함께 옮겨 감
            x += S - prev
            Pq, Nq = P, N
            for g in inner:
                a, b = g(t, G)
                Pq, Nq = np.r_[Pq, a], np.r_[Nq, b]
            tree = cKDTree(Pq)
        prev = S
        cn = vnormals(x, c.T)
        d, i = tree.query(x, k=6, workers=4, distance_upper_bound=0.12)
        i = np.where(np.isfinite(d), i, 0)
        ok = np.isfinite(d) & ((Nq[i] * cn[:, None]).sum(2) > -0.15)
        j = np.argmax(ok, 1)
        on = ok.any(1)
        i = i[np.arange(len(x)), j]
        # (가까운 여럿을 고르게 섞은 바깥쪽: 모서리에서 덜 튐)
        pairs = c.near(x, hs)
        x[w == 0] = S[w == 0]
        run(x, v, w, c.E, c.L, c.comp, c.B, c.LB, c.kb, Pq[i], Nq[i], np.zeros_like(x), on, th, S, kt, pairs, sub, 1 / 60 / sub, grav, 0.985 if f <= frames else 0.99, mu, hs, floor)
        if limit is not None:
            limit(x, G)
        sp = np.linalg.norm(v, axis=1).max()
        if sp > 6:
            v *= 6 / sp
        if log and f % log == 0:
            l = np.linalg.norm(x[c.E[:, 0]] - x[c.E[:, 1]], axis=1) / c.L
            print('  %3d  빠르기 %.2f(최대 %.1f)  늘어남 %.3f/%.3f  짝 %d  %.1f초' % (f, np.linalg.norm(v, axis=1).mean(), sp, np.percentile(l, 50), np.percentile(l, 99), len(pairs), time.time() - t0), flush=True)
    return x


def carry(P, N, X, V, k=6):
    """몸의 표본의 뼈 무게를 옷감의 점으로."""
    d, i = cKDTree(P).query(V, k=k, workers=4)
    w = 1 / np.maximum(d, 0.004) ** 2
    w /= w.sum(1, keepdims=True)
    return np.einsum('vk,vkb->vb', w, X[i])
